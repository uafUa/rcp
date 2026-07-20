@echo off
setlocal
set PATH=C:\flutter\bin;C:\Users\uaf\AppData\Local\Pub\Cache\bin;%PATH%
set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"
set "PROTO_DIR=%REPO_ROOT%\shared\proto"
set "OUT_DIR=%REPO_ROOT%\flutter_client\lib\generated"
echo Generating Dart gRPC stubs...
protoc --dart_out=grpc:%OUT_DIR% -I%PROTO_DIR% %PROTO_DIR%\recipe.proto
if %errorlevel% equ 0 (
    echo SUCCESS
    dir %OUT_DIR%\
) else (
    echo FAILED with error %errorlevel%
)
