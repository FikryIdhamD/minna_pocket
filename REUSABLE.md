# Reusable Registry — Minna Pocket

> Single source of truth for shared UI components, design tokens, logic helpers, and domain primitives.
> Updated via `reusable-registry` skill.

## Project Layout Map

- **Design Tokens & Theme:** `lib/shared/theme/`
- **Reusable UI Components:** `lib/shared/widgets/` (feature-local shared widgets in `lib/features/<feature>/presentation/widgets/`)
- **Logic, State & Services:** `lib/services/`, `lib/shared/domain/`
- **Formatters & Utilities:** `lib/shared/utils/`

## 1. Design Tokens & Theme

| Symbol | Path | Purpose & When to Use |
|---|---|---|
| `AppPalette` (`context.palette`) | `lib/shared/theme/app_colors.dart` | Light/dark semantic color tokens (`primary`, `surface`, `ink`, etc.) |
| `AppTheme` | `lib/shared/theme/app_theme.dart` | Material 3 `ThemeData` light & dark definitions |
| `AppText` / `AppFonts` | `lib/shared/theme/text_theme.dart` | Typography scale for Indonesian UI and Japanese/furigana text |
| `Sp` / `Radii` / `Sizes` | `lib/shared/theme/app_spacing.dart` | Spacing, corner radii, and touch/layout size constants |

## 2. Reusable UI Components

| Symbol | Path | Purpose & When to Use |
|---|---|---|
| `AppIcon` / `AppIcons` | `lib/shared/widgets/app_icon.dart` | Lucide SVG icon renderer; use instead of Material `Icons.*` |
| `AsyncView` / `SkeletonList` / `ErrorView` | `lib/shared/widgets/async_view.dart` | Standard `AsyncValue` loading shimmer and error/retry states |
| `BookImage` | `lib/shared/widgets/book_image.dart` | `@reusable ui`: Book scan card with inline `maxHeight` cap and tap-to-zoom dialog |
| `ContentBlocksView` / `showGrammarSheet` | `lib/shared/widgets/content_blocks.dart` | Renders structured lesson blocks (`h`, `p`, `note`, `ex`, `table`, `image`) and grammar sheet |
| `FlashcardCard` | `lib/features/hafalan/presentation/widgets/flashcard_card.dart` | `@reusable ui`: 3D flip + slide flashcard widget with Prev/Next and SRS grading |
| `JpTextView` / `JpLabel` | `lib/shared/widgets/jp_text_view.dart` | Japanese text with tap-for-furigana (あ mode) and romaji mode (`Ro`) |
| `KanaTextField` | `lib/shared/widgets/kana_text_field.dart` | Live romaji-to-hiragana input field with validation border states |
| `MiniPlayer` / `SegmentPlayer` / `SegmentPlayButton` | `lib/shared/widgets/audio_widgets.dart` | Audio controls for Kaiwa and segmented Mondai playback |
| `ModeToggle` | `lib/shared/widgets/mode_toggle.dart` | Global `あ \| Ro` display mode switcher |
| `MsBlankField` / `MsExampleBlankChip` / `pickMsOptionSheet` | `lib/shared/widgets/ms_blank_field.dart` | `@reusable ui`: Mondaishuu blank inputs (`text`, `sentence`, `free`, `choice`, `option`) |
| `ProgressRing` | `lib/shared/widgets/progress_ring.dart` | Circular lesson progress indicator |
| `SectionScaffold` / `DoneFooter` / `NumberNavBar` | `lib/shared/widgets/section_scaffold.dart` | Standard lesson section scaffold with auto-done scroll, grammar/mode actions, and number nav |
| `SurfaceCard` / `DividedCard` / `NoKeyInfoBox` / `QuizOptionButton` | `lib/shared/widgets/surface_card.dart` | `@reusable ui`: Bordered surface cards, no-key exercise info banner, and 4-choice quiz buttons |
| `showJpActions` | `lib/shared/widgets/jp_actions.dart` | Long-press action sheet (TTS, bookmark, copy, flag, AI) |

## 3. Logic, State, Network & Guards

| Symbol | Path | Purpose & When to Use |
|---|---|---|
| `mondaishuuForLesson` / `neighborNumbers` / `lessonBookContext` | `lib/shared/utils/app_helpers.dart` | `@reusable logic`: Lesson Mondaishuu lookup, prev/next number calculation, and AI book context |
| `userDataProvider` | `lib/services/progress_service/domain/providers/user_data_provider.dart` | Persisted progress, SRS cards, answers, bookmarks, flags, and backup/restore |
| `lessonProgressProvider` / `overallProgressProvider` | `lib/services/progress_service/domain/providers/progress_selectors.dart` | Derived lesson and overall completion progress |
| `audioControllerProvider` | `lib/services/audio_service/domain/providers/audio_controller.dart` | Single app-wide `just_audio` player with segment & loop support |
| `ttsServiceProvider` | `lib/services/tts_service/domain/providers/tts_service.dart` | Japanese TTS speech helper |
| `settingsProvider` | `lib/shared/domain/providers/settings_provider.dart` | Persistent app preferences (`SharedPreferences`) |

## 4. Formatters & Utilities

| Symbol | Path | Purpose & When to Use |
|---|---|---|
| `checkBlank` / `normalizeAnswer` / `toHiragana` | `lib/shared/utils/answer_checker.dart` | Japanese exercise answer normalization and grading |
| `fmtTime` | `lib/shared/widgets/audio_widgets.dart` | Formats `Duration` as `m:ss` |
| `formatYyyymmdd` | `lib/shared/utils/app_helpers.dart` | `@reusable logic`: Formats `DateTime` as `YYYYMMDD` for export filenames |
| `romajiToHiragana` / `romajiToHiraganaFinal` | `lib/shared/utils/kana_input.dart` | Romaji-to-hiragana input conversion |
| `review` / `isDue` / `isMastered` | `lib/shared/utils/srs.dart` | Spaced-repetition (SM-2 style) scheduling |
| `S` | `lib/shared/utils/strings.dart` | Fixed Indonesian UI string constants |
