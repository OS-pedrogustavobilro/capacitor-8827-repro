# Reproduction app for ionic-team/capacitor#8827

Minimal Capacitor app with no Cordova plugins, for PR ionic-team/capacitor#8828.

## Steps

```sh
npm install
npx cap add android
```

Then add the two lines below to `android/settings.gradle`. This matches the
reported upgraded app in issue 8827, where the Cordova plugins project was
still included by `android/settings.gradle` after upgrading from Capacitor 7.
A fresh `cap add android` does not add these lines, and without them the
generated project is not evaluated, which is likely why a fresh app does not
reproduce it.

```gradle
include ':capacitor-cordova-android-plugins'
project(':capacitor-cordova-android-plugins').projectDir = new File('./capacitor-cordova-android-plugins/')
```

Then:

```sh
npx cap sync android
ls android/capacitor-cordova-android-plugins
cd android && ./gradlew :capacitor-cordova-android-plugins:help
```

`./repro.sh` runs everything up to the Gradle command.

## Expected

After `cap sync`, `android/capacitor-cordova-android-plugins/` contains
`build.gradle` and `src/`, but no `cordova.variables.gradle`, while the
generated `build.gradle` ends with the unguarded loop:

```gradle
for (def func : cdvPluginPostBuildExtras) {
    func()
}
```

So evaluating the project fails with:

```
Could not get unknown property 'cdvPluginPostBuildExtras' for project
':capacitor-cordova-android-plugins'
```

## Checking the fix

Apply the guard from PR #8828 to the generated
`android/capacitor-cordova-android-plugins/build.gradle`:

```gradle
if (project.hasProperty('cdvPluginPostBuildExtras')) {
    for (def func : cdvPluginPostBuildExtras) {
        func()
    }
}
```

Then rerun the Gradle command. The unknown property failure is gone.

Versions: `@capacitor/cli`, `@capacitor/core` and `@capacitor/android` 9.2.1.
No Cordova plugins are installed.

AI assistance: this reproduction app and write-up were prepared with Muse
(Meta AI) for Rohan Phalake. The `cap sync` output and generated files were
checked locally; the Gradle run itself should be confirmed on a machine with
the Android SDK set up.
