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

def create_brd_v1_1_docx():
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
    run_title = p_title.add_run("BUSINESS REQUIREMENTS DOCUMENT (BRD) v1.1")
    run_title.font.name = "Calibri"
    run_title.font.size = Pt(22)
    run_title.font.bold = True
    run_title.font.color.rgb = title_color

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(16)
    run_sub = p_sub.add_run("Reverse-Engineered from Production Prototype 1 Benchmark\nProject Syncra: Student Habit Synchronization & Academic Sprint Engine\nDocument ID: SYNCRA-DOC-BRD-002 • Version 1.1.0")
    run_sub.font.name = "Calibri"
    run_sub.font.size = Pt(12)
    run_sub.font.color.rgb = muted_color

    # Meta Table
    meta_table = doc.add_table(rows=5, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Project Name", "Syncra (FYP_01) - Minimalist Gamified Student Academic Sprint Ecosystem"),
        ("Lead Developer", "Zain-Ul-Abedin (Roll No: PTUT-F21-BSE-042)"),
        ("Department & Institution", "Department of Software Engineering, Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Target Architecture", "Decoupled N-Tier (Flutter Client + Riverpod + Drift SQLite + Next.js 14 + Supabase Auth + MongoDB Atlas)"),
        ("Document Release State", "Version 1.1.0 • Reverse-Engineered Prototype Benchmark"),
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
        r0.font.size = Pt(9.5)
        r0.font.color.rgb = title_color
        p1 = c1.paragraphs[0]
        r1 = p1.add_run(v)
        r1.font.size = Pt(9.5)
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
        r.font.size = Pt(9.5)
        r.font.color.rgb = body_color
        return p

    # Section 1
    add_sec_heading("1. Executive Summary & Production Vision")
    add_p(
        "Modern undergraduate students face unprecedented friction managing fragmented academic commitments: "
        "daily self-study habits, multi-milestone coursework deliverables, examination countdown schedules, peer study contracts, "
        "and statutory 75% lecture attendance thresholds mandated by universities.\n\n"
        "Project Syncra is an intelligent, offline-first cross-platform academic productivity ecosystem engineered specifically "
        "for higher-education students. By unifying habit formation, focus sprint pomodoro timers, attendance radar, deliverable tracking, "
        "and squad accountability under a cohesive Botanical Matcha interface, Syncra transforms chaotic academic routines into a structured, "
        "gamified daily momentum engine operating at zero recurring infrastructure cost ($0.00/month)."
    )

    # Section 2: BO Table
    add_sec_heading("2. Strategic Business Objectives & Measured Prototype KPIs")

    obj_table = doc.add_table(rows=7, cols=3)
    obj_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    headers = ["Objective ID", "Strategic Objective Statement", "Measured Prototype Metric"]
    for j, h in enumerate(headers):
        c = obj_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 80, 80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.5)

    objectives = [
        ("BO-1: Habit Retention", "Enable students to maintain consecutive daily academic study routines.", "48h Shield buffers 24h absence; preserves 100% streak."),
        ("BO-2: Attendance Protection", "Deliver real-time radar warning students before dropping below 75% limit.", "Calculates deficit (N_req) in < 2.1ms; renders warning chips."),
        ("BO-3: Focus Velocity", "Provide frictionless on-device Pomodoro and Deep Work sprint timers.", "Focus timer logs study hours to heatmap; awards +10 Sparks."),
        ("BO-4: Peer Accountability", "Facilitate study squads with shared contract stakes and live standings.", "6-char room codes; group streaks advance only on quorum."),
        ("BO-5: Zero-Cost Operation", "Operate full monorepo backend and web admin on zero-cost infrastructure.", "$0.00/mo via Supabase Free, Vercel Edge, MongoDB Atlas M0."),
        ("BO-6: Sub-Second Offline Speed", "Guarantee immediate execution on client devices regardless of Wi-Fi.", "Drift SQLite queries execute in < 8.2ms; startup in 0.88s."),
    ]

    for i, row_data in enumerate(objectives, start=1):
        row = obj_table.rows[i]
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

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 3: Requirements
    add_sec_heading("3. Reverse-Engineered Business Requirements (BR-01 to BR-11)")

    reqs = [
        ("BR-01: Multi-Cadence Habits & Bi-Directional CRUD", "Supports 4 cadences across 4 domains. Bi-directional swipe cards with 3-second SnackBar undo and microsecond-salted IDs eliminating batch task toggle collisions."),
        ("BR-02: Mathematical 48h Streak Recovery Shields", "Calculates streaks on UTC boundaries. Automatically decrements Recovery Shield by 1 on 24h absence without resetting streak count."),
        ("BR-03: Smart Timetable & 75% Attendance Radar", "Weekly schedule visualizer with single-tap logging (Present, Absent, Cancelled). Real-time deficit math N_req = max(0, ceil(3T - 4A)) alerts students before dropping below 75%."),
        ("BR-04: Authentic Student Identity & Resilient Auth", "Supabase Auth with 6-digit OTP via Resend Custom SMTP (port 465). Single-click synchronous debounce lock and automatic admin API fallback prevent student lockouts."),
        ("BR-05: Offline-First Drift SQLite & FIFO Sync", "Sub-8.2ms local queries in Drift SQLite. Mutations append to indexed FIFO queue and replay to cloud API upon reconnection."),
        ("BR-06: Focus Sprint & Pomodoro Station", "25m/50m timers with visual progress ring, tactile haptics, study hour accumulation, and +10 Sparks reward."),
        ("BR-07: Coursework Deliverables & Exam Urgency", "Multi-milestone Gantt visualizers and countdown urgency clocks for midterm and final exams."),
        ("BR-08: Collaborative Study Squads & Quorums", "6-character invite codes and M-of-N check-in quorum contracts advancing group streaks."),
        ("BR-09: Syncra Sparks Ledger & Theme Store", "Double-entry append-only currency ledger. Cosmetics store to redeem Sparks for Matcha Noir, Obsidian Lime, and Soft Mint themes."),
        ("BR-10: Multimodal AI Syllabus Ingestion", "Google Gemini 2.0 Flash API passing raw documents (.txt, .md, .csv, .docx, .pdf) and timetable snapshots with structured JSON output."),
        ("BR-11: Celestial Material You 50% Radius UI", "StadiumBorder() 50% radius capsule standard, dual-mode ink drop theme transition, portrait orientation lock, and Zero-Emoji compliance."),
    ]

    req_table = doc.add_table(rows=len(reqs) + 1, cols=2)
    req_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    r_hdr = req_table.rows[0]
    r_hdr.cells[0].width = Inches(2.2)
    r_hdr.cells[1].width = Inches(4.6)
    for j, h in enumerate(["Requirement ID & Scope", "Production Implementation Specification"]):
        c = r_hdr.cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 80, 80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.5)

    for i, (r_id, r_spec) in enumerate(reqs, start=1):
        row = req_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate([r_id, r_spec]):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 80, 80)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(8.5)
            if j == 0:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 4: TCO
    add_sec_heading("4. Zero-Cost Infrastructure TCO ($0.00/Month)")

    fin_table = doc.add_table(rows=7, cols=3)
    fin_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    fin_headers = ["Infrastructure Tier", "Platform & Free Tier Bound", "Monthly Cost"]
    for j, h in enumerate(fin_headers):
        c = fin_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, 100, 100, 80, 80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.0)

    fin_data = [
        ("Mobile Client Runtime", "Flutter AOT / Drift SQLite (On-Device Local)", "$0.00 / mo"),
        ("Authentication & IAM", "Supabase Cloud Auth (50,000 Free MAU)", "$0.00 / mo"),
        ("Transactional OTP Email", "Resend Custom SMTP on Port 465 (3,000 Free / mo)", "$0.00 / mo"),
        ("Admin Portal & API Gateway", "Vercel Serverless Edge (100 GB Bandwidth)", "$0.00 / mo"),
        ("Cloud Database Storage", "MongoDB Atlas M0 Shared Cluster (512 MB Storage)", "$0.00 / mo"),
        ("Multimodal AI Ingestion", "Google Gemini 2.0 Flash API (Free Tier)", "$0.00 / mo"),
    ]

    for i, row_data in enumerate(fin_data, start=1):
        row = fin_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 80, 80)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(8.5)
            if j == 2:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(16)

    # Footer
    p_foot = doc.add_paragraph()
    p_foot.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_foot = p_foot.add_run("--- End of Reverse-Engineered Business Requirements Document (BRD v1.1) ---")
    r_foot.font.italic = True
    r_foot.font.size = Pt(10)
    r_foot.font.color.rgb = muted_color

    out_path = r"Brain\01_Projects\FYP_01\Docs\04_BRD\BRD_v1.1.docx"
    doc.save(out_path)
    doc.save(r"Brain\01_Projects\FYP_01\Docs\BRD_v1.1.docx")
    print(f"Generated BRD_v1.1.docx successfully at {out_path}")

if __name__ == "__main__":
    create_brd_v1_1_docx()
