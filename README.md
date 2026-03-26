# InsightForge — Flutter Respondent App

Real-time market research mobile app for survey respondents.  
Connects to the InsightForge Node.js/Express backend.

---

## Project Structure

```
lib/
├── main.dart                  # Entry point, auth gate
├── models/
│   └── models.dart            # Respondent, Task, Question, Response, Reward, HistoryItem
├── services/
│   ├── api_service.dart       # All HTTP calls to backend
│   └── auth_provider.dart     # Auth state management (Provider)
├── screens/
│   ├── login_screen.dart      # Login + Register
│   ├── home_screen.dart       # Home dashboard
│   ├── survey_screen.dart     # Live survey (MCQ, Text, Rating)
│   ├── other_screens.dart     # Tasks, History, Profile
│   └── main_shell.dart        # Bottom nav shell
├── widgets/
│   └── widgets.dart           # Shared UI components
└── utils/
    ├── theme.dart             # Colors, fonts, theme
    └── api_config.dart        # All API endpoint URLs
```

---

## Setup

### 1. Install Flutter
```bash
flutter doctor
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure backend URL
Open `lib/utils/api_config.dart` and update:
```dart
static const String baseUrl = 'http://YOUR_BACKEND_IP:3000/api';
```
- For Android emulator: `http://10.0.2.2:3000/api`
- For iOS simulator: `http://localhost:3000/api`
- For physical device: `http://YOUR_LAN_IP:3000/api`

### 4. Run the app
```bash
# Android
flutter run

# iOS
flutter run -d ios

# Chrome (for testing)
flutter run -d chrome
```

---

## Backend API Expected Endpoints

Your existing `routes.ts` handles studies/questions/responses.  
Add these additional endpoints for the mobile app:

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/login` | Login → returns `{ token, respondent_id }` |
| POST | `/api/auth/register` | Register new respondent |
| GET | `/api/respondent/profile` | Get current respondent profile |
| GET | `/api/tasks` | Get all tasks for respondent |
| GET | `/api/studies/:id/full` | Study + questions (already exists) |
| GET | `/api/questions/:studyId` | Questions for a study (already exists) |
| POST | `/api/responses` | Submit response (already exists) |
| GET | `/api/rewards` | Get respondent's rewards |
| POST | `/api/rewards/withdraw` | Request withdrawal |
| GET | `/api/respondent/history` | Participation history |

---

## Features

- **Authentication** — Secure login & registration with JWT tokens
- **Home Dashboard** — Stats, reward wallet, available tasks, recent activity
- **Task Browsing** — Filter by Survey / Photo / Audio with progress tracking
- **Live Survey Flow** — MCQ, text input, and 1-5 rating question types
- **Real API Integration** — All screens connect to your Node.js backend
- **History** — Grouped by month, shows completed/in-progress tasks
- **Profile** — Personal info, quality score, wallet summary

---

## Tech Stack

- **Flutter** 3.x + Dart
- **Provider** — state management
- **http** — API calls
- **flutter_secure_storage** — JWT token storage
- **google_fonts** — DM Sans + Syne typography
- **fl_chart** — Analytics charts (future use)
