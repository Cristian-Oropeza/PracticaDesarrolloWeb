-- Este script se monta en /docker-entrypoint-initdb.d/ y Postgres lo corre
-- automaticamente la primera vez que se crea el volumen (solo una vez).
-- La base de datos "desafio" ya la crea Postgres solo con la variable
-- POSTGRES_DB del docker-compose.yml; aqui solo creamos la tabla y los datos.

CREATE TABLE IF NOT EXISTS usuarios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO usuarios (nombre, email) VALUES
    ('Cristian Oropeza', 'cristian@example.com'),
    ('Juan Francisco Rodriguez', 'juanfr@example.com'),
    ('Usuario de Prueba', 'prueba@example.com');

-- Si en el reto piden crear la base de datos manualmente desde psql
-- (en vez de usar POSTGRES_DB), el comando equivalente es:
-- CREATE DATABASE desafio;
-- \c desafio
-- (y luego correr el CREATE TABLE y los INSERT de arriba)
