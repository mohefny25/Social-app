# to_see.md — Handover Report

_For: project owner · Date: 2026-07-18 · Branch: `master`_

This is a plain-language report of the refactor session: **what I did**,
**what I need you to decide**, and **what I recommend next**.

---

## 1. What I did

I audited the whole app and then refactored it in **8 small, safe stages**.
Every stage compiled cleanly and built to a working debug APK before I moved
on. Nothing that worked before was removed.

**Result:** analyzer went from **87 issues → 10** (0 errors the whole time).
Every stage is its own git commit, so anything can be reviewed or reverted
individually.

### Documents created
| File | What it is |
|------|-----------|
| `docs/AUDIT.md` | Full audit: architecture, strengths, bugs, security, performance |
| `docs/REFACTOR_PLAN.md` | The 11-step, risk-ranked migration plan |
| `CLAUDE.md` | Permanent project guide (conventions, rules, roadmap) |
| `to_see.md` | This report |

### Work done, by stage
1. **Hygiene** — removed all `print` debug spam (replaced with a proper
   `AppLogger`), deleted dead/duplicate code, added stricter lint rules,
   auto-applied 135 safe fixes, fixed the broken `main()` and the crash-prone
   background push handler.
2. **Critical bug fixes** (the important ones for users):
   - Feed **duplicated every post** on each refresh → fixed.
   - Chat messages **duplicated** and the chat listener **leaked memory** every
     time you opened a chat → fixed.
   - The "Like" button only ever added a like (**no unlike**) → now a real
     toggle.
   - Posting a photo **only worked in debug builds** (a real release bug) →
     fixed.
   - A data-alignment bug that could show the **wrong like count** on a post →
     fixed.
   - Removed a broken, unused "update post" function.
3. **Foundation (`core/`)** — added a shared error type, central Firestore
   names, moved the theme, added the logger.
4. **Repositories** — all Firebase code was pulled out of the UI/logic into
   dedicated data classes (Post/User/Chat/Auth). The screens no longer talk to
   Firebase directly. This is the big maintainability win.
5. **State-management cleanup** — began breaking up the 700-line "god" cubit;
   extracted a clean, self-disposing `ChatCubit` as the template.
6. **Feature-first structure** — moved login/register into a proper
   `features/authentication/` folder as the template for the rest.
7. **UI / performance** — added image caching (no more re-downloading images
   while scrolling), rebuilt the feed to scroll efficiently, and added proper
   loading / empty / error screens with a "Retry" button and pull-to-refresh.

### Two honest notes
- One item in my first audit ("wrong tab index") turned out to be **not a bug**
  once I read the code more carefully — I fixed the *real* underlying issue
  instead.
- Stages 5 and 6 were done **partially on purpose** (one clean slice each). A
  full rewrite of those touches ~10 interconnected files where mistakes only
  show up when the app runs on a real phone — which I can't test from here.
  Rather than risk breaking a working app, I did a verified template and wrote
  down exactly how to finish. Nothing is left half-broken.

---

## 2. What I need YOU to decide

1. **Security rules — do you want them now?**
   The app currently has **no Firestore/Storage security rules in the repo**.
   That means the database is protected only by app-side checks, which is not
   safe for a real launch. I recommend adding proper rules next. → *Should I
   proceed with this?*

2. **How far to push the architecture rewrite?**
   Finishing the cubit split + moving all screens into `features/` is valuable
   but higher-risk and really wants testing on a device. Options:
   - (a) I continue carefully, stage by stage, and you test each on a phone.
   - (b) We stop the deep restructure here (it's already much cleaner) and just
     do the safe, high-value items (security rules, pagination, tests).
   → *Which do you prefer?*

3. **Can you run the app on a device/emulator to sanity-check?**
   I verified everything compiles and builds, but I can't *run* it here. A
   quick manual pass (login, post, like, comment, chat, edit profile, dark
   mode) would confirm behavior end-to-end.

---

## 3. What I recommend next (priority order)

1. **Add `firestore.rules` + `storage.rules`** — biggest real gap, low risk,
   additive. *(My top recommendation.)*
2. **Finish the cubit split** (Posts/Users/Profile/App) + a `CommentRepository`.
3. **Move the remaining `modules/*` screens into `features/`.**
4. **Convert screens that hold text controllers to `StatefulWidget`** and
   dispose them (fixes the last ~10 analyzer warnings + small memory leaks).
5. **Add pagination** to the feed/users/messages (cost + speed at scale).
6. **Add tests** (repositories + cubits) — the new structure now supports this.

Full details for all of the above are in `CLAUDE.md` (sections 9–12).

---

## 4. Quick status

- Branch `master`, 9 commits, latest builds successfully.
- `flutter analyze`: **0 errors**, 10 informational warnings (all documented).
- No pending broken code. Safe to review or continue at any point.
