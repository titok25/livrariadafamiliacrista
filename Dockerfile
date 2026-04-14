# Dockerfile — Livraria Família Cristã
# Build otimizado para Railway

FROM node:20-slim AS base

# Configurar PNPM
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

WORKDIR /app

# --- Estágio de Dependências ---
FROM base AS deps
COPY package.json pnpm-lock.yaml ./
COPY patches/ ./patches/
# Instalação limpa das dependências
RUN pnpm install --frozen-lockfile

# --- Estágio de Build ---
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
# Executa o build (gera a pasta dist)
RUN pnpm run build

# --- Estágio de Produção ---
FROM base AS runner
ENV NODE_ENV=production
ENV PORT=3000

# Copiar apenas o necessário para rodar
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./package.json

EXPOSE 3000

# Health check simples
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/api/health', r => process.exit(r.statusCode === 200 ? 0 : 1)).on('error', () => process.exit(1))"

# Iniciar servidor
# Nota: O script 'start' no package.json aponta para dist/server/index.js
CMD ["pnpm", "start"]
