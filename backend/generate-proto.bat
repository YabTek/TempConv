@echo off
REM Batch script to generate Go code from proto files for Windows

echo Generating Go code from proto files...

REM Create proto directory if it doesn't exist
if not exist "proto" mkdir proto

REM Generate Go code
protoc --proto_path=..\proto ^
    --go_out=.\proto --go_opt=paths=source_relative ^
    --go-grpc_out=.\proto --go-grpc_opt=paths=source_relative ^
    ..\proto\temperature.proto

if %errorlevel% equ 0 (
    echo Proto files generated successfully!
) else (
    echo Failed to generate proto files
    echo Make sure protoc and Go plugins are installed:
    echo   go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
    echo   go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
)

pause
