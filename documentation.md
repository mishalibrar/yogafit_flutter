# YogaFit: Technical Documentation & Architecture Guide

YogaFit is a premium Flutter application designed for high-end user engagement through yoga practice. This document provides a deep-dive into the technical implementation, architectural patterns, and business logic of the app.

---

## 🏛 1. Architecture & Design Patterns

### Feature-Driven Structure
The codebase is organized by **Features**, ensuring that all components (UI, Providers, Services) related to a specific domain (e.g., `auth`, `home`) are co-located. This improves maintainability and scalability.

### Unidirectional Data Flow (UDF)
The app leverages **Riverpod** for state management, enforcing a clean separation between UI and Business Logic:
1.  **Services**: Handle raw data operations (API calls, Firestore interactions).
2.  **Providers**: Transform raw data into reactive streams/states for the UI.
3.  **UI Components**: Consume providers and trigger actions through services.

---

## ☁️ 2. Database & Schema (Firestore)

The app uses a hierarchical structure in Cloud Firestore to store user-centric data efficiently.

### `users` Collection
Each user document (`uid`) contains:
- `username`: String
- `email`: String
- `currentStreak`: Integer (Consecutive days practiced)
- `lastPracticeDate`: Timestamp
- `totalPosesCompleted`: Integer
- `totalMinutesPracticed`: Double
- `userLevel`: String ("Beginner", "Intermediate", "Advanced")
- `fcmToken`: String (For push notifications)

#### Sub-collections:
- **`history`**: Logs each practice session.
  - Fields: `poseId`, `poseName`, `durationSeconds`, `timestamp`.
- **`favorites`**: Stores bookmarked poses.
  - Fields: Entire pose object + `favoritedAt`.
- **`notifications`**: Localized notification center history.
  - Fields: `title`, `body`, `sentTime`, `isRead`, `data`.

---

## 🔔 3. Notification Engine (`NotificationService`)

The notification system is a hybrid of **Firebase Cloud Messaging (FCM)** and **Flutter Local Notifications**.

### Key Components:
- **Initialization**: Configures high-importance Android channels and Darwin (iOS) settings. Initializes timezone data for scheduled reminders.
- **Background Handling**: Uses `@pragma('vm:entry-point')` to handle background messages, ensuring notifications are saved to Firestore even when the app is terminated.
- **Internal Notifications**: A custom system that mirrors remote notifications into the Firestore `notifications` sub-collection, allowing for a synced notification center across devices.
- **Scheduled Reminders**: `scheduleStreakReminder()` uses `zonedSchedule` to alert users 23 hours after their last practice, helping them maintain their streak.

---

## 🧘 4. Gamification & Logic (`HistoryService`)

The core of user engagement lies in the `HistoryService`.

### Streak Calculation Algorithm
1.  Compares `now` with `lastPracticeDate`.
2.  If the difference is exactly **1 day**, the streak increments.
3.  If the difference is **> 1 day**, the streak resets to 1.
4.  If the difference is **0 days** (same day practice), the streak remains unchanged.

### Leveling Formula
Users are leveled based on `totalPosesCompleted`:
- **Beginner**: 0-10 poses.
- **Intermediate**: 11-50 poses.
- **Advanced**: 50+ poses.

### Milestone Triggers
- **Time Milestones**: Triggered every 5 hours of total practice time.
- **Streak Milestones**: Triggered on day 1, and then every multiple of 3 days.

---

## 🧭 5. Navigation & Routing (`GoRouter`)

The app uses **GoRouter** for declarative navigation, allowing for deep linking and protected routes.

### Auth Guard
A `redirect` logic is implemented in `main.dart`:
- Unauthenticated users are forced to `/login`.
- Authenticated users are prevented from accessing `/login` or `/signup` and redirected to `/`.

### Nested Navigation (`ShellRoute`)
The `MainScaffold` wraps the primary feature screens, providing a persistent `CustomBottomNav`. The bottom bar is intelligently hidden on detail screens (like `/category` or `/pose`) by checking the current route location.

---

## 🎨 6. Premium UI System

### Glassmorphism Implementation
The `YogaGlassCard` widget uses a combination of:
- `BackdropFilter` with `ImageFilter.blur` for the frosted glass effect.
- `LinearGradient` with semi-transparent colors.
- `BoxShadow` with low spread and opacity for a floating effect.

### Theme Tokens (`AppColors`)
- Uses a **Lavender-centric** palette (`0xFFFFEAFF` background) to promote calmness.
- High-contrast text (`0xFF2F2F2F`) ensures accessibility.

---

## 🛠 7. Provider Dependencies

The Riverpod graph is highly integrated:
- **`authStateProvider`**: The root of user-dependent data.
- **`userProfileProvider`**: Watches `authStateProvider` and streams Firestore data.
- **`historyProvider` & `favoritesProvider`**: Depend on `Ref` to access the current user's UID and trigger state-dependent side effects (like updating notifications after a practice).

---

## 📦 8. API Integration (`YogaApiService`)

Integrates with an external REST API for yoga content:
- **`getAllCategories()`**: Fetches the top-level yoga styles.
- **`getCategoryById()`**: Supports filtering by difficulty level (`beginner`, `intermediate`, `expert`).
- **Data Transformation**: The `categoriesProvider` enriches raw API data with fallback images and mapping to typed Dart maps.
