FROM --platform=linux/amd64 node:latest

WORKDIR /app

ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src
COPY --chmod=755 bin ./bin

USER node

EXPOSE 3000

CMD ["node", "src/000.js"]
