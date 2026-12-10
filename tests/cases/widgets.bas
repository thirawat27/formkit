' Mouse and keyboard on the simple widgets. The script waits for the first frame.
'$IMPORT:'formkit'
$CONSOLE
Form "widgets", 400, 400
FormFont "builtin"
size = 1: vol = 50: city = 1: page = 1
DO WHILE FormOpen
    NextAt 10, 10, 100
    IF Button("Press") THEN _ECHO "button"
    NextAt 120, 10, 100
    IF PrimaryButton("Main") THEN _ECHO "primary"
    NextAt 230, 10, 100
    NextDisabled
    IF Button("Never") THEN _ECHO "WRONG: disabled"
    NextAt 10, 50, 200
    agree = CheckBox("Agree", agree)
    IF IsChanged THEN _ECHO "check" + STR$(agree)
    NextAt 10, 90, 200
    lamp = SwitchBox("Lamp", lamp)
    IF IsChanged THEN _ECHO "switch" + STR$(lamp)
    NextAt 10, 130, 100
    size = RadioButton("Small", size, 1)
    NextAt 120, 130, 100
    size = RadioButton("Large", size, 2)
    IF IsChanged THEN _ECHO "radio" + STR$(size)
    NextAt 10, 170, 200
    vol = SliderBar("", vol, 0, 100)
    IF IsChanged THEN _ECHO "slider" + STR$(vol)
    NextAt 10, 210, 200
    city = ComboBox("", "One|Two|Three", city)
    IF IsChanged THEN _ECHO "combo" + STR$(city)
    NextAt 10, 250, 300
    page = TabBar("A|B|C", page)
    IF IsChanged THEN _ECHO "tabs" + STR$(page)
    NextAt 10, 300
    IF CustomBox("own", 50, 50) THEN _ECHO "custom" + STR$(WidgetWidth) + STR$(WidgetHeight)
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_widgets.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_widgets.ready"
_ECHO "closed"
SYSTEM
