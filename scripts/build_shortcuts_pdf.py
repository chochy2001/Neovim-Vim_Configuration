"""Build the large-print Neovim reference PDF from docs/ATAJOS.md."""

import argparse
from dataclasses import dataclass
import hashlib
import html
import json
from pathlib import Path
import re
from tempfile import TemporaryDirectory

from pypdf import PdfReader
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase.pdfmetrics import stringWidth
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "docs/ATAJOS.md"
PDF = ROOT / "ATAJOS.pdf"
PAGE_W, PAGE_H = A4
MARGIN = 44
WIDTH = PAGE_W - 2 * MARGIN
INK = HexColor("#191c31")
SUBTLE = HexColor("#494d65")
ACCENT = HexColor("#5637a0")
PALE = HexColor("#f1edf9")
LINE = HexColor("#dcd6ea")
WHITE = HexColor("#ffffff")
KEY_PATTERN = r"`([^`]+)`"
PAGES_URL = "https://chochy2001.github.io/Neovim-Vim_Configuration/"


@dataclass
class Card:
    keys: str
    mode: str
    action: str
    before: str = ""
    examples: tuple[str, ...] = ()

    @property
    def label(self):
        if not self.mode:
            return self.keys.replace("`", "")
        return re.sub(KEY_PATTERN, lambda m: readable_key(m[1]), self.keys)


@dataclass
class Section:
    title: str
    use: str
    exercise: str
    snippet: tuple[str, ...]
    cards: list[Card]


def subject():
    text = SOURCE.read_text(encoding="utf-8")
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()
    return f"ATAJOS.md SHA256:{digest}"


def read_sections():
    sections = []
    for block in re.split(r"(?m)^## ", SOURCE.read_text(encoding="utf-8"))[1:]:
        title, body = block.split("\n", 1)
        directions, _, table = body.partition("\n| ")
        directions, fence, code = directions.partition("\n```")
        snippet = ()
        if fence:
            _, _, content = code.partition("\n")
            example, closing_fence, trailing = content.partition("\n```")
            assert example and closing_fence and not trailing.strip(), f"Bloque de código incompleto: {title}"
            snippet = tuple(example.splitlines())
        match = re.search(r"\*\*Usa\*\* (.+?)\*\*Prueba\*\* (.+)", directions, re.S)
        assert match, title
        use, exercise = (" ".join(text.split()) for text in match.groups())
        cards = []
        for row in table.splitlines()[2:]:
            if not row.startswith("| "):
                continue
            cells = [cell.strip() for cell in row[1:-1].split("|")]
            if len(cells) == 5:
                keys, mode, action, before, examples = cells
                cards.append(Card(keys, mode, action, before, tuple(s.strip() for s in examples.split("<br>"))))
            else:
                keys, action = cells
                cards.append(Card(keys, "", action))
        assert cards or snippet, title
        sections.append(Section(title, use, exercise, snippet, cards))
    return sections


def readable_key(key):
    modifiers = {"C": "Ctrl", "A": "Alt", "M": "Alt", "S": "Shift"}

    def format_chord(match):
        parts = match[1].rstrip("-").split("-")
        name = match[2].upper() if "S" in parts else match[2].lower()
        return "+".join([modifiers[part] for part in parts] + [name])

    key = re.sub(
        r"<(?:leader|space)>([A-Za-z0-9]+)",
        lambda match: "Espacio " + " ".join(match[1]),
        key,
        flags=re.I,
    )
    key = re.sub(r"<(?:leader|space)>", "Espacio ", key, flags=re.I)
    key = key.replace("<C-\\><C-n>", "Ctrl+\\, Ctrl+n")
    key = key.replace("<Char-96>", "Acento grave (`)")
    key = re.sub(r"<((?:[CASM]-)+)([^>]+)>", format_chord, key)
    return key.replace("Ctrl+space", "Ctrl+Espacio").replace("<CR>", "Enter").replace("<Tab>", "Tab").strip()


def table_keys(text):
    """Read keys from the Workflow tables, excluding the list of prefixes."""
    found = set()
    enabled = True
    for line in text.splitlines():
        if line.startswith("## "):
            enabled = line.rstrip() not in ("## Prefix Reference", "## Workflow Tips")
        if enabled and line.startswith("| `"):
            found.update(re.findall(KEY_PATTERN, line.split("|")[1]))
    return found


def canonical(key):
    return re.sub(r"<space>", "<leader>", key, flags=re.I)


def validate_content(sections):
    used = set()
    documented = set()
    catalog = set()
    for section in sections:
        for card in section.cards:
            keys = re.findall(KEY_PATTERN, card.keys)
            if card.mode:
                assert card.before, f"Falta contexto: {card.keys}"
                assert keys and len(card.examples) == len(keys) and all(
                    re.search(KEY_PATTERN, example) for example in card.examples
                ), (
                    f"Se requiere un ejemplo por comando: {card.keys}"
                )
                for key, example in zip(keys, card.examples):
                    literals = re.findall(KEY_PATTERN, example)
                    if canonical(key).startswith("<leader>"):
                        label = readable_key(key)
                        assert label in literals, f"El ejemplo debe mostrar `{label}`: {example}"
                    elif key.startswith(":"):
                        assert any(value == key or value.startswith(f"{key} ") for value in literals), (
                            f"El ejemplo debe mostrar `{key}`: {example}"
                        )
            for key in keys:
                key = canonical(key)
                if not card.mode:
                    assert key not in catalog, f"Plugin duplicado: {key}"
                    catalog.add(key)
                    continue
                signature = (key, card.mode)
                assert signature not in used, f"Atajo repetido: {signature}"
                used.add(signature)
                documented.add(key)
    workflow = (ROOT / "WORKFLOW.md").read_text(encoding="utf-8")
    missing = {canonical(key) for key in table_keys(workflow)} - documented
    assert not missing, f"Atajos de WORKFLOW sin ficha: {sorted(missing)}"
    plugins = set(json.loads((ROOT / ".config/nvim/lazy-lock.json").read_text()))
    assert catalog == plugins, f"Índice de plugins desactualizado: {sorted(catalog ^ plugins)}"


def text_height(text, width, size=12, leading=16, color=INK, label=""):
    parts = re.split(KEY_PATTERN, text)
    markup = "".join(
        f'<font name="Courier-Bold">{html.escape(part)}</font>' if i % 2 else html.escape(part)
        for i, part in enumerate(parts)
    )
    if label:
        markup = f'<b>{html.escape(label)}</b> {markup}'
    style = ParagraphStyle(
        name="guide", fontName="Helvetica", fontSize=size, leading=leading, textColor=color
    )
    paragraph = Paragraph(markup, style)
    _, height = paragraph.wrap(width, PAGE_H)
    return paragraph, height


def draw_paragraph(pdf, text, x, y, width, **kwargs):
    paragraph, height = text_height(text, width, **kwargs)
    paragraph.drawOn(pdf, x, y - height)
    return y - height


def wrap_label(label, font, size, width, keep_chords=False):
    if keep_chords:
        groups = re.split(r" ([/-]) ", label)
        words = [groups[0]] + [f"{sep} {key}" for sep, key in zip(groups[1::2], groups[2::2])]
    else:
        words = label.split()
    lines = []
    line = ""
    for word in words:
        assert stringWidth(word, font, size) <= width, f"Rótulo demasiado largo: {word}"
        joined = f"{line} {word}".strip()
        if stringWidth(joined, font, size) > width:
            lines.append(line)
            line = word
        else:
            line = joined
    lines.append(line)
    return lines


def card_layout(card):
    font, size = ("Courier-Bold", 22) if card.mode else ("Courier-Bold", 13)
    lines = wrap_label(card.label, font, size, WIDTH - 24, keep_chords=bool(card.mode))
    width = WIDTH - 24
    paragraphs = [text_height(card.action, width)[0]]
    if card.mode:
        paragraphs.append(text_height(card.before, width, label="Antes.")[0])
        for i, example in enumerate(card.examples):
            label = "" if i else ("Ejemplos." if len(card.examples) > 1 else "Ejemplo.")
            paragraphs.append(text_height(example, width, label=label)[0])
    body_h = sum(paragraph.height for paragraph in paragraphs) + 4 * (len(paragraphs) - 1)
    height = 20 + (size + 3) * len(lines) + (14 if card.mode else 0) + body_h
    return lines, font, size, paragraphs, height


def draw_card(pdf, card, y):
    lines, font, size, paragraphs, height = card_layout(card)
    x = MARGIN + 12
    pdf.setFillColor(PALE if card.mode else WHITE)
    pdf.setStrokeColor(LINE)
    pdf.roundRect(MARGIN, y - height, WIDTH, height, 8, stroke=1, fill=1)
    y -= 9 + size
    pdf.setFillColor(INK)
    pdf.setFont(font, size)
    for line in lines:
        pdf.drawString(x, y, line)
        y -= size + 3
    y += size + 3
    if card.mode:
        pdf.setFillColor(ACCENT)
        pdf.setFont("Helvetica-Bold", 10)
        pdf.drawString(x, y - 13, card.mode.upper())
        y -= 14
    for paragraph in paragraphs:
        y -= paragraph.height + 4
        paragraph.drawOn(pdf, x, y)
    return y - 9


def start_page(pdf):
    pdf.setFillColor(ACCENT)
    pdf.setFont("Helvetica-Bold", 10)
    pdf.drawString(MARGIN, PAGE_H - 39, "NEOVIM  /  GUÍA DE ATAJOS")
    return PAGE_H - 77


def start_section(pdf, section, number, y, continued=False):
    if not continued:
        target = f"section-{number}"
        pdf.bookmarkHorizontalAbsolute(target, y + 28)
        pdf.addOutlineEntry(section.title, target)
    pdf.setFillColor(INK)
    title_font = "Helvetica-Bold"
    title = section.title + (" (continúa)" if continued else "")
    size = 25
    pdf.setFont(title_font, size)
    for line in wrap_label(title, title_font, size, WIDTH):
        pdf.drawString(MARGIN, y, line)
        y -= 28
    if not continued:
        y = draw_paragraph(pdf, "Usa " + section.use, MARGIN, y + 13, WIDTH, color=SUBTLE)
        y -= 11
        pdf.setFillColor(ACCENT)
        pdf.setFont("Helvetica-Bold", 10)
        pdf.drawString(MARGIN, y, "PRUÉBALO")
        y = draw_paragraph(pdf, section.exercise, MARGIN, y - 5, WIDTH)
        if section.snippet:
            height = 22 + 14 * len(section.snippet)
            y -= 10
            assert y - height > 56, f"Ejemplo demasiado alto: {section.title}"
            pdf.setFillColor(PALE)
            pdf.roundRect(MARGIN, y - height, WIDTH, height, 8, stroke=0, fill=1)
            pdf.setFillColor(INK)
            pdf.setFont("Courier", 11)
            for i, line in enumerate(section.snippet):
                assert stringWidth(line, "Courier", 11) < WIDTH - 24, f"Línea demasiado larga: {line}"
                pdf.drawString(MARGIN + 12, y - 18 - 14 * i, line)
            y -= height
    return y - 17


def end_page(pdf):
    pdf.setStrokeColor(LINE)
    pdf.line(MARGIN, 44, PAGE_W - MARGIN, 44)
    pdf.setFont("Helvetica", 10)
    pdf.setFillColor(SUBTLE)
    pdf.drawString(MARGIN, 27, "Espacio = líder    |    Consulta el modo de la ficha")
    if pdf.getPageNumber() > 1:
        pdf.setFillColor(ACCENT)
        x = PAGE_W - MARGIN - 61
        pdf.drawString(x, 27, "Índice")
        pdf.linkRect("", "contents", (x, 24, x + 30, 38), thickness=0)
        pdf.setFillColor(SUBTLE)
    pdf.drawRightString(PAGE_W - MARGIN, 27, str(pdf.getPageNumber()))
    pdf.showPage()


def draw_cover(pdf, sections):
    pdf.bookmarkPage("contents")
    pdf.setFillColor(INK)
    pdf.rect(0, PAGE_H - 293, PAGE_W, 293, stroke=0, fill=1)
    pdf.setFillColor(HexColor("#d3bcff"))
    pdf.setFont("Helvetica-Bold", 13)
    pdf.drawString(MARGIN, PAGE_H - 58, "CAPDESIS  /  REFERENCIA DE NEOVIM")
    pdf.setFillColor(WHITE)
    pdf.setFont("Helvetica-Bold", 50)
    pdf.drawString(MARGIN, PAGE_H - 129, "Neovim con")
    pdf.drawString(MARGIN, PAGE_H - 185, "el teclado")
    draw_paragraph(
        pdf, "Atajos de uso diario, ejercicios en Kotlin y ejemplos para Lua.",
        MARGIN, PAGE_H - 218, WIDTH, size=15, leading=20, color=WHITE
    )
    pdf.setFillColor(ACCENT)
    pdf.setFont("Courier-Bold", 25)
    pdf.drawString(MARGIN, PAGE_H - 340, "Espacio f f")
    draw_paragraph(
        pdf, "Pulsa las letras en orden. Ctrl+n significa pulsar ambas teclas juntas. "
        "Las mayúsculas cuentan. Un comando con dos puntos se confirma con Enter.",
        MARGIN, PAGE_H - 355, WIDTH,
    )
    pdf.setFillColor(INK)
    pdf.setFont("Helvetica-Bold", 20)
    pdf.drawString(MARGIN, PAGE_H - 438, "Elige un flujo")
    columns = (len(sections) + 1) // 2
    column_width = WIDTH / 2
    for index, section in enumerate(sections):
        col, row = divmod(index, columns)
        x = MARGIN + col * column_width
        y = PAGE_H - 464 - row * 23
        assert y > 80 and stringWidth(section.title, "Helvetica-Bold", 10.5) < column_width - 8
        pdf.setFillColor(ACCENT)
        pdf.setFont("Helvetica-Bold", 10.5)
        pdf.drawString(x, y, section.title)
        pdf.linkRect("", f"section-{index}", (x, y - 3, x + column_width - 8, y + 11), thickness=0)
    pdf.setFillColor(ACCENT)
    pdf.setFont("Helvetica-Bold", 11)
    pdf.drawString(MARGIN, 62, "Practicar en el navegador")
    pdf.linkURL(PAGES_URL, (MARGIN, 59, MARGIN + 140, 74), thickness=0)
    end_page(pdf)


def build(destination=PDF):
    sections = read_sections()
    validate_content(sections)
    pdf = canvas.Canvas(str(destination), pagesize=A4, invariant=True, pageCompression=True)
    pdf.setTitle("Neovim con el teclado | Guía de atajos")
    pdf.setAuthor("Capdesis")
    pdf.setSubject(subject())
    draw_cover(pdf, sections)
    y = start_page(pdf)
    for number, section in enumerate(sections):
        if y < (PAGE_H - 77 if section.snippet else 390):
            end_page(pdf)
            y = start_page(pdf)
        y = start_section(pdf, section, number, y)
        for card in section.cards:
            if y - card_layout(card)[-1] < 56:
                end_page(pdf)
                y = start_section(pdf, section, number, start_page(pdf), continued=True)
            y = draw_card(pdf, card, y) - 7
        y -= 24
    end_page(pdf)
    pdf.save()


def check_pdf():
    sections = read_sections()
    validate_content(sections)
    reader = PdfReader(PDF)
    assert reader.metadata.subject == subject(), "ATAJOS.pdf está desactualizado"
    assert len(reader.outline) == len(sections), "Índice del PDF incompleto"
    text = " ".join(" ".join(page.extract_text().split()) for page in reader.pages)
    assert "\ufffd" not in text
    count = 0
    for section in sections:
        assert section.title in text, f"Falta sección del PDF: {section.title}"
        if section.snippet:
            assert " ".join(" ".join(section.snippet).split()) in text, f"Falta código del PDF: {section.title}"
        for card in section.cards:
            assert card.label in text, f"Falta ficha del PDF: {card.label}"
            for detail in (card.before, *card.examples) if card.mode else ():
                assert " ".join(detail.replace("`", "").split()) in text, f"Falta detalle del PDF: {detail}"
            count += len(card.examples)
    print(f"PASS shortcuts PDF ({len(reader.pages)} pages, {len(sections)} sections, {count} examples)")


def page_layout(path):
    return [
        (tuple(page.mediabox), page.get_contents().get_data())
        for page in PdfReader(path).pages
    ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Check the committed PDF without changing it")
    args = parser.parse_args()
    if not args.check:
        build()
    check_pdf()
    if args.check:
        with TemporaryDirectory(prefix="atajos-") as directory:
            regenerated = Path(directory) / PDF.name
            build(regenerated)
            assert page_layout(PDF) == page_layout(regenerated), "ATAJOS.pdf no coincide con el generador"


if __name__ == "__main__":
    main()
