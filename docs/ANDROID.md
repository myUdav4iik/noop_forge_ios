# Android

This fork has no Android app. It was removed on 2026-12-15, together with its build, its release workflows and
the bridge that ran the shared Swift code on Android ([decision](fork/decisions.md)).

If you want one, use:

- [DX23876/noop_forge](https://github.com/DX23876/noop_forge), the project this fork is based on. Its Android
  app uses the same Swift core.
- [ryanbr/noop](https://github.com/ryanbr/noop), the original NOOP. Its Android app is written in Kotlin.

## What is left of it here

- **Backups.** The app can still open an Android backup and move its data into its own database.
- **Names in the code.** Some comments, database tables and older documents mention Android, Kotlin, Room or
  Health Connect. They describe those two projects, or this code before the removal.
- **Merges.** Both projects still have an `android/` folder. `Tools/resolve-upstream-merge.py` keeps it out
  when their changes are merged ([how](FORK_GUIDE.md#taking-changes-from-the-other-projects)).
