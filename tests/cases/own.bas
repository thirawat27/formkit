' A widget made with the parts of formkit, checked with qbtest.
' needs: qbit install formkit qbtest
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'qbtest'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM i AS LONG, n AS LONG, was AS LONG, told AS LONG, dot(1 TO 8) AS _UNSIGNED LONG, soft AS DOUBLE, count AS DOUBLE, never AS DOUBLE, typed AS STRING, usual AS STRING, back AS LONG
Form "own", 460, 300
FormFont "builtin"
FormTheme "light"
at = 1
DO WHILE FormOpen
    NextAt 20, 20, 200
    was = n
    n = StepperBox("steps", n)
    IF shown = 0 THEN SetFocus
    IF n <> was THEN IF IsChanged THEN told = told + 1 ELSE told = -999
    soft = WidgetEase#(100, .05)
    IF at = 4 AND shown = 0 THEN
        count = KeptNumber("steps/count", 0): typed = KeptText("steps/typed")
        never = KeptNumber("never", 7): KeepNumber "never", 8: never = never * 10 + KeptNumber("never", 7)
        usual = KeptText("nothing", "usual"): back = (WidgetColor("back") = FormColor("back"))
        _SOURCE _DEST
        FormGradient 250, 20, 100, 100, _RGB32(255, 0, 0), _RGB32(0, 0, 255)
        dot(1) = POINT(300, 21): dot(2) = POINT(300, 118)
        FormPolygon "300,150|340,200|260,200", _RGB32(0, 128, 0)
        FormPolygon "1,1|nonsense", _RGB32(0, 128, 0)
        dot(3) = POINT(300, 185): dot(4) = POINT(265, 160)
        FormArc 100, 200, 40, 0, 90, 10, _RGB32(9, 9, 9)
        dot(5) = POINT(125, 175): dot(6) = POINT(75, 225)
        FormClipOn 10, 250, 20, 20
        FormBox 0, 240, 200, 50, _RGB32(200, 0, 200)
        FormClipOff
        dot(7) = POINT(15, 255): dot(8) = POINT(60, 255)
        FormShadow 300, 220, 60, 40
    END IF
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_own." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_own." + LTRIM$(STR$(i)): NEXT
_DEST _CONSOLE
TestFormat "tap" ' it prints no times
Test "keys, wheel, click and typing": ExpectEqual n, 14: Expect told > 0, "IsChanged"
Test "what is kept": ExpectEqual count, 14: ExpectText typed, "z": ExpectText usual, "usual": ExpectEqual never, 78
Test "soft changes arrive": ExpectNear soft, 100, 1
Test "colours": Expect back
ExpectEqual FormMix(_RGB32(0, 0, 0), _RGB32(200, 100, 50), .5), _RGB32(100, 50, 25)
ExpectEqual FormMix(_RGB32(0, 0, 0), _RGB32(200, 100, 50), 9), _RGB32(200, 100, 50)
Test "gradient"
Expect _RED32(dot(1)) > 240 AND _BLUE32(dot(1)) < 15, "red on top"
Expect _BLUE32(dot(2)) > 240 AND _RED32(dot(2)) < 15, "blue at the foot"
Test "polygon": ExpectEqual dot(3), _RGB32(0, 128, 0), "inside": ExpectNotEqual dot(4), _RGB32(0, 128, 0), "outside"
Test "arc": ExpectEqual dot(5), _RGB32(9, 9, 9), "right above": ExpectNotEqual dot(6), _RGB32(9, 9, 9), "left below"
Test "clipping": ExpectEqual dot(7), _RGB32(200, 0, 200), "in it": ExpectNotEqual dot(8), _RGB32(200, 0, 200), "out of it"
TestDone
SYSTEM

' One widget after the other has the keyboard; F9 goes on. The file tells the input script
' that the next one is there.
SUB Done
    at = at + 1: shown = -1
    IF at > 4 THEN at = 4: FormClose
END SUB

' A number that keys, the wheel, a click and typing change.
FUNCTION StepperBox& (id AS STRING, value AS LONG)
    DIM now AS LONG, typed AS STRING
    now = value
    NextId id
    IF CustomBox("stepper", 200, 40) THEN now = now + 10
    WidgetBox
    IF WidgetKey("Up") THEN now = now + 1
    IF WidgetKey("Down") THEN now = now - 1
    now = now - WidgetWheel
    typed = WidgetTyped
    IF typed <> "" THEN KeepText id + "/typed", typed
    WidgetCursor "link"
    KeepNumber id + "/count", now
    FormText WidgetX + 10, WidgetY + 10, STR$(now), WidgetColor("ink")
    IF now <> value THEN SetChanged
    StepperBox = now
END FUNCTION
