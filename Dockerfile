FROM node:20-alpine AS ui-build

WORKDIR /app/ui
COPY ui/package.json ui/yarn.lock ./
RUN corepack enable && yarn install --frozen-lockfile
COPY ui/ ./
RUN yarn build

FROM golang:1.22-alpine AS go-build

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY cmd ./cmd
COPY internal ./internal
COPY --from=ui-build /app/ui/dist ./ui/dist
RUN CGO_ENABLED=0 GOOS=linux go build -o /app/server ./cmd/server

FROM alpine:3.20

WORKDIR /app
RUN adduser -D app
COPY --from=go-build /app/server /app/server
COPY --from=ui-build /app/ui/dist /app/ui/dist
USER app
ENV PORT=7860
EXPOSE 7860
CMD ["/app/server"]
