from pathlib import Path
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_RIGHT
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, KeepTogether

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "pdf" / "Aiben-Resume.pdf"
OUT.parent.mkdir(parents=True, exist_ok=True)

pdfmetrics.registerFont(TTFont("Segoe", r"C:\Windows\Fonts\segoeui.ttf"))
pdfmetrics.registerFont(TTFont("Segoe-SB", r"C:\Windows\Fonts\seguisb.ttf"))

GREEN = HexColor("#347A4C")
INK = HexColor("#18211B")
MUTED = HexColor("#536058")
LINE = HexColor("#D7DED9")

styles = {
    "name": ParagraphStyle("name", fontName="Segoe-SB", fontSize=24, leading=26, textColor=INK, spaceAfter=4),
    "role": ParagraphStyle("role", fontName="Segoe-SB", fontSize=11, leading=15, textColor=GREEN),
    "contact": ParagraphStyle("contact", fontName="Segoe", fontSize=8.4, leading=12, textColor=MUTED, alignment=TA_RIGHT),
    "section": ParagraphStyle("section", fontName="Segoe-SB", fontSize=10, leading=13, textColor=GREEN, spaceBefore=10, spaceAfter=6),
    "title": ParagraphStyle("title", fontName="Segoe-SB", fontSize=10, leading=13, textColor=INK),
    "body": ParagraphStyle("body", fontName="Segoe", fontSize=8.7, leading=12.5, textColor=MUTED),
    "small": ParagraphStyle("small", fontName="Segoe", fontSize=8, leading=11.5, textColor=MUTED),
}

def section(title):
    return [Paragraph(title.upper(), styles["section"]), Table([[""]], colWidths=[515], rowHeights=[1], style=TableStyle([("BACKGROUND", (0,0), (-1,-1), LINE), ("LEFTPADDING", (0,0), (-1,-1), 0), ("RIGHTPADDING", (0,0), (-1,-1), 0)])), Spacer(1, 5)]

def project(title, status, summary, stack, bullets):
    left = Paragraph(f"<b>{title}</b><br/><font color='#347A4C'>{status}</font>", styles["title"])
    right = [Paragraph(summary, styles["body"]), Spacer(1, 3), Paragraph(f"<b>Tech:</b> {stack}", styles["small"]), Spacer(1, 2), Paragraph("<br/>".join(f"• {x}" for x in bullets), styles["small"])]
    return KeepTogether(Table([[left, right]], colWidths=[155, 360], style=TableStyle([("VALIGN", (0,0), (-1,-1), "TOP"), ("LEFTPADDING", (0,0), (-1,-1), 0), ("RIGHTPADDING", (0,0), (-1,-1), 0), ("BOTTOMPADDING", (0,0), (-1,-1), 7)])))

doc = SimpleDocTemplate(str(OUT), pagesize=A4, rightMargin=40, leftMargin=40, topMargin=34, bottomMargin=32, title="Aiben Resume", author="Aiben")
story = []
header = Table([[Paragraph("AIBEN", styles["name"]), Paragraph("Shenzhen, China<br/>suwhistle2636@gmail.com<br/>github.com/suwhistle", styles["contact"])]], colWidths=[310,205], style=TableStyle([("VALIGN", (0,0), (-1,-1), "TOP"), ("LEFTPADDING", (0,0), (-1,-1), 0), ("RIGHTPADDING", (0,0), (-1,-1), 0)]))
story += [header, Paragraph("Embedded Systems | Firmware | Signal Processing | Audio Technology", styles["role"]), Spacer(1, 8)]
story += section("Profile")
story += [Paragraph("Electronic Science and Technology undergraduate at Shenzhen Technology University, focused on embedded systems, firmware development, real-time signal processing and intelligent hardware. Interested in the complete path from physical signal acquisition to embedded interaction.", styles["body"])]
story += section("Selected Engineering Projects")
story += [project("Embedded Signal Processing Platform", "In Development", "Microcontroller platform for real-time signal acquisition, processing and analysis.", "STM32, C, ADC, DMA, FFT, UART", ["MCU data acquisition and DMA-based data pipeline", "FFT spectrum analysis and oscilloscope-assisted debugging"]),
          project("Embedded Audio Processor", "In Development", "Real-time audio processing system for digital audio and filtering experiments.", "STM32, I2S, DMA, DSP, Audio Codec", ["Real-time audio streaming and digital filtering", "Buffer management and low-latency pipeline exploration"]),
          project("AI Music Hardware", "In Preparation", "Music technology prototype combining signal processing, embedded inference and creative interaction.", "ESP32 / STM32, DSP, Edge AI, MIDI, PCB", ["Embedded hardware and audio signal acquisition", "Edge inference and hardware-software integration exploration"])]
story += section("Technical Skills")
skills = [[Paragraph("<b>Firmware</b><br/>C, C++, STM32, ESP32, FreeRTOS, bare-metal MCU, interrupts, DMA", styles["small"]), Paragraph("<b>Hardware</b><br/>PCB design, circuit design, ADC / DAC, oscilloscope, logic analyzer, hardware debugging", styles["small"])], [Paragraph("<b>Interfaces</b><br/>UART, SPI, I2C, CAN, I2S, MIDI", styles["small"]), Paragraph("<b>Signal, Audio and Tools</b><br/>DSP, FFT, digital filters, sampling, Git, Linux, KiCad, MATLAB, Python", styles["small"])]]
story += [Table(skills, colWidths=[257,258], style=TableStyle([("VALIGN", (0,0), (-1,-1), "TOP"), ("BOX", (0,0), (-1,-1), .5, LINE), ("INNERGRID", (0,0), (-1,-1), .5, LINE), ("LEFTPADDING", (0,0), (-1,-1), 10), ("RIGHTPADDING", (0,0), (-1,-1), 10), ("TOPPADDING", (0,0), (-1,-1), 8), ("BOTTOMPADDING", (0,0), (-1,-1), 8)]))]
story += section("Education and Experience")
story += [Table([[Paragraph("<b>Shenzhen Technology University</b><br/>B.Eng candidate, Electronic Science and Technology<br/>Expected graduation: 2028", styles["body"]), Paragraph("<b>Embedded Systems Engineering Practice</b><br/>2026 - Present<br/>Firmware, signal processing, prototyping and design competition preparation", styles["body"])]], colWidths=[257,258], style=TableStyle([("VALIGN", (0,0), (-1,-1), "TOP"), ("LEFTPADDING", (0,0), (-1,-1), 0), ("RIGHTPADDING", (0,0), (-1,-1), 12)]))]
doc.build(story)
print(OUT)
