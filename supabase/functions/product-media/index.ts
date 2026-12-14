import { handleMedia } from "./handler.ts";

Deno.serve((request) => handleMedia(request, (key) => Deno.env.get(key)));
