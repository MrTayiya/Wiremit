# Decisions log

- 2026-12-14: Repo root is the app so `flutter run` works straight after cloning. Design system lives in `packages/wm_ui`.
- 2026-12-14: I will be using Riverpod for State management: easy to test, keeps logic out of screens.
- 2026-12-14: This app is being developed on Windows, so only Android will be run on an actual device. Apple Wallet is mocked and its code path compiles for iOS but is untested.
- 2026-12-14:For a fresh clone to behave the same everywhere I have pinned Flutter 3.50.3 in the README and CI .