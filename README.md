[English](README.md) | [简体中文](README.zh-CN.md)

# Surge 5 Dashboard Fix

A standalone Dashboard workaround for Surge 5.x on macOS. This project targets the Surge 5.0 series (5.x), but **has only been tested with Surge 5.10.5**. It extracts the originally signed Dashboard from Surge's official patcher package and copies `Bugsnag.framework` from your installed Surge 5 to provide the dependency needed to run it separately.

The issue addressed here is an older Dashboard crashing during window initialization on macOS 27.2.x, with an observed `_trailingItemAtDividerIndex:` exception. This project does not address Enhanced Mode, network connectivity, or other causes of startup failure.

**This is not an officially supported patch for Surge 5, and it does not change the Dashboard bundled with Surge 5.** The request viewer entry in Surge's main menu may still open the old Dashboard and crash. Use the standalone launch path below.

## Tested environment and limits

- Surge main application: **5.10.5, build 3350**.
- System: **macOS 27.2.1, Apple Silicon (arm64)**.
- Standalone Dashboard: **official version 6.11.0, build 12580**.
- Verified features: request list, search, request details, and HTTP response headers.

**Response body viewing, Intel Macs, other Surge 5.x releases, and version 5.0.0 itself have not been tested.** The target range does not imply that every release is supported or verified.

## Screenshots

These cropped screenshots show the real application with controlled requests to `captive.apple.com`. The sidebar, IP details, and identifying response headers are excluded for privacy. The application interface is in Chinese.

### Request list

The standalone viewer is open, with the list filtered to the example requests.

![Filtered example requests in the standalone Dashboard](docs/images/dashboard-requests.png)

### Request details

The selected example request, including its request headers and query string.

![Details of a controlled example request](docs/images/dashboard-request-details.png)

### HTTP response headers

HTTP response headers for the example request.

![HTTP response headers of a controlled example request](docs/images/dashboard-response-headers.png)

## Install

You need Surge 5 installed locally and HTTPS access to Surge's official download server. Get the project and run:

```bash
git clone https://github.com/XF-FS/surge5-dashboard-fix.git
cd surge5-dashboard-fix
bash install.sh
```

By default, the script reads `/Applications/Surge.app` and installs to `~/Applications/Surge 5 Dashboard`. You can also provide both paths:

```bash
bash install.sh "/Applications/Surge.app" "$HOME/Applications/Surge 5 Dashboard"
```

Usage:

```text
bash install.sh [path-to-Surge.app] [installation-directory]
```

The installer does not use `sudo` or launch Dashboard automatically. Running it again reuses a complete, valid installation of the same version. Conflicting existing files are left untouched.

## Launch

Keep the Surge main application running. After installing to the default location, run:

```bash
open "$HOME/Applications/Surge 5 Dashboard/Surge Dashboard.app"
```

If you chose a different installation directory, open `Surge Dashboard.app` inside that directory instead. Use its full path to avoid launching the old bundled viewer by application name.

The installation layout is:

```text
Surge 5 Dashboard/
├── Surge Dashboard.app -> Contents/Applications/Surge Dashboard.app
└── Contents/
    ├── Applications/
    │   └── Surge Dashboard.app
    └── Frameworks/
        └── Bugsnag.framework
```

The top-level launcher is a relative symbolic link. Dashboard and its dependency stay inside this separate installation directory.

## What the script does

1. Downloads the [official Surge Dashboard Patcher archive](https://dl.nssurge.com/mac/Surge-Dashboard-Patcher-27.2.zip) over HTTPS.
2. Checks the archive's SHA-256 hash and verifies the relevant components' official code signatures.
3. Extracts `Surge Dashboard Patcher.app/Contents/Resources/Surge Dashboard.zip` from the archive. **It does not run the patcher application.**
4. Copies the unmodified Dashboard and your installed Surge 5's `Bugsnag.framework` into the separate directory, then creates the launcher link.

The expected SHA-256 hash of the official archive is pinned to:

```text
d91e8f2a9e67a6248ded5c44989b4bf0f5dfc7481e9af36201b57a58f37f6d8a
```

If the vendor replaces the download, the installer stops on a hash mismatch so the new package can be checked first. The script does not change the Surge main application, licensing, configuration, or capture settings. It does not modify or re-sign the Dashboard binary.

## Roll back or uninstall

Quit the standalone Dashboard, then move the entire installation directory to the Trash. The default directory is `~/Applications/Surge 5 Dashboard`.

Do not delete Dashboard or other components inside `/Applications/Surge.app`. Deleting this project's source directory does not remove an installed standalone Dashboard. Removing the standalone Dashboard does not delete the project or your Surge configuration.

## Sources and licensing

- [Official Dashboard crash notice and patcher support scope](https://kb.nssurge.com/surge-knowledge-base/faq/mac-dashboard-crash): the official patcher supports Surge Mac 6 only.
- [Surge Terms and End User License Agreement](https://www.nssurge.com/legal/terms/).

This repository contains original scripts, documentation, and application screenshots. It does not include or redistribute vendor applications or binaries such as Surge, Dashboard, Patcher, or Bugsnag. The MIT license applies only to this repository's original code; Surge and third-party components remain subject to their own licenses. This script grants no rights to use newer software versions, has no official endorsement, and does not guarantee freedom from licensing disputes.
