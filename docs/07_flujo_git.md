# Flujo Git y GitHub

Cada integrante usa su cuenta y configura su identidad en el repositorio. Se trabaja en ramas cortas, con PR hacia `main` revisado por la otra persona. La tarjeta enlaza el PR o commit y describe qué se puede comprobar.

## Primer envío

Crea primero un repositorio vacío en GitHub. Desde la raíz de CampusMarket, reemplaza los valores de ejemplo y revisa los archivos preparados antes del commit.

```powershell
git init -b main
git config --local user.name "TU NOMBRE"
git config --local user.email "TU CORREO DE GITHUB"
git add .
git status --short
git diff --cached --stat
git commit -m "chore: initialize CampusMarket"
git remote add origin "URL_REAL_DEL_REPOSITORIO"
git push -u origin main
```

`.gitignore` cubre cachés, compilados, configuración local y archivos de firma. `pubspec.lock` y `config/defines.example.json` se versionan. Revisa `git status` y el diff staged antes de subir cambios y comparte exclusivamente los valores publicables necesarios para ejecutar la app.

## Invitar y clonar

En el repositorio personal usa **Settings → Collaborators → Add people**. Selecciona la cuenta del Integrante 2 y envía la invitación. El Integrante 2 la acepta, clona desde la carpeta donde desea guardar el proyecto, configura su identidad local y crea una rama. [Invitar colaboradores en GitHub](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/repository-access-and-collaboration/inviting-collaborators-to-a-personal-repository)

```powershell
git clone "URL_REAL_DEL_REPOSITORIO" CampusMarket
cd CampusMarket
git config --local user.name "NOMBRE DEL INTEGRANTE 2"
git config --local user.email "CORREO DEL INTEGRANTE 2"
git switch -c feat/catalog
flutter pub get
```

## Cambios siguientes

Actualiza `main` con `git pull --ff-only` antes de abrir una nueva rama. Haz commits concretos y verificables en tu rama, publica con `git push -u origin NOMBRE_DE_RAMA` y abre un PR. Describe la tarjeta, los cambios y las pruebas. Tras la revisión, integra y mueve la tarjeta a **Terminado** cuando cumpla el criterio. Si algo impide avanzar, registra el impedimento en **Bloqueado**.
