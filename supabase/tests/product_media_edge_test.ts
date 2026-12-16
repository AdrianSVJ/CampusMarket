import { handleMedia } from "../functions/product-media/handler.ts";

const owner = "10000000-0000-4000-8000-000000000001";
const product = "20000000-0000-4000-8000-000000000002";
const image = "30000000-0000-4000-8000-000000000003";
const publicId = `campusmarket/${owner}/${product}/${image}`;
const env = (name: string) => ({
  SUPABASE_URL: "https://example.invalid",
  SUPABASE_ANON_KEY: "public-fixture",
  SUPABASE_SERVICE_ROLE_KEY: "server-fixture",
  CLOUDINARY_CLOUD_NAME: "test-cloud",
  CLOUDINARY_API_KEY: "key-fixture",
  CLOUDINARY_API_SECRET: "secret-fixture",
  PRODUCT_MEDIA_CLEANUP_TOKEN: "cleanup-fixture",
}[name]);
function check(value: unknown, message: string) {
  if (!value) throw new Error(message);
}
function request(bytes: Uint8Array<ArrayBuffer>, slot = "0") {
  return new Request(
    "https://edge.invalid/?action=upload&product=" + product + "&slot=" + slot,
    {
      method: "POST",
      headers: { authorization: "Bearer user-fixture" },
      body: bytes,
    },
  );
}
const jpeg = Uint8Array.of(255, 216, 255, 224, 0, 0, 0, 0);
Deno.test("preflight, method and anonymous upload identify the deployed handler", async () => {
  const net = transport([]);
  const endpoint = "https://edge.invalid/?action=upload";
  const cors = await handleMedia(
    new Request(endpoint, { method: "OPTIONS" }),
    () => undefined,
    net.fetch,
  );
  check(cors.status === 200, "OPTIONS failed");
  check(cors.headers.get("access-control-allow-origin") === "*", "Origin");
  const allowed = cors.headers.get("access-control-allow-headers")?.split(", ");
  for (
    const header of [
      "authorization",
      "apikey",
      "content-type",
      "x-client-info",
      "x-region",
    ]
  ) {
    check(allowed?.includes(header), "Missing header " + header);
  }
  const get = await handleMedia(new Request(endpoint), env, net.fetch);
  check(get.status === 405 && (await get.json()).error === "Usa POST.", "GET");
  const post = await handleMedia(
    new Request(endpoint, { method: "POST" }),
    env,
    net.fetch,
  );
  check(
    post.status === 401 && (await post.json()).error === "Inicia sesión.",
    "POST",
  );
  net.done();
});

Deno.test("missing Cloudinary settings cannot reserve, detach or claim cleanup", async () => {
  for (
    const missing of [
      "CLOUDINARY_API_KEY",
      "CLOUDINARY_API_SECRET",
      "CLOUDINARY_CLOUD_NAME",
    ]
  ) {
    const settings = (name: string) => name === missing ? undefined : env(name);
    const remove = new Request(
      "https://edge.invalid/?action=delete&product=" + product + "&image=" +
        image,
      { method: "POST", headers: { authorization: "Bearer user-fixture" } },
    );
    const cleanup = new Request("https://edge.invalid/?action=cleanup", {
      method: "POST",
      headers: { authorization: "Bearer cleanup-fixture" },
    });
    for (const req of [request(jpeg), remove, cleanup]) {
      const net = transport(req === cleanup ? [] : [identity, ownership]);
      const res = await handleMedia(req, settings, net.fetch);
      check(res.status === 503, "Expected unavailable provider");
      check(
        (await res.json()).error === "Servicio de imágenes sin configurar.",
        "Unexpected failure",
      );
      net.done();
    }
  }
});

Deno.test("bad seller session stops before ownership or provider access", async () => {
  const net = transport([() => new Response(null, { status: 401 })]);
  const res = await handleMedia(request(jpeg), env, net.fetch);
  check(res.status === 401, "Bad session accepted");
  net.done();
});

type Step = (url: string, init: RequestInit) => Response | Promise<Response>;
function transport(steps: Step[]) {
  let count = 0;
  return {
    fetch: (async (url, init) => {
      const step = steps[count++];
      if (!step) throw new Error("Unexpected network request");
      return await step(String(url), init!);
    }) as typeof fetch,
    done: () => check(count === steps.length, "Unexpected number of requests"),
  };
}
const identity: Step = (url, init) => {
  check(
    url.endsWith("/auth/v1/user") &&
      new Headers(init.headers).get("authorization") === "Bearer user-fixture",
    "Auth required",
  );
  return Response.json({ id: owner });
};
const ownership: Step = (url, init) => {
  check(
    url.includes("/rest/v1/products?") &&
      new Headers(init.headers).get("apikey") === "public-fixture",
    "Read under RLS",
  );
  return Response.json([{ seller_id: owner }]);
};
const reservation: Step = (url, init) => {
  const body = JSON.parse(String(init.body));
  check(
    url.endsWith("/rpc/reserve_product_media") && body.p_owner === owner &&
      body.p_product === product && body.p_slot === 0 &&
      body.p_digest.length === 64,
    "Reserve owned slot",
  );
  return Response.json({ id: image, public_id: publicId });
};
const resource = {
  public_id: publicId,
  resource_type: "image",
  type: "upload",
  format: "jpg",
  version: 10,
  bytes: 8,
  secure_url: "https://res.cloudinary.com/test-cloud/image/upload/v10/" +
    publicId + ".jpg",
};
Deno.test("platform API keys and the seller token use separate headers", async () => {
  const configured = (name: string) => {
    if (name === "SUPABASE_PUBLISHABLE_KEYS") {
      return JSON.stringify({ default: "sb_publishable_qa" });
    }
    if (name === "SUPABASE_SECRET_KEYS") {
      return JSON.stringify({ default: "sb_secret_qa" });
    }
    return env(name);
  };
  const net = transport([
    identity,
    (_url, init) => {
      const headers = new Headers(init.headers);
      check(
        headers.get("apikey") === "sb_publishable_qa" &&
          headers.get("authorization") === "Bearer user-fixture",
        "Seller session missing",
      );
      return Response.json([{ seller_id: owner }]);
    },
    (_url, init) => {
      const headers = new Headers(init.headers);
      check(
        headers.get("apikey") === "sb_secret_qa" &&
          !headers.has("authorization"),
        "Invalid secret key transport",
      );
      return Response.json({ image: { id: image } });
    },
  ]);
  check(
    (await handleMedia(request(jpeg), configured, net.fetch)).status === 200,
    "Confirmed image missing",
  );
  net.done();
});
Deno.test("signed upload and association use server-controlled metadata", async () => {
  const net = transport([
    identity,
    ownership,
    reservation,
    async (url, init) => {
      const form = init.body as FormData;
      check(
        url === "https://api.cloudinary.com/v1_1/test-cloud/image/upload",
        "Upload destination",
      );
      const data =
        "allowed_formats=jpg,jpeg,png,webp&overwrite=false&public_id=" +
        publicId + "&timestamp=" + form.get("timestamp") + "secret-fixture";
      const hash = await crypto.subtle.digest(
        "SHA-256",
        new TextEncoder().encode(data),
      );
      const expected = Array.from(
        new Uint8Array(hash),
        (v) => v.toString(16).padStart(2, "0"),
      ).join("");
      check(
        form.get("signature") === expected &&
          (form.get("file") as Blob).size === 8,
        "Signed parameters or bytes differ",
      );
      return Response.json(resource);
    },
    (url, init) => {
      check(
        url.endsWith("/rpc/confirm_product_media") &&
          JSON.parse(String(init.body)).p_url === resource.secure_url,
        "Confirmation",
      );
      return Response.json({ id: image });
    },
  ]);
  const res = await handleMedia(request(jpeg), env, net.fetch);
  check(
    res.status === 200 && (await res.json()).id === image,
    "Image not confirmed",
  );
  net.done();
});
Deno.test("another account cannot obtain a signature or invoke admin", async () => {
  const net = transport([
    identity,
    () => Response.json([{ seller_id: image }]),
  ]);
  check(
    (await handleMedia(request(jpeg), env, net.fetch)).status === 403,
    "Expected 403",
  );
  net.done();
});
Deno.test("the backend rejects oversized bytes and unsupported file signatures", async () => {
  for (
    const [body, status] of [[new Uint8Array(5 * 1024 * 1024 + 1), 413], [
      Uint8Array.of(1, 2, 3),
      422,
    ]] as const
  ) {
    const net = transport([identity, ownership]);
    check(
      (await handleMedia(request(body), env, net.fetch)).status === status,
      "Invalid image accepted",
    );
    net.done();
  }
});
Deno.test("unverified provider URL leaves a retryable cleanup job", async () => {
  const net = transport([
    identity,
    ownership,
    reservation,
    () =>
      Response.json({
        ...resource,
        secure_url: "https://example.invalid/fake.jpg",
      }),
    (url, init) => {
      check(
        url.endsWith("&stage=eq.uploading") &&
          JSON.parse(String(init.body)).stage === "garbage",
        "Job not queued",
      );
      return new Response(null, { status: 204 });
    },
  ]);
  check(
    (await handleMedia(request(jpeg), env, net.fetch)).status === 422,
    "Unverified asset accepted",
  );
  net.done();
});
Deno.test("cleanup requires its own token and acknowledges only a successful destroy", async () => {
  const req = (token: string) =>
    new Request("https://edge.invalid/?action=cleanup", {
      method: "POST",
      headers: { authorization: "Bearer " + token },
    });
  const none = transport([]);
  check(
    (await handleMedia(req("user-fixture"), env, none.fetch)).status === 401,
    "Cleanup exposed",
  );
  none.done();
  for (const ok of [true, false]) {
    const steps: Step[] = [
      () => Response.json([{ id: image, public_id: publicId }]),
      (url, init) => {
        check(
          url.endsWith("/image/destroy") &&
            (init.body as FormData).get("public_id") === publicId,
          "Wrong cleanup target",
        );
        return Response.json({ result: ok ? "not found" : "error" });
      },
    ];
    if (ok) {
      steps.push((url, init) => {
        check(
          init.method === "DELETE" && url.includes(image),
          "Wrong acknowledgement",
        );
        return new Response(null, { status: 204 });
      });
    }
    const net = transport(steps);
    check(
      (await handleMedia(req("cleanup-fixture"), env, net.fetch)).status ===
        (ok ? 200 : 503),
      "Cleanup result",
    );
    net.done();
  }
});
