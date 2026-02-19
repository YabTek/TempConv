#!/bin/bash

# Script to generate Go code from proto files

mkdir -p proto

protoc --proto_path=../proto \
    --go_out=./proto --go_opt=paths=source_relative \
    --go-grpc_out=./proto --go-grpc_opt=paths=source_relative \
    ../proto/temperature.proto

echo "Proto files generated successfully!"
