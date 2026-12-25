' A program with only formkit may have functions of its own with the names that siamtext and
' formkit_more use.
'$IMPORT:'formkit'
$CONSOLE
Form "names", 200, 120
DO WHILE FormOpen
    turn = turn + 1
    Badge BahtText$(5) + " " + TodayIso$ + STR$(WeekdayOf(2)) + ItemOf$("a|b")
    IF turn = 2 THEN FormClose
LOOP
_ECHO BahtText$(5) + " " + TodayIso$ + STR$(WeekdayOf(2)) + " " + ItemOf$("a|b")
SYSTEM

FUNCTION BahtText$ (n)
    BahtText$ = LTRIM$(STR$(n)) + " baht"
END FUNCTION

FUNCTION TodayIso$
    TodayIso$ = "2026-12-25"
END FUNCTION

FUNCTION WeekdayOf (day)
    WeekdayOf = day + 1
END FUNCTION

FUNCTION ItemOf$ (list$)
    ItemOf$ = "own " + list$
END FUNCTION

SUB Badge (text$)
    Label text$
END SUB
