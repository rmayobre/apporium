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
