"""Writes bas/formkit_icons.bas from the SVG files of the icons of Alovira.

    python tools/icons.py path/to/Alovira/crates/alovira-icons/svg
"""

import sys
import xml.etree.ElementTree as ElementTree
from pathlib import Path

SVG = "{http://www.w3.org/2000/svg}"
WIDE = 1000  # of a line of text in the module: few long lines compile faster

HEAD = """\
'===============================================================================
' formkit_icons ('$IMPORT:'formkit_icons')
'===============================================================================
' {count} more icons for formkit: those of Alovira, https://github.com/thirawat27/Alovira
' (Apache-2.0). Import it, and every place that takes the name of an icon knows them:
' buttons, tool bars, side bars, tables, styles and FormIcon.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_icons'
'   Form "Trip", 640, 480
'   DO WHILE FormOpen
'       NextIcon "package-plus"
'       IF Button("Pack") THEN Toast "Done"
'   LOOP
'   SYSTEM
'
'   bell-solid                 filled; star, heart and others are, and have star-line
'   circle-plus square-plus    in a frame, also circle-plus-solid
'   document-plus              with a mark: plus minus close check upload download share
'                              alert clock search heart star
'   bell-off                   crossed out
'
' A name that formkit has itself, as "bell", stays the one of formkit; "alovira-bell" is
' the one from here. FormIconNames finds names.
'
' Written by tools/icons.py. Names that start with fk are the module's own.
'===============================================================================

'$IMPORT:'formkit'

fkiFill

' The names of the icons that have all words of find in them, with "|" between them; without
' find all of them. Those of formkit come first.
FUNCTION FormIconNames$ (OPTIONAL find AS STRING = "")
    DIM r AS STRING, one AS STRING, own AS STRING, all AS STRING, p AS LONG, q AS LONG, i AS LONG, n AS LONG, fits AS LONG
    own = ";" + fkIconNames$: all = own + MID$(fkgIconList, 2)
    n = fkiWords&(find)
    REDIM word(0 TO n) AS STRING
    FOR i = 1 TO n: word(i) = fkiWord$(find, i): NEXT
    p = 2
    DO WHILE p < LEN(all)
        q = INSTR(p, all, ";")
        one = MID$(all, p, q - p): i = INSTR(one, "=")
        ' one that formkit has as well is there already
        fits = -1
        IF i > 0 THEN one = LEFT$(one, i - 1): fits = (INSTR(own, ";" + one + ";") = 0)
        FOR i = 1 TO n
            IF INSTR(one, word(i)) = 0 THEN fits = 0
        NEXT
        IF fits THEN
            IF r <> "" THEN r = r + "|"
            r = r + one
        END IF
        p = q + 1
    LOOP
    FormIconNames$ = r
END FUNCTION

FUNCTION fkiWords& (find AS STRING)
    DIM n AS LONG
    DO WHILE fkiWord$(find, n + 1) <> "": n = n + 1: LOOP
    fkiWords& = n
END FUNCTION

' The nth word of what is looked for.
FUNCTION fkiWord$ (find AS STRING, n AS LONG)
    DIM s AS STRING, p AS LONG, i AS LONG
    s = LTRIM$(LCASE$(find)) + " "
    FOR i = 2 TO n
        p = INSTR(s, " "): s = LTRIM$(MID$(s, p + 1)) + " "
    NEXT
    fkiWord$ = LEFT$(s, INSTR(s, " ") - 1)
END FUNCTION

SUB fkiFill
    DIM t AS STRING
"""


def part(path, cut):
    words = ["cut"] if cut else []
    width = path.get("stroke-width", "1.9")
    if path.get("stroke") == "none":
        words.append("fill")
    elif width != "1.9":
        words.append(width)
    text = " ".join([*words, path.get("d")])
    if any(c in text for c in ';|="') or "e" in path.get("d"):
        raise ValueError(f"cannot write {text}")
    return text


def parts(parent, masks):
    found = []
    for child in parent:
        if child.tag == SVG + "path":
            found.append(part(child, False))
        elif child.tag == SVG + "g":
            found += parts(child, masks)
            hole = masks[child.get("mask").removeprefix("url(#").removesuffix(")")]
            found += [part(p, True) for p in hole if p.get("fill") != "#fff"]
    return found


def lines(text):
    while text:
        yield f'    t = t + "{text[:WIDE]}"\n'
        text = text[WIDE:]


def main(folder):
    places, shapes, names = {}, "", ";"
    files = sorted(Path(folder).glob("*.svg"), key=lambda f: f.stem)
    for file in files:
        root = ElementTree.parse(file).getroot()
        if root.get("viewBox") != "0 0 24 24":
            sys.exit(f"{file.name}: the grid is not 24 by 24")
        mine = []
        for one in parts(root, {m.get("id"): m for m in root.iter(SVG + "mask")}):
            if one not in places:
                places[one] = len(shapes) + 1
                shapes += one + ";"
            mine.append(str(places[one]))
        names += f"{file.stem}={','.join(mine)};"
    out = HEAD.replace("{count}", f"{len(files):,}")
    out += "    ' the names, and where their parts are\n" + "".join(lines(names))
    out += '    fkgIconList = t: t = ""\n    \' the parts\n' + "".join(lines(shapes))
    out += "    fkgIconPart = t\nEND SUB\n"
    target = Path(__file__).parent.parent / "bas" / "formkit_icons.bas"
    target.write_text(out, encoding="utf-8", newline="\n")
    print(f"{len(files)} icons, {len(places)} parts, {len(out):,} bytes")


if len(sys.argv) != 2:
    sys.exit(__doc__)
main(sys.argv[1])
