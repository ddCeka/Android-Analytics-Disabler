# DSS - Analytics & Ads Disabler

A lightweight Magisk module that disables background analytics, ad SDKs, crash reporters, and tracking components across Android user and system apps.

## Overview

Many Android applications bundle background services, receivers, and content providers for behavioral tracking, telemetry, and advertising. DSS uses Android's native Package Manager binder interface (`cmd package`) paired with single-pass `dumpsys` component caching to persistently toggle these components off across reboots, reducing background wakeups, telemetry overhead, and data collection in seconds.

### Targeted SDKs & Services
* **Analytics & Attribution:** Google Analytics, Google App Measurement, Firebase Analytics/Performance, Adjust, AppsFlyer, Facebook Analytics.
* **Advertising Networks:** Google Mobile Ads (AdMob), Facebook Audience Network, Amazon Ads, AdMost, Nend, Insider.
* **Crash & Error Reporting:** Firebase Crashlytics, Sentry, ACRA.
* **App-Specific Rules:** Tailored component cleanup for select apps (such as Google Play Services, Google Messages, MyTelkomsel, OfficeSuite, MX Player, Iceraven, and others).

## Prerequisites

* A rooted Android device running **Magisk** (compatible with Magisk v20.4+ via POSIX `/system/bin/sh`).
* Terminal access via **ADB** or a local terminal app (e.g., [Termux](https://github.com/termux/termux-app/releases/latest)).

## Installation

1. Download the `dss.zip` module archive.
2. Push or copy the zip file to your device storage:
   ```bash
   adb push dss.zip /sdcard/
   ```
3. Open the **Magisk** app and go to the **Modules** tab.
4. Tap **Install from storage**, select `/sdcard/dss.zip`, and reboot your device once flashing completes.

## Usage

Open a root shell using ADB or a terminal emulator:

```bash
adb shell
su
```

> [!NOTE]
> If using Termux without direct `su`, install `sudo` (`pkg install sudo`) and prefix commands with `sudo`.

### First-Time Run
The very first time you execute `dss`, it creates `/data/.dss.init`, initializes configuration templates inside `/sdcard/Documents/dss/`, and displays a one-time safety reminder regarding Google Play system updates. Run your desired command a second time to begin execution.

### Syntax

```bash
dss [-h|--help] [-n|--dry-run] [-l|--log] [-f|--file <path>] {enable|disable|status} [user|system] [package]
dss autoboot {on|off}
```

* **`-h`, `--help`** *(optional)*: Displays the usage guide cleanly without errors (also triggered when running bare `dss` with root access).
* **`-n`, `--dry-run`** *(optional)*: Scans packages and reports matching components without modifying their state.
* **`-l`, `--log`** *(optional)*: Saves a timestamped log of component actions to `/sdcard/Documents/dss/dss.log`.
* **`-f`, `--file <path>`** *(optional)*: Reads a plain-text list of target package names from `<path>` (used in place of `{user|system} [package]`).
* **`enable` | `disable` | `status`**: Enables components, disables components, or audits current active vs. disabled component counts without making changes.
* **`user` | `system`**: Targets third-party user-installed apps (`-3`) or pre-installed system apps (`-s`).
* **`[package]`** *(optional)*: Limits execution to a single package name (e.g., `com.telkomsel.telkomselcm`).
* **`autoboot {on|off}`**: Enables or disables silent background execution (`dss disable user`) on device boot via `/data/.dss.autoboot`.

### Examples

* **Audit active vs. disabled components across all user apps:**
  ```bash
  dss status user
  ```
* **Preview changes on all user apps without applying them:**
  ```bash
  dss --dry-run disable user
  ```
* **Disable tracking and ads for all user apps:**
  ```bash
  dss disable user
  ```
* **Disable tracking and ads for all user apps and save a run log:**
  ```bash
  dss -l disable user
  ```
* **Disable tracking and ads for a custom list of packages:**
  ```bash
  dss -f /sdcard/Documents/dss/targets.list disable
  ```
* **Disable tracking and ads for a specific app:**
  ```bash
  dss disable user com.telkomsel.telkomselcm
  ```
* **Re-enable all targeted components on system apps:**
  ```bash
  dss enable system
  ```
* **Enable automatic background cleanup on boot:**
  ```bash
  dss autoboot on
  ```

### Sample Output

```text
+----------------------------------------------------------+
| DSS Execution Started                                    |
+----------------------------------------------------------+
| Action : disable                                         |
| Scope  : user (118 pkg(s), 2 excluded)                   |
+----------------------------------------------------------+
| Completed 118 package(s) in 9s.                          |
| Filtered (kept active):                                  |
|   com.mobisystems.editor.office_registered               |
+----------------------------------------------------------+
| Disabled: 318      | Enabled: 0       | Skipped: 8842    |
+----------------------------------------------------------+
```

## Configuration (`/sdcard/Documents/dss/`)

On first run, DSS automatically creates `/sdcard/Documents/dss/` with user-editable plain-text configuration files (blank lines and `#` comments are ignored):

* **`exclude.list` (Package Whitelist):** Add one package name per line (e.g., `com.example.bankingapp`) to skip it during bulk `user` or `system` scans.
* **`custom.list` (Custom Component Blacklist):** Add one `package/component` entry per line (e.g., `com.example.app/com.example.ads.BannerActivity`) to disable, re-enable, or audit additional components alongside built-in rules.
* **`dss.log` (Execution Log):** Generated when running with `-l` / `--log` to help inspect which components were modified or skipped during a run.
* **Custom Target Lists (for `-f` / `--file`):** Create any plain-text file (such as `/sdcard/Documents/dss/targets.list`) with one package name per line to run targeted batch operations.

## Important Warnings & Troubleshooting

> [!WARNING]
> **Google Play System Updates:** Disabling components inside `system` packages can cause Google Play system updates to fail or bootloop. Always re-enable system components before installing a system or Play system update:
> ```bash
> dss enable system
> ```

### Filtered Components & Fixing App Crashes

Some apps crash if a specific SDK component (such as `FacebookInitProvider` on `com.mobisystems.editor.office_registered`) is disabled. Built-in compatibility guards automatically keep known crash-prone components active and list those packages under **Filtered (kept active):** in the summary box.

If another app misbehaves after running `dss`:

1. **Inspect the run log** by re-running with `-l` (`dss -l disable user <package-name>`) and checking `/sdcard/Documents/dss/dss.log`.
2. **Restore all components for that app:**
   ```bash
   dss enable user <package-name>
   ```
3. **Exclude the app permanently** by adding its package name to `/sdcard/Documents/dss/exclude.list`.
4. **Or re-enable a single component manually:**
   ```bash
   cmd package enable <package-name>/<component-name>
   ```
   *(For example: `cmd package enable com.telkomsel.telkomselcm/com.facebook.internal.FacebookInitProvider`)*

## Uninstalling

Removing the module from the **Magisk** app automatically runs `uninstall.sh` on the next reboot, which re-enables all built-in and `custom.list` components for both `user` and `system` apps and cleans up `/data/.dss.init`, `/data/.dss.autoboot`, and `/sdcard/Documents/dss/dss.log` while preserving your user-created list files (`exclude.list`, `custom.list`).

## Inspecting the Source

All logic lives in POSIX shell scripts inside the module zip at `system/bin/dss` and `service.sh`. Unzip `dss-(version-number).zip` to review or customize the global and per-package component lists.
