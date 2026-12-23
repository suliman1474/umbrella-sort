# Umbrella Sort

A portrait color-sort puzzle set on a rainy street. Lift only the top umbrella, and set it down on the same color or an empty rack.

## Play

Chapter 1 ships levels 1–20. Levels 1–3 use capacity 3. Later levels use capacity 4. Paper sleeves hide a color until the umbrella above is lifted. A finished rack snaps its top canopy open.

Undo, hint, and restart are free within the attempt budget. A stuck stand always offers Restart, and Undo while free undos remain.

## Ads

This build uses **Google test ad unit IDs only**. Rewarded ads can grant an extra rack, an extra undo, or an extra hint. A banner never covers the stuck sheet. Remove ads is a local stub that can be wired to a store later. No production ad IDs or store secrets are included.

## Run

```bash
flutter pub get
flutter run
```

Web and desktop use a stand-in banner and a short simulated reward, because AdMob runs on Android and iOS.

```bash
flutter analyze
flutter test
```
