# Code Relay Challenge - Docker / GitHub Actions

Estructura:

```
CodeRelayChallenge/
  frontend/            <- cascaron de React+Vite (npm create vite)
    Dockerfile         <- Ronda 1 (multi-stage, nginx sin root)
    nginx.conf         <- config de nginx (puerto 8080, fallback SPA)
    .dockerignore
  db/
    init.sql           <- Ronda 1 (tabla usuarios + 3 inserts)
  .github/workflows/
    ci.yml             <- Ronda 2 (workflow completado)
  docker-compose.yml   <- Ronda 1
  .env.example         <- copiar a .env antes de levantar compose
```

## Bugs del Dockerfile original (Ronda 1)

1. Una sola etapa: usa la imagen completa de `node:20` en produccion (pesada e
   insegura, trae herramientas de build innecesarias).
2. `CMD ["npm", "run", "dev"]` levanta el servidor de desarrollo de Vite, no
   un build de produccion servido por Nginx.
3. Corre como root por defecto (no define `USER`, no usa una imagen nginx
   sin privilegios).
4. `EXPOSE 3000` no corresponde a un servidor Nginx de produccion; el propio
   enunciado despues usa `-p 80:8080`, es decir, el puerto real esperado es
   8080.

## Bugs del docker-compose original

1. Sin version fija de Postgres (`image: postgres` sin tag -> puede romper
   en cualquier momento al actualizarse la imagen `latest`).
2. Credenciales quemadas en texto plano (`admin` / `admin123`) directamente
   en el archivo versionado.
3. Sin volumen -> se pierden los datos cada vez que se recrea el contenedor.
4. Sin healthcheck -> el frontend puede arrancar antes de que Postgres este
   listo.
5. El mapeo de puertos del frontend (`3000:3000`) no coincide con el puerto
   real que expone Nginx (8080) una vez corregido el Dockerfile.

## Comandos para probar en tu maquina (Docker Desktop)

```bash
cd CodeRelayChallenge
cp .env.example .env        # y ajustar la password

# Build + run solo el frontend, igual que pide el enunciado
docker build -t desafio:1.0 ./frontend
docker run -d -p 80:8080 --name desafio-seguro desafio:1.0
# abrir http://localhost

# Levantar todo (frontend + Postgres) con compose
docker compose up -d --build

# Verificar la base de datos
docker compose exec db psql -U admin -d desafio -c "SELECT * FROM usuarios;"
```

## Nota sobre la Ronda 2 (workflow)

El enunciado pide que el pipeline "construya el frontend, levante Postgres
como servicio y sin correr las pruebas". El template trae un paso
"Run tests" con un TODO. Se dejo el servicio de Postgres definido (tal como
lo pide el enunciado) pero el paso de tests se comento en vez de
completarse, para respetar el "sin correr las pruebas". Si el instructor
en realidad SI quiere ese paso activo, el host de la base de datos en
`DATABASE_URL` seria `localhost` (los `services` de GitHub Actions se
exponen en la red del runner, no con el nombre del servicio).
