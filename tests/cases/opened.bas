' Home, End, PgUp and PgDn in an open list and in an open menu.
OPTION _EXPLICIT
'$IMPORT:'formkit'
$CONSOLE
DIM i AS LONG, row AS LONG, items AS STRING, pick AS STRING, frames AS LONG
FOR i = 1 TO 20: items = items + "|Item" + STR$(i): NEXT
items = MID$(items, 2): row = 5
Form "opened", 400, 420
FormFont "builtin"
DO WHILE FormOpen
    pick = MenuBar("File:New,-,Open,-,Exit")
    IF pick <> "" THEN _ECHO pick
    NextAt 20, 50, 200: NextId "list": row = ComboBox("", items, row)
    IF IsChanged THEN _ECHO "row" + STR$(row)
    IF frames = 0 THEN SetFocus
    IF FormKey("F9") THEN FormClose
    frames = frames + 1
    IF frames = 5 THEN OPEN "fk_opened.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "fk_opened.ready"
SYSTEM
