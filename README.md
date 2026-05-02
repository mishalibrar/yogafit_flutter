# 🧘 YogaFit (Flutter)

<h3 align="center">🚀 A premium, feature-rich yoga engagement application built with Flutter & Firebase</h3>

<p align="center">
  <a href="https://github.com/mishalibrar">
    <img src="https://img.shields.io/badge/Developer-Mishal%20Ibrar-6366F1?style=for-the-badge&logo=github" alt="Developer" />
  </a>
  <a href="mailto:mishalibrar12@gmail.com">
    <img src="https://img.shields.io/badge/Email-Contact-A78BFA?style=for-the-badge&logo=gmail" alt="Email" />
  </a>
</p>

---

## 💡 About The Project  

**YogaFit** is a high-end mobile solution designed to elevate the yoga practice experience through modern technology and gamification. Built with **Flutter**, it provides a seamless cross-platform experience, while **Firebase** ensures real-time data synchronization and secure authentication.

The app features a **Lavender-centric premium aesthetic**, utilizing **Glassmorphism** and high-fidelity animations to create a calm yet engaging environment for users to track their progress, discover new poses, and maintain healthy streaks.

---

## 💼 Key Features  

- 🔐 **Secure Authentication:** Multi-method login including Email/Password and **Google Sign-In**, powered by Firebase Auth.
- ☁️ **Cloud Synchronization:** Real-time persistence for user profiles, practice history, and favorites using **Cloud Firestore**.
- 🏆 **Gamification System:** Dynamic streak tracking with automated reset logic and milestone-based user leveling (Beginner to Advanced).
- 🔔 **Hybrid Notification Engine:** Integrated **FCM** and **Local Notifications** for real-time alerts and scheduled streak reminders.
- 🧘 **Extensive Yoga Library:** Integration with a REST API to fetch diverse categories and detailed pose instructions.
- 🎨 **Premium UI/UX:** Stunning **Glassmorphism** cards, Material 3 components, and **Outfit** typography.
- 📈 **Progress Analytics:** Comprehensive history logging and session tracking to visualize practice consistency.
- ⭐ **Personalized Favorites:** Quick access to bookmarked poses and custom notification history.

---

## 🛠️ Tech Stack  

<p align="center">
  <img src="https://skillicons.dev/icons?i=flutter,dart,firebase,git" alt="Tech Stack" />
</p>

- **Framework:** Flutter (Material 3)
- **Language:** Dart
- **Backend:** Firebase Authentication, Cloud Firestore, FCM
- **State Management:** Riverpod (Provider-based architecture)
- **Routing:** GoRouter (Declarative navigation with Auth Guards)
- **Typography:** Google Fonts (Outfit)
- **Icons:** Lucide Icons
- **Formatting:** Intl & Timezone

---

## 🚀 Getting Started  

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your machine.
- [Firebase Project](https://console.firebase.google.com/) configured.
- Android Studio / VS Code with Flutter extensions.

### 2. Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/mishalibrar/yogafit_flutter.git
   cd yogafit_flutter
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Firebase Configuration:
   - Add your `google-services.json` to `android/app/`.
   - Add your `GoogleService-Info.plist` to `ios/Runner/`.
4. Run the application:
   ```bash
   flutter run
   ```

---

## 📂 Project Structure  

```bash
├── lib/
│   ├── core/           # Common utilities, services, and theme
│   │   ├── services/   # API, Firebase, and Notification handlers
│   │   ├── theme/      # Lavender-centric AppTheme configuration
│   │   └── constants/  # App-wide constants and color tokens
│   ├── features/       # Feature-driven modules (UI + Logic)
│   │   ├── auth/       # Authentication (Login, Signup, Providers)
│   │   ├── home/       # Main Dashboard, Poses, and History
│   │   ├── profile/    # User Profile, Settings, and Privacy
│   │   └── notifications/ # Notification Center UI
│   ├── widgets/        # Reusable UI components (Glass cards, etc.)
│   └── main.dart       # App entry point and GoRouter setup
├── assets/             # Images and local media
└── pubspec.yaml        # Project dependencies
```

---

## ⚡ Key Strengths  

- ✅ **Architecture:** Clean, feature-driven structure using Riverpod for unidirectional data flow.
- 🎨 **Aesthetics:** High-end design with glassmorphic elements and a calming lavender palette.
- 🔄 **Automation:** Smart notification system that triggers reminders 23 hours after the last practice to maintain streaks.
- 🔐 **Privacy & Security:** Secure data handling and state-protected routing.

---

## 📫 Contact  

- **Developer:** Mishal Ibrar
- **LinkedIn:** [Mishal Ibrar](https://www.linkedin.com/in/mishalibrar/)
- **Email:** mishalibrar12@gmail.com

---

<p align="center">
  ⚡ Building real apps, deploying real websites, solving real problems. ⚡
</p>
