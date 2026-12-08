FROM --platform=linux/amd64 node:latest

COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:1.1.0 /lambda-adapter /opt/extensions/lambda-adapter

WORKDIR /app

ENV NODE_ENV=production
ENV AWS_LWA_PORT=3000
ENV AWS_LWA_READINESS_CHECK_PROTOCOL=tcp

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src
COPY --chmod=755 bin ./bin

USER node

EXPOSE 3000

CMD ["node", "src/000.js"]
