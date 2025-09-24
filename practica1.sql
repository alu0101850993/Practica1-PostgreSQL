-- PRÁCTICA 1 – Conceptos fundamentales de PostgreSQL
-- Asignatura: Administración y diseño de bases de datos
-- Grado en Ingeniería Informática

-- 1. Creación de la base de datos
CREATE DATABASE biblioteca;

-- 2. Creación de usuarios y roles
CREATE USER admin_biblio WITH PASSWORD 'admin123';
CREATE USER usuario_biblio WITH PASSWORD 'lectura123';
CREATE ROLE lectores;
GRANT CONNECT ON DATABASE biblioteca TO lectores;
GRANT USAGE ON SCHEMA public TO lectores;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO lectores;
GRANT lectores TO usuario_biblio;
SELECT rolname FROM pg_roles;
ALTER USER usuario_biblio WITH PASSWORD 'nueva_password';
REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM usuario_biblio;

-- 3. Creación de tablas
CREATE TABLE autores (
    id_autor SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    nacionalidad TEXT
);

CREATE TABLE libros (
    id_libro SERIAL PRIMARY KEY,
    titulo TEXT NOT NULL,
    anio_publicacion INT NOT NULL,
    id_autor INT REFERENCES autores(id_autor)
);

CREATE TABLE prestamos (
    id_prestamo SERIAL PRIMARY KEY,
    id_libro INT REFERENCES libros(id_libro),
    fecha_prestamo DATE NOT NULL,
    fecha_devolucion DATE,
    usuario_prestatario TEXT NOT NULL
);

-- 4. Inserción de datos
INSERT INTO autores (nombre, nacionalidad) VALUES
('Gabriel Garcia Marquez', 'Colombia'),
('Isabel Allende', 'Chile'),
('J. K. Rowling', 'Reino Unido'),
('Haruki Murakami', 'Japon'),
('George Orwell', 'Reino Unido');

INSERT INTO libros (titulo, anio_publicacion, id_autor) VALUES
('Cien anos de soledad', 1967, 1),
('El amor en los tiempos del colera', 1985, 1),
('La casa de los espiritus', 1982, 2),
('Harry Potter y la piedra filosofal', 1997, 3),
('Harry Potter y la camara secreta', 1998, 3),
('Kafka en la orilla', 2002, 4),
('1984', 1949, 5),
('Rebelion en la granja', 1945, 5);

INSERT INTO prestamos (id_libro, fecha_prestamo, fecha_devolucion, usuario_prestatario) VALUES
(1, '2025-01-10', NULL, 'Ana'),
(2, '2025-01-12', '2025-01-20', 'Luis'),
(3, '2025-01-15', NULL, 'Carlos'),
(4, '2025-01-18', '2025-01-25', 'Marta'),
(7, '2025-01-20', NULL, 'Ana');

-- 5. Consultas básicas
SELECT l.titulo, a.nombre AS autor
FROM libros l
JOIN autores a ON l.id_autor = a.id_autor;

SELECT * FROM prestamos WHERE fecha_devolucion IS NULL;

SELECT a.nombre, COUNT(l.id_libro) AS total_libros
FROM autores a
JOIN libros l ON a.id_autor = l.id_autor
GROUP BY a.nombre
HAVING COUNT(l.id_libro) > 1;

-- 6. Consultas con agregación
SELECT COUNT(*) AS total_prestamos FROM prestamos;

SELECT usuario_prestatario, COUNT(*) AS prestamos
FROM prestamos
GROUP BY usuario_prestatario;

-- 7. Modificación de datos
UPDATE prestamos
SET fecha_devolucion = CURRENT_DATE
WHERE id_prestamo = 1;

DELETE FROM libros WHERE id_libro = 8;

-- 8. Creación de vistas
CREATE VIEW vista_libros_prestados AS
SELECT l.titulo, a.nombre AS autor, p.usuario_prestatario
FROM prestamos p
JOIN libros l ON p.id_libro = l.id_libro
JOIN autores a ON l.id_autor = a.id_autor;

GRANT SELECT ON vista_libros_prestados TO usuario_biblio;

-- 9. Funciones y consultas avanzadas
CREATE OR REPLACE FUNCTION libros_por_autor(autor_nombre VARCHAR)
RETURNS TABLE (titulo TEXT) AS $$
BEGIN
    RETURN QUERY
    SELECT l.titulo
    FROM libros l
    JOIN autores a ON l.id_autor = a.id_autor
    WHERE a.nombre ILIKE autor_nombre;
END;
$$ LANGUAGE plpgsql;

SELECT l.titulo, COUNT(p.id_prestamo) AS veces_prestado
FROM prestamos p
JOIN libros l ON p.id_libro = l.id_libro
GROUP BY l.titulo
ORDER BY veces_prestado DESC
LIMIT 3;

