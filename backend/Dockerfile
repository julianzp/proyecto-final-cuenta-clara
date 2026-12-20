FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER node
# Crea las tablas y los datos de prueba (si no existen) y arranca la API.
CMD ["sh", "-c", "node scripts/preparar_db.js && node src/servidor.js"]
