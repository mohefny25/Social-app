<h1 align="center">Social App</h1>

<p align="center">
  A Flutter + Firebase social media application — authentication, a post feed with
  likes and comments, one-to-one chat, and user profiles — built with a clean
  <b>Feature-First MVVM</b> architecture.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage%20%7C%20FCM-FFCA28?logo=firebase&logoColor=black">
  <img alt="State" src="https://img.shields.io/badge/State-flutter__bloc%20(Cubit)-8E24AA">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-green">
</p>

---

## 📖 Description

**Social App** is a portfolio-quality social media client. Users register with
email/password (with email verification), share text and image posts, like and
comment (with replies), chat one-to-one in real time, and manage a profile with
an avatar, cover photo, and bio. It supports light/dark themes and Firebase Cloud
Messaging push notifications.

The codebase follows a **Feature-First MVVM** architecture: each feature owns its
data and presentation layers, Cubits act as the ViewModel, and all Firebase access
is isolated behind repositories.

---

## ✨ Features

- 🔐 **Authentication** — email/password sign-up & login with email verification
- 📰 **Feed** — text + image posts, newest-first, pull-to-refresh, empty/error states
- ❤️ **Likes** — like/unlike with optimistic UI updates
- 💬 **Comments** — comments and threaded replies, with comment likes
- 🗨️ **Chat** — real-time one-to-one messaging
- 👤 **Profiles** — avatar, cover photo, bio; edit profile
- 🌗 **Theming** — light and dark mode
- 🔔 **Push notifications** — Firebase Cloud Messaging
- 🖼️ **Image caching** — cached network images for smooth scrolling

---

## 🏗️ Architecture

**Feature-First MVVM** with a one-directional dependency flow:

```
presentation (screens, widgets, cubits)  →  data (repositories)  →  Firebase
```

- **Cubit = ViewModel.** UI observes state; it never talks to Firebase directly.
- **Repositories** own all Firebase (Firestore/Storage/Auth) access and translate
  low-level errors into a domain `Failure` type.
- **`core/`** holds everything reusable across features (theme, widgets, cache,
  constants, errors, utils).

---

## 📁 Folder Structure

```
lib/
  core/
    cache/        cache_helper.dart
    constants/    constants.dart, custom_icons.dart, firestore_collections.dart
    errors/       failure.dart
    theme/        app_theme.dart
    utils/        app_logger.dart, language_utils.dart, custom_math.dart
    widgets/      components.dart, expandable_text.dart, conditional_builder.dart, ...
  features/
    authentication/
      data/repo/            auth_repository.dart
      presentation/cubit/   login_/register_ cubit + states
      presentation/screens/ login_screen.dart, register_screen.dart
    posts/
      data/models/          post_model.dart, comment_model.dart
      data/repo/            post_repository.dart
      presentation/screens/ feeds_/comments_/new_post_screen.dart
    chat/
      data/models/          message_model.dart
      data/repo/            chat_repository.dart
      presentation/cubit/   chat_cubit.dart, chat_states.dart
      presentation/screens/ chats_/chat_details_screen.dart
    users/
      data/models/          user_model.dart
      data/repo/            user_repository.dart
      presentation/screens/ users_screen.dart
    profile/
      presentation/screens/ settings_/edit_profile_screen.dart
    home/                   (app shell: bottom nav + shared SocialCubit)
      presentation/cubit/   social_cubit.dart, social_states.dart
      presentation/screens/ layout_screen.dart
  main.dart, my_app.dart, firebase_options.dart
```

---

## 🧰 Tech Stack

| Area | Technology |
|------|-----------|
| Framework | Flutter 3.44 / Dart 3.12 |
| State management | `flutter_bloc` (Cubit) |
| Backend | Firebase — Auth, Cloud Firestore, Storage, Cloud Messaging |
| Local storage | `shared_preferences` |
| Media | `image_picker`, `cached_network_image` |

---

## 📸 Screenshots

### 🌞 Light Theme

| News Feed | New Post | Chats |
|:---:|:---:|:---:|
| <img src="docs/screenshots/light/news_feed.png" width="230"/> | <img src="docs/screenshots/light/new_post.png" width="230"/> | <img src="docs/screenshots/light/chats.png" width="230"/> |

| Profile | Edit Profile | Profile Updated |
|:---:|:---:|:---:|
| <img src="docs/screenshots/light/profile.png" width="230"/> | <img src="docs/screenshots/light/change_profile.png" width="230"/> | <img src="docs/screenshots/light/profile_changed.png" width="230"/> |

| Email Verification |
|:---:|
| <img src="docs/screenshots/light/confirm_your_email.png" width="230"/> |

### 🌙 Dark Theme

| Login | Register | News Feed |
|:---:|:---:|:---:|
| <img src="docs/screenshots/dark/login.png" width="230"/> | <img src="docs/screenshots/dark/register.png" width="230"/> | <img src="docs/screenshots/dark/news_feed.png" width="230"/> |

| Posts in Feed | Profile |
|:---:|:---:|
| <img src="docs/screenshots/dark/posts_in_news_feed.png" width="230"/> | <img src="docs/screenshots/dark/profile.png" width="230"/> |

---

## 🚀 Getting Started

### Requirements

- Flutter SDK **3.44+** (Dart **3.12+**)
- A Firebase project
- Android Studio / Xcode for device or emulator builds

### Installation

```bash
git clone https://github.com/mohefny25/Social-app.git
cd Social-app
flutter pub get
```

### Firebase Setup

This repository ships the author's **public client** configuration
(`android/app/google-services.json`, `lib/firebase_options.dart`). To run against
your own backend, replace them with your project's configuration:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Install the FlutterFire CLI and configure the app:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This regenerates `lib/firebase_options.dart` and the platform config files.
3. In the Firebase Console, enable:
   - **Authentication** → Email/Password
   - **Cloud Firestore**
   - **Storage**
   - **Cloud Messaging** (optional, for push notifications)
4. Add **Firestore & Storage security rules** before any real deployment
   (owner-based writes, auth-required reads). _Rules are not yet included in this
   repo — see the **Roadmap** section below._

> **Note:** Firebase client keys in `google-services.json` / `firebase_options.dart`
> are not secrets; access is meant to be controlled by security rules.

### Run

```bash
flutter run
```

Analyze and build:

```bash
flutter analyze
flutter build apk --debug
```

---

## 📦 Key Packages

- [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) — state management (Cubit)
- [`firebase_core`](https://pub.dev/packages/firebase_core),
  [`firebase_auth`](https://pub.dev/packages/firebase_auth),
  [`cloud_firestore`](https://pub.dev/packages/cloud_firestore),
  [`firebase_storage`](https://pub.dev/packages/firebase_storage),
  [`firebase_messaging`](https://pub.dev/packages/firebase_messaging)
- [`cached_network_image`](https://pub.dev/packages/cached_network_image)
- [`shared_preferences`](https://pub.dev/packages/shared_preferences)
- [`image_picker`](https://pub.dev/packages/image_picker)

---

## 🌟 Project Highlights

- Clean **Feature-First MVVM** with a repository layer and domain `Failure` type.
- No Firebase calls in the UI — everything flows through repositories.
- Virtualized feed, image caching, and proper loading / empty / error states.
- `AppLogger` instead of `print`; centralized theme and Firestore constants.

---

## 🗺️ Roadmap

Planned improvements:

- Add `firestore.rules` + `storage.rules`.
- Finish splitting the shared `SocialCubit` into per-feature cubits.
- Pagination for feed / users / messages.
- Unit & widget tests.

---

## 👤 Author

**Mohammed Hefny**
GitHub: [@mohefny25](https://github.com/mohefny25)

## 📂 Repository

[https://github.com/mohefny25/Social-app](https://github.com/mohefny25/Social-app)

## 📄 License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for details.
