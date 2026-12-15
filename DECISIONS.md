# Decisions log

- 2026-12-14: Repo root is the app so `flutter run` works straight after cloning. Design system lives in `packages/wm_ui`.
- 2026-12-14: I will be using Riverpod for State management: easy to test, keeps logic out of screens.
- 2026-12-14: This app is being developed on Windows, so only Android will be run on an actual device. Apple Wallet is mocked and its code path compiles for iOS but is untested.
- 2026-12-14:For a fresh clone to behave the same everywhere I have pinned Flutter 3.50.3 in the README and CI .- 2026-12-14: Poppins is bundled inside `wm_ui` (not the app) so the design system is self-contained and its golden tests render the real font.
- 2026-12-14: I kept the wireframe green but darkened it (#1B7F3B light, #4CC273 dark): the bright wireframe green gives white text only ~2.8:1, below WCAG AA 4.5:1.
- 2026-12-14: Palette contrast is enforced by a unit test in `wm_ui`, so any future colour change that breaks AA fails CI.
- 2026-12-14: Flutter 3.50 deprecates `package:flutter/material.dart`, so the app and `wm_ui` both use the standalone `material_ui` package. Only its low-level primitives (Material, InkWell, ThemeData, Semantics) are used; every component is built by hand. I listed this in the README package table.
- 2026-12-14: Components are built from Flutter's low-level widgets (Material, InkWell, Semantics), not a component kit, and read only from tokens.
- 2026-12-14: Card artwork gets its own tokens (`WmCardPalette`): a physical card looks the same in light and dark mode.
- 2026-12-14: Status chips always show a word, never colour alone, so meaning survives colour blindness.
- 2026-12-14: Icons use Flutter's outlined Material icons at 24 px. A custom 1.5 px stroke icon set was skipped to protect the time budget; noted as a next step.
- 2026-12-14: Selected segment uses the dark text colour, not green: the brief reserves green for primary actions.
- 2026-12-14: Temporary preview screen replaces the starter app until the real component gallery exists.
