' Typing, selecting, undo, the clipboard, Thai marks, limits and numbers.
OPTION _EXPLICIT
'$IMPORT:'formkit'
$CONSOLE
DIM s AS STRING, t AS STRING, last AS STRING, area AS STRING, secret AS STRING, code AS STRING, n AS DOUBLE, x AS LONG, frames AS LONG
last = "?": n = 5
Form "typing", 400, 400
FormFont "builtin"
DO WHILE FormOpen
    NextAt 10, 10, 300
    s = TextBox("", s)
    IF IsEntered THEN _ECHO "entered"
    NextAt 10, 50, 300
    NextId "second"
    NextMaxLen 3
    code = TextBox("", code)
    NextAt 10, 90, 300
    NextId "third"
    NextPassword
    secret = TextBox("", secret)
    NextAt 10, 130, 300
    n = NumberBox("", n, 0, 20, .5)
    NextAt 10, 170, 300
    NextHeight 100
    area = TextArea("", area)
    NextAt 10, 290, 300
    NextReadOnly
    NextId "fixed"
    t = TextBox("", "fixed")
    t = "[" + s + "][" + code + "][" + secret + "]" + STR$(n) + " ["
    FOR x = 1 TO LEN(area)
        IF ASC(area, x) = 10 THEN t = t + "/" ELSE t = t + MID$(area, x, 1)
    NEXT
    t = t + "]"
    IF t <> last THEN last = t: frames = 0
    frames = frames + 1
    IF frames = 5 THEN _ECHO t
    IF frames = 5 AND _FILEEXISTS("formkit_typing.ready") = 0 THEN OPEN "formkit_typing.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_typing.ready"
SYSTEM
