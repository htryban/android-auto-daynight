<img src="docs/icon.png" width="128" alt="Android Auto Day/Night icon">

# Android Auto Day/Night

A small Magisk / KernelSU / KernelSU-Next module that switches Android Auto between its day (light) and night (dark) look at local sunrise and sunset, instead of trusting the car's night signal. It also stops the Android Auto settings page from popping up on your phone every time the car connects.

## Why

By default Android Auto takes day/night from the head unit's night sensor, which is usually wired to the headlights or the dash illumination. Some head units, especially aftermarket and retrofit Android Auto interfaces, report "night" all the time. The result is a dark Android Auto screen all day, often with a short flash of the light theme on connect before the first sensor message arrives.

Android Auto's own options don't fix this well. "Day/Night mode for maps" can be pinned to Day or Night, but then it never switches. Current versions (checked on 18.0) have no "follow the phone" mode: the code reads `car`, `day` or `night` and forces anything else back to car-controlled. Tying it to the phone's dark theme wouldn't help either if the phone stays dark all the time.

## What it does

- **Day/night watcher** (`watcher.sh`): works out sunrise and sunset for your location (`sun.awk`, the same NOAA-style calculation with -0.833° that Android's twilight service uses) and writes `day` or `night` to Android Auto's `car_day_night_mode` setting in `carservice.xml`. Android Auto's `:car` process caches its settings, so the module then restarts that one process, which comes straight back with the new value. It never does this while Android Auto is connected: a change that falls during a drive waits until you disconnect.
  - The location is taken from `dumpsys location`, rounded to two decimals (about 1 km), cached in the module folder and refreshed at each sunrise and sunset.
  - Between changes it sleeps until the next sunrise or sunset. A shell `sleep` pauses during deep sleep, so it wakes at most every `MAX_SLEEP` seconds (5 minutes) to check the clock. Those wakes only run `date` and `awk`.
- **Settings pop-up fix** (`tasks.sh`): Android Auto's wireless startup screen opens in the same task as its settings page. If you left the settings page open, it comes to the front each time the car connects. The fix reads the Android `events` log with `logcat` (event-driven, no polling):
  - when the screen turns off, it closes an Android Auto settings page left in the background (`am stack remove`)
  - if a connection still brings the settings page forward within 3 seconds of the startup screen closing, it closes it at once
- **Action button** (`action.sh`): shows the current setting, today's sunrise and sunset, the next change and recent log lines, and restarts the watchers.

Both scripts run in supervisor loops started by `service.sh`, so they restart if they ever exit. Activity is logged to `/data/adb/modules/android-auto-daynight/watcher.log`, which is trimmed automatically.

## Requirements

- Root via Magisk, KernelSU or KernelSU-Next
- [Android Auto](https://play.google.com/store/apps/details?id=com.google.android.projection.gearhead) (tested with 18.0)
- Location turned on, so the phone has a recent fix to work out sun times from. Without one the module uses the last cached location.

## Configuration

`/data/adb/modules/android-auto-daynight/config.sh`:

| Setting | Default | Meaning |
| --- | --- | --- |
| `ENABLED` | `1` | `0` leaves Android Auto's day/night setting alone |
| `FORCE` | `""` | Pin a value instead of following the sun: `day`, `night` or `car` |
| `MAX_SLEEP` | `300` | Longest single sleep, in seconds |
| `PENDING_RETRY` | `120` | How often to re-check while a change waits for Android Auto to disconnect |
| `TASK_CLEANUP` | `1` | Settings pop-up fix on or off |
| `VERBOSE_AA_LOGS` | `0` | `1` turns on Android Auto's verbose day/night log tags (`CAR.SENSOR`, `GH.DayNight*`) for debugging |

Apply changes with the Action button or `sh /data/adb/modules/android-auto-daynight/service.sh restart`.

The module overwrites "Day/Night mode for maps" in Android Auto's settings. To pick a value by hand, use `FORCE` (or set `ENABLED=0`) instead.

## Limitations

- **No switch mid-drive.** Android Auto applies a change made from its settings screen instantly, but that goes through a private connection inside the app that shell tools can't reach. The module waits for the disconnect instead, so a drive through sunset stays in the look it started with.
- **Timing can slip in deep sleep.** A change can land up to `MAX_SLEEP` of awake time late if the phone was in deep sleep through sunrise or sunset. If the car connects in that window, that drive uses the old value.
- **Restarting `:car` relies on Android Auto internals.** This depends on how Android Auto stores its settings today (`car_day_night_mode` in `carservice.xml`). A future version could change that.
- **The pop-up fix closes the settings page on screen off.** If the screen times out while you're in Android Auto settings, the page is closed.
- **Very high latitudes.** During polar day or night there is no sunrise or sunset; the module holds night (or day) until the sun rises and sets again.

## Install

Download the zip from [Releases](../../releases) and install it from your root manager, then reboot once to start the watchers.

On uninstall the module hands day/night back to the car (`car_day_night_mode=car`).

## Build

```sh
./build.sh
```

## License

Copyright (C) 2026 Henry Tryban

Android Auto Day/Night is free software: you can redistribute it and/or modify it under the terms
of the [GNU General Public License, version 3](LICENSE). Anyone who shares this module or a
version of it must share its full source under the same license. Versions before this license
change (commit `b420528` and earlier) were released under the MIT License.

### Name and icon

The license covers the code, not the Android Auto Day/Night name, its icon or its module ID. Use
them only to refer to this module or in unmodified builds of it. If you publish a modified
version, give it a different name, icon and module ID so it isn't mistaken for this one.
