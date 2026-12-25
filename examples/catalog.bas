' The catalogue: every newer component of formkit page by page, and beside it the theme and
' the styles to play with. The codes and the dataframe come from formkit_extra, the page
' with all icons from formkit_icons.
'
'   qbit install formkit codemark dataframe siamtext
'   qb run examples/catalog.bas

'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'dataframe'
'$IMPORT:'formkit_extra'
'$IMPORT:'formkit_icons'

DIM SHARED people(1 TO 60, 1 TO 7) AS STRING, parts(1 TO 9, 1 TO 3) AS STRING, folders(1 TO 7) AS STRING
DIM SHARED cards(1 TO 7) AS STRING, songs(1 TO 7) AS STRING, events(1 TO 6) AS STRING, nam(1 TO 10) AS STRING, prop(1 TO 10) AS STRING
DIM SHARED pictures(1 TO 3) AS LONG
REDIM SHARED cells(1 TO 1, 1 TO 1) AS STRING
GOSUB Fill

' the values of all pages
page = 1: editor = -1: theme = 1: density = 2: corner = 5: textSize = 16: motion = 1
accent~& = _RGB32(32, 96, 192)
pick = 2: bold = -1: chips$ = "mango|durian|rambutan": stars = 4: at = 3: crumb$ = "Home|Projects|Studio"
tags$ = "red|green": days$ = "1010100": clock$ = "09:30": range$ = "2026-04-10|2026-04-15": price$ = "20|80"
high = 6: turn = 30: ink~& = _RGB32(214, 72, 88): fruit = 2: warn = -1: part = 1: tabs$ = "main.bas|screen.bas|notes.txt": file = 1
wizard = 1: row = 2: marks$ = "0110": node = 3: ticks$ = "": card = 1: song = 2: day$ = "2026-04-14": menu$ = "0110": slide = 1
style$ = "round:17 shadow:6 hover.fill:accent hover.text:white": low = 0: legend = -1

Form "formkit catalogue", 1180, 760
FormResizable
FormTheme "light", accent~&

DO WHILE FormOpen
    ' the places beside each other grow with the text; a narrow window has no editor
    unit = FormSize("text") / 16
    beside = editor AND FormWidth > 800 * unit
    IF beside THEN room = 290 * unit ELSE room = 0
    SELECT CASE MenuBar("File:Save theme...=Ctrl+S,Open theme...=Ctrl+O,-,Exit|View:" + Ticked$(editor, "Theme editor") + ",Years{A.D.;Buddhist era}|Help:Commands=Ctrl+K,Shortcuts=F1")
        CASE "File:Save theme...": GOSUB SaveIt
        CASE "File:Open theme...": GOSUB OpenIt
        CASE "File:Exit": FormClose
        CASE "View:Theme editor": editor = NOT editor
        CASE "View:Years:A.D.": FormYears "AD"
        CASE "View:Years:Buddhist era": FormYears "BE", "Mon"
        CASE "Help:Commands": CommandOpen
        CASE "Help:Shortcuts": help = -1
    END SELECT
    was = page
    page = SideBar("ok:Buttons|edit:Fields|settings:Pickers|info:Display|new:Texts|list:Containers|table:Tables|menu:Trees|star:Boards|calendar:Month|chart:Charts|package:Packages|heart:Your own|apps:Icons", page)
    IF page <> was THEN FormFade
    SELECT CASE CommandBox("Buttons|Fields|Pickers|Display|Texts|Containers|Tables|Trees|Boards|Month|Charts|Packages|Your own|Icons|Theme editor|Shortcuts=F1")
        CASE "Theme editor": editor = NOT editor
        CASE "Shortcuts": help = -1
        CASE "Buttons": page = 1
        CASE "Fields": page = 2
        CASE "Pickers": page = 3
        CASE "Display": page = 4
        CASE "Texts": page = 5
        CASE "Containers": page = 6
        CASE "Tables": page = 7
        CASE "Trees": page = 8
        CASE "Boards": page = 9
        CASE "Month": page = 10
        CASE "Charts": page = 11
        CASE "Packages": page = 12
        CASE "Your own": page = 13
        CASE "Icons": page = 14
    END SELECT
    IF FormKey("F1") THEN help = -1
    IF help THEN help = 0: ShortcutBox "Shortcuts", "# Everywhere|Ctrl+K=Find a command|F1=This list|Tab=Next field|# Tables|Ctrl+Up=Sort by the column|Space=Tick the row|# Files|Ctrl+S=Save the theme"
    IF beside THEN GOSUB ThemeEditor
    ColumnAt 206 * unit, 44 * unit, FormWidth - 206 * unit - room - 14
    NextId "page" + STR$(page)
    ScrollBox SpaceBelow
    SELECT CASE page
        CASE 1: GOSUB ButtonPage
        CASE 2: GOSUB FieldPage
        CASE 3: GOSUB PickerPage
        CASE 4: GOSUB DisplayPage
        CASE 5: GOSUB TextPage
        CASE 6: GOSUB ContainerPage
        CASE 7: GOSUB TablePage
        CASE 8: GOSUB TreePage
        CASE 9: GOSUB BoardPage
        CASE 10: GOSUB MonthPage
        CASE 11: GOSUB ChartPage
        CASE 12: GOSUB PackagePage
        CASE 13: GOSUB OwnPage
        CASE 14: GOSUB IconPage
    END SELECT
    ScrollEnd
    IF page = 1 THEN
        NextAt FormWidth - room - 76 * unit, FormHeight - 68 * unit
        IF FloatButton("add") THEN Notify "Something new", "The round button was pressed", "ok"
    END IF
    IF ToastAction THEN Toast "Undone"
LOOP
SYSTEM

ThemeEditor:
PanelAt "Theme", FormWidth - 284 * unit, 44 * unit, 272 * unit, FormHeight - 44 * unit - 12
ScrollBox SpaceBelow
names$ = "Light|Dark|Paper|Forest|Ocean|Rose|Night|Coal|Contrast"
theme = ComboBox("Theme", names$, theme)
IF IsChanged THEN FormTheme LCASE$(ItemOf(names$, theme)): accent~& = FormColor("accent"): FormFade
RowOf 2
new~& = ColorBox("Accent", accent~&)
IF IsChanged THEN accent~& = new~&: FormSetColor "accent", accent~&
textSize = NumberBox("Text", textSize, 12, 28)
IF IsChanged THEN FormTextSize textSize
density = SegmentBar("Compact|Normal|Roomy", density)
IF IsChanged THEN FormDensity LCASE$(ItemOf("Compact|Normal|Roomy", density))
corner = SliderBar("Corners", corner, 0, 20)
IF IsChanged THEN FormSetSize "round", corner
motion = SliderBar("Motion", motion, 0, 2, .25)
IF IsChanged THEN FormAnimate motion
NextTip "Such as: fill:#FF8800 round:17 shadow:6 hover.fill:accent"
NextGrow 4
style$ = TextArea("Style of the class of this button", style$)
FormStyle "button", ""
FormClass "try", style$
NextClass "try"
IF Button("Try it") THEN Toast "Styled"
RowOf 2
NextIcon "save"
IF Button("Save") THEN GOSUB SaveIt
NextIcon "open"
IF Button("Open") THEN GOSUB OpenIt
ScrollEnd
RETURN

SaveIt:
file$ = SaveBox("Save the theme", "my.theme", "*.theme")
IF file$ <> "" THEN IF FormSaveTheme(file$) THEN ToastBox "ok", "Saved" ELSE ToastBox "error", "Could not be saved"
RETURN

OpenIt:
file$ = OpenBox("Open a theme", "*.theme")
IF file$ <> "" THEN
    IF FormLoadTheme(file$) THEN
        accent~& = FormColor("accent"): FormFade
    ELSE
        ToastBox "error", "This is no theme"
    END IF
END IF
RETURN

ButtonPage:
Heading "Buttons and choices"
FlowRow
NextWidth 90: ok = Button("Usual")
NextWidth 90: ok = PrimaryButton("Main")
NextClass "try": NextWidth 110: IF Button("With a class") THEN ToastBox "ok", "Its class is in the editor", "Undo"
IF IconButton("bell", "A button with only an icon") THEN Notify "The bell", "It rang once", "info"
NextIcon "star": bold = ToggleButton("Bold", bold)
NextDisabled: ok = ToggleButton("Off", 0)
FlowEnd
RowOf 2
pick = SegmentBar("Day|Week|Month", pick)
s$ = ButtonGroup("cut:Cut|copy:Copy|paste:Paste"): IF s$ <> "" THEN Toast s$
s$ = SplitButton("Save", "Save as...|Export|-|Save all"): IF s$ <> "" THEN Toast s$
s$ = DropButton("More", "[x]Show lines|[ ]Show marks|-|Zoom{50 %;100 %;200 %}"): IF s$ <> "" THEN Toast s$
SmallText "Chips can be taken away with the cross or Delete"
chips$ = ChipBox(chips$)
stars = RatingBox("Rating", stars)
DividerLine
crumb = CrumbBar(crumb$)
IF crumb THEN Toast "To " + ItemOf(crumb$, crumb)
at = StepBar("Cart|Address|Payment|Done", at)
where = PageBar(where, 12)
RowOf 2
NoticeButton
IF Button("Send a notice") THEN n = n + 1: Notify "Notice" + STR$(n), "Look at the bell on the left", ItemOf("info|ok|warning|error", n MOD 4 + 1)
RETURN

FieldPage:
Heading "Fields"
GridFit 260
find$ = SearchBox("Search", find$)
pass$ = PasswordBox("Password", pass$)
IF LEN(pass$) > 0 AND LEN(pass$) < 8 THEN NextState "error", "8 letters at least" ELSE NextState "ok"
again$ = TextBox("With a state", again$)
tags$ = TagBox("Tags, with Enter", tags$)
fruit = FindComboBox("Type to find", "Apple|Banana|Durian|Mango|Melon|Orange|Papaya|Rambutan", fruit)
days$ = MultiComboBox("Several", "Mon|Tue|Wed|Thu|Fri|Sat|Sun", days$)
clock$ = TimeBox("Time", clock$)
range$ = DateRangeBox("From and to", range$)
code$ = PinBox("Code", code$, 6)
GridEnd
NextGrow 8
note$ = TextArea("A box that grows with its lines", note$)
RowOf 2
file$ = FileField("File", file$, "*.bas;*.txt")
drop$ = DropArea("Drop files here, or click")
IF drop$ <> "" THEN Toast STR$(ItemCount(drop$)) + " files"
RETURN

PickerPage:
Heading "Sliders and colours"
RowOf 2
price$ = RangeBar("Price from and to", price$, 0, 100, 5)
v = SliderBar("One value", v, 0, 100)
RowWidths "60 60 90 90 *"
NextHeight 200: high = TallSlider("High", high, 0, 10)
NextHeight 200: low = TallSlider("Low", low, -5, 5)
turn = KnobBox("Volume", turn, 0, 100)
tone = KnobBox("Tone", tone, -12, 12)
ink~& = ColorPicker("Colour with alpha", ink~&, -1)
RowOf 2
IF Button("Colour in a popover") THEN
    DO WHILE PopoverOpen(300, 260)
        ink~& = ColorPicker("", ink~&)
    LOOP
END IF
RETURN

DisplayPage:
Heading "Things to see"
GridFit 200
StatCard "Sales", "1,204,500", "+12.5 %", "cart", "3|5|4|8|7|9|12"
StatCard "Orders", "318", "-4 %", "list", "9|8|8|7|6|7|5"
StatCard "New customers", "42", "+3", "user", "1|2|2|4|3|5|6"
GridEnd
warn = AlertBox("warning", "The disk is nearly full.", warn)
AlertBar "info", "A new version is ready."
RowOf 4
AvatarBox "Ann Lee"
AvatarBox "Ben Carter"
Badge "New", "ok"
KeyCaps "Ctrl+Shift+P"
RowOf 3
ProgressRing .72
GaugeBox "Speed", 72, 0, 120, "60=good|90=warn|120=bad", " km/h"
SparkLine "3|5|4|8|7|9|12|8|11"
RowOf 3
TimelineBox "09:00=Order placed|10:30=Packed=by Ann|=Sent|=Arrived", 2
SkeletonBox 4
IF EmptyBox("mail", "No messages", "They are shown here.", "Write one") THEN Toast "Dear ..."
RETURN

TextPage:
Heading "Texts and pictures"
nl$ = CHR$(10)
s$ = "## Markdown" + nl$ + "With **bold**, *stressed* and `code`, lists and [links](https://github.com/thirawat27/formkit)." + nl$ + "- one" + nl$ + "- two" + nl$ + "> A quote" + nl$
s$ = s$ + "A text that is too long for its place goes on in the next line, and the part below moves down with it."
s$ = MarkdownBox(s$)
IF s$ <> "" THEN Toast s$
RowOf 2
CodeView "' says hello" + nl$ + "FOR i = 1 TO 3" + nl$ + "    PRINT " + CHR$(34) + "Hello" + CHR$(34) + ", i" + nl$ + "NEXT", "bas", 180
NextHeight 180: slide = CarouselBox(pictures(), 3, slide, 5)
SmallText "Zoom with the wheel, drag to move, double click to see all"
ImageView "photo", pictures(2), 220
RETURN

ContainerPage:
Heading "Containers"
file = TabStrip(tabs$, file, -1)
IF file > ItemCount(tabs$) THEN tabs$ = tabs$ + "|new" + STR$(file) + ".bas"
RowOf 2
CardBox "A card", 130
    Paragraph "Cards take what is written until CardEnd."
    IF Button("Drawer") THEN
        DO WHILE DrawerOpen("Filter", "right", 300)
            fresh = CheckBox("Only fresh ones", fresh)
            price$ = RangeBar("Price", price$, 0, 100)
        LOOP
    END IF
CardEnd
SplitBox "panes", "across", 160, 130
    Paragraph "Drag the line."
SplitNext
    SplitBox "inner", "down", 60
        Label "above"
    SplitNext
        Label "below"
    SplitEnd
SplitEnd
part = AccordionBox("Address", part, 1): IF part = 1 THEN street$ = TextBox("Street", street$)
part = AccordionBox("Payment", part, 2): IF part = 2 THEN pay = SegmentBar("Cash|Card|QR", pay)
CardBox "A wizard", 256
    wizard = WizardBox("Name|Place|Ready", wizard)
    IF wizard = 1 THEN who$ = TextBox("Name", who$)
    IF wizard = 2 THEN place$ = TextBox("Place", place$)
    IF wizard = 3 THEN Label "Ready, " + who$
    IF wizard > 3 THEN wizard = 1: Toast "Done"
CardEnd
RETURN

TablePage:
Heading "A table with everything"
NextHeight 420
row = DataBox("Name|Qty:64>|Share:112=bar|State:92=badge|Ok:44=tick|Trend:74=spark|Stars:100=stars", people(), 60, row, "sort filter resize move ticks stripes pages:20", marks$)
SmallText "Click a heading to sort, drag it to move it, drag its edge to make it wider."
RowOf 2
NextHeight 280: k = PropertyBox(nam(), prop(), 10, 280)
menu$ = TransferBox("Rice|Noodles|Curry|Soup|Salad", menu$, "All dishes", "On the menu")
RETURN

TreePage:
Heading "Trees and order"
NextHeight 300
node = TreeTable("Part|Qty:80>|Note:160", parts(), 9, node)
RowOf 2
NextHeight 260: ticks$ = CheckTreeBox(folders(), 7, ticks$)
NextHeight 260: song = OrderBox(songs(), 7, song)
SmallText "Drag the songs, or use Ctrl+Up and Ctrl+Down."
RETURN

BoardPage:
Heading "A board"
NextHeight 460
card = KanbanBox("To do|Doing|Done", cards(), 7, card)
IF MovedTo THEN ToastBox "ok", "Moved " + ItemOf(cards(card), 2)
RETURN

MonthPage:
Heading "A month"
NextHeight 560
day$ = MonthBox(day$, events(), 6)
IF MonthEvent THEN Toast ItemOf(events(MonthEvent), 2)
RETURN

ChartPage:
Heading "Charts"
legend = SwitchBox("Names of the series", legend)
IF legend THEN more$ = "tips " ELSE more$ = "tips legend:off "
GridFit 270
NextChart more$ + "commas prefix:$": ChartBox "stack", "Jan|Feb|Mar|Apr", "Shop:1200|900|1400|800;Web:500|700|300|900;Fair:200|300|400|100"
NextChart more$: ChartBox "combo", "Jan|Feb|Mar|Apr", "Shop:12|9|14|8;Web:5|7|3|9;Mean:8|8|9|8"
NextChart more$ + "smooth min:0": ChartBox "area", "a|b|c|d|e", "x:3|8|4|9|6"
NextChart more$: ChartBox "hbar", "North|South|East", "2025:12|9|14;2026:15|11|9"
NextChart more$ + "suffix:%": ChartBox "hstack", "North|South|East", "A:12|9|14;B:15|11|9"
NextChart more$: ChartBox "scatter", "", "A:1,2|2,3|3,5|4.5,4|6,8;B:2,6|3,7|5,1"
NextChart more$ + "min:0 max:10": ChartBox "radar", "Speed|Power|Price|Range|Looks", "Car:8|6|4|7|9;Bus:4|9|7|9|3"
NextChart more$: ChartBox "candle", "Mon|Tue|Wed|Thu|Fri", "Open:10|12|11|14|13;High:13|14|15|16|14;Low:9|10|10|12|10;Close:12|11|14|13|11"
NextChart more$: ChartBox "heat", "Mon|Tue|Wed|Thu|Fri", "Morning:1|4|2|8|5;Noon:3|9|7|2|1;Evening:0|2|5|6|4"
GridEnd
RETURN

PackagePage:
Heading "From other packages"
RowOf 3
QrBox "https://github.com/thirawat27/formkit", "codemark: a QR code"
ok = PromptPayBox("081-234-5678", 120, 0, "siamtext: PromptPay, 120 baht")
BarcodeBox "885123456789", "ean13"
Paragraph "dataframe: a CSV text as a table and a chart"
RowOf 2
NextHeight 220: month = DataBox(FrameHeads(df&), cells(), DF_Rows(df&), month, "sort")
NextHeight 220: FrameChart "bar", df&, "Month", "Sales|Costs"
RETURN

OwnPage:
Heading "A widget of your own"
Paragraph "Click it, turn the wheel over it, or use Up and Down. WidgetEase moves it softly."
count = DialBox("mine", count)
IF IsChanged THEN Toast STR$(count)
Paragraph "The drawing helpers: a gradient, a shadow, an arc, and a polygon."
ok = CustomBox("drawing", 420, 160)
x = WidgetX: y = WidgetY
FormGradient x, y, 120, 120, _RGB32(255, 140, 60), _RGB32(200, 40, 120), "down", 16
FormShadow x + 140, y + 4, 110, 110, 12, 10
FormBox x + 140, y + 4, 110, 110, FormColor("face"), 12
FormArc x + 195, y + 59, 40, 0, 250, 12, FormColor("accent")
FormPolygon STR$(x + 330) + "," + STR$(y) + "|" + STR$(x + 390) + "," + STR$(y + 110) + "|" + STR$(x + 270) + "," + STR$(y + 110), FormColor("good")
RETURN

IconPage:
Heading "Icons"
RowWidths "260 *"
find$ = SearchBox("Find an icon", find$)
IF IsChanged OR icons$ = "" THEN icons$ = FormIconNames$(find$): sheet = 1
all = ItemCount(icons$)
SmallText STR$(all) + " icons. Click one to copy its name."
' as many as fit in the window, and the others on more pages
wide = INT(RoomWidth / (52 * unit)): many = wide * INT((SpaceBelow - 50 * unit) / (52 * unit))
IF many < wide THEN many = wide
IF sheet > (all + many - 1) \ many THEN sheet = 1
GridOf wide, 44
FOR i = (sheet - 1) * many + 1 TO sheet * many
    IF i <= all THEN
        icon$ = ItemOf(icons$, i)
        NextStyle "iconsize:24"
        IF IconButton(icon$, icon$) THEN _CLIPBOARD$ = icon$: Toast "Copied: " + icon$
    END IF
NEXT
GridEnd
IF all > many THEN sheet = PageBar(sheet, (all + many - 1) \ many)
RETURN

Fill:
FOR i = 1 TO 60
    people(i, 1) = ItemOf("Banana|Orange|Melon|Lemon|Durian|Apple", (i * 5) MOD 6 + 1) + STR$(i)
    people(i, 2) = LTRIM$(STR$((i * 7919) MOD 5000)): people(i, 3) = LTRIM$(STR$((i * 37) MOD 101))
    people(i, 4) = ItemOf("{text:good}Done|{text:warn}Waiting|{text:bad}Failed|New", i MOD 4 + 1)
    people(i, 5) = LTRIM$(STR$(i MOD 2)): people(i, 6) = "3,5,2,8," + LTRIM$(STR$(i MOD 9)): people(i, 7) = LTRIM$(STR$(i MOD 5 + 1))
NEXT
people(2, 2) = "{text:#C62828 fill:#FFEBEE icon:warning font:bold}12"
FOR i = 1 TO 9: READ parts(i, 1), parts(i, 2), parts(i, 3): NEXT
FOR i = 1 TO 7: READ folders(i): NEXT
FOR i = 1 TO 7: READ cards(i): NEXT
FOR i = 1 TO 7: READ songs(i): NEXT
FOR i = 1 TO 6: READ events(i): NEXT
FOR i = 1 TO 10: READ nam(i), prop(i): NEXT
DATA "Bicycle","1","","  Frame","1","steel","  Wheel","2","28 inch","    Tyre","2","","    Spoke","64","","  Saddle","1","leather","Bag","2","","  Strap","4","","  Buckle","4","brass"
DATA "Project","  bas","    main.bas","    screen.bas","  docs","    guide.md","Notes"
DATA "1|Write the plan|for Monday|design","1|Buy milk","2|Fix the small screen|before Friday|bug","2|Test on Linux||qa","3|Draw the logo||design","1|Call Ann||phone","3|Ship it"
DATA "Morning","Rain","Long road","River","Night train","North star","Home"
DATA "2026-04-06|Holiday|good","2026-04-10|Party|#C2255C","2026-04-13..2026-04-15|Songkran|#1971C2","2026-04-14|Family dinner","2026-04-22|Doctor|warn","2026-04-30|Pay day|good"
DATA "# Look","","Title","Hello","Width=number:0,500,10","120","Kind=list:Round,Square,Star","Round","Shown=tick","1","Ink=color","#3366CC","# Other","","Day=date","2026-04-10","At=time","09:30","Id=fixed","w-17"
FOR i = 1 TO 3
    pictures(i) = _NEWIMAGE(640, 360, 32)
    FormDrawOn pictures(i)
    FormGradient 0, 0, 640, 360, _RGB32(30 + 60 * i, 110, 210 - 40 * i), _RGB32(250, 190 - 30 * i, 120)
    FormCircle 470, 110, 46, _RGB32(255, 244, 214)
    FOR j = 1 TO 3
        FormPolygon STR$(j * 210 - 260) + ",360|" + STR$(j * 210 - 100 + i * 14) + "," + STR$(130 + j * 30) + "|" + STR$(j * 210 + 90) + ",360", _RGB32(30 + j * 14, 50 + j * 16, 80 + j * 20)
    NEXT
    FormDrawOff
NEXT
df& = DF_ParseCSV("Month,Sales,Costs" + CHR$(10) + "Jan,12,8" + CHR$(10) + "Feb,18,9" + CHR$(10) + "Mar,9,7" + CHR$(10) + "Apr,21,11")
FrameCells df&, cells()
RETURN

FUNCTION Ticked$ (flag, text$)
    IF flag THEN Ticked$ = "[x]" + text$ ELSE Ticked$ = "[ ]" + text$
END FUNCTION

' A dial that counts from 0 to 20.
FUNCTION DialBox (id$, value)
    now = value
    NextId id$
    IF CustomBox("dial", 130, 130) THEN now = now + 1
    IF WidgetKey("Up") THEN now = now + 1
    IF WidgetKey("Down") THEN now = now - 1
    now = now - WidgetWheel
    IF now > 20 THEN now = 20
    IF now < 0 THEN now = 0
    x = WidgetX + 65: y = WidgetY + 65
    WidgetBox
    FormArc x, y, 48, 0, 360, 10, WidgetColor("line")
    FormArc x, y, 48, 0, WidgetEase(now * 18), 10, WidgetColor("accent")
    text$ = LTRIM$(STR$(now))
    FormText x - FormTextWidth(text$, "title") / 2, y, text$, WidgetColor("ink"), "title"
    WidgetCursor "link"
    IF now <> value THEN SetChanged
    DialBox = now
END FUNCTION
