' The names of the days over a calendar: whole when all seven fit, else one letter
' each, so that they do not run into each other in a narrow panel.
OPTION _EXPLICIT
'$IMPORT:'formkit'
$CONSOLE
DIM day AS STRING
Form "days", 400, 300
FormFont "builtin"
DO WHILE FormOpen
    day = CalendarBox("2026-03-14")
    Tell 60: Tell 20
    FormYears "AD", "Mon": Tell 20: FormYears "AD", "Sun"
    ' a letter keeps its marks
    FormWord "Sun", "อู้": FormWord "Mon", "Montag"
    Tell 60: Tell 20
    FormClose
LOOP

SUB Tell (w AS LONG)
    DIM i AS LONG, t AS STRING
    FOR i = 0 TO 6: t = t + " " + fkDayName$(i, w): NEXT
    _ECHO LTRIM$(STR$(w)) + ":" + t
END SUB
