# Build stage
FROM golang:1.23-alpine AS builder

WORKDIR /app

# Install protoc
RUN apk add --no-cache protobuf-dev git

# Install Go protobuf plugins (use compatible versions)
RUN go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.32.0
RUN go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.3.0

# Copy go mod files
COPY backend/go.mod backend/go.sum* ./
RUN go mod download || true

# Copy proto files from project root
COPY proto/ /app/proto/

# Generate proto code
RUN protoc --go_out=. --go_opt=paths=source_relative \
    --go-grpc_out=. --go-grpc_opt=paths=source_relative \
    proto/temperature.proto

# Copy backend source code
COPY backend/ .

# Tidy up dependencies after proto generation
RUN go mod tidy

# Build the application
RUN CGO_ENABLED=0 GOOS=linux go build -o /server main.go

# Runtime stage
FROM alpine:latest

WORKDIR /root/

# Copy the binary from builder
COPY --from=builder /server .

# Expose the gRPC port
EXPOSE 50051

CMD ["./server"]
