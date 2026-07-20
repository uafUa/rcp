param(
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Debug"
)

$ErrorActionPreference = "Stop"
$androidRoot = $PSScriptRoot
$repoRoot = (Resolve-Path (Join-Path $androidRoot "..\..\..")).Path
$release = $Configuration -eq "Release"
$profile = if ($release) { "release" } else { "debug" }
$gradleTask = if ($release) { "assembleRelease" } else { "assembleDebug" }

if ($release) {
    $requiredSigningVariables = @(
        "RECIPE_ANDROID_KEYSTORE_PATH",
        "RECIPE_ANDROID_KEYSTORE_PASSWORD",
        "RECIPE_ANDROID_KEY_ALIAS",
        "RECIPE_ANDROID_KEY_PASSWORD"
    )
    foreach ($variable in $requiredSigningVariables) {
        if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($variable))) {
            throw "Release signing requires the $variable environment variable."
        }
    }
    if (-not (Test-Path -LiteralPath $env:RECIPE_ANDROID_KEYSTORE_PATH -PathType Leaf)) {
        throw "Android release keystore was not found at $env:RECIPE_ANDROID_KEYSTORE_PATH"
    }
}

if (-not $env:ANDROID_NDK_ROOT) {
    $env:ANDROID_NDK_ROOT = "C:\Android\Sdk\ndk\28.2.13676358"
}

Push-Location $repoRoot
try {
    $cargoArguments = @("apk", "build", "-p", "client", "--lib")
    if ($release) {
        $cargoArguments += "--release"
    }
    & cargo @cargoArguments
    if ($LASTEXITCODE -ne 0) {
        throw "The Rust Android library build failed."
    }

    $library = Join-Path $repoRoot "target\aarch64-linux-android\$profile\librecipe_client_lib.so"
    $jniDirectory = Join-Path $androidRoot "app\src\main\jniLibs\arm64-v8a"
    $stagedLibrary = Join-Path $jniDirectory "librecipe_client_lib.so"
    New-Item -ItemType Directory -Force -Path $jniDirectory | Out-Null
    Copy-Item -LiteralPath $library -Destination $stagedLibrary -Force

    # AGP cannot strip this Rust cdylib reliably, so remove DWARF sections before packaging.
    $stripTool = Join-Path $env:ANDROID_NDK_ROOT "toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-strip.exe"
    if (-not (Test-Path -LiteralPath $stripTool)) {
        throw "Android NDK strip tool was not found at $stripTool"
    }
    & $stripTool --strip-debug $stagedLibrary
    if ($LASTEXITCODE -ne 0) {
        throw "The staged Rust Android library could not be stripped."
    }
}
finally {
    Pop-Location
}

Push-Location $androidRoot
try {
    & .\gradlew.bat $gradleTask
    if ($LASTEXITCODE -ne 0) {
        throw "The Android host build failed."
    }
}
finally {
    Pop-Location
}
