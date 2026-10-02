import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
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

def create_brd_document():
    doc = docx.Document()

    # Set page margins
    sections = doc.sections
    for s in sections:
        s.top_margin = Inches(0.8)
        s.bottom_margin = Inches(0.8)
        s.left_margin = Inches(0.8)
        s.right_margin = Inches(0.8)

    # Styles
    title_color = RGBColor(0x38, 0x6B, 0x24)  # Matcha Deep
    heading_color = RGBColor(0x5B, 0x8A, 0x3C) # Matcha Primary
    body_color = RGBColor(0x1B, 0x1D, 0x1E)    # Dark text
    muted_color = RGBColor(0x5A, 0x66, 0x52)   # Secondary text

    # Title
    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(20)
    p_title.paragraph_format.space_after = Pt(4)
    run_title = p_title.add_run("BUSINESS REQUIREMENTS DOCUMENT (BRD)")
    run_title.font.name = "Calibri"
    run_title.font.size = Pt(24)
    run_title.font.bold = True
    run_title.font.color.rgb = title_color

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(18)
    run_sub = p_sub.add_run("Project Syncra: Student Habit Synchronization & Academic Sprint Engine\nVersion 1.0 • Release Ready")
    run_sub.font.name = "Calibri"
    run_sub.font.size = Pt(13)
    run_sub.font.color.rgb = muted_color

    # Document Meta Table
    meta_table = doc.add_table(rows=4, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Project Name", "Syncra (FYP_01)"),
        ("Lead Developer", "Zain-Ul-Abedin (Roll No: PTUT-F21-BSE-042)"),
        ("Institution", "Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Target Architecture", "Decoupled N-Tier (Flutter Client + Next.js 14 API + MongoDB Atlas)"),
    ]
    for i, (k, v) in enumerate(meta_data):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.2)
        c1.width = Inches(4.6)
        set_cell_background(c0, "E8F2D8")
        set_cell_background(c1, "F4F9EC")
        set_cell_margins(c0, top=80, bottom=80, left=120, right=120)
        set_cell_margins(c1, top=80, bottom=80, left=120, right=120)
        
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

    # Section 1: Executive Summary
    h1 = doc.add_heading(level=1)
    r = h1.add_run("1. Executive Summary & Vision")
    r.font.color.rgb = title_color
    r.font.size = Pt(16)
    
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(8)
    p.add_run(
        "Modern undergraduate students face unprecedented academic friction balancing rigorous coursework deadlines, "
        "daily study discipline, attendance compliance, and collaborative group projects. Generic task management tools "
        "fail to address academic context, providing no integration between personal study habits, statutory 75% attendance limits, "
        "or peer accountability contracts.\n\n"
        "Project Syncra is an intelligent, cross-platform academic productivity ecosystem engineered specifically for higher-education "
        "students. By unifying habit formation, focus sprint pomodoro timers, attendance radar, deliverable tracking, and squad "
        "accountability under a cohesive, calming Matcha flat interface, Syncra transforms chaotic academic routines into a structured, "
        "gamified daily momentum engine."
    )

    # Section 2: Business Objectives
    h2 = doc.add_heading(level=1)
    r = h2.add_run("2. Strategic Business Objectives")
    r.font.color.rgb = title_color
    r.font.size = Pt(16)

    obj_table = doc.add_table(rows=6, cols=3)
    obj_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    headers = ["Objective ID", "Objective Statement", "Key Performance Indicator (KPI)"]
    for j, h in enumerate(headers):
        cell = obj_table.rows[0].cells[j]
        set_cell_background(cell, "5B8A3C")
        set_cell_margins(cell, top=100, bottom=100, left=100, right=100)
        p = cell.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(10)

    objectives = [
        ("BO-1: Habit Consistency", "Enable students to maintain consecutive daily academic study streaks.", ">= 75% 14-day streak retention across student cohort."),
        ("BO-2: Focus Velocity", "Provide frictionless on-device Pomodoro and Deep Work sprint timers.", "Average 120+ minutes of tracked deep focus per user weekly."),
        ("BO-3: Attendance Protection", "Deliver real-time radar warning students before dropping below 75% limit.", "< 2% accidental course debarment due to attendance deficits."),
        ("BO-4: Peer Accountability", "Facilitate study squads with shared contract stakes and live standings.", "80%+ group milestone completion rate within squads."),
        ("BO-5: Zero-Cost Operation", "Operate full monorepo backend and web admin on zero-cost infrastructure.", "$0.00 infrastructure cost via Vercel + Render + MongoDB Atlas."),
    ]

    for i, row_data in enumerate(objectives, start=1):
        row = obj_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=80, bottom=80, left=100, right=100)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(9.5)
            if j == 0:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 3: Key Stakeholders
    h3 = doc.add_heading(level=1)
    r = h3.add_run("3. Stakeholder Ecosystem & Governance")
    r.font.color.rgb = title_color
    r.font.size = Pt(16)

    stakeholders = [
        ("Undergraduate Students", "Primary end-users utilizing the Flutter mobile client for daily focus sprints, habit tracking, squad collaboration, and attendance radar."),
        ("Study Squad Leaders", "Student captains organizing study circles, defining group sprint targets, and monitoring collective accountability milestones."),
        ("Academic Department Admins", "University administrators managing institutional courses, academic calendars, and batch-wide student profiles via Next.js Web CRM."),
        ("System Evaluators / Assessors", "Academic jury and faculty assessing architecture integrity, N-tier decoupling, test coverage, and product UX."),
    ]

    for title, desc in stakeholders:
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Inches(0.2)
        p.paragraph_format.space_after = Pt(4)
        r_t = p.add_run(f"• {title}: ")
        r_t.font.bold = True
        r_t.font.color.rgb = title_color
        r_d = p.add_run(desc)
        r_d.font.size = Pt(10)

    doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # Section 4: Detailed Business Requirements
    h4 = doc.add_heading(level=1)
    r = h4.add_run("4. Detailed Functional Business Requirements")
    r.font.color.rgb = title_color
    r.font.size = Pt(16)

    reqs = [
        ("BR-1: Authentic Student Profile & Multi-Tenant Session Management",
         "The system shall authenticate students using verified academic email domains, maintaining profile attributes (Full Name, Student ID/Roll No, University, Major, Academic Year) with hardware-backed JWT storage and automatic token refresh."),
        ("BR-2: Focus Sprint & Pomodoro Engine",
         "The system shall provide interactive Focus Sprint timers (25m Focus, 50m Deep Work, 5m Quick Break, 15m Long Break) with real-time visual progress, ambient acoustic cues, and instant completion rewards (XP and Sparks)."),
        ("BR-3: Habit Formation & Streak Shield Algorithms",
         "The system shall track categorized habit sprints (Study, Coding, Assignment, Revision, Wellness) with optimistic local persistence, 7-day capsule streak history, and a 48-hour streak protection shield algorithm."),
        ("BR-4: Pinterest-Style Floating Navigation Shell",
         "The application client shall render a detached frosted pill navigation dock (Home, Habits, elevated '+' action button, Squads, Profile) with backdrop blur and responsive modal triggers."),
        ("BR-5: 2x2 Bento Academic Command Radar",
         "The Home screen shall feature a high-density 2x2 Bento Grid displaying Coursework Sprints, Timetable Radar, Daily Velocity, and Study Squads with real-time telemetry."),
        ("BR-6: Attendance Safety Limit Guard",
         "The system shall calculate lecture attendance percentage against the statutory 75% institutional threshold and emit visual radar warnings when attendance drops near the margin."),
        ("BR-7: Collaborative Study Squads & Shared Contracts",
         "The system shall allow students to create or join squads via 6-character verification codes, establish shared weekly study hour contracts, and display member standings."),
        ("BR-8: Zero-Emoji Law & Consumer-First UX Compliance",
         "All user-facing views and system logs shall strictly use plain ASCII status indicators, vector SVG icons, and Google Fonts Lexend typography with everyday, friendly language."),
        ("BR-9: Offline-First Local Data Synchronization",
         "The mobile client shall execute all habit toggles, focus sessions, and profile updates with sub-16ms optimistic UI updates, queuing cloud synchronization until internet connectivity is established."),
    ]

    req_table = doc.add_table(rows=len(reqs) + 1, cols=2)
    req_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    r_hdr = req_table.rows[0]
    r_hdr.cells[0].width = Inches(2.0)
    r_hdr.cells[1].width = Inches(4.8)
    for j, h in enumerate(["Requirement ID & Scope", "Functional Requirement Specification"]):
        c = r_hdr.cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, top=100, bottom=100, left=100, right=100)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(10)

    for i, (r_id, r_spec) in enumerate(reqs, start=1):
        row = req_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate([r_id, r_spec]):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=80, bottom=80, left=100, right=100)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(9.5)
            if j == 0:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 5: Financial & Infrastructure Model
    h5 = doc.add_heading(level=1)
    r = h5.add_run("5. Zero-Cost Financial & Infrastructure TCO")
    r.font.color.rgb = title_color
    r.font.size = Pt(16)

    fin_table = doc.add_table(rows=5, cols=4)
    fin_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    fin_headers = ["Infrastructure Tier", "Platform / Provider", "Provisioned Tier", "Monthly Cost (USD)"]
    for j, h in enumerate(fin_headers):
        c = fin_table.rows[0].cells[j]
        set_cell_background(c, "5B8A3C")
        set_cell_margins(c, top=100, bottom=100, left=80, right=80)
        p = c.paragraphs[0]
        run = p.add_run(h)
        run.font.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(9.5)

    fin_data = [
        ("Frontend & Web Admin", "Vercel Cloud", "Hobby / Free Tier (Unlimited static deploys, edge CDN)", "$0.00 / mo"),
        ("REST API Backend", "Render Cloud", "Free Tier Web Service (512MB RAM, automatic HTTPS)", "$0.00 / mo"),
        ("Database Persistence", "MongoDB Atlas", "M0 Free Cluster (512MB storage, multi-region backup)", "$0.00 / mo"),
        ("Client Build Artifacts", "GitHub Actions", "Standard Free Runners (2,000 CI minutes/month)", "$0.00 / mo"),
    ]

    for i, row_data in enumerate(fin_data, start=1):
        row = fin_table.rows[i]
        bg = "F4F9EC" if i % 2 == 1 else "FFFFFF"
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=80, bottom=80, left=80, right=80)
            p = cell.paragraphs[0]
            run = p.add_run(val)
            run.font.size = Pt(9.0)
            if j == 3:
                run.font.bold = True
                run.font.color.rgb = title_color

    doc.add_paragraph().paragraph_format.space_after = Pt(16)

    # Footer note
    p_foot = doc.add_paragraph()
    p_foot.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_foot = p_foot.add_run("--- End of Strategic Business Requirements Document (BRD) ---")
    r_foot.font.italic = True
    r_foot.font.size = Pt(10)
    r_foot.font.color.rgb = muted_color

    output_path = "c:/Users/User/Documents/Obsidian/ASE/Brain/01_Projects/FYP_01/Docs/BRD.docx"
    doc.save(output_path)
    print(f"BRD.docx generated successfully at {output_path}")

if __name__ == "__main__":
    create_brd_document()
