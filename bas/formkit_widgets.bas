'===============================================================================
' formkit_widgets ('$IMPORT:'formkit_widgets')
'===============================================================================
' More widgets for formkit: formkit_more has these, and those of formkit_texts and
' formkit_data.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_widgets'
'   Form "Shop", 640, 480
'   DO WHILE FormOpen
'       size = SegmentBar("S|M|L", size)
'       stay$ = DateRangeBox("Stay", stay$)
'   LOOP
'   SYSTEM
'
'   buttons      IconButton ToggleButton SegmentBar ButtonGroup SplitButton
'                DropButton FloatButton ChipBox RatingBox
'   fields       SearchBox PasswordBox TagBox FindComboBox MultiComboBox TimeBox
'                DateRangeBox PinBox FileField DropArea
'   pickers      RangeBar TallSlider KnobBox ColorPicker
'   to see       StatCard Badge AvatarBox AlertBar ProgressRing GaugeBox SparkLine
'                StepBar TimelineBox CrumbBar PageBar SkeletonBox EmptyBox KeyCaps
'   layout       GridOf GridFit FlowRow AlignItems LayoutGap BreakAt RoomWidth
'   containers   CardBox AccordionBox TabStrip SplitBox WizardBox DrawerOpen
'                PopoverOpen FootBox
'   program      CommandBox Notify NoticeButton ToastBox ShortcutBox
'   your own     KeepText KeepNumber SetChanged SetEntered
'
' Names that start with fk are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit'

' the notices kept by Notify, and what CommandBox waits for
DIM SHARED fkgNote(1 TO 50) AS STRING, fkgNoteN AS LONG, fkgNoteNew AS LONG, fkgAskCommand AS LONG
' widgets made of others, and the item of one that was clicked
DIM SHARED fkgGroupId(1 TO 12) AS STRING, fkgGroupState(1 TO 12) AS STRING, fkgGroupStyle(1 TO 12) AS STRING, fkgPick2 AS LONG
' cards and divided boxes that are open
DIM SHARED fkgKeepCard(1 TO 24) AS LONG, fkgKeepTop(1 TO 24) AS LONG, fkgKeepBox(1 TO 24, 1 TO 6) AS LONG

'-------------------------------------------------------------------------------
' Layout
'-------------------------------------------------------------------------------

' Where the widgets of this column go that are narrower than it: "left", "center" or
' "right"; also a row of RowWidths that does not fill it. level is for low ones in a row
' beside a higher one: "foot", as without it, "middle" or "top".
SUB AlignItems (side AS STRING, OPTIONAL level AS STRING = "foot")
    fkgLay.side = 0: fkgLay.level = 0
    IF LCASE$(side) = "center" THEN fkgLay.side = 1
    IF LCASE$(side) = "right" THEN fkgLay.side = 2
    IF LCASE$(level) = "middle" THEN fkgLay.level = 1
    IF LCASE$(level) = "top" THEN fkgLay.level = 2
END SUB

' The space between the widgets of this column or panel, in pixels.
SUB LayoutGap (px AS LONG)
    fkgLay.gap = 1
    IF px > 0 THEN fkgLay.gap = px + 1
END SUB

' A grid: what follows fills cells from left to right, cols in a row, until GridEnd. h is
' the height of a cell; without it every row is as high as what is in it. NextSpan makes
' the next one cover several cells.
'   GridOf 3, 120
'       NextSpan 2, 2: PanelBox "Large": PanelEnd
'       PanelBox "Small": PanelEnd
'       PanelBox "Small": PanelEnd
'   GridEnd
SUB GridOf (cols AS LONG, OPTIONAL h AS LONG = 0)
    DIM i AS LONG
    fkCloseRow
    fkgLay.gridN = fkClamp#(cols, 1, 24)
    fkgLay.gridH = 0
    IF h > 0 THEN fkgLay.gridH = h
    fkgLay.gridI = 0: fkgLay.gridTop = fkgLay.y
    FOR i = 1 TO 32: fkgRowW(i) = 0: NEXT
END SUB

' A grid with as many columns as fit when none is narrower than least pixels: it changes
' with the size of the window.
SUB GridFit (least AS LONG, OPTIONAL h AS LONG = 0)
    DIM n AS LONG
    n = 1
    IF least > 0 THEN n = (fkgLay.w + fkGap&) \ (least + fkGap&)
    GridOf n, h
END SUB

SUB GridEnd
    fkCloseGrid
END SUB

' Widgets side by side, as many as fit in a row, until FlowEnd. Each one is as wide as it
' needs, or as its NextWidth.
SUB FlowRow
    fkCloseRow
    fkgLay.flow = -1: fkgLay.flowX = fkgLay.x: fkgLay.flowH = 0
END SUB

SUB FlowEnd
    fkFlowEnd
END SUB

' Width that the next widget gets when it takes all there is.
FUNCTION RoomWidth&
    RoomWidth& = fkFlowWidth&
END FUNCTION

' Which part of a list of widths the room here is in, to lay a page out for small and large
' windows: SELECT CASE BreakAt("600|900") gives 1 below 600 pixels, 2 below 900 and else 3.
FUNCTION BreakAt& (widths AS STRING)
    DIM i AS LONG, w AS LONG
    w = fkFlowWidth&
    FOR i = 1 TO fkCount&(widths)
        IF w < VAL(fkItem$(widths, i)) THEN EXIT FOR
    NEXT
    BreakAt& = i
END FUNCTION

'-------------------------------------------------------------------------------
' Menus, dialogs, messages
'-------------------------------------------------------------------------------

' Opens the first menu of the MenuBar, for the keyboard: IF FormKey("F10") THEN MenuOpen.
SUB MenuOpen
    fkgMenuAsk = -1
END SUB

'-------------------------------------------------------------------------------
' More buttons
'-------------------------------------------------------------------------------

' Item number index of a list with "|", from 1, or "". Many widgets take and give such lists.
FUNCTION ItemOf$ (list AS STRING, index AS LONG)
    ItemOf$ = fkItem$(list, index)
END FUNCTION

' Number of items in a list with "|".
FUNCTION ItemCount& (list AS STRING)
    ItemCount& = fkCount&(list)
END FUNCTION

' A small button that is only an icon, without a box until the mouse is over it. tip is
' shown when the mouse rests on it.
FUNCTION IconButton% (icon AS STRING, OPTIONAL tip AS STRING = "")
    fkgNextIcon = icon
    IF tip <> "" THEN fkgNextTip = tip
    fkWidget "iconbutton", icon, fkHi&, fkHi&, 2
    fkPaintButton "", 2, 0
    IconButton% = (fkgHit <> 0)
END FUNCTION

' A button that stays down: bold = ToggleButton("Bold", bold). The value is 0 or -1.
FUNCTION ToggleButton& (text AS STRING, value AS LONG)
    DIM now AS LONG, w AS LONG, room AS LONG, key AS STRING
    IF fkgNextIcon <> "" THEN room = fkU&(24)
    w = fkSpan&(text, fkgBody, LEN(text)) + 2 * fkU&(16): key = text
    IF text = "" THEN room = 0: w = fkHi&: key = fkgNextIcon
    IF fkgStyleN > 0 OR fkgNextStyle <> "" THEN w = fkButtonWidth&("togglebutton", text, w, room)
    fkWidget "togglebutton", key, w + room, fkHi&, 2
    now = (value <> 0)
    IF fkgHit THEN now = NOT now: fkgChanged = -1
    IF now THEN room = fkState%("on")
    fkPaintButton text, 0, fkEase!(2, ABS(now), .14)
    ToggleButton& = now
END FUNCTION

' One choice of a few, side by side: size = SegmentBar("S|M|L", size). An item may be
' "icon:Text" or "icon:". The value is from 1, or 0 for none.
FUNCTION SegmentBar& (items AS STRING, value AS LONG)
    DIM now AS LONG, n AS LONG, i AS LONG, x AS LONG, w AS LONG, x1 AS LONG, x2 AS LONG, pad AS LONG, ink AS _UNSIGNED LONG, r AS LONG
    n = fkCount&(items)
    IF n < 1 THEN fkClearNext: EXIT FUNCTION
    FOR i = 1 TO n
        x = fkIconSpan&(fkItem$(items, i)) + 2 * fkU&(14)
        IF x > w THEN w = x
    NEXT
    fkWidget "segmentbar", items, w * n + 2 * fkU&(3), fkHi&, -1
    now = value
    IF now < 0 OR now > n THEN now = 0
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) AND now > 1 THEN now = now - 1
        IF fkTakeKey%(19712, 0) AND now < n THEN now = now + 1
    END IF
    pad = fkU&(3): r = fkgRound - 1
    IF r < 0 THEN r = 0
    IF fkgHover AND fkgPress THEN now = fkClamp#((fkgMx - fkgX - pad) * n \ fkMost&(fkgWw - 2 * pad, 1) + 1, 1, n)
    IF now <> value THEN fkgChanged = -1
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkMix~&(fkgcFace, fkgcInk, .06), fkEdge~&
    IF now > 0 THEN
        x1 = fkgX + pad + (fkgWw - 2 * pad) * (now - 1) \ n: x2 = fkgX + pad + (fkgWw - 2 * pad) * now \ n
        x = fkgX + CLNG(fkEase!(2, x1 - fkgX, .2))
        i = fkState%("on")
        fkRound x, fkgY + pad, x2 - x1, fkgHh - 2 * pad, r, fkShade~&(fkgcAccent)
    END IF
    FOR i = 1 TO n
        x1 = fkgX + pad + (fkgWw - 2 * pad) * (i - 1) \ n: x2 = fkgX + pad + (fkgWw - 2 * pad) * i \ n
        ink = fkInk~&
        IF i = now THEN
            ink = fkgcOnAccent
        ELSEIF fkOver%(x1, fkgY, x2 - x1, fkgHh) THEN
            fkRound x1, fkgY + pad, x2 - x1, fkgHh - 2 * pad, r, fkMix~&(fkgcFace, fkgcInk, .12)
        END IF
        fkIconText fkItem$(items, i), x1, x2 - x1, fkgY + fkgHh \ 2, fkgBody, ink
    NEXT
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkgHit = 0
    SegmentBar& = now
END FUNCTION

' Buttons joined to one: SELECT CASE ButtonGroup("cut:Cut|copy:Copy|paste:"). It gives the
' text of the one that was clicked, or the name of its icon when it has no text. With the
' keyboard the arrows go from one to the next.
FUNCTION ButtonGroup$ (items AS STRING)
    DIM n AS LONG, i AS LONG, x AS LONG, w AS LONG, total AS LONG, hot AS LONG, pick AS LONG, one AS STRING, p AS LONG
    n = fkCount&(items)
    IF n < 1 THEN fkClearNext: EXIT FUNCTION
    FOR i = 1 TO n: total = total + fkIconSpan&(fkItem$(items, i)) + 2 * fkU&(13): NEXT
    fkWidget "buttongroup", items, total, fkHi&, 2
    IF fkgsCaret(fkgS) < 1 THEN fkgsCaret(fkgS) = 1
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) AND fkgsCaret(fkgS) > 1 THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) - 1
        IF fkTakeKey%(19712, 0) AND fkgsCaret(fkgS) < n THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) + 1
    END IF
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    x = fkgX
    FOR i = 1 TO n
        one = fkItem$(items, i)
        w = fkIconSpan&(one) + 2 * fkU&(13) + (fkgWw - total) * i \ n - (fkgWw - total) * (i - 1) \ n
        hot = fkOver%(x, fkgY, w, fkgHh)
        IF hot AND fkgPress THEN fkgGrab = i: fkgsCaret(fkgS) = i
        IF hot THEN fkRound x + 2, fkgY + 2, w - 4, fkgHh - 4, fkgRound - 1, fkMix~&(fkgcFace, fkgcInk, .07 + .08 * ABS(fkgDown <> 0 AND fkgActive = fkgS))
        IF fkgHit <> 0 THEN
            IF fkgRelease THEN
                IF hot AND fkgGrab = i THEN pick = i
            ELSEIF fkgsCaret(fkgS) = i THEN
                pick = i
            END IF
        END IF
        fkIconText one, x, w, fkgY + fkgHh \ 2, fkgBody, fkInk~&
        IF fkgFocused <> 0 AND fkgByKey <> 0 AND fkgsCaret(fkgS) = i THEN fkOutline x + 2, fkgY + 2, w - 4, fkgHh - 4, fkgRound - 1, fkgcAccent, 2
        x = x + w
        IF i < n THEN fkFill x, fkgY + 1, 1, fkgHh - 2, fkgcLine
    NEXT
    IF pick THEN
        one = fkItem$(items, pick): p = INSTR(one, ":")
        IF p THEN IF p < LEN(one) THEN one = MID$(one, p + 1) ELSE one = LEFT$(one, p - 1)
        ButtonGroup$ = one
    END IF
END FUNCTION

' A button with a small one beside it that opens a menu. It gives its own text when it is
' clicked, else the item that was chosen, or "":
'   SELECT CASE SplitButton("Save", "Save as...|Save all")
FUNCTION SplitButton$ (text AS STRING, items AS STRING)
    SplitButton$ = fkDropButton$("splitbutton", text, items)
END FUNCTION

' A button that opens a menu, and gives the item that was chosen: DropButton("Export", "PDF|Excel").
FUNCTION DropButton$ (text AS STRING, items AS STRING)
    DropButton$ = fkDropButton$("dropbutton", text, items)
END FUNCTION

FUNCTION fkDropButton$ (kind AS STRING, text AS STRING, items AS STRING)
    DIM w AS LONG, side AS LONG, both AS LONG, opens AS LONG, wide AS LONG, cx AS LONG, result AS STRING
    both = (kind = "splitbutton"): side = fkU&(28)
    w = fkSpan&(text, fkgBody, LEN(text)) + fkU&(28) + side
    IF fkgNextIcon <> "" THEN w = w + fkU&(24)
    fkWidget kind, text, w, fkHi&, 2
    IF fkgPickSlot = fkgS THEN result = fkMenuPick$(items): fkgPickSlot = 0
    IF fkgHit THEN opens = -1: IF both THEN IF fkgRelease = 0 OR fkgMx < fkgX + fkgWw - side THEN opens = 0: result = text
    IF fkgFocused AND fkgPopup = 0 THEN IF fkTakeKey%(20480, 0) THEN opens = -1
    IF opens <> 0 AND items <> "" THEN
        wide = fkMenuWidth&(items)
        IF wide < fkgWw THEN wide = fkgWw
        fkOpenPopup 2, items, fkgX, fkgY + fkgHh + fkU&(3), wide, 0
        IF fkgRelease = 0 THEN fkgPopHot = 1
    END IF
    ' the text stands in the middle of what the arrow leaves
    w = fkgWw - side + fkU&(8)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkShade~&(fkgcFace), fkEdge~&
    fkIconWord fkgCurIcon, text, fkgX, w, fkgY + fkgHh \ 2, fkgBody, fkInk~&
    cx = fkgX + fkgWw - side \ 2 - 1
    IF both THEN fkFill fkgX + fkgWw - side, fkgY + fkU&(7), 1, fkgHh - 2 * fkU&(7), fkgcLine
    fkStroke cx - fkU&(4), fkgY + fkgHh \ 2 - fkU&(2), cx, fkgY + fkgHh \ 2 + fkU&(2), fkgPx / 18, fkInk~&
    fkStroke cx, fkgY + fkgHh \ 2 + fkU&(2), cx + fkU&(4), fkgY + fkgHh \ 2 - fkU&(2), fkgPx / 18, fkInk~&
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkDropButton$ = result
END FUNCTION

' A round button that floats over a corner of the window: "right" or "left" below, "top right",
' "top left", or where NextAt says. Call it after the widgets that it lies over.
FUNCTION FloatButton% (icon AS STRING, OPTIONAL corner AS STRING = "right", OPTIONAL text AS STRING = "")
    DIM w AS LONG, h AS LONG, x AS LONG, y AS LONG, pad AS LONG, r AS LONG
    h = fkU&(48): w = h: pad = fkU&(20)
    IF text <> "" THEN w = fkSpan&(text, fkgBold, LEN(text)) + fkU&(64)
    IF fkgNext.at = 0 THEN
        x = fkgW - w - pad: y = fkgH - fkgFoot - h - pad
        IF INSTR(LCASE$(corner), "left") THEN x = fkgDockX + pad
        IF INSTR(LCASE$(corner), "top") THEN y = fkgDock + pad
        NextAt x, y
    END IF
    fkgNextIcon = icon
    fkgOverMine = -1
    fkWidget "floatbutton", icon + text, w, h, 2
    fkgOverMine = 0
    fkShield fkgX, fkgY, fkgWw, fkgHh
    r = fkgHh \ 2
    IF fkgShadow = 0 THEN fkShadowBox fkgX, fkgY, fkgWw, fkgHh, r, fkU&(7)
    IF fkgFilled THEN fkgcAccent = fkgcFace: IF fkgcInk = fkgtColor(3) THEN fkTint
    fkSkin fkgX, fkgY, fkgWw, fkgHh, r, fkShade~&(fkgcAccent), 0
    IF text = "" THEN
        fkIconAt fkgCurIcon, fkgX + (fkgWw - fkU&(22)) \ 2, fkgY + r, fkU&(22), fkgcOnAccent
    ELSE
        fkIconAt fkgCurIcon, fkgX + fkU&(17), fkgY + r, fkU&(20), fkgcOnAccent
        fkText fkgX + fkU&(45), fkgY + r, text, fkgBold, fkgcOnAccent
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, r
    FloatButton% = (fkgHit <> 0)
END FUNCTION

' Small labels that can be taken away one by one: chips$ = ChipBox("red|green|blue"). The
' value is the list that is left. With NextReadOnly they only stand there. With the keyboard
' the arrows go from one to the next and Del takes it away.
FUNCTION ChipBox$ (chips AS STRING)
    DIM now AS STRING, n AS LONG, x AS LONG, y AS LONG, gone AS LONG, w AS LONG
    fkTheme
    w = fkFlowWidth&: n = fkCount&(chips)
    fkgCur = fkgNext
    IF fkgNextId = "" THEN fkgNextId = "chipbox"
    fkChips chips, 0, 0, w, x, y, 0, gone
    fkWidget "chipbox", "", 0, y + fkU&(28), -1
    IF n = 0 THEN fkText fkgX, fkgY + fkgHh \ 2, fkgCurHint, fkgSmall, fkgcMuted: EXIT FUNCTION
    IF fkgsCaret(fkgS) < 1 THEN fkgsCaret(fkgS) = 1
    IF fkgsCaret(fkgS) > n THEN fkgsCaret(fkgS) = n
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) AND fkgsCaret(fkgS) > 1 THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) - 1
        IF fkTakeKey%(19712, 0) AND fkgsCaret(fkgS) < n THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) + 1
        IF fkTakeKey%(21248, 0) OR fkTakeKey%(8, 0) THEN IF fkgCur.readOnly = 0 THEN gone = fkgsCaret(fkgS)
    END IF
    now = chips
    n = 0
    IF fkgFocused <> 0 AND fkgByKey <> 0 THEN n = fkgsCaret(fkgS)
    fkgPick2 = gone
    fkChips chips, fkgX, fkgY, fkgWw, x, y, -1, n
    IF fkgPick2 THEN now = fkWithout$(chips, fkgPick2): fkgChanged = -1: fkgGone = fkgPick2
    ChipBox$ = now
END FUNCTION

' Lays chips out from (x0, y0) in rows of w pixels; ends says where the last one ends, down
' how much lower the last row is. Draws them when show is not 0, lit is the one with the
' keyboard; fkgPick2 is the one whose cross was clicked.
SUB fkChips (chips AS STRING, x0 AS LONG, y0 AS LONG, w AS LONG, ends AS LONG, down AS LONG, show AS LONG, lit AS LONG)
    DIM i AS LONG, one AS STRING, cw AS LONG, h AS LONG, cross AS LONG, x AS LONG, y AS LONG, hot AS LONG
    h = fkU&(26): x = 0: y = 0
    IF fkgCur.readOnly = 0 THEN cross = fkU&(18)
    FOR i = 1 TO fkCount&(chips)
        one = fkFit$(fkItem$(chips, i), fkgBody, w - cross - 2 * fkU&(11))
        cw = fkSpan&(one, fkgBody, LEN(one)) + 2 * fkU&(11) + cross
        IF x > 0 AND x + cw > w THEN x = 0: y = y + h + fkU&(6)
        IF show THEN
            fkSkin x0 + x, y0 + y, cw, h, h \ 2, fkShade~&(fkgcSoft), fkThin~&(fkgcLine, 0)
            IF lit = i THEN fkOutline x0 + x, y0 + y, cw, h, h \ 2, fkgcAccent, 2
            fkText x0 + x + fkU&(11), y0 + y + h \ 2, one, fkgBody, fkInk~&
            IF cross THEN
                hot = fkOver%(x0 + x + cw - cross - fkU&(6), y0 + y, cross + fkU&(6), h)
                IF hot THEN fkRound x0 + x + cw - cross - fkU&(3), y0 + y + (h - cross) \ 2, cross, cross, cross \ 2, fkMix~&(fkgcSoft, fkgcInk, .16)
                fkIconAt "close", x0 + x + cw - cross - fkU&(3) + (cross - fkU&(12)) \ 2, y0 + y + h \ 2, fkU&(12), fkMix~&(fkInk~&, fkgcSoft, .3)
                IF hot AND fkgPress THEN fkgPick2 = i
            END IF
        END IF
        x = x + cw + fkU&(6)
    NEXT
    ends = x: down = y
END SUB

'-------------------------------------------------------------------------------
' Small things that show something
'-------------------------------------------------------------------------------

' A small label in a colour: state is "error", "warning", "ok", "info" or "" for grey.
SUB Badge (text AS STRING, OPTIONAL state AS STRING = "")
    DIM ink AS _UNSIGNED LONG
    fkPlain "badge", fkSpan&(text, fkgSmall, LEN(text)) + 2 * fkU&(9), fkU&(22)
    ink = fkStateInk~&(state)
    IF fkgFilled THEN
        fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgHh \ 2, fkgcFace, fkgcLine * ABS(fkgSolid)
        ink = fkgcInk
    ELSE
        fkRound fkgX, fkgY, fkgWw, fkgHh, fkgHh \ 2, fkMix~&(fkgtColor(2), ink, .17)
        ink = fkMix~&(ink, fkgtColor(3), .15)
    END IF
    fkTextIn text, fkgX, fkgWw, fkgY + fkgHh \ 2, fkgSmall, ink, 1
END SUB

' A number or a word on the corner of the widget just drawn; "" is only a dot. Nothing is
' drawn for "0".
'   IF IconButton("mail") THEN ...
'   BadgeOn "3"
SUB BadgeOn (text AS STRING, OPTIONAL state AS STRING = "error")
    DIM w AS LONG, h AS LONG, x AS LONG, y AS LONG, ink AS _UNSIGNED LONG
    IF text = "0" THEN EXIT SUB
    ink = fkStateInk~&(state)
    h = fkU&(17): w = fkSpan&(text, fkgSmall, LEN(text)) + fkU&(9)
    IF w < h THEN w = h
    IF text = "" THEN h = fkU&(10): w = h
    x = fkgLay.lastX + fkgLay.lastW - w \ 2 - fkU&(3): y = fkgLay.lastY - h \ 2 + fkU&(4)
    fkRound x - 1, y - 1, w + 2, h + 2, h \ 2 + 1, fkgtColor(2)
    fkRound x, y, w, h, h \ 2, ink
    fkTextIn text, x, w, y + h \ 2, fkgSmall, fkOnInk~&(ink), 1
END SUB

' A round picture of a person: image, or without one the first letters of the name. size is
' in pixels.
SUB AvatarBox (person AS STRING, OPTIONAL image AS LONG = 0, OPTIONAL size AS LONG = 0)
    DIM d AS LONG, i AS LONG, h AS LONG, t AS STRING, font AS LONG, img AS LONG, key AS STRING, ink AS _UNSIGNED LONG, made AS LONG
    d = size
    IF d < 1 THEN d = fkU&(40)
    IF d > 400 THEN d = 400
    fkPlain "avatarbox", d, d
    fkgHh = d: fkgWw = d
    IF image < -1 THEN
        key = "avatar" + STR$(image) + STR$(d) + fkGlance$(image)
        img = fkMade&(key, d, d, made)
        IF made THEN fkRoundPicture image, img, d
        fkPicture img, 0, d, d, d, d
        EXIT SUB
    END IF
    FOR i = 1 TO LEN(person): h = (h * 7 + ASC(person, i)) MOD 9973: NEXT
    ink = fkSeries~&(h MOD 7 + 1)
    IF fkgFilled THEN ink = fkgcFace
    fkDisc fkgX + d / 2, fkgY + d / 2, d / 2, ink
    t = fkFirstLetters$(person)
    font = fkgBody
    IF d >= fkU&(56) THEN font = fkgTitle
    IF d < fkU&(30) THEN font = fkgSmall
    fkTextIn t, fkgX, d, fkgY + d \ 2, font, fkOnInk~&(ink), 1
END SUB

' A number that matters, in a box: a title, the value, how it changed ("+12%" is green, "-3%"
' red), an icon, and values with "|" for a small line below.
SUB StatCard (title AS STRING, value AS STRING, OPTIONAL change AS STRING = "", OPTIONAL icon AS STRING = "", OPTIONAL values AS STRING = "")
    DIM pad AS LONG, w AS LONG, ink AS _UNSIGNED LONG, h AS LONG, b AS LONG, font AS LONG
    h = fkU&(92)
    IF values <> "" THEN h = fkU&(128)
    fkPlain "statcard", 0, h
    pad = fkPad&(fkgPadN)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound + fkU&(3), fkgcFace, fkgcLine
    w = fkgWw - 2 * pad
    IF icon <> "" THEN
        b = fkU&(34)
        fkRound fkgX + fkgWw - pad - b, fkgY + pad, b, b, fkU&(8), fkgcSoft
        fkIcon icon, fkgX + fkgWw - pad - b + (b - fkU&(16)) \ 2, fkgY + pad + b \ 2, 0, fkgcAccent
        w = w - b - fkU&(8)
    END IF
    fkText fkgX + pad, fkgY + pad + fkU&(4), fkFit$(title, fkgSmall, w), fkgSmall, fkgcMuted
    font = fkgTitle
    IF fkSpan&(value, font, LEN(value)) > w THEN font = fkgBold
    fkText fkgX + pad, fkgY + pad + fkU&(30), fkFit$(value, font, w), font, fkgcInk
    IF change <> "" THEN
        ink = fkgcMuted
        IF LEFT$(change, 1) = "+" THEN ink = fkgcGood
        IF LEFT$(change, 1) = "-" THEN ink = fkgcBad
        fkText fkgX + pad, fkgY + pad + fkU&(56), fkFit$(change, fkgSmall, fkgWw - 2 * pad), fkgSmall, ink
    END IF
    IF values <> "" THEN fkSpark values, "area", fkgX + pad, fkgY + fkgHh - pad - fkU&(26), fkgWw - 2 * pad, fkU&(28), fkgcAccent
END SUB

' A message that stays in the page: state is "info", "ok", "warning" or "error".
SUB AlertBar (state AS STRING, text AS STRING)
    DIM w AS LONG
    fkAlertPlace text, w
    fkPlain "alertbar", 0, fkgLineN * fkU&(23) + fkU&(20)
    fkAlertDraw state, text, w
END SUB

' The same with a cross that takes it away: warn = AlertBox("warning", "The disk is full", warn)
' shows it while warn is not 0.
FUNCTION AlertBox& (state AS STRING, text AS STRING, shown AS LONG)
    DIM w AS LONG, b AS LONG, hot AS LONG, x AS LONG, y AS LONG
    IF shown = 0 THEN fkClearNext: EXIT FUNCTION
    fkAlertPlace text, w
    fkWidget "alertbox", text, 0, fkgLineN * fkU&(23) + fkU&(20), -1
    fkAlertDraw state, text, w
    b = fkU&(24): x = fkgX + fkgWw - b - fkU&(9): y = fkgY + (fkgHh - b) \ 2
    hot = fkOver%(x, y, b, b)
    IF hot THEN fkRound x, y, b, b, fkU&(5), fkMix~&(fkgcInk AND &HFFFFFF~&, fkgcInk, .1)
    fkIconAt "close", x + (b - fkU&(14)) \ 2, y + b \ 2, fkU&(14), fkInk~&
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    AlertBox& = -1
    IF hot AND fkgPress THEN fkgHit = -1
    IF fkgFocused THEN IF fkTakeKey%(13, 0) OR fkTakeKey%(32, 0) OR fkTakeKey%(27, 0) OR fkTakeKey%(21248, 0) THEN fkgHit = -1
    IF fkgHit THEN AlertBox& = 0: fkgChanged = -1: FormFade
END FUNCTION

SUB fkAlertPlace (text AS STRING, w AS LONG)
    w = fkFlowWidth& - fkU&(46) - fkU&(38)
    IF w < fkU&(40) THEN w = fkU&(40)
    fkWrap text, fkgPlainFont, w
END SUB

SUB fkAlertDraw (state AS STRING, text AS STRING, w AS LONG)
    DIM ink AS _UNSIGNED LONG, i AS LONG, mark AS STRING, face AS _UNSIGNED LONG
    ink = fkStateInk~&(state): mark = LCASE$(state)
    IF mark <> "ok" AND mark <> "warning" AND mark <> "error" THEN mark = "info": ink = fkgcAccent
    IF fkgCurIcon <> "" THEN mark = fkgCurIcon
    face = fkMix~&(fkgcFace, ink, .1)
    IF fkgFilled THEN face = fkgcFace
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, face, fkMix~&(fkgcFace, ink, .45)
    fkFill fkgX, fkgY + fkgRound, fkU&(3), fkgHh - 2 * fkgRound, ink
    fkIconAt mark, fkgX + fkU&(14), fkgY + fkU&(10) + fkU&(12), fkU&(18), ink
    fkWrap text, fkgPlainFont, w
    FOR i = 1 TO fkgLineN
        fkText fkgX + fkU&(42), fkgY + fkU&(10) + (i - 1) * fkU&(23) + fkU&(12), MID$(text, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i)), fkgPlainFont, fkInk~&
    NEXT
END SUB

' Grey bars where text will be, while it is loaded. NextHeight makes one block of it.
SUB SkeletonBox (OPTIONAL lines AS LONG = 3)
    DIM i AS LONG, n AS LONG, w AS LONG, ink AS _UNSIGNED LONG, block AS LONG
    n = fkClamp#(lines, 1, 40): block = fkgNext.h
    fkPlain "skeletonbox", 0, n * fkU&(22)
    ink = fkMix~&(fkMix~&(fkgcFace, fkgcMuted, .16), fkMix~&(fkgcFace, fkgcMuted, .32), PulseOf#(1.4))
    IF block > 0 THEN fkRound fkgX, fkgY, fkgWw, fkgHh, fkgRound, ink: EXIT SUB
    FOR i = 1 TO n
        w = fkgWw
        IF i = n AND n > 1 THEN w = w * .6
        fkRound fkgX, fkgY + (i - 1) * fkU&(22) + fkU&(4), w, fkU&(13), fkU&(4), ink
    NEXT
END SUB

' What a page shows when there is nothing in it: an icon, a title, a line of help and a
' button, whose click it gives as -1.
FUNCTION EmptyBox% (icon AS STRING, title AS STRING, OPTIONAL text AS STRING = "", OPTIONAL button AS STRING = "")
    DIM y AS LONG, h AS LONG, b AS LONG, i AS LONG, w AS LONG, part AS STRING, g AS fkGroupType
    h = fkU&(130)
    IF text <> "" THEN h = h + fkU&(24)
    IF button <> "" THEN h = h + fkU&(48)
    fkGroup g, "emptybox", title, 0, h
    y = g.y + (g.h - h) \ 2 + fkU&(8): b = fkU&(60)
    fkDisc g.x + g.w / 2, y + b / 2, b / 2, fkMix~&(fkgcFace, fkgcMuted, .16)
    fkIconAt icon, g.x + (g.w - fkU&(28)) \ 2, y + b \ 2, fkU&(28), fkgcMuted
    y = y + b + fkU&(24)
    fkTextIn title, g.x, g.w, y, fkgBold, fkInk~&, 1
    IF text <> "" THEN
        w = g.w - fkU&(20)
        IF w > fkU&(420) THEN w = fkU&(420)
        fkWrap text, fkgPlainFont, w
        FOR i = 1 TO fkgLineN
            y = y + fkU&(23): part = MID$(text, fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i))
            fkTextIn part, g.x, g.w, y, fkgPlainFont, fkgcMuted, 1
        NEXT
    END IF
    IF button <> "" THEN
        w = fkSpan&(button, fkgPlainFont, LEN(button)) + 2 * fkU&(18)
        fkChild g, "button", g.x + (g.w - w) \ 2, y + fkU&(22), w, 0
        EmptyBox% = PrimaryButton%(button)
    END IF
    fkGroupEnd g
END FUNCTION

' Keys drawn as keys: KeyCaps "Ctrl+S".
SUB KeyCaps (keys AS STRING)
    DIM w AS LONG
    w = fkKeyCaps&(keys, 0, 0, 0)
    fkPlain "keycaps", w, fkU&(26)
    w = fkKeyCaps&(keys, fkgX, fkgY + fkgHh \ 2, -1)
END SUB

' Draws them from x with their middle at y, and gives their width.
FUNCTION fkKeyCaps& (keys AS STRING, x AS LONG, y AS LONG, show AS LONG)
    DIM rest AS STRING, one AS STRING, p AS LONG, w AS LONG, at AS LONG, h AS LONG
    rest = keys: h = fkU&(22): at = x
    DO WHILE rest <> ""
        p = INSTR(2, rest, "+")
        IF p = 0 OR p = LEN(rest) THEN p = LEN(rest) + 1
        one = LEFT$(rest, p - 1): rest = MID$(rest, p + 1)
        w = fkSpan&(one, fkgSmall, LEN(one)) + fkU&(12)
        IF w < h THEN w = h
        IF show THEN
            fkRound at, y - h \ 2 + 1, w, h, fkU&(4), fkgcLine
            fkBox at, y - h \ 2, w, h - fkU&(2), fkU&(4), fkgcFace, fkgcLine
            fkTextIn one, at, w, y - fkU&(1), fkgSmall, fkgcInk, 1
        END IF
        at = at + w + fkU&(4)
    LOOP
    fkKeyCaps& = at - x - fkU&(4)
END FUNCTION

' A ring filled from 0 to 1 with the percentage, or text, in it. -1 turns, when nobody
' knows how long. size is in pixels.
SUB ProgressRing (part AS DOUBLE, OPTIONAL text AS STRING = "", OPTIONAL size AS LONG = 0)
    DIM d AS LONG, v AS SINGLE, show AS STRING, cx AS SINGLE, cy AS SINGLE, r AS SINGLE, thick AS SINGLE, id AS STRING, font AS LONG
    d = size: id = fkgNextId
    IF d < 1 THEN d = fkU&(72)
    fkPlain "progressring", d, d
    cx = fkgX + fkgWw / 2: cy = fkgY + fkgHh / 2: r = d / 2 - 1: thick = fkClamp#(d * .11, 3, 24)
    fkArc cx, cy, r, 0, 360, thick, fkMix~&(fkgcLine, fkgcFace, .25)
    IF part < 0 THEN
        fkgBusyAt = fkgNow
        v = fkgNow * 280 - INT(fkgNow * 280 / 360) * 360
        fkArc cx, cy, r, v, v + 90, thick, fkgcAccent
        show = text
    ELSE
        fkgS = fkSlot&(fkgScope + "progressring:" + id): fkgIsNew = fkgFresh
        v = fkEase!(2, fkClamp#(part, 0, 1), .3): fkgS = 0
        IF v > 0 THEN fkArc cx, cy, r, 0, 360 * v, thick, fkgcAccent
        show = text
        IF show = "" THEN show = LTRIM$(STR$(CLNG(fkClamp#(part, 0, 1) * 100))) + "%"
    END IF
    font = fkgBold
    IF d < fkU&(60) THEN font = fkgSmall
    fkTextIn show, CLNG(cx - d / 2), d, CLNG(cy), font, fkInk~&, 1
END SUB

' A dial that shows a value. zones colours its edge up to each number:
' "60=good|80=warn|100=bad". unit is written behind the value.
SUB GaugeBox (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL zones AS STRING = "", OPTIONAL unit AS STRING = "")
    DIM cx AS SINGLE, cy AS SINGLE, r AS SINGLE, part AS SINGLE, i AS LONG, one AS STRING, p AS LONG, a AS SINGLE, b AS SINGLE, ink AS _UNSIGNED LONG
    DIM id AS STRING, thick AS SINGLE, show AS STRING, span AS DOUBLE, k AS _UNSIGNED LONG
    id = fkgNextId + text
    fkPlain "gaugebox", 0, fkU&(150)
    span = high - low
    IF span <= 0 THEN EXIT SUB
    r = (fkgHh - fkU&(6)) * .56
    IF r > fkgWw / 2 - 2 THEN r = fkgWw / 2 - 2
    IF r < 12 THEN EXIT SUB
    cx = fkgX + fkgWw / 2: cy = fkgY + r + 3: thick = r * .17
    fkgS = fkSlot&(fkgScope + "gaugebox:" + id): fkgIsNew = fkgFresh
    part = fkEase!(2, (fkClamp#(value, low, high) - low) / span, .4): fkgS = 0
    ink = fkgcAccent: a = 0
    FOR i = 1 TO fkCount&(zones)
        one = fkItem$(zones, i): p = INSTR(one, "=")
        IF p > 1 THEN
            b = (fkClamp#(VAL(LEFT$(one, p - 1)), low, high) - low) / span
            k = fkParse~&(MID$(one, p + 1))
            IF b > a THEN fkArc cx, cy, r, -120 + 240 * a, -120 + 240 * b, r * .045 + 1, k
            IF value > low + a * span OR i = 1 THEN ink = k
            a = b
        END IF
    NEXT
    r = r * .92 - 1
    fkArc cx, cy, r, -120, 120, thick, fkMix~&(fkgcLine, fkgcFace, .25)
    IF part > 0 THEN fkArc cx, cy, r, -120, -120 + 240 * part, thick, ink
    show = fkNumber$(value, 1) + unit
    fkTextIn show, CLNG(cx - r), 2 * r, CLNG(cy - r * .02), fkgTitle, fkInk~&, 1
    fkTextIn fkFit$(text, fkgSmall, 1.5 * r), CLNG(cx - r), 2 * r, CLNG(cy + r * .38), fkgSmall, fkgcMuted, 1
    show = fkNumber$(low, 1)
    fkText CLNG(cx - r * .8) - fkSpan&(show, fkgSmall, LEN(show)) \ 2, CLNG(cy + r * .72), show, fkgSmall, fkgcMuted
    show = fkNumber$(high, 1)
    fkText CLNG(cx + r * .8) - fkSpan&(show, fkgSmall, LEN(show)) \ 2, CLNG(cy + r * .72), show, fkgSmall, fkgcMuted
END SUB

' A tiny chart in a line of text: values with "|", kind "line", "area" or "bar".
SUB SparkLine (values AS STRING, OPTIONAL kind AS STRING = "line")
    fkPlain "sparkline", fkU&(120), fkU&(30)
    fkSpark values, LCASE$(kind), fkgX, fkgY + 2, fkgWw, fkgHh - 4, fkgcAccent
END SUB

SUB fkSpark (values AS STRING, kind AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG, ink AS _UNSIGNED LONG)
    DIM n AS LONG, i AS LONG, k AS LONG, low AS DOUBLE, high AS DOUBLE, v AS DOUBLE, lastX AS SINGLE, lastY AS SINGLE, xv AS SINGLE, yv AS SINGLE, py AS LONG, bw AS LONG
    REDIM part(1 TO 1) AS STRING
    fkSplit values, part(), n
    IF n < 1 OR w < 4 OR h < 4 OR n > 4000 THEN EXIT SUB
    IF y > fkgClipY2 OR y + h < fkgClipY1 OR fkgMute <> 0 THEN EXIT SUB
    low = VAL(part(1)): high = low
    FOR i = 2 TO n
        v = VAL(part(i))
        IF v < low THEN low = v
        IF v > high THEN high = v
    NEXT
    IF kind = "bar" AND low > 0 THEN low = 0
    IF high = low THEN high = low + 1
    FOR i = 1 TO n
        yv = y + h - 2 - (VAL(part(i)) - low) / (high - low) * (h - 4)
        IF kind = "bar" THEN
            bw = w \ n
            IF bw > 2 THEN bw = bw - 1
            IF bw < 1 THEN bw = 1
            fkFill x + (i - 1) * w \ n, CLNG(yv), bw, y + h - CLNG(yv), ink
        ELSE
            xv = x + 2
            IF n > 1 THEN xv = x + 2 + (i - 1) * (w - 5) / (n - 1)
            IF i > 1 AND kind = "area" THEN
                FOR k = CLNG(lastX) TO CLNG(xv) - 1
                    py = CLNG(lastY + (yv - lastY) * (k - lastX) / (xv - lastX))
                    fkFill k, py, 1, y + h - py, fkThin~&(ink, .18)
                NEXT
            END IF
            IF i > 1 THEN fkStroke lastX, lastY, xv, yv, fkgPx / 15, ink
            lastX = xv: lastY = yv
        END IF
    NEXT
    IF kind <> "bar" THEN fkDisc lastX, lastY, fkgPx / 7, ink
END SUB

' What happened, one below the other: items is "when=what=more" with "|" between them, and
' now is the number of the one that is going on.
'   TimelineBox "09:00=Order placed|10:30=Packed=by Ann|=Sent", 2
SUB TimelineBox (items AS STRING, OPTIONAL now AS LONG = 0)
    DIM i AS LONG, n AS LONG, y AS LONG, rh AS LONG, p AS LONG, times AS STRING, title AS STRING, more AS STRING, left AS LONG, h AS LONG, ink AS _UNSIGNED LONG, x AS LONG
    n = fkCount&(items)
    FOR i = 1 TO n
        fkThree fkItem$(items, i), times, title, more
        p = fkSpan&(times, fkgSmall, LEN(times))
        IF p > left THEN left = p
        h = h + fkU&(34)
        IF more <> "" THEN h = h + fkU&(19)
    NEXT
    IF left > 0 THEN left = left + fkU&(10)
    fkPlain "timelinebox", 0, h
    y = fkgY: x = fkgX + left + fkU&(6)
    FOR i = 1 TO n
        fkThree fkItem$(items, i), times, title, more
        rh = fkU&(34)
        IF more <> "" THEN rh = rh + fkU&(19)
        ink = fkgcAccent
        IF now > 0 AND i > now THEN ink = fkMix~&(fkgcLine, fkgcMuted, .3)
        IF i < n THEN fkFill x, y + fkU&(18), 2, rh - fkU&(8), fkMix~&(fkgcLine, ink, .5 * ABS(now = 0 OR i < now))
        IF i = now THEN fkDisc x + 1, y + fkU&(11), fkU&(9), fkThin~&(ink, .25)
        fkDisc x + 1, y + fkU&(11), fkU&(5), ink
        fkText fkgX + left - fkU&(10) - fkSpan&(times, fkgSmall, LEN(times)), y + fkU&(11), times, fkgSmall, fkgcMuted
        p = fkgPlainFont
        IF i = now THEN p = fkgBold
        fkText x + fkU&(18), y + fkU&(11), fkFit$(title, p, fkgX + fkgWw - x - fkU&(18)), p, fkInk~&
        IF more <> "" THEN fkText x + fkU&(18), y + fkU&(31), fkFit$(more, fkgSmall, fkgX + fkgWw - x - fkU&(18)), fkgSmall, fkgcMuted
        y = y + rh
    NEXT
END SUB

' The three parts of "a=b=c"; with one or two the first is empty or the third is.
SUB fkThree (item AS STRING, a AS STRING, b AS STRING, c AS STRING)
    DIM p AS LONG, q AS LONG
    a = "": c = ""
    p = INSTR(item, "=")
    IF p = 0 THEN b = item: EXIT SUB
    a = LEFT$(item, p - 1): b = MID$(item, p + 1)
    q = INSTR(b, "=")
    IF q THEN c = MID$(b, q + 1): b = LEFT$(b, q - 1)
END SUB

' The steps of a task and the one it is at: n = StepBar("Cart|Address|Pay", n). A click on a
' step that is done, or the left arrow, goes back to it.
FUNCTION StepBar& (names AS STRING, value AS LONG)
    DIM n AS LONG, i AS LONG, now AS LONG, cw AS LONG, cx AS LONG, cy AS LONG, r AS LONG, ink AS _UNSIGNED LONG, one AS STRING, hot AS LONG, narrow AS LONG
    n = fkCount&(names)
    IF n < 1 THEN fkClearNext: EXIT FUNCTION
    fkWidget "stepbar", names, 0, fkU&(60), -1
    now = fkClamp#(value, 1, n + 1)
    IF fkgFocused THEN IF fkTakeKey%(19200, 0) AND now > 1 THEN now = now - 1: fkgChanged = -1
    cw = fkgWw \ n: r = fkU&(14): cy = fkgY + r + fkU&(2)
    FOR i = 1 TO n
        IF fkSpan&(fkItem$(names, i), fkgSmall, LEN(fkItem$(names, i))) > cw - 4 THEN narrow = -1
        IF fkOver%(fkgX + (i - 1) * cw, fkgY, cw, fkgHh) AND i < now THEN hot = i: fkCursor "LINK": IF fkgPress THEN now = i: fkgChanged = -1
    NEXT
    FOR i = 1 TO n
        cx = fkgX + (i - 1) * cw + cw \ 2
        IF i < n THEN
            ink = fkgcLine
            IF i < now THEN ink = fkgcAccent
            fkFill cx + r + fkU&(5), cy, cw - 2 * r - fkU&(10), 2, ink
        END IF
        one = LTRIM$(STR$(i))
        IF i < now THEN
            fkDisc cx, cy + .5, r, fkMix~&(fkShade~&(fkgcAccent), fkgcInk, .15 * ABS(hot = i))
            fkIconAt "ok", cx - fkU&(8), cy, fkU&(16), fkgcOnAccent
        ELSEIF i = now THEN
            fkDisc cx, cy + .5, r + fkU&(3), fkThin~&(fkgcAccent, .22)
            fkDisc cx, cy + .5, r, fkgcAccent
            fkTextIn one, cx - r, 2 * r, cy, fkgBold, fkgcOnAccent, 1
        ELSE
            fkArc cx, cy + .5, r, 0, 360, 1.5, fkgcMuted
            fkTextIn one, cx - r, 2 * r, cy, fkgBody, fkgcMuted, 1
        END IF
        ink = fkgcMuted
        IF i = now THEN ink = fkInk~&
        one = fkItem$(names, i)
        IF narrow = 0 THEN
            fkTextIn one, cx - cw \ 2, cw, cy + r + fkU&(16), fkgSmall, ink, 1
        ELSEIF i = now THEN
            fkTextIn fkFit$(one, fkgSmall, fkgWw), fkgX, fkgWw, cy + r + fkU&(16), fkgSmall, ink, 1
        END IF
    NEXT
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    StepBar& = now
END FUNCTION

' Where a page is, from the outside in: go = CrumbBar("Home|Fruit|Mango"). It gives the
' number of the name that was clicked, or 0. The last one is the page itself.
FUNCTION CrumbBar& (names AS STRING)
    DIM i AS LONG, n AS LONG, x AS LONG, w AS LONG, one AS STRING, ink AS _UNSIGNED LONG, hot AS LONG, start AS LONG, total AS LONG
    n = fkCount&(names)
    IF n < 1 THEN fkClearNext: EXIT FUNCTION
    fkWidget "crumbbar", names, fkFlowWidth&, fkU&(28), 2
    ' the first ones are left out when there is no room for all
    start = n
    FOR i = n TO 1 STEP -1
        one = fkItem$(names, i): total = total + fkSpan&(one, fkgBody, LEN(one)) + fkU&(26)
        IF total > fkgWw AND i < n THEN EXIT FOR
        start = i
    NEXT
    IF fkgsCaret(fkgS) < start THEN fkgsCaret(fkgS) = start
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) AND fkgsCaret(fkgS) > start THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) - 1
        IF fkTakeKey%(19712, 0) AND fkgsCaret(fkgS) < n - 1 THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) + 1
        IF fkgHit <> 0 AND fkgRelease = 0 AND fkgsCaret(fkgS) < n THEN CrumbBar& = fkgsCaret(fkgS)
    END IF
    x = fkgX
    FOR i = start TO n
        one = fkFit$(fkItem$(names, i), fkgBody, fkgX + fkgWw - x)
        w = fkSpan&(one, fkgBody, LEN(one))
        hot = fkOver%(x, fkgY, w, fkgHh) AND i < n
        ink = fkgcMuted
        IF i = n THEN ink = fkInk~&
        IF hot THEN ink = fkgcAccent: fkCursor "LINK": fkFill x, fkgY + fkgHh \ 2 + fkU&(9), w, 1, ink
        IF hot AND fkgHit <> 0 AND fkgRelease <> 0 THEN CrumbBar& = i
        fkText x, fkgY + fkgHh \ 2, one, fkgBody, ink
        IF fkgsCaret(fkgS) = i AND i < n THEN fkRing x, fkgY + fkU&(2), w, fkgHh - fkU&(4), fkU&(3)
        x = x + w + fkU&(5)
        IF i < n THEN fkIconAt "right", x, fkgY + fkgHh \ 2, fkU&(14), fkgcMuted: x = x + fkU&(20)
    NEXT
END FUNCTION

' The pages of a long list: page = PageBar(page, pages). Arrows, Home and End work too.
FUNCTION PageBar& (page AS LONG, pages AS LONG)
    DIM now AS LONG, n AS LONG, b AS LONG, x AS LONG, i AS LONG, k AS LONG, slots AS LONG, a AS LONG, z AS LONG, one AS STRING, go AS LONG, hot AS LONG
    n = pages
    IF n < 1 THEN n = 1
    b = fkHi& - fkU&(2)
    IF b < fkSpan&(LTRIM$(STR$(n)), fkgBody, 12) + fkU&(12) THEN b = fkSpan&(LTRIM$(STR$(n)), fkgBody, 12) + fkU&(12)
    slots = (fkFlowWidth& + 2) \ (b + 2) - 2
    IF slots > 9 THEN slots = 9
    IF slots > n THEN slots = n
    IF slots < 1 THEN slots = 1
    fkWidget "pagebar", "", (slots + 2) * (b + 2) - 2, fkHi&, -1
    now = fkClamp#(page, 1, n)
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) THEN now = now - 1
        IF fkTakeKey%(19712, 0) THEN now = now + 1
        IF fkTakeKey%(18176, 0) THEN now = 1
        IF fkTakeKey%(20224, 0) THEN now = n
        now = fkClamp#(now, 1, n)
    END IF
    ' the numbers around the page; the first and the last one are always there
    a = now - slots \ 2
    IF a + slots - 1 > n THEN a = n - slots + 1
    IF a < 1 THEN a = 1
    z = a + slots - 1
    x = fkgX: go = now
    FOR i = 0 TO slots + 1
        hot = fkOver%(x, fkgY, b, fkgHh)
        k = 0: one = ""
        IF i = 0 THEN
            k = now - 1
        ELSEIF i = slots + 1 THEN
            k = now + 1
        ELSE
            k = a + i - 1
            IF slots >= 5 AND i = 1 THEN k = 1
            IF slots >= 5 AND i = slots THEN k = n
            one = LTRIM$(STR$(k))
            IF slots >= 5 AND i = 2 AND a > 1 THEN one = "..."
            IF slots >= 5 AND i = slots - 1 AND z < n THEN one = "..."
        END IF
        IF k < 1 OR k > n THEN hot = 0
        IF one <> "" AND k = now THEN
            fkSkin x, fkgY, b, fkgHh, fkgRound, fkShade~&(fkgcAccent), 0
        ELSEIF hot THEN
            fkRound x, fkgY, b, fkgHh, fkgRound, fkThin~&(fkgcInk, .08)
        END IF
        IF hot AND fkgPress THEN go = k
        IF one = "" THEN
            IF i = 0 THEN one = "left" ELSE one = "right"
            fkIconAt one, x + (b - fkU&(16)) \ 2, fkgY + fkgHh \ 2, fkU&(16), fkThin~&(fkInk~&, 1 - .7 * ABS(k < 1 OR k > n))
        ELSEIF k = now THEN
            fkTextIn one, x, b, fkgY + fkgHh \ 2, fkgBody, fkgcOnAccent, 1
        ELSE
            fkTextIn one, x, b, fkgY + fkgHh \ 2, fkgBody, fkInk~&, 1
        END IF
        x = x + b + 2
    NEXT
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    IF go <> page THEN fkgChanged = -1
    PageBar& = go
END FUNCTION

'-------------------------------------------------------------------------------
' More fields
'-------------------------------------------------------------------------------

' A text box to search with: a cross in it empties it, and so does Esc.
FUNCTION SearchBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, b AS LONG, hot AS LONG
    IF text <> "" THEN lab = fkU&(20)
    IF fkgNextHint = "" THEN fkgNextHint = fkSay$("Search")
    fkWidget "searchbox", text, 0, lab + fkHi&, -1
    fkFieldLabel text
    now = value: fy = fkgY + lab: fh = fkgHh - lab: b = fkU&(28)
    hot = (now <> "" AND fkgCur.readOnly = 0 AND fkOver%(fkgX + fkgWw - b, fy, b, fh))
    IF hot AND fkgPress THEN now = "": fkgPart = 9
    IF fkgFocused AND now <> "" THEN IF fkTakeKey%(27, 0) THEN now = ""
    fkgFieldLeft = fkU&(21)
    fkField now, fkgX, fy, fkgWw, fh, b * ABS(now <> "")
    fkgFieldLeft = 0
    fkIconAt "find", fkgX + fkU&(10), fy + fh \ 2, fkU&(15), fkgcMuted
    IF now <> "" THEN
        IF hot THEN fkRound fkgX + fkgWw - b + fkU&(3), fy + (fh - fkU&(20)) \ 2, fkU&(20), fkU&(20), fkU&(10), fkThin~&(fkgcInk, .1)
        fkIconAt "close", fkgX + fkgWw - b + fkU&(7), fy + fh \ 2, fkU&(13), fkgcMuted
    END IF
    fkgChanged = (now <> value)
    SearchBox$ = now
END FUNCTION

' A text box for a password, with an eye in it that shows what is typed; F2 does so too.
FUNCTION PasswordBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, b AS LONG, hot AS LONG, mark AS STRING
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "passwordbox", text, 0, lab + fkHi&, -1
    fkFieldLabel text
    now = value: fy = fkgY + lab: fh = fkgHh - lab: b = fkU&(32)
    hot = fkOver%(fkgX + fkgWw - b, fy, b, fh)
    IF fkgIsNew THEN fkgsLong(fkgS) = 0
    IF hot AND fkgPress THEN fkgsLong(fkgS) = 1 - fkgsLong(fkgS): fkgPart = 9
    IF fkgFocused THEN IF fkTakeKey%(15360, 0) THEN fkgsLong(fkgS) = 1 - fkgsLong(fkgS)
    fkgCur.password = (fkgsLong(fkgS) = 0)
    fkField now, fkgX, fy, fkgWw, fh, b
    mark = "eye"
    IF fkgsLong(fkgS) THEN mark = "eyeoff"
    IF hot THEN fkRound fkgX + fkgWw - b + fkU&(2), fy + (fh - fkU&(24)) \ 2, fkU&(26), fkU&(24), fkU&(4), fkThin~&(fkgcInk, .08)
    fkIcon mark, fkgX + fkgWw - b + fkU&(7), fy + fh \ 2, 0, fkgcMuted
    PasswordBox$ = now
END FUNCTION

' Words that are typed one by one, with Enter or a comma after each: tags$ = TagBox("Tags", tags$).
' The value is a list with "|". Backspace in the empty place takes the last one away.
FUNCTION TagBox$ (text AS STRING, value AS STRING)
    DIM now AS STRING, lab AS LONG, x AS LONG, y AS LONG, w AS LONG, typed AS STRING, pad AS LONG, i AS LONG, add AS STRING, p AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkTheme
    now = value: w = fkFlowWidth&: pad = fkClamp#((fkHi& - fkU&(26)) \ 2, 2, 20)
    fkgCur = fkgNext
    fkChips now, 0, 0, w - 2 * pad, x, y, 0, 0
    IF x + fkU&(90) > w - 2 * pad THEN x = 0: y = y + fkU&(32)
    p = y + fkU&(26) + 2 * pad
    IF p < fkHi& THEN p = fkHi&
    fkWidget "tagbox", text, 0, lab + p, -1
    fkFieldLabel text
    typed = fkgsMemo(fkgS)
    IF fkgIsNew THEN typed = ""
    fkSkin fkgX, fkgY + lab, fkgWw, fkgHh - lab, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fkgY + lab, fkgWw, fkgHh - lab, fkgRound
    fkgPick2 = 0
    fkChips now, fkgX + pad, fkgY + lab + pad, fkgWw - 2 * pad, i, p, -1, 0
    IF fkgPick2 THEN now = fkWithout$(now, fkgPick2): fkgPart = 9
    IF fkgCur.readOnly = 0 THEN
        IF fkgFocused <> 0 AND typed = "" AND now <> "" THEN IF fkTakeKey%(8, 0) THEN now = fkWithout$(now, fkCount&(now))
        IF fkgFocused = 0 AND typed <> "" THEN add = typed: typed = ""
        IF now <> "" THEN fkgCurHint = ""
        fkgNoBox = -1
        fkField typed, fkgX + pad + x - fkU&(6), fkgY + lab + pad + y - fkU&(4), fkgWw - 2 * pad - x + fkU&(6), fkU&(34), 0
        fkgNoBox = 0
        IF fkgSubmitted THEN add = typed: typed = "": fkgSubmitted = 0
        typed = fkSwapChar$(typed, "|", ",")
        p = INSTR(typed, ",")
        IF p THEN add = typed: typed = ""
        IF add <> "" THEN
            add = fkSwapChar$(add, ",", "|")
            FOR i = 1 TO fkCount&(add)
                IF LTRIM$(RTRIM$(fkItem$(add, i))) <> "" THEN
                    IF INSTR("|" + now + "|", "|" + LTRIM$(RTRIM$(fkItem$(add, i))) + "|") = 0 THEN
                        IF now <> "" THEN now = now + "|"
                        now = now + LTRIM$(RTRIM$(fkItem$(add, i)))
                    END IF
                END IF
            NEXT
            fkgsCaret(fkgS) = 0: fkgsAnchor(fkgS) = 0
        END IF
        IF typed <> fkgsMemo(fkgS) THEN fkgsMemo(fkgS) = typed: fkgBusyAt = fkgNow
    END IF
    fkgChanged = (now <> value)
    TagBox$ = now
END FUNCTION

' A field that opens a list with a box to tick in every row. The value is as that of
' CheckListBox: "101" is the first and the third.
FUNCTION MultiComboBox$ (text AS STRING, items AS STRING, ticks AS STRING)
    DIM now AS STRING, lab AS LONG, n AS LONG, fy AS LONG, fh AS LONG, i AS LONG, show AS STRING, ink AS _UNSIGNED LONG, many AS LONG
    IF text <> "" THEN lab = fkU&(20)
    n = fkCount&(items)
    fkWidget "multicombobox", text, 0, lab + fkHi&, 2
    now = LEFT$(ticks + STRING$(n, "0"), n)
    fy = fkgY + lab: fh = fkgHh - lab
    IF fkgPickSlot = fkgS THEN
        IF fkgPopTicks <> now AND LEN(fkgPopTicks) = n THEN now = fkgPopTicks: fkgChanged = -1
        fkgPickSlot = 0
    END IF
    IF fkgFocused AND fkgPopup = 0 THEN IF fkTakeKey%(20480, 0) THEN fkgHit = -1
    IF fkgHit AND n > 0 THEN fkOpenPopup 5, items, fkgX, fy + fh + fkU&(3), fkgWw, 1: fkgPopAt = fy: fkgPopTicks = now
    IF fkgPopup = fkgS THEN fkgPopTicks = now
    fkFieldLabel text
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    FOR i = 1 TO n
        IF MID$(now, i, 1) = "1" THEN
            many = many + 1
            IF show <> "" THEN show = show + ", "
            show = show + fkItem$(items, i)
        END IF
    NEXT
    ink = fkInk~&
    IF many = 0 THEN show = fkgCurHint: ink = fkgcMuted
    i = fkgWw - fkU&(40)
    IF many > 1 THEN
        i = i - fkU&(30)
        fkRound fkgX + fkgWw - fkU&(56), fy + (fh - fkU&(20)) \ 2, fkU&(26), fkU&(20), fkU&(10), fkgcSoft
        fkTextIn LTRIM$(STR$(many)), fkgX + fkgWw - fkU&(56), fkU&(26), fy + fh \ 2, fkgSmall, fkInk~&, 1
    END IF
    fkText fkgX + fkU&(11), fy + fh \ 2, fkFit$(show, fkgBody, i), fkgBody, ink
    fkArrow fkgX + fkgWw - fkU&(17), fy + fh \ 2
    MultiComboBox$ = now
END FUNCTION

' A ComboBox for a long list: type a part of a word to find it. The value is the number of
' the chosen item, from 1, or 0.
FUNCTION FindComboBox& (text AS STRING, items AS STRING, value AS LONG)
    DIM now AS LONG, lab AS LONG, fy AS LONG, fh AS LONG, typed AS STRING, show AS STRING, shown AS STRING, n AS LONG, i AS LONG, was AS STRING, opens AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "findcombobox", text, 0, lab + fkHi&, -1
    n = fkCount&(items): now = value: fy = fkgY + lab: fh = fkgHh - lab
    IF now < 0 OR now > n THEN now = 0
    shown = fkItem$(items, now)
    typed = fkgsMemo(fkgS)
    IF fkgFocused = 0 OR fkgIsNew <> 0 OR fkgsFrom(fkgS) <> now THEN typed = shown: fkgsFrom(fkgS) = now
    was = typed
    IF fkgPopup = fkgS AND fkgPopHot > 0 THEN IF fkTakeKey%(13, 0) THEN fkgPickSlot = fkgS: fkgPick = fkgPopHot: fkgPopup = 0
    IF fkgPickSlot = fkgS THEN
        show = fkItem$(fkgPopItems, fkgPick)
        FOR i = 1 TO n
            IF fkItem$(items, i) = show THEN now = i: EXIT FOR
        NEXT
        typed = show: was = typed: fkgsFrom(fkgS) = now: fkgPickSlot = 0
        fkgsCaret(fkgS) = LEN(typed): fkgsAnchor(fkgS) = 0
    END IF
    IF fkgFocused AND fkgPopup = 0 THEN IF fkTakeKey%(20480, 0) THEN opens = -1
    IF fkgHover AND fkgPress AND fkgMx >= fkgX + fkgWw - fkU&(30) THEN opens = -1: fkgPart = 9
    fkFieldLabel text
    fkField typed, fkgX, fy, fkgWw, fh, fkU&(28)
    fkArrow fkgX + fkgWw - fkU&(17), fy + fh \ 2
    IF fkgFocused <> 0 AND (typed <> was OR opens <> 0) THEN
        show = typed
        IF opens THEN show = ""
        show = fkMatches$(items, show)
        IF show = "" THEN
            IF fkgPopup = fkgS THEN fkgPopup = 0
        ELSE
            fkOpenPopup 1, show, fkgX, fy + fh + fkU&(3), fkgWw, 1
            fkgPopAt = fy: fkgPopValue = 0: fkgPopTop = 0
        END IF
        IF typed = "" THEN now = 0: fkgsFrom(fkgS) = 0
    END IF
    IF fkgFocused = 0 AND fkgPopup = fkgS THEN fkgPopup = 0
    fkgsMemo(fkgS) = typed
    fkgChanged = (now <> value)
    FindComboBox& = now
END FUNCTION

' A time of the day: at$ = TimeBox("Starts", at$). The value is "14:30" or "". Type the
' digits, or change the marked part with the arrows or the wheel; minutes go by stepBy.
FUNCTION TimeBox$ (text AS STRING, value AS STRING, OPTIONAL stepBy AS LONG = 5)
    DIM h AS LONG, m AS LONG, now AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, part AS LONG, turn AS LONG, i AS LONG, d AS LONG, k AS LONG
    DIM x AS LONG, w AS LONG, one AS STRING, dw AS LONG, ink AS _UNSIGNED LONG, by AS LONG
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "timebox", text, 0, lab + fkHi&, -1
    fkFieldLabel text
    fy = fkgY + lab: fh = fkgHh - lab
    now = fkTime$(value): h = VAL(LEFT$(now, 2)): m = VAL(RIGHT$(now, 2))
    part = fkgsCaret(fkgS): IF part <> 1 THEN part = 0
    w = fkSpan&("00", fkgBody, 2) + fkU&(8): dw = fkSpan&(":", fkgBody, 1) + fkU&(4): x = fkgX + fkU&(8)
    IF fkgHover AND fkgPress THEN part = ABS(fkgMx >= x + w + dw \ 2): fkgsAnchor(fkgS) = 0
    by = stepBy
    IF by < 1 THEN by = 1
    IF fkgFocused <> 0 AND fkgCur.readOnly = 0 THEN
        IF fkTakeKey%(19200, 0) THEN part = 0: fkgsAnchor(fkgS) = 0
        IF fkTakeKey%(19712, 0) THEN part = 1: fkgsAnchor(fkgS) = 0
        IF fkTakeKey%(18432, 0) THEN turn = 1
        IF fkTakeKey%(20480, 0) THEN turn = -1
        IF fkgHover AND fkgWheel <> 0 THEN turn = -SGN(fkgWheel): fkgWheel = 0
        IF fkTakeKey%(21248, 0) OR fkTakeKey%(8, 0) THEN now = "": h = 0: m = 0: part = 0: fkgsAnchor(fkgS) = 0
        FOR i = 1 TO fkgKeyN
            k = fkgKey(i)
            ' the digits of Thai are digits too
            IF k >= &H40000000 + &HE50 AND k <= &H40000000 + &HE59 THEN k = k - &H40000000 - &HE50 + 48
            IF (fkgKeyMod(i) AND 6) = 0 AND k >= 48 AND k <= 57 THEN
                d = k - 48: fkgKey(i) = 0
                IF fkgsAnchor(fkgS) = 0 THEN
                    IF part THEN m = d ELSE h = d
                    fkgsAnchor(fkgS) = 1
                    IF (part = 0 AND d > 2) OR (part = 1 AND d > 5) THEN fkgsAnchor(fkgS) = 0: part = 1
                ELSE
                    IF part THEN m = m * 10 + d ELSE h = h * 10 + d
                    IF h > 23 THEN h = d
                    IF m > 59 THEN m = d
                    fkgsAnchor(fkgS) = 0: part = 1
                END IF
                now = "x"
            ELSEIF k = 58 OR k = 46 THEN
                fkgKey(i) = 0: part = 1: fkgsAnchor(fkgS) = 0
            END IF
        NEXT
        IF turn THEN
            fkgsAnchor(fkgS) = 0
            IF part = 0 THEN h = (h + turn + 24) MOD 24
            IF part = 1 THEN
                ' to the next whole step
                IF turn > 0 THEN m = (m \ by + 1) * by ELSE m = ((m + by - 1) \ by - 1) * by
                IF m < 0 THEN m = ((59) \ by) * by: h = (h + 23) MOD 24
                IF m > 59 THEN m = 0: h = (h + 1) MOD 24
            END IF
            now = "x"
        END IF
    END IF
    fkgsCaret(fkgS) = part
    IF now <> "" THEN now = RIGHT$("0" + LTRIM$(STR$(h)), 2) + ":" + RIGHT$("0" + LTRIM$(STR$(m)), 2)
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    ink = fkInk~&
    FOR i = 0 TO 1
        one = "--": IF now <> "" THEN one = MID$(now, 1 + i * 3, 2) ELSE ink = fkgcMuted
        IF fkgFocused <> 0 AND i = part THEN fkRound x, fy + fkU&(6), w, fh - 2 * fkU&(6), fkU&(3), fkMix~&(fkgcFace, fkgcAccent, .3)
        fkTextIn one, x, w, fy + fh \ 2, fkgBody, ink, 1
        x = x + w
        IF i = 0 THEN fkTextIn ":", x, dw, fy + fh \ 2, fkgBody, ink, 1: x = x + dw
    NEXT
    fkIcon "clock", fkgX + fkgWw - fkU&(27), fy + fh \ 2, 0, fkgcMuted
    fkgChanged = (now <> fkTime$(value))
    TimeBox$ = now
END FUNCTION

' "HH:MM" from a time, or "" when it is none.
FUNCTION fkTime$ (value AS STRING)
    DIM p AS LONG, h AS LONG, m AS LONG, i AS LONG, t AS STRING
    t = LTRIM$(RTRIM$(value)): p = INSTR(t, ":")
    IF p < 2 OR p > 3 OR LEN(t) < p + 2 THEN EXIT FUNCTION
    FOR i = 1 TO p + 2
        IF i <> p THEN IF INSTR("0123456789", MID$(t, i, 1)) = 0 THEN EXIT FUNCTION
    NEXT
    h = VAL(LEFT$(t, p - 1)): m = VAL(MID$(t, p + 1, 2))
    IF h > 23 OR m > 59 THEN EXIT FUNCTION
    fkTime$ = RIGHT$("0" + LTRIM$(STR$(h)), 2) + ":" + RIGHT$("0" + LTRIM$(STR$(m)), 2)
END FUNCTION

' A first and a last day, chosen from one calendar: stay$ = DateRangeBox("Stay", stay$). The
' value is "2026-04-10|2026-04-14" or "".
FUNCTION DateRangeBox$ (text AS STRING, value AS STRING)
    DIM a AS STRING, b AS STRING, lab AS LONG, fy AS LONG, fh AS LONG, show AS STRING, ink AS _UNSIGNED LONG, now AS STRING, was AS STRING
    IF text <> "" THEN lab = fkU&(20)
    fkWidget "daterangebox", text, 0, lab + fkHi&, 2
    fy = fkgY + lab: fh = fkgHh - lab
    a = fkDate$(fkItem$(value, 1)): b = fkDate$(fkItem$(value, 2))
    IF a <> "" AND b = "" THEN b = a
    IF a <> "" THEN now = a + "|" + b
    was = now
    IF fkgPickSlot = fkgS THEN now = fkgPickText: fkgPickSlot = 0
    IF fkgHit THEN
        show = a
        IF show = "" THEN show = fkDate$(DATE$)
        fkOpenPopup 6, show, fkgX, fy + fh + fkU&(3), fkU&(266), 0
        fkgPopAt = fy: fkgPickText = show: fkgCalA = a: fkgCalB = b: fkgCalStep = 0
        fkgsScroll(fkgS) = VAL(LEFT$(show, 4)) * 12 + VAL(MID$(show, 6, 2)) - 1
    END IF
    fkFieldLabel text
    fkSkin fkgX, fy, fkgWw, fh, fkgRound, fkgcFace, fkEdge~&
    fkRing fkgX, fy, fkgWw, fh, fkgRound
    ink = fkInk~&: show = fkgCurHint
    IF now = "" THEN
        ink = fkgcMuted
    ELSE
        show = fkShowDate$(fkItem$(now, 1))
        IF fkItem$(now, 2) <> fkItem$(now, 1) THEN show = show + " - " + fkShowDate$(fkItem$(now, 2))
    END IF
    fkText fkgX + fkU&(11), fy + fh \ 2, fkFit$(show, fkgBody, fkgWw - fkU&(42)), fkgBody, ink
    fkIcon "calendar", fkgX + fkgWw - fkU&(27), fy + fh \ 2, 0, fkgcMuted
    fkgChanged = (now <> was)
    DateRangeBox$ = now
END FUNCTION

' A date with the name of its month, in the years of FormYears.
FUNCTION fkShowDate$ (iso AS STRING)
    IF iso = "" THEN EXIT FUNCTION
    fkShowDate$ = LTRIM$(STR$(VAL(MID$(iso, 9, 2)))) + " " + fkMonth$(VAL(MID$(iso, 6, 2))) + STR$(VAL(LEFT$(iso, 4)) + fkgYears)
END FUNCTION

' A slider with two handles: price$ = RangeBar("Price", price$, 0, 500, 10). The value is
' "120|300"; ItemOf$ takes it apart. The arrows move the lower one, with Shift the upper one.
FUNCTION RangeBar$ (text AS STRING, value AS STRING, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM v(1 TO 2) AS DOUBLE, lab AS LONG, k AS LONG, tw AS LONG, i AS LONG, part AS DOUBLE, hx(1 TO 2) AS LONG, ty AS LONG, was AS STRING, now AS STRING, show AS STRING
    lab = fkU&(22)
    fkWidget "rangebar", text, 0, lab + fkU&(22), -1
    v(1) = low: v(2) = high
    IF INSTR(value, "|") THEN v(1) = fkClamp#(VAL(fkItem$(value, 1)), low, high): v(2) = fkClamp#(VAL(fkItem$(value, 2)), low, high)
    IF v(1) > v(2) THEN SWAP v(1), v(2)
    was = fkNumber$(v(1), stepBy) + "|" + fkNumber$(v(2), stepBy)
    k = fkU&(18): tw = fkgWw - k
    IF high <= low OR tw < 1 THEN RangeBar$ = was: EXIT FUNCTION
    IF fkgActive = fkgS AND fkgDown <> 0 THEN
        part = fkClamp#((fkgMx - fkgX - k \ 2) / tw, 0, 1) * (high - low) + low
        IF fkgPress THEN
            ' the nearer one; of two at the same place the one on the side of the mouse
            fkgPart = 1
            IF ABS(part - v(2)) < ABS(part - v(1)) OR (v(1) = v(2) AND part > v(1)) THEN fkgPart = 2
        END IF
        IF stepBy > 0 THEN part = low + stepBy * INT((part - low) / stepBy + .5)
        IF fkgPart = 1 THEN v(1) = fkClamp#(part, low, v(2)) ELSE v(2) = fkClamp#(part, v(1), high)
    END IF
    IF fkgFocused THEN
        FOR i = 1 TO 2
            IF fkTakeKey%(19200, i - 1) OR fkTakeKey%(20480, i - 1) THEN v(i) = v(i) - stepBy
            IF fkTakeKey%(19712, i - 1) OR fkTakeKey%(18432, i - 1) THEN v(i) = v(i) + stepBy
        NEXT
        v(1) = fkClamp#(v(1), low, high): v(2) = fkClamp#(v(2), low, high)
        IF v(1) > v(2) THEN v(1) = v(2)
    END IF
    now = fkNumber$(v(1), stepBy) + "|" + fkNumber$(v(2), stepBy)
    fkgChanged = (now <> was)
    show = fkNumber$(v(1), stepBy) + " - " + fkNumber$(v(2), stepBy)
    fkText fkgX + fkgWw - fkSpan&(show, fkgSmall, LEN(show)), fkgY + lab \ 2 - fkU&(2), show, fkgSmall, fkInk~&
    fkText fkgX, fkgY + lab \ 2 - fkU&(2), fkFit$(text, fkgSmall, fkgWw - fkSpan&(show, fkgSmall, LEN(show)) - 8), fkgSmall, fkgcMuted
    ty = fkgY + lab + (fkgHh - lab) \ 2
    FOR i = 1 TO 2: hx(i) = fkgX + CLNG(tw * (v(i) - low) / (high - low)): NEXT
    fkRound fkgX, ty - fkU&(2), fkgWw, fkU&(4), fkU&(2), fkMix~&(fkgcLine, fkgcFace, .1)
    fkFill hx(1) + k \ 2, ty - fkU&(2), hx(2) - hx(1), fkU&(4), fkShade~&(fkgcAccent)
    FOR i = 1 TO 2
        fkRound hx(i), ty - k \ 2, k, k, k \ 2, fkShade~&(fkgcAccent)
        fkRound hx(i) + fkU&(5), ty - k \ 2 + fkU&(5), k - 2 * fkU&(5), k - 2 * fkU&(5), (k - 2 * fkU&(5)) \ 2, fkgcOnAccent
        fkRing hx(i), ty - k \ 2, k, k, k \ 2
    NEXT
    RangeBar$ = now
END FUNCTION

' Mouse, wheel and keys of a slider that stands or a knob; gives the new value. part is where
' the mouse has it, from 0 to 1, or less than 0.
FUNCTION fkSlide# (value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, stepBy AS DOUBLE, part AS DOUBLE)
    DIM now AS DOUBLE, by AS DOUBLE
    now = fkClamp#(value, low, high)
    by = stepBy
    IF by <= 0 THEN by = (high - low) / 100
    IF part >= 0 THEN
        now = low + part * (high - low)
        IF stepBy > 0 THEN now = low + stepBy * INT((now - low) / stepBy + .5)
    END IF
    IF fkgHover AND fkgWheel <> 0 THEN now = now - SGN(fkgWheel) * by: fkgWheel = 0
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) OR fkTakeKey%(20480, 0) THEN now = now - by
        IF fkTakeKey%(19712, 0) OR fkTakeKey%(18432, 0) THEN now = now + by
        IF fkTakeKey%(20736, 0) THEN now = now - by * 10
        IF fkTakeKey%(18688, 0) THEN now = now + by * 10
        IF fkTakeKey%(18176, 0) THEN now = low
        IF fkTakeKey%(20224, 0) THEN now = high
    END IF
    now = fkClamp#(now, low, high)
    IF now <> fkClamp#(value, low, high) THEN fkgChanged = -1
    fkSlide# = now
END FUNCTION

' A slider that stands: bass = TallSlider("Bass", bass, -12, 12). NextHeight says how high.
FUNCTION TallSlider# (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM now AS DOUBLE, k AS LONG, lab AS LONG, th AS LONG, ty AS LONG, cx AS LONG, part AS DOUBLE, ky AS LONG, show AS STRING, w AS LONG
    w = fkSpan&(text, fkgSmall, LEN(text))
    IF w < fkU&(44) THEN w = fkU&(44)
    fkWidget "tallslider", text, w, fkU&(170), -1
    k = fkU&(18): lab = fkU&(20): th = fkgHh - 2 * lab - k: ty = fkgY + lab + k \ 2: cx = fkgX + fkgWw \ 2
    part = -1
    IF fkgActive = fkgS AND fkgDown <> 0 AND th > 0 THEN part = 1 - fkClamp#((fkgMy - ty) / th, 0, 1)
    now = fkSlide#(value, low, high, stepBy, part)
    part = 0
    IF high > low THEN part = (now - low) / (high - low)
    IF fkgActive = fkgS THEN fkgIsNew = -1
    ky = ty + th - CLNG(th * fkEase!(2, part, .14))
    fkRound cx - fkU&(2), ty, fkU&(4), th, fkU&(2), fkMix~&(fkgcLine, fkgcFace, .1)
    fkRound cx - fkU&(2), ky, fkU&(4), ty + th - ky, fkU&(2), fkShade~&(fkgcAccent)
    fkRound cx - k \ 2, ky - k \ 2, k, k, k \ 2, fkShade~&(fkgcAccent)
    fkRound cx - k \ 2 + fkU&(5), ky - k \ 2 + fkU&(5), k - 2 * fkU&(5), k - 2 * fkU&(5), (k - 2 * fkU&(5)) \ 2, fkgcOnAccent
    fkRing cx - k \ 2, ky - k \ 2, k, k, k \ 2
    show = fkNumber$(now, stepBy)
    fkTextIn show, fkgX, fkgWw, fkgY + lab \ 2, fkgSmall, fkInk~&, 1
    fkTextIn fkFit$(text, fkgSmall, fkgWw), fkgX, fkgWw, fkgY + fkgHh - lab \ 2, fkgSmall, fkgcMuted, 1
    TallSlider# = now
END FUNCTION

' A knob to turn: drag it up or down, or use the wheel or the arrows.
FUNCTION KnobBox# (text AS STRING, value AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL stepBy AS DOUBLE = 1)
    DIM now AS DOUBLE, r AS SINGLE, cx AS SINGLE, cy AS SINGLE, part AS DOUBLE, a AS SINGLE, w AS LONG, show AS STRING, lab AS LONG
    w = fkSpan&(text, fkgSmall, LEN(text))
    IF w < fkU&(72) THEN w = fkU&(72)
    fkWidget "knobbox", text, w, fkU&(94), -1
    lab = fkU&(20): r = (fkgHh - lab) / 2 - 1
    IF r > fkgWw / 2 - 1 THEN r = fkgWw / 2 - 1
    cx = fkgX + fkgWw / 2: cy = fkgY + r + 1: part = -1
    IF fkgActive = fkgS AND high > low THEN
        IF fkgPress THEN fkgGrab = fkgMy: fkgsFrom(fkgS) = (fkClamp#(value, low, high) - low) / (high - low)
        IF fkgDown <> 0 AND (fkgMy <> fkgGrab OR fkgPart = 1) THEN fkgPart = 1: part = fkClamp#(fkgsFrom(fkgS) + (fkgGrab - fkgMy) / fkU&(150), 0, 1)
    END IF
    now = fkSlide#(value, low, high, stepBy, part)
    part = 0
    IF high > low THEN part = (now - low) / (high - low)
    IF fkgActive = fkgS THEN fkgIsNew = -1
    a = fkEase!(2, part, .12) * 270 - 135
    fkArc cx, cy, r, -135, 135, r * .13, fkMix~&(fkgcLine, fkgcFace, .2)
    IF a > -135 THEN fkArc cx, cy, r, -135, a, r * .13, fkShade~&(fkgcAccent)
    fkDisc cx, cy, r * .74, fkMix~&(fkShade~&(fkgcFace), fkgcInk, .07)
    fkArc cx, cy, r * .74, 0, 360, 1, fkEdge~&
    a = a * .01745329
    fkStroke cx + r * .4 * SIN(a), cy - r * .4 * COS(a), cx + r * .62 * SIN(a), cy - r * .62 * COS(a), fkgPx / 11, fkgcAccent
    show = fkNumber$(now, stepBy)
    fkTextIn show, fkgX, fkgWw, CLNG(cy + r * .82), fkgSmall, fkInk~&, 1
    fkTextIn fkFit$(text, fkgSmall, fkgWw), fkgX, fkgWw, fkgY + fkgHh - lab \ 2, fkgSmall, fkgcMuted, 1
    IF fkgFocused <> 0 AND fkgByKey <> 0 THEN fkArc cx, cy, r + 3, 0, 360, 2, fkgcAccent
    KnobBox# = now
END FUNCTION

' Stars to give: n = RatingBox("Taste", n). A click on the star it has takes it back to 0.
FUNCTION RatingBox& (text AS STRING, value AS LONG, OPTIONAL most AS LONG = 5)
    DIM now AS LONG, lab AS LONG, b AS LONG, i AS LONG, n AS LONG, hot AS LONG, ink AS _UNSIGNED LONG, x AS LONG, size AS LONG
    IF text <> "" THEN lab = fkU&(20)
    n = fkClamp#(most, 1, 20): b = fkU&(28)
    fkWidget "ratingbox", text, n * b, lab + fkU&(30), -1
    fkFieldLabel text
    now = fkClamp#(value, 0, n)
    IF n * b > fkgWw THEN b = fkMost&(fkgWw \ n, 6)
    size = fkMost&(b - fkU&(4), 5)
    FOR i = 1 TO n
        IF fkgCur.readOnly = 0 THEN IF fkOver%(fkgX + (i - 1) * b, fkgY + lab, b, fkgHh - lab) THEN hot = i
    NEXT
    IF hot > 0 AND fkgPress <> 0 THEN IF now = hot THEN now = 0 ELSE now = hot
    IF fkgFocused <> 0 AND fkgCur.readOnly = 0 THEN
        IF (fkTakeKey%(19200, 0) OR fkTakeKey%(20480, 0)) AND now > 0 THEN now = now - 1
        IF (fkTakeKey%(19712, 0) OR fkTakeKey%(18432, 0)) AND now < n THEN now = now + 1
        FOR i = 0 TO 9
            IF i <= n THEN IF fkTakeKey%(48 + i, 0) THEN now = i
        NEXT
    END IF
    FOR i = 1 TO n
        x = fkgX + (i - 1) * b + (b - size) \ 2
        ink = fkMix~&(fkgcWarn, _RGB32(255, 200, 30), .6)
        IF hot >= i AND i > now THEN ink = fkMix~&(fkgcFace, ink, .5)
        IF fkgOff THEN ink = fkMix~&(ink, fkgcFace, .6)
        IF i <= now OR hot >= i THEN fkIconAt "starfull", x, fkgY + lab + (fkgHh - lab) \ 2, size, ink ELSE fkIconAt "star", x, fkgY + lab + (fkgHh - lab) \ 2, size, fkMix~&(fkgcLine, fkgcMuted, .3)
    NEXT
    fkRing fkgX, fkgY + lab, n * b, fkgHh - lab, fkgRound
    fkgChanged = (now <> value)
    RatingBox& = now
END FUNCTION

' A code of count digits, each in a box of its own: code$ = PinBox("Code", code$, 6). With
' letters not 0 it takes letters too. IsEntered is -1 when the last one is typed. NextPassword
' shows dots.
FUNCTION PinBox$ (text AS STRING, value AS STRING, count AS LONG, OPTIONAL letters AS LONG = 0)
    DIM now AS STRING, n AS LONG, lab AS LONG, b AS LONG, i AS LONG, k AS LONG, x AS LONG, gap AS LONG, more AS STRING, ink AS _UNSIGNED LONG, one AS STRING
    n = fkClamp#(count, 1, 16): gap = fkU&(8)
    IF text <> "" THEN lab = fkU&(20)
    b = fkU&(40)
    fkWidget "pinbox", text, n * b + (n - 1) * gap, lab + fkU&(46), -1
    fkFieldLabel text
    now = LEFT$(value, n)
    IF fkgFocused <> 0 AND fkgCur.readOnly = 0 THEN
        FOR i = 1 TO fkgKeyN
            k = fkgKey(i)
            IF k >= &H40000000 + &HE50 AND k <= &H40000000 + &HE59 THEN k = k - &H40000000 - &HE50 + 48
            IF (fkgKeyMod(i) AND 6) = 0 AND k > 32 AND k < 127 THEN more = more + CHR$(k): fkgKey(i) = 0
            IF k = 8 AND now <> "" THEN now = LEFT$(now, LEN(now) - 1): fkgKey(i) = 0
            IF (k = 86 OR k = 118) AND fkgKeyMod(i) = 2 THEN now = "": more = LEFT$(_CLIPBOARD$, 200): fkgKey(i) = 0
        NEXT
        FOR i = 1 TO LEN(more)
            k = ASC(more, i)
            IF LEN(now) < n THEN
                IF (k >= 48 AND k <= 57) OR (letters <> 0 AND fkIsPlain%(k) <> 0) THEN
                    now = now + CHR$(k)
                    IF LEN(now) = n THEN fkgSubmitted = -1
                END IF
            END IF
        NEXT
    END IF
    b = (fkgWw - (n - 1) * gap) \ n
    IF b > fkU&(40) THEN b = fkU&(40)
    FOR i = 1 TO n
        x = fkgX + (i - 1) * (b + gap)
        ink = fkEdge~&
        IF i <= LEN(now) THEN ink = fkMix~&(ink, fkgcAccent, .5)
        fkSkin x, fkgY + lab, b, fkgHh - lab, fkgRound, fkgcFace, ink
        one = MID$(now, i, 1)
        IF one <> "" AND fkgCur.password <> 0 THEN one = fkDots$("x")
        fkTextIn one, x, b, fkgY + lab + (fkgHh - lab) \ 2, fkgTitle, fkInk~&, 1
        IF fkgFocused <> 0 AND (i = LEN(now) + 1 OR (i = n AND LEN(now) = n)) THEN
            fkOutline x, fkgY + lab, b, fkgHh - lab, fkgRound, fkgcAccent, 2
            IF i > LEN(now) THEN fkCaret x + b \ 2, fkgY + lab + (fkgHh - lab) \ 2
        END IF
    NEXT
    fkgChanged = (now <> value)
    PinBox$ = now
END FUNCTION

' A colour from all there are: a field for how strong and how bright it is, a bar for the
' colour, one for how much shines through when alpha is not 0, and its number to type.
' The arrows work in the field, PgUp and PgDn change the colour, + and - the alpha.
FUNCTION ColorPicker~& (text AS STRING, value AS _UNSIGNED LONG, OPTIONAL alpha AS LONG = 0)
    DIM g AS fkGroupType, now AS _UNSIGNED LONG, s AS LONG, h AS DOUBLE, st AS DOUBLE, v AS DOUBLE, a AS LONG, bar AS LONG, sw AS LONG, sh AS LONG, y AS LONG
    DIM i AS LONG, pure AS _UNSIGNED LONG, x AS LONG, code AS STRING, lab AS LONG, keep AS STRING, before AS _UNSIGNED LONG, foot AS LONG, fresh AS LONG
    IF text <> "" THEN lab = fkU&(20)
    keep = text
    fkGroup g, "colorpicker", text, fkU&(280), fkU&(224) + lab
    IF text <> "" THEN fkText g.x, g.y + fkU&(8), fkFit$(text, fkgSmall, g.w), fkgSmall, fkgcMuted
    bar = fkU&(18): foot = fkHi& + fkU&(10)
    sw = g.w - bar - fkU&(10)
    IF alpha THEN sw = sw - bar - fkU&(10)
    sh = g.h - lab - foot: y = g.y + lab
    IF sw < 20 OR sh < 20 THEN fkGroupEnd g: ColorPicker~& = value: EXIT FUNCTION
    fkChild g, "field", g.x, y, g.w, sh
    fkWidget "colorpicker", keep, g.w, sh, -1
    s = fkgS: now = value: a = _ALPHA32(value): fresh = fkgIsNew
    ' the colour is kept as it was chosen: a grey has none of its own
    IF fresh <> 0 OR fkgsMemo(s) <> HEX$(value) THEN fkToHsv value, h, st, v ELSE h = fkgsFrom(s): st = fkgsTo(s): v = fkgsLong(s)
    IF fkgActive = s THEN
        IF fkgPress THEN fkgPart = 1: IF fkgMx > g.x + sw + fkU&(4) THEN fkgPart = 2: IF fkgMx > g.x + sw + bar + fkU&(14) THEN fkgPart = 3
        IF fkgPart = 1 THEN st = fkClamp#((fkgMx - g.x) / (sw - 1), 0, 1): v = 1 - fkClamp#((fkgMy - y) / (sh - 1), 0, 1)
        IF fkgPart = 2 THEN h = fkClamp#((fkgMy - y) / (sh - 1), 0, 1) * 359.9
        IF fkgPart = 3 THEN a = 255 - 255 * fkClamp#((fkgMy - y) / (sh - 1), 0, 1)
        now = fkFromHsv~&(h, st, v, a)
    END IF
    IF fkgFocused THEN
        i = 0
        IF fkTakeKey%(19200, 0) THEN st = fkClamp#(st - .02, 0, 1): i = 1
        IF fkTakeKey%(19712, 0) THEN st = fkClamp#(st + .02, 0, 1): i = 1
        IF fkTakeKey%(18432, 0) THEN v = fkClamp#(v + .02, 0, 1): i = 1
        IF fkTakeKey%(20480, 0) THEN v = fkClamp#(v - .02, 0, 1): i = 1
        IF fkTakeKey%(18688, 0) THEN h = h - 6: i = 1
        IF fkTakeKey%(20736, 0) THEN h = h + 6: i = 1
        IF alpha THEN IF fkTakeKey%(45, 0) THEN a = fkClamp#(a - 8, 0, 255): i = 1
        IF alpha THEN IF fkTakeKey%(43, 0) OR fkTakeKey%(43, 1) OR fkTakeKey%(61, 0) THEN a = fkClamp#(a + 8, 0, 255): i = 1
        IF h < 0 THEN h = h + 360
        IF h >= 360 THEN h = h - 360
        IF i THEN now = fkFromHsv~&(h, st, v, a)
    END IF
    pure = fkFromHsv~&(h, 1, 1, 255)
    ' from white to the colour, then darker and darker over it
    FOR i = 0 TO sw - 1: fkFill g.x + i, y, 1, sh, fkMix~&(_RGB32(255, 255, 255), pure, i / (sw - 1)): NEXT
    FOR i = 0 TO sh - 1: fkFill g.x, y + i, sw, 1, _RGBA32(0, 0, 0, 255 * i / (sh - 1)): NEXT
    x = g.x + sw + fkU&(10)
    FOR i = 0 TO sh - 1: fkFill x, y + i, bar, 1, fkFromHsv~&(359.9 * i / (sh - 1), 1, 1, 255): NEXT
    fkOutline x - 2, y + CLNG(h / 360 * (sh - 1)) - fkU&(3), bar + 4, 2 * fkU&(3) + 1, 2, fkgcInk, 2
    IF alpha THEN
        x = x + bar + fkU&(10)
        fkChecks x, y, bar, sh
        FOR i = 0 TO sh - 1: fkFill x, y + i, bar, 1, fkFromHsv~&(h, st, v, 255 - 255 * i / (sh - 1)): NEXT
        fkOutline x - 2, y + CLNG((255 - a) / 255 * (sh - 1)) - fkU&(3), bar + 4, 2 * fkU&(3) + 1, 2, fkgcInk, 2
    END IF
    fkArc g.x + st * (sw - 1), y + (1 - v) * (sh - 1), fkU&(7), 0, 360, 2, _RGB32(255, 255, 255)
    fkArc g.x + st * (sw - 1), y + (1 - v) * (sh - 1), fkU&(8), 0, 360, 1, _RGB32(0, 0, 0)
    fkRing g.x, y, g.w, sh, 0
    before = now
    ' the number; six digits, or eight with the alpha
    x = fkU&(44): y = y + sh + fkU&(10)
    fkChecks g.x, y, x, fkHi&
    fkBox g.x, y, x, fkHi&, fkU&(4), now, fkgcLine
    fkChild g, "hex", g.x + x + fkU&(8), y, g.w - x - fkU&(8), fkHi&
    code = fkHex$(now): IF alpha THEN code = code + RIGHT$("0" + HEX$(_ALPHA32(now)), 2)
    NextMaxLen 9
    keep = fkgsMemo(s)
    i = fkSlot&(fkgScope + "#" + fkgGroupId(g.n) + "/typed")
    ' what is typed is left alone until it is a colour
    IF fkgsMemo(i) <> "" THEN code = fkgsMemo(i)
    code = TextBox$("", code)
    IF IsChanged% THEN
        fkgsMemo(i) = code
        IF LEFT$(code, 1) <> "#" THEN code = "#" + code
        IF fkIsColor%(code) <> 0 AND LEN(code) >= 7 THEN
            now = fkParse~&(code)
            IF alpha = 0 OR LEN(code) = 7 THEN now = (now AND &HFFFFFF~&) OR (a * 16777216~&)
            fkToHsv now, h, st, v: fkgsMemo(i) = ""
        END IF
    END IF
    IF fkgFocused = 0 OR before <> value THEN fkgsMemo(i) = ""
    fkgsFrom(s) = h: fkgsTo(s) = st: fkgsLong(s) = v: fkgsMemo(s) = HEX$(now)
    g.s = s: g.changed = (now <> value)
    fkGroupEnd g
    ColorPicker~& = now
END FUNCTION

' Light and dark squares, for what shines through.
SUB fkChecks (x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    DIM i AS LONG, j AS LONG, b AS LONG, cw AS LONG, ch AS LONG
    b = fkU&(6)
    fkFill x, y, w, h, _RGB32(255, 255, 255)
    FOR j = 0 TO (h - 1) \ b
        FOR i = (j AND 1) TO (w - 1) \ b STEP 2
            cw = b: ch = b
            IF (i + 1) * b > w THEN cw = w - i * b
            IF (j + 1) * b > h THEN ch = h - j * b
            fkFill x + i * b, y + j * b, cw, ch, _RGB32(200, 200, 200)
        NEXT
    NEXT
END SUB

SUB fkToHsv (ink AS _UNSIGNED LONG, h AS DOUBLE, s AS DOUBLE, v AS DOUBLE)
    DIM r AS DOUBLE, g AS DOUBLE, b AS DOUBLE, most AS DOUBLE, least AS DOUBLE, d AS DOUBLE
    r = _RED32(ink) / 255: g = _GREEN32(ink) / 255: b = _BLUE32(ink) / 255
    most = r: IF g > most THEN most = g
    IF b > most THEN most = b
    least = r: IF g < least THEN least = g
    IF b < least THEN least = b
    d = most - least: v = most: s = 0
    IF most > 0 THEN s = d / most
    IF d = 0 THEN EXIT SUB
    IF most = r THEN
        h = 60 * (g - b) / d
    ELSEIF most = g THEN
        h = 60 * (b - r) / d + 120
    ELSE
        h = 60 * (r - g) / d + 240
    END IF
    IF h < 0 THEN h = h + 360
END SUB

FUNCTION fkFromHsv~& (h AS DOUBLE, s AS DOUBLE, v AS DOUBLE, a AS LONG)
    DIM k AS DOUBLE, r AS DOUBLE, g AS DOUBLE, b AS DOUBLE
    k = h / 60
    r = fkClamp#(ABS(k - 3) - 1, 0, 1): g = fkClamp#(2 - ABS(k - 2), 0, 1): b = fkClamp#(2 - ABS(k - 4), 0, 1)
    fkFromHsv~& = _RGBA32(255 * v * (1 - s + s * r), 255 * v * (1 - s + s * g), 255 * v * (1 - s + s * b), a)
END FUNCTION

' The name of a file, to type, to choose with the button beside it, or to drop on it. mode is
' "open", "save" or "folder".
FUNCTION FileField$ (text AS STRING, value AS STRING, OPTIONAL patterns AS STRING = "*", OPTIONAL mode AS STRING = "open")
    DIM g AS fkGroupType, now AS STRING, lab AS LONG, b AS LONG, picked AS STRING, s AS LONG, enter AS LONG
    IF text <> "" THEN lab = fkU&(20)
    b = fkU&(40)
    fkGroup g, "filefield", text, 0, lab + fkHi&
    now = value
    fkChild g, "name", g.x, g.y, g.w - b - fkU&(6), g.h
    now = TextBox$(text, now): s = fkgS: enter = fkgSubmitted
    picked = fkDropped$(g.x, g.y, g.w, g.h, patterns)
    IF picked <> "" THEN now = fkItem$(picked, 1)
    fkChild g, "browse", g.x + g.w - b, g.y + lab, b, fkHi&
    NextIcon "open"
    IF Button%("") THEN
        SELECT CASE LCASE$(mode)
            CASE "save": picked = SaveBox$(fkSay$("Save"), "", patterns)
            CASE "folder": picked = FolderBox$(fkSay$("Choose"))
            CASE ELSE: picked = OpenBox$(fkSay$("Open"), patterns)
        END SELECT
        IF picked <> "" THEN now = picked
    END IF
    g.s = s: g.changed = (now <> value): g.entered = enter
    fkGroupEnd g
    FileField$ = now
END FUNCTION

' A place to drop files on, or to click and choose one: files$ = DropArea("Drop pictures here",
' "*.png;*.jpg"). It gives the names, with "|" between them, in the frame they come, else "".
FUNCTION DropArea$ (text AS STRING, OPTIONAL patterns AS STRING = "*")
    DIM got AS STRING, i AS LONG, ink AS _UNSIGNED LONG, y AS LONG, b AS LONG, n AS LONG
    fkWidget "droparea", text, 0, fkU&(110), 2
    got = fkDropped$(fkgX, fkgY, fkgWw, fkgHh, patterns)
    ink = fkMix~&(fkEdge~&, fkgcMuted, .3)
    IF fkgHover THEN ink = fkgcAccent
    fkRound fkgX, fkgY, fkgWw, fkgHh, fkgRound + fkU&(3), fkMix~&(fkgcFace, fkgcAccent, .04 + fkgHeat / 2)
    ' the border is a row of dashes
    b = fkU&(8)
    FOR i = 0 TO (fkgWw - 2 * b) \ (2 * b)
        fkFill fkgX + b + i * 2 * b, fkgY, b, 2, ink: fkFill fkgX + b + i * 2 * b, fkgY + fkgHh - 2, b, 2, ink
    NEXT
    FOR i = 0 TO (fkgHh - 2 * b) \ (2 * b)
        fkFill fkgX, fkgY + b + i * 2 * b, 2, b, ink: fkFill fkgX + fkgWw - 2, fkgY + b + i * 2 * b, 2, b, ink
    NEXT
    y = fkgY + fkgHh \ 2
    fkIconAt "upload", fkgX + (fkgWw - fkU&(28)) \ 2, y - fkU&(15), fkU&(28), ink
    fkTextIn fkFit$(text, fkgBody, fkgWw - fkU&(20)), fkgX, fkgWw, y + fkU&(20), fkgBody, fkInk~&, 1
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound + fkU&(3)
    n = fkgS
    IF fkgHit THEN got = OpenBox$(fkSay$("Open"), patterns)
    fkgS = n: fkgChanged = (got <> "")
    DropArea$ = got
END FUNCTION

' The files that were dropped in this frame on a part of the window and fit the patterns. When
' the page has only one place for them it gets all.
FUNCTION fkDropped$ (x AS LONG, y AS LONG, w AS LONG, h AS LONG, patterns AS STRING)
    DIM i AS LONG, r AS STRING, one AS STRING, p AS LONG, file AS STRING
    IF fkgDropOn = 0 THEN _ACCEPTFILEDROP ON: fkgDropOn = -1
    fkgDropNew = fkgDropNew + 1
    IF fkgDrop = "" OR fkgOff <> 0 THEN EXIT FUNCTION
    IF fkgDropPlaces > 1 THEN IF fkInside&(x, y, w, h) = 0 THEN EXIT FUNCTION
    FOR i = 1 TO fkCount&(fkgDrop)
        one = fkItem$(fkgDrop, i): file = one
        FOR p = LEN(one) TO 1 STEP -1
            IF MID$(one, p, 1) = "\" OR MID$(one, p, 1) = "/" THEN file = MID$(one, p + 1): EXIT FOR
        NEXT
        IF fkFits&(file, patterns) THEN
            IF r <> "" THEN r = r + "|"
            r = r + one
        END IF
    NEXT
    fkgDrop = ""
    fkDropped$ = r
END FUNCTION

'-------------------------------------------------------------------------------
' More containers
'-------------------------------------------------------------------------------

' A box with a soft shadow that is as high as what is in it, or h. What follows goes inside,
' until CardEnd.
'   CardBox "Weather"
'       Label "Sunny, 31 degrees"
'   CardEnd
SUB CardBox (title AS STRING, OPTIONAL h AS LONG = 0)
    DIM s AS LONG, high AS LONG, pad AS LONG, y AS LONG, id AS STRING, auto AS LONG
    id = fkgNextId: high = h: auto = (h <= 0 AND fkgNext.h = 0)
    s = fkSlot&(fkgScope + "cardbox:" + id + title)
    IF auto THEN
        ' its height is that of the last frame; the first time it is a guess
        high = fkgsLong(s)
        IF fkgFresh OR high < 8 THEN high = fkU&(120): fkgBusyAt = fkgNow
    END IF
    ' beside another one it stands at the top of the row
    y = fkgLay.level
    IF y = 0 THEN fkgLay.level = 2
    fkPlain "cardbox", 0, high
    fkgLay.level = y
    fkPush
    pad = fkPad&(fkgPadN)
    IF fkgShadow = 0 THEN fkShadowBox fkgX, fkgY, fkgWw, fkgHh, fkgRound + fkU&(3), fkU&(5)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound + fkU&(3), fkgcFace, fkMix~&(fkgcLine, fkgcFace, .4)
    y = fkgY + pad
    IF title <> "" THEN fkText fkgX + pad, y + fkU&(6), fkFit$(title, fkgBold, fkgWw - 2 * pad), fkgBold, fkgcInk: y = y + fkU&(28)
    high = fkgY + fkgHh - pad
    fkgKeepCard(fkgKeepN) = s: fkgKeepTop(fkgKeepN) = fkgY - pad
    ColumnAt fkgX + pad, y, fkgWw - 2 * pad
    fkgLay.bottom = high
    IF fkgGapIn >= 0 THEN fkgLay.gap = fkgGapIn + 1
END SUB

' Ends a CardBox.
SUB CardEnd
    DIM s AS LONG, high AS LONG
    IF fkgKeepN < 1 THEN EXIT SUB
    fkCloseRow: FlowEnd
    s = fkgKeepCard(fkgKeepN)
    IF s > 0 THEN
        high = fkgLay.y - fkGap& - fkgKeepTop(fkgKeepN)
        IF high <> fkgsLong(s) THEN fkgsLong(s) = high: fkgBusyAt = fkgNow
    END IF
    fkPop
END SUB

' Parts of which one is open: a title to click for each, with its own number in mine.
'   part = AccordionBox("Address", part, 1): IF part = 1 THEN street$ = TextBox("Street", street$)
'   part = AccordionBox("Payment", part, 2): IF part = 2 THEN ...
FUNCTION AccordionBox& (text AS STRING, value AS LONG, mine AS LONG)
    DIM now AS LONG, a AS SINGLE, cx AS LONG, cy AS LONG, d AS SINGLE
    fkWidget "accordionbox", text, 0, fkHi& + fkU&(4), 2
    now = value
    IF fkgHit THEN
        fkgChanged = -1: FormFade
        IF now = mine THEN now = 0 ELSE now = mine
    END IF
    IF now = mine THEN cx = fkState%("on")
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkShade~&(fkgcFace), fkEdge~&
    a = fkEase!(2, ABS(now = mine), .16)
    cx = fkgX + fkgWw - fkU&(18): cy = fkgY + fkgHh \ 2: d = fkU&(3) * (1 - 2 * a)
    fkStroke cx - fkU&(5), cy - d, cx, cy + d, fkgPx / 18, fkgcMuted
    fkStroke cx, cy + d, cx + fkU&(5), cy - d, fkgPx / 18, fkgcMuted
    cx = fkgX + fkU&(12)
    IF fkgCurIcon <> "" THEN fkIcon fkgCurIcon, cx, cy, 0, fkInk~&: cx = cx + fkU&(26)
    fkText cx, cy, fkFit$(text, fkgBold, fkgX + fkgWw - cx - fkU&(34)), fkgBold, fkInk~&
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    AccordionBox& = now
END FUNCTION

' Tabs to close and to move: page = TabStrip(names$, page). names$, a list with "|", is
' changed when the user drags a tab or closes it; ClosedItem, MovedFrom and MovedTo say which
' one, so that the program can do the same with its own data. With canAdd there is a + at the
' end, and IsEntered is -1 when it is clicked. Keys: arrows, Ctrl and arrows to move, Del.
FUNCTION TabStrip& (names AS STRING, value AS LONG, OPTIONAL canAdd AS LONG = 0)
    DIM n AS LONG, i AS LONG, now AS LONG, w AS LONG, x AS LONG, plus AS LONG, one AS STRING, cross AS LONG, hot AS LONG, ink AS _UNSIGNED LONG, gone AS LONG, k AS LONG, dragged AS LONG
    n = fkCount&(names): cross = fkU&(18)
    IF fkgNextId = "" THEN fkgNextId = "tabstrip"
    fkWidget "tabstrip", "", fkFlowWidth&, fkU&(36), -1
    now = fkClamp#(value, 0, n)
    IF now = 0 AND n > 0 THEN now = 1
    IF canAdd THEN plus = fkU&(34)
    w = fkU&(170)
    IF n > 0 THEN IF w * n > fkgWw - plus THEN w = (fkgWw - plus) \ n
    IF fkgFocused AND n > 0 THEN
        IF fkTakeKey%(19200, 0) AND now > 1 THEN now = now - 1
        IF fkTakeKey%(19712, 0) AND now < n THEN now = now + 1
        IF fkTakeKey%(19200, 2) AND now > 1 THEN names = fkMoveItem$(names, now, now - 1): fkgMovedA = now: fkgMovedB = now - 1: now = now - 1
        IF fkTakeKey%(19712, 2) AND now < n THEN names = fkMoveItem$(names, now, now + 1): fkgMovedA = now: fkgMovedB = now + 1: now = now + 1
        IF fkTakeKey%(21248, 0) THEN gone = now
    END IF
    k = 0
    IF fkgHover AND w > 0 THEN k = (fkgMx - fkgX) \ w + 1: IF k > n THEN k = 0
    IF k > 0 THEN hot = (fkgMx >= fkgX + k * w - cross - fkU&(5))
    IF fkgPress <> 0 AND k > 0 THEN
        IF hot THEN gone = k: fkgPart = 9 ELSE now = k: fkgPart = 1: fkgGrab = fkgMx
    END IF
    ' a tab that is dragged over the middle of its neighbour changes places with it
    IF fkgActive = fkgS AND fkgPart = 1 AND fkgDown <> 0 AND ABS(fkgMx - fkgGrab) > 5 AND w > 0 AND now > 0 THEN
        dragged = -1
        k = fkClamp#(INT((fkgMx - fkgX) / w) + 1, 1, n)
        IF k <> now THEN names = fkMoveItem$(names, now, k): fkgMovedA = now: fkgMovedB = k: now = k: fkgGrab = -99999
    END IF
    IF gone > 0 THEN
        names = fkWithout$(names, gone): fkgGone = gone: n = n - 1
        IF now > gone OR now > n THEN now = now - 1
        IF now < 1 AND n > 0 THEN now = 1
    END IF
    IF now <> value OR gone <> 0 OR fkgMovedA <> 0 THEN fkgChanged = -1
    fkFill fkgX, fkgY + fkgHh - 1, fkgWw, 1, fkgcLine
    FOR i = 1 TO n
        x = fkgX + (i - 1) * w: one = fkItem$(names, i)
        ink = fkgcMuted
        IF i = now THEN
            ink = fkInk~&
            fkRound x, fkgY + fkU&(2), w - 2, fkgHh + fkU&(4), fkgRound, fkgcFace
            fkFill x, fkgY + fkgHh - 1, w - 2, fkU&(6), fkgcBack
            fkFill x + fkU&(6), fkgY + fkU&(2), w - 2 - 2 * fkU&(6), 2, fkgcAccent
            IF dragged THEN fkOutline x, fkgY + fkU&(2), w - 2, fkgHh - fkU&(3), fkgRound, fkgcAccent, 1
            fkRing x + 1, fkgY + fkU&(5), w - 4, fkgHh - fkU&(10), fkgRound - 2
        ELSEIF fkOver%(x, fkgY, w - 2, fkgHh) THEN
            fkRound x, fkgY + fkU&(4), w - 2, fkgHh - fkU&(8), fkgRound, fkThin~&(fkgcInk, .06)
        END IF
        fkText x + fkU&(11), fkgY + fkgHh \ 2, fkFit$(one, fkgBody, w - cross - fkU&(20)), fkgBody, ink
        IF w > fkU&(50) THEN
            IF fkOver%(x + w - cross - fkU&(5), fkgY, cross + fkU&(3), fkgHh) THEN fkRound x + w - cross - fkU&(5), fkgY + (fkgHh - cross) \ 2, cross, cross, fkU&(4), fkThin~&(fkgcInk, .12)
            fkIconAt "close", x + w - cross - fkU&(5) + (cross - fkU&(12)) \ 2, fkgY + fkgHh \ 2, fkU&(12), fkgcMuted
        END IF
    NEXT
    IF canAdd THEN
        x = fkgX + n * w + fkU&(3)
        IF fkOver%(x, fkgY, plus - fkU&(6), fkgHh) THEN
            fkRound x, fkgY + fkU&(4), plus - fkU&(6), fkgHh - fkU&(8), fkgRound, fkThin~&(fkgcInk, .08)
            IF fkgPress <> 0 AND gone = 0 THEN fkgSubmitted = -1
        END IF
        fkIconAt "add", x + fkU&(6), fkgY + fkgHh \ 2, fkU&(16), fkgcMuted
    END IF
    IF now <> value AND fkgMovedA = 0 THEN FormFade
    fkgHit = 0
    TabStrip& = now
END FUNCTION

' The number of the one that the user took out of the last widget in this frame, or 0.
FUNCTION ClosedItem&
    ClosedItem& = fkgGone
END FUNCTION

' Which one the user moved in the last widget in this frame, and where to; 0 for none.
FUNCTION MovedFrom&
    MovedFrom& = fkgMovedA
END FUNCTION

FUNCTION MovedTo&
    MovedTo& = fkgMovedB
END FUNCTION

' A panel that slides in from a side of the window, over the rest, until the user closes it:
' side is "right", "left", "top" or "bottom", size how wide or high it is.
'   IF Button("Filter") THEN
'       DO WHILE DrawerOpen("Filter", "right", 280)
'           fresh = CheckBox("Only fresh ones", fresh)
'       LOOP
'   END IF
FUNCTION DrawerOpen% (title AS STRING, OPTIONAL side AS STRING = "right", OPTIONAL size AS LONG = 300)
    DIM x AS LONG, y AS LONG, w AS LONG, h AS LONG, off AS LONG, b AS LONG, hot AS LONG, s AS STRING
    IF fkOverTurn%("drawer/" + title, 0) = 0 THEN EXIT FUNCTION
    s = LCASE$(side): w = fkgW: h = fkgH
    IF s = "top" OR s = "bottom" THEN
        IF size < h - fkU&(40) THEN h = size ELSE h = h - fkU&(40)
        off = CLNG(h * (1 - fkPart!(fkgDialogAt, .24)))
        IF s = "top" THEN y = -off ELSE y = fkgH - h + off
    ELSE
        IF size < w - fkU&(40) THEN w = size ELSE w = w - fkU&(40)
        off = CLNG(w * (1 - fkPart!(fkgDialogAt, .24)))
        IF s = "left" THEN x = -off ELSE x = fkgW - w + off
    END IF
    fkShadowBox x, y, w, h, 0, fkU&(9)
    fkFill x, y, w, h, fkgcFace
    b = fkU&(30)
    fkText x + fkU&(20), y + fkU&(30), fkFit$(title, fkgBold, w - fkU&(76)), fkgBold, fkgcInk
    hot = (fkInside&(x + w - b - fkU&(12), y + fkU&(14), b, b) AND fkgPopup = 0)
    IF hot THEN fkRound x + w - b - fkU&(12), y + fkU&(14), b, b, fkgRound, fkMix~&(fkgcFace, fkgcInk, .08)
    fkIcon "close", x + w - b - fkU&(12) + (b - fkU&(16)) \ 2, y + fkU&(14) + b \ 2, 0, fkgcMuted
    IF fkgPress <> 0 AND fkgPopup = 0 AND (hot <> 0 OR fkInside&(x, y, w, h) = 0) THEN DialogClose
    ColumnAt x + fkU&(20), y + fkU&(58), w - 2 * fkU&(20)
    fkgLay.bottom = y + h - fkU&(20)
    DrawerOpen% = -1
END FUNCTION

' A small box at the widget just drawn, with any widgets in it. A click beside it, Esc or
' DialogClose ends it.
'   IF Button("Colour") THEN
'       DO WHILE PopoverOpen(300, 260)
'           ink~& = ColorPicker("", ink~&)
'       LOOP
'   END IF
FUNCTION PopoverOpen% (w AS LONG, h AS LONG)
    DIM n AS LONG, x AS LONG, y AS LONG, wide AS LONG, high AS LONG, cx AS LONG, i AS LONG, up AS LONG, key AS STRING, pad AS LONG
    key = "popover/" + STR$(w) + STR$(h)
    IF fkOverTurn%(key, -1) = 0 THEN EXIT FUNCTION
    n = fkgDlgN: wide = w: high = h: pad = fkU&(14)
    IF wide > fkgW - 8 THEN wide = fkgW - 8
    IF high > fkgH - 8 THEN high = fkgH - 8
    cx = fkgKeep(fkgKeepN).lastX + fkgKeep(fkgKeepN).lastW \ 2
    x = cx - wide \ 2
    IF x + wide > fkgW - 4 THEN x = fkgW - 4 - wide
    IF x < 4 THEN x = 4
    y = fkgKeep(fkgKeepN).lastY + fkgKeep(fkgKeepN).lastH + fkU&(9)
    IF y + high > fkgH - 4 THEN
        IF fkgKeep(fkgKeepN).lastY - high - fkU&(9) >= 4 THEN y = fkgKeep(fkgKeepN).lastY - high - fkU&(9): up = -1 ELSE y = fkgH - 4 - high
    END IF
    y = y + CLNG(fkU&(8) * (1 - fkPart!(fkgDialogAt, .16)))
    fkShadowBox x, y, wide, high, fkgRound + fkU&(2), fkU&(7)
    fkBox x, y, wide, high, fkgRound + fkU&(2), fkgcFace, fkgcLine
    ' the point that shows where it belongs
    cx = fkClamp#(cx, x + fkU&(14), x + wide - fkU&(14))
    FOR i = 0 TO fkU&(6)
        IF up THEN
            fkFill cx - (fkU&(6) - i), y + high - 1 + i, 2 * (fkU&(6) - i) + 1, 1, fkgcFace
        ELSE
            fkFill cx - (fkU&(6) - i), y - i, 2 * (fkU&(6) - i) + 1, 1, fkgcFace
        END IF
    NEXT
    IF fkgPress <> 0 AND fkgPopup = 0 AND fkInside&(x, y, wide, high) = 0 THEN DialogClose
    ColumnAt x + pad, y + pad, wide - 2 * pad
    fkgLay.bottom = y + high - pad
    PopoverOpen% = -1
END FUNCTION

' The frames of a dialog, drawer or popover with this key: 0 when its loop is over. clear is
' not 0 when the window behind it stays as bright as it is.
FUNCTION fkOverTurn% (key AS STRING, clear AS LONG)
    DIM n AS LONG
    FOR n = fkgDlgN TO 1 STEP -1
        IF fkgdKey(n) = key THEN EXIT FOR
    NEXT
    IF n > 0 THEN
        ' the loop of one over it was left with EXIT DO or EXIT FUNCTION
        DO WHILE fkgDlgN > n: fkDialogLeft: LOOP
        IF fkgPopup = 0 THEN IF fkTakeKey%(27, 0) THEN fkgdDone(n) = -1
        IF fkgQuit THEN fkgdDone(n) = -1
        fkFinishFrame
        IF fkgdDone(n) THEN fkDialogEnd: EXIT FUNCTION
    ELSE
        n = fkgDlgN
        fkDialogBegin key
        IF fkgDlgN = n THEN EXIT FUNCTION ' too many over each other
        fkgdClear(fkgDlgN) = clear
    END IF
    fkDialogFrame
    fkOverTurn% = -1
END FUNCTION

' The pages of a task, one after the other: step$ names them, and buttons at the foot go back
' and forth. The value is the page, from 1; it is one more than there are when Finish is
' clicked. NextDisabled before it shuts the button that goes on.
'   IF who$ = "" THEN NextDisabled
'   page = WizardBox("Name|Place|Ready", page)
'   IF page = 1 THEN who$ = TextBox("Name", who$)
FUNCTION WizardBox& (steps AS STRING, value AS LONG)
    DIM n AS LONG, now AS LONG, bottom AS LONG, w AS LONG, id AS STRING, wait AS LONG, back AS STRING, forth AS STRING, y AS LONG, x AS LONG, lay AS fkLayoutType, changed AS LONG
    n = fkCount&(steps): wait = fkgNext.dis: fkgNext.dis = 0: id = fkgNextId
    now = fkClamp#(value, 1, n + 1)
    IF now > n THEN fkClearNext: WizardBox& = now: EXIT FUNCTION
    fkgNextId = id + "/steps"
    now = StepBar&(steps, now)
    bottom = fkgLay.bottom
    IF bottom = 0 THEN bottom = fkgH - fkgFoot - fkU&(fkgPadN)
    y = bottom - fkHi&: x = fkgLay.x + fkgLay.w
    back = fkSay$("Back"): forth = fkSay$("Next")
    IF now = n THEN forth = fkSay$("Finish")
    lay = fkgLay
    ' they are the last ones that Tab comes to
    fkgLate = -1
    w = fkSpan&(back, fkgPlainFont, LEN(back)) + 2 * fkU&(18)
    NextAt fkgLay.x, y, w: fkgNextId = id + "/back"
    IF now = 1 THEN NextDisabled
    IF Button%(back) THEN now = now - 1: changed = -1
    w = fkSpan&(forth, fkgPlainFont, LEN(forth)) + 2 * fkU&(22)
    NextAt x - w, y, w: fkgNextId = id + "/next"
    NextDisabled wait
    IF PrimaryButton%(forth) THEN now = now + 1: changed = -1
    fkgLate = 0
    fkgLay = lay
    fkgLay.bottom = y - fkGap&
    IF now <> value THEN changed = -1: FormFade
    fkgChanged = changed
    WizardBox& = now
END FUNCTION

' Two parts with a bar between them that the user drags; any of them may be divided again. way
' is "across" for two beside each other or "down", first the size of the first part at the
' start, h the height of both (0: down to the foot).
'   SplitBox "main", "across", 220
'       Label "left"
'   SplitNext
'       Label "right"
'   SplitEnd
SUB SplitBox (id AS STRING, way AS STRING, first AS LONG, OPTIONAL h AS LONG = 0)
    DIM g AS fkGroupType, high AS LONG, down AS LONG, room AS LONG, size AS LONG, b AS LONG, s AS LONG, ink AS _UNSIGNED LONG, least AS LONG, n AS LONG
    high = h: b = fkU&(11): least = fkU&(48)
    IF high <= 0 THEN high = SpaceBelow&
    fkgNextId = id
    fkGroup g, "splitbox", id, 0, high
    down = (LCASE$(way) = "down")
    room = g.w: IF down THEN room = g.h
    s = fkSlot&(fkgScope + "splitbox:" + id)
    IF fkgsLong(s) = 0 THEN fkgsLong(s) = first
    size = fkClamp#(fkgsLong(s), least, fkMost&(room - b - least, least))
    fkgNextId = id + "/bar"
    IF down THEN NextAt g.x, g.y + size, g.w, b ELSE NextAt g.x + size, g.y, b, g.h
    fkWidget "splitter", "", b, b, -1
    IF fkgActive = fkgS AND fkgDown <> 0 THEN
        n = fkgMx - g.x: IF down THEN n = fkgMy - g.y
        IF fkgPress THEN fkgGrab = n - size
        size = fkClamp#(n - fkgGrab, least, fkMost&(room - b - least, least)): fkgsLong(s) = size
    END IF
    IF fkgFocused THEN
        n = 0
        IF fkTakeKey%(19200, 0) OR fkTakeKey%(18432, 0) THEN n = -fkU&(12)
        IF fkTakeKey%(19712, 0) OR fkTakeKey%(20480, 0) THEN n = fkU&(12)
        IF n THEN size = fkClamp#(size + n, least, fkMost&(room - b - least, least)): fkgsLong(s) = size
    END IF
    ink = fkgcLine
    IF fkgHover OR fkgActive = fkgS OR (fkgFocused <> 0 AND fkgByKey <> 0) THEN ink = fkgcAccent
    IF fkgHover OR fkgActive = fkgS THEN IF down THEN fkCursor "VERTICAL" ELSE fkCursor "HORIZONTAL"
    IF down THEN fkFill g.x, fkgY + b \ 2, g.w, 2, ink ELSE fkFill fkgX + b \ 2, g.y, 2, g.h, ink
    fkGroupEnd g
    fkPush
    fkgKeepBox(fkgKeepN, 1) = g.x: fkgKeepBox(fkgKeepN, 2) = g.y: fkgKeepBox(fkgKeepN, 3) = g.w: fkgKeepBox(fkgKeepN, 4) = g.h
    fkgKeepBox(fkgKeepN, 5) = size + b: fkgKeepBox(fkgKeepN, 6) = down
    IF down THEN g.h = size ELSE g.w = size
    fkClip g.x, g.y, g.w, g.h
    ColumnAt g.x, g.y, g.w
    fkgLay.bottom = g.y + g.h
END SUB

' Goes to the second part of a SplitBox.
SUB SplitNext
    DIM n AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, size AS LONG
    n = fkgKeepN
    IF n < 1 THEN EXIT SUB
    x = fkgKeepBox(n, 1): y = fkgKeepBox(n, 2): w = fkgKeepBox(n, 3): h = fkgKeepBox(n, 4): size = fkgKeepBox(n, 5)
    IF fkgKeepBox(n, 6) THEN y = y + size: h = h - size ELSE x = x + size: w = w - size
    fkgClipX1 = fkgKeepC(n, 1): fkgClipY1 = fkgKeepC(n, 2): fkgClipX2 = fkgKeepC(n, 3): fkgClipY2 = fkgKeepC(n, 4)
    fkClip x, y, w, h
    ColumnAt x, y, w
    fkgLay.bottom = y + h
END SUB

SUB SplitEnd
    fkPop
END SUB

' A strip at the foot of the panel or window that stays there while the rest scrolls: call it
' first, and what follows it ends above it. h is its height, that of a button without it.
'   FootBox
'       RowOf 2
'       IF Button("Cancel") THEN ...
'       IF PrimaryButton("Save") THEN ...
'   FootEnd
'   ScrollBox
SUB FootBox (OPTIONAL h AS LONG = 0)
    DIM high AS LONG, bottom AS LONG, y AS LONG, x AS LONG, w AS LONG
    fkCloseRow
    x = fkgLay.x: w = fkgLay.w: high = h
    IF high <= 0 THEN high = fkHi&
    bottom = fkgLay.bottom
    IF bottom = 0 THEN bottom = fkgH - fkgFoot - fkU&(fkgPadN)
    y = bottom - high
    fkTheme
    fkFill x, y - fkU&(9), w, 1, fkgcLine
    fkgLay.bottom = y - fkU&(18)
    fkPush
    ColumnAt x, y, w
    fkgLay.bottom = bottom
    fkgLate = -1
END SUB

SUB FootEnd
    fkgLate = 0
    fkPop
END SUB

'-------------------------------------------------------------------------------
' Commands, notices and shortcuts
'-------------------------------------------------------------------------------

' All commands of a program to find by typing: SELECT CASE CommandBox("New file=Ctrl+N|Open...|
' Dark theme"). Call it in every frame; Ctrl+K opens it, and CommandOpen does. It gives the
' text of the chosen one, else "". What follows "=" is only shown.
FUNCTION CommandBox$ (commands AS STRING, OPTIONAL hint AS STRING = "")
    DIM typed AS STRING, n AS LONG, i AS LONG, k AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG, rh AS LONG, hot AS LONG, pick AS STRING, one AS STRING, keys AS STRING, p AS LONG, top AS LONG, was AS STRING, shown AS LONG, yy AS LONG
    IF fkgDlgN = 0 THEN IF fkTakeKey%(75, 2) OR fkTakeKey%(107, 2) THEN fkgAskCommand = -1
    IF fkgAskCommand = 0 THEN EXIT FUNCTION
    fkgAskCommand = 0: hot = 1
    REDIM part(1 TO 1) AS STRING
    fkSplit commands, part(), k
    REDIM list(1 TO k + 1) AS LONG
    DO WHILE fkOverTurn%("command/", 0)
        w = -fkMost&(-fkU&(520), -(fkgW - fkU&(24))): x = (fkgW - w) \ 2: rh = fkU&(34)
        ' the ones with every word that is typed
        n = 0
        FOR i = 1 TO k
            IF part(i) <> "" AND part(i) <> "-" THEN IF fkHasWords%(part(i), typed) THEN n = n + 1: list(n) = i
        NEXT
        shown = -fkMost&(-n, -fkClamp#((fkgH - fkU&(110)) \ rh, 1, 9))
        h = fkU&(64) + fkMost&(shown, 1) * rh: y = fkClamp#(fkgH \ 7, 4, fkMost&(fkgH - h - 4, 4))
        ' these keys are for the list, not for the field
        IF fkTakeKey%(20480, 0) THEN hot = hot + 1
        IF fkTakeKey%(18432, 0) THEN hot = hot - 1
        IF hot > n THEN hot = 1
        IF hot < 1 THEN hot = n
        IF fkTakeKey%(13, 0) AND hot > 0 THEN pick = part(list(hot)): DialogClose
        fkShadowBox x, y, w, h, fkU&(9), fkU&(9)
        fkBox x, y, w, h, fkU&(9), fkgcFace, fkgcLine
        NextAt x + fkU&(10), y + fkU&(10), w - 2 * fkU&(10)
        fkgNextId = "commandfield": fkgNextHint = hint
        IF hint = "" THEN fkgNextHint = fkSay$("Type a command")
        was = typed: typed = SearchBox$("", typed)
        IF fkgFocused = 0 THEN fkgFocus = fkgS
        IF typed <> was THEN hot = 1: top = 0
        fkTheme
        IF hot <= top THEN top = fkMost&(hot - 1, 0)
        IF hot > top + shown THEN top = hot - shown
        IF fkgWheel <> 0 THEN top = fkClamp#(top + SGN(fkgWheel), 0, fkMost&(n - shown, 0)): hot = fkClamp#(hot, top + 1, top + shown)
        FOR i = 1 TO shown
            yy = y + fkU&(56) + (i - 1) * rh
            one = part(list(top + i)): keys = "": p = INSTR(one, "=")
            IF p THEN keys = MID$(one, p + 1): one = LEFT$(one, p - 1)
            IF fkInside&(x, yy, w, rh) THEN
                IF fkgNow - fkgTipAt < .05 THEN hot = top + i
                IF fkgPress THEN pick = part(list(top + i)): DialogClose
            END IF
            IF hot = top + i THEN fkRound x + fkU&(6), yy, w - 2 * fkU&(6), rh, fkU&(5), fkgcSoft
            p = 0
            IF keys <> "" THEN p = fkKeyCaps&(keys, 0, 0, 0): p = fkKeyCaps&(keys, x + w - fkU&(16) - p, yy + rh \ 2, -1)
            fkText x + fkU&(18), yy + rh \ 2, fkFit$(one, fkgBody, w - p - fkU&(50)), fkgBody, fkgcInk
        NEXT
        IF n = 0 THEN fkTextIn fkSay$("Nothing found"), x, w, y + fkU&(56) + rh \ 2, fkgBody, fkgcMuted, 1
        IF fkgPress <> 0 AND fkInside&(x, y, w, h) = 0 THEN DialogClose
    LOOP
    p = INSTR(pick, "=")
    IF p THEN pick = LEFT$(pick, p - 1)
    CommandBox$ = pick
END FUNCTION

' Opens the CommandBox, for a button or another key.
SUB CommandOpen
    fkgAskCommand = -1
END SUB

' -1 when every word of what is typed is in a text.
FUNCTION fkHasWords% (text AS STRING, typed AS STRING)
    DIM i AS LONG, list AS STRING, all AS STRING
    all = LCASE$(text): list = fkSwapChar$(LCASE$(typed), " ", "|")
    FOR i = 1 TO fkCount&(list)
        IF INSTR(all, fkItem$(list, i)) = 0 THEN EXIT FUNCTION
    NEXT
    fkHasWords% = -1
END FUNCTION

' Keeps a notice for the NoticeButton, and shows it for a moment. state is "info", "ok",
' "warning" or "error". The last 50 are kept.
SUB Notify (title AS STRING, OPTIONAL text AS STRING = "", OPTIONAL state AS STRING = "info")
    DIM i AS LONG
    IF fkgNoteN = 50 THEN
        FOR i = 1 TO 49: fkgNote(i) = fkgNote(i + 1): NEXT
        fkgNoteN = 49
    END IF
    fkgNoteN = fkgNoteN + 1: fkgNoteNew = fkgNoteNew + 1
    IF fkgNoteNew > fkgNoteN THEN fkgNoteNew = fkgNoteN
    fkgNote(fkgNoteN) = fkSwapChar$(LCASE$(state), "|", " ") + "|" + LEFT$(TIME$, 5) + "|" + fkSwapChar$(title, "|", " ") + "|" + fkSwapChar$(text, "|", " ")
    ToastBox state, title
END SUB

' Notices that the user has not looked at yet.
FUNCTION NoticeCount&
    NoticeCount& = fkgNoteNew
END FUNCTION

' Forgets all notices.
SUB NoticeClear
    fkgNoteN = 0: fkgNoteNew = 0
END SUB

' A bell with the number of new notices on it; a click shows the notices of Notify.
SUB NoticeButton
    DIM i AS LONG, h AS LONG, x AS LONG, w AS LONG, y AS LONG, one AS STRING, mark AS STRING, news AS LONG, rh AS LONG
    IF fkgNextId = "" THEN fkgNextId = "noticebutton"
    i = IconButton%("bell", fkSay$("Notices"))
    IF fkgNoteNew > 0 THEN BadgeOn LTRIM$(STR$(fkgNoteNew))
    IF i = 0 THEN EXIT SUB
    news = fkgNoteNew: fkgNoteNew = 0
    DO WHILE PopoverOpen%(fkU&(340), fkU&(330))
        x = fkgLay.x: w = fkgLay.w: rh = fkU&(56)
        fkText x, fkgLay.y + fkU&(12), fkSay$("Notices"), fkgBold, fkgcInk
        IF fkgNoteN > 0 THEN
            h = fkSpan&(fkSay$("Clear"), fkgPlainFont, 40) + 2 * fkU&(18)
            NextAt x + w - h, fkgLay.y - fkU&(4), h, fkU&(30)
            IF Button%(fkSay$("Clear")) THEN NoticeClear
        END IF
        SkipDown fkU&(32)
        IF fkgNoteN = 0 THEN
            fkTextIn fkSay$("Nothing new"), x, w, fkgLay.y + fkU&(90), fkgBody, fkgcMuted, 1
        ELSE
            fkgNextId = "notices"
            ScrollBox
            LayoutGap 0
            FOR i = fkgNoteN TO 1 STEP -1
                one = fkgNote(i)
                fkPlain "notice", 0, rh
                y = fkgY: x = fkgX: w = fkgWw
                fkFill x, y + rh - 1, w, 1, fkMix~&(fkgcFace, fkgcLine, .6)
                mark = fkItem$(one, 1)
                IF mark <> "ok" AND mark <> "warning" AND mark <> "error" THEN mark = "info"
                fkIcon mark, x, y + fkU&(18), 0, fkStateInk~&(mark)
                IF i > fkgNoteN - news THEN fkDisc x + w - fkU&(6), y + fkU&(18), fkU&(4), fkgcAccent
                fkText x + fkU&(26), y + fkU&(18), fkFit$(fkItem$(one, 3), fkgBold, w - fkU&(90)), fkgBold, fkgcInk
                fkText x + w - fkU&(16) - fkSpan&(fkItem$(one, 2), fkgSmall, 5), y + fkU&(18), fkItem$(one, 2), fkgSmall, fkgcMuted
                fkText x + fkU&(26), y + fkU&(38), fkFit$(fkItem$(one, 4), fkgSmall, w - fkU&(30)), fkgSmall, fkgcMuted
            NEXT
            ScrollEnd
        END IF
    LOOP
END SUB

' A Toast with a colour and an icon: kind is "info", "ok", "warning" or "error". action is a
' button in it, such as "Undo"; ToastAction tells when it was clicked, or F8 pressed.
SUB ToastBox (kind AS STRING, text AS STRING, OPTIONAL action AS STRING = "", OPTIONAL seconds AS DOUBLE = 4)
    Toast text, seconds
    fkgToastKind = LCASE$(kind): fkgToastDo = action
END SUB

' -1 once after the button of a ToastBox was clicked.
FUNCTION ToastAction%
    ToastAction% = fkgToastHit
    fkgToastHit = 0
END FUNCTION

' A window that shows the shortcuts of a program until the user closes it; "# Files" is a
' heading: IF FormKey("F1") THEN ShortcutBox "Shortcuts", "# Files|Ctrl+N=New|Ctrl+O=Open"
SUB ShortcutBox (title AS STRING, list AS STRING)
    DIM i AS LONG, n AS LONG, one AS STRING, p AS LONG, x AS LONG, w AS LONG, h AS LONG
    n = fkCount&(list): h = fkU&(100) + n * fkU&(34)
    IF h > fkU&(520) THEN h = fkU&(520)
    DO WHILE DialogOpen%(title, fkU&(420), h)
        fkgNextId = "shortcuts"
        ScrollBox
        LayoutGap 0
        FOR i = 1 TO n
            one = fkItem$(list, i)
            IF LEFT$(one, 1) = "#" THEN
                fkTextLine "heading", LTRIM$(MID$(one, 2)), fkgBold, 38
            ELSE
                fkPlain "shortcut", 0, fkU&(34)
                x = fkgX: w = fkgWw: p = INSTR(2, one, "=")
                IF p = 0 THEN p = LEN(one) + 1
                fkText x, fkgY + fkgHh \ 2, fkFit$(MID$(one, p + 1), fkgBody, w - fkU&(150)), fkgBody, fkgcInk
                one = LEFT$(one, p - 1): p = fkKeyCaps&(one, 0, 0, 0)
                p = fkKeyCaps&(one, x + w - p - fkU&(4), fkgY + fkgHh \ 2, -1)
                fkFill x, fkgY + fkgHh - 1, w, 1, fkMix~&(fkgcFace, fkgcLine, .5)
            END IF
        NEXT
        ScrollEnd
    LOOP
END SUB

'-------------------------------------------------------------------------------
' Widgets of your own
'-------------------------------------------------------------------------------

' Keeps a text or a number for a widget from frame to frame, by any name. It is forgotten
' when the widget was not there for a long time.
SUB KeepText (id AS STRING, text AS STRING)
    DIM s AS LONG
    s = fkMine&(id): fkgsMemo(s) = text: fkgsCaret(s) = 1: fkgBusyAt = fkgNow
END SUB

FUNCTION KeptText$ (id AS STRING, OPTIONAL usual AS STRING = "")
    DIM s AS LONG
    s = fkMine&(id)
    IF fkgsCaret(s) = 0 THEN fkgsCaret(s) = 1: fkgsMemo(s) = usual
    KeptText$ = fkgsMemo(s)
END FUNCTION

SUB KeepNumber (id AS STRING, value AS DOUBLE)
    DIM s AS LONG
    s = fkMine&(id): fkgsLong(s) = value: fkgsAnchor(s) = 1: fkgBusyAt = fkgNow
END SUB

FUNCTION KeptNumber# (id AS STRING, OPTIONAL usual AS DOUBLE = 0)
    DIM s AS LONG
    s = fkMine&(id)
    IF fkgsAnchor(s) = 0 THEN fkgsAnchor(s) = 1: fkgsLong(s) = usual
    KeptNumber# = fkgsLong(s)
END FUNCTION

' The place of what is kept under a name; it may be asked for more than once in a frame.
FUNCTION fkMine& (id AS STRING)
    DIM i AS LONG, key AS STRING
    key = "kept/" + id
    FOR i = 1 TO fkgSlotN
        IF fkgsKey(i) = key THEN fkgsFrame(i) = fkgFrame: fkMine& = i: EXIT FUNCTION
    NEXT
    i = fkgSlotHint
    fkMine& = fkSlot&(key)
    fkgSlotHint = i
END FUNCTION

' The place in a list of what the last CustomBox changed: IsChanged is -1 after SetChanged,
' IsEntered after SetEntered.
SUB SetChanged (OPTIONAL flag AS LONG = -1)
    fkgChanged = (flag <> 0): fkgBusyAt = fkgNow
END SUB

SUB SetEntered (OPTIONAL flag AS LONG = -1)
    fkgSubmitted = (flag <> 0)
END SUB

'-------------------------------------------------------------------------------
' Parts that many widgets are made of
'-------------------------------------------------------------------------------

' A widget that is made of others: it takes its place, and fkChild puts the next one of its
' parts into it.
SUB fkGroup (g AS fkGroupType, kind AS STRING, text AS STRING, w AS LONG, h AS LONG)
    DIM id AS STRING
    id = fkgNextId
    IF id = "" THEN id = kind + ":" + text
    g.n = fkgGroupN + 1
    IF g.n > 12 THEN g.n = 12
    fkgGroupState(g.n) = fkgNextState: fkgGroupStyle(g.n) = fkgNextStyle
    fkPlain kind, w, h
    g.x = fkgX: g.y = fkgY: g.w = fkgWw: g.h = fkgHh: g.dis = fkgOff: g.s = 0: g.changed = 0: g.entered = 0
    fkgGroupN = g.n: fkgGroupId(g.n) = id
END SUB

SUB fkChild (g AS fkGroupType, name AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    fkgNext.at = -1: fkgNext.x = x: fkgNext.y = y
    IF w > 0 THEN fkgNext.w = w
    IF h > 0 THEN fkgNext.h = h
    IF g.dis THEN fkgNext.dis = -1
    fkgNextId = fkgGroupId(g.n) + "/" + name: fkgNextState = fkgGroupState(g.n): fkgNextStyle = fkgGroupStyle(g.n)
END SUB

' What the program asks about the last widget is about the whole again.
SUB fkGroupEnd (g AS fkGroupType)
    fkgGroupN = g.n - 1
    fkgLay.lastX = g.x: fkgLay.lastY = g.y: fkgLay.lastW = g.w: fkgLay.lastH = g.h
    fkgX = g.x: fkgY = g.y: fkgWw = g.w: fkgHh = g.h
    IF g.s THEN fkgS = g.s: fkgFocused = (fkgFocus = g.s)
    fkgChanged = g.changed: fkgSubmitted = g.entered: fkgHit = 0
    fkgHover = (fkInside&(g.x, g.y, g.w, g.h) <> 0 AND fkgPopup = 0)
END SUB

' The width of "icon:Text", "icon:" or "Text".
FUNCTION fkIconSpan& (item AS STRING)
    DIM p AS LONG, w AS LONG
    p = INSTR(item, ":")
    w = fkSpan&(MID$(item, p + 1), fkgBody, LEN(item) - p)
    IF p > 1 THEN w = w + fkU&(16): IF p < LEN(item) THEN w = w + fkU&(8)
    fkIconSpan& = w
END FUNCTION

' Draws it in the middle of w pixels.
SUB fkIconText (item AS STRING, x AS LONG, w AS LONG, y AS LONG, font AS LONG, ink AS _UNSIGNED LONG)
    DIM p AS LONG
    p = INSTR(item, ":")
    IF p > 0 THEN fkIconWord LEFT$(item, p - 1), MID$(item, p + 1), x, w, y, font, ink ELSE fkIconWord "", item, x, w, y, font, ink
END SUB

SUB fkIconWord (mark AS STRING, text AS STRING, x AS LONG, w AS LONG, y AS LONG, font AS LONG, ink AS _UNSIGNED LONG)
    DIM room AS LONG, show AS STRING, at AS LONG
    IF mark <> "" THEN room = fkU&(16): IF text <> "" THEN room = fkU&(24)
    show = fkFit$(text, font, w - room - fkU&(6))
    at = x + (w - room - fkSpan&(show, font, LEN(show))) \ 2
    IF mark <> "" THEN fkIcon mark, at, y, 0, ink
    fkText at + room, y, show, font, ink
END SUB

' The small arrow of a field that opens.
SUB fkArrow (cx AS LONG, cy AS LONG)
    fkStroke cx - fkU&(4), cy - fkU&(2), cx, cy + fkU&(2), fkgPx / 18, fkgcMuted
    fkStroke cx, cy + fkU&(2), cx + fkU&(4), cy - fkU&(2), fkgPx / 18, fkgcMuted
END SUB

' The first letters of the first two words. A Thai vowel that is written before its letter
' is not one.
FUNCTION fkFirstLetters$ (text AS STRING)
    DIM p AS LONG, c AS LONG, n AS LONG, r AS STRING, start AS LONG
    p = 1: start = -1
    DO WHILE p <= LEN(text) AND n < 2
        c = fkChar&(text, p)
        IF c = 32 OR c = 45 THEN
            start = -1
        ELSEIF start <> 0 AND fkIsMark&(c) = 0 AND (c < &HE40 OR c > &HE44) THEN
            IF c < 128 THEN r = r + UCASE$(CHR$(c)) ELSE r = r + fkUtf8$(c)
            n = n + 1: start = 0
        END IF
        p = p + fkgCpLen
    LOOP
    fkFirstLetters$ = r
END FUNCTION

' A list without its item number index.
FUNCTION fkWithout$ (list AS STRING, index AS LONG)
    DIM i AS LONG, r AS STRING, n AS LONG
    REDIM part(1 TO 1) AS STRING
    fkSplit list, part(), n
    FOR i = 1 TO n
        IF i <> index THEN
            IF r <> "" THEN r = r + "|"
            r = r + part(i)
        END IF
    NEXT
    fkWithout$ = r
END FUNCTION

' A list with item a at the place b.
FUNCTION fkMoveItem$ (list AS STRING, a AS LONG, b AS LONG)
    DIM i AS LONG, r AS STRING, n AS LONG, keep AS STRING
    REDIM part(1 TO 1) AS STRING
    fkSplit list, part(), n
    IF a < 1 OR b < 1 OR a > n OR b > n THEN fkMoveItem$ = list: EXIT FUNCTION
    keep = part(a)
    IF a < b THEN
        FOR i = a TO b - 1: part(i) = part(i + 1): NEXT
    ELSE
        FOR i = a TO b + 1 STEP -1: part(i) = part(i - 1): NEXT
    END IF
    part(b) = keep
    FOR i = 1 TO n
        IF i > 1 THEN r = r + "|"
        r = r + part(i)
    NEXT
    fkMoveItem$ = r
END FUNCTION

' A few pixels of an image, to notice that there is another picture in it.
FUNCTION fkGlance$ (image AS LONG)
    DIM i AS LONG, was AS LONG, r AS STRING, w AS LONG, h AS LONG
    was = _SOURCE: w = _WIDTH(image): h = _HEIGHT(image)
    _SOURCE image
    FOR i = 1 TO 6
        r = r + HEX$(POINT(w * i \ 7, h * ((i * 3) MOD 7) \ 7))
    NEXT
    _SOURCE was
    fkGlance$ = STR$(w) + STR$(h) + r
END FUNCTION

' The middle of an image as a circle of d pixels.
SUB fkRoundPicture (image AS LONG, img AS LONG, d AS LONG)
    DIM w AS LONG, h AS LONG, m AS LONG, x AS LONG, y AS LONG, c AS SINGLE, was AS LONG, wasTo AS LONG, ink AS _UNSIGNED LONG, plain AS LONG
    w = _WIDTH(image): h = _HEIGHT(image): m = w
    IF h < m THEN m = h
    plain = _NEWIMAGE(d, d, 32)
    _PUTIMAGE (0, 0)-(d - 1, d - 1), image, plain, ((w - m) \ 2, (h - m) \ 2)-((w - m) \ 2 + m - 1, (h - m) \ 2 + m - 1)
    was = _SOURCE: wasTo = _DEST
    _SOURCE plain: _DEST img
    _DONTBLEND img
    FOR y = 0 TO d - 1
        FOR x = 0 TO d - 1
            c = d / 2 + .5 - SQR((x + .5 - d / 2) ^ 2 + (y + .5 - d / 2) ^ 2)
            IF c > 1 THEN c = 1
            IF c > 0 THEN ink = POINT(x, y): PSET (x, y), _RGBA32(_RED32(ink), _GREEN32(ink), _BLUE32(ink), _ALPHA32(ink) * c)
        NEXT
    NEXT
    _BLEND img
    _SOURCE was: _DEST wasTo
    _FREEIMAGE plain
END SUB
