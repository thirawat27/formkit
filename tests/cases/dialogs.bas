' Menus, shortcuts, message boxes and closing the window.
'$IMPORT:'formkit'
$CONSOLE
Form "dialogs", 500, 400
FormFont "builtin"
DO WHILE FormOpen
    pick$ = MenuBar("File:New=Ctrl+N,-,Save=Ctrl+S|Run:Start=F5")
    IF pick$ <> "" THEN _ECHO pick$
    NextAt 10, 60, 100
    IF Button("Ask") THEN _ECHO "answer" + STR$(AskBox("Delete", "Sure?", "Yes|No|Later"))
    NextAt 10, 100, 100
    IF Button("Name") THEN
        n$ = InputBox("Name", "Who are you?", "Ann")
        _ECHO "name " + n$ + STR$(IsCancelled)
    END IF
    NextAt 10, 140, 100
    IF Button("Tell") THEN MsgBox "Hello", "One message.": _ECHO "told"
    IF FormKey("F2") THEN _ECHO "F2"
    IF FormClosing THEN
        closes = closes + 1
        IF closes = 1 THEN
            IF AskBox("Close", "Really?") <> 1 THEN FormKeepOpen: _ECHO "kept open"
        END IF
    END IF
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_dialogs.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_dialogs.ready"
_ECHO "closed"
SYSTEM
