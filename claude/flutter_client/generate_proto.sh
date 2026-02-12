#!/bin/bash
# Generate Dart code from Protocol Buffers for Linux/Mac

echo "Generating Dart code from proto files..."

# Make sure you have protoc and protoc-gen-dart installed:
# 1. Install protoc: https://github.com/protocolbuffers/protobuf/releases
# 2. Install Dart protoc plugin: dart pub global activate protoc_plugin

# Set paths
PROTO_DIR="../shared/proto"
OUT_DIR="lib/generated"

# Create output directory if it doesn't exist
mkdir -p "$OUT_DIR"

# Generate Dart code
protoc --proto_path="$PROTO_DIR" --dart_out=grpc:"$OUT_DIR" "$PROTO_DIR/recipe.proto"

if [ $? -eq 0 ]; then
    echo "Proto generation completed successfully!"
    echo "Generated files are in $OUT_DIR"
else
    echo "Error generating proto files. Make sure protoc and protoc_plugin are installed."
    echo ""
    echo "Install instructions:"
    echo "1. Install protoc from: https://github.com/protocolbuffers/protobuf/releases"
    echo "2. Run: dart pub global activate protoc_plugin"
    echo "3. Add Dart pub cache bin to PATH"
    exit 1
fi
