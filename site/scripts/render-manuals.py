"""Render the site's compiled tutorial catalog as editable Word manuals."""

from io import BytesIO
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor
from PIL import Image


def configure(document, locale):
    section = document.sections[0]
    section.page_width = Inches(8.5)
    section.page_height = Inches(11)
    section.top_margin = section.bottom_margin = Inches(0.8)
    section.left_margin = section.right_margin = Inches(0.9)

    font = "Noto Sans Myanmar" if locale == "my" else "Times New Roman"
    for name in ("Normal", "Title", "Heading 1", "Heading 2", "List Number", "Caption"):
        style = document.styles[name]
        style.font.name = font
        style.font.color.rgb = RGBColor.from_string("222222")
        style.font.size = Pt(12)
        rpr = style.element.get_or_add_rPr()
        fonts = rpr.rFonts
        for attribute in ("asciiTheme", "hAnsiTheme", "eastAsiaTheme", "cstheme"):
            fonts.attrib.pop(qn(f"w:{attribute}"), None)
        for attribute in ("ascii", "hAnsi", "cs", "eastAsia"):
            fonts.set(qn(f"w:{attribute}"), font)
        lang = OxmlElement("w:lang")
        lang.set(qn("w:val"), "my-MM" if locale == "my" else "en-US")
        rpr.append(lang)
    for heading, size in (("Title", 24), ("Heading 1", 17), ("Heading 2", 14)):
        style = document.styles[heading]
        style.font.size = Pt(size)
        style.font.bold = True
        style.paragraph_format.keep_with_next = True
        style.paragraph_format.space_before = Pt(13 if heading != "Title" else 0)
    title_border = document.styles["Title"].element.find(".//" + qn("w:pBdr"))
    if title_border is not None:
        title_border.getparent().remove(title_border)
    normal = document.styles["Normal"].paragraph_format
    normal.line_spacing = 1.16
    normal.space_after = Pt(6)
    caption = document.styles["Caption"]
    caption.font.size = Pt(10)
    caption.paragraph_format.space_before = Pt(4)

    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    field = OxmlElement("w:fldSimple")
    field.set(qn("w:instr"), "PAGE")
    footer._p.append(field)


def new_step_list(document):
    numbering = document.part.numbering_part.element
    style_num = document.styles["List Number"].element.pPr.numPr.numId.val
    abstract_num = numbering.num_having_numId(style_num).abstractNumId.val
    num = numbering.add_num(abstract_num)
    num.add_lvlOverride(0).add_startOverride(1)
    return num.numId


def add_numbered_steps(document, items, number_id):
    for item in items:
        paragraph = document.add_paragraph(item, style="List Number")
        num = paragraph._p.get_or_add_pPr().get_or_add_numPr()
        num.get_or_add_ilvl().val = 0
        num.get_or_add_numId().val = number_id


def add_table(document, block):
    rows = [block["headers"], *block["rows"]]
    table = document.add_table(rows=0, cols=len(rows[0]))
    table.style = "Table Grid"
    for index, values in enumerate(rows):
        row = table.add_row()
        properties = row._tr.get_or_add_trPr()
        properties.append(OxmlElement("w:cantSplit"))
        if index == 0:
            properties.append(OxmlElement("w:tblHeader"))
        for cell, value in zip(row.cells, values):
            run = cell.paragraphs[0].add_run(value)
            if index == 0:
                run.bold = True
                cell.paragraphs[0].paragraph_format.keep_with_next = True
                shade = OxmlElement("w:shd")
                shade.set(qn("w:fill"), "EEEEEA")
                cell._tc.get_or_add_tcPr().append(shade)


def add_image(document, public, block):
    path = public / block["src"].lstrip("/")
    with Image.open(path) as screenshot:
        width = min(6.4, 4.35 * screenshot.width / screenshot.height)
        stream = BytesIO()
        screenshot.convert("RGB").save(stream, format="PNG")
    stream.seek(0)
    picture_paragraph = document.add_paragraph()
    picture_paragraph.paragraph_format.keep_with_next = True
    shape = picture_paragraph.add_run().add_picture(stream, width=Inches(width))
    shape._inline.docPr.set("descr", block["alt"])
    document.add_paragraph(block["alt"], style="Caption")


def build_manual(manual, public):
    document = Document()
    configure(document, manual["locale"])
    document.core_properties.title = f'AutoX {manual["title"]}'
    document.core_properties.author = "AutoX"
    document.core_properties.language = manual["locale"]
    document.add_paragraph(document.core_properties.title, style="Title")
    document.add_paragraph(manual["summary"])

    for article in manual["articles"]:
        document.add_heading(article["title"], level=1)
        date = document.add_paragraph(style="Caption")
        date.add_run(f'{manual["labels"]["lastUpdated"]} {article["date"]}')
        date.paragraph_format.keep_with_next = True
        number_id = None
        for block in article["blocks"]:
            kind = block["kind"]
            if block.get("heading"):
                document.add_heading(block["heading"], level=2)
            if kind == "paragraph":
                document.add_paragraph(block["text"])
            elif kind in ("note", "warning"):
                paragraph = document.add_paragraph()
                paragraph.add_run(manual["labels"][kind] + " ").bold = True
                paragraph.add_run(block["text"])
            elif kind == "steps":
                if number_id is None:
                    number_id = new_step_list(document)
                add_numbered_steps(document, block["items"], number_id)
            elif kind == "table":
                add_table(document, block)
            elif kind == "screenshot":
                add_image(document, public, block)
    return document


def save_stable(document, target):
    source = BytesIO()
    document.save(source)
    with ZipFile(source) as original, ZipFile(target, "w") as stable:
        for name in original.namelist():
            # ZIP timestamps would otherwise make an unchanged manual look new to Drive.
            stable.writestr(ZipInfo(name), original.read(name), compress_type=ZIP_DEFLATED)


def main():
    public, output = map(Path, sys.argv[1:])
    manuals = json.load(sys.stdin)
    output.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix=".manuals-", dir=output) as temporary:
        staging = Path(temporary)
        for manual in manuals:
            save_stable(build_manual(manual, public), staging / manual["filename"])
        for manual in manuals:
            staged = staging / manual["filename"]
            staged.replace(output / staged.name)


if __name__ == "__main__":
    main()
