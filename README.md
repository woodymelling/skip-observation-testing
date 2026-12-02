# ObservationTesting

A [Skip Fuse](https://skip.dev) app for testing Swift Observation and SQLiteData on iOS and Android.

## Run the app

Open `Project.xcworkspace` in Xcode and run the **ObservationTesting App** scheme with an iOS simulator selected. Start an Android emulator first if you want to run both apps. The **Run skip gradle** build phase builds and launches the Android app by default. Use the Xcode console for iOS logs and Android Studio's Logcat for Android logs.

[Package.swift](Package.swift) tracks the `feature/body-observation-tracking` branches of Skip, Skip Fuse UI, and Skip Model. To test a generator change, build the `SkipRunner` product from the corresponding Skipstone checkout. Quit Xcode, set the override in Terminal, then reopen the workspace.

```sh
launchctl setenv SKIP_COMMAND_OVERRIDE /absolute/path/to/SkipRunner
```

To restore the packaged generator, run `launchctl unsetenv SKIP_COMMAND_OVERRIDE` and reopen Xcode.

## Manual exercises

Run the same checks on iOS and Android.

| Screen | What to check |
| --- | --- |
| **Welcome → @Observable Model in different module** | Tap **+** and **−**, then toggle **Flag**. The count and flag label should update immediately. This model lives in the separate `Models` module. |
| **Welcome → swift-sharing value** | Change the counter in the lower section. The lower count and **Shared Count from @Observable** should match, while the model's own counter keeps its value. |
| **Home → Observation → Live navigation title** | Tap **Increment title count** on Home, then open **Live navigation title**. The destination title should show the current count. Tap **Increment** in the destination toolbar and check that the title updates while the screen stays open. |
| **Home → Item rows** | Compare the **Render** stamps of two visible rows. Tap **Increment** on one row. Its count and stamp should change, while the other row keeps its count and stamp. |
| **Home → Observation → SQLiteData** | Add two counters and increment one. The list should update through `@FetchAll` while the screen stays open, and the second count should stay at zero. Stop and relaunch the app, then reopen **SQLiteData** and check that both rows and their counts are still there. |

## SQLite setup

At launch, the app opens `observation-testing.sqlite` in its application support directory, runs the GRDB migrations, and registers the connection as SQLiteData's `defaultDatabase`. The SQLiteData exercise reads and writes through that connection. [Database startup and schema](Sources/ObservationTesting/Schema.swift).

SQLiteData 1.13.0 and GRDB 7.12.1 resolve from upstream through SwiftPM. iOS uses the system SQLite library. The Android NDK lacks the SQLite header and library that GRDB expects, so the Xcode build bundles stock SQLite 3.54.1.

For Android builds, **Run skip gradle** invokes [the SQLite build wrapper](Android/skip-with-bundled-sqlite). It needs Python 3, an installed Android NDK, and network access for the first download. The wrapper verifies the upstream SQLite source archive against its SHA3-256 checksum, compiles a static `libsqlite3.a` for the requested Android architecture, and gives Skip the library and header search paths. The source and build outputs are cached under `.build/android-sqlite` for subsequent builds. The APK carries SQLite through the app's native library.
