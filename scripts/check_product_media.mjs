// Node 22+. Never reads admin credentials or sends an image.
import { createHash } from 'node:crypto';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { createInterface } from 'node:readline/promises';
import { stdin, stdout } from 'node:process';

const file = path => new URL('../' + path, import.meta.url);
const text = async path => (await readFile(file(path), 'utf8')).replace(/^\uFEFF/, '');
const check = (ok, message) => { if (!ok) throw new Error(message); };

async function bundle() {
  const dir = 'supabase/functions/product-media/';
  const handler = await text(dir + 'handler.ts');
  const entry = await text(dir + 'index.ts');
  const server = entry.replace(/^import \{ handleMedia \} from "\.\/handler\.ts";\s*/, '');
  check(server.startsWith('Deno.serve(') && !/^import /m.test(handler + server),
    'Cambió el punto de entrada. Revisa las importaciones.');
  await mkdir(file('.local/product-media-dashboard/'), { recursive: true });
  await writeFile(file('.local/product-media-dashboard/index.ts'), handler.trimEnd() + '\n\n' + server);
  console.log('Listo para el editor de Supabase: .local/product-media-dashboard/index.ts');
}

async function request(url, method, headers = {}) {
  try {
    return await fetch(url, { method, headers, redirect: 'error', signal: AbortSignal.timeout(15000) });
  } catch (error) {
    throw new Error(method + ' sin respuesta. Comprueba la conexión y el dominio. ' +
      (error.cause?.code ?? error.name));
  }
}

async function probe(local) {
  let endpoint = 'http://127.0.0.1:8037/';
  if (!local) {
    const { SUPABASE_URL: url } = JSON.parse(await text('config/defines.local.json'));
    check(/^https:\/\/[a-z0-9]+\.supabase\.co\/?$/.test(url), 'Revisa SUPABASE_URL.');
    endpoint = url.replace(/\/$/, '') + '/functions/v1/product-media';
  }
  const origin = 'http://localhost:7357';
  const headers = ['authorization', 'apikey', 'content-type', 'x-client-info', 'x-region'];
  const pre = await request(endpoint, 'OPTIONS', {
    origin, 'access-control-request-method': 'POST',
    'access-control-request-headers': headers.join(', '),
  });
  console.log('OPTIONS HTTP', pre.status);
  if (pre.status === 404) {
    const body = await pre.json().catch(() => ({}));
    throw new Error(body.code === 'NOT_FOUND'
      ? 'Supabase no encuentra product-media. Revisa el proyecto y despliega con el nombre exacto.'
      : 'Ruta no encontrada. Comprueba la URL y las funciones desplegadas.');
  }
  check(pre.ok, 'El preflight falló. Comprueba el despliegue y la configuración del gateway.');
  const values = name => (pre.headers.get('access-control-allow-' + name) ?? '')
    .toLowerCase().split(',').map(s => s.trim());
  check(['*', origin].includes(pre.headers.get('access-control-allow-origin')) &&
    values('methods').includes('post') && headers.every(h => values('headers').includes(h)),
    'Faltan cabeceras CORS para Flutter Web.');
  const get = await request(endpoint, 'GET');
  console.log('GET HTTP', get.status);
  check(get.status === 405 && (await get.json()).error === 'Usa POST.',
    'El gateway o una versión distinta interceptó GET. Verifica el código y la configuración JWT.');
  // No credentials, no body, no product identifier. Must return before any write.
  const post = await request(endpoint + '?action=upload', 'POST', { origin });
  console.log('POST sin sesión HTTP', post.status);
  check(post.status === 401 && (await post.json()).error === 'Inicia sesión.',
    'No se confirmó el rechazo de acceso del manejador.');
  console.log('Ruta, CORS y rechazo sin sesión correctos. La carga de Cloudinary se prueba aparte.');
}

async function photo() {
  const rl = createInterface({ input: stdin, output: stdout });
  let url;
  try {
    url = (await rl.question('Pega localmente solo la secure_url obtenida en SQL Editor: ')).trim();
  } finally { rl.close(); }
  const id = '[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}';
  const pattern = new RegExp('^https://res\\.cloudinary\\.com/[a-zA-Z0-9_-]+/image/upload/v[0-9]+/campusmarket/' +
    [id, id, id].join('/') + '\\.png$');
  check(pattern.test(url), 'Se requiere la URL original de la prueba PNG de CampusMarket.');
  const original = await readFile(file('web/icons/Icon-192.png'));
  const response = await request(url, 'GET');
  check(response.status === 200 && response.headers.get('content-type')?.split(';')[0] === 'image/png',
    'Cloudinary no entregó un PNG. HTTP ' + response.status);
  const hash = createHash('sha256');
  let size = 0;
  for await (const bytes of response.body) {
    size += bytes.length;
    check(size <= original.length, 'El archivo entregado difiere del original.');
    hash.update(bytes);
  }
  check(hash.digest('hex') === createHash('sha256').update(original).digest('hex'),
    'El SHA-256 de la imagen entregada difiere del original. Revisa posibles transformaciones.');
  console.log('Cloudinary HTTP 200, PNG de ' + size + ' bytes y SHA-256 idéntico al original.');
}

try {
  switch (process.argv[2]) {
    case '--bundle': await bundle(); break;
    case '--local': await probe(true); break;
    case '--photo': await photo(); break;
    case undefined: await probe(false); break;
    default: throw new Error('Opciones permitidas: --bundle, --local, --photo o ninguna.');
  }
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
