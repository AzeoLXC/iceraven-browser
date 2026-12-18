# Iceraven Browser

Android web browser based on Mozilla Firefox for Android (Fenix), GeckoView, and
Mozilla Android Components. This repository is the `AzeoLXC/iceraven-browser`
fork of Iceraven; development happens on the `iceraven` branch.

Iceraven is not an official Mozilla product and is not provided, endorsed,
vetted, approved, or secured by Mozilla. There are no warranties or guarantees
of security, updates, or stability.

## Upstream and version

- Upstream Iceraven: `fork-maintainers/iceraven-browser`, branch `iceraven`.
  The CI workflow syncs from that repository (see below).
- `version.txt` currently records the Firefox/Fenix base version as `162.0`.
  This value changes as upstream syncs land; check the file for the current
  base version.
- `android-components` is a Git submodule pointing at the
  `akliuxingyuan/android-components` fork (see `.gitmodules`), so clone with
  `--recursive` or initialize submodules before building.
- The `forkRelease` build type uses application ID
  `io.github.forkmaintainers.iceraven` (`app/build.gradle`).

## Fork changes visible in this repository

- A custom AMO add-on collection is configured for the `forkDebug` and
  `forkRelease` build types in `app/build.gradle`
  (`AMO_COLLECTION_USER` / `AMO_COLLECTION_NAME`), so the add-on list offered
  by the browser differs from stock Firefox for Android. Whether a given
  add-on works depends on the underlying Android Components support.
- Brave and Startpage search plugins are added to Android Components by
  `automation/iceraven/patch_android_components.sh` from
  `automation/iceraven/assets/`.
- Android Components patches in `automation/iceraven/patches/` adjust the
  browser toolbar menu button layout (`toolbar.patch`) and make recent
  (frecent) top sites opt-in via a `showTopRecentSites` flag that defaults to
  off (`top_sites_no_most_visted_sites.patch`).
- CI rewrites user-visible strings from "Firefox" to "Iceraven" before
  compiling (`.github/workflows/build.yml`).

## Repository automation layout

- `.github/workflows/build.yml` — the only GitHub Actions workflow in this
  repository: upstream sync check, `forkRelease` build, APK signing,
  packaging, and GitHub Release publishing.
- `automation/iceraven/install-sdk.sh` — installs the Android command-line
  tools (pinned archive `11076708`) and NDK `30.0.16248370`, accepts SDK
  licenses, and writes `sdk.dir` to `local.properties`.
- `automation/iceraven/patch_android_components.sh` — applies the search
  plugin, path, and patch changes described above to the
  `android-components` submodule, generates crash reporter sources, and
  downloads `effective_tld_names.dat` for the Firefox release tag matching
  `version.txt`. It modifies the submodule working tree and needs network
  access, `python`, and `wget`.
- `automation/iceraven/setup_venv.sh` — creates `venv/` and installs
  `glean_parser~=22.1` into it.
- `automation/iceraven/assets/` — search plugin XML files and the search
  engine list copied into Android Components.
- `automation/iceraven/patches/` — patches applied to Android Components.
- `automation/iceraven/toolkit/crashreporter/` — generator and inputs for
  crash reporter annotation sources.
- `automation/taskcluster/` — a coverage report upload script inherited from
  upstream; it is not used by the GitHub Actions workflow.

## CI and releases

`.github/workflows/build.yml` ("Build & Release Iceraven") is configured to
run on a weekly schedule (Sundays 00:00 UTC), on manual dispatch, and on
pushes to the `iceraven` branch that do not only touch the workflow file or
this README.

The workflow has two jobs:

1. **Upstream & Sync Check** — fetches `fork-maintainers/iceraven-browser`
   branch `iceraven`. On scheduled runs, if upstream has new commits, it
   merges them into this repository's `iceraven` branch and pushes the
   result, without a review step. Push and manual runs always build; scheduled runs build only when
   upstream changed (or `force_build` is set on a manual run). The release
   tag is derived as `v<version.txt>-<YYYYMMDD_HHMM>` in the `Asia/Jakarta`
   timezone.
2. **Compile & Release APK** — checks out the repository with submodules,
   sets up Temurin JDK 17, runs `install-sdk.sh`,
   `patch_android_components.sh`, and `setup_venv.sh`, rewrites branding
   strings, then compiles with:

   ```sh
   ./gradlew app:assembleForkRelease -PversionName=<release_tag> --stacktrace --no-daemon
   ```

   The resulting APKs are signed in a separate step by the third-party
   `akliuxingyuan/sign-android-release` action using repository secrets, packaged as `Iceraven-<tag>-<abi>.apk` for `arm64-v8a`,
   `armeabi-v7a`, and `x86_64`, and published as a GitHub Release with the
   `gh` CLI.

This describes what the workflow is configured to do; it is not a claim that
any particular run has succeeded or that a release for a given version
exists. Check the Actions and Releases pages of this repository for actual
runs and artifacts.

## Building locally

Prerequisites: Git, JDK 17 (CI uses Temurin 17), Python with `venv`, `wget`,
`unzip`, `curl`, and network access for the SDK, submodule, Python package,
and public suffix list downloads.

```sh
git clone --recursive --branch iceraven https://github.com/AzeoLXC/iceraven-browser.git
cd iceraven-browser

# Install the Android SDK/NDK and point local.properties at it.
# Honors ANDROID_SDK_ROOT; defaults to ~/android-sdk/android-sdk-linux.
./automation/iceraven/install-sdk.sh

# Patch the android-components submodule and fetch build inputs.
./automation/iceraven/patch_android_components.sh

# Create the Python venv with glean_parser.
./automation/iceraven/setup_venv.sh

# Compile the forkRelease APKs.
./gradlew app:assembleForkRelease -PversionName="$(cat version.txt)" --stacktrace --no-daemon
```

Notes:

- The patch script edits files inside the `android-components` submodule and
  `gradle/libs.versions.toml`; expect a dirty working tree after running it,
  and do not commit those generated changes. It is not idempotent: run it
  once on a clean tree, as CI does.
- Gradle does not sign `forkRelease` APKs in this repository: the debug
  signing fallback in `app/build.gradle` is commented out, and CI signs in a
  separate step with repository secrets. Locally built APKs are unsigned and
  must be signed with your own key before Android will install them.
- The workflow reads built APKs from
  `gradle/build/app/outputs/apk/forkRelease/`, one per ABI split
  (`armeabi-v7a`, `arm64-v8a`, `x86_64`, per the splits config in
  `app/build.gradle`).

## Installing a release APK

If a GitHub Release with APK assets is available on this repository, pick
the APK matching your device ABI: `arm64-v8a` for most current 64-bit
phones and tablets, `armeabi-v7a` for older 32-bit ARM devices, and
`x86_64` for x86_64 Android systems. Installing requires allowing installs
from the app you open the APK with, as with any sideloaded APK. Because
release APKs are signed with a key configured in this repository's CI
secrets, they will not install as an update over Firefox or over Iceraven
builds signed with a different key.

## License and attribution

This Source Code Form is subject to the terms of the Mozilla Public
License, v. 2.0. If a copy of the MPL was not distributed with this
file, You can obtain one at http://mozilla.org/MPL/2.0/

The MPL-2.0 header is carried in source files across the tree (template:
`config/license.template`); there is no top-level `LICENSE` or `NOTICE`
file in this repository.

Iceraven exists because of the work of the Mozilla community on Firefox for
Android, GeckoView, and Android Components, and of the upstream Iceraven
maintainers at `fork-maintainers/iceraven-browser`. Firefox and Mozilla are
trademarks of the Mozilla Foundation; this fork is not affiliated with or
endorsed by Mozilla.
