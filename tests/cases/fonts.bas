' The font found on this computer: its size differs from one to another, but a
' mark takes no room, and a line is as wide as its parts.
'$IMPORT:'formkit'
$CONSOLE
Form "fonts", 400, 200
q = FormOpen
IF FormTextWidth("ที่นี่") = FormTextWidth("ทน") THEN _ECHO "marks take no room"
IF FormTextWidth("น้ำ") = FormTextWidth("นา") THEN _ECHO "sara am is as wide as sara aa"
IF FormTextWidth("abc") + FormTextWidth("ก") = FormTextWidth("abcก") THEN _ECHO "widths add up"
IF FormTextWidth("Title", "title") > FormTextWidth("Title") THEN _ECHO "titles are larger"
IF FormTextWidth("Small", "small") < FormTextWidth("Small") THEN _ECHO "notes are smaller"
w = FormTextWidth("Hello")
FormTextSize 32
IF FormTextWidth("Hello") > w * 1.6 THEN _ECHO "the text size changes every width"
Heading "กตัญญู ผู้ใหญ่ ฟื้น ป่า"
_SOURCE _DEST
FOR y = WidgetY TO WidgetY + WidgetHeight - 1
    FOR x = WidgetX TO WidgetX + WidgetWidth - 1
        IF POINT(x, y) <> FormColor("back") THEN dots = dots + 1
    NEXT
NEXT
IF dots > 300 THEN _ECHO "letters are drawn"
FormSpareFont "none"
IF FormCanShow("Hello กตัญญู") THEN _ECHO "Latin and Thai can be shown"
IF FormCanShow("Hello ら") = 0 THEN _ECHO "kana need a font that has them"
SYSTEM
