' Values that glide, things that turn, and no animation at all with FormAnimate 0.
'$IMPORT:'formkit'
$CONSOLE
DIM x AS DOUBLE, y AS DOUBLE, sheet AS LONG
sheet = _NEWIMAGE(40, 10, 32)
FormDrawOn sheet
FormCircle 5, 5, 4, _RGB32(255, 0, 0)
FormDrawOff
_SOURCE sheet
_ECHO "drawn before Form " + HEX$(POINT(5, 5)) + " " + HEX$(POINT(20, 5))
_SOURCE 0
Form "motion", 400, 300
FormFont "builtin"
goal = 10
DO WHILE FormOpen
    frames = frames + 1
    x = GlideTo("x", goal, .2)
    IF frames = 1 THEN _ECHO "starts at" + STR$(x): goal = 110
    IF x > 10 AND x < 110 THEN between = -1
    IF x < y THEN back = -1
    y = x
    IF x = 110 AND arrived = 0 THEN
        arrived = frames: _ECHO "arrives" + STR$(x) + STR$(between) + STR$(back)
        FormAnimate 0
        goal = 5
    ELSEIF arrived > 0 AND frames = arrived + 1 THEN
        _ECHO "at once" + STR$(x)
    END IF
    p# = PulseOf(.5)
    IF p# < 0 OR p# > 1 THEN _ECHO "pulse" + STR$(p#)
    SpinBox "busy"
    ProgressBar -1
    NextWidth 20
    SpriteBox sheet, 4, .4
    IF frames = 1 THEN _ECHO "sprite" + STR$(WidgetWidth) + STR$(WidgetHeight)
    NextEnter "left"
    PanelBox "in", 60
        IF frames = 1 THEN _ECHO "enters" + STR$(WidgetX < 16)
        IF arrived > 0 AND frames = arrived + 1 THEN _ECHO "there" + STR$(WidgetX = 16)
    PanelEnd
    FormFade
    IF arrived > 0 AND frames > arrived + 3 THEN FormClose
LOOP
_ECHO "done"
SYSTEM
