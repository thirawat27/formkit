' Lists and tables with the mouse, the wheel and the keyboard.
'$IMPORT:'formkit'
$CONSOLE
DIM items(0 TO 29) AS STRING, cells(1 TO 50, 1 TO 2) AS STRING
FOR i = 0 TO 29: items(i) = "item" + STR$(i): NEXT
FOR i = 1 TO 50: cells(i, 1) = "r" + STR$(i): cells(i, 2) = STR$(i * i): NEXT
Form "lists", 400, 500
FormFont "builtin"
chosen = -1
DO WHILE FormOpen
    NextAt 10, 10, 200
    NextHeight 150
    chosen = ListBox(items(), 30, chosen)
    IF IsChanged THEN _ECHO "list" + STR$(chosen)
    IF IsEntered THEN _ECHO "list entered" + STR$(chosen)
    NextAt 10, 200, 300
    NextHeight 200
    r = TableBox("Name|Square:100>", cells(), 50, r)
    IF IsChanged THEN _ECHO "table" + STR$(r)
    IF IsEntered THEN _ECHO "table entered" + STR$(r)
    IF HeaderClicked THEN _ECHO "head" + STR$(HeaderClicked)
    NextAt 10, 420, 300
    NextHeight 60
    none = ListBox(items(), 0, none)
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_lists.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_lists.ready"
SYSTEM
