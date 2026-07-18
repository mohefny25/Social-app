# Social App — Safe Refactor Plan (Phase 2)

Principle: every stage compiles and the app runs. Ordered low→high risk. Run
`flutter analyze` (and a build) + commit after each stage.

| # | Stage | What | Risk | Impact |
|---|-------|------|------|--------|
| 0 | Baseline | `pub get`, `analyze`, confirm build | none | — |
| 1 | Hygiene | stricter lints, Logger, kill `print`, dedupe `language_utils`, drop dead code, fix `main(context)`, fix bg `showSnakBar` | low | readability |
| 2 | Bug fixes | `getPosts` (clear+orderBy+no index race), `getMessages` (clear+cancel sub), Users-tab index, `postLike` toggle, remove broken `updatePostData` | med | correctness |
| 3 | core/ + services | `core/{theme,routing,constants,errors,services,di}`, Firebase service wrappers, `Failure` type | low | foundation |
| 4 | Repositories | Post/User/Chat/Comment/Profile repos; remove Firestore from UI & cubit | med | high |
| 5 | Split God cubit | AppCubit, ProfileCubit, PostsCubit, CommentsCubit, UsersCubit, ChatCubit | med-high | high |
| 6 | Feature-first move | relocate to `features/<f>/{data,presentation}` | med | structural |
| 7 | UI/perf | cached_network_image, lazy ListView, loading/empty/error states, PostCard widget, deprecated theme APIs | low-med | high |
| 8 | Pagination | limit + startAfter (posts, messages) | med | scalability |
| 9 | Security | firestore.rules + storage.rules + upload validation | low | critical |
| 10 | Testing | mocktail, repo/cubit unit tests, one widget test | low | med |
| 11 | CLAUDE.md | permanent project memory | none | — |

Rules: never break features, incremental only, small logical commits, verify build
after each major stage.
