# Android install trial

Tries on an emulator whether an app can install an update without a tap
(spec 008). It refuses to run on a physical phone.

```
export ANDROID_HOME=/path/to/android/sdk
$ANDROID_HOME/emulator/emulator -avd <name> -no-window &
dart run tool/install_trial/run.dart emulator-5554
```

It needs `build-tools` and `platforms;android-36`. The installer is a small
Kotlin app. The sample apps hold no code and are built by the script. The
results are written to `tool/install_trial/out/api<level>.md`.

Without hardware acceleration, add `-accel off` and set
`ANDROID_I_WANT_MY_TCG=yes`. It works, but a run can take an hour.

## What it found

Run on 2027-01-01 on emulators (AOSP images without Google Play).

| Update of an app the installer installed | Android 8 | Android 12 | Android 17 |
|---|---|---|---|
| Sample targets API 28 | tap | tap | tap |
| Sample targets API 29 | not tried | no tap | not tried |
| Sample targets API 33 | not tried | not tried | tap |
| Sample targets API 34 or 35 | not tried | not tried | no tap |
| Sample targets API 36 | tap | no tap | no tap |
| A second silent update right after the first | not tried | tap | tap |
| Installer updating itself (targets 36) | tap | no tap | no tap |

- The first install always needed a tap.
- Updates started from the background behaved like updates started on screen.
- An app installed by someone else needed a tap to update.
- An update signed with another key was refused. Android 8 asked for the tap
  first and refused afterwards.
- Android 12 would not open the install dialog for an app with nothing on
  screen. An automatic update that needs a tap has to notify the person.

Not tried: physical phones, phone makers' own versions of Android, Google Play
images with Play Protect, and Android 9 to 11 and 13 to 16.
