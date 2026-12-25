' What only shows something: usual values, values that make no sense, and very many of them.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM x AS LONG, i AS LONG, b AS LONG, s AS STRING, y AS LONG, kinds AS STRING, n AS LONG, sum AS LONG
DIM none(1 TO 1) AS LONG
Form "displays", 600, 700
FormFont "builtin"
FormAnimate 0
kinds = "bar|line|area|pie|ring|stack|combo|hbar|hstack|scatter|radar|candle|heat|nonsense"
DO WHILE FormOpen
    x = x + 1
    SELECT CASE x
        CASE 1
            FOR i = 1 TO ItemCount(kinds)
                NextHeight 150: y = Ink(0)
                ChartBox ItemOf(kinds, i), "a|b|c", "A:1,2|2,3|3,1;B:2,2|1,1|4,4;C:1|1|1;D:2|3|2"
                IF Ink(1) < 5 THEN _ECHO "empty chart " + ItemOf(kinds, i)
                NextAt 10, 10, 200, 150
                NextChart "min:5 max:1 digits:99 legend:foot prefix:$ tips smooth commas what:ever"
                ChartBox ItemOf(kinds, i), "", "-1|x||1e999;;:"
                NextAt 10, 10, 200, 150: ChartBox ItemOf(kinds, i), "", ""
                NextChart "min:1e20 max:1e20"
                NextAt 10, 10, 200, 150: ChartBox ItemOf(kinds, i), "a|b|c", "A:1|2|3"
                NextAt 10, 10, 41, 41: ChartBox ItemOf(kinds, i), "a|b", "A:1|2"
            NEXT
            _ECHO "charts"
        CASE 2
            Badge "": Badge "New", "odd": BadgeOn "99": AvatarBox "": AvatarBox "ก ข", 0, -4: AvatarBox "Ann Lee", 12345
            StatCard "", "": StatCard "ยอดขาย", "1,000", "-5%", "nothing", "x|y"
            AlertBar "", "": AlertBar "warning", STRING$(500, "w"): b = AlertBox("ok", "", -1)
            SkeletonBox -3: SkeletonBox 3: b = EmptyBox("", ""): KeyCaps "": KeyCaps "Ctrl+Shift+F1"
            ProgressRing -4: ProgressRing 99, "x", 3: GaugeBox "", 5, 5, 5: GaugeBox "a", -9, 0, 10, "x|=|5=good", " km"
            SparkLine "": SparkLine "5": SparkLine "1|1|1", "bar": SparkLine "a|b", "odd"
            TimelineBox "", 5: TimelineBox "a=b=c|=|d", -1
            _ECHO "small things"
        CASE 3
            s = MarkdownBox(""): s = s + MarkdownBox("**never closed `code [link](x *a")
            s = s + MarkdownBox("```" + CHR$(10) + "open block"): s = s + MarkdownBox("[](")
            s = s + MarkdownBox("####### x" + CHR$(13) + CHR$(10) + "> " + CHR$(10) + "- " + CHR$(10) + "1. ")
            s = s + MarkdownBox(STRING$(3000, "x") + STRING$(300, "ก"))
            CodeView "": CodeView "x$ = " + CHR$(34) + "never closed", "odd", 60: CodeView STRING$(5000, CHR$(10)), "bas", 60
            ImageView "none", 0, 60: b = CarouselBox(none(), 0, 7): NextHeight 60: b = CarouselBox(none(), 1, 7)
            _ECHO "texts [" + s + "]" + STR$(b)
        CASE 4, 5
            ' more widgets and more different texts than are kept
            ColumnAt 0, 0, 600: LayoutGap 0
            FOR i = 1 TO 200
                RowOf 13
                FOR n = 1 TO 13: NextHeight 3: b = Button(STR$(i * 13 + n + x * 9999)): sum = sum + WidgetX: NEXT
            NEXT
            IF x = 5 THEN _ECHO "many" + STR$(sum)
        CASE ELSE: FormClose
    END SELECT
LOOP
SYSTEM

' How many different colours are along the middle of the last widget.
FUNCTION Ink& (real AS LONG)
    DIM i AS LONG, n AS LONG
    IF real = 0 THEN EXIT FUNCTION
    _SOURCE _DEST
    FOR i = WidgetX TO WidgetX + WidgetWidth - 2
        IF POINT(i, WidgetY + WidgetHeight \ 2) <> POINT(i + 1, WidgetY + WidgetHeight \ 2) THEN n = n + 1
    NEXT
    IF WidgetY + WidgetHeight > 690 THEN n = 99
    Ink = n
END FUNCTION
