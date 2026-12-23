' FormYears: the year that DateBox and the calendar show, and the day a week starts
' with. What they give stays a date of the Christian era.
'$IMPORT:'formkit'
$CONSOLE
Form "years", 640, 400
FormFont "builtin"
day$ = "2026-12-23": old$ = "2024-02-29"
part = 1: FormYears "BE"
DO WHILE FormOpen
    NextAt 10, 10, 280
    day$ = CalendarBox(day$)
    ' the script clicks the same place every time: the second week, its first day
    IF IsChanged THEN
        _ECHO "first day of the week" + STR$(part) + ": " + day$
        part = part + 1: day$ = "2026-12-23"
        IF part = 2 THEN FormYears "AD"
        IF part = 3 THEN FormYears "ad", "Monday"
        IF part = 4 THEN FormYears " be ", "sun"
        IF part = 5 THEN FormYears "BE"
        drawn = 0
    END IF
    NextAt 330, 10, 200
    old$ = DateBox("", old$)
    IF IsChanged THEN _ECHO "chosen " + old$
    ' the texts it should show, to compare with
    FormText 330, 120, "December 2569", FormColor("ink"), "bold"
    FormText 330, 150, "December 2026", FormColor("ink"), "bold"
    FormText 330, 180, "29 February 2567", FormColor("ink")
    FormText 330, 210, "29 February 2024", FormColor("ink")
    drawn = drawn + 1
    IF drawn = 3 AND part < 6 THEN
        _ECHO "shown" + STR$(part) + ":" + STR$(Same(98, 24, 330, 120, 104)) + STR$(Same(98, 24, 330, 150, 104)) + STR$(Same(341, 19, 330, 180, 128)) + STR$(Same(341, 19, 330, 210, 128))
        IF part = 1 THEN OPEN "formkit_years.ready" FOR OUTPUT AS #1: CLOSE #1
    END IF
LOOP
KILL "formkit_years.ready"
SYSTEM

' -1 when the text drawn near x, y is that at tx, ty: the pixels of the ink in a box w wide
FUNCTION Same% (x AS LONG, y AS LONG, tx AS LONG, ty AS LONG, w AS LONG)
    DIM dx AS LONG, dy AS LONG, i AS LONG, j AS LONG, ok AS LONG
    FOR dy = -8 TO 8
        FOR dx = -8 TO 8
            ok = -1
            FOR j = 0 TO 15
                FOR i = 0 TO w - 1
                    IF (POINT(x + dx + i, y + dy + j) = FormColor("ink")) <> (POINT(tx + i, ty + j) = FormColor("ink")) THEN ok = 0: EXIT FOR
                NEXT
                IF ok = 0 THEN EXIT FOR
            NEXT
            IF ok THEN Same% = -1: EXIT FUNCTION
        NEXT
    NEXT
END FUNCTION
