'===============================================================================
' formkit_codes ('$IMPORT:'formkit_codes')
'===============================================================================
' Codes to scan for formkit, drawn by codemark: QrBox, BarcodeBox and PromptPayBox.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_codes'
'   Form "Pay", 360, 420
'   DO WHILE FormOpen
'       PromptPayBox "081-234-5678", 120
'   LOOP
'   SYSTEM
'
' Names that start with fkx are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit'
'$IMPORT:'codemark'
'$IMPORT:'siamtext'

' A QR code of a text, size pixels wide and high, or as wide as there is room for. caption is
' a line under it. level is "L", "M", "Q" or "H": how much of it may be dirty. It is always
' dark on white, for a phone cannot read it the other way round.
SUB QrBox (text AS STRING, OPTIONAL caption AS STRING = "", OPTIONAL size AS LONG = 0, OPTIONAL level AS STRING = "M")
    DIM side AS LONG, img AS LONG, made AS LONG, foot AS LONG, scale AS LONG, n AS LONG, x AS LONG
    side = size
    IF side <= 0 THEN side = fkClamp#(fkFlowWidth&, 60, fkU&(220))
    IF caption <> "" THEN foot = fkU&(24)
    fkPlain "qrbox", side, side + foot
    side = -fkMost&(-fkgWw, -(fkgHh - foot))
    IF side < 21 THEN EXIT SUB
    x = fkgX + (fkgWw - side) \ 2
    ' it is made once and kept
    img = fkMade&("qr" + STR$(side) + level + CHR$(0) + text, side, side, made)
    IF made THEN
        fkOnImage img
        CLS , _RGB32(255, 255, 255)
        IF QrMake%(text, level) THEN
            n = QrSize& + 8: scale = side \ n
            IF scale < 1 THEN scale = 1
            QrDraw text, (side - n * scale) \ 2, (side - n * scale) \ 2, scale, 4, level, _RGB32(0, 0, 0), _RGB32(255, 255, 255)
        ELSE
            fkxFault CodeError$, side, side
        END IF
        fkOffImage
    END IF
    fkxShow img, x, fkgY, side, side
    IF foot THEN fkTextIn fkFit$(caption, fkgSmall, fkgWw), fkgX, fkgWw, fkgY + side + fkU&(13), fkgSmall, fkgcMuted, 1
END SUB

' A barcode with its text under it. kind is "ean13", "ean8", "upca" or "code128".
SUB BarcodeBox (code AS STRING, OPTIONAL kind AS STRING = "code128", OPTIONAL h AS LONG = 0)
    DIM bars AS STRING, show AS STRING, full AS LONG, w AS LONG, high AS LONG, img AS LONG, made AS LONG, scale AS LONG
    high = h
    IF high <= 0 THEN high = fkU&(90)
    fkPlain "barcodebox", 0, high
    IF fkgWw < 40 OR fkgHh < 30 THEN EXIT SUB
    img = fkMade&("bars" + STR$(fkgWw) + STR$(fkgHh) + STR$(fkgFontAge) + STR$(fkgPx) + LCASE$(kind) + CHR$(0) + code, fkgWw, fkgHh, made)
    IF made THEN
        SELECT CASE LCASE$(kind)
            CASE "ean13": bars = Ean13Bars$(code): full = 13
            CASE "ean8": bars = Ean8Bars$(code): full = 8
            CASE "upca": bars = UpcaBars$(code): full = 12
            CASE ELSE: bars = Code128Bars$(code)
        END SELECT
        fkOnImage img
        CLS , _RGB32(255, 255, 255)
        IF bars = "" THEN
            fkxFault CodeError$, fkgWw, fkgHh
        ELSE
            ' 10 modules on each side stay white
            scale = fkgWw \ (LEN(bars) + 20)
            IF scale < 1 THEN
                fkxFault "Too narrow for this code", fkgWw, fkgHh
            ELSE
                w = LEN(bars) * scale: show = code
                ' the check digit is in the bars, so it is in the text too
                IF LEN(code) = full - 1 THEN show = code + LTRIM$(STR$(EanCheckDigit%(code)))
                BarDraw bars, (fkgWw - w) \ 2, fkU&(8), scale, fkgHh - fkU&(32), 0, _RGB32(0, 0, 0), _RGB32(255, 255, 255)
                fkTextIn fkFit$(show, fkgSmall, fkgWw), 0, fkgWw, fkgHh - fkU&(12), fkgSmall, _RGB32(0, 0, 0), 1
            END IF
        END IF
        fkOffImage
    END IF
    fkxShow img, fkgX, fkgY, fkgWw, fkgHh
END SUB

' A PromptPay QR code for a phone number, a tax number or an e-wallet, with the amount and
' its words in Thai under it, or caption. An amount of 0 is typed by the one who pays. It
' gives 0, and shows no code, when target or amount is not right, so that no money goes astray.
FUNCTION PromptPayBox% (target AS STRING, OPTIONAL amount AS DOUBLE = 0, OPTIONAL size AS LONG = 0, OPTIONAL caption AS STRING = "")
    DIM pay AS STRING
    pay = PromptPayPayload$(target, amount)
    IF amount < 0 THEN pay = ""
    IF pay = "" THEN
        NextColor FormColor("bad")
        Paragraph "PromptPay: " + target
        EXIT FUNCTION
    END IF
    IF caption <> "" THEN
        QrBox pay, caption, size
    ELSEIF amount > 0 THEN
        QrBox pay, ThaiMoney$(amount) + "  " + BahtText$(amount), size
    ELSE
        QrBox pay, "PromptPay", size
    END IF
    PromptPayBox% = -1
END FUNCTION

' Puts a kept image on the window, only the part of it that is to be seen.
SUB fkxShow (img AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    IF fkgMute = 0 THEN fkPiece img, 0, 0, w, h, x, y
END SUB

' Why there is no code, in the place of it.
SUB fkxFault (why AS STRING, w AS LONG, h AS LONG)
    DIM show AS STRING
    show = fkFit$(why, fkgSmall, w - 8)
    fkTextIn show, 0, w, h \ 2, fkgSmall, _RGB32(180, 30, 30), 1
END SUB
