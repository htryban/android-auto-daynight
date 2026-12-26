# Changelog

## v1.3

### What's new
- **New icon.** Shown on the module's action shortcut and in the README.

No changes to how the module works.

### Upgrading
Install this zip from your root manager and reboot. Your `config.sh` is kept.

## v1.2

### What's new
- **Update checks.** Your root manager can now tell you when a new version is out, and show its changelog.
- **License.** Now GPLv3.

No changes to how the module works.

### Upgrading
Install this zip from your root manager and reboot. Your `config.sh` is kept.

## v1.1

### What's new
- **Steadier sun times.** A day's sunrise and sunset are now calculated the same way whenever they're computed. Before, they could shift by a second between checks.
- **Less background work.** The module only refreshes your location and logs when day/night actually flips. v1.0 could do both on ordinary 5-minute checks because of that shift.

### Upgrading
Install this zip from your root manager and reboot. Your `config.sh` is kept.

## v1.0

### What it does
- **Day/night by the sun.** Switches Android Auto's day/night setting at local sunrise and sunset instead of trusting the car's night signal, which some head units (often aftermarket ones) report as "night" all day.
- **No settings pop-up.** Stops the Android Auto settings page from opening on your phone each time the car connects.
- **Action button.** Shows the current setting, today's sunrise and sunset and the next change.

### Install
Install this zip from your root manager and reboot. If you ran the pre-release `aa_daynight` version, the installer copies its config and that module is removed on the reboot.

### Known limitation
A sunrise or sunset during a drive is applied when Android Auto disconnects, not mid-drive.
