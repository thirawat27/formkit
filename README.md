# formkit

Windows with buttons, text boxes, lists, trees, tables, charts, menus, dialogs and
animation for [QBNex](https://github.com/thirawat27/QBNex), as plain BASIC statements.
Written entirely in QBNex BASIC: one file, no native library, the same on Windows, Linux
and macOS.

[ภาษาไทย](README.th.md)

<p align="center"><img src="docs/images/motion.gif" width="760" alt="A tour of the gallery example"></p>

```basic
'$IMPORT:'formkit'

Form "Hello", 360, 200

DO WHILE FormOpen
    who$ = TextBox("Your name", who$)
    IF PrimaryButton("Say hello") THEN MsgBox "Hello", "Hello, " + who$ + "!"
LOOP
SYSTEM
```

That is a whole program. The loop runs once for every frame and says what is in the
window; a widget gives back its value, changed or not. There are no events, no handles
and nothing to set up.

## Install

```sh
qbit install formkit          # from the registry
qbit install ./formkit        # or from a copy of this repository
```

`qbit update formkit` gets a newer version. More packages:
[qbit registry](https://github.com/thirawat27/qbit-registry).

## Examples

<table align="center">
  <tr>
    <td width="50%" align="center"><a href="docs/images/dashboard.png"><img src="docs/images/dashboard.png" width="100%" alt="dashboard"></a><br><b><a href="examples/dashboard.bas">dashboard</a></b><br>Charts, a table and a dark theme</td>
    <td width="50%" align="center"><a href="docs/images/shop.png"><img src="docs/images/shop.png" width="100%" alt="shop"></a><br><b><a href="examples/shop.bas">shop</a></b><br>Find, add, change and delete rows</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/notepad.png"><img src="docs/images/notepad.png" width="100%" alt="notepad"></a><br><b><a href="examples/notepad.bas">notepad</a></b><br>Menus, a tool bar, files and questions</td>
    <td width="50%" align="center"><a href="docs/images/calculator.png"><img src="docs/images/calculator.png" width="100%" alt="calculator"></a><br><b><a href="examples/calculator.bas">calculator</a></b><br>Styled buttons and the keyboard</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/charts.png"><img src="docs/images/charts.png" width="100%" alt="gallery: charts"></a><br><b><a href="examples/gallery.bas">gallery: charts</a></b><br>Bars, lines, areas, pies and rings</td>
    <td width="50%" align="center"><a href="docs/images/lists.png"><img src="docs/images/lists.png" width="100%" alt="gallery: lists"></a><br><b><a href="examples/gallery.bas">gallery: lists</a></b><br>Lists, ticks, trees and a menu</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/input.png"><img src="docs/images/input.png" width="100%" alt="gallery: input"></a><br><b><a href="examples/gallery.bas">gallery: input</a></b><br>Text, masks, dates and colours</td>
    <td width="50%" align="center"><a href="docs/images/tables.png"><img src="docs/images/tables.png" width="100%" alt="gallery: tables"></a><br><b><a href="examples/gallery.bas">gallery: tables</a></b><br>Tables to read and to change</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/windows.png"><img src="docs/images/windows.png" width="100%" alt="gallery: windows"></a><br><b><a href="examples/gallery.bas">gallery: windows</a></b><br>Questions, files and windows of your own</td>
    <td width="50%" align="center"><a href="docs/images/animation.png"><img src="docs/images/animation.png" width="100%" alt="gallery: animation"></a><br><b><a href="examples/gallery.bas">gallery: animation</a></b><br>Moves, sprites and busy signs</td>
  </tr>
</table>

## Widgets

The ones that programs use most. [docs/reference.md](docs/reference.md) has all of them, and
[docs/from-visual-basic.md](docs/from-visual-basic.md) says what each control of Visual Basic
is called here.

| | |
|---|---|
| `IF Button("Save") THEN` | a button; `PrimaryButton` is the main one |
| `ok = CheckBox("Agree", ok)` | 0 or -1; `SwitchBox` is the same as an on/off switch |
| `size = RadioButton("Large", size, 2)` | one choice of several, each with its own number |
| `v = SliderBar("Volume", v, 0, 100, [step])` | a handle to drag |
| `page = TabBar("Home\|Settings", page)` | tabs, numbered from 1 |
| `city = ComboBox("City", "Bangkok\|Phuket", city)` | a list that opens, numbered from 1 |
| `s$ = TextBox("Name", s$)` | a line of text |
| `n = NumberBox("Quantity", n, 0, 99, [step])` | a number with two buttons |
| `s$ = TextArea("Notes", s$)` | several lines |
| `i = ListBox(items$(), count, i)` | the index of the chosen element |
| `row = TableBox("Name\|Qty:60>", cells$(), count, row)` | `:60` is a width, `>` lines up on the right |
| `row = GridBox("Name\|Qty", cells$(), count, row)` | a table whose cells can be changed |
| `ticks$ = CheckListBox(items$(), count, ticks$)` | a box to tick in every row |
| `i = TreeBox(items$(), count, i)` | a tree; spaces at the start are the level |
| `day$ = DateBox("Date", day$)` | a calendar that opens; `FormYears "BE"` shows Buddhist years |
| `ink~& = ColorBox("Ink", ink~&)` | a palette that opens |
| `ChartBox "bar", "Jan\|Feb", "12\|18"` | also `line`, `area`, `pie` and `ring` |
| `SELECT CASE ToolBar("new:New\|save:Save")` | buttons with icons below the menu |
| `page = SideBar("home:Home\|chart:Sales", page)` | pages down the left side |
| `StatusBar "Ready\|Line 3"` | a line along the foot |
| `pick$ = PopupMenu("Cut\|Copy")` | a menu for the right button, on the last widget |
| `SELECT CASE MenuBar("File:New=Ctrl+N,-,Exit\|Help:About")` | gives `"File:New"` when chosen, or by its shortcut |
| `Label` `Heading` `SmallText` `Paragraph` | text |
| `PictureBox image&` · `ProgressBar .4` · `DividerLine` | |

About the widget just drawn: `IsChanged`, `IsEntered` (Enter or a double click),
`IsHovered`, `HeaderClicked`, `WidgetX`, `WidgetY`, `WidgetWidth`, `WidgetHeight`, and
`SetFocus` to give it the keyboard.

Text boxes have selection, the clipboard, undo (Ctrl+Z, Ctrl+Y) and word moves. Tab,
the arrows, Space and Enter work in every field, button and list, so a form needs no mouse.
Tab does not go to `MenuBar`, `ToolBar` and `SplitBar`: give what they do a shortcut, with
`=Ctrl+N` in the menu or `FormKey`. Shortcuts work with the Thai keyboard too.

`NumberBox` and `GridBox` give what is typed at once, so Ctrl+S saves it and another row or
page does not lose it. A `GridBox` cell sets `IsChanged` when it is done, and Esc brings its
old text back.

## Messages

```basic
MsgBox "Done", "The file is saved."
IF AskBox("Delete", "Delete this file?", "Delete|Cancel") = 1 THEN KILL f$
n$ = InputBox("Name", "Who are you?")
IF IsCancelled THEN ...
Toast "Saved"              ' goes away by itself
f$ = OpenBox("Open", "*.txt;*.bas")       ' also SaveBox and FolderBox
```

A pattern is a `*` and how the name ends, such as `*.txt`. A `MsgBox` text that is higher
than the window scrolls.

A window of your own, with any widgets in it:

```basic
DO WHILE DialogOpen("Settings", 360, 220)
    who$ = TextBox("Name", who$)
    IF PrimaryButton("OK") THEN DialogClose
LOOP
```

## Where things go

Widgets go down the window one below the other.

```basic
RowOf 3                    ' the next three share a row
RowWidths "120 * 80"       ' a row with widths; * takes what is left
SameLine                   ' beside the last one; give that one a NextWidth
PanelBox "Details", 200    ' a box in the column or row, until PanelEnd
PanelAt "Details", 16, 60, 300, 400    ' a box at a place
ScrollBox 200              ' a part that scrolls, until ScrollEnd
ColumnAt 340, 60, 200      ' a column without a box
NextAt 10, 10, 120         ' one widget exactly there
SkipDown 10
```

For the next widget only: `NextWidth`, `NextHeight`, `NextDisabled`, `NextHint`,
`NextTip`, `NextPassword`, `NextReadOnly`, `NextMaxLen`, `NextAlign`, `NextColor`,
`NextStyle`, `NextIcon`, `NextMask`, `NextList`, `NextEnter`, `NextId`.

Two widgets of a kind with the same label that come and go need a name of their own:
`NextId "row" + STR$(i)`. So does a widget whose label changes while it is used, such as
`TextBox("Name (" + n$ + " letters)", who$)`: the label is what it is known by.

## Animation

Buttons, switches, tabs, lists, dialogs, messages and charts move by themselves.

```basic
NextAt GlideTo("menu", x), 60, 200      ' moves there whenever x changes
NextEnter "left"                       ' the next widget comes in from the left
FormFade                               ' the next frame comes in softly
ProgressBar -1                         ' busy, nobody knows how long
FormAnimate 2                          ' twice as fast; 0 turns all of it off
```

The graphics card draws the window, as it does for other toolkits. That needs a QBNex newer
than 2.3.1; with an older one, or without a graphics card, the processor draws the same picture.

## The window

`Form title$, width, height` · `FormResizable` · `FormWidth` · `FormHeight` ·
`FormClose` · `FormKey("F5")` · `FormTextSize 20` · `FormFont "file.ttf"`.

To ask before closing:

```basic
IF FormClosing AND unsaved THEN
    IF AskBox("Notes", "Close without saving?", "Close|Cancel") <> 1 THEN FormKeepOpen
END IF
```

## Make it yours

**The whole program.**

```basic
FormTheme "dark", _RGB32(0, 121, 107)     ' or "light"; the accent colour may be left out
FormStyle "*", "round:8"                  ' every widget
FormStyle "Button", "fill:#FF8800 text:white border:none round:17"
```

**One widget.**

```basic
NextStyle "text:#C62828 border:#C62828"
IF Button("Delete") THEN ...
```

A style is a list of `fill`, `text`, `border`, `accent`, `muted`, `good`, `round`,
`font` (`normal`, `bold`, `small`, `title`), `width` and `height`. A colour is
`#RRGGBB`, `#RGB`, `white`, `black`, `none`, or a colour of the theme: `back`, `face`,
`ink`, `muted`, `line`, `accent`, `good`.

**A widget of your own.** `CustomBox` takes its place in the layout and looks after the
mouse and the keyboard; the drawing is yours, with `FormBox`, `FormLine`, `FormText` or
any BASIC drawing statement.

```basic
FUNCTION InkButton% (id$, ink~&)
    InkButton% = CustomBox(id$, 40, 40)
    IF IsHovered THEN edge~& = FormColor("ink") ELSE edge~& = FormColor("line")
    FormBox WidgetX, WidgetY, WidgetWidth, WidgetHeight, ink~&, 8, edge~&
END FUNCTION
```

<p align="center"><img src="docs/images/custom.png" width="760" alt="Styles, icons and a widget of your own"></p>

## Text and fonts

Text is UTF-8. Thai is drawn with its vowels and tone marks in place, and the cursor
never stops between a letter and its marks. The font is one found on the computer; on
Linux, Thai needs a Thai font such as `fonts-noto-core` or `fonts-thai-tlwg`.

`FormFont "builtin"` is the 8x16 screen font, the same on every computer.

## Layout of this repository

| Path | |
|---|---|
| `bas/formkit.bas` | the module; every public statement has its comment there |
| `docs/` | the reference, the table for Visual Basic, the pictures |
| `examples/` | `hello`, `calculator`, `notepad`, `shop`, `dashboard` and `gallery` (every widget) |
| `tests/cases/` | programs with scripted mouse and keys, and what they must print |

The tests run with the QBNex conformance runner:
`cargo run -p qbnex-conformance -- --cases <formkit>/tests/cases`.

## License

[MIT](LICENSE): use it, change it and sell what you make with it, as long as the copyright notice
and the license text stay with copies of formkit.
