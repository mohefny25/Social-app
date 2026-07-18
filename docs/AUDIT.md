# Social App — Project Audit (Phase 1)

_Date: 2026-07-18 · Scope: `lib/` (~4,500 LOC), Flutter + Firebase, Bloc/Cubit._

## Current Architecture
Layered-by-type structure: `cubit/`, `layout/`, `models/`, `modules/<feature>/`,
`shared/`. One God `SocialCubit` (705 lines) drives most features. Auth (login/
register) each have their own cubit. Firebase: Auth, Firestore, Storage, Messaging.

## Strengths
- Models with `fromJson`/`toMap`.
- Auth cubits isolated with `isClosed` guards.
- Working light/dark theme + toggle.
- `const` usage in feed UI; some reusable widgets (`ExpandableText`, `conditionalBuilder`).
- Email-verification polling with proper `Timer` disposal.
- Comment likes use a Firestore transaction.

## Critical Bugs
1. **`getPosts()`** appends to `posts`/`postsId`/`likes` without clearing (duplicates every
   call); N+1 likes reads; parallel async fills cause index misalignment; no pagination;
   `reversePosts` unused.
2. **`getMessages()`** appends without clearing; `.listen()` subscription never cancelled (leak).
3. **`changeBottomNavigation()`** reloads `users` on index 1 (Chats) instead of 3 (Users).
4. **`updatePostData()`** writes an empty `PostModel()` to `posts/doc(uId)` — broken/dead.
5. **`postLike()`** has no unlike/toggle; counts only refresh via full `getPosts()`.

## Bad Practices
- `void main(context)` — bogus param.
- Pervasive `print` debug spam; `avoid_print` not enforced.
- Mixed Arabic/English comments in logic.
- `MyApp.widget` static field used as pseudo-routing; no named routes/router.
- `showSnakBar` called without context from `main`/background handler (will throw).
- Global free-function "widgets" in `components.dart`; many `dynamic` params.
- Deprecated `withOpacity`, `primarySwatch`.
- `NetworkImage` with no caching.

## Duplicate / Dead Code
- `shared/utils/language_utils.dart` == `shared/widgets/language_utils.dart`.
- Profile vs cover upload methods near-identical.
- `sendMessage` duplicates its write block.
- Commented-out `updateUserImages` block.

## Large Files
- `cubit/cubit.dart` (705), `modules/feeds/comments_screen.dart` (709),
  `feeds_screen.buildPostItem` (~280-line function).

## Tight Coupling
- UI reads Firestore directly (`StreamBuilder` in feed). No repository layer.
- `SocialCubit.get(context)` used as service locator. Direct `FirebaseAuth.instance` in UI.

## Firebase Issues
- No pagination anywhere. N+1 like reads. Live comment-count `StreamBuilder` per feed row.
- Streams never disposed. No `orderBy` on posts.

## Security
- **No `firestore.rules` / `storage.rules` in repo** — top risk.
- Firebase config committed (relies on Rules, which are missing).
- No upload validation (type/size); weak input validation.

## Missing Features
- No post edit/delete, unlike, notifications screen (bell is a no-op), search (Users is a stub).
- No image caching/placeholders, no tests, no DI, no error modeling, no logging abstraction.

## Performance
- Uncached images + per-row `StreamBuilder`. Feed inside `SingleChildScrollView` with
  `shrinkWrap` list (no virtualization). Repeated full-collection reads.

## Suggested Architecture
Feature-first + light Clean layering, keeping Bloc/Cubit:
```
lib/core/{config,constants,errors,extensions,helpers,services,theme,routing,utils,di}
lib/features/<feature>/{data,domain,presentation}
lib/shared/widgets
```
Split God cubit into ProfileCubit, PostsCubit, CommentsCubit, UsersCubit, ChatCubit,
AppCubit. Add repositories so UI never touches `FirebaseFirestore.instance`.
