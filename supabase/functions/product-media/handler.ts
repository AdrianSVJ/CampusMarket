const MAX_BYTES = 5 * 1024 * 1024;
const uuid = /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const cors = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-allow-headers":
    "authorization, apikey, content-type, x-client-info, x-region",
};
class Failure extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
  }
}
function json(body: unknown, status = 200) {
  return Response.json(body, { status, headers: cors });
}
async function readImage(request: Request) {
  const reader = request.body?.getReader();
  if (!reader) throw new Failure(422, "Selecciona una imagen.");
  const chunks: Uint8Array[] = [];
  let size = 0;
  while (true) {
    const { value, done } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > MAX_BYTES) {
      await reader.cancel();
      throw new Failure(413, "La imagen supera los 5 MB.");
    }
    chunks.push(value);
  }
  const bytes = new Uint8Array(size);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.length;
  }
  const head = Array.from(bytes.subarray(0, 8)).join(",");
  const type = head.startsWith("255,216,255,")
    ? "jpeg"
    : head === "137,80,78,71,13,10,26,10"
    ? "png"
    : String.fromCharCode(...bytes.subarray(0, 4)) === "RIFF" &&
        String.fromCharCode(...bytes.subarray(8, 12)) === "WEBP"
    ? "webp"
    : null;
  if (!type) throw new Failure(422, "Selecciona un archivo JPEG, PNG o WebP.");
  return { bytes, type };
}

async function hexDigest(input: BufferSource, algorithm = "SHA-256") {
  const digest = await crypto.subtle.digest(algorithm, input);
  return Array.from(
    new Uint8Array(digest),
    (b) => b.toString(16).padStart(2, "0"),
  ).join("");
}

export async function handleMedia(
  request: Request,
  env: (key: string) => string | undefined,
  send: typeof fetch = fetch,
) {
  if (request.method === "OPTIONS") {
    return new Response(null, { headers: cors });
  }
  if (request.method !== "POST") return json({ error: "Usa POST." }, 405);
  const setting = (name: string) => {
    const value = env(name)?.trim();
    if (!value) throw new Failure(503, "Servicio de imágenes sin configurar.");
    return value;
  };
  async function processAction() {
    function platformKey(collection: string, legacy: string): string {
      const keys = env(collection);
      const key = keys && JSON.parse(keys)?.default;
      return typeof key === "string" && key ? key : setting(legacy);
    }
    const query = new URL(request.url).searchParams;
    const action = query.get("action");
    const base = setting("SUPABASE_URL");
    const auth = request.headers.get("authorization") ?? "";
    const userHeaders = {
      apikey: platformKey("SUPABASE_PUBLISHABLE_KEYS", "SUPABASE_ANON_KEY"),
      Authorization: auth,
    };
    async function call(path: string, init: RequestInit) {
      return await send(base + path, {
        ...init,
        signal: AbortSignal.timeout(15000),
      });
    }
    async function admin(path: string, method: string, data?: unknown) {
      const key = platformKey(
        "SUPABASE_SECRET_KEYS",
        "SUPABASE_SERVICE_ROLE_KEY",
      );
      const res = await call("/rest/v1/" + path, {
        method,
        headers: {
          apikey: key,
          ...(key.startsWith("sb_secret_")
            ? {}
            : { Authorization: "Bearer " + key }),
          "content-type": "application/json",
        },
        body: data === undefined ? undefined : JSON.stringify(data),
      });
      if (!res.ok) {
        const { code } = await res.json().catch(() => ({}));
        if (code === "P0002") {
          throw new Failure(
            404,
            "La publicación o la carga ya no está disponible.",
          );
        }
        if (code === "P0429") {
          throw new Failure(429, "Espera un minuto antes de subir otra foto.");
        }
        if (code === "55000" || code === "23505") {
          throw new Failure(
            409,
            "La posición está ocupada o hay una carga en curso.",
          );
        }
        throw new Failure(503, "No se pudo guardar el cambio de imagen.");
      }
      const text = await res.text();
      return text ? JSON.parse(text) : null;
    }
    // Check the provider before reserving, detaching or claiming any DB rows.
    let credentials: { cloudName: string; apiKey: string; secret: string };
    function cloudSettings() {
      return credentials ??= {
        cloudName: setting("CLOUDINARY_CLOUD_NAME"),
        apiKey: setting("CLOUDINARY_API_KEY"),
        secret: setting("CLOUDINARY_API_SECRET"),
      };
    }
    async function cloud(
      operation: string,
      fields: Record<string, string>,
      file?: Blob,
    ) {
      const { cloudName, apiKey, secret } = cloudSettings();
      const params = {
        ...fields,
        timestamp: String(Math.floor(Date.now() / 1000)),
      };
      const canonical = Object.entries(params).sort(([a], [b]) =>
        a < b ? -1 : a > b ? 1 : 0
      )
        .map(([k, v]) => k + "=" + v).join("&");
      const form = new FormData();
      for (const [k, v] of Object.entries(params)) form.set(k, v);
      form.set("api_key", apiKey);
      form.set(
        "signature",
        await hexDigest(new TextEncoder().encode(canonical + secret)),
      );
      if (file) form.set("file", file, "foto");
      const response = await send(
        "https://api.cloudinary.com/v1_1/" + encodeURIComponent(cloudName) +
          "/image/" + operation,
        { method: "POST", body: form, signal: AbortSignal.timeout(45000) },
      );
      if (!response.ok) {
        throw new Failure(502, "Cloudinary no pudo completar la operación.");
      }
      return await response.json();
    }
    async function destroy(id: string, publicId: string) {
      const result = await cloud("destroy", {
        public_id: publicId,
        invalidate: "true",
      });
      if (!["ok", "not found"].includes(result.result)) {
        throw new Failure(502, "Queda pendiente la limpieza de la foto.");
      }
      await admin(
        "product_media_jobs?id=eq." + id + "&stage=eq.garbage",
        "DELETE",
      );
    }
    if (action === "cleanup") {
      if (auth !== "Bearer " + setting("PRODUCT_MEDIA_CLEANUP_TOKEN")) {
        throw new Failure(401, "Acceso denegado.");
      }
      cloudSettings();
      const jobs = await admin("rpc/claim_product_media_cleanup", "POST", {});
      const results = await Promise.allSettled(
        jobs.map((job: { id: string; public_id: string }) =>
          destroy(job.id, job.public_id)
        ),
      );
      const pending = results.filter((r) => r.status === "rejected").length;
      return json(
        { processed: jobs.length - pending, pending },
        pending ? 503 : 200,
      );
    }
    if (action !== "upload" && action !== "delete") {
      throw new Failure(422, "Operación inválida.");
    }
    if (!/^Bearer \S+$/i.test(auth)) throw new Failure(401, "Inicia sesión.");
    const product = query.get("product") ?? "";
    if (!uuid.test(product)) throw new Failure(422, "Publicación inválida.");
    const userRes = await call("/auth/v1/user", { headers: userHeaders });
    if (!userRes.ok) {
      throw new Failure(
        userRes.status >= 500 ? 503 : 401,
        "No se pudo verificar la sesión.",
      );
    }
    const owner = (await userRes.json()).id;
    if (typeof owner !== "string" || !uuid.test(owner)) {
      throw new Failure(401, "Sesión inválida.");
    }
    const listing = await call(
      "/rest/v1/products?id=eq." + product + "&select=seller_id",
      { headers: userHeaders },
    );
    if (!listing.ok) {
      throw new Failure(503, "No se pudo consultar la publicación.");
    }
    if ((await listing.json())[0]?.seller_id !== owner) {
      throw new Failure(403, "Solo el vendedor puede cambiar sus fotos.");
    }
    cloudSettings();
    const scope = { p_owner: owner, p_product: product };
    if (action === "delete") {
      const id = query.get("image") ?? "";
      if (!uuid.test(id)) throw new Failure(422, "Imagen inválida.");
      const publicId = await admin("rpc/detach_product_media", "POST", {
        ...scope,
        p_image: id,
      });
      if (publicId) await destroy(id, publicId);
      return json({ deleted: true });
    }
    const slot = query.get("slot") ?? "";
    if (!/^[012]$/.test(slot)) {
      throw new Failure(422, "Posición de foto inválida.");
    }
    if (Number(request.headers.get("content-length")) > MAX_BYTES) {
      throw new Failure(413, "La imagen supera los 5 MB.");
    }
    const { bytes, type } = await readImage(request);
    const job = await admin("rpc/reserve_product_media", "POST", {
      ...scope,
      p_slot: Number(slot),
      p_digest: await hexDigest(bytes),
    });
    if (job.image) return json(job.image);
    try {
      const asset = await cloud("upload", {
        public_id: job.public_id,
        overwrite: "false",
        allowed_formats: "jpg,jpeg,png,webp",
      }, new Blob([bytes], { type: "image/" + type }));
      const format = asset.format;
      const expectedUrl = "https://res.cloudinary.com/" +
        cloudSettings().cloudName + "/image/upload/v" + asset.version +
        "/" + job.public_id + "." + format;
      if (
        asset.public_id !== job.public_id || asset.resource_type !== "image" ||
        asset.type !== "upload" ||
        !["jpeg", "jpg", "png", "webp"].includes(format) ||
        !Number.isSafeInteger(asset.version) ||
        !Number.isSafeInteger(asset.bytes) || asset.bytes <= 0 ||
        asset.bytes > MAX_BYTES || asset.secure_url !== expectedUrl
      ) {
        throw new Failure(422, "Cloudinary devolvió una imagen incompatible.");
      }
      return json(
        await admin("rpc/confirm_product_media", "POST", {
          ...scope,
          p_job: job.id,
          p_url: expectedUrl,
        }),
      );
    } catch (error) {
      // If confirmation committed but its response was lost, this conditional
      // update cannot mark an attached asset for deletion.
      await admin(
        "product_media_jobs?id=eq." + job.id + "&stage=eq.uploading",
        "PATCH",
        {
          stage: "garbage",
          due_at: new Date(Date.now() + 7200000).toISOString(),
        },
      ).catch(() => {});
      throw error;
    }
  }
  try {
    return await processAction();
  } catch (error) {
    return error instanceof Failure
      ? json({ error: error.message }, error.status)
      : json({ error: "El servicio de imágenes no está disponible." }, 503);
  }
}
