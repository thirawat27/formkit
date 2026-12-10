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

CONST fkgMaxSlots = 600 ' widgets remembered
CONST fkgMaxStrips = 700 ' drawn texts kept as images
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

DIM SHARED fkgLay AS fkLayoutType
DIM SHARED fkgNext AS fkNextType, fkgCur AS fkNextType, fkgNoNext AS fkNextType
DIM SHARED fkgNextHint AS STRING, fkgNextTip AS STRING, fkgNextId AS STRING
DIM SHARED fkgCurHint AS STRING
DIM SHARED fkgRowW(1 TO 32) AS LONG

' the window
DIM SHARED fkgOpen AS LONG, fkgStarted AS LONG, fkgShape AS STRING, fkgKind AS STRING
DIM SHARED fkgScreen AS LONG, fkgCanvas AS LONG, fkgW AS LONG, fkgH AS LONG
DIM SHARED fkgQuit AS LONG, fkgFrame AS LONG, fkgNow AS DOUBLE, fkgClock AS DOUBLE
DIM SHARED fkgBusyAt AS DOUBLE, fkgCursor AS STRING, fkgScope AS STRING

' input of this frame
DIM SHARED fkgMx AS LONG, fkgMy AS LONG, fkgDown AS LONG, fkgPress AS LONG, fkgRelease AS LONG
DIM SHARED fkgWheel AS LONG, fkgDouble AS LONG, fkgPressAt AS DOUBLE, fkgPressX AS LONG, fkgPressY AS LONG
DIM SHARED fkgKeyN AS LONG, fkgMod AS LONG, fkgByKey AS LONG
DIM SHARED fkgKey(1 TO 64) AS LONG, fkgKeyMod(1 TO 64) AS LONG

' widgets remembered between frames
DIM SHARED fkgSlotN AS LONG, fkgSlotHint AS LONG
DIM SHARED fkgsKey(1 TO 600) AS STRING, fkgsFrame(1 TO 600) AS LONG
DIM SHARED fkgsCaret(1 TO 600) AS LONG, fkgsAnchor(1 TO 600) AS LONG, fkgsScroll(1 TO 600) AS LONG
DIM SHARED fkgOrder(1 TO 600) AS LONG, fkgOrderN AS LONG
DIM SHARED fkgFocus AS LONG, fkgActive AS LONG, fkgPart AS LONG, fkgGrab AS LONG

' the widget being drawn
DIM SHARED fkgS AS LONG, fkgX AS LONG, fkgY AS LONG, fkgWw AS LONG, fkgHh AS LONG
DIM SHARED fkgHover AS LONG, fkgFocused AS LONG, fkgHit AS LONG, fkgOff AS LONG
DIM SHARED fkgChanged AS LONG, fkgSubmitted AS LONG, fkgHeader AS LONG, fkgBar AS LONG

' popup list (combo box or menu), toast and tip, drawn over the rest
DIM SHARED fkgPopup AS LONG, fkgPopKind AS LONG, fkgPopItems AS STRING, fkgPopAt AS LONG
DIM SHARED fkgPopX AS LONG, fkgPopY AS LONG, fkgPopW AS LONG, fkgPopH AS LONG
DIM SHARED fkgPopHot AS LONG, fkgPopTop AS LONG, fkgPopNew AS LONG, fkgPopValue AS LONG
DIM SHARED fkgPickSlot AS LONG, fkgPick AS LONG, fkgMenuName AS STRING
DIM SHARED fkgCancelled AS LONG, fkgToast AS STRING, fkgToastEnd AS DOUBLE
DIM SHARED fkgTip AS STRING, fkgTipSlot AS LONG, fkgTipAt AS DOUBLE, fkgTipSeen AS LONG

' text editing
DIM SHARED fkgUndo(1 TO 100) AS STRING, fkgUndoPos(1 TO 100) AS LONG
DIM SHARED fkgUndoN AS LONG, fkgUndoTop AS LONG, fkgUndoSlot AS LONG
DIM SHARED fkgNumSlot AS LONG, fkgNumText AS STRING, fkgCaretAt AS DOUBLE
DIM SHARED fkgLineN AS LONG, fkgWrapText AS STRING, fkgWrapW AS LONG, fkgWrapFont AS LONG
REDIM SHARED fkgLineA(1 TO 64) AS LONG, fkgLineL(1 TO 64) AS LONG

' fonts: handle, the one for Thai, text size, cell height, baseline, tone lift
DIM SHARED fkgFontSet AS LONG, fkgPx AS LONG, fkgCpLen AS LONG
DIM SHARED fkgFontFile(1 TO 2) AS STRING, fkgThaiFile(1 TO 2) AS STRING
DIM SHARED fkgfMain(1 TO 4) AS LONG, fkgfThai(1 TO 4) AS LONG, fkgfPx(1 TO 4) AS LONG
DIM SHARED fkgfCell(1 TO 4) AS LONG, fkgfBase(1 TO 4) AS LONG, fkgfCap(1 TO 4) AS LONG
DIM SHARED fkgfLift(1 TO 4) AS LONG, fkgfImg(1 TO 4) AS LONG, fkgfImgThai(1 TO 4) AS LONG
DIM SHARED fkgAdv(1 TO 4, 0 TO 65535) AS INTEGER ' width + 1 of a character; 0 = not measured
DIM SHARED fkgtText(1 TO 700) AS STRING, fkgtHash(1 TO 700) AS LONG, fkgtFont(1 TO 700) AS LONG
DIM SHARED fkgtInk(1 TO 700) AS _UNSIGNED LONG, fkgtImg(1 TO 700) AS LONG, fkgtW(1 TO 700) AS LONG
DIM SHARED fkgtUsed(1 TO 700) AS LONG, fkgStripN AS LONG, fkgStripHint AS LONG

' drawing
DIM SHARED fkgClipX1 AS LONG, fkgClipY1 AS LONG, fkgClipX2 AS LONG, fkgClipY2 AS LONG
DIM SHARED fkgCover(0 TO 24, 0 TO 23, 0 TO 23) AS INTEGER
' fkgt... is the theme; fkgc... is the theme with the style of the widget being drawn
DIM SHARED fkgThemeSet AS LONG, fkgtColor(1 TO 7) AS _UNSIGNED LONG, fkgBody AS LONG, fkgRound AS LONG
DIM SHARED fkgStyleN AS LONG, fkgStyleOf(1 TO 64) AS STRING, fkgStyleText(1 TO 64) AS STRING, fkgNextStyle AS STRING
DIM SHARED fkgcBack AS _UNSIGNED LONG, fkgcFace AS _UNSIGNED LONG, fkgcInk AS _UNSIGNED LONG
DIM SHARED fkgcMuted AS _UNSIGNED LONG, fkgcLine AS _UNSIGNED LONG, fkgcAccent AS _UNSIGNED LONG
DIM SHARED fkgcOnAccent AS _UNSIGNED LONG, fkgcGood AS _UNSIGNED LONG, fkgcSoft AS _UNSIGNED LONG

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
    fkgQuit = 0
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
    IF fkgStarted THEN fkFinishFrame
    IF fkgQuit AND fkgStarted THEN
        fkgStarted = 0
        _DEST 0
        FormOpen% = 0
        EXIT FUNCTION
    END IF
    fkgStarted = -1
    fkStartFrame
    fkFill 0, 0, fkgW, fkgH, fkgcBack
    ColumnAt fkU&(16), fkU&(16), fkgW - 2 * fkU&(16)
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

' "light" (the default) or "dark": sets all the colours of the theme.
SUB FormTheme (name AS STRING)
    fkgThemeSet = -1
    IF LCASE$(name) = "dark" THEN
        fkgtColor(1) = _RGB32(16, 21, 46)
        fkgtColor(2) = _RGB32(27, 34, 68)
        fkgtColor(3) = _RGB32(236, 241, 255)
        fkgtColor(4) = _RGB32(155, 166, 204)
        fkgtColor(5) = _RGB32(62, 72, 120)
        fkgtColor(6) = _RGB32(109, 185, 242)
        fkgtColor(7) = _RGB32(134, 232, 88)
    ELSE
        fkgtColor(1) = _RGB32(240, 243, 250)
        fkgtColor(2) = _RGB32(255, 255, 255)
        fkgtColor(3) = _RGB32(22, 28, 64)
        fkgtColor(4) = _RGB32(90, 99, 133)
        fkgtColor(5) = _RGB32(196, 204, 224)
        fkgtColor(6) = _RGB32(30, 94, 190)
        fkgtColor(7) = _RGB32(54, 146, 38)
    END IF
    fkTheme
END SUB

' Changes one colour of the theme:
'   "back"   the window              "line"    borders and lines
'   "face"   boxes and buttons       "accent"  the main button, what is chosen
'   "ink"    text                    "good"    switches and progress bars
'   "muted"  labels and small text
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

' Changes the look of every widget of a kind, or of all kinds with "*". kind is
' the name of its statement: "Button", "TextBox", "Label", "PanelAt". style is a
' list like CSS, without spaces inside an item:
'
'   FormStyle "Button", "fill:#FF8800 text:white round:17"
'
'   fill:     inside                      text:   text
'   border:   border line                 muted:  labels above boxes, small text
'   accent:   ticks, what is chosen       good:   switches and progress bars
'   round:    radius of the corners       font:   normal, bold, small or title
'   width:    height:                     size in pixels
'
' A colour is #RRGGBB, #RGB, white, black, none or a name of FormSetColor. A
' second FormStyle for the same kind adds to the first; "" takes it all away.
SUB FormStyle (kind AS STRING, style AS STRING)
    DIM i AS LONG, k AS STRING
    k = LCASE$(LTRIM$(RTRIM$(kind)))
    FOR i = 1 TO fkgStyleN
        IF fkgStyleOf(i) = k THEN EXIT FOR
    NEXT
    IF i > 64 THEN EXIT SUB
    IF i > fkgStyleN THEN fkgStyleN = i: fkgStyleOf(i) = k: fkgStyleText(i) = ""
    IF style = "" THEN fkgStyleText(i) = "" ELSE fkgStyleText(i) = fkgStyleText(i) + " " + style
END SUB

' FormStyle for the next widget only: NextStyle "fill:#C62828 text:white".
SUB NextStyle (style AS STRING)
    fkgNextStyle = fkgNextStyle + " " + style
END SUB

' Size of the text in pixels, 10 to 48. Every widget grows and shrinks with it.
SUB FormTextSize (px AS LONG)
    fkgPx = px
    IF fkgPx < 10 THEN fkgPx = 10
    IF fkgPx > 48 THEN fkgPx = 48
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

' Width in pixels of a line of text. style: "" (normal), "bold", "small" or "title".
FUNCTION FormTextWidth& (text AS STRING, OPTIONAL style AS STRING = "")
    FormTextWidth& = fkSpan&(text, fkStyle&(style), LEN(text))
END FUNCTION

' Draws a line of text with its middle at y. style as in FormTextWidth.
SUB FormText (x AS LONG, y AS LONG, text AS STRING, ink AS _UNSIGNED LONG, OPTIONAL style AS STRING = "")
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
END SUB

' A box with a title; the next widgets go down inside it. title may be "".
SUB PanelAt (title AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    DIM pad AS LONG
    pad = fkU&(16)
    fkLook "panelat"
    fkBox x, y, w, h, fkgRound + fkU&(3), fkgcFace, fkgcLine
    IF title <> "" THEN
        fkText x + pad, y + pad + fkU&(6), fkFit$(title, fkgBold, w - 2 * pad), fkgBold, fkgcInk
        ColumnAt x + pad, y + pad + fkU&(28), w - 2 * pad
    ELSE
        ColumnAt x + pad, y + pad, w - 2 * pad
    END IF
END SUB

' The next count widgets share one row, all the same width.
SUB RowOf (count AS LONG)
    DIM i AS LONG, n AS LONG, gap AS LONG, room AS LONG
    fkCloseRow
    n = count
    IF n < 1 THEN n = 1
    IF n > 32 THEN n = 32
    gap = fkU&(10)
    room = fkgLay.w - gap * (n - 1)
    FOR i = 1 TO n
        fkgRowW(i) = (room * i) \ n - (room * (i - 1)) \ n
    NEXT
    fkgLay.rowN = n: fkgLay.rowI = 0: fkgLay.rowX = fkgLay.x: fkgLay.rowH = 0
END SUB

' A row of widgets of these widths: RowWidths "120 * 80" is three widgets,
' and the one marked * takes the room that is left (several * share it).
SUB RowWidths (widths AS STRING)
    DIM rest AS STRING, word AS STRING, p AS LONG, n AS LONG, used AS LONG, stars AS LONG, i AS LONG, room AS LONG
    fkCloseRow
    rest = LTRIM$(RTRIM$(widths))
    DO WHILE rest <> "" AND n < 32
        p = INSTR(rest, " ")
        IF p = 0 THEN p = LEN(rest) + 1
        word = LEFT$(rest, p - 1)
        rest = LTRIM$(MID$(rest, p + 1))
        n = n + 1
        IF word = "*" THEN
            fkgRowW(n) = -1: stars = stars + 1
        ELSE
            fkgRowW(n) = VAL(word): used = used + fkgRowW(n)
        END IF
    LOOP
    IF n = 0 THEN EXIT SUB
    room = fkgLay.w - used - fkU&(10) * (n - 1)
    IF room < stars THEN room = stars
    p = 0
    FOR i = 1 TO n
        IF fkgRowW(i) = -1 THEN
            p = p + 1
            fkgRowW(i) = (room * p) \ stars - (room * (p - 1)) \ stars
        END IF
    NEXT
    fkgLay.rowN = n: fkgLay.rowI = 0: fkgLay.rowX = fkgLay.x: fkgLay.rowH = 0
END SUB

' The next widget goes to the right of the last one instead of below it.
SUB SameLine (OPTIONAL gap AS LONG = -1)
    fkgLay.sameLine = -1
    fkgLay.sameGap = gap
    IF gap < 0 THEN fkgLay.sameGap = fkU&(10)
END SUB

' Leaves px pixels free before the next widget.
SUB SkipDown (px AS LONG)
    fkCloseRow
    fkgLay.y = fkgLay.y + px
END SUB

' A thin line across the column.
SUB DividerLine
    fkCloseRow
    fkTheme
    fkFill fkgLay.x, fkgLay.y + fkU&(2), fkgLay.w, 1, fkgcLine
    fkgLay.y = fkgLay.y + fkU&(5) + fkU&(10)
END SUB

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

' A name of its own for the next widget. Needed only for widgets with the same
' label that come and go, so each one keeps its cursor and scroll position.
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
    lh = fkU&(23)
    w = fkgNext.w
    IF w = 0 THEN w = fkFlowWidth&
    fkWrap text, fkgBody, w
    fkPlain "paragraph", w, fkgLineN * lh
    ink = fkgcInk
    IF fkgCur.hasInk THEN ink = fkgCur.ink
    FOR i = 1 TO fkgLineN
        part = MID$(text, fkgLineA(i), fkgLineL(i))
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
    _PUTIMAGE (fkgX, fkgY)-(fkgX + w - 1, fkgY + h - 1), image, fkgCanvas
END SUB

' A bar filled from 0 to 1.
SUB ProgressBar (part AS DOUBLE)
    DIM p AS DOUBLE, h AS LONG, w AS LONG
    p = part
    IF p < 0 THEN p = 0
    IF p > 1 THEN p = 1
    fkPlain "progressbar", 0, fkU&(16)
    h = fkU&(8)
    fkRound fkgX, fkgY + (fkgHh - h) \ 2, fkgWw, h, h \ 2, fkMix~&(fkgcLine, fkgcFace, .25)
    w = CLNG(fkgWw * p)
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
    DIM now AS LONG, b AS LONG, by AS LONG, r AS LONG, ink AS _UNSIGNED LONG
    b = fkU&(19)
    fkWidget "checkbox", text, b + fkU&(9) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    by = fkgY + (fkgHh - b) \ 2: r = fkU&(4)
    IF fkgRound < r THEN r = fkgRound
    IF now THEN
        ink = fkShade~&(fkgcAccent)
        fkRound fkgX, by, b, b, r, ink
        fkStroke fkgX + b * .25, by + b * .52, fkgX + b * .43, by + b * .71, b * .11, fkgcOnAccent
        fkStroke fkgX + b * .43, by + b * .71, fkgX + b * .76, by + b * .31, b * .11, fkgcOnAccent
    ELSE
        fkBox fkgX, by, b, b, r, fkgcFace, fkEdge~&
    END IF
    fkRing fkgX, by, b, b, r
    fkText fkgX + b + fkU&(9), fkgY + fkgHh \ 2, fkFit$(text, fkgBody, fkgWw - b - fkU&(9)), fkgBody, fkInk~&
    CheckBox& = now
END FUNCTION

' An on/off switch. The value is 0 or -1.
FUNCTION SwitchBox& (text AS STRING, value AS LONG)
    DIM now AS LONG, w AS LONG, h AS LONG, y AS LONG, k AS LONG, x AS LONG, ink AS _UNSIGNED LONG
    w = fkU&(38): h = fkU&(21)
    fkWidget "switchbox", text, w + fkU&(10) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    y = fkgY + (fkgHh - h) \ 2: k = h - 2 * fkU&(3)
    IF now THEN
        ink = fkgcGood: x = fkgX + w - k - fkU&(3)
    ELSE
        ink = fkMix~&(fkgcMuted, fkgcFace, .3): x = fkgX + fkU&(3)
    END IF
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
    DIM now AS LONG, b AS LONG, by AS LONG, d AS LONG
    b = fkU&(19)
    fkWidget "radiobutton", text, b + fkU&(9) + fkSpan&(text, fkgBody, LEN(text)), fkU&(26), -1
    now = value
    IF fkgHit AND value <> mine THEN now = mine: fkgChanged = -1
    by = fkgY + (fkgHh - b) \ 2
    IF now = mine THEN
        fkRound fkgX, by, b, b, b \ 2, fkShade~&(fkgcAccent)
        d = fkU&(7)
        fkRound fkgX + (b - d) \ 2, by + (b - d) \ 2, d, d, d \ 2, fkgcOnAccent
    ELSE
        fkBox fkgX, by, b, b, b \ 2, fkgcFace, fkEdge~&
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
            fkFill x, fkgY + fkgHh - fkU&(3), w, fkU&(3), fkShade~&(fkgcAccent)
            fkRing x + fkU&(3), fkgY + fkU&(4), w - fkU&(6), fkgHh - fkU&(11), fkU&(4)
        END IF
        fkText x + fkU&(14), fkgY + fkgHh \ 2 - fkU&(1), one, fkgBody, ink
        x = x + w
    NEXT
    fkgHit = 0
    TabBar& = now
END FUNCTION

' A field that opens a list: items separated by "|". The value is the number of
' the chosen item, from 1, or 0 for none.
FUNCTION ComboBox& (text AS STRING, items AS STRING, value AS LONG)
    DIM now AS LONG, lab AS LONG, n AS LONG, fy AS LONG, fh AS LONG, cx AS LONG, cy AS LONG, show AS STRING, ink AS _UNSIGNED LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "combobox", text, 0, lab + fkU&(34), -1
    n = fkCount&(items)
    now = value
    IF now < 0 OR now > n THEN now = 0
    fy = fkgY + lab: fh = fkgHh - lab
    IF fkgPickSlot = fkgS THEN
        IF fkgPick > 0 AND fkgPick <> now THEN now = fkgPick: fkgChanged = -1
        fkgPickSlot = 0
    END IF
    IF fkgFocused AND fkgPopup = 0 THEN
        IF fkTakeKey%(18432, 0) AND now > 1 THEN now = now - 1: fkgChanged = -1
        IF fkTakeKey%(20480, 0) AND now < n THEN now = now + 1: fkgChanged = -1
    END IF
    IF fkgHit AND n > 0 THEN fkOpenPopup 1, items, fkgX, fy + fh + fkU&(3), fkgWw, now: fkgPopAt = fy
    fkFieldLabel text
    fkBox fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    show = fkItem$(items, now): ink = fkInk~&
    IF now = 0 THEN show = fkgCurHint: ink = fkgcMuted
    fkText fkgX + fkU&(11), fy + fh \ 2, fkFit$(show, fkgBody, fkgWw - fkU&(40)), fkgBody, ink
    cx = fkgX + fkgWw - fkU&(17): cy = fy + fh \ 2
    fkStroke cx - fkU&(4), cy - fkU&(2), cx, cy + fkU&(2), fkgPx / 18, fkgcMuted
    fkStroke cx, cy + fkU&(2), cx + fkU&(4), cy - fkU&(2), fkgPx / 18, fkgcMuted
    ComboBox& = now
END FUNCTION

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
    fkBox x, y, w, h, corner, fill, border
END SUB

' Draws a smooth line, thick pixels wide.
SUB FormLine (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, ink AS _UNSIGNED LONG, OPTIONAL thick AS SINGLE = 1.5)
    fkStroke x1, y1, x2, y2, thick / 2, ink
END SUB

'-------------------------------------------------------------------------------
' Text boxes
'-------------------------------------------------------------------------------

' One line of text to edit: who$ = TextBox("Name", who$). text is the label
' above it and may be "".
FUNCTION TextBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "textbox", text, 0, lab + fkU&(34), -1
    fkFieldLabel text
    now = value
    fkField now, fkgX, fkgY + lab, fkgWw, fkgHh - lab, 0
    TextBox$ = now
END FUNCTION

' A number to type, or to change with its two buttons, the arrow keys or the
' mouse wheel. A number out of range is brought back into it.
FUNCTION NumberBox# (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM now AS DOUBLE, edit AS STRING, lab AS LONG, b AS LONG, fy AS LONG, fh AS LONG, bx AS LONG, i AS LONG, turn AS LONG, hot AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "numberbox", text, 0, lab + fkU&(34), -1
    fkFieldLabel text
    fy = fkgY + lab: fh = fkgHh - lab: b = fkU&(28)
    now = value
    ' the typed text is taken when the keyboard leaves the box
    IF fkgNumSlot = fkgS AND fkgFocused = 0 THEN
        now = fkClamp#(fkTyped#(fkgNumText, value), low, high)
        fkgNumSlot = 0
    END IF
    bx = fkgX + fkgWw - 2 * b
    hot = fkgHover AND fkgMy >= fy AND fkgMx >= bx
    IF fkgPress AND hot THEN
        turn = -1
        IF fkgMx >= bx + b THEN turn = 1
        fkgPart = 9 ' not a text selection
    END IF
    IF fkgFocused THEN
        IF fkgNumSlot <> fkgS THEN
            fkgNumSlot = fkgS
            fkgNumText = fkNumber$(now, stepBy)
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = 0
        END IF
        IF fkTakeKey%(18432, 0) THEN turn = 1
        IF fkTakeKey%(20480, 0) THEN turn = -1
        IF fkgHover AND fkgWheel <> 0 THEN turn = -SGN(fkgWheel): fkgWheel = 0
        IF turn <> 0 AND fkgCur.readOnly = 0 THEN
            now = fkClamp#(fkTyped#(fkgNumText, now) + turn * stepBy, low, high)
            fkgNumText = fkNumber$(now, stepBy)
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = fkgsCaret(fkgS)
        END IF
        edit = fkgNumText
        fkField edit, fkgX, fy, fkgWw, fh, 2 * b
        fkgNumText = edit
        IF fkgSubmitted THEN
            now = fkClamp#(fkTyped#(edit, now), low, high)
            fkgNumText = fkNumber$(now, stepBy)
            fkgsCaret(fkgS) = LEN(fkgNumText): fkgsAnchor(fkgS) = 0
        END IF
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
    fkWidget "textarea", text, 0, lab + fkU&(120), -1
    fkFieldLabel text
    now = value
    fy = fkgY + lab: fh = fkgHh - lab
    pad = fkU&(10): lh = fkU&(23): bar = fkU&(10)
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
        part = MID$(now, fkgLineA(ln), fkgLineL(ln))
        fkgsCaret(fkgS) = fkgLineA(ln) - 1 + fkAt&(part, fkgBody, fkgMx - fkgX - pad)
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
    fkBox fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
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
        part = MID$(now, fkgLineA(i), fkgLineL(i))
        a = fkgLineA(i) - 1: b = a + fkgLineL(i)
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
    DIM now AS LONG, first AS LONG, i AS LONG, rh AS LONG, y AS LONG, top AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG
    first = LBOUND(items)
    fkWidget "listbox", "", 0, fkU&(170), -1
    rh = fkU&(28)
    fkBox fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    now = fkRows&(value, first, count, rh, fkgY + fkU&(4), fkgHh - 2 * fkU&(4))
    top = fkgsScroll(fkgS)
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + fkU&(4), fkgWw - 2, fkgHh - 2 * fkU&(4)
    FOR i = top \ rh TO count - 1
        y = fkgY + fkU&(4) + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        fkRowBack y, rh, first + i = now
        fkText fkgX + fkU&(12), y + rh \ 2, fkFit$(items(first + i), fkgBody, fkgWw - fkU&(32)), fkgBody, fkRowInk~&(first + i = now)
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
    DIM now AS LONG, first AS LONG, col AS LONG, cols AS LONG, i AS LONG, j AS LONG, rh AS LONG, hh AS LONG
    DIM x AS LONG, y AS LONG, top AS LONG, p AS LONG, one AS STRING, used AS LONG, free AS LONG, room AS LONG, cellText AS STRING
    DIM cw(1 TO 64) AS LONG, cr(1 TO 64) AS LONG, cn(1 TO 64) AS STRING
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG
    first = LBOUND(cells, 1): col = LBOUND(cells, 2)
    fkWidget "tablebox", heads, 0, fkU&(220), -1
    cols = fkCount&(heads)
    IF cols > 64 THEN cols = 64
    IF cols > UBOUND(cells, 2) - col + 1 THEN cols = UBOUND(cells, 2) - col + 1
    FOR j = 1 TO cols
        one = fkItem$(heads, j)
        IF RIGHT$(one, 1) = ">" THEN cr(j) = -1: one = LEFT$(one, LEN(one) - 1)
        p = INSTR(one, ":")
        IF p THEN cw(j) = VAL(MID$(one, p + 1)): one = LEFT$(one, p - 1)
        IF cw(j) > 0 THEN used = used + cw(j) ELSE free = free + 1
        cn(j) = one
    NEXT
    room = fkgWw - fkU&(12) - used
    IF room < free * fkU&(40) THEN room = free * fkU&(40)
    p = 0
    FOR j = 1 TO cols
        IF cw(j) <= 0 THEN p = p + 1: cw(j) = (room * p) \ free - (room * (p - 1)) \ free
    NEXT
    rh = fkU&(28): hh = fkU&(30)
    fkBox fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    now = fkRows&(value, first, count, rh, fkgY + hh, fkgHh - hh - fkU&(4))
    top = fkgsScroll(fkgS)
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + 1, fkgWw - 2, hh
    x = fkgX + fkU&(2)
    FOR j = 1 TO cols
        IF fkgHover AND fkgMy < fkgY + hh AND fkgMx >= x AND fkgMx < x + cw(j) THEN
            fkFill x, fkgY + fkU&(3), cw(j), hh - fkU&(5), fkMix~&(fkgcFace, fkgcInk, .06)
            IF fkgPress THEN fkgHeader = j
        END IF
        one = fkFit$(cn(j), fkgSmall, cw(j) - fkU&(18))
        p = x + fkU&(10)
        IF cr(j) THEN p = x + cw(j) - fkU&(10) - fkSpan&(one, fkgSmall, LEN(one))
        fkText p, fkgY + hh \ 2, one, fkgSmall, fkgcMuted
        x = x + cw(j)
    NEXT
    fkFill fkgX + 1, fkgY + hh - 1, fkgWw - 2, 1, fkgcLine
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkClip fkgX + 1, fkgY + hh, fkgWw - 2, fkgHh - hh - fkU&(4)
    FOR i = top \ rh TO count - 1
        y = fkgY + hh + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        fkRowBack y, rh, first + i = now
        x = fkgX + fkU&(2)
        FOR j = 1 TO cols
            cellText = fkFit$(cells(first + i, col + j - 1), fkgBody, cw(j) - fkU&(18))
            p = x + fkU&(10)
            IF cr(j) THEN p = x + cw(j) - fkU&(10) - fkSpan&(cellText, fkgBody, LEN(cellText))
            fkText p, y + rh \ 2, cellText, fkgBody, fkRowInk~&(first + i = now)
            x = x + cw(j)
        NEXT
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    TableBox& = now
END FUNCTION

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
' "-" is a line; what follows "=" is a shortcut, and works when pressed.
FUNCTION MenuBar$ (menus AS STRING)
    DIM i AS LONG, j AS LONG, x AS LONG, w AS LONG, h AS LONG, p AS LONG, one AS STRING, title AS STRING, list AS STRING
    DIM item AS STRING, hot AS LONG, ink AS _UNSIGNED LONG, result AS STRING
    fkgNext.at = -1: fkgNext.x = 0: fkgNext.y = 0: fkgNext.w = fkgW
    h = fkU&(32)
    fkWidget "menubar", menus, fkgW, h, 0
    fkFill 0, 0, fkgW, h, fkgcFace
    fkFill 0, h - 1, fkgW, 1, fkgcLine
    IF fkgPickSlot = fkgS THEN
        item = fkItem$(fkgPopItems, fkgPick)
        p = INSTR(item, "=")
        IF p THEN item = LEFT$(item, p - 1)
        IF fkgPick > 0 THEN result = fkgMenuName + ":" + item
        fkgPickSlot = 0
    END IF
    x = fkU&(6)
    FOR i = 1 TO fkCount&(menus)
        one = fkItem$(menus, i)
        p = INSTR(one, ":")
        IF p = 0 THEN p = LEN(one) + 1
        title = LEFT$(one, p - 1)
        list = fkSwapChar$(MID$(one, p + 1), ",", "|")
        w = fkSpan&(title, fkgBody, LEN(title)) + 2 * fkU&(10)
        hot = fkgMx >= x AND fkgMx < x + w AND fkgMy >= 0 AND fkgMy < h AND fkgScope = ""
        ink = fkgcInk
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
            p = INSTR(item, "=")
            IF p THEN
                IF fkShortcut&(MID$(item, p + 1)) THEN result = title + ":" + LEFT$(item, p - 1)
            END IF
        NEXT
        x = x + w
    NEXT
    fkgHover = 0: fkgHit = 0
    ColumnAt fkU&(16), h + fkU&(16), fkgW - 2 * fkU&(16)
    MenuBar$ = result
END FUNCTION

' A message at the bottom of the window that goes away by itself.
SUB Toast (text AS STRING, OPTIONAL seconds AS DOUBLE = 2.5)
    fkgToast = text
    fkgToastEnd = fkgNow + seconds
END SUB

' Shows a message and waits until the user presses OK.
SUB MsgBox (title AS STRING, text AS STRING)
    DIM none AS STRING, answer AS LONG
    answer = fkDialog&(title, text, "OK", none, 0)
END SUB

' Asks and waits for the answer: the number of the button chosen, from 1, or 0
' when the user pressed Esc or closed the window. The first button is the main one.
'   IF AskBox("Delete", "Delete this file?", "Delete|Cancel") = 1 THEN ...
FUNCTION AskBox& (title AS STRING, text AS STRING, OPTIONAL buttons AS STRING = "Yes|No")
    DIM none AS STRING
    AskBox& = fkDialog&(title, text, buttons, none, 0)
END FUNCTION

' Asks for a line of text and waits; value is the text to start with. It gives ""
' when the user pressed Cancel; IsCancelled tells that from an empty answer.
FUNCTION InputBox$ (title AS STRING, text AS STRING, OPTIONAL value AS STRING = "")
    DIM answer AS STRING
    answer = value
    fkgCancelled = (fkDialog&(title, text, "OK|Cancel", answer, -1) <> 1)
    IF fkgCancelled THEN answer = ""
    InputBox$ = answer
END FUNCTION

' -1 when the last InputBox was cancelled.
FUNCTION IsCancelled%
    IsCancelled% = (fkgCancelled <> 0)
END FUNCTION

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
    fkgNow = fkgNow + t - fkgClock
    fkgClock = t
    fkgFrame = fkgFrame + 1
    fkgSlotHint = 0: fkgStripHint = 0: fkgOrderN = 0: fkgTipSeen = 0
    fkgShape = "DEFAULT"
    fkClearNext
    IF _RESIZE THEN
        w = _RESIZEWIDTH: h = _RESIZEHEIGHT
        IF w >= 64 AND h >= 64 AND (w <> fkgW OR h <> fkgH) THEN
            fkgW = w: fkgH = h
            fkNewScreen
        END IF
    END IF
    fkPoll
    _DEST fkgCanvas
    fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = fkgW - 1: fkgClipY2 = fkgH - 1
END SUB

' The window, and the image everything is drawn on first, at the size of fkgW, fkgH.
SUB fkNewScreen
    DIM old AS LONG
    old = fkgScreen
    fkgScreen = _NEWIMAGE(fkgW, fkgH, 32)
    SCREEN fkgScreen
    _DEST 0
    IF old < -1 THEN _FREEIMAGE old
    IF fkgCanvas < -1 THEN _FREEIMAGE fkgCanvas
    fkgCanvas = _NEWIMAGE(fkgW, fkgH, 32)
END SUB

SUB fkFinishFrame
    DIM i AS LONG, n AS LONG, back AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG, show AS STRING
    fkgClipX1 = 0: fkgClipY1 = 0: fkgClipX2 = fkgW - 1: fkgClipY2 = fkgH - 1
    _DEST fkgCanvas
    fkTheme
    IF fkgPopup THEN fkPopupFrame
    IF fkgToastEnd > fkgNow THEN
        show = fkFit$(fkgToast, fkgBody, fkgW - fkU&(72))
        w = fkSpan&(show, fkgBody, LEN(show)) + fkU&(36): h = fkU&(38)
        x = (fkgW - w) \ 2: y = fkgH - h - fkU&(18)
        IF fkgToastEnd - fkgNow < .15 THEN y = y + CLNG((.15 - (fkgToastEnd - fkgNow)) * 400)
        fkRound x, y, w, h, h \ 2, fkgcInk
        fkText x + fkU&(18), y + h \ 2, show, fkgBody, fkgcFace
    END IF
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
            fkgByKey = -1: fkgCaretAt = fkgNow
        END IF
    NEXT
    IF fkgFocus THEN
        IF fkgsFrame(fkgFocus) <> fkgFrame THEN fkgFocus = 0
    END IF
    ' a press on nothing takes the keyboard away
    IF fkgPress AND fkgActive = 0 AND fkgPopup = 0 THEN fkgFocus = 0
    IF fkgDown = 0 THEN fkgActive = 0: fkgPart = 0
    IF fkgShape <> fkgCursor THEN _MOUSESHOW fkgShape: fkgCursor = fkgShape
    _DEST 0
    _PUTIMAGE (0, 0), fkgCanvas, 0
    _DISPLAY
    IF fkgNow - fkgBusyAt < 2 OR fkgToastEnd > fkgNow THEN _LIMIT 60 ELSE _LIMIT 30
END SUB

' Forgets the Next... statements.
SUB fkClearNext
    fkgNext = fkgNoNext
    fkgNextHint = "": fkgNextTip = "": fkgNextId = "": fkgNextStyle = ""
END SUB

' Reads the mouse up to the next press or release, so that a quick click is not
' lost, and all the keys.
SUB fkPoll
    DIM k AS LONG, b AS LONG, x AS LONG, y AS LONG, more AS LONG
    fkgPress = 0: fkgRelease = 0: fkgWheel = 0: fkgDouble = 0: fkgKeyN = 0
    DO WHILE _MOUSEINPUT
        x = _MOUSEX: y = _MOUSEY
        IF x <> fkgMx OR y <> fkgMy THEN fkgBusyAt = fkgNow: fkgTipAt = fkgNow
        fkgMx = x: fkgMy = y
        fkgWheel = fkgWheel + _MOUSEWHEEL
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
    IF _EXIT THEN fkgQuit = -1
    IF more THEN EXIT SUB
    ' the shift keys are followed key by key: they may be up again by now
    DO WHILE fkgKeyN < fkgMaxKeys
        k = _KEYHIT
        IF k = 0 THEN EXIT DO
        fkgBusyAt = fkgNow
        SELECT CASE ABS(k)
            CASE 100303, 100304: fkgMod = (fkgMod AND 6) OR (1 AND (k > 0))
            CASE 100305, 100306, 100309, 100310: fkgMod = (fkgMod AND 5) OR (2 AND (k > 0)) ' Ctrl, and Command on a Mac
            CASE 100307, 100308: fkgMod = (fkgMod AND 3) OR (4 AND (k > 0))
            CASE ELSE
                IF k > 0 THEN fkgKeyN = fkgKeyN + 1: fkgKey(fkgKeyN) = k: fkgKeyMod(fkgKeyN) = fkgMod
                IF k > 0 AND k < &H40000000 AND (k < 32 OR k > 126) THEN EXIT DO
        END SELECT
    LOOP
END SUB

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
        IF k = code AND fkgKeyMod(i) = mods THEN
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
        IF fkgSlotN < fkgMaxSlots THEN
            fkgSlotN = fkgSlotN + 1: best = fkgSlotN
        ELSE
            best = 1
            FOR i = 2 TO fkgSlotN
                IF fkgsFrame(i) < fkgsFrame(best) THEN best = i
            NEXT
        END IF
        fkgsKey(best) = key
        fkgsCaret(best) = 0: fkgsAnchor(best) = 0: fkgsScroll(best) = 0
    END IF
    fkgsFrame(best) = fkgFrame
    fkgSlotHint = best
    fkSlot& = best
END FUNCTION

' Starts a widget: finds its state and its place, and what the mouse and the
' keyboard do to it. w = 0 is the whole width.
SUB fkWidget (kind AS STRING, text AS STRING, w AS LONG, h AS LONG, canFocus AS LONG)
    DIM inside AS LONG, i AS LONG
    fkgChanged = 0: fkgSubmitted = 0: fkgHeader = 0: fkgHit = 0: fkgFocused = 0
    fkgKind = kind
    fkLook kind
    IF fkgNextId <> "" THEN fkgS = fkSlot&(fkgScope + "#" + fkgNextId) ELSE fkgS = fkSlot&(fkgScope + kind + ":" + text)
    fkPlace w, h
    fkgOff = (fkgCur.dis <> 0)
    inside = fkInside&(fkgX, fkgY, fkgWw, fkgHh)
    fkgHover = (inside AND fkgPopup = 0 AND (fkgActive = 0 OR fkgActive = fkgS))
    fkTipHere fkgS
    IF fkgOff THEN
        fkgHover = 0
    ELSE
        IF fkgPress AND fkgHover THEN
            fkgActive = fkgS: fkgPart = 0
            IF canFocus THEN fkgFocus = fkgS
        END IF
        IF canFocus THEN
            IF fkgOrderN < fkgMaxSlots THEN fkgOrderN = fkgOrderN + 1: fkgOrder(fkgOrderN) = fkgS
            fkgFocused = (fkgFocus = fkgS)
        END IF
        SELECT CASE kind
            CASE "button", "primarybutton", "checkbox", "switchbox", "radiobutton", "combobox", "custombox"
                IF fkgRelease AND fkgActive = fkgS AND inside THEN fkgHit = -1
                IF fkgFocused AND fkgPopup = 0 THEN
                    IF fkTakeKey%(32, 0) THEN fkgHit = -1
                    IF fkTakeKey%(13, 0) THEN fkgHit = -1
                END IF
        END SELECT
    END IF
    fkgNextHint = ""
END SUB

' A widget that only shows something.
SUB fkPlain (kind AS STRING, w AS LONG, h AS LONG)
    fkgChanged = 0: fkgSubmitted = 0: fkgHeader = 0: fkgHit = 0: fkgFocused = 0: fkgOff = 0: fkgS = 0
    fkLook kind
    fkPlace w, h
    fkgHover = (fkInside&(fkgX, fkgY, fkgWw, fkgHh) AND fkgPopup = 0)
    fkTipHere -fkgX * 4096 - fkgY
    fkgNextHint = ""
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
    DIM w AS LONG
    IF fkgNext.w > 0 THEN
        w = fkgNext.w
    ELSEIF fkgNext.at THEN
        w = fkgLay.w
    ELSEIF fkgLay.rowI < fkgLay.rowN THEN
        w = fkgRowW(fkgLay.rowI + 1)
    ELSEIF fkgLay.sameLine THEN
        w = fkgLay.x + fkgLay.w - (fkgLay.lastX + fkgLay.lastW + fkgLay.sameGap)
    ELSE
        w = fkgLay.w
    END IF
    IF w < fkU&(20) THEN w = fkU&(20)
    fkFlowWidth& = w
END FUNCTION

' Decides where the widget goes (fkgX, fkgY, fkgWw, fkgHh) and moves the column on.
SUB fkPlace (w AS LONG, h AS LONG)
    DIM room AS LONG, level AS LONG
    fkgCur = fkgNext: fkgCurHint = fkgNextHint
    room = fkFlowWidth&
    fkgWw = room
    IF w > 0 AND fkgNext.w = 0 THEN
        ' a cell of a row is filled; elsewhere a widget takes what it needs
        IF fkgLay.rowI >= fkgLay.rowN OR fkgNext.at <> 0 THEN IF w < room THEN fkgWw = w
    END IF
    fkgHh = h
    IF fkgNext.h > 0 THEN fkgHh = fkgNext.h
    ' what is lower than a button stands at the middle of one, not at its foot
    IF fkgHh < fkU&(34) THEN level = (fkU&(34) - fkgHh) \ 2
    IF fkgNext.at THEN
        fkgX = fkgNext.x: fkgY = fkgNext.y
    ELSEIF fkgLay.rowI < fkgLay.rowN THEN
        fkgX = fkgLay.rowX: fkgY = fkgLay.y
        IF fkgLay.rowH < fkU&(34) THEN fkgLay.rowH = fkU&(34)
        ' a button stands on the same line as the box of a field, not its label
        IF fkgHh < fkgLay.rowH THEN fkgY = fkgLay.y + fkgLay.rowH - fkgHh - level
        IF fkgHh > fkgLay.rowH THEN fkgLay.rowH = fkgHh
        fkgLay.rowI = fkgLay.rowI + 1
        fkgLay.rowX = fkgLay.rowX + fkgRowW(fkgLay.rowI) + fkU&(10)
        IF fkgLay.rowI = fkgLay.rowN THEN fkCloseRow
    ELSEIF fkgLay.sameLine THEN
        fkgX = fkgLay.lastX + fkgLay.lastW + fkgLay.sameGap
        IF fkgLay.lastH < fkU&(34) THEN level = 0
        fkgY = fkgLay.lastY + fkgLay.lastH - fkgHh - level
        ' a higher one after a line of text has it at its middle
        IF fkgHh > fkgLay.lastH THEN fkgY = fkgLay.lastY
        IF fkgHh > fkgLay.lastH AND fkgHh - fkgLay.lastH <= fkU&(16) THEN fkgY = fkgLay.lastY - (fkgHh - fkgLay.lastH) \ 2
        IF fkgY + fkgHh + fkU&(10) > fkgLay.y THEN fkgLay.y = fkgY + fkgHh + fkU&(10)
    ELSE
        fkgX = fkgLay.x: fkgY = fkgLay.y
        fkgLay.y = fkgLay.y + fkgHh + fkU&(10)
    END IF
    fkgLay.sameLine = 0
    fkgLay.lastX = fkgX: fkgLay.lastY = fkgY: fkgLay.lastW = fkgWw: fkgLay.lastH = fkgHh
    fkgNext = fkgNoNext
END SUB

' Ends a row, full or not.
SUB fkCloseRow
    IF fkgLay.rowN > 0 AND fkgLay.rowH > 0 THEN fkgLay.y = fkgLay.y + fkgLay.rowH + fkU&(10)
    fkgLay.rowN = 0: fkgLay.rowI = 0: fkgLay.rowH = 0
END SUB

' One line of text; usual is its font when no style says another.
SUB fkTextLine (kind AS STRING, text AS STRING, usual AS LONG, h AS LONG)
    DIM w AS LONG, x AS LONG, high AS LONG, show AS STRING, ink AS _UNSIGNED LONG, font AS LONG, style AS STRING
    style = fkgNextStyle
    fkLook kind
    fkgNextStyle = style
    font = usual
    IF fkgBody <> fkgPlainFont THEN font = fkgBody
    high = fkU&(h)
    w = fkSpan&(text, font, LEN(text))
    IF w < 1 THEN w = 1
    IF fkgNext.align <> 0 OR w > fkFlowWidth& THEN w = 0
    fkPlain kind, w, high
    ink = fkgcInk
    IF usual = fkgSmall THEN ink = fkgcMuted
    IF fkgCur.hasInk THEN ink = fkgCur.ink
    show = fkFit$(text, font, fkgWw)
    x = fkgX
    IF fkgCur.align THEN x = x + (fkgWw - fkSpan&(show, font, LEN(show))) * fkgCur.align \ 2
    fkText x, fkgY + fkgHh \ 2, show, font, ink
END SUB

FUNCTION fkAnyButton% (text AS STRING, primary AS LONG)
    DIM show AS STRING, ink AS _UNSIGNED LONG, r AS LONG, kind AS STRING
    kind = "button"
    IF primary THEN kind = "primarybutton"
    fkWidget kind, text, fkSpan&(text, fkgBody, LEN(text)) + 2 * fkU&(18), fkU&(34), -1
    r = fkgRound
    IF primary THEN
        fkRound fkgX, fkgY, fkgWw, fkgHh, r, fkShade~&(fkgcAccent)
        ink = fkgcOnAccent
    ELSE
        fkRound fkgX, fkgY, fkgWw, fkgHh, r, fkShade~&(fkgcFace)
        fkOutline fkgX, fkgY, fkgWw, fkgHh, r, fkEdge~&, 1
        ink = fkInk~&
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, r
    show = fkFit$(text, fkgBody, fkgWw - fkU&(12))
    fkText fkgX + (fkgWw - fkSpan&(show, fkgBody, LEN(show))) \ 2, fkgY + fkgHh \ 2, show, fkgBody, ink
    fkAnyButton% = (fkgHit <> 0)
END FUNCTION

' The small text above a field.
SUB fkFieldLabel (text AS STRING)
    IF text <> "" THEN fkText fkgX, fkgY + fkU&(8), fkFit$(text, fkgSmall, fkgWw), fkgSmall, fkgcMuted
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
    IF fkgPress AND fkgHover AND fkgMy >= y AND fkgMy < y + h AND fkgMx < fkgX + fkgWw - bar THEN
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
    DIM top AS LONG, size AS LONG, ty AS LONG, ink AS _UNSIGNED LONG
    top = start
    IF fkgHover AND fkgWheel <> 0 AND fkgMy >= wy AND fkgMy < wy + wh THEN top = top + fkgWheel * wheelStep: fkgWheel = 0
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

FUNCTION fkRowInk~& (chosen AS LONG)
    fkRowInk~& = fkInk~&
END FUNCTION

'-------------------------------------------------------------------------------
' Popup lists: the list of a combo box (kind 1) and a menu (kind 2)
'-------------------------------------------------------------------------------

SUB fkOpenPopup (kind AS LONG, items AS STRING, x AS LONG, y AS LONG, w AS LONG, value AS LONG)
    fkgPopup = fkgS: fkgPopKind = kind: fkgPopItems = items
    fkgPopX = x: fkgPopY = y: fkgPopW = w: fkgPopValue = value
    fkgPopHot = value: fkgPopNew = -1
    fkgPopTop = 0
    IF value > 8 THEN fkgPopTop = value - 8
END SUB

' Draws the open popup over the window and lets the user choose.
SUB fkPopupFrame
    DIM n AS LONG, i AS LONG, rh AS LONG, rowsN AS LONG, x AS LONG, y AS LONG, yy AS LONG, h AS LONG, p AS LONG, move AS LONG, pick AS LONG
    DIM item AS STRING, keys AS STRING, pad AS LONG, inside AS LONG, ih AS LONG
    IF fkgsFrame(fkgPopup) <> fkgFrame THEN fkgPopup = 0: EXIT SUB
    n = fkCount&(fkgPopItems)
    rh = fkU&(30): pad = fkU&(5)
    rowsN = n
    IF fkgPopKind = 1 AND rowsN > 8 THEN rowsN = 8
    h = 2 * pad
    FOR i = 1 TO rowsN
        IF fkgPopKind = 2 AND fkItem$(fkgPopItems, i) = "-" THEN h = h + fkU&(9) ELSE h = h + rh
    NEXT
    x = fkgPopX: y = fkgPopY
    IF x + fkgPopW > fkgW THEN x = fkgW - fkgPopW
    IF y + h > fkgH AND fkgPopKind = 1 AND fkgPopAt - h - fkU&(3) >= 0 THEN y = fkgPopAt - h - fkU&(3)
    inside = (fkgMx >= x AND fkgMx < x + fkgPopW AND fkgMy >= y AND fkgMy < y + h)
    ' keyboard
    move = 0
    IF fkTakeKey%(20480, 0) THEN move = 1
    IF fkTakeKey%(18432, 0) THEN move = -1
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
    IF fkgPopHot > 0 THEN IF fkTakeKey%(13, 0) THEN pick = fkgPopHot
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
            IF inside AND fkgMy >= yy AND fkgMy < yy + ih THEN
                IF fkgNow - fkgTipAt < .05 THEN fkgPopHot = i ' the mouse moved here
                IF fkgRelease AND fkgPopNew = 0 THEN pick = i
            END IF
            IF i = fkgPopHot THEN fkRound x + pad, yy, fkgPopW - 2 * pad, ih, fkU&(4), fkgcSoft
            keys = ""
            IF fkgPopKind = 2 THEN
                p = INSTR(item, "=")
                IF p THEN keys = MID$(item, p + 1): item = LEFT$(item, p - 1)
                fkText x + fkgPopW - fkU&(16) - fkSpan&(keys, fkgSmall, LEN(keys)), yy + ih \ 2, keys, fkgSmall, fkgcMuted
            ELSEIF i = fkgPopValue THEN
                p = x + fkgPopW - fkU&(22)
                fkStroke p, yy + ih \ 2, p + fkU&(3), yy + ih \ 2 + fkU&(4), fkgPx / 11, fkgcAccent
                fkStroke p + fkU&(3), yy + ih \ 2 + fkU&(4), p + fkU&(10), yy + ih \ 2 - fkU&(4), fkgPx / 11, fkgcAccent
            END IF
            fkText x + fkU&(14), yy + ih \ 2, fkFit$(item, fkgBody, fkgPopW - fkU&(34) - fkSpan&(keys, fkgSmall, LEN(keys))), fkgBody, fkgcInk
        END IF
        yy = yy + ih
    NEXT
    IF n > rowsN THEN
        p = (h * rowsN) \ n
        fkRound x + fkgPopW - fkU&(6), y + ((h - p) * fkgPopTop) \ (n - rowsN), fkU&(3), p, 1, fkgcMuted
    END IF
    IF pick THEN
        fkgPickSlot = fkgPopup: fkgPick = pick: fkgPopup = 0
    ELSEIF fkTakeKey%(27, 0) THEN
        fkgPopup = 0
    ELSEIF fkgPress AND inside = 0 AND fkgPopNew = 0 THEN
        fkgPopup = 0
        fkgActive = -1 ' this press only closed the list
    END IF
    fkgPopNew = 0
END SUB

FUNCTION fkMenuWidth& (items AS STRING)
    DIM i AS LONG, w AS LONG, most AS LONG, item AS STRING
    FOR i = 1 TO fkCount&(items)
        item = fkItem$(items, i)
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

' The width of a button of a dialog.
FUNCTION fkDialogButton& (text AS STRING)
    DIM w AS LONG
    w = fkSpan&(text, fkgPlainFont, LEN(text)) + 2 * fkU&(18)
    IF w < fkU&(84) THEN w = fkU&(84)
    fkDialogButton& = w
END FUNCTION

' A window in the window with its own loop. asks = -1 shows a text box for answer.
' Gives the number of the button, or 0.
FUNCTION fkDialog& (title AS STRING, text AS STRING, buttons AS STRING, answer AS STRING, asks AS LONG)
    DIM lay AS fkLayoutType, back AS LONG, work AS LONG, focus AS LONG, w AS LONG, h AS LONG, x AS LONG, y AS LONG, lh AS LONG
    DIM result AS LONG, done AS LONG, i AS LONG, n AS LONG, bx AS LONG, bw AS LONG, one AS STRING, turn AS LONG, part AS STRING
    DIM scope AS STRING, started AS LONG
    IF fkgOpen = 0 THEN Form title, 520, 300
    lay = fkgLay: focus = fkgFocus: scope = fkgScope: started = fkgStarted
    fkgPopup = 0
    back = _COPYIMAGE(0, 32) ' the last whole frame
    IF started THEN work = _COPYIMAGE(fkgCanvas, 32)
    n = fkCount&(buttons): lh = fkU&(23)
    DO
        turn = turn + 1
        fkStartFrame
        fkgScope = scope + "dialog/"
        IF turn = 1 THEN fkgKeyN = 0: fkgPress = 0: fkgRelease = 0: fkgActive = -1 ' what opened it is over
        IF started THEN _PUTIMAGE , back, fkgCanvas ELSE fkFill 0, 0, fkgW, fkgH, fkgcBack
        fkTheme
        fkFill 0, 0, fkgW, fkgH, _RGBA32(8, 11, 30, 120)
        w = fkU&(400)
        IF w > fkgW - fkU&(24) THEN w = fkgW - fkU&(24)
        fkWrap text, fkgBody, w - 2 * fkU&(20)
        h = fkU&(58) + fkgLineN * lh + fkU&(18) + fkU&(34) + fkU&(18)
        IF text = "" THEN h = h - lh
        IF asks THEN h = h + fkU&(44)
        x = (fkgW - w) \ 2: y = (fkgH - h) \ 2
        IF y < 0 THEN y = 0
        fkRound x, y, w, h, fkU&(9), fkgcFace
        fkOutline x, y, w, h, fkU&(9), fkgcLine, 1
        fkText x + fkU&(20), y + fkU&(30), fkFit$(title, fkgBold, w - 2 * fkU&(20)), fkgBold, fkgcInk
        FOR i = 1 TO fkgLineN
            part = MID$(text, fkgLineA(i), fkgLineL(i))
            fkText x + fkU&(20), y + fkU&(52) + (i - 1) * lh + lh \ 2, part, fkgBody, fkgcInk
        NEXT
        IF asks THEN
            NextAt x + fkU&(20), y + h - fkU&(18) - fkU&(34) - fkU&(50), w - 2 * fkU&(20)
            answer = TextBox$("", answer)
            IF turn = 1 THEN SetFocus: fkgsAnchor(fkgS) = 0: fkgsCaret(fkgS) = LEN(answer)
            IF IsEntered% THEN result = 1: done = -1
        END IF
                ' from left to right, the last one ends at the right edge
        bx = x + w - fkU&(20) + fkU&(10)
        FOR i = 1 TO n
            bx = bx - fkDialogButton&(fkItem$(buttons, i)) - fkU&(10)
        NEXT
        FOR i = 1 TO n
            one = fkItem$(buttons, i)
            bw = fkDialogButton&(one)
            NextAt bx, y + h - fkU&(18) - fkU&(34), bw
            IF fkAnyButton%(one, i = 1) THEN result = i: done = -1
            IF turn = 1 AND i = 1 AND asks = 0 THEN SetFocus
            bx = bx + bw + fkU&(10)
        NEXT
IF fkTakeKey%(27, 0) THEN result = 0: done = -1
        IF fkgQuit THEN result = 0: done = -1
        fkFinishFrame
    LOOP UNTIL done
    ' back to the frame the dialog was opened in
    fkStartFrame
    fkgScope = scope
    fkgKeyN = 0: fkgPress = 0: fkgRelease = 0: fkgWheel = 0
    fkgLay = lay: fkgFocus = focus: fkgS = 0
    IF focus THEN fkgsFrame(focus) = fkgFrame - 1
    IF started THEN
        _PUTIMAGE , work, fkgCanvas
        _FREEIMAGE work
    ELSE
        _DEST 0
    END IF
    _FREEIMAGE back
    fkDialog& = result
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
    END SELECT
END FUNCTION

' The plain theme again.
SUB fkTheme
    fkgcBack = fkgtColor(1): fkgcFace = fkgtColor(2): fkgcInk = fkgtColor(3)
    fkgcMuted = fkgtColor(4): fkgcLine = fkgtColor(5): fkgcAccent = fkgtColor(6): fkgcGood = fkgtColor(7)
    fkgRound = fkU&(5)
    fkgBody = fkgPlainFont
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
    IF fkgNextStyle <> "" THEN fkApply fkgNextStyle, kind
    fkgNextStyle = ""
END SUB

SUB fkApply (style AS STRING, kind AS STRING)
    DIM i AS LONG, j AS LONG, p AS LONG, n AS LONG, word AS STRING, what AS STRING, inkSet AS LONG, ink AS _UNSIGNED LONG
    n = LEN(style): i = 1
    DO WHILE i <= n
        j = INSTR(i, style, " ")
        IF j = 0 THEN j = n + 1
        word = MID$(style, i, j - i)
        i = j + 1
        p = INSTR(word, ":")
        IF p THEN
            what = MID$(word, p + 1)
            SELECT CASE LCASE$(LEFT$(word, p - 1))
                CASE "fill"
                    ink = fkParse~&(what)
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

' A colour in words or in hexadecimal.
FUNCTION fkParse~& (word AS STRING)
    DIM w AS STRING, i AS LONG
    w = LCASE$(word)
    IF LEFT$(w, 1) = "#" THEN
        IF LEN(w) = 4 THEN w = "#" + MID$(w, 2, 1) + MID$(w, 2, 1) + MID$(w, 3, 1) + MID$(w, 3, 1) + MID$(w, 4, 1) + MID$(w, 4, 1)
        fkParse~& = _RGB32(VAL("&H" + MID$(w, 2, 2)), VAL("&H" + MID$(w, 4, 2)), VAL("&H" + MID$(w, 6, 2)))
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
    IF fkgOff THEN
        fkShade~& = fkMix~&(ink, fkgcBack, .55)
    ELSEIF _ALPHA32(ink) = 0 THEN
        fkShade~& = ink
    ELSEIF fkgHover <> 0 AND fkgActive = fkgS AND fkgDown <> 0 THEN
        fkShade~& = fkMix~&(ink, fkgtColor(3), .2)
    ELSEIF fkgHover THEN
        fkShade~& = fkMix~&(ink, fkgtColor(3), .08)
    ELSE
        fkShade~& = ink
    END IF
END FUNCTION

' The border of the current widget.
FUNCTION fkEdge~&
    IF fkgHover <> 0 AND fkgOff = 0 AND _ALPHA32(fkgcLine) > 0 THEN fkEdge~& = fkMix~&(fkgcLine, fkgtColor(3), .35) ELSE fkEdge~& = fkgcLine
END FUNCTION

' The text of the current widget.
FUNCTION fkInk~&
    IF fkgOff THEN fkInk~& = fkMix~&(fkgcInk, fkgtColor(1), .6) ELSE fkInk~& = fkgcInk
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
                d = r - SQR((r - i - .5) ^ 2 + (r - j - .5) ^ 2) + .5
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
    x1 = x: y1 = y: x2 = x + w - 1: y2 = y + h - 1
    IF x1 < fkgClipX1 THEN x1 = fkgClipX1
    IF y1 < fkgClipY1 THEN y1 = fkgClipY1
    IF x2 > fkgClipX2 THEN x2 = fkgClipX2
    IF y2 > fkgClipY2 THEN y2 = fkgClipY2
    IF x1 <= x2 AND y1 <= y2 THEN LINE (x1, y1)-(x2, y2), ink, BF
END SUB

' One pixel, cover of 255 covered.
SUB fkDot (x AS LONG, y AS LONG, ink AS _UNSIGNED LONG, cover AS LONG)
    IF cover <= 0 OR x < fkgClipX1 OR x > fkgClipX2 OR y < fkgClipY1 OR y > fkgClipY2 THEN EXIT SUB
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
    DIM r AS LONG, i AS LONG, j AS LONG, c AS LONG, x2 AS LONG, y2 AS LONG
    IF w < 1 OR h < 1 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    r = fkRadius&(w, h, corner)
    x2 = x + w - 1: y2 = y + h - 1
    fkFill x, y + r, w, h - 2 * r, ink
    FOR j = 0 TO r - 1
        FOR i = 0 TO r - 1
            c = fkgCover(r, j, i)
            IF c = 255 THEN EXIT FOR
            IF c THEN
                fkDot x + i, y + j, ink, c: fkDot x2 - i, y + j, ink, c
                fkDot x + i, y2 - j, ink, c: fkDot x2 - i, y2 - j, ink, c
            END IF
        NEXT
        fkFill x + i, y + j, w - 2 * i, 1, ink
        fkFill x + i, y2 - j, w - 2 * i, 1, ink
    NEXT
END SUB

' Only the border, thick pixels wide.
SUB fkOutline (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, ink AS _UNSIGNED LONG, thick AS LONG)
    DIM r AS LONG, i AS LONG, j AS LONG, c AS LONG, x2 AS LONG, y2 AS LONG, k AS LONG
    IF w < 1 OR h < 1 OR _ALPHA32(ink) = 0 THEN EXIT SUB
    r = fkRadius&(w, h, corner)
    x2 = x + w - 1: y2 = y + h - 1
    IF r <= thick THEN
        fkFill x, y, w, thick, ink: fkFill x, y2 - thick + 1, w, thick, ink
        fkFill x, y + thick, thick, h - 2 * thick, ink: fkFill x2 - thick + 1, y + thick, thick, h - 2 * thick, ink
        EXIT SUB
    END IF
    k = r - thick
    fkFill x + r, y, w - 2 * r, thick, ink: fkFill x + r, y2 - thick + 1, w - 2 * r, thick, ink
    fkFill x, y + r, thick, h - 2 * r, ink: fkFill x2 - thick + 1, y + r, thick, h - 2 * r, ink
    FOR j = 0 TO r - 1
        FOR i = 0 TO r - 1
            c = fkgCover(r, j, i)
            IF i >= thick AND j >= thick THEN c = c - fkgCover(k, j - thick, i - thick)
            IF c > 0 THEN
                fkDot x + i, y + j, ink, c: fkDot x2 - i, y + j, ink, c
                fkDot x + i, y2 - j, ink, c: fkDot x2 - i, y2 - j, ink, c
            END IF
        NEXT
    NEXT
END SUB

SUB fkBox (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG, fill AS _UNSIGNED LONG, border AS _UNSIGNED LONG)
    fkRound x, y, w, h, corner, fill
    fkOutline x, y, w, h, corner, border, 1
END SUB

' Shows that the widget has the keyboard: always for text, else only when the
' user got there with the keyboard.
SUB fkRing (x AS LONG, y AS LONG, w AS LONG, h AS LONG, corner AS LONG)
    IF fkgFocused = 0 OR fkgOff <> 0 THEN EXIT SUB
    SELECT CASE fkgKind
        CASE "textbox", "textarea", "numberbox": fkOutline x, y, w, h, corner, fkgcAccent, 2
        CASE ELSE: IF fkgByKey THEN fkOutline x - 3, y - 3, w + 6, h + 6, corner + 3, fkgcAccent, 2
    END SELECT
END SUB

' A smooth line with round ends, half pixels to each side.
SUB fkStroke (x1 AS SINGLE, y1 AS SINGLE, x2 AS SINGLE, y2 AS SINGLE, half AS SINGLE, ink AS _UNSIGNED LONG)
    DIM x AS LONG, y AS LONG, dx AS SINGLE, dy AS SINGLE, l AS SINGLE, p AS SINGLE, d AS SINGLE
    DIM xa AS LONG, xb AS LONG, ya AS LONG, yb AS LONG, px AS SINGLE, py AS SINGLE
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
        FOR x = xa TO xb
            px = x - x1: py = y - y1
            p = 0
            IF l > 0 THEN p = (px * dx + py * dy) / l
            IF p < 0 THEN p = 0
            IF p > 1 THEN p = 1
            d = half + .5 - SQR((px - p * dx) ^ 2 + (py - p * dy) ^ 2)
            IF d > 1 THEN d = 1
            IF d > 0 THEN fkDot x, y, ink, CLNG(d * 255)
        NEXT
    NEXT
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

' Loads the four fonts at the size of fkgPx.
SUB fkLoadFonts
    DIM i AS LONG, n AS LONG, px AS LONG, spare AS LONG
    DIM ready(1 TO 2) AS STRING, readyThai(1 TO 2) AS STRING
    FOR n = 1 TO fkgStripN
        IF fkgtImg(n) < -1 THEN _FREEIMAGE fkgtImg(n)
        fkgtImg(n) = 0
    NEXT
    fkgStripN = 0: fkgStripHint = 0: fkgWrapW = 0: fkgBody = fkgPlainFont
    FOR n = 1 TO 2
        ready(n) = fkTallFont$(fkgFontFile(n))
        IF fkgThaiFile(n) <> "" THEN readyThai(n) = fkTallFont$(fkgThaiFile(n))
    NEXT
    FOR i = 1 TO 4
        SELECT CASE i
            CASE fkgPlainFont: px = fkgPx: n = 1
            CASE fkgBold: px = fkgPx: n = 2
            CASE fkgSmall: px = CLNG(fkgPx * .84): n = 1
            CASE fkgTitle: px = CLNG(fkgPx * 1.6): n = 2
        END SELECT
        fkDropFont fkgfMain(i), fkgfImg(i)
        fkDropFont fkgfThai(i), fkgfImgThai(i)
        fkgfPx(i) = px
        fkOpenFont ready(n), fkgFontFile(n), px, fkgfMain(i), fkgfCell(i), fkgfImg(i)
        IF fkgfMain(i) < 32 THEN fkgfPx(i) = 16
        IF readyThai(n) <> "" AND fkgfMain(i) >= 32 THEN fkOpenFont readyThai(n), fkgThaiFile(n), px, fkgfThai(i), spare, fkgfImgThai(i)
        fkMeasureFont i
    NEXT
    FOR n = 1 TO 2
        IF ready(n) <> "" AND ready(n) <> fkgFontFile(n) THEN KILL ready(n)
        IF readyThai(n) <> "" AND readyThai(n) <> fkgThaiFile(n) THEN KILL readyThai(n)
    NEXT
    fkgFontSet = -1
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
    DIM f AS LONG, b AS STRING, i AS LONG, n AS LONG, p AS LONG, em AS LONG, at AS LONG, tag AS STRING, twin AS STRING, head AS LONG, hhea AS LONG
    fkTallFont$ = file
    IF _FILEEXISTS(file) = 0 THEN EXIT FUNCTION
    f = FREEFILE
    OPEN file FOR BINARY ACCESS READ AS #f
    b = SPACE$(LOF(f))
    GET #f, 1, b
    CLOSE #f
    IF LEN(b) < 100 THEN EXIT FUNCTION
    IF LEFT$(b, 4) <> CHR$(0) + CHR$(1) + CHR$(0) + CHR$(0) AND LEFT$(b, 4) <> "true" THEN EXIT FUNCTION
    n = fkWord&(b, 5)
    FOR i = 0 TO n - 1
        p = 13 + i * 16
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
    i = 0
    DO
        i = i + 1
        twin = _DIR$("temp") + "formkit" + HEX$(CLNG(TIMER * 100)) + "-" + HEX$(i) + ".ttf"
    LOOP WHILE _FILEEXISTS(twin)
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
SUB fkOpenFont (file AS STRING, original AS STRING, px AS LONG, font AS LONG, cell AS LONG, img AS LONG)
    cell = px
    font = 0
    IF file <> "" AND file <> "builtin" THEN
        IF file <> original THEN cell = px * 2
        font = _LOADFONT(file, cell)
    END IF
    IF font < 32 THEN font = 16: cell = 16
    img = _NEWIMAGE(px * 4 + 64, cell, 32)
    _FONT font, img
    _PRINTMODE _KEEPBACKGROUND, img
END SUB

' Finds the baseline, the height of capitals, and how far a Thai tone mark has to
' move up to clear a vowel, by looking at letters drawn with the font.
SUB fkMeasureFont (i AS LONG)
    DIM c AS LONG, top AS LONG, bottom AS LONG, high AS LONG, low AS LONG
    FOR c = 0 TO 65535: fkgAdv(i, c) = 0: NEXT
    fkInkRows i, 72, top, bottom
    fkgfBase(i) = bottom + 1
    fkgfCap(i) = bottom + 1 - top
    fkgfLift(i) = 0
    IF fkgfMain(i) < 32 THEN EXIT SUB
    fkInkRows i, &HE48, top, bottom
    fkInkRows i, &HE35, high, low
    IF bottom >= high AND low > high THEN fkgfLift(i) = bottom + 1 - high
    IF fkgfLift(i) > fkgfPx(i) \ 3 THEN fkgfLift(i) = fkgfPx(i) \ 3
END SUB

' The first and last row of pixels that a character draws.
SUB fkInkRows (i AS LONG, c AS LONG, top AS LONG, bottom AS LONG)
    DIM img AS LONG, x AS LONG, y AS LONG, was AS LONG
    img = fkgfImg(i)
    IF c >= &HE00 AND c <= &HE7F AND fkgfImgThai(i) < -1 THEN img = fkgfImgThai(i)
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
    IF c < 32 OR c = 127 THEN EXIT SUB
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
    IF c <= 879 OR (c >= &H200B AND c <= &H200F) OR c = &HFE0F THEN fkIsMark& = -1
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
    n = fkgAdv(font, k)
    IF n = 0 THEN
        img = fkgfImg(font)
        IF k >= &HE00 AND k <= &HE7F AND fkgfImgThai(font) < -1 THEN img = fkgfImgThai(font)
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
        fkgAdv(font, k) = n
    END IF
    fkAdvance& = n - 1
END FUNCTION

' Width of the first bytes of a line of text.
FUNCTION fkSpan& (s AS STRING, font AS LONG, bytes AS LONG)
    DIM p AS LONG, w AS LONG, last AS LONG
    last = bytes
    IF last > LEN(s) THEN last = LEN(s)
    p = 1
    DO WHILE p <= last
        w = w + fkAdvance&(fkChar&(s, p), font)
        p = p + fkgCpLen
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

' Draws a line of text with the middle of its capitals at y.
SUB fkText (x AS LONG, y AS LONG, s AS STRING, font AS LONG, ink AS _UNSIGNED LONG)
    DIM n AS LONG, x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG, dx AS LONG, dy AS LONG
    IF s = "" THEN EXIT SUB
    n = fkStrip&(s, font, ink)
    dx = x - fkgfPx(font) \ 2
    dy = y + (fkgfCap(font) + 1) \ 2 - fkgfBase(font)
    x1 = dx: y1 = dy: x2 = dx + fkgtW(n) - 1: y2 = dy + fkgfCell(font) - 1
    IF x1 < fkgClipX1 THEN x1 = fkgClipX1
    IF y1 < fkgClipY1 THEN y1 = fkgClipY1
    IF x2 > fkgClipX2 THEN x2 = fkgClipX2
    IF y2 > fkgClipY2 THEN y2 = fkgClipY2
    IF x1 > x2 OR y1 > y2 THEN EXIT SUB
    _PUTIMAGE (x1, y1)-(x2, y2), fkgtImg(n), _DEST, (x1 - dx, y1 - dy)-(x2 - dx, y2 - dy)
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
        IF fkgStripN < fkgMaxStrips THEN
            fkgStripN = fkgStripN + 1: best = fkgStripN
        ELSE
            best = 1
            FOR i = 2 TO fkgStripN
                IF fkgtUsed(i) < fkgtUsed(best) THEN best = i
            NEXT
            _FREEIMAGE fkgtImg(best)
        END IF
        fkgtText(best) = s: fkgtHash(best) = h: fkgtFont(best) = font: fkgtInk(best) = ink
        fkDrawStrip best
    END IF
    fkgtUsed(best) = fkgFrame
    fkgStripHint = best
    fkStrip& = best
END FUNCTION

SUB fkDrawStrip (n AS LONG)
    DIM s AS STRING, font AS LONG, p AS LONG, c AS LONG, x AS LONG, w AS LONG, img AS LONG, m AS LONG, was AS LONG
    DIM high AS LONG, shift AS LONG, after AS LONG, dy AS LONG, inThai AS LONG, thai AS LONG, length AS LONG
    s = fkgtText(n): font = fkgtFont(n)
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
    x = m: p = 1
    DO WHILE p <= LEN(s) AND x < w
        c = fkChar&(s, p): length = fkgCpLen
        p = p + length
        IF c > 65535 THEN c = &H25A1
        thai = (c >= &HE00 AND c <= &HE7F AND fkgfThai(font) >= 32)
        IF thai <> inThai THEN
            IF thai THEN _FONT fkgfThai(font), img ELSE _FONT fkgfMain(font), img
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
                    IF high <> 0 OR after = &HE33 THEN dy = fkgfLift(font)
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
            fkGlyph img, c, x, 0
            high = 0: shift = 0
        END IF
        x = x + fkAdvance&(c, font)
    LOOP
END SUB

'-------------------------------------------------------------------------------
' Editing text
'-------------------------------------------------------------------------------

' The cursor of a text box is a number of bytes before it. This is the next place
' it can be: not between a letter and the marks on it.
FUNCTION fkNextPlace& (s AS STRING, p AS LONG)
    DIM q AS LONG, c AS LONG
    q = p
    IF q >= LEN(s) THEN fkNextPlace& = LEN(s): EXIT FUNCTION
    c = fkChar&(s, q + 1)
    q = q + fkgCpLen
    DO WHILE q < LEN(s)
        c = fkChar&(s, q + 1)
        IF fkIsMark&(c) = 0 THEN EXIT DO
        q = q + fkgCpLen
    LOOP
    fkNextPlace& = q
END FUNCTION

FUNCTION fkLastPlace& (s AS STRING, p AS LONG)
    DIM q AS LONG
    q = p
    DO WHILE q > 0
        q = fkCharBefore&(s, q)
        IF fkIsMark&(fkChar&(s, q + 1)) = 0 THEN EXIT DO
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
    DIM i AS LONG
    IF fkgUndoSlot <> fkgS THEN fkgUndoSlot = fkgS: fkgUndoN = 0
    IF fkgUndoN >= 99 THEN
        FOR i = 1 TO 98
            fkgUndo(i) = fkgUndo(i + 1): fkgUndoPos(i) = fkgUndoPos(i + 1)
        NEXT
        fkgUndoN = 98
    END IF
    fkgUndoN = fkgUndoN + 1
    fkgUndo(fkgUndoN) = s: fkgUndoPos(fkgUndoN) = fkgsCaret(fkgS)
    fkgUndoTop = fkgUndoN
END SUB

' Goes one step back (way = -1) or forward again (1) in the kept texts.
SUB fkUndo (s AS STRING, way AS LONG)
    IF fkgUndoSlot <> fkgS THEN EXIT SUB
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
    DIM a AS LONG, b AS LONG, piece AS STRING, room AS LONG, p AS LONG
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
END SUB

' Moves the cursor of a text area with Home, End, Up, Down, PgUp or PgDn.
SUB fkMoveLine (s AS STRING, k AS LONG, w AS LONG)
    DIM ln AS LONG, x AS LONG, part AS STRING
    fkWrap s, fkgBody, w
    ln = fkCaretLine&(fkgsCaret(fkgS))
    part = MID$(s, fkgLineA(ln), fkgLineL(ln))
    x = fkSpan&(part, fkgBody, fkgsCaret(fkgS) - fkgLineA(ln) + 1)
    SELECT CASE k
        CASE 18176: x = 0
        CASE 20224: x = 1000000
        CASE 18432: ln = ln - 1
        CASE 20480: ln = ln + 1
        CASE 18688: ln = ln - fkgHh \ fkU&(23)
        CASE 20736: ln = ln + fkgHh \ fkU&(23)
    END SELECT
    IF ln < 1 THEN ln = 1: x = 0
    IF ln > fkgLineN THEN ln = fkgLineN: x = 1000000
    part = MID$(s, fkgLineA(ln), fkgLineL(ln))
    fkgsCaret(fkgS) = fkgLineA(ln) - 1 + fkAt&(part, fkgBody, x)
    ' the end of a broken line is the start of the next one: stay before it
    IF k = 20224 AND ln < fkgLineN THEN IF fkgLineA(ln) + fkgLineL(ln) = fkgLineA(ln + 1) THEN fkgsCaret(fkgS) = fkLastPlace&(s, fkgsCaret(fkgS))
END SUB

' The box of a text box or number box: edits s and draws it. spare pixels on the
' right are kept free.
SUB fkField (s AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG, spare AS LONG)
    DIM pad AS LONG, room AS LONG, show AS STRING, was AS STRING, at AS LONG, a AS LONG, b AS LONG, cx AS LONG, mask AS LONG, scroll AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, face AS _UNSIGNED LONG
    pad = fkU&(11): room = w - 2 * pad - spare
    mask = fkgCur.password
    was = s
    IF fkgHover <> 0 AND fkgMy >= y AND fkgMx < x + w - spare THEN fkCursor "TEXT"
    fkFixCaret s
    IF fkgActive = fkgS AND fkgPart = 0 THEN
        at = fkgMx - x - pad + fkgsScroll(fkgS)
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
    fkBox x, y, w, h, fkgRound, face, fkEdge~&
    fkRing x, y, w, h, fkgRound
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip x + pad - fkU&(3), y + 2, room + fkU&(6), h - 4
    show = s
    IF mask THEN show = fkDots$(s)
    IF s = "" AND fkgCurHint <> "" THEN fkText x + pad, y + h \ 2, fkFit$(fkgCurHint, fkgBody, room), fkgBody, fkMix~&(fkgcMuted, fkgcFace, .2)
    IF fkgFocused THEN
        a = fkgsAnchor(fkgS): b = fkgsCaret(fkgS)
        IF mask THEN a = fkChars&(LEFT$(s, a)) * 3: b = fkChars&(LEFT$(s, b)) * 3
        cx = fkSpan&(show, fkgBody, b)
        scroll = fkgsScroll(fkgS)
        IF cx - scroll > room - 2 THEN scroll = cx - room + 2
        IF cx < scroll THEN scroll = cx
        IF fkSpan&(show, fkgBody, LEN(show)) <= room THEN scroll = 0
        fkgsScroll(fkgS) = scroll
        IF a <> b THEN
            a = fkSpan&(show, fkgBody, a): b = cx
            IF a > b THEN SWAP a, b
            fkFill x + pad + a - scroll, y + fkU&(6), b - a, h - 2 * fkU&(6), fkMix~&(fkgcFace, fkgcAccent, .3)
        END IF
        fkText x + pad - scroll, y + h \ 2, show, fkgBody, fkInk~&
        fkCaret x + pad + cx - scroll, y + h \ 2
    ELSE
        fkgsScroll(fkgS) = 0
        fkText x + pad, y + h \ 2, fkFit$(show, fkgBody, room), fkgBody, fkInk~&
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
    IF w = fkgWrapW AND font = fkgWrapFont AND fkgLineN > 0 THEN IF s = fkgWrapText THEN EXIT SUB
    fkgWrapW = w: fkgWrapFont = font: fkgWrapText = s
    fkgLineN = 0
    start = 1: p = 1
    DO WHILE p <= LEN(s)
        c = fkChar&(s, p): length = fkgCpLen
        IF c = 10 THEN
            n = p - start
            IF n > 0 THEN IF ASC(s, p - 1) = 13 THEN n = n - 1
            fkAddLine start, n
            start = p + 1: x = 0: good = 0: lastThai = 0
        ELSE
            IF c >= &HE40 AND c <= &HE44 AND lastThai <> 0 THEN good = p: goodX = x
            a = fkAdvance&(c, font)
            IF x + a > w AND p > start AND c <> 32 AND fkIsMark&(c) = 0 THEN
                IF good > start THEN
                    fkAddLine start, good - start
                    start = good: x = x - goodX
                ELSE
                    fkAddLine start, p - start
                    start = p: x = 0
                END IF
                good = 0
            END IF
            x = x + a
            IF c = 32 OR c = 45 THEN good = p + length: goodX = x
            lastThai = (c >= &HE00 AND c <= &HE7F)
        END IF
        p = p + length
    LOOP
    fkAddLine start, LEN(s) - start + 1
END SUB

SUB fkAddLine (start AS LONG, length AS LONG)
    fkgLineN = fkgLineN + 1
    IF fkgLineN > UBOUND(fkgLineA) THEN
        REDIM _PRESERVE fkgLineA(1 TO fkgLineN * 2) AS LONG
        REDIM _PRESERVE fkgLineL(1 TO fkgLineN * 2) AS LONG
    END IF
    fkgLineA(fkgLineN) = start: fkgLineL(fkgLineN) = length
END SUB

' The line of fkWrap that the cursor is on.
FUNCTION fkCaretLine& (caret AS LONG)
    DIM i AS LONG
    FOR i = fkgLineN TO 2 STEP -1
        IF fkgLineA(i) - 1 <= caret THEN EXIT FOR
    NEXT
    IF i < 1 THEN i = 1
    fkCaretLine& = i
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
