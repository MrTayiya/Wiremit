# Decisions log

- 2026-12-14: Repo root is the app so `flutter run` works straight after cloning. Design system lives in `packages/wm_ui`.
- 2026-12-14: I will be using Riverpod for State management: easy to test, keeps logic out of screens.
- 2026-12-14: This app is being developed on Windows, so only Android will be run on an actual device. Apple Wallet is mocked and its code path compiles for iOS but is untested.
- 2026-12-14:For a fresh clone to behave the same everywhere I have pinned Flutter 3.50.3 in the README and CI .- 2026-12-14: Poppins is bundled inside `wm_ui` (not the app) so the design system is self-contained and its golden tests render the real font.
- 2026-12-14: I kept the wireframe green but darkened it (#1B7F3B light, #4CC273 dark): the bright wireframe green gives white text only ~2.8:1, below WCAG AA 4.5:1.
- 2026-12-14: Palette contrast is enforced by a unit test in `wm_ui`, so any future colour change that breaks AA fails CI.
- 2026-12-14: Flutter 3.50 deprecates `package:flutter/material.dart`, so the app and `wm_ui` both use the standalone `material_ui` package. Only its low-level primitives (Material, InkWell, ThemeData, Semantics) are used; every component is built by hand. I listed this in the README package table.
