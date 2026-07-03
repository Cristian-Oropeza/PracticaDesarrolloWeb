# ============================================================
# Etapa 1: Compilacion de la aplicacion (Builder)
# ============================================================
FROM node:20-alpine AS builder

WORKDIR /app

# Copiamos primero los manifiestos para aprovechar la cache de Docker
COPY package*.json ./
RUN npm ci

# Copiamos el resto del codigo fuente y compilamos para produccion
COPY . .
RUN npm run build

# ============================================================
# Etapa 2: Servidor de produccion seguro (Nginx sin privilegios de root)
# ============================================================
FROM nginxinc/nginx-unprivileged:1.27-alpine AS production

# Configuracion propia de Nginx (soporta rutas de SPA)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Solo copiamos el resultado del build, nunca el codigo fuente
COPY --from=builder /app/dist /usr/share/nginx/html

# La imagen nginx-unprivileged ya corre como el usuario "nginx" (UID 101,
# sin privilegios de root) y escucha en el puerto 8080 en vez del 80.
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
