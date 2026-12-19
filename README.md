# Iceraven Browser

Iceraven is an Android web browser based on Mozilla Firefox for Android.
It keeps the familiar Firefox feel, but opens the door to a wider choice
of add-ons and a few extra search options that stock Firefox for Android
doesn't offer.

This repository is the `AzeoLXC` fork of Iceraven. If you're just here to
use the browser, grab an APK from
[Releases](https://github.com/AzeoLXC/iceraven-browser/releases) and skip
straight to [Download](#download).

> [!NOTE]
> Iceraven is not an official Mozilla product. It isn't provided,
> endorsed, or secured by Mozilla, and it comes with no guarantees about
> security, updates, or stability. Use it because you like it, not
> because anyone promised you anything.

## Why Iceraven?

- **More add-ons to choose from.** Iceraven uses its own add-on
  collection, so the list you can install from is wider than the one in
  stock Firefox for Android.
- **Extra search engines.** Brave and Startpage are available as search
  options, alongside the usual choices.
- **A calmer home screen.** Recent top sites stay out of your way
  unless you turn them on.
- **Current Firefox base.** Builds currently track Firefox `162.0`.
  The release tag always shows the base version, so check there for the
  latest.

Not every desktop Firefox add-on will work on Android, and add-on
availability can change over time. If one you rely on is missing, that's
usually an add-on support issue rather than a browser bug.

## Download

Grab the latest build from
[Releases](https://github.com/AzeoLXC/iceraven-browser/releases), then
pick the APK that matches your device:

- **`arm64-v8a`** for most phones and tablets made in the last several
  years. If you're not sure, this is almost certainly the one you want.
- **`armeabi-v7a`** for older 32-bit ARM devices.
- **`x86_64`** for x86_64 Android devices and emulators.

Only download Iceraven from this repository's Releases page. Random APK
sites are an easy way to end up with something you didn't ask for.

## Install

1. Download the APK for your device from Releases.
2. Open the file. If Android asks, allow installs from the app you're
   opening it with, like your browser or file manager.
3. Install it, open Iceraven, and set it as your default browser if
   you'd like.
4. Open the add-ons menu and install the extensions you want.

That's all there is to it. No root, no recovery, no special setup.

## Updating

When a newer release is out, download the new APK for the same
architecture and install it over the old one. Your data stays put.

One thing to know: builds from this repository are signed with this
repository's own key. That means they won't install as an update over
Firefox, or over Iceraven builds signed with a different key. If Android
refuses with a signature or package conflict, you'd need to uninstall
the old app first, which deletes its data, so back up anything you care
about before you do that.

Upstream Iceraven is checked weekly, and new builds are published when
updates land, so it's worth checking the Releases page every so often.

## If something goes wrong

- **"App not installed" or a signature conflict:** you probably have
  Firefox or another Iceraven build signed with a different key already
  installed. See the updating notes above before uninstalling anything.
- **The APK won't install at all:** double-check you picked the right
  architecture. Most modern phones need `arm64-v8a`.
- **An add-on is missing or won't install:** it may not be in the
  Iceraven collection, or it may not support Android yet. Try updating
  the browser first, then check the add-on's own page.
- **A site looks broken:** try turning off your add-ons for that site
  before assuming the browser is at fault. Content blockers break
  things sometimes; that's the trade-off.

## For developers

<details>
<summary>Building from source and repository notes</summary>

Development happens on the `iceraven` branch. This fork syncs from
`fork-maintainers/iceraven-browser` (branch `iceraven`), and
`version.txt` records the current Firefox/Fenix base version. The
`android-components` submodule points at the
`akliuxingyuan/android-components` fork, so clone with `--recursive`.
The `forkRelease` build type uses application ID
`io.github.forkmaintainers.iceraven`.

The GitHub Actions workflow (`.github/workflows/build.yml`) checks
upstream weekly, builds `forkRelease`, signs the APKs with repository
secrets, and publishes them as a GitHub Release. Pushes that only touch
the workflow or this README don't trigger a build.

To build locally, you need JDK 17, Python with `venv`, `wget`, `unzip`,
and `curl`:

```sh
git clone --recursive --branch iceraven https://github.com/AzeoLXC/iceraven-browser.git
cd iceraven-browser
./automation/iceraven/install-sdk.sh
./automation/iceraven/patch_android_components.sh
./automation/iceraven/setup_venv.sh
./gradlew app:assembleForkRelease \
  -PversionName="$(cat version.txt)" --stacktrace --no-daemon
```

A few things worth knowing before you start:

- `patch_android_components.sh` edits the `android-components`
  submodule and `gradle/libs.versions.toml`. Run it once on a clean
  tree, expect a dirty working tree afterward, and don't commit those
  generated changes.
- Locally built `forkRelease` APKs are unsigned. Android won't install
  them until you sign them with your own key.
- Built APKs land in `gradle/build/app/outputs/apk/forkRelease/`, one
  per ABI split: `armeabi-v7a`, `arm64-v8a`, and `x86_64`.

</details>

## License and credits

This Source Code Form is subject to the terms of the Mozilla Public
License, v. 2.0. If a copy of the MPL was not distributed with this
file, you can obtain one at https://mozilla.org/MPL/2.0/

Iceraven exists because of the Mozilla community's work on Firefox for
Android, GeckoView, and Android Components, and because of the upstream
Iceraven maintainers at
[fork-maintainers/iceraven-browser](https://github.com/fork-maintainers/iceraven-browser).
Firefox and Mozilla are trademarks of the Mozilla Foundation. This fork
is not affiliated with or endorsed by Mozilla.
