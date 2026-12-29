# Air Tiles — Futuristic Camera Rhythm

Play Piano Tiles in mid air. Camera hand tracking (MediaPipe, 2 hands), 31 songs — Billie Eilish, Rema, Adele, Asake, Ayra Starr, Burna Boy, Wizkid, Davido and more. Touch mode included.

- Web version: https://greatmondayekele-prog.github.io/airtiles/
- Android app: download `AirTiles.apk` from Releases. Updates pop up inside the app.
- Camera stays on your device — nothing recorded. Synthesized piano melodies.
- Air Tiles by GEM Graphics & Animation · WhatsApp 08068648958

## Release checklist
Bump `pubspec.yaml` version + `currentVersion` in `lib/main.dart` + `version.json` together, push to main. GitHub Actions builds, signs with the permanent key in `signing/`, and auto-publishes the release. Verify APK versionName, INTERNET + CAMERA permissions, and signing fingerprint before announcing.
