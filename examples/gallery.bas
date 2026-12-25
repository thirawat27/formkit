' Every widget of formkit, page by page.
'
'   qbit install formkit
'   qb run examples/gallery.bas

'$IMPORT:'formkit'

DIM SHARED stock(1 TO 40, 1 TO 3) AS STRING, plan(1 TO 6, 1 TO 3) AS STRING
DIM SHARED cities(1 TO 8) AS STRING, jobs(1 TO 6) AS STRING, tree(1 TO 11) AS STRING
FOR i = 1 TO 40
    stock(i, 1) = "Item" + STR$(i)
    stock(i, 2) = LTRIM$(STR$((i * 37) MOD 90 + 1))
    stock(i, 3) = LTRIM$(STR$((i * 53) MOD 400 + 10)) + ".00"
NEXT
FOR i = 1 TO 8: READ cities(i): NEXT
FOR i = 1 TO 6: READ jobs(i): NEXT
FOR i = 1 TO 11: READ tree(i): NEXT
FOR i = 1 TO 6: READ plan(i, 1), plan(i, 2), plan(i, 3): NEXT
DATA Bangkok,Chiang Mai,Khon Kaen,Phuket,Songkhla,Ayutthaya,Rayong,Chonburi
DATA Write the code,Test it,Draw the pictures,Update the guide,Tag the release,Tell everyone
DATA "Project"," src","  main.bas","  screen.bas"," docs","  guide.md","  images","   logo.png"," tests","  first.bas","Notes"
DATA Design,Ann,3,Code,Ben,8,Tests,Ann,5,Pictures,Chai,2,Guide,Dao,4,Release,Ben,1

page = 1: volume = 40: qty = 3: size = 2: city = 2: news = -1
note$ = "Several lines of text." + CHR$(10) + "Undo with Ctrl+Z, copy with Ctrl+C."
day$ = "2026-03-14": ink~& = _RGB32(0, 121, 107): more = -1: done$ = "110000": node = 3: row = 2: splitX = 500: clock$ = TIME$

speed = 1: spot = 1

' eight pictures side by side for SpriteBox: a ball that bounces
ball& = _NEWIMAGE(8 * 60, 80, 32)
FormDrawOn ball&
FOR i = 0 TO 7
    h = ABS(SIN(i * _PI / 8)) * 50
    FormCircle i * 60 + 30, 64 - h, 13, _RGB32(224, 84, 84)
NEXT
FormDrawOff

Form "formkit gallery", 960, 660
FormResizable

DO WHILE FormOpen
    SELECT CASE MenuBar("File:New=Ctrl+N,Open...=Ctrl+O,Save as...=Ctrl+S,-,Exit|View:Light,Dark|Help:About")
        CASE "File:New": who$ = "": note$ = ""
        CASE "File:Open...": GOSUB OpenIt
        CASE "File:Save as...": GOSUB SaveIt
        CASE "File:Exit": FormClose
        CASE "View:Light": FormTheme "light"
        CASE "View:Dark": FormTheme "dark"
        CASE "Help:About": GOSUB About
    END SELECT
    SELECT CASE ToolBar("new:New|open:Open|save:Save|-|undo:|redo:|-|info:About")
        CASE "New": who$ = "": note$ = ""
        CASE "Open": GOSUB OpenIt
        CASE "Save": GOSUB SaveIt
        CASE "undo", "redo": Toast "Nothing to undo"
        CASE "About": GOSUB About
    END SELECT
    page = SideBar("edit:Input|ok:Choices|list:Lists|table:Tables|chart:Charts|menu:Windows|play:Animation|star:Your own", page)
    IF FormTimer(1) THEN clock$ = TIME$
    StatusBar "Ready|Page" + STR$(page) + "|" + clock$

    SELECT CASE page
        CASE 1: GOSUB InputPage
        CASE 2: GOSUB ChoicePage
        CASE 3: GOSUB ListPage
        CASE 4: GOSUB TablePage
        CASE 5: GOSUB ChartPage
        CASE 6: GOSUB WindowPage
        CASE 7: GOSUB MotionPage
        CASE 8: GOSUB OwnPage
    END SELECT
LOOP
SYSTEM

OpenIt:
f$ = OpenBox("Open a file")
IF f$ <> "" THEN Toast f$
RETURN

SaveIt:
f$ = SaveBox("Save as", "notes.txt")
IF f$ <> "" THEN Toast f$
RETURN

About:
MsgBox "About", "formkit: windows in plain BASIC.", "info"
RETURN

InputPage:
RowOf 2
PanelBox "Text", SpaceBelow
ScrollBox SpaceBelow
    NextHint "First and last name"
    who$ = TextBox("Name", who$)
    RowOf 2
    NextPassword
    secret$ = TextBox("Password", secret$)
    NextMask "(###) ###-####": NextHint "(000) 000-0000"
    phone$ = TextBox("Phone, with a mask", phone$)
    NextList "Apple|Apricot|Banana|Blueberry|Cherry|Mango|Orange"
    NextHint "Type a letter"
    fruit$ = TextBox("Fruit, with suggestions", fruit$)
    NextHeight 130
    note$ = TextArea("Notes", note$)
    RowOf 2
    NextIcon "save"
    IF PrimaryButton("Save") THEN Toast "Saved " + who$
    NextDisabled
    IF Button("Disabled") THEN Toast "Never shown"
ScrollEnd
PanelEnd
PanelBox "Values", SpaceBelow
ScrollBox SpaceBelow
    qty = NumberBox("Quantity", qty, 0, 99)
    day$ = DateBox("Date", day$)
    ink~& = ColorBox("Colour", ink~&)
    volume = SliderBar("Volume", volume, 0, 100)
    ProgressBar volume / 100
    DividerLine
    NextIcon "info"
    Label "A label with an icon"
    IF LinkText("A link to click") THEN Toast "Clicked"
    Paragraph "A paragraph is broken into lines that fit the panel. Text is UTF-8: café, naïve, 5 €."
ScrollEnd
PanelEnd
RETURN

ChoicePage:
RowOf 2
PanelBox "Choices", SpaceBelow
ScrollBox SpaceBelow
    agree = CheckBox("I agree", agree)
    news = SwitchBox("Send me news", news)
    DividerLine
    size = RadioButton("Small", size, 1)
    size = RadioButton("Medium", size, 2)
    size = RadioButton("Large", size, 3)
    city = ComboBox("Province", "Bangkok|Chiang Mai|Khon Kaen|Phuket", city)
    DividerLine
    more = ExpandBox("More options", more)
    IF more THEN
        fast = CheckBox("Faster start", fast)
        quiet = CheckBox("No sounds", quiet)
    END IF
ScrollEnd
PanelEnd
PanelBox "Calendar", SpaceBelow
    day$ = CalendarBox(day$)
    Label "Chosen: " + day$
PanelEnd
RETURN

ListPage:
RowOf 3
PanelBox "ListBox", SpaceBelow
    NextHeight SpaceBelow
    place = ListBox(cities(), 8, place)
    SELECT CASE PopupMenu("Rename|-|Delete")
        CASE "Rename": IF place THEN Toast "Rename " + cities(place)
        CASE "Delete": IF place THEN Toast "Delete " + cities(place)
    END SELECT
PanelEnd
PanelBox "CheckListBox", SpaceBelow
    NextHeight SpaceBelow
    done$ = CheckListBox(jobs(), 6, done$)
PanelEnd
PanelBox "TreeBox", SpaceBelow
    NextHeight SpaceBelow
    node = TreeBox(tree(), 11, node)
PanelEnd
RETURN

TablePage:
splitX = SplitBar(splitX, 74, FormHeight - 102, 400, FormWidth - 260)
ColumnAt 196, 90, splitX - 212
Heading "TableBox"
NextHeight SpaceBelow
item = TableBox("Name|Qty:60>|Price:80>", stock(), 40, item)
IF IsEntered THEN MsgBox "Stock", "You chose " + stock(item, 1)
ColumnAt splitX + 16, 90, FormWidth - splitX - 32
Heading "GridBox"
SmallText "Double-click a cell, or type. Drag the bar in the middle."
NextHeight 240
row = GridBox("Task|Who:90|Days:70>", plan(), 6, row)
total = 0
FOR i = 1 TO 6: total = total + VAL(plan(i, 3)): NEXT
Label "Days in all:" + STR$(total)
RETURN

ChartPage:
RowOf 2
PanelBox "Sales", (SpaceBelow - 10) / 2
    NextHeight SpaceBelow
    ChartBox "bar", "Jan|Feb|Mar|Apr|May|Jun", "Shop:12|18|9|22|26|24;Web:5|9|14|13|19|27"
PanelEnd
PanelBox "Visitors", (SpaceBelow - 10) / 2
    NextHeight SpaceBelow
    ChartBox "area", "Mon|Tue|Wed|Thu|Fri|Sat|Sun", "120|180|150|210|260|390|340"
PanelEnd
RowOf 2
PanelBox "Temperature", SpaceBelow
    NextHeight SpaceBelow
    ChartBox "line", "0|4|8|12|16|20", "Inside:21|20|22|25|24|22;Outside:-3|-5|2|9|7|1"
PanelEnd
PanelBox "Share", SpaceBelow
    NextHeight SpaceBelow
    ChartBox "ring", "Rice|Fruit|Drinks|Other", "40|25|20|15"
PanelEnd
RETURN

WindowPage:
RowOf 2
PanelBox "Messages", SpaceBelow
    IF Button("MsgBox") THEN MsgBox "Saved", "The file is saved.", "ok"
    IF Button("AskBox") THEN
        IF AskBox("Delete", "Delete this record? This cannot be undone.", "Delete|Cancel", "warning") = 1 THEN Toast "Deleted"
    END IF
    IF Button("InputBox") THEN
        n$ = InputBox("Name", "What is it called?", n$)
        IF NOT IsCancelled THEN Toast n$
    END IF
    IF Button("OpenBox") THEN GOSUB OpenIt
    IF Button("FolderBox") THEN f$ = FolderBox$("Choose a folder"): IF f$ <> "" THEN Toast f$
    IF PrimaryButton("A window of your own") THEN GOSUB OwnWindow
PanelEnd
PanelBox "ScrollBox", SpaceBelow
    ScrollBox
    FOR i = 1 TO 20
        NextId "setting" + STR$(i)
        x = CheckBox("Setting" + STR$(i), 0)
    NEXT
    ScrollEnd
PanelEnd
RETURN

OwnWindow:
DO WHILE DialogOpen("Settings", 380, 270)
    who$ = TextBox("Name", who$)
    day$ = DateBox("Since", day$)
    news = SwitchBox("Send me news", news)
    RowOf 2
    IF PrimaryButton("OK") THEN DialogClose: Toast "Kept"
    IF Button("Cancel") THEN DialogClose
LOOP
RETURN

MotionPage:
RowOf 2
NextEnter "up"
PanelBox "Moves of your own", 250
    speed = SliderBar("FormAnimate: how fast", speed, 0, 3, .5)
    IF IsChanged THEN FormAnimate speed
    IF Button("GlideTo") THEN spot = 1 - spot
    y = WidgetY + 78: w = FormWidth / 2 - 190
    FormCircle GlideTo("ball", WidgetX + 24 + spot * w, .6), y, 18, FormColor("accent")
    FormCircle GlideTo("slow", WidgetX + 24 + spot * w, 1.2), y + 44, 10 + 5 * PulseOf(1.5), FormColor("good")
PanelEnd
NextEnter "up", .1
PanelBox "Busy", 250
    SpinBox "Looking for files..."
    ProgressBar -1
    share = share + .004: IF share > 1.2 THEN share = 0
    ProgressBar share
    NextWidth 60
    SpriteBox ball&, 8, .9
PanelEnd
RowOf 4
FOR i = 1 TO 4
    NextEnter "left", i * .08
    NextId "card" + STR$(i)
    PanelBox "Card" + STR$(i), 110
        SmallText "NextEnter, one after"
        SmallText "the other"
    PanelEnd
NEXT
Paragraph "Buttons, switches, tabs, lists, dialogs, messages and charts move by themselves. FormAnimate 0 turns all of it off."
RETURN

OwnPage:
RowOf 2
PanelBox "Styles", 300
    NextStyle "fill:#FF8800 text:white border:none round:17"
    IF Button("Orange pill") THEN Toast "Orange"
    NextStyle "fill:#C62828"
    NextIcon "delete"
    IF PrimaryButton("Danger") THEN Toast "Careful"
    NextStyle "fill:#12182F text:#8CFF5A border:#8CFF5A round:0 font:bold"
    cmd$ = TextBox("", cmd$)
    NextStyle "accent:#B0208A"
    agree = CheckBox("Pink tick", agree)
PanelEnd
PanelBox "A widget of your own", 300
    RowOf 5
    FOR i = 1 TO 5
        IF StarBox(i, stars) THEN stars = i
    NEXT
    Label "Stars:" + STR$(stars)
PanelEnd
PanelBox "Icons", SpaceBelow
    icons$ = "new open save print cut copy paste undo redo find add remove delete edit ok close home settings user mail info warning question error left right up down play pause stop refresh calendar clock image chart table list star heart lock menu download upload cart "
    x = WidgetX + 16: y = WidgetY + 40: p = 1
    DO WHILE p < LEN(icons$)
        q = INSTR(p, icons$, " ")
        FormIcon MID$(icons$, p, q - p), x, y + 20, FormColor("ink"), -1
        p = q + 1: x = x + 46
        IF x > FormWidth - 70 THEN x = WidgetX + 16: y = y + 46
    LOOP
PanelEnd
RETURN

' A star to click, drawn with FormLine.
FUNCTION StarBox% (n, lit)
    StarBox% = CustomBox("star" + STR$(n), 0, 60)
    IF n <= lit OR IsHovered THEN c~& = _RGB32(240, 170, 0) ELSE c~& = FormColor("line")
    x = WidgetX + WidgetWidth / 2: y = WidgetY + 30
    FOR a = 0 TO 4
        t = a * 2.51327 - 1.5708
        FormLine x + 22 * COS(t), y + 22 * SIN(t), x + 22 * COS(t + 2.51327), y + 22 * SIN(t + 2.51327), c~&, 3
    NEXT
END FUNCTION
