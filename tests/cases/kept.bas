' Pictures, charts and icons where they belong, and what the module keeps between frames.
'$IMPORT:'formkit'
$CONSOLE
DIM img AS LONG, i AS LONG, k AS LONG, w AS LONG, f AS LONG, n AS LONG, s AS STRING, t AS STRING, p AS LONG
DIM a(1 TO 400) AS LONG, l(1 TO 400) AS LONG, seen(1 TO 16) AS LONG
REDIM names(1 TO 1) AS STRING
Form "kept", 640, 480
FormFont "builtin"
z = FormOpen
' an icon that is made while the program draws on an image of its own
img = _NEWIMAGE(100, 100, 32)
was& = _DEST
FormDrawOn img
CLS , _RGB32(255, 0, 0)
FormIcon "save", 4, 20, _RGB32(0, 0, 255)
FormDrawOff
_ECHO "drawing goes back" + STR$(_DEST = was&)
' another shape for an icon that was drawn
FormIcon "add", 10, 100, _RGB32(0, 0, 0), -1
FormNewIcon "add", "0 0 16 16|0 16 16 0"
FormNewIcon "mine", "0 0 16 16|0 16 16 0"
FormIcon "add", 100, 100, _RGB32(0, 0, 0), -1
FormIcon "mine", 200, 100, _RGB32(0, 0, 0), -1
_SOURCE _DEST: k = 0
FOR y = 80 TO 120: FOR x = 0 TO 40: k = k + (POINT(100 + x, y) <> POINT(200 + x, y)): NEXT: NEXT
_ECHO "new shape" + STR$(k)

' a picture and a scroll box in a scroll box
FOR i = 1 TO 4
    z = FormOpen
    ScrollBox 100
        ScrollBox 60: PictureBox img: ScrollEnd
        _ECHO "outer" + STR$(WidgetY + WidgetHeight)
        SkipDown 10: PictureBox img
    ScrollEnd
    Label "below"
    IF i = 4 THEN
        _SOURCE _DEST
        _ECHO "below" + STR$(WidgetY) + " " + HEX$(POINT(40, 60)) + STR$(POINT(40, 77) = FormColor("back")) + STR$(POINT(40, 117) = FormColor("back"))
    END IF
NEXT

' sixteen charts on a page, and one with a new value in every frame, once they had time to appear
start# = TIMER(.001)
DO
    z = FormOpen: f = f + 1: t# = TIMER(.001) - start#
    FOR i = 1 TO 16
        s = LTRIM$(STR$(i))
        IF i = 16 THEN s = "9|" + LTRIM$(STR$(1 + f / 100000))
        NextAt ((i - 1) MOD 4) * 160, ((i - 1) \ 4) * 110, 150: NextHeight 100
        ChartBox "bar", "a|b", "9|" + s
        IF t# > 2 OR t# < 0 THEN
            _SOURCE _DEST
            FOR x = WidgetX + 75 TO WidgetX + 149
                IF POINT(x, WidgetY + 70) = FormColor("accent") THEN seen(i) = 1
            NEXT
        END IF
    NEXT
LOOP UNTIL t# > 2 OR t# < 0
s = "": FOR i = 1 TO 16: s = s + STR$(seen(i)): NEXT
_ECHO "charts" + s

' the end of a line that is much longer than its box
s = STRING$(1200, "M")
FOR i = 1 TO 4
    z = FormOpen
    NextAt 10, 10, 300: s = TextBox("", s)
    IF i = 1 THEN SetFocus: fkgsCaret(fkgS) = 1200: fkgsAnchor(fkgS) = 1200
NEXT
_SOURCE _DEST: k = 0
FOR x = 200 TO 280: FOR y = 18 TO 34: IF POINT(x, y) = FormColor("ink") THEN k = -1
NEXT: NEXT
_ECHO "end of the line" + STR$(k)

' styles, sizes and images that are asked for again and again take no more room
FOR i = 1 TO 50
    FormStyle "button", "round:" + LTRIM$(STR$(i)) + " fill:#F80"
    FormStyle "Button", "text:white"
NEXT
_ECHO "style" + fkgStyleText(1)
k = fkgFontAge: FormTextSize 16: _ECHO "same size" + STR$(fkgFontAge = k)
FOR i = 1 TO 300
    fkgFrame = fkgFrame + 1
    FormText 0, 0, STRING$(900, "x") + STR$(i), _RGB32(0, 0, 0)
NEXT
_ECHO "images" + STR$(fkgStripPixels < 10000000)

' large numbers
_ECHO fkNumber$(1E+15, 1) + " " + fkNumber$(12.5, 1) + STR$(VAL(fkNumber$(1E+19, 1)) = 1E+19)

' lines of a text after a change are those of the whole text
s = "": FOR i = 1 TO 150: s = s + "some words " + STRING$(i MOD 37, "x") + "-" + STRING$(i MOD 3, CHR$(10)): NEXT
w = 200: f = 1: k = 0
fkWrap s, f, w
FOR i = 1 TO 60
    p = (i * 7919&) MOD LEN(s)
    t = MID$("ab" + CHR$(10) + "cd" + CHR$(13) + CHR$(10) + " x", 1 + i MOD 6, i MOD 7)
    s = LEFT$(s, p) + t + MID$(s, p + 1 + i MOD 5)
    fkWrap s, f, w
    n = fkgLineN
    FOR p = 1 TO n: a(p) = fkgLineA(fkgWrap, p): l(p) = fkgLineL(fkgWrap, p): NEXT
    fkgWrapN(fkgWrap) = 0
    fkWrap s, f, w
    IF n <> fkgLineN THEN k = k + 1
    FOR p = 1 TO n: k = k - (a(p) <> fkgLineA(fkgWrap, p)) - (l(p) <> fkgLineL(fkgWrap, p)): NEXT
NEXT
_ECHO "lines" + STR$(n > 100) + STR$(k)

' a folder and files with names that a shell or a code page could change
MKDIR "fk_kept": MKDIR "fk_kept/100%HOME%": MKDIR "fk_kept/a&b"
OPEN "fk_kept/100%HOME%/ไฟล์.txt" FOR OUTPUT AS #1: CLOSE #1
s = fkFolder$(_CWD$) + fkFolder$("fk_kept"): k = 1
fkListFolder s, "*.txt", k, names(), n
FOR i = 1 TO n: _ECHO STR$(ASC(names(i))) + " " + MID$(names(i), 2): NEXT
s = s + fkFolder$("100%HOME%")
fkListFolder s, "*.txt", k, names(), n
FOR i = 1 TO n: _ECHO STR$(ASC(names(i))) + " " + MID$(names(i), 2): NEXT
KILL "fk_kept/100%HOME%/ไฟล์.txt"
RMDIR "fk_kept/100%HOME%": RMDIR "fk_kept/a&b": RMDIR "fk_kept"
SYSTEM
