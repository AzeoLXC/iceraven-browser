#!/usr/bin/env bash
# Install the Android SDK and all the parts Gradle doesn't figure out to install itself
set -euo pipefail

sdk_root="${ANDROID_SDK_ROOT:-$HOME/android-sdk/android-sdk-linux}"
cmdline_tools_version="11076708"
sdkmanager="$sdk_root/cmdline-tools/tools/bin/sdkmanager"

mkdir -p "$sdk_root/licenses"
cat > "$sdk_root/licenses/android-sdk-license" <<'EOF'
8933bad161af4178b1185d1a37fbf41ea5269c55
d56f5187479451eabf01fb78af6dfcb131a6481e
24333f8a63b6825ea9c5514f83c2829b004d1fee
85435445a95c234340d05367a999a69d7b46701c
EOF

if [ ! -x "$sdkmanager" ]; then
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' EXIT
    archive="commandlinetools-linux-${cmdline_tools_version}_latest.zip"
    # Pin the archive instead of scraping the Studio download page, whose
    # markup no longer exposes the direct link to a plain curl request.
    curl -fsSL "https://dl.google.com/android/repository/${archive}" -o "$tmp_dir/$archive"
    unzip -q "$tmp_dir/$archive" -d "$tmp_dir"
    mkdir -p "$sdk_root/cmdline-tools"
    rm -rf "$sdk_root/cmdline-tools/tools"
    mv "$tmp_dir/cmdline-tools" "$sdk_root/cmdline-tools/tools"
fi

# Install the weirdly missing NDK
"$sdkmanager" --sdk_root="$sdk_root" "ndk;30.0.16248370"

# Point the build at the tools
touch local.properties
sed -i '/^sdk\.dir=/d' local.properties
echo "sdk.dir=${sdk_root}" >> local.properties
