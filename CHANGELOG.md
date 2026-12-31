# Changelog

All notable changes to formkit are documented in this file. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-31

### Added

- Module `formkit_more`: buttons, fields, pickers, figures, containers, tables that sort and find, boards, a month with events, Markdown, code, layouts in a grid, commands and notices. It is made of `formkit_widgets`, `formkit_texts` and `formkit_data`, which can be imported one by one.
- Module `formkit_extra`: QR codes, barcodes and PromptPay (`formkit_codes`), Thai lines that end between words (`formkit_thai`) and dataframes in tables and charts (`formkit_frames`).
- Module `formkit_icons`: 1,865 icons of Alovira, and `FormIconNames` to find one.
- Seven more themes, `FormSetTheme`, `FormThemeText`, `FormSaveTheme`, `FormLoadTheme`, `FormSetSize`, `FormSize` and `FormDensity`.
- Styles: classes with `FormClass` and `NextClass`, states (`hover.`, `press.`, `focus.`, `on.`, `off.`), shadows, opacity, two colours, a radius for every corner, fonts and sizes of their own.
- Charts: `stack`, `hbar`, `hstack`, `combo`, `scatter`, `radar`, `candle` and `heat`, and `NextChart` for the legend, the axis, the numbers and tips.
- Submenus and ticks in `MenuBar` and `PopupMenu`; icons from the path of an SVG file in `FormNewIcon`.
- Widgets of your own: `WidgetBox`, `WidgetColor`, `WidgetKey`, `WidgetTyped`, `WidgetWheel`, `WidgetEase`, `WidgetCursor` and `NextBare`.
- Drawing: `FormArc`, `FormPolygon`, `FormGradient`, `FormShadow`, `FormMix`, `FormClipOn`, `FormClipOff`, `FormMouse`, `FormMouseX`, `FormMouseY`.
- `NextState`, `NextGrow`, `NextSpan`, `FormNewFont`, `FormSpareFont` for Japanese, Chinese and Korean letters, and `FormCanShow`.
- Home, End, PgUp and PgDn in an open list or menu.

### Changed

- A frame takes less processor time: the corners of boxes, rings and gauges are kept as images, lines look only at the pixels near them, and the window is copied instead of blended.
- A window opens faster: each font is loaded when a letter of it is first drawn.
- formkit now installs siamtext, codemark and dataframe. A program gets their code only when it imports a module that uses them.
- `ToolBar` puts the buttons that do not fit in the window in a menu at its right end.

### Fixed

- The names of the days ran into each other in a narrow calendar: they are one letter each there.

### Upgrading

- Programs made for 0.1.1 work without a change.
- A program with a procedure or a shared variable of its own that has the name of a new statement, such as `FormSize`, `FormMix` or `WidgetBox`, has to rename it.

## [0.1.1] - 2026-12-23

- Added `FormYears` for the Buddhist era and weeks from Monday, and an accent colour for `FormTheme`.
- `NumberBox` and `GridBox` give what is typed at once.
- Fixed the keys pressed just before the window is closed, masks, undo, dialogs, charts, Thai text, folder lists with Thai names and memory use.

## [0.1.0] - 2026-12-10

- First release.
