# Tikum Mobile

Aplikasi mobile social discovery untuk Gen Z Indonesia — temukan teman baru dengan minat serupa dan kumpul langsung di titik kumpul pilihanmu.

## Tujuan

Tikum adalah aplikasi yang mempertemukan orang dengan minat olahraga, adventure, nongkrong, dan hobi lainnya melalui aktivitas grup berbasis lokasi nyata. Bukan dating app — ini adalah meetup app yang fokus pada aktivitas bersama.

## Tech Stack

| Teknologi | Keterangan |
|---|---|
| **Flutter 3.11+** | Cross-platform mobile (Android/iOS) |
| **Riverpod 2** | State management declarative |
| **GoRouter 15** | Declarative routing dengan auth guard |
| **Dio 5** | HTTP client dengan auto-auth interceptor |
| **Socket.IO Client** | Realtime chat |
| **Firebase Messaging** | Push notification |
| **flutter_map + latlong2** | OpenStreetMap-based map view (gratis) |
| **Google Fonts** | Plus Jakarta Sans typography |
| **geolocator** | GPS location untuk filter radius |
| **image_picker** | Upload foto profil/banner/galeri |
| **share_plus** | Share group link |
| **flutter_secure_storage** | Secure token storage |

## Fitur

- [x] Onboarding + Register/Login (JWT + refresh token)
- [x] Feed home dengan filter kategori
- [x] Explore screen dual-mode (map + list)
- [x] Map picker titik kumpul (search Nominatim + drag pin)
- [x] Filter lanjutan (radius 1-50km, difficulty, slot tersedia)
- [x] Chat realtime per group (delete + quote reply)
- [x] Auto-center GPS ke lokasi user
- [x] Group detail lengkap (host, member, join/leave, SOS)
- [x] Upload banner + avatar
- [x] Profil dengan interests, XP/level, badge grid
- [x] Prakiraan cuaca 3-hari di group detail (kategori outdoor)
- [x] Galeri pasca-aktivitas (grid viewer + fullscreen + hapus)
- [x] Share group link + report/block
- [x] Pull-to-refresh, empty states, error handling
- [x] Light theme "Fresh Social" (hijau #2F7D5C, orange #F4A261)

## Instalasi

```bash
# Clone repo
git clone https://github.com/roddeuss/tikum-mobile.git
cd tikum-mobile

# Install dependencies
flutter pub get

# Jalankan di emulator/device
flutter run
```

## Struktur Project

```
lib/
  core/
    config/      # AppConfig (base URL)
    network/     # Dio ApiClient singleton
    router/      # GoRouter dengan auth redirect
    theme/       # AppColors, AppTextStyles, AppTheme
    services/    # FCM service
  features/
    auth/        # Login, Register, Forgot Password
    onboarding/  # Onboarding screen
    home/        # Feed + category filter
    explore/     # Map view + filter radius/difficulty/slot
    groups/      # Group list, create, detail, map picker
    chat/        # Realtime chat + delete + reply
    profile/     # Profile, edit, settings, XP, badges
  shared/
    models/      # Group, Badge, UserXp, Weather, GalleryPhoto
    widgets/     # GroupAvatar, BadgeIcon, WeatherCard, TikumLogo
```

## Arsitektur

Mengikuti **feature-first** architecture:
- Setiap feature punya folder sendiri dengan `presentation/` layer
- State management via Riverpod `StateNotifier`
- API calls via `ApiClient` singleton (Dio)
- Navigation via GoRouter dengan auth guard redirect
- Socket.IO connection per group chat room
