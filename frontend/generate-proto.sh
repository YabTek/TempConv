#!/bin/bash

# Script to generate Dart code from proto files

mkdir -p lib/generated

protoc --proto_path=../proto \
    --dart_out=grpc:lib/generated \
    ../proto/temperature.proto

echo "Dart proto files generated successfully!"
