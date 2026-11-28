# Endpoints de Huellitas

Base URL local: `http://localhost:3000/api`

## Salud
- `GET /health`

## Autenticación
- `POST /auth/registro` — `{ "nombre", "correo", "password" }`
- `POST /auth/login` — `{ "correo", "password" }`

## Mascotas
- `GET /mascotas`
- `GET /mascotas/:id`
- `POST /mascotas` — requiere token de administrador
- `PUT /mascotas/:id` — requiere token de administrador
- `DELETE /mascotas/:id` — requiere token de administrador

Ejemplo de creación:
```json
{
  "nombre": "Max",
  "categoria_id": 1,
  "raza": "Labrador",
  "edad": 2,
  "sexo": "Macho",
  "descripcion": "Perro amigable",
  "imagen_url": "https://ejemplo.com/max.jpg",
  "estado": "Disponible"
}
```

## Solicitudes
- `GET /solicitudes` — requiere token; admin ve todas y adoptante solo las propias.
- `POST /solicitudes` — `{ "mascota_id": 1, "motivo": "..." }`
- `PATCH /solicitudes/:id/estado` — admin; `{ "estado": "Aprobada" }`

## Favoritos
- `GET /favoritos` — requiere token
- `POST /favoritos` — `{ "mascota_id": 1 }`
- `DELETE /favoritos/:mascotaId` — requiere token
