#!/bin/sh
set -e
npm install
npx cap add android
# State from issue 8827: an app upgraded from Capacitor 7 still includes
# the Cordova plugins project in android/settings.gradle, and has no
# Cordova plugins installed. A fresh cap add does not add these lines,
# so they are added here to match the reported upgraded app.
cat >> android/settings.gradle << 'GRADLE'

include ':capacitor-cordova-android-plugins'
project(':capacitor-cordova-android-plugins').projectDir = new File('./capacitor-cordova-android-plugins/')
GRADLE
npx cap sync android
echo "--- android/capacitor-cordova-android-plugins contents ---"
ls android/capacitor-cordova-android-plugins
echo "--- references to cdvPluginPostBuildExtras ---"
grep -R "cdvPluginPostBuildExtras" -n android --include='*.gradle' || true
echo "--- now run: cd android && ./gradlew :capacitor-cordova-android-plugins:help ---"
