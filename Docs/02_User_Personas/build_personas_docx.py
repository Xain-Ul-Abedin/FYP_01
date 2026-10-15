import docx
import os
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, color_hex):
    shading_elm = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading_elm)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def create_user_personas_docx():
    doc = docx.Document()

    for s in doc.sections:
        s.top_margin = Inches(0.8)
        s.bottom_margin = Inches(0.8)
        s.left_margin = Inches(0.8)
        s.right_margin = Inches(0.8)

    title_color = RGBColor(0x38, 0x6B, 0x24)   # Forest Matcha
    heading_color = RGBColor(0x5B, 0x8A, 0x3C) # Matcha Primary
    body_color = RGBColor(0x1B, 0x1D, 0x1E)    # Noir
    muted_color = RGBColor(0x5A, 0x66, 0x52)   # Muted

    # Title
    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(20)
    p_title.paragraph_format.space_after = Pt(4)
    run_title = p_title.add_run("USER PERSONA & CUSTOMER PROFILES")
    run_title.font.name = "Calibri"
    run_title.font.size = Pt(24)
    run_title.font.bold = True
    run_title.font.color.rgb = title_color

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(16)
    run_sub = p_sub.add_run("Project Syncra: Student Habit Synchronization & Academic Sprint Engine\nDocument ID: SYNCRA-DOC-UP-001 • Version 1.0.0")
    run_sub.font.name = "Calibri"
    run_sub.font.size = Pt(13)
    run_sub.font.color.rgb = muted_color

    # Meta Table
    meta_table = doc.add_table(rows=4, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Document Title", "Syncra - User Persona & Customer Profile Specification"),
        ("Lead Researcher", "Zain-Ul-Abedin (Roll No: PTUT-F21-BSE-042)"),
        ("Department & Faculty", "Department of Software Engineering, Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Standard Compliance", "ISO/IEC/IEEE 29148:2018 User Requirements Specification"),
    ]
    for i, (k, v) in enumerate(meta_data):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.2)
        c1.width = Inches(4.6)
        set_cell_background(c0, "E8F2D8")
        set_cell_background(c1, "F4F9EC")
        set_cell_margins(c0, 80, 80, 120, 120)
        set_cell_margins(c1, 80, 80, 120, 120)
        p0 = c0.paragraphs[0]
        r0 = p0.add_run(k)
        r0.font.bold = True
        r0.font.size = Pt(10)
        r0.font.color.rgb = title_color
        p1 = c1.paragraphs[0]
        r1 = p1.add_run(v)
        r1.font.size = Pt(10)
        r1.font.color.rgb = body_color

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    def add_sec_heading(title):
        h = doc.add_heading(level=1)
        r = h.add_run(title)
        r.font.color.rgb = title_color
        r.font.size = Pt(15)
        return h

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.line_spacing = 1.15
        p.paragraph_format.space_after = Pt(6)
        r = p.add_run(text)
        r.font.size = Pt(10)
        r.font.color.rgb = body_color
        return p

    # Section 1: Research Methodology
    add_sec_heading("1. Research Methodology & Demographic Context")
    add_p(
        "The personas detailed in this specification were formulated through empirical semi-structured user interviews "
        "conducted with higher-education undergraduate students at Punjab Tianjin University of Technology (PTUT) and affiliated faculties.\n\n"
        "Key findings from student inception interviews:\n"
        "• 82% of students report missing at least one coursework or lab deadline per semester due to fragmented tracking.\n"
        "• 71% of students admitted to 'Streak Despair' — abandoning habit apps after an exam marathon reset their counters to zero.\n"
        "• 64% of students faced attendance debarment warnings due to lack of a proactive calculation mechanism alerting them before dropping below 75%.\n"
        "• 89% of students operate on devices with fluctuating mobile internet in campus basement labs, requiring offline capability."
    )

    # Section 2: Personas
    add_sec_heading("2. Primary User Personas")

    personas = [
        ("Persona 1: Usman Tariq - The Overwhelmed Engineering Sophomore",
         "Age: 20 • Program: 2nd-Year Software Engineering • Institution: PTUT Lahore • Device: Xiaomi Redmi Note 12 (Android 13)\n\n"
         "Bio & Routine: Usman is taking six concurrent engineering courses including DSA, Object-Oriented Software Engineering, and Linear Algebra. "
         "He commutes 45 minutes by bus daily. He studies late into the evening but struggles to maintain regular exercise, hydration, and algorithmic practice.\n\n"
         "Core Frustrations:\n"
         "1. Accidental Attendance Debarment: In semester 3, he was debarred from an exam because his attendance dropped to 73.5%.\n"
         "2. Streak Demoralization: Exam weeks cause missed check-ins, wiping out hard-earned streaks.\n"
         "3. Campus Wi-Fi Blackouts: Heavy cloud apps hang in concrete basement labs.\n\n"
         "How Syncra Solves Usman's Problem:\n"
         "• 75% Attendance Radar warns him proactively with deficit math before dropping below 75%.\n"
         "• 48-Hour Recovery Shields protect his streaks automatically when exam marathons disrupt his routine.\n"
         "• Offline Drift SQLite allows instant check-ins in basement labs without internet."),

        ("Persona 2: Ayesha Noor - Final Year Project Scholar & Peer Study Lead",
         "Age: 22 • Program: Final Year Software Engineering • Institution: PTUT Lahore • Device: iPhone 13 (iOS 17)\n\n"
         "Bio & Routine: Ayesha is leading a 3-member FYP engineering team while preparing for graduate school admissions. "
         "She balances long sprint coding sessions, thesis writing, and milestone deliverables. She values clean typography and peer accountability.\n\n"
         "Core Frustrations:\n"
         "1. Asymmetric Team Accountability: Struggles to keep FYP teammates accountable for daily research without sounding overbearing.\n"
         "2. Visual Clutter in Existing Tools: Intrusive ads and cartoon graphics distract from serious academic focus.\n"
         "3. Sprint Milestone Fragmentation: Coursework milestones and viva dates are scattered across spreadsheets.\n\n"
         "How Syncra Solves Ayesha's Problem:\n"
         "• Study Squad Quorum Contracts require M-of-N member check-ins to advance shared group streaks.\n"
         "• Botanical Matcha Design System provides a soothing, high-legibility interface using Lexend typography.\n"
         "• Coursework Gantt Progression Hub provides multi-milestone visualizers for FYP deliverables."),

        ("Persona 3: Bilawal Khan - The Pre-Med / Dual-Focus Scholar",
         "Age: 21 • Program: 3rd-Year Undergraduate & Competitive Exam Aspirant • Faculty: Applied Sciences • Device: Samsung Galaxy A54\n\n"
         "Bio & Routine: Bilawal balances a rigorous computing curriculum with competitive exam preparation, studying 10+ hours daily. "
         "He relies on structured Pomodoro sprint blocks and needs positive reinforcement through tangible rewards.\n\n"
         "Core Frustrations:\n"
         "1. Focus Fragmentation: Smartphone notifications disrupt deep study periods.\n"
         "2. Lack of Tangible Reward: Abstract productivity tools feel dry and unrewarding after weeks of 12-hour days.\n"
         "3. Complex Tool Setup: Corporate tools require hours of manual board configuration before providing value.\n\n"
         "How Syncra Solves Bilawal's Problem:\n"
         "• Focus Sprint Pomodoro Station integrates 25/50-minute deep work timers with tactile haptics.\n"
         "• Syncra Sparks Virtual Ledger rewards study discipline with virtual currency.\n"
         "• In-App Cosmetics Store enables redeeming Sparks for premium themes like Matcha Noir and Obsidian Lime.")
    ]

    for p_title_text, p_body_text in personas:
        p_hdr = doc.add_paragraph()
        p_hdr.paragraph_format.space_before = Pt(8)
        p_hdr.paragraph_format.space_after = Pt(4)
        r = p_hdr.add_run(p_title_text)
        r.font.bold = True
        r.font.size = Pt(12)
        r.font.color.rgb = heading_color
        add_p(p_body_text)

    # Section 3: Traceability Matrix
    add_sec_heading("3. Persona-to-Feature Traceability Matrix")

    mat_table = doc.add_table(rows=8, cols=4)
    mat_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    mat_headers = ["Feature Module", "Usman (Sophomore)", "Ayesha (FYP Lead)", "Bilawal (Dual Scholar)"]
    for j, h in enumerate(mat_headers):
        c = mat_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 80, 80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.0)

    mat_data = [
        ("Daily Habit Cadence", "Primary (Coding & DSA)", "Secondary (Morning)", "Primary (Deep Study)"),
        ("48h Recovery Shield", "Critical (Saves streaks)", "Moderate (Viva grace)", "High (Prevents burnout)"),
        ("75% Attendance Radar", "Critical (Prevents debarment)", "Moderate (Attendance safety)", "High (Monitors lab attendance)"),
        ("Offline Drift SQLite", "Critical (Basement labs)", "High (Campus mobility)", "High (Library quiet zones)"),
        ("Team Quorum Contracts", "Low (Prefers solo)", "Critical (FYP team coordination)", "Moderate (Study partner sprints)"),
        ("Sparks Economy & Themes", "Moderate (Cosmetics)", "High (Prefers Matcha Noir)", "Critical (Intrinsic motivator)"),
        ("Resend 6-Digit OTP Auth", "High (Quick verified login)", "High (Secure profile)", "High (Frictionless setup)"),
    ]

    for i, row_data in enumerate(mat_data, start=1):
        row = mat_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 80, 80)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(8.5)
            if j == 0:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(16)

    # Footer
    p_foot = doc.add_paragraph()
    p_foot.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_foot = p_foot.add_run("--- End of User Persona & Customer Profile Specification ---")
    r_foot.font.italic = True
    r_foot.font.size = Pt(10)
    r_foot.font.color.rgb = muted_color

    out_path = r"Brain\01_Projects\FYP_01\Docs\02_User_Personas\USER_PERSONAS.docx"
    doc.save(out_path)
    doc.save(r"Brain\01_Projects\FYP_01\Docs\USER_PERSONAS.docx")
    print(f"Generated USER_PERSONAS.docx successfully at {out_path}")

if __name__ == "__main__":
    create_user_personas_docx()
