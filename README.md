<<<<<<< HEAD
# Huellitas

Aplicación móvil para facilitar la adopción responsable de perros y gatos.

## Tecnologías
- Flutter / Dart
- Node.js / Express
- MySQL
- Postman

## Estructura
- `app_flutter/`: aplicación móvil.
- `api/`: API REST.
- `database/`: script de creación de base de datos.
- `docs/`: documentación inicial.

## 1. Base de datos
1. Instala e inicia MySQL Server.
2. Abre MySQL Workbench.
3. Ejecuta `database/huellitas_db.sql`.
4. Si tu usuario o contraseña de MySQL son diferentes, modifica `api/.env`.

## 2. API
Requiere Node.js LTS.

```bash
cd api
npm install
```

Copia `.env.example` a `.env` y configura tus credenciales de MySQL.

```bash
npm run dev
```

La API inicia en `http://localhost:3000`.
Prueba `GET http://localhost:3000/api/health`.

## 3. Flutter
Requiere Flutter instalado y Android SDK configurado.

```bash
cd app_flutter
flutter pub get
flutter run
```

En el emulador Android, la API se consulta mediante `http://10.0.2.2:3000/api`.
En Windows/Chrome o en un dispositivo físico, cambia `ApiConfig.baseUrl` en
`lib/config/api_config.dart` por la dirección adecuada de tu equipo.

## Usuarios
El proyecto incluye registro y login básicos. El primer usuario que se registre
tendrá rol `adoptante`. Para asignar el rol `admin` en desarrollo, actualiza
manualmente el campo `rol` de ese usuario en MySQL Workbench.

## Importante
Esta es una base funcional de desarrollo académico, no una versión lista para
producción. Antes de publicar se deben reforzar autenticación, validaciones,
gestión de imágenes, permisos y manejo de secretos.
=======
# Huellitas
>>>>>>> fc594cfbb0256756bbe6c12c53e0a8d27cd0ae72
