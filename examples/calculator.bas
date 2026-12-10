' A pocket calculator: a grid of buttons with styles of their own.
'
'   qbit install formkit
'   qb run examples/calculator.bas

'$IMPORT:'formkit'

DIM total AS DOUBLE
shown$ = "0": fresh = -1

Form "Calculator", 320, 460
FormTheme "dark"
FormStyle "Button", "round:12 border:none fill:#333B52 height:58"

DO WHILE FormOpen
    PanelAt "", 16, 16, 288, 84
    FormText 296 - 8 - FormTextWidth(shown$, "title"), 66, shown$, FormColor("ink"), "title"
    IF op$ <> "" THEN FormText 32, 34, LTRIM$(STR$(total)) + " " + op$, FormColor("muted"), "small"

    ' the keyboard works too
    FOR i = 1 TO 20
        k$ = MID$("CS%/789*456-123+0.<=", i, 1): key$ = k$
        IF k$ = "<" THEN key$ = "Backspace"
        IF k$ = "=" THEN key$ = "Enter"
        IF FormKey(key$) THEN GOSUB Press
    NEXT

    ColumnAt 16, 116, 288
    FOR i = 1 TO 20
        IF i MOD 4 = 1 THEN RowOf 4
        k$ = MID$("CS%/789*456-123+0.<=", i, 1)
        IF k$ = "S" THEN face$ = "+/-" ELSE face$ = k$
        IF k$ = "*" THEN face$ = CHR$(195) + CHR$(151) ' the sign for times
        IF INSTR("/*-+", k$) THEN NextStyle "fill:#E07A1F text:white"
        IF INSTR("CS%", k$) THEN NextStyle "fill:#4A5472"
        IF k$ = "=" THEN NextStyle "fill:#2F6FE0 text:white"
        IF k$ = "<" THEN NextIcon "left": face$ = ""
        IF Button(face$) THEN GOSUB Press
    NEXT
LOOP
SYSTEM

Press:
SELECT CASE k$
    CASE "0" TO "9"
        IF fresh OR shown$ = "0" THEN shown$ = k$ ELSE IF LEN(shown$) < 14 THEN shown$ = shown$ + k$
        fresh = 0
    CASE "."
        IF fresh THEN shown$ = "0": fresh = 0
        IF INSTR(shown$, ".") = 0 THEN shown$ = shown$ + "."
    CASE "<"
        shown$ = LEFT$(shown$, LEN(shown$) - 1)
        IF shown$ = "" OR shown$ = "-" OR fresh THEN shown$ = "0"
    CASE "C": shown$ = "0": op$ = "": total = 0: fresh = -1
    CASE "S": shown$ = LTRIM$(STR$(-VAL(shown$)))
    CASE "%": shown$ = LTRIM$(STR$(VAL(shown$) / 100))
    CASE ELSE
        ' an operator, or =: first do the one that waits
        IF op$ <> "" AND NOT fresh THEN
            v# = VAL(shown$)
            SELECT CASE op$
                CASE "+": total = total + v#
                CASE "-": total = total - v#
                CASE "*": total = total * v#
                CASE "/": IF v# = 0 THEN Toast "Cannot divide by zero": RETURN ELSE total = total / v#
            END SELECT
        ELSEIF op$ = "" THEN
            total = VAL(shown$)
        END IF
        shown$ = LTRIM$(STR$(total)): fresh = -1
        op$ = k$
        IF k$ = "=" THEN op$ = ""
END SELECT
RETURN
