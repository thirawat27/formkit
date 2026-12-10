' A dashboard: pages on the left, figures, charts and a table, in the dark theme.
'
'   qbit install formkit
'   qb run examples/dashboard.bas

'$IMPORT:'formkit'

DIM orders(1 TO 12, 1 TO 4) AS STRING
FOR i = 1 TO 12
    FOR j = 1 TO 4: READ orders(i, j): NEXT
NEXT
DATA 1042,Anna Berg,Paid,480,1041,Somchai K.,Sent,1250,1040,Lena Fischer,Paid,96
DATA 1039,Marco Rossi,New,310,1038,Ploy S.,Sent,2075,1037,John Reed,Paid,640
DATA 1036,Aiko Mori,Paid,155,1035,Nina Holm,New,890,1034,Omar Aziz,Sent,420
DATA 1033,Eva Novak,Paid,730,1032,Krit P.,Sent,1180,1031,Tom Hill,Paid,265

page = 1: span = 1: dark = -1: goal = 80

Form "Dashboard", 1040, 680
FormResizable
FormTheme "dark"
FormSetColor "accent", _RGB32(110, 140, 255)
FormStyle "*", "round:9"

DO WHILE FormOpen
    page = SideBar("home:Overview|cart:Orders|settings:Settings", page)
    SELECT CASE page
        CASE 1: GOSUB Overview
        CASE 2: GOSUB OrderPage
        CASE 3: GOSUB SettingPage
    END SELECT
LOOP
SYSTEM

Overview:
RowWidths "* 230"
Heading "Overview"
span = ComboBox("", "This week|This month|This year", span)
SELECT CASE span
    CASE 1
        names$ = "Mon|Tue|Wed|Thu|Fri|Sat|Sun"
        sales$ = "Shop:820|932|901|1134|1290|1530|1320;Web:420|532|501|734|890|930|1020"
        a$ = "13,954": b$ = "412": c$ = "3.4 %"
    CASE 2
        names$ = "Week 1|Week 2|Week 3|Week 4"
        sales$ = "Shop:7200|8100|7900|9300;Web:4100|4600|5200|5900"
        a$ = "52,300": b$ = "1,604": c$ = "3.1 %"
    CASE 3
        names$ = "Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec"
        sales$ = "Shop:30|32|35|33|36|40|42|41|38|44|49|58;Web:12|14|15|17|19|22|24|25|27|29|34|41"
        a$ = "756,000": b$ = "19,870": c$ = "2.9 %"
END SELECT
RowOf 4
Card "Sales", a$, "chart"
Card "Orders", b$, "cart"
Card "Visitors who buy", c$, "user"
Card "Returns", "1.2 %", "refresh"
RowWidths "* 330"
PanelBox "Sales", 260
    NextHeight SpaceBelow
    ChartBox "area", names$, sales$
PanelEnd
PanelBox "What sells", 260
    NextHeight SpaceBelow
    ChartBox "ring", "Pantry|Fresh|Drinks|Other", "42|27|19|12"
PanelEnd
RowWidths "* 330"
PanelBox "Newest orders", SpaceBelow
    NextHeight SpaceBelow
    row = TableBox("No.:70|Customer|State:80|Total:90>", orders(), 12, row)
PanelEnd
PanelBox "Goal of the month", SpaceBelow
    SmallText LTRIM$(STR$(goal)) + " % of the goal"
    ProgressBar goal / 100
    SmallText "Visitors in an hour"
    NextHeight SpaceBelow
    ChartBox "bar", "8|10|12|14|16|18|20", "20|45|80|62|70|95|50"
PanelEnd
RETURN

OrderPage:
Heading "Orders"
NextHeight SpaceBelow
row = TableBox("No.:90|Customer|State:120|Total:120>", orders(), 12, row)
IF IsEntered THEN MsgBox "Order " + orders(row, 1), orders(row, 2) + " - " + orders(row, 3) + CHR$(10) + "Total: " + orders(row, 4), "cart"
SELECT CASE PopupMenu("Mark as paid|Mark as sent")
    CASE "Mark as paid": IF row THEN orders(row, 3) = "Paid"
    CASE "Mark as sent": IF row THEN orders(row, 3) = "Sent"
END SELECT
RETURN

SettingPage:
Heading "Settings"
PanelBox "Look", 150
    was = dark
    dark = SwitchBox("Dark theme", dark)
    IF dark <> was THEN
        IF dark THEN
            FormTheme "dark": FormSetColor "accent", _RGB32(110, 140, 255)
        ELSE
            FormTheme "light": FormSetColor "accent", _RGB32(66, 84, 214)
        END IF
    END IF
    goal = SliderBar("Goal reached, in %", goal, 0, 100)
PanelEnd
RETURN

' A figure with its name and an icon.
SUB Card (what$, value$, icon$)
    PanelBox "", 84
    x = WidgetX: y = WidgetY: w = WidgetWidth
    FormText x + 18, y + 22, what$, FormColor("muted"), "small"
    FormText x + 18, y + 52, value$, FormColor("ink"), "title"
    FormIcon icon$, x + w - 50, y + 42, FormColor("accent"), -1
    PanelEnd
END SUB
