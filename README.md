# Volenta - Community Connect

## 1. App Name
**Volenta - Community Connect**

## 2. App Description
**Volenta - Community Connect** is a cross-platform Flutter mobile application designed to connect local volunteers, students, NGOs, and community administrators in one unified platform. Built with a clean blue-and-white Material 3 interface, Volenta makes it effortless to discover neighborhood volunteer opportunities, join environmental and local drives, coordinate with authorized NGO organizers, and track personal community impact.

## 3. Key Features
- **Animated Launch & Onboarding**: Branded blue-gradient splash screen with loading animation that transitions automatically into a 3-step onboarding flow (*Volunteer Opportunities*, *Community Connections*, *Helping People*) with `Skip`, `Next`, and `Get Started` controls.
- **Firebase Authentication**: Email/password registration, sign-in, password reset dialog, logout, inline error/success banners, and shared form validation.
- **4-Role Access Control (RBAC)**: Dedicated workflows and route guards for **Volunteer**, **Student**, **NGO**, and **Admin** roles.
- **Smart Volunteer Matching**: Scores and recommends opportunities based on each user's **skills**, **interests**, and **location** (`MatchingService`).
- **Explore & Multi-Criteria Filtering**: Search opportunities by keyword and filter by **category**, **date**, and **required skills**.
- **Detailed Opportunity & Application Lifecycle**: View organization details, activity description, date, location, and required skills; apply (`Pending`), view status (`Pending`, `Approved`, `Completed`, `Cancelled`), and cancel applications when permitted.
- **NGO Management Dashboard**: Create, edit, and delete volunteer opportunities, and review or approve/decline volunteer applicants.
- **Admin Control Center**: View platform statistics cards (*Users*, *Verified NGOs*, *Opportunities*, *Open Reports*, *Activities*) and manage users, NGO verification, opportunities, reports, and community activities.
- **Community Events**: Dedicated sections for **Environmental Programs** and **Local Volunteering Events** with RSVP capacity bars.
- **In-App Messaging**: Direct chat threads between volunteers and authorized NGO organizers with message history and timestamps.
- **Notification System**: Typed alerts (*Update*, *New Opportunity*, *Activity Reminder*), history filtering, tap-to-mark-read, and live unread badges.
- **Editable Profile**: Customize profile photo preset, full name, email, phone, location, skills, and interests with local and cloud persistence.
- **5-Tab Bottom Navigation**: Functional **Home**, **Explore**, **My Activities**, **Notifications**, and **Profile** tabs.

## 4. Technology Stack / Technical Aspects
- **Framework & Language**: Flutter (`3.47+`) & Dart (`SDK ^3.10.0`)
- **UI & Design System**: Material 3 (`AppTheme` blue-and-white light/dark themes, responsive `ResponsiveBody` constraints, `AnimatedSwitcher` & `AnimatedContainer` transitions)
- **State Management**: `provider` (`AuthProvider`, `CommunityProvider`)
- **Authentication**: `firebase_core` & `firebase_auth` (Email/Password + Reset + Error Mapping)
- **Database & Local Storage**: `cloud_firestore` (collections: `users`, `ngos`, `opportunities`, `applications`, `notifications`, `messages`) and `shared_preferences`
- **Testing & Quality**: `flutter_test` (19 passing unit and widget tests) and `flutter_lints` (`flutter analyze` with zero issues)

## 5. End-User Benefits
- **For Volunteers**: Quickly find nearby opportunities matched to their skills and interests, apply in one tap, and track service hours.
- **For Students**: Safely discover structured learning and community service drives with clear status tracking.
- **For NGOs**: Publish and update volunteer drives in seconds, manage applicant pipelines, and communicate directly with volunteers.
- **For Administrators**: Maintain platform trust through NGO verification, user status management, report resolution, and real-time statistics.

## 6. Project Outcomes
- Delivered a modular, maintainable Flutter codebase following clean separation of concerns (`models`, `services`, `providers`, `screens`, `widgets`, `routes`, `theme`, `utils`).
- Implemented end-to-end RBAC enforcement and resilient Firestore CRUD wrappers that gracefully handle offline or unconfigured environments.
- Achieved **0 analyzer issues** (`flutter analyze`) and **19/19 passing tests** (`flutter test`) covering onboarding, auth, RBAC, matching, CRUD, chat, notifications, and navigation.

---

## Installation Steps

### Prerequisites
- Flutter SDK (`3.47.x` or later) and Dart SDK (`3.10.0` or later)
- Android Studio / VS Code with Flutter & Dart extensions
- A connected Android device, emulator, or desktop/web target

### Run Locally
```bash
# 1. Clone the repository
git clone https://github.com/vendhan25bscit-hub/community_connect.apk.git
cd community_connect.apk/Source-Code

# 2. Install dependencies
flutter pub get

# 3. Verify static analysis and tests
flutter analyze
flutter test

# 4. Run the application
flutter run
```

---

## Firebase Setup
Volenta includes safe fallbacks so UI previews and tests run out of the box. To connect to a live Firebase project:
1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** -> **Sign-in method** -> **Email/Password**.
3. Create a **Cloud Firestore** database and ensure collections exist or are writable for:
   - `users`, `ngos`, `opportunities`, `applications`, `notifications`, `messages`
4. Register an Android app using package name `com.volenta.community_connect`.
5. Download `google-services.json` and place it at:
   ```text
   Source-Code/android/app/google-services.json
   ```
   *(Alternatively, run `flutterfire configure` inside `Source-Code/`.)*

---

## Project Structure
```text
greatest/
├── README.md
├── Source-Code/
│   ├── .vscode/launch.json          # VS Code run configurations
│   ├── pubspec.yaml                 # Volenta dependencies & SDK config
│   ├── lib/
│   │   ├── main.dart                # Firebase init & app entry point
│   │   ├── app.dart                 # VolentaApp & 5-tab VolentaShell
│   │   ├── core/                    # AppConstants & layout constants
│   │   ├── models/                  # Opportunity, CommunityEvent, CommunityMember,
│   │   │                            # UserRole, VolunteerApplication, ChatMessage,
│   │   │                            # CommunityNotification, AdminRecords
│   │   ├── providers/               # AuthProvider, CommunityProvider
│   │   ├── routes/                  # AppRoutes (named routes & RBAC paths)
│   │   ├── screens/                 # Splash, Onboarding, Login, Register,
│   │   │                            # Dashboards (Volunteer/NGO/Admin), Explore,
│   │   │                            # OpportunityDetail, MyActivities, Events,
│   │   │                            # Chat, Notifications, Profile, EditProfile
│   │   ├── services/                # AuthService, FirestoreService,
│   │   │                            # CommunityService, MatchingService
│   │   ├── theme/                   # Material 3 blue-and-white AppTheme
│   │   ├── utils/                   # Form Validators
│   │   └── widgets/                 # PostCard, EventCard, OpportunityCard,
│   │                            # RoleGuard, RoleSelector, StatBadge,
│   │                            # AppHeroBanner, AppStates, ResponsiveBody
│   └── test/
│       └── widget_test.dart         # 19 unit & widget tests
└── assets/
    └── screenshots/
        └── 01-app-shell.png
```

---

## Screenshots
| App Shell & Community Feed |
| :---: |
| ![Volenta App Shell](assets/screenshots/01-app-shell.png) |
