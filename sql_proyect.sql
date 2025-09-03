-- =====================================
-- SIRS (CODEXFINITY) - Esquema 3FN
-- MariaDB 10.4.32 (XAMPP)
-- Charset: utf8mb4 / Collation: utf8mb4_spanish_ci
-- =====================================

SET NAMES utf8mb4; -- Codificación para tildes/ñ
SET time_zone = '-05:00'; -- Zona horaria de sesión

CREATE DATABASE IF NOT EXISTS fitness_db
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_spanish_ci;

USE fitness_db;

SET SESSION sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- ================================
-- TABLA: roles
-- ================================
CREATE TABLE IF NOT EXISTS roles (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_roles_nombre UNIQUE (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ================================
-- TABLA: usuarios
-- ================================
CREATE TABLE IF NOT EXISTS usuarios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL,
  hash_password VARBINARY(255) NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  apellido VARCHAR(100) NOT NULL,
  genero ENUM('M','F','O') NULL,
  fecha_nacimiento DATE NULL,
  altura_cm SMALLINT UNSIGNED NULL,
  peso_kg DECIMAL(5,2) NULL,
  telefono VARCHAR(30) NULL,
  estado ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_usuarios_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_usuarios_estado ON usuarios (estado);

-- ================================
-- TABLA: usuario_rol (M:N)
-- ================================
CREATE TABLE IF NOT EXISTS usuario_rol (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  rol_id TINYINT UNSIGNED NOT NULL,
  asignado_por VARCHAR(100) NULL,
  asignado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_usuario_rol_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_usuario_rol_rol
    FOREIGN KEY (rol_id) REFERENCES roles(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_usuario_rol UNIQUE (usuario_id, rol_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_usuario_rol_usuario ON usuario_rol (usuario_id);
CREATE INDEX ix_usuario_rol_rol ON usuario_rol (rol_id);

-- ================================
-- TABLA: objetivos
-- ================================
CREATE TABLE IF NOT EXISTS objetivos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  tipo ENUM('perder_peso','ganar_musculo','reducir_estres','mejorar_sueno','otro') NOT NULL,
  descripcion VARCHAR(255) NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_objetivos_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_objetivos_usuario_activo ON objetivos (usuario_id, activo);

-- ================================
-- TABLA: planes
-- ================================
CREATE TABLE IF NOT EXISTS planes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  tipo ENUM('fisico','mental') NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  descripcion TEXT NULL,
  estado ENUM('activo','pausado','finalizado') NOT NULL DEFAULT 'activo',
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_planes_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_planes UNIQUE (usuario_id, tipo, estado, fecha_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_planes_usuario_estado ON planes (usuario_id, estado);

-- ================================
-- TABLA: plan_items
-- ================================
CREATE TABLE IF NOT EXISTS plan_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  plan_id BIGINT UNSIGNED NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  instrucciones TEXT NULL,
  duracion_min SMALLINT UNSIGNED NULL,
  frecuencia_semana TINYINT UNSIGNED NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_plan_items_plan
    FOREIGN KEY (plan_id) REFERENCES planes(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_plan_items_plan ON plan_items (plan_id);

-- ================================
-- TABLA: gimnasios
-- ================================
CREATE TABLE IF NOT EXISTS gimnasios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(150) NOT NULL,
  direccion VARCHAR(180) NOT NULL,
  ciudad VARCHAR(100) NOT NULL,
  lat DECIMAL(9,6) NULL,
  lon DECIMAL(9,6) NULL,
  precio_mensual DECIMAL(10,2) NULL,
  horarios VARCHAR(180) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_gimnasio_nombre_dir UNIQUE (nombre, direccion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_gimnasios_ciudad_precio ON gimnasios (ciudad, precio_mensual);

-- ================================
-- TABLA: gimnasio_servicio
-- ================================
CREATE TABLE IF NOT EXISTS gimnasio_servicio (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  gimnasio_id BIGINT UNSIGNED NOT NULL,
  servicio_nombre VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_gimnasio_servicio_gimnasio
    FOREIGN KEY (gimnasio_id) REFERENCES gimnasios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_gimnasio_servicio UNIQUE (gimnasio_id, servicio_nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_gimnasio_servicio_nombre ON gimnasio_servicio (servicio_nombre);

-- ================================
-- TABLA: progreso
-- ================================
CREATE TABLE IF NOT EXISTS progreso (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  fecha DATE NOT NULL,
  peso_kg DECIMAL(5,2) NULL,
  imc DECIMAL(4,1) NULL,
  calorias_quemadas INT UNSIGNED NULL,
  dias_entrenados_semana TINYINT UNSIGNED NULL,
  nivel_energia TINYINT UNSIGNED NULL,
  estado_animo ENUM('bajo','medio','alto') NULL,
  observaciones VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_progreso_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_progreso_unico UNIQUE (usuario_id, fecha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_progreso_usuario_fecha ON progreso (usuario_id, fecha);

-- ================================
-- TABLA: recomendaciones
-- ================================
CREATE TABLE IF NOT EXISTS recomendaciones (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  tipo ENUM('alimentacion','ejercicio','mental') NOT NULL,
  contenido TEXT NOT NULL,
  fuente VARCHAR(120) NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_recomendaciones_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_recomendaciones_usuario_tipo ON recomendaciones (usuario_id, tipo);

-- ================================
-- TABLA: tests
-- ================================
CREATE TABLE IF NOT EXISTS tests (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(120) NOT NULL,
  descripcion TEXT NULL,
  version VARCHAR(20) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_tests_nombre_version UNIQUE (nombre, version)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ================================
-- TABLA: test_preguntas
-- ================================
CREATE TABLE IF NOT EXISTS test_preguntas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  test_id SMALLINT UNSIGNED NOT NULL,
  texto VARCHAR(255) NOT NULL,
  tipo ENUM('opcion','escala','texto') NOT NULL,
  orden SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_test_preguntas_test
    FOREIGN KEY (test_id) REFERENCES tests(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_test_pregunta UNIQUE (test_id, orden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ================================
-- TABLA: test_respuestas
-- ================================
CREATE TABLE IF NOT EXISTS test_respuestas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  pregunta_id BIGINT UNSIGNED NOT NULL,
  opcion_texto VARCHAR(180) NOT NULL,
  valor_numerico DECIMAL(6,2) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_test_respuestas_pregunta
    FOREIGN KEY (pregunta_id) REFERENCES test_preguntas(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

-- ================================
-- TABLA: test_aplicaciones
-- ================================
CREATE TABLE IF NOT EXISTS test_aplicaciones (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  test_id SMALLINT UNSIGNED NOT NULL,
  usuario_id BIGINT UNSIGNED NOT NULL,
  fecha_aplicacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  puntaje_total DECIMAL(6,2) NULL,
  interpretacion VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_test_aplicaciones_test
    FOREIGN KEY (test_id) REFERENCES tests(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_test_aplicaciones_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_test_aplicaciones_usuario ON test_aplicaciones (usuario_id, fecha_aplicacion);

-- ================================
-- TABLA: test_aplicacion_respuestas
-- ================================
CREATE TABLE IF NOT EXISTS test_aplicacion_respuestas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  aplicacion_id BIGINT UNSIGNED NOT NULL,
  pregunta_id BIGINT UNSIGNED NOT NULL,
  respuesta_texto VARCHAR(255) NULL,
  valor DECIMAL(6,2) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_tar_aplicacion
    FOREIGN KEY (aplicacion_id) REFERENCES test_aplicaciones(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_tar_pregunta
    FOREIGN KEY (pregunta_id) REFERENCES test_preguntas(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_tar_aplicacion ON test_aplicacion_respuestas (aplicacion_id);
CREATE INDEX ix_tar_pregunta ON test_aplicacion_respuestas (pregunta_id);

-- ================================
-- TABLA: pqrs
-- ================================
CREATE TABLE IF NOT EXISTS pqrs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  tipo ENUM('peticion','queja','reclamo','sugerencia') NOT NULL,
  asunto VARCHAR(120) NOT NULL,
  mensaje TEXT NOT NULL,
  estado ENUM('recibida','en_proceso','resuelta','rechazada') NOT NULL DEFAULT 'recibida',
  respuesta TEXT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_pqrs_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;

CREATE INDEX ix_pqrs_usuario_estado ON pqrs (usuario_id, estado);

-- ================================
-- DATOS FICTICIOS
-- ================================
INSERT INTO roles (nombre, descripcion)
VALUES ('ADMIN', 'Administrador del sistema'),
       ('USUARIO', 'Usuario estándar')
ON DUPLICATE KEY UPDATE descripcion = VALUES(descripcion);

INSERT INTO usuarios (email, hash_password, nombre, apellido, genero, fecha_nacimiento, altura_cm, peso_kg, telefono)
VALUES
('laura@example.com',   UNHEX(MD5(RAND())), 'Laura','Lerma','F','1999-02-10',165,60.5,'3001112222'),
('neiffy@example.com',  UNHEX(MD5(RAND())), 'Neiffy','Marchan','F','1998-07-05',160,55.2,'3003334444'),
('juan@example.com',    UNHEX(MD5(RAND())), 'Juan','Gallo','M','1997-12-01',178,72.8,'3005556666'),
('santiago@example.com',UNHEX(MD5(RAND())), 'Santiago','Sarmiento','M','1998-04-18',180,80.0,'3007778888'),
('edward@example.com',  UNHEX(MD5(RAND())), 'Edward','Padilla','M','1998-06-11',175,74.3,'3009990000')
ON DUPLICATE KEY UPDATE updated_at = CURRENT_TIMESTAMP;
