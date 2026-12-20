# Cyberpunk Runner
2D three-lane endless runner (perspective view). Flutter + Dart + Flame + SharedPreferences.

## Run
    flutter create . --platforms=android
    flutter pub get
    flutter run

Controls: swipe left/right = change lane, up = jump, down = slide.

## Lock portrait (optional)
In android/app/src/main/AndroidManifest.xml add to the <activity ...> tag:
    android:screenOrientation="portrait"
 