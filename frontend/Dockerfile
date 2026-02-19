# Build stage
FROM debian:latest AS build-env

# Install flutter dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    protobuf-compiler \
    && rm -rf /var/lib/apt/lists/*

# Clone Flutter repository
RUN git clone https://github.com/flutter/flutter.git -b stable /usr/local/flutter

# Set flutter path
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Enable flutter web
RUN flutter channel stable
RUN flutter upgrade
RUN flutter config --enable-web

# Set up app directory
WORKDIR /app

# Copy pubspec files
COPY frontend/pubspec.* ./

# Get dependencies
RUN flutter pub get

# Install protoc-gen-dart with compatible version
RUN flutter pub global activate protoc_plugin 21.1.2

ENV PATH="$PATH:/root/.pub-cache/bin"

# Copy proto files and generate
COPY proto /proto
RUN mkdir -p lib/generated
RUN protoc --proto_path=/proto \
    --dart_out=grpc:lib/generated \
    /proto/temperature.proto

# Copy the rest of the application
COPY frontend/ .

# Configure for web if not already
RUN flutter create . --platforms web || true

# Build the web app
RUN flutter build web --release

# Runtime stage - nginx to serve the web app
FROM nginx:alpine

# Copy the build output to nginx html directory
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Copy nginx config
COPY frontend/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
