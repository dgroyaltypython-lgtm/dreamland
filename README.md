# Dreamland The Real Properties — Android App

A premium Flutter Android client for the deployed Dreamland Konkan property portal. The app uses the existing Django public JSON API for approved property discovery and opens secure Django website workflows inside an in-app WebView. The UI uses Flutter’s standalone `material_ui` package for compatibility with Flutter 3.47 and newer.

## Features in this first Android release

- Premium navy, gold and coastal glassmorphism-inspired interface using the supplied Dreamland logo.
- English, Marathi and Hindi app interface switching.
- First-launch PythonAnywhere website URL setup with a live API connection test.
- Approved property feed from `GET /api/v1/properties/`.
- Category and district filtering using the existing Django query parameters.
- Property detail feed from `GET /api/v1/properties/<slug>/`.
- Property photos, location, land area, asking price, highlights, facilities and document access fees.
- Saved properties stored locally on the device.
- In-app secure website routes for sign-in, registration, seller dashboard, new property submission and document access.
- Codemagic workflow to generate a release APK using its installed Flutter stable SDK.

## Backend compatibility

This Android project was built against the current Django API contract:

```text
GET /api/v1/properties/
GET /api/v1/properties/?district=Ratnagiri
GET /api/v1/properties/?category=sea_view
GET /api/v1/properties/<property-slug>/
```

The current Django project exposes public read-only property APIs. Login, registration, listing submission, buyer enquiries, payment references and private-document authorization are website workflows, not mobile JSON APIs yet. This app therefore opens those existing Django pages inside a WebView. It does not fake those features or expose private document storage.

## Setup on your Android phone

1. Install the APK built by Codemagic.
2. On first launch, enter the root URL of your live PythonAnywhere site, for example `https://yourusername.pythonanywhere.com`.
3. Do not append `/admin/`, `/api/v1/properties/`, or another route.
4. Tap **Connect securely**. The app tests the public property API and stores the base URL on the device.
5. Approved properties published by the Django admin will appear in the app.

The URL can be changed later from **Account → Connection settings**.

## Build with Codemagic

1. Extract this ZIP.
2. Push the **contents** of the `DreamlandAndroid` folder to a new GitHub repository (the `pubspec.yaml` and `codemagic.yaml` files must be at the repository root).
3. In Codemagic, select **Add application**, connect the repository, and choose Flutter.
4. Start a build using the `dreamland-android` workflow from `codemagic.yaml`.
5. Download the APK files from the build Artifacts section. Use `app-debug.apk` for the first quick phone installation, or `app-release.apk` for optimized testing.

The workflow uses the macOS M2 build machine and explicitly selects Java 21 for the Android Gradle/Lint runtime. This avoids the Android Gradle Plugin 9.3.0/9.3.1 lint crash on JDK 17 (`java.util.List.removeLast()`), while creating the native Android runner with the Flutter stable version selected by Codemagic. This avoids committing a potentially stale Gradle wrapper or Android Gradle Plugin from a different Flutter release.

## Local build (optional)

Install the current Flutter stable SDK, then run from this folder:

```bash
flutter create --platforms=android --org com.dreamland --project-name dreamland_properties .
# Remove the default template test generated for MyApp; this app uses DreamlandApp.
rm -rf test
flutter pub get
dart run flutter_launcher_icons
flutter analyze
flutter build apk --release
```

## Notes and current scope

- A public property API connection is read-only. Seller and buyer actions continue to use the existing secure Django pages.
- Favourites are stored locally on the phone; they are not synchronized between devices or user accounts.
- Property title and seller-entered description text are displayed as submitted. The app interface itself can be switched between English, Marathi and Hindi.
- The app uses HTTPS URLs for the backend connection.
- This workflow produces debug and release APKs for device testing. Before Play Store publication, configure a dedicated release keystore and Codemagic Android signing; do not publish a debug-signed build as the final production release.
- Do not map Django `private_media/` to a public URL. Private property documents must continue to be served only by Django's authorization-controlled download views.

## Refreshing backend content

The Discover, Explore and Saved screens support pull-to-refresh. Every refresh fetches the latest approved listings from the Django API. Newly approved listings and updated prices/details become available without rebuilding the APK.
