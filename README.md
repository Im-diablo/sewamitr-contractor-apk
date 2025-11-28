# SewaMitr Worker App

A Flutter mobile application for field workers to update civic issue progress.

## Features

- 📋 View assigned civic issues
- 📸 Upload progress photos
- 📍 View issue location on map
- 📊 Track progress (0-100%)
- ✅ Update issue status
- 🌐 Multi-language support (English/Hindi)

## Setup

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Supabase
Copy your Supabase credentials to `.env`:
```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

### 3. Run the App
```bash
# Debug mode
flutter run

# Release mode
flutter run --release
```

### 4. Build APK
```bash
flutter build apk --release
```

## App Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── issue_model.dart      # Issue data model
├── services/
│   ├── auth_service.dart     # Authentication
│   ├── issue_service.dart    # Issue management
│   └── language_service.dart # Localization
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   └── login_screen.dart
│   └── dashboard/
│       ├── worker_dashboard.dart
│       ├── assigned_issues_screen.dart
│       └── update_issue_screen.dart
├── theme/
│   └── app_theme.dart        # App styling
└── utils/
    ├── animations.dart       # UI animations
    ├── category_helper.dart  # Category utilities
    └── image_optimizer.dart  # Image compression
```

## Database Requirements

Your Supabase `issues` table should have:
- `assigned_to` (UUID) - Worker user ID
- `update_logs` (JSONB) - Array of update logs
- `progress` (INTEGER) - 0-100
- `status` (TEXT) - pending, in_progress, completed

## Permissions

The app requires:
- Camera (for progress photos)
- Storage (read/write images)
- Location (view issue locations)
- Internet (Supabase connection)

## Tech Stack

- Flutter 3.0+
- Supabase (Backend)
- Provider (State Management)
- OpenStreetMap (Maps)
- Google Fonts

## License

MIT
