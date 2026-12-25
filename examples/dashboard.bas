' A dashboard: pages on the left, figures, charts and a table, in the dark theme.
' Its numbers are in dataframes, which add them up and find them.
'
'   qbit install formkit dataframe
'   qb run examples/dashboard.bas

'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'dataframe'
'$IMPORT:'formkit_extra'

' With DF_ReadCSV or DF_ReadXLSX instead of DF_ParseCSV they come from files.
nl$ = CHR$(10)
sales& = DF_ParseCSV("Span,Name,Shop,Web" + nl$ + ReadLines$(4))
spans& = DF_ParseCSV("Span,Orders,Buyers" + nl$ + "1,412,3.4" + nl$ + "2,1604,3.1" + nl$ + "3,19870,2.9")
goods& = DF_ParseCSV("Kind,Share" + nl$ + "Pantry,42" + nl$ + "Fresh,27" + nl$ + "Drinks,19" + nl$ + "Other,12")
visits& = DF_ParseCSV("Hour,Visitors" + nl$ + "8,20" + nl$ + "10,45" + nl$ + "12,80" + nl$ + "14,62" + nl$ + "16,70" + nl$ + "18,95" + nl$ + "20,50")
orders& = DF_ParseCSV("No,Customer,State,Total" + nl$ + ReadLines$(4))
sums& = DF_GroupBy(sales&, "Span", "Shop:sum as Shop, Web:sum as Web")
REDIM orders(1 TO 1, 1 TO 4) AS STRING
FrameCells orders&, orders()

' this week, this month and this year
DATA 1,Mon,820,420,1,Tue,932,532,1,Wed,901,501,1,Thu,1134,734,1,Fri,1290,890,1,Sat,1530,930,1,Sun,1320,1020
DATA 2,Week 1,7200,4100,2,Week 2,8100,4600,2,Week 3,7900,5200,2,Week 4,9300,5900
DATA 3,Jan,30000,12000,3,Feb,32000,14000,3,Mar,35000,15000,3,Apr,33000,17000,3,May,36000,19000,3,Jun,40000,22000
DATA 3,Jul,42000,24000,3,Aug,41000,25000,3,Sep,38000,27000,3,Oct,44000,29000,3,Nov,49000,34000,3,Dec,58000,41000,end
DATA 1042,Anna Berg,Paid,480,1041,Somchai K.,Sent,1250,1040,Lena Fischer,Paid,96
DATA 1039,Marco Rossi,New,310,1038,Ploy S.,Sent,2075,1037,John Reed,Paid,640
DATA 1036,Aiko Mori,Paid,155,1035,Nina Holm,New,890,1034,Omar Aziz,Sent,420
DATA 1033,Eva Novak,Paid,730,1032,Krit P.,Sent,1180,1031,Tom Hill,Paid,265,end

page = 1: span = 1: dark = -1: goal = 80

Form "Dashboard", 1040, 680
FormResizable
FormTheme "dark", _RGB32(110, 140, 255)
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
IF span <> was THEN
    ' the rows of this span, and their sum
    was = span
    part& = DF_Filter(sales&, "Span =" + STR$(span))
    names$ = FrameSeries(part&, "Name")
    sales$ = FrameSeries(part&, "Shop|Web")
    DF_Free part&
    a$ = Commas$(DF_Get(sums&, span - 1, "Shop") + DF_Get(sums&, span - 1, "Web"))
    b$ = Commas$(DF_Get(spans&, span - 1, "Orders"))
    c$ = DF_GetText(spans&, span - 1, "Buyers") + " %"
END IF
RowOf 4
Card "Sales", a$, "chart"
Card "Orders", b$, "cart"
Card "Visitors who buy", c$, "user"
Card "Returns", "1.2 %", "refresh"
RowWidths "* 330"
PanelBox "Sales", 260
    NextHeight SpaceBelow
    NextChart "tips commas"
    ChartBox "area", names$, sales$
PanelEnd
PanelBox "What sells", 260
    NextHeight SpaceBelow
    FrameChart "ring", goods&, "Kind", "Share"
PanelEnd
RowWidths "* 330"
PanelBox "Newest orders", SpaceBelow
    NextHeight SpaceBelow
    row = TableBox("No.:70|Customer|State:80|Total:90>", orders(), DF_Rows(orders&), row)
PanelEnd
PanelBox "Goal of the month", SpaceBelow
    SmallText LTRIM$(STR$(goal)) + " % of the goal"
    ProgressBar goal / 100
    SmallText "Visitors in an hour"
    NextHeight SpaceBelow
    FrameChart "bar", visits&, "Hour", "Visitors"
PanelEnd
RETURN

OrderPage:
Heading "Orders"
NextHeight SpaceBelow
row = DataBox("No.:90|Customer|State:120=badge|Total:120>", orders(), DF_Rows(orders&), row, "sort filter")
IF IsEntered THEN MsgBox "Order " + orders(row, 1), orders(row, 2) + " - " + orders(row, 3) + CHR$(10) + "Total: " + orders(row, 4), "cart"
SELECT CASE PopupMenu("Mark as paid|Mark as sent")
    CASE "Mark as paid": IF row THEN DF_SetText orders&, row - 1, "State", "Paid": FrameCells orders&, orders()
    CASE "Mark as sent": IF row THEN DF_SetText orders&, row - 1, "State", "Sent": FrameCells orders&, orders()
END SELECT
RETURN

SettingPage:
Heading "Settings"
PanelBox "Look", 150
    wasDark = dark
    dark = SwitchBox("Dark theme", dark)
    IF dark <> wasDark THEN
        IF dark THEN
            FormTheme "dark", _RGB32(110, 140, 255)
        ELSE
            FormTheme "light", _RGB32(66, 84, 214)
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

' The DATA lines up to "end", as CSV with so many values in a line.
FUNCTION ReadLines$ (columns)
    DO
        READ one$
        IF one$ = "end" THEN EXIT DO
        n = n + 1
        all$ = all$ + one$
        IF n MOD columns = 0 THEN all$ = all$ + CHR$(10) ELSE all$ = all$ + ","
    LOOP
    ReadLines$ = all$
END FUNCTION

' 13954 as 13,954.
FUNCTION Commas$ (value#)
    text$ = LTRIM$(STR$(INT(value#)))
    FOR i = LEN(text$) - 3 TO 1 STEP -3
        text$ = LEFT$(text$, i) + "," + MID$(text$, i + 1)
    NEXT
    Commas$ = text$
END FUNCTION
