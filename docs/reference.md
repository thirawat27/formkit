# Reference

Every statement and function of formkit. `[...]` may be left out. Lists in a string are
separated by `|`.

A program takes the modules that it needs, `formkit` always:

| | |
|---|---|
| `'$IMPORT:'formkit'` | the window, the usual widgets, styles, themes and drawing |
| `'$IMPORT:'formkit_more'` | more widgets and layouts; what needs it is marked **formkit_more** below |
| `'$IMPORT:'formkit_extra'` | codes to scan, dataframes and Thai words, see [formkit_extra](#formkit_extra) |
| `'$IMPORT:'formkit_icons'` | 1,865 more icons, see [Icons](#icons) |

`formkit_more` and `formkit_extra` are made of smaller modules. A program that needs only one
of them compiles faster when it imports that one instead:

| | |
|---|---|
| `formkit_widgets` | all of `formkit_more` but what the next two have |
| `formkit_texts` | `MarkdownBox` `CodeView` `ImageView` `CarouselBox` |
| `formkit_data` | `formkit_widgets`, and `DataBox` `TreeTable` `CheckTreeBox` `PropertyBox` `TransferBox` `OrderBox` `KanbanBox` `MonthBox` |
| `formkit_codes` | `QrBox` `BarcodeBox` `PromptPayBox` |
| `formkit_thai` | `ThaiText` |
| `formkit_frames` | `FrameHeads` `FrameCells` `FrameSeries` `FrameChart` |

With **formkit_more**, `ItemOf(list$, i)` gives item `i` of a list, from 1, and `ItemCount(list$)`
says how many there are. `examples/catalog.bas` shows nearly everything here at work.

- [The window](#the-window)
- [Layout](#layout)
- [For the next widget](#for-the-next-widget)
- [Text and pictures](#text-and-pictures)
- [Buttons and choices](#buttons-and-choices)
- [Input](#input)
- [Sliders and colours](#sliders-and-colours)
- [Lists, trees and tables](#lists-trees-and-tables)
- [Tables with more](#tables-with-more)
- [Boards, months and order](#boards-months-and-order)
- [Charts](#charts)
- [Figures and states](#figures-and-states)
- [Texts, code and pictures](#texts-code-and-pictures)
- [Containers](#containers)
- [Bars and menus](#bars-and-menus)
- [Dialogs and messages](#dialogs-and-messages)
- [Commands and notices](#commands-and-notices)
- [Animation](#animation)
- [About the widget just drawn](#about-the-widget-just-drawn)
- [Styles](#styles)
- [Themes](#themes)
- [Icons](#icons)
- [Drawing and widgets of your own](#drawing-and-widgets-of-your-own)
- [formkit_extra](#formkit_extra)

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
| `FormKey("Ctrl+S")` | -1 when the key was pressed and no widget used it; while a list or a menu is open, keys without `Ctrl+` or `Alt+` are for that. Names: `F1` to `F12`, `Enter`, `Esc`, `Tab`, `Space`, `Backspace`, `Del`, `Ins`, `Home`, `End`, `PgUp`, `PgDn`, `Up`, `Down`, `Left`, `Right`, or the character, after `Ctrl+`, `Shift+`, `Alt+`. With the Thai keyboard it is the Latin letter on the same key |
| `FormTimer(seconds, [id$])` | -1 once every so many seconds |
| `FormTextSize px` | the size of the text, and everything with it; 16 is normal |
| `FormFont file$, [bold$]` | a font file, or `"builtin"` for the 8x16 screen font |
| `FormSpareFont file$` | the font for Japanese, Chinese and Korean letters; one is looked for without it, for Korean name one such as `"malgun.ttf"` with its folder |
| `FormYears era$, [firstDay$]` | the years that `DateBox` and `CalendarBox` show: `"BE"` is the Buddhist era of Thailand (2026 is 2569) with weeks from Monday, `"AD"` the Christian one with weeks from Sunday, as without it. `firstDay$` is `"Mon"` or `"Sun"`. The dates that the two give stay as they are: `"2026-12-31"` |
| `FormWord word$, shown$` | another word for one that formkit shows: OK, Cancel, Yes, No, Open, Save, Choose, Name, Replace, the months, Sun to Sat |
| `FormMouseX`, `FormMouseY` | where the mouse is, in pixels of the window |
| `FormMouse("down")` | also `"pressed"` and `"released"` (in this frame), `"double"`, `"right"`: -1 when it is so |

## Layout

Widgets go down the window one below the other.

| | |
|---|---|
| `ColumnAt x, y, w` | the next ones start here, at most `w` wide |
| `RowOf n` | the next `n` share a row |
| `RowWidths "120 * 80"` | a row with widths; `*` takes a share of what is left, `2*` two shares, `*100-300` a share from 100 to 300 pixels, `25%` a part of the whole |
| `SameLine [gap]` | beside the last one |
| `SkipDown px` · `DividerLine` | some space · a line |
| `PanelBox title$, [h]` ... `PanelEnd` | a box in the column or row; without `h` it goes down to the foot |
| `PanelAt title$, x, y, w, h` | a box at a place; what follows goes inside it |
| `ScrollBox [h]` ... `ScrollEnd` | a part that scrolls |
| `more = ExpandBox(title$, more)` | a title that shows or hides what follows: `IF more THEN` |
| `x = SplitBar(x, y, h, low, high)` | a bar to drag between two parts |
| `SpaceBelow` | the height left down to the foot of the panel or window |

**formkit_more**:

| | |
|---|---|
| `GridOf cols, [h]` ... `GridEnd` | cells from left to right, `cols` in a row |
| `GridFit least, [h]` ... `GridEnd` | as many columns as fit when none is narrower than `least` |
| `NextSpan cols, [rows]` | the next one covers several cells; `rows` needs a grid with `h` |
| `FlowRow` ... `FlowEnd` | side by side, as many as fit in a row |
| `AlignItems side$, [level$]` | where narrow widgets go: `"left"`, `"center"`, `"right"`; low ones in a row: `"foot"`, `"middle"`, `"top"` |
| `LayoutGap px` | the space between the widgets of this column or panel |
| `BreakAt("600\|900")` | 1 when the room is below 600 pixels, 2 below 900, else 3 |
| `RoomWidth` | the width that the next widget gets when it takes all there is |

```basic
SELECT CASE BreakAt("600|900")          ' the page follows the width of the window
    CASE 1: RowOf 1
    CASE 2: RowOf 2
    CASE 3: RowOf 4
END SELECT
GridOf 3, 120
    NextSpan 2, 2: PanelBox "Large": PanelEnd
    PanelBox "Small": PanelEnd
    PanelBox "Small": PanelEnd
GridEnd
```

More boxes are in [Containers](#containers).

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
| `NextClass names$` | takes the styles of [`FormClass`](#styles) |
| `NextState state$, [text$]` | what a check found: `"error"`, `"warning"` or `"ok"` colours the field, `text$` is a message under it |
| `NextGrow [lines]` | the text area is as high as its text, up to so many lines |
| `NextChart options$` | see [Charts](#charts) |
| `NextBare` | works as always but draws nothing: you draw it, see [Drawing](#drawing-and-widgets-of-your-own) |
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

**formkit_more**:

| | |
|---|---|
| `IF IconButton(icon$, [tip$]) THEN` | only an icon |
| `IF FloatButton(icon$, [corner$], [text$]) THEN` | a round button over a corner: `"right"`, `"left"`, `"top right"`, `"top left"`, or where `NextAt` says |
| `on = ToggleButton(text$, on)` | a button that stays down, 0 or -1 |
| `n = SegmentBar("Day\|Week", n)` | one choice of a few, side by side; also `icon:Text` and `icon:` |
| `ButtonGroup("cut:Cut\|copy:Copy")` | joined buttons; gives the text of the clicked one |
| `SplitButton("Save", "Save as...\|Save all")` | a button with a menu beside it; gives the text of what was chosen |
| `DropButton("Export", "PDF\|Excel")` | a button that opens a menu |
| `chips$ = ChipBox(chips$)` | labels that can be taken away; with `NextReadOnly` they only stand there |
| `n = RatingBox(text$, n, [most])` | stars, 5 of them |

```basic
SELECT CASE SplitButton("Save", "Save as...|Save all")
    CASE "Save": Toast "Saved"
    CASE "Save all": Toast "All saved"
END SELECT
size = SegmentBar("S|M|L", size)
```

## Input

| | |
|---|---|
| `s$ = TextBox(text$, s$)` | one line |
| `s$ = TextArea(text$, s$)` | several lines |
| `n = NumberBox(text$, n, low, high, [step])` | a number with two buttons; it gives what is typed at once, always from `low` to `high` |
| `day$ = DateBox(text$, day$)` | `"2026-12-31"` or `""` |
| `day$ = CalendarBox(day$)` | a month that is always open |
| `ink~& = ColorBox(text$, ink~&)` | a palette |

**formkit_more**:

| | |
|---|---|
| `s$ = SearchBox(text$, s$)` | with a cross that empties it; so does Esc |
| `s$ = PasswordBox(text$, s$)` | with an eye that shows it; so does F2 |
| `tags$ = TagBox(text$, tags$)` | words, with Enter or a comma after each |
| `n = FindComboBox(text$, items$, n)` | a ComboBox for a long list: type a part of a word |
| `ticks$ = MultiComboBox(text$, items$, ticks$)` | several of a list; `"101"` is the first and the third |
| `at$ = TimeBox(text$, at$, [step])` | `"14:30"` or `""`; the arrows and the wheel change the marked part |
| `stay$ = DateRangeBox(text$, stay$)` | `"2026-04-10\|2026-04-14"` or `""` |
| `code$ = PinBox(text$, code$, count, [letters])` | a digit in each box; `IsEntered` when the last one is typed |
| `f$ = FileField(text$, f$, [patterns$], [mode$])` | a file name to type, choose or drop; mode: `"open"`, `"save"`, `"folder"` |
| `f$ = DropArea(text$, [patterns$])` | a place to drop files on; the names, in the frame they come |

```basic
IF LEN(pass$) < 8 THEN NextState "error", "8 letters at least"
pass$ = PasswordBox("Password", pass$)
stay$ = DateRangeBox("Stay", stay$)
first$ = ItemOf(stay$, 1)
```

## Sliders and colours

In **formkit_more**.

| | |
|---|---|
| `price$ = RangeBar(text$, price$, low, high, [step])` | two handles: `"20\|80"`; the arrows move the lower one, with Shift the upper one |
| `v = TallSlider(text$, v, low, high, [step])` | a slider that stands; `NextHeight` says how high |
| `v = KnobBox(text$, v, low, high, [step])` | a knob: drag it up or down, or the wheel or the arrows |
| `ink~& = ColorPicker(text$, ink~&, [alpha])` | any colour, with its number to type; `alpha` not 0 has a bar for how much shines through |

```basic
RowWidths "60 90 *"
NextHeight 200: bass = TallSlider("Bass", bass, -12, 12)
turn = KnobBox("Volume", turn, 0, 100)
ink~& = ColorPicker("Colour", ink~&)
```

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

## Tables with more

In **formkit_more**.

`row = DataBox(heads$, cells$(), count, row, [options$], [marks$])` is a `TableBox` that
sorts, finds and more. It gives the row in `cells$()`, however it is sorted.

| Option | |
|---|---|
| `sort` | a click on a heading sorts by it |
| `filter` | a field above it that finds rows |
| `resize` `move` | the edge of a heading can be dragged · the heading itself |
| `ticks` | a box to tick in every row; `marks$` has `"1"` for each ticked one |
| `multi` | Ctrl and Shift choose more rows, in `marks$` too |
| `pages:20` | 20 rows at a time |
| `stripes` | every second row is darker |

A heading may say what its column shows: `Share:120=bar` (0 to 100), `=badge`, `=icon`,
`=tick` (1 or 0), `=stars`, `=spark` (`3,5,2`) or `=color`. A cell may begin with a style of its
own: `"{text:#C62828 fill:#FFEBEE icon:warning font:bold}12"`.

```basic
row = DataBox("Name|Qty:60>|Share:120=bar|State=badge", cells$(), count, row, "sort filter ticks pages:20", marks$)
```

Keys: the arrows, PgUp and PgDn; Left and Right choose a column, Ctrl+Up and Ctrl+Down sort by
it, Ctrl+Left and Ctrl+Right move it, Shift+Left and Shift+Right change its width; Space ticks
the row, Ctrl+A all.

| | |
|---|---|
| `DataRefresh` | after the program changed a sorted or filtered table with more than 2000 cells; in a smaller one that is noticed |
| `row = TreeTable(heads$, cells$(), count, row, [options$], [marks$])` | the first column is a tree; spaces in front are the level |
| `ticks$ = CheckTreeBox(items$(), count, ticks$)` | a tree with ticks; one on a part ticks all in it |
| `row = PropertyBox(names$(), values$(), count, [h])` | names and values, each with a field that suits it; gives the row that was changed |
| `chosen$ = TransferBox(items$, chosen$, [left$], [right$])` | two lists; `"1"` for every item on the right |

The names of a `PropertyBox`: `Title`, `Width=number:0,500,10`, `Kind=list:One,Two`,
`Shown=tick`, `Ink=color`, `Day=date`, `At=time`, `Id=fixed`, and `# Look` for a heading.

## Boards, months and order

In **formkit_more**.

| | |
|---|---|
| `i = OrderBox(items$(), count, i)` | rows to drag into order; or Ctrl+Up and Ctrl+Down |
| `card = KanbanBox("To do\|Done", cards$(), count, card)` | cards to drag between columns; one is `"column\|title\|text\|label"`. The arrows choose a card, with Ctrl they move it |
| `day$ = MonthBox(day$, events$(), count)` | a month; an event is `"2026-04-10\|Party"`, with `\|#C2255C` a colour, and `"2026-04-13..2026-04-15\|Trip"` is on several days |
| `MonthEvent` | the event that was clicked, or 0 |
| `MovedFrom`, `MovedTo` | what the user moved in the last widget, and where to; 0 for none |
| `ClosedItem` | the one that the user took out of the last widget, or 0 |

The array is changed when something is moved. Another array of the program can follow:

```basic
i = OrderBox(songs$(), count, i)
IF MovedTo THEN Toast "Song" + STR$(MovedFrom) + " is now number" + STR$(MovedTo)
```

## Charts

`ChartBox kind$, labels$, values$`. Several series are separated by `;`:

```basic
ChartBox "bar", "Jan|Feb|Mar", "Shop:12|18|9;Web:5|9|14"
```

| Kind | |
|---|---|
| `bar` `stack` | bars beside each other · on each other |
| `hbar` `hstack` | the same, lying |
| `line` `area` | |
| `combo` | bars, and the last series as a line |
| `pie` `ring` | parts of a whole |
| `scatter` | points: `"A:1,2\|2,3;B:3,1"`; the labels are not used |
| `radar` | the labels are the corners |
| `candle` | four series: Open, High, Low, Close |
| `heat` | a coloured cell for every value; the series are the rows |

`NextChart options$` says how the next one looks: `legend:off` or `legend:foot`, `min:0`,
`max:100`, `prefix:$`, `suffix:%`, `digits:1`, `commas` (1,250,000), `smooth` (round lines) and
`tips` (the values under the mouse). `_` is a space.

```basic
NextChart "tips commas prefix:$ min:0"
ChartBox "stack", "Jan|Feb", "Shop:1200|900;Web:500|700"
```

## Figures and states

In **formkit_more**.

| | |
|---|---|
| `StatCard title$, value$, [change$], [icon$], [values$]` | a number that matters; `"+12%"` is green, `"-3%"` red |
| `Badge text$, [state$]` | a small label: `"error"`, `"warning"`, `"ok"`, `"info"` or grey |
| `BadgeOn text$, [state$]` | on the corner of the widget just drawn; nothing for `"0"` |
| `AvatarBox person$, [image&], [size]` | a round picture, or the first letters of the name |
| `AlertBar state$, text$` | a message that stays in the page |
| `shown = AlertBox(state$, text$, shown)` | with a cross |
| `ProgressRing part, [text$], [size]` | 0 to 1; -1 turns |
| `GaugeBox text$, v, low, high, [zones$], [unit$]` | a dial; zones: `"60=good\|80=warn\|100=bad"` |
| `SparkLine values$, [kind$]` | a tiny chart: `"line"`, `"area"`, `"bar"` |
| `n = StepBar("Cart\|Address\|Pay", n)` | the steps of a task; a click goes back |
| `TimelineBox "09:00=Order\|10:30=Packed=by Ann", [now]` | what happened, one below the other |
| `n = CrumbBar("Home\|Fruit\|Mango")` | where a page is; the clicked one, or 0 |
| `page = PageBar(page, pages)` | the pages of a long list |
| `SkeletonBox [lines]` | grey bars while something is loaded |
| `IF EmptyBox(icon$, title$, [text$], [button$]) THEN` | for a page with nothing in it |
| `KeyCaps "Ctrl+S"` | keys drawn as keys |

```basic
GridFit 200
    StatCard "Sales", "1,204", "+12 %", "cart", "3|5|4|8|7|9"
    StatCard "Orders", "318", "-4 %", "list"
GridEnd
IF IconButton("mail", "Messages") THEN Toast "No new ones"
BadgeOn "3"
```

## Texts, code and pictures

In **formkit_more**.

| | |
|---|---|
| `link$ = MarkdownBox(text$)` | headings, `**bold**`, `*stressed*`, code, lists, quotes, lines and links; gives the link that was clicked |
| `CodeView text$, [language$], [h]` | lines with numbers, coloured for `"bas"`; Ctrl+C copies all |
| `ImageView id$, image&, [h]` | the wheel makes it larger, dragging moves it, a double click shows all |
| `n = CarouselBox(images&(), count, n, [seconds])` | one picture after the other |

```basic
nl$ = CHR$(10)
link$ = MarkdownBox("## News" + nl$ + "- **fast**" + nl$ + "- see [the page](https://example.com)")
CodeView "FOR i = 1 TO 3" + nl$ + "    PRINT i" + nl$ + "NEXT"
```

## Containers

In **formkit_more**.

| | |
|---|---|
| `CardBox title$, [h]` ... `CardEnd` | a box as high as what is in it |
| `part = AccordionBox(title$, part, mine)` | titles of which one is open: `IF part = mine THEN` |
| `n = TabStrip(names$, n, [canAdd])` | tabs to close and to drag; `names$` is changed, `ClosedItem`, `MovedFrom` and `MovedTo` tell. With `canAdd` there is a +, and `IsEntered` is -1 when it is clicked |
| `SplitBox id$, way$, first, [h]` ... `SplitNext` ... `SplitEnd` | two parts with a bar to drag: `"across"` or `"down"` |
| `FootBox [h]` ... `FootEnd` | a strip that stays at the foot; call it first |
| `page = WizardBox(steps$, page)` | the pages of a task with Back and Next; one more than there are after Finish |
| `DO WHILE DrawerOpen(title$, [side$], [size])` ... `LOOP` | a panel that slides in from a side |
| `DO WHILE PopoverOpen(w, h)` ... `LOOP` | a small box at the widget just drawn; `DialogClose` ends both |

```basic
FootBox
    IF PrimaryButton("Save") THEN Toast "Saved"
FootEnd
SplitBox "main", "across", 220
    Label "left"
SplitNext
    IF Button("Filter") THEN
        DO WHILE DrawerOpen("Filter", "right", 280)
            fresh = CheckBox("Only fresh ones", fresh)
        LOOP
    END IF
SplitEnd
```

## Bars and menus

Call them right after `FormOpen`, in this order: `MenuBar`, `ToolBar`, `SideBar`. The
column starts beside and below them.

Tab does not go to `MenuBar`, `ToolBar` and `SplitBar`: give what they do a shortcut in the menu,
or open the menu with `MenuOpen` of `formkit_more`. In an open menu or list the arrows, Home, End,
PgUp, PgDn, Enter and Esc work. An item of a menu may have a submenu, `"Recent{One;Two}"`, but
the items of a submenu cannot have one.

| | |
|---|---|
| `MenuBar("File:New=Ctrl+N,-,Exit\|Help:About")` | gives `"File:New"`, also by its shortcut |
| `ToolBar("new:New\|open:\|-\|Run")` | `icon:Text`, `icon:` or `Text`; gives the text, or the icon's name. What does not fit in the window is in a menu at its right end |
| `page = SideBar("home:Home\|Other", page, [w])` | pages down the left side |
| `page = TabBar("Home\|Other", page)` | tabs, in the column |
| `StatusBar "Ready\|Line 3"` | along the foot; all but the first part on the right |
| `PopupMenu("Cut\|-\|Delete=Del")` | opens with the right button on the last widget; gives the item |

**formkit_more**:

| | |
|---|---|
| `MenuOpen` | opens the first menu, for the keyboard: `IF FormKey("F10") THEN MenuOpen` |

In every menu `[x]Lines` has a tick, `[ ]Lines` room for one, and `Zoom{50 %;100 %}` opens
another menu; the tick is not in what is given, and a chosen one there is `"View:Zoom:50 %"`.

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

## Commands and notices

In **formkit_more**.

| | |
|---|---|
| `SELECT CASE CommandBox(commands$, [hint$])` | all commands of a program to find by typing, in every frame; Ctrl+K opens it. What follows `=` is only shown |
| `CommandOpen` | opens it too |
| `ShortcutBox title$, list$` | a window with the shortcuts; `# Files` is a heading |
| `ToastBox kind$, text$, [action$], [seconds]` | a `Toast` with a colour and a button, that F8 presses too |
| `ToastAction` | -1 once after that button |
| `Notify title$, [text$], [state$]` | a notice that is kept, up to 50 of them |
| `NoticeButton` | a bell with their number, that shows them |
| `NoticeCount` · `NoticeClear` | those not looked at yet · forgets all |

```basic
SELECT CASE CommandBox("New file=Ctrl+N|Dark theme")
    CASE "New file": text$ = "": ToastBox "ok", "Emptied", "Undo"
    CASE "Dark theme": FormTheme "dark"
END SELECT
IF ToastAction THEN text$ = old$
IF FormKey("F1") THEN ShortcutBox "Shortcuts", "# Files|Ctrl+N=New|Ctrl+K=Find a command"
```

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
| `FormStyle kind$, style$` | all widgets of a kind, such as `"Button"`; `"*"` is every widget, `"#save"` the one with `NextId "save"`. A second one changes only the parts it names, `""` takes it all away |
| `FormClass name$, style$` | a style with a name, for `NextClass` and for `class:` in other styles |
| `NextStyle style$` | one widget |
| `NextClass names$` | classes for one widget; the last one wins |
| `FormNewFont name$, px, [file$], [bold]` | a font for `font:` and `FormText`; `file$` `""` is the font of the rest |

A style is a list such as `"fill:#FF8800 text:white border:none round:17"`:

| | |
|---|---|
| `fill` `text` `border` `accent` `muted` `good` | `#RRGGBB`, `#RGB`, `white`, `black`, `none`, or a colour of the theme |
| `round` `width` `height` | pixels |
| `font` `size` `leading` | `normal`, `bold`, `small`, `title` or a name of `FormNewFont` · size of the text · height of a line |
| `padding` `margin` `gap` | space inside · around · between what is inside |
| `thick` `corners` | of the border · four of them: `8,8,0,0` |
| `shadow` `opacity` | how far it reaches · 0 to 100 |
| `fill2` `way` | `fill` becomes this colour, `down` or `across` |
| `icon` `iconsize` `iconcolor` `iconside` | its name, size, colour, `left` or `right` |
| `class` | the parts of a `FormClass` |

`hover.` `press.` `focus.` `on.` and `off.` before a name are for that state only; `off.` is a
disabled one.

```basic
FormClass "soft", "round:12 border:none shadow:4 hover.fill:#E3F2FD"
FormClass "danger", "class:soft fill:bad text:white"
FormStyle "Button", "class:soft"
NextClass "danger"
IF Button("Delete") THEN Toast "Deleted"
```

## Themes

| | |
|---|---|
| `FormTheme name$, [accent~&]` | `light`, `dark`, `paper`, `forest`, `ocean`, `rose`, `night`, `coal` or `contrast`; `accent~&` is another colour for the main button and what is chosen |
| `FormSetColor name$, ink~&` · `FormColor(name$)` | a colour of the theme: `back`, `face`, `ink`, `muted`, `line`, `accent`, `good`, `warn`, `bad` |
| `FormSetSize name$, px` · `FormSize(name$)` | a measure at the 16-pixel text size: `round`, `height`, `gap`, `rows`, `padding`; `FormSize("text")` is the size of the text |
| `FormDensity name$` | `"compact"`, `"normal"` or `"roomy"`: all measures but the corners |
| `FormThemeText` · `FormSetTheme(text$)` | the whole look as text, with the styles and classes · takes it from there, -1 when it did |
| `FormSaveTheme(file$)` · `FormLoadTheme(file$)` | the same with a file |

```basic
FormTheme "forest"
FormDensity "compact"
FormSetSize "round", 10
IF FormSaveTheme("my.theme") THEN Toast "Saved"
```

The editor on the right of `examples/catalog.bas` changes all of it while the program runs.

## Icons

`new` `open` `save` `print` `cut` `copy` `paste` `undo` `redo` `find` `add` `remove`
`delete` `edit` `ok` `close` `home` `settings` `user` `mail` `info` `warning` `question`
`error` `left` `right` `up` `down` `play` `pause` `stop` `refresh` `calendar` `clock`
`image` `chart` `table` `list` `star` `starfull` `heart` `lock` `menu` `download` `upload`
`cart` `eye` `eyeoff` `bell` `filter` `more` `grip` `sun` `moon` `tag` `flag` `link` `globe`
`send` `code` `phone` `camera`

`FormIcon name$, x, y, ink~&, [big]` draws one. `FormNewIcon name$, shape$` makes one of
your own, as lines on a 16 by 16 grid: `"2 8 14 8|8 2 8 14"` is a cross, and `"o 8 8 5"` a
circle. A part that starts with `f ` is filled: `"f 8 2 14 13 2 13"`.

The shape may also be the path of an SVG icon on a grid of 24 by 24, what stands in its `d`:
`FormNewIcon "tent", "M12 4.5L21 19.5H3Z"`. Its lines are 1.9 thick, or as thick as a number
before the path says. `fill` before it fills it, `cut` takes it away from the parts before it:
`"fill M2 2H22V22H2Z|cut 1.8 M6 12H18"` is a square with a line cut out of it.

### More icons

`'$IMPORT:'formkit_icons'` adds the 1,865 icons of
[Alovira](https://github.com/thirawat27/Alovira/blob/main/assets/pictures/all-icons.png). Their
names work wherever an icon has a name, also in `ToolBar`, `SideBar`, `DataBox` and styles:

```basic
'$IMPORT:'formkit'
'$IMPORT:'formkit_icons'
Form "Trip", 420, 200
DO WHILE FormOpen
    NextIcon "package-plus"
    IF Button("Pack") THEN Toast "Packed"
    NextIcon "airplane"
    IF PrimaryButton("Fly") THEN FormClose
LOOP
SYSTEM
```

| | |
|---|---|
| `bell-solid` `star-line` | filled, and the outline of one that is filled by itself |
| `circle-plus` `circle-plus-solid` `square-plus` `square-plus-solid` | in a frame |
| `document-plus` | with a mark: `plus` `minus` `close` `check` `upload` `download` `share` `alert` `clock` `search` `heart` `star` |
| `bell-off` | crossed out |
| `alovira-bell` | the one of Alovira where formkit has an icon of that name itself |

`FormIconNames([find$])` gives the names that have all words of `find$` in them, with `|` between
them. The page Icons of `examples/catalog.bas` shows all of them and copies the name of the one
that is clicked. A program with this module is about 0.3 MB larger.

## Drawing and widgets of your own

| | |
|---|---|
| `IF CustomBox(id$, w, h) THEN` | takes its place in the layout, with the mouse and the keyboard of a button; drawing it is up to you |
| `FormBox x, y, w, h, fill~&, [corner], [border~&]` | |
| `FormLine x1, y1, x2, y2, ink~&, [thick]` | |
| `FormCircle x, y, radius, ink~&, [ring]` | `ring` is the width of the line; without it the circle is full |
| `FormText x, y, text$, ink~&, [style$]` | `y` is the middle of the line; style: `"bold"`, `"small"`, `"title"` |
| `FormTextWidth(text$, [style$])` | |
| `FormCanShow(text$)` | after `FormOpen`: 0 when the text has Japanese, Chinese or Korean letters and the computer has no font for them |
| `FormDrawOn image&` ... `FormDrawOff` | draws on an image of yours instead of the window |
| `FormGradient x, y, w, h, ink1~&, ink2~&, [way$], [corner]` | `"down"` or `"across"` |
| `FormShadow x, y, w, h, [corner], [size]` | call it before the box |
| `FormArc x, y, radius, from, till, thick, ink~&` | degrees, 0 above and then clockwise; a slice when `thick` is the radius |
| `FormPolygon "x,y\|x,y\|x,y", ink~&` | a filled shape |
| `FormClipOn x, y, w, h` ... `FormClipOff` | only this part of the window is drawn on |
| `FormMix(a~&, b~&, part)` | a colour between two |

The graphics statements of BASIC work too.

After a `CustomBox`, or any widget with `NextBare`:

| | |
|---|---|
| `WidgetBox [fill~&]` | the box, shadow and border that its styles ask for, and the ring of the keyboard |
| `WidgetColor(name$)` | a colour with its styles and state: `face`, `ink`, `line`, `accent`, `muted`, `good`, `bad`, `warn`, `soft`, `onaccent` |
| `WidgetKey("Left")` | -1 when the key was pressed while it has the keyboard |
| `WidgetTyped` · `WidgetWheel` | the letters typed into it · how far the wheel was turned over it, below 0 for up |
| `WidgetEase(target, [seconds])` | a value that goes softly to `target` |
| `WidgetCursor shape$` | `"link"`, `"text"`, `"crosshair"`, `"horizontal"`, `"vertical"`, `"move"`, `"default"` |

**formkit_more**:

| | |
|---|---|
| `SetChanged [flag]` · `SetEntered [flag]` | what `IsChanged` and `IsEntered` give after it |
| `KeepText id$, text$` · `KeptText(id$, [usual$])` | a text that lives as long as the widget is there |
| `KeepNumber id$, value` · `KeptNumber(id$, [usual])` | a number |

```basic
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'

Form "Fruit", 300, 200
DO WHILE FormOpen
    apples = CountTile("apples")
LOOP
SYSTEM

' a tile that counts its clicks by itself: n = CountTile("apples")
FUNCTION CountTile (id$)
    n = KeptNumber(id$)
    NextId id$
    IF CustomBox("tile", 120, 60) THEN n = n + 1: SetChanged
    IF WidgetKey("Del") THEN n = 0: SetChanged
    KeepNumber id$, n
    WidgetBox FormMix(WidgetColor("face"), WidgetColor("accent"), WidgetEase(-IsHovered) * .2)
    FormText WidgetX + 16, WidgetY + 30, id$ + STR$(n), WidgetColor("ink"), "bold"
    CountTile = n
END FUNCTION
```

## formkit_extra

These modules, `formkit_codes`, `formkit_thai` and `formkit_frames`, are for what other packages do:
the codes are of [codemark](https://github.com/thirawat27/codemark), the PromptPay text and the
Thai words of [siamtext](https://github.com/thirawat27/siamtext), the tables of
[dataframe](https://github.com/thirawat27/dataframe). They are installed with formkit.

| | |
|---|---|
| `QrBox text$, [caption$], [size], [level$]` | a QR code; level `"L"`, `"M"`, `"Q"` or `"H"` |
| `BarcodeBox code$, [kind$], [h]` | `"ean13"`, `"ean8"`, `"upca"` or `"code128"` |
| `ok = PromptPayBox(target$, [amount], [size], [caption$])` | a PromptPay code with the amount in Thai words, or `caption$`, below it; 0 and a message when the phone number, the citizen id or the amount is wrong |
| `ThaiText(text$)` | the text with places between Thai words where a line may end, for `Paragraph`, `MarkdownBox` and the others |
| `FrameHeads(df&)` · `FrameCells df&, cells$()` | the headings and the cells of a dataframe, for `TableBox` and `DataBox` |
| `FrameChart kind$, df&, labels$, columns$` | a chart of its columns; several with `\|` |
| `FrameSeries(df&, columns$)` | the values for a `ChartBox` |

```basic
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'dataframe'
'$IMPORT:'formkit_extra'

REDIM cells(1 TO 1, 1 TO 1) AS STRING
df& = DF_ParseCSV("Month,Sales" + CHR$(10) + "Jan,12" + CHR$(10) + "Feb,18")
FrameCells df&, cells()
Form "Sales", 640, 480
DO WHILE FormOpen
    row = DataBox(FrameHeads(df&), cells(), DF_Rows(df&), row, "sort")
    FrameChart "bar", df&, "Month", "Sales"
    IF PromptPayBox("081-234-5678", 120) = 0 THEN Label "Look at the number"
    Paragraph ThaiText("ข้อความภาษาไทยยาวๆ แบ่งบรรทัดระหว่างคำ")
LOOP
SYSTEM
```
