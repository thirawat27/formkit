'===============================================================================
' formkit_texts ('$IMPORT:'formkit_texts')
'===============================================================================
' Longer texts and pictures for formkit: MarkdownBox CodeView ImageView CarouselBox.
' It is a part of formkit_more.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_texts'
'
' Names that start with fk are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit'

' the font of CodeView
DIM SHARED fkgMono AS STRING, fkgMonoAsked AS LONG

'-------------------------------------------------------------------------------
' Longer texts and pictures
'-------------------------------------------------------------------------------

' Text with simple marks of Markdown: # headings, **bold**, *stressed*, `code`, - and 1.
' lists, > quotes, ``` blocks, --- lines and [links](address). It gives the address of a link
' in the frame it is clicked, else "". With the keyboard the arrows go from link to link.
FUNCTION MarkdownBox$ (text AS STRING)
    DIM h AS LONG, w AS LONG, s AS LONG, key AS STRING, go AS STRING, links AS LONG
    w = fkFlowWidth&
    IF fkgNextId = "" THEN fkgNextId = "markdownbox:" + LEFT$(text, 60)
    key = STR$(w) + STR$(fkgPx) + STR$(fkgFontAge) + CHR$(0) + text
    s = fkSlot&(fkgScope + "markdown/" + fkgNextId)
    ' its height is counted again only when something changed
    IF fkgsMemo(s) <> key THEN
        fkTheme
        fkMark text, 0, 0, w, 0, h, 0, links, go
        fkgsMemo(s) = key: fkgsLong(s) = h: fkgsFrom(s) = links
    END IF
    fkWidget "markdownbox", "", 0, CLNG(fkgsLong(s)), 2 * SGN(fkgsFrom(s))
    links = fkgsFrom(s)
    IF fkgsCaret(fkgS) < 1 THEN fkgsCaret(fkgS) = 1
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) OR fkTakeKey%(18432, 0) THEN IF fkgsCaret(fkgS) > 1 THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) - 1
        IF fkTakeKey%(19712, 0) OR fkTakeKey%(20480, 0) THEN IF fkgsCaret(fkgS) < links THEN fkgsCaret(fkgS) = fkgsCaret(fkgS) + 1
    END IF
    fkMark text, fkgX, fkgY, fkgWw, -1, h, fkgsCaret(fkgS), links, go
    MarkdownBox$ = go
END FUNCTION

' Lays the text out in w pixels and says how high it is; draws it when show is not 0. lit is
' the link with the keyboard, links how many there are, go the one that was clicked.
SUB fkMark (text AS STRING, x AS LONG, y AS LONG, w AS LONG, show AS LONG, h AS LONG, lit AS LONG, links AS LONG, go AS STRING)
    DIM p AS LONG, q AS LONG, one AS STRING, rest AS STRING, yy AS LONG, code AS LONG, level AS LONG, i AS LONG, font AS LONG, lh AS LONG, start AS LONG
    links = 0: yy = y: p = 1
    DO WHILE p <= LEN(text)
        q = INSTR(p, text, CHR$(10))
        IF q = 0 THEN q = LEN(text) + 1
        one = MID$(text, p, q - p): p = q + 1
        IF RIGHT$(one, 1) = CHR$(13) THEN one = LEFT$(one, LEN(one) - 1)
        rest = LTRIM$(one): level = LEN(one) - LEN(rest)
        IF level > 12 THEN level = 12
        lh = fkU&(24): font = fkgPlainFont: start = x
        IF LEFT$(rest, 3) = "```" THEN
            code = NOT code
            IF show THEN fkFill x, yy, w, fkU&(5), fkMix~&(fkgcFace, fkgcMuted, .13)
            yy = yy + fkU&(5)
            IF code = 0 THEN yy = yy + fkU&(8)
        ELSEIF code THEN
            IF show THEN
                fkFill x, yy, w, fkU&(21), fkMix~&(fkgcFace, fkgcMuted, .13)
                fkMonoText x + fkU&(10), yy + fkU&(10), fkFit$(one, fkMono&, w - fkU&(20)), fkInk~&
            END IF
            yy = yy + fkU&(21)
        ELSEIF rest = "" THEN
            yy = yy + fkU&(10)
        ELSEIF rest = "---" OR rest = "***" THEN
            IF show THEN fkFill x, yy + fkU&(9), w, 1, fkgcLine
            yy = yy + fkU&(19)
        ELSE
            IF LEFT$(rest, 1) = "#" THEN
                FOR i = 1 TO 6
                    IF MID$(rest, i, 1) <> "#" THEN EXIT FOR
                NEXT
                font = fkgBold: rest = LTRIM$(MID$(rest, i))
                IF i = 2 THEN font = fkgTitle: lh = fkU&(36)
                IF i = 3 THEN lh = fkU&(30)
            ELSEIF LEFT$(rest, 2) = "> " THEN
                rest = MID$(rest, 3): start = x + fkU&(14): i = yy
                fkMarkLine rest, start, yy, x + w, lh, font, show, lit, links, go
                IF show THEN fkFill x, i, fkU&(3), yy - i, fkgcAccent
                rest = ""
            ELSEIF LEFT$(rest, 2) = "- " OR LEFT$(rest, 2) = "* " THEN
                start = x + fkU&(20) + level * fkU&(9): rest = MID$(rest, 3)
                IF show THEN fkDisc start - fkU&(10), yy + lh / 2, fkU&(5) / 2, fkgcAccent
            ELSE
                i = INSTR(rest, ". ")
                IF i > 1 AND i < 5 THEN
                    IF VAL(LEFT$(rest, i - 1)) > 0 THEN
                        start = x + fkU&(26) + level * fkU&(9)
                        IF show THEN fkText start - fkU&(20), yy + lh \ 2, LEFT$(rest, i), font, fkgcMuted
                        rest = MID$(rest, i + 2)
                    END IF
                END IF
            END IF
            IF rest <> "" THEN fkMarkLine rest, start, yy, x + w, lh, font, show, lit, links, go
        END IF
    LOOP
    h = yy - y
    IF h < fkU&(20) THEN h = fkU&(20)
END SUB

' One paragraph, from x to right; y goes down behind it.
SUB fkMarkLine (text AS STRING, x AS LONG, y AS LONG, right AS LONG, lh AS LONG, usual AS LONG, show AS LONG, lit AS LONG, links AS LONG, go AS STRING)
    DIM p AS LONG, q AS LONG, r AS LONG, bold AS LONG, soft AS LONG, code AS LONG, word AS STRING, c AS LONG, at AS LONG, n AS LONG
    DIM url AS STRING, goes AS LONG, font AS LONG, t AS STRING, wasThai AS LONG, thai AS LONG, marked AS LONG
    t = text: at = x: p = 1: marked = INSTR(t, CHR$(226) + CHR$(128) + CHR$(139))
    DO WHILE p <= LEN(t)
        IF goes > 0 AND p >= goes THEN goes = 0: url = "": p = q: IF p > LEN(t) THEN EXIT DO
        IF code = 0 AND MID$(t, p, 2) = "**" THEN bold = NOT bold: p = p + 2: _CONTINUE
        IF code = 0 AND MID$(t, p, 1) = "*" AND (soft <> 0 OR INSTR(p + 1, t, "*") > 0) THEN soft = NOT soft: p = p + 1: _CONTINUE
        IF MID$(t, p, 1) = "`" THEN code = NOT code: p = p + 1: _CONTINUE
        IF code = 0 AND goes = 0 AND MID$(t, p, 1) = "[" THEN
            r = INSTR(p, t, "](")
            IF r THEN
                q = INSTR(r, t, ")")
                IF q THEN url = MID$(t, r + 2, q - r - 2): goes = r: q = q + 1: links = links + 1: p = p + 1: _CONTINUE
            END IF
        END IF
        ' the next piece: up to a space, a mark, or a place where Thai may be broken
        r = p: wasThai = 0
        DO WHILE r <= LEN(t)
            IF goes > 0 AND r >= goes THEN EXIT DO
            c = fkChar&(t, r)
            IF r > p THEN
                IF c = 96 OR (code = 0 AND (c = 42 OR (c = 91 AND goes = 0))) THEN EXIT DO
                IF c >= &HE40 AND c <= &HE44 AND wasThai <> 0 AND marked = 0 THEN EXIT DO
            END IF
            thai = (c >= &HE00 AND c <= &HE7F): wasThai = thai
            r = r + fkgCpLen
            IF c = 32 OR c = &H200B THEN EXIT DO
        LOOP
        word = MID$(t, p, r - p)
        font = usual
        IF bold AND usual = fkgPlainFont THEN font = fkgBold
        IF code THEN font = fkMonoOr&(word)
        n = fkSpan&(RTRIM$(word), font, LEN(RTRIM$(word)))
        IF at + n > right AND at > x THEN y = y + lh: at = x
        IF at + n > right THEN
            ' longer than a whole line: as much as fits
            word = fkCutTo$(t, p - 1, font, right - x - fkgfPx(font))
            IF LEN(word) < 1 THEN word = MID$(t, p, 1)
            IF p + LEN(word) < r THEN r = p + LEN(word)
            n = right - at
        END IF
        fkMarkWord word, at, y + lh \ 2, font, code, soft, show, url, (lit = links), go
        at = at + fkSpan&(word, font, LEN(word)): p = r
    LOOP
    y = y + lh
END SUB

SUB fkMarkWord (word AS STRING, x AS LONG, y AS LONG, font AS LONG, code AS LONG, soft AS LONG, show AS LONG, url AS STRING, lit AS LONG, go AS STRING)
    DIM w AS LONG, ink AS _UNSIGNED LONG
    IF show = 0 OR y < fkgClipY1 - 60 OR y > fkgClipY2 + 60 THEN EXIT SUB
    w = fkSpan&(word, font, LEN(word)): ink = fkInk~&
    IF code THEN fkFill x, y - fkU&(10), w, fkU&(20), fkMix~&(fkgcFace, fkgcMuted, .16)
    IF soft THEN ink = fkMix~&(ink, fkgcAccent, .55)
    IF url <> "" THEN
        ink = fkgcAccent
        fkFill x, y + fkU&(9), w, 1, fkThin~&(ink, .5)
        IF fkOver%(x, y - fkU&(11), w, fkU&(22)) THEN
            fkCursor "LINK": fkFill x, y + fkU&(9), w, 2, ink
            IF fkgRelease <> 0 AND fkgHit <> 0 THEN go = url
        END IF
        IF lit AND fkgFocused THEN
            IF fkgByKey THEN fkOutline x - 2, y - fkU&(11), w + 4, fkU&(22), 3, fkgcAccent, 2
            IF fkgHit <> 0 AND fkgRelease = 0 THEN go = url
        END IF
    END IF
    fkText x, y, word, font, ink
END SUB

' The font whose letters are all as wide, at the size of the text.
FUNCTION fkMono&
    DIM i AS LONG, share AS STRING
    IF fkgMonoAsked = 0 THEN
        fkgMonoAsked = -1: share = "/usr/share/fonts/"
        IF INSTR(_OS$, "WINDOWS") THEN
            fkgMono = ENVIRON$("WINDIR")
            IF fkgMono = "" THEN fkgMono = "C:\Windows"
            fkgMono = fkFirstFile$(fkInFolders$(fkgMono + "\Fonts", "consola.ttf|cour.ttf"))
        ELSEIF INSTR(_OS$, "MACOSX") THEN
            fkgMono = fkFirstFile$(fkInFolders$("/System/Library/Fonts/Supplemental|/Library/Fonts", "Courier New.ttf|Andale Mono.ttf"))
        ELSE
            fkgMono = fkFirstFile$(fkInFolders$(share + "truetype/dejavu|" + share + "dejavu|" + share + "TTF|" + share + "truetype/noto|" + share + "noto|" + share + "dejavu-sans-mono-fonts", "DejaVuSansMono.ttf|NotoSansMono-Regular.ttf"))
        END IF
    END IF
    fkMono& = fkgPlainFont
    IF fkgFontFile(1) = "builtin" OR fkgMono = "" THEN EXIT FUNCTION
    i = fkFontOf&("~mono", fkgMono, 15, 0)
    IF i THEN fkMono& = i
END FUNCTION

' The same, or the usual font for a word with letters that are not in it.
FUNCTION fkMonoOr& (word AS STRING)
    DIM i AS LONG
    fkMonoOr& = fkMono&
    FOR i = 1 TO LEN(word)
        IF ASC(word, i) > 127 THEN fkMonoOr& = fkgPlainFont: EXIT FUNCTION
    NEXT
END FUNCTION

SUB fkMonoText (x AS LONG, y AS LONG, text AS STRING, ink AS _UNSIGNED LONG)
    DIM p AS LONG, q AS LONG, at AS LONG, font AS LONG, wide AS LONG, word AS STRING
    p = 1: at = x
    DO WHILE p <= LEN(text)
        wide = (ASC(text, p) > 127): q = p + 1
        DO WHILE q <= LEN(text)
            IF (ASC(text, q) > 127) <> wide THEN EXIT DO
            q = q + 1
        LOOP
        word = MID$(text, p, q - p): font = fkMonoOr&(word)
        fkText at, y, word, font, ink
        at = at + fkSpan&(word, font, LEN(word)): p = q
    LOOP
END SUB

' Lines of a program, with their numbers: words of BASIC, texts and comments have colours when
' language is "bas". The arrows, PgUp and PgDn, Home and End move it, Ctrl+C copies all.
SUB CodeView (text AS STRING, OPTIONAL language AS STRING = "bas", OPTIONAL h AS LONG = 0)
    DIM i AS LONG, lh AS LONG, top AS LONG, high AS LONG, y AS LONG, bar AS LONG, mono AS LONG, nw AS LONG, one AS STRING, side AS LONG, c1 AS LONG, c2 AS LONG, c3 AS LONG, c4 AS LONG, seen AS LONG, wrapNow AS LONG
    high = h
    IF high <= 0 THEN high = fkU&(200)
    IF fkgNextId = "" THEN fkgNextId = "codeview:" + LEFT$(text, 60)
    fkWidget "codeview", "", 0, high, -1
    mono = fkMono&: lh = fkU&(22): seen = fkgHh - 2 * fkU&(6)
    fkWrap text, mono, 1000000
    wrapNow = fkgWrap
    nw = fkSpan&(LTRIM$(STR$(fkgLineN)), mono, 9) + fkU&(18)
    fkSkin fkgX, fkgY, fkgWw, fkgHh, fkgRound, fkgcFace, fkEdge~&
    top = fkgsScroll(fkgS): side = fkgsCaret(fkgS)
    IF fkgFocused THEN
        IF fkTakeKey%(18432, 0) THEN top = top - lh
        IF fkTakeKey%(20480, 0) THEN top = top + lh
        IF fkTakeKey%(18688, 0) THEN top = top - seen + lh
        IF fkTakeKey%(20736, 0) THEN top = top + seen - lh
        IF fkTakeKey%(18176, 0) THEN top = 0: side = 0
        IF fkTakeKey%(20224, 0) THEN top = fkgLineN * lh
        IF fkTakeKey%(19200, 0) THEN side = side - fkU&(40)
        IF fkTakeKey%(19712, 0) THEN side = side + fkU&(40)
        IF fkShortcut&("Ctrl+C") THEN _CLIPBOARD$ = text
    END IF
    bar = fkU&(10)
    top = fkScrollBar&(fkgX + fkgWw - bar, fkgY + fkU&(2), fkU&(6), fkgHh - 2 * fkU&(2), fkgLineN * lh, seen, top, lh * 3, fkgY, fkgHh)
    fkgsScroll(fkgS) = top: fkgsCaret(fkgS) = fkClamp#(side, 0, 4000)
    c1 = fkgClipX1: c2 = fkgClipY1: c3 = fkgClipX2: c4 = fkgClipY2
    fkClip fkgX + 1, fkgY + fkU&(6), fkgWw - 2 - bar, seen
    fkFill fkgX + 1, fkgY + 1, nw - fkU&(4), fkgHh - 2, fkMix~&(fkgcFace, fkgcMuted, .08)
    FOR i = top \ lh + 1 TO fkgWrapN(wrapNow)
        y = fkgY + fkU&(6) + (i - 1) * lh - top + lh \ 2
        IF y - lh > fkgY + fkgHh THEN EXIT FOR
        one = LTRIM$(STR$(i))
        fkText fkgX + nw - fkU&(11) - fkSpan&(one, mono, LEN(one)), y, one, mono, fkgcMuted
    NEXT
    fkClip fkgX + nw - fkU&(3), fkgY + fkU&(6), fkgWw - nw - bar, seen
    FOR i = top \ lh + 1 TO fkgWrapN(wrapNow)
        y = fkgY + fkU&(6) + (i - 1) * lh - top + lh \ 2
        IF y - lh > fkgY + fkgHh THEN EXIT FOR
        fkCodeLine MID$(text, fkgLineA(wrapNow, i), fkgLineL(wrapNow, i)), fkgX + nw - fkgsCaret(fkgS), y, LCASE$(language)
    NEXT
    fkgClipX1 = c1: fkgClipY1 = c2: fkgClipX2 = c3: fkgClipY2 = c4
    fkRing fkgX, fkgY, fkgWw, fkgHh, fkgRound
END SUB

SUB fkCodeLine (text AS STRING, x AS LONG, y AS LONG, language AS STRING)
    DIM font AS LONG, p AS LONG, q AS LONG, at AS LONG, c AS LONG, word AS STRING, ink AS _UNSIGNED LONG, words AS STRING
    IF language <> "bas" THEN fkMonoText x, y, text, fkInk~&: EXIT SUB
    words = "|if|then|else|elseif|end|sub|function|dim|shared|as|long|string|double|single|integer|for|to|step|next|do|loop|while|wend|until|select|case|exit|print|input|let|goto|gosub|return|type|const|redim|and|or|not|mod|open|close|optional|static|call|system|try|catch|option|"
    p = 1: at = x
    DO WHILE p <= LEN(text)
        c = ASC(text, p): q = p + 1: ink = fkInk~&
        IF c = 39 THEN
            q = LEN(text) + 1: ink = fkgcMuted
        ELSEIF c = 34 THEN
            q = INSTR(p + 1, text, CHR$(34)) + 1
            IF q = 1 THEN q = LEN(text) + 1
            ink = fkgcGood
        ELSEIF fkIsPlain%(c) <> 0 OR c = 95 THEN
            DO WHILE q <= LEN(text)
                IF fkIsPlain%(ASC(text, q)) = 0 AND ASC(text, q) <> 95 THEN EXIT DO
                q = q + 1
            LOOP
            word = LCASE$(MID$(text, p, q - p))
            IF c >= 48 AND c <= 57 THEN
                ink = fkgcWarn
            ELSEIF c = 95 OR INSTR(words, "|" + word + "|") > 0 THEN
                ink = fkgcAccent
            END IF
        ELSE
            DO WHILE q <= LEN(text)
                c = ASC(text, q)
                IF c = 34 OR c = 39 OR c = 95 OR fkIsPlain%(c) <> 0 THEN EXIT DO
                q = q + 1
            LOOP
        END IF
        word = MID$(text, p, q - p)
        ' the font for programs has no Thai letters
        font = fkMonoOr&(word)
        fkText at, y, word, font, ink
        at = at + fkSpan&(word, font, LEN(word)): p = q
    LOOP
END SUB

' A picture to look at closely: the wheel or + and - bring it nearer, dragging or the arrows
' move it, a double click or 0 shows all of it again. id tells one from another.
SUB ImageView (id AS STRING, image AS LONG, OPTIONAL h AS LONG = 0)
    DIM high AS LONG, w AS LONG, ih AS LONG, fit AS DOUBLE, zoom AS DOUBLE, was AS DOUBLE, cx AS DOUBLE, cy AS DOUBLE, z AS LONG, show AS STRING
    high = h
    IF high <= 0 THEN high = fkU&(260)
    fkWidget "imageview", id, 0, high, -1
    fkFill fkgX, fkgY, fkgWw, fkgHh, fkMix~&(fkgcFace, fkgcMuted, .12)
    IF image < -1 AND fkgWw > 8 AND fkgHh > 8 THEN
        w = _WIDTH(image): ih = _HEIGHT(image)
        fit = fkgWw / w
        IF fkgHh / ih < fit THEN fit = fkgHh / ih
        IF fit > 1 THEN fit = 1
        ' the zoom, and the point of the picture in the middle
        zoom = fkgsLong(fkgS): cx = fkgsFrom(fkgS): cy = fkgsTo(fkgS)
        IF zoom <= fit THEN zoom = fit: cx = w / 2: cy = ih / 2
        was = zoom
        IF fkgHover <> 0 AND fkgWheel <> 0 THEN zoom = zoom * 1.25 ^ (-SGN(fkgWheel)): z = -1: fkgWheel = 0
        IF fkgFocused THEN
            IF fkTakeKey%(43, 0) OR fkTakeKey%(43, 1) OR fkTakeKey%(61, 0) THEN zoom = zoom * 1.25
            IF fkTakeKey%(45, 0) THEN zoom = zoom / 1.25
            IF fkTakeKey%(48, 0) THEN zoom = fit
            IF fkTakeKey%(19200, 0) THEN cx = cx - 40 / zoom
            IF fkTakeKey%(19712, 0) THEN cx = cx + 40 / zoom
            IF fkTakeKey%(18432, 0) THEN cy = cy - 40 / zoom
            IF fkTakeKey%(20480, 0) THEN cy = cy + 40 / zoom
        END IF
        IF fkgHover <> 0 AND fkgDouble <> 0 THEN zoom = fit
        zoom = fkClamp#(zoom, fit, 16)
        IF z THEN
            ' the point under the mouse stays there
            cx = cx + (fkgMx - fkgX - fkgWw / 2) * (1 / was - 1 / zoom)
            cy = cy + (fkgMy - fkgY - fkgHh / 2) * (1 / was - 1 / zoom)
        END IF
        IF fkgActive = fkgS AND fkgDown <> 0 AND fkgDouble = 0 THEN
            IF fkgPress = 0 THEN cx = cx - (fkgMx - fkgsCaret(fkgS)) / zoom: cy = cy - (fkgMy - fkgsAnchor(fkgS)) / zoom
            fkgsCaret(fkgS) = fkgMx: fkgsAnchor(fkgS) = fkgMy
        END IF
        IF w * zoom <= fkgWw THEN cx = w / 2 ELSE cx = fkClamp#(cx, fkgWw / 2 / zoom, w - fkgWw / 2 / zoom)
        IF ih * zoom <= fkgHh THEN cy = ih / 2 ELSE cy = fkClamp#(cy, fkgHh / 2 / zoom, ih - fkgHh / 2 / zoom)
        fkgsLong(fkgS) = zoom: fkgsFrom(fkgS) = cx: fkgsTo(fkgS) = cy
        IF zoom > fit THEN fkCursor "LINK"
        fkPut image, fkgX + fkgWw / 2 - cx * zoom, fkgY + fkgHh / 2 - cy * zoom, w * zoom, ih * zoom, fkgX, fkgY, fkgWw, fkgHh
        IF zoom > fit THEN
            show = LTRIM$(STR$(CLNG(zoom * 100))) + "%": w = fkSpan&(show, fkgSmall, LEN(show)) + fkU&(14)
            fkRound fkgX + fkgWw - w - fkU&(6), fkgY + fkgHh - fkU&(28), w, fkU&(22), fkU&(5), fkThin~&(fkgcInk, .75)
            fkTextIn show, fkgX + fkgWw - w - fkU&(6), w, fkgY + fkgHh - fkU&(17), fkgSmall, fkgcFace, 1
        END IF
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, 0
END SUB

' A whole image at (x, y), w by h pixels, only the part of it that is in the box.
SUB fkPut (image AS LONG, x AS DOUBLE, y AS DOUBLE, w AS DOUBLE, h AS DOUBLE, bx AS LONG, by AS LONG, bw AS LONG, bh AS LONG)
    DIM x1 AS LONG, y1 AS LONG, x2 AS LONG, y2 AS LONG, kx AS DOUBLE, ky AS DOUBLE
    IF fkgMute <> 0 OR image >= -1 OR w < 1 OR h < 1 THEN EXIT SUB
    x1 = fkMost&(fkMost&(INT(x), bx), fkgClipX1): y1 = fkMost&(fkMost&(INT(y), by), fkgClipY1)
    x2 = -fkMost&(fkMost&(-INT(x + w - 1), -(bx + bw - 1)), -fkgClipX2)
    y2 = -fkMost&(fkMost&(-INT(y + h - 1), -(by + bh - 1)), -fkgClipY2)
    IF x1 > x2 OR y1 > y2 THEN EXIT SUB
    kx = _WIDTH(image) / w: ky = _HEIGHT(image) / h
    _PUTIMAGE (x1, y1)-(x2, y2), image, _DEST, (fkClamp#((x1 - x) * kx, 0, _WIDTH(image) - 1), fkClamp#((y1 - y) * ky, 0, _HEIGHT(image) - 1))-(fkClamp#((x2 - x) * kx, 0, _WIDTH(image) - 1), fkClamp#((y2 - y) * ky, 0, _HEIGHT(image) - 1))
END SUB

' Pictures one after the other: n = CarouselBox(pictures&(), 5, n, 4) goes on every 4 seconds;
' without seconds only the arrows, the dots and the keyboard do.
FUNCTION CarouselBox& (images() AS LONG, count AS LONG, value AS LONG, OPTIONAL seconds AS DOUBLE = 0)
    DIM now AS LONG, i AS LONG, k AS LONG, at AS DOUBLE, z AS DOUBLE, w AS LONG, h AS LONG, b AS LONG, x AS LONG, first AS LONG, hot AS LONG
    IF fkgNextId = "" THEN fkgNextId = "carouselbox"
    fkWidget "carouselbox", "", 0, fkU&(220), -1
    IF count < 1 THEN EXIT FUNCTION
    first = LBOUND(images): now = fkClamp#(value, 1, count)
    IF fkgIsNew THEN fkgsTime(fkgS) = fkgNow
    IF seconds > 0 AND fkgHover = 0 AND fkgOff = 0 AND fkgNow - fkgsTime(fkgS) > seconds THEN now = now MOD count + 1
    IF fkgFocused THEN
        IF fkTakeKey%(19200, 0) THEN now = (now + count - 2) MOD count + 1
        IF fkTakeKey%(19712, 0) THEN now = now MOD count + 1
    END IF
    b = fkU&(36)
    FOR i = 0 TO 1
        IF fkOver%(fkgX + i * (fkgWw - b), fkgY, b, fkgHh - fkU&(24)) AND fkgPress <> 0 AND count > 1 THEN now = (now - 1 + 2 * i - 1 + count) MOD count + 1
    NEXT
    x = fkgX + (fkgWw - count * fkU&(16)) \ 2
    FOR i = 1 TO count
        IF fkgPress THEN IF fkOver%(x + (i - 1) * fkU&(16), fkgY + fkgHh - fkU&(24), fkU&(16), fkU&(24)) THEN now = i
    NEXT
    fkFill fkgX, fkgY, fkgWw, fkgHh, fkMix~&(fkgcFace, fkgcMuted, .12)
    at = fkEase!(2, now * 1000, .35) / 1000
    FOR i = INT(at) TO INT(at) + 1
        IF i >= 1 AND i <= count THEN
            k = images(first + i - 1)
            IF k < -1 THEN
                w = _WIDTH(k): h = _HEIGHT(k): z = fkgWw / w
                IF fkgHh / h < z THEN z = fkgHh / h
                fkPut k, fkgX + (i - at) * fkgWw + (fkgWw - w * z) / 2, fkgY + (fkgHh - h * z) / 2, w * z, h * z, fkgX, fkgY, fkgWw, fkgHh
            END IF
        END IF
    NEXT
    IF count > 1 THEN
        FOR i = 0 TO 1
            hot = fkOver%(fkgX + i * (fkgWw - b), fkgY, b, fkgHh - fkU&(24))
            fkDisc fkgX + i * (fkgWw - b) + b / 2, fkgY + fkgHh / 2, b * .38, fkThin~&(fkgcFace, .55 + .4 * ABS(hot <> 0))
            fkIcon fkItem$("left|right", i + 1), fkgX + i * (fkgWw - b) + (b - fkU&(16)) \ 2, fkgY + fkgHh \ 2, 0, fkgcInk
        NEXT
        FOR i = 1 TO count
            fkDisc x + (i - .5) * fkU&(16), fkgY + fkgHh - fkU&(12), fkU&(5), fkThin~&(fkgcFace, .8)
            IF i = now THEN fkDisc x + (i - .5) * fkU&(16), fkgY + fkgHh - fkU&(12), fkU&(4), fkgcAccent
        NEXT
    END IF
    fkRing fkgX, fkgY, fkgWw, fkgHh, 0
    IF now <> value THEN fkgChanged = -1: fkgsTime(fkgS) = fkgNow
    CarouselBox& = now
END FUNCTION
