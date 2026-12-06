
# Build stage
FROM golang:1.26-alpine AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -trimpath -o /pethub-api ./cmd/api

# Runtime stage
FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=builder /pethub-api /pethub-api

USER nonroot:nonroot

EXPOSE 8080

# Application version supplied during the build
ARG APP_VERSION=development
ENV APP_VERSION=${APP_VERSION}

ENTRYPOINT ["/pethub-api"]
