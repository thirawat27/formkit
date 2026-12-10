# formkit

Windows with buttons, text boxes, lists, tables, menus and dialogs for
[QBNex](https://github.com/thirawat27/QBNex), as plain BASIC statements. Written
entirely in QBNex BASIC: one file, no native library, the same on Windows, Linux and
macOS.

[ภาษาไทย](README.th.md)

![A shop form made with formkit](docs/shop.png)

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
qbit install formkit          # from the registry, once it is listed there
qbit install ./formkit        # or from a copy of this repository
```

`qbit update formkit` gets a newer version. More packages:
[qbit registry](https://github.com/thirawat27/qbit-registry).

## Widgets

![Every simple widget](docs/widgets.png)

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
| `SELECT CASE MenuBar("File:New=Ctrl+N,-,Exit\|Help:About")` | gives `"File:New"` when chosen, or by its shortcut |
| `Label` `Heading` `SmallText` `Paragraph` | text |
| `PictureBox image&` · `ProgressBar .4` · `DividerLine` | |

About the widget just drawn: `IsChanged`, `IsEntered` (Enter or a double click),
`IsHovered`, `HeaderClicked`, `WidgetX`, `WidgetY`, `WidgetWidth`, `WidgetHeight`, and
`SetFocus` to give it the keyboard.

Text boxes have selection, the clipboard, undo (Ctrl+Z, Ctrl+Y) and word moves. Tab,
the arrows, Space and Enter work everywhere, so a form needs no mouse.

## Messages

```basic
MsgBox "Done", "The file is saved."
IF AskBox("Delete", "Delete this file?", "Delete|Cancel") = 1 THEN KILL f$
n$ = InputBox("Name", "Who are you?")
IF IsCancelled THEN ...
Toast "Saved"              ' goes away by itself
```

## Where things go

Widgets go down the window one below the other.

```basic
RowOf 3                    ' the next three share a row
RowWidths "120 * 80"       ' a row with widths; * takes what is left
SameLine                   ' beside the last one; give that one a NextWidth
PanelAt "Details", 16, 60, 300, 400    ' a box; what follows goes inside it
ColumnAt 340, 60, 200      ' a column without a box
NextAt 10, 10, 120         ' one widget exactly there
SkipDown 10
```

For the next widget only: `NextWidth`, `NextHeight`, `NextDisabled`, `NextHint`,
`NextTip`, `NextPassword`, `NextReadOnly`, `NextMaxLen`, `NextAlign`, `NextColor`,
`NextStyle`, `NextId`.

Two widgets of a kind with the same label that come and go need a name of their own:
`NextId "row" + STR$(i)`.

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
FormTheme "dark"                          ' or "light"
FormSetColor "accent", _RGB32(0, 121, 107)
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
FUNCTION ColorBox% (id$, ink~&)
    ColorBox% = CustomBox(id$, 40, 40)
    IF IsHovered THEN edge~& = FormColor("ink") ELSE edge~& = FormColor("line")
    FormBox WidgetX, WidgetY, WidgetWidth, WidgetHeight, ink~&, 8, edge~&
END FUNCTION
```

![Styles and a widget of your own](docs/custom.png)

## Text and fonts

Text is UTF-8. Thai is drawn with its vowels and tone marks in place, and the cursor
never stops between a letter and its marks. The font is one found on the computer; on
Linux, Thai needs a Thai font such as `fonts-noto-core` or `fonts-thai-tlwg`.

`FormFont "builtin"` is the 8x16 screen font, the same on every computer.

## Layout of this repository

| Path | |
|---|---|
| `bas/formkit.bas` | the module; every public statement has its comment there |
| `examples/` | `hello`, `shop` and `gallery` (every widget) |
| `tests/cases/` | programs with scripted mouse and keys, and what they must print |

The tests run with the QBNex conformance runner:
`cargo run -p qbnex-conformance -- --cases <formkit>/tests/cases`.

## License

[MIT](LICENSE): use it, change it and sell what you make with it, as long as the copyright notice
and the license text stay with copies of formkit.
