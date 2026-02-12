@echo off
set PATH=C:\flutter\bin;C:\Users\uaf\AppData\Local\Pub\Cache\bin;%PATH%
echo Generating Dart gRPC stubs...
protoc --dart_out=grpc:D:\DatWork\uaf\2026\rcp\claude\flutter_client\lib\generated -ID:\DatWork\uaf\2026\rcp\claude\shared\proto recipe.proto
if %errorlevel% equ 0 (
    echo SUCCESS
    dir D:\DatWork\uaf\2026\rcp\claude\flutter_client\lib\generated\
) else (
    echo FAILED with error %errorlevel%
)
