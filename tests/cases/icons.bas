' Icons that are paths of SVG files, and those of formkit_icons.
'$IMPORT:'formkit'
'$IMPORT:'formkit_icons'
$CONSOLE:ONLY
DIM SHARED img(1 TO 2) AS LONG
img(1) = _NEWIMAGE(60, 60, 32): img(2) = _NEWIMAGE(60, 60, 32)
Form "Icons", 200, 200
DO WHILE FormOpen: FormClose: LOOP

' the same shape written in other ways
Same "relative", "M4 4L20 4L20 20H4Z", "m4 4l16 0 0 16h-16z"
Same "more points", "M4 4L20 4L20 20", "M4,4 20,4,20,20"
Same "numbers", "M4 4.5L20.5 .5L20 20", "M4 4.5 20.5.5 2e1 20"
Same "smooth cubic", "M2 12C2 6 8 6 12 12C16 18 22 18 22 12", "M2 12c0-6 6-6 10 0s10 6 10 0"
Same "smooth", "M2 12Q7 4 12 12Q17 20 22 12", "M2 12q5-8 10 0t10 0"
Same "arc flags", "M4 12A8 8 0 0 1 20 12A8 8 0 0 1 4 12", "M4 12a8 8 0 0116 0a8 8 0 01-16 0"
Same "stops at a fault", "M4 4L20 20", "M4 4L20 20 X 5 5"
Same "no radius", "M4 4L20 20", "M4 4A0 5 0 0 0 20 20"
' a shape that goes the other way is a hole, and cut takes away
Same "hole", "fill M2 2H22V22H2Z|cut fill M8 8H16V16H8Z", "fill M2 2H22V22H2ZM8 8V16H16V8Z"
Same "no hole", "fill M2 2H22V22H2Z", "fill M2 2H22V22H2ZM8 8H16V16H8Z"
Same "shut to fill", "fill M2 2H22V22Z", "fill M2 2H22V22"
Same "on top of a cut", "fill M2 2H22V22H2Z", "fill M2 2H22V22H2Z|cut fill M8 8H16V16H8Z|fill M7 7H17V17H7Z"
_ECHO "thick" + STR$(Inked("M4 12H20") < Inked("4 M4 12H20"))
_ECHO "nothing" + STR$(Inked("fill M")) + STR$(Inked("M"))

' those of the module
_ECHO "same as its path" + STR$(Differ("plus", "", "M12 5V19M5 12H19") = 0)
_ECHO "formkit's own stays" + STR$(Differ("bell", "", "") = 0) + STR$(Differ("alovira-bell", "", "") > 50)
_ECHO "not one" + STR$(Differ("alovira-nothing", "", "o 8 8 5") = 0)
n = 0: p = 0: all$ = FormIconNames$
DO: n = n + 1: p = INSTR(p + 1, all$, "|"): LOOP WHILE p
_ECHO "names" + STR$(n)
_ECHO FormIconNames$("bell off")
_ECHO FormIconNames$("  Solid  CLOUD ")
_ECHO "[" + FormIconNames$("no such icon") + "]"
FormNewIcon "tent", "M12 4.5L21 19.5H3Z": _ECHO FormIconNames$("tent")
SYSTEM

SUB Same (what AS STRING, a AS STRING, b AS STRING)
    d = Differ("", a, b)
    IF d = 0 AND Inked(a) > 20 THEN _ECHO what + " ok" ELSE _ECHO what + STR$(d) + STR$(Inked(a))
END SUB

' How many pixels are not the same in icon one, or shape a, and shape b; without shapes
' formkit's bell is the other one.
FUNCTION Differ& (one AS STRING, a AS STRING, b AS STRING)
    DIM n AS LONG, x AS LONG, y AS LONG, c AS _UNSIGNED LONG, first AS STRING, second AS STRING
    first = one: second = "b"
    IF a <> "" THEN FormNewIcon "a", a: first = "a"
    IF b <> "" THEN FormNewIcon "b", b ELSE FormNewIcon "b", "2.8 11.8 4.2 10 4.2 6.8 5.3 4 8 2.8 10.7 4 11.8 6.8 11.8 10 13.2 11.8 2.8 11.8|6.6 13.6 9.4 13.6"
    FOR i = 1 TO 2
        FormDrawOn img(i): CLS , _RGB32(255, 255, 255)
        IF i = 1 THEN FormIcon first, 4, 30, _RGB32(0, 0, 0), -1 ELSE FormIcon second, 4, 30, _RGB32(0, 0, 0), -1
        FormDrawOff
    NEXT
    FOR y = 0 TO 59: FOR x = 0 TO 59
        _SOURCE img(1): c = POINT(x, y)
        _SOURCE img(2)
        IF ABS(_RED32(c) - _RED32(POINT(x, y))) > 3 THEN n = n + 1
    NEXT: NEXT
    _SOURCE 0
    Differ& = n
END FUNCTION

FUNCTION Inked& (a AS STRING)
    DIM n AS LONG, x AS LONG, y AS LONG
    FormNewIcon "a", a
    FormDrawOn img(1): CLS , _RGB32(255, 255, 255)
    FormIcon "a", 4, 30, _RGB32(0, 0, 0), -1
    FormDrawOff
    _SOURCE img(1)
    FOR y = 0 TO 59: FOR x = 0 TO 59: n = n - (_RED32(POINT(x, y)) < 128): NEXT: NEXT
    _SOURCE 0
    Inked& = n
END FUNCTION
