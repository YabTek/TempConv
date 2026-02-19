@echo off
REM Batch script to generate Dart code from proto files for Windows

echo Generating Dart code from proto files...

REM Create generated directory if it doesn't exist
if not exist "lib\generated" mkdir lib\generated

REM Generate Dart code
protoc --proto_path=..\proto ^
    --dart_out=grpc:lib\generated ^
    ..\proto\temperature.proto

if %errorlevel% equ 0 (
    echo Dart proto files generated successfully!
) else (
    echo Failed to generate proto files
    echo Make sure protoc and Dart plugin are installed:
    echo   flutter pub global activate protoc_plugin
    echo   Add to PATH: %%USERPROFILE%%\AppData\Local\Pub\Cache\bin
)

pause
