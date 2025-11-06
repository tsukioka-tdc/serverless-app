ARG VERSION=22-bookworm-slim

# Build
FROM public.ecr.aws/docker/library/node:${VERSION} AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . ./
RUN npm run build-node

# Running Image
FROM public.ecr.aws/docker/library/node:${VERSION}

ENV NODE_ENV=production
WORKDIR /app

COPY --from=builder /app/package*.json ./
# for sourcemap
COPY --from=builder /app/src/ ./src/
COPY --from=builder /app/dist/ ./dist/

# Add Tini
# See: https://github.com/nodejs/docker-node/blob/main/docs/BestPractices.md#handling-kernel-signals
ENV TINI_VERSION v0.19.0
ADD https://github.com/krallin/tini/releases/download/${TINI_VERSION}/tini /tini
RUN chmod +x /tini
ENTRYPOINT ["/tini", "--"]

# Using Node User
USER 1000

CMD ["node", "./dist/handler/node.js"]
