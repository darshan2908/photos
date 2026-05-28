# Photos Gallery (iOS)

A SwiftUI gallery app built for the iOS candidate assessment. Users sign in with Google, browse paginated wallpapers from the [Picsum Photos API](https://picsum.photos/), and view cached images offline via SwiftData.

## Features

- **Google Sign-In** — authenticate with a Google account
- **Wallpaper gallery** — grid list with pull-to-refresh and infinite scroll pagination
- **Offline support** — image metadata and thumbnails are persisted in SwiftData; cached images open without network
- **Profile** — user info, cached count, and logout

## Architecture

| Layer | Responsibility |
|--------|----------------|
| **Views** | SwiftUI screens (`LoginView`, `GalleryView`, `ProfileView`) |
| **ViewModels** | `@Observable` state and user actions (MVVM) |
| **Repositories** | Coordinates remote API + local persistence |
| **Services** | `WallpaperAPIService`, `GoogleAuthService`, `APIClient` |
| **Models** | `WallpaperPhoto`, `CachedPhoto` (SwiftData), `UserProfile` |

**Patterns:** MVVM, repository pattern, protocol-oriented dependencies.

**Apple frameworks:** SwiftUI, SwiftData, `URLSession`, Observation.

## Third-party dependencies

| Library | Purpose | Integration |
|---------|---------|-------------|
| [GoogleSignIn-iOS](https://github.com/google/GoogleSignIn-iOS) (SPM ≥ 8.0) | Google authentication | Swift Package Manager |

No other third-party libraries are used. Wallpapers are loaded from the public Picsum API (no API key).

## Requirements

- Xcode 16+ (project targets iOS 17+)
- iOS 17 or later
- A Google Cloud OAuth **iOS** client for bundle ID `com.demo.photos.Photos`

## Setup

### 1. Google Sign-In

1. Open [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials.
2. Create an **OAuth 2.0 Client ID** of type **iOS** with bundle identifier `com.demo.photos.Photos`.
3. Either:
   - Download `GoogleService-Info.plist` and add it to the `Photos` target in Xcode, **or**
   - Copy values into `Photos/Info.plist`:
     - `GIDClientID` → your iOS client ID
     - `CFBundleURLSchemes` → `REVERSED_CLIENT_ID` from the plist (e.g. `com.googleusercontent.apps.123456789`)

See `Photos/GoogleService-Info.plist.example` for the expected format.

### 2. Run

1. Open `Photos.xcodeproj` in Xcode.
2. Resolve Swift packages (File → Packages → Resolve Package Versions).
3. Select a simulator or device and run (**⌘R**).

### 3. Offline test

1. Sign in and open the Gallery tab; wait for images to load.
2. Enable Airplane Mode (or disable network).
3. Return to the gallery — cached thumbnails and detail views still work.

## Project structure

```
Photos/
├── PhotosApp.swift
├── Info.plist
├── Core/
│   ├── Auth/
│   ├── Network/
│   └── Persistence/
├── Models/
├── Repositories/
├── ViewModels/
└── Views/
```

## GitHub submission

Push this repository to GitHub and share the repository URL with the assessor. Do **not** commit real `GoogleService-Info.plist` secrets if the repo is public—use the example file and document setup in this README.

## License

Assessment sample project.
