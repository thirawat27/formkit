' Undo stays with the text it belongs to: not over to another row, page or question.
'$IMPORT:'formkit'
$CONSOLE
DIM names(1 TO 3) AS STRING, notes(1 TO 3) AS STRING, qty(1 TO 3) AS DOUBLE
names(1) = "Anna": names(2) = "Bob": names(3) = "Cid"
notes(1) = "one": notes(2) = "two": notes(3) = "three"
qty(1) = 10: qty(2) = 500: qty(3) = 7
Form "records", 400, 400
FormFont "builtin"
row = 1: list$ = "Red|Green|Blue": colour = 1
DO WHILE FormOpen
    NextAt 10, 10, 200: NextId "name"
    names(row) = TextBox("", names(row))
    NextAt 10, 50, 200: NextId "qty"
    qty(row) = NumberBox("", qty(row), 0, 9999)
    NextAt 10, 90, 200: NextHeight 80: NextId "note"
    notes(row) = TextArea("", notes(row))
    ' a program that wants capitals: its undo goes on
    NextAt 10, 180, 200: NextId "code"
    code$ = UCASE$(TextBox("", code$))
    NextAt 10, 220, 200: NextId "phone"
    NextMask "+66 ## ###"
    phone$ = TextBox("", phone$)
    NextAt 10, 260, 200: NextId "colour"
    colour = ComboBox("", list$, colour)
    IF IsChanged THEN _ECHO "chosen" + STR$(colour)
    IF FormKey("F2") THEN row = 2
    IF FormKey("F3") THEN row = 1
    IF FormKey("F4") THEN _ECHO "first " + InputBox("First", "A word", "abc"): _ECHO "second " + InputBox("Second", "A town", "Rome")
    ' the list changes while it is open
    IF FormKey("F6") THEN list$ = "Red|Blue"
    IF FormKey("F7") THEN list$ = "Pink"
    t$ = names(1) + "," + names(2) + STR$(qty(1)) + STR$(qty(2)) + " " + notes(1) + "," + notes(2) + " [" + code$ + "][" + phone$ + "]" + STR$(colour)
    IF t$ <> last$ THEN last$ = t$: frames = 0
    frames = frames + 1
    IF frames = 5 THEN _ECHO t$
    IF frames = 5 AND _FILEEXISTS("formkit_records.ready") = 0 THEN OPEN "formkit_records.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_records.ready"
SYSTEM
