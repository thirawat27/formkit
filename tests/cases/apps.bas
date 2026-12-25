' Containers and the parts of a program: tabs, drawer, wizard, commands, notices, menus.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM i AS LONG, n AS LONG, s AS STRING, names AS STRING, who AS STRING, part AS LONG
Form "apps", 460, 420
FormFont "builtin"
at = 1: names = "One|Two|Three"
DO WHILE FormOpen
    IF at = 6 THEN
        s = MenuBar("File:New=Ctrl+N,Recent{a.txt;b.txt},[x]Wrap|Help:About")
        IF s <> "" THEN _ECHO "menu " + s
        IF shown = 0 THEN MenuOpen
    END IF
    NextAt 10, 50, 400: NextId "w" + LTRIM$(STR$(at))
    IF shown = 0 THEN n = 1
    SELECT CASE at
        CASE 1
            n = TabStrip(names, n, -1)
            IF IsChanged THEN _ECHO "tab" + STR$(n) + " " + names + STR$(ClosedItem) + STR$(MovedFrom) + STR$(MovedTo)
        CASE 2
            part = AccordionBox("First", part, 1): IF IsChanged THEN _ECHO "part" + STR$(part)
        CASE 3
            n = WizardBox("Name|Place", n): IF IsChanged THEN _ECHO "page" + STR$(n)
            IF n = 1 THEN Label "one"
        CASE 4
            IF Button("Filter") THEN
                DO WHILE DrawerOpen("Filter", "left", 200)
                    who = TextBox("Who", who)
                    IF Button("Close") THEN DialogClose
                LOOP
                _ECHO "drawer " + who
            END IF
        CASE 5
            IF Button("More") THEN
                DO WHILE PopoverOpen(200, 120)
                    IF Button("Inside") THEN _ECHO "inside"
                LOOP
                _ECHO "popover closed"
            END IF
        CASE 7, 8
            Label "x"
            IF at = 8 AND shown = 5 THEN CommandOpen
            s = CommandBox("New file=Ctrl+N|Open...|พิมพ์|Print twice")
            IF s <> "" THEN _ECHO "command " + s
        CASE 9
            IF shown = 0 THEN
                FOR i = 1 TO 60: Notify "Note" + STR$(i), "a|b", "odd": NEXT
                _ECHO "notices" + STR$(NoticeCount)
            END IF
            NoticeButton
            IF shown = 0 THEN SetFocus
        CASE 10
            Label "x"
            IF shown = 0 THEN _ECHO "looked at" + STR$(NoticeCount): NoticeClear: ToastBox "ok", "Deleted", "Undo", 30
            IF ToastAction THEN _ECHO "undo"
        CASE 11
            Label "x"
            IF shown = 0 THEN ShortcutBox "Keys", "# Files|Ctrl+N=New|=|": _ECHO "shortcuts closed"
        CASE 12
            SplitBox "s", "across", 150, 200
            i = Button("left"): IF shown = 4 THEN _ECHO "left" + STR$(WidgetX) + STR$(WidgetWidth)
            SplitNext
            i = Button("right"): IF shown = 4 THEN _ECHO "right" + STR$(WidgetX >= 160)
            SplitEnd
            CardBox "Card", 80: i = Button("in it"): IF shown = 4 THEN _ECHO "card" + STR$(WidgetX > 0)
            CardEnd
            FootBox 40: i = Button("foot"): IF shown = 4 THEN _ECHO "foot" + STR$(WidgetY)
            FootEnd
        CASE 13
            ' nothing in them, and values that are not there
            IF shown = 0 THEN
                names = "": s = STR$(TabStrip(names, 5)) + STR$(WizardBox("", 1)) + STR$(AccordionBox("", 3, 1)) + CommandBox("")
                NoticeClear: ToastBox "odd", ""
                SplitEnd: SplitNext: CardEnd: FootEnd: GridEnd: FlowEnd
                _ECHO "bad" + s
            END IF
    END SELECT
    IF shown = 0 AND at <> 9 THEN SetFocus
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_apps." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_apps." + LTRIM$(STR$(i)): NEXT
SYSTEM

' One widget after the other has the keyboard; F9 goes on. The file tells the input script
' that the next one is there.
SUB Done
    at = at + 1: shown = -1
    IF at > 13 THEN at = 13: FormClose
END SUB
