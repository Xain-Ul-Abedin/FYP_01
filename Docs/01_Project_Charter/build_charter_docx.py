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

def create_project_charter_docx():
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
    run_title = p_title.add_run("PROJECT CHARTER & PROBLEM STATEMENT")
    run_title.font.name = "Calibri"
    run_title.font.size = Pt(24)
    run_title.font.bold = True
    run_title.font.color.rgb = title_color

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(16)
    run_sub = p_sub.add_run("Project Syncra: Minimalist Gamified Student Academic Sprint Ecosystem\nDocument ID: SYNCRA-DOC-PC-001 • Version 1.0.0")
    run_sub.font.name = "Calibri"
    run_sub.font.size = Pt(13)
    run_sub.font.color.rgb = muted_color

    # Meta Table
    meta_table = doc.add_table(rows=5, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Project Title", "Syncra - Minimalist Gamified Student Academic Sprint & Habit Synchronization Tracker"),
        ("Lead Engineer", "Zain-Ul-Abedin (Roll No: PTUT-F21-BSE-042)"),
        ("Department & Faculty", "Department of Software Engineering, Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Target Architecture", "Decoupled N-Tier (Flutter 3.24+ Client + Drift SQLite + Supabase Auth + Resend SMTP + MongoDB Atlas)"),
        ("Standard Compliance", "IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018 Project Charter Specification"),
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
        r.font.size = Pt(16)
        return h

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.line_spacing = 1.15
        p.paragraph_format.space_after = Pt(8)
        r = p.add_run(text)
        r.font.size = Pt(10.5)
        r.font.color.rgb = body_color
        return p

    # Section 1: Executive Summary
    add_sec_heading("1. Executive Summary")
    add_p(
        "Project Syncra is an offline-first, gamified academic sprint and habit synchronization mobile application "
        "designed exclusively for undergraduate students in higher-education institutions. Modern university students experience "
        "severe operational friction managing fragmented academic commitments: daily self-study habits, multi-milestone coursework "
        "deliverables, examination countdown schedules, peer study contracts, and statutory 75% lecture attendance thresholds mandated by universities.\n\n"
        "Conventional task management applications (e.g., Todoist, Notion, Habitica) fail university students because they lack academic domain "
        "awareness. They do not calculate attendance deficit margins, offer no mathematical recovery mechanisms when academic sprints are disrupted "
        "by examinations, and rely heavily on persistent internet connectivity that is rarely dependable across campus classrooms.\n\n"
        "Syncra solves this systemic problem by establishing a unified, decoupled N-Tier ecosystem. Built on Flutter 3.24+ (Dart 3.5+), "
        "Riverpod state management, Drift SQLite local storage, Supabase Cloud Authentication with custom Resend SMTP 6-digit OTP delivery, "
        "and an administrative workstation powered by Next.js 14 and MongoDB Atlas, Syncra delivers zero-latency execution, mathematical streak "
        "recovery shields, a 75% attendance radar, and peer study accountability contracts at zero operational infrastructure cost ($0.00/month)."
    )

    # Section 2: Formal Problem Statement
    add_sec_heading("2. Formal Problem Statement")
    add_p(
        "Undergraduate software engineering and STEM students manage between four and seven simultaneous academic courses per semester. "
        "Each course imposes asynchronous deadlines, lab reports, semester projects, quizzes, and mandatory minimum attendance requirements.\n\n"
        "Current student productivity workflows suffer from four catastrophic points of failure:\n"
        "1. Tool Fragmentation & Cognitive Overhead: Students juggle disparate applications for calendar scheduling, habit tracking, notes, and attendance. The high friction results in task abandonment within 14 days for over 68% of students.\n"
        "2. Punitive Streak Annihilation: Traditional habit trackers employ unforgiving boolean streak counters. When a student misses a single day due to a 14-hour campus exam marathon, their 30-day streak resets to zero, causing demoralization and complete disengagement.\n"
        "3. The 75% Attendance Debarment Trap: Statutory university regulations mandate a minimum of 75% attendance to qualify for final examinations. Students track attendance casually on paper or memory, failing to recognize when a single missed lecture will trigger statutory course debarment.\n"
        "4. Campus Connectivity Deficit: Heavy cloud applications require reliable mobile data or high-bandwidth Wi-Fi. In classroom environments with severe signal attenuation, cloud-dependent apps hang, freeze, and fail to log daily completions."
    )

    # Section 3: Project Vision & Value Proposition
    add_sec_heading("3. Project Vision & Core Value Proposition")
    add_p(
        "The central vision of Syncra is to transform chaotic undergraduate routines into an engaging, disciplined daily momentum engine.\n\n"
        "Syncra is built on four architectural pillars:\n"
        "• Calm, High-Legibility Visual Ergonomics: Styled using a Botanical Matcha Palette (#386B24 Forest Green, #B8EB46 Lime, #1B1D1E Noir), Google Fonts Lexend typography, and Celestial Material You 50% radius capsule surfaces (StadiumBorder).\n"
        "• Offline-First Zero-Latency Execution: Powered by an embedded Drift SQLite engine on the client device, all habit completions, timetable updates, and sprint timers execute locally in less than 10 milliseconds, queuing network mutations in an indexed FIFO queue.\n"
        "• Empirical Mathematical Recovery: Through 48-Hour Streak Recovery Shields, students earn grace periods through consistent study velocity, preventing arbitrary streak annihilation.\n"
        "• Academic Governance & Attendance Radar: A real-time mathematical deficit engine continuously evaluates attended versus total lecture slots, computing exact deficit thresholds to prevent students from dipping below 75% exam eligibility."
    )

    # Section 4: Minimum Viable Product Scope
    add_sec_heading("4. Minimum Viable Product (MVP) Scope")
    add_p(
        "The Syncra MVP (Prototype 1) delivers five mission-critical functional engines:\n"
        "1. Multi-Cadence Habit & Routine Engine: Supports Daily, Weekly, Monthly, and Quarterly schedules across Academia, Health, Coding, and Mindset.\n"
        "2. Mathematical Streak Calculus & 48h Recovery Shields: Deterministic contiguous day arithmetic with automatic shield consumption and regeneration loops.\n"
        "3. Smart Timetable & 75% Attendance Radar: Weekly class timetable grid displaying course codes, instructors, room tags, and real-time deficit alerts.\n"
        "4. Student Identity & Multi-Tenant Authentication: Authentic student profiles capturing email, name, department, year, and student ID via Supabase Auth + Resend SMTP 6-digit OTP delivery.\n"
        "5. Offline-First Drift SQLite & FIFO Mutation Drainer: Zero-latency local execution with indexed FIFO queue replay against the cloud backend."
    )

    # Section 5: Technical Feasibility Matrix
    add_sec_heading("5. Technical Feasibility Matrix ($0.00/Month Architecture)")
    
    feas_table = doc.add_table(rows=7, cols=4)
    feas_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    headers = ["Service / Layer", "Technology Selected", "Free-Tier Limit", "Status"]
    for j, h in enumerate(headers):
        c = feas_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 80, 80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.5)

    feas_data = [
        ("Mobile Client", "Flutter 3.24.3 / Dart 3.5.3", "Open-source, compiled AOT on-device", "[PASS]"),
        ("Client Database", "Drift SQLite 3.45+", "Local hardware storage, sub-10ms queries", "[PASS]"),
        ("Cloud Authentication", "Supabase Cloud Auth", "50,000 Monthly Active Users (MAU)", "[PASS]"),
        ("Transactional Email", "Resend Custom SMTP", "3,000 emails/month (100 emails/day)", "[PASS]"),
        ("Admin & API Gateway", "Next.js 14 on Vercel", "100 GB Bandwidth, 1M edge invocations", "[PASS]"),
        ("Cloud Database", "MongoDB Atlas M0 Cluster", "512 MB Storage, automated rolling backups", "[PASS]"),
    ]

    for i, row_data in enumerate(feas_data, start=1):
        row = feas_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 80, 80)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(9.0)
            if j == 0 or j == 3:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 6: Competitor Feature Matrix
    add_sec_heading("6. Competitor Feature Comparison Matrix")

    comp_table = doc.add_table(rows=6, cols=5)
    comp_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    comp_headers = ["Feature Dimension", "Project Syncra", "Habitica", "Notion", "Forest"]
    for j, h in enumerate(comp_headers):
        c = comp_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 70, 70)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.0)

    comp_data = [
        ("Target Audience", "College / STEM Students", "RPG Gamers", "General Knowledge", "General Focus"),
        ("Offline SQLite Engine", "[PASS] (Drift 3.45+)", "[FAIL]", "[FAIL]", "[PASS]"),
        ("48h Recovery Shield", "[PASS] (Mathematical)", "[FAIL] (Mana loss)", "[FAIL]", "[FAIL]"),
        ("75% Attendance Radar", "[PASS] (Native)", "[FAIL]", "[FAIL]", "[FAIL]"),
        ("Zero Recurring Cost", "[PASS] ($0.00/mo)", "[FAIL] (Freemium)", "[FAIL] (Subscription)", "[FAIL] (Paid)"),
    ]

    for i, row_data in enumerate(comp_data, start=1):
        row = comp_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 70, 70)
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
    r_foot = p_foot.add_run("--- End of Project Charter & Problem Statement Specification ---")
    r_foot.font.italic = True
    r_foot.font.size = Pt(10)
    r_foot.font.color.rgb = muted_color

    out_path = r"Brain\01_Projects\FYP_01\Docs\01_Project_Charter\PROJECT_CHARTER.docx"
    doc.save(out_path)
    # Also save to Docs root for easy access
    doc.save(r"Brain\01_Projects\FYP_01\Docs\PROJECT_CHARTER.docx")
    print(f"Generated PROJECT_CHARTER.docx successfully at {out_path}")

if __name__ == "__main__":
    create_project_charter_docx()
