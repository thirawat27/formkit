' Tables that sort, find, tick and are put in another order; trees, boards, months.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM i AS LONG, j AS LONG, n AS LONG, s AS STRING, m AS STRING, o AS STRING
DIM cells(1 TO 6, 1 TO 3) AS STRING, items(1 TO 4) AS STRING, tree(0 TO 4) AS STRING, cards(1 TO 4) AS STRING, ev(1 TO 2) AS STRING, nam(1 TO 5) AS STRING, v(1 TO 5) AS STRING
DIM many(1 TO 5000, 1 TO 2) AS STRING
DATA "เกาะ","9","{text:good}yes","กา","10","no","banana","2","","Apple","1,200","yes","ขา","-3","no","cherry","","no"
FOR i = 1 TO 6: FOR j = 1 TO 3: READ cells(i, j): NEXT: NEXT
FOR i = 1 TO 4: items(i) = "item" + STR$(i): NEXT
tree(0) = "Food": tree(1) = "  Fruit": tree(2) = "    Apple": tree(3) = "    Mango": tree(4) = "Tools"
cards(1) = "1|Plan|text|a": cards(2) = "1|Milk": cards(3) = "2|Test": cards(4) = "9|Wrong column"
ev(1) = "2026-02-27..2026-03-02|Trip": ev(2) = "2026-02-28|Party|#C2255C"
nam(1) = "# Look": nam(2) = "Title": nam(3) = "Width=number:0,500,10": nam(4) = "Shown=tick": nam(5) = "Kind=list:One,Two"
v(2) = "Hi": v(3) = "120": v(4) = "0": v(5) = "One"
FOR i = 1 TO 5000: many(i, 1) = "row" + STR$(5001 - i): many(i, 2) = LTRIM$(STR$(i MOD 100)): NEXT
Form "data", 460, 420
FormFont "builtin"
at = 1
DO WHILE FormOpen
    NextAt 10, 10, 400, 300: NextId "w" + LTRIM$(STR$(at))
    IF shown = 0 THEN n = 1: m = "": s = ""
    SELECT CASE at
        CASE 1: n = DataBox("Name|Qty:80>|Ok:60=badge", cells(), 6, n, "ticks", m): Tell "row" + STR$(n) + " " + m
        CASE 2: n = DataBox("Name|Qty:80>|Ok:60=badge", cells(), 6, n, "sort move resize", m): IF MovedTo THEN _ECHO "column" + STR$(MovedFrom) + STR$(MovedTo)
            IF HeaderClicked THEN _ECHO "heading" + STR$(HeaderClicked)
        CASE 3: n = DataBox("Name|Qty:80>|Ok:60", cells(), 6, n, "sort", m): Tell "row" + STR$(n) + " " + cells(n, 1)
        CASE 4: n = DataBox("Name|Qty:80>|Ok:60", cells(), 6, n, "filter", m): Tell "row" + STR$(n) + " " + cells(n, 1)
        CASE 5: n = DataBox("Name|Qty:80>|Ok:60", cells(), 6, n, "multi pages:4", m): Tell "multi" + STR$(n) + " " + m
        CASE 6: n = TreeTable("Part", cells(), 0, n, "", m): Tell "none"
        CASE 7: s = CheckTreeBox(tree(), 5, s): Tell "ticks " + s
        CASE 8: n = OrderBox(items(), 4, n): IF MovedTo THEN _ECHO "order" + STR$(n) + STR$(MovedFrom) + STR$(MovedTo) + " " + items(1) + "," + items(2) + "," + items(3) + "," + items(4)
        CASE 9: n = KanbanBox("To do|Doing|Done", cards(), 4, n): Tell "card" + STR$(n) + STR$(MovedFrom) + STR$(MovedTo) + " " + cards(n)
        CASE 10: IF shown = 0 THEN s = "2026-02-28"
            s = MonthBox(s, ev(), 2): Tell "day " + s
            IF MonthEvent THEN _ECHO "event" + STR$(MonthEvent)
        CASE 11: s = TransferBox("Rice|Noodles|Soup", s, "All", "Menu"): Tell "menu " + s
        CASE 12: i = PropertyBox(nam(), v(), 5, 280): IF i THEN _ECHO "property" + STR$(i) + " " + v(i)
        CASE 13: n = DataBox("Name|Qty", many(), 5000, n, "sort", m): Tell "big" + STR$(n) + " " + many(n, 1) + " " + many(n, 2)
        CASE 14: NextDisabled: n = DataBox("Name|Qty", many(), 5000, n, "sort ticks", m): Tell "no"
        CASE 15
            IF shown = 0 THEN
                o = STR$(DataBox("", cells(), 6, 99, "sort filter ticks multi pages:0", m)) + STR$(DataBox("A|B|C|D|E", cells(), 77, -5, "pages:x", m)) + STR$(LEN(m))
                NextId "b": o = o + STR$(KanbanBox("", cards(), 0, 3)) + STR$(OrderBox(items(), 0, 3)) + "[" + MonthBox("no day", ev(), 0) + "]" + TransferBox("", "11") + STR$(PropertyBox(nam(), v(), 0, 60))
                _ECHO "bad" + o
            END IF
    END SELECT
    IF shown = 0 THEN SetFocus
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_data." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_data." + LTRIM$(STR$(i)): NEXT
SYSTEM

' One widget after the other has the keyboard; F9 goes on. The file tells the input script
' that the next one is there.
SUB Done
    at = at + 1: shown = -1
    IF at > 15 THEN at = 15: FormClose
END SUB

SUB Tell (text AS STRING)
    IF IsChanged THEN _ECHO text
END SUB
