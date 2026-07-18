# CLAUDE.md — Social App

Permanent project memory for Claude Code and contributors. Read this before
making changes.

---

## 1. Project Overview

A Flutter + Firebase social-media app: email/password auth with email
verification, a post feed (text + image, likes, comments/replies), one-to-one
chat, user profiles (avatar/cover, bio), light/dark theme, and FCM push
messaging.

- **Flutter** 3.44 / **Dart** 3.12 (SDK constraint `^3.7.2` in pubspec)
- **State management:** `flutter_bloc` (Cubit)
- **Backend:** Firebase — Auth, Cloud Firestore, Storage, Messaging

## 2. Architecture

Transitioning from "layered-by-type" to **feature-first + light Clean
layering**, while keeping Cubit. Dependency flow is one-directional:

```
presentation (screens, widgets, cubits)  ->  data (repositories)  ->  Firebase
```

- **UI and cubits never call `FirebaseFirestore/Storage/Auth` directly.** They
  go through a repository. (One temporary exception: comment operations still
  live in `SocialCubit` — see Technical Debt.)
- Repositories translate low-level errors into `core/errors/Failure`.

## 3. Folder Structure

Fully **feature-first**. Every feature is `features/<name>/{data,presentation}`;
everything reusable is under `core/`.

```
lib/
  core/
    cache/        cache_helper.dart            (SharedPreferences wrapper)
    constants/    constants.dart (global uId), custom_icons.dart,
                  firestore_collections.dart   (collection/field names)
    errors/       failure.dart                 (domain error + fromException)
    theme/        app_theme.dart               (AppTheme.lightTheme/darkTheme)
    utils/        app_logger.dart, language_utils.dart, custom_math.dart
    widgets/      components.dart, expandable_text.dart, conditional_builder.dart,
                  custom_*_progress_indicator.dart
  features/
    authentication/
      data/repo/           auth_repository.dart
      presentation/cubit/  login_/register_ cubit+states
      presentation/screens/login_screen.dart, register_screen.dart
    posts/
      data/models/         post_model.dart, comment_model.dart
      data/repo/           post_repository.dart
      presentation/screens/feeds_/comments_/new_post_screen.dart
    chat/
      data/models/         message_model.dart
      data/repo/           chat_repository.dart
      presentation/cubit/  chat_cubit.dart, chat_states.dart
      presentation/screens/chats_/chat_details_screen.dart
    users/
      data/models/         user_model.dart
      data/repo/           user_repository.dart
      presentation/screens/users_screen.dart
    profile/
      presentation/screens/settings_/edit_profile_screen.dart
    home/                  (app shell)
      presentation/cubit/  social_cubit.dart (SocialCubit), social_states.dart
      presentation/screens/layout_screen.dart
  main.dart, my_app.dart, firebase_options.dart   (kept at lib/ root)
docs/             AUDIT.md, REFACTOR_PLAN.md
```

> Empty `core` sub-areas from the spec (`services/`, `network/`, `routes/`,
> `localization/`, `helpers/`, `extensions/`) are created only when real code
> needs them.

## 4. Conventions

### Naming
- Files: `lower_case_with_underscores`. Classes: `UpperCamelCase`.
  Members: `lowerCamelCase`.
- Repositories: `<Feature>Repository`. Cubits: `<Feature>Cubit`. States:
  one class per state, suffixed `State`.

### Widgets
- Prefer `StatefulWidget` for any screen that owns a `TextEditingController`
  / `GlobalKey` and **dispose** it. Do not put mutable fields on a
  `StatelessWidget` (triggers `must_be_immutable` and leaks controllers).
- Use `const` constructors wherever possible.
- Provide a scoped cubit with `BlocProvider(create: ...)` when the cubit's
  lifetime should match the screen (see `ChatCubit` in `chat_details`).

### Repositories
- Constructor-inject Firebase instances with defaults:
  `PostRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;`
  — enables tests via `fake_cloud_firestore`/mocks.
- Every public method wraps its body and `throw Failure.fromException(error)`.
- Use `FirestoreCollections` / `FirestoreFields` constants — no magic strings.

### Cubits
- Take repositories via constructor (defaults for prod call sites).
- Emit a loading state, then success/error. Never expose Firebase types.
- Cancel `StreamSubscription`s in `close()`.

### Error handling
- Data layer throws `Failure` (has a user-friendly `message`).
- Cubits catch, `AppLogger.error(...)`, and emit an error state carrying the
  message. UI shows it (SnackBar / inline error state with retry).
- **Never** use `print`. Use `AppLogger` (no-op in release).

### Firestore strategy
- Collections: `user`, `posts`; sub-collections `likes`, `comments`,
  `chats/{peer}/messages`.
- Order posts by `dateTime` (stored as `DateTime.toString()`, lexicographically
  sortable). Feed shows newest-first by walking the list in reverse.
- Keep parallel lists `posts` / `postsId` / `likes` index-aligned; fetch
  per-post data with `Future.wait` (preserves order).
- Rebuild lists on each fetch/snapshot — never append (prevents duplicates).

### Authentication flow
1. `main()` reads cached `uId`; routes to `LayoutScreen` or `LoginScreen`.
2. `AuthRepository.login/register` wraps FirebaseAuth; `register` also writes
   the Firestore user doc.
3. `LayoutScreen` polls email verification; `SocialCubit.emailVerified()`
   marks the user doc verified.

## 5. Reusable Components
- `AppLogger` (logging), `Failure` (errors), `AppTheme` (theming).
- `shared/components.dart`: `defaultButton`, `defaultFormField`,
  `defaultTextButton`, `navigateTo/navigateToAndReplace`, `showSnakBar`,
  `defaultAppBar`.
- `shared/widgets/`: `ExpandableText`, `conditionalBuilder`, custom progress
  indicators.
- `CachedNetworkImageProvider` for all remote images.

## 6. Performance Guidelines
- Use `ListView.builder` (virtualized). Do **not** wrap a `shrinkWrap` list in
  a `SingleChildScrollView`.
- Cache remote images (`cached_network_image`); never raw `NetworkImage` for
  user content.
- Provide loading / empty / error states.
- Dispose controllers, animations, and stream subscriptions.
- (Pending) paginate Firestore reads with `limit` + `startAfter`.

## 7. Security Guidelines
- **Firestore/Storage rules are the real authorization boundary** — client
  checks are not enough. Rules files are NOT yet in the repo (see roadmap);
  add owner-based writes + auth-required reads before any real launch.
- Validate uploads (type/size) and input lengths.
- Firebase config (`google-services.json`, `firebase_options.dart`) is
  committed; this is acceptable only because security relies on Rules.

## 8. Things that should NEVER change without care
- Firestore document shapes in `models/*` `toMap()` (existing data depends on
  the exact keys). Add fields; don't rename/remove silently.
- `dateTime` stored as `DateTime.toString()` — ordering relies on this format.
- The dual-write chat model (message stored under both users' threads).
- Index alignment of `posts` / `postsId` / `likes`.

## 9. Technical Debt / Known Issues
- **`SocialCubit` is still large** (app shell: nav/theme/profile/posts/users +
  comments). Comment ops + `getRepliesStream` still hit Firestore directly.
- **God-cubit split incomplete.** `SocialCubit` (now at
  `features/home/presentation/cubit/social_cubit.dart`) still owns
  posts/users/profile/nav/theme + comments. Only `ChatCubit` extracted. Next:
  `PostsCubit`, `UsersCubit`, `ProfileCubit`, `AppCubit` (nav/theme), each with
  its own states, all provided at the root `MultiBlocProvider`. Until then the
  `posts`/`users`/`profile` features depend on the `home` cubit.
- **Feature move complete.** All screens/cubits/models/repos live under
  `features/<name>/{data,presentation}`; `modules/`, `shared/`, `layout/`,
  `chat_details/`, `cubit/`, `models/` folders were removed.
- `must_be_immutable` + `use_build_context_synchronously` warnings on
  `login/register/new_post/layout` screens (need StatefulWidget + `mounted`
  guards). ~10 analyzer infos/warnings remain (0 errors).
- Feed comment count uses a live `StreamBuilder` per row (route via
  `PostRepository.commentsCount`).
- Users tab (index 3) is a stub; the user list actually powers the Chats tab.

## 10. Completed Improvements (this refactor)
- Removed all `print` debug spam → `AppLogger`; deleted dead code and a
  duplicated `language_utils`; stricter lints; `dart fix` cleanup.
- Fixed critical bugs: duplicate-feed on refresh, message duplication +
  listener leak, like toggle (was write-only), createPost gated behind
  kDebugMode, index race in the feed. Removed broken `updatePostData`.
- Introduced `core/` (Failure, collection constants, theme, logger).
- Extracted repository layer (Post/User/Chat/Auth); cubits now inject repos.
- Extracted `ChatCubit`; moved auth to `features/authentication`.
- Image caching, feed virtualization + pull-to-refresh + empty/error states.

## 11. Roadmap / Pending Tasks (in priority order)
1. Add `firestore.rules` + `storage.rules`, wire into `firebase.json`.
2. Finish splitting `SocialCubit` (Posts/Users/Profile/App) + extract a
   `CommentRepository` / `CommentsCubit`.
3. Convert controller-owning screens to `StatefulWidget` + dispose; guard
   `BuildContext` across async gaps with `mounted`.
4. Pagination (`limit` + `startAfter`) for feed / users / messages.
5. Upload validation (type/size); post edit/delete; notifications screen;
   user search.
6. Tests: add `mocktail` + `fake_cloud_firestore`; unit-test repositories and
   cubits; widget-test the feed states.

## 12. How future code MUST be written
- New feature → `features/<name>/{data,presentation}`. Data access in a
  repository returning models/streams and throwing `Failure`. UI/cubit depend
  on the repository, never on Firebase directly.
- Emit loading→success/error states; surface errors via `Failure.message`.
- No `print`; use `AppLogger`. No magic Firestore strings; use the constants.
- `const` everything you can; `ListView.builder`; cache images; dispose
  everything; keep parallel lists index-aligned or (preferred) model a single
  list of a combined type (`PostWithMeta`).
- Run `flutter analyze` (keep it at 0 errors) and a debug build before
  committing. Keep commits small and stage-scoped.
