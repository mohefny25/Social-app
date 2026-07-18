# Profile Flow — Bug Fix Cycle

Date: 2026-07-19

## Root Cause

Both bugs have a **single root cause**: after a login performed *within the app
session*, `SocialCubit.userModel` stays `null`.

Data flow traced end-to-end:

1. `main()` reads the cached id into the global `uId` (`core/constants/constants.dart`)
   **once at cold start**, then builds `MyApp`.
2. `MyApp` creates the root `SocialCubit()..getUserData()..emailVerified()..getPosts()`
   — a **single** `SocialCubit` instance for the whole app.
3. `getUserData()` used the global `uId`. When the app starts **logged-out**,
   `uId` is empty, so the one startup call is effectively `getUser('')`, which
   fails (an empty Firestore document path throws) → `userModel` remains `null`.
4. The user logs in. `login_screen` saves the uid to **cache** and navigates to
   `LayoutScreen`, but it does **not** update the in-memory global `uId` and does
   **not** re-run `getUserData()`. (Login must not be modified.)
5. Result: the already-created root `SocialCubit` still has `userModel == null`
   and a stale empty `uId` for the rest of the session.

So the profile only worked on a *cold relaunch while already logged in* (where
`main()` sets `uId` before the startup fetch) — which is why the bug looked
intermittent.

## Why The Default Values Were Shown

`settings_screen.dart` renders from `cubit.userModel` with fallback defaults:

```dart
userModel?.name  ?? "user"
userModel?.bio   ?? "bio ..."
userModel?.image ?? "<default avatar url>"
userModel?.cover ?? "<default cover url>"
```

Because `userModel` was `null` (root cause above), every field fell back to its
placeholder — the real Firestore user document was never loaded into the cubit
for a session that logged in.

## Why Update Failed

`updateUserData()` builds the update payload from the current user:

```dart
UserModel(uId: userModel?.uId, ...)   // userModel == null  ->  uId == null
```

and `UserRepository.updateUser` calls `_users.doc(user.uId).update(...)`. With
`uId == null`/empty the Firestore document reference is invalid, so the write
throws and the profile is never updated. The image paths have the same failure:
`uploadProfileImage` / `uploadCoverImage` both finish by calling
`updateUserData`, so they failed for the identical reason. (The upload +
Firestore-update + `getUserData()` refresh logic itself was correct; it never
had a valid `uId` to act on.)

## Exact Fixes Applied

Two minimal edits. No login/register changes, no refactor, no moved/renamed
files, no UI/UX/navigation/architecture/Firebase-structure changes.

**1. `lib/features/home/presentation/cubit/social_cubit.dart` — `getUserData()`**
Resolve the uid from the live FirebaseAuth session (via the already-injected
`AuthRepository`), falling back to the cached global, and keep the global in sync:

```dart
final id = _authRepository.currentUser?.uid ?? uId ?? '';
uId = id;
userModel = await _userRepository.getUser(id);
```

This guarantees `getUserData()` always uses the currently signed-in user's uid,
even when the login happened in-session and the global `uId` was never updated.

**2. `lib/features/home/presentation/screens/layout_screen.dart` — `initState()`**
Re-fetch the user when the authenticated shell mounts (this happens both after
login and on relaunch), so `userModel` is populated for the session:

```dart
SocialCubit.get(context).getUserData();
```

Together: after login, `LayoutScreen` triggers `getUserData()`, which now reads
the correct uid from FirebaseAuth → `userModel` is populated → the Profile shows
real data (Bug 1) and Edit Profile has a valid `uId` to update (Bug 2). The
existing post-update `getUserData()` refresh continues to work.

## Files Modified

- `lib/features/home/presentation/cubit/social_cubit.dart` (getUserData: uid source)
- `lib/features/home/presentation/screens/layout_screen.dart` (initState: load user)

## Verification Performed

- Traced the complete flow: auth state → uid → Firestore doc read → `UserModel`
  → cubit state → screen rebuild → update request → image upload → Firestore
  update → post-update refresh. Confirmed the single break point (uid source /
  no post-login refresh).
- `flutter analyze` → **0 errors** (10 pre-existing, unrelated informational
  warnings unchanged).
- Confirmed both edited files reference only already-existing members
  (`AuthRepository.currentUser`, `SocialCubit.getUserData`) — no new imports,
  no new architecture.

## Remaining Issues (if any)

- **Non-blocking (pre-existing, not part of this bug):** `UserModel.fromJson`
  defaults `image`/`cover` to `""` (empty string) rather than `null`. Since
  `settings_screen` uses `?? default`, an *empty-string* image URL would render
  the network error widget instead of the default placeholder. This does not
  affect normally-registered users (register writes non-empty default URLs) and
  was left unchanged to keep the fix minimal and avoid touching display logic.
- The 10 pre-existing analyzer warnings (`must_be_immutable` /
  `use_build_context_synchronously` / `unawaited_futures`) are unrelated to this
  fix and were intentionally left as-is.
