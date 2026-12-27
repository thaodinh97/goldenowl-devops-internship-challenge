FROM node:24-alpine3.25 AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --omit=peer
COPY index.js ./
COPY server ./server
COPY routes ./routes

FROM alpine:3.25
RUN apk upgrade --no-cache && apk add --no-cache libstdc++
COPY --from=build /usr/local/bin/node /usr/local/bin/node
WORKDIR /app
COPY --from=build /app ./
ENV NODE_ENV=production
USER nobody
EXPOSE 3000
CMD ["node", "index.js"]