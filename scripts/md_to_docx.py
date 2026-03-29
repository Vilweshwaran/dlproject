import re
from pathlib import Path
from docx import Document
from docx.shared import Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.shared import Pt

ROOT = Path(__file__).resolve().parents[1]
IN_FILE = ROOT / "PROJECT_REPORT_RL_MAZE.md"
OUT_FILE = ROOT / "PROJECT_REPORT_RL_MAZE.docx"


def flush_paragraph(doc: Document, text: str) -> None:
    if text.strip():
        p = doc.add_paragraph(text.strip())
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY


def apply_default_style(doc: Document) -> None:
    # Body text styles
    normal = doc.styles["Normal"]
    normal.font.name = "Times New Roman"
    normal._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    normal.font.size = Pt(12)
    normal.paragraph_format.space_after = Pt(8)
    normal.paragraph_format.line_spacing = 1.15
    
    # Heading 1 style
    h1 = doc.styles["Heading 1"]
    h1.font.name = "Arial"
    h1.font.size = Pt(16)
    h1.font.bold = True
    h1.font.color.rgb = RGBColor(0, 0, 0)
    h1.paragraph_format.space_before = Pt(16)
    h1.paragraph_format.space_after = Pt(8)
    
    # Heading 2 style
    h2 = doc.styles["Heading 2"]
    h2.font.name = "Arial"
    h2.font.size = Pt(14)
    h2.font.bold = True
    h2.font.color.rgb = RGBColor(0, 0, 0)
    h2.paragraph_format.space_before = Pt(14)
    h2.paragraph_format.space_after = Pt(6)
    
    # Heading 3 style
    h3 = doc.styles["Heading 3"]
    h3.font.name = "Arial"
    h3.font.size = Pt(12)
    h3.font.bold = True
    h3.font.color.rgb = RGBColor(0, 0, 0)
    h3.paragraph_format.space_before = Pt(12)
    h3.paragraph_format.space_after = Pt(4)

    # Lists
    for style_name in ["List Bullet", "List Number"]:
        if style_name in doc.styles:
            list_style = doc.styles[style_name]
            list_style.font.name = "Times New Roman"
            list_style.font.size = Pt(12)
            list_style.paragraph_format.space_after = Pt(4)
            list_style.paragraph_format.line_spacing = 1.15


def main() -> None:
    doc = Document()
    apply_default_style(doc)
    pending_para = []

    for raw in IN_FILE.read_text(encoding="utf-8").splitlines():
        line = raw.rstrip()

        if not line.strip():
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            continue

        if line.startswith("# "):
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            h = doc.add_heading(line[2:].strip(), level=1)
            h.alignment = WD_ALIGN_PARAGRAPH.CENTER
            continue
        if line.startswith("## "):
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            h = doc.add_heading(line[3:].strip(), level=2)
            h.alignment = WD_ALIGN_PARAGRAPH.LEFT
            continue
        if line.startswith("### "):
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            h = doc.add_heading(line[4:].strip(), level=3)
            h.alignment = WD_ALIGN_PARAGRAPH.LEFT
            continue

        image_match = re.match(r"!\[(.*?)\]\((.*?)\)", line.strip())
        if image_match:
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            alt_text, img_path = image_match.groups()
            resolved = (ROOT / img_path).resolve()
            if resolved.exists():
                cap = doc.add_paragraph(alt_text if alt_text else "Image")
                cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
                pic_para = doc.add_paragraph()
                pic_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
                run = pic_para.add_run()
                run.add_picture(str(resolved), width=Inches(5.8))
            else:
                doc.add_paragraph(f"[Missing image: {img_path}]")
            continue

        if line.startswith("- "):
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            p = doc.add_paragraph(line[2:].strip(), style="List Bullet")
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            continue

        num_match = re.match(r"^(\d+)\.\s+(.*)", line)
        if num_match:
            if pending_para:
                flush_paragraph(doc, " ".join(pending_para))
                pending_para = []
            p = doc.add_paragraph(num_match.group(2).strip(), style="List Number")
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            continue

        if line.startswith("```"):
            # Skip fenced code markers.
            continue

        pending_para.append(line)

    if pending_para:
        flush_paragraph(doc, " ".join(pending_para))

    doc.save(OUT_FILE)
    print(f"Created {OUT_FILE}")


if __name__ == "__main__":
    main()
