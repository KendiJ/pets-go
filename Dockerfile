
# Stage 1: Build the Go application
FROM golang:1.26-alpine AS builder

WORKDIR /src

# Download dependencies first so Docker can cache this layer
COPY go.mod go.sum ./
RUN go mod download

# Copy the application source
COPY . .

# Build the API binary
RUN CGO_ENABLED=0 go build -trimpath -o /pethub-api ./cmd/api

# Stage 2: Run the application in a small image
FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=builder /pethub-api /pethub-api

USER nonroot:nonroot

EXPOSE 8080

ENTRYPOINT ["/pethub-api"]
