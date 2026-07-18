# Improvement Cycle

Date: 2026-07-19

## Objective

Reorganize the project into a professional **Feature-First MVVM** architecture
without changing any behavior. Cubits act as the ViewModel (VM) layer.
Goal: move every file into the target `core/` + `features/<name>/{data,presentation}`
structure while preserving 100% of features, screens, UI/UX, navigation,
Firebase interactions, and business rules. **File moves + import fixes only.**

---

## Analysis

**Original organization** (layered-by-type, mixed with a partial feature-first
start from a previous cycle):

- `lib/cubit/` — `cubit.dart` (the shared `SocialCubit` app shell) + `states.dart`.
- `lib/models/` — `user/post/comment/message` models (shared across the app).
- `lib/modules/` — legacy "presentation" screens: `feeds`, `chats`, `users`,
  `settings`, `new_post`, `edit_profile`, `feeds/comments`.
- `lib/layout/` — `layout_screen.dart` (bottom-nav shell).
- `lib/chat_details/` — `chat_details_screen.dart` (orphan folder).
- `lib/shared/` — reusable widgets, components, cache, constants, utils, style.
- `lib/features/` — only `authentication` (data + flat presentation) and `chat`
  (data + flat presentation) were partially feature-first; repositories sat
  directly in `data/` (not `data/repo/`), cubits/states/screens sat flat in
  `presentation/` (not in `cubit/` and `screens/`).

**Problems discovered:**
- Two organization styles coexisted (type-based `modules/shared/models/cubit`
  vs. feature-first `features/`), making the layout inconsistent.
- Reusable code lived under `shared/` instead of `core/`.
- Models and repositories were not grouped by feature.
- Feature presentation was flat — no `cubit/` and `screens/` separation.
- One orphan folder (`chat_details/`) and a separate `layout/` folder.

**Migration strategy:** move one logical group per stage, rewrite imports, run
`flutter analyze` after each stage, never continue while broken, commit each
stage. Relative imports were first normalized to `package:` imports so path
rewrites were uniform. No cubit/repository/Firebase/business/UI code was
rewritten — only relocated. The shared `SocialCubit` (a known, documented god
cubit) was **not split** (out of scope); it was relocated intact into a `home`
shell feature.

---

## Migration Stages

- **Stage A — core consolidation:** `shared/*` → `core/*`.
- **Stage B — models:** `models/*` → `features/*/data/models/`.
- **Stage C — repositories:** `features/*/data/*_repository.dart` → `.../data/repo/`.
- **Stage D — cubits:** auth/chat/social cubits + states → `.../presentation/cubit/`
  (shared `SocialCubit` → `features/home`).
- **Stage E — screens:** all screens → `features/*/presentation/screens/`;
  removed empty legacy dirs.
- **Stage F — verify + report:** full `flutter analyze` + debug build; this report.

Each stage is its own git commit (`arch-A` … `arch-E`).

---

## Files Moved

### Core (Stage A)
```
lib/shared/cache_helper.dart                          -> lib/core/cache/cache_helper.dart
lib/shared/constants.dart                             -> lib/core/constants/constants.dart
lib/shared/style/custom_icons.dart                    -> lib/core/constants/custom_icons.dart
lib/shared/components.dart                            -> lib/core/widgets/components.dart
lib/shared/widgets/conditional_builder.dart           -> lib/core/widgets/conditional_builder.dart
lib/shared/widgets/custom_circular_progress_indicator.dart  -> lib/core/widgets/...
lib/shared/widgets/custom_rectangular_progress_indicator.dart -> lib/core/widgets/...
lib/shared/widgets/expandable_text.dart               -> lib/core/widgets/expandable_text.dart
lib/shared/utils/language_utils.dart                  -> lib/core/utils/language_utils.dart
lib/shared/custom_math.dart                           -> lib/core/utils/custom_math.dart
```
Why: all of these are reusable across multiple features, so they belong in `core`.

### Models (Stage B)
```
lib/models/post_model.dart      -> lib/features/posts/data/models/post_model.dart
lib/models/comment_model.dart   -> lib/features/posts/data/models/comment_model.dart
lib/models/message_model.dart   -> lib/features/chat/data/models/message_model.dart
lib/models/user_model.dart      -> lib/features/users/data/models/user_model.dart
```
Why: each model is owned by the feature that primarily defines it.

### Repositories (Stage C)
```
lib/features/authentication/data/auth_repository.dart -> .../authentication/data/repo/auth_repository.dart
lib/features/posts/data/post_repository.dart          -> .../posts/data/repo/post_repository.dart
lib/features/users/data/user_repository.dart          -> .../users/data/repo/user_repository.dart
lib/features/chat/data/chat_repository.dart           -> .../chat/data/repo/chat_repository.dart
```
Why: target structure nests repositories under `data/repo/`.

### Cubits + States (Stage D)
```
lib/features/authentication/presentation/login_cubit.dart     -> .../presentation/cubit/login_cubit.dart
lib/features/authentication/presentation/login_states.dart    -> .../presentation/cubit/login_states.dart
lib/features/authentication/presentation/register_cubit.dart  -> .../presentation/cubit/register_cubit.dart
lib/features/authentication/presentation/register_states.dart -> .../presentation/cubit/register_states.dart
lib/features/chat/presentation/chat_cubit.dart                -> .../chat/presentation/cubit/chat_cubit.dart
lib/features/chat/presentation/chat_states.dart               -> .../chat/presentation/cubit/chat_states.dart
lib/cubit/cubit.dart                                          -> lib/features/home/presentation/cubit/social_cubit.dart
lib/cubit/states.dart                                         -> lib/features/home/presentation/cubit/social_states.dart
```
Why: MVVM VM layer belongs in `presentation/cubit/`. `cubit.dart`/`states.dart`
were renamed to `social_cubit.dart`/`social_states.dart` to match the
`feature_cubit`/`feature_states` convention (the only renames in this cycle,
and they were necessary).

### Screens (Stage E)
```
lib/features/authentication/presentation/login_screen.dart    -> .../screens/login_screen.dart
lib/features/authentication/presentation/register_screen.dart -> .../screens/register_screen.dart
lib/modules/feeds/feeds_screen.dart          -> lib/features/posts/presentation/screens/feeds_screen.dart
lib/modules/feeds/comments_screen.dart       -> lib/features/posts/presentation/screens/comments_screen.dart
lib/modules/new_post/new_post_screen.dart    -> lib/features/posts/presentation/screens/new_post_screen.dart
lib/modules/chats/chats_screen.dart          -> lib/features/chat/presentation/screens/chats_screen.dart
lib/chat_details/chat_details_screen.dart    -> lib/features/chat/presentation/screens/chat_details_screen.dart
lib/modules/users/users_screen.dart          -> lib/features/users/presentation/screens/users_screen.dart
lib/modules/settings/settings_screen.dart    -> lib/features/profile/presentation/screens/settings_screen.dart
lib/modules/edit_profile/edit_profile_screen.dart -> lib/features/profile/presentation/screens/edit_profile_screen.dart
lib/layout/layout_screen.dart                -> lib/features/home/presentation/screens/layout_screen.dart
```
Why: every screen belongs to its feature's `presentation/screens/`. Empty legacy
folders (`modules/`, `layout/`, `chat_details/`, `cubit/`, `shared/`, `models/`,
plus untracked empty placeholders `modules/Notifications`, `modules/searche`)
were removed.

> `lib/main.dart`, `lib/my_app.dart`, and the generated `lib/firebase_options.dart`
> intentionally stay at the `lib/` root (app entry points / generated file).

---

## Core Organization

Everything moved into `core/` is reusable across features:

- `core/cache/cache_helper.dart` — SharedPreferences wrapper (used app-wide).
- `core/constants/constants.dart` — global `uId`.
- `core/constants/custom_icons.dart` — Fontello icon code points.
- `core/constants/firestore_collections.dart` — collection/field names (pre-existing).
- `core/theme/app_theme.dart` — light/dark themes (pre-existing).
- `core/errors/failure.dart` — domain error type (pre-existing).
- `core/utils/app_logger.dart` — logging (pre-existing).
- `core/utils/language_utils.dart` — RTL text detection helper.
- `core/utils/custom_math.dart` — math helper utility.
- `core/widgets/components.dart` — shared UI builders (buttons, form fields,
  snackbar, navigation helpers).
- `core/widgets/{conditional_builder, expandable_text, custom_circular_progress_indicator,
  custom_rectangular_progress_indicator}.dart` — reusable widgets.

Empty target folders from the spec that have no content yet (`services/`,
`network/`, `helpers/`, `routes/`, `localization/`, `extensions/`) were **not**
created empty — they will be added when real code needs them.

---

## Features Organization

- **authentication** — data/repo: `auth_repository`. presentation/cubit:
  `login_cubit/states`, `register_cubit/states`. presentation/screens:
  `login_screen`, `register_screen`. (No own model; uses `users` model.)
- **posts** — data/models: `post_model`, `comment_model`. data/repo:
  `post_repository`. presentation/screens: `feeds_screen`, `comments_screen`,
  `new_post_screen`. (Uses the shared `SocialCubit` from `home` — see Remaining.)
- **chat** — data/models: `message_model`. data/repo: `chat_repository`.
  presentation/cubit: `chat_cubit/states`. presentation/screens: `chats_screen`,
  `chat_details_screen`.
- **users** — data/models: `user_model`. data/repo: `user_repository`.
  presentation/screens: `users_screen`.
- **profile** — presentation/screens: `settings_screen`, `edit_profile_screen`.
  (Uses the shared `SocialCubit`; no own data yet.)
- **home** (app shell) — presentation/cubit: `social_cubit`, `social_states`.
  presentation/screens: `layout_screen`.

> No feature currently needs a `presentation/screens/widgets/` folder; per-screen
> private widgets are still declared inline. They can be extracted later.

---

## Verification

✓ `flutter analyze` passes — **0 errors** (10 pre-existing informational
  warnings remain, unchanged by this cycle; they only moved with their files:
  `must_be_immutable` / `use_build_context_synchronously` / `unawaited_futures`
  on login/register/new_post/layout).
✓ No broken imports — every old path rewritten; grep confirms no references to
  `shared/`, `modules/`, `models/`, `cubit/`, `layout/`, `chat_details/` remain.
✓ Debug APK builds successfully (`√ Built build\app\outputs\flutter-apk\app-debug.apk`).
✓ No runtime logic changed — moves + imports only.
✓ No UI changed.
✓ No UX changed.
✓ No navigation changed.
✓ No business logic changed.
✓ No Firebase behavior changed.

---

## Remaining Improvements

Intentionally postponed (out of this cycle's scope):

1. **Split the shared `SocialCubit`** (in `features/home`) into per-feature
   cubits (`PostsCubit`, `UsersCubit`, `ProfileCubit`, plus an app/nav/theme
   cubit). Until then, `posts`/`users`/`profile` screens depend on the `home`
   cubit — an unavoidable cross-feature dependency given "do not rewrite cubits".
2. **Comment operations** still live in `SocialCubit` (no `CommentRepository`).
3. **Pre-existing analyzer warnings**: convert `login/register/new_post` to
   `StatefulWidget` + dispose controllers; guard `BuildContext` across async gaps.
4. Extract per-screen private widgets into `presentation/screens/widgets/`.
5. Empty `core` sub-areas (`services/`, `network/`, `routes/`, `localization/`,
   `helpers/`, `extensions/`) to be populated when needed.

---

## Questions For Project Owner

None.

---

## Suggested Next Cycle

**Split `SocialCubit` into per-feature cubits.** It is the single biggest
remaining architectural issue: the `home` shell cubit still owns posts, users,
and profile logic, which forces cross-feature dependencies and prevents the
`posts`/`users`/`profile` features from being truly independent. Extracting
`PostsCubit`, `UsersCubit`, and `ProfileCubit` (each with its own states,
provided at the root `MultiBlocProvider`) would complete the Feature-First MVVM
separation.
