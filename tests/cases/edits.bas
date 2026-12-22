' Numbers and cells that are typed belong to the row, page and dialog they were typed in.
'$IMPORT:'formkit'
$CONSOLE
DIM qty(1 TO 3) AS DOUBLE, names(1 TO 3) AS STRING, cells(1 TO 3, 1 TO 2) AS STRING
DIM whole AS INTEGER
FOR i = 1 TO 3: names(i) = "n" + STR$(i): qty(i) = i: cells(i, 1) = "c" + STR$(i): cells(i, 2) = "d": NEXT
Form "edits", 400, 460
FormFont "builtin"
row = 1: page = 1: g = 1
DO WHILE FormOpen
    NextAt 10, 10, 200
    page = TabBar("A|B", page)
    IF IsChanged THEN _ECHO "page" + STR$(page) + All$(qty(), cells())
    NextAt 10, 50, 200: NextHeight 100
    row = ListBox(names(), 3, row)
    IF IsChanged THEN _ECHO "row" + STR$(row) + All$(qty(), cells())
    IF page = 1 THEN
        NextAt 10, 160, 200: NextId "qty"
        qty(row) = NumberBox("", qty(row), 0, 99, .5)
        NextAt 10, 200, 200: NextId "whole"
        whole = NumberBox("", whole, 0, 99)
        NextAt 10, 240, 300: NextHeight 140: NextId "grid"
        g = GridBox("One|Two", cells(), 3, g)
        IF IsChanged THEN _ECHO "grid" + STR$(g) + All$(qty(), cells())
        ' a program that keeps numbers and writes them in its own form
        cost = VAL(cells(3, 2)): cells(3, 2) = "0" + LTRIM$(STR$(cost))
    END IF
    IF FormKey("Ctrl+S") THEN _ECHO "save" + STR$(whole) + All$(qty(), cells())
    ' new data from the program itself
    IF FormKey("F5") THEN news = news + 1: qty(row) = 70: cells(1, 1) = "new" + STR$(news)
    IF FormKey("F3") THEN
        t = 5
        DO WHILE DialogOpen("Edit", 300, 200)
            t = NumberBox("N", t, 0, 99)
        LOOP
        _ECHO "dialog" + STR$(t)
    END IF
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_edits.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
_ECHO "end" + STR$(whole) + All$(qty(), cells()) + STR$(cost)
KILL "formkit_edits.ready"
SYSTEM

FUNCTION All$ (qty() AS DOUBLE, cells() AS STRING)
    DIM i AS LONG, s AS STRING
    FOR i = 1 TO 3: s = s + STR$(qty(i)): NEXT
    FOR i = 1 TO 3: s = s + " " + cells(i, 1): NEXT
    All$ = s
END FUNCTION
