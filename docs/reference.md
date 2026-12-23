# Reference

Every statement and function of formkit. `[...]` may be left out. Lists in a string are
separated by `|`.

- [The window](#the-window)
- [Layout](#layout)
- [For the next widget](#for-the-next-widget)
- [Text and pictures](#text-and-pictures)
- [Buttons and choices](#buttons-and-choices)
- [Input](#input)
- [Lists, trees and tables](#lists-trees-and-tables)
- [Charts](#charts)
- [Bars and menus](#bars-and-menus)
- [Dialogs and messages](#dialogs-and-messages)
- [Animation](#animation)
- [About the widget just drawn](#about-the-widget-just-drawn)
- [Styles](#styles)
- [Icons](#icons)
- [Drawing and widgets of your own](#drawing-and-widgets-of-your-own)

## The window

| | |
|---|---|
| `Form title$, width, height` | opens the window |
| `DO WHILE FormOpen` ... `LOOP` | one turn for every frame, until the window is closed |
| `FormResizable` | the user may change its size |
| `FormWidth`, `FormHeight` | its size now |
| `FormClose` | closes it after this frame |
| `FormClosing` | -1 in the frame in which the user wants to close it |
| `FormKeepOpen` | it stays open after all |
| `FormKey("Ctrl+S")` | -1 when the key was pressed and no widget used it. Names: `F1` to `F12`, `Enter`, `Esc`, `Tab`, `Space`, `Backspace`, `Del`, `Ins`, `Home`, `End`, `PgUp`, `PgDn`, `Up`, `Down`, `Left`, `Right`, or the character, after `Ctrl+`, `Shift+`, `Alt+`. With the Thai keyboard it is the Latin letter on the same key |
| `FormTimer(seconds, [id$])` | -1 once every so many seconds |
| `FormTextSize px` | the size of the text, and everything with it; 16 is normal |
| `FormFont file$, [bold$]` | a font file, or `"builtin"` for the 8x16 screen font |
| `FormYears era$, [firstDay$]` | the years that `DateBox` and `CalendarBox` show: `"BE"` is the Buddhist era of Thailand (2026 is 2569) with weeks from Monday, `"AD"` the Christian one with weeks from Sunday, as without it. `firstDay$` is `"Mon"` or `"Sun"`. The dates that the two give stay as they are: `"2026-12-31"` |
| `FormWord word$, shown$` | another word for one that formkit shows: OK, Cancel, Yes, No, Open, Save, Choose, Name, Replace, the months, Sun to Sat |

## Layout

Widgets go down the window one below the other.

| | |
|---|---|
| `ColumnAt x, y, w` | the next ones start here, at most `w` wide |
| `RowOf n` | the next `n` share a row |
| `RowWidths "120 * 80"` | a row with widths; `*` takes a share of what is left |
| `SameLine [gap]` | beside the last one |
| `SkipDown px` · `DividerLine` | some space · a line |
| `PanelBox title$, [h]` ... `PanelEnd` | a box in the column or row; without `h` it goes down to the foot |
| `PanelAt title$, x, y, w, h` | a box at a place; what follows goes inside it |
| `ScrollBox [h]` ... `ScrollEnd` | a part that scrolls |
| `more = ExpandBox(title$, more)` | a title that shows or hides what follows: `IF more THEN` |
| `x = SplitBar(x, y, h, low, high)` | a bar to drag between two parts |
| `SpaceBelow` | the height left down to the foot of the panel or window |

## For the next widget

| | |
|---|---|
| `NextAt x, y, [w], [h]` | exactly there |
| `NextWidth w` · `NextHeight h` | its size |
| `NextDisabled [flag]` | grey, and not to be used |
| `NextIcon name$` | an icon on a button or a label |
| `NextTip text$` | shown when the mouse rests on it |
| `NextHint text$` | grey text in an empty field |
| `NextPassword` · `NextReadOnly` · `NextMaxLen n` | for text boxes |
| `NextMask "(###) ###-####"` | `#` is a digit, `A` a letter, the rest is put in by itself, also digits: `"+66 ## ###"` |
| `NextList "a\|b\|c"` | words to choose from while typing |
| `NextAlign side$` · `NextColor ink~&` | for text: `"left"`, `"center"` or `"right"` |
| `NextStyle style$` | see [Styles](#styles) |
| `NextEnter side$, [after]` | comes in from `"left"`, `"right"`, `"up"` or `"down"` |
| `NextId id$` | a name, for widgets with the same label that come and go, and for one whose label changes while it is used |

## Text and pictures

| | |
|---|---|
| `Label text$` · `Heading text$` · `SmallText text$` | one line |
| `Paragraph text$` | as many lines as it needs |
| `IF LinkText(text$) THEN` | text to click |
| `PictureBox image&` | an image of `_LOADIMAGE` or `_NEWIMAGE` |
| `SpriteBox image&, count, [seconds]` | an animated one: `count` pictures side by side |
| `ProgressBar part` | 0 to 1; -1 when nobody knows how long |
| `SpinBox [text$]` | a ring that turns |

## Buttons and choices

| | |
|---|---|
| `IF Button(text$) THEN` | -1 when clicked |
| `IF PrimaryButton(text$) THEN` | the main one |
| `ok = CheckBox(text$, ok)` · `SwitchBox` | 0 or -1 |
| `n = RadioButton(text$, n, mine)` | `mine` is the number of this one |
| `n = ComboBox(text$, "a\|b\|c", n)` | from 1; 0 is none |
| `v = SliderBar(text$, v, low, high, [step])` | a handle to drag |

## Input

| | |
|---|---|
| `s$ = TextBox(text$, s$)` | one line |
| `s$ = TextArea(text$, s$)` | several lines |
| `n = NumberBox(text$, n, low, high, [step])` | a number with two buttons; it gives what is typed at once, always from `low` to `high` |
| `day$ = DateBox(text$, day$)` | `"2026-12-31"` or `""` |
| `day$ = CalendarBox(day$)` | a month that is always open |
| `ink~& = ColorBox(text$, ink~&)` | a palette |

## Lists, trees and tables

`count` is how many elements of the array are in use.

| | |
|---|---|
| `i = ListBox(items$(), count, i)` | the index of the chosen one |
| `ticks$ = CheckListBox(items$(), count, ticks$)` | a `"1"` or `"0"` for every row |
| `i = TreeBox(items$(), count, i)` | every space at the start of an item is one level |
| `row = TableBox("Name\|Qty:60>", cells$(), count, row)` | `:60` is a width, `>` lines up on the right |
| `row = GridBox("Name\|No!", cells$(), count, row)` | a table whose cells can be changed; not the columns with `!` |
| `GridColumn` | the column of the chosen cell |
| `HeaderClicked` | the column whose head was clicked, or 0 |

In a grid, double-click a cell, press Enter or F2, or just type. Enter goes down, Tab to
the next column, Esc gives the cell its old text again, Del empties it. What is typed is in
`cells$()` at once; `IsChanged` is -1 when the cell is done. A cell that the program changes
meanwhile keeps what the program put there.

## Charts

`ChartBox kind$, labels$, values$`: kind is `"bar"`, `"line"`, `"area"`, `"pie"` or
`"ring"`. Several series are separated by `;`:

```basic
ChartBox "bar", "Jan|Feb|Mar", "Shop:12|18|9;Web:5|9|14"
```

## Bars and menus

Call them right after `FormOpen`, in this order: `MenuBar`, `ToolBar`, `SideBar`. The
column starts beside and below them.

| | |
|---|---|
| `MenuBar("File:New=Ctrl+N,-,Exit\|Help:About")` | gives `"File:New"`, also by its shortcut |
| `ToolBar("new:New\|open:\|-\|Run")` | `icon:Text`, `icon:` or `Text`; gives the text, or the icon's name |
| `page = SideBar("home:Home\|Other", page, [w])` | pages down the left side |
| `page = TabBar("Home\|Other", page)` | tabs, in the column |
| `StatusBar "Ready\|Line 3"` | along the foot; all but the first part on the right |
| `PopupMenu("Cut\|-\|Delete=Del")` | opens with the right button on the last widget; gives the item |

## Dialogs and messages

| | |
|---|---|
| `DO WHILE DialogOpen(title$, w, h)` ... `LOOP` | a window of your own over the others |
| `DialogClose` | ends that loop; so do Esc and the cross. Let `LOOP` end it: with `EXIT DO` right after it, the next `DialogOpen` with the same title in the same frame does not open |
| `MsgBox title$, text$, [icon$]` | icon: `"info"`, `"ok"`, `"warning"`, `"error"`, `"question"` |
| `AskBox(title$, text$, ["Yes\|No"], [icon$])` | the number of the button, or 0 |
| `InputBox(title$, text$, [value$])` | a line of text |
| `OpenBox(title$, ["*.txt;*.bas"], [folder$])` | a file that exists, or `""` |
| `SaveBox(title$, [name$], [patterns$], [folder$])` | asks before a file is replaced |
| `FolderBox(title$, [folder$])` | a folder |
| `IsCancelled` | -1 when the last InputBox or file dialog was cancelled |
| `Toast text$, [seconds]` | a message that goes away by itself |

A pattern is a `*` and how the name ends: `"*.txt"`, `"*_old.bas"`. There is no `?`, and no
`*` in the middle. A text that is higher than the window scrolls, with the wheel or with Up,
Down, PgUp and PgDn.

## Animation

Buttons, switches, tabs, lists that open, scrolling, dialogs, messages and charts move by
themselves.

| | |
|---|---|
| `FormAnimate speed` | 1 is normal, 2 twice as fast, 0 none at all |
| `GlideTo(id$, target, [seconds])` | a value that glides to `target` whenever that changes |
| `PulseOf([seconds])` | 0 to 1 and back, all the time |
| `FormFade [seconds]` | the next frame comes in softly over this one |
| `NextEnter side$, [after]` | the next widget or `PanelBox` comes in from a side |

```basic
NextAt GlideTo("menu", x), 60, 200      ' the panel moves when x changes
PanelBox "Menu", 300
```

## About the widget just drawn

`IsChanged` · `IsEntered` (Enter or a double click) · `IsHovered` · `IsPressed` ·
`IsFocused` · `WidgetX` · `WidgetY` · `WidgetWidth` · `WidgetHeight` · `SetFocus` gives it
the keyboard.

## Styles

| | |
|---|---|
| `FormTheme "dark", [accent~&]` | or `"light"`; `accent~&` is another colour for the main button and what is chosen |
| `FormSetColor name$, ink~&` · `FormColor(name$)` | a colour of the theme: `back`, `face`, `ink`, `muted`, `line`, `accent`, `good` |
| `FormStyle kind$, style$` | all widgets of a kind, such as `"Button"`; `"*"` is every widget. A second one changes only the parts it names |
| `NextStyle style$` | one widget |

A style is a list such as `"fill:#FF8800 text:white border:none round:17"`:

| | |
|---|---|
| `fill` `text` `border` `accent` `muted` `good` | `#RRGGBB`, `#RGB`, `white`, `black`, `none`, or a colour of the theme |
| `round` `width` `height` | pixels |
| `font` | `normal`, `bold`, `small`, `title` |

## Icons

`new` `open` `save` `print` `cut` `copy` `paste` `undo` `redo` `find` `add` `remove`
`delete` `edit` `ok` `close` `home` `settings` `user` `mail` `info` `warning` `question`
`error` `left` `right` `up` `down` `play` `pause` `stop` `refresh` `calendar` `clock`
`image` `chart` `table` `list` `star` `heart` `lock` `menu` `download` `upload` `cart`

`FormIcon name$, x, y, ink~&, [big]` draws one. `FormNewIcon name$, shape$` makes one of
your own, as lines on a 16 by 16 grid: `"2 8 14 8|8 2 8 14"` is a cross, and `"o 8 8 5"` a
circle.

## Drawing and widgets of your own

| | |
|---|---|
| `IF CustomBox(id$, w, h) THEN` | takes its place in the layout, with the mouse and the keyboard of a button; drawing it is up to you |
| `FormBox x, y, w, h, fill~&, [corner], [border~&]` | |
| `FormLine x1, y1, x2, y2, ink~&, [thick]` | |
| `FormCircle x, y, radius, ink~&, [ring]` | `ring` is the width of the line; without it the circle is full |
| `FormText x, y, text$, ink~&, [style$]` | `y` is the middle of the line; style: `"bold"`, `"small"`, `"title"` |
| `FormTextWidth(text$, [style$])` | |
| `FormDrawOn image&` ... `FormDrawOff` | draws on an image of yours instead of the window |

The graphics statements of BASIC work too.
