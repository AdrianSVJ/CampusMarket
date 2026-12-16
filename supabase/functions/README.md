# Publicar product-media y comprobar una foto real

El nombre invocado por Flutter es **product-media**. Si OPTIONS y GET devuelven 404 con código NOT_FOUND y mensaje «Requested function was not found», la solicitud se detuvo antes de ejecutar el código. Un 404 durante POST que indique que la publicación ya no existe es otro caso. No cambies la configuración de Cloudinary para corregir una ruta ausente.

## 1. Identificar el proyecto y revisar la base

1. En [Supabase](https://supabase.com/dashboard) abre el proyecto existente. Compara el host de Project URL con SUPABASE_URL en config/defines.local.json. Mantén los valores en tu equipo. Si no aparece, entra con la cuenta correcta o solicita acceso al responsable. Un 403 de la CLI al listar funciones indica falta de permisos de gestión. La clave publicable de Flutter no da esos permisos.
2. En SQL Editor pega y ejecuta [check_product_media.sql](../check_product_media.sql). Es una consulta de solo lectura. Espera **8 filas con ok = true**. Comprueba la presencia de dos columnas, la cola, RLS, el disparador y los permisos de cuatro funciones SQL. Es un control previo, no una comprobación de todas las políticas.
3. Si alguna comprobación falla, revisa el historial y las definiciones con el administrador según [Instalación](../../docs/instalacion.md#backend-del-proyecto-existente). La migración [20261210000000_product_media.sql](../migrations/20261210000000_product_media.sql) requiere las dos anteriores. Aplicar únicamente lo que realmente falte, en orden, con autorización y respaldo. Revisar también la validación de categoría del 14/12 para el flujo de publicación. No ejecutar las suites de supabase/tests en el proyecto alojado.

## 2. Secretos del servidor

En la consola de Cloudinary, selecciona el entorno del proyecto y abre **Settings → API Keys**. En Supabase abre **Edge Functions → Secrets**. Comprueba los nombres existentes antes de añadir valores. Los tres de Cloudinary deben corresponder al mismo entorno y la clave y el secreto deben formar pareja.

| Nombre | Valor que configura el responsable |
| --- | --- |
| CLOUDINARY_CLOUD_NAME | Cloud name del entorno, sin URL. |
| CLOUDINARY_API_KEY | API Key de Cloudinary con permiso para cargar y eliminar fotos. |
| CLOUDINARY_API_SECRET | API Secret de esa misma clave. |
| PRODUCT_MEDIA_CLEANUP_TOKEN | Token independiente para limpieza. Conservar el existente si ya está configurado o generar 32 bytes aleatorios con el gestor de contraseñas. Usar el mismo en Vault al programar la limpieza. |

No copiar secretos en el código, en Flutter, en capturas, en Trello ni en mensajes. No crear manualmente variables SUPABASE_ reservadas. La función utiliza las claves que inyecta Supabase. No hace falta habilitar cargas anónimas en Cloudinary. [Secretos de Edge Functions](https://supabase.com/docs/guides/functions/secrets) y [firma de Cloudinary](https://cloudinary.com/documentation/authentication_signatures).

## 3. Elegir una vía de despliegue

**Desde el panel** resulta práctico si la CLI está conectada a otra cuenta. Desde la raíz en CMD, con Node 22 o posterior, genera una copia de un solo archivo con el manejador y el arranque incluidos. No incorpora secretos.

```bat
node scripts/check_product_media.mjs --bundle
notepad .local\product-media-dashboard\index.ts
```

En Edge Functions selecciona **Deploy a new function → Via Editor**. Usa el nombre exacto **product-media**, sustituye todo el contenido de index.ts por la copia generada y despliega. Si ya existe, comprueba el proyecto y guarda la versión anterior antes de actualizarla con autorización. No pegues solo el index.ts corto del repositorio, pues importa handler.ts. Regenera la copia si cambia el código. [Editor de Supabase](https://supabase.com/docs/guides/functions/quickstart-dashboard).

En la configuración de **esta función solamente**, desactiva la verificación JWT heredada del gateway (verify_jwt = false) para usar la validación del propio manejador. Mantén el código completo que valida la sesión con Auth, consulta la propiedad bajo RLS y exige un token independiente para cleanup. No desactives RLS ni la verificación de usuarios de la aplicación. [Configuración por función](https://supabase.com/docs/guides/functions/function-configuration).

**Alternativa por CLI** si la persona que despliega ya tiene acceso. Verificar que el proyecto correcto aparece en la lista y que las ocho comprobaciones SQL son positivas. Si hay 403, detenerse y usar el panel autorizado. Los secretos del paso anterior deben estar configurados. Solo el último comando de este bloque publica código, limitado a product-media. No requiere Docker.

```bat
set "SB=.local\media-tools\node_modules\.bin\supabase.cmd"
if not exist "%SB%" npm install --prefix .local\media-tools --no-audit --no-fund supabase@2.122.1 deno@2.9.9
"%SB%" projects list
set /p PROJECT_REF=Referencia del proyecto comprobada en el panel:
"%SB%" functions list --project-ref %PROJECT_REF%
"%SB%" functions deploy product-media --project-ref %PROJECT_REF% --use-api --no-verify-jwt
```

## 4. Verificar el endpoint desde CMD

```bat
node scripts/check_product_media.mjs
```

El comando solo consulta la URL configurada. No envía archivos ni credenciales. Comprueba **OPTIONS 200** con CORS, **GET 405** con el mensaje del manejador y **POST 401** por falta de sesión. Si la respuesta es 401 antes de llegar al manejador, comprobar la configuración del gateway. Si hay error de arranque, revisar los registros y que el archivo incluya handleMedia y Deno.serve. [Códigos de estado](https://supabase.com/docs/guides/functions/status-codes).

## 5. Comprobar una carga real sin compartir credenciales

Usar un entorno y una cuenta de ensayo autorizados. Este paso publica temporalmente un artículo visible con un número consentido y un punto público. Usar únicamente datos permitidos para la prueba. Si no se puede publicar un artículo de ensayo, esperar la autorización correspondiente.

1. Inicia Flutter Web con `flutter run -d edge --web-port=7357 --dart-define-from-file=config/defines.local.json`. Inicia sesión como vendedor de ensayo y completa el perfil.
2. Crea un producto con título exacto **Prueba de foto CampusMarket**. Completa los demás campos y selecciona como única imagen el archivo original `web\icons\Icon-192.png` de este repositorio. Pulsa Publicar una vez. Si ya hay un borrador de este ensayo, compruébalo en Mis publicaciones antes de crear otro.
3. En la hora siguiente ejecuta [verify_product_photo.sql](../verify_product_photo.sql) en SQL Editor. Comprueba fecha, estado **available** y etapa **attached**. La consulta exige coincidencia de propietario, producto, foto, posición, identificador de Cloudinary y SHA-256 del archivo recibido. Si no devuelve una fila, comprueba el título, la imagen, el tiempo y los registros de la función.
4. En CMD ejecuta el comando siguiente. Pega la secure_url de esa fila **solo en la terminal local**. El verificador solo acepta el dominio y la ruta HTTPS previstos sin redirecciones. Descarga la foto en memoria y compara su SHA-256 con el original.

```bat
node scripts/check_product_media.mjs --photo
```

Se espera HTTP 200, image/png y coincidencia exacta. Si existe una transformación automática, revisar el original en Cloudinary y explicar la diferencia antes de certificar la prueba. Verifica además la ficha desde una segunda cuenta autorizada. Conserva fecha, código HTTP y resultado sin publicar la URL, IDs ni datos de cuenta.

5. Al terminar, desactiva el artículo propio de ensayo. Solo si tienes autorización para borrar ese activo de prueba, retira su foto y confirma en Cloudinary y en la cola que se completó el borrado. La caché del CDN puede tardar en reflejarlo. Para reintentos configura [limpieza de fotos](../../docs/instalacion.md#limpieza-de-fotos). Nunca invoques cleanup como prueba de conectividad, pues procesa la cola compartida.

## Errores durante la carga autenticada

| HTTP | Qué revisar |
| --- | --- |
| 401 o 403 | Sesión del vendedor, configuración JWT, propietario del anuncio y RLS. |
| 409 | Posición ocupada o carga previa pendiente. Reabrir el borrador antes de reintentar. |
| 413 o 422 | Máximo 5 MiB, JPEG, PNG o WebP, posición 0 a 2 y respuesta compatible del proveedor. |
| 429 | Esperar al menos un minuto antes de otro intento. |
| 502 | Entorno, clave y secreto de Cloudinary, permisos de la clave y estado del proveedor. |
| 503 | Secretos ausentes, migraciones, permisos de las RPC, servicio de Auth o conectividad. Revisar invocación y logs sin copiar secretos. |

## Comprobaciones locales

```bat
.local\media-tools\node_modules\.bin\deno.cmd check supabase/functions/product-media/index.ts
.local\media-tools\node_modules\.bin\deno.cmd test supabase/tests/product_media_edge_test.ts
```

Las pruebas locales sustituyen los servicios externos por respuestas controladas. La verificación alojada requiere los pasos 4 y 5.
