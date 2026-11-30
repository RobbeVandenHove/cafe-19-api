FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build


FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci

COPY --from=builder /app/src ./src
COPY --from=builder /app/mikro-orm.config.ts ./mikro-orm.config.ts
COPY --from=builder /app/tsconfig.json ./tsconfig.json
COPY --from=builder /app/seeder ./seeder

EXPOSE 3000

CMD ["sh", "-c", "ls -la /app/seeder && cat /app/seeder/DatabaseSeeder.ts && npm run m:g:c && npm run m:g:u && npm run seed && npm run build && npm start"]