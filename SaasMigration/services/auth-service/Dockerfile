# Build Stage
FROM node:20-alpine AS build

WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .

# Runtime Stage (Distroless for security)
FROM gcr.io/distroless/nodejs20-debian12
WORKDIR /app
COPY --from=build /app .
USER 1001
CMD ["index.js"]
