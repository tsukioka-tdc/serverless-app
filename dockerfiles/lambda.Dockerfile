ARG VERSION=22

# Build
FROM public.ecr.aws/lambda/nodejs:${VERSION} AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . ./
RUN npm run build

# Running Image
FROM public.ecr.aws/lambda/nodejs:${VERSION}

ENV NODE_ENV=production
WORKDIR /var/task

COPY --from=builder /app/package*.json ./
# for sourcemap
COPY --from=builder /app/src/ ./src/
COPY --from=builder /app/dist/ ./dist/

CMD ["./dist/handler/lambda.handler"]
