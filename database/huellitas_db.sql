CREATE DATABASE IF NOT EXISTS huellitas_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE huellitas_db;

CREATE TABLE IF NOT EXISTS usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  correo VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  telefono VARCHAR(25),
  direccion VARCHAR(255),
  rol ENUM('adoptante','admin') NOT NULL DEFAULT 'adoptante',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categorias (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS mascotas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  categoria_id INT NOT NULL,
  raza VARCHAR(100),
  edad INT DEFAULT 0,
  sexo ENUM('Macho','Hembra','No especificado') DEFAULT 'No especificado',
  descripcion TEXT,
  imagen_url TEXT,
  estado ENUM('Disponible','En proceso','Adoptado') DEFAULT 'Disponible',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_mascota_categoria FOREIGN KEY (categoria_id)
    REFERENCES categorias(id)
);

CREATE TABLE IF NOT EXISTS solicitudes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  mascota_id INT NOT NULL,
  motivo TEXT NOT NULL,
  estado ENUM('Pendiente','Aprobada','Rechazada') DEFAULT 'Pendiente',
  fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_solicitud_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_solicitud_mascota FOREIGN KEY (mascota_id)
    REFERENCES mascotas(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS favoritos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  mascota_id INT NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_favorito (usuario_id, mascota_id),
  CONSTRAINT fk_favorito_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_favorito_mascota FOREIGN KEY (mascota_id)
    REFERENCES mascotas(id) ON DELETE CASCADE
);

INSERT IGNORE INTO categorias (id, nombre) VALUES
(1, 'Perro'), (2, 'Gato');

INSERT INTO mascotas
(nombre, categoria_id, raza, edad, sexo, descripcion, imagen_url, estado)
SELECT 'Max', 1, 'Labrador', 2, 'Macho',
       'Cariñoso, juguetón y busca una familia responsable.',
       'https://images.unsplash.com/photo-1552053831-71594a27632d?w=800',
       'Disponible'
WHERE NOT EXISTS (SELECT 1 FROM mascotas WHERE nombre = 'Max');

INSERT INTO mascotas
(nombre, categoria_id, raza, edad, sexo, descripcion, imagen_url, estado)
SELECT 'Luna', 2, 'Mestiza', 1, 'Hembra',
       'Tranquila y sociable. Le encanta descansar y jugar.',
       'https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=800',
       'Disponible'
WHERE NOT EXISTS (SELECT 1 FROM mascotas WHERE nombre = 'Luna');
