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

def create_lab_reports_docx():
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
    run_title = p_title.add_run("CONSOLIDATED PROJECT LAB REPORTS")
    run_title.font.name = "Calibri"
    run_title.font.size = Pt(22)
    run_title.font.bold = True
    run_title.font.color.rgb = title_color

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(16)
    run_sub = p_sub.add_run("Weeks 01 to 08 • Prototype 1 Live Working Demonstration\nProject Syncra: Student Habit Synchronization & Academic Sprint Engine")
    run_sub.font.name = "Calibri"
    run_sub.font.size = Pt(12)
    run_sub.font.color.rgb = muted_color

    # Meta Table
    meta_table = doc.add_table(rows=5, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Project ID & Title", "FYP_01: Syncra - Minimalist Gamified Student Academic Sprint Ecosystem"),
        ("Lead Engineer", "Zain-Ul-Abedin (Roll No: PTUT-F21-BSE-042)"),
        ("Department & Institution", "Department of Software Engineering, Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Reporting Period", "Weeks 01 to 08 (2026-08-25 to 2026-10-15) • Prototype 1 Milestone Gate"),
        ("Standard Compliance", "Universal 12-Week Software Engineering Roadmap (Section 5 Standard Template)"),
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

    def add_week_heading(title):
        h = doc.add_heading(level=1)
        h.paragraph_format.space_before = Pt(14)
        h.paragraph_format.space_after = Pt(4)
        r = h.add_run(title)
        r.font.color.rgb = title_color
        r.font.size = Pt(14)
        return h

    def add_sub_heading(title):
        h = doc.add_heading(level=2)
        h.paragraph_format.space_before = Pt(8)
        h.paragraph_format.space_after = Pt(2)
        r = h.add_run(title)
        r.font.color.rgb = heading_color
        r.font.size = Pt(11)
        return h

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.line_spacing = 1.15
        p.paragraph_format.space_after = Pt(4)
        r = p.add_run(text)
        r.font.size = Pt(9.0)
        r.font.color.rgb = body_color
        return p

    weeks = [
        ("Weekly Project Lab Report: Week 01",
         "SDLC Phase: Problem Discovery & User Personas (Reporting Date: 2026-08-25)",
         "Objectives & Summary: Conducted user inception interviews with 4 university engineering students. Formulated 3 detailed User Personas (Usman Tariq - Sophomore, Ayesha Noor - FYP Lead, Bilawal Khan - Dual Scholar) with empathy maps. Authored formal Project Charter defining scope boundaries and zero-cost cloud feasibility ($0.00/month).\n"
         "Tasks Completed: [TASK-01-01: Field interviews [PASS]], [TASK-01-02: 3 User Personas [PASS]], [TASK-01-03: Project Charter [PASS]], [TASK-01-04: Cloud Feasibility [PASS]].\n"
         "Architectural Highlights: Selected Offline-First Clean Architecture due to campus basement Wi-Fi dead zones.\n"
         "Deliverables Verified: [x] Project Charter, [x] User Personas, [x] Feasibility Matrix. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 02",
         "SDLC Phase: Software Requirements Specification (SRS) (Reporting Date: 2026-09-01)",
         "Objectives & Summary: Authored formal IEEE Std 830-1998 SRS specifying 11 Functional Requirements (FR-1 to FR-11) and quantifiable NFRs. Formulated mathematical formulas for 75% attendance deficit radar and 48-hour streak recovery shield decay.\n"
         "Tasks Completed: [TASK-02-01: IEEE 830 SRS [PASS]], [TASK-02-02: 75% Deficit Math [PASS]], [TASK-02-03: Quantifiable NFRs [PASS]], [TASK-02-04: Traceability Matrix [PASS]].\n"
         "Architectural Highlights: Invariant N_req = max(0, ceil(3T - 4A)) evaluating future required attendances.\n"
         "Deliverables Verified: [x] IEEE 830 SRS Document, [x] Use Case Model, [x] Traceability Matrix. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 03",
         "SDLC Phase: High-Level Architecture & Cloud Topology (Reporting Date: 2026-09-08)",
         "Objectives & Summary: Formulated 4-Tier Decoupled Clean Architecture separating Presentation, Business Logic, Data Access, and Cloud. Constructed DFD Level 0 Context and DFD Level 1 Subsystem Decomposition. Formulated ADR-001 through ADR-004.\n"
         "Tasks Completed: [TASK-03-01: 4-Tier Block Diagram [PASS]], [TASK-03-02: DFD Level 0/1 [PASS]], [TASK-03-03: ADR-001 to ADR-004 [PASS]], [TASK-03-04: Zero-Cost Specification [PASS]].\n"
         "Architectural Highlights: Unidirectional dependency flow with Riverpod state management and abstract repository interfaces.\n"
         "Deliverables Verified: [x] High-Level Architecture, [x] DFD Diagrams, [x] ADRs. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 04",
         "SDLC Phase: Database Modeling & UI Wireframes (Reporting Date: 2026-09-15)",
         "Objectives & Summary: Designed Drift SQLite relational tables with type-safe DAOs and foreign keys. Modeled MongoDB Atlas Mongoose schemas for multi-tenant cloud storage. Established Celestial Material You 50% radius design system.\n"
         "Tasks Completed: [TASK-04-01: Drift SQLite Tables [PASS]], [TASK-04-02: Reactive DAOs [PASS]], [TASK-04-03: Mongoose Schemas [PASS]], [TASK-04-04: Material You UI Tokens [PASS]].\n"
         "Architectural Highlights: Indexed FIFO mutation_queue table in SQLite ensuring zero data loss during offline check-ins.\n"
         "Deliverables Verified: [x] Drift SQLite Schema, [x] Mongoose Models, [x] UI Wireframes. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 05",
         "SDLC Phase: Project Scaffolding & Core Auth Layer (Reporting Date: 2026-09-22)",
         "Objectives & Summary: Initialized Flutter 3.24.3 project scaffolding under apps/mobile with Riverpod 2.6.1. Integrated Supabase Cloud Auth with Resend Custom SMTP on port 465 delivering 6-digit numeric OTPs. Built hardware-encrypted session storage.\n"
         "Tasks Completed: [TASK-05-01: Flutter Scaffolding [PASS]], [TASK-05-02: Supabase DataSource [PASS]], [TASK-05-03: Resend Custom SMTP [PASS]], [TASK-05-04: flutter_secure_storage [PASS]].\n"
         "Architectural Highlights: Single-click debounce lock (_isSubmitting) preventing duplicate registration requests.\n"
         "Deliverables Verified: [x] Clean Repository Scaffolding, [x] Supabase Auth with Resend OTP, [x] Route Guards. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 06",
         "SDLC Phase: Core Business Logic & Vertical Slice (Reporting Date: 2026-09-29)",
         "Objectives & Summary: Implemented pure Dart mathematical Streak Calculus and 48-Hour Recovery Shield decay engines. Built interactive habit check-in cards with sub-16ms optimistic UI updates and sub-10ms Drift SQLite writes.\n"
         "Tasks Completed: [TASK-06-01: StreakCalculusEngine [PASS]], [TASK-06-02: HabitLocalDataSource [PASS]], [TASK-06-03: HabitCardWidget [PASS]], [TASK-06-04: Unit Test Suite [PASS]].\n"
         "Architectural Highlights: State Machine Invariant Pattern evaluating streaks against UTC midnight calendar days.\n"
         "Deliverables Verified: [x] Streak Invariant Engine, [x] Vertical Slice (UI -> BLL -> SQLite), [x] Test Suite. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 07",
         "SDLC Phase: Live Working Prototype Milestone Gate (Reporting Date: 2026-10-06)",
         "Objectives & Summary: Executed comprehensive smoke test across entire student lifecycle. Resolved account deletion bug: permanently expunges users from Supabase auth.users via DELETE /auth/v1/admin/users/$id. Redesigned DeleteAccountDialog with StadiumBorder().\n"
         "Tasks Completed: [TASK-07-01: Smoke Test Workflow [PASS]], [TASK-07-02: Supabase Admin Deletion [PASS]], [TASK-07-03: Material You Dialog [PASS]], [TASK-07-04: 64/64 Flutter Tests Passing [PASS]].\n"
         "Architectural Highlights: 3-tier permanent user expunction ensuring complete data privacy compliance.\n"
         "Deliverables Verified: [x] Live Prototype 1 Demo, [x] Account Deletion Architecture, [x] 64/64 Green Tests. Status: ON TRACK."),

        ("Weekly Project Lab Report: Week 08",
         "SDLC Phase: Secondary Modules & Third-Party APIs (Reporting Date: 2026-10-15)",
         "Objectives & Summary: Implemented Smart Timetable & 75% Attendance Deficit Radar module. Integrated Google Gemini 2.0 Flash API for multimodal syllabus/timetable extraction with structured JSON schemas. Built Syncra Sparks virtual ledger.\n"
         "Tasks Completed: [TASK-08-01: AttendanceRadarEngine [PASS]], [TASK-08-02: Gemini 2.0 Flash Parser [PASS]], [TASK-08-03: SparksLedger Service [PASS]], [TASK-08-04: Showcase Documentation Suite [PASS]].\n"
         "Architectural Highlights: Structured JSON schema enforcement with Gemini 2.0 Flash and client-side image compression.\n"
         "Deliverables Verified: [x] 75% Attendance Radar, [x] Gemini 2.0 Flash Multimodal Pipeline, [x] Sparks Ledger. Status: AHEAD OF SCHEDULE.")
    ]

    for title, phase, body in weeks:
        add_week_heading(title)
        add_sub_heading(phase)
        add_p(body)

        # Rubric box for each week
        rub_table = doc.add_table(rows=2, cols=2)
        rub_table.alignment = WD_TABLE_ALIGNMENT.CENTER
        c00 = rub_table.rows[0].cells[0]
        c01 = rub_table.rows[0].cells[1]
        c10 = rub_table.rows[1].cells[0]
        c11 = rub_table.rows[1].cells[1]
        c00.width = Inches(3.4)
        c01.width = Inches(3.4)
        c10.width = Inches(3.4)
        c11.width = Inches(3.4)
        set_cell_background(c00, "F4F9EC")
        set_cell_background(c01, "F4F9EC")
        set_cell_background(c10, "FAFAFA")
        set_cell_background(c11, "FAFAFA")
        set_cell_margins(c00, 60, 60, 80, 80)
        set_cell_margins(c01, 60, 60, 80, 80)
        set_cell_margins(c10, 60, 60, 80, 80)
        set_cell_margins(c11, 60, 60, 80, 80)

        p00 = c00.paragraphs[0]
        r = p00.add_run("Evaluation Grade: [ ___ / 100 ]")
        r.font.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = title_color

        p01 = c01.paragraphs[0]
        r = p01.add_run("Verification State: [x] Complete [ ] Incomplete")
        r.font.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = title_color

        p10 = c10.paragraphs[0]
        r = p10.add_run("Review Comments: ________________________________")
        r.font.size = Pt(8.0)
        r.font.color.rgb = muted_color

        p11 = c11.paragraphs[0]
        r = p11.add_run("Instructor Signature: __________________ | Date: ______")
        r.font.size = Pt(8.0)
        r.font.color.rgb = muted_color

        doc.add_paragraph().paragraph_format.space_after = Pt(8)

    # Footer
    p_foot = doc.add_paragraph()
    p_foot.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_foot = p_foot.add_run("--- End of Consolidated Project Lab Reports (Weeks 01-08) ---")
    r_foot.font.italic = True
    r_foot.font.size = Pt(10)
    r_foot.font.color.rgb = muted_color

    out_path = r"Brain\01_Projects\FYP_01\Docs\06_Lab_Reports\LAB_REPORTS_WEEKS_01_TO_08.docx"
    doc.save(out_path)
    doc.save(r"Brain\01_Projects\FYP_01\Docs\LAB_REPORTS_WEEKS_01_TO_08.docx")
    print(f"Generated LAB_REPORTS_WEEKS_01_TO_08.docx successfully at {out_path}")

if __name__ == "__main__":
    create_lab_reports_docx()
