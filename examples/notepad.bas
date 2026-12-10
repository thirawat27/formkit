' A text editor: menu, tool bar, status bar, file dialogs, and a question before
' changes are lost.
'
'   qbit install formkit
'   qb run examples/notepad.bas

'$IMPORT:'formkit'

kinds$ = "*.txt;*.md;*.bas"
size = 16

Form "Notepad", 820, 560
FormResizable

DO WHILE FormOpen
    IF FormClosing AND text$ <> saved$ THEN
        GOSUB MayLose
        IF NOT sure THEN FormKeepOpen
    END IF

    SELECT CASE MenuBar("File:New=Ctrl+N,Open...=Ctrl+O,Save=Ctrl+S,Save as...,-,Exit|View:Larger,Smaller,-,Light,Dark|Help:About")
        CASE "File:New": GOSUB NewText
        CASE "File:Open...": GOSUB OpenText
        CASE "File:Save": GOSUB SaveText
        CASE "File:Save as...": GOSUB SaveAs
        CASE "File:Exit": FormClose
        CASE "View:Larger": IF size < 28 THEN size = size + 2: FormTextSize size
        CASE "View:Smaller": IF size > 12 THEN size = size - 2: FormTextSize size
        CASE "View:Light": FormTheme "light"
        CASE "View:Dark": FormTheme "dark"
        CASE "Help:About": MsgBox "Notepad", "A text editor in about a hundred lines of BASIC.", "info"
    END SELECT
    SELECT CASE ToolBar("new:New|open:Open|save:Save|-|clock:Time")
        CASE "New": GOSUB NewText
        CASE "Open": GOSUB OpenText
        CASE "Save": GOSUB SaveText
        CASE "Time": text$ = text$ + DATE$ + " " + TIME$
    END SELECT

    place$ = file$
    IF place$ = "" THEN place$ = "New text"
    IF text$ <> saved$ THEN place$ = place$ + " (changed)"
    StatusBar place$ + "|" + LTRIM$(STR$(Lines(text$))) + " lines|" + LTRIM$(STR$(LEN(text$))) + " bytes|UTF-8"

    NextHeight SpaceBelow
    NextHint "Write something"
    text$ = TextArea("", text$)
LOOP
SYSTEM

' Asks before changes are lost: sure is -1 when the program may go on.
MayLose:
sure = -1
IF text$ <> saved$ THEN
    SELECT CASE AskBox("Notepad", "The text has changes that are not saved.", "Save|Leave them|Cancel", "warning")
        CASE 1: GOSUB SaveText: sure = (text$ = saved$)
        CASE 2
        CASE ELSE: sure = 0
    END SELECT
END IF
RETURN

NewText:
GOSUB MayLose
IF sure THEN text$ = "": saved$ = "": file$ = ""
RETURN

OpenText:
GOSUB MayLose
IF NOT sure THEN RETURN
f$ = OpenBox$("Open a text", kinds$)
IF f$ = "" THEN RETURN
OPEN f$ FOR BINARY AS #1
text$ = SPACE$(LOF(1))
GET #1, , text$
CLOSE #1
saved$ = text$: file$ = f$
RETURN

SaveText:
IF file$ = "" THEN GOSUB SaveAs ELSE GOSUB WriteIt
RETURN

SaveAs:
f$ = SaveBox$("Save the text", "notes.txt", kinds$)
IF f$ <> "" THEN file$ = f$: GOSUB WriteIt
RETURN

WriteIt:
OPEN file$ FOR OUTPUT AS #1
PRINT #1, text$;
CLOSE #1
saved$ = text$
Toast "Saved"
RETURN

FUNCTION Lines (s$)
    n = 1
    FOR i = 1 TO LEN(s$)
        IF ASC(s$, i) = 10 THEN n = n + 1
    NEXT
    Lines = n
END FUNCTION
