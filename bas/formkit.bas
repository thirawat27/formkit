'===============================================================================
' formkit ('$IMPORT:'formkit')
'===============================================================================
' Windows with buttons, text boxes, lists, tables, menus and dialogs, as plain
' statements and functions:
'
'   '$IMPORT:'formkit'
'   Form "Hello", 420, 240
'   DO WHILE FormOpen
'       who$ = TextBox("Your name", who$)
'       IF Button("Greet") THEN MsgBox "Hello", "Hello, " + who$ + "!"
'   LOOP
'   SYSTEM
'
' formkit_more has many more widgets, formkit_extra those that need other packages.
'
' The loop runs once for every frame: it says what is in the window, and a
' widget gives back its value, changed or not. There is nothing to set up, no
' events and no handles.
'
' Widgets go down the window one below the other, side by side with RowOf or
' SameLine, or where NextAt puts them. The Next... statements change only the
' next widget. Text is UTF-8, Thai included.
'
' Names that start with fk are the module's own and may change.
'===============================================================================

CONST fkgMaxSlots = 2400 ' widgets remembered; more when that many are on one page
CONST fkgMaxStrips = 700 ' drawn texts kept as images; more when that many are on one page
CONST fkgMaxPixels = 8000000 ' of these images together, 4 bytes each
CONST fkgMaxWraps = 16 ' texts whose lines are remembered
CONST fkgMaxKeys = 64 ' keys taken in one frame
CONST fkgPlainFont = 1, fkgBold = 2, fkgSmall = 3, fkgTitle = 4 ' the four fonts

' Where the next widget goes.
TYPE fkLayoutType
    x AS LONG
    y AS LONG
    w AS LONG
    rowN AS LONG ' widgets in the current row, and how many are placed
    rowI AS LONG
    rowX AS LONG
    rowH AS LONG
    sameLine AS LONG
    sameGap AS LONG
    lastX AS LONG
    lastY AS LONG
    lastW AS LONG
    lastH AS LONG
    bottom AS LONG ' foot of the panel; 0 = the window
    under AS LONG ' the highest message under a field of the row
    gap AS LONG ' 1 more than the space between widgets; 0 = that of the theme
    side AS LONG ' where widgets that are narrower than the column go, and low ones in a row
    level AS LONG
    flow AS LONG ' -1: side by side, as many as fit; flowX is where the next one goes
    flowX AS LONG
    flowH AS LONG
    gridN AS LONG ' columns of a grid, the height of its cells, how many of them are used
    gridH AS LONG
    gridI AS LONG
    gridTop AS LONG
END TYPE

' What a Next... statement asked for, until the next widget takes it.
TYPE fkNextType
    at AS LONG
    x AS LONG
    y AS LONG
    w AS LONG
    h AS LONG
    dis AS LONG
    password AS LONG
    readOnly AS LONG
    maxLen AS LONG
    align AS LONG ' 0 left, 1 center, 2 right
    ink AS _UNSIGNED LONG
    hasInk AS LONG
END TYPE

' The place of a widget that is made of others, and what the program may ask about it.
TYPE fkGroupType
    n AS LONG
    x AS LONG
    y AS LONG
    w AS LONG
    h AS LONG
    dis AS LONG
    s AS LONG
    changed AS LONG
    entered AS LONG
END TYPE

DIM SHARED fkgLay AS fkLayoutType
DIM SHARED fkgNext AS fkNextType, fkgCur AS fkNextType, fkgNoNext AS fkNextType
DIM SHARED fkgNextHint AS STRING, fkgNextTip AS STRING, fkgNextId AS STRING
DIM SHARED fkgCurHint AS STRING, fkgNextIcon AS STRING, fkgCurIcon AS STRING
DIM SHARED fkgNextState AS STRING, fkgNextNote AS STRING, fkgSpanW AS LONG, fkgSpanH AS LONG, fkgNextGrow AS LONG, fkgCurGrow AS LONG
DIM SHARED fkgNextList AS STRING, fkgCurList AS STRING, fkgNextMask AS STRING, fkgCurMask AS STRING
DIM SHARED fkgRowW(1 TO 32) AS LONG

' the window
DIM SHARED fkgOpen AS LONG, fkgStarted AS LONG, fkgShape AS STRING, fkgKind AS STRING
DIM SHARED fkgScreen AS LONG, fkgCanvas AS LONG, fkgW AS LONG, fkgH AS LONG
DIM SHARED fkgQuit AS LONG, fkgLeaving AS LONG, fkgFrame AS LONG, fkgNow AS DOUBLE, fkgClock AS DOUBLE
DIM SHARED fkgBusyAt AS DOUBLE, fkgCursor AS STRING, fkgScope AS STRING

' input of this frame
DIM SHARED fkgMx AS LONG, fkgMy AS LONG, fkgDown AS LONG, fkgPress AS LONG, fkgRelease AS LONG
DIM SHARED fkgRight AS LONG, fkgRightDown AS LONG, fkgTabFrame AS LONG
DIM SHARED fkgWheel AS LONG, fkgDouble AS LONG, fkgPressAt AS DOUBLE, fkgPressX AS LONG, fkgPressY AS LONG
DIM SHARED fkgKeyN AS LONG, fkgMod AS LONG, fkgByKey AS LONG
DIM SHARED fkgKey(1 TO 64) AS LONG, fkgKeyMod(1 TO 64) AS LONG

' widgets remembered between frames
DIM SHARED fkgSlotN AS LONG, fkgSlotHint AS LONG
REDIM SHARED fkgsKey(1 TO 600) AS STRING, fkgsFrame(1 TO 600) AS LONG
REDIM SHARED fkgsCaret(1 TO 600) AS LONG, fkgsAnchor(1 TO 600) AS LONG, fkgsScroll(1 TO 600) AS LONG
REDIM SHARED fkgsMemo(1 TO 600) AS STRING, fkgsTime(1 TO 600) AS DOUBLE
REDIM SHARED fkgOrder(1 TO 600) AS LONG
DIM SHARED fkgOrderN AS LONG
DIM SHARED fkgFocus AS LONG, fkgActive AS LONG, fkgPart AS LONG, fkgGrab AS LONG

' the widget being drawn
DIM SHARED fkgS AS LONG, fkgX AS LONG, fkgY AS LONG, fkgWw AS LONG, fkgHh AS LONG
DIM SHARED fkgHover AS LONG, fkgFocused AS LONG, fkgHit AS LONG, fkgOff AS LONG
DIM SHARED fkgChanged AS LONG, fkgSubmitted AS LONG, fkgHeader AS LONG, fkgBar AS LONG

' animation: the speed, the length of the last frame, the values that widgets follow,
' the picture that fades away
DIM SHARED fkgMotion AS DOUBLE, fkgTick AS DOUBLE, fkgFresh AS LONG, fkgIsNew AS LONG, fkgHeat AS SINGLE, fkgPopSince AS DOUBLE, fkgPopSeen AS DOUBLE
REDIM SHARED fkgsEase(1 TO 3, 1 TO 600) AS SINGLE, fkgsFrom(1 TO 600) AS DOUBLE, fkgsTo(1 TO 600) AS DOUBLE, fkgsLong(1 TO 600) AS DOUBLE
REDIM SHARED fkgsGlide(1 TO 600) AS DOUBLE
DIM SHARED fkgNextEnter AS STRING, fkgNextAfter AS DOUBLE
DIM SHARED fkgFadeImg AS LONG, fkgFadeAt AS DOUBLE, fkgFadeLong AS DOUBLE, fkgToastAt AS DOUBLE, fkgDialogAt AS DOUBLE, fkgClean AS LONG
DIM SHARED fkgSizedAt AS DOUBLE
fkgMotion = 1

' bars along the edges: where they end, and the height of the status bar
DIM SHARED fkgDock AS LONG, fkgDockX AS LONG, fkgFoot AS LONG, fkgFootNew AS LONG

' layouts put aside by panels and dialogs, the open dialogs, the open scroll box
DIM SHARED fkgKeepN AS LONG, fkgKeep(1 TO 24) AS fkLayoutType, fkgKeepC(1 TO 24, 1 TO 4) AS LONG, fkgKeepRow(1 TO 24, 1 TO 32) AS LONG, fkgKeepS(1 TO 24, 1 TO 5) AS LONG
DIM SHARED fkgDlgN AS LONG, fkgdKey(1 TO 8) AS STRING, fkgdScope(1 TO 8) AS STRING, fkgdFocus(1 TO 8) AS LONG
DIM SHARED fkgdStarted(1 TO 8) AS LONG, fkgdTurn(1 TO 8) AS LONG, fkgdDone(1 TO 8) AS LONG, fkgdQuit(1 TO 8) AS LONG, fkgdFrame(1 TO 8) AS LONG
DIM SHARED fkgdBack(1 TO 8) AS LONG, fkgdWork(1 TO 8) AS LONG, fkgFolder AS STRING
DIM SHARED fkgScrollSlot AS LONG, fkgScrollX AS LONG, fkgScrollY AS LONG, fkgScrollW AS LONG, fkgScrollH AS LONG

' the cell of a grid that is being changed
DIM SHARED fkgEditSlot AS LONG, fkgEditRow AS LONG, fkgEditCol AS LONG, fkgEditText AS STRING, fkgEditWas AS STRING, fkgEditGave AS STRING, fkgEditNew AS LONG, fkgGridCol AS LONG

' icons and words of the program, charts kept as images
DIM SHARED fkgIconN AS LONG, fkgIconName(1 TO 64) AS STRING, fkgIconShape(1 TO 64) AS STRING
' the icons of formkit_icons, ";name=5,190;", and at those places their parts, "path;"
DIM SHARED fkgIconList AS STRING, fkgIconPart AS STRING
' the lines of a path that is being drawn; with shut they only close it for filling
DIM SHARED fkgEdgeN AS LONG
REDIM SHARED fkgEdge(1 TO 256, 1 TO 4) AS SINGLE, fkgEdgeShut(1 TO 256) AS LONG
DIM SHARED fkgYears AS LONG, fkgMonday AS LONG ' added to a year that is shown; -1: weeks start with Monday
DIM SHARED fkgWordN AS LONG, fkgWordOf(1 TO 64) AS STRING, fkgWordShown(1 TO 64) AS STRING
DIM SHARED fkgChartN AS LONG
REDIM SHARED fkgChartKey(1 TO 12) AS STRING, fkgChartImg(1 TO 12) AS LONG, fkgChartUsed(1 TO 12) AS LONG

' popup list (combo box or menu), toast and tip, drawn over the rest
DIM SHARED fkgPopup AS LONG, fkgPopKind AS LONG, fkgPopItems AS STRING, fkgPopAt AS LONG
DIM SHARED fkgPopX AS LONG, fkgPopY AS LONG, fkgPopW AS LONG
DIM SHARED fkgPopHot AS LONG, fkgPopTop AS LONG, fkgPopNew AS LONG, fkgPopValue AS LONG
DIM SHARED fkgPickText AS STRING, fkgPickInk AS _UNSIGNED LONG
DIM SHARED fkgPickSlot AS LONG, fkgPick AS LONG, fkgMenuName AS STRING
DIM SHARED fkgCancelled AS LONG, fkgToast AS STRING, fkgToastEnd AS DOUBLE
' the last message with a button
DIM SHARED fkgToastKind AS STRING, fkgToastDo AS STRING, fkgToastHit AS LONG
' the words of NextChart, and the places in the chart that is drawn
DIM SHARED fkgNextChart AS STRING, fkgcoLegend AS LONG, fkgcoMin AS DOUBLE, fkgcoMax AS DOUBLE, fkgcoHas AS LONG, fkgcoPre AS STRING, fkgcoSuf AS STRING, fkgcoDigits AS LONG, fkgcoTips AS LONG, fkgcoCommas AS LONG, fkgcoSmooth AS LONG
DIM SHARED fkgcgX AS LONG, fkgcgY AS LONG, fkgcgW AS LONG, fkgcgH AS LONG, fkgcgN AS LONG, fkgcgA AS DOUBLE, fkgcgB AS DOUBLE, fkgcgC AS DOUBLE, fkgcgD AS DOUBLE
REDIM SHARED fkgChartGeo(1 TO 12) AS STRING
DIM SHARED fkgTip AS STRING, fkgTipSlot AS LONG, fkgTipAt AS DOUBLE, fkgTipSeen AS LONG

' text editing
DIM SHARED fkgUndo(1 TO 100) AS STRING, fkgUndoPos(1 TO 100) AS LONG
DIM SHARED fkgUndoN AS LONG, fkgUndoTop AS LONG, fkgUndoSlot AS LONG, fkgUndoText AS STRING, fkgUndid AS LONG
DIM SHARED fkgNumSlot AS LONG, fkgNumText AS STRING, fkgNumWas AS DOUBLE, fkgNumGave AS DOUBLE, fkgNumNew AS LONG, fkgCaretAt AS DOUBLE
' texts broken into lines: fkgWrap is the last one asked for
DIM SHARED fkgWrap AS LONG, fkgLineN AS LONG, fkgWrapText(1 TO 16) AS STRING, fkgWrapW(1 TO 16) AS LONG, fkgWrapFont(1 TO 16) AS LONG
DIM SHARED fkgWrapN(1 TO 16) AS LONG, fkgWrapUsed(1 TO 16) AS LONG
REDIM SHARED fkgLineA(1 TO 16, 1 TO 64) AS LONG, fkgLineL(1 TO 16, 1 TO 64) AS LONG

' fonts: handle, the one for Thai, text size, cell height, baseline, tone lift
DIM SHARED fkgFontSet AS LONG, fkgFontAge AS LONG, fkgPx AS LONG, fkgCpLen AS LONG
DIM SHARED fkgFontFile(1 TO 2) AS STRING, fkgThaiFile(1 TO 2) AS STRING
DIM SHARED fkgfMain(1 TO 24) AS LONG, fkgfThai(1 TO 24) AS LONG, fkgfPx(1 TO 24) AS LONG
DIM SHARED fkgfCell(1 TO 24) AS LONG, fkgfBase(1 TO 24) AS LONG, fkgfCap(1 TO 24) AS LONG
DIM SHARED fkgfLift(1 TO 24) AS LONG, fkgfImg(1 TO 24) AS LONG, fkgfImgThai(1 TO 24) AS LONG
' the font for the letters of East Asia, opened with the first of them, and how far down it goes
DIM SHARED fkgfEast(1 TO 24) AS LONG, fkgfImgEast(1 TO 24) AS LONG, fkgfDownEast(1 TO 24) AS LONG, fkgEastFile AS STRING
' the fonts after the four: a name, or none for one of size:, the file, the size, bold, when it was used
DIM SHARED fkgFontN AS LONG, fkgfName(1 TO 24) AS STRING, fkgfFile(1 TO 24) AS STRING
DIM SHARED fkgfWant(1 TO 24) AS LONG, fkgfHeavy(1 TO 24) AS LONG, fkgfUsed(1 TO 24) AS LONG
fkgFontN = 4
REDIM SHARED fkgAdv(0 TO 65535, 1 TO 4) AS INTEGER ' width + 1 of a character; 0 = not measured
REDIM SHARED fkgtText(1 TO 700) AS STRING, fkgtHash(1 TO 700) AS LONG, fkgtFont(1 TO 700) AS LONG
REDIM SHARED fkgtInk(1 TO 700) AS _UNSIGNED LONG, fkgtImg(1 TO 700) AS LONG, fkgtW(1 TO 700) AS LONG
REDIM SHARED fkgtUsed(1 TO 700) AS LONG
REDIM SHARED fkgtTop(1 TO 700) AS LONG, fkgtRows(1 TO 700) AS LONG ' the rows of the image that have ink
DIM SHARED fkgStripN AS LONG, fkgStripHint AS LONG, fkgStripPixels AS LONG

' drawing
DIM SHARED fkgOldN AS LONG, fkgOldDest(1 TO 8) AS LONG, fkgOldC(1 TO 8, 1 TO 4) AS LONG
DIM SHARED fkgClipX1 AS LONG, fkgClipY1 AS LONG, fkgClipX2 AS LONG, fkgClipY2 AS LONG
DIM SHARED fkgMute AS LONG, fkgNextBare AS LONG ' -1: the widget is not drawn, the program does it
DIM SHARED fkgCover(0 TO 24, 0 TO 23, 0 TO 23) AS INTEGER
' the corners of boxes and of their border lines, kept as images: the radius and the thickness, the colour
DIM SHARED fkgCornerKey(0 TO 255) AS LONG, fkgCornerInk(0 TO 255) AS _UNSIGNED LONG, fkgCornerImg(0 TO 255) AS LONG
' pictures that were made for a widget, and the rings that were drawn last
DIM SHARED fkgMadeN AS LONG, fkgRing(0 TO 63) AS STRING
REDIM SHARED fkgMadeKey(1 TO 16) AS STRING, fkgMadeImg(1 TO 16) AS LONG, fkgMadeUsed(1 TO 16) AS LONG
' fkgt... is the theme; fkgc... is the theme with the style of the widget being drawn
DIM SHARED fkgThemeSet AS LONG, fkgtColor(1 TO 9) AS _UNSIGNED LONG, fkgBody AS LONG, fkgRound AS LONG
' the measures of the theme, at the 16-pixel text size: corners, buttons and fields, space
' between widgets, rows of lists, space inside panels
DIM SHARED fkgRoundN AS LONG, fkgHiN AS LONG, fkgGapN AS LONG, fkgRowsN AS LONG, fkgPadN AS LONG
fkgRoundN = 5: fkgHiN = 34: fkgGapN = 10: fkgRowsN = 28: fkgPadN = 16
' what a style can say besides colours; fkgFancy is -1 when it says any of it
DIM SHARED fkgFancy AS LONG, fkgPad AS LONG, fkgThick AS LONG, fkgCorners AS LONG, fkgCr(1 TO 4) AS LONG, fkgShadow AS LONG
DIM SHARED fkgTwo AS LONG, fkgFill2 AS _UNSIGNED LONG, fkgAcross AS LONG, fkgSolid AS LONG, fkgIcoPx AS LONG, fkgIcoInk AS _UNSIGNED LONG
DIM SHARED fkgIcoSet AS LONG, fkgIcoRight AS LONG, fkgIco AS STRING, fkgLead AS LONG, fkgMargin AS LONG, fkgGapIn AS LONG, fkgWantPx AS LONG
DIM SHARED fkgStates AS STRING, fkgOwnOff AS LONG, fkgFilled AS LONG, fkgDeep AS LONG
DIM SHARED fkgStyleN AS LONG, fkgStyleOf(1 TO 256) AS STRING, fkgStyleText(1 TO 256) AS STRING, fkgNextStyle AS STRING, fkgLastStyle AS STRING, fkgLastId AS STRING
DIM SHARED fkgcBack AS _UNSIGNED LONG, fkgcFace AS _UNSIGNED LONG, fkgcInk AS _UNSIGNED LONG
DIM SHARED fkgcMuted AS _UNSIGNED LONG, fkgcLine AS _UNSIGNED LONG, fkgcAccent AS _UNSIGNED LONG
DIM SHARED fkgcOnAccent AS _UNSIGNED LONG, fkgcGood AS _UNSIGNED LONG, fkgcSoft AS _UNSIGNED LONG
DIM SHARED fkgcBad AS _UNSIGNED LONG, fkgcWarn AS _UNSIGNED LONG

' widgets made of others; the item of the last widget that was taken out or moved; those
' that Tab comes to last; what lies over other widgets, in the last frame and in this one
DIM SHARED fkgGroupN AS LONG
DIM SHARED fkgGone AS LONG, fkgMovedA AS LONG, fkgMovedB AS LONG
DIM SHARED fkgLate AS LONG, fkgLaterN AS LONG, fkgLater(1 TO 100) AS LONG
DIM SHARED fkgOverN AS LONG, fkgOverNew AS LONG, fkgOverMine AS LONG, fkgOverBox(1 TO 8, 1 TO 8) AS LONG
' a field without a box, and the room left in it
DIM SHARED fkgNoBox AS LONG, fkgFieldLeft AS LONG
' popups: the ticks of a list, the days of a range, the open submenu; files that were dropped
DIM SHARED fkgPopTicks AS STRING, fkgCalA AS STRING, fkgCalB AS STRING, fkgCalStep AS LONG, fkgCalOn AS LONG
DIM SHARED fkgSubOf AS LONG, fkgSubHot AS LONG, fkgPickSub AS LONG, fkgMenuAsk AS LONG
DIM SHARED fkgDropOn AS LONG, fkgDrop AS STRING, fkgDropPlaces AS LONG, fkgDropNew AS LONG
DIM SHARED fkgdClear(1 TO 8) AS LONG

'-------------------------------------------------------------------------------
' The window
'-------------------------------------------------------------------------------

' Opens the window: its title and its size in pixels.
SUB Form (title AS STRING, w AS LONG, h AS LONG)
    IF fkgOpen = 0 THEN fkMakeCover
    fkgW = w: fkgH = h
    fkNewScreen
    _TITLE title
    IF fkgThemeSet = 0 THEN FormTheme "light"
    IF fkgFontSet = 0 THEN FormTextSize 16
    fkgOpen = -1
    fkgQuit = 0: fkgLeaving = 0
    fkgClock = TIMER(.001)
    fkgBusyAt = fkgNow
    fkgCursor = ""
END SUB

' Lets the user resize the window. FormWidth and FormHeight give its size now.
SUB FormResizable
    _RESIZE ON
END SUB

' The condition of the main loop, DO WHILE FormOpen: shows what the program has
' put in the window, waits for the next frame, reads the mouse and the keyboard
' and clears the window. 0 once the user has closed the window. Inside the loop,
' LINE, _PUTIMAGE and the other drawing statements draw on the window too.
FUNCTION FormOpen%
    ' a loop of DialogOpen that was left with EXIT DO
    DO WHILE fkgDlgN > 0: fkDialogLeft: LOOP
    IF fkgStarted THEN fkFinishFrame
    IF fkgQuit AND fkgStarted THEN
        fkgStarted = 0
        _DEST 0
        FormOpen% = 0
        EXIT FUNCTION
    END IF
    fkgStarted = -1
    fkStartFrame
    fkgKeepN = 0: fkgScrollSlot = 0: fkgOldN = 0
    fkgDock = 0: fkgDockX = 0: fkgFoot = fkgFootNew: fkgFootNew = 0
    fkFill 0, 0, fkgW, fkgH, fkgcBack
    ColumnAt fkU&(fkgPadN), fkU&(fkgPadN), fkgW - 2 * fkU&(fkgPadN)
    FormOpen% = -1
END FUNCTION

' Ends the loop of FormOpen, as the close button of the window does.
SUB FormClose
    fkgQuit = -1
END SUB

' -1 in the last frame: the user is closing the window. FormKeepOpen stops that.
'   IF FormClosing AND unsaved THEN
'       IF AskBox("Notes", "Close without saving?", "Close|Cancel") <> 1 THEN FormKeepOpen
'   END IF
FUNCTION FormClosing%
    FormClosing% = (fkgQuit <> 0)
END FUNCTION

' Keeps the window open after all. See FormClosing.
SUB FormKeepOpen
    fkgQuit = 0
END SUB

' Width of the window in pixels.
FUNCTION FormWidth&
    FormWidth& = fkgW
END FUNCTION

' Height of the window in pixels.
FUNCTION FormHeight&
    FormHeight& = fkgH
END FUNCTION

'-------------------------------------------------------------------------------
' Looks
'-------------------------------------------------------------------------------

' "light" (the default) or "dark": sets all the colours of the theme. accent is another
' colour for the main button and what is chosen:
'   FormTheme "dark", _RGB32(77, 208, 190)
' There are also "paper", "forest", "ocean", "rose", "night", "coal" and "contrast".
SUB FormTheme (name AS STRING, OPTIONAL accent AS _INTEGER64 = -4294967296)
    DIM was AS _UNSIGNED LONG
    was = fkgtColor(1)
    fkgThemeSet = -1
    ' the window, boxes, text, small text, lines, the main button, switches, errors, warnings
    SELECT CASE LCASE$(name)
        CASE "dark": fkColors "10152E 1B2244 ECF1FF 9BA6CC 3E4878 6DB9F2 86E858 F07878 F0B040"
        CASE "paper": fkColors "F4EEDF FCF8EE 3A2E1E 7A6A52 D8CBB0 9A4F1C 5C7A2A B03A2A B07A10"
        CASE "forest": fkColors "EAF1EA FFFFFF 16301F 55705E BCD0C0 1F7A46 3F9A3A C0392B B9770E"
        CASE "ocean": fkColors "E6F2F6 FFFFFF 0C2C3C 4B6B7A B6D2DD 007C9E 1E9A7A C8403C B87A10"
        CASE "rose": fkColors "FBEEF2 FFFFFF 3A1424 85606F E8C8D4 C2255C 2B8A3E C92A2A B8730C"
        CASE "night": fkColors "000000 121212 F2F2F2 A0A0A0 383838 8AB4F8 81C995 F28B82 FDD663"
        CASE "coal": fkColors "22262C 2D333B E6EAF0 9AA5B4 48515E F2A65A 7CC47F EF7A74 E8C04A"
        CASE "contrast": fkColors "FFFFFF FFFFFF 000000 202020 000000 0000C8 006400 B00000 7A4A00"
        CASE ELSE: fkColors "F0F3FA FFFFFF 161C40 5A6385 C4CCE0 1E5EBE 369226 C62828 B26A00"
    END SELECT
    ' no colour is that low, also not one that was kept in a LONG and is below 0
    IF accent > -4294967296 THEN fkgtColor(6) = accent
    IF fkgtColor(1) <> was THEN FormFade
    fkTheme
END SUB

SUB fkColors (list AS STRING)
    DIM i AS LONG
    FOR i = 1 TO 9
        fkgtColor(i) = fkParse~&("#" + MID$(list, i * 7 - 6, 6))
    NEXT
END SUB

' Changes one colour of the theme:
'   "back"   the window              "line"    borders and lines
'   "face"   boxes and buttons       "accent"  the main button, what is chosen
'   "ink"    text                    "good"    switches and progress bars
'   "muted"  labels and small text     "bad"     errors
'   "warn"   warnings
SUB FormSetColor (name AS STRING, ink AS _UNSIGNED LONG)
    DIM i AS LONG
    IF fkgThemeSet = 0 THEN FormTheme "light"
    i = fkColorIndex&(name)
    IF i THEN fkgtColor(i) = ink
    fkTheme
END SUB

' A colour of the theme, for the program's own drawing. Names as in FormSetColor.
FUNCTION FormColor~& (name AS STRING)
    DIM i AS LONG
    IF fkgThemeSet = 0 THEN FormTheme "light"
    i = fkColorIndex&(name)
    IF i = 0 THEN i = 3
    FormColor~& = fkgtColor(i)
END FUNCTION

' A measure of the theme in pixels at the 16-pixel text size; with FormTextSize it grows:
'   "round"    corners (5)                 "rows"     rows of lists and tables (28)
'   "height"   buttons and fields (34)     "padding"  space inside panels (16)
'   "gap"      space between widgets (10)
SUB FormSetSize (name AS STRING, px AS LONG)
    SELECT CASE LCASE$(name)
        CASE "round": fkgRoundN = fkClamp#(px, 0, 24)
        CASE "height": fkgHiN = fkClamp#(px, 20, 80)
        CASE "gap": fkgGapN = fkClamp#(px, 0, 60)
        CASE "rows": fkgRowsN = fkClamp#(px, 18, 80)
        CASE "padding": fkgPadN = fkClamp#(px, 0, 60)
    END SELECT
END SUB

' A measure of the theme, by the names of FormSetSize, or "text", the size of the text.
FUNCTION FormSize& (name AS STRING)
    SELECT CASE LCASE$(name)
        CASE "round": FormSize& = fkgRoundN
        CASE "height": FormSize& = fkgHiN
        CASE "gap": FormSize& = fkgGapN
        CASE "rows": FormSize& = fkgRowsN
        CASE "padding": FormSize& = fkgPadN
        CASE "text": FormSize& = fkgPx
    END SELECT
END FUNCTION

' How close things are: "compact", "normal" or "roomy". It sets the measures of
' FormSetSize, all but the corners.
SUB FormDensity (name AS STRING)
    fkgHiN = 34: fkgGapN = 10: fkgRowsN = 28: fkgPadN = 16
    IF LCASE$(name) = "compact" THEN fkgHiN = 28: fkgGapN = 6: fkgRowsN = 23: fkgPadN = 10
    IF LCASE$(name) = "roomy" THEN fkgHiN = 42: fkgGapN = 14: fkgRowsN = 36: fkgPadN = 22
END SUB

' The whole look as text, one thing in a line, for a file or for FormSetTheme: the
' colours, the measures and the styles of FormStyle and FormClass.
FUNCTION FormThemeText$
    DIM i AS LONG, t AS STRING, nl AS STRING, one AS STRING
    IF fkgThemeSet = 0 THEN FormTheme "light"
    IF fkgFontSet = 0 THEN FormTextSize 16
    nl = CHR$(10)
    t = "' a theme of formkit" + nl
    FOR i = 1 TO 9
        t = t + fkItem$("back|face|ink|muted|line|accent|good|bad|warn", i) + " " + fkHex$(fkgtColor(i)) + nl
    NEXT
    FOR i = 1 TO 6
        one = fkItem$("text|round|height|gap|rows|padding", i)
        t = t + one + STR$(FormSize&(one)) + nl
    NEXT
    FOR i = 1 TO fkgStyleN
        IF fkgStyleText(i) <> "" THEN t = t + "style " + fkgStyleOf(i) + fkgStyleText(i) + nl
    NEXT
    FormThemeText$ = t
END FUNCTION

' Takes the look from a text like that of FormThemeText$. What the text does not name stays;
' lines that say nothing known are left out. -1 when it had anything to take.
FUNCTION FormSetTheme% (text AS STRING)
    DIM p AS LONG, q AS LONG, k AS LONG, one AS STRING, word AS STRING, rest AS STRING, v AS LONG, was AS _UNSIGNED LONG, t AS STRING
    IF fkgThemeSet = 0 THEN FormTheme "light"
    was = fkgtColor(1)
    t = fkSwapChar$(text, CHR$(13), "") + CHR$(10): p = 1
    DO
        q = INSTR(p, t, CHR$(10))
        IF q = 0 THEN EXIT DO
        one = LTRIM$(RTRIM$(MID$(t, p, q - p))): p = q + 1
        k = INSTR(one, " ")
        IF k > 0 AND LEFT$(one, 1) <> "'" AND LEN(one) < 4000 THEN
            word = LCASE$(LEFT$(one, k - 1)): rest = LTRIM$(MID$(one, k + 1))
            IF fkColorIndex&(word) THEN
                IF fkIsColor%(rest) THEN fkgtColor(fkColorIndex&(word)) = fkParse~&(rest): FormSetTheme% = -1
            ELSEIF word = "style" THEN
                k = INSTR(rest, " ")
                IF k > 1 THEN
                    FormStyle LEFT$(rest, k - 1), ""
                    FormStyle LEFT$(rest, k - 1), LTRIM$(MID$(rest, k + 1)): FormSetTheme% = -1
                END IF
            ELSEIF INSTR("|text|round|height|gap|rows|padding|", "|" + word + "|") > 0 AND rest <> "" THEN
                IF INSTR("0123456789", LEFT$(rest, 1)) > 0 THEN
                    v = fkClamp#(VAL(rest), 0, 1000)
                    IF word = "text" THEN FormTextSize v ELSE FormSetSize word, v
                    FormSetTheme% = -1
                END IF
            END IF
        END IF
    LOOP
    IF fkgtColor(1) <> was THEN FormFade
    fkTheme
END FUNCTION

' Writes the look to a file; -1 when that was done.
FUNCTION FormSaveTheme% (file AS STRING)
    DIM f AS LONG, t AS STRING, e AS LONG, opened AS LONG
    t = FormThemeText$
    f = FREEFILE
    TRY
        OPEN file FOR OUTPUT AS #f
        opened = -1
        PRINT #f, t;
        CLOSE #f
        FormSaveTheme% = -1
    CATCH e
        IF opened THEN CLOSE #f
        FormSaveTheme% = 0
    END TRY
END FUNCTION

' Takes the look from a file of FormSaveTheme, or one you wrote; 0 when there is no such
' file or nothing in it is known.
FUNCTION FormLoadTheme% (file AS STRING)
    DIM f AS LONG, b AS STRING, e AS LONG, n AS LONG, opened AS LONG
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR BINARY ACCESS READ AS #f
        opened = -1
        n = LOF(f)
        IF n > 200000 THEN n = 200000
        b = SPACE$(n)
        GET #f, 1, b
        CLOSE #f
    CATCH e
        IF opened THEN CLOSE #f
        b = ""
    END TRY
    IF b <> "" THEN FormLoadTheme% = FormSetTheme%(b)
END FUNCTION

' Changes the look of every widget of a kind, or of all kinds with "*". kind is
' the name of its statement: "Button", "TextBox", "Label", "PanelAt". style is a
' list like CSS, without spaces inside an item:
'
'   FormStyle "Button", "fill:#FF8800 text:white round:17"
'
'   fill:     inside                      text:   text
'   border:   border line                 muted:  labels above boxes, small text
'   accent:   ticks, what is chosen       good:   switches and progress bars
'   round:    radius of the corners       font:   normal, bold, small or title, or a name
'   width:    height:                             of FormNewFont
'   size:     of the text                 leading: height of a line of text
'   padding:  space inside                margin: space around     gap: between what is inside
'   thick:    of the border line          corners: four of them, 8,8,0,0
'   shadow:   how far it reaches          opacity: 0 to 100
'   fill2:    fill becomes this colour    way:    down (the usual) or across, for that
'   icon:     its name                    iconsize: iconcolor: iconside: left or right
'   class:    the parts of a FormClass
'
' hover. press. focus. on. and off. before a name are for that state only:
' "hover.fill:#FFAA44 on.text:white off.opacity:40". Sizes are in pixels. kind may also be
' "#" and the name of a NextId: that one widget.
'
' A colour is #RRGGBB, #RGB, white, black, none or a name of FormSetColor. A
' second FormStyle for the same kind changes what it names; "" takes it all away.
SUB FormStyle (kind AS STRING, style AS STRING)
    DIM i AS LONG, k AS STRING, p AS LONG, q AS LONG, j AS LONG, word AS STRING, was AS STRING, rest AS STRING
    k = LCASE$(LTRIM$(RTRIM$(kind)))
    FOR i = 1 TO fkgStyleN
        IF fkgStyleOf(i) = k THEN EXIT FOR
    NEXT
    IF i > 256 THEN EXIT SUB
    IF i > fkgStyleN THEN fkgStyleN = i: fkgStyleOf(i) = k: fkgStyleText(i) = ""
    IF style = "" THEN fkgStyleText(i) = "": EXIT SUB
    ' each part takes the place of the one there was: a program may say it in every frame
    was = fkgStyleText(i): rest = style + " ": p = 1
    DO
        q = INSTR(p, rest, " ")
        IF q = 0 THEN EXIT DO
        word = MID$(rest, p, q - p): p = q + 1
        k = LCASE$(LEFT$(word, INSTR(word, ":")))
        IF k <> "" THEN
            j = INSTR(LCASE$(was), " " + k)
            IF j THEN was = LEFT$(was, j - 1) + MID$(was, INSTR(j + 1, was + " ", " "))
            was = was + " " + word
        END IF
    LOOP
    fkgStyleText(i) = was
END SUB

' FormStyle for the next widget only: NextStyle "fill:#C62828 text:white".
SUB NextStyle (style AS STRING)
    fkgNextStyle = fkgNextStyle + " " + style
END SUB

' A style with a name, for the word class: in other styles and for NextClass. A class may
' take the parts of others and change some:
'   FormClass "soft", "round:12 border:none shadow:4"
'   FormClass "danger", "class:soft fill:bad text:white"
SUB FormClass (name AS STRING, style AS STRING)
    FormStyle "." + name, style
END SUB

' The next widget takes these classes, the last one wins: NextClass "soft danger".
SUB NextClass (names AS STRING)
    DIM rest AS STRING, p AS LONG
    rest = LTRIM$(RTRIM$(names)) + " "
    DO
        p = INSTR(rest, " ")
        IF p = 0 THEN EXIT DO
        IF p > 1 THEN fkgNextStyle = fkgNextStyle + " class:" + LEFT$(rest, p - 1)
        rest = MID$(rest, p + 1)
    LOOP
END SUB

' A font of your own for font: in a style and for FormText. px is its size when the text
' is 16 pixels, and it grows with FormTextSize. file "" is the font of the rest, bold or not:
'   FormNewFont "huge", 40, "", -1
'   NextStyle "font:huge": Label "12:30"
SUB FormNewFont (name AS STRING, px AS LONG, OPTIONAL file AS STRING = "", OPTIONAL bold AS LONG = 0)
    DIM i AS LONG, w AS STRING
    IF fkgFontSet = 0 THEN FormTextSize 16
    w = LCASE$(LTRIM$(RTRIM$(name)))
    IF w = "" THEN EXIT SUB
    FOR i = 5 TO fkgFontN
        IF fkgfName(i) = w THEN
            IF fkgfWant(i) = px AND fkgfFile(i) = file AND fkgfHeavy(i) = (bold <> 0) THEN EXIT SUB
            fkForgetFont i
            fkgfWant(i) = px: fkgfFile(i) = file: fkgfHeavy(i) = (bold <> 0)
            EXIT SUB
        END IF
    NEXT
    i = fkFontOf&(w, file, px, (bold <> 0))
END SUB

' Size of the text in pixels, 10 to 48. Every widget grows and shrinks with it.
SUB FormTextSize (px AS LONG)
    DIM was AS LONG
    was = fkgPx
    fkgPx = px
    IF fkgPx < 10 THEN fkgPx = 10
    IF fkgPx > 48 THEN fkgPx = 48
    IF fkgPx = was AND fkgFontSet <> 0 THEN EXIT SUB
    IF fkgFontFile(1) = "" THEN fkFindFonts
    fkLoadFonts
END SUB

' Uses this TrueType font file instead of the one found on the computer, and
' another one for bold text if it is given. "builtin" is the 8x16 screen font
' (English only), the same on every computer.
SUB FormFont (file AS STRING, OPTIONAL boldFile AS STRING = "")
    fkgFontFile(1) = file
    fkgFontFile(2) = boldFile
    IF boldFile = "" THEN fkgFontFile(2) = file
    fkgThaiFile(1) = "": fkgThaiFile(2) = ""
    IF fkgPx = 0 THEN fkgPx = 16
    fkLoadFonts
END SUB

' The font for the letters that the others lack, Japanese, Chinese and Korean: one is looked
' for on the computer, and this names another one, such as "malgun.ttf" for Korean.
SUB FormSpareFont (file AS STRING)
    fkgEastFile = file
    IF fkgFontSet THEN fkLoadFonts
END SUB

' -1 when there is a font for all of text, after FormOpen: 0 for Japanese, Chinese and Korean
' letters on a computer that has none for them.
FUNCTION FormCanShow% (text AS STRING)
    DIM p AS LONG, img AS LONG
    FormCanShow% = -1
    p = 1
    DO WHILE p <= LEN(text)
        IF fkIsEast&(fkChar&(text, p)) THEN
            img = fkEastImg&(fkgBody)
            FormCanShow% = (fkgfEast(fkgBody) >= 32)
            EXIT FUNCTION
        END IF
        p = p + fkgCpLen
    LOOP
END FUNCTION

' Width in pixels of a line of text. style: "" (normal), "bold", "small" or "title".
FUNCTION FormTextWidth& (text AS STRING, OPTIONAL style AS STRING = "")
    FormTextWidth& = fkSpan&(text, fkStyle&(style), LEN(text))
END FUNCTION

' Draws a line of text with its middle at y. style as in FormTextWidth.
SUB FormText (x AS LONG, y AS LONG, text AS STRING, ink AS _UNSIGNED LONG, OPTIONAL style AS STRING = "")
    fkgMute = 0
    fkText x, y, text, fkStyle&(style), ink
END SUB

'-------------------------------------------------------------------------------
' Layout
'-------------------------------------------------------------------------------

' The next widgets go down from (x, y), at most w wide.
SUB ColumnAt (x AS LONG, y AS LONG, w AS LONG)
    DIM fresh AS fkLayoutType
    fkgLay = fresh
    fkgLay.x = x: fkgLay.y = y: fkgLay.w = w
    fkgLay.bottom = 0
END SUB

' A box with a title; the next widgets go down inside it. title may be "".
SUB PanelAt (title AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    DIM pad AS LONG
    fkLook "panelat"
    pad = fkPad&(fkgPadN)
    fkSkin x, y, w, h, fkgRound + fkU&(3), fkgcFace, fkgcLine
    IF title <> "" THEN
        fkText x + pad, y + pad + fkU&(6), fkFit$(title, fkgBold, w - 2 * pad), fkgBold, fkgcInk
        ColumnAt x + pad, y + pad + fkU&(28), w - 2 * pad
    ELSE
        ColumnAt x + pad, y + pad, w - 2 * pad
    END IF
    fkgLay.bottom = y + h - pad
    IF fkgGapIn >= 0 THEN fkgLay.gap = fkgGapIn + 1
END SUB

' The next count widgets share one row, all the same width.
SUB RowOf (count AS LONG)
    DIM i AS LONG, n AS LONG, gap AS LONG, room AS LONG
    fkCloseRow
    n = count
    IF n < 1 THEN n = 1
    IF n > 32 THEN n = 32
    gap = fkGap&
    room = fkgLay.w - gap * (n - 1)
    FOR i = 1 TO n
        fkgRowW(i) = (room * i) \ n - (room * (i - 1)) \ n
    NEXT
    fkgLay.rowN = n: fkgLay.rowI = 0: fkgLay.rowX = fkgLay.x: fkgLay.rowH = 0
END SUB

' A row of widgets of these widths: RowWidths "120 * 80" is three widgets,
' and the one marked * takes the room that is left (several * share it). 2* takes twice
' as much, *100-300 stays between 100 and 300 pixels, and 25% is a part of the whole.
SUB RowWidths (widths AS STRING)
    DIM rest AS STRING, word AS STRING, p AS LONG, n AS LONG, used AS LONG, stars AS LONG, i AS LONG, room AS LONG, was AS LONG, again AS LONG
    DIM share(1 TO 32) AS LONG, least(1 TO 32) AS LONG, most(1 TO 32) AS LONG
    fkCloseRow
    rest = LTRIM$(RTRIM$(widths))
    DO WHILE rest <> "" AND n < 32
        p = INSTR(rest, " ")
        IF p = 0 THEN p = LEN(rest) + 1
        word = LEFT$(rest, p - 1)
        rest = LTRIM$(MID$(rest, p + 1))
        n = n + 1
        p = INSTR(word, "*")
        IF p THEN
            share(n) = 1
            IF p > 1 THEN share(n) = fkClamp#(VAL(word), 1, 1000)
            least(n) = VAL(MID$(word, p + 1)): most(n) = 1000000
            p = INSTR(word, "-")
            IF p THEN most(n) = VAL(MID$(word, p + 1))
        ELSEIF RIGHT$(word, 1) = "%" THEN
            fkgRowW(n) = fkgLay.w * VAL(word) / 100
        ELSE
            fkgRowW(n) = VAL(word)
        END IF
    LOOP
    IF n = 0 THEN EXIT SUB
    ' one that would be too narrow or too wide gets its limit, and the others share again
    DO
        again = 0: used = 0: stars = 0
        FOR i = 1 TO n
            IF share(i) THEN stars = stars + share(i) ELSE used = used + fkgRowW(i)
        NEXT
        IF stars = 0 THEN EXIT DO
        room = fkgLay.w - used - fkGap& * (n - 1)
        IF room < stars THEN room = stars
        p = 0: was = 0
        FOR i = 1 TO n
            IF share(i) THEN
                p = p + share(i)
                fkgRowW(i) = INT(CDBL(room) * p / stars) - was
                was = was + fkgRowW(i)
            END IF
        NEXT
        FOR i = 1 TO n
            IF share(i) THEN
                IF fkgRowW(i) < least(i) THEN fkgRowW(i) = least(i): share(i) = 0: again = -1: EXIT FOR
                IF fkgRowW(i) > most(i) THEN fkgRowW(i) = most(i): share(i) = 0: again = -1: EXIT FOR
            END IF
        NEXT
    LOOP WHILE again
    used = fkGap& * (n - 1)
    FOR i = 1 TO n: used = used + fkgRowW(i): NEXT
    fkgLay.rowN = n: fkgLay.rowI = 0: fkgLay.rowX = fkgLay.x: fkgLay.rowH = 0
    IF used < fkgLay.w THEN fkgLay.rowX = fkgLay.x + (fkgLay.w - used) * fkgLay.side \ 2
END SUB

' The next widget of a grid covers cols cells beside each other, and rows below each other
' when the grid has a height.
SUB NextSpan (cols AS LONG, OPTIONAL rows AS LONG = 1)
    fkgSpanW = cols: fkgSpanH = rows
END SUB

' Ends a FlowRow.
SUB fkFlowEnd
    IF fkgLay.flow <> 0 AND fkgLay.flowH > 0 THEN fkgLay.y = fkgLay.y + fkgLay.flowH + fkGap&
    fkgLay.flow = 0: fkgLay.flowH = 0
END SUB

' The next widget goes to the right of the last one instead of below it.
SUB SameLine (OPTIONAL gap AS LONG = -1)
    fkgLay.sameLine = -1
    fkgLay.sameGap = gap
    IF gap < 0 THEN fkgLay.sameGap = fkGap&
END SUB

' Leaves px pixels free before the next widget.
SUB SkipDown (px AS LONG)
    fkCloseRow
    IF fkgLay.flow THEN fkFlowEnd: fkgLay.flow = -1: fkgLay.flowX = fkgLay.x
    fkgLay.y = fkgLay.y + px
END SUB

' A thin line across the column.
SUB DividerLine
    fkCloseRow
    fkTheme
    fkFill fkgLay.x, fkgLay.y + fkU&(2), fkgLay.w, 1, fkgcLine
    fkgLay.y = fkgLay.y + fkU&(5) + fkGap&
END SUB

' A box with a title that takes its place in the column or the row, h high; h = 0
' goes down to the foot of the window. The next widgets go inside it, until
' PanelEnd.
'   RowOf 2
'   PanelBox "Left", 200
'       Label "in the left one"
'   PanelEnd
'   PanelBox "Right", 200
'       Label "in the right one"
'   PanelEnd
SUB PanelBox (title AS STRING, OPTIONAL h AS LONG = 0)
    DIM high AS LONG
    high = h
    IF high <= 0 THEN high = SpaceBelow&
    IF high < fkU&(40) THEN high = fkU&(40)
    fkPlain "panelat", 0, high
    fkgNextStyle = fkgLastStyle: fkgNextId = fkgLastId
    fkPush
    PanelAt title, fkgX, fkgY, fkgWw, fkgHh
    fkgNext = fkgNoNext: fkgNextId = ""
    fkgLay.lastX = fkgX: fkgLay.lastY = fkgY: fkgLay.lastW = fkgWw: fkgLay.lastH = fkgHh
END SUB

' Ends a PanelBox: the next widget goes below or beside it.
SUB PanelEnd
    fkPop
END SUB

' A part of the column that scrolls, h high (0: down to the foot of the window).
' Anything may be in it, until ScrollEnd.
SUB ScrollBox (OPTIONAL h AS LONG = 0)
    DIM high AS LONG, s AS LONG, gap AS LONG
    gap = fkgLay.gap: high = h
    IF high <= 0 THEN high = SpaceBelow&
    IF high < fkU&(40) THEN high = fkU&(40)
    s = fkSlot&(fkgScope + "scrollbox:" + fkgNextId)
    fkPlain "scrollbox", 0, high
    fkPush
    fkgScrollSlot = s: fkgScrollX = fkgX: fkgScrollY = fkgY: fkgScrollW = fkgWw: fkgScrollH = fkgHh
    fkClip fkgX, fkgY, fkgWw, fkgHh
    ColumnAt fkgX, fkgY - fkgsScroll(s), fkgWw - fkU&(14)
    fkgLay.gap = gap
END SUB

' Ends a ScrollBox.
SUB ScrollEnd
    DIM s AS LONG, total AS LONG, bx AS LONG
    s = fkgScrollSlot
    IF s = 0 THEN EXIT SUB
    fkCloseRow
    total = fkgLay.y + fkgsScroll(s) - fkgScrollY - fkGap&
    fkTheme
    fkgS = s: fkgOff = 0: fkgX = fkgScrollX: fkgY = fkgScrollY: fkgWw = fkgScrollW: fkgHh = fkgScrollH
    fkgHover = (fkInside&(fkgX, fkgY, fkgWw, fkgHh) AND fkgPopup = 0 AND (fkgActive = 0 OR fkgActive = s))
    bx = fkgX + fkgWw - fkU&(7)
    IF fkgPress AND fkgHover AND fkgMx >= bx - fkU&(3) THEN fkgActive = s: fkgPart = 0
    fkgsScroll(s) = fkScrollBar&(bx, fkgY, fkU&(6), fkgHh, total, fkgHh, fkgsScroll(s), fkU&(60), fkgY, fkgHh)
    fkPop
END SUB

' A title to click that shows or hides what follows: more = ExpandBox("More", more).
FUNCTION ExpandBox& (text AS STRING, value AS LONG)
    DIM now AS LONG, mark AS STRING
    fkWidget "expandbox", text, 0, fkHi&, -1
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    IF fkgHover THEN fkRound fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkMix~&(fkgcBack, fkgcInk, .06)
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    mark = "right"
    IF now THEN mark = "down"
    fkIcon mark, fkgX + fkU&(4), fkgY + fkgHh \ 2, 0, fkgcMuted
    fkText fkgX + fkU&(28), fkgY + fkgHh \ 2, fkFit$(text, fkgBold, fkgWw - fkU&(32)), fkgBold, fkInk~&
    IF fkgHit THEN FormFade
    ExpandBox& = now
END FUNCTION

' A bar to drag between two parts of the window. The value is its x:
'   leftW = SplitBar(leftW, 40, 400, 120, 500)
' is a bar from y = 40, 400 high, that stays between 120 and 500.
FUNCTION SplitBar& (value AS LONG, y AS LONG, h AS LONG, low AS LONG, high AS LONG)
    DIM now AS LONG, ink AS _UNSIGNED LONG
    now = fkClamp#(value, low, high)
    NextAt now - fkU&(4), y, fkU&(9), h
    fkWidget "splitbar", "", 0, h, 0
    IF fkgPress AND fkgHover THEN fkgGrab = fkgMx - now
    IF fkgActive = fkgS AND fkgDown <> 0 THEN now = fkClamp#(fkgMx - fkgGrab, low, high)
    IF now <> value THEN fkgChanged = -1
    ink = fkgcLine
    IF fkgHover OR fkgActive = fkgS THEN ink = fkgcAccent: fkCursor "HORIZONTAL"
    fkFill now - 1, y, 2, h, ink
    SplitBar& = now
END FUNCTION

' Height that is free from here to the foot of the panel or the window:
'   NextHeight SpaceBelow
FUNCTION SpaceBelow&
    DIM h AS LONG, y AS LONG
    h = fkgLay.bottom
    IF h = 0 THEN h = fkgH - fkgFoot - fkU&(fkgPadN)
    y = fkgLay.y
    h = h - y
    IF h < fkU&(20) THEN h = fkU&(20)
    SpaceBelow& = h
END FUNCTION

' Puts the next widget at (x, y); w and h may be left out. The column goes on as
' if the widget were not there.
SUB NextAt (x AS LONG, y AS LONG, OPTIONAL w AS LONG = 0, OPTIONAL h AS LONG = 0)
    fkgNext.at = -1
    fkgNext.x = x: fkgNext.y = y
    IF w > 0 THEN fkgNext.w = w
    IF h > 0 THEN fkgNext.h = h
END SUB

' Width of the next widget.
SUB NextWidth (w AS LONG)
    fkgNext.w = w
END SUB

' Height of the next text area, list, table or image.
SUB NextHeight (h AS LONG)
    fkgNext.h = h
END SUB

' Grey, and deaf to mouse and keyboard, when flag is not 0.
SUB NextDisabled (OPTIONAL flag AS LONG = -1)
    fkgNext.dis = flag
END SUB

' Grey text shown while the next text box is empty.
SUB NextHint (text AS STRING)
    fkgNextHint = text
END SUB

' Help shown when the mouse rests on the next widget.
SUB NextTip (text AS STRING)
    fkgNextTip = text
END SUB

' The next text box shows dots instead of its text, and does not copy it.
SUB NextPassword
    fkgNext.password = -1
END SUB

' The text of the next text box or text area can be selected and copied, not changed.
SUB NextReadOnly
    fkgNext.readOnly = -1
END SUB

' The next text box takes at most count characters.
SUB NextMaxLen (count AS LONG)
    fkgNext.maxLen = count
END SUB

' "left", "center" or "right", for the next label, heading, note or paragraph.
SUB NextAlign (align AS STRING)
    fkgNext.align = 0
    IF LCASE$(align) = "center" THEN fkgNext.align = 1
    IF LCASE$(align) = "right" THEN fkgNext.align = 2
END SUB

' Text colour of the next label, heading, note or paragraph.
SUB NextColor (ink AS _UNSIGNED LONG)
    fkgNext.ink = ink
    fkgNext.hasInk = -1
END SUB

' What a check of the next field found: state is "error", "warning" or "ok", which colours
' it, and text is a message under it. With state "" the text is only a help.
'   IF INSTR(mail$, "@") = 0 THEN NextState "error", "This is not an address."
'   mail$ = TextBox("Mail", mail$)
SUB NextState (state AS STRING, OPTIONAL text AS STRING = "")
    fkgNextState = LCASE$(state): fkgNextNote = text
END SUB

' The next text area is as high as its text, up to lines lines; then it scrolls.
SUB NextGrow (OPTIONAL lines AS LONG = 12)
    fkgNextGrow = lines
END SUB

' The next widget works as always but draws nothing: draw it yourself after it, where
' WidgetX and the others say, with IsHovered, IsPressed, IsFocused and WidgetColor.
SUB NextBare
    fkgNextBare = -1
END SUB

' A name of its own for the next widget. Needed only for widgets with the same
' label that come and go, so each one keeps its cursor and scroll position, and for
' one whose label changes: that would be another widget, without the keyboard.
SUB NextId (id AS STRING)
    fkgNextId = id
END SUB

' Left edge of the last widget.
FUNCTION WidgetX&
    WidgetX& = fkgLay.lastX
END FUNCTION

' Top edge of the last widget.
FUNCTION WidgetY&
    WidgetY& = fkgLay.lastY
END FUNCTION

' Width of the last widget.
FUNCTION WidgetWidth&
    WidgetWidth& = fkgLay.lastW
END FUNCTION

' Height of the last widget.
FUNCTION WidgetHeight&
    WidgetHeight& = fkgLay.lastH
END FUNCTION

'-------------------------------------------------------------------------------
' What happened to the last widget
'-------------------------------------------------------------------------------

' -1 when the user changed the value of the last widget in this frame.
FUNCTION IsChanged%
    IsChanged% = (fkgChanged <> 0)
END FUNCTION

' -1 when the user pressed Enter in the last text box or number box, or pressed
' Enter on or double-clicked a row of the last list or table.
FUNCTION IsEntered%
    IsEntered% = (fkgSubmitted <> 0)
END FUNCTION

' -1 while the mouse is over the last widget.
FUNCTION IsHovered%
    IsHovered% = (fkgHover <> 0)
END FUNCTION

' The column of the last table whose header was clicked in this frame, from 1; or 0.
FUNCTION HeaderClicked&
    HeaderClicked& = fkgHeader
END FUNCTION

' Gives the keyboard to the last widget.
SUB SetFocus
    IF fkgS > 0 THEN fkgFocus = fkgS: fkgCaretAt = fkgNow
END SUB

' -1 when this key was pressed in this frame and no widget has used it. key as in
' menus: "Ctrl+S", "F5", "Ctrl+Shift+N", "Esc", "Enter", "Del".
FUNCTION FormKey% (keys AS STRING)
    DIM name AS STRING
    name = UCASE$(keys)
    ' the keys without Ctrl or Alt belong to a list or a menu that is open
    IF fkgPopup <> 0 AND INSTR(name, "CTRL+") = 0 AND INSTR(name, "ALT+") = 0 THEN
        IF LEFT$(name, 1) <> "F" OR LEN(name) = 1 THEN EXIT FUNCTION
    END IF
    FormKey% = fkShortcut&(keys)
END FUNCTION

'-------------------------------------------------------------------------------
' Text
'-------------------------------------------------------------------------------

' One line of text.
SUB Label (text AS STRING)
    fkTextLine "label", text, fkgPlainFont, 24
END SUB

' A title: large text.
SUB Heading (text AS STRING)
    fkTextLine "heading", text, fkgTitle, 36
END SUB

' Small grey text.
SUB SmallText (text AS STRING)
    fkTextLine "smalltext", text, fkgSmall, 18
END SUB

' Text of any length, broken into lines that fit the width.
SUB Paragraph (text AS STRING)
    DIM w AS LONG, i AS LONG, lh AS LONG, x AS LONG, ink AS _UNSIGNED LONG, part AS STRING
    w = fkgNext.w
    IF w = 0 THEN w = fkFlowWidth&
    IF fkgStyleN > 0 OR fkgNextStyle <> "" THEN part = fkgNextStyle: fkLook "paragraph": fkgNextStyle = part
    lh = fkLine&
    fkWrap text, fkgBody, w
    fkPlain "paragraph", w, fkgLineN * lh
    ink = fkgcInk
    IF fkgCur.hasInk THEN ink = fkgCur.ink
    FOR i = 1 TO fkgLineN
        part = MID$(text, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i))
        x = fkgX
        IF fkgCur.align THEN x = x + (fkgWw - fkSpan&(part, fkgBody, LEN(part))) * fkgCur.align \ 2
        fkText x, fkgY + (i - 1) * lh + lh \ 2, part, fkgBody, ink
    NEXT
END SUB

' An image (a handle from _LOADIMAGE or _NEWIMAGE), fitted into the width and
' into NextHeight if that is given.
SUB PictureBox (image AS LONG)
    DIM w AS LONG, h AS LONG, room AS LONG
    IF image >= -1 THEN EXIT SUB
    w = _WIDTH(image): h = _HEIGHT(image)
    room = fkgNext.w
    IF room = 0 THEN
        room = fkFlowWidth&
        IF room > w THEN room = w
    END IF
    h = CLNG(h * (room / w)): w = room
    IF fkgNext.h > 0 AND h > fkgNext.h THEN w = CLNG(w * (fkgNext.h / h)): h = fkgNext.h
    fkgNext.w = w: fkgNext.h = h
    fkPlain "picturebox", w, h
    fkPicture image, 0, _WIDTH(image), _HEIGHT(image), w, h
END SUB

' Puts the part of an image from x, sw by sh, at the place of the widget, w by h, cut off
' where a scroll box ends.
SUB fkPicture (image AS LONG, x AS LONG, sw AS LONG, sh AS LONG, w AS LONG, h AS LONG)
    DIM img AS LONG
    IF w < 1 OR h < 1 OR fkgMute <> 0 THEN EXIT SUB
    IF w = sw AND h = sh THEN fkPiece image, x, 0, w, h, fkgX, fkgY: EXIT SUB
    IF fkgX >= fkgClipX1 AND fkgY >= fkgClipY1 AND fkgX + w - 1 <= fkgClipX2 AND fkgY + h - 1 <= fkgClipY2 THEN
        _PUTIMAGE (fkgX, fkgY)-(fkgX + w - 1, fkgY + h - 1), image, _DEST, (x, 0)-(x + sw - 1, sh - 1)
        EXIT SUB
    END IF
    ' at its size first: parts of a source pixel cannot be asked for
    img = _NEWIMAGE(w, h, 32)
    _DONTBLEND img
    _PUTIMAGE (0, 0)-(w - 1, h - 1), image, img, (x, 0)-(x + sw - 1, sh - 1)
    _BLEND img
    fkPiece img, 0, 0, w, h, fkgX, fkgY
    _FREEIMAGE img
END SUB

' A bar filled from 0 to 1.
SUB ProgressBar (part AS DOUBLE)
    DIM p AS DOUBLE, h AS LONG, w AS LONG, x AS LONG, a AS DOUBLE, id AS STRING
    p = part: id = fkgNextId
    IF p < 0 THEN p = 0
    IF p > 1 THEN p = 1
    fkPlain "progressbar", 0, fkU&(16)
    h = fkU&(8)
    fkRound fkgX, fkgY + (fkgHh - h) \ 2, fkgWw, h, h \ 2, fkMix~&(fkgcLine, fkgcFace, .25)
    IF part < 0 THEN
        ' nobody knows how long: a piece that runs along the bar
        a = fkgNow - INT(fkgNow / 1.4) * 1.4: a = a / 1.4 * 1.3 - .3
        fkgBusyAt = fkgNow
        w = CLNG(fkgWw * .3): x = fkgX + CLNG(fkgWw * a)
        IF x < fkgX THEN w = w - (fkgX - x): x = fkgX
        IF x + w > fkgX + fkgWw THEN w = fkgX + fkgWw - x
        IF w > 0 THEN fkRound x, fkgY + (fkgHh - h) \ 2, w, h, h \ 2, fkgcAccent
        EXIT SUB
    END IF
    fkgS = fkSlot&(fkgScope + "progressbar:" + id): fkgIsNew = fkgFresh
    w = CLNG(fkgWw * fkEase!(2, p, .3))
    fkgS = 0
    IF w > 0 THEN
        IF w < h THEN w = h
        fkRound fkgX, fkgY + (fkgHh - h) \ 2, w, h, h \ 2, fkgcGood
    END IF
END SUB

'-------------------------------------------------------------------------------
' Buttons and choices
'-------------------------------------------------------------------------------

' A button; -1 in the frame it is clicked (or Space or Enter is pressed on it).
FUNCTION Button% (text AS STRING)
    Button% = fkAnyButton%(text, 0)
END FUNCTION

' A button in the accent colour, for the main action of a window.
FUNCTION PrimaryButton% (text AS STRING)
    PrimaryButton% = fkAnyButton%(text, -1)
END FUNCTION

' A box to tick: done = CheckBox("Done", done). The value is 0 or -1.
FUNCTION CheckBox& (text AS STRING, value AS LONG)
    DIM now AS LONG, b AS LONG, by AS LONG, r AS LONG
    b = fkU&(19)
    fkWidget "checkbox", text, b + fkU&(9) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    by = fkgY + (fkgHh - b) \ 2: r = fkU&(4)
    IF fkgRound < r THEN r = fkgRound
    fkTick fkgX, by, b, r, fkEase!(2, ABS(now), .16)
    fkRing fkgX, by, b, b, r
    fkText fkgX + b + fkU&(9), fkgY + fkgHh \ 2, fkFit$(text, fkgBody, fkgWw - b - fkU&(9)), fkgBody, fkInk~&
    CheckBox& = now
END FUNCTION

' An on/off switch. The value is 0 or -1.
FUNCTION SwitchBox& (text AS STRING, value AS LONG)
    DIM now AS LONG, w AS LONG, h AS LONG, y AS LONG, k AS LONG, x AS LONG, ink AS _UNSIGNED LONG, part AS SINGLE
    w = fkU&(38): h = fkU&(21)
    fkWidget "switchbox", text, w + fkU&(10) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    y = fkgY + (fkgHh - h) \ 2: k = h - 2 * fkU&(3)
    part = fkEase!(2, ABS(now), .22)
    ink = fkMix~&(fkMix~&(fkgcMuted, fkgcFace, .3), fkgcGood, part)
    x = fkgX + fkU&(3) + CLNG((w - k - 2 * fkU&(3)) * part)
    fkRound fkgX, y, w, h, h \ 2, fkShade~&(ink)
    fkRound x, y + fkU&(3), k, k, k \ 2, fkgcFace
    fkRing fkgX, y, w, h, h \ 2
    fkText fkgX + w + fkU&(10), fkgY + fkgHh \ 2, fkFit$(text, fkgBody, fkgWw - w - fkU&(10)), fkgBody, fkInk~&
    SwitchBox& = now
END FUNCTION

' One choice of several: give every choice its own number in mine.
'   size = RadioButton("Small", size, 1)
'   size = RadioButton("Large", size, 2)
FUNCTION RadioButton& (text AS STRING, value AS LONG, mine AS LONG)
    DIM now AS LONG, b AS LONG, by AS LONG, d AS LONG, part AS SINGLE
    b = fkU&(19)
    fkWidget "radiobutton", text, b + fkU&(9) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = value
    IF fkgHit AND value <> mine THEN now = mine: fkgChanged = -1
    by = fkgY + (fkgHh - b) \ 2
    part = fkEase!(2, ABS(now = mine), .16)
    IF part < 1 THEN fkBox fkgX, by, b, b, b \ 2, fkgcFace, fkEdge~&
    IF part > 0 THEN
        d = CLNG(b * part)
        IF (b - d) MOD 2 THEN d = d + 1
        fkRound fkgX + (b - d) \ 2, by + (b - d) \ 2, d, d, d \ 2, fkShade~&(fkgcAccent)
        d = fkU&(7) * part
        IF (b - d) MOD 2 THEN d = d + 1
        fkRound fkgX + (b - d) \ 2, by + (b - d) \ 2, d, d, d \ 2, fkgcOnAccent
    END IF
    fkRing fkgX, by, b, b, b \ 2
    fkText fkgX + b + fkU&(9), fkgY + fkgHh \ 2, fkFit$(text, fkgBody, fkgWw - b - fkU&(9)), fkgBody, fkInk~&
    RadioButton& = now
END FUNCTION

' A handle to drag between low and high, in steps.
FUNCTION SliderBar# (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM now AS DOUBLE, old AS DOUBLE, part AS DOUBLE, lab AS LONG, k AS LONG, ty AS LONG, tw AS LONG, kx AS LONG, show AS STRING
    lab = fkU&(22)
    fkWidget "sliderbar", text, 0, lab + fkU&(22), -1
    old = fkClamp#(value, low, high)
    now = old
    k = fkU&(18): tw = fkgWw - k
    IF fkgActive = fkgS AND fkgDown AND tw > 0 THEN
        part = (fkgMx - fkgX - k \ 2) / tw
        IF part < 0 THEN part = 0
        IF part > 1 THEN part = 1
        now = low + part * (high - low)
        IF stepBy > 0 THEN now = low + stepBy * INT((now - low) / stepBy + .5)
    END IF
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) OR fkTakeKey%(20480, 0) THEN now = now - stepBy
        IF fkTakeKey%(19712, 0) OR fkTakeKey%(18432, 0) THEN now = now + stepBy
        IF fkTakeKey%(18176, 0) THEN now = low
        IF fkTakeKey%(20224, 0) THEN now = high
    END IF
    now = fkClamp#(now, low, high)
    IF now <> old THEN fkgChanged = -1
    show = fkNumber$(now, stepBy)
    fkText fkgX + fkgWw - fkSpan&(show, fkgSmall, LEN(show)), fkgY + lab \ 2 - fkU&(2), show, fkgSmall, fkInk~&
    fkText fkgX, fkgY + lab \ 2 - fkU&(2), fkFit$(text, fkgSmall, fkgWw - fkSpan&(show, fkgSmall, LEN(show)) - 8), fkgSmall, fkgcMuted
    part = 0
    IF high > low THEN part = (now - low) / (high - low)
    ' a drag is followed at once, a key or another value softly
    IF fkgActive = fkgS THEN fkgIsNew = -1
    part = fkEase!(2, part, .14)
    kx = fkgX + CLNG(tw * part)
    ty = fkgY + lab + (fkgHh - lab) \ 2
    fkRound fkgX, ty - fkU&(2), fkgWw, fkU&(4), fkU&(2), fkMix~&(fkgcLine, fkgcFace, .1)
    fkRound fkgX, ty - fkU&(2), kx - fkgX + k \ 2, fkU&(4), fkU&(2), fkShade~&(fkgcAccent)
    fkRound kx, ty - k \ 2, k, k, k \ 2, fkShade~&(fkgcAccent)
    fkRound kx + fkU&(5), ty - k \ 2 + fkU&(5), k - 2 * fkU&(5), k - 2 * fkU&(5), (k - 2 * fkU&(5)) \ 2, fkgcOnAccent
    fkRing kx, ty - k \ 2, k, k, k \ 2
    SliderBar# = now
END FUNCTION

' Tabs: names separated by "|". The value is the number of the open tab, from 1.
FUNCTION TabBar& (names AS STRING, value AS LONG)
    DIM now AS LONG, n AS LONG, i AS LONG, x AS LONG, w AS LONG, one AS STRING, hot AS LONG, ink AS _UNSIGNED LONG
    n = fkCount&(names)
    fkWidget "tabbar", names, fkFlowWidth&, fkU&(36), -1
    now = value
    IF now < 1 THEN now = 1
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) AND now > 1 THEN now = now - 1: fkgChanged = -1
        IF fkTakeKey%(19712, 0) AND now < n THEN now = now + 1: fkgChanged = -1
    END IF
    fkFill fkgX, fkgY + fkgHh - 1, fkgWw, 1, fkgcLine
    x = fkgX
    FOR i = 1 TO n
        one = fkItem$(names, i)
        w = fkSpan&(one, fkgBody, LEN(one)) + 2 * fkU&(14)
        hot = fkgHover AND fkgMx >= x AND fkgMx < x + w
        IF hot AND fkgPress AND now <> i THEN now = i: fkgChanged = -1
        IF hot AND now <> i THEN fkRound x, fkgY + fkU&(2), w, fkgHh - fkU&(6), fkU&(5), fkMix~&(fkgcBack, fkgcInk, .07)
        x = x + w
    NEXT
    x = fkgX
    FOR i = 1 TO n
        one = fkItem$(names, i)
        w = fkSpan&(one, fkgBody, LEN(one)) + 2 * fkU&(14)
        ink = fkgcMuted
        IF now = i THEN
            ink = fkInk~&
            fkFill fkgX + CLNG(fkEase!(2, x - fkgX, .22)), fkgY + fkgHh - fkU&(3), CLNG(fkEase!(3, w, .22)), fkU&(3), fkgcAccent
            fkRing x + fkU&(3), fkgY + fkU&(4), w - fkU&(6), fkgHh - fkU&(11), fkU&(4)
        END IF
        fkText x + fkU&(14), fkgY + fkgHh \ 2 - fkU&(1), one, fkgBody, ink
        x = x + w
    NEXT
    fkgHit = 0
    IF fkgChanged THEN FormFade
    TabBar& = now
END FUNCTION

' A field that opens a list: items separated by "|". The value is the number of
' the chosen item, from 1, or 0 for none.
FUNCTION ComboBox& (text AS STRING, items AS STRING, value AS LONG)
    DIM now AS LONG, lab AS LONG, n AS LONG, fy AS LONG, fh AS LONG, cx AS LONG, cy AS LONG, show AS STRING, ink AS _UNSIGNED LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "combobox", text, 0, lab + fkHi&, -1
    n = fkCount&(items)
    now = value
    IF now < 0 OR now > n THEN now = 0
    fy = fkgY + lab: fh = fkgHh - lab
    IF fkgPickSlot = fkgS THEN
        ' the list may have changed since it was opened: what was chosen is looked for in it
        IF fkgPick > 0 AND items <> fkgPopItems THEN
            show = fkItem$(fkgPopItems, fkgPick)
            FOR fkgPick = n TO 1 STEP -1
                IF fkItem$(items, fkgPick) = show THEN EXIT FOR
            NEXT
        END IF
        IF fkgPick > 0 AND fkgPick <> now THEN now = fkgPick: fkgChanged = -1
        fkgPickSlot = 0
    END IF
    IF fkgFocused AND fkgPopup = 0 THEN
        IF fkTakeKey%(18432, 0) AND now > 1 THEN now = now - 1: fkgChanged = -1
        IF fkTakeKey%(20480, 0) AND now < n THEN now = now + 1: fkgChanged = -1
    END IF
    IF fkgHit AND n > 0 THEN fkOpenPopup 1, items, fkgX, fy + fh + fkU&(3), fkgWw, now: fkgPopAt = fy
    fkFieldLabel text
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    show = fkItem$(items, now): ink = fkInk~&
    IF now = 0 THEN show = fkgCurHint: ink = fkgcMuted
    fkText fkgX + fkU&(11), fy + fh \ 2, fkFit$(show, fkgBody, fkgWw - fkU&(40)), fkgBody, ink
    cx = fkgX + fkgWw - fkU&(17): cy = fy + fh \ 2
    fkStroke cx - fkU&(4), cy - fkU&(2), cx, cy + fkU&(2), fkgPx / 18, fkgcMuted
    fkStroke cx, cy + fkU&(2), cx + fkU&(4), cy - fkU&(2), fkgPx / 18, fkgcMuted
    ComboBox& = now
END FUNCTION

' Text to click, like a link on a page; -1 when it is clicked.
FUNCTION LinkText% (text AS STRING)
    DIM w AS LONG, ink AS _UNSIGNED LONG
    w = fkSpan&(text, fkgBody, LEN(text))
    fkWidget "linktext", text, w, fkU&(24), -1
    ink = fkShade~&(fkgcAccent)
    IF w > fkgWw THEN w = fkgWw
    fkText fkgX, fkgY + fkgHh \ 2, fkFit$(text, fkgBody, fkgWw), fkgBody, ink
    IF fkgHover THEN fkFill fkgX, fkgY + fkgHh \ 2 + fkU&(9), w, 1, ink: fkCursor "LINK"
    fkRing fkgX, fkgY, w, fkgHh, fkgRound
    LinkText% = (fkgHit <> 0)
END FUNCTION

' A date, chosen from a calendar that opens: day$ = DateBox("Date", day$). The value
' is "2026-12-31" or ""; the form of DATE$ is understood too.
FUNCTION DateBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, show AS STRING, ink AS _UNSIGNED LONG, y AS LONG, m AS LONG, d AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "datebox", text, 0, lab + fkHi&, -1
    fy = fkgY + lab: fh = fkgHh - lab
    now = fkDate$(value)
    IF fkgPickSlot = fkgS THEN
        IF fkgPickText <> now THEN now = fkgPickText: fkgChanged = -1
        fkgPickSlot = 0
    END IF
    IF fkgHit THEN
        show = now
        IF show = "" THEN show = fkDate$(DATE$)
        fkOpenPopup 3, show, fkgX, fy + fh + fkU&(3), fkU&(266), 0
        fkgPopAt = fy: fkgPickText = show
        fkgsScroll(fkgS) = VAL(LEFT$(show, 4)) * 12 + VAL(MID$(show, 6, 2)) - 1
    END IF
    fkFieldLabel text
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    ink = fkInk~&
    IF now = "" THEN
        show = fkgCurHint: ink = fkgcMuted
    ELSE
        y = VAL(LEFT$(now, 4)): m = VAL(MID$(now, 6, 2)): d = VAL(MID$(now, 9, 2))
        show = LTRIM$(STR$(d)) + " " + fkMonth$(m) + STR$(y + fkgYears)
    END IF
    fkText fkgX + fkU&(11), fy + fh \ 2, fkFit$(show, fkgBody, fkgWw - fkU&(42)), fkgBody, ink
    fkIcon "calendar", fkgX + fkgWw - fkU&(27), fy + fh \ 2, 0, fkgcMuted
    DateBox$ = now
END FUNCTION

' A month that is always open: day$ = CalendarBox(day$).
FUNCTION CalendarBox$ (value AS STRING)
    DIM now AS STRING, pick AS STRING, show AS STRING
    fkWidget "calendarbox", "", fkU&(266), fkU&(266), -1
    now = fkDate$(value)
    IF fkgsScroll(fkgS) = 0 OR fkgsMemo(fkgS) <> now THEN
        show = now
        IF show = "" THEN show = fkDate$(DATE$)
        fkgsMemo(fkgS) = now
        fkgsScroll(fkgS) = VAL(LEFT$(show, 4)) * 12 + VAL(MID$(show, 6, 2)) - 1
    END IF
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    pick = now
    IF fkCalendar&(fkgS, fkgX, fkgY, fkgWw, pick, fkgHover, fkgFocused) THEN
        IF pick <> now THEN now = pick: fkgChanged = -1: fkgsMemo(fkgS) = now
    END IF
    CalendarBox$ = now
END FUNCTION

' A colour, chosen from a palette that opens: ink~& = ColorBox("Ink", ink~&).
FUNCTION ColorBox~& (text AS STRING, value AS _UNSIGNED LONG)
    DIM now AS _UNSIGNED LONG, lab AS LONG, fy AS LONG, fh AS LONG, b AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "colorbox", text, 0, lab + fkHi&, -1
    fy = fkgY + lab: fh = fkgHh - lab
    now = value
    IF fkgPickSlot = fkgS THEN
        IF fkgPickInk <> now THEN now = fkgPickInk: fkgChanged = -1
        fkgPickSlot = 0
    END IF
    IF fkgHit THEN fkOpenPopup 4, "", fkgX, fy + fh + fkU&(3), fkU&(16) + 12 * fkU&(22), 0: fkgPopAt = fy: fkgPickInk = now
    fkFieldLabel text
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    b = fh - 2 * fkU&(7)
    fkBox fkgX + fkU&(8), fy + fkU&(7), b + fkU&(14), b, fkU&(3), now, fkgcLine
    fkText fkgX + b + fkU&(32), fy + fh \ 2, fkFit$("#" + RIGHT$(HEX$(now), 6), fkgBody, fkgWw - b - fkU&(38)), fkgBody, fkInk~&
    ColorBox~& = now
END FUNCTION

' Words to choose from while typing in the next text box; others may be typed too.
SUB NextList (words AS STRING)
    fkgNextList = words
END SUB

' The form of the next text box: # is a digit, A a letter, anything else is put in by
' itself. NextMask "(###) ###-####"
SUB NextMask (mask AS STRING)
    fkgNextMask = mask
END SUB

'-------------------------------------------------------------------------------
' Animation
'-------------------------------------------------------------------------------

' How fast things move: 1 is normal, 2 twice as fast, 0 is no animation at all.
' Buttons, switches, tabs, lists that open, dialogs and charts move by themselves.
SUB FormAnimate (speed AS DOUBLE)
    fkgMotion = speed
    IF fkgMotion < 0 THEN fkgMotion = 0
END SUB

' A value that glides to another one, for anything you draw or place yourself:
'   NextAt GlideTo("box", boxX), 40, 100
' moves the next widget to boxX whenever that changes. Every moving thing needs an id
' of its own. seconds is how long it takes.
FUNCTION GlideTo# (id AS STRING, target AS DOUBLE, OPTIONAL seconds AS DOUBLE = .3)
    DIM s AS LONG
    s = fkSlot&("glideto:" + id)
    IF fkgFresh OR fkgMotion = 0 THEN
        fkgsFrom(s) = target: fkgsTo(s) = target: fkgsTime(s) = 0
    ELSEIF target <> fkgsTo(s) THEN
        ' from where it is now, even when it has not arrived yet
        fkgsFrom(s) = fkGlide#(s): fkgsTo(s) = target
        fkgsTime(s) = fkgNow: fkgsLong(s) = seconds / fkgMotion
    END IF
    GlideTo# = fkGlide#(s)
END FUNCTION

' Goes from 0 to 1 and back all the time, once in so many seconds, for things that
' blink or breathe.
FUNCTION PulseOf# (OPTIONAL seconds AS DOUBLE = 1)
    fkgBusyAt = fkgNow
    PulseOf# = .5 - .5 * COS(fkgNow / seconds * 6.2831853)
END FUNCTION

' The next frame comes in softly over the one that is on the screen now. A new page
' of a TabBar or a SideBar and the dialogs do this by themselves.
SUB FormFade (OPTIONAL seconds AS DOUBLE = .16)
    IF fkgMotion = 0 OR fkgStarted = 0 THEN EXIT SUB
    IF fkgFadeImg < -1 THEN _FREEIMAGE fkgFadeImg
    fkgFadeImg = _COPYIMAGE(0, 32)
    fkgFadeAt = 0: fkgFadeLong = seconds / fkgMotion
END SUB

' The next widget, or PanelBox, comes in from a side when it appears: "left", "right",
' "up" or "down". after is how many seconds it waits, to let several follow each other.
SUB NextEnter (side AS STRING, OPTIONAL after AS DOUBLE = 0)
    fkgNextEnter = LCASE$(side): fkgNextAfter = after
END SUB

' A ring that turns while the program is at work, with a text beside it.
SUB SpinBox (OPTIONAL text AS STRING = "")
    DIM i AS LONG, r AS SINGLE, x AS SINGLE, y AS SINGLE, a AS SINGLE, b AS SINGLE
    fkPlain "spinbox", 0, fkHi&
    fkgBusyAt = fkgNow
    r = fkU&(9): x = fkgX + fkU&(13): y = fkgY + fkgHh / 2
    FOR i = 0 TO 11
        a = fkgNow * 7 + i * .4: b = a + .4
        fkStroke x + r * COS(a), y + r * SIN(a), x + r * COS(b), y + r * SIN(b), fkgPx / 12, fkMix~&(fkgcFace, fkgcAccent, i / 11)
    NEXT
    fkText fkgX + fkHi&, CLNG(y), fkFit$(text, fkgBody, fkgWw - fkHi&), fkgBody, fkgcInk
END SUB

' An animated picture: image holds count pictures of the same size side by side, and
' seconds is the time for all of them. NextWidth makes it larger or smaller.
SUB SpriteBox (image AS LONG, count AS LONG, OPTIONAL seconds AS DOUBLE = 1)
    DIM w AS LONG, h AS LONG, show AS LONG, i AS LONG
    IF image >= -1 OR count < 1 OR seconds <= 0 THEN EXIT SUB
    w = _WIDTH(image) \ count: h = _HEIGHT(image)
    show = fkgNext.w
    IF show = 0 THEN show = w
    fkgNext.w = show: fkgNext.h = CLNG(h * (show / w))
    fkPlain "spritebox", show, fkgNext.h
    fkgBusyAt = fkgNow
    i = INT(fkgNow / seconds * count) MOD count
    fkPicture image, i * w, w, h, fkgWw, fkgHh
END SUB

' Where a value of GlideTo is now: quick at first, slow at the end.
FUNCTION fkGlide# (s AS LONG)
    DIM p AS DOUBLE
    p = 1
    IF fkgsLong(s) > 0 THEN p = (fkgNow - fkgsTime(s)) / fkgsLong(s)
    IF p >= 1 THEN fkGlide# = fkgsTo(s): EXIT FUNCTION
    fkgBusyAt = fkgNow
    fkGlide# = fkgsFrom(s) + (fkgsTo(s) - fkgsFrom(s)) * (1 - (1 - p) ^ 3)
END FUNCTION

' A value of the widget itself that follows target; which is 1 to 3. A widget that has
' just appeared starts at the target.
FUNCTION fkEase! (which AS LONG, target AS SINGLE, seconds AS SINGLE)
    DIM v AS SINGLE, near AS SINGLE
    v = fkgsEase(which, fkgS)
    near = .01
    IF ABS(target) > 2 THEN near = .5
    IF fkgIsNew OR fkgMotion = 0 OR ABS(target - v) < near THEN
        v = target
    ELSE
        v = v + (target - v) * (1 - EXP(-fkgTick * 4 * fkgMotion / seconds))
        fkgBusyAt = fkgNow
    END IF
    fkgsEase(which, fkgS) = v
    fkEase! = v
END FUNCTION

' The part of an animation that started at a time: 0 to 1, quick at first.
FUNCTION fkPart! (began AS DOUBLE, seconds AS SINGLE)
    DIM p AS SINGLE
    p = 1
    IF fkgMotion > 0 THEN p = (fkgNow - began) * fkgMotion / seconds
    IF p >= 1 THEN fkPart! = 1: EXIT FUNCTION
    IF p < 0 THEN p = 0
    fkgBusyAt = fkgNow
    fkPart! = 1 - (1 - p) ^ 3
END FUNCTION

' Moves a widget of NextEnter that is still coming in.
SUB fkEnter (key AS STRING)
    DIM s AS LONG, far AS LONG
    s = fkSlot&(fkgScope + "enter:" + key)
    IF fkgFresh THEN fkgsTime(s) = fkgNow + fkgNextAfter
    far = CLNG(fkU&(46) * (1 - fkPart!(fkgsTime(s), .45)))
    SELECT CASE fkgNextEnter
        CASE "left": fkgX = fkgX - far
        CASE "right": fkgX = fkgX + far
        CASE "up": fkgY = fkgY + far
        CASE "down": fkgY = fkgY - far
    END SELECT
    fkgLay.lastX = fkgX: fkgLay.lastY = fkgY
    fkgNextEnter = "": fkgNextAfter = 0
END SUB

' Lays the old picture over the new one, less and less of it.
SUB fkDrawFade
    DIM p AS SINGLE
    IF fkgFadeImg >= -1 THEN EXIT SUB
    IF fkgFadeAt = 0 THEN fkgFadeAt = fkgNow
    p = fkPart!(fkgFadeAt, fkgFadeLong * fkgMotion)
    IF p >= 1 OR _WIDTH(fkgFadeImg) <> fkgW OR _HEIGHT(fkgFadeImg) <> fkgH THEN
        _FREEIMAGE fkgFadeImg
        fkgFadeImg = 0
        EXIT SUB
    END IF
    _SETALPHA CLNG(255 * (1 - p)), , fkgFadeImg
    _PUTIMAGE (0, 0), fkgFadeImg, 0
    fkgBusyAt = fkgNow
END SUB

' A list that opens comes down from its top.
SUB fkUnroll (y AS LONG, h AS LONG)
    DIM p AS SINGLE
    p = fkPart!(fkgPopSince, .14)
    IF p < 1 THEN fkClip 0, y - fkU&(6), fkgW, CLNG((h + fkU&(12)) * p)
END SUB

'-------------------------------------------------------------------------------
' Widgets of your own
'-------------------------------------------------------------------------------

' The base of a widget of your own: it takes its place in the layout and looks
' after the mouse, the keyboard, Tab and disabling, but draws nothing. -1 when it
' is clicked. Draw it at (WidgetX, WidgetY), WidgetWidth by WidgetHeight;
' IsHovered, IsPressed and IsFocused say how it should look. id is a name of its
' own. w = 0 is the whole width.
FUNCTION CustomBox% (id AS STRING, w AS LONG, h AS LONG)
    fkWidget "custombox", id, w, h, -1
    CustomBox% = (fkgHit <> 0)
END FUNCTION

' -1 while the mouse button is held down on the last widget.
FUNCTION IsPressed%
    IsPressed% = (fkgS > 0 AND fkgActive = fkgS AND fkgDown <> 0)
END FUNCTION

' -1 while the last widget has the keyboard.
FUNCTION IsFocused%
    IsFocused% = (fkgFocused <> 0)
END FUNCTION

' Draws a box with smooth round corners. border 0 is none.
SUB FormBox (x AS LONG, y AS LONG, w AS LONG, h AS LONG, fill AS _UNSIGNED LONG, OPTIONAL corner AS LONG = 0, OPTIONAL border AS _UNSIGNED LONG = 0)
    fkgMute = 0
    fkBox x, y, w, h, corner, fill, border
END SUB

' The Form drawing statements go to an image of yours instead of the window, until
' FormDrawOff. Draw on it once and show it with PictureBox or SpriteBox.
SUB FormDrawOn (image AS LONG)
    ' it may come before Form
    IF fkgCover(1, 0, 0) = 0 THEN fkMakeCover
    IF fkgThemeSet = 0 THEN FormTheme "light"
    IF fkgFontSet = 0 THEN FormTextSize 16
    fkOnImage image
END SUB

SUB FormDrawOff
    fkOffImage
END SUB

' Draws a filled circle, or with ring <> 0 only a line of that many pixels.
SUB FormCircle (x AS LONG, y AS LONG, radius AS LONG, ink AS _UNSIGNED LONG, OPTIONAL ring AS LONG = 0)
    DIM i AS LONG, a AS SINGLE, r AS SINGLE, thick AS SINGLE
    fkgMute = 0
    thick = ring
    IF ring = 0 AND radius <= 24 THEN fkRound x - radius, y - radius, 2 * radius, 2 * radius, radius, ink: EXIT SUB
    IF ring = 0 THEN
        FOR i = -radius TO radius
            a = SQR(radius * radius - i * i)
            fkFill x - CLNG(a), y + i, 2 * CLNG(a) + 1, 1, ink
        NEXT
        thick = 1
    END IF
    r = radius - thick / 2
    FOR i = 0 TO 71
        a = i * .0872665
        fkStroke x + r * COS(a), y + r * SIN(a), x + r * COS(a + .0872665), y + r * SIN(a + .0872665), thick / 2, ink
    NEXT
END SUB

' Draws a smooth line, thick pixels wide.
SUB FormLine (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, ink AS _UNSIGNED LONG, OPTIONAL thick AS SINGLE = 1.5)
    fkgMute = 0
    fkStroke x1, y1, x2, y2, thick / 2, ink
END SUB

'-------------------------------------------------------------------------------
' Text boxes
'-------------------------------------------------------------------------------

' One line of text to edit: who$ = TextBox("Name", who$). text is the label
' above it and may be "".
FUNCTION TextBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, i AS LONG, show AS STRING, picked AS LONG, opens AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "textbox", text, 0, lab + fkHi&, -1
    fkFieldLabel text
    now = value
    IF fkgCurList <> "" THEN
        ' Enter takes the word that is marked in the open list; Tab closes it
        IF fkgPopup = fkgS AND fkgPopHot > 0 THEN IF fkTakeKey%(13, 0) THEN fkgPickSlot = fkgS: fkgPick = fkgPopHot: fkgPopup = 0
        IF fkgPickSlot = fkgS THEN
            now = fkItem$(fkgPopItems, fkgPick)
            fkgsCaret(fkgS) = LEN(now): fkgsAnchor(fkgS) = LEN(now)
            fkgPickSlot = 0: picked = -1
            IF fkgUndoSlot = fkgS AND value = fkgUndoText THEN fkgUndoText = now
        END IF
        FOR i = 1 TO fkgKeyN
            IF fkgPopup = fkgS AND (fkgKey(i) = 9 OR fkgKey(i) = 13) THEN fkgPopup = 0
        NEXT
        IF fkgFocused AND fkgPopup = 0 THEN IF fkTakeKey%(20480, 0) THEN opens = -1
    END IF
    fkField now, fkgX, fkgY + lab, fkgWw, fkgHh - lab, 0
    IF fkgCurMask <> "" AND fkgChanged <> 0 THEN fkLayMask now, value, fkgCurMask: fkgUndoText = now: fkgChanged = (now <> value)
    IF fkgCurList <> "" THEN
        IF picked THEN
            fkgChanged = -1
        ELSEIF (fkgChanged <> 0 AND fkgFocused <> 0) OR opens <> 0 THEN
            i = 0
            show = now
            IF opens THEN show = ""
            show = fkMatches$(fkgCurList, show)
            IF show = "" OR show = now THEN
                IF fkgPopup = fkgS THEN fkgPopup = 0
            ELSE
                fkOpenPopup 1, show, fkgX, fkgY + fkgHh + fkU&(3), fkgWw, 0
                fkgPopAt = fkgY + lab
            END IF
        END IF
        IF fkgPopup = fkgS AND fkgFocused = 0 THEN fkgPopup = 0
    END IF
    TextBox$ = now
END FUNCTION

' A number to type, or to change with its two buttons, the arrow keys or the
' mouse wheel. It gives the number typed so far; one out of range is brought back
' into it, and in the box too when the keyboard leaves it.
FUNCTION NumberBox# (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM now AS DOUBLE, edit AS STRING, lab AS LONG, b AS LONG, fy AS LONG, fh AS LONG, bx AS LONG, i AS LONG, turn AS LONG, hot AS LONG, other AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "numberbox", text, 0, lab + fkHi&, -1
    fkFieldLabel text
    fy = fkgY + lab: fh = fkgHh - lab: b = fkU&(28)
    now = value
    ' The text belongs to the number this box gave last. Another one is that of another
    ' row or page: nothing typed may go there. Right after a key the variable of the
    ' program may have rounded what it was given.
    IF fkgNumSlot = fkgS THEN
        other = (value <> fkgNumGave OR fkgIsNew <> 0)
        IF fkgNumNew <> 0 AND fkgIsNew = 0 THEN
            IF ABS(value - fkgNumGave) <= ABS(fkgNumGave) * .000001 THEN other = 0
            IF value = INT(value) AND ABS(value - fkgNumGave) <= .5 THEN other = 0
        END IF
        fkgNumNew = 0
        IF fkgFocused = 0 THEN fkgNumSlot = 0
    END IF
    bx = fkgX + fkgWw - 2 * b
    hot = fkgHover AND fkgMy >= fy AND fkgMx >= bx
    IF fkgPress AND hot THEN
        turn = -1
        IF fkgMx >= bx + b THEN turn = 1
        fkgPart = 9 ' not a text selection
    END IF
    IF fkgFocused THEN
        IF fkgNumSlot <> fkgS OR other <> 0 THEN
            fkgNumSlot = fkgS: fkgNumWas = now
            fkgNumText = fkNumber$(now, stepBy)
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = 0
            IF other THEN fkgsAnchor(fkgS) = LEN(fkgNumText)
            IF fkgUndoSlot = fkgS AND fkgNumText <> fkgUndoText THEN fkgUndoSlot = 0
        END IF
        IF fkTakeKey%(18432, 0) THEN turn = 1
        IF fkTakeKey%(20480, 0) THEN turn = -1
        IF fkgHover AND fkgWheel <> 0 THEN turn = -SGN(fkgWheel): fkgWheel = 0
        IF turn <> 0 AND fkgCur.readOnly = 0 THEN
            now = fkClamp#(fkTyped#(fkgNumText, fkgNumWas) + turn * stepBy, low, high)
            fkgNumText = fkNumber$(now, stepBy): fkgNumWas = now
            IF fkgUndoSlot = fkgS THEN fkgUndoText = fkgNumText
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = fkgsCaret(fkgS)
        END IF
        edit = fkgNumText
        fkField edit, fkgX, fy, fkgWw, fh, 2 * b
        IF edit <> fkgNumText OR fkgSubmitted <> 0 THEN now = fkClamp#(fkTyped#(edit, fkgNumWas), low, high)
        fkgNumText = edit
        IF fkgSubmitted THEN
            fkgNumText = fkNumber$(now, stepBy): fkgNumWas = now
            IF fkgUndoSlot = fkgS THEN fkgUndoText = fkgNumText
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = 0
        END IF
        IF now <> value THEN fkgNumNew = -1
        fkgNumGave = now
    ELSE
        edit = fkNumber$(now, stepBy)
        fkField edit, fkgX, fy, fkgWw, fh, 2 * b
    END IF
    fkgChanged = (now <> value)
    fkFill bx, fy + fkU&(6), 1, fh - 2 * fkU&(6), fkgcLine
    FOR i = 0 TO 1
        IF hot AND fkgMx >= bx + i * b AND fkgMx < bx + (i + 1) * b THEN
            fkRound bx + i * b + fkU&(3), fy + fkU&(4), b - fkU&(6), fh - 2 * fkU&(4), fkU&(4), fkMix~&(fkgcFace, fkgcInk, .09)
        END IF
        fkStroke bx + i * b + b \ 2 - fkU&(4), fy + fh \ 2, bx + i * b + b \ 2 + fkU&(4), fy + fh \ 2, fkgPx / 20, fkInk~&
        IF i THEN fkStroke bx + i * b + b \ 2, fy + fh \ 2 - fkU&(4), bx + i * b + b \ 2, fy + fh \ 2 + fkU&(4), fkgPx / 20, fkInk~&
    NEXT
    NumberBox# = now
END FUNCTION

' Several lines of text to edit. Lines end with CHR$(10). NextHeight sets how
' tall it is.
FUNCTION TextArea$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, pad AS LONG, lh AS LONG, tw AS LONG, i AS LONG, ln AS LONG
    DIM caret AS LONG, a AS LONG, b AS LONG, sa AS LONG, sb AS LONG, y AS LONG, part AS STRING, was AS STRING
    DIM seen AS LONG, top AS LONG, oldCaret AS LONG, bar AS LONG, x1 AS LONG, x2 AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fh = fkU&(120)
    IF fkgNextGrow > 0 THEN
        ' as high as its lines, up to that many
        fkTheme
        fkWrap value, fkgBody, fkFlowWidth& - 2 * fkU&(10) - fkU&(10)
        fh = fkClamp#(fkgLineN, 1, fkgNextGrow) * fkLine& + 2 * fkU&(6)
        IF fh < fkHi& THEN fh = fkHi&
    END IF
    fkWidget "textarea", text, 0, lab + fh, -1
    fkFieldLabel text
    now = value
    fy = fkgY + lab: fh = fkgHh - lab
    pad = fkPad&(10): lh = fkLine&: bar = fkU&(10)
    tw = fkgWw - 2 * pad - bar
    seen = fh - 2 * fkU&(6)
    fkFixCaret now
    oldCaret = fkgsCaret(fkgS): was = now
    fkWrap now, fkgBody, tw
    top = fkgsScroll(fkgS)
    IF fkgHover AND fkgMy >= fy THEN fkCursor "TEXT"
    ' the mouse places the cursor and selects
    IF fkgActive = fkgS AND fkgPart = 0 AND fkgMx < fkgX + fkgWw - bar THEN
        ln = (fkgMy - fy - fkU&(6) + top) \ lh + 1
        IF fkgMy < fy + fkU&(6) - top THEN ln = 1
        IF ln > fkgLineN THEN ln = fkgLineN
        part = MID$(now, fkgLineA(fkgWrap, ln), fkgLineL(fkgWrap, ln))
        fkgsCaret(fkgS) = fkgLineA(fkgWrap, ln) - 1 + fkAt&(part, fkgBody, fkgMx - fkgX - pad)
        IF fkgPress THEN
            IF (fkgMod AND 1) = 0 THEN fkgsAnchor(fkgS) = fkgsCaret(fkgS)
            IF fkgDouble THEN fkSelectWord now: fkgPart = 9
            fkgCaretAt = fkgNow
        END IF
    END IF
    IF fkgFocused THEN fkEditKeys now, -1, tw
    IF now <> was THEN fkgChanged = -1
    fkWrap now, fkgBody, tw
    caret = fkgsCaret(fkgS)
    ln = fkCaretLine&(caret)
    IF caret <> oldCaret THEN
        IF (ln - 1) * lh < top THEN top = (ln - 1) * lh
        IF ln * lh > top + seen THEN top = ln * lh - seen
    END IF
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    top = fkScrollBar&(fkgX + fkgWw - bar, fy + fkU&(4), fkU&(6), fh - 2 * fkU&(4), fkgLineN * lh, seen, top, lh * 3, fy, fh)
    fkgsScroll(fkgS) = top
    IF now = "" AND fkgCurHint <> "" THEN fkText fkgX + pad, fy + fkU&(6) + lh \ 2, fkFit$(fkgCurHint, fkgBody, tw), fkgBody, fkgcMuted
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fy + fkU&(4), fkgWw - 2, fh - 2 * fkU&(4)
    sa = fkgsAnchor(fkgS): sb = caret
    IF sa > sb THEN SWAP sa, sb
    FOR i = top \ lh + 1 TO fkgLineN
        y = fy + fkU&(6) + (i - 1) * lh - top
        IF y > fy + fh THEN EXIT FOR
        part = MID$(now, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i))
        a = fkgLineA(fkgWrap, i) - 1: b = a + fkgLineL(fkgWrap, i)
        IF fkgFocused AND sb > sa AND sa <= b AND sb > a THEN
            x1 = 0
            IF sa > a THEN x1 = fkSpan&(part, fkgBody, sa - a)
            x2 = fkSpan&(part, fkgBody, LEN(part))
            IF sb <= b THEN x2 = fkSpan&(part, fkgBody, sb - a) ELSE x2 = x2 + fkU&(5)
            fkFill fkgX + pad + x1, y, x2 - x1, lh, fkgcSoft
        END IF
        fkText fkgX + pad, y + lh \ 2, part, fkgBody, fkInk~&
        IF fkgFocused AND i = ln THEN fkCaret fkgX + pad + fkSpan&(part, fkgBody, caret - a), y + lh \ 2
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkgHit = 0
    TextArea$ = now
END FUNCTION

'-------------------------------------------------------------------------------
' Lists and tables
'-------------------------------------------------------------------------------

' A list to choose a row from: the first count elements of items(). The value is
' the index of the chosen element, or less than LBOUND(items) for none.
FUNCTION ListBox& (items() AS STRING, count AS LONG, value AS LONG)
    DIM now AS LONG, first AS LONG, i AS LONG, rh AS LONG, y AS LONG, top AS LONG, x AS LONG, one AS STRING
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG
    first = LBOUND(items)
    fkWidget "listbox", "", 0, fkU&(170), -1
    rh = fkRh&
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    now = fkRows&(value, first, count, rh, fkgY + fkU&(4), fkgHh - 2 * fkU&(4))
    top = fkgsScroll(fkgS)
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + fkU&(4), fkgWw - 2, fkgHh - 2 * fkU&(4)
    FOR i = top \ rh TO count - 1
        y = fkgY + fkU&(4) + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        fkRowBack y, rh, first + i = now
        one = items(first + i): x = fkgX + fkU&(12)
        ' the files and folders of OpenBox have an icon
        IF one <> "" THEN
            IF ASC(one) < 3 THEN
                IF ASC(one) = 1 THEN fkIcon "folder", x, y + rh \ 2, 0, fkgcAccent ELSE fkIcon "file", x, y + rh \ 2, 0, fkgcMuted
                one = MID$(one, 2): x = x + fkU&(24)
            END IF
        END IF
        fkText x, y + rh \ 2, fkFit$(one, fkgBody, fkgX + fkgWw - x - fkU&(20)), fkgBody, fkInk~&
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    ListBox& = now
END FUNCTION

' A table to choose a row from: cells(row, column), with the first count rows
' shown. heads names the columns, separated by "|": "Name|Qty:60>" makes Qty 60
' pixels wide and lines it up on the right; columns without a width share the
' rest. The value is the index of the chosen row, or less than LBOUND(cells) for
' none.
FUNCTION TableBox& (heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG)
    TableBox& = fkTable&("tablebox", heads, cells(), count, value)
END FUNCTION

' A table whose cells can be changed: double-click one, press Enter or F2, or just
' type. Enter, Tab and Esc end it. What is typed is put in cells() at once; IsChanged is
' -1 when the cell is done, and Esc gives it its old text again. A heading with ! at its
' end is a column that stays as it is.
FUNCTION GridBox& (heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG)
    GridBox& = fkTable&("gridbox", heads, cells(), count, value)
END FUNCTION

' The column of the chosen cell of the last GridBox, from 1.
FUNCTION GridColumn&
    GridColumn& = fkgGridCol
END FUNCTION

' A list with a box to tick in every row: ticks$ = CheckListBox(items$(), count, ticks$).
' The value has a character for every row, "1" when it is ticked and "0" when not:
' IF MID$(ticks$, 3, 1) = "1" THEN the third one is.
FUNCTION CheckListBox$ (items() AS STRING, count AS LONG, value AS STRING)
    DIM now AS STRING, first AS LONG, i AS LONG, rh AS LONG, y AS LONG, top AS LONG, row AS LONG, b AS LONG, by AS LONG, r AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG
    first = LBOUND(items)
    fkWidget "checklistbox", "", 0, fkU&(170), -1
    rh = fkRh& + fkU&(2)
    now = LEFT$(value + STRING$(count, "0"), count)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    row = fkgsCaret(fkgS)
    i = fkRows&(row, 1, count, rh, fkgY + fkU&(4), fkgHh - 2 * fkU&(4))
    fkgChanged = 0
    ' a click under the last row ticks nothing
    IF fkgPress AND fkgHover AND fkgPart = 0 AND i > 0 THEN IF fkgMy < fkgY + fkU&(4) + count * rh - fkgsScroll(fkgS) THEN fkgHit = -1
    row = i: fkgsCaret(fkgS) = row
    IF fkgFocused AND row > 0 THEN IF fkTakeKey%(32, 0) THEN fkgHit = -1
    IF fkgHit AND row > 0 THEN
        IF MID$(now, row, 1) = "1" THEN MID$(now, row, 1) = "0" ELSE MID$(now, row, 1) = "1"
        fkgChanged = -1
    END IF
    top = fkgsScroll(fkgS)
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + fkU&(4), fkgWw - 2, fkgHh - 2 * fkU&(4)
    b = fkU&(18): r = fkU&(4)
    IF fkgRound < r THEN r = fkgRound
    FOR i = top \ rh TO count - 1
        y = fkgY + fkU&(4) + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        fkRowBack y, rh, (i + 1 = row AND fkgFocused <> 0)
        by = y + (rh - b) \ 2
        fkTick fkgX + fkU&(11), by, b, r, ABS(MID$(now, i + 1, 1) = "1")
        fkText fkgX + fkU&(38), y + rh \ 2, fkFit$(items(first + i), fkgBody, fkgWw - fkU&(56)), fkgBody, fkInk~&
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkgHit = 0
    CheckListBox$ = now
END FUNCTION

' A tree: node = TreeBox(items$(), count, node). Each space at the start of an item
' puts it one level deeper, inside the one above it:
'   items$(1) = "Animals": items$(2) = " Cats": items$(3) = "  Lion": items$(4) = " Dogs"
' The value is the index of the chosen item. A click on the arrow, or the left and
' right keys, close and open a part.
FUNCTION TreeBox& (items() AS STRING, count AS LONG, value AS LONG)
    DIM first AS LONG, i AS LONG, n AS LONG, rh AS LONG, y AS LONG, top AS LONG, row AS LONG, now AS LONG, hidden AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, shut AS STRING, x AS LONG, p AS LONG, mark AS STRING, flip AS LONG, pad AS LONG, size AS LONG
    first = LBOUND(items)
    fkWidget "treebox", "", 0, fkU&(200), -1
    rh = fkRh&: pad = fkU&(4)
    REDIM seen(1 TO count + 1) AS LONG, depth(1 TO count + 1) AS LONG
    shut = LEFT$(fkgsMemo(fkgS) + STRING$(count, "0"), count)
    ' the rows that can be seen: not inside one that is closed
    hidden = -1
    FOR i = 1 TO count
        size = LEN(items(first + i - 1)): p = 0
        DO WHILE p < size
            IF ASC(items(first + i - 1), p + 1) <> 32 THEN EXIT DO
            p = p + 1
        LOOP
        depth(i) = p
        IF hidden >= 0 AND depth(i) <= hidden THEN hidden = -1
        IF hidden < 0 THEN
            n = n + 1: seen(n) = i
            IF i = value - first + 1 THEN row = n
            IF ASC(shut, i) = 49 THEN hidden = depth(i)
        END IF
    NEXT
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    IF fkgFocused AND row > 0 THEN
        i = seen(row)
        IF fkTakeKey%(19712, 0) AND depth(i + 1) > depth(i) AND i < count THEN
            IF MID$(shut, i, 1) = "1" THEN flip = i ELSE row = row + 1
        ELSEIF fkTakeKey%(19200, 0) THEN
            IF i < count AND depth(i + 1) > depth(i) AND MID$(shut, i, 1) = "0" THEN
                flip = i
            ELSE
                DO WHILE row > 1
                    row = row - 1
                    IF depth(seen(row)) < depth(i) THEN EXIT DO
                LOOP
            END IF
        END IF
        IF seen(row) <> i THEN
            IF (row - 1) * rh < fkgsScroll(fkgS) THEN fkgsScroll(fkgS) = (row - 1) * rh
            IF row * rh > fkgsScroll(fkgS) + fkgHh - 2 * pad THEN fkgsScroll(fkgS) = row * rh - fkgHh + 2 * pad
        END IF
    END IF
    row = fkRows&(row, 1, n, rh, fkgY + pad, fkgHh - 2 * pad)
    fkgChanged = 0
    now = value
    IF row > 0 THEN now = seen(row) + first - 1
    top = fkgsScroll(fkgS)
    IF row > 0 THEN
        i = seen(row)
        IF fkgPress AND fkgHover AND fkgPart = 0 AND fkgMx < fkgX + fkU&(30) + depth(i) * fkU&(18) THEN
            IF fkgMy - fkgY - pad + top >= (row - 1) * rh AND fkgMy - fkgY - pad + top < row * rh THEN flip = i
        END IF
        IF fkgSubmitted AND fkgPress <> 0 AND flip = 0 AND i < count THEN IF depth(i + 1) > depth(i) THEN flip = i
    END IF
    IF flip THEN
        IF MID$(shut, flip, 1) = "1" THEN MID$(shut, flip, 1) = "0" ELSE MID$(shut, flip, 1) = "1"
        fkgsMemo(fkgS) = shut
    END IF
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + pad, fkgWw - 2, fkgHh - 2 * pad
    FOR p = top \ rh + 1 TO n
        y = fkgY + pad + (p - 1) * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        i = seen(p)
        fkRowBack y, rh, p = row
        x = fkgX + fkU&(9) + depth(i) * fkU&(18)
        IF i < count THEN
            IF depth(i + 1) > depth(i) THEN
                mark = "down"
                IF MID$(shut, i, 1) = "1" THEN mark = "right"
                fkIcon mark, x, y + rh \ 2, 0, fkgcMuted
            END IF
        END IF
        x = x + fkU&(21)
        fkText x, y + rh \ 2, fkFit$(LTRIM$(items(first + i - 1)), fkgBody, fkgX + fkgWw - x - fkU&(16)), fkgBody, fkInk~&
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkgChanged = (now <> value)
    TreeBox& = now
END FUNCTION

'-------------------------------------------------------------------------------
' Charts
'-------------------------------------------------------------------------------

' A chart: kind is "bar", "line", "area", "pie" or "ring". labels and values are lists
' with "|". Several series are separated by ";" and may have a name before ":":
'   ChartBox "bar", "Jan|Feb|Mar", "Sales:12|18|9;Costs:8|9|7"
' NextHeight sets how tall it is.
SUB ChartBox (kind AS STRING, labels AS STRING, values AS STRING)
    DIM options AS STRING, key AS STRING, i AS LONG, n AS LONG, best AS LONG, w AS LONG, s AS LONG, id AS STRING
    id = fkgNextId: options = fkgNextChart: fkgNextChart = ""
    fkPlain "chartbox", 0, fkU&(220)
    IF fkgWw < 40 OR fkgHh < 40 THEN EXIT SUB
    key = LCASE$(kind) + CHR$(0) + labels + CHR$(0) + values + STR$(fkgWw) + STR$(fkgHh) + STR$(fkgPx) + STR$(fkgFontAge)
    IF options <> "" THEN key = key + CHR$(0) + options
    key = key + HEX$(fkgcFace) + HEX$(fkgcInk) + HEX$(fkgcAccent) + HEX$(fkgcGood) + HEX$(fkgcLine) + HEX$(fkgcMuted)
    s = fkSlot&(fkgScope + "chartbox:" + id)
    ' it is drawn from left to right when it appears or changes, but not again for every new
    ' size, or for values that change all the time: it would never be whole
    IF fkgFresh OR fkgsMemo(s) <> key THEN
        IF fkgNow - fkgSizedAt < .5 THEN
            fkgsTime(s) = 0
        ELSEIF fkgFresh OR fkgNow - fkgsFrom(s) > 2 THEN
            fkgsTime(s) = fkgNow
        END IF
        fkgsMemo(s) = key: fkgsFrom(s) = fkgNow
    END IF
    ' a chart is drawn once and kept until something in it changes
    FOR i = 1 TO fkgChartN
        IF fkgChartKey(i) = key THEN n = i: EXIT FOR
    NEXT
    IF n = 0 THEN
        best = 1
        FOR i = 2 TO fkgChartN
            IF fkgChartUsed(i) < fkgChartUsed(best) THEN best = i
        NEXT
        n = best
        ' one that is on the page now is not given away
        IF fkgChartN < 12 THEN
            n = fkgChartN + 1
        ELSEIF fkgChartUsed(best) >= fkgFrame - 1 THEN
            n = fkgChartN + 1
        END IF
        IF n > fkgChartN THEN
            fkgChartN = n
            IF n > UBOUND(fkgChartKey) THEN
                REDIM _PRESERVE fkgChartKey(1 TO n * 2) AS STRING
                REDIM _PRESERVE fkgChartImg(1 TO n * 2) AS LONG
                REDIM _PRESERVE fkgChartUsed(1 TO n * 2) AS LONG
                REDIM _PRESERVE fkgChartGeo(1 TO n * 2) AS STRING
            END IF
        END IF
        IF fkgChartImg(n) < -1 THEN _FREEIMAGE fkgChartImg(n)
        fkgChartImg(n) = _NEWIMAGE(fkgWw, fkgHh, 32)
        fkgChartKey(n) = key
        fkOnImage fkgChartImg(n)
        CLS , fkgcFace
        fkChartWords options
        fkgcgX = 0: fkgcgY = 0: fkgcgW = 0: fkgcgH = 0: fkgcgN = 1
        SELECT CASE LCASE$(kind)
            CASE "hbar", "hstack", "scatter", "radar", "candle", "heat": fkDrawChart2 LCASE$(kind), labels, values, fkgWw, fkgHh
            CASE ELSE: fkDrawChart LCASE$(kind), labels, values, fkgWw, fkgHh
        END SELECT
        ' where things are in it, for the tip under the mouse
        fkgChartGeo(n) = MKL$(fkgcgX) + MKL$(fkgcgY) + MKL$(fkgcgW) + MKL$(fkgcgH) + MKL$(fkgcgN) + MKD$(fkgcgA) + MKD$(fkgcgB) + MKD$(fkgcgC) + MKD$(fkgcgD)
        fkOffImage
    END IF
    fkgChartUsed(n) = fkgFrame
    IF fkgY > fkgClipY2 OR fkgY + fkgHh < fkgClipY1 THEN EXIT SUB
    i = fkgClipY1 - fkgY
    IF i < 0 THEN i = 0
    best = fkgHh - 1
    IF fkgY + best > fkgClipY2 THEN best = fkgClipY2 - fkgY
    w = CLNG(fkgWw * fkPart!(fkgsTime(s), .7)) - 1
    IF w < 1 OR best <= i THEN EXIT SUB
    _PUTIMAGE (fkgX, fkgY + i)-(fkgX + w, fkgY + best), fkgChartImg(n), _DEST, (0, i)-(w, best)
    IF INSTR(LCASE$(options), "tips") > 0 AND fkOver%(fkgX, fkgY, fkgWw, fkgHh) <> 0 THEN
        fkChartWords options
        fkgcgX = CVL(LEFT$(fkgChartGeo(n), 4)): fkgcgY = CVL(MID$(fkgChartGeo(n), 5, 4)): fkgcgW = CVL(MID$(fkgChartGeo(n), 9, 4)): fkgcgH = CVL(MID$(fkgChartGeo(n), 13, 4)): fkgcgN = CVL(MID$(fkgChartGeo(n), 17, 4))
        fkgcgA = CVD(MID$(fkgChartGeo(n), 21, 8)): fkgcgB = CVD(MID$(fkgChartGeo(n), 29, 8)): fkgcgC = CVD(MID$(fkgChartGeo(n), 37, 8)): fkgcgD = CVD(MID$(fkgChartGeo(n), 45, 8))
        fkChartTip LCASE$(kind), labels, values
    END IF
END SUB

' How the next ChartBox looks, in words:
'   "legend:off"  or "legend:foot"      "min:0" "max:100"  the ends of the axis
'   "prefix:$" "suffix:%" "digits:1"    how numbers are written; _ is a space
'   "tips"        shows the values under the mouse
'   "commas"      1,250,000             "smooth"  round lines
SUB NextChart (options AS STRING)
    fkgNextChart = options
END SUB

'-------------------------------------------------------------------------------
' Menus, dialogs, messages
'-------------------------------------------------------------------------------

' A menu bar across the top of the window. Call it right after FormOpen; the
' column starts below it. It gives the chosen item as "Menu:Item", or "":
'
'   SELECT CASE MenuBar("File:New=Ctrl+N,Open=Ctrl+O,-,Exit|Help:About")
'       CASE "File:New"
'       CASE "Help:About"
'   END SELECT
'
' "-" is a line; what follows "=" is a shortcut, and works when pressed. "[x]" and "[ ]" in
' front of an item are a tick, and a submenu stands in { }: "Recent{One;Two}" gives
' "File:Recent:One". The arrows go from menu to menu; MenuOpen opens the first one.
FUNCTION MenuBar$ (menus AS STRING)
    DIM i AS LONG, j AS LONG, x AS LONG, w AS LONG, h AS LONG, p AS LONG, one AS STRING, title AS STRING, list AS STRING
    DIM item AS STRING, hot AS LONG, ink AS _UNSIGNED LONG, result AS STRING, n AS LONG, go AS LONG, k AS LONG, keys AS STRING, tick AS LONG, subs AS STRING, title2 AS STRING
    fkgNext.at = -1: fkgNext.x = 0: fkgNext.y = 0: fkgNext.w = fkgW
    h = fkU&(32)
    fkWidget "menubar", menus, fkgW, h, 0
    fkFill 0, 0, fkgW, h, fkgcFace
    fkFill 0, h - 1, fkgW, 1, fkgcLine
    IF fkgPickSlot = fkgS THEN
        IF fkgPick > 0 THEN result = fkgMenuName + ":" + fkMenuPick$(fkgPopItems)
        fkgPickSlot = 0
    END IF
    x = fkU&(6): n = fkCount&(menus)
    ' the arrows go from one open menu to the next
    IF fkgPopup = fkgS AND fkgSubOf = 0 THEN
        IF fkSubItems$(fkItem$(fkgPopItems, fkgPopHot)) = "" THEN IF fkTakeKey%(19712, 0) THEN go = 1
        IF fkTakeKey%(19200, 0) THEN go = -1
        FOR i = 1 TO n * ABS(go)
            IF LEFT$(fkItem$(menus, i) + ":", LEN(fkgMenuName) + 1) = fkgMenuName + ":" THEN go = (i - 1 + go + n) MOD n + 1: EXIT FOR
        NEXT
        IF i > n THEN go = 0
    END IF
    IF fkgMenuAsk THEN go = 1: fkgMenuAsk = 0
    FOR i = 1 TO n
        one = fkItem$(menus, i)
        p = INSTR(one, ":")
        IF p = 0 THEN p = LEN(one) + 1
        title = LEFT$(one, p - 1)
        list = fkSwapChar$(MID$(one, p + 1), ",", "|")
        w = fkSpan&(title, fkgBody, LEN(title)) + 2 * fkU&(10)
        hot = fkgMx >= x AND fkgMx < x + w AND fkgMy >= 0 AND fkgMy < h AND fkgScope = ""
        ink = fkgcInk
        IF go > 0 AND i = go THEN
            fkgMenuName = title: fkgMx = -1 ' the mouse counts again when it moves
            fkOpenPopup 2, list, x, h, fkMenuWidth&(list), 1
        END IF
        IF fkgPopup = fkgS AND fkgMenuName = title THEN
            fkRound x, fkU&(4), w, h - 2 * fkU&(4), fkU&(4), fkgcSoft
            fkgPopItems = list
        ELSEIF hot AND (fkgPopup = 0 OR fkgPopup = fkgS) THEN
            fkRound x, fkU&(4), w, h - 2 * fkU&(4), fkU&(4), fkMix~&(fkgcFace, fkgcInk, .07)
            IF fkgPress OR fkgPopup = fkgS THEN
                fkgMenuName = title
                fkOpenPopup 2, list, x, h, fkMenuWidth&(list), 0
                fkgPopAt = 0
            END IF
        END IF
        fkText x + fkU&(10), h \ 2, title, fkgBody, ink
        FOR j = 1 TO fkCount&(list)
            item = fkItem$(list, j)
            IF INSTR(item, "=") THEN
                fkMenuParts item, keys, tick, subs
                IF subs = "" THEN IF fkShortcut&(keys) THEN result = title + ":" + item
                FOR k = 1 TO fkCount&(subs)
                    one = fkItem$(subs, k)
                    fkMenuParts one, keys, tick, title2
                    IF keys <> "" THEN IF fkShortcut&(keys) THEN result = title + ":" + item + ":" + one
                NEXT
            END IF
        NEXT
        x = x + w
    NEXT
    fkgHover = 0: fkgHit = 0
    fkgDock = h
    fkDockColumn
    MenuBar$ = result
END FUNCTION

'-------------------------------------------------------------------------------
' Bars along the edges of the window
'-------------------------------------------------------------------------------

' A row of small buttons below the menu bar. It gives the text of the button that
' was clicked, or "". An item is "Text", "icon:Text", "icon:" (only the icon, its
' name is given) or "-" for a line. See FormIcon for the icons.
'   SELECT CASE ToolBar("new:New|open:Open|save:Save|-|cut:|copy:|paste:")
FUNCTION ToolBar$ (items AS STRING)
    DIM i AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, b AS LONG, p AS LONG, one AS STRING, mark AS STRING, text AS STRING
    DIM hot AS LONG, result AS STRING, last AS LONG, rest AS STRING, wide AS LONG
    h = fkU&(42): b = fkU&(32): y = fkgDock
    NextAt 0, y, fkgW, h
    fkWidget "toolbar", items, fkgW, h, 0
    fkFill 0, y, fkgW, h, fkgcFace
    fkFill 0, y + h - 1, fkgW, 1, fkgcLine
    ' how many fit; the others are in a menu at the right end
    last = fkCount&(items): x = fkU&(8)
    FOR i = 1 TO last
        x = x + fkToolWidth&(fkItem$(items, i)): IF fkItem$(items, i) <> "-" THEN wide = x
    NEXT
    IF wide > fkgW THEN
        x = fkU&(8): last = 0
        DO
            x = x + fkToolWidth&(fkItem$(items, last + 1))
            IF x > fkgW - b - fkU&(12) THEN EXIT DO
            last = last + 1
        LOOP
    END IF
    x = fkU&(8)
    FOR i = 1 TO last
        one = fkItem$(items, i)
        IF one = "-" THEN
            fkFill x + fkU&(4), y + fkU&(10), 1, h - 2 * fkU&(10), fkgcLine
            x = x + fkU&(9)
        ELSE
            p = INSTR(one, ":")
            mark = "": text = one
            IF p THEN mark = LEFT$(one, p - 1): text = MID$(one, p + 1)
            w = fkToolWidth&(one) - fkU&(2)
            hot = fkgHover AND fkgMx >= x AND fkgMx < x + w AND fkgMy >= y + fkU&(5) AND fkgMy < y + h - fkU&(5)
            IF fkgPress AND hot THEN fkgGrab = i
            IF hot THEN
                fkRound x, y + fkU&(5), w, b, fkgRound, fkMix~&(fkgcFace, fkgcInk, .07 - .07 * (fkgDown <> 0))
                IF text = "" THEN fkgTip = fkSay$(UCASE$(LEFT$(mark, 1)) + MID$(mark, 2)): fkgTipSeen = -1
                IF fkgRelease AND fkgActive = fkgS AND fkgGrab = i THEN
                    result = text
                    IF text = "" THEN result = mark
                END IF
            END IF
            p = x + fkU&(10)
            IF text = "" THEN p = x + (w - fkU&(16)) \ 2
            IF mark <> "" THEN fkIcon mark, p, y + h \ 2, 0, fkgcInk: p = p + fkU&(23)
            fkText p, y + h \ 2, text, fkgBody, fkgcInk
            x = x + w + fkU&(2)
        END IF
    NEXT
    IF last < fkCount&(items) THEN
        FOR i = last + 1 TO fkCount&(items)
            one = fkItem$(items, i): p = INSTR(one, ":"): text = MID$(one, p + 1)
            IF text = "" THEN text = fkSay$(UCASE$(LEFT$(one, 1)) + MID$(one, 2, p - 2))
            IF one <> "-" OR rest <> "" THEN rest = rest + "|" + text ELSE last = i
        NEXT
        rest = MID$(rest, 2)
        IF fkgPickSlot = fkgS THEN
            fkgPickSlot = 0
            IF fkgPick > 0 THEN
                one = fkItem$(items, last + fkgPick): p = INSTR(one, ":"): result = MID$(one, p + 1)
                IF result = "" THEN result = LEFT$(one, p - 1)
            END IF
        END IF
        x = fkgW - b - fkU&(8)
        hot = fkgHover AND fkgMx >= x AND fkgMx < x + b
        IF hot THEN fkRound x, y + fkU&(5), b, b, fkgRound, fkMix~&(fkgcFace, fkgcInk, .07)
        fkIcon "more", x + (b - fkU&(16)) \ 2, y + h \ 2, 0, fkgcInk
        IF fkgPress AND hot THEN fkgGrab = last + 1
        IF hot AND fkgRelease <> 0 AND fkgActive = fkgS AND fkgGrab = last + 1 THEN
            w = fkMenuWidth&(rest)
            fkOpenPopup 2, rest, fkgW - w - fkU&(8), y + h, w, 0
        END IF
    END IF
    fkgDock = y + h
    fkDockColumn
    ToolBar$ = result
END FUNCTION

' Width of an item of a ToolBar with the space after it.
FUNCTION fkToolWidth& (item AS STRING)
    DIM w AS LONG, p AS LONG, text AS STRING
    IF item = "-" THEN fkToolWidth& = fkU&(9): EXIT FUNCTION
    p = INSTR(item, ":"): text = MID$(item, p + 1)
    w = fkU&(32)
    IF text <> "" THEN w = fkSpan&(text, fkgBody, LEN(text)) + 2 * fkU&(10)
    IF text <> "" AND p > 1 THEN w = w + fkU&(23)
    fkToolWidth& = w + fkU&(2)
END FUNCTION

' A line of text along the foot of the window. "Ready|Line 3|UTF-8" is three
' parts; all but the first are on the right.
SUB StatusBar (parts AS STRING)
    DIM h AS LONG, y AS LONG, x AS LONG, i AS LONG, one AS STRING, lay AS fkLayoutType
    h = fkU&(28): y = fkgH - h
    lay = fkgLay
    NextAt 0, y, fkgW, h
    fkPlain "statusbar", fkgW, h
    fkgLay = lay
    fkFill 0, y, fkgW, h, fkgcFace
    fkFill 0, y, fkgW, 1, fkgcLine
    x = fkgW - fkU&(12)
    FOR i = fkCount&(parts) TO 2 STEP -1
        one = fkItem$(parts, i)
        x = x - fkSpan&(one, fkgSmall, LEN(one))
        fkText x, y + h \ 2, one, fkgSmall, fkgcMuted
        x = x - fkU&(11)
        fkFill x, y + fkU&(7), 1, h - 2 * fkU&(7), fkgcLine
        x = x - fkU&(12)
    NEXT
    fkText fkU&(12), y + h \ 2, fkFit$(fkItem$(parts, 1), fkgSmall, x - fkU&(12)), fkgSmall, fkgcMuted
    fkgFootNew = h
END SUB

' Pages down the left side of the window: page = SideBar("home:Home|chart:Sales", page).
' The value is the number of the chosen one, from 1. The column starts beside it.
FUNCTION SideBar& (items AS STRING, value AS LONG, OPTIONAL w AS LONG = 0)
    DIM now AS LONG, n AS LONG, i AS LONG, y AS LONG, wide AS LONG, rh AS LONG, p AS LONG, x AS LONG, one AS STRING, mark AS STRING
    DIM ink AS _UNSIGNED LONG, hot AS LONG, r AS LONG
    wide = w
    IF wide <= 0 THEN wide = fkU&(180)
    n = fkCount&(items)
    NextAt 0, fkgDock, wide, fkgH - fkgDock - fkgFoot
    fkWidget "sidebar", items, wide, 0, -1
    now = value
    IF now < 1 THEN now = 1
    IF fkgFocused THEN
        IF fkTakeKey%(18432, 0) AND now > 1 THEN now = now - 1: fkgChanged = -1
        IF fkTakeKey%(20480, 0) AND now < n THEN now = now + 1: fkgChanged = -1
    END IF
    fkFill fkgX, fkgY, fkgWw, fkgHh, fkgcFace
    fkFill fkgX + fkgWw - 1, fkgY, 1, fkgHh, fkgcLine
    rh = fkU&(38): y = fkgY + fkU&(12): r = fkgRound + fkU&(2)
    FOR i = 1 TO n
        hot = fkgHover AND fkgMy >= y AND fkgMy < y + rh
        IF hot AND fkgPress AND now <> i THEN now = i: fkgChanged = -1
        y = y + rh + fkU&(2)
    NEXT
    ' the mark of the chosen page slides to it
    y = fkgY + CLNG(fkEase!(2, fkU&(12) + (now - 1) * (rh + fkU&(2)), .24))
    IF n > 0 THEN fkRound fkgX + fkU&(10), y, fkgWw - fkU&(20), rh, r, fkgcSoft
    y = fkgY + fkU&(12)
    FOR i = 1 TO n
        one = fkItem$(items, i): mark = ""
        p = INSTR(one, ":")
        IF p THEN mark = LEFT$(one, p - 1): one = MID$(one, p + 1)
        hot = fkgHover AND fkgMy >= y AND fkgMy < y + rh
        ink = fkgcInk
        IF i = now THEN
            fkRing fkgX + fkU&(10), y, fkgWw - fkU&(20), rh, r
            ink = fkMix~&(fkgcAccent, fkgcInk, .25)
        ELSEIF hot THEN
            fkRound fkgX + fkU&(10), y, fkgWw - fkU&(20), rh, r, fkMix~&(fkgcFace, fkgcInk, .06)
        END IF
        x = fkgX + fkU&(22)
        IF mark <> "" THEN fkIcon mark, x, y + rh \ 2, 0, ink: x = x + fkU&(27)
        fkText x, y + rh \ 2, fkFit$(one, fkgBody, fkgX + fkgWw - x - fkU&(16)), fkgBody, ink
        y = y + rh + fkU&(2)
    NEXT
    fkgDockX = fkgWw
    fkDockColumn
    IF fkgChanged THEN FormFade
    SideBar& = now
END FUNCTION

' A menu that opens where the user clicks with the right button on the last widget.
' It gives the chosen item, or "": pick$ = PopupMenu("Cut|Copy|-|Delete=Del").
FUNCTION PopupMenu$ (items AS STRING)
    DIM s AS LONG, keep AS LONG
    s = fkSlot&(fkgScope + "popupmenu:" + items)
    IF fkgPickSlot = s THEN
        PopupMenu$ = fkMenuPick$(items)
        fkgPickSlot = 0
    END IF
    IF fkgRight AND fkgPopup = 0 AND fkInside&(fkgLay.lastX, fkgLay.lastY, fkgLay.lastW, fkgLay.lastH) THEN
        fkTheme
        keep = fkgS: fkgS = s
        fkOpenPopup 2, items, fkgMx, fkgMy, fkMenuWidth&(items), 0
        fkgS = keep
    END IF
END FUNCTION

' -1 once every so many seconds: IF FormTimer(1) THEN clock$ = TIME$. Timers of the
' same length need an id to be told apart.
FUNCTION FormTimer% (seconds AS DOUBLE, OPTIONAL id AS STRING = "")
    DIM s AS LONG
    s = fkSlot&("formtimer:" + STR$(seconds) + ":" + id)
    IF fkgsTime(s) = 0 THEN fkgsTime(s) = fkgNow + seconds
    IF fkgNow >= fkgsTime(s) THEN
        fkgsTime(s) = fkgsTime(s) + seconds
        IF fkgsTime(s) < fkgNow THEN fkgsTime(s) = fkgNow + seconds ' the program was busy
        FormTimer% = -1
    END IF
END FUNCTION

'-------------------------------------------------------------------------------
' Icons
'-------------------------------------------------------------------------------

' The icon of the next button: NextIcon "save". With no text the button is only the icon.
SUB NextIcon (which AS STRING)
    fkgNextIcon = which
END SUB

' Draws an icon with its left edge at x and its middle at y; big <> 0 is twice as
' large. There are: new open save print cut copy paste undo redo find add remove
' delete edit ok close home settings user mail info warning question error left
' right up down play pause stop refresh calendar clock image chart table list star
' heart lock menu download upload cart and more; formkit_icons has many others.
SUB FormIcon (which AS STRING, x AS LONG, y AS LONG, ink AS _UNSIGNED LONG, OPTIONAL big AS LONG = 0)
    fkgMute = 0
    fkIcon which, x, y, big, ink
END SUB

' An icon of your own, or another shape for one there is: lines on a 16 by 16 grid.
' "2 8 14 8" is a line; more points make it longer, "|" starts another one, and
' "o 8 8 5" is a circle around (8, 8). A part that starts with "f " is filled.
' Or a path as in an SVG file, on its grid of 24 by 24: "M12 4L21 20H3Z". Before it may be
' "fill", "cut" (it is taken away from the parts before it) and how thick its lines are:
' "fill M2 2H22V22H2Z|cut 1.8 M6 12H18".
SUB FormNewIcon (which AS STRING, shape AS STRING)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO fkgIconN
        IF fkgIconName(i) = LCASE$(which) THEN EXIT FOR
    NEXT
    IF i > 64 THEN EXIT SUB
    IF i > fkgIconN THEN fkgIconN = i
    ' the images of its old shape are not used again
    IF fkgIconShape(i) <> shape OR fkgIconName(i) = "" THEN
        FOR n = 1 TO fkgStripN
            IF fkgtText(n) = CHR$(1) + LCASE$(which) THEN fkDropStrip n
        NEXT
    END IF
    fkgIconName(i) = LCASE$(which): fkgIconShape(i) = shape
END SUB

' The years that DateBox and CalendarBox show: FormYears "BE" is the Buddhist era of
' Thailand (2026 is 2569), "AD" the Christian one again. firstDay is the day a week
' starts with, "Mon" or "Sun"; without it "BE" starts with Monday and "AD" with Sunday.
' What the two give stays as it is: "2026-12-31".
SUB FormYears (era AS STRING, OPTIONAL firstDay AS STRING = "")
    DIM be AS LONG, d AS STRING
    be = (UCASE$(LTRIM$(RTRIM$(era))) = "BE")
    d = LCASE$(LEFT$(LTRIM$(firstDay), 3))
    fkgYears = 0: IF be THEN fkgYears = 543
    fkgMonday = (d = "mon" OR (be <> 0 AND d <> "sun"))
END SUB

' Another word for one that formkit itself shows: FormWord "Cancel", "Annuler".
' They are OK, Cancel, Yes, No, Open, Save, Choose, Name, Folder, Replace, the names
' of the months and Sun to Sat.
SUB FormWord (word AS STRING, shown AS STRING)
    DIM i AS LONG
    FOR i = 1 TO fkgWordN
        IF fkgWordOf(i) = LCASE$(word) THEN EXIT FOR
    NEXT
    IF i > 64 THEN EXIT SUB
    IF i > fkgWordN THEN fkgWordN = i
    fkgWordOf(i) = LCASE$(word): fkgWordShown(i) = shown
END SUB

'-------------------------------------------------------------------------------
' Windows in the window
'-------------------------------------------------------------------------------

' A window of your own over the others, with any widgets; the rest waits until it is
' closed with DialogClose, Esc or its cross.
'   IF Button("Settings") THEN
'       DO WHILE DialogOpen("Settings", 360, 220)
'           who$ = TextBox("Name", who$)
'           IF PrimaryButton("OK") THEN DialogClose
'       LOOP
'   END IF
FUNCTION DialogOpen% (title AS STRING, w AS LONG, h AS LONG)
    DIM n AS LONG, x AS LONG, y AS LONG, wide AS LONG, high AS LONG, b AS LONG, hot AS LONG
    FOR n = fkgDlgN TO 1 STEP -1
        IF fkgdKey(n) = "win/" + title THEN EXIT FOR
    NEXT
    IF n > 0 THEN
        ' the loop of one over it was left with EXIT DO or EXIT FUNCTION
        DO WHILE fkgDlgN > n: fkDialogLeft: LOOP
        IF fkgPopup = 0 THEN IF fkTakeKey%(27, 0) THEN fkgdDone(n) = -1
        IF fkgQuit THEN fkgdDone(n) = -1
        fkFinishFrame
        IF fkgdDone(n) THEN fkDialogEnd: EXIT FUNCTION
    ELSE
        fkDialogBegin "win/" + title
        n = fkgDlgN
    END IF
    fkDialogFrame
    wide = w: high = h
    fkDialogBox title, wide, high, x, y
    b = fkU&(30)
    hot = (fkInside&(x + wide - b - fkU&(10), y + fkU&(13), b, b) AND fkgPopup = 0)
    IF hot THEN fkRound x + wide - b - fkU&(10), y + fkU&(13), b, b, fkgRound, fkMix~&(fkgcFace, fkgcInk, .08)
    IF hot AND fkgPress THEN fkgdDone(n) = -1
    fkIcon "close", x + wide - b - fkU&(10) + (b - fkU&(16)) \ 2, y + fkU&(13) + b \ 2, 0, fkgcMuted
    ColumnAt x + fkU&(20), y + fkU&(56), wide - 2 * fkU&(20)
    fkgLay.bottom = y + high - fkU&(20)
    DialogOpen% = -1
END FUNCTION

' Ends the loop of DialogOpen.
SUB DialogClose
    IF fkgDlgN > 0 THEN fkgdDone(fkgDlgN) = -1
END SUB

' Lets the user choose a file that exists, and gives its full name, or "" when
' cancelled. patterns is like "*.txt;*.bas": a * and how the name ends.
FUNCTION OpenBox$ (title AS STRING, OPTIONAL patterns AS STRING = "*", OPTIONAL folder AS STRING = "")
    OpenBox$ = fkFileBox$(title, 1, "", patterns, folder)
END FUNCTION

' Lets the user choose where to save: file is the name to start with. Asks before a
' file is replaced. Gives the full name, or "" when cancelled.
FUNCTION SaveBox$ (title AS STRING, OPTIONAL file AS STRING = "", OPTIONAL patterns AS STRING = "*", OPTIONAL folder AS STRING = "")
    SaveBox$ = fkFileBox$(title, 2, file, patterns, folder)
END FUNCTION

' Lets the user choose a folder, or gives "".
FUNCTION FolderBox$ (title AS STRING, OPTIONAL folder AS STRING = "")
    FolderBox$ = fkFileBox$(title, 3, "", "*", folder)
END FUNCTION

'-------------------------------------------------------------------------------
' Messages
'-------------------------------------------------------------------------------

' A message at the bottom of the window that goes away by itself.
SUB Toast (text AS STRING, OPTIONAL seconds AS DOUBLE = 2.5)
    IF fkgToastEnd <= fkgNow THEN fkgToastAt = fkgNow
    fkgToast = text: fkgToastKind = "": fkgToastDo = ""
    fkgToastEnd = fkgNow + seconds
END SUB

' Shows a message and waits until the user presses OK. icon is "" or the name of an
' icon: "info", "ok", "warning", "error".
SUB MsgBox (title AS STRING, text AS STRING, OPTIONAL icon AS STRING = "")
    DIM none AS STRING, answer AS LONG
    answer = fkDialog&(title, text, "OK", none, 0, icon)
END SUB

' Asks and waits for the answer: the number of the button chosen, from 1, or 0
' when the user pressed Esc or closed the window. The first button is the main one.
'   IF AskBox("Delete", "Delete this file?", "Delete|Cancel") = 1 THEN ...
FUNCTION AskBox& (title AS STRING, text AS STRING, OPTIONAL buttons AS STRING = "Yes|No", OPTIONAL icon AS STRING = "")
    DIM none AS STRING
    AskBox& = fkDialog&(title, text, buttons, none, 0, icon)
END FUNCTION

' Asks for a line of text and waits; value is the text to start with. It gives ""
' when the user pressed Cancel; IsCancelled tells that from an empty answer.
FUNCTION InputBox$ (title AS STRING, text AS STRING, OPTIONAL value AS STRING = "")
    DIM answer AS STRING
    answer = value
    fkgCancelled = (fkDialog&(title, text, "OK|Cancel", answer, -1, "") <> 1)
    IF fkgCancelled THEN answer = ""
    InputBox$ = answer
END FUNCTION

' -1 when the last InputBox, OpenBox, SaveBox or FolderBox was cancelled.
FUNCTION IsCancelled%
    IsCancelled% = (fkgCancelled <> 0)
END FUNCTION

'-------------------------------------------------------------------------------
' More fields
'-------------------------------------------------------------------------------

' The files that were dropped on the window since the last frame.
SUB fkTakeDrop
    DIM i AS LONG, n AS LONG
    fkgDrop = "": fkgDropPlaces = fkgDropNew: fkgDropNew = 0
    n = _TOTALDROPPEDFILES
    IF n < 1 THEN EXIT SUB
    FOR i = 1 TO n
        IF i > 1 THEN fkgDrop = fkgDrop + "|"
        fkgDrop = fkgDrop + _DROPPEDFILE(i)
    NEXT
    _FINISHDROP
END SUB

'-------------------------------------------------------------------------------
' Commands, notices and shortcuts
'-------------------------------------------------------------------------------

' The toast of ToastBox, for fkFinishFrame.
SUB fkDrawToast
    DIM w AS LONG, h AS LONG, x AS LONG, y AS LONG, show AS STRING, ink AS _UNSIGNED LONG, bw AS LONG, hot AS LONG, mark AS STRING
    mark = fkgToastKind: ink = fkStateInk~&(mark)
    IF mark <> "ok" AND mark <> "warning" AND mark <> "error" THEN mark = "info": ink = fkgcAccent
    IF fkgToastDo <> "" THEN bw = fkSpan&(fkgToastDo, fkgBold, LEN(fkgToastDo)) + fkU&(24)
    show = fkFit$(fkgToast, fkgBody, fkgW - fkU&(100) - bw)
    w = fkSpan&(show, fkgBody, LEN(show)) + fkU&(60) + bw: h = fkU&(44)
    x = (fkgW - w) \ 2: y = fkgH - h - fkU&(18)
    y = y + CLNG((h + fkU&(20)) * (1 - fkPart!(fkgToastAt, .3)))
    IF fkgToastEnd - fkgNow < .15 AND fkgMotion > 0 THEN y = y + CLNG((.15 - (fkgToastEnd - fkgNow)) * 400)
    fkShadowBox x, y, w, h, fkU&(8), fkU&(7)
    fkBox x, y, w, h, fkU&(8), fkgcFace, fkMix~&(fkgcLine, ink, .5)
    fkFill x, y + fkU&(8), fkU&(4), h - 2 * fkU&(8), ink
    fkIconAt mark, x + fkU&(15), y + h \ 2, fkU&(18), ink
    fkText x + fkU&(42), y + h \ 2, show, fkgBody, fkgcInk
    fkShield x, y, w, h
    IF fkgToastDo <> "" THEN
        hot = (fkgMx >= x + w - bw - fkU&(6) AND fkgMx < x + w AND fkgMy >= y AND fkgMy < y + h)
        IF hot THEN fkRound x + w - bw - fkU&(6), y + fkU&(7), bw, h - 2 * fkU&(7), fkU&(5), fkgcSoft
        fkTextIn fkgToastDo, x + w - bw - fkU&(6), bw, y + h \ 2, fkgBold, fkgcAccent, 1
        IF (hot <> 0 AND fkgPress <> 0) OR fkTakeKey%(16896, 0) <> 0 THEN fkgToastHit = -1: fkgToastEnd = 0
    END IF
END SUB

'-------------------------------------------------------------------------------
' Widgets of your own
'-------------------------------------------------------------------------------

' The mouse in this frame, in pixels of the window.
FUNCTION FormMouseX&
    FormMouseX& = fkgMx
END FUNCTION

FUNCTION FormMouseY&
    FormMouseY& = fkgMy
END FUNCTION

' "down", "pressed" (in this frame), "released", "double" or "right": -1 when it is so.
FUNCTION FormMouse% (what AS STRING)
    SELECT CASE LCASE$(what)
        CASE "down": FormMouse% = (fkgDown <> 0)
        CASE "pressed": FormMouse% = (fkgPress <> 0)
        CASE "released": FormMouse% = (fkgRelease <> 0)
        CASE "double": FormMouse% = (fkgDouble <> 0)
        CASE "right": FormMouse% = (fkgRight <> 0)
    END SELECT
END FUNCTION

' How far the wheel was turned over the last widget, below 0 for up; the page does not move.
FUNCTION WidgetWheel&
    IF fkgHover THEN WidgetWheel& = fkgWheel: fkgWheel = 0
END FUNCTION

' -1 when a key was pressed while the last widget has the keyboard: IF WidgetKey("Left") THEN ...
FUNCTION WidgetKey% (keys AS STRING)
    IF fkgFocused THEN WidgetKey% = fkShortcut&(keys)
END FUNCTION

' The letters that were typed in this frame into the last widget.
FUNCTION WidgetTyped$
    DIM i AS LONG, r AS STRING
    IF fkgFocused = 0 THEN EXIT FUNCTION
    FOR i = 1 TO fkgKeyN
        IF (fkgKeyMod(i) AND 6) = 0 THEN
            IF fkgKey(i) >= 32 AND fkgKey(i) < 127 THEN
                r = r + CHR$(fkgKey(i)): fkgKey(i) = 0
            ELSEIF fkgKey(i) >= &H40000000 THEN
                r = r + fkUtf8$(fkgKey(i) - &H40000000): fkgKey(i) = 0
            END IF
        END IF
    NEXT
    WidgetTyped$ = r
END FUNCTION

' A value of the last widget that goes softly to target: k = WidgetEase(on * 100).
FUNCTION WidgetEase# (target AS DOUBLE, OPTIONAL seconds AS DOUBLE = .16)
    IF fkgS < 1 THEN WidgetEase# = target ELSE WidgetEase# = fkEase!(3, target, seconds)
END FUNCTION

' A colour of the last widget with its styles and its state: "face", "ink", "line", "accent",
' "muted", "good", "bad", "warn", "soft" (a chosen row) or "onaccent" (text on the accent).
FUNCTION WidgetColor~& (name AS STRING)
    SELECT CASE LCASE$(name)
        CASE "face": WidgetColor~& = fkShade~&(fkgcFace)
        CASE "accent": WidgetColor~& = fkShade~&(fkgcAccent)
        CASE "line": WidgetColor~& = fkEdge~&
        CASE "muted": WidgetColor~& = fkgcMuted
        CASE "good": WidgetColor~& = fkgcGood
        CASE "bad": WidgetColor~& = fkgcBad
        CASE "warn": WidgetColor~& = fkgcWarn
        CASE "soft": WidgetColor~& = fkgcSoft
        CASE "onaccent": WidgetColor~& = fkgcOnAccent
        CASE "back": WidgetColor~& = fkgcBack
        CASE ELSE: WidgetColor~& = fkInk~&
    END SELECT
END FUNCTION

' The shape of the mouse over the last widget: "link", "text", "crosshair", "horizontal",
' "vertical", "move", "default".
SUB WidgetCursor (shape AS STRING)
    IF fkgHover = 0 AND fkgActive <> fkgS THEN EXIT SUB
    SELECT CASE UCASE$(shape)
        CASE "LINK", "TEXT", "CROSSHAIR", "HORIZONTAL", "VERTICAL", "DEFAULT": fkCursor UCASE$(shape)
        CASE "MOVE": fkCursor "LINK"
    END SELECT
END SUB

' Draws the box, the shadow and the border that the styles of the last widget ask for, and
' the ring of the keyboard round it. The box of a button is this.
SUB WidgetBox (OPTIONAL fill AS _UNSIGNED LONG = 0)
    DIM ink AS _UNSIGNED LONG
    fkgMute = 0: ink = fill
    IF ink = 0 THEN ink = fkShade~&(fkgcFace)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, ink, fkEdge~&
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
END SUB

' part of the way from one colour to another, 0 to 1.
FUNCTION FormMix~& (a AS _UNSIGNED LONG, b AS _UNSIGNED LONG, part AS DOUBLE)
    FormMix~& = fkMix~&(a, b, fkClamp#(part, 0, 1))
END FUNCTION

' A box that goes from one colour to another, "down" or "across", with round corners.
SUB FormGradient (x AS LONG, y AS LONG, w AS LONG, h AS LONG, ink1 AS _UNSIGNED LONG, ink2 AS _UNSIGNED LONG, OPTIONAL way AS STRING = "down", OPTIONAL corner AS LONG = 0)
    DIM r(1 TO 4) AS LONG, i AS LONG
    fkgMute = 0
    FOR i = 1 TO 4: r(i) = fkRadius&(w, h, corner): NEXT
    fkShapeFill x, y, w, h, r(), ink1, ink2, (LCASE$(way) = "across")
END SUB

' A soft shadow round a box that is drawn after it.
SUB FormShadow (x AS LONG, y AS LONG, w AS LONG, h AS LONG, OPTIONAL corner AS LONG = 6, OPTIONAL size AS LONG = 8)
    fkgMute = 0
    fkShadowBox x, y, w, h, corner, fkClamp#(size, 0, 40)
END SUB

' A part of a ring, or of a disc when thick is not less than radius: from and till are degrees,
' 0 above and then clockwise.
SUB FormArc (x AS SINGLE, y AS SINGLE, radius AS SINGLE, from AS SINGLE, till AS SINGLE, thick AS SINGLE, ink AS _UNSIGNED LONG)
    fkgMute = 0
    fkArc x, y, radius, from, till, thick, ink
END SUB

' A filled shape; points is "x,y|x,y|x,y".
SUB FormPolygon (points AS STRING, ink AS _UNSIGNED LONG)
    DIM n AS LONG, i AS LONG, m AS LONG
    REDIM part(1 TO 1) AS STRING
    fkgMute = 0
    fkSplit points, part(), n
    IF n < 3 THEN EXIT SUB
    REDIM px(1 TO n) AS SINGLE, py(1 TO n) AS SINGLE
    FOR i = 1 TO n
        m = INSTR(part(i), ",")
        px(i) = VAL(part(i)): py(i) = VAL(MID$(part(i), m + 1))
    NEXT
    fkPoly px(), py(), n, ink
END SUB

' From here on the Form drawing and the widgets show only in this part of the window, until
' FormClipOff.
SUB FormClipOn (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    fkPush
    fkClip x, y, w, h
END SUB

SUB FormClipOff
    DIM lay AS fkLayoutType, i AS LONG
    DIM rowW(1 TO 32) AS LONG
    ' only the clipping goes back, not the layout
    lay = fkgLay
    FOR i = 1 TO 32: rowW(i) = fkgRowW(i): NEXT
    fkPop
    fkgLay = lay
    FOR i = 1 TO 32: fkgRowW(i) = rowW(i): NEXT
END SUB

'===============================================================================
' Inside the module: frames, input, the parts of a widget
'===============================================================================

' A length at the 16-pixel text size, scaled to the size in use.
FUNCTION fkU& (n AS LONG)
    fkU& = (n * fkgPx + 8) \ 16
END FUNCTION

SUB fkStartFrame
    DIM t AS DOUBLE, w AS LONG, h AS LONG
    IF fkgOpen = 0 THEN Form "", 640, 480
    t = TIMER(.001)
    IF t < fkgClock THEN fkgClock = fkgClock - 86400 ' midnight
    fkgTick = t - fkgClock
    fkgNow = fkgNow + fkgTick
    IF fkgTick > .05 THEN fkgTick = .05
    fkgClock = t
    fkgFrame = fkgFrame + 1
    fkgSlotHint = 0: fkgStripHint = 0: fkgOrderN = 0: fkgTipSeen = 0
    fkgShape = "DEFAULT"
    fkClearNext
    fkgLate = 0: fkgLaterN = 0: fkgGroupN = 0: fkgMovedA = 0: fkgMovedB = 0: fkgGone = 0
    IF fkgOverNew + fkgOverN > 0 THEN fkTurnOver
    IF fkgDropOn THEN fkTakeDrop
    IF _RESIZE THEN
        w = _RESIZEWIDTH: h = _RESIZEHEIGHT
        IF w >= 64 AND h >= 64 AND (w <> fkgW OR h <> fkgH) THEN
            fkgW = w: fkgH = h: fkgSizedAt = fkgNow
            fkNewScreen
        END IF
    END IF
    fkPoll
    _DEST fkgCanvas
    fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = fkgW - 1: fkgClipY2 = fkgH - 1
END SUB

' What lay over other widgets in the last frame counts in this one.
SUB fkTurnOver
    DIM i AS LONG, j AS LONG
    fkgOverN = fkgOverNew: fkgOverNew = 0
    FOR i = 1 TO fkgOverN
        FOR j = 1 TO 4: fkgOverBox(i, j) = fkgOverBox(i, j + 4): NEXT
    NEXT
END SUB

' -1 when the mouse is on something that lies over the widget being placed.
FUNCTION fkCovered%
    DIM i AS LONG
    IF fkgOverMine THEN EXIT FUNCTION
    FOR i = 1 TO fkgOverN
        IF fkgMx >= fkgOverBox(i, 1) AND fkgMx < fkgOverBox(i, 1) + fkgOverBox(i, 3) AND fkgMy >= fkgOverBox(i, 2) AND fkgMy < fkgOverBox(i, 2) + fkgOverBox(i, 4) THEN fkCovered% = -1
    NEXT
END FUNCTION

' The window, and the image everything is drawn on first, at the size of fkgW, fkgH.
SUB fkNewScreen
    DIM old AS LONG
    old = fkgScreen
    fkgScreen = fkPage&(fkgW, fkgH)
    SCREEN fkgScreen
    _DEST 0
    IF old < -1 THEN _FREEIMAGE old
    IF fkgCanvas < -1 THEN _FREEIMAGE fkgCanvas
    fkgCanvas = fkPage&(fkgW, fkgH)
END SUB

' An image that the graphics card draws where there is one (a hardware image).
FUNCTION fkPage& (w AS LONG, h AS LONG)
    DIM plain AS LONG
    plain = _NEWIMAGE(w, h, 32)
    ' QBNex 2.3.1 can give -1, which stands for no image: that one is left alone
    IF plain = -1 THEN plain = _NEWIMAGE(w, h, 32)
    fkPage& = _COPYIMAGE(plain, 33)
    _FREEIMAGE plain
END FUNCTION

SUB fkFinishFrame
    DIM i AS LONG, n AS LONG, back AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG, show AS STRING
    fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = fkgW - 1: fkgClipY2 = fkgH - 1
    _DEST fkgCanvas
    fkgMute = 0
    fkTheme
    IF fkgPopup THEN fkPopupFrame: fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = fkgW - 1: fkgClipY2 = fkgH - 1
    IF fkgToastEnd > fkgNow AND fkgToastKind = "" THEN
        show = fkFit$(fkgToast, fkgBody, fkgW - fkU&(72))
        w = fkSpan&(show, fkgBody, LEN(show)) + fkU&(36): h = fkU&(38)
        x = (fkgW - w) \ 2: y = fkgH - h - fkU&(18)
        y = y + CLNG((h + fkU&(20)) * (1 - fkPart!(fkgToastAt, .3)))
        IF fkgToastEnd - fkgNow < .15 AND fkgMotion > 0 THEN y = y + CLNG((.15 - (fkgToastEnd - fkgNow)) * 400)
        fkRound x, y, w, h, h \ 2, fkgcInk
        fkText x + fkU&(18), y + h \ 2, show, fkgBody, fkgcFace
    END IF
    IF fkgToastEnd > fkgNow AND fkgToastKind <> "" THEN fkDrawToast
    ' the tip of the widget under the mouse, after half a second
    IF fkgTipSeen = 0 THEN fkgTipSlot = 0
    IF fkgTipSeen AND fkgNow - fkgTipAt > .5 AND fkgPopup = 0 THEN
        show = fkFit$(fkgTip, fkgSmall, fkgW - fkU&(24))
        w = fkSpan&(show, fkgSmall, LEN(show)) + fkU&(16): h = fkU&(26)
        x = fkgMx + fkU&(10): y = fkgMy + fkU&(20)
        IF x + w > fkgW - 4 THEN x = fkgW - 4 - w
        IF y + h > fkgH - 4 THEN y = fkgMy - h - fkU&(6)
        fkRound x, y, w, h, fkU&(4), fkgcInk
        fkText x + fkU&(8), y + h \ 2, show, fkgSmall, fkgcFace
    END IF
    ' Tab and Shift+Tab walk through the widgets in the order they were drawn
    FOR i = 1 TO fkgLaterN
        IF fkgOrderN < UBOUND(fkgOrder) THEN fkgOrderN = fkgOrderN + 1: fkgOrder(fkgOrderN) = fkgLater(i)
    NEXT
    FOR i = 1 TO fkgKeyN
        IF fkgKey(i) = 9 AND fkgPopup = 0 AND fkgOrderN > 0 THEN
            back = fkgKeyMod(i) AND 1
            FOR n = fkgOrderN TO 1 STEP -1
                IF fkgOrder(n) = fkgFocus THEN EXIT FOR
            NEXT
            IF back THEN
                n = n - 1
                IF n < 1 THEN n = fkgOrderN
            ELSE
                n = n + 1
                IF n > fkgOrderN THEN n = 1
            END IF
            fkgFocus = fkgOrder(n)
            fkgsAnchor(fkgFocus) = 0: fkgsCaret(fkgFocus) = 2000000000 ' all of a text box is selected
            fkgByKey = -1: fkgCaretAt = fkgNow: fkgTabFrame = fkgFrame
        END IF
    NEXT
    ' a dialog starts at its first widget
    IF fkgDlgN > 0 AND fkgFocus = 0 AND fkgOrderN > 0 THEN IF fkgdTurn(fkgDlgN) = 1 THEN fkgFocus = fkgOrder(1): fkgsAnchor(fkgFocus) = 0: fkgsCaret(fkgFocus) = 2000000000
    IF fkgFocus THEN
        IF fkgsFrame(fkgFocus) <> fkgFrame THEN fkgFocus = 0
    END IF
    ' a press on nothing takes the keyboard away
    IF fkgPress AND fkgActive = 0 AND fkgPopup = 0 THEN fkgFocus = 0
    IF fkgDown = 0 THEN fkgActive = 0: fkgPart = 0
    IF fkgShape <> fkgCursor THEN _MOUSESHOW fkgShape: fkgCursor = fkgShape
    _DEST 0
    ' when nothing shines through it, copying is faster than blending
    IF _ALPHA32(fkgtColor(1)) = 255 THEN _DONTBLEND 0
    _PUTIMAGE (0, 0), fkgCanvas, 0
    _BLEND 0
    IF fkgClean < -1 THEN _FREEIMAGE fkgClean: fkgClean = 0
    IF fkgFadeImg < -1 THEN fkgClean = _COPYIMAGE(fkgCanvas, 32)
    fkDrawFade
    _DISPLAY
    IF fkgNow - fkgBusyAt < 2 OR fkgToastEnd > fkgNow THEN _LIMIT 60 ELSE _LIMIT 30
END SUB

' Forgets the Next... statements.
SUB fkClearNext
    fkgNext = fkgNoNext
    fkgNextHint = "": fkgNextTip = "": fkgNextId = "": fkgNextStyle = ""
    fkgNextIcon = "": fkgNextList = "": fkgNextMask = ""
    fkgNextState = "": fkgNextNote = "": fkgNextGrow = 0: fkgNextBare = 0: fkgMute = 0: fkgSpanW = 0: fkgSpanH = 0
END SUB

' Reads the mouse up to the next press or release, so that a quick click is not
' lost, and all the keys.
SUB fkPoll
    DIM k AS LONG, b AS LONG, x AS LONG, y AS LONG, more AS LONG
    fkgPress = 0: fkgRelease = 0: fkgRight = 0: fkgWheel = 0: fkgDouble = 0: fkgKeyN = 0
    DO WHILE _MOUSEINPUT
        x = _MOUSEX: y = _MOUSEY
        IF x <> fkgMx OR y <> fkgMy THEN fkgBusyAt = fkgNow: fkgTipAt = fkgNow
        fkgMx = x: fkgMy = y
        fkgWheel = fkgWheel + _MOUSEWHEEL
        IF _MOUSEBUTTON(2) <> fkgRightDown THEN
            fkgRightDown = _MOUSEBUTTON(2)
            fkgRight = fkgRightDown
            IF fkgRight THEN more = -1: EXIT DO
        END IF
        b = _MOUSEBUTTON(1)
        IF b <> fkgDown THEN
            fkgDown = b
            IF b THEN
                fkgPress = -1
                fkgByKey = 0
                fkgDouble = (fkgNow - fkgPressAt < .4 AND ABS(x - fkgPressX) < 5 AND ABS(y - fkgPressY) < 5)
                fkgPressAt = fkgNow: fkgPressX = x: fkgPressY = y
                IF fkgDouble THEN fkgPressAt = -1
            ELSE
                fkgRelease = -1
            END IF
            more = -1
            EXIT DO
        END IF
    LOOP
    IF fkgWheel <> 0 OR fkgDown <> 0 OR fkgRelease <> 0 THEN fkgBusyAt = fkgNow
    ' Keys typed right after a click belong to what was clicked: they wait for the
    ' next frame, when no click is left. Arrows, Tab, Enter and the like are read one
    ' in a frame, so that the keys after them go where they led.
    ' What was done before the window was closed comes first.
    IF _EXIT THEN fkgLeaving = -1
    IF more THEN EXIT SUB
    ' the shift keys are followed key by key: they may be up again by now
    DO WHILE fkgKeyN < fkgMaxKeys
        k = _KEYHIT
        IF k = 0 THEN
            IF fkgLeaving THEN fkgQuit = -1: fkgLeaving = 0
            EXIT DO
        END IF
        fkgBusyAt = fkgNow
        SELECT CASE ABS(k)
            CASE 100303, 100304: fkgMod = (fkgMod AND 6) OR (1 AND (k > 0))
            CASE 100305, 100306, 100309, 100310: fkgMod = (fkgMod AND 5) OR (2 AND (k > 0)) ' Ctrl, and Command on a Mac
            CASE 100307, 100308: fkgMod = (fkgMod AND 3) OR (4 AND (k > 0))
            CASE ELSE
                ' with the Thai keyboard Ctrl+S comes as Ctrl and the letter on the S key
                IF k >= &H40000000 AND ((fkgMod AND 6) = 2 OR (fkgMod AND 6) = 4) THEN k = fkLatinKey&(k)
                IF k > 0 THEN fkgKeyN = fkgKeyN + 1: fkgKey(fkgKeyN) = k: fkgKeyMod(fkgKeyN) = fkgMod
                IF k > 0 AND k < &H40000000 AND (k < 32 OR k > 126) THEN EXIT DO
        END SELECT
    LOOP
END SUB

' The Latin letter or sign on the key of a Thai one (the Kedmanee layout), or k itself.
FUNCTION fkLatinKey& (k AS LONG)
    DIM p AS LONG
    fkLatinKey& = k
    p = k - &H40000000 - &HE00
    IF p < 1 OR p > 89 THEN EXIT FUNCTION
    ' the keys of U+0E01 to U+0E59; a space is a letter that has none
    p = ASC("d-\8\s'0c=;gped[r,if95mto[xz/ra4,pia]/;lkls.vvotykebu7n66b    7gcf.w1qhjhujny  q2345890-=", p)
    IF p <> 32 THEN fkLatinKey& = p
END FUNCTION

' -1 when the key code was pressed with exactly these modifiers (1 Shift, 2 Ctrl,
' 4 Alt); the key is used up.
FUNCTION fkTakeKey% (code AS LONG, mods AS LONG)
    DIM i AS LONG
    FOR i = 1 TO fkgKeyN
        IF fkgKey(i) = code AND fkgKeyMod(i) = mods THEN
            fkgKey(i) = 0
            fkTakeKey% = -1
            EXIT FUNCTION
        END IF
    NEXT
    fkTakeKey% = 0
END FUNCTION

' fkTakeKey for a shortcut in words: "Ctrl+Shift+S", "F5", "Del".
FUNCTION fkShortcut& (keys AS STRING)
    DIM rest AS STRING, mods AS LONG, code AS LONG, p AS LONG, i AS LONG, k AS LONG
    rest = UCASE$(LTRIM$(RTRIM$(keys)))
    DO
        p = INSTR(2, rest, "+")
        IF p = 0 OR p = LEN(rest) THEN EXIT DO
        SELECT CASE LEFT$(rest, p - 1)
            CASE "SHIFT": mods = mods OR 1
            CASE "CTRL": mods = mods OR 2
            CASE "ALT": mods = mods OR 4
        END SELECT
        rest = MID$(rest, p + 1)
    LOOP
    SELECT CASE rest
        CASE "": EXIT FUNCTION
        CASE "ENTER": code = 13
        CASE "ESC": code = 27
        CASE "TAB": code = 9
        CASE "SPACE": code = 32
        CASE "BACKSPACE": code = 8
        CASE "DEL", "DELETE": code = 21248
        CASE "INS", "INSERT": code = 20992
        CASE "HOME": code = 18176
        CASE "END": code = 20224
        CASE "PGUP": code = 18688
        CASE "PGDN": code = 20736
        CASE "UP": code = 18432
        CASE "DOWN": code = 20480
        CASE "LEFT": code = 19200
        CASE "RIGHT": code = 19712
        CASE "F11": code = 34048
        CASE "F12": code = 34304
        CASE "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10": code = 15104 + 256 * (VAL(MID$(rest, 2)) - 1)
        CASE ELSE: IF LEN(rest) = 1 THEN code = ASC(rest)
    END SELECT
    IF code = 0 THEN EXIT FUNCTION
    FOR i = 1 TO fkgKeyN
        k = fkgKey(i)
        IF k >= 97 AND k <= 122 THEN k = k - 32
        ' a sign such as + or * may need Shift on this keyboard
        IF k = code AND (fkgKeyMod(i) = mods OR (mods = 0 AND fkgKeyMod(i) = 1 AND code > 32 AND code < 65)) THEN
            fkgKey(i) = 0
            fkShortcut& = -1
            EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' Finds the place where the state of a widget (its cursor, its scroll position) is
' kept from frame to frame. Widgets come in about the same order every frame, so
' the place after the last one is tried first.
FUNCTION fkSlot& (key AS STRING)
    DIM i AS LONG, best AS LONG
    i = fkgSlotHint + 1
    IF i <= fkgSlotN THEN
        IF fkgsFrame(i) <> fkgFrame THEN IF fkgsKey(i) = key THEN best = i
    END IF
    IF best = 0 THEN
        FOR i = 1 TO fkgSlotN
            IF fkgsFrame(i) <> fkgFrame THEN IF fkgsKey(i) = key THEN best = i: EXIT FOR
        NEXT
    END IF
    IF best = 0 THEN
        IF fkgSlotN >= fkgMaxSlots THEN
            best = 1
            FOR i = 2 TO fkgSlotN
                IF fkgsFrame(i) < fkgsFrame(best) THEN best = i
            NEXT
            ' one that is on the page now is not given away
            IF fkgsFrame(best) >= fkgFrame - 1 THEN best = 0
        END IF
        IF best = 0 THEN
            fkgSlotN = fkgSlotN + 1: best = fkgSlotN
            IF fkgSlotN > UBOUND(fkgsKey) THEN fkMoreSlots fkgSlotN * 2
        END IF
        fkgsKey(best) = key: fkgsFrame(best) = -9
        fkgsCaret(best) = 0: fkgsAnchor(best) = 0: fkgsScroll(best) = 0: fkgsMemo(best) = "": fkgsTime(best) = 0: fkgsGlide(best) = 0
        fkgsFrom(best) = 0: fkgsTo(best) = 0: fkgsLong(best) = 0
    END IF
    ' it was not there in the last frame
    fkgFresh = (fkgsFrame(best) < fkgFrame - 1)
    fkgsFrame(best) = fkgFrame
    fkgSlotHint = best
    fkSlot& = best
END FUNCTION

' Makes room for n widgets.
SUB fkMoreSlots (n AS LONG)
    REDIM _PRESERVE fkgsKey(1 TO n) AS STRING
    REDIM _PRESERVE fkgsFrame(1 TO n) AS LONG
    REDIM _PRESERVE fkgsCaret(1 TO n) AS LONG
    REDIM _PRESERVE fkgsAnchor(1 TO n) AS LONG
    REDIM _PRESERVE fkgsScroll(1 TO n) AS LONG
    REDIM _PRESERVE fkgsMemo(1 TO n) AS STRING
    REDIM _PRESERVE fkgsTime(1 TO n) AS DOUBLE
    REDIM _PRESERVE fkgOrder(1 TO n) AS LONG
    REDIM _PRESERVE fkgsEase(1 TO 3, 1 TO n) AS SINGLE
    REDIM _PRESERVE fkgsFrom(1 TO n) AS DOUBLE
    REDIM _PRESERVE fkgsTo(1 TO n) AS DOUBLE
    REDIM _PRESERVE fkgsLong(1 TO n) AS DOUBLE
    REDIM _PRESERVE fkgsGlide(1 TO n) AS DOUBLE
END SUB

' Starts a widget: finds its state and its place, and what the mouse and the
' keyboard do to it. w = 0 is the whole width.
SUB fkWidget (kind AS STRING, text AS STRING, w AS LONG, h AS LONG, canFocus AS LONG)
    DIM inside AS LONG
    fkgChanged = 0: fkgSubmitted = 0: fkgHeader = 0: fkgHit = 0: fkgFocused = 0
    fkgGone = 0: fkgMovedA = 0: fkgMovedB = 0
    fkgKind = kind: fkgMute = 0
    fkLook kind
    IF fkgNextState <> "" THEN fkgcLine = fkStateInk~&(fkgNextState): fkgcAccent = fkgcLine
    IF fkgNextId <> "" THEN fkgS = fkSlot&(fkgScope + "#" + fkgNextId) ELSE fkgS = fkSlot&(fkgScope + kind + ":" + text)
    fkgIsNew = fkgFresh
    fkPlace w, h
    IF fkgNextEnter <> "" THEN fkEnter kind + STR$(fkgS)
    fkgOff = (fkgCur.dis <> 0)
    inside = fkInside&(fkgX, fkgY, fkgWw, fkgHh)
    IF fkgOverN > 0 AND inside <> 0 THEN IF fkCovered% THEN inside = 0
    fkgHover = (inside AND fkgPopup = 0 AND (fkgActive = 0 OR fkgActive = fkgS))
    fkTipHere fkgS
    fkgCurIcon = fkgNextIcon: fkgCurList = fkgNextList: fkgCurMask = fkgNextMask
    fkgNextIcon = "": fkgNextList = "": fkgNextMask = ""
    fkgCurGrow = fkgNextGrow: fkgNextGrow = 0
    IF fkgOff THEN
        fkgHover = 0
    ELSE
        IF fkgPress AND fkgHover THEN
            fkgActive = fkgS: fkgPart = 0
            IF canFocus THEN fkgFocus = fkgS
        END IF
        IF canFocus THEN
            IF fkgLate THEN
                IF fkgLaterN < 100 THEN fkgLaterN = fkgLaterN + 1: fkgLater(fkgLaterN) = fkgS
            ELSEIF fkgOrderN < UBOUND(fkgOrder) THEN
                fkgOrderN = fkgOrderN + 1: fkgOrder(fkgOrderN) = fkgS
            END IF
            ' while a menu is open the keys are for it
            fkgFocused = (fkgFocus = fkgS AND (fkgPopup = 0 OR fkgPopup = fkgS))
            ' Tab brings a widget of a scroll box into sight
            IF fkgFocused <> 0 AND fkgScrollSlot <> 0 AND fkgTabFrame = fkgFrame - 1 THEN
                IF fkgY < fkgScrollY THEN fkgsScroll(fkgScrollSlot) = fkgsScroll(fkgScrollSlot) - (fkgScrollY - fkgY) - fkU&(8)
                IF fkgY + fkgHh > fkgScrollY + fkgScrollH THEN fkgsScroll(fkgScrollSlot) = fkgsScroll(fkgScrollSlot) + fkgY + fkgHh - fkgScrollY - fkgScrollH + fkU&(8)
            END IF
        END IF
        SELECT CASE kind
            CASE "button", "primarybutton", "checkbox", "switchbox", "radiobutton", "combobox", "custombox", "linktext", "expandbox", "datebox", "colorbox"
                IF fkgRelease AND fkgActive = fkgS AND inside THEN fkgHit = -1
                IF fkgFocused AND fkgPopup = 0 THEN
                    IF fkTakeKey%(32, 0) THEN fkgHit = -1
                    IF fkTakeKey%(13, 0) THEN fkgHit = -1
                END IF
            CASE ELSE
                ' a widget that is a button, whatever its name is
                IF canFocus = 2 THEN
                    IF fkgRelease AND fkgActive = fkgS AND inside THEN fkgHit = -1
                    IF fkgFocused AND fkgPopup = 0 THEN IF fkTakeKey%(32, 0) OR fkTakeKey%(13, 0) THEN fkgHit = -1
                END IF
        END SELECT
    END IF
    ' how far its colours have gone towards those of the mouse over it
    fkgHeat = 0
    IF fkgHover THEN fkgHeat = .08
    IF fkgHover <> 0 AND fkgActive = fkgS AND fkgDown <> 0 THEN fkgHeat = .2
    fkgHeat = fkEase!(1, fkgHeat, .16)
    fkgNextHint = ""
    IF fkgStates <> "" THEN fkStates
    IF fkgNextBare THEN fkgMute = -1: fkgNextBare = 0
END SUB

' A widget that only shows something.
SUB fkPlain (kind AS STRING, w AS LONG, h AS LONG)
    fkgChanged = 0: fkgSubmitted = 0: fkgHeader = 0: fkgHit = 0: fkgFocused = 0: fkgOff = 0: fkgS = 0: fkgHeat = 0: fkgMute = 0
    fkLook kind
    fkPlace w, h
    IF fkgNextEnter <> "" THEN fkEnter kind + fkgNextId
    fkgHover = (fkInside&(fkgX, fkgY, fkgWw, fkgHh) AND fkgPopup = 0)
    fkTipHere -fkgX * 4096 - fkgY
    fkgCurIcon = fkgNextIcon: fkgNextIcon = ""
    fkgNextHint = ""
    IF fkgCur.dis THEN fkgOff = -1
    IF fkgNextBare THEN fkgMute = -1: fkgNextBare = 0
END SUB

' Shows the tip of the next widget when the mouse has rested on it; who tells one
' widget from another.
SUB fkTipHere (who AS LONG)
    IF fkgNextTip <> "" AND fkgHover THEN
        IF fkgTipSlot <> who THEN fkgTipSlot = who: fkgTipAt = fkgNow
        fkgTip = fkgNextTip
        fkgTipSeen = -1
    END IF
    fkgNextTip = "": fkgNextId = ""
END SUB

' -1 when the mouse is in the rectangle and nothing is cut off there.
FUNCTION fkInside& (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    fkInside& = (fkgMx >= x AND fkgMx < x + w AND fkgMy >= y AND fkgMy < y + h AND fkgMx >= fkgClipX1 AND fkgMx <= fkgClipX2 AND fkgMy >= fkgClipY1 AND fkgMy <= fkgClipY2)
END FUNCTION

' Width the next widget gets when it asks for all there is.
FUNCTION fkFlowWidth&
    DIM w AS LONG, n AS LONG, span AS LONG
    IF fkgNext.w > 0 THEN
        w = fkgNext.w
    ELSEIF fkgNext.at THEN
        w = fkgLay.w
    ELSEIF fkgLay.rowI < fkgLay.rowN THEN
        w = fkgRowW(fkgLay.rowI + 1)
    ELSEIF fkgLay.gridN THEN
        n = fkgLay.gridN: span = fkClamp#(fkgSpanW, 1, n)
        w = ((fkgLay.w - fkGap& * (n - 1)) \ n) * span + fkGap& * (span - 1)
    ELSEIF fkgLay.flow THEN
        w = fkgLay.w
    ELSEIF fkgLay.sameLine THEN
        w = fkgLay.x + fkgLay.w - (fkgLay.lastX + fkgLay.lastW + fkgLay.sameGap)
    ELSE
        w = fkgLay.w
    END IF
    IF w < fkU&(20) THEN w = fkU&(20)
    fkFlowWidth& = w
END FUNCTION

' The height of a button, the space between widgets, the height of a row of a list, and
' the space inside a widget whose usual one is n.
FUNCTION fkHi&
    fkHi& = fkU&(fkgHiN)
END FUNCTION

FUNCTION fkGap&
    IF fkgLay.gap THEN fkGap& = fkgLay.gap - 1 ELSE fkGap& = fkU&(fkgGapN)
END FUNCTION

FUNCTION fkRh&
    fkRh& = fkU&(fkgRowsN)
END FUNCTION

FUNCTION fkPad& (n AS LONG)
    IF fkgPad >= 0 THEN fkPad& = fkgPad ELSE fkPad& = fkU&(n)
END FUNCTION

' The height of a line of text of the widget.
FUNCTION fkLine&
    IF fkgLead THEN fkLine& = fkgLead: EXIT FUNCTION
    fkLine& = fkU&(23)
    IF fkgBody > 3 THEN
        ' its size is known when it is loaded: the screen font has only one
        IF fkgfMain(fkgBody) = 0 THEN fkLoadFont fkgBody
        fkLine& = fkgfPx(fkgBody) * 1.45
    END IF
END FUNCTION

' Decides where the widget goes (fkgX, fkgY, fkgWw, fkgHh) and moves the column on.
SUB fkPlace (w AS LONG, h AS LONG)
    DIM room AS LONG, level AS LONG, hi AS LONG, gap AS LONG, note AS LONG, wrapWas AS LONG, linesWas AS LONG, i AS LONG, ink AS _UNSIGNED LONG
    DIM m AS LONG
    hi = fkHi&: gap = fkGap&: m = fkgMargin
    fkgCur = fkgNext: fkgCurHint = fkgNextHint
    room = fkFlowWidth&
    fkgWw = room
    IF w > 0 AND fkgNext.w = 0 THEN
        ' a cell of a row is filled; elsewhere a widget takes what it needs
        IF (fkgLay.rowI >= fkgLay.rowN AND fkgLay.gridN = 0) OR fkgNext.at <> 0 THEN IF w + 2 * m < room THEN fkgWw = w + 2 * m
    END IF
    fkgHh = h + 2 * m
    IF fkgNext.h > 0 THEN fkgHh = fkgNext.h + 2 * m
    IF fkgNextNote <> "" THEN
        ' the message under it, whose lines are broken now
        wrapWas = fkgWrap: linesWas = fkgLineN
        fkWrap fkgNextNote, fkgSmall, room
        note = fkgLineN * fkU&(18) + fkU&(3)
    END IF
    ' what is lower than a button stands at the middle of one, not at its foot
    IF fkgHh < hi THEN level = (hi - fkgHh) \ 2
    IF fkgNext.at THEN
        fkgX = fkgNext.x: fkgY = fkgNext.y
    ELSEIF fkgLay.rowI < fkgLay.rowN THEN
        fkgX = fkgLay.rowX: fkgY = fkgLay.y
        IF fkgLay.rowH < hi THEN fkgLay.rowH = hi
        ' a button stands on the same line as the box of a field, not its label
        IF fkgHh < fkgLay.rowH THEN
            IF fkgLay.level = 0 THEN fkgY = fkgLay.y + fkgLay.rowH - fkgHh - level
            IF fkgLay.level = 1 THEN fkgY = fkgLay.y + (fkgLay.rowH - fkgHh) \ 2
        END IF
        IF fkgHh > fkgLay.rowH THEN fkgLay.rowH = fkgHh
        IF note > fkgLay.under THEN fkgLay.under = note
        fkgLay.rowI = fkgLay.rowI + 1
        fkgLay.rowX = fkgLay.rowX + fkgRowW(fkgLay.rowI) + gap
        IF fkgLay.rowI = fkgLay.rowN THEN fkCloseRow
    ELSEIF fkgLay.gridN THEN
        fkGridCell note
    ELSEIF fkgLay.flow THEN
        IF fkgLay.flowX > fkgLay.x AND fkgLay.flowX + fkgWw > fkgLay.x + fkgLay.w THEN
            fkgLay.y = fkgLay.y + fkgLay.flowH + gap: fkgLay.flowX = fkgLay.x: fkgLay.flowH = 0
        END IF
        fkgX = fkgLay.flowX: fkgY = fkgLay.y + level
        fkgLay.flowX = fkgLay.flowX + fkgWw + gap
        IF fkgHh + 2 * level + note > fkgLay.flowH THEN fkgLay.flowH = fkgHh + 2 * level + note
    ELSEIF fkgLay.sameLine THEN
        fkgX = fkgLay.lastX + fkgLay.lastW + fkgLay.sameGap
        IF fkgLay.lastH < hi THEN level = 0
        fkgY = fkgLay.lastY + fkgLay.lastH - fkgHh - level
        ' a higher one after a line of text has it at its middle
        IF fkgHh > fkgLay.lastH THEN fkgY = fkgLay.lastY
        IF fkgHh > fkgLay.lastH AND fkgHh - fkgLay.lastH <= fkU&(16) THEN fkgY = fkgLay.lastY - (fkgHh - fkgLay.lastH) \ 2
        IF fkgY + fkgHh + note + gap > fkgLay.y THEN fkgLay.y = fkgY + fkgHh + note + gap
    ELSE
        fkgX = fkgLay.x: fkgY = fkgLay.y
        IF fkgWw < fkgLay.w THEN fkgX = fkgX + (fkgLay.w - fkgWw) * fkgLay.side \ 2
        fkgLay.y = fkgLay.y + fkgHh + note + gap
    END IF
    fkgLay.sameLine = 0
    fkgLay.lastX = fkgX: fkgLay.lastY = fkgY: fkgLay.lastW = fkgWw: fkgLay.lastH = fkgHh
    IF m THEN fkgX = fkgX + m: fkgY = fkgY + m: fkgWw = fkgWw - 2 * m: fkgHh = fkgHh - 2 * m
    fkgNext = fkgNoNext: fkgSpanW = 0: fkgSpanH = 0
    IF note THEN
        ink = fkStateInk~&(fkgNextState)
        FOR i = 1 TO fkgLineN
            fkText fkgX, fkgY + fkgHh + fkU&(3) + (i - 1) * fkU&(18) + fkU&(9), MID$(fkgNextNote, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i)), fkgSmall, ink
        NEXT
        fkgWrap = wrapWas: fkgLineN = linesWas
        fkgNextNote = ""
    END IF
    fkgNextState = ""
END SUB

' The place of a widget in a grid. fkgRowW is the first free row of every column.
SUB fkGridCell (note AS LONG)
    DIM n AS LONG, span AS LONG, high AS LONG, gap AS LONG, cw AS LONG, row AS LONG, c AS LONG, i AS LONG, ok AS LONG
    n = fkgLay.gridN: gap = fkGap&
    span = fkClamp#(fkgSpanW, 1, n): high = fkClamp#(fkgSpanH, 1, 100)
    cw = (fkgLay.w - gap * (n - 1)) \ n
    IF fkgLay.gridH = 0 THEN
        ' rows as high as what is in them
        IF fkgLay.gridI + span > n THEN fkgLay.y = fkgLay.y + fkgLay.flowH + gap: fkgLay.gridI = 0: fkgLay.flowH = 0
        fkgX = fkgLay.x + fkgLay.gridI * (cw + gap): fkgY = fkgLay.y
        fkgLay.gridI = fkgLay.gridI + span
        IF fkgHh + note > fkgLay.flowH THEN fkgLay.flowH = fkgHh + note
        EXIT SUB
    END IF
    ' the first place, row by row, where it fits
    row = fkgLay.gridI
    DO
        FOR c = 1 TO n - span + 1
            ok = -1
            FOR i = c TO c + span - 1
                IF fkgRowW(i) > row THEN ok = 0: EXIT FOR
            NEXT
            IF ok THEN EXIT FOR
        NEXT
        IF ok THEN EXIT DO
        row = row + 1
    LOOP
    fkgLay.gridI = row
    FOR i = c TO c + span - 1: fkgRowW(i) = row + high: NEXT
    fkgX = fkgLay.x + (c - 1) * (cw + gap): fkgY = fkgLay.gridTop + row * (fkgLay.gridH + gap)
    IF fkgNext.h = 0 THEN fkgHh = high * fkgLay.gridH + (high - 1) * gap - note
    i = fkgY + high * (fkgLay.gridH + gap)
    IF i > fkgLay.y THEN fkgLay.y = i
END SUB

SUB fkCloseGrid
    IF fkgLay.gridN = 0 THEN EXIT SUB
    IF fkgLay.gridH = 0 AND fkgLay.flowH > 0 THEN fkgLay.y = fkgLay.y + fkgLay.flowH + fkGap&
    fkgLay.gridN = 0: fkgLay.flowH = 0
END SUB

' Ends a row, full or not.
SUB fkCloseRow
    fkCloseGrid
    IF fkgLay.rowN > 0 AND fkgLay.rowH > 0 THEN fkgLay.y = fkgLay.y + fkgLay.rowH + fkgLay.under + fkGap&
    fkgLay.rowN = 0: fkgLay.rowI = 0: fkgLay.rowH = 0: fkgLay.under = 0
END SUB

' The colour of "error", "warning", "ok" and the like.
FUNCTION fkStateInk~& (state AS STRING)
    SELECT CASE LCASE$(state)
        CASE "error", "bad": fkStateInk~& = fkgtColor(8)
        CASE "warning", "warn": fkStateInk~& = fkgtColor(9)
        CASE "ok", "good": fkStateInk~& = fkgtColor(7)
        CASE "info", "accent": fkStateInk~& = fkgtColor(6)
        CASE ELSE: fkStateInk~& = fkgtColor(4)
    END SELECT
END FUNCTION

' One line of text; usual is its font when no style says another.
SUB fkTextLine (kind AS STRING, text AS STRING, usual AS LONG, h AS LONG)
    DIM w AS LONG, x AS LONG, high AS LONG, show AS STRING, ink AS _UNSIGNED LONG, font AS LONG, style AS STRING, room AS LONG
    style = fkgNextStyle
    fkLook kind
    fkgNextStyle = style
    font = usual
    IF fkgBody <> fkgPlainFont THEN font = fkgBody
    high = fkU&(h)
    IF fkgLead THEN high = fkgLead
    IF fkgBody > 4 THEN IF fkgfPx(fkgBody) * 1.4 > high THEN high = fkgfPx(fkgBody) * 1.4
    w = fkSpan&(text, font, LEN(text))
    IF fkgNextIcon <> "" THEN room = fkU&(24)
    w = w + room
    IF w < 1 THEN w = 1
    IF fkgNext.align <> 0 OR w > fkFlowWidth& THEN w = 0
    fkPlain kind, w, high
    ink = fkgcInk
    IF usual = fkgSmall THEN ink = fkgcMuted
    IF fkgCur.hasInk THEN ink = fkgCur.ink
    show = fkFit$(text, font, fkgWw - room)
    x = fkgX
    IF fkgCur.align THEN x = x + (fkgWw - room - fkSpan&(show, font, LEN(show))) * fkgCur.align \ 2
    IF room THEN fkIcon fkgCurIcon, x, fkgY + fkgHh \ 2, 0, ink
    fkText x + room, fkgY + fkgHh \ 2, show, font, ink
END SUB

FUNCTION fkAnyButton% (text AS STRING, primary AS LONG)
    DIM kind AS STRING, w AS LONG, room AS LONG, key AS STRING
    kind = "button"
    IF primary THEN kind = "primarybutton"
    key = text
    w = fkSpan&(text, fkgBody, LEN(text)) + 2 * fkU&(18)
    IF fkgNextIcon <> "" THEN room = fkU&(24)
    IF room > 0 AND text = "" THEN room = fkU&(16): w = fkU&(24): key = fkgNextIcon
    ' a style may ask for another font, icon or space: it is looked at before the place is
    IF fkgStyleN > 0 OR fkgNextStyle <> "" THEN w = fkButtonWidth&(kind, text, w, room)
    fkWidget kind, key, w + room, fkHi&, -1
    fkPaintButton text, primary, 0
    fkAnyButton% = (fkgHit <> 0)
END FUNCTION

' The width of a button whose style has a font, an icon or a padding of its own; without
' them it is w.
FUNCTION fkButtonWidth& (kind AS STRING, text AS STRING, w AS LONG, room AS LONG)
    DIM keep AS STRING
    keep = fkgNextStyle
    fkLook kind
    fkgNextStyle = keep
    fkButtonWidth& = w
    IF fkgBody = fkgPlainFont AND fkgFancy = 0 THEN EXIT FUNCTION
    IF text <> "" THEN fkButtonWidth& = fkSpan&(text, fkgBody, LEN(text)) + 2 * fkPad&(18)
    IF fkgNextIcon = "" THEN fkgNextIcon = fkgIco: IF fkgIco <> "" THEN room = fkU&(24)
    IF fkgIcoPx > 0 AND fkgNextIcon <> "" THEN room = fkgIcoPx + fkU&(8)
END FUNCTION

' Draws the current widget as a button. look: 0 a plain one, 1 the main one, 2 without a box
' until the mouse is over it. lit is how much it is switched on, 0 to 1.
SUB fkPaintButton (text AS STRING, look AS LONG, lit AS SINGLE)
    DIM show AS STRING, ink AS _UNSIGNED LONG, r AS LONG, x AS LONG, room AS LONG, px AS LONG, face AS _UNSIGNED LONG, icoInk AS _UNSIGNED LONG
    r = fkgRound
    IF fkgCurIcon <> "" THEN
        px = fkU&(16): room = fkU&(24)
        IF fkgIcoPx THEN px = fkgIcoPx: room = px + fkU&(8)
        IF text = "" THEN room = px
    END IF
    IF look = 1 OR look = -1 THEN
        fkSkin fkgX, fkgY, fkgWw, fkgHh, r, fkShade~&(fkgcAccent), fkgcLine * ABS(fkgSolid)
        ink = fkgcOnAccent
    ELSE
        face = fkgcFace
        IF lit > 0 AND fkgFilled = 0 THEN face = fkMix~&(fkgcFace, fkgcSoft, lit)
        IF look = 2 AND lit = 0 AND fkgFilled = 0 THEN
            IF fkgHeat > 0 THEN fkRound fkgX, fkgY, fkgWw, fkgHh, r, fkMix~&(fkgcInk AND &HFFFFFF~&, fkgcInk, fkgHeat)
        ELSE
            fkSkin fkgX, fkgY, fkgWw, fkgHh, r, fkShade~&(face), fkMix~&(fkEdge~&, fkgcAccent, lit)
        END IF
        ink = fkInk~&
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, r
    show = fkFit$(text, fkgBody, fkgWw - fkU&(12) - room)
    x = fkgX + (fkgWw - room - fkSpan&(show, fkgBody, LEN(show))) \ 2
    icoInk = ink
    IF fkgIcoSet THEN icoInk = fkgIcoInk
    IF room THEN
        IF fkgIcoRight <> 0 AND text <> "" THEN
            fkIconAt fkgCurIcon, x + fkSpan&(show, fkgBody, LEN(show)) + room - px, fkgY + fkgHh \ 2, px, icoInk
            room = 0
        ELSE
            fkIconAt fkgCurIcon, x, fkgY + fkgHh \ 2, px, icoInk
        END IF
    END IF
    fkText x + room, fkgY + fkgHh \ 2, show, fkgBody, ink
END SUB

' The small text above a field.
SUB fkFieldLabel (text AS STRING)
    IF text <> "" THEN fkText fkgX, fkgY + fkU&(8), fkFit$(text, fkgSmall, fkgWw), fkgSmall, fkgcMuted
END SUB

'-------------------------------------------------------------------------------
' Parts that many widgets are made of
'-------------------------------------------------------------------------------

' -1 when the mouse is over a part of the current widget.
FUNCTION fkOver% (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    IF fkgHover THEN fkOver% = (fkgMx >= x AND fkgMx < x + w AND fkgMy >= y AND fkgMy < y + h)
END FUNCTION

FUNCTION fkMost& (a AS LONG, b AS LONG)
    IF a > b THEN fkMost& = a ELSE fkMost& = b
END FUNCTION

' What lies over other widgets: from the next frame on they do not feel the mouse there.
SUB fkShield (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    IF fkgOverNew >= 8 THEN EXIT SUB
    fkgOverNew = fkgOverNew + 1
    fkgOverBox(fkgOverNew, 5) = x: fkgOverBox(fkgOverNew, 6) = y: fkgOverBox(fkgOverNew, 7) = w: fkgOverBox(fkgOverNew, 8) = h
END SUB

' Text in a width of w pixels: align 0 is left, 1 in the middle, 2 right.
SUB fkTextIn (text AS STRING, x AS LONG, w AS LONG, y AS LONG, font AS LONG, ink AS _UNSIGNED LONG, align AS LONG)
    fkText x + (w - fkSpan&(text, font, LEN(text))) * align \ 2, y, text, font, ink
END SUB

' Black or white, what can be read on a colour.
FUNCTION fkOnInk~& (ink AS _UNSIGNED LONG)
    fkOnInk~& = _RGB32(255, 255, 255)
    IF _RED32(ink) * 3 + _GREEN32(ink) * 6 + _BLUE32(ink) > 1500 THEN fkOnInk~& = _RGB32(12, 17, 42)
END FUNCTION

' A filled circle with a smooth edge; the middle may lie between pixels.
SUB fkDisc (cx AS SINGLE, cy AS SINGLE, r AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x AS LONG, y AS LONG, d AS SINGLE, c AS SINGLE, a AS LONG, b AS LONG, half AS SINGLE
    IF r <= 0 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    FOR y = INT(cy - r) TO INT(cy + r) + 1
        d = y + .5 - cy
        ' the part of the line that is all inside
        half = (r - 1) * (r - 1) - d * d
        a = 0: b = -1
        IF half > 0 AND r > 1 THEN a = INT(cx - SQR(half)) + 1: b = INT(cx + SQR(half)) - 1
        IF b >= a THEN fkFill a, y, b - a + 1, 1, ink ELSE a = INT(cx) + 1: b = a - 1
        FOR x = a - 1 TO INT(cx - r) - 1 STEP -1
            c = r + .5 - SQR((x + .5 - cx) * (x + .5 - cx) + d * d)
            IF c > 1 THEN c = 1
            IF c > 0 THEN fkDot x, y, ink, CLNG(c * 255)
        NEXT
        FOR x = b + 1 TO INT(cx + r) + 1
            c = r + .5 - SQR((x + .5 - cx) * (x + .5 - cx) + d * d)
            IF c > 1 THEN c = 1
            IF c > 0 THEN fkDot x, y, ink, CLNG(c * 255)
        NEXT
    NEXT
END SUB

' An image that is made once and kept while it is in use, like a chart. made is -1 when it is
' new: then it is empty, and to be drawn.
FUNCTION fkMade& (key AS STRING, w AS LONG, h AS LONG, made AS LONG)
    DIM i AS LONG, n AS LONG, best AS LONG
    made = 0
    FOR i = 1 TO fkgMadeN
        IF fkgMadeKey(i) = key THEN n = i: EXIT FOR
    NEXT
    IF n = 0 THEN
        FOR i = 1 TO fkgMadeN
            IF fkgMadeUsed(i) < fkgFrame - 200 THEN best = i: EXIT FOR
        NEXT
        n = best
        IF n = 0 THEN
            fkgMadeN = fkgMadeN + 1: n = fkgMadeN
            IF n > UBOUND(fkgMadeKey) THEN
                REDIM _PRESERVE fkgMadeKey(1 TO n * 2) AS STRING
                REDIM _PRESERVE fkgMadeImg(1 TO n * 2) AS LONG
                REDIM _PRESERVE fkgMadeUsed(1 TO n * 2) AS LONG
            END IF
        END IF
        IF fkgMadeImg(n) < -1 THEN _FREEIMAGE fkgMadeImg(n)
        fkgMadeImg(n) = _NEWIMAGE(w, h, 32): fkgMadeKey(n) = key: made = -1
    END IF
    fkgMadeUsed(n) = fkgFrame
    fkMade& = fkgMadeImg(n)
END FUNCTION

' A part of a ring, r its outer radius: from and till in degrees, 0 above, clockwise.
SUB fkArc (cx AS SINGLE, cy AS SINGLE, r AS SINGLE, from AS SINGLE, till AS SINGLE, thick AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x AS LONG, y AS LONG, dx AS SINGLE, dy AS SINGLE, d AS SINGLE, c AS SINGLE, e AS SINGLE, inner AS SINGLE, sweep AS SINGLE, a AS SINGLE, start AS SINGLE
    DIM skip AS SINGLE, x1 AS LONG, x2 AS LONG, y1 AS LONG, y2 AS LONG, all AS LONG, key AS STRING, h AS LONG, img AS LONG, made AS LONG
    sweep = till - from: inner = r - thick
    IF r <= 0 OR sweep <= 0 OR _ALPHA32(ink) = 0 OR fkgMute <> 0 THEN EXIT SUB
    x1 = INT(cx - r) - 1: y1 = INT(cy - r) - 1
    IF fkgOldN = 0 AND r > 4 AND r < 400 THEN
        ' one that stays the same is kept as an image from the second time on
        key = MKS$(cx - x1) + MKS$(cy - y1) + MKS$(r) + MKS$(from) + MKS$(till) + MKS$(thick) + MKL$(ink)
        FOR x = 1 TO LEN(key): h = (h * 31 + ASC(key, x)) AND &HFFFF&: NEXT
        h = h AND 63
        IF fkgRing(h) = key THEN
            img = fkMade&(key, 2 * r + 4, 2 * r + 4, made)
            IF made THEN fkOnImage img: _DONTBLEND: fkArc cx - x1, cy - y1, r, from, till, thick, ink: _BLEND: fkOffImage
            fkPiece img, 0, 0, _WIDTH(img), _HEIGHT(img), x1, y1
            EXIT SUB
        END IF
        fkgRing(h) = key
    END IF
    all = (sweep >= 360): start = from - INT(from / 360) * 360
    x2 = INT(cx + r) + 1: y2 = INT(cy + r) + 1
    IF x1 < fkgClipX1 THEN x1 = fkgClipX1
    IF y1 < fkgClipY1 THEN y1 = fkgClipY1
    IF x2 > fkgClipX2 THEN x2 = fkgClipX2
    IF y2 > fkgClipY2 THEN y2 = fkgClipY2
    FOR y = y1 TO y2
        dy = y + .5 - cy
        ' the hole in the middle is jumped over
        skip = (inner - 1) * (inner - 1) - dy * dy
        IF inner <= 1 OR skip < 0 THEN skip = -1 ELSE skip = SQR(skip)
        FOR x = x1 TO x2
            dx = x + .5 - cx
            IF skip > 0 AND dx > -skip AND dx < skip THEN x = INT(cx + skip): dx = x + .5 - cx
            d = SQR(dx * dx + dy * dy)
            c = r + .5 - d
            IF d - inner + .5 < c THEN c = d - inner + .5
            IF c > 1 THEN c = 1
            IF c > 0 THEN
                IF all = 0 THEN
                    a = _ATAN2(dx, -dy) * 57.29578 - start
                    a = a - INT(a / 360) * 360
                    ' how many pixels it is from the nearer end
                    IF a <= sweep THEN
                        e = a: IF sweep - a < e THEN e = sweep - a
                        e = .5 + e * .01745329 * d
                    ELSE
                        e = a - sweep: IF 360 - a < e THEN e = 360 - a
                        e = .5 - e * .01745329 * d
                    END IF
                    IF e < 1 THEN c = c * e
                END IF
                IF c > 0 THEN fkDot x, y, ink, CLNG(c * 255)
            END IF
        NEXT
    NEXT
END SUB

' A filled shape with n corners, smooth at its edges.
SUB fkPoly (px() AS SINGLE, py() AS SINGLE, n AS LONG, ink AS _UNSIGNED LONG)
    DIM i AS LONG, j AS LONG, y AS LONG, k AS LONG, m AS LONG, yy AS SINGLE, top AS SINGLE, bottom AS SINGLE, a AS SINGLE, b AS SINGLE, x AS LONG, xa AS LONG, xb AS LONG, left AS SINGLE, right AS SINGLE
    DIM cut(1 TO 64) AS SINGLE, full AS LONG
    IF n < 3 OR fkgMute <> 0 THEN EXIT SUB
    top = py(1): bottom = top: left = px(1): right = left
    FOR i = 2 TO n
        IF py(i) < top THEN top = py(i)
        IF py(i) > bottom THEN bottom = py(i)
        IF px(i) < left THEN left = px(i)
        IF px(i) > right THEN right = px(i)
    NEXT
    xa = fkClamp#(INT(left) - 1, fkgClipX1, fkgClipX2 + 1): xb = fkClamp#(INT(right) + 1, fkgClipX1 - 1, fkgClipX2)
    IF xb < xa THEN EXIT SUB
    REDIM sum(xa TO xb) AS SINGLE
    FOR y = fkClamp#(INT(top), fkgClipY1, fkgClipY2 + 1) TO fkClamp#(INT(bottom) + 1, fkgClipY1 - 1, fkgClipY2)
        FOR x = xa TO xb: sum(x) = 0: NEXT
        ' four thin lines in every line of pixels
        FOR k = 0 TO 3
            yy = y + .125 + k * .25: m = 0: j = n
            FOR i = 1 TO n
                IF (py(i) <= yy AND py(j) > yy) OR (py(j) <= yy AND py(i) > yy) THEN
                    IF m < 64 THEN m = m + 1: cut(m) = px(i) + (yy - py(i)) / (py(j) - py(i)) * (px(j) - px(i))
                END IF
                j = i
            NEXT
            FOR i = 2 TO m
                a = cut(i): j = i - 1
                DO WHILE j >= 1
                    IF cut(j) <= a THEN EXIT DO
                    cut(j + 1) = cut(j): j = j - 1
                LOOP
                cut(j + 1) = a
            NEXT
            FOR i = 1 TO m - 1 STEP 2
                a = cut(i): b = cut(i + 1)
                FOR x = fkClamp#(INT(a), xa, xb + 1) TO fkClamp#(INT(b), xa - 1, xb)
                    left = a: right = b
                    IF left < x THEN left = x
                    IF right > x + 1 THEN right = x + 1
                    IF right > left THEN sum(x) = sum(x) + (right - left) * .25
                NEXT
            NEXT
        NEXT
        x = xa
        DO WHILE x <= xb
            IF sum(x) > .996 THEN
                full = x
                DO WHILE x <= xb
                    IF sum(x) <= .996 THEN EXIT DO
                    x = x + 1
                LOOP
                fkFill full, y, x - full, 1, ink
            ELSE
                IF sum(x) > 0 THEN fkDot x, y, ink, CLNG(sum(x) * 255)
                x = x + 1
            END IF
        LOOP
    NEXT
END SUB

'-------------------------------------------------------------------------------
' Lists: rows and scroll bars
'-------------------------------------------------------------------------------

' Mouse and keyboard of a list or table whose rows are rh high in the part of the
' widget from y, h high. Gives the chosen row.
FUNCTION fkRows& (value AS LONG, first AS LONG, count AS LONG, rh AS LONG, y AS LONG, h AS LONG)
    DIM now AS LONG, top AS LONG, r AS LONG, last AS LONG, move AS LONG, bar AS LONG
    now = value: last = first + count - 1
    IF now < first OR now > last THEN now = first - 1
    top = fkgsScroll(fkgS)
    bar = 0
    IF count * rh > h THEN bar = fkU&(12)
    fkgBar = bar
    IF (fkgPress OR fkgRight) AND fkgHover AND fkgMy >= y AND fkgMy < y + h AND fkgMx < fkgX + fkgWw - bar THEN
        r = first + (fkgMy - y + top) \ rh
        IF r <= last THEN
            now = r
            IF fkgDouble THEN fkgSubmitted = -1
        END IF
    END IF
    IF fkgFocused AND fkgPopup = 0 AND count > 0 THEN
        move = now
        IF fkTakeKey%(18432, 0) THEN move = now - 1
        IF fkTakeKey%(20480, 0) THEN move = now + 1
        IF fkTakeKey%(18688, 0) THEN move = now - h \ rh
        IF fkTakeKey%(20736, 0) THEN move = now + h \ rh
        IF fkTakeKey%(18176, 0) THEN move = first
        IF fkTakeKey%(20224, 0) THEN move = last
        IF move <> now THEN
            IF move < first THEN move = first
            IF move > last THEN move = last
            now = move
            r = (now - first) * rh
            IF r < top THEN top = r
            IF r + rh > top + h THEN top = r + rh - h
        END IF
        IF now >= first THEN IF fkTakeKey%(13, 0) THEN fkgSubmitted = -1
    END IF
    fkgsScroll(fkgS) = fkScrollBar&(fkgX + fkgWw - fkU&(10), y + fkU&(2), fkU&(6), h - 2 * fkU&(2), count * rh, h, top, rh * 3, y, h)
    IF now <> value AND NOT (now < first AND value < first) THEN fkgChanged = -1
    fkRows& = now
END FUNCTION

' Draws and drags a scroll bar; gives the new scroll position. The wheel works in
' the part of the widget from wy, wh high.
FUNCTION fkScrollBar& (x AS LONG, y AS LONG, w AS LONG, h AS LONG, total AS LONG, seen AS LONG, start AS LONG, wheelStep AS LONG, wy AS LONG, wh AS LONG)
    DIM top AS LONG, size AS LONG, ty AS LONG, ink AS _UNSIGNED LONG, move AS DOUBLE
    top = start
    IF fkgHover AND fkgWheel <> 0 AND fkgMy >= wy AND fkgMy < wy + wh THEN fkgsGlide(fkgS) = fkgsGlide(fkgS) + fkgWheel * wheelStep: fkgWheel = 0
    ' the wheel moves it softly: a part of what is left in every frame
    IF fkgsGlide(fkgS) <> 0 THEN
        move = fkgsGlide(fkgS)
        IF fkgMotion > 0 THEN move = move * (1 - EXP(-fkgTick * 30 * fkgMotion))
        IF ABS(move) < 1 THEN move = SGN(move)
        IF ABS(fkgsGlide(fkgS)) < 1 THEN move = 0: fkgsGlide(fkgS) = 0
        top = top + CLNG(move): fkgsGlide(fkgS) = fkgsGlide(fkgS) - CLNG(move)
        fkgBusyAt = fkgNow
        IF top < 0 OR top > total - seen THEN fkgsGlide(fkgS) = 0
    END IF
    IF total > seen AND h > 0 THEN
        size = (h * seen) \ total
        IF size < fkU&(24) THEN size = fkU&(24)
        IF size > h THEN size = h
        ty = y
        IF h > size THEN ty = y + ((h - size) * CDBL(start)) / (total - seen)
        IF fkgPress AND fkgHover AND fkgMx >= x - fkU&(2) AND fkgMy >= wy AND fkgMy < wy + wh THEN
            fkgPart = 1
            fkgGrab = size \ 2
            IF fkgMy >= ty AND fkgMy < ty + size THEN fkgGrab = fkgMy - ty
        END IF
        IF fkgActive = fkgS AND fkgPart = 1 AND fkgDown <> 0 AND h > size THEN top = ((fkgMy - fkgGrab - y) * CDBL(total - seen)) / (h - size)
    END IF
    IF top > total - seen THEN top = total - seen
    IF top < 0 THEN top = 0
    IF total > seen AND h > 0 THEN
        ty = y
        IF h > size THEN ty = y + ((h - size) * CDBL(top)) / (total - seen)
        ink = fkgcLine
        IF fkgHover OR fkgPart = 1 THEN ink = fkMix~&(fkgcLine, fkgcMuted, .6)
        fkRound x, ty, w, size, w \ 2, ink
    END IF
    fkScrollBar& = top
END FUNCTION

SUB fkRowBack (y AS LONG, h AS LONG, chosen AS LONG)
    IF chosen THEN
        fkFill fkgX + 1, y, fkgWw - 2 - fkgBar, h, fkgcSoft
        fkFill fkgX + 1, y, fkU&(3), h, fkgcAccent
    ELSEIF fkgHover AND fkgDown = 0 AND fkgMy >= y AND fkgMy < y + h AND fkgMx < fkgX + fkgWw - fkgBar AND fkgMy >= fkgClipY1 AND fkgMy <= fkgClipY2 THEN
        fkFill fkgX + 1, y, fkgWw - 2 - fkgBar, h, fkMix~&(fkgcFace, fkgcInk, .05)
    END IF
END SUB

'-------------------------------------------------------------------------------
' Tables
'-------------------------------------------------------------------------------

' TableBox and GridBox.
FUNCTION fkTable& (kind AS STRING, heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG)
    DIM now AS LONG, first AS LONG, col AS LONG, cols AS LONG, i AS LONG, j AS LONG, rh AS LONG, hh AS LONG
    DIM x AS LONG, y AS LONG, top AS LONG, p AS LONG, one AS STRING, used AS LONG, free AS LONG, room AS LONG, cellText AS STRING
    DIM cw(1 TO 64) AS LONG, cr(1 TO 64) AS LONG, cn(1 TO 64) AS STRING, fixed(1 TO 64) AS LONG, cx(1 TO 65) AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, edits AS LONG, focus AS LONG, cur AS LONG, begin AS LONG, finish AS LONG
    DIM ed AS LONG, edited AS LONG, s AS LONG, ey AS LONG, onCell AS LONG, keepOff AS LONG
    first = LBOUND(cells, 1): col = LBOUND(cells, 2)
    fkWidget kind, heads, 0, fkU&(220), -1
    s = fkgS
    edits = (kind = "gridbox" AND fkgCur.readOnly = 0 AND fkgOff = 0)
    cols = fkCount&(heads)
    IF cols > 64 THEN cols = 64
    IF cols > UBOUND(cells, 2) - col + 1 THEN cols = UBOUND(cells, 2) - col + 1
    FOR j = 1 TO cols
        one = fkItem$(heads, j)
        IF RIGHT$(one, 1) = "!" THEN fixed(j) = -1: one = LEFT$(one, LEN(one) - 1)
        IF RIGHT$(one, 1) = ">" THEN cr(j) = -1: one = LEFT$(one, LEN(one) - 1)
        p = INSTR(one, ":")
        IF p THEN cw(j) = VAL(MID$(one, p + 1)): one = LEFT$(one, p - 1)
        IF cw(j) > 0 THEN used = used + cw(j) ELSE free = free + 1
        cn(j) = one
    NEXT
    room = fkgWw - fkU&(12) - used
    IF room < free * fkU&(40) THEN room = free * fkU&(40)
    p = 0
    cx(1) = fkgX + fkU&(2)
    FOR j = 1 TO cols
        IF cw(j) <= 0 THEN p = p + 1: cw(j) = (room * p) \ free - (room * (p - 1)) \ free
        cx(j + 1) = cx(j) + cw(j)
    NEXT
    rh = fkRh&: hh = fkU&(30)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    ' the cell that is being changed keeps the arrows and Enter for itself
    focus = fkgFocused
    IF fkgEditSlot = s THEN
        edited = fkgEditRow
        IF edited < first OR edited > first + count - 1 OR fkgEditCol > cols THEN
            fkgEditSlot = 0: edited = 0
        ELSE
            ' Right after a key the program may have written the text in its own form ("2.50"
            ' for "2.5"), unless the row went to another place.
            one = cells(edited, col + fkgEditCol - 1)
            IF fkgEditNew <> 0 AND fkgIsNew = 0 THEN
                fkgEditGave = one
                FOR i = first TO first + count - 1
                    IF i <> edited AND one <> fkgEditText THEN IF cells(i, col + fkgEditCol - 1) = fkgEditText THEN fkgEditGave = fkgEditText
                NEXT
            END IF
            fkgEditNew = 0
            ' Any other text now (rows moved, new data) is not the one that was typed in. The old
            ' text is only there while the program fills the grid in every frame.
            IF one <> fkgEditText AND one <> fkgEditGave AND (one <> fkgEditWas OR fkgIsNew <> 0) THEN fkgEditSlot = 0: edited = 0
        END IF
    END IF
    IF fkgEditSlot = s THEN
        ey = fkgY + hh + (edited - first) * rh - fkgsScroll(s)
        onCell = (fkgMx >= cx(fkgEditCol) AND fkgMx < cx(fkgEditCol + 1) AND fkgMy >= ey AND fkgMy < ey + rh)
        IF focus = 0 OR (fkgPress <> 0 AND onCell = 0) THEN
            finish = 1
        ELSE
            fkgFocused = 0
            IF fkTakeKey%(13, 0) OR fkTakeKey%(20480, 0) THEN finish = 2
            IF fkTakeKey%(18432, 0) THEN finish = 3
            IF fkTakeKey%(9, 0) THEN finish = 4
            IF fkTakeKey%(27, 0) THEN finish = 5
        END IF
        keepOff = fkgPress
        IF onCell THEN fkgPress = 0
    END IF
    now = fkRows&(value, first, count, rh, fkgY + hh, fkgHh - hh - fkU&(4))
    IF edited <> 0 AND fkgEditSlot = s THEN fkgPress = keepOff
    fkgFocused = focus
    top = fkgsScroll(s)
    cur = fkgsCaret(s)
    IF cur < 1 THEN cur = 1
    IF cur > cols THEN cur = cols
    IF kind = "gridbox" THEN
        IF fkgPress AND fkgHover AND fkgPart = 0 AND fkgMy >= fkgY + hh THEN
            FOR j = 1 TO cols
                IF fkgMx >= cx(j) AND fkgMx < cx(j + 1) THEN cur = j
            NEXT
        END IF
        IF finish THEN
            IF finish = 5 THEN fkgEditText = fkgEditWas
            cells(edited, col + fkgEditCol - 1) = fkgEditText
            IF fkgEditText <> fkgEditWas THEN fkgChanged = -1
            fkgEditSlot = 0: fkgSubmitted = 0
            IF finish = 2 AND now < first + count - 1 THEN now = now + 1: fkgChanged = -1
            IF finish = 3 AND now > first THEN now = now - 1: fkgChanged = -1
            IF finish = 2 OR finish = 3 THEN
                IF (now - first + 1) * rh > top + fkgHh - hh - fkU&(4) THEN top = (now - first + 1) * rh - (fkgHh - hh - fkU&(4))
                IF (now - first) * rh < top THEN top = (now - first) * rh
                fkgsScroll(s) = top
            END IF
            IF finish = 4 THEN
                DO WHILE cur < cols
                    cur = cur + 1
                    IF fixed(cur) = 0 THEN begin = 1: EXIT DO
                LOOP
            END IF
        ELSEIF edits AND focus AND fkgEditSlot <> s AND now >= first THEN
            IF fkTakeKey%(19200, 0) AND cur > 1 THEN cur = cur - 1
            IF fkTakeKey%(19712, 0) AND cur < cols THEN cur = cur + 1
            IF fkgSubmitted OR fkTakeKey%(15360, 0) THEN begin = 1
            IF fkTakeKey%(21248, 0) AND fixed(cur) = 0 THEN cells(now, col + cur - 1) = "": fkgChanged = -1
            FOR i = 1 TO fkgKeyN
                IF (fkgKeyMod(i) AND 6) = 0 AND ((fkgKey(i) >= 32 AND fkgKey(i) < 127) OR fkgKey(i) >= &H40000000) THEN begin = 2
            NEXT
            fkgSubmitted = 0
        END IF
        IF fixed(cur) THEN begin = 0
        IF begin THEN
            fkgEditSlot = s: fkgEditRow = now: fkgEditCol = cur: edited = now
            fkgEditText = cells(now, col + cur - 1): fkgEditWas = fkgEditText: fkgEditGave = fkgEditText
            IF begin = 2 THEN fkgEditText = ""
            ed = fkSlot&(fkgsKey(s) + "/cell")
            fkgsCaret(ed) = LEN(fkgEditText): fkgsAnchor(ed) = 0: fkgsScroll(ed) = 0
            fkgUndoSlot = 0: fkgCaretAt = fkgNow
        END IF
        fkgsCaret(s) = cur: fkgGridCol = cur
    END IF
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + 1, fkgWw - 2, hh
    FOR j = 1 TO cols
        x = cx(j)
        IF fkgHover AND fkgMy < fkgY + hh AND fkgMx >= x AND fkgMx < x + cw(j) THEN
            fkFill x, fkgY + fkU&(3), cw(j), hh - fkU&(5), fkMix~&(fkgcFace, fkgcInk, .06)
            IF fkgPress THEN fkgHeader = j
        END IF
        one = fkFit$(cn(j), fkgSmall, cw(j) - fkU&(18))
        p = x + fkU&(10)
        IF cr(j) THEN p = x + cw(j) - fkU&(10) - fkSpan&(one, fkgSmall, LEN(one))
        fkText p, fkgY + hh \ 2, one, fkgSmall, fkgcMuted
    NEXT
    fkFill fkgX + 1, fkgY + hh - 1, fkgWw - 2, 1, fkgcLine
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkClip fkgX + 1, fkgY + hh, fkgWw - 2, fkgHh - hh - fkU&(4)
    FOR i = top \ rh TO count - 1
        y = fkgY + hh + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        fkRowBack y, rh, first + i = now
        FOR j = 1 TO cols
            x = cx(j)
            cellText = fkFit$(cells(first + i, col + j - 1), fkgBody, cw(j) - fkU&(18))
            p = x + fkU&(10)
            IF cr(j) THEN p = x + cw(j) - fkU&(10) - fkSpan&(cellText, fkgBody, LEN(cellText))
            fkText p, y + rh \ 2, cellText, fkgBody, fkInk~&
            IF kind = "gridbox" AND j < cols THEN fkFill x + cw(j) - 1, y, 1, rh, fkMix~&(fkgcFace, fkgcLine, .5)
        NEXT
        IF kind = "gridbox" THEN
            fkFill fkgX + 1, y + rh - 1, fkgWw - 2 - fkgBar, 1, fkMix~&(fkgcFace, fkgcLine, .5)
            IF first + i = now AND focus <> 0 THEN fkOutline cx(cur), y, cw(cur), rh, 2, fkgcAccent, 2
        END IF
    NEXT
    IF kind = "gridbox" AND fkgEditSlot = s THEN
        ' the cell becomes a text box with a state of its own
        IF ed = 0 THEN ed = fkSlot&(fkgsKey(s) + "/cell")
        ey = fkgY + hh + (edited - first) * rh - top
        one = fkgEditText
        fkgS = ed
        IF fkgActive = s AND fkgPart = 0 THEN fkgActive = ed
        i = fkgChanged
        fkgKind = "textbox"
        fkField one, cx(fkgEditCol), ey, cw(fkgEditCol), rh, 0
        fkgKind = kind
        fkgChanged = i: fkgSubmitted = 0
        IF fkgActive = ed THEN fkgActive = s
        fkgS = s
        IF one <> fkgEditText THEN fkgEditNew = -1
        fkgEditText = one: cells(edited, col + fkgEditCol - 1) = one
    END IF
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkTable& = now
END FUNCTION

' The box of a check box or of a row that can be ticked. part is 0 to 1: the colour
' grows from the middle, then the tick is there.
SUB fkTick (x AS LONG, y AS LONG, b AS LONG, r AS LONG, part AS SINGLE)
    DIM size AS LONG, k AS SINGLE
    IF part < 1 THEN fkBox x, y, b, b, r, fkgcFace, fkEdge~&
    IF part <= 0 THEN EXIT SUB
    size = CLNG(b * part)
    IF (b - size) MOD 2 THEN size = size + 1
    fkRound x + (b - size) \ 2, y + (b - size) \ 2, size, size, r, fkShade~&(fkgcAccent)
    IF part < .5 THEN EXIT SUB
    k = (part - .5) * 2
    fkStroke x + b * .25, y + b * .52, x + b * .43, y + b * .71, b * .11, fkgcOnAccent
    fkStroke x + b * .43, y + b * .71, x + b * (.43 + .33 * k), y + b * (.71 - .4 * k), b * .11, fkgcOnAccent
END SUB

'-------------------------------------------------------------------------------
' Dates and colours
'-------------------------------------------------------------------------------

' A date as "2026-12-31", from that or from the form of DATE$; "" when it is none.
FUNCTION fkDate$ (text AS STRING)
    DIM y AS LONG, m AS LONG, d AS LONG
    IF LEN(text) <> 10 THEN EXIT FUNCTION
    IF MID$(text, 5, 1) = "-" THEN
        y = VAL(LEFT$(text, 4)): m = VAL(MID$(text, 6, 2)): d = VAL(MID$(text, 9, 2))
    ELSEIF MID$(text, 3, 1) = "-" OR MID$(text, 3, 1) = "/" THEN
        m = VAL(LEFT$(text, 2)): d = VAL(MID$(text, 4, 2)): y = VAL(MID$(text, 7, 4))
    END IF
    IF y < 1 OR m < 1 OR m > 12 OR d < 1 THEN EXIT FUNCTION
    IF d > fkDaysIn&(y, m) THEN EXIT FUNCTION
    fkDate$ = fkIso$(y, m, d)
END FUNCTION

FUNCTION fkIso$ (y AS LONG, m AS LONG, d AS LONG)
    fkIso$ = RIGHT$("000" + LTRIM$(STR$(y)), 4) + "-" + RIGHT$("0" + LTRIM$(STR$(m)), 2) + "-" + RIGHT$("0" + LTRIM$(STR$(d)), 2)
END FUNCTION

FUNCTION fkDaysIn& (y AS LONG, m AS LONG)
    fkDaysIn& = 31
    IF m = 4 OR m = 6 OR m = 9 OR m = 11 THEN fkDaysIn& = 30
    IF m = 2 THEN
        fkDaysIn& = 28
        IF (y MOD 4 = 0 AND y MOD 100 <> 0) OR y MOD 400 = 0 THEN fkDaysIn& = 29
    END IF
END FUNCTION

FUNCTION fkMonth$ (m AS LONG)
    fkMonth$ = fkSay$(fkItem$("January|February|March|April|May|June|July|August|September|October|November|December", m))
END FUNCTION

' The name over column i (0 to 6) of a month whose columns are w wide; the first letter
' alone when one of the seven names is too wide.
FUNCTION fkDayName$ (i AS LONG, w AS LONG)
    DIM k AS LONG, one AS STRING, wide AS LONG
    FOR k = 0 TO 6
        one = fkSay$(fkItem$("Sun|Mon|Tue|Wed|Thu|Fri|Sat|Sun", k + 1 - fkgMonday))
        IF fkSpan&(one, fkgSmall, LEN(one)) > w - fkU&(3) THEN wide = -1
        IF k = i THEN fkDayName$ = one
    NEXT
    IF wide THEN
        one = fkSay$(fkItem$("Sun|Mon|Tue|Wed|Thu|Fri|Sat|Sun", i + 1 - fkgMonday))
        fkDayName$ = LEFT$(one, fkNextPlace&(one, 0))
    END IF
END FUNCTION

' The weekday of the first day of a month: 0 is Sunday.
FUNCTION fkWeekday& (y AS LONG, m AS LONG)
    DIM a AS LONG, b AS LONG
    a = y: b = m
    IF b < 3 THEN b = b + 12: a = a - 1
    fkWeekday& = (1 + (13 * (b + 1)) \ 5 + a + a \ 4 - a \ 100 + a \ 400 + 6) MOD 7
END FUNCTION

' Draws a month and lets the user choose a day of it; slot keeps which month. -1 when
' a day was chosen, which is in pick.
FUNCTION fkCalendar& (slot AS LONG, x AS LONG, y AS LONG, w AS LONG, pick AS STRING, live AS LONG, keys AS LONG)
    DIM yy AS LONG, mm AS LONG, d AS LONG, i AS LONG, cw AS LONG, ch AS LONG, cx AS LONG, cy AS LONG, start AS LONG, days AS LONG
    DIM one AS STRING, now AS STRING, today AS STRING, b AS LONG, hot AS LONG, ink AS _UNSIGNED LONG, move AS LONG, font AS LONG
    yy = fkgsScroll(slot) \ 12: mm = fkgsScroll(slot) MOD 12 + 1
    cw = (w - 2 * fkU&(10)) \ 7: ch = fkU&(30): b = fkU&(30)
    IF keys THEN
        IF fkTakeKey%(19200, 0) THEN move = -1
        IF fkTakeKey%(19712, 0) THEN move = 1
        IF fkTakeKey%(18432, 0) THEN move = -7
        IF fkTakeKey%(20480, 0) THEN move = 7
        IF move THEN
            now = pick
            IF now = "" THEN now = fkDate$(DATE$)
            d = VAL(MID$(now, 9, 2)) + move
            yy = VAL(LEFT$(now, 4)): mm = VAL(MID$(now, 6, 2))
            IF d < 1 THEN
                mm = mm - 1
                IF mm < 1 THEN mm = 12: yy = yy - 1
                d = d + fkDaysIn&(yy, mm)
            ELSEIF d > fkDaysIn&(yy, mm) THEN
                d = d - fkDaysIn&(yy, mm)
                mm = mm + 1
                IF mm > 12 THEN mm = 1: yy = yy + 1
            END IF
            pick = fkIso$(yy, mm, d): fkCalendar& = 1
        END IF
        IF fkTakeKey%(18688, 0) THEN mm = mm - 1
        IF fkTakeKey%(20736, 0) THEN mm = mm + 1
    END IF
    ' the head: month and year between two arrows
    FOR i = 0 TO 1
        cx = x + fkU&(8) + i * (w - b - 2 * fkU&(8)): cy = y + fkU&(7)
        hot = live <> 0 AND fkInside&(cx, cy, b, b) <> 0
        IF hot THEN fkRound cx, cy, b, b, fkU&(5), fkMix~&(fkgcFace, fkgcInk, .08)
        IF hot AND fkgPress THEN mm = mm + 2 * i - 1
        fkIcon fkItem$("left|right", i + 1), cx + (b - fkU&(16)) \ 2, cy + b \ 2, 0, fkgcMuted
    NEXT
    IF live <> 0 AND fkgWheel <> 0 THEN mm = mm + SGN(fkgWheel): fkgWheel = 0
    IF mm < 1 THEN mm = 12: yy = yy - 1
    IF mm > 12 THEN mm = 1: yy = yy + 1
    IF yy < 1 THEN yy = 1
    fkgsScroll(slot) = yy * 12 + mm - 1
    one = fkMonth$(mm) + STR$(yy + fkgYears)
    fkText x + (w - fkSpan&(one, fkgBold, LEN(one))) \ 2, y + fkU&(22), one, fkgBold, fkgcInk
    FOR i = 0 TO 6
        one = fkDayName$(i, cw)
        fkText x + fkU&(10) + i * cw + (cw - fkSpan&(one, fkgSmall, LEN(one))) \ 2, y + fkU&(52), one, fkgSmall, fkgcMuted
    NEXT
    start = (fkWeekday&(yy, mm) + 7 + fkgMonday) MOD 7: days = fkDaysIn&(yy, mm): today = fkDate$(DATE$)
    FOR d = 1 TO days
        i = start + d - 1
        cx = x + fkU&(10) + (i MOD 7) * cw: cy = y + fkU&(66) + (i \ 7) * (ch + fkU&(2))
        now = fkIso$(yy, mm, d)
        hot = live <> 0 AND fkInside&(cx, cy, cw, ch) <> 0
        ink = fkgcInk: font = fkgBody
        IF fkgCalOn THEN
            ' the days of a range that is being chosen
            IF now >= fkgCalA AND now <= fkgCalB THEN fkFill cx, cy, cw, ch, fkgcSoft
        END IF
        IF now = pick OR (fkgCalOn <> 0 AND (now = fkgCalA OR now = fkgCalB)) THEN
            fkRound cx + (cw - ch) \ 2, cy, ch, ch, ch \ 2, fkgcAccent
            ink = fkgcOnAccent
        ELSEIF hot THEN
            fkRound cx + (cw - ch) \ 2, cy, ch, ch, ch \ 2, fkMix~&(fkgcFace, fkgcInk, .08)
        ELSEIF now = today THEN
            fkOutline cx + (cw - ch) \ 2, cy, ch, ch, ch \ 2, fkgcAccent, 1
        END IF
        IF hot AND fkgPress THEN pick = now: fkCalendar& = -1
        one = LTRIM$(STR$(d))
        fkText cx + (cw - fkSpan&(one, font, LEN(one))) \ 2, cy + ch \ 2, one, font, ink
    NEXT
END FUNCTION

' The popups that are not lists: a calendar (kind 3), a palette (4) and a calendar for two
' days (6).
SUB fkSpecialPopup
    DIM x AS LONG, y AS LONG, h AS LONG, i AS LONG, j AS LONG, inside AS LONG, s AS LONG, done AS LONG, c AS LONG, cx AS LONG, cy AS LONG
    DIM ink AS _UNSIGNED LONG, pick AS STRING
    s = fkgPopup: c = fkU&(22)
    h = fkU&(266)
    IF fkgPopKind = 4 THEN h = fkU&(16) + 8 * c
    x = fkgPopX: y = fkgPopY
    IF x + fkgPopW > fkgW THEN x = fkgW - fkgPopW
    IF y + h > fkgH AND fkgPopAt - h - fkU&(3) >= 0 THEN y = fkgPopAt - h - fkU&(3)
    IF y + h > fkgH THEN y = fkgH - h
    IF y < 0 THEN y = 0
    inside = (fkgMx >= x AND fkgMx < x + fkgPopW AND fkgMy >= y AND fkgMy < y + h)
    fkUnroll y, h
    FOR i = 1 TO 4
        fkOutline x - i, y - i + 2, fkgPopW + 2 * i, h + 2 * i, fkU&(6) + i, _RGBA32(0, 0, 20, 30 - 6 * i), 1
    NEXT
    fkBox x, y, fkgPopW, h, fkU&(6), fkgcFace, fkgcLine
    IF fkgPopKind = 3 THEN
        pick = fkgPickText
        i = fkCalendar&(s, x, y, fkgPopW, pick, inside AND fkgPopNew = 0, -1)
        fkgPickText = pick
        IF i = -1 OR fkTakeKey%(13, 0) <> 0 THEN done = -1
    ELSEIF fkgPopKind = 6 THEN
        pick = fkgPickText: fkgCalOn = -1
        IF fkgCalStep THEN
            IF pick < fkgCalA THEN fkgCalB = fkgCalA ELSE fkgCalB = pick
        END IF
        i = fkCalendar&(s, x, y, fkgPopW, pick, inside AND fkgPopNew = 0, -1)
        fkgPickText = pick: fkgCalOn = 0
        IF i = -1 OR fkTakeKey%(13, 0) <> 0 THEN
            IF fkgCalStep = 0 THEN
                fkgCalA = pick: fkgCalB = pick: fkgCalStep = 1
            ELSE
                fkgCalB = pick
                IF fkgCalB < fkgCalA THEN SWAP fkgCalA, fkgCalB
                fkgPickText = fkgCalA + "|" + fkgCalB: done = -1
            END IF
        END IF
    ELSE
        FOR j = 0 TO 7
            FOR i = 0 TO 11
                ink = fkPalette~&(i, j)
                cx = x + fkU&(8) + i * c: cy = y + fkU&(8) + j * c
                fkRound cx + 1, cy + 1, c - 2, c - 2, fkU&(3), ink
                IF ink = fkgPickInk THEN fkOutline cx, cy, c, c, fkU&(4), fkgcInk, 2
                IF fkgMx >= cx AND fkgMx < cx + c AND fkgMy >= cy AND fkgMy < cy + c THEN
                    fkOutline cx, cy, c, c, fkU&(4), fkgcAccent, 2
                    IF fkgPress AND fkgPopNew = 0 THEN fkgPickInk = ink: done = -1
                END IF
            NEXT
        NEXT
        i = 0: j = 0
        IF fkTakeKey%(19200, 0) THEN i = -1
        IF fkTakeKey%(19712, 0) THEN i = 1
        IF fkTakeKey%(18432, 0) THEN j = -1
        IF fkTakeKey%(20480, 0) THEN j = 1
        IF i <> 0 OR j <> 0 THEN fkMovePick i, j
        IF fkTakeKey%(13, 0) THEN done = -1
    END IF
    IF done THEN
        fkgPickSlot = s: fkgPick = 1: fkgPopup = 0: fkgActive = -1
    ELSEIF fkTakeKey%(27, 0) THEN
        fkgPopup = 0
    ELSEIF fkgPress AND inside = 0 AND fkgPopNew = 0 THEN
        fkgPopup = 0: fkgActive = -1
    END IF
    fkgPopNew = 0
END SUB

' Goes to the colour beside the chosen one in the palette.
SUB fkMovePick (dx AS LONG, dy AS LONG)
    DIM i AS LONG, j AS LONG, a AS LONG, b AS LONG
    a = 0: b = 0
    FOR j = 0 TO 7
        FOR i = 0 TO 11
            IF fkPalette~&(i, j) = fkgPickInk THEN a = i + dx: b = j + dy
        NEXT
    NEXT
    IF a < 0 THEN a = 0
    IF a > 11 THEN a = 11
    IF b < 0 THEN b = 0
    IF b > 7 THEN b = 7
    fkgPickInk = fkPalette~&(a, b)
END SUB

' A colour of the palette: greys on top, then twelve hues from light to dark.
FUNCTION fkPalette~& (i AS LONG, j AS LONG)
    DIM h AS SINGLE, r AS SINGLE, g AS SINGLE, b AS SINGLE, v AS LONG, part AS SINGLE, ink AS _UNSIGNED LONG
    IF j = 0 THEN v = (255 * i) \ 11: fkPalette~& = _RGB32(v, v, v): EXIT FUNCTION
    h = i / 2
    r = fkClamp#(ABS(h - 3) - 1, 0, 1)
    g = fkClamp#(2 - ABS(h - 2), 0, 1)
    b = fkClamp#(2 - ABS(h - 4), 0, 1)
    ink = _RGB32(r * 225 + 15, g * 215 + 15, b * 225 + 15)
    IF j < 4 THEN
        part = (4 - j) * .24
        fkPalette~& = fkMix~&(ink, _RGB32(255, 255, 255), part)
    ELSE
        part = (j - 4) * .22
        fkPalette~& = fkMix~&(ink, _RGB32(0, 0, 0), part)
    END IF
END FUNCTION

'-------------------------------------------------------------------------------
' Charts
'-------------------------------------------------------------------------------

' The colour of a series.
FUNCTION fkSeries~& (i AS LONG)
    SELECT CASE (i - 1) MOD 8
        CASE 0: fkSeries~& = fkgcAccent
        CASE 1: fkSeries~& = fkgcGood
        CASE 2: fkSeries~& = _RGB32(240, 146, 40)
        CASE 3: fkSeries~& = _RGB32(176, 74, 168)
        CASE 4: fkSeries~& = _RGB32(20, 160, 170)
        CASE 5: fkSeries~& = _RGB32(228, 84, 84)
        CASE 6: fkSeries~& = _RGB32(226, 190, 40)
        CASE 7: fkSeries~& = fkgcMuted
    END SELECT
END FUNCTION

' Draws a chart on the image that is being drawn on.
SUB fkDrawChart (kind AS STRING, labels AS STRING, values AS STRING, w AS LONG, h AS LONG)
    DIM series AS STRING, sn AS LONG, n AS LONG, i AS LONG, j AS LONG, p AS LONG, one AS STRING, v AS DOUBLE, low AS DOUBLE, high AS DOUBLE
    DIM stepBy AS DOUBLE, x0 AS LONG, y0 AS LONG, pw AS LONG, ph AS LONG, x AS LONG, y AS LONG, cell AS SINGLE, bw AS LONG, top AS LONG
    DIM lx AS LONG, last AS SINGLE, lastY AS SINGLE, yv AS SINGLE, xv AS SINGLE, zero AS LONG, ink AS _UNSIGNED LONG, every AS LONG, named AS LONG
    DIM nam(1 TO 16) AS STRING, list(1 TO 16) AS STRING, k AS LONG, many(1 TO 16) AS LONG
    DIM sum AS DOUBLE, below AS DOUBLE, foot AS LONG, bars AS LONG, part AS DOUBLE, px AS SINGLE, py AS SINGLE, qx AS SINGLE, qy AS SINGLE
    REDIM names(1 TO 1) AS STRING, parts(1 TO 1) AS STRING
    series = fkSwapChar$(fkSwapChar$(values, "|", CHR$(1)), ";", "|")
    sn = fkCount&(series)
    IF sn > 16 THEN sn = 16
    FOR i = 1 TO sn
        one = fkSwapChar$(fkItem$(series, i), CHR$(1), "|")
        p = INSTR(one, ":")
        IF p THEN nam(i) = LEFT$(one, p - 1): one = MID$(one, p + 1): named = -1
        list(i) = one
        IF fkCount&(one) > n THEN n = fkCount&(one)
    NEXT
    IF n = 0 THEN EXIT SUB
    IF kind = "pie" OR kind = "ring" THEN fkDrawPie kind = "ring", labels, list(1), w, h: EXIT SUB
    REDIM vals(1 TO sn, 1 TO n) AS DOUBLE
    FOR i = 1 TO sn
        fkSplit list(i), parts(), many(i)
        FOR j = 1 TO many(i)
            v = fkChartValue#(parts(j)): vals(i, j) = v
            IF v > high THEN high = v
            IF v < low THEN low = v
        NEXT
    NEXT
    IF kind = "stack" THEN
        FOR j = 1 TO n
            sum = 0: below = 0
            FOR i = 1 TO sn
                IF vals(i, j) > 0 THEN sum = sum + vals(i, j) ELSE below = below + vals(i, j)
            NEXT
            IF sum > high THEN high = sum
            IF below < low THEN low = below
        NEXT
    END IF
    IF fkgcoHas AND 1 THEN low = fkgcoMin
    IF fkgcoHas AND 2 THEN high = fkgcoMax
    fkSpread low, high
    ' lines at round numbers, about every 45 pixels
    stepBy = fkRoundStep#((high - low) / fkClamp#(h \ fkU&(45), 2, 8))
    IF (fkgcoHas AND 2) = 0 THEN high = -INT(-high / stepBy) * stepBy
    IF (fkgcoHas AND 1) = 0 THEN low = INT(low / stepBy) * stepBy
    IF fkgcoHas THEN
        FOR i = 1 TO sn
            FOR j = 1 TO n: vals(i, j) = fkClamp#(vals(i, j), low, high): NEXT
        NEXT
    END IF
    IF fkgcoLegend = 2 THEN
        fkLegend nam(), sn, w, h, top, foot
    ELSEIF named <> 0 AND fkgcoLegend = 1 THEN
        lx = fkU&(4)
        FOR i = 1 TO sn
            fkRound lx, fkU&(5), fkU&(10), fkU&(10), fkU&(3), fkSeries~&(i)
            fkText lx + fkU&(15), fkU&(10), nam(i), fkgSmall, fkgcMuted
            lx = lx + fkU&(15) + fkSpan&(nam(i), fkgSmall, LEN(nam(i))) + fkU&(16)
        NEXT
        top = fkU&(22)
    END IF
    FOR v = low TO high + stepBy / 2 STEP stepBy
        one = fkChartNumber$(v, stepBy): i = fkSpan&(one, fkgSmall, LEN(one))
        IF i > x0 THEN x0 = i
    NEXT
    x0 = x0 + fkU&(10): y0 = top + fkU&(8)
    pw = w - x0 - fkU&(6): ph = h - y0 - fkU&(24) - foot
    fkgcgX = x0: fkgcgY = y0: fkgcgW = pw: fkgcgH = ph: fkgcgN = n
    FOR v = low TO high + stepBy / 2 STEP stepBy
        y = y0 + ph - CLNG((v - low) / (high - low) * ph)
        one = fkChartNumber$(v, stepBy)
        fkFill x0, y, pw, 1, fkMix~&(fkgcFace, fkgcLine, .6 - .4 * (ABS(v) < stepBy / 1000))
        fkText x0 - fkU&(7) - fkSpan&(one, fkgSmall, LEN(one)), y, one, fkgSmall, fkgcMuted
    NEXT
    zero = y0 + ph - CLNG((fkClamp#(0, low, high) - low) / (high - low) * ph)
    cell = pw / n
    ' names under the axis, as many as fit
    every = 1
    fkSplit labels, names(), k
    IF k > n THEN k = n
    FOR j = 1 TO k
        one = names(j)
        DO WHILE fkSpan&(one, fkgSmall, LEN(one)) + fkU&(8) > cell * every AND every < n
            every = every + 1
        LOOP
    NEXT
    FOR j = 1 TO k STEP every
        one = names(j)
        fkText x0 + CLNG(cell * (j - .5)) - fkSpan&(one, fkgSmall, LEN(one)) \ 2, h - fkU&(10) - foot, one, fkgSmall, fkgcMuted
    NEXT
    IF kind = "stack" THEN
        bw = fkClamp#(CLNG(cell * .62), 2, fkU&(60))
        FOR j = 1 TO n
            sum = 0: below = 0: x = x0 + CLNG(cell * (j - .5)) - bw \ 2
            FOR i = 1 TO sn
                v = vals(i, j)
                IF v >= 0 THEN
                    y = y0 + ph - CLNG((fkClamp#(sum + v, low, high) - low) / (high - low) * ph)
                    k = y0 + ph - CLNG((fkClamp#(sum, low, high) - low) / (high - low) * ph): sum = sum + v
                ELSE
                    y = y0 + ph - CLNG((fkClamp#(below, low, high) - low) / (high - low) * ph): below = below + v
                    k = y0 + ph - CLNG((fkClamp#(below, low, high) - low) / (high - low) * ph)
                END IF
                IF k - y > 1 THEN fkFill x, y, bw, k - y - 1, fkSeries~&(i)
            NEXT
        NEXT
        EXIT SUB
    END IF
    bars = sn
    IF kind = "combo" THEN bars = sn - 1: IF bars < 1 THEN bars = 1
    FOR i = 1 TO sn
        ink = fkSeries~&(i)
        IF kind = "bar" OR (kind = "combo" AND i <= bars) THEN
            bw = CLNG(cell * .68 / bars) - fkU&(2)
            IF bw < 2 THEN bw = 2
            IF bw > fkU&(46) THEN bw = fkU&(46)
            FOR j = 1 TO many(i)
                v = vals(i, j)
                y = y0 + ph - CLNG((v - low) / (high - low) * ph)
                x = x0 + CLNG(cell * (j - .5)) - (bw + fkU&(2)) * bars \ 2 + (i - 1) * (bw + fkU&(2)) + 1
                IF y <= zero THEN
                    fkRound x, y, bw, zero - y, fkU&(3), ink
                    IF zero - y > fkU&(4) THEN fkFill x, zero - fkU&(4), bw, fkU&(4), ink
                ELSE
                    fkRound x, zero, bw, y - zero, fkU&(3), ink
                END IF
            NEXT
        ELSE
            FOR j = 1 TO many(i)
                v = vals(i, j)
                xv = x0 + cell * (j - .5): yv = y0 + ph - (v - low) / (high - low) * ph
                IF j > 1 AND kind = "area" THEN
                    FOR k = CLNG(last) TO CLNG(xv) - 1
                        part = (k - last) / (xv - last)
                        IF fkgcoSmooth THEN part = part * part * (3 - 2 * part)
                        y = CLNG(lastY + (yv - lastY) * part)
                        IF y < zero THEN fkFill k, y, 1, zero - y, fkMix~&(ink, ink AND &HFFFFFF~&, .78)
                        IF y > zero THEN fkFill k, zero, 1, y - zero, fkMix~&(ink, ink AND &HFFFFFF~&, .78)
                    NEXT
                END IF
                IF j > 1 THEN
                    IF fkgcoSmooth THEN
                        ' flat at every point, so that it never goes higher than the values
                        px = last: py = lastY
                        FOR k = 1 TO 12
                            part = k / 12: qx = last + (xv - last) * part: qy = lastY + (yv - lastY) * part * part * (3 - 2 * part)
                            fkStroke px, py, qx, qy, fkgPx / 13, ink
                            px = qx: py = qy
                        NEXT
                    ELSE
                        fkStroke last, lastY, xv, yv, fkgPx / 13, ink
                    END IF
                END IF
                last = xv: lastY = yv
            NEXT
            IF n <= 24 THEN
                FOR j = 1 TO many(i)
                    v = vals(i, j)
                    x = x0 + CLNG(cell * (j - .5)): y = y0 + ph - CLNG((v - low) / (high - low) * ph)
                    fkRound x - fkU&(4), y - fkU&(4), 2 * fkU&(4) + 1, 2 * fkU&(4) + 1, fkU&(4), ink
                    fkRound x - fkU&(2), y - fkU&(2), 2 * fkU&(2) + 1, 2 * fkU&(2) + 1, fkU&(2), fkgcFace
                NEXT
            END IF
        END IF
    NEXT
END SUB

' A step of 1, 2 or 5 and zeros that is at least v.
FUNCTION fkRoundStep# (v AS DOUBLE)
    DIM p AS DOUBLE
    p = 1
    DO WHILE p * 10 <= v: p = p * 10: LOOP
    DO WHILE p > v: p = p / 10: LOOP
    fkRoundStep# = p * 10
    IF v <= p * 5 THEN fkRoundStep# = p * 5
    IF v <= p * 2 THEN fkRoundStep# = p * 2
    IF v <= p THEN fkRoundStep# = p
END FUNCTION

' A pie, or a ring, with the names and the shares beside it.
SUB fkDrawPie (ring AS LONG, labels AS STRING, list AS STRING, w AS LONG, h AS LONG)
    DIM n AS LONG, i AS LONG, total AS DOUBLE, r AS SINGLE, hole AS SINGLE, cx AS SINGLE, cy AS SINGLE, x AS LONG, y AS LONG
    DIM d AS SINGLE, a AS SINGLE, c AS SINGLE, k AS LONG, lx AS LONG, ly AS LONG, rh AS LONG, one AS STRING, sum AS DOUBLE
    DIM ends(0 TO 64) AS SINGLE, ink(0 TO 64) AS _UNSIGNED LONG
    n = fkCount&(list)
    IF n > 64 THEN n = 64
    FOR i = 1 TO n: total = total + ABS(VAL(fkItem$(list, i))): NEXT
    IF total = 0 THEN EXIT SUB
    FOR i = 1 TO n
        sum = sum + ABS(VAL(fkItem$(list, i)))
        ends(i) = sum / total * 6.2831853: ink(i) = fkSeries~&(i)
    NEXT
    r = h / 2 - fkU&(6)
    ' the names need room too
    FOR i = 1 TO n
        k = fkSpan&(fkItem$(labels, i), fkgBody, LEN(fkItem$(labels, i)))
        IF k > lx THEN lx = k
    NEXT
    IF r > (w - lx - fkU&(102)) / 2 THEN r = (w - lx - fkU&(102)) / 2
    IF r < h / 4 THEN r = h / 4
    IF ring THEN hole = r * .6
    cx = r + fkU&(10): cy = h / 2
    fkgcgX = cx: fkgcgY = cy: fkgcgW = r: fkgcgH = hole
    FOR y = INT(cy - r - 1) TO INT(cy + r + 1)
        FOR x = INT(cx - r - 1) TO INT(cx + r + 1)
            d = SQR((x - cx) * (x - cx) + (y - cy) * (y - cy))
            c = r + .5 - d
            IF c > 1 THEN c = 1
            IF ring THEN IF d - hole + .5 < c THEN c = d - hole + .5
            IF c > 0 THEN
                ' the angle from the top, clockwise
                a = _ATAN2(x - cx, cy - y)
                IF a < 0 THEN a = a + 6.2831853
                FOR k = 1 TO n - 1
                    IF a < ends(k) THEN EXIT FOR
                NEXT
                fkDot x, y, ink(k), CLNG(c * 255)
            END IF
        NEXT
    NEXT
    FOR i = 1 TO n
        a = ends(i)
        IF n > 1 THEN fkStroke cx + hole * SIN(a), cy - hole * COS(a), cx + (r + 1) * SIN(a), cy - (r + 1) * COS(a), fkgPx / 20, fkgcFace
    NEXT
    rh = fkU&(24)
    lx = CLNG(cx + r) + fkU&(22): ly = h \ 2 - (n - 1) * rh \ 2
    FOR i = 1 TO n
        fkRound lx, ly - fkU&(5), fkU&(10), fkU&(10), fkU&(3), ink(i)
        one = LTRIM$(STR$(INT(ABS(VAL(fkItem$(list, i))) / total * 100 + .5))) + "%"
        fkText lx + fkU&(17), ly, fkFit$(fkItem$(labels, i), fkgBody, w - lx - fkU&(62)), fkgBody, fkgcInk
        fkText w - fkU&(6) - fkSpan&(one, fkgSmall, LEN(one)), ly, one, fkgSmall, fkgcMuted
        ly = ly + rh
    NEXT
END SUB

' Takes the words of NextChart apart.
SUB fkChartWords (options AS STRING)
    DIM i AS LONG, p AS LONG, word AS STRING, what AS STRING, list AS STRING
    fkgcoLegend = 1: fkgcoMin = 0: fkgcoMax = 0: fkgcoHas = 0: fkgcoPre = "": fkgcoSuf = "": fkgcoDigits = -1: fkgcoTips = 0: fkgcoCommas = 0: fkgcoSmooth = 0
    list = fkSwapChar$(options, " ", "|")
    FOR i = 1 TO fkCount&(list)
        word = fkItem$(list, i): p = INSTR(word, ":"): what = ""
        IF p THEN what = MID$(word, p + 1): word = LEFT$(word, p - 1)
        SELECT CASE LCASE$(word)
            CASE "legend": IF LCASE$(what) = "off" THEN fkgcoLegend = 0 ELSE IF LCASE$(what) = "foot" THEN fkgcoLegend = 2
            CASE "min": fkgcoMin = VAL(what): fkgcoHas = fkgcoHas OR 1
            CASE "max": fkgcoMax = VAL(what): fkgcoHas = fkgcoHas OR 2
            CASE "prefix": fkgcoPre = fkSwapChar$(what, "_", " ")
            CASE "suffix": fkgcoSuf = fkSwapChar$(what, "_", " ")
            CASE "digits": fkgcoDigits = fkClamp#(VAL(what), 0, 6)
            CASE "tips": fkgcoTips = -1
            CASE "commas": fkgcoCommas = -1
            CASE "smooth": fkgcoSmooth = -1
        END SELECT
    NEXT
END SUB

' A number as the chart writes it.
FUNCTION fkChartNumber$ (v AS DOUBLE, stepBy AS DOUBLE)
    DIM t AS STRING, p AS LONG, sign AS STRING, r AS STRING
    IF fkgcoDigits >= 0 THEN t = fkNumber$(v, 10 ^ -fkgcoDigits) ELSE t = fkNumber$(v, stepBy)
    IF fkgcoCommas THEN
        IF LEFT$(t, 1) = "-" THEN sign = "-": t = MID$(t, 2)
        p = INSTR(t, "."): IF p = 0 THEN p = LEN(t) + 1
        r = MID$(t, p): t = LEFT$(t, p - 1)
        DO WHILE LEN(t) > 3: r = "," + RIGHT$(t, 3) + r: t = LEFT$(t, LEN(t) - 3): LOOP
        t = sign + t + r
    END IF
    IF LEFT$(t, 1) = "-" AND fkgcoPre <> "" THEN fkChartNumber$ = "-" + fkgcoPre + MID$(t, 2) + fkgcoSuf ELSE fkChartNumber$ = fkgcoPre + t + fkgcoSuf
END FUNCTION

' The same with no more digits than the value has, two at most.
FUNCTION fkTipNumber$ (v AS DOUBLE)
    DIM stepBy AS DOUBLE
    stepBy = .01
    IF ABS(v * 10 - CLNG(v * 10)) < .001 THEN stepBy = .1
    IF v = INT(v) THEN stepBy = 1
    fkTipNumber$ = fkChartNumber$(v, stepBy)
END FUNCTION

' Takes the series of a chart apart: their names and lists.
SUB fkSeriesOf (values AS STRING, nam() AS STRING, list() AS STRING, sn AS LONG, n AS LONG)
    DIM s AS STRING, i AS LONG, p AS LONG, one AS STRING
    s = fkSwapChar$(fkSwapChar$(values, "|", CHR$(1)), ";", "|"): sn = fkCount&(s): n = 0
    IF sn > UBOUND(list) THEN sn = UBOUND(list)
    FOR i = 1 TO sn
        one = fkSwapChar$(fkItem$(s, i), CHR$(1), "|"): p = INSTR(one, ":")
        nam(i) = ""
        IF p THEN nam(i) = LEFT$(one, p - 1): one = MID$(one, p + 1)
        list(i) = one
        IF fkCount&(one) > n THEN n = fkCount&(one)
    NEXT
END SUB

' The charts that are not made of columns side by side.
SUB fkDrawChart2 (kind AS STRING, labels AS STRING, values AS STRING, w AS LONG, h AS LONG)
    DIM nam(1 TO 64) AS STRING, list(1 TO 64) AS STRING, sn AS LONG, n AS LONG, i AS LONG, j AS LONG, top AS LONG, foot AS LONG, x0 AS LONG, y0 AS LONG, pw AS LONG, ph AS LONG
    DIM low AS DOUBLE, high AS DOUBLE, v AS DOUBLE, stepBy AS DOUBLE, one AS STRING, ink AS _UNSIGNED LONG, a AS DOUBLE, r AS DOUBLE, cx AS SINGLE, cy AS SINGLE, x AS SINGLE, y AS SINGLE, k AS LONG, b AS LONG, p AS LONG
    DIM lowX AS DOUBLE, highX AS DOUBLE, stepX AS DOUBLE, u AS DOUBLE, zero AS LONG, sum AS DOUBLE, below AS DOUBLE, cell AS DOUBLE, first AS LONG
    REDIM parts(1 TO 1) AS STRING, names(1 TO 1) AS STRING, px(1 TO 64) AS SINGLE, py(1 TO 64) AS SINGLE
    fkSeriesOf values, nam(), list(), sn, n
    IF n = 0 OR sn = 0 THEN EXIT SUB
    fkSplit labels, names(), k
    IF kind <> "heat" AND kind <> "candle" THEN fkLegend nam(), sn, w, h, top, foot
    REDIM vals(1 TO sn, 1 TO n) AS DOUBLE, valx(1 TO sn, 1 TO n) AS DOUBLE, many(1 TO sn) AS LONG
    first = -1
    FOR i = 1 TO sn
        fkSplit list(i), parts(), many(i)
        FOR j = 1 TO many(i)
            p = INSTR(parts(j), ",")
            IF kind = "scatter" THEN
                u = fkChartValue#(parts(j)): v = fkChartValue#(MID$(parts(j), p + 1)): valx(i, j) = u
                IF first THEN lowX = u: highX = u
                IF u < lowX THEN lowX = u
                IF u > highX THEN highX = u
            ELSE
                v = fkChartValue#(parts(j))
            END IF
            vals(i, j) = v
            IF first THEN low = v: high = v: first = 0
            IF v < low THEN low = v
            IF v > high THEN high = v
        NEXT
    NEXT
    SELECT CASE kind
        CASE "heat"
            ' the rows are the series, the columns the labels
            FOR i = 1 TO sn
                p = fkSpan&(nam(i), fkgSmall, LEN(nam(i)))
                IF p > x0 THEN x0 = p
            NEXT
            x0 = x0 + fkU&(12): pw = w - x0: ph = h - fkU&(22)
            IF fkgcoHas AND 1 THEN low = fkgcoMin
            IF fkgcoHas AND 2 THEN high = fkgcoMax
            fkSpread low, high
            fkgcgX = x0: fkgcgY = 0: fkgcgW = pw: fkgcgH = ph: fkgcgN = sn
            FOR i = 1 TO sn
                b = ph * (i - 1) \ sn: p = ph * i \ sn - b
                fkText x0 - fkU&(8) - fkSpan&(nam(i), fkgSmall, LEN(nam(i))), b + p \ 2, nam(i), fkgSmall, fkgcMuted
                FOR j = 1 TO many(i)
                    ink = fkMix~&(fkMix~&(fkgcFace, fkgcAccent, .08), fkgcAccent, fkClamp#((vals(i, j) - low) / (high - low), 0, 1))
                    x = x0 + pw * (j - 1) \ n
                    fkFill CLNG(x), b, pw * j \ n - pw * (j - 1) \ n - 2, p - 2, ink
                    one = fkChartNumber$(vals(i, j), 1)
                    IF fkSpan&(one, fkgSmall, LEN(one)) < pw \ n - fkU&(6) AND p > fkU&(16) THEN fkTextIn one, CLNG(x), pw \ n - 2, b + p \ 2 - 1, fkgSmall, fkOnInk~&(ink), 1
                NEXT
            NEXT
            FOR j = 1 TO k
                IF j <= n THEN fkTextIn fkFit$(names(j), fkgSmall, pw \ n), x0 + pw * (j - 1) \ n, pw \ n, h - fkU&(10), fkgSmall, fkgcMuted, 1
            NEXT
        CASE "radar"
            IF low > 0 THEN low = 0
            IF fkgcoHas AND 1 THEN low = fkgcoMin
            IF fkgcoHas AND 2 THEN high = fkgcoMax
            fkSpread low, high
            IF n > 60 OR n < 3 THEN EXIT SUB
            cx = w / 2: cy = top + (h - top - foot) / 2: r = (h - top - foot) / 2 - fkU&(22)
            IF r > w / 2 - fkU&(60) THEN r = w / 2 - fkU&(60)
            IF r < 10 THEN EXIT SUB
            FOR b = 1 TO 4
                FOR j = 1 TO n
                    a = 6.2831853 * (j - 1) / n: x = cx + r * b / 4 * SIN(a): y = cy - r * b / 4 * COS(a)
                    a = 6.2831853 * j / n
                    fkStroke x, y, cx + r * b / 4 * SIN(a), cy - r * b / 4 * COS(a), .5, fkMix~&(fkgcFace, fkgcLine, .8)
                    IF b = 4 THEN fkStroke cx, cy, x, y, .5, fkMix~&(fkgcFace, fkgcLine, .8)
                NEXT
            NEXT
            FOR j = 1 TO n
                IF j <= k THEN
                    a = 6.2831853 * (j - 1) / n: p = fkSpan&(names(j), fkgSmall, LEN(names(j)))
                    x = cx + (r + fkU&(8)) * SIN(a) - p / 2 + SIN(a) * p / 2
                    fkText CLNG(x), CLNG(cy - (r + fkU&(12)) * COS(a)), names(j), fkgSmall, fkgcMuted
                END IF
            NEXT
            FOR i = 1 TO sn
                ink = fkSeries~&(i)
                FOR j = 1 TO n
                    a = 6.2831853 * (j - 1) / n: v = fkClamp#((vals(i, j) - low) / (high - low), 0, 1) * r
                    px(j) = cx + v * SIN(a): py(j) = cy - v * COS(a)
                NEXT
                fkPoly px(), py(), n, fkThin~&(ink, .2)
                FOR j = 1 TO n
                    fkStroke px(j), py(j), px(j MOD n + 1), py(j MOD n + 1), fkgPx / 15, ink
                    fkDisc px(j), py(j), fkgPx / 6, ink
                NEXT
            NEXT
        CASE "hbar", "hstack"
            IF kind = "hstack" THEN
                low = 0: high = 0
                FOR j = 1 TO n
                    sum = 0: below = 0
                    FOR i = 1 TO sn: IF vals(i, j) > 0 THEN sum = sum + vals(i, j) ELSE below = below + vals(i, j)
                    NEXT
                    IF sum > high THEN high = sum
                    IF below < low THEN low = below
                NEXT
            END IF
            IF low > 0 THEN low = 0
            IF high < 0 THEN high = 0
            fkAxis low, high, stepBy, fkMost&((w - fkU&(80)) \ fkU&(80), 2)
            FOR j = 1 TO k
                p = fkSpan&(names(j), fkgSmall, LEN(names(j)))
                IF p > x0 THEN x0 = p
            NEXT
            IF x0 > w \ 3 THEN x0 = w \ 3
            x0 = x0 + fkU&(12): y0 = top: pw = w - x0 - fkU&(16): ph = h - top - foot - fkU&(22)
            fkInAxis vals(), sn, n, low, high
            fkgcgX = x0: fkgcgY = y0: fkgcgW = pw: fkgcgH = ph: fkgcgN = n
            FOR v = low TO high + stepBy / 2 STEP stepBy
                x = x0 + (v - low) / (high - low) * pw: one = fkChartNumber$(v, stepBy)
                fkFill CLNG(x), y0, 1, ph, fkMix~&(fkgcFace, fkgcLine, .6 - .4 * (ABS(v) < stepBy / 1000))
                fkTextIn one, CLNG(x) - 60, 120, h - foot - fkU&(10), fkgSmall, fkgcMuted, 1
            NEXT
            zero = x0 + CLNG((0 - low) / (high - low) * pw): cell = ph / n
            FOR j = 1 TO n
                IF j <= k THEN one = fkFit$(names(j), fkgSmall, x0 - fkU&(8)): fkText x0 - fkU&(8) - fkSpan&(one, fkgSmall, LEN(one)), y0 + CLNG(cell * (j - .5)), one, fkgSmall, fkgcMuted
                sum = 0: below = 0
                FOR i = 1 TO sn
                    ink = fkSeries~&(i): v = vals(i, j)
                    IF kind = "hbar" THEN
                        b = fkMost&(CLNG(cell * .7 / sn), 2): p = y0 + CLNG(cell * (j - .5) - b * sn / 2) + (i - 1) * b
                        r = v / (high - low) * pw
                        IF r >= 0 THEN fkRound zero, p, CLNG(r), b - 1, fkU&(3), ink ELSE fkRound zero + CLNG(r), p, -CLNG(r), b - 1, fkU&(3), ink
                    ELSE
                        b = fkMost&(CLNG(cell * .64), 2): p = y0 + CLNG(cell * (j - .5)) - b \ 2
                        IF v >= 0 THEN
                            x = zero + sum / (high - low) * pw: sum = sum + v
                            fkFill CLNG(x), p, CLNG(zero + sum / (high - low) * pw) - CLNG(x) - 1, b, ink
                        ELSE
                            below = below + v: x = zero + below / (high - low) * pw
                            fkFill CLNG(x), p, CLNG(-v / (high - low) * pw) - 1, b, ink
                        END IF
                    END IF
                NEXT
            NEXT
        CASE ELSE ' scatter and candle: two axes with numbers, or days below
            fkAxis low, high, stepBy, fkMost&((h - top - foot) \ fkU&(45), 2)
            FOR v = low TO high + stepBy / 2 STEP stepBy
                one = fkChartNumber$(v, stepBy): p = fkSpan&(one, fkgSmall, LEN(one))
                IF p > x0 THEN x0 = p
            NEXT
            x0 = x0 + fkU&(10): y0 = top + fkU&(8): pw = w - x0 - fkU&(10): ph = h - y0 - foot - fkU&(24)
            IF kind = "candle" THEN fkInAxis vals(), sn, n, low, high
            fkgcgX = x0: fkgcgY = y0: fkgcgW = pw: fkgcgH = ph: fkgcgN = n
            FOR v = low TO high + stepBy / 2 STEP stepBy
                p = y0 + ph - CLNG((v - low) / (high - low) * ph): one = fkChartNumber$(v, stepBy)
                fkFill x0, p, pw, 1, fkMix~&(fkgcFace, fkgcLine, .6)
                fkText x0 - fkU&(7) - fkSpan&(one, fkgSmall, LEN(one)), p, one, fkgSmall, fkgcMuted
            NEXT
            IF kind = "scatter" THEN
                p = fkgcoHas: fkgcoHas = 0
                fkAxis lowX, highX, stepX, fkMost&(pw \ fkU&(80), 2)
                fkgcoHas = p: fkgcgA = lowX: fkgcgB = highX: fkgcgC = low: fkgcgD = high
                FOR v = lowX TO highX + stepX / 2 STEP stepX
                    x = x0 + (v - lowX) / (highX - lowX) * pw: one = fkNumber$(v, stepX)
                    fkFill CLNG(x), y0, 1, ph, fkMix~&(fkgcFace, fkgcLine, .4)
                    fkTextIn one, CLNG(x) - 60, 120, h - foot - fkU&(10), fkgSmall, fkgcMuted, 1
                NEXT
                FOR i = 1 TO sn
                    ink = fkSeries~&(i)
                    FOR j = 1 TO many(i)
                        x = x0 + (valx(i, j) - lowX) / (highX - lowX) * pw: y = y0 + ph - (vals(i, j) - low) / (high - low) * ph
                        IF vals(i, j) >= low AND vals(i, j) <= high THEN fkDisc x, y, fkU&(5), fkThin~&(ink, .65): fkArc x, y, fkU&(5), 0, 360, 1.2, ink
                    NEXT
                NEXT
            ELSEIF sn >= 4 THEN
                cell = pw / n: b = fkMost&(CLNG(cell * .6), 1)
                FOR j = 1 TO n
                    ink = fkgcGood
                    IF vals(4, j) < vals(1, j) THEN ink = fkgcBad
                    x = x0 + cell * (j - .5)
                    p = y0 + ph - CLNG((vals(2, j) - low) / (high - low) * ph)
                    fkFill CLNG(x), p, 1, y0 + ph - CLNG((vals(3, j) - low) / (high - low) * ph) - p, ink
                    u = vals(1, j): v = vals(4, j): IF u > v THEN SWAP u, v
                    p = y0 + ph - CLNG((v - low) / (high - low) * ph)
                    fkFill CLNG(x) - b \ 2, p, b, fkMost&(y0 + ph - CLNG((u - low) / (high - low) * ph) - p, 1), ink
                NEXT
                p = 1
                DO WHILE cell * p < fkU&(58) AND p < n: p = p + 1: LOOP
                FOR j = 1 TO k STEP p
                    IF j <= n THEN fkTextIn names(j), x0 + CLNG(cell * (j - .5)) - 80, 160, h - fkU&(10), fkgSmall, fkgcMuted, 1
                NEXT
            END IF
    END SELECT
END SUB

' A value of a chart; more than this many digits have no place on an axis.
FUNCTION fkChartValue# (text AS STRING)
    fkChartValue# = fkClamp#(VAL(text), -1000000000000000#, 1000000000000000#)
END FUNCTION

' The ends of an axis are never so near that no step fits between them.
SUB fkSpread (low AS DOUBLE, high AS DOUBLE)
    low = fkClamp#(low, -1000000000000000#, 1000000000000000#): high = fkClamp#(high, -1000000000000000#, 1000000000000000#)
    IF high - low <= ABS(low) * .000001 THEN high = low + 1 + ABS(low) * .01
END SUB

SUB fkInAxis (vals() AS DOUBLE, sn AS LONG, n AS LONG, low AS DOUBLE, high AS DOUBLE)
    DIM i AS LONG, j AS LONG
    FOR i = 1 TO sn
        FOR j = 1 TO n: vals(i, j) = fkClamp#(vals(i, j), low, high): NEXT
    NEXT
END SUB

' Round ends and steps for an axis, with the ends of NextChart.
SUB fkAxis (low AS DOUBLE, high AS DOUBLE, stepBy AS DOUBLE, lines AS LONG)
    IF fkgcoHas AND 1 THEN low = fkgcoMin
    IF fkgcoHas AND 2 THEN high = fkgcoMax
    fkSpread low, high
    stepBy = fkRoundStep#((high - low) / fkClamp#(lines, 2, 8))
    IF (fkgcoHas AND 2) = 0 THEN high = -INT(-high / stepBy) * stepBy
    IF (fkgcoHas AND 1) = 0 THEN low = INT(low / stepBy) * stepBy
END SUB

' The names of the series, on top or at the foot; gives the room they take.
SUB fkLegend (nam() AS STRING, sn AS LONG, w AS LONG, h AS LONG, top AS LONG, foot AS LONG)
    DIM i AS LONG, lx AS LONG, y AS LONG
    IF fkgcoLegend = 0 THEN EXIT SUB
    FOR i = 1 TO sn
        IF nam(i) <> "" THEN EXIT FOR
    NEXT
    IF i > sn THEN EXIT SUB
    lx = fkU&(4): y = fkU&(10): top = fkU&(22)
    IF fkgcoLegend = 2 THEN top = 0: foot = fkU&(22): y = h - fkU&(9)
    FOR i = 1 TO sn
        IF lx < w THEN
            fkRound lx, y - fkU&(5), fkU&(10), fkU&(10), fkU&(3), fkSeries~&(i)
            fkText lx + fkU&(15), y, nam(i), fkgSmall, fkgcMuted
        END IF
        lx = lx + fkU&(15) + fkSpan&(nam(i), fkgSmall, LEN(nam(i))) + fkU&(16)
    NEXT
END SUB

' What is under the mouse in the chart just drawn.
SUB fkChartTip (kind AS STRING, labels AS STRING, values AS STRING)
    DIM nam(1 TO 64) AS STRING, list(1 TO 64) AS STRING, sn AS LONG, n AS LONG, i AS LONG, j AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG, part AS DOUBLE, one AS STRING, title AS STRING, m AS LONG, sum AS DOUBLE, a AS DOUBLE, p AS LONG
    DIM show(1 TO 12) AS STRING, ink(1 TO 12) AS _UNSIGNED LONG
    IF fkgHover = 0 THEN EXIT SUB
    fkSeriesOf values, nam(), list(), sn, n
    IF n = 0 THEN EXIT SUB
    x = fkgMx - fkgX: y = fkgMy - fkgY
    SELECT CASE kind
        CASE "radar": EXIT SUB
        CASE "scatter"
            ' the nearest point, not further than a finger
            a = fkU&(18) * fkU&(18)
            FOR i = 1 TO sn
                FOR p = 1 TO fkCount&(list(i))
                    one = fkItem$(list(i), p)
                    part = (fkgcgX + (VAL(one) - fkgcgA) / (fkgcgB - fkgcgA) * fkgcgW - x) ^ 2 + (fkgcgY + fkgcgH - (VAL(MID$(one, INSTR(one, ",") + 1)) - fkgcgC) / (fkgcgD - fkgcgC) * fkgcgH - y) ^ 2
                    IF part < a THEN a = part: m = 1: ink(1) = fkSeries~&(i): title = nam(i): show(1) = fkSwapChar$(one, ",", " "): j = p
                NEXT
            NEXT
            IF j <= fkCount&(labels) AND j > 0 THEN title = fkItem$(labels, j)
        CASE "pie", "ring"
            IF (x - fkgcgX) ^ 2 + (y - fkgcgY) ^ 2 > fkgcgW ^ 2 OR (x - fkgcgX) ^ 2 + (y - fkgcgY) ^ 2 < fkgcgH ^ 2 THEN EXIT SUB
            a = _ATAN2(x - fkgcgX, fkgcgY - y) / 6.2831853
            IF a < 0 THEN a = a + 1
            FOR i = 1 TO n: sum = sum + ABS(VAL(fkItem$(list(1), i))): NEXT
            IF sum = 0 THEN EXIT SUB
            FOR j = 1 TO n
                part = part + ABS(VAL(fkItem$(list(1), j))) / sum
                IF a <= part THEN EXIT FOR
            NEXT
            IF j > n THEN j = n
            m = 1: ink(1) = fkSeries~&(j)
            show(1) = fkTipNumber$(VAL(fkItem$(list(1), j))) + "  (" + fkNumber$(ABS(VAL(fkItem$(list(1), j))) / sum * 100, .1) + "%)"
        CASE ELSE
            IF fkgcgW < 1 OR fkgcgH < 1 THEN EXIT SUB
            IF kind = "hbar" OR kind = "hstack" OR kind = "heat" THEN
                j = INT((y - fkgcgY) / fkgcgH * fkgcgN) + 1
            ELSE
                j = INT((x - fkgcgX) / fkgcgW * fkgcgN) + 1
            END IF
            IF x < fkgcgX OR x >= fkgcgX + fkgcgW OR y < fkgcgY OR y >= fkgcgY + fkgcgH THEN EXIT SUB
            j = fkClamp#(j, 1, fkgcgN)
            IF kind = "heat" THEN
                i = fkClamp#(INT((x - fkgcgX) / fkgcgW * n) + 1, 1, n)
                title = nam(j) + "  " + fkItem$(labels, i): m = 1: ink(1) = fkgcAccent: show(1) = fkTipNumber$(VAL(fkItem$(list(j), i)))
            ELSE
                FOR i = 1 TO sn
                    one = fkItem$(list(i), j)
                    IF one <> "" AND m < 12 THEN
                        m = m + 1: ink(m) = fkSeries~&(i): show(m) = fkTipNumber$(VAL(one))
                        IF kind = "candle" THEN ink(m) = fkgcMuted
                        IF nam(i) <> "" THEN show(m) = nam(i) + ": " + show(m)
                    END IF
                NEXT
                IF kind <> "hbar" AND kind <> "hstack" THEN fkFill fkgX + fkgcgX + CLNG(fkgcgW * (j - .5) / fkgcgN), fkgY + fkgcgY, 1, fkgcgH, fkThin~&(fkgcInk, .35)
            END IF
    END SELECT
    IF title = "" THEN title = fkItem$(labels, j)
    IF m = 0 THEN EXIT SUB
    w = fkSpan&(title, fkgSmall, LEN(title))
    FOR i = 1 TO m
        p = fkSpan&(show(i), fkgSmall, LEN(show(i))) + fkU&(16)
        IF p > w THEN w = p
    NEXT
    w = w + fkU&(20): h = (m + 1) * fkU&(20) + fkU&(10)
    IF title = "" THEN h = h - fkU&(20)
    x = fkgMx + fkU&(14): y = fkgMy + fkU&(10)
    IF x + w > fkgClipX2 THEN x = fkgMx - w - fkU&(10)
    IF y + h > fkgClipY2 THEN y = fkgMy - h - fkU&(6)
    fkShadowBox x, y, w, h, fkU&(5), 4
    fkBox x, y, w, h, fkU&(5), fkgtColor(2), fkgcLine
    y = y + fkU&(15)
    IF title <> "" THEN fkText x + fkU&(10), y, title, fkgSmall, fkgcMuted: y = y + fkU&(20)
    FOR i = 1 TO m
        fkRound x + fkU&(10), y - fkU&(5), fkU&(10), fkU&(10), fkU&(3), ink(i)
        fkText x + fkU&(26), y, show(i), fkgSmall, fkgcInk: y = y + fkU&(20)
    NEXT
END SUB

'-------------------------------------------------------------------------------
' Text boxes with a list or a mask
'-------------------------------------------------------------------------------

' The words of list that have text in them.
FUNCTION fkMatches$ (list AS STRING, text AS STRING)
    DIM i AS LONG, n AS LONG, r AS STRING, one AS STRING
    REDIM words(1 TO 1) AS STRING
    fkSplit list, words(), n
    FOR i = 1 TO n
        one = words(i)
        IF text = "" OR INSTR(LCASE$(one), LCASE$(text)) > 0 THEN
            IF r <> "" THEN r = r + "|"
            r = r + one
        END IF
    NEXT
    fkMatches$ = r
END FUNCTION

' Lays what was typed over a mask; the cursor stays behind the same character. was is the
' text before: what is left of it knows which signs and digits are those of the mask.
SUB fkLayMask (s AS STRING, was AS STRING, mask AS STRING)
    DIM raw AS STRING, i AS LONG, c AS LONG, r AS STRING, m AS STRING, k AS LONG, before AS LONG, caret AS LONG, ok AS LONG
    DIM a AS LONG, b AS LONG, own AS STRING, part AS STRING
    IF fkgUndid THEN IF fkFitsMask%(s, mask) THEN EXIT SUB
    ' a bytes at the start and b at the end are those of was; the ones between are new
    IF fkFitsMask%(was, mask) THEN
        DO WHILE b < LEN(s) - fkgsCaret(fkgS) AND b < LEN(was)
            IF ASC(s, LEN(s) - b) <> ASC(was, LEN(was) - b) THEN EXIT DO
            b = b + 1
        LOOP
        DO WHILE a < fkgsCaret(fkgS) AND a < LEN(was) - b
            IF ASC(s, a + 1) <> ASC(was, a + 1) THEN EXIT DO
            a = a + 1
        LOOP
    END IF
    part = STRING$(LEN(s) - a - b, "#")
    IF a = 0 THEN part = fkMaskPart$(LEFT$(s, LEN(s) - b), mask)
    own = LEFT$(mask, a) + part + MID$(mask, LEN(was) - b + 1, b)
    caret = -1
    FOR i = 1 TO LEN(s)
        c = ASC(s, i): m = MID$(own, i, 1)
        IF i - 1 = fkgsCaret(fkgS) THEN before = LEN(raw)
        IF m = "#" OR m = "A" THEN IF fkIsPlain%(c) THEN raw = raw + CHR$(c)
    NEXT
    IF fkgsCaret(fkgS) >= LEN(s) THEN before = LEN(raw)
    k = 1
    FOR i = 1 TO LEN(mask)
        IF k > LEN(raw) THEN EXIT FOR
        m = MID$(mask, i, 1)
        IF m = "#" OR m = "A" THEN
            DO WHILE k <= LEN(raw)
                c = ASC(raw, k)
                ok = (c >= 48 AND c <= 57)
                IF m = "A" THEN ok = NOT ok
                IF ok THEN EXIT DO
                k = k + 1
            LOOP
            IF k > LEN(raw) THEN EXIT FOR
            r = r + MID$(raw, k, 1)
            IF k = before THEN caret = LEN(r)
            k = k + 1
        ELSE
            r = r + m
        END IF
    NEXT
    s = r
    IF caret < 0 THEN caret = LEN(r)
    IF before = 0 THEN caret = 0
    fkgsCaret(fkgS) = caret: fkgsAnchor(fkgS) = caret
END SUB

' Whether a text is laid out as a mask, as far as it goes.
FUNCTION fkFitsMask% (s AS STRING, mask AS STRING)
    DIM i AS LONG, c AS LONG, m AS LONG
    IF LEN(s) > LEN(mask) THEN EXIT FUNCTION
    FOR i = 1 TO LEN(s)
        c = ASC(s, i): m = ASC(mask, i)
        IF m = 35 THEN
            IF c < 48 OR c > 57 THEN EXIT FUNCTION
        ELSEIF m = 65 THEN
            IF (c OR 32) < 97 OR (c OR 32) > 122 THEN EXIT FUNCTION
        ELSEIF c <> m THEN
            EXIT FUNCTION
        END IF
    NEXT
    fkFitsMask% = -1
END FUNCTION

' For every byte of a text that was typed or pasted, "#" when it is for the mask to lay
' out. A single digit always is; a longer text may bring what the mask begins with, as the
' +66 of a telephone number: when it is laid out as the mask, starts with the same sign,
' or has more digits and letters than there is room for.
FUNCTION fkMaskPart$ (s AS STRING, mask AS STRING)
    DIM i AS LONG, p AS LONG, c AS LONG, k AS LONG, room AS LONG, n AS LONG, signs AS LONG, m AS STRING, lead AS STRING
    fkMaskPart$ = STRING$(LEN(s), "#")
    IF LEN(s) < 2 THEN EXIT FUNCTION
    FOR i = 1 TO LEN(mask)
        m = MID$(mask, i, 1)
        IF m = "#" OR m = "A" THEN
            room = room + 1
        ELSEIF fkIsPlain%(ASC(m)) THEN
            IF room = 0 THEN lead = lead + m
        ELSEIF i <= LEN(s) THEN
            signs = -1
        END IF
    NEXT
    IF signs THEN IF fkFitsMask%(s, mask) THEN fkMaskPart$ = LEFT$(mask, LEN(s)): EXIT FUNCTION
    IF lead = "" THEN EXIT FUNCTION
    FOR i = 1 TO LEN(s)
        c = ASC(s, i)
        IF fkIsPlain%(c) THEN
            n = n + 1
            IF n <= LEN(lead) THEN
                IF c <> ASC(lead, n) THEN EXIT FUNCTION
                p = i
            END IF
        END IF
    NEXT
    IF n < LEN(lead) THEN EXIT FUNCTION
    k = ASC(mask)
    IF n > room OR (ASC(s) = k AND fkIsPlain%(k) = 0) THEN fkMaskPart$ = SPACE$(p) + STRING$(LEN(s) - p, "#")
END FUNCTION

' A digit or a letter of the English alphabet.
FUNCTION fkIsPlain% (c AS LONG)
    fkIsPlain% = ((c >= 48 AND c <= 57) OR (c >= 65 AND c <= 90) OR (c >= 97 AND c <= 122))
END FUNCTION

'-------------------------------------------------------------------------------
' Popup lists: the list of a combo box (kind 1), a menu (kind 2), a list with ticks (kind 5)
'-------------------------------------------------------------------------------

SUB fkOpenPopup (kind AS LONG, items AS STRING, x AS LONG, y AS LONG, w AS LONG, value AS LONG)
    fkgPopup = fkgS: fkgPopKind = kind: fkgPopItems = items
    fkgPopX = x: fkgPopY = y: fkgPopW = w: fkgPopValue = value
    ' a list that only changes while typing is open already
    IF kind <> 1 OR fkgNow - fkgPopSeen > .2 THEN fkgPopSince = fkgNow
    fkgPopHot = value: fkgPopNew = -1: fkgSubOf = 0: fkgSubHot = 0: fkgPickSub = 0
    fkgPopTop = 0
    IF value > 8 THEN fkgPopTop = value - 8
END SUB

' Draws the open popup over the window and lets the user choose.
SUB fkPopupFrame
    DIM n AS LONG, i AS LONG, rh AS LONG, rowsN AS LONG, x AS LONG, y AS LONG, yy AS LONG, h AS LONG, p AS LONG, move AS LONG, pick AS LONG
    DIM item AS STRING, keys AS STRING, pad AS LONG, inside AS LONG, ih AS LONG, tick AS LONG, subs AS STRING, subY AS LONG, tx AS LONG
    IF fkgsFrame(fkgPopup) <> fkgFrame THEN fkgPopup = 0: EXIT SUB
    fkgPopSeen = fkgNow
    IF fkgPopKind >= 3 AND fkgPopKind <> 5 THEN fkSpecialPopup: EXIT SUB
    n = fkCount&(fkgPopItems)
    rh = fkU&(30): pad = fkU&(5)
    rowsN = n
    IF fkgPopKind <> 2 AND rowsN > 8 THEN rowsN = 8
    h = 2 * pad
    FOR i = 1 TO rowsN
        IF fkgPopKind = 2 AND fkItem$(fkgPopItems, i) = "-" THEN h = h + fkU&(9) ELSE h = h + rh
    NEXT
    x = fkgPopX: y = fkgPopY
    IF x + fkgPopW > fkgW THEN x = fkgW - fkgPopW
    IF y + h > fkgH AND fkgPopKind = 2 THEN y = fkgH - h
    IF y < 0 THEN y = 0
    IF y + h > fkgH AND fkgPopKind <> 2 AND fkgPopAt - h - fkU&(3) >= 0 THEN y = fkgPopAt - h - fkU&(3)
    inside = (fkgMx >= x AND fkgMx < x + fkgPopW AND fkgMy >= y AND fkgMy < y + h)
    ' keyboard
    move = 0
    IF fkgSubOf = 0 OR fkgSubHot = 0 THEN
        IF fkTakeKey%(20480, 0) THEN move = 1: fkgSubOf = 0
        IF fkTakeKey%(18432, 0) THEN move = -1: fkgSubOf = 0
        ' Home, End, PgUp and PgDn: to the place beside the one that is meant, and a step from there
        IF fkTakeKey%(18176, 0) THEN move = 1: fkgPopHot = 0: fkgSubOf = 0
        IF fkTakeKey%(20224, 0) THEN move = -1: fkgPopHot = n + 1: fkgSubOf = 0
        IF fkTakeKey%(18688, 0) THEN move = -1: fkgPopHot = fkClamp#(fkgPopHot - rowsN + 1, 2, n + 1): fkgSubOf = 0
        IF fkTakeKey%(20736, 0) THEN move = 1: fkgPopHot = fkClamp#(fkgPopHot + rowsN - 1, 0, n - 1): fkgSubOf = 0
    END IF
    IF move THEN
        FOR i = 1 TO n
            fkgPopHot = fkgPopHot + move
            IF fkgPopHot > n THEN fkgPopHot = 1
            IF fkgPopHot < 1 THEN fkgPopHot = n
            IF fkItem$(fkgPopItems, fkgPopHot) <> "-" THEN EXIT FOR
        NEXT
        IF fkgPopHot <= fkgPopTop THEN fkgPopTop = fkgPopHot - 1
        IF fkgPopHot > fkgPopTop + rowsN THEN fkgPopTop = fkgPopHot - rowsN
    END IF
    IF inside AND fkgWheel <> 0 THEN fkgPopTop = fkgPopTop + fkgWheel
    IF fkgPopTop > n - rowsN THEN fkgPopTop = n - rowsN
    IF fkgPopTop < 0 THEN fkgPopTop = 0
    IF fkgPopHot > 0 AND fkgPopHot <= n AND (fkgSubOf = 0 OR fkgSubHot = 0) THEN
        IF fkgPopKind = 2 THEN subs = fkSubItems$(fkItem$(fkgPopItems, fkgPopHot))
        IF fkgPopKind = 5 THEN IF fkTakeKey%(32, 0) THEN pick = fkgPopHot
        IF fkTakeKey%(13, 0) THEN pick = fkgPopHot
        IF subs <> "" THEN IF pick <> 0 OR fkTakeKey%(19712, 0) <> 0 THEN pick = 0: fkgSubOf = fkgPopHot: fkgSubHot = 1
    END IF
    fkUnroll y, h
    ' the box, with a soft shadow
    FOR i = 1 TO 4
        fkOutline x - i, y - i + 2, fkgPopW + 2 * i, h + 2 * i, fkU&(6) + i, _RGBA32(0, 0, 20, 30 - 6 * i), 1
    NEXT
    fkBox x, y, fkgPopW, h, fkU&(6), fkgcFace, fkgcLine
    yy = y + pad
    FOR i = fkgPopTop + 1 TO fkgPopTop + rowsN
        item = fkItem$(fkgPopItems, i)
        ih = rh
        IF fkgPopKind = 2 AND item = "-" THEN
            ih = fkU&(9)
            fkFill x + fkU&(10), yy + ih \ 2, fkgPopW - fkU&(20), 1, fkgcLine
        ELSE
            IF inside AND fkgMy >= yy AND fkgMy < yy + ih AND fkgSubHot = 0 OR (inside AND fkgMy >= yy AND fkgMy < yy + ih AND i <> fkgSubOf) THEN
                IF fkgNow - fkgTipAt < .05 THEN fkgPopHot = i: fkgSubHot = 0: fkgSubOf = 0 ' the mouse moved here
                IF fkgPopKind = 2 THEN
                    IF INSTR(item, "{") THEN
                        fkgSubOf = i
                    ELSEIF fkgRelease AND fkgPopNew = 0 THEN
                        pick = i
                    END IF
                ELSEIF fkgRelease AND fkgPopNew = 0 THEN
                    pick = i
                END IF
            END IF
            IF i = fkgPopHot THEN fkRound x + pad, yy, fkgPopW - 2 * pad, ih, fkU&(4), fkgcSoft
            keys = "": tx = x + fkU&(14)
            IF fkgPopKind = 2 THEN
                IF i = fkgSubOf THEN subY = yy
                fkMenuParts item, keys, tick, subs
                fkText x + fkgPopW - fkU&(16) - fkSpan&(keys, fkgSmall, LEN(keys)), yy + ih \ 2, keys, fkgSmall, fkgcMuted
                IF subs <> "" THEN fkIconAt "right", x + fkgPopW - fkU&(24), yy + ih \ 2, fkU&(14), fkgcMuted
                IF tick THEN
                    IF tick = 1 THEN fkIcon "ok", tx - fkU&(3), yy + ih \ 2, 0, fkgcAccent
                    tx = tx + fkU&(20)
                END IF
            ELSEIF fkgPopKind = 5 THEN
                fkTick tx, yy + (ih - fkU&(18)) \ 2, fkU&(18), fkU&(4), ABS(MID$(fkgPopTicks, i, 1) = "1")
                tx = tx + fkU&(27)
            ELSEIF i = fkgPopValue THEN
                p = x + fkgPopW - fkU&(22)
                fkStroke p, yy + ih \ 2, p + fkU&(3), yy + ih \ 2 + fkU&(4), fkgPx / 11, fkgcAccent
                fkStroke p + fkU&(3), yy + ih \ 2 + fkU&(4), p + fkU&(10), yy + ih \ 2 - fkU&(4), fkgPx / 11, fkgcAccent
            END IF
            fkText tx, yy + ih \ 2, fkFit$(item, fkgBody, fkgPopW - (tx - x) + fkU&(14) - fkHi& - fkSpan&(keys, fkgSmall, LEN(keys))), fkgBody, fkgcInk
        END IF
        yy = yy + ih
    NEXT
    IF n > rowsN THEN
        p = (h * rowsN) \ n
        fkRound x + fkgPopW - fkU&(6), y + ((h - p) * fkgPopTop) \ (n - rowsN), fkU&(3), p, 1, fkgcMuted
    END IF
    IF fkgSubOf > 0 AND subY > 0 THEN fkSubMenu x, subY - pad, pick, inside
    IF pick > 0 AND fkgPopKind = 5 THEN
        ' the list stays open for more
        IF pick <= LEN(fkgPopTicks) THEN MID$(fkgPopTicks, pick, 1) = CHR$(97 - ASC(fkgPopTicks, pick))
        fkgPickSlot = fkgPopup
    ELSEIF pick THEN
        fkgPickSlot = fkgPopup: fkgPick = pick: fkgPopup = 0
    ELSEIF fkTakeKey%(27, 0) THEN
        fkgPopup = 0
    ELSEIF fkgPress AND inside = 0 AND fkgPopNew = 0 THEN
        fkgPopup = 0
        fkgActive = -1 ' this press only closed the list
    END IF
    fkgPopNew = 0
END SUB

' What a menu item says: its text, the keys behind "=", the tick (1 for "[x]", 2 for "[ ]")
' and the items of its submenu, which stand in { } with ; between them.
SUB fkMenuParts (item AS STRING, keys AS STRING, tick AS LONG, subs AS STRING)
    DIM p AS LONG
    keys = "": tick = 0: subs = fkSubItems$(item)
    IF subs <> "" THEN item = LEFT$(item, INSTR(item, "{") - 1)
    IF LCASE$(LEFT$(item, 3)) = "[x]" THEN tick = 1
    IF LEFT$(item, 3) = "[ ]" THEN tick = 2
    IF tick THEN item = LTRIM$(MID$(item, 4))
    p = INSTR(item, "=")
    IF p THEN keys = MID$(item, p + 1): item = LEFT$(item, p - 1)
END SUB

FUNCTION fkSubItems$ (item AS STRING)
    DIM p AS LONG, q AS LONG
    p = INSTR(item, "{"): q = INSTR(item, "}")
    IF p > 1 AND q > p + 1 THEN fkSubItems$ = fkSwapChar$(MID$(item, p + 1, q - p - 1), ";", "|")
END FUNCTION

' The text of the item that was chosen: "Item", or "Item:One" of a submenu.
FUNCTION fkMenuPick$ (items AS STRING)
    DIM item AS STRING, keys AS STRING, tick AS LONG, subs AS STRING, one AS STRING
    IF fkgPick < 1 THEN EXIT FUNCTION
    item = fkItem$(items, fkgPick)
    fkMenuParts item, keys, tick, subs
    IF subs <> "" AND fkgPickSub > 0 THEN
        one = fkItem$(subs, fkgPickSub)
        fkMenuParts one, keys, tick, subs
        item = item + ":" + one
    END IF
    fkMenuPick$ = item
END FUNCTION

' The submenu beside the open menu, whose left edge is at x.
SUB fkSubMenu (x AS LONG, y AS LONG, pick AS LONG, inside AS LONG)
    DIM list AS STRING, n AS LONG, i AS LONG, w AS LONG, h AS LONG, sx AS LONG, sy AS LONG, yy AS LONG, ih AS LONG, item AS STRING, keys AS STRING, tick AS LONG, subs AS STRING, move AS LONG, done AS LONG, over AS LONG, tx AS LONG
    list = fkSubItems$(fkItem$(fkgPopItems, fkgSubOf)): n = fkCount&(list)
    IF n < 1 THEN fkgSubOf = 0: EXIT SUB
    w = fkMenuWidth&(list): h = 2 * fkU&(5)
    FOR i = 1 TO n
        IF fkItem$(list, i) = "-" THEN h = h + fkU&(9) ELSE h = h + fkU&(30)
    NEXT
    sx = x + fkgPopW - fkU&(4)
    IF sx + w > fkgW THEN sx = x - w + fkU&(4)
    IF sx < 0 THEN sx = 0
    sy = y
    IF sy + h > fkgH THEN sy = fkgH - h
    IF sy < 0 THEN sy = 0
    IF fkgSubHot > 0 THEN
        IF fkTakeKey%(20480, 0) THEN move = 1
        IF fkTakeKey%(18432, 0) THEN move = -1
        FOR i = 1 TO n * ABS(move)
            fkgSubHot = fkgSubHot + move
            IF fkgSubHot > n THEN fkgSubHot = 1
            IF fkgSubHot < 1 THEN fkgSubHot = n
            IF fkItem$(list, fkgSubHot) <> "-" THEN EXIT FOR
        NEXT
        IF fkTakeKey%(13, 0) THEN done = fkgSubHot
        IF fkTakeKey%(19200, 0) THEN fkgSubOf = 0: fkgSubHot = 0: EXIT SUB
    END IF
    over = (fkgMx >= sx AND fkgMx < sx + w AND fkgMy >= sy AND fkgMy < sy + h)
    fkShadowBox sx, sy, w, h, fkU&(6), 4
    fkBox sx, sy, w, h, fkU&(6), fkgcFace, fkgcLine
    yy = sy + fkU&(5)
    FOR i = 1 TO n
        item = fkItem$(list, i): ih = fkU&(30)
        IF item = "-" THEN
            ih = fkU&(9): fkFill sx + fkU&(10), yy + ih \ 2, w - fkU&(20), 1, fkgcLine
        ELSE
            IF over AND fkgMy >= yy AND fkgMy < yy + ih THEN
                fkgSubHot = i
                IF fkgRelease THEN done = i
            END IF
            IF i = fkgSubHot THEN fkRound sx + fkU&(5), yy, w - 2 * fkU&(5), ih, fkU&(4), fkgcSoft
            fkMenuParts item, keys, tick, subs
            tx = sx + fkU&(14)
            IF tick THEN
                IF tick = 1 THEN fkIcon "ok", tx - fkU&(3), yy + ih \ 2, 0, fkgcAccent
                tx = tx + fkU&(20)
            END IF
            fkText sx + w - fkU&(16) - fkSpan&(keys, fkgSmall, LEN(keys)), yy + ih \ 2, keys, fkgSmall, fkgcMuted
            fkText tx, yy + ih \ 2, item, fkgBody, fkgcInk
        END IF
        yy = yy + ih
    NEXT
    IF done THEN pick = fkgSubOf: fkgPickSub = done
    ' a press in it does not close the menu
    IF over THEN inside = -1
END SUB

FUNCTION fkMenuWidth& (items AS STRING)
    DIM i AS LONG, w AS LONG, most AS LONG, item AS STRING, keys AS STRING, tick AS LONG, subs AS STRING
    FOR i = 1 TO fkCount&(items)
        item = fkItem$(items, i)
        IF INSTR(item, "{") > 0 OR LEFT$(item, 1) = "[" THEN fkMenuParts item, keys, tick, subs: item = item + keys + "ww"
        w = fkSpan&(item, fkgBody, LEN(item))
        IF w > most THEN most = w
    NEXT
    most = most + fkU&(60)
    IF most < fkU&(150) THEN most = fkU&(150)
    fkMenuWidth& = most
END FUNCTION

'-------------------------------------------------------------------------------
' Dialogs
'-------------------------------------------------------------------------------

' Keeps the layout, the clipping and the open scroll box, for a panel or a dialog, and
' brings them back.
SUB fkPush
    DIM i AS LONG
    IF fkgKeepN >= 24 THEN EXIT SUB
    fkgKeepN = fkgKeepN + 1
    fkgKeep(fkgKeepN) = fkgLay
    fkgKeepC(fkgKeepN, 1) = fkgClipX1: fkgKeepC(fkgKeepN, 2) = fkgClipY1
    fkgKeepC(fkgKeepN, 3) = fkgClipX2: fkgKeepC(fkgKeepN, 4) = fkgClipY2
    fkgKeepS(fkgKeepN, 1) = fkgScrollSlot: fkgKeepS(fkgKeepN, 2) = fkgScrollX: fkgKeepS(fkgKeepN, 3) = fkgScrollY
    fkgKeepS(fkgKeepN, 4) = fkgScrollW: fkgKeepS(fkgKeepN, 5) = fkgScrollH
    FOR i = 1 TO 32: fkgKeepRow(fkgKeepN, i) = fkgRowW(i): NEXT
END SUB

SUB fkPop
    DIM i AS LONG
    IF fkgKeepN < 1 THEN EXIT SUB
    fkgLay = fkgKeep(fkgKeepN)
    fkgClipX1 = fkgKeepC(fkgKeepN, 1): fkgClipY1 = fkgKeepC(fkgKeepN, 2)
    fkgClipX2 = fkgKeepC(fkgKeepN, 3): fkgClipY2 = fkgKeepC(fkgKeepN, 4)
    fkgScrollSlot = fkgKeepS(fkgKeepN, 1): fkgScrollX = fkgKeepS(fkgKeepN, 2): fkgScrollY = fkgKeepS(fkgKeepN, 3)
    fkgScrollW = fkgKeepS(fkgKeepN, 4): fkgScrollH = fkgKeepS(fkgKeepN, 5)
    FOR i = 1 TO 32: fkgRowW(i) = fkgKeepRow(fkgKeepN, i): NEXT
    fkgKeepN = fkgKeepN - 1
END SUB

' The column that is left beside the menu bar, tool bar and side bar.
SUB fkDockColumn
    ColumnAt fkgDockX + fkU&(fkgPadN), fkgDock + fkU&(fkgPadN), fkgW - fkgDockX - 2 * fkU&(fkgPadN)
END SUB

' A dialog has frames of its own, drawn over a copy of the last whole frame. Its
' parts: Begin once, Frame and fkFinishFrame for every frame, End once, which goes
' back to the half-drawn frame the dialog was opened in.
SUB fkDialogBegin (key AS STRING)
    DIM n AS LONG
    IF fkgOpen = 0 THEN Form "", 520, 320
    IF fkgDlgN >= 8 THEN EXIT SUB
    fkPush
    n = fkgDlgN + 1: fkgDlgN = n
    fkgdKey(n) = key: fkgdFocus(n) = fkgFocus: fkgdScope(n) = fkgScope: fkgdStarted(n) = fkgStarted
    ' a question that is asked because the window closes is not closed by that
    fkgdQuit(n) = fkgQuit: fkgQuit = 0
    fkgdTurn(n) = 0: fkgdDone(n) = 0: fkgdFrame(n) = fkgFrame: fkgdClear(n) = 0
    fkgScrollSlot = 0
    fkgPopup = 0
    ' the last whole frame, without one that still fades away over it
    IF fkgFadeImg < -1 AND fkgClean < -1 THEN
        fkgdBack(n) = _COPYIMAGE(fkgClean, 32)
    ELSE
        fkgdBack(n) = _COPYIMAGE(0, 32)
    END IF
    FormFade
    fkgDialogAt = fkgNow
    IF fkgStarted THEN fkgdWork(n) = _COPYIMAGE(fkgCanvas, 32) ELSE fkgdWork(n) = 0
END SUB

SUB fkDialogFrame
    DIM n AS LONG
    n = fkgDlgN
    fkgdTurn(n) = fkgdTurn(n) + 1
    fkStartFrame
    fkgScope = fkgdScope(n) + fkgdKey(n) + "/"
    ' what opened it is over
    IF fkgdTurn(n) = 1 THEN fkgKeyN = 0: fkgPress = 0: fkgRelease = 0: fkgRight = 0: fkgActive = -1: fkgFocus = 0
    fkTheme
    IF fkgdStarted(n) THEN _PUTIMAGE , fkgdBack(n), fkgCanvas ELSE fkFill 0, 0, fkgW, fkgH, fkgcBack
    IF fkgdClear(n) = 0 THEN fkFill 0, 0, fkgW, fkgH, _RGBA32(8, 11, 30, 120)
END SUB

SUB fkDialogEnd
    DIM n AS LONG, i AS LONG
    n = fkgDlgN
    IF n < 1 THEN EXIT SUB
    fkStartFrame
    fkgScope = fkgdScope(n)
    fkgKeyN = 0: fkgPress = 0: fkgRelease = 0: fkgRight = 0: fkgWheel = 0: fkgPopup = 0
    fkPop
    fkgFocus = fkgdFocus(n): fkgS = 0: fkgHover = 0: fkgChanged = 0
    ' the window behind it comes back, for another dialog that may follow at once
    FormFade
    _PUTIMAGE (0, 0), fkgdBack(n), 0
    IF fkgClean < -1 THEN _FREEIMAGE fkgClean: fkgClean = 0
    ' for the widgets of the window behind it no time has passed: those drawn before the
    ' dialog belong to this frame, the others to the last one
    FOR i = 1 TO fkgSlotN
        IF fkgsFrame(i) = fkgdFrame(n) THEN
            fkgsFrame(i) = fkgFrame
        ELSEIF fkgsFrame(i) = fkgdFrame(n) - 1 THEN
            fkgsFrame(i) = fkgFrame - 1
        END IF
    NEXT
    IF fkgdWork(n) < -1 THEN
        _PUTIMAGE , fkgdWork(n), fkgCanvas
        _FREEIMAGE fkgdWork(n)
    ELSE
        _DEST 0
    END IF
    _FREEIMAGE fkgdBack(n)
    IF fkgdQuit(n) THEN fkgQuit = -1
    fkgDlgN = n - 1
END SUB

' Ends a dialog whose loop was left in the middle. The rest of that frame was drawn in the
' dialog: the widgets behind it count as drawn, and keep the keyboard.
SUB fkDialogLeft
    DIM i AS LONG
    fkDialogEnd
    FOR i = 1 TO fkgSlotN
        IF fkgsFrame(i) = fkgFrame - 1 THEN fkgsFrame(i) = fkgFrame
    NEXT
END SUB

' Draws the box of a dialog in the middle of the window; gives where it is, and its
' size when the window is smaller.
SUB fkDialogBox (title AS STRING, w AS LONG, h AS LONG, x AS LONG, y AS LONG)
    DIM i AS LONG
    IF w > fkgW - fkU&(24) THEN w = fkgW - fkU&(24)
    IF h > fkgH - fkU&(16) THEN h = fkgH - fkU&(16)
    x = (fkgW - w) \ 2: y = (fkgH - h) \ 2 + CLNG(fkU&(18) * (1 - fkPart!(fkgDialogAt, .22)))
    FOR i = 1 TO 5
        fkOutline x - i, y - i + 2, w + 2 * i, h + 2 * i, fkU&(9) + i, _RGBA32(0, 0, 20, 34 - 6 * i), 1
    NEXT
    fkRound x, y, w, h, fkU&(9), fkgcFace
    fkOutline x, y, w, h, fkU&(9), fkgcLine, 1
    fkText x + fkU&(20), y + fkU&(30), fkFit$(title, fkgBold, w - 2 * fkU&(20) - fkU&(30)), fkgBold, fkgcInk
END SUB

' The width of a button of a dialog.
FUNCTION fkDialogButton& (text AS STRING)
    DIM w AS LONG
    w = fkSpan&(text, fkgPlainFont, LEN(text)) + 2 * fkU&(18)
    IF w < fkU&(84) THEN w = fkU&(84)
    fkDialogButton& = w
END FUNCTION

' The buttons of a dialog, from left to right; the last one ends at right. Gives the
' number of the one that was clicked.
FUNCTION fkDialogButtons& (buttons AS STRING, right AS LONG, y AS LONG)
    DIM i AS LONG, n AS LONG, bx AS LONG, bw AS LONG, one AS STRING
    n = fkCount&(buttons)
    bx = right + fkU&(10)
    FOR i = 1 TO n
        bx = bx - fkDialogButton&(fkSay$(fkItem$(buttons, i))) - fkU&(10)
    NEXT
    FOR i = 1 TO n
        one = fkSay$(fkItem$(buttons, i))
        bw = fkDialogButton&(one)
        NextAt bx, y, bw
        IF fkAnyButton%(one, i = 1) THEN fkDialogButtons& = i
        IF fkgdTurn(fkgDlgN) = 1 AND i = 1 AND fkgFocus = 0 THEN SetFocus
        bx = bx + bw + fkU&(10)
    NEXT
END FUNCTION

' A message with buttons. asks = -1 shows a text box for answer. Gives the number of
' the button, or 0.
FUNCTION fkDialog& (title AS STRING, text AS STRING, buttons AS STRING, answer AS STRING, asks AS LONG, mark AS STRING)
    DIM w AS LONG, h AS LONG, x AS LONG, y AS LONG, lh AS LONG, tx AS LONG
    DIM result AS LONG, done AS LONG, i AS LONG, part AS STRING, ink AS _UNSIGNED LONG, room AS LONG, tall AS LONG, s AS LONG
    fkDialogBegin "msg/"
    lh = fkU&(23)
    DO
        fkDialogFrame
        IF mark <> "" THEN tx = fkU&(46)
        w = fkU&(400)
        IF w > fkgW - fkU&(24) THEN w = fkgW - fkU&(24)
        fkWrap text, fkgBody, w - 2 * fkU&(20) - tx
        h = fkU&(58) + fkgLineN * lh + fkU&(18) + fkHi& + fkU&(18)
        IF text = "" THEN h = h - lh
        IF asks THEN h = h + fkU&(44)
        ' a text that is higher than the window scrolls
        room = fkgH - fkU&(16) - (h - fkgLineN * lh)
        tall = (fkgLineN * lh > room)
        IF room < 1 THEN room = 1
        IF tall THEN h = fkgH - fkU&(16): fkWrap text, fkgBody, w - 2 * fkU&(20) - tx - fkU&(14)
        fkDialogBox title, w, h, x, y
        SELECT CASE LCASE$(mark)
            CASE "error", "delete": ink = _RGB32(214, 69, 69)
            CASE "warning": ink = _RGB32(226, 148, 20)
            CASE "ok": ink = fkgcGood
            CASE ELSE: ink = fkgcAccent
        END SELECT
        IF mark <> "" THEN fkIcon mark, x + fkU&(20), y + fkU&(52) + fkU&(16), -1, ink
        IF tall THEN
            ColumnAt x + fkU&(20) + tx, y + fkU&(52), w - 2 * fkU&(20) - tx
            NextId "text"
            ScrollBox room
            s = fkgScrollSlot
            IF fkTakeKey%(18432, 0) THEN fkgsScroll(s) = fkgsScroll(s) - lh
            IF fkTakeKey%(20480, 0) THEN fkgsScroll(s) = fkgsScroll(s) + lh
            IF fkTakeKey%(18688, 0) THEN fkgsScroll(s) = fkgsScroll(s) - room + lh
            IF fkTakeKey%(20736, 0) THEN fkgsScroll(s) = fkgsScroll(s) + room - lh
            FOR i = 1 TO fkgLineN
                part = MID$(text, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i))
                IF fkgLay.y + lh >= fkgClipY1 AND fkgLay.y <= fkgClipY2 THEN fkText fkgLay.x, fkgLay.y + lh \ 2, part, fkgBody, fkgcInk
                fkgLay.y = fkgLay.y + lh
            NEXT
            fkgLay.y = fkgLay.y + fkU&(10)
            ScrollEnd
        ELSE
            FOR i = 1 TO fkgLineN
                part = MID$(text, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i))
                fkText x + fkU&(20) + tx, y + fkU&(52) + (i - 1) * lh + lh \ 2, part, fkgBody, fkgcInk
            NEXT
        END IF
        IF asks THEN
            NextAt x + fkU&(20) + tx, y + h - fkU&(18) - fkHi& - fkU&(50), w - 2 * fkU&(20) - tx
            answer = TextBox$("", answer)
            IF fkgdTurn(fkgDlgN) = 1 THEN SetFocus: fkgsAnchor(fkgS) = 0: fkgsCaret(fkgS) = LEN(answer): fkgUndoSlot = 0
            IF IsEntered% THEN result = 1: done = -1
        END IF
        i = fkDialogButtons&(buttons, x + w - fkU&(20), y + h - fkU&(18) - fkHi&)
        IF i THEN result = i: done = -1
        IF fkTakeKey%(27, 0) THEN result = 0: done = -1
        IF fkgQuit THEN result = 0: done = -1
        fkFinishFrame
    LOOP UNTIL done
    fkDialogEnd
    fkDialog& = result
END FUNCTION

'-------------------------------------------------------------------------------
' Files and folders
'-------------------------------------------------------------------------------

' The dialog of OpenBox (mode 1), SaveBox (2) and FolderBox (3).
FUNCTION fkFileBox$ (title AS STRING, mode AS LONG, file AS STRING, patterns AS STRING, folder AS STRING)
    DIM place AS STRING, typed AS STRING, entry AS STRING, result AS STRING, buttons AS STRING, full AS STRING
    DIM w AS LONG, h AS LONG, x AS LONG, y AS LONG, n AS LONG, row AS LONG, i AS LONG, done AS LONG, take AS LONG, foot AS LONG
    REDIM names(1 TO 1) AS STRING
    place = folder
    IF place = "" THEN place = fkgFolder
    IF place = "" THEN place = _CWD$
    place = fkFolder$(place)
    IF _DIREXISTS(place) = 0 THEN place = fkFolder$(_CWD$)
    buttons = fkItem$("Open|Save|Choose", mode) + "|Cancel"
    entry = file: typed = place
    fkListFolder place, patterns, mode, names(), n
    fkDialogBegin "file/"
    DO
        fkDialogFrame
        take = 0
        w = fkU&(560): h = fkU&(430)
        fkDialogBox title, w, h, x, y
        ColumnAt x + fkU&(20), y + fkU&(52), w - 2 * fkU&(20)
        RowWidths LTRIM$(STR$(fkU&(40))) + " *"
        NextIcon "up"
        IF Button%("") THEN place = fkParent$(place): row = 0: typed = place: fkListFolder place, patterns, mode, names(), n
        NextId "place"
        typed = TextBox$("", typed)
        IF IsEntered% THEN
            IF _DIREXISTS(fkFolder$(typed)) THEN place = fkFolder$(typed): row = 0: fkListFolder place, patterns, mode, names(), n
            typed = place
        END IF
        foot = fkU&(18) + fkHi&
        IF mode < 3 THEN foot = foot + fkU&(44)
        NextHeight y + h - foot - fkU&(12) - fkgLay.y
        NextId "files"
        row = ListBox&(names(), n, row)
        IF fkgdTurn(fkgDlgN) = 1 AND mode <> 2 THEN SetFocus
        IF IsChanged% AND mode < 3 THEN IF LEFT$(names(row), 1) = CHR$(2) THEN entry = MID$(names(row), 2)
        IF IsEntered% AND row > 0 THEN
            IF LEFT$(names(row), 1) = CHR$(1) THEN
                place = fkFolder$(place + MID$(names(row), 2))
                row = 0: typed = place: fkgsScroll(fkgS) = 0
                fkListFolder place, patterns, mode, names(), n
            ELSE
                take = -1
            END IF
        END IF
        IF mode < 3 THEN
            NextId "name": NextHint fkSay$("Name")
            entry = TextBox$("", entry)
            IF fkgdTurn(fkgDlgN) = 1 AND mode = 2 THEN SetFocus: fkgsAnchor(fkgS) = 0: fkgsCaret(fkgS) = LEN(entry)
            IF IsEntered% THEN take = -1
        END IF
        i = fkDialogButtons&(buttons, x + w - fkU&(20), y + h - fkU&(18) - fkHi&)
        IF i = 1 THEN take = -1
        IF i = 2 OR fkTakeKey%(27, 0) <> 0 OR fkgQuit <> 0 THEN done = -1
        IF take THEN
            IF mode = 3 THEN
                full = place
                IF row > 0 THEN full = fkFolder$(place + MID$(names(row), 2))
                IF full <> "" THEN result = full: done = -1
            ELSEIF entry <> "" THEN
                full = entry
                IF INSTR(entry, "/") = 0 AND INSTR(entry, "\") = 0 THEN full = place + entry
                IF _DIREXISTS(full) THEN
                    place = fkFolder$(full): typed = place: entry = "": row = 0
                    fkListFolder place, patterns, mode, names(), n
                ELSEIF mode = 1 THEN
                    IF _FILEEXISTS(full) THEN result = full: done = -1
                ELSEIF _FILEEXISTS(full) THEN
                    IF fkDialog&(title, entry, "Replace|Cancel", full, 0, "warning") = 1 THEN result = full: done = -1
                ELSE
                    result = full: done = -1
                END IF
            END IF
        END IF
        fkFinishFrame
    LOOP UNTIL done
    fkDialogEnd
    IF result <> "" THEN fkgFolder = place
    fkgCancelled = (result = "")
    fkFileBox$ = result
END FUNCTION

' A folder name with a separator at its end.
FUNCTION fkFolder$ (file AS STRING)
    DIM s AS STRING, sep AS STRING
    sep = "/"
    IF INSTR(_OS$, "WINDOWS") THEN sep = "\"
    s = file
    IF sep = "\" THEN s = fkSwapChar$(s, "/", "\")
    IF s <> "" AND RIGHT$(s, 1) <> sep THEN s = s + sep
    fkFolder$ = s
END FUNCTION

' The folder that a folder is in; "" above C:\ is the list of drives.
FUNCTION fkParent$ (place AS STRING)
    DIM i AS LONG
    FOR i = LEN(place) - 1 TO 1 STEP -1
        IF MID$(place, i, 1) = "/" OR MID$(place, i, 1) = "\" THEN fkParent$ = LEFT$(place, i): EXIT FUNCTION
    NEXT
    IF LEFT$(place, 1) = "/" THEN fkParent$ = "/"
END FUNCTION

' Reads a folder into names(1 TO n): CHR$(1) and the name of each folder, then CHR$(2)
' and each file that fits. The shell lists it; the language has no function that does.
SUB fkListFolder (place AS STRING, patterns AS STRING, mode AS LONG, names() AS STRING, n AS LONG)
    DIM lst AS STRING, c AS STRING, b AS STRING, one AS STRING, f AS LONG, p AS LONG, q AS LONG, i AS LONG, files AS LONG, code AS LONG
    n = 0
    REDIM names(1 TO 64) AS STRING
    IF place = "" THEN
        FOR i = 65 TO 90
            IF _DIREXISTS(CHR$(i) + ":\") THEN n = n + 1: names(n) = CHR$(1) + CHR$(i) + ":\"
        NEXT
        EXIT SUB
    END IF
    lst = fkTempFile$(".lst")
    IF INSTR(_OS$, "WINDOWS") THEN
        ' The names go through the environment: a % or & in one means nothing there. /u writes
        ' UTF-16, for the names that the code page of the console does not have.
        ENVIRON "FKDIR=" + place
        ENVIRON "FKLIST=" + lst
        one = CHR$(34) + "!FKDIR!" + CHR$(34)
        c = "cmd /u /v:on /c " + CHR$(34) + "dir /b /on /ad-h " + one + " 2> nul & echo :& dir /b /on /a-d-h " + one + " 2> nul" + CHR$(34) + " > " + CHR$(34) + "%FKLIST%" + CHR$(34)
    ELSE
        one = "'" + fkSwapChar$(place, "'", "'\''") + "'"
        c = "(cd " + one + " && for f in *; do [ -d " + CHR$(34) + "$f" + CHR$(34) + " ] && printf '%s\n' " + CHR$(34) + "$f" + CHR$(34) + "; done; echo :; for f in *; do [ -f "
        c = c + CHR$(34) + "$f" + CHR$(34) + " ] && printf '%s\n' " + CHR$(34) + "$f" + CHR$(34) + "; done) > '" + lst + "' 2> /dev/null"
    END IF
    code = _SHELLHIDE(c)
    IF _FILEEXISTS(lst) = 0 THEN EXIT SUB
    f = FREEFILE
    OPEN lst FOR BINARY AS #f
    b = SPACE$(LOF(f))
    GET #f, 1, b
    CLOSE #f
    KILL lst
    IF INSTR(_OS$, "WINDOWS") THEN b = fkFromWide$(b)
    b = fkSwapChar$(b, CHR$(13), "") + CHR$(10)
    p = 1
    DO
        q = INSTR(p, b, CHR$(10))
        IF q = 0 THEN EXIT DO
        one = MID$(b, p, q - p): p = q + 1
        IF RTRIM$(one) = ":" THEN
            files = -1
            IF mode = 3 THEN EXIT DO
        ELSEIF one <> "" THEN
            IF files = 0 OR fkFits&(one, patterns) <> 0 THEN
                n = n + 1
                IF n > UBOUND(names) THEN REDIM _PRESERVE names(1 TO n * 2) AS STRING
                names(n) = CHR$(1 - files) + one
            END IF
        END IF
    LOOP
END SUB

' An empty file of a moment, with a name that no other program has, also one that asks at
' the same time.
FUNCTION fkTempFile$ (ending AS STRING)
    DIM i AS LONG, e AS LONG, f AS LONG, mine AS LONG, claim AS STRING, file AS STRING
    FOR i = 1 TO 1000
        claim = _DIR$("temp") + "formkit" + HEX$(CLNG(TIMER * 100)) + "-" + HEX$(i)
        file = claim + ending: mine = 0
        TRY
            MKDIR claim ' only one program can: another one gets an error here
            mine = -1
            IF _FILEEXISTS(file) THEN
                mine = 1
            ELSE
                f = FREEFILE
                OPEN file FOR OUTPUT AS #f: CLOSE #f
            END IF
            RMDIR claim
        CATCH e
            ' the name of another program, or a disk that cannot be written to
        END TRY
        IF mine = -1 THEN EXIT FOR
    NEXT
    fkTempFile$ = file
END FUNCTION

' UTF-8 from UTF-16.
FUNCTION fkFromWide$ (s AS STRING)
    DIM i AS LONG, c AS LONG, d AS LONG, r AS STRING
    FOR i = 1 TO LEN(s) - 1 STEP 2
        c = ASC(s, i) + 256& * ASC(s, i + 1)
        IF c >= &HD800& AND c < &HDC00& AND i + 3 <= LEN(s) THEN
            d = ASC(s, i + 2) + 256& * ASC(s, i + 3)
            c = 65536 + (c - &HD800&) * 1024 + d - &HDC00&
            i = i + 2
        END IF
        r = r + fkUtf8$(c)
    NEXT
    fkFromWide$ = r
END FUNCTION

' -1 when a file name fits one of the patterns "*.txt;*.bas".
FUNCTION fkFits& (file AS STRING, patterns AS STRING)
    DIM list AS STRING, i AS LONG, one AS STRING
    list = fkSwapChar$(LCASE$(patterns), ";", "|")
    FOR i = 1 TO fkCount&(list)
        one = LTRIM$(RTRIM$(fkItem$(list, i)))
        IF one = "*" OR one = "*.*" OR one = "" THEN fkFits& = -1: EXIT FUNCTION
        IF LEFT$(one, 1) = "*" THEN one = MID$(one, 2)
        IF RIGHT$(LCASE$(file), LEN(one)) = one THEN fkFits& = -1: EXIT FUNCTION
    NEXT
END FUNCTION

'-------------------------------------------------------------------------------
' Icons and words
'-------------------------------------------------------------------------------

' Draws an icon, 16 pixels wide or twice that. It is kept as an image like a text.
SUB fkIcon (which AS STRING, x AS LONG, y AS LONG, big AS LONG, ink AS _UNSIGNED LONG)
    IF big THEN fkIconAt which, x, y, 2 * fkU&(16), ink ELSE fkIconAt which, x, y, fkU&(16), ink
END SUB

' An icon of size pixels.
SUB fkIconAt (which AS STRING, x AS LONG, y AS LONG, size AS LONG, ink AS _UNSIGNED LONG)
    IF which = "" OR fkgMute <> 0 OR size < 4 OR size > 512 THEN EXIT SUB
    fkPiece fkgtImg(fkStrip&(CHR$(1) + LCASE$(which), size, ink)), 0, 0, size + 1, size + 1, x, y - size \ 2
END SUB

' The image of an icon, for fkStrip.
SUB fkDrawIcon (n AS LONG)
    DIM size AS LONG, shape AS STRING, part AS STRING, i AS LONG, p AS LONG, k AS SINGLE, half AS SINGLE, a AS SINGLE
    DIM x AS SINGLE, y AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, r AS SINGLE, have AS LONG, ink AS _UNSIGNED LONG
    DIM px(1 TO 64) AS SINGLE, py(1 TO 64) AS SINGLE
    size = fkgtFont(n) ' of an icon it is the size
    ink = fkgtInk(n)
    fkgtW(n) = size + 1
    fkgtImg(n) = _NEWIMAGE(size + 1, size + 1, 32)
    fkOnImage fkgtImg(n)
    CLS , ink AND &HFFFFFF~&
    shape = fkShape$(MID$(fkgtText(n), 2))
    IF INSTR(UCASE$(shape), "M") > 0 THEN fkDrawPaths shape, size, ink: fkOffImage: EXIT SUB
    k = size / 16: half = k * .62
    FOR i = 1 TO fkCount&(shape)
        part = fkItem$(shape, i) + " "
        have = 0: p = 1
        IF LEFT$(part, 2) = "o " THEN
            p = 3
            x = fkNextNumber#(part, p) * k: y = fkNextNumber#(part, p) * k: r = fkNextNumber#(part, p) * k
            FOR have = 0 TO 23
                a = have * .2617994
                fkStroke x + r * COS(a), y + r * SIN(a), x + r * COS(a + .2617994), y + r * SIN(a + .2617994), half, ink
            NEXT
        ELSEIF LEFT$(part, 2) = "f " THEN
            ' a filled shape
            p = 3
            DO WHILE p < LEN(part) AND have < 64
                have = have + 1: px(have) = fkNextNumber#(part, p) * k: py(have) = fkNextNumber#(part, p) * k
            LOOP
            fkPoly px(), py(), have, ink
        ELSE
            DO WHILE p < LEN(part)
                x2 = fkNextNumber#(part, p) * k: y2 = fkNextNumber#(part, p) * k
                IF have THEN fkStroke x, y, x2, y2, half, ink
                x = x2: y = y2: have = -1
            LOOP
        END IF
    NEXT
    fkOffImage
END SUB

' Draws the parts of an icon that are paths. How much of each pixel is covered is counted
' first, as a part may take away from those before it.
SUB fkDrawPaths (shape AS STRING, size AS LONG, ink AS _UNSIGNED LONG)
    DIM i AS LONG, p AS LONG, x AS LONG, y AS LONG, part AS STRING, how AS STRING, thick AS SINGLE, c AS SINGLE, cuts AS LONG
    REDIM all(0 TO size, 0 TO size) AS SINGLE, one(0 TO size, 0 TO size) AS SINGLE
    FOR i = 1 TO fkCount&(shape)
        part = fkItem$(shape, i)
        p = INSTR(UCASE$(part), "M")
        IF p THEN
            how = LCASE$(LEFT$(part, p - 1)): cuts = INSTR(how, "cut")
            fkTrace MID$(part, p), size / 24
            FOR y = 0 TO size: FOR x = 0 TO size: one(x, y) = 0: NEXT: NEXT
            IF INSTR(how, "fill") THEN
                fkFillEdges one(), size
            ELSE
                thick = 1.9
                FOR p = 1 TO LEN(how)
                    IF ASC(how, p) >= 48 AND ASC(how, p) <= 57 THEN thick = VAL(MID$(how, p)): EXIT FOR
                NEXT
                fkLineEdges one(), size, thick * size / 48
            END IF
            FOR y = 0 TO size
                FOR x = 0 TO size
                    c = one(x, y)
                    IF c > 0 THEN
                        IF c > 1 THEN c = 1
                        all(x, y) = all(x, y) * (1 - c)
                        IF cuts = 0 THEN all(x, y) = all(x, y) + c
                    END IF
                NEXT
            NEXT
        END IF
    NEXT
    FOR y = 0 TO size
        FOR x = 0 TO size
            IF all(x, y) > .002 THEN fkDot x, y, ink, CLNG(all(x, y) * 255)
        NEXT
    NEXT
END SUB

' Adds the pixels under round lines, half as thick as half * 2, to c.
SUB fkLineEdges (c() AS SINGLE, size AS LONG, half AS SINGLE)
    DIM i AS LONG, x AS LONG, y AS LONG, x1 AS SINGLE, y1 AS SINGLE, dx AS SINGLE, dy AS SINGLE, l AS SINGLE, p AS SINGLE, d AS SINGLE, a AS DOUBLE, b AS DOUBLE
    DIM xa AS LONG, xb AS LONG, ya AS LONG, yb AS LONG, from AS LONG, till AS LONG
    FOR i = 1 TO fkgEdgeN
        IF fkgEdgeShut(i) = 0 THEN
            x1 = fkgEdge(i, 1): y1 = fkgEdge(i, 2): dx = fkgEdge(i, 3) - x1: dy = fkgEdge(i, 4) - y1
            l = dx * dx + dy * dy
            xa = fkClamp#(x1 + (dx - ABS(dx)) / 2 - half - 1, 0, size): xb = fkClamp#(x1 + (dx + ABS(dx)) / 2 + half + 1, 0, size)
            ya = fkClamp#(y1 + (dy - ABS(dy)) / 2 - half - 1, 0, size): yb = fkClamp#(y1 + (dy + ABS(dy)) / 2 + half + 1, 0, size)
            FOR y = ya TO yb
                from = xa: till = xb
                fkReach x1, dx, dy, y - y1, half + 2, from, till
                FOR x = from TO till
                    p = 0
                    IF l > 0 THEN p = ((x - x1) * dx + (y - y1) * dy) / l
                    IF p < 0 THEN p = 0
                    IF p > 1 THEN p = 1
                    a = x - x1 - p * dx: b = y - y1 - p * dy
                    d = SQR(a * a + b * b): d = half + .5 - d
                    IF d > c(x, y) THEN c(x, y) = d
                NEXT
            NEXT
        END IF
    NEXT
END SUB

' Adds the pixels inside the lines to c. A shape in another one that goes around the other
' way is a hole.
SUB fkFillEdges (c() AS SINGLE, size AS LONG)
    DIM i AS LONG, j AS LONG, k AS LONG, m AS LONG, e AS LONG, n AS LONG, x AS LONG, y AS LONG, yy AS SINGLE, a AS SINGLE, b AS SINGLE, way AS LONG, turns AS LONG, left AS SINGLE, right AS SINGLE
    REDIM at(0 TO fkgEdgeN) AS SINGLE, turn(0 TO fkgEdgeN) AS LONG, near(0 TO fkgEdgeN) AS LONG
    FOR y = 0 TO size
        ' the lines that this line of pixels meets
        n = 0
        FOR i = 1 TO fkgEdgeN
            IF (fkgEdge(i, 2) < y + 1 OR fkgEdge(i, 4) < y + 1) AND (fkgEdge(i, 2) > y - 1 OR fkgEdge(i, 4) > y - 1) THEN n = n + 1: near(n) = i
        NEXT
        ' four thin lines in every line of pixels
        FOR k = 0 TO 3
            yy = y - .375 + k * .25: m = 0
            FOR e = 1 TO n
                i = near(e): way = 0
                IF fkgEdge(i, 2) <= yy AND fkgEdge(i, 4) > yy THEN way = 1
                IF fkgEdge(i, 4) <= yy AND fkgEdge(i, 2) > yy THEN way = -1
                IF way THEN
                    a = fkgEdge(i, 1) + (yy - fkgEdge(i, 2)) / (fkgEdge(i, 4) - fkgEdge(i, 2)) * (fkgEdge(i, 3) - fkgEdge(i, 1)) + .5
                    j = m
                    DO WHILE j > 0
                        IF at(j) <= a THEN EXIT DO
                        at(j + 1) = at(j): turn(j + 1) = turn(j): j = j - 1
                    LOOP
                    at(j + 1) = a: turn(j + 1) = way: m = m + 1
                END IF
            NEXT
            turns = 0
            FOR i = 1 TO m - 1
                turns = turns + turn(i)
                IF turns THEN
                    a = at(i): b = at(i + 1)
                    FOR x = fkClamp#(INT(a), 0, size + 1) TO fkClamp#(INT(b), -1, size)
                        left = a: right = b
                        IF left < x THEN left = x
                        IF right > x + 1 THEN right = x + 1
                        IF right > left THEN c(x, y) = c(x, y) + (right - left) * .25
                    NEXT
                END IF
            NEXT
        NEXT
    NEXT
END SUB

' Reads the path of an SVG file, k times as large, as short lines in fkgEdge. It stops at
' what is not one.
SUB fkTrace (d AS STRING, k AS SINGLE)
    DIM p AS LONG, c AS LONG, up AS LONG, was AS LONG, i AS LONG, n AS LONG, steps AS LONG, v(1 TO 7) AS DOUBLE, t AS DOUBLE, u AS DOUBLE
    DIM x AS DOUBLE, y AS DOUBLE, sx AS DOUBLE, sy AS DOUBLE, hx AS DOUBLE, hy AS DOUBLE, x0 AS DOUBLE, y0 AS DOUBLE
    fkgEdgeN = 0: p = 1
    DO
        fkPathSkip d, p
        IF p > LEN(d) THEN EXIT DO
        was = up
        IF ASC(d, p) >= 65 THEN
            c = ASC(d, p): p = p + 1
        ELSEIF c = 77 OR c = 109 THEN
            c = c - 1 ' more points after M are lines
        ELSEIF c = 0 OR up = 90 THEN
            EXIT DO
        END IF
        up = c AND 223
        SELECT CASE CHR$(up)
            CASE "Z": n = 0
            CASE "H", "V": n = 1
            CASE "M", "L", "T": n = 2
            CASE "S", "Q": n = 4
            CASE "C": n = 6
            CASE "A": n = 7
            CASE ELSE: EXIT DO
        END SELECT
        FOR i = 1 TO n
            fkPathSkip d, p
            IF p > LEN(d) THEN EXIT DO
            IF n = 7 AND (i = 4 OR i = 5) THEN
                v(i) = ASC(d, p) - 48: p = p + 1
            ELSE
                steps = p: v(i) = fkPathNumber#(d, p)
                IF p = steps THEN EXIT DO
            END IF
        NEXT
        ' small letters count from where the pen is
        IF c >= 97 THEN
            SELECT CASE CHR$(up)
                CASE "H": v(1) = v(1) + x
                CASE "V": v(1) = v(1) + y
                CASE "A": v(6) = v(6) + x: v(7) = v(7) + y
                CASE ELSE
                    FOR i = 1 TO n STEP 2: v(i) = v(i) + x: v(i + 1) = v(i + 1) + y: NEXT
            END SELECT
        END IF
        x0 = x: y0 = y
        ' S and T go on as the curve before
        IF up = 83 THEN IF was <> 67 AND was <> 83 THEN hx = x: hy = y
        IF up = 84 THEN IF was <> 81 AND was <> 84 THEN hx = x: hy = y
        SELECT CASE CHR$(up)
            CASE "M"
                IF x <> sx OR y <> sy THEN fkEdge x, y, sx, sy, k, -1
                x = v(1): y = v(2): sx = x: sy = y
            CASE "Z"
                fkEdge x, y, sx, sy, k, 0
                x = sx: y = sy
            CASE "L": x = v(1): y = v(2): fkEdge x0, y0, x, y, k, 0
            CASE "H": x = v(1): fkEdge x0, y0, x, y, k, 0
            CASE "V": y = v(1): fkEdge x0, y0, x, y, k, 0
            CASE "A": fkPathArc x, y, v(), k: x = v(6): y = v(7)
            CASE "Q", "T"
                IF up = 84 THEN
                    v(3) = v(1): v(4) = v(2): v(1) = 2 * x - hx: v(2) = 2 * y - hy
                END IF
                steps = fkClamp#(SQR((ABS(v(1) - x) + ABS(v(2) - y) + ABS(v(3) - v(1)) + ABS(v(4) - v(2))) * k) * 1.5 + 2, 3, 40)
                FOR i = 1 TO steps
                    t = i / steps: u = 1 - t
                    fkEdge x, y, u * u * x0 + 2 * u * t * v(1) + t * t * v(3), u * u * y0 + 2 * u * t * v(2) + t * t * v(4), k, 0
                    x = u * u * x0 + 2 * u * t * v(1) + t * t * v(3): y = u * u * y0 + 2 * u * t * v(2) + t * t * v(4)
                NEXT
                hx = v(1): hy = v(2)
            CASE "C", "S"
                IF up = 83 THEN
                    FOR i = 4 TO 1 STEP -1: v(i + 2) = v(i): NEXT
                    v(1) = 2 * x - hx: v(2) = 2 * y - hy
                END IF
                steps = fkClamp#(SQR((ABS(v(1) - x) + ABS(v(2) - y) + ABS(v(3) - v(1)) + ABS(v(4) - v(2)) + ABS(v(5) - v(3)) + ABS(v(6) - v(4))) * k) * 1.5 + 2, 3, 40)
                FOR i = 1 TO steps
                    t = i / steps: u = 1 - t
                    hx = u * u * u * x0 + 3 * u * u * t * v(1) + 3 * u * t * t * v(3) + t * t * t * v(5)
                    hy = u * u * u * y0 + 3 * u * u * t * v(2) + 3 * u * t * t * v(4) + t * t * t * v(6)
                    fkEdge x, y, hx, hy, k, 0
                    x = hx: y = hy
                NEXT
                hx = v(3): hy = v(4)
        END SELECT
    LOOP
    IF x <> sx OR y <> sy THEN fkEdge x, y, sx, sy, k, -1
END SUB

' The arc of a path from (x, y): v has its radii, how it is turned, the two flags and its end.
SUB fkPathArc (x AS DOUBLE, y AS DOUBLE, v() AS DOUBLE, k AS SINGLE)
    DIM rx AS DOUBLE, ry AS DOUBLE, c AS DOUBLE, s AS DOUBLE, px AS DOUBLE, py AS DOUBLE, qx AS DOUBLE, qy AS DOUBLE, f AS DOUBLE, mx AS DOUBLE, my AS DOUBLE
    DIM a AS DOUBLE, turn AS DOUBLE, i AS LONG, steps AS LONG, nx AS DOUBLE, ny AS DOUBLE, ox AS DOUBLE, oy AS DOUBLE
    rx = ABS(v(1)): ry = ABS(v(2))
    IF rx = 0 OR ry = 0 OR (x = v(6) AND y = v(7)) THEN fkEdge x, y, v(6), v(7), k, 0: EXIT SUB
    c = COS(v(3) * .0174532925199433#): s = SIN(v(3) * .0174532925199433#)
    ' the middle of the two ends, and the start seen from it
    px = (c * (x - v(6)) + s * (y - v(7))) / 2: py = (c * (y - v(7)) - s * (x - v(6))) / 2
    f = (px / rx) ^ 2 + (py / ry) ^ 2
    IF f > 1 THEN rx = rx * SQR(f): ry = ry * SQR(f)
    f = (rx * ry) ^ 2 / ((rx * py) ^ 2 + (ry * px) ^ 2) - 1
    IF f < 0 THEN f = 0
    f = SQR(f)
    IF v(4) = v(5) THEN f = -f
    qx = f * rx * py / ry: qy = -f * ry * px / rx
    mx = c * qx - s * qy + (x + v(6)) / 2: my = s * qx + c * qy + (y + v(7)) / 2
    a = _ATAN2((py - qy) / ry, (px - qx) / rx)
    turn = _ATAN2((-py - qy) / ry, (-px - qx) / rx) - a
    IF v(5) <> 0 AND turn < 0 THEN turn = turn + 6.283185307179586#
    IF v(5) = 0 AND turn > 0 THEN turn = turn - 6.283185307179586#
    f = rx: IF ry > f THEN f = ry
    steps = fkClamp#(ABS(turn) * SQR(f * k) * 2 + 2, 3, 96)
    ox = x: oy = y
    FOR i = 1 TO steps
        f = a + turn * i / steps
        nx = mx + rx * COS(f) * c - ry * SIN(f) * s: ny = my + rx * COS(f) * s + ry * SIN(f) * c
        IF i = steps THEN nx = v(6): ny = v(7)
        fkEdge ox, oy, nx, ny, k, 0
        ox = nx: oy = ny
    NEXT
END SUB

SUB fkEdge (x1 AS DOUBLE, y1 AS DOUBLE, x2 AS DOUBLE, y2 AS DOUBLE, k AS SINGLE, shut AS LONG)
    DIM n AS LONG, i AS LONG, j AS LONG
    n = fkgEdgeN + 1
    IF n > UBOUND(fkgEdgeShut) THEN
        REDIM old(1 TO fkgEdgeN, 1 TO 4) AS SINGLE
        FOR i = 1 TO fkgEdgeN: FOR j = 1 TO 4: old(i, j) = fkgEdge(i, j): NEXT: NEXT
        REDIM fkgEdge(1 TO n * 2, 1 TO 4) AS SINGLE
        FOR i = 1 TO fkgEdgeN: FOR j = 1 TO 4: fkgEdge(i, j) = old(i, j): NEXT: NEXT
        REDIM _PRESERVE fkgEdgeShut(1 TO n * 2) AS LONG
    END IF
    fkgEdgeN = n
    fkgEdge(n, 1) = x1 * k: fkgEdge(n, 2) = y1 * k: fkgEdge(n, 3) = x2 * k: fkgEdge(n, 4) = y2 * k
    fkgEdgeShut(n) = shut
END SUB

' Moves p over the spaces and commas of a path.
SUB fkPathSkip (d AS STRING, p AS LONG)
    DO WHILE p <= LEN(d)
        IF ASC(d, p) > 32 AND ASC(d, p) <> 44 THEN EXIT SUB
        p = p + 1
    LOOP
END SUB

' The number at p, which moves on behind it. "1.5.5-2" are three numbers.
FUNCTION fkPathNumber# (d AS STRING, p AS LONG)
    DIM q AS LONG, dot AS LONG
    q = p
    DO WHILE p <= LEN(d)
        SELECT CASE ASC(d, p)
            CASE 48 TO 57
            CASE 43, 45: IF p > q THEN IF (ASC(d, p - 1) AND 223) <> 69 THEN EXIT DO
            CASE 46: IF dot THEN EXIT DO ELSE dot = -1
            CASE 69, 101: IF p = q THEN EXIT DO ELSE dot = -1
            CASE ELSE: EXIT DO
        END SELECT
        p = p + 1
    LOOP
    fkPathNumber# = VAL(MID$(d, q, p - q))
END FUNCTION

' The next number of a list with spaces; p moves on behind it.
FUNCTION fkNextNumber# (list AS STRING, p AS LONG)
    DIM q AS LONG
    q = INSTR(p, list, " ")
    IF q = 0 THEN q = LEN(list) + 1
    fkNextNumber# = VAL(MID$(list, p, q - p))
    p = q + 1
END FUNCTION

' Drawing goes to an image, and back to where it went before. An icon may be made while
' the program draws on an image of its own.
SUB fkOnImage (img AS LONG)
    IF fkgOldN < 8 THEN fkgOldN = fkgOldN + 1
    fkgOldDest(fkgOldN) = _DEST
    fkgOldC(fkgOldN, 1) = fkgClipX1: fkgOldC(fkgOldN, 2) = fkgClipY1
    fkgOldC(fkgOldN, 3) = fkgClipX2: fkgOldC(fkgOldN, 4) = fkgClipY2
    _DEST img
    fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = _WIDTH(img) - 1: fkgClipY2 = _HEIGHT(img) - 1
END SUB

SUB fkOffImage
    IF fkgOldN < 1 THEN EXIT SUB
    _DEST fkgOldDest(fkgOldN)
    fkgClipX1 = fkgOldC(fkgOldN, 1): fkgClipY1 = fkgOldC(fkgOldN, 2)
    fkgClipX2 = fkgOldC(fkgOldN, 3): fkgClipY2 = fkgOldC(fkgOldN, 4)
    fkgOldN = fkgOldN - 1
END SUB

' The names of the icons below.
FUNCTION fkIconNames$
    DIM r AS STRING, i AS LONG
    r = r + "new;file;open;folder;save;print;cut;copy;paste;undo;redo;find;add;remove;delete;edit;ok;"
    r = r + "close;home;settings;user;mail;info;warning;question;error;left;right;up;down;play;pause;"
    r = r + "stop;refresh;calendar;clock;image;chart;table;list;star;heart;lock;menu;download;upload;"
    r = r + "starfull;eye;eyeoff;bell;filter;more;grip;sun;moon;tag;flag;link;globe;send;code;phone;"
    r = r + "camera;cart;"
    FOR i = 1 TO fkgIconN
        IF INSTR(";" + r, ";" + fkgIconName(i) + ";") = 0 THEN r = r + fkgIconName(i) + ";"
    NEXT
    fkIconNames$ = r
END FUNCTION

' The lines of an icon. See FormNewIcon.
FUNCTION fkShape$ (which AS STRING)
    DIM i AS LONG, p AS LONG, shape AS STRING, places AS STRING
    FOR i = 1 TO fkgIconN
        IF fkgIconName(i) = which THEN fkShape$ = fkgIconShape(i): EXIT FUNCTION
    NEXT
    SELECT CASE which
        CASE "new", "file": fkShape$ = "4 2 9.5 2 12.5 5 12.5 14 4 14 4 2|9.5 2 9.5 5 12.5 5"
        CASE "open", "folder": fkShape$ = "2 13 2 3.5 6 3.5 7.5 5 14 5 14 13 2 13"
        CASE "save": fkShape$ = "2.5 2.5 11 2.5 13.5 5 13.5 13.5 2.5 13.5 2.5 2.5|5 13.5 5 9 11 9 11 13.5|5.5 2.5 5.5 5.5 10 5.5 10 2.5"
        CASE "print": fkShape$ = "4.5 6 4.5 2 11.5 2 11.5 6|4.5 11.5 2 11.5 2 6 14 6 14 11.5 11.5 11.5|4.5 9.5 11.5 9.5 11.5 14 4.5 14 4.5 9.5"
        CASE "cut": fkShape$ = "4.5 2 10 10|11.5 2 6 10|o 4.5 12 2|o 11.5 12 2"
        CASE "copy": fkShape$ = "6 5.5 13.5 5.5 13.5 14 6 14 6 5.5|10 5.5 10 2 2.5 2 2.5 10.5 6 10.5"
        CASE "paste": fkShape$ = "5 3 3 3 3 14 13 14 13 3 11 3|5.5 1.8 10.5 1.8 10.5 4.5 5.5 4.5 5.5 1.8|5.5 8 10.5 8|5.5 11 9 11"
        CASE "undo": fkShape$ = "6 3 2.5 6.5 6 10|2.5 6.5 10 6.5 12.8 8 13.5 10 12.8 12 10 13.5 6 13.5"
        CASE "redo": fkShape$ = "10 3 13.5 6.5 10 10|13.5 6.5 6 6.5 3.2 8 2.5 10 3.2 12 6 13.5 10 13.5"
        CASE "find": fkShape$ = "o 7 7 4.5|10.3 10.3 14 14"
        CASE "add": fkShape$ = "8 3 8 13|3 8 13 8"
        CASE "remove": fkShape$ = "3 8 13 8"
        CASE "delete": fkShape$ = "2.5 4.5 13.5 4.5|6 4.5 6 2.5 10 2.5 10 4.5|4 4.5 4.7 13.8 11.3 13.8 12 4.5|6.8 7 6.8 11.3|9.2 7 9.2 11.3"
        CASE "edit": fkShape$ = "10.5 2.5 13.5 5.5 5.5 13.5 2.3 13.7 2.5 10.5 10.5 2.5|8.7 4.3 11.7 7.3"
        CASE "ok": fkShape$ = "3 8.5 6.5 12 13 4.5"
        CASE "close": fkShape$ = "4 4 12 12|12 4 4 12"
        CASE "home": fkShape$ = "2 8 8 2.5 14 8|3.8 6.5 3.8 13.5 12.2 13.5 12.2 6.5|6.6 13.5 6.6 9.5 9.4 9.5 9.4 13.5"
        CASE "settings": fkShape$ = "2 4.5 8 4.5|12 4.5 14 4.5|o 10 4.5 1.9|2 11.5 4 11.5|8 11.5 14 11.5|o 6 11.5 1.9"
        CASE "user": fkShape$ = "o 8 5 2.7|2.8 14 3.6 11.2 5.8 9.8 10.2 9.8 12.4 11.2 13.2 14"
        CASE "mail": fkShape$ = "2 3.5 14 3.5 14 12.5 2 12.5 2 3.5|2 4 8 9 14 4"
        CASE "info": fkShape$ = "o 8 8 6|8 7.5 8 11|8 4.9 8 5"
        CASE "warning": fkShape$ = "8 2 14.3 13.5 1.7 13.5 8 2|8 6.5 8 9.5|8 11.5 8 11.6"
        CASE "question": fkShape$ = "o 8 8 6|6.2 6.5 6.4 5.4 7.4 4.8 8.6 4.8 9.6 5.5 9.6 6.6 8 8 8 9|8 11 8 11.1"
        CASE "error": fkShape$ = "o 8 8 6|5.8 5.8 10.2 10.2|10.2 5.8 5.8 10.2"
        CASE "left": fkShape$ = "10 3 5 8 10 13"
        CASE "right": fkShape$ = "6 3 11 8 6 13"
        CASE "up": fkShape$ = "3 10 8 5 13 10"
        CASE "down": fkShape$ = "3 6 8 11 13 6"
        CASE "play": fkShape$ = "5 3 12.5 8 5 13 5 3"
        CASE "pause": fkShape$ = "5.5 3.5 5.5 12.5|10.5 3.5 10.5 12.5"
        CASE "stop": fkShape$ = "4 4 12 4 12 12 4 12 4 4"
        CASE "refresh": fkShape$ = "13 3 13 6.5 9.5 6.5|13 6.3 11 3.9 8 3 5 3.9 3.2 6.5 3 9 4.2 11.6 6.6 13 9.5 12.9 12 11.3"
        CASE "calendar": fkShape$ = "2.5 3.5 13.5 3.5 13.5 13.5 2.5 13.5 2.5 3.5|2.5 6.8 13.5 6.8|5.2 2 5.2 4.6|10.8 2 10.8 4.6"
        CASE "clock": fkShape$ = "o 8 8 6|8 4.5 8 8 10.5 9.5"
        CASE "image": fkShape$ = "2 3 14 3 14 13 2 13 2 3|2 11 6 7.5 9 10 11 8.5 14 11|o 10.8 5.8 1"
        CASE "chart": fkShape$ = "2.5 2 2.5 13.5 14 13.5|5.5 13.5 5.5 9|8.7 13.5 8.7 5|11.9 13.5 11.9 7"
        CASE "table": fkShape$ = "2 3 14 3 14 13 2 13 2 3|2 6.3 14 6.3|6.5 3 6.5 13"
        CASE "list": fkShape$ = "6 4 14 4|6 8 14 8|6 12 14 12|2.5 4 2.6 4|2.5 8 2.6 8|2.5 12 2.6 12"
        CASE "star": fkShape$ = "8 1.8 9.9 6 14.4 6.4 11 9.4 12 13.9 8 11.5 4 13.9 5 9.4 1.6 6.4 6.1 6 8 1.8"
        CASE "heart": fkShape$ = "8 13.5 2.6 8.2 2 6 2.8 3.9 4.6 3 6.6 3.4 8 5.2 9.4 3.4 11.4 3 13.2 3.9 14 6 13.4 8.2 8 13.5"
        CASE "lock": fkShape$ = "3.5 7 12.5 7 12.5 14 3.5 14 3.5 7|5.5 7 5.5 4.5 6.2 2.9 8 2.2 9.8 2.9 10.5 4.5 10.5 7"
        CASE "menu": fkShape$ = "2.5 4 13.5 4|2.5 8 13.5 8|2.5 12 13.5 12"
        CASE "download": fkShape$ = "8 2 8 10|4.5 6.8 8 10.3 11.5 6.8|2.5 13.5 13.5 13.5"
        CASE "upload": fkShape$ = "8 10.5 8 2.5|4.5 5.7 8 2.2 11.5 5.7|2.5 13.5 13.5 13.5"
        CASE "starfull": fkShape$ = "f 8 1.8 9.9 6 14.4 6.4 11 9.4 12 13.9 8 11.5 4 13.9 5 9.4 1.6 6.4 6.1 6"
        CASE "eye": fkShape$ = "1.5 8 3.6 5.4 6 4 8 3.7 10 4 12.4 5.4 14.5 8 12.4 10.6 10 12 8 12.3 6 12 3.6 10.6 1.5 8|o 8 8 2.1"
        CASE "eyeoff": fkShape$ = "1.5 8 3.6 5.4 6 4 8 3.7 10 4 12.4 5.4 14.5 8 12.4 10.6 10 12 8 12.3 6 12 3.6 10.6 1.5 8|o 8 8 2.1|3 13.5 13 2.5"
        CASE "bell": fkShape$ = "2.8 11.8 4.2 10 4.2 6.8 5.3 4 8 2.8 10.7 4 11.8 6.8 11.8 10 13.2 11.8 2.8 11.8|6.6 13.6 9.4 13.6"
        CASE "filter": fkShape$ = "2 3 14 3 9.5 8.5 9.5 13.5 6.5 12 6.5 8.5 2 3"
        CASE "more": fkShape$ = "f 2.4 7 4.4 7 4.4 9 2.4 9|f 7 7 9 7 9 9 7 9|f 11.6 7 13.6 7 13.6 9 11.6 9"
        CASE "grip": fkShape$ = "3 5.5 13 5.5|3 8 13 8|3 10.5 13 10.5"
        CASE "sun": fkShape$ = "o 8 8 2.8|8 1.5 8 3|8 13 8 14.5|1.5 8 3 8|13 8 14.5 8|3.4 3.4 4.5 4.5|11.5 11.5 12.6 12.6|3.4 12.6 4.5 11.5|11.5 4.5 12.6 3.4"
        CASE "moon": fkShape$ = "9.5 2.2 6.8 2.4 4 4.2 2.6 7 2.8 10 4.6 12.6 7.4 13.8 10.4 13.4 12.8 11.6 13.6 10 11 10.2 8.8 8.8 7.8 6.4 8.2 3.8 9.5 2.2"
        CASE "tag": fkShape$ = "2.5 2.5 8 2.5 14 8.5 8.5 14 2.5 8 2.5 2.5|o 5.4 5.4 .8"
        CASE "flag": fkShape$ = "4 14.5 4 2 12.5 2 10.5 5 12.5 8 4 8"
        CASE "link": fkShape$ = "7 9 9.5 6.5|6.5 6 8.8 3.4 11 2.8 13 4.6 12.6 7 10.2 9.4|9.6 10 7.2 12.6 5 13.2 3 11.4 3.4 9 5.8 6.6"
        CASE "globe": fkShape$ = "o 8 8 6|2 8 14 8|8 2 5.6 4.8 5 8 5.6 11.2 8 14 10.4 11.2 11 8 10.4 4.8 8 2"
        CASE "send": fkShape$ = "2 7.5 14 2 10.5 14 7.5 9 2 7.5|7.5 9 14 2"
        CASE "code": fkShape$ = "5.5 4 1.8 8 5.5 12|10.5 4 14.2 8 10.5 12"
        CASE "phone": fkShape$ = "5 1.8 11 1.8 11 14.2 5 14.2 5 1.8|7.4 12.2 8.6 12.2"
        CASE "camera": fkShape$ = "2 4.8 5 4.8 6.2 2.8 9.8 2.8 11 4.8 14 4.8 14 13 2 13 2 4.8|o 8 8.7 2.5"
        CASE "cart": fkShape$ = "1.5 2.5 3.5 2.5 5.2 10.5 12.5 10.5 14 4.8 4 4.8|o 6 13 .9|o 11.5 13 .9"
        CASE ELSE
            fkShape$ = "o 8 8 5"
            IF LEFT$(which, 8) = "alovira-" THEN i = 8 ELSE i = 0
            p = INSTR(fkgIconList, ";" + MID$(which, i + 1) + "=")
            IF p = 0 THEN EXIT FUNCTION
            p = INSTR(p, fkgIconList, "=") + 1
            places = MID$(fkgIconList, p, INSTR(p, fkgIconList, ";") - p) + ","
            p = 1
            DO WHILE p < LEN(places)
                IF shape <> "" THEN shape = shape + "|"
                i = VAL(MID$(places, p, INSTR(p, places, ",") - p))
                shape = shape + MID$(fkgIconPart, i, INSTR(i, fkgIconPart, ";") - i)
                p = INSTR(p, places, ",") + 1
            LOOP
            fkShape$ = shape
    END SELECT
END FUNCTION

' A word of formkit's own, as FormWord wants it.
FUNCTION fkSay$ (word AS STRING)
    DIM i AS LONG
    FOR i = 1 TO fkgWordN
        IF fkgWordOf(i) = LCASE$(word) THEN fkSay$ = fkgWordShown(i): EXIT FUNCTION
    NEXT
    fkSay$ = word
END FUNCTION

'-------------------------------------------------------------------------------
' Colours and styles
'-------------------------------------------------------------------------------

FUNCTION fkColorIndex& (name AS STRING)
    SELECT CASE LCASE$(name)
        CASE "back": fkColorIndex& = 1
        CASE "face": fkColorIndex& = 2
        CASE "ink": fkColorIndex& = 3
        CASE "muted": fkColorIndex& = 4
        CASE "line": fkColorIndex& = 5
        CASE "accent": fkColorIndex& = 6
        CASE "good": fkColorIndex& = 7
        CASE "bad": fkColorIndex& = 8
        CASE "warn": fkColorIndex& = 9
    END SELECT
END FUNCTION

' The plain theme again.
SUB fkTheme
    fkgcBack = fkgtColor(1): fkgcFace = fkgtColor(2): fkgcInk = fkgtColor(3)
    fkgcMuted = fkgtColor(4): fkgcLine = fkgtColor(5): fkgcAccent = fkgtColor(6): fkgcGood = fkgtColor(7)
    fkgcBad = fkgtColor(8): fkgcWarn = fkgtColor(9)
    fkgRound = fkU&(fkgRoundN)
    fkgBody = fkgPlainFont
    fkgPad = -1: fkgGapIn = -1: fkgThick = 1: fkgFilled = 0: fkgMargin = 0
    IF fkgFancy THEN
        fkgFancy = 0: fkgCorners = 0: fkgShadow = 0: fkgTwo = 0: fkgAcross = 0: fkgSolid = 0: fkgIcoPx = 0
        fkgIcoSet = 0: fkgIcoRight = 0: fkgIco = "": fkgLead = 0: fkgWantPx = 0: fkgStates = "": fkgOwnOff = 0
    END IF
    fkTint
END SUB

' Colours that follow from others: text on the accent, and the back of a chosen row.
SUB fkTint
    IF _RED32(fkgcAccent) * 3 + _GREEN32(fkgcAccent) * 6 + _BLUE32(fkgcAccent) > 1500 THEN
        fkgcOnAccent = _RGB32(12, 17, 42)
    ELSE
        fkgcOnAccent = _RGB32(255, 255, 255)
    END IF
    fkgcSoft = fkMix~&(fkgcFace, fkgcAccent, .17)
END SUB

' The theme with the styles of this kind of widget and of the next widget.
SUB fkLook (kind AS STRING)
    DIM i AS LONG
    fkTheme
    FOR i = 1 TO fkgStyleN
        IF fkgStyleOf(i) = "*" THEN fkApply fkgStyleText(i), kind
    NEXT
    FOR i = 1 TO fkgStyleN
        IF fkgStyleOf(i) = kind THEN fkApply fkgStyleText(i), kind
    NEXT
    IF fkgStyleN > 0 AND fkgNextId <> "" THEN
        FOR i = 1 TO fkgStyleN
            IF fkgStyleOf(i) = "#" + LCASE$(fkgNextId) THEN fkApply fkgStyleText(i), kind
        NEXT
    END IF
    IF fkgNextStyle <> "" THEN fkApply fkgNextStyle, kind
    fkgLastStyle = fkgNextStyle: fkgNextStyle = "": fkgLastId = fkgNextId
    IF fkgWantPx THEN fkgBody = fkFontOf&("", "", fkgWantPx, (fkgBody = fkgBold OR fkgBody = fkgTitle)): fkgWantPx = 0
END SUB

' The parts of the style that are for the state the widget is in now.
SUB fkStates
    DIM part AS SINGLE, had AS LONG
    DIM c(1 TO 8) AS _UNSIGNED LONG
    IF fkgOff THEN
        IF fkState%("off") THEN fkgOwnOff = -1
        EXIT SUB
    END IF
    IF fkgFocused THEN had = fkState%("focus")
    IF fkgHeat > 0 AND INSTR(fkgStates, " hover.") > 0 THEN
        ' it goes over softly to the colours of the mouse over it
        part = fkgHeat / .08
        IF part > 1 THEN part = 1
        c(1) = fkgcFace: c(2) = fkgcInk: c(3) = fkgcLine: c(4) = fkgcAccent: c(5) = fkgcOnAccent: c(6) = fkgcMuted: c(7) = fkgcSoft: c(8) = fkgcGood
        IF fkState%("hover") THEN fkgHeat = 0
        fkgcFace = fkMix~&(c(1), fkgcFace, part): fkgcInk = fkMix~&(c(2), fkgcInk, part): fkgcLine = fkMix~&(c(3), fkgcLine, part)
        fkgcAccent = fkMix~&(c(4), fkgcAccent, part): fkgcOnAccent = fkMix~&(c(5), fkgcOnAccent, part): fkgcMuted = fkMix~&(c(6), fkgcMuted, part)
        fkgcSoft = fkMix~&(c(7), fkgcSoft, part): fkgcGood = fkMix~&(c(8), fkgcGood, part)
    END IF
    IF fkgActive = fkgS AND fkgDown <> 0 AND fkgHover <> 0 THEN IF fkState%("press") THEN fkgHeat = 0
END SUB

' Takes the parts of one state: "on" is asked for by the widgets that know they are. -1 when
' the state has a fill of its own.
FUNCTION fkState% (state AS STRING)
    DIM p AS LONG, q AS LONG, list AS STRING, was AS LONG, body AS LONG
    IF fkgStates = "" THEN EXIT FUNCTION
    p = INSTR(fkgStates, " " + state + ".")
    IF p = 0 THEN EXIT FUNCTION
    DO WHILE p
        q = INSTR(p + 1, fkgStates, " ")
        IF q = 0 THEN q = LEN(fkgStates) + 1
        list = list + " " + MID$(fkgStates, p + LEN(state) + 2, q - p - LEN(state) - 2)
        p = INSTR(q, fkgStates, " " + state + ".")
    LOOP
    was = fkgFilled: fkgFilled = 0: body = fkgBody
    fkApply list, fkgKind
    fkState% = fkgFilled
    IF was THEN fkgFilled = -1
    fkgWantPx = 0
END FUNCTION

SUB fkApply (style AS STRING, kind AS STRING)
    DIM i AS LONG, j AS LONG, p AS LONG, n AS LONG, word AS STRING, what AS STRING, inkSet AS LONG, ink AS _UNSIGNED LONG
    n = LEN(style): i = 1
    DO WHILE i <= n
        j = INSTR(i, style, " ")
        IF j = 0 THEN j = n + 1
        word = MID$(style, i, j - i)
        i = j + 1
        p = INSTR(word, ":")
        j = INSTR(word, ".")
        IF p > 0 AND j > 1 AND j < p THEN
            ' for a state, which is not known yet
            fkgStates = fkgStates + " " + LCASE$(LEFT$(word, p)) + MID$(word, p + 1): fkgFancy = -1
        ELSEIF p THEN
            what = MID$(word, p + 1)
            SELECT CASE LCASE$(LEFT$(word, p - 1))
                CASE "class"
                    ' a class that names itself would never end
                    IF fkgDeep < 8 THEN
                        fkgDeep = fkgDeep + 1
                        FOR j = 1 TO fkgStyleN
                            IF fkgStyleOf(j) = "." + LCASE$(what) THEN fkApply fkgStyleText(j), kind: EXIT FOR
                        NEXT
                        fkgDeep = fkgDeep - 1
                    END IF
                CASE "size": fkgWantPx = fkClamp#(VAL(what), 6, 120)
                CASE "padding": fkgPad = fkClamp#(VAL(what), 0, 200): fkgFancy = -1
                CASE "margin": fkgMargin = fkClamp#(VAL(what), 0, 200)
                CASE "gap": fkgGapIn = fkClamp#(VAL(what), 0, 200)
                CASE "thick": fkgThick = fkClamp#(VAL(what), 0, 20): fkgSolid = -1: fkgFancy = -1
                CASE "corners"
                    fkgCorners = -1: fkgFancy = -1
                    FOR j = 1 TO 4
                        fkgCr(j) = VAL(fkItem$(fkSwapChar$(what, ",", "|"), j))
                    NEXT
                CASE "shadow": fkgShadow = fkClamp#(VAL(what), 0, 24): fkgFancy = -1
                CASE "opacity": fkSeeThrough fkClamp#(VAL(what), 0, 100) / 100
                CASE "fill2": fkgTwo = -1: fkgFill2 = fkParse~&(what): fkgFancy = -1
                CASE "way": fkgAcross = (LCASE$(what) = "across"): fkgFancy = -1
                CASE "icon": fkgIco = what: fkgFancy = -1
                CASE "iconsize": fkgIcoPx = fkClamp#(VAL(what), 4, 256): fkgFancy = -1
                CASE "iconcolor", "iconcolour": fkgIcoInk = fkParse~&(what): fkgIcoSet = -1: fkgFancy = -1
                CASE "iconside": fkgIcoRight = (LCASE$(what) = "right"): fkgFancy = -1
                CASE "leading": fkgLead = fkClamp#(VAL(what), 6, 300): fkgFancy = -1
                CASE "fill"
                    ink = fkParse~&(what): fkgFilled = -1
                    IF kind = "primarybutton" THEN fkgcAccent = ink ELSE fkgcFace = ink
                    fkTint
                    IF inkSet THEN fkgcOnAccent = fkgcInk
                CASE "text": fkgcInk = fkParse~&(what): fkgcOnAccent = fkgcInk: inkSet = -1
                CASE "border": fkgcLine = fkParse~&(what)
                CASE "muted": fkgcMuted = fkParse~&(what)
                CASE "good": fkgcGood = fkParse~&(what)
                CASE "accent": fkgcAccent = fkParse~&(what): fkTint
                CASE "round": fkgRound = VAL(what)
                CASE "width": IF fkgNext.w = 0 THEN fkgNext.w = VAL(what)
                CASE "height": IF fkgNext.h = 0 THEN fkgNext.h = VAL(what)
                CASE "font": fkgBody = fkStyle&(what)
            END SELECT
        END IF
    LOOP
END SUB

' Makes the colours of the widget paler; what is behind it shines through.
SUB fkSeeThrough (part AS SINGLE)
    fkgcFace = fkThin~&(fkgcFace, part): fkgcInk = fkThin~&(fkgcInk, part): fkgcMuted = fkThin~&(fkgcMuted, part)
    fkgcLine = fkThin~&(fkgcLine, part): fkgcAccent = fkThin~&(fkgcAccent, part): fkgcOnAccent = fkThin~&(fkgcOnAccent, part)
    fkgcGood = fkThin~&(fkgcGood, part): fkgcSoft = fkThin~&(fkgcSoft, part): fkgFill2 = fkThin~&(fkgFill2, part)
    fkgcBad = fkThin~&(fkgcBad, part): fkgcWarn = fkThin~&(fkgcWarn, part)
END SUB

FUNCTION fkThin~& (ink AS _UNSIGNED LONG, part AS SINGLE)
    fkThin~& = _RGBA32(_RED32(ink), _GREEN32(ink), _BLUE32(ink), _ALPHA32(ink) * part)
END FUNCTION

' "#RRGGBB" of a colour.
FUNCTION fkHex$ (ink AS _UNSIGNED LONG)
    fkHex$ = "#" + RIGHT$("00000" + HEX$(ink AND &HFFFFFF~&), 6)
END FUNCTION

' -1 when a word is a colour that fkParse knows.
FUNCTION fkIsColor% (word AS STRING)
    DIM i AS LONG, w AS STRING
    w = LCASE$(word)
    IF LEFT$(w, 1) = "#" THEN
        IF LEN(w) <> 4 AND LEN(w) <> 7 AND LEN(w) <> 9 THEN EXIT FUNCTION
        FOR i = 2 TO LEN(w)
            IF INSTR("0123456789abcdef", MID$(w, i, 1)) = 0 THEN EXIT FUNCTION
        NEXT
        fkIsColor% = -1
    ELSE
        fkIsColor% = (w = "white" OR w = "black" OR w = "none" OR fkColorIndex&(w) > 0)
    END IF
END FUNCTION

' A colour in words or in hexadecimal.
FUNCTION fkParse~& (word AS STRING)
    DIM w AS STRING, i AS LONG
    w = LCASE$(word)
    IF LEFT$(w, 1) = "#" THEN
        IF LEN(w) = 4 THEN w = "#" + MID$(w, 2, 1) + MID$(w, 2, 1) + MID$(w, 3, 1) + MID$(w, 3, 1) + MID$(w, 4, 1) + MID$(w, 4, 1)
        fkParse~& = _RGB32(VAL("&H" + MID$(w, 2, 2)), VAL("&H" + MID$(w, 4, 2)), VAL("&H" + MID$(w, 6, 2)))
        IF LEN(w) = 9 THEN fkParse~& = _RGBA32(VAL("&H" + MID$(w, 2, 2)), VAL("&H" + MID$(w, 4, 2)), VAL("&H" + MID$(w, 6, 2)), VAL("&H" + MID$(w, 8, 2)))
    ELSEIF w = "white" THEN
        fkParse~& = _RGB32(255, 255, 255)
    ELSEIF w = "black" THEN
        fkParse~& = _RGB32(0, 0, 0)
    ELSEIF w = "none" THEN
        fkParse~& = 0
    ELSE
        i = fkColorIndex&(w)
        IF i = 0 THEN i = 3
        fkParse~& = fkgtColor(i)
    END IF
END FUNCTION

' The font of a style name.
FUNCTION fkStyle& (name AS STRING)
    DIM i AS LONG
    IF fkgFontN > 4 AND name <> "" THEN
        FOR i = 5 TO fkgFontN
            IF fkgfName(i) = LCASE$(name) THEN fkStyle& = fkFontOf&(fkgfName(i), "", 0, 0): EXIT FUNCTION
        NEXT
    END IF
    SELECT CASE LCASE$(name)
        CASE "bold": fkStyle& = fkgBold
        CASE "small": fkStyle& = fkgSmall
        CASE "title": fkStyle& = fkgTitle
        CASE ELSE: fkStyle& = fkgPlainFont
    END SELECT
END FUNCTION

' part of the way from colour a to colour b (0 to 1).
FUNCTION fkMix~& (a AS _UNSIGNED LONG, b AS _UNSIGNED LONG, part AS SINGLE)
    DIM r AS LONG, g AS LONG, bl AS LONG, al AS LONG, r2 AS LONG, g2 AS LONG, b2 AS LONG, a2 AS LONG
    r = _RED32(a): g = _GREEN32(a): bl = _BLUE32(a): al = _ALPHA32(a)
    r2 = _RED32(b): g2 = _GREEN32(b): b2 = _BLUE32(b): a2 = _ALPHA32(b)
    fkMix~& = _RGBA32(r + (r2 - r) * part, g + (g2 - g) * part, bl + (b2 - bl) * part, al + (a2 - al) * part)
END FUNCTION

' A filled part of the current widget: darker under the mouse, pale when disabled.
FUNCTION fkShade~& (ink AS _UNSIGNED LONG)
    IF fkgOwnOff THEN
        fkShade~& = ink
    ELSEIF fkgOff THEN
        fkShade~& = fkMix~&(ink, fkgcBack, .55)
    ELSEIF _ALPHA32(ink) = 0 THEN
        fkShade~& = ink
    ELSEIF fkgHeat > 0 THEN
        fkShade~& = fkMix~&(ink, fkgtColor(3), fkgHeat)
    ELSE
        fkShade~& = ink
    END IF
END FUNCTION

' The border of the current widget.
FUNCTION fkEdge~&
    DIM part AS SINGLE
    part = fkgHeat * 4.4
    IF part > .35 THEN part = .35
    IF part > 0 AND fkgOff = 0 AND _ALPHA32(fkgcLine) > 0 THEN fkEdge~& = fkMix~&(fkgcLine, fkgtColor(3), part) ELSE fkEdge~& = fkgcLine
END FUNCTION

' The text of the current widget.
FUNCTION fkInk~&
    IF fkgOff <> 0 AND fkgOwnOff = 0 THEN fkInk~& = fkMix~&(fkgcInk, fkgtColor(1), .6) ELSE fkInk~& = fkgcInk
END FUNCTION

SUB fkCursor (shape AS STRING)
    IF fkgOff = 0 THEN fkgShape = shape
END SUB

'-------------------------------------------------------------------------------
' Drawing
'-------------------------------------------------------------------------------

' How much of each pixel of a round corner is inside it, for every radius.
SUB fkMakeCover
    DIM r AS LONG, i AS LONG, j AS LONG, d AS SINGLE
    FOR r = 1 TO 24
        FOR j = 0 TO r - 1
            FOR i = 0 TO r - 1
                d = r - SQR((r - i - .5) * (r - i - .5) + (r - j - .5) * (r - j - .5)) + .5
                IF d < 0 THEN d = 0
                IF d > 1 THEN d = 1
                fkgCover(r, j, i) = d * 255
            NEXT
        NEXT
    NEXT
END SUB

' Narrows the part of the window that can be drawn on.
SUB fkClip (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    IF x > fkgClipX1 THEN fkgClipX1 = x
    IF y > fkgClipY1 THEN fkgClipY1 = y
    IF x + w - 1 < fkgClipX2 THEN fkgClipX2 = x + w - 1
    IF y + h - 1 < fkgClipY2 THEN fkgClipY2 = y + h - 1
END SUB

SUB fkFill (x AS LONG, y AS LONG, w AS LONG, h AS LONG, ink AS _UNSIGNED LONG)
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    IF fkgMute THEN EXIT SUB
    x1 = x: y1 = y: x2 = x + w - 1: y2 = y + h - 1
    IF x1 < fkgClipX1 THEN x1 = fkgClipX1
    IF y1 < fkgClipY1 THEN y1 = fkgClipY1
    IF x2 > fkgClipX2 THEN x2 = fkgClipX2
    IF y2 > fkgClipY2 THEN y2 = fkgClipY2
    IF x1 <= x2 AND y1 <= y2 THEN LINE (x1, y1)-(x2, y2), ink, BF
END SUB

' One pixel, cover of 255 covered.
SUB fkDot (x AS LONG, y AS LONG, ink AS _UNSIGNED LONG, cover AS LONG)
    IF cover <= 0 OR fkgMute <> 0 OR x < fkgClipX1 OR x > fkgClipX2 OR y < fkgClipY1 OR y > fkgClipY2 THEN EXIT SUB
    PSET (x, y), _RGBA32(_RED32(ink), _GREEN32(ink), _BLUE32(ink), (_ALPHA32(ink) * cover) \ 255)
END SUB

' The largest radius a box of this size can have.
FUNCTION fkRadius& (w AS LONG, h AS LONG, r AS LONG)
    DIM n AS LONG
    n = r
    IF n > 24 THEN n = 24
    IF n > w \ 2 THEN n = w \ 2
    IF n > h \ 2 THEN n = h \ 2
    IF n < 0 THEN n = 0
    fkRadius& = n
END FUNCTION

' A filled box with round corners.
SUB fkRound (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, ink AS _UNSIGNED LONG)
    DIM r AS LONG
    IF w < 1 OR h < 1 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    r = fkRadius&(w, h, corner)
    fkFill x, y + r, w, h - 2 * r, ink
    IF r = 0 THEN EXIT SUB
    fkFill x + r, y, w - 2 * r, r, ink: fkFill x + r, y + h - r, w - 2 * r, r, ink
    fkCorners x, y, w, h, r, 0, ink
END SUB

' The four corners of a box, or with thick those of a border line of so many pixels.
SUB fkCorners (x AS LONG, y AS LONG, w AS LONG, h AS LONG, r AS LONG, thick AS LONG, ink AS _UNSIGNED LONG)
    DIM n AS LONG, i AS LONG, j AS LONG, c AS LONG, was AS LONG, dot AS _UNSIGNED LONG, side AS LONG
    IF fkgMute THEN EXIT SUB
    n = (r * 37 + thick * 101 + _RED32(ink) + _GREEN32(ink) * 3 + _BLUE32(ink) * 7 + _ALPHA32(ink)) AND 255
    side = 2 * r
    IF fkgCornerKey(n) <> r * 32 + thick OR fkgCornerInk(n) <> ink THEN
        ' all four of them in one image, which takes the place of the one before
        IF fkgCornerImg(n) < -1 THEN _FREEIMAGE fkgCornerImg(n)
        fkgCornerImg(n) = _NEWIMAGE(side, side, 32)
        fkgCornerKey(n) = r * 32 + thick: fkgCornerInk(n) = ink
        was = _DEST
        _DEST fkgCornerImg(n)
        _DONTBLEND
        FOR j = 0 TO r - 1
            FOR i = 0 TO r - 1
                c = fkgCover(r, j, i)
                IF thick > 0 AND i >= thick AND j >= thick THEN c = c - fkgCover(r - thick, j - thick, i - thick)
                IF c > 0 THEN
                    dot = _RGBA32(_RED32(ink), _GREEN32(ink), _BLUE32(ink), (_ALPHA32(ink) * c) \ 255)
                    PSET (i, j), dot: PSET (side - 1 - i, j), dot
                    PSET (i, side - 1 - j), dot: PSET (side - 1 - i, side - 1 - j), dot
                END IF
            NEXT
        NEXT
        _BLEND
        _DEST was
    END IF
    fkPiece fkgCornerImg(n), 0, 0, r, r, x, y
    fkPiece fkgCornerImg(n), r, 0, r, r, x + w - r, y
    fkPiece fkgCornerImg(n), 0, r, r, r, x, y + h - r
    fkPiece fkgCornerImg(n), r, r, r, r, x + w - r, y + h - r
END SUB

' Puts the part of an image from (sx, sy), w by h, at (x, y), as much of it as can be seen.
SUB fkPiece (img AS LONG, sx AS LONG, sy AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG)
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG
    x1 = x: y1 = y: x2 = x + w - 1: y2 = y + h - 1
    IF x1 < fkgClipX1 THEN x1 = fkgClipX1
    IF y1 < fkgClipY1 THEN y1 = fkgClipY1
    IF x2 > fkgClipX2 THEN x2 = fkgClipX2
    IF y2 > fkgClipY2 THEN y2 = fkgClipY2
    IF x1 > x2 OR y1 > y2 THEN EXIT SUB
    _PUTIMAGE (x1, y1)-(x2, y2), img, _DEST, (sx + x1 - x, sy + y1 - y)-(sx + x2 - x, sy + y2 - y)
END SUB

' Only the border, thick pixels wide.
SUB fkOutline (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, ink AS _UNSIGNED LONG, thick AS LONG)
    DIM r AS LONG
    IF w < 1 OR h < 1 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    r = fkRadius&(w, h, corner)
    IF r <= thick THEN
        fkFill x, y, w, thick, ink: fkFill x, y + h - thick, w, thick, ink
        fkFill x, y + thick, thick, h - 2 * thick, ink: fkFill x + w - thick, y + thick, thick, h - 2 * thick, ink
        EXIT SUB
    END IF
    fkFill x + r, y, w - 2 * r, thick, ink: fkFill x + r, y + h - thick, w - 2 * r, thick, ink
    fkFill x, y + r, thick, h - 2 * r, ink: fkFill x + w - thick, y + r, thick, h - 2 * r, ink
    fkCorners x, y, w, h, r, thick, ink
END SUB

SUB fkBox (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, fill AS _UNSIGNED LONG, border AS _UNSIGNED LONG)
    fkRound x, y, w, h, corner, fill
    fkOutline x, y, w, h, corner, border, 1
END SUB

' A box in the style of the widget: with the shadow, the two colours, the corners and the
' border line that it asks for.
SUB fkSkin (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, fill AS _UNSIGNED LONG, border AS _UNSIGNED LONG)
    DIM i AS LONG, ink2 AS _UNSIGNED LONG, r(1 TO 4) AS LONG
    IF fkgFancy = 0 THEN fkRound x, y, w, h, corner, fill: fkOutline x, y, w, h, corner, border, 1: EXIT SUB
    IF fkgShadow THEN fkShadowBox x, y, w, h, corner, fkgShadow
    IF fkgCorners = 0 AND fkgTwo = 0 THEN
        fkRound x, y, w, h, corner, fill
        IF fkgThick THEN fkOutline x, y, w, h, corner, border, fkgThick
        EXIT SUB
    END IF
    FOR i = 1 TO 4
        r(i) = corner
        IF fkgCorners THEN r(i) = fkgCr(i)
        r(i) = fkRadius&(w, h, r(i))
    NEXT
    ink2 = fill
    IF fkgTwo THEN ink2 = fkShade~&(fkgFill2)
    fkShapeFill x, y, w, h, r(), fill, ink2, fkgAcross
    IF fkgThick THEN fkShapeLine x, y, w, h, r(), border, fkgThick
END SUB

' A soft shadow that reaches size pixels around a box.
SUB fkShadowBox (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, size AS LONG)
    DIM i AS LONG, a AS LONG
    FOR i = 1 TO size
        a = 46 * (size + 1 - i) * (size + 1 - i) \ ((size + 1) * (size + 1))
        fkOutline x - i, y - i + (size + 2) \ 3, w + 2 * i, h + 2 * i, fkRadius&(w, h, corner) + i, _RGBA32(0, 0, 20, a), 1
    NEXT
END SUB

' A filled box with a radius for every corner (1 to 4: left and right above, right and left
' below) that goes from one colour to another, down or across.
SUB fkShapeFill (x AS LONG, y AS LONG, w AS LONG, h AS LONG, r() AS LONG, ink1 AS _UNSIGNED LONG, ink2 AS _UNSIGNED LONG, across AS LONG)
    DIM k AS LONG, n AS LONG, size AS LONG, a AS LONG, b AS LONG, ra AS LONG, rb AS LONG, ja AS LONG, jb AS LONG, c AS LONG, ink AS _UNSIGNED LONG
    IF w < 1 OR h < 1 THEN EXIT SUB
    ' n lines, each size long: rows, or columns when it goes across
    n = h: size = w
    IF across THEN n = w: size = h
    FOR k = 0 TO n - 1
        ink = ink1
        IF ink1 <> ink2 THEN ink = fkMix~&(ink1, ink2, k / (n - 1 + ABS(n = 1)))
        ' the corner at each end of this line, and how deep the line is in it
        ra = 0: rb = 0
        IF across THEN
            IF k < r(1) THEN ra = r(1): ja = k
            IF k >= n - r(2) THEN ra = r(2): ja = n - 1 - k
            IF k < r(4) THEN rb = r(4): jb = k
            IF k >= n - r(3) THEN rb = r(3): jb = n - 1 - k
        ELSE
            IF k < r(1) THEN ra = r(1): ja = k
            IF k >= n - r(4) THEN ra = r(4): ja = n - 1 - k
            IF k < r(2) THEN rb = r(2): jb = k
            IF k >= n - r(3) THEN rb = r(3): jb = n - 1 - k
        END IF
        a = 0
        DO WHILE a < ra
            c = fkgCover(ra, ja, a)
            IF c = 255 THEN EXIT DO
            IF across THEN fkDot x + k, y + a, ink, c ELSE fkDot x + a, y + k, ink, c
            a = a + 1
        LOOP
        b = 0
        DO WHILE b < rb
            c = fkgCover(rb, jb, b)
            IF c = 255 THEN EXIT DO
            IF across THEN fkDot x + k, y + size - 1 - b, ink, c ELSE fkDot x + size - 1 - b, y + k, ink, c
            b = b + 1
        LOOP
        IF _ALPHA32(ink) > 0 THEN IF across THEN fkFill x + k, y + a, 1, size - a - b, ink ELSE fkFill x + a, y + k, size - a - b, 1, ink
    NEXT
END SUB

' The border line of such a box.
SUB fkShapeLine (x AS LONG, y AS LONG, w AS LONG, h AS LONG, r() AS LONG, ink AS _UNSIGNED LONG, thick AS LONG)
    DIM q AS LONG, i AS LONG, j AS LONG, c AS LONG, k AS LONG, px AS LONG, py AS LONG, m(1 TO 4) AS LONG
    IF w < 1 OR h < 1 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    FOR q = 1 TO 4
        m(q) = r(q)
        IF m(q) < thick THEN m(q) = thick
    NEXT
    fkFill x + m(1), y, w - m(1) - m(2), thick, ink: fkFill x + m(4), y + h - thick, w - m(4) - m(3), thick, ink
    fkFill x, y + m(1), thick, h - m(1) - m(4), ink: fkFill x + w - thick, y + m(2), thick, h - m(2) - m(3), ink
    FOR q = 1 TO 4
        k = r(q) - thick
        FOR j = 0 TO m(q) - 1
            FOR i = 0 TO m(q) - 1
                c = 255
                IF i < r(q) AND j < r(q) THEN c = fkgCover(r(q), j, i)
                IF i >= thick AND j >= thick THEN IF k > 0 THEN c = c - fkgCover(k, j - thick, i - thick) ELSE c = 0
                IF c > 0 THEN
                    px = x + i: py = y + j
                    IF q = 2 OR q = 3 THEN px = x + w - 1 - i
                    IF q > 2 THEN py = y + h - 1 - j
                    fkDot px, py, ink, c
                END IF
            NEXT
        NEXT
    NEXT
END SUB

' Shows that the widget has the keyboard: always for text, else only when the
' user got there with the keyboard.
SUB fkRing (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG)
    IF fkgFocused = 0 OR fkgOff <> 0 THEN EXIT SUB
    SELECT CASE fkgKind
        CASE "textbox", "textarea", "numberbox", "searchbox", "passwordbox", "tagbox", "findcombobox", "filefield": fkOutline x, y, w, h, corner, fkgcAccent, 2
        CASE ELSE: IF fkgByKey THEN fkOutline x - 3, y - 3, w + 6, h + 6, corner + 3, fkgcAccent, 2
    END SELECT
END SUB

' A smooth line with round ends, half pixels to each side.
SUB fkStroke (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, half AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x AS LONG, y AS LONG, dx AS SINGLE, dy AS SINGLE, l AS SINGLE, p AS SINGLE, d AS SINGLE, a AS DOUBLE, b AS DOUBLE
    DIM xa AS LONG, xb AS LONG, ya AS LONG, yb AS LONG, px AS SINGLE, py AS SINGLE, from AS LONG, till AS LONG
    IF fkgMute THEN EXIT SUB
    dx = x2 - x1: dy = y2 - y1: l = dx * dx + dy * dy
    xa = INT(x1 - half - 1): xb = INT(x2 + half + 1)
    IF x2 < x1 THEN xa = INT(x2 - half - 1): xb = INT(x1 + half + 1)
    ya = INT(y1 - half - 1): yb = INT(y2 + half + 1)
    IF y2 < y1 THEN ya = INT(y2 - half - 1): yb = INT(y1 + half + 1)
    IF xa < fkgClipX1 THEN xa = fkgClipX1
    IF xb > fkgClipX2 THEN xb = fkgClipX2
    IF ya < fkgClipY1 THEN ya = fkgClipY1
    IF yb > fkgClipY2 THEN yb = fkgClipY2
    FOR y = ya TO yb
        py = y - y1
        from = xa: till = xb
        fkReach x1, dx, dy, py, half + 2, from, till
        FOR x = from TO till
            px = x - x1
            p = 0
            IF l > 0 THEN p = (px * dx + py * dy) / l
            IF p < 0 THEN p = 0
            IF p > 1 THEN p = 1
            ' (x ^ 2 takes many times as long as x * x)
            a = px - p * dx: b = py - p * dy
            d = SQR(a * a + b * b): d = half + .5 - d
            IF d > 1 THEN d = 1
            IF d > 0 THEN fkDot x, y, ink, CLNG(d * 255)
        NEXT
    NEXT
END SUB

' Narrows from and till to the pixels of a row that a line from x1 comes near to: py is the
' row seen from its start, reach how near.
SUB fkReach (x1 AS SINGLE, dx AS SINGLE, dy AS SINGLE, py AS SINGLE, reach AS SINGLE, from AS LONG, till AS LONG)
    DIM a AS DOUBLE, b AS DOUBLE
    IF ABS(dy) < .01 THEN EXIT SUB
    a = (py - reach) / dy: b = (py + reach) / dy
    IF a > b THEN SWAP a, b
    IF a < 0 THEN a = 0
    IF b > 1 THEN b = 1
    a = x1 + a * dx: b = x1 + b * dx
    IF a > b THEN SWAP a, b
    IF a - reach > from THEN from = INT(a - reach)
    IF b + reach < till THEN till = INT(b + reach) + 1
END SUB

'-------------------------------------------------------------------------------
' Fonts
'-------------------------------------------------------------------------------

' The first file of a list separated by "|" that exists, or "".
FUNCTION fkFirstFile$ (files AS STRING)
    DIM i AS LONG
    FOR i = 1 TO fkCount&(files)
        IF _FILEEXISTS(fkItem$(files, i)) THEN fkFirstFile$ = fkItem$(files, i): EXIT FUNCTION
    NEXT
END FUNCTION

' The names with every folder before them; both lists are separated by "|".
FUNCTION fkInFolders$ (folders AS STRING, names AS STRING)
    DIM i AS LONG, j AS LONG, s AS STRING
    FOR i = 1 TO fkCount&(names)
        FOR j = 1 TO fkCount&(folders)
            IF s <> "" THEN s = s + "|"
            s = s + fkItem$(folders, j) + "/" + fkItem$(names, i)
        NEXT
    NEXT
    fkInFolders$ = s
END FUNCTION

' Looks for a good font with Latin and Thai letters on this computer.
SUB fkFindFonts
    DIM dirs AS STRING, share AS STRING
    IF INSTR(_OS$, "WINDOWS") THEN
        dirs = ENVIRON$("WINDIR")
        IF dirs = "" THEN dirs = "C:\Windows"
        dirs = dirs + "\Fonts"
        fkgFontFile(1) = fkFirstFile$(fkInFolders$(dirs, "LeelawUI.ttf|segoeui.ttf|tahoma.ttf|arial.ttf"))
        fkgFontFile(2) = fkFirstFile$(fkInFolders$(dirs, "LeelaUIb.ttf|segoeuib.ttf|tahomabd.ttf|arialbd.ttf"))
        fkgThaiFile(1) = fkFirstFile$(fkInFolders$(dirs, "LeelawUI.ttf|tahoma.ttf"))
        fkgThaiFile(2) = fkFirstFile$(fkInFolders$(dirs, "LeelaUIb.ttf|tahomabd.ttf"))
    ELSEIF INSTR(_OS$, "MACOSX") THEN
        dirs = "/System/Library/Fonts/Supplemental|/Library/Fonts|/System/Library/Fonts"
        fkgFontFile(1) = fkFirstFile$(fkInFolders$(dirs, "Tahoma.ttf|Arial Unicode.ttf|Arial.ttf"))
        fkgFontFile(2) = fkFirstFile$(fkInFolders$(dirs, "Tahoma Bold.ttf|Arial Bold.ttf"))
        fkgThaiFile(1) = fkFirstFile$(fkInFolders$(dirs, "Tahoma.ttf|Arial Unicode.ttf|Ayuthaya.ttf"))
        fkgThaiFile(2) = fkFirstFile$(fkInFolders$(dirs, "Tahoma Bold.ttf|Ayuthaya.ttf"))
    ELSE
        share = "/usr/share/fonts/"
        dirs = share + "truetype/noto|" + share + "noto|" + share + "google-noto|" + share + "truetype/dejavu|" + share + "dejavu"
        dirs = dirs + "|" + share + "dejavu-sans-fonts|" + share + "TTF|" + share + "truetype/liberation|" + share + "liberation"
        dirs = dirs + "|" + share + "liberation-sans|" + share + "truetype/freefont|" + share + "truetype/tlwg|" + share + "tlwg"
        fkgFontFile(1) = fkFirstFile$(fkInFolders$(dirs, "NotoSans-Regular.ttf|DejaVuSans.ttf|LiberationSans-Regular.ttf|FreeSans.ttf"))
        fkgFontFile(2) = fkFirstFile$(fkInFolders$(dirs, "NotoSans-Bold.ttf|DejaVuSans-Bold.ttf|LiberationSans-Bold.ttf|FreeSansBold.ttf"))
        fkgThaiFile(1) = fkFirstFile$(fkInFolders$(dirs, "NotoSansThai-Regular.ttf|Garuda.ttf|Loma.ttf|Waree.ttf"))
        fkgThaiFile(2) = fkFirstFile$(fkInFolders$(dirs, "NotoSansThai-Bold.ttf|Garuda-Bold.ttf|Loma-Bold.ttf|Waree-Bold.ttf"))
    END IF
    IF fkgFontFile(1) = "" THEN fkgFontFile(1) = "builtin"
    IF fkgFontFile(2) = "" THEN fkgFontFile(2) = fkgFontFile(1)
    IF fkgThaiFile(2) = "" THEN fkgThaiFile(2) = fkgThaiFile(1)
    IF fkgThaiFile(1) = fkgFontFile(1) THEN fkgThaiFile(1) = ""
    IF fkgThaiFile(2) = fkgFontFile(2) THEN fkgThaiFile(2) = ""
END SUB

' The four fonts at the size of fkgPx: each is loaded when a letter of it is first asked for.
SUB fkLoadFonts
    DIM n AS LONG
    FOR n = 1 TO fkgStripN
        IF fkgtImg(n) < -1 THEN _FREEIMAGE fkgtImg(n)
        fkgtImg(n) = 0
    NEXT
    fkgStripN = 0: fkgStripHint = 0: fkgStripPixels = 0: fkgFontAge = fkgFontAge + 1: fkgBody = fkgPlainFont
    FOR n = 1 TO fkgMaxWraps: fkgWrapW(n) = 0: NEXT
    FOR n = 1 TO fkgFontN: fkDropFonts n: NEXT
    fkgfPx(fkgPlainFont) = fkgPx: fkgfPx(fkgBold) = fkgPx
    fkgfPx(fkgSmall) = CLNG(fkgPx * .84): fkgfPx(fkgTitle) = CLNG(fkgPx * 1.6)
    fkgFontSet = -1
END SUB

' Loads font n. From 5 on they are those of a program, with a size of their own.
SUB fkLoadFont (n AS LONG)
    DIM file AS STRING, thaiFile AS STRING, ready AS STRING, px AS LONG, spare AS LONG
    IF n < 5 THEN
        px = fkgfPx(n): fkgfHeavy(n) = (n = fkgBold OR n = fkgTitle)
    ELSE
        px = fkClamp#(fkU&(fkgfWant(n)), 6, 160)
    END IF
    file = fkgfFile(n): thaiFile = fkgThaiFile(1)
    IF fkgfHeavy(n) THEN thaiFile = fkgThaiFile(2)
    IF file = "" THEN file = fkgFontFile(1): IF fkgfHeavy(n) THEN file = fkgFontFile(2)
    fkDropFonts n
    fkgfPx(n) = px
    ready = fkTallFont$(file)
    fkOpenMain n, ready, file, px
    IF ready <> "" AND ready <> file THEN KILL ready
    IF fkgfMain(n) < 32 THEN
        fkgfPx(n) = 16
    ELSEIF thaiFile <> "" THEN
        ready = fkTallFont$(thaiFile)
        fkOpenFont ready, thaiFile, px, fkgfThai(n), spare, fkgfImgThai(n), 0
        IF ready <> "" AND ready <> thaiFile THEN KILL ready
    END IF
    fkMeasureFont n
END SUB

' The number of the font with this name, or of this size when name is "". It is loaded
' when it is asked for the first time.
FUNCTION fkFontOf& (name AS STRING, file AS STRING, px AS LONG, heavy AS LONG)
    DIM i AS LONG, n AS LONG, k AS LONG
    FOR i = 5 TO fkgFontN
        IF fkgfName(i) = name THEN
            IF name <> "" OR (fkgfWant(i) = px AND fkgfHeavy(i) = heavy AND fkgfFile(i) = file) THEN n = i: EXIT FOR
        END IF
    NEXT
    IF n = 0 THEN
        IF fkgFontN < 24 THEN
            fkgFontN = fkgFontN + 1: n = fkgFontN
            IF n > UBOUND(fkgAdv, 2) THEN REDIM _PRESERVE fkgAdv(0 TO 65535, 1 TO n + 4) AS INTEGER
        ELSE
            ' the size that was not used for the longest time goes
            FOR i = 5 TO 24
                IF fkgfName(i) = "" AND fkgfUsed(i) < fkgFrame - 1 THEN
                    IF n = 0 THEN n = i
                    IF fkgfUsed(i) < fkgfUsed(n) THEN n = i
                END IF
            NEXT
            IF n = 0 THEN fkFontOf& = fkgPlainFont + ABS(heavy <> 0): EXIT FUNCTION
            fkForgetFont n
        END IF
        fkgfName(n) = name: fkgfFile(n) = file: fkgfWant(n) = px: fkgfHeavy(n) = heavy
        fkgfMain(n) = 0
    END IF
    IF fkgfMain(n) = 0 THEN k = fkgBody: fkLoadFont n: fkgBody = k
    fkgfUsed(n) = fkgFrame
    fkFontOf& = n
END FUNCTION

' The images and lines made with a font that is replaced.
SUB fkForgetFont (n AS LONG)
    DIM i AS LONG
    FOR i = 1 TO fkgStripN
        IF fkgtFont(i) = n AND LEFT$(fkgtText(i), 1) <> CHR$(1) THEN fkDropStrip i
    NEXT
    FOR i = 1 TO fkgMaxWraps
        IF fkgWrapFont(i) = n THEN fkgWrapW(i) = 0
    NEXT
    fkDropFonts n
END SUB

' All of font n, and the widths of its letters.
SUB fkDropFonts (n AS LONG)
    DIM widths AS _MEM
    fkDropFont fkgfMain(n), fkgfImg(n): fkDropFont fkgfThai(n), fkgfImgThai(n): fkDropFont fkgfEast(n), fkgfImgEast(n)
    widths = _MEM(fkgAdv())
    _MEMFILL widths, widths.OFFSET + (n - 1) * 131072, 131072, 0 AS _BYTE
    _MEMFREE widths
END SUB

SUB fkDropFont (font AS LONG, img AS LONG)
    IF img < -1 THEN _FREEIMAGE img
    IF font >= 32 THEN _FREEFONT font
    img = 0: font = 0
END SUB

' _LOADFONT gives every character a cell only as high as the font's size, which
' cuts off the feet of Thai letters. This writes a copy of the font that says its
' letters are half as big in their cell, with the baseline five eighths down; at
' twice the size the letters are as asked for and nothing is cut off. Gives the
' name of the copy, or of the file itself when it cannot be done.
FUNCTION fkTallFont$ (file AS STRING)
    DIM f AS LONG, b AS STRING, i AS LONG, n AS LONG, p AS LONG, em AS LONG, at AS LONG, tag AS STRING, twin AS STRING, head AS LONG, hhea AS LONG, first AS LONG
    fkTallFont$ = file
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    OPEN file FOR BINARY ACCESS READ AS #f
    b = SPACE$(LOF(f))
    GET #f, 1, b
    CLOSE #f
    IF LEN(b) < 100 THEN EXIT FUNCTION
    ' a .ttc has several fonts in it: the first one is used
    IF LEFT$(b, 4) = "ttcf" THEN first = fkWord&(b, 13) * 65536 + fkWord&(b, 15)
    IF first < 0 OR first + 12 > LEN(b) THEN EXIT FUNCTION
    tag = MID$(b, first + 1, 4)
    IF tag <> CHR$(0) + CHR$(1) + CHR$(0) + CHR$(0) AND tag <> "true" THEN EXIT FUNCTION
    n = fkWord&(b, first + 5)
    FOR i = 0 TO n - 1
        p = first + 13 + i * 16
        IF p + 15 > LEN(b) THEN EXIT FUNCTION
        tag = MID$(b, p, 4)
        at = fkWord&(b, p + 8) * 65536 + fkWord&(b, p + 10) + 1
        IF tag = "head" THEN head = at
        IF tag = "hhea" THEN hhea = at
        ' widths for fixed sizes, which are not the sizes the letters have now
        IF tag = "hdmx" THEN MID$(b, p, 4) = "hdmw"
    NEXT
    IF head < 1 OR hhea < 1 OR head + 54 > LEN(b) OR hhea + 36 > LEN(b) THEN EXIT FUNCTION
    em = fkWord&(b, head + 18)
    IF em < 16 OR em > 8192 THEN EXIT FUNCTION
    fkPutWord b, head + 18, em * 2
    fkPutWord b, hhea + 4, (em * 5) \ 4
    fkPutWord b, hhea + 6, 65536 - (em * 3) \ 4
    fkPutWord b, hhea + 8, 0
    twin = fkTempFile$(".ttf")
    TRY
        OPEN twin FOR BINARY AS #f
        PUT #f, 1, b
        CLOSE #f
        fkTallFont$ = twin
    CATCH i
        CLOSE #f
    END TRY
END FUNCTION

' A 16-bit number of a font file, high byte first.
FUNCTION fkWord& (b AS STRING, p AS LONG)
    fkWord& = ASC(b, p) * 256& + ASC(b, p + 1)
END FUNCTION

SUB fkPutWord (b AS STRING, p AS LONG, v AS LONG)
    MID$(b, p, 2) = CHR$(v \ 256) + CHR$(v AND 255)
END SUB

' Loads file for letters of px pixels: the font, the height of its cells, and an
' image that uses it for measuring.
SUB fkOpenFont (file AS STRING, original AS STRING, px AS LONG, font AS LONG, cell AS LONG, img AS LONG, more AS LONG)
    cell = px
    font = 0
    IF file <> "" AND file <> "builtin" THEN
        IF file <> original THEN cell = px * 2 + more
        font = _LOADFONT(file, cell)
    END IF
    IF font < 32 THEN font = 16: cell = 16
    img = _NEWIMAGE(px * 4 + 64, cell, 32)
    _FONT font, img
    _PRINTMODE _KEEPBACKGROUND, img
END SUB

' Opens font i. At some sizes the hints in a font take the upright line out of a +, 20
' pixels of Leelawadee UI is one: a cell that is a little higher has it.
SUB fkOpenMain (i AS LONG, ready AS STRING, file AS STRING, px AS LONG)
    DIM more AS LONG, top AS LONG, bottom AS LONG, dot AS LONG
    fkOpenFont ready, file, px, fkgfMain(i), fkgfCell(i), fkgfImg(i), 0
    FOR more = 1 TO 2
        IF fkgfMain(i) < 32 THEN EXIT SUB
        ' the dot of i has to be higher than an n
        fkInkRows i, 105, dot, bottom
        fkInkRows i, 110, top, bottom
        dot = (dot < top)
        fkInkRows i, 43, top, bottom
        IF dot <> 0 AND bottom - top >= px \ 5 THEN EXIT SUB
        fkDropFont fkgfMain(i), fkgfImg(i)
        fkOpenFont ready, file, px, fkgfMain(i), fkgfCell(i), fkgfImg(i), more
    NEXT
END SUB

' -1 for the letters of Japanese, Chinese and Korean.
FUNCTION fkIsEast& (c AS LONG)
    IF c < &H2E80 THEN EXIT FUNCTION
    IF c < &HA000& OR (c >= &HAC00& AND c < &HD7B0&) OR (c >= &HF900& AND c < &HFB00&) OR (c >= &HFF00& AND c < &HFFF0&) THEN fkIsEast& = -1
END FUNCTION

' The image that measures these letters for font i; the first time their font is opened.
FUNCTION fkEastImg& (i AS LONG)
    DIM ready AS STRING, cell AS LONG, top AS LONG, bottom AS LONG, dirs AS STRING, share AS STRING
    IF fkgfMain(i) = 0 THEN fkLoadFont i
    fkEastImg& = fkgfImg(i)
    IF fkgfMain(i) < 32 THEN EXIT FUNCTION
    IF fkgfEast(i) = 0 THEN
        IF fkgEastFile = "" THEN
            IF INSTR(_OS$, "WINDOWS") THEN
                dirs = ENVIRON$("WINDIR")
                IF dirs = "" THEN dirs = "C:\Windows"
                fkgEastFile = fkFirstFile$(fkInFolders$(dirs + "\Fonts", "YuGothM.ttc|meiryo.ttc|msgothic.ttc|msmincho.ttc|malgun.ttf|msyh.ttc|simsun.ttc"))
            ELSEIF INSTR(_OS$, "MACOSX") THEN
                fkgEastFile = fkFirstFile$(fkInFolders$("/System/Library/Fonts/Supplemental|/Library/Fonts|/System/Library/Fonts", "Arial Unicode.ttf|Hiragino Sans GB.ttc|Osaka.ttf"))
            ELSE
                share = "/usr/share/fonts/"
                dirs = share + "opentype/noto|" + share + "noto-cjk|" + share + "google-noto-cjk|" + share + "truetype/noto|" + share + "truetype/fonts-japanese-gothic|" + share + "truetype/wqy|" + share + "truetype/takao-gothic|" + share + "truetype/vlgothic|" + share + "opentype/ipafont-gothic|" + share + "truetype"
                fkgEastFile = fkFirstFile$(fkInFolders$(dirs, "NotoSansCJK-Regular.ttc|NotoSansCJKjp-Regular.otf|fonts-japanese-gothic.ttf|TakaoPGothic.ttf|VL-Gothic-Regular.ttf|ipag.ttf|wqy-microhei.ttc|wqy-zenhei.ttc"))
            END IF
            IF fkgEastFile = "" THEN fkgEastFile = "none"
        END IF
        IF fkgEastFile = "none" THEN EXIT FUNCTION
        ready = fkTallFont$(fkgEastFile)
        fkOpenFont ready, fkgEastFile, fkgfPx(i), fkgfEast(i), cell, fkgfImgEast(i), 0
        IF ready <> fkgEastFile THEN KILL ready
        ' both fonts stand on the same line: a wide H says where that is
        fkInkRows i, &HFF28&, top, bottom
        fkgfDownEast(i) = fkgfBase(i) - bottom - 1
    END IF
    IF fkgfEast(i) >= 32 THEN fkEastImg& = fkgfImgEast(i)
END FUNCTION

' Finds the baseline and the height of capitals by looking at an H drawn with the font.
SUB fkMeasureFont (i AS LONG)
    DIM top AS LONG, bottom AS LONG
    fkInkRows i, 72, top, bottom
    fkgfBase(i) = bottom + 1
    fkgfCap(i) = bottom + 1 - top
    fkgfLift(i) = -1
END SUB

' How far a Thai tone mark has to move up to clear a vowel, looked at when there is one.
FUNCTION fkLift& (i AS LONG)
    DIM top AS LONG, bottom AS LONG, high AS LONG, low AS LONG
    IF fkgfLift(i) < 0 THEN
        fkgfLift(i) = 0
        IF fkgfMain(i) >= 32 THEN
            fkInkRows i, &HE48, top, bottom
            fkInkRows i, &HE35, high, low
            IF bottom >= high AND low > high THEN fkgfLift(i) = bottom + 1 - high
            IF fkgfLift(i) > fkgfPx(i) \ 3 THEN fkgfLift(i) = fkgfPx(i) \ 3
        END IF
    END IF
    fkLift& = fkgfLift(i)
END FUNCTION

' The first and last row of pixels that a character draws.
SUB fkInkRows (i AS LONG, c AS LONG, top AS LONG, bottom AS LONG)
    DIM img AS LONG, x AS LONG, y AS LONG, was AS LONG
    img = fkgfImg(i)
    IF c >= &HE00 AND c <= &HE7F AND fkgfImgThai(i) < -1 THEN img = fkgfImgThai(i)
    IF c = &HFF28& AND fkgfImgEast(i) < -1 THEN img = fkgfImgEast(i)
    was = _DEST
    _DEST img
    CLS , _RGB32(0, 0, 0)
    COLOR _RGB32(255, 255, 255)
    _DEST was
    fkGlyph img, c, fkgfPx(i), 0
    was = _SOURCE
    _SOURCE img
    top = -1: bottom = -1
    FOR y = 0 TO _HEIGHT(img) - 1
        FOR x = 0 TO _WIDTH(img) - 1
            IF _GREEN32(POINT(x, y)) > 70 THEN
                IF top < 0 THEN top = y
                bottom = y
                EXIT FOR
            END IF
        NEXT
    NEXT
    _SOURCE was
    IF top < 0 THEN top = 0: bottom = _HEIGHT(img) - 1
END SUB

' Draws one character on an image whose font and colour are set. _PRINTSTRING
' knows 256 characters; any other is put in the place of one of them for a moment.
SUB fkGlyph (img AS LONG, c AS LONG, x AS LONG, y AS LONG)
    DIM g AS STRING, was AS LONG
    IF c < 32 OR c = 127 OR c = &H200B THEN EXIT SUB
    IF c < 127 THEN
        _PRINTSTRING (x, y), CHR$(c), img
    ELSEIF _FONT(img) < 32 THEN
        _PRINTSTRING (x, y), CHR$(fkOldByte&(c)), img
    ELSE
        was = _MAPUNICODE(254)
        _MAPUNICODE c TO 254
        ' a mark over or under a letter reaches back from x: after spaces it has
        ' the room to
        IF fkIsMark&(c) THEN
            g = SPACE$(6)
            _PRINTSTRING (x - _PRINTWIDTH(g, img), y), g + CHR$(254), img
        ELSE
            _PRINTSTRING (x, y), CHR$(254), img
        END IF
        _MAPUNICODE was TO 254
    END IF
END SUB

' The byte of the built-in font for a character, or "?".
FUNCTION fkOldByte& (c AS LONG)
    DIM i AS LONG
    fkOldByte& = 63
    FOR i = 128 TO 255
        IF _MAPUNICODE(i) = c THEN fkOldByte& = i: EXIT FUNCTION
    NEXT
    IF c = &H2022 THEN fkOldByte& = 7
END FUNCTION

' -1 for characters drawn on the letter before them: Thai and Lao vowels and tone
' marks, and accents.
FUNCTION fkIsMark& (c AS LONG)
    IF c < 768 THEN EXIT FUNCTION
    IF c = &HE31 OR (c >= &HE34 AND c <= &HE3A) OR (c >= &HE47 AND c <= &HE4E) THEN fkIsMark& = -1: EXIT FUNCTION
    IF c = &HEB1 OR (c >= &HEB4 AND c <= &HEBC) OR (c >= &HEC8 AND c <= &HECE) THEN fkIsMark& = -1: EXIT FUNCTION
    IF c <= 879 OR (c >= &H200B AND c <= &H200F) OR c = &HFE0F& THEN fkIsMark& = -1
END FUNCTION

' The character of s that starts at byte p; fkgCpLen is its length in bytes.
FUNCTION fkChar& (s AS STRING, p AS LONG)
    DIM a AS LONG, n AS LONG, i AS LONG, c AS LONG, b AS LONG
    a = ASC(s, p)
    fkgCpLen = 1
    fkChar& = a
    IF a < &HC2 THEN EXIT FUNCTION
    IF a < &HE0 THEN
        n = 1: c = a AND 31
    ELSEIF a < &HF0 THEN
        n = 2: c = a AND 15
    ELSEIF a < &HF5 THEN
        n = 3: c = a AND 7
    ELSE
        EXIT FUNCTION
    END IF
    IF p + n > LEN(s) THEN EXIT FUNCTION
    FOR i = 1 TO n
        b = ASC(s, p + i)
        IF (b AND &HC0) <> &H80 THEN EXIT FUNCTION
        c = c * 64 + (b AND 63)
    NEXT
    fkgCpLen = n + 1
    fkChar& = c
END FUNCTION

' A character as UTF-8.
FUNCTION fkUtf8$ (c AS LONG)
    IF c < 128 THEN
        fkUtf8$ = CHR$(c)
    ELSEIF c < 2048 THEN
        fkUtf8$ = CHR$(&HC0 OR (c \ 64)) + CHR$(&H80 OR (c AND 63))
    ELSEIF c < 65536 THEN
        fkUtf8$ = CHR$(&HE0 OR (c \ 4096)) + CHR$(&H80 OR ((c \ 64) AND 63)) + CHR$(&H80 OR (c AND 63))
    ELSE
        fkUtf8$ = CHR$(&HF0 OR (c \ 262144)) + CHR$(&H80 OR ((c \ 4096) AND 63)) + CHR$(&H80 OR ((c \ 64) AND 63)) + CHR$(&H80 OR (c AND 63))
    END IF
END FUNCTION

' How far the next character is from this one.
FUNCTION fkAdvance& (c AS LONG, font AS LONG)
    DIM n AS LONG, k AS LONG, img AS LONG, was AS LONG
    k = c
    IF k > 65535 THEN k = &H25A1 ' a box stands for what _PRINTSTRING cannot draw
    n = fkgAdv(k, font)
    IF n = 0 THEN
        IF fkgfMain(font) = 0 THEN fkLoadFont font
        img = fkgfImg(font)
        IF k >= &HE00 AND k <= &HE7F AND fkgfImgThai(font) < -1 THEN img = fkgfImgThai(font)
        IF fkIsEast&(k) THEN img = fkEastImg&(font)
        IF k = 9 THEN
            n = 4 * _PRINTWIDTH(" ", img)
        ELSEIF k < 32 OR k = 127 OR fkIsMark&(k) <> 0 THEN
            n = 0
        ELSEIF fkgfMain(font) < 32 THEN
            n = 8
        ELSEIF k = &HE33 THEN
            n = fkAdvance&(&HE32, font) ' sara am is drawn as a ring and sara aa
        ELSEIF k < 127 THEN
            n = _PRINTWIDTH(CHR$(k), img)
        ELSE
            was = _MAPUNICODE(254)
            _MAPUNICODE k TO 254
            n = _PRINTWIDTH(CHR$(254), img)
            _MAPUNICODE was TO 254
        END IF
        n = n + 1
        fkgAdv(k, font) = n
    END IF
    fkAdvance& = n - 1
END FUNCTION

' Width of the first bytes of a line of text.
FUNCTION fkSpan& (s AS STRING, font AS LONG, bytes AS LONG)
    DIM p AS LONG, w AS LONG, last AS LONG, c AS LONG
    last = bytes
    IF last > LEN(s) THEN last = LEN(s)
    p = 1
    DO WHILE p <= last
        c = ASC(s, p)
        IF c < 128 THEN
            ' most letters are one byte, and measured before
            IF fkgAdv(c, font) THEN w = w + fkgAdv(c, font) - 1 ELSE w = w + fkAdvance&(c, font)
            p = p + 1
        ELSE
            w = w + fkAdvance&(fkChar&(s, p), font)
            p = p + fkgCpLen
        END IF
    LOOP
    fkSpan& = w
END FUNCTION

' The number of bytes before the place nearest to x pixels into the text.
FUNCTION fkAt& (s AS STRING, font AS LONG, x AS LONG)
    DIM p AS LONG, q AS LONG, w AS LONG, a AS LONG
    DO WHILE p < LEN(s)
        q = fkNextPlace&(s, p)
        a = fkSpan&(MID$(s, p + 1, q - p), font, q - p)
        IF w + a \ 2 >= x THEN EXIT DO
        w = w + a
        p = q
    LOOP
    fkAt& = p
END FUNCTION

' The text, or as much of its start as fits in w with an ellipsis.
FUNCTION fkFit$ (s AS STRING, font AS LONG, w AS LONG)
    DIM room AS LONG, p AS LONG, q AS LONG, x AS LONG
    IF fkSpan&(s, font, LEN(s)) <= w THEN fkFit$ = s: EXIT FUNCTION
    room = w - 3 * fkAdvance&(46, font)
    IF room <= 0 THEN EXIT FUNCTION
    DO WHILE p < LEN(s)
        q = fkNextPlace&(s, p)
        x = x + fkSpan&(MID$(s, p + 1, q - p), font, q - p)
        IF x > room THEN EXIT DO
        p = q
    LOOP
    fkFit$ = RTRIM$(LEFT$(s, p)) + "..."
END FUNCTION

' The text after byte p, as much of it as is seen in w pixels.
FUNCTION fkCutTo$ (s AS STRING, p AS LONG, font AS LONG, w AS LONG)
    DIM q AS LONG, n AS LONG, x AS LONG
    q = p
    DO WHILE q < LEN(s) AND x <= w
        n = fkNextPlace&(s, q)
        x = x + fkSpan&(MID$(s, q + 1, n - q), font, n - q)
        q = n
    LOOP
    fkCutTo$ = MID$(s, p + 1, q - p)
END FUNCTION

' Draws a line of text with the middle of its capitals at y.
SUB fkText (x AS LONG, y AS LONG, s AS STRING, font AS LONG, ink AS _UNSIGNED LONG)
    DIM n AS LONG
    IF s = "" OR fkgMute <> 0 THEN EXIT SUB
    n = fkStrip&(s, font, ink)
    fkPiece fkgtImg(n), 0, fkgtTop(n), fkgtW(n), fkgtRows(n), x - fkgfPx(font) \ 2, y + (fkgfCap(font) + 1) \ 2 - fkgfBase(font) + fkgtTop(n)
END SUB

' The image of a line of text in a colour, drawn once and kept while it is in use.
FUNCTION fkStrip& (s AS STRING, font AS LONG, ink AS _UNSIGNED LONG)
    DIM i AS LONG, h AS LONG, best AS LONG
    i = fkgStripHint + 1
    IF i <= fkgStripN THEN
        IF fkgtFont(i) = font AND fkgtInk(i) = ink THEN IF fkgtText(i) = s THEN best = i
    END IF
    IF best = 0 THEN
        h = LEN(s)
        FOR i = 1 TO LEN(s)
            h = ((h AND &HFFFFFF) * 31) XOR ASC(s, i)
        NEXT
        FOR i = 1 TO fkgStripN
            IF fkgtHash(i) = h THEN
                IF fkgtFont(i) = font AND fkgtInk(i) = ink AND fkgtText(i) = s THEN best = i: EXIT FOR
            END IF
        NEXT
    END IF
    IF best = 0 THEN
        best = fkFreeStrip&
        fkgtText(best) = s: fkgtHash(best) = h: fkgtFont(best) = font: fkgtInk(best) = ink
        fkDrawStrip best
        fkgStripPixels = fkgStripPixels + _WIDTH(fkgtImg(best)) * _HEIGHT(fkgtImg(best))
    END IF
    fkgtUsed(best) = fkgFrame
    fkgStripHint = best
    fkStrip& = best
END FUNCTION

' A place for a new image. Those not seen for the longest time go when there are too many
' of them, or when they take too much memory and are not on the window now.
FUNCTION fkFreeStrip&
    DIM i AS LONG, old AS LONG, hole AS LONG, room AS LONG
    DO
        old = 0: hole = 0
        FOR i = 1 TO fkgStripN
            IF fkgtUsed(i) = 0 THEN
                hole = i
            ELSEIF old = 0 THEN
                old = i
            ELSEIF fkgtUsed(i) < fkgtUsed(old) THEN
                old = i
            END IF
        NEXT
        IF old = 0 THEN EXIT DO
        room = (hole > 0 OR fkgStripN < fkgMaxStrips)
        ' all of them are on the window now: more places
        IF room = 0 AND fkgtUsed(old) >= fkgFrame - 1 THEN room = -1
        IF room <> 0 AND (fkgStripPixels <= fkgMaxPixels OR fkgtUsed(old) >= fkgFrame - 1) THEN EXIT DO
        fkDropStrip old
    LOOP
    IF hole = 0 THEN
        fkgStripN = fkgStripN + 1: hole = fkgStripN
        IF hole > UBOUND(fkgtText) THEN
            REDIM _PRESERVE fkgtText(1 TO hole * 2) AS STRING
            REDIM _PRESERVE fkgtHash(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtFont(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtInk(1 TO hole * 2) AS _UNSIGNED LONG
            REDIM _PRESERVE fkgtImg(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtW(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtUsed(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtTop(1 TO hole * 2) AS LONG
            REDIM _PRESERVE fkgtRows(1 TO hole * 2) AS LONG
        END IF
    END IF
    fkDropStrip hole
    fkFreeStrip& = hole
END FUNCTION

SUB fkDropStrip (n AS LONG)
    IF fkgtImg(n) < -1 THEN
        fkgStripPixels = fkgStripPixels - _WIDTH(fkgtImg(n)) * _HEIGHT(fkgtImg(n))
        _FREEIMAGE fkgtImg(n)
    END IF
    fkgtImg(n) = 0: fkgtText(n) = "": fkgtHash(n) = 0: fkgtUsed(n) = 0
END SUB

SUB fkDrawStrip (n AS LONG)
    DIM s AS STRING, font AS LONG, p AS LONG, c AS LONG, x AS LONG, y AS LONG, w AS LONG, img AS LONG, m AS LONG, was AS LONG
    DIM high AS LONG, shift AS LONG, after AS LONG, dy AS LONG, inThai AS LONG, thai AS LONG, length AS LONG, down AS LONG
    DIM pixels AS _MEM, blank AS STRING, row AS STRING
    s = fkgtText(n): font = fkgtFont(n)
    IF LEFT$(s, 1) = CHR$(1) THEN fkDrawIcon n: EXIT SUB
    m = fkgfPx(font) \ 2
    w = fkSpan&(s, font, LEN(s)) + 2 * m
    IF w > 8000 THEN w = 8000
    fkgtW(n) = w
    img = _NEWIMAGE(w, fkgfCell(font), 32)
    fkgtImg(n) = img
    was = _DEST
    _DEST img
    ' clear, but already in the colour of the text: smooth edges blend to nothing
    CLS , fkgtInk(n) AND &HFFFFFF~&
    COLOR fkgtInk(n)
    _PRINTMODE _KEEPBACKGROUND
    _FONT fkgfMain(font)
    _DEST was
    pixels = _MEMIMAGE(img)
    blank = SPACE$(w * 4): row = blank
    _MEMGET pixels, pixels.OFFSET, blank
    x = m: p = 1
    DO WHILE p <= LEN(s) AND x < w
        c = fkChar&(s, p): length = fkgCpLen
        p = p + length
        IF c > 65535 THEN c = &H25A1
        thai = (c >= &HE00 AND c <= &HE7F AND fkgfThai(font) >= 32)
        down = 0
        IF fkIsEast&(c) THEN IF fkgfEast(font) >= 32 THEN thai = 1: down = fkgfDownEast(font)
        IF thai <> inThai THEN
            SELECT CASE thai
                CASE 0: _FONT fkgfMain(font), img
                CASE 1: _FONT fkgfEast(font), img
                CASE ELSE: _FONT fkgfThai(font), img
            END SELECT
            inThai = thai
        END IF
        IF fkgfMain(font) < 32 THEN
            IF fkIsMark&(c) = 0 THEN fkGlyph img, c, x, 0
        ELSEIF c >= &HE00 AND c <= &HE7F THEN
            SELECT CASE c
                CASE &HE31, &HE34 TO &HE37, &HE47, &HE4D ' over the letter
                    fkGlyph img, c, x - shift, 0
                    high = -1
                CASE &HE48 TO &HE4C ' a tone mark, over the vowel if there is one
                    after = 0
                    IF p <= LEN(s) THEN after = fkChar&(s, p)
                    dy = 0
                    IF high <> 0 OR after = &HE33 THEN dy = fkLift&(font)
                    fkGlyph img, c, x - shift, -dy
                CASE &HE38 TO &HE3A, &HE4E ' under it
                    fkGlyph img, c, x, 0
                CASE &HE33 ' sara am: its ring belongs over the letter before it
                    fkGlyph img, &HE4D, x - shift, 0
                    fkGlyph img, &HE32, x, 0
                    high = 0: shift = 0
                CASE ELSE
                    fkGlyph img, c, x, 0
                    high = 0: shift = 0
                    ' the tail of these letters is where the marks would be
                    IF c = &HE1B OR c = &HE1D OR c = &HE1F THEN shift = fkgfPx(font) \ 8
            END SELECT
        ELSE
            fkGlyph img, c, x, down
            high = 0: shift = 0
        END IF
        x = x + fkAdvance&(c, font)
    LOOP
    ' the rows above and below the letters are not put on the window in every frame
    y = fkgfCell(font)
    DO WHILE y > 1
        _MEMGET pixels, pixels.OFFSET + (y - 1) * w * 4, row
        IF row <> blank THEN EXIT DO
        y = y - 1
    LOOP
    p = 0
    DO WHILE p < y - 1
        _MEMGET pixels, pixels.OFFSET + p * w * 4, row
        IF row <> blank THEN EXIT DO
        p = p + 1
    LOOP
    _MEMFREE pixels
    fkgtTop(n) = p: fkgtRows(n) = y - p
END SUB

'-------------------------------------------------------------------------------
' Editing text
'-------------------------------------------------------------------------------

' The cursor of a text box is a number of bytes before it. This is the next place
' it can be: not between a letter and the marks on it, or sara am, whose ring is one.
FUNCTION fkNextPlace& (s AS STRING, p AS LONG)
    DIM q AS LONG, c AS LONG
    q = p
    IF q >= LEN(s) THEN fkNextPlace& = LEN(s): EXIT FUNCTION
    c = fkChar&(s, q + 1)
    q = q + fkgCpLen
    DO WHILE q < LEN(s)
        c = fkChar&(s, q + 1)
        IF fkIsMark&(c) = 0 AND c <> &HE33 THEN EXIT DO
        q = q + fkgCpLen
    LOOP
    fkNextPlace& = q
END FUNCTION

FUNCTION fkLastPlace& (s AS STRING, p AS LONG)
    DIM q AS LONG, c AS LONG
    q = p
    DO WHILE q > 0
        q = fkCharBefore&(s, q)
        c = fkChar&(s, q + 1)
        IF fkIsMark&(c) = 0 AND c <> &HE33 THEN EXIT DO
    LOOP
    fkLastPlace& = q
END FUNCTION

' The place before the character that ends at p.
FUNCTION fkCharBefore& (s AS STRING, p AS LONG)
    DIM q AS LONG, n AS LONG
    IF p <= 0 THEN EXIT FUNCTION
    q = p - 1
    DO WHILE q > 0 AND n < 3
        IF (ASC(s, q + 1) AND &HC0) <> &H80 THEN EXIT DO
        q = q - 1: n = n + 1
    LOOP
    fkCharBefore& = q
END FUNCTION

' Brings the cursor back into a text that the program may have changed.
SUB fkFixCaret (s AS STRING)
    fkgsCaret(fkgS) = fkOnChar&(s, fkgsCaret(fkgS))
    fkgsAnchor(fkgS) = fkOnChar&(s, fkgsAnchor(fkgS))
END SUB

' p, or the last start of a character before it.
FUNCTION fkOnChar& (s AS STRING, p AS LONG)
    DIM q AS LONG
    q = p
    IF q > LEN(s) THEN q = LEN(s)
    DO WHILE q > 0 AND q < LEN(s)
        IF (ASC(s, q + 1) AND &HC0) <> &H80 THEN EXIT DO
        q = q - 1
    LOOP
    fkOnChar& = q
END FUNCTION

' 0 for a space or a line end, 1 for a sign, 2 for a letter or digit.
FUNCTION fkSort& (s AS STRING, p AS LONG)
    DIM c AS LONG
    c = ASC(s, p + 1)
    IF c <= 32 THEN EXIT FUNCTION
    fkSort& = 1
    IF c >= 128 OR (c >= 48 AND c <= 57) OR (c >= 65 AND c <= 90) OR (c >= 97 AND c <= 122) OR c = 95 THEN fkSort& = 2
END FUNCTION

SUB fkSelectWord (s AS STRING)
    DIM a AS LONG, b AS LONG, k AS LONG
    IF s = "" THEN EXIT SUB
    a = fkgsCaret(fkgS)
    IF a >= LEN(s) THEN a = fkLastPlace&(s, LEN(s))
    k = fkSort&(s, a)
    b = fkNextPlace&(s, a)
    DO WHILE a > 0
        IF fkSort&(s, fkLastPlace&(s, a)) <> k THEN EXIT DO
        a = fkLastPlace&(s, a)
    LOOP
    DO WHILE b < LEN(s)
        IF fkSort&(s, b) <> k THEN EXIT DO
        b = fkNextPlace&(s, b)
    LOOP
    fkgsAnchor(fkgS) = a: fkgsCaret(fkgS) = b
END SUB

' The start of the word before p (way = -1), or of the one after it (1).
FUNCTION fkWordEdge& (s AS STRING, p AS LONG, way AS LONG)
    DIM q AS LONG, k AS LONG
    q = p
    IF way < 0 THEN
        DO WHILE q > 0
            IF fkSort&(s, fkLastPlace&(s, q)) <> 0 THEN EXIT DO
            q = fkLastPlace&(s, q)
        LOOP
        IF q > 0 THEN k = fkSort&(s, fkLastPlace&(s, q))
        DO WHILE q > 0
            IF fkSort&(s, fkLastPlace&(s, q)) <> k THEN EXIT DO
            q = fkLastPlace&(s, q)
        LOOP
    ELSE
        IF q < LEN(s) THEN k = fkSort&(s, q)
        DO WHILE q < LEN(s)
            IF fkSort&(s, q) <> k THEN EXIT DO
            q = fkNextPlace&(s, q)
        LOOP
        DO WHILE q < LEN(s)
            IF fkSort&(s, q) <> 0 THEN EXIT DO
            q = fkNextPlace&(s, q)
        LOOP
    END IF
    fkWordEdge& = q
END FUNCTION

' Keeps the text as it is, for Ctrl+Z.
SUB fkKeep (s AS STRING)
    DIM i AS LONG, drop AS LONG, total AS LONG
    IF fkgUndoSlot <> fkgS THEN fkgUndoSlot = fkgS: fkgUndoN = 0
    ' a hundred steps, or fewer of a long text: about 20 MB at most
    IF fkgUndoN >= 99 THEN drop = 1
    FOR i = fkgUndoN TO drop + 1 STEP -1
        total = total + LEN(fkgUndo(i))
        IF total > 20000000 THEN drop = i: EXIT FOR
    NEXT
    IF drop THEN
        FOR i = drop + 1 TO fkgUndoN
            SWAP fkgUndo(i - drop), fkgUndo(i): fkgUndoPos(i - drop) = fkgUndoPos(i)
        NEXT
        fkgUndoN = fkgUndoN - drop
    END IF
    FOR i = fkgUndoN + 1 TO 100: fkgUndo(i) = "": NEXT
    fkgUndoN = fkgUndoN + 1
    fkgUndo(fkgUndoN) = s: fkgUndoPos(fkgUndoN) = fkgsCaret(fkgS)
    fkgUndoTop = fkgUndoN
END SUB

' Goes one step back (way = -1) or forward again (1) in the kept texts.
SUB fkUndo (s AS STRING, way AS LONG)
    IF fkgUndoSlot <> fkgS THEN EXIT SUB
    fkgUndid = -1
    IF way < 0 THEN
        IF fkgUndoN = 0 THEN EXIT SUB
        IF fkgUndoTop = fkgUndoN THEN fkgUndo(fkgUndoN + 1) = s: fkgUndoPos(fkgUndoN + 1) = fkgsCaret(fkgS)
        s = fkgUndo(fkgUndoN): fkgsCaret(fkgS) = fkgUndoPos(fkgUndoN)
        fkgUndoN = fkgUndoN - 1
    ELSE
        IF fkgUndoN >= fkgUndoTop THEN EXIT SUB
        fkgUndoN = fkgUndoN + 1
        s = fkgUndo(fkgUndoN + 1): fkgsCaret(fkgS) = fkgUndoPos(fkgUndoN + 1)
    END IF
    fkgsAnchor(fkgS) = fkgsCaret(fkgS)
END SUB

' Puts text in the place of the selection.
SUB fkInsert (s AS STRING, text AS STRING)
    DIM a AS LONG, b AS LONG, piece AS STRING, room AS LONG
    a = fkgsAnchor(fkgS): b = fkgsCaret(fkgS)
    IF a > b THEN SWAP a, b
    piece = text
    IF fkgCur.maxLen > 0 THEN
        room = fkgCur.maxLen - fkChars&(s) + fkChars&(MID$(s, a + 1, b - a))
        IF room < 0 THEN room = 0
        IF fkChars&(piece) > room THEN piece = LEFT$(piece, fkPlaceOfChar&(piece, room))
    END IF
    IF piece = "" AND a = b THEN EXIT SUB
    fkKeep s
    s = LEFT$(s, a) + piece + MID$(s, b + 1)
    fkgsCaret(fkgS) = a + LEN(piece)
    fkgsAnchor(fkgS) = fkgsCaret(fkgS)
END SUB

' Number of characters.
FUNCTION fkChars& (s AS STRING)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO LEN(s)
        IF (ASC(s, i) AND &HC0) <> &H80 THEN n = n + 1
    NEXT
    fkChars& = n
END FUNCTION

' The bytes before character n (from 0).
FUNCTION fkPlaceOfChar& (s AS STRING, n AS LONG)
    DIM i AS LONG, p AS LONG, c AS LONG
    p = 1
    FOR i = 1 TO n
        IF p > LEN(s) THEN EXIT FOR
        c = fkChar&(s, p)
        p = p + fkgCpLen
    NEXT
    fkPlaceOfChar& = p - 1
END FUNCTION

' Does what the keys say to the text of the current widget. lines = -1 is a text
' area, broken into lines w pixels wide.
SUB fkEditKeys (s AS STRING, lines AS LONG, w AS LONG)
    DIM i AS LONG, k AS LONG, m AS LONG, caret AS LONG, a AS LONG, b AS LONG, used AS LONG, moved AS LONG
    DIM edit AS LONG, piece AS STRING
    edit = (fkgCur.readOnly = 0)
    ' the steps belong to the text this widget gave last: another one is that of another
    ' row or page. A program may turn it into capitals
    IF fkgUndoSlot = fkgS THEN IF s <> fkgUndoText THEN IF UCASE$(s) <> UCASE$(fkgUndoText) THEN fkgUndoSlot = 0
    fkgUndid = 0
    FOR i = 1 TO fkgKeyN
        k = fkgKey(i): m = fkgKeyMod(i)
        caret = fkgsCaret(fkgS): a = fkgsAnchor(fkgS): b = caret
        IF a > b THEN SWAP a, b
        used = -1: moved = 0
        IF (m AND 6) = 2 AND k > 0 AND k < 128 THEN
            SELECT CASE UCASE$(CHR$(k))
                CASE "A": fkgsAnchor(fkgS) = 0: fkgsCaret(fkgS) = LEN(s)
                CASE "C", "X"
                    IF b > a AND fkgCur.password = 0 THEN
                        _CLIPBOARD$ = MID$(s, a + 1, b - a)
                        IF UCASE$(CHR$(k)) = "X" AND edit <> 0 THEN fkInsert s, ""
                    END IF
                CASE "V"
                    IF edit THEN
                        piece = fkSwapChar$(_CLIPBOARD$, CHR$(13), "")
                        IF lines = 0 THEN piece = fkSwapChar$(piece, CHR$(10), " ")
                        fkInsert s, piece
                    END IF
                CASE "Z": IF edit THEN IF m AND 1 THEN fkUndo s, 1 ELSE fkUndo s, -1
                CASE "Y": IF edit THEN fkUndo s, 1
                CASE CHR$(8)
                    IF edit THEN
                        IF a = b THEN fkgsAnchor(fkgS) = fkWordEdge&(s, caret, -1)
                        fkInsert s, ""
                    END IF
                CASE ELSE: used = 0
            END SELECT
        ELSEIF k >= &H40000000 AND ((m AND 6) = 2 OR ((m AND 6) = 4 AND INSTR(_OS$, "MAC") = 0)) THEN
            used = 0 ' a shortcut, not a letter (on a Mac the Option key types letters)
        ELSEIF k >= &H40000000 OR (k >= 32 AND k < 127 AND ((m AND 6) = 0 OR (m AND 6) = 6)) THEN
            ' (Ctrl and Alt together are the AltGr key, which types signs)
            IF k >= &H40000000 THEN k = k - &H40000000
            IF edit THEN
                IF fkgKind <> "numberbox" THEN
                    fkInsert s, fkUtf8$(k)
                ELSEIF k < 127 THEN
                    IF INSTR("0123456789.-", CHR$(k)) THEN fkInsert s, CHR$(k)
                END IF
            END IF
        ELSEIF (m AND 4) = 0 THEN
            SELECT CASE k
                CASE 8
                    IF edit THEN
                        ' one mark at a time, as Thai is typed
                        IF a = b THEN fkgsAnchor(fkgS) = fkCharBefore&(s, caret)
                        fkInsert s, ""
                    END IF
                CASE 21248
                    IF edit THEN
                        IF a = b THEN IF m AND 2 THEN fkgsAnchor(fkgS) = fkWordEdge&(s, caret, 1) ELSE fkgsAnchor(fkgS) = fkNextPlace&(s, caret)
                        fkInsert s, ""
                    END IF
                CASE 19200
                    moved = -1
                    IF m AND 2 THEN
                        fkgsCaret(fkgS) = fkWordEdge&(s, caret, -1)
                    ELSEIF b > a AND (m AND 1) = 0 THEN
                        fkgsCaret(fkgS) = a
                    ELSE
                        fkgsCaret(fkgS) = fkLastPlace&(s, caret)
                    END IF
                CASE 19712
                    moved = -1
                    IF m AND 2 THEN
                        fkgsCaret(fkgS) = fkWordEdge&(s, caret, 1)
                    ELSEIF b > a AND (m AND 1) = 0 THEN
                        fkgsCaret(fkgS) = b
                    ELSE
                        fkgsCaret(fkgS) = fkNextPlace&(s, caret)
                    END IF
                CASE 18176, 20224
                    moved = -1
                    IF lines <> 0 AND (m AND 2) = 0 THEN
                        fkMoveLine s, k, w
                    ELSEIF k = 18176 THEN
                        fkgsCaret(fkgS) = 0
                    ELSE
                        fkgsCaret(fkgS) = LEN(s)
                    END IF
                CASE 18432, 20480, 18688, 20736
                    IF lines THEN moved = -1: fkMoveLine s, k, w ELSE used = 0
                CASE 13
                    IF lines THEN
                        IF edit THEN fkInsert s, CHR$(10)
                    ELSE
                        fkgSubmitted = -1
                    END IF
                CASE ELSE: used = 0
            END SELECT
        ELSE
            used = 0
        END IF
        IF moved <> 0 AND (m AND 1) = 0 THEN fkgsAnchor(fkgS) = fkgsCaret(fkgS)
        IF used THEN fkgKey(i) = 0: fkgCaretAt = fkgNow
    NEXT
    IF fkgUndoSlot = fkgS THEN IF s <> fkgUndoText THEN fkgUndoText = s
END SUB

' Moves the cursor of a text area with Home, End, Up, Down, PgUp or PgDn.
SUB fkMoveLine (s AS STRING, k AS LONG, w AS LONG)
    DIM ln AS LONG, x AS LONG, part AS STRING
    fkWrap s, fkgBody, w
    ln = fkCaretLine&(fkgsCaret(fkgS))
    part = MID$(s, fkgLineA(fkgWrap, ln), fkgLineL(fkgWrap, ln))
    x = fkSpan&(part, fkgBody, fkgsCaret(fkgS) - fkgLineA(fkgWrap, ln) + 1)
    SELECT CASE k
        CASE 18176: x = 0
        CASE 20224: x = 1000000
        CASE 18432: ln = ln - 1
        CASE 20480: ln = ln + 1
        CASE 18688: ln = ln - fkgHh \ fkLine&
        CASE 20736: ln = ln + fkgHh \ fkLine&
    END SELECT
    IF ln < 1 THEN ln = 1: x = 0
    IF ln > fkgLineN THEN ln = fkgLineN: x = 1000000
    part = MID$(s, fkgLineA(fkgWrap, ln), fkgLineL(fkgWrap, ln))
    fkgsCaret(fkgS) = fkgLineA(fkgWrap, ln) - 1 + fkAt&(part, fkgBody, x)
    ' the end of a broken line is the start of the next one: stay before it
    IF k = 20224 AND ln < fkgLineN THEN IF fkgLineA(fkgWrap, ln) + fkgLineL(fkgWrap, ln) = fkgLineA(fkgWrap, ln + 1) THEN fkgsCaret(fkgS) = fkLastPlace&(s, fkgsCaret(fkgS))
END SUB

' The box of a text box or number box: edits s and draws it. spare pixels on the
' right are kept free.
SUB fkField (s AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG, spare AS LONG)
    DIM pad AS LONG, room AS LONG, show AS STRING, was AS STRING, at AS LONG, a AS LONG, b AS LONG, cx AS LONG, mask AS LONG, scroll AS LONG, i AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, face AS _UNSIGNED LONG, fx AS LONG
    pad = fkPad&(11): fx = x + fkgFieldLeft: room = w - 2 * pad - spare - fkgFieldLeft
    mask = fkgCur.password
    was = s
    IF fkgHover <> 0 AND fkgMy >= y AND fkgMx < x + w - spare THEN fkCursor "TEXT"
    fkFixCaret s
    IF fkgActive = fkgS AND fkgPart = 0 THEN
        at = fkgMx - fx - pad + fkgsScroll(fkgS)
        IF mask THEN at = fkPlaceOfChar&(s, fkAt&(fkDots$(s), fkgBody, at) \ 3) ELSE at = fkAt&(s, fkgBody, at)
        fkgsCaret(fkgS) = at
        IF fkgPress THEN
            IF (fkgMod AND 1) = 0 THEN fkgsAnchor(fkgS) = at
            IF fkgDouble THEN
                IF mask THEN fkgsAnchor(fkgS) = 0: fkgsCaret(fkgS) = LEN(s) ELSE fkSelectWord s
                fkgPart = 9
            END IF
        END IF
        fkgCaretAt = fkgNow
    END IF
    IF fkgFocused THEN fkEditKeys s, 0, 0
    IF s <> was THEN fkgChanged = -1
    face = fkgcFace
    IF fkgOff THEN face = fkMix~&(fkgcFace, fkgcBack, .7)
    IF fkgNoBox = 0 THEN
        fkSkin x, y, w, h, fkgRound, face, fkEdge~&
        fkRing x, y, w, h, fkgRound
    END IF
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fx + pad - fkU&(3), y + 2, room + fkU&(6), h - 4
    show = s
    IF mask THEN show = fkDots$(s)
    IF s = "" AND fkgCurHint <> "" THEN fkText fx + pad, y + h \ 2, fkFit$(fkgCurHint, fkgBody, room), fkgBody, fkMix~&(fkgcMuted, fkgcFace, .2)
    IF fkgFocused THEN
        a = fkgsAnchor(fkgS): b = fkgsCaret(fkgS)
        IF mask THEN a = fkChars&(LEFT$(s, a)) * 3: b = fkChars&(LEFT$(s, b)) * 3
        cx = fkSpan&(show, fkgBody, b): at = 0
        scroll = fkgsScroll(fkgS)
        IF cx - scroll > room - 2 THEN scroll = cx - room + 2
        IF cx < scroll THEN scroll = cx
        IF fkSpan&(show, fkgBody, LEN(show)) <= room THEN scroll = 0
        fkgsScroll(fkgS) = scroll
        IF a <> b THEN
            a = fkSpan&(show, fkgBody, a): b = cx
            IF a > b THEN SWAP a, b
            fkFill fx + pad + a - scroll, y + fkU&(6), b - a, h - 2 * fkU&(6), fkMix~&(fkgcFace, fkgcAccent, .3)
        END IF
        ' only what can be seen is drawn: an image of a long line would be cut off
        a = 0
        DO WHILE a < LEN(show)
            b = fkNextPlace&(show, a)
            i = fkSpan&(MID$(show, a + 1, b - a), fkgBody, b - a)
            IF i > scroll - at THEN EXIT DO
            at = at + i: a = b
        LOOP
        fkText fx + pad + at - scroll, y + h \ 2, fkCutTo$(show, a, fkgBody, room + scroll - at), fkgBody, fkInk~&
        fkCaret fx + pad + cx - scroll, y + h \ 2
    ELSE
        fkgsScroll(fkgS) = 0
        fkText fx + pad, y + h \ 2, fkFit$(show, fkgBody, room), fkgBody, fkInk~&
    END IF
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
END SUB

' The blinking cursor.
SUB fkCaret (x AS LONG, y AS LONG)
    DIM h AS LONG
    h = fkU&(18)
    IF fkgNow - fkgCaretAt - INT(fkgNow - fkgCaretAt) < .55 THEN fkFill x, y - h \ 2, 1 + fkgPx \ 20, h, fkgcInk
END SUB

' A dot for every character of a password.
FUNCTION fkDots$ (s AS STRING)
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO fkChars&(s)
        r = r + CHR$(226) + CHR$(128) + CHR$(162)
    NEXT
    fkDots$ = r
END FUNCTION

' Breaks text into lines at most w pixels wide: at CHR$(10), at spaces, before a
' Thai vowel that starts a syllable, or else between any two letters. Line i is
' fkgLineL(i) bytes from byte fkgLineA(i).
SUB fkWrap (s AS STRING, font AS LONG, w AS LONG)
    DIM p AS LONG, c AS LONG, a AS LONG, x AS LONG, start AS LONG, good AS LONG, goodX AS LONG, n AS LONG, length AS LONG, lastThai AS LONG
    DIM i AS LONG, best AS LONG, whole AS LONG, wholeX AS LONG, old AS LONG, same AS LONG, tail AS LONG, shift AS LONG, marked AS LONG
    FOR i = 1 TO fkgMaxWraps
        IF fkgWrapW(i) = w AND fkgWrapFont(i) = font AND fkgWrapN(i) > 0 THEN
            IF LEN(fkgWrapText(i)) = LEN(s) THEN IF fkgWrapText(i) = s THEN best = i: EXIT FOR
        END IF
    NEXT
    IF best THEN
        fkgWrap = best: fkgLineN = fkgWrapN(best): fkgWrapUsed(best) = fkgFrame
        EXIT SUB
    END IF
    ' the oldest one goes; when all are in use, the shortest, which is soon done again
    best = 1
    FOR i = 2 TO fkgMaxWraps
        IF fkgWrapUsed(best) >= fkgFrame - 1 AND fkgWrapUsed(i) >= fkgFrame - 1 THEN
            IF LEN(fkgWrapText(i)) < LEN(fkgWrapText(best)) THEN best = i
        ELSEIF fkgWrapUsed(i) < fkgWrapUsed(best) THEN
            best = i
        END IF
    NEXT
    ' Of a long text only the paragraph that a key changed is broken again: the lines before
    ' and after it are those of the text as it was.
    old = fkgWrap
    IF old <> 0 AND old <> best AND LEN(s) > 2000 THEN
        IF fkgWrapW(old) = w AND fkgWrapFont(old) = font AND fkgWrapN(old) > 0 THEN
            same = fkSameStart&(s, fkgWrapText(old))
            tail = fkSameEnd&(s, fkgWrapText(old), same)
            shift = LEN(fkgWrapText(old)) - LEN(s)
        END IF
    END IF
    fkgWrap = best
    fkgWrapW(best) = w: fkgWrapFont(best) = font: fkgWrapText(best) = s: fkgWrapUsed(best) = fkgFrame
    fkgLineN = 0
    ' a text with invisible spaces (U+200B, see ThaiText of formkit_extra) says itself where
    ' its words end; in others a Thai line may end before a vowel that starts a syllable
    marked = INSTR(s, CHR$(226) + CHR$(128) + CHR$(139))
    start = 1: i = 1
    IF same THEN
        FOR start = same + 1 TO 2 STEP -1
            IF ASC(s, start - 1) = 10 THEN EXIT FOR
        NEXT
        FOR i = 1 TO fkgWrapN(old)
            IF fkgLineA(old, i) >= start THEN EXIT FOR
            fkAddLine fkgLineA(old, i), fkgLineL(old, i)
        NEXT
    END IF
    p = start
    DO WHILE p <= LEN(s)
        c = fkChar&(s, p): length = fkgCpLen
        IF c = 10 THEN
            n = p - start
            IF n > 0 THEN IF ASC(s, p - 1) = 13 THEN n = n - 1
            fkAddLine start, n
            start = p + 1: x = 0: good = 0: lastThai = 0
            IF p > LEN(s) - tail THEN
                FOR i = i TO fkgWrapN(old)
                    IF fkgLineA(old, i) >= start + shift THEN fkAddLine fkgLineA(old, i) - shift, fkgLineL(old, i)
                NEXT
                fkgWrapN(best) = fkgLineN
                EXIT SUB
            END IF
        ELSE
            IF c >= &HE40 AND c <= &HE44 AND lastThai <> 0 AND marked = 0 THEN good = p: goodX = x
            a = fkAdvance&(c, font)
            ' some vowels and signs stay with the letter before them, which is at whole
            IF fkStays&(c) = 0 OR p = start THEN whole = p: wholeX = x
            IF x + a > w AND whole > start AND c <> 32 AND fkIsMark&(c) = 0 THEN
                IF good <= start THEN good = whole: goodX = wholeX
                fkAddLine start, good - start
                start = good: x = x - goodX: wholeX = wholeX - goodX
                good = 0
            END IF
            x = x + a
            IF c = 32 OR c = 45 OR c = &H200B THEN good = p + length: goodX = x
            lastThai = (c >= &HE00 AND c <= &HE7F)
        END IF
        p = p + length
    LOOP
    fkAddLine start, LEN(s) - start + 1
    fkgWrapN(best) = fkgLineN
END SUB

' How many bytes two texts have in common at their start, and at their end after that.
FUNCTION fkSameStart& (a AS STRING, b AS STRING)
    DIM low AS LONG, high AS LONG, half AS LONG
    high = LEN(a)
    IF LEN(b) < high THEN high = LEN(b)
    DO WHILE low < high
        half = (high - low + 1) \ 2
        IF MID$(a, low + 1, half) = MID$(b, low + 1, half) THEN low = low + half ELSE high = low + half - 1
    LOOP
    fkSameStart& = low
END FUNCTION

FUNCTION fkSameEnd& (a AS STRING, b AS STRING, start AS LONG)
    DIM low AS LONG, high AS LONG, half AS LONG
    high = LEN(a) - start
    IF LEN(b) - start < high THEN high = LEN(b) - start
    DO WHILE low < high
        half = (high - low + 1) \ 2
        IF MID$(a, LEN(a) - low - half + 1, half) = MID$(b, LEN(b) - low - half + 1, half) THEN low = low + half ELSE high = low + half - 1
    LOOP
    fkSameEnd& = low
END FUNCTION

' -1 for a character that never starts a line: a mark, a Thai vowel written after its
' letter, and the signs for a word said twice or cut short.
FUNCTION fkStays& (c AS LONG)
    fkStays& = fkIsMark&(c)
    SELECT CASE c
        CASE &HE2F, &HE30, &HE32, &HE33, &HE45, &HE46: fkStays& = -1
    END SELECT
END FUNCTION

SUB fkAddLine (start AS LONG, length AS LONG)
    fkgLineN = fkgLineN + 1
    IF fkgLineN > UBOUND(fkgLineA, 2) THEN
        REDIM _PRESERVE fkgLineA(1 TO 16, 1 TO fkgLineN * 2) AS LONG
        REDIM _PRESERVE fkgLineL(1 TO 16, 1 TO fkgLineN * 2) AS LONG
    END IF
    fkgLineA(fkgWrap, fkgLineN) = start: fkgLineL(fkgWrap, fkgLineN) = length
END SUB

' The line of fkWrap that the cursor is on.
FUNCTION fkCaretLine& (caret AS LONG)
    DIM low AS LONG, high AS LONG, half AS LONG
    low = 1: high = fkgLineN
    DO WHILE low < high
        half = (low + high + 1) \ 2
        IF fkgLineA(fkgWrap, half) - 1 <= caret THEN low = half ELSE high = half - 1
    LOOP
    fkCaretLine& = low
END FUNCTION

'-------------------------------------------------------------------------------
' Small helpers
'-------------------------------------------------------------------------------

' Number of items in a list separated by "|".
FUNCTION fkCount& (list AS STRING)
    DIM p AS LONG, n AS LONG
    IF list = "" THEN EXIT FUNCTION
    n = 1
    p = INSTR(list, "|")
    DO WHILE p
        n = n + 1
        p = INSTR(p + 1, list, "|")
    LOOP
    fkCount& = n
END FUNCTION

' Item number index, from 1, or "".
FUNCTION fkItem$ (list AS STRING, index AS LONG)
    DIM p AS LONG, start AS LONG, n AS LONG
    IF index < 1 THEN EXIT FUNCTION
    start = 1
    FOR n = 2 TO index
        p = INSTR(start, list, "|")
        IF p = 0 THEN EXIT FUNCTION
        start = p + 1
    NEXT
    p = INSTR(start, list, "|")
    IF p = 0 THEN p = LEN(list) + 1
    fkItem$ = MID$(list, start, p - start)
END FUNCTION

' The items of a list, all at once: fkItem$ walks from the start for each of them.
SUB fkSplit (list AS STRING, parts() AS STRING, n AS LONG)
    DIM i AS LONG, p AS LONG, start AS LONG
    n = fkCount&(list)
    REDIM parts(1 TO n + 1) AS STRING
    start = 1
    FOR i = 1 TO n
        p = INSTR(start, list, "|")
        IF p = 0 THEN p = LEN(list) + 1
        parts(i) = MID$(list, start, p - start)
        start = p + 1
    NEXT
END SUB

' s with fresh in the place of every character was.
FUNCTION fkSwapChar$ (s AS STRING, was AS STRING, fresh AS STRING)
    DIM r AS STRING, p AS LONG, start AS LONG
    start = 1
    DO
        p = INSTR(start, s, was)
        IF p = 0 THEN EXIT DO
        r = r + MID$(s, start, p - start) + fresh
        start = p + 1
    LOOP
    fkSwapChar$ = r + MID$(s, start)
END FUNCTION

FUNCTION fkClamp# (v AS DOUBLE, low AS DOUBLE, high AS DOUBLE)
    fkClamp# = v
    IF v > high THEN fkClamp# = high
    IF v < low THEN fkClamp# = low
END FUNCTION

' The number in a text, or old when there is none.
FUNCTION fkTyped# (text AS STRING, old AS DOUBLE)
    DIM i AS LONG, c AS LONG
    fkTyped# = old
    FOR i = 1 TO LEN(text)
        c = ASC(text, i)
        IF c >= 48 AND c <= 57 THEN fkTyped# = VAL(text): EXIT FUNCTION
    NEXT
END FUNCTION

' A number with as many decimals as its step or it needs, six at most.
FUNCTION fkNumber$ (v AS DOUBLE, stepBy AS DOUBLE)
    DIM d AS LONG, m AS DOUBLE, whole AS _INTEGER64, s AS STRING
    ' more than a whole number holds
    IF ABS(v) >= 1000000000000 THEN fkNumber$ = LTRIM$(STR$(v)): EXIT FUNCTION
    m = 1
    DO WHILE d < 6
        IF ABS(stepBy * m - INT(stepBy * m + .5)) < .000001 AND ABS(v * m - INT(v * m + .5)) < .000001 THEN EXIT DO
        d = d + 1: m = m * 10
    LOOP
    whole = INT(ABS(v) * m + .5)
    s = LTRIM$(STR$(whole))
    IF d THEN
        DO WHILE LEN(s) <= d
            s = "0" + s
        LOOP
        s = LEFT$(s, LEN(s) - d) + "." + RIGHT$(s, d)
    END IF
    IF v < 0 AND whole > 0 THEN s = "-" + s
    fkNumber$ = s
END FUNCTION
