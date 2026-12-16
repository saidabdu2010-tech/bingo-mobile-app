name: Build APK
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
      - run: |
          flutter create temp_app --project-name ethio_bingo --platforms=android
          cp -r temp_app/android .
          rm -rf temp_app
          python3 -c 'p="android/app/src/main/AndroidManifest.xml"; content=open(p).read(); content=content.replace("<application", "<uses-permission android:name=\"android.permission.INTERNET\"/>\n    <application"); content=content.replace("</application>", "<meta-data android:name=\"com.google.android.gms.ads.APPLICATION_ID\" android:value=\"ca-app-pub-5390674778400827~8653439965\"/></application>"); open(p,"w").write(content)'
          sed -i 's/flutter.minSdkVersion/23/g' android/app/build.gradle*
          python3 -c 'import glob; p=glob.glob("android/app/build.gradle*")[0]; c=open(p).read(); open(p,"w").write(c.replace("android {", "android {\n    lint {\n        checkReleaseBuilds = false\n        abortOnError = false\n    }"))'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: ethio-bingo-app
          path: build/app/outputs/flutter-apk/app-release.apk
