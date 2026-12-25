'===============================================================================
' formkit_data ('$IMPORT:'formkit_data')
'===============================================================================
' Tables, trees, boards and months for formkit: DataBox TreeTable CheckTreeBox
' PropertyBox TransferBox OrderBox KanbanBox MonthBox. It is a part of formkit_more.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_data'
'
' Names that start with fk are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit_widgets'
' for the order of Thai words in sorted tables
'$IMPORT:'siamtext_kit'

' tables with options, and the event clicked in a month
DIM SHARED fkgDataAge AS LONG, fkgMonthEvent AS LONG

'-------------------------------------------------------------------------------
' Tables with more in them
'-------------------------------------------------------------------------------

' A TableBox that sorts, finds and more. heads is as there, and "=" says what a column shows:
'   "Name|Qty:60>|Share:120=bar|State=badge|Ready:60=tick|Trend=spark|Stars=stars"
' options are words, any of these together:
'   "sort"      a click on a heading sorts by it      "filter"    a field above it that finds rows
'   "resize"    the edge of a heading can be dragged  "move"      headings can be dragged elsewhere
'   "ticks"     a box to tick in every row            "multi"     Ctrl and Shift choose more rows
'   "pages:20"  20 rows at a time                     "stripes"   every second row is darker
' marks is changed: "1" for each row that is ticked or chosen, as in CheckListBox. A cell may
' start with a style of its own: "{text:#C62828 fill:#FFEBEE icon:warning font:bold}12".
' The value is the row in cells(), however it is sorted. Keys: arrows, PgUp and PgDn; left and
' right choose a column, Ctrl+Up and Ctrl+Down sort by it, Ctrl+Left and Ctrl+Right move it,
' Shift+Left and Shift+Right make it narrower and wider, Space ticks, Ctrl+A ticks all.
FUNCTION DataBox& (heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG, OPTIONAL options AS STRING = "", OPTIONAL marks AS STRING = "")
    DataBox& = fkData&("databox", heads, cells(), count, value, options, marks)
END FUNCTION

' After the program changed cells() of a sorted or filtered DataBox with more than 2000 cells;
' in a smaller one that is noticed.
SUB DataRefresh
    fkgDataAge = fkgDataAge + 1
END SUB

' A table whose first column is a tree: spaces in front of it say how deep a row is, as in
' TreeBox. Left and right close and open a row.
FUNCTION TreeTable& (heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG, OPTIONAL options AS STRING = "", OPTIONAL marks AS STRING = "")
    TreeTable& = fkData&("treetable", heads, cells(), count, value, options + " tree", marks)
END FUNCTION

' A tree with a box to tick before every item: ticks$ = CheckTreeBox(items$(), count, ticks$).
' A tick on a part ticks all in it; a part of which only some are ticked has a line.
FUNCTION CheckTreeBox$ (items() AS STRING, count AS LONG, value AS STRING)
    DIM i AS LONG, j AS LONG, first AS LONG, now AS STRING, was AS STRING, row AS LONG, s AS LONG, all AS LONG, n AS LONG
    first = LBOUND(items): n = fkMost&(count, 0)
    REDIM cells(1 TO n + 1, 1 TO 1) AS STRING, depth(1 TO n + 2) AS LONG
    FOR i = 1 TO n
        cells(i, 1) = items(first + i - 1): depth(i) = LEN(cells(i, 1)) - LEN(LTRIM$(cells(i, 1)))
    NEXT
    depth(n + 1) = -1
    now = LEFT$(value + STRING$(n, "0"), n): was = now
    IF fkgNextId = "" THEN fkgNextId = "checktreebox"
    s = fkSlot&(fkgScope + "tick/" + fkgNextId)
    IF fkgFresh THEN fkgsCaret(s) = 0
    row = fkData&("checktreebox", "", cells(), n, fkgsCaret(s), "tree ticks half", now)
    fkgsCaret(s) = row
    fkgChanged = 0
    FOR i = 1 TO n
        IF MID$(now, i, 1) <> MID$(was, i, 1) THEN
            fkgChanged = -1
            FOR j = i + 1 TO n
                IF depth(j) <= depth(i) THEN EXIT FOR
                MID$(now, j, 1) = MID$(now, i, 1)
            NEXT
            EXIT FOR
        END IF
    NEXT
    ' a part is ticked when all in it are
    FOR i = n TO 1 STEP -1
        IF depth(i + 1) > depth(i) THEN
            all = -1
            FOR j = i + 1 TO n
                IF depth(j) <= depth(i) THEN EXIT FOR
                IF MID$(now, j, 1) <> "1" THEN all = 0: EXIT FOR
            NEXT
            MID$(now, i, 1) = CHR$(48 + ABS(all))
        END IF
    NEXT
    CheckTreeBox$ = now
END FUNCTION

' All tables with options. marks is one letter for every row.
FUNCTION fkData& (kind AS STRING, heads AS STRING, cells() AS STRING, count AS LONG, value AS LONG, options AS STRING, marks AS STRING)
    DIM g AS fkGroupType, s AS LONG, v AS LONG, o AS STRING, now AS LONG, first AS LONG, col AS LONG, cols AS LONG, i AS LONG, j AS LONG, k AS LONG, n AS LONG
    DIM find AS STRING, pages AS LONG, page AS LONG, perPage AS LONG, top AS LONG, foot AS LONG, rh AS LONG, hh AS LONG, x AS LONG, y AS LONG, p AS LONG, one AS STRING
    DIM cw(1 TO 64) AS LONG, cr(1 TO 64) AS LONG, cn(1 TO 64) AS STRING, ck(1 TO 64) AS STRING, cx(1 TO 65) AS LONG, co(1 TO 64) AS LONG, used AS LONG, free AS LONG, room AS LONG
    DIM tree AS LONG, ticks AS LONG, multi AS LONG, half AS LONG, sorts AS LONG, view AS STRING, sign AS STRING, bodyY AS LONG, bodyH AS LONG, from AS LONG, shown AS LONG, row AS LONG, was AS LONG
    DIM c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, cur AS LONG, tickW AS LONG, hot AS LONG, depth AS LONG, deeper AS LONG, state AS LONG, had AS STRING, ink AS _UNSIGNED LONG, flip AS LONG, move AS LONG, enter AS LONG, header AS LONG, anchor AS LONG
    o = " " + LCASE$(options) + " "
    tree = INSTR(o, " tree "): ticks = INSTR(o, " ticks "): multi = INSTR(o, " multi "): half = INSTR(o, " half "): sorts = INSTR(o, " sort ")
    IF tree THEN sorts = 0
    p = INSTR(o, " pages:"): IF p > 0 AND tree = 0 THEN perPage = fkClamp#(VAL(MID$(o, p + 7)), 1, 100000)
    first = LBOUND(cells, 1): col = LBOUND(cells, 2): n = fkMost&(count, 0)
    IF n > UBOUND(cells, 1) - first + 1 THEN n = UBOUND(cells, 1) - first + 1
    had = marks: marks = LEFT$(marks + STRING$(n, "0"), n)
    fkGroup g, kind, heads, 0, fkU&(260)
    v = fkSlot&(fkgScope + "view/" + fkgGroupId(g.n))
    top = g.y
    IF INSTR(o, " filter ") > 0 AND tree = 0 THEN
        fkChild g, "find", g.x, g.y, 0, 0
        fkgNext.w = -fkMost&(-g.w, -fkU&(280))
        i = fkSlot&(fkgScope + "find/" + fkgGroupId(g.n))
        one = SearchBox$("", fkgsMemo(i))
        fkgsMemo(i) = one: find = LCASE$(LTRIM$(RTRIM$(one)))
        top = top + fkHi& + fkU&(8)
    END IF
    IF perPage THEN foot = fkHi& + fkU&(8)
    ' the columns: their order and width are kept, 8 bytes for each
    cols = fkCount&(heads)
    IF heads = "" THEN cols = 1
    IF cols > 64 THEN cols = 64
    IF cols > UBOUND(cells, 2) - col + 1 THEN cols = UBOUND(cells, 2) - col + 1
    fkChild g, "rows", g.x, top, g.w, fkMost&(g.y + g.h - top - foot, fkU&(60))
    fkWidget kind, heads, 0, fkU&(200), -1
    s = fkgS
    IF LEN(fkgsMemo(s)) <> cols * 8 THEN
        one = ""
        FOR j = 1 TO cols: one = one + MKL$(j) + MKL$(0): NEXT
        fkgsMemo(s) = one
    END IF
    IF ticks THEN tickW = fkU&(34)
    FOR j = 1 TO cols
        co(j) = CVL(MID$(fkgsMemo(s), j * 8 - 7, 4))
        one = fkItem$(heads, co(j))
        p = INSTR(one, "=")
        IF p THEN ck(j) = LCASE$(MID$(one, p + 1)): one = LEFT$(one, p - 1)
        IF RIGHT$(one, 1) = ">" THEN cr(j) = -1: one = LEFT$(one, LEN(one) - 1)
        p = INSTR(one, ":")
        IF p THEN cw(j) = fkU&(VAL(MID$(one, p + 1))): one = LEFT$(one, p - 1)
        IF CVL(MID$(fkgsMemo(s), j * 8 - 3, 4)) > 0 THEN cw(j) = CVL(MID$(fkgsMemo(s), j * 8 - 3, 4))
        IF cw(j) > 0 THEN used = used + cw(j) ELSE free = free + 1
        cn(j) = one
    NEXT
    room = fkgWw - fkU&(12) - used - tickW
    IF room < free * fkU&(40) THEN room = free * fkU&(40)
    p = 0: cx(1) = fkgX + fkU&(2) + tickW
    FOR j = 1 TO cols
        IF cw(j) <= 0 THEN p = p + 1: cw(j) = (room * p) \ free - (room * (p - 1)) \ free
        cx(j + 1) = cx(j) + cw(j)
    NEXT
    rh = fkRh&: hh = fkU&(30)
    IF heads = "" THEN hh = fkU&(4)
    ' the rows that are shown, in their order: 4 bytes for each. fkgsFrom is the column it is
    ' sorted by, below 0 from high to low
    IF tree THEN
        view = fkTreeView$(cells(), n, LEFT$(fkgsMemo(v) + STRING$(n, "0"), n))
        fkgsMemo(v) = LEFT$(fkgsMemo(v) + STRING$(n, "0"), n)
    ELSEIF find <> "" OR fkgsFrom(v) <> 0 THEN
        sign = STR$(n) + STR$(fkgsFrom(v)) + STR$(fkgDataAge) + CHR$(0) + find + CHR$(0)
        IF n * cols <= 2000 THEN sign = sign + STR$(fkCellSum#(cells(), n, cols)) + CHR$(0)
        IF LEFT$(fkgsMemo(v), LEN(sign)) <> sign THEN fkgsMemo(v) = sign + fkView$(cells(), n, cols, find, CLNG(fkgsFrom(v)))
        view = MID$(fkgsMemo(v), LEN(sign) + 1)
    END IF
    shown = n
    IF tree <> 0 OR find <> "" OR fkgsFrom(v) <> 0 THEN shown = LEN(view) \ 4
    ' where the chosen row is among them
    IF value >= first AND value < first + n THEN
        row = value - first + 1
        IF shown < n OR LEN(view) > 0 THEN
            i = fkgsCaret(v): row = 0
            IF i >= 1 AND i <= shown THEN IF CVL(MID$(view, i * 4 - 3, 4)) = value - first + 1 THEN row = i
            IF row = 0 THEN
                FOR i = 1 TO shown
                    IF CVL(MID$(view, i * 4 - 3, 4)) = value - first + 1 THEN row = i: EXIT FOR
                NEXT
            END IF
        END IF
    END IF
    from = 0: pages = 1
    IF perPage THEN
        pages = fkMost&((shown + perPage - 1) \ perPage, 1)
        ' the page of the chosen row, when that is another one than before
        IF row > 0 AND value <> fkgsLong(v) THEN fkgsAnchor(v) = (row - 1) \ perPage
        fkgsAnchor(v) = fkClamp#(fkgsAnchor(v), 0, pages - 1): from = fkgsAnchor(v) * perPage
    END IF
    k = shown - from
    IF perPage > 0 AND k > perPage THEN k = perPage
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    ' headings: to sort, to drag their edge, to move
    cur = fkClamp#(fkgsCaret(s), 0, cols)
    IF hh > fkU&(4) THEN
        FOR j = 1 TO cols
            IF fkOver%(cx(j), fkgY, cw(j), hh) THEN hot = j
            IF INSTR(o, " resize ") > 0 AND j < cols AND ABS(fkgMx - cx(j + 1)) <= fkU&(4) AND fkgHover <> 0 AND fkgMy < fkgY + hh THEN hot = -j: EXIT FOR
        NEXT
        IF hot < 0 THEN fkCursor "HORIZONTAL"
        IF fkgPress <> 0 AND hot <> 0 THEN fkgPart = 3: fkgGrab = fkgMx: fkgsAnchor(s) = hot
        IF fkgActive = s AND fkgPart = 3 THEN
            j = fkgsAnchor(s)
            IF j < 0 THEN
                IF fkgDown THEN move = fkgMx - fkgGrab: j = -j: i = 1: fkgGrab = fkgMx
            ELSEIF INSTR(o, " move ") > 0 AND fkgDown <> 0 AND ABS(fkgMx - fkgGrab) > 6 THEN
                fkCursor "LINK"
                FOR k = 1 TO cols
                    IF k <> j AND fkgMx >= cx(k) AND fkgMx < cx(k + 1) THEN
                        ' only when it would be under the mouse then
                        IF (k > j AND fkgMx > cx(k + 1) - cw(j)) OR (k < j AND fkgMx < cx(k) + cw(j)) THEN fkgsMemo(s) = fkMoveBytes$(fkgsMemo(s), j, k): fkgsAnchor(s) = k: fkgMovedA = j: fkgMovedB = k: cur = k
                    END IF
                NEXT
                fkgGrab = -99999
            ELSEIF fkgRelease <> 0 AND hot = j AND ABS(fkgMx - fkgGrab) <= 6 THEN
                header = co(j): cur = j
                IF sorts THEN enter = -2
            END IF
            k = shown - from
            IF perPage > 0 AND k > perPage THEN k = perPage
        END IF
        IF fkgFocused AND cols > 0 THEN
            IF tree = 0 THEN
                IF fkTakeKey%(19200, 0) AND cur > 1 THEN cur = cur - 1
                IF fkTakeKey%(19712, 0) AND cur < cols THEN cur = cur + 1
            END IF
            IF cur > 0 THEN
                IF sorts THEN
                    IF fkTakeKey%(18432, 2) THEN fkgsFrom(v) = co(cur)
                    IF fkTakeKey%(20480, 2) THEN fkgsFrom(v) = -co(cur)
                END IF
                IF INSTR(o, " move ") THEN
                    IF fkTakeKey%(19200, 2) AND cur > 1 THEN fkgsMemo(s) = fkMoveBytes$(fkgsMemo(s), cur, cur - 1): fkgMovedA = cur: cur = cur - 1: fkgMovedB = cur
                    IF fkTakeKey%(19712, 2) AND cur < cols THEN fkgsMemo(s) = fkMoveBytes$(fkgsMemo(s), cur, cur + 1): fkgMovedA = cur: cur = cur + 1: fkgMovedB = cur
                END IF
                IF INSTR(o, " resize ") > 0 AND cur < cols THEN
                    IF fkTakeKey%(19200, 1) THEN i = 1: j = cur: move = -fkU&(10)
                    IF fkTakeKey%(19712, 1) THEN i = 1: j = cur: move = fkU&(10)
                END IF
            END IF
        END IF
        IF move <> 0 AND j >= 1 AND j < cols THEN
            ' what one column wins its neighbour loses
            move = fkClamp#(move, fkU&(30) - cw(j), cw(j + 1) - fkU&(30))
            IF cw(j) + move >= fkU&(30) THEN
                cw(j) = cw(j) + move: cw(j + 1) = cw(j + 1) - move: cx(j + 1) = cx(j + 1) + move
                one = fkgsMemo(s)
                MID$(one, j * 8 - 3, 4) = MKL$(cw(j)): MID$(one, j * 8 + 5, 4) = MKL$(cw(j + 1))
                fkgsMemo(s) = one
            END IF
        END IF
        IF enter = -2 THEN
            ' the first click sorts up, the next down, the third not at all
            i = co(cur)
            IF fkgsFrom(v) = i THEN
                fkgsFrom(v) = -i
            ELSEIF fkgsFrom(v) = -i THEN
                fkgsFrom(v) = 0
            ELSE
                fkgsFrom(v) = i
            END IF
            enter = 0: fkgBusyAt = fkgNow
        END IF
    END IF
    fkgsCaret(s) = cur
    bodyY = fkgY + hh: bodyH = fkgHh - hh - fkU&(4)
    ' rows
    i = row - from
    IF i < 1 OR i > k THEN i = 0
    was = i
    i = fkRows&(i, 1, k, rh, bodyY, bodyH)
    IF i > 0 AND i <> was THEN row = from + i
    now = value
    IF row > 0 THEN fkgsCaret(v) = row
    IF i > 0 AND i <> was THEN now = first - 1 + fkViewRow&(view, row)
    enter = fkgSubmitted
    IF now < first THEN now = first - 1
    ' the line of the mouse and of the tree
    top = fkgsScroll(s)
    j = 0
    IF fkgPress <> 0 AND fkgHover <> 0 AND fkgPart = 0 AND fkgMy >= bodyY AND fkgMy < bodyY + bodyH THEN j = (fkgMy - bodyY + top) \ rh + 1: IF j > k THEN j = 0
    IF j > 0 THEN j = fkViewRow&(view, from + j)
    IF tree <> 0 AND now >= first THEN
        i = now - first + 1
        depth = fkDepth&(cells(first + i - 1, col)): deeper = 0
        IF i < n THEN deeper = (fkDepth&(cells(first + i, col)) > depth)
        IF fkgFocused THEN
            IF fkTakeKey%(19712, 0) AND deeper <> 0 THEN
                IF MID$(fkgsMemo(v), i, 1) = "1" THEN flip = i ELSE now = now + 1
            ELSEIF fkTakeKey%(19200, 0) THEN
                IF deeper <> 0 AND MID$(fkgsMemo(v), i, 1) = "0" THEN
                    flip = i
                ELSE
                    FOR p = i - 1 TO 1 STEP -1
                        IF fkDepth&(cells(first + p - 1, col)) < depth THEN now = first + p - 1: EXIT FOR
                    NEXT
                END IF
            END IF
        END IF
        x = cx(1) + fkU&(6) + depth * fkU&(18)
        IF j = i AND deeper <> 0 AND fkgMx >= x - fkU&(4) AND fkgMx < x + fkU&(18) THEN flip = i: j = 0
        IF enter <> 0 AND fkgPress <> 0 AND flip = 0 AND deeper <> 0 AND ticks = 0 THEN flip = i
        IF flip THEN one = fkgsMemo(v): MID$(one, flip, 1) = CHR$(97 - ASC(one, flip)): fkgsMemo(v) = one: fkgBusyAt = fkgNow
    END IF
    ' ticks, and more than one row
    anchor = fkgsTo(v)
    IF n > 0 AND (ticks <> 0 OR multi <> 0) AND fkgCur.readOnly = 0 THEN
        p = now - first + 1
        IF ticks <> 0 AND j > 0 AND fkgMx < cx(1) THEN
            fkFlip marks, j: j = 0
        ELSEIF multi <> 0 AND j > 0 THEN
            IF (fkgMod AND 2) THEN
                fkFlip marks, j
            ELSEIF (fkgMod AND 1) <> 0 AND anchor > 0 THEN
                marks = STRING$(n, "0")
                FOR i = -fkMost&(-anchor, -row) TO fkMost&(anchor, row)
                    IF i <= shown THEN MID$(marks, fkViewRow&(view, i), 1) = "1"
                NEXT
            ELSE
                IF ticks = 0 THEN marks = STRING$(n, "0"): MID$(marks, j, 1) = "1"
            END IF
            IF (fkgMod AND 1) = 0 THEN fkgsTo(v) = row
        ELSEIF multi <> 0 AND ticks = 0 AND fkgPress = 0 AND now <> value AND p >= 1 AND fkgFocused <> 0 THEN
            marks = STRING$(n, "0"): MID$(marks, p, 1) = "1": fkgsTo(v) = row
        END IF
        IF fkgFocused THEN
            IF p >= 1 THEN IF fkTakeKey%(32, 0) THEN fkFlip marks, p
            IF fkShortcut&("Ctrl+A") THEN
                state = (INSTR(marks, "0") > 0)
                FOR i = 1 TO shown: MID$(marks, fkViewRow&(view, i), 1) = CHR$(48 + ABS(state)): NEXT
            END IF
        END IF
        ' the box in the heading is for all that are shown
        IF ticks <> 0 AND hh > fkU&(4) AND fkgPress <> 0 THEN
            IF fkOver%(fkgX, fkgY, tickW, hh) THEN
                state = (INSTR(marks, "0") > 0)
                FOR i = 1 TO shown: MID$(marks, fkViewRow&(view, i), 1) = CHR$(48 + ABS(state)): NEXT
            END IF
        END IF
    END IF
    ' the headings
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    IF hh > fkU&(4) THEN
        fkClip fkgX + 1, fkgY + 1, fkgWw - 2, hh
        IF ticks THEN fkTick fkgX + fkU&(10), fkgY + (hh - fkU&(16)) \ 2, fkU&(16), fkU&(4), ABS(n > 0 AND INSTR(marks, "0") = 0)
        FOR j = 1 TO cols
            x = cx(j)
            IF hot = j THEN fkFill x, fkgY + fkU&(3), cw(j), hh - fkU&(5), fkMix~&(fkgcFace, fkgcInk, .06)
            IF fkgActive = s AND fkgPart = 3 AND fkgsAnchor(s) = j AND fkgGrab = -99999 THEN fkFill x, fkgY + 1, cw(j), hh - 2, fkgcSoft
            IF fkgFocused <> 0 AND fkgByKey <> 0 AND cur = j THEN fkFill x + fkU&(4), fkgY + hh - fkU&(4), cw(j) - fkU&(8), fkU&(2), fkgcAccent
            room = 0
            IF ABS(fkgsFrom(v)) = co(j) THEN room = fkU&(15)
            one = fkFit$(cn(j), fkgSmall, cw(j) - fkU&(18) - room)
            p = x + fkU&(10)
            IF cr(j) THEN p = x + cw(j) - fkU&(10) - room - fkSpan&(one, fkgSmall, LEN(one))
            ink = fkgcMuted
            IF room THEN ink = fkgcAccent
            fkText p, fkgY + hh \ 2, one, fkgSmall, ink
            IF room THEN fkIconAt fkItem$("up|down", 1 + ABS(fkgsFrom(v) < 0)), p + fkSpan&(one, fkgSmall, LEN(one)) + fkU&(3), fkgY + hh \ 2, fkU&(12), ink
            IF j < cols AND INSTR(o, " resize ") > 0 THEN fkFill x + cw(j) - 1, fkgY + fkU&(8), 1, hh - 2 * fkU&(8), fkgcLine
        NEXT
        fkFill fkgX + 1, fkgY + hh - 1, fkgWw - 2, 1, fkgcLine
        fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    END IF
    ' only the rows in sight are drawn
    fkClip fkgX + 1, bodyY, fkgWw - 2, bodyH
    FOR i = top \ rh TO k - 1
        y = bodyY + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        p = fkViewRow&(view, from + i + 1)
        IF INSTR(o, " stripes ") > 0 AND (i AND 1) = 1 THEN fkFill fkgX + 1, y, fkgWw - 2 - fkgBar, rh, fkMix~&(fkgcFace, fkgcInk, .03)
        fkRowBack y, rh, (first + p - 1 = now OR (multi <> 0 AND ticks = 0 AND MID$(marks, p, 1) = "1"))
        IF ticks THEN
            fkTick fkgX + fkU&(10), y + (rh - fkU&(16)) \ 2, fkU&(16), fkU&(4), ABS(MID$(marks, p, 1) = "1")
            IF half THEN IF fkSomeIn%(cells(), marks, p, n) THEN fkFill fkgX + fkU&(14), y + rh \ 2 - 1, fkU&(8), 2, fkgcAccent
        END IF
        FOR j = 1 TO cols
            x = 0
            IF tree <> 0 AND co(j) = 1 THEN
                depth = fkDepth&(cells(first + p - 1, col)): x = fkU&(4) + depth * fkU&(18)
                IF p < n THEN IF fkDepth&(cells(first + p, col)) > depth THEN fkIcon fkItem$("down|right", 1 + ABS(MID$(fkgsMemo(v), p, 1) = "1")), cx(j) + x, y + rh \ 2, 0, fkgcMuted
                x = x + fkU&(12)
                fkCell LTRIM$(cells(first + p - 1, col)), ck(j), cx(j) + x, y, cw(j) - x, rh, cr(j)
            ELSE
                fkCell cells(first + p - 1, col + co(j) - 1), ck(j), cx(j), y, cw(j), rh, cr(j)
            END IF
        NEXT
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    IF shown = 0 THEN
        one = fkgCurHint
        IF one = "" AND find <> "" THEN one = fkSay$("Nothing found")
        fkTextIn one, fkgX, fkgWw, bodyY + bodyH \ 2, fkgBody, fkgcMuted, 1
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkgsLong(v) = now
    IF perPage THEN
        i = shown
        fkChild g, "pages", g.x, g.y + g.h - fkHi&, fkMost&(g.w - fkU&(110), fkU&(120)), fkHi&
        page = PageBar&(fkgsAnchor(v) + 1, pages)
        fkTheme
        one = fkCommas$(i)
        fkText g.x + g.w - fkSpan&(one, fkgSmall, LEN(one)), g.y + g.h - fkHi& \ 2, one, fkgSmall, fkgcMuted
        IF page <> fkgsAnchor(v) + 1 THEN fkgsAnchor(v) = page - 1: fkgsScroll(s) = 0
    END IF
    g.s = s: g.changed = (now <> value OR marks <> LEFT$(had + STRING$(n, "0"), n)): g.entered = enter
    i = fkgMovedA: p = fkgMovedB
    fkGroupEnd g
    fkgHeader = header: fkgMovedA = i: fkgMovedB = p
    fkData& = now
END FUNCTION

' The row of cells(), from 1, that stands at a place of the view; an empty view is all.
FUNCTION fkViewRow& (view AS STRING, place AS LONG)
    fkViewRow& = place
    IF LEN(view) >= place * 4 AND place > 0 THEN fkViewRow& = CVL(MID$(view, place * 4 - 3, 4))
END FUNCTION

FUNCTION fkDepth& (text AS STRING)
    fkDepth& = LEN(text) - LEN(LTRIM$(text))
END FUNCTION

SUB fkFlip (marks AS STRING, i AS LONG)
    IF i >= 1 AND i <= LEN(marks) THEN IF MID$(marks, i, 1) = "1" THEN MID$(marks, i, 1) = "0" ELSE MID$(marks, i, 1) = "1"
END SUB

' -1 when some row inside row p of a tree is ticked, but not p.
FUNCTION fkSomeIn% (cells() AS STRING, marks AS STRING, p AS LONG, n AS LONG)
    DIM i AS LONG, f AS LONG, c AS LONG, d AS LONG
    IF MID$(marks, p, 1) = "1" THEN EXIT FUNCTION
    f = LBOUND(cells, 1): c = LBOUND(cells, 2): d = fkDepth&(cells(f + p - 1, c))
    FOR i = p + 1 TO n
        IF fkDepth&(cells(f + i - 1, c)) <= d THEN EXIT FUNCTION
        IF MID$(marks, i, 1) = "1" THEN fkSomeIn% = -1: EXIT FUNCTION
    NEXT
END FUNCTION

' The rows of a tree that are not in a closed part; shut has "1" for those that are closed.
FUNCTION fkTreeView$ (cells() AS STRING, n AS LONG, shut AS STRING)
    DIM i AS LONG, f AS LONG, c AS LONG, d AS LONG, hidden AS LONG, r AS STRING, m AS LONG
    f = LBOUND(cells, 1): c = LBOUND(cells, 2): hidden = -1
    r = SPACE$(n * 4)
    FOR i = 1 TO n
        d = fkDepth&(cells(f + i - 1, c))
        IF hidden >= 0 AND d <= hidden THEN hidden = -1
        IF hidden < 0 THEN
            m = m + 1: MID$(r, m * 4 - 3, 4) = MKL$(i)
            IF ASC(shut, i) = 49 THEN hidden = d
        END IF
    NEXT
    fkTreeView$ = LEFT$(r, m * 4)
END FUNCTION

' A number that changes with the cells.
FUNCTION fkCellSum# (cells() AS STRING, n AS LONG, cols AS LONG)
    DIM i AS LONG, j AS LONG, k AS LONG, f AS LONG, c AS LONG, h AS LONG, sum AS DOUBLE
    f = LBOUND(cells, 1): c = LBOUND(cells, 2)
    FOR i = 0 TO n - 1
        FOR j = 0 TO cols - 1
            h = (h * 31 + LEN(cells(f + i, c + j)) + 7) MOD 1000003
            FOR k = 1 TO LEN(cells(f + i, c + j))
                h = (h * 131 + ASC(cells(f + i, c + j), k)) MOD 1000003
            NEXT
        NEXT
        sum = sum + h * (i + 1#)
    NEXT
    fkCellSum# = sum
END FUNCTION

' The rows that have the text find in a cell, sorted by a column; by < 0 is from high to low.
FUNCTION fkView$ (cells() AS STRING, n AS LONG, cols AS LONG, find AS STRING, by AS LONG)
    DIM i AS LONG, j AS LONG, m AS LONG, f AS LONG, c AS LONG, r AS STRING, a AS LONG, b AS LONG, size AS LONG, k AS LONG, q AS LONG, middle AS LONG, last AS LONG, one AS STRING, less AS LONG, back AS LONG
    f = LBOUND(cells, 1): c = LBOUND(cells, 2)
    IF n < 1 THEN EXIT FUNCTION
    REDIM list(1 TO n) AS LONG, other(1 TO n) AS LONG
    FOR i = 1 TO n
        IF find = "" THEN
            m = m + 1: list(m) = i
        ELSE
            FOR j = 0 TO cols - 1
                IF INSTR(LCASE$(fkCellText$(cells(f + i - 1, c + j))), find) THEN m = m + 1: list(m) = i: EXIT FOR
            NEXT
        END IF
    NEXT
    IF by <> 0 AND m > 1 THEN
        ' numbers come before words, and words in the order of the dictionary
        REDIM words(1 TO n) AS STRING, num(1 TO n) AS DOUBLE, isNum(1 TO n) AS LONG
        FOR i = 1 TO m
            one = LTRIM$(RTRIM$(fkCellText$(cells(f + list(i) - 1, c + ABS(by) - 1))))
            isNum(list(i)) = fkIsAmount%(one, num(list(i)))
            IF isNum(list(i)) = 0 AND one <> "" THEN words(list(i)) = stSortKey$(LCASE$(one))
        NEXT
        back = (by < 0): size = 1
        DO WHILE size < m
            FOR i = 1 TO m STEP 2 * size
                middle = i + size: last = i + 2 * size - 1
                IF middle > m + 1 THEN middle = m + 1
                IF last > m THEN last = m
                a = i: b = middle
                FOR k = i TO last
                    IF a >= middle THEN
                        less = 0
                    ELSEIF b > last THEN
                        less = -1
                    ELSE
                        j = list(a): q = list(b)
                        IF isNum(j) <> 0 AND isNum(q) <> 0 THEN
                            IF back THEN less = (num(j) >= num(q)) ELSE less = (num(j) <= num(q))
                        ELSEIF isNum(j) = 0 AND isNum(q) = 0 AND (words(j) = "" OR words(q) = "") THEN
                            ' empty cells are the last ones, up and down
                            less = (words(q) = "")
                        ELSEIF isNum(j) = 0 AND words(j) = "" THEN
                            less = 0
                        ELSEIF isNum(q) = 0 AND words(q) = "" THEN
                            less = -1
                        ELSEIF isNum(j) <> isNum(q) THEN
                            less = (isNum(j) <> 0): IF back THEN less = NOT less
                        ELSE
                            IF back THEN less = (words(j) >= words(q)) ELSE less = (words(j) <= words(q))
                        END IF
                    END IF
                    IF less THEN other(k) = list(a): a = a + 1 ELSE other(k) = list(b): b = b + 1
                NEXT
            NEXT
            FOR i = 1 TO m: list(i) = other(i): NEXT
            size = size * 2
        LOOP
    END IF
    r = SPACE$(m * 4)
    FOR i = 1 TO m: MID$(r, i * 4 - 3, 4) = MKL$(list(i)): NEXT
    fkView$ = r
END FUNCTION

' -1 when a text is a number, which is v: "1,250.50", "-3", "12%", "$5".
FUNCTION fkIsAmount% (text AS STRING, v AS DOUBLE)
    DIM i AS LONG, c AS LONG, t AS STRING, dots AS LONG, digits AS LONG
    FOR i = 1 TO LEN(text)
        c = ASC(text, i)
        IF c >= 48 AND c <= 57 THEN
            t = t + CHR$(c): digits = digits + 1
        ELSEIF c = 46 THEN
            t = t + ".": dots = dots + 1
        ELSEIF c = 45 AND digits = 0 AND dots = 0 THEN
            t = "-"
        ELSEIF c = 44 OR c = 37 OR c = 36 OR c = 43 THEN
            ' , % $ + do not count
        ELSE
            EXIT FUNCTION
        END IF
    NEXT
    IF digits = 0 OR dots > 1 THEN EXIT FUNCTION
    v = VAL(t): fkIsAmount% = -1
END FUNCTION

' A cell without the style in front of it.
FUNCTION fkCellText$ (cell AS STRING)
    DIM p AS LONG
    fkCellText$ = cell
    IF LEFT$(cell, 1) = "{" THEN p = INSTR(cell, "}"): IF p THEN fkCellText$ = MID$(cell, p + 1)
END FUNCTION

' Columns j and k of 8 bytes: j goes to the place k.
FUNCTION fkMoveBytes$ (list AS STRING, j AS LONG, k AS LONG)
    DIM one AS STRING, rest AS STRING
    one = MID$(list, j * 8 - 7, 8)
    rest = LEFT$(list, j * 8 - 8) + MID$(list, j * 8 + 1)
    fkMoveBytes$ = LEFT$(rest, k * 8 - 8) + one + MID$(rest, k * 8 - 7)
END FUNCTION

FUNCTION fkCommas$ (n AS LONG)
    DIM t AS STRING, r AS STRING
    t = LTRIM$(STR$(n))
    DO WHILE LEN(t) > 3: r = "," + RIGHT$(t, 3) + r: t = LEFT$(t, LEN(t) - 3): LOOP
    fkCommas$ = t + r
END FUNCTION

' Draws one cell of a table.
SUB fkCell (cell AS STRING, kind AS STRING, x AS LONG, y AS LONG, w AS LONG, h AS LONG, right AS LONG)
    DIM show AS STRING, p AS LONG, ink AS _UNSIGNED LONG, font AS LONG, style AS STRING, word AS STRING, i AS LONG, at AS LONG, room AS LONG, v AS DOUBLE, mark AS STRING, k AS LONG
    show = cell: ink = fkInk~&: font = fkgBody: at = x + fkU&(10): room = w - fkU&(18)
    IF LEFT$(cell, 1) = "{" THEN
        p = INSTR(cell, "}")
        IF p THEN
            style = fkSwapChar$(MID$(cell, 2, p - 2), " ", "|"): show = MID$(cell, p + 1)
            FOR i = 1 TO fkCount&(style)
                word = fkItem$(style, i): p = INSTR(word, ":")
                IF p THEN
                    SELECT CASE LCASE$(LEFT$(word, p - 1))
                        CASE "text": ink = fkParse~&(MID$(word, p + 1))
                        CASE "fill": fkFill x, y, w, h, fkParse~&(MID$(word, p + 1))
                        CASE "font": font = fkStyle&(MID$(word, p + 1))
                        CASE "icon": mark = MID$(word, p + 1)
                    END SELECT
                END IF
            NEXT
        END IF
    END IF
    SELECT CASE kind
        CASE "bar"
            ' 0 to 100, with the number behind it
            v = fkClamp#(VAL(show) / 100, 0, 1): k = fkU&(8): p = room - fkU&(42)
            IF p > fkU&(12) THEN
                fkRound at, y + (h - k) \ 2, p, k, k \ 2, fkMix~&(fkgcLine, fkgcFace, .3)
                IF style = "" THEN ink = fkgcGood
                IF v > 0 THEN fkRound at, y + (h - k) \ 2, fkMost&(CLNG(p * v), k), k, k \ 2, ink
                at = at + p + fkU&(8): room = fkU&(36)
            END IF
            show = LTRIM$(STR$(CLNG(VAL(show)))) + "%": ink = fkInk~&: font = fkgSmall
        CASE "tick"
            IF show = "1" OR LCASE$(show) = "x" OR LCASE$(show) = "yes" OR show = "-1" THEN fkIcon "ok", x + (w - fkU&(16)) \ 2, y + h \ 2, 0, fkgcGood
            EXIT SUB
        CASE "icon"
            IF style = "" THEN ink = fkgcMuted
            fkIcon show, x + (w - fkU&(16)) \ 2, y + h \ 2, 0, ink
            EXIT SUB
        CASE "stars"
            FOR i = 1 TO fkClamp#(VAL(show), 0, 10)
                IF i * fkU&(16) <= room THEN fkIconAt "starfull", at + (i - 1) * fkU&(16), y + h \ 2, fkU&(15), fkMix~&(fkgcWarn, _RGB32(255, 200, 30), .6)
            NEXT
            EXIT SUB
        CASE "spark"
            fkSpark fkSwapChar$(show, ",", "|"), "line", at, y + fkU&(4), room, h - 2 * fkU&(4), ink
            EXIT SUB
        CASE "badge"
            IF show = "" THEN EXIT SUB
            IF style = "" THEN ink = fkgcMuted
            show = fkFit$(show, fkgSmall, room - fkU&(14)): p = fkSpan&(show, fkgSmall, LEN(show)) + fkU&(16)
            fkRound at, y + (h - fkU&(20)) \ 2, p, fkU&(20), fkU&(10), fkMix~&(fkgcFace, ink, .18)
            fkTextIn show, at, p, y + h \ 2, fkgSmall, fkMix~&(ink, fkgcInk, .15), 1
            EXIT SUB
        CASE "color", "colour"
            fkBox at, y + (h - fkU&(16)) \ 2, fkU&(16), fkU&(16), fkU&(4), fkParse~&(show), fkgcLine
            at = at + fkU&(23): room = room - fkU&(23)
    END SELECT
    IF mark <> "" THEN fkIcon mark, at, y + h \ 2, 0, ink: at = at + fkU&(22): room = room - fkU&(22)
    show = fkFit$(show, font, room)
    IF right THEN at = at + room - fkSpan&(show, font, LEN(show))
    fkText at, y + h \ 2, show, font, ink
END SUB

' Names and values one below the other, each with the field that suits it. A name says which:
'   "Title"  "Width=number:0,500"  "Kind=list:One,Two"  "Visible=tick"  "Ink=color"
'   "Day=date"  "At=time"  "Id=fixed"  and "# Look" is a heading
' values$() are texts, also for numbers, "1" or "0" for a tick, "#RRGGBB" for a colour, the
' item itself for a list. It gives the row that the user changed in this frame, or 0.
FUNCTION PropertyBox& (names() AS STRING, values() AS STRING, count AS LONG, OPTIONAL h AS LONG = 0)
    DIM i AS LONG, k AS LONG, one AS STRING, kind AS STRING, more AS STRING, p AS LONG, n AS LONG, w AS LONG, id AS STRING, was AS STRING, x AS LONG, high AS LONG, off AS LONG, now AS STRING
    DIM bx AS LONG, by AS LONG, bw AS LONG, bh AS LONG
    id = fkgNextId: off = fkgNext.dis: fkgNext.dis = 0
    IF id = "" THEN id = "propertybox"
    fkgNextId = id: high = h
    IF high <= 0 THEN high = fkU&(260)
    ScrollBox high
    bx = fkgScrollX: by = fkgScrollY: bw = fkgScrollW: bh = fkgScrollH
    x = fkgLay.x: w = fkgLay.w
    fkgLay.gap = fkU&(4) + 1
    FOR i = 1 TO count
        one = names(LBOUND(names) + i - 1): k = LBOUND(values) + i - 1
        IF LEFT$(one, 1) = "#" THEN
            fkTextLine "propertyhead", LTRIM$(MID$(one, 2)), fkgBold, 28
        ELSE
            kind = "": more = "": p = INSTR(one, "=")
            IF p THEN kind = LCASE$(MID$(one, p + 1)): more = MID$(one, p + 1): one = LEFT$(one, p - 1)
            p = INSTR(kind, ":")
            IF p THEN kind = LEFT$(kind, p - 1): more = fkSwapChar$(MID$(more, p + 1), ",", "|") ELSE more = ""
            was = values(k): now = was
            RowWidths "38% *"
            fkgNext.dis = off
            fkTextLine "propertyname", one, fkgPlainFont, 34
            fkgNextId = id + "/" + LTRIM$(STR$(i)): fkgNext.dis = off
            SELECT CASE kind
                CASE "number"
                    IF fkCount&(more) >= 2 THEN
                        now = fkNumber$(NumberBox#("", VAL(was), VAL(fkItem$(more, 1)), VAL(fkItem$(more, 2)), fkStepOf#(more)), fkStepOf#(more))
                    ELSE
                        now = fkNumber$(NumberBox#("", VAL(was), -1000000000, 1000000000), 1)
                    END IF
                    IF fkgChanged = 0 THEN now = was
                CASE "list"
                    n = 0
                    FOR p = 1 TO fkCount&(more)
                        IF fkItem$(more, p) = was THEN n = p
                    NEXT
                    n = ComboBox&("", more, n)
                    IF fkgChanged THEN now = fkItem$(more, n)
                CASE "tick"
                    n = SwitchBox&("", VAL(was) <> 0)
                    IF fkgChanged THEN now = LTRIM$(STR$(ABS(n)))
                CASE "color", "colour"
                    now = fkHex$(ColorBox~&("", fkParse~&(was)))
                    IF fkgChanged = 0 THEN now = was
                CASE "date": now = DateBox$("", was)
                CASE "time": now = TimeBox$("", was)
                CASE "fixed": fkTextLine "propertyfixed", was, fkgPlainFont, 34
                CASE ELSE: now = TextBox$("", was)
            END SELECT
            IF now <> was AND off = 0 THEN values(k) = now: PropertyBox& = i
        END IF
    NEXT
    ScrollEnd
    fkgLay.lastX = bx: fkgLay.lastY = by: fkgLay.lastW = bw: fkgLay.lastH = bh
END FUNCTION

' The third number of "0|500|10", or 1.
FUNCTION fkStepOf# (list AS STRING)
    fkStepOf# = 1
    IF VAL(fkItem$(list, 3)) > 0 THEN fkStepOf# = VAL(fkItem$(list, 3))
END FUNCTION

' Two lists between which the user moves items: chosen$ = TransferBox("Rice|Noodles|Soup",
' chosen$, "All dishes", "On the menu"). The value has a "1" for every item on the right. A
' double click or Enter moves an item too.
FUNCTION TransferBox$ (items AS STRING, value AS STRING, OPTIONAL leftTitle AS STRING = "", OPTIONAL rightTitle AS STRING = "")
    DIM g AS fkGroupType, n AS LONG, i AS LONG, k AS LONG, side AS LONG, now AS STRING, w AS LONG, b AS LONG, lab AS LONG, s AS LONG, pick AS LONG, count AS LONG, mark AS STRING, y AS LONG
    n = fkCount&(items)
    REDIM list(1 TO n + 1) AS STRING, at(1 TO n + 1) AS LONG, part(1 TO 1) AS STRING
    fkSplit items, part(), k
    now = LEFT$(value + STRING$(n, "0"), n)
    IF leftTitle + rightTitle <> "" THEN lab = fkU&(20)
    IF fkgNextId = "" THEN fkgNextId = "transferbox:" + LEFT$(items, 60)
    fkGroup g, "transferbox", items, 0, fkU&(220) + lab
    s = fkSlot&(fkgScope + "chosen/" + fkgGroupId(g.n))
    b = fkU&(44): w = (g.w - b - 2 * fkU&(8)) \ 2
    FOR side = 0 TO 1
        count = 0
        FOR i = 1 TO n
            IF VAL(MID$(now, i, 1)) = side THEN count = count + 1: list(count) = part(i): at(count) = i
        NEXT
        mark = leftTitle
        IF side THEN mark = rightTitle
        fkTheme
        i = g.x + side * (g.w - w)
        fkText i, g.y + fkU&(8), fkFit$(mark, fkgSmall, w), fkgSmall, fkgcMuted
        fkChild g, "list" + LTRIM$(STR$(side)), i, g.y + lab, w, g.h - lab
        pick = fkgsCaret(s)
        IF side THEN pick = fkgsAnchor(s)
        IF pick > count THEN pick = count
        pick = ListBox&(list(), count, pick)
        IF side THEN fkgsAnchor(s) = pick ELSE fkgsCaret(s) = pick
        IF fkgSubmitted <> 0 AND pick >= 1 THEN MID$(now, at(pick), 1) = CHR$(49 - side)
        IF side = 0 OR fkgFocused <> 0 THEN g.s = fkgS
        ' the two buttons for this side: one item, and all
        y = g.y + lab + (g.h - lab) \ 2 + (side * 2 - 2) * (fkHi& + fkU&(5))
        FOR i = 0 TO 1
            fkChild g, "go" + STR$(side * 2 + i), g.x + w + fkU&(8), y + i * (fkHi& + fkU&(5)), b, fkHi&
            IF i = 0 AND pick < 1 THEN fkgNext.dis = -1
            IF count = 0 THEN fkgNext.dis = -1
            IF fkMoveButton%(side, i) THEN
                IF i = 0 THEN
                    MID$(now, at(pick), 1) = CHR$(49 - side)
                ELSE
                    now = STRING$(n, CHR$(49 - side))
                END IF
            END IF
        NEXT
    NEXT
    g.changed = (now <> LEFT$(value + STRING$(n, "0"), n))
    fkGroupEnd g
    TransferBox$ = now
END FUNCTION

' A button with one arrow, or with two for all.
FUNCTION fkMoveButton% (back AS LONG, all AS LONG)
    DIM i AS LONG, d AS LONG
    fkWidget "movebutton", STR$(back) + STR$(all), 0, fkHi&, 2
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkShade~&(fkgcFace), fkEdge~&
    d = fkU&(4) * ABS(all <> 0)
    FOR i = -1 TO 1 STEP 2
        fkIconAt fkItem$("right|left", 1 + ABS(back <> 0)), fkgX + (fkgWw - fkU&(14)) \ 2 + i * d, fkgY + fkgHh \ 2, fkU&(14), fkInk~&
    NEXT
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkMoveButton% = (fkgHit <> 0)
END FUNCTION

' Rows that the user puts in order: drag one, or Ctrl+Up and Ctrl+Down. items$() is changed;
' MovedFrom and MovedTo say what went where, for other arrays of the program.
FUNCTION OrderBox& (items() AS STRING, count AS LONG, value AS LONG)
    DIM now AS LONG, first AS LONG, i AS LONG, rh AS LONG, y AS LONG, top AS LONG, a AS LONG, b AS LONG, keep AS STRING, last AS LONG, c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, drag AS LONG
    first = LBOUND(items): last = first + count - 1
    IF fkgNextId = "" THEN fkgNextId = "orderbox"
    fkWidget "orderbox", "", 0, fkU&(200), -1
    rh = fkRh& + fkU&(6): now = value
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    IF fkgFocused AND now >= first AND now <= last THEN
        IF fkTakeKey%(18432, 2) AND now > first THEN a = now: b = now - 1
        IF fkTakeKey%(20480, 2) AND now < last THEN a = now: b = now + 1
    END IF
    now = fkRows&(now, first, count, rh, fkgY + fkU&(4), fkgHh - 2 * fkU&(4))
    top = fkgsScroll(fkgS)
    IF fkgPress <> 0 AND fkgActive = fkgS AND fkgPart = 0 THEN fkgGrab = fkgMy
    drag = (fkgActive = fkgS AND fkgPart = 0 AND fkgDown <> 0 AND fkgPress = 0 AND now >= first AND (ABS(fkgMy - fkgGrab) > 4 OR fkgsAnchor(fkgS) <> 0))
    IF drag THEN
        fkgsAnchor(fkgS) = 1
        i = first + INT((fkgMy - fkgY - fkU&(4) + top) / rh)
        i = fkClamp#(i, first, last)
        IF i <> now THEN a = now: b = i
        ' at the edge the list moves on
        IF fkgMy < fkgY + rh \ 2 THEN fkgsScroll(fkgS) = fkMost&(top - fkU&(4), 0): fkgBusyAt = fkgNow
        IF fkgMy > fkgY + fkgHh - rh \ 2 THEN fkgsScroll(fkgS) = top + fkU&(4): fkgBusyAt = fkgNow
    ELSE
        fkgsAnchor(fkgS) = 0
    END IF
    IF a THEN
        keep = items(a)
        FOR i = a TO b - SGN(b - a) STEP SGN(b - a): items(i) = items(i + SGN(b - a)): NEXT
        items(b) = keep: now = b
        fkgMovedA = a: fkgMovedB = b: fkgChanged = -1
    END IF
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + fkU&(4), fkgWw - 2, fkgHh - 2 * fkU&(4)
    FOR i = top \ rh TO count - 1
        y = fkgY + fkU&(4) + i * rh - top
        IF y > fkgY + fkgHh THEN EXIT FOR
        IF first + i <> now OR drag = 0 THEN fkOrderRow items(first + i), y, rh, first + i = now, 0
    NEXT
    IF drag THEN fkOrderRow items(now), fkClamp#(fkgMy - rh \ 2, fkgY + fkU&(2), fkgY + fkgHh - rh), rh, -1, -1
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    OrderBox& = now
END FUNCTION

SUB fkOrderRow (text AS STRING, y AS LONG, rh AS LONG, chosen AS LONG, drag AS LONG)
    IF drag THEN
        fkShadowBox fkgX + fkU&(5), y, fkgWw - 2 * fkU&(5) - fkgBar, rh, fkU&(4), 4
        fkBox fkgX + fkU&(5), y, fkgWw - 2 * fkU&(5) - fkgBar, rh, fkU&(4), fkgcSoft, fkgcAccent
    ELSE
        fkRowBack y, rh, chosen
    END IF
    fkIcon "grip", fkgX + fkU&(11), y + rh \ 2, 0, fkMix~&(fkgcMuted, fkgcFace, .3)
    fkText fkgX + fkU&(36), y + rh \ 2, fkFit$(text, fkgBody, fkgWw - fkU&(56)), fkgBody, fkInk~&
END SUB

' Cards in columns, to be dragged from one to another: card = KanbanBox("To do|Doing|Done",
' cards$(), count, card). A card is "column|title|text|label" with the number of its column.
' cards$() is changed when one is moved, and so is its place in the array: MovedFrom and
' MovedTo tell. Keys: the arrows choose a card, with Ctrl they move it.
FUNCTION KanbanBox& (heads AS STRING, cards() AS STRING, count AS LONG, value AS LONG)
    DIM n AS LONG, i AS LONG, j AS LONG, first AS LONG, last AS LONG, now AS LONG, cw AS LONG, gap AS LONG, x AS LONG, y AS LONG, h AS LONG, hh AS LONG, top AS LONG, tall AS LONG, c AS LONG
    DIM a AS LONG, toCol AS LONG, toAt AS LONG, drag AS LONG, c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, one AS STRING, hot AS LONG, best AS LONG, slotY AS LONG, go AS LONG
    n = fkClamp#(fkCount&(heads), 1, 12): first = LBOUND(cards): last = first + count - 1
    fkWidget "kanbanbox", heads, 0, fkU&(320), -1
    now = value
    IF now < first OR now > last THEN now = first - 1
    gap = fkU&(10): hh = fkU&(36)
    REDIM col(first TO fkMost&(last, first)) AS LONG, cy(first TO fkMost&(last, first)) AS LONG, ends(1 TO n) AS LONG, many(1 TO n) AS LONG
    FOR i = first TO last
        c = fkClamp#(VAL(cards(i)), 1, n): col(i) = c: cy(i) = ends(c)
        ends(c) = ends(c) + fkCardHigh&(cards(i)) + fkU&(8): many(c) = many(c) + 1
        IF ends(c) > tall THEN tall = ends(c)
    NEXT
    cw = (fkgWw - gap * (n - 1) - fkU&(10) * ABS(tall > fkgHh - hh)) \ n
    IF fkgFocused THEN
        IF now < first AND count > 0 THEN
            IF fkTakeKey%(20480, 0) OR fkTakeKey%(19712, 0) THEN now = first
        ELSEIF now >= first THEN
            FOR j = 0 TO 1
                IF fkTakeKey%(18432, j * 2) THEN
                    FOR i = now - 1 TO first STEP -1
                        IF col(i) = col(now) THEN EXIT FOR
                    NEXT
                    IF i >= first THEN IF j THEN go = -1: a = now: toCol = col(now): toAt = i ELSE now = i
                END IF
                IF fkTakeKey%(20480, j * 2) THEN
                    FOR i = now + 1 TO last
                        IF col(i) = col(now) THEN EXIT FOR
                    NEXT
                    IF i <= last THEN IF j THEN go = -1: a = now: toCol = col(now): toAt = i ELSE now = i
                END IF
                c = 0
                IF fkTakeKey%(19200, j * 2) THEN c = -1
                IF fkTakeKey%(19712, j * 2) THEN c = 1
                IF c THEN
                    IF j THEN
                        IF col(now) + c >= 1 AND col(now) + c <= n THEN go = -1: a = now: toCol = col(now) + c: toAt = now
                    ELSE
                        ' the card beside it, in the next column that has any
                        c = col(now) + c
                        DO WHILE c >= 1 AND c <= n
                            IF many(c) THEN EXIT DO
                            c = c + SGN(c - col(now))
                        LOOP
                        IF c >= 1 AND c <= n THEN
                            best = -1
                            FOR i = first TO last
                                IF col(i) = c THEN IF best < first OR ABS(cy(i) - cy(now)) < ABS(cy(best) - cy(now)) THEN best = i
                            NEXT
                            IF best >= first THEN now = best
                        END IF
                    END IF
                END IF
            NEXT
            IF fkTakeKey%(13, 0) THEN fkgSubmitted = -1
            IF now <> value AND go = 0 THEN
                IF cy(now) < fkgsScroll(fkgS) THEN fkgsScroll(fkgS) = cy(now)
                IF cy(now) + fkCardHigh&(cards(now)) > fkgsScroll(fkgS) + fkgHh - hh THEN fkgsScroll(fkgS) = cy(now) + fkCardHigh&(cards(now)) - fkgHh + hh + fkU&(8)
            END IF
        END IF
    END IF
    top = fkScrollBar&(fkgX + fkgWw - fkU&(6), fkgY + hh, fkU&(6), fkgHh - hh, tall, fkgHh - hh, fkgsScroll(fkgS), fkU&(60), fkgY, fkgHh)
    fkgsScroll(fkgS) = top
    FOR i = first TO last
        IF fkOver%(fkgX + (col(i) - 1) * (cw + gap), fkgY + hh + cy(i) - top, cw, fkCardHigh&(cards(i))) AND fkgMy >= fkgY + hh THEN hot = i - first + 1
    NEXT
    IF fkgPress <> 0 AND hot > 0 AND fkgPart = 0 THEN
        now = first + hot - 1: fkgPart = 2: fkgGrab = fkgMx * 65536 + fkgMy
        IF fkgDouble THEN fkgSubmitted = -1
        fkgsCaret(fkgS) = fkgMx - (fkgX + (col(now) - 1) * (cw + gap)): fkgsAnchor(fkgS) = fkgMy - (fkgY + hh + cy(now) - top)
    END IF
    IF fkgActive = fkgS AND fkgPart = 2 AND now >= first THEN
        IF ABS(fkgMx - fkgGrab \ 65536) + ABS(fkgMy - (fkgGrab AND 65535)) > 6 THEN fkgPart = 4
    END IF
    drag = (fkgActive = fkgS AND fkgPart = 4 AND now >= first)
    IF drag THEN
        ' where it would go: before the first card whose middle is below the mouse
        toCol = fkClamp#((fkgMx - fkgX) \ (cw + gap) + 1, 1, n): toAt = 0: slotY = ends(toCol)
        FOR i = first TO last
            IF col(i) = toCol AND i <> now THEN
                IF fkgMy - fkgY - hh + top < cy(i) + fkCardHigh&(cards(i)) \ 2 THEN toAt = i: slotY = cy(i): EXIT FOR
            END IF
        NEXT
        IF fkgRelease THEN
            go = -1: a = now: drag = 0
            IF toAt = 0 THEN
                toAt = last
            ELSEIF toAt > now THEN
                toAt = toAt - 1
            END IF
            IF toAt = now AND toCol = col(now) THEN go = 0
        END IF
        fkCursor "LINK"
    END IF
    IF go THEN
        one = cards(a): i = INSTR(one, "|")
        IF i = 0 THEN one = one + "|": i = LEN(one)
        one = LTRIM$(STR$(toCol)) + MID$(one, i)
        IF toAt <> a THEN
            c = SGN(toAt - a)
            FOR i = a TO toAt - c STEP c: cards(i) = cards(i + c): NEXT
        END IF
        cards(toAt) = one: now = toAt: fkgMovedA = a: fkgMovedB = toAt: fkgChanged = -1: fkgBusyAt = fkgNow
        ' the picture of this frame is that of the cards as they were: they are placed again
        FOR i = 1 TO n: ends(i) = 0: many(i) = 0: NEXT
        FOR i = first TO last
            c = fkClamp#(VAL(cards(i)), 1, n): col(i) = c: cy(i) = ends(c): ends(c) = ends(c) + fkCardHigh&(cards(i)) + fkU&(8): many(c) = many(c) + 1
        NEXT
    END IF
    FOR j = 1 TO n
        x = fkgX + (j - 1) * (cw + gap)
        fkRound x, fkgY, cw, fkgHh, fkgRound + fkU&(2), fkMix~&(fkgcBack, fkgcMuted, .13)
        one = LTRIM$(STR$(many(j)))
        fkText x + fkU&(12), fkgY + hh \ 2, fkFit$(fkItem$(heads, j), fkgBold, cw - fkU&(48)), fkgBold, fkInk~&
        fkText x + cw - fkU&(12) - fkSpan&(one, fkgSmall, LEN(one)), fkgY + hh \ 2, one, fkgSmall, fkgcMuted
        IF drag AND j = toCol THEN fkOutline x, fkgY, cw, fkgHh, fkgRound + fkU&(2), fkgcAccent, 1
    NEXT
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX, fkgY + hh, fkgWw, fkgHh - hh - fkU&(4)
    FOR i = first TO last
        IF drag = 0 OR i <> now THEN fkCardDraw cards(i), fkgX + (col(i) - 1) * (cw + gap) + fkU&(6), fkgY + hh + cy(i) - top, cw - 2 * fkU&(6), i = now
    NEXT
    IF drag THEN fkFill fkgX + (toCol - 1) * (cw + gap) + fkU&(8), fkgY + hh + slotY - top - fkU&(5), cw - 2 * fkU&(8), fkU&(3), fkgcAccent
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    IF drag THEN
        x = fkgMx - fkgsCaret(fkgS): y = fkgMy - fkgsAnchor(fkgS): h = fkCardHigh&(cards(now))
        fkShadowBox x + fkU&(6), y, cw - 2 * fkU&(6), h, fkgRound, fkU&(8)
        fkCardDraw cards(now), x + fkU&(6), y, cw - 2 * fkU&(6), -1
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    IF now <> value THEN fkgChanged = -1
    KanbanBox& = now
END FUNCTION

FUNCTION fkCardHigh& (card AS STRING)
    DIM h AS LONG
    h = fkU&(36)
    IF fkItem$(card, 3) <> "" THEN h = h + fkU&(20)
    IF fkItem$(card, 4) <> "" THEN h = h + fkU&(26)
    fkCardHigh& = h
END FUNCTION

SUB fkCardDraw (card AS STRING, x AS LONG, y AS LONG, w AS LONG, chosen AS LONG)
    DIM h AS LONG, yy AS LONG, one AS STRING, ink AS _UNSIGNED LONG, i AS LONG, k AS LONG
    h = fkCardHigh&(card)
    IF y > fkgClipY2 OR y + h < fkgClipY1 THEN EXIT SUB
    ink = fkgcLine
    IF chosen THEN ink = fkgcAccent
    fkBox x, y, w, h, fkgRound, fkgcFace, ink
    IF chosen THEN fkFill x, y + fkgRound, fkU&(3), h - 2 * fkgRound, fkgcAccent
    yy = y + fkU&(18)
    fkText x + fkU&(11), yy, fkFit$(fkItem$(card, 2), fkgBody, w - fkU&(20)), fkgBody, fkInk~&
    one = fkItem$(card, 3)
    IF one <> "" THEN yy = yy + fkU&(21): fkText x + fkU&(11), yy, fkFit$(one, fkgSmall, w - fkU&(20)), fkgSmall, fkgcMuted
    one = fkFit$(fkItem$(card, 4), fkgSmall, w - fkU&(36))
    IF one <> "" THEN
        yy = yy + fkU&(25)
        ' the same label has the same colour everywhere
        FOR i = 1 TO LEN(one): k = (k * 7 + ASC(one, i)) MOD 9973: NEXT
        ink = fkSeries~&(k MOD 7 + 1): i = fkSpan&(one, fkgSmall, LEN(one)) + fkU&(14)
        fkRound x + fkU&(10), yy - fkU&(10), i, fkU&(19), fkU&(9), fkMix~&(fkgcFace, ink, .2)
        fkTextIn one, x + fkU&(10), i, yy, fkgSmall, fkMix~&(ink, fkgcInk, .3), 1
    END IF
END SUB

' A month with what happens in it: day$ = MonthBox(day$, events$(), count). An event is
' "2026-04-10|Party" or "2026-04-10|Party|#C2255C"; "2026-04-10..2026-04-14|Trip" is on several
' days. The value is the chosen day; MonthEvent is the event that was clicked. Keys: the
' arrows, PgUp and PgDn.
FUNCTION MonthBox$ (value AS STRING, events() AS STRING, count AS LONG)
    DIM now AS STRING, yy AS LONG, mm AS LONG, d AS LONG, i AS LONG, j AS LONG, days AS LONG, start AS LONG, weeks AS LONG, cw AS LONG, ch AS LONG, x AS LONG, y AS LONG, hh AS LONG, b AS LONG, hot AS LONG
    DIM day AS STRING, one AS STRING, ink AS _UNSIGNED LONG, first AS LONG, move AS LONG, today AS STRING, fits AS LONG, n AS LONG, a AS STRING, z AS STRING, was AS STRING, eh AS LONG
    IF fkgNextId = "" THEN fkgNextId = "monthbox"
    fkWidget "monthbox", "", 0, fkU&(420), -1
    now = fkDate$(value): was = now: first = LBOUND(events): fkgMonthEvent = 0
    today = fkDate$(DATE$): one = now
    IF one = "" THEN one = today
    IF fkgIsNew <> 0 OR fkgsScroll(fkgS) = 0 OR (now <> "" AND now <> fkgsMemo(fkgS)) THEN fkgsScroll(fkgS) = VAL(LEFT$(one, 4)) * 12 + VAL(MID$(one, 6, 2)) - 1
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) THEN move = -1
        IF fkTakeKey%(19712, 0) THEN move = 1
        IF fkTakeKey%(18432, 0) THEN move = -7
        IF fkTakeKey%(20480, 0) THEN move = 7
        IF move THEN now = fkDayAfter$(one, move): fkgsScroll(fkgS) = VAL(LEFT$(now, 4)) * 12 + VAL(MID$(now, 6, 2)) - 1
        IF fkTakeKey%(18688, 0) THEN fkgsScroll(fkgS) = fkgsScroll(fkgS) - 1
        IF fkTakeKey%(20736, 0) THEN fkgsScroll(fkgS) = fkgsScroll(fkgS) + 1
        IF fkTakeKey%(13, 0) AND now <> "" THEN fkgSubmitted = -1
    END IF
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    b = fkU&(30)
    FOR i = 0 TO 1
        x = fkgX + fkgWw - (2 - i) * (b + fkU&(6)): hot = fkOver%(x, fkgY + fkU&(6), b, b)
        IF hot THEN fkRound x, fkgY + fkU&(6), b, b, fkgRound, fkMix~&(fkgcFace, fkgcInk, .08)
        IF hot AND fkgPress THEN fkgsScroll(fkgS) = fkgsScroll(fkgS) + 2 * i - 1
        fkIcon fkItem$("left|right", i + 1), x + (b - fkU&(16)) \ 2, fkgY + fkU&(6) + b \ 2, 0, fkgcMuted
    NEXT
    IF fkgHover <> 0 AND fkgWheel <> 0 THEN fkgsScroll(fkgS) = fkgsScroll(fkgS) + SGN(fkgWheel): fkgWheel = 0
    fkgsScroll(fkgS) = fkClamp#(fkgsScroll(fkgS), 12, 119999)
    yy = fkgsScroll(fkgS) \ 12: mm = fkgsScroll(fkgS) MOD 12 + 1
    one = fkMonth$(mm) + STR$(yy + fkgYears)
    fkText fkgX + fkU&(14), fkgY + fkU&(21), one, fkgBold, fkInk~&
    cw = (fkgWw - 2) \ 7: hh = fkU&(66)
    FOR i = 0 TO 6
        one = fkDayName$(i, cw)
        fkTextIn one, fkgX + 1 + i * cw, cw, fkgY + fkU&(53), fkgSmall, fkgcMuted, 1
    NEXT
    start = (fkWeekday&(yy, mm) + 7 + fkgMonday) MOD 7: days = fkDaysIn&(yy, mm)
    weeks = (start + days + 6) \ 7: ch = (fkgHh - hh - 1) \ weeks: eh = fkU&(18)
    FOR d = 1 TO days
        i = start + d - 1: day = fkIso$(yy, mm, d)
        x = fkgX + 1 + (i MOD 7) * cw: y = fkgY + hh + (i \ 7) * ch
        hot = fkOver%(x, y, cw, ch)
        fkFill x, y, cw, 1, fkMix~&(fkgcLine, fkgcFace, .4)
        IF i MOD 7 > 0 THEN fkFill x, y, 1, ch, fkMix~&(fkgcLine, fkgcFace, .4)
        IF day = now THEN
            fkFill x + 1, y + 1, cw - 1, ch - 1, fkgcSoft
        ELSEIF hot THEN
            fkFill x + 1, y + 1, cw - 1, ch - 1, fkMix~&(fkgcFace, fkgcInk, .04)
        END IF
        IF hot AND fkgPress THEN now = day: IF fkgDouble THEN fkgSubmitted = -1
        one = LTRIM$(STR$(d)): ink = fkInk~&
        IF day = today THEN fkDisc x + fkU&(15), y + fkU&(14), fkU&(11), fkgcAccent: ink = fkgcOnAccent
        fkTextIn one, x + fkU&(4), fkU&(22), y + fkU&(14), fkgSmall, ink, 1
        ' as many events as there is room for; the last line says how many more
        fits = (ch - fkU&(28)) \ (eh + 2): n = 0
        FOR j = first TO first + count - 1
            one = fkItem$(events(j), 1): a = LEFT$(one, 10): z = a
            IF MID$(one, 11, 2) = ".." THEN z = MID$(one, 13, 10)
            IF day >= a AND day <= z THEN
                n = n + 1
                IF n < fits OR (n = fits AND fkLastOf%(events(), j, count, day) <> 0) THEN
                    ink = fkgcAccent
                    IF fkItem$(events(j), 3) <> "" THEN ink = fkParse~&(fkItem$(events(j), 3))
                    b = y + fkU&(27) + (n - 1) * (eh + 2)
                    hot = fkOver%(x + fkU&(3), b, cw - 2 * fkU&(3), eh)
                    fkRound x + fkU&(3), b, cw - 2 * fkU&(3), eh, fkU&(4), fkMix~&(fkgcFace, ink, .22 + .15 * ABS(hot <> 0))
                    fkText x + fkU&(8), b + eh \ 2, fkFit$(fkItem$(events(j), 2), fkgSmall, cw - 2 * fkU&(7)), fkgSmall, fkMix~&(ink, fkgcInk, .45)
                    IF hot AND fkgPress THEN fkgMonthEvent = j
                END IF
            END IF
        NEXT
        IF n > fits AND fits > 0 THEN fkText x + fkU&(8), y + fkU&(27) + (fits - 1) * (eh + 2) + eh \ 2, "+" + LTRIM$(STR$(n - fits + 1)), fkgSmall, fkgcMuted
    NEXT
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
    fkgsMemo(fkgS) = now
    fkgChanged = (now <> was)
    MonthBox$ = now
END FUNCTION

' The event that was clicked in the last MonthBox, or 0.
FUNCTION MonthEvent&
    MonthEvent& = fkgMonthEvent
END FUNCTION

' -1 when no event after j is on that day.
FUNCTION fkLastOf% (events() AS STRING, j AS LONG, count AS LONG, day AS STRING)
    DIM i AS LONG, one AS STRING, z AS STRING
    fkLastOf% = -1
    FOR i = j + 1 TO LBOUND(events) + count - 1
        one = fkItem$(events(i), 1): z = LEFT$(one, 10)
        IF MID$(one, 11, 2) = ".." THEN z = MID$(one, 13, 10)
        IF day >= LEFT$(one, 10) AND day <= z THEN fkLastOf% = 0: EXIT FUNCTION
    NEXT
END FUNCTION

' The day that is some days after another, not more than a month.
FUNCTION fkDayAfter$ (iso AS STRING, days AS LONG)
    DIM y AS LONG, m AS LONG, d AS LONG
    y = VAL(LEFT$(iso, 4)): m = VAL(MID$(iso, 6, 2)): d = VAL(MID$(iso, 9, 2)) + days
    IF d < 1 THEN
        m = m - 1
        IF m < 1 THEN m = 12: y = y - 1
        d = d + fkDaysIn&(y, m)
    ELSEIF d > fkDaysIn&(y, m) THEN
        d = d - fkDaysIn&(y, m): m = m + 1
        IF m > 12 THEN m = 1: y = y + 1
    END IF
    fkDayAfter$ = fkIso$(y, m, d)
END FUNCTION
