@echo off
REM Generate Dart code from Protocol Buffers for Windows

echo Generating Dart code from proto files...

REM Make sure you have protoc and protoc-gen-dart installed:
REM 1. Install protoc: https://github.com/protocolbuffers/protobuf/releases
REM 2. Install Dart protoc plugin: dart pub global activate protoc_plugin

REM Set paths
set PROTO_DIR=..\shared\proto
set OUT_DIR=lib\generated

REM Create output directory if it doesn't exist
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"

REM Generate Dart code
protoc --proto_path=%PROTO_DIR% --dart_out=grpc:%OUT_DIR% %PROTO_DIR%\recipe.proto

if %ERRORLEVEL% EQU 0 (
    echo Proto generation completed successfully!
    echo Generated files are in %OUT_DIR%
) else (
    echo Error generating proto files. Make sure protoc and protoc_plugin are installed.
    echo.
    echo Install instructions:
    echo 1. Install protoc from: https://github.com/protocolbuffers/protobuf/releases
    echo 2. Run: dart pub global activate protoc_plugin
    echo 3. Add Dart pub cache bin to PATH
)

pause
