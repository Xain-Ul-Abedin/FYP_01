import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

def build_wbs():
    wb = openpyxl.Workbook()
    
    # Palette
    c_header_fill = PatternFill(start_color="1B1D1E", end_color="1B1D1E", fill_type="solid")
    c_header_font = Font(name="Segoe UI", size=11, bold=True, color="B8EB46")
    
    c_sub_fill = PatternFill(start_color="24282B", end_color="24282B", fill_type="solid")
    c_sub_font = Font(name="Segoe UI", size=10, bold=True, color="D6EAA8")
    
    c_zebra_fill = PatternFill(start_color="F7FAF2", end_color="F7FAF2", fill_type="solid")
    c_white_fill = PatternFill(start_color="FFFFFF", end_color="FFFFFF", fill_type="solid")
    
    c_data_font = Font(name="Segoe UI", size=10, color="222222")
    c_bold_font = Font(name="Segoe UI", size=10, bold=True, color="121415")
    c_title_font = Font(name="Segoe UI", size=16, bold=True, color="121415")
    c_subtitle_font = Font(name="Segoe UI", size=11, italic=True, color="555555")
    
    thin_border = Border(
        left=Side(style='thin', color="E0E0E0"),
        right=Side(style='thin', color="E0E0E0"),
        top=Side(style='thin', color="E0E0E0"),
        bottom=Side(style='thin', color="E0E0E0")
    )
    
    # -------------------------------------------------------------
    # TAB 1: Executive Overview & Project Charter
    # -------------------------------------------------------------
    ws1 = wb.active
    ws1.title = "Executive Overview"
    ws1.views.sheetView[0].showGridLines = True
    
    ws1.cell(row=2, column=2, value="SYNCRA - WORK BREAKDOWN STRUCTURE (WBS)").font = c_title_font
    ws1.cell(row=3, column=2, value="Final Year Project (FYP) Engineering Charter & Governance Baseline").font = c_subtitle_font
    
    metadata = [
        ("Student Author", "Zain-Ul-Abedin (Roll No: 24-ST-038)"),
        ("Academic Institution", "Punjab Tianjin University of Technology (PTUT), Lahore"),
        ("Department", "Department of Software Engineering Technology"),
        ("Project Supervisor", "Sir Umar Hayat"),
        ("Standard Compliance", "IEEE Std 830-1998 / ISO/IEC/IEEE 29148:2018"),
        ("Client Platform", "Flutter 3.24+ (Dart 3.5+, Clean Architecture, Riverpod, Drift SQLite)"),
        ("Backend & Admin Engine", "Unified Next.js 14+ Fullstack (Admin CRM + REST API Gateway) on Vercel"),
        ("Persistence Tier", "MongoDB Atlas Shared Cluster (Mongoose ORM)"),
        ("Target Test Device", "Sparx Note 20 (Physical Android 13 Hardware via USB Debugging)"),
        ("Release State", "Version 2.0.0 (Flutter Multi-Platform & Modular Academic Baseline)")
    ]
    
    ws1.cell(row=5, column=2, value="Project Parameter").font = c_header_font
    ws1.cell(row=5, column=2).fill = c_header_fill
    ws1.cell(row=5, column=3, value="Engineering Specification").font = c_header_font
    ws1.cell(row=5, column=3).fill = c_header_fill
    
    for r_idx, (k, v) in enumerate(metadata, start=6):
        c1 = ws1.cell(row=r_idx, column=2, value=k)
        c2 = ws1.cell(row=r_idx, column=3, value=v)
        c1.font = c_bold_font
        c2.font = c_data_font
        fill = c_zebra_fill if r_idx % 2 == 0 else c_white_fill
        c1.fill = fill
        c2.fill = fill
        c1.border = thin_border
        c2.border = thin_border

    # -------------------------------------------------------------
    # TAB 2: Module-Wise Work Breakdown
    # -------------------------------------------------------------
    ws2 = wb.create_sheet(title="Module-Wise WBS")
    ws2.views.sheetView[0].showGridLines = True
    
    headers_wbs = [
        "WBS Code", "Module / Area", "Work Package Name", "Deliverable Scope & Acceptance Criteria",
        "Lead Squad Role", "Est. Hours", "Predecessor", "Status"
    ]
    
    for c_idx, h in enumerate(headers_wbs, start=1):
        cell = ws2.cell(row=1, column=c_idx, value=h)
        cell.font = c_header_font
        cell.fill = c_header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    
    wbs_data = [
        # MOD-1
        ("WP-1.1", "MOD-1: Architecture & Foundation", "Monorepo & CI/CD Pipeline Inception", "GitHub Actions workflows for Android release APK and Vercel Next.js readiness", "DevOps (Aizen)", 16, "-", "[DONE]"),
        ("WP-1.2", "MOD-1: Architecture & Foundation", "Matcha Noir Visual Token Specification", "Design token definitions in Flutter (Obsidian, Charcoal, Matcha Lime, Soft Mint)", "UI/UX (Robin)", 12, "WP-1.1", "[DONE]"),
        ("WP-1.3", "MOD-1: Architecture & Foundation", "Drift SQLite Local Storage & DAO", "Type-safe SQLite database schema with indexed FIFO mutation queue table", "Architect (Kisuke)", 20, "WP-1.1", "[IN PROGRESS]"),
        ("WP-1.4", "MOD-1: Architecture & Foundation", "Hardware-Backed Token Encryption", "flutter_secure_storage integration with iOS Keychain & Android KeyStore", "Security (Riza)", 8, "WP-1.3", "[READY]"),
        
        # MOD-2
        ("WP-2.1", "MOD-2: Onboarding & Auth", "Welcome Greetings & Abstract Visual Art", "Greeting screen with geometric semicircle Matcha visual art and CTA routing", "UI/UX (Robin)", 14, "WP-1.2", "[ACTIVE]"),
        ("WP-2.2", "MOD-2: Onboarding & Auth", "3-Step Interactive Onboarding Carousel", "Swipeable PageView slides, animated dot indicators, back/forward navigation and skip", "UI/UX (Robin)", 16, "WP-2.1", "[ACTIVE]"),
        ("WP-2.3", "MOD-2: Onboarding & Auth", "Authentic Student Registration & Validation", "Live form validation for student name, roll number, university, major, password", "Frontend (Robin)", 18, "WP-2.2", "[ACTIVE]"),
        ("WP-2.4", "MOD-2: Onboarding & Auth", "Sub-Second OTP & Guest Mode Engine", "6-digit OTP delivery via Resend API and instant 'Continue as Guest' fresh start", "Backend (Diablo)", 14, "WP-2.3", "[ACTIVE]"),
        
        # MOD-3
        ("WP-3.1", "MOD-3: Daily Habits & Velocity", "Multi-Cadence Habit Creator", "Habit creation across Daily, Weekly, Monthly, and Quarterly schedules", "Domain (Diablo)", 16, "WP-2.4", "[BACKLOG]"),
        ("WP-3.2", "MOD-3: Daily Habits & Velocity", "Single-Tap Habit Toggle with Haptics", "Instant local Drift write with low-latency tactile haptic feedback (<15ms)", "Frontend (Robin)", 12, "WP-3.1", "[BACKLOG]"),
        ("WP-3.3", "MOD-3: Daily Habits & Velocity", "Daily Goal Ring Velocity Metric", "Dynamic circular completion percentage calculation (0% to 100%)", "Domain (Diablo)", 10, "WP-3.2", "[BACKLOG]"),
        ("WP-3.4", "MOD-3: Daily Habits & Velocity", "7-Day Interactive Calendar Strip", "Day-by-day capsule strip with leap-year invariant date calculations", "Frontend (Robin)", 14, "WP-3.3", "[BACKLOG]"),
        
        # MOD-4
        ("WP-4.1", "MOD-4: Streak Calculus & Shields", "Contiguous Day Streak Arithmetic", "Closed-form contiguous day verification anchored to user local ISO-8601 calendar", "Domain (Diablo)", 14, "WP-3.4", "[BACKLOG]"),
        ("WP-4.2", "MOD-4: Streak Calculus & Shields", "48-Hour Recovery Shield Auto-Consume", "Automatic consumption of 1 shield upon missed day to grant 48h recovery grace window", "Domain (Diablo)", 16, "WP-4.1", "[BACKLOG]"),
        ("WP-4.3", "MOD-4: Streak Calculus & Shields", "Double-Miss Reset Invariant", "Streak reset to 0 upon shield exhaustion while preserving all-time Best Streak", "Domain (Diablo)", 8, "WP-4.2", "[BACKLOG]"),
        ("WP-4.4", "MOD-4: Streak Calculus & Shields", "7-Day Shield Regeneration Loop", "Earn +1 Streak Recovery Shield every 7 contiguous days (max capacity 2)", "Domain (Diablo)", 10, "WP-4.3", "[BACKLOG]"),
        
        # MOD-5
        ("WP-5.1", "MOD-5: Coursework & Gantt Hub", "Course Enrollment & Code Ledger", "Course code, title, credit hours, instructor name, and syllabus registry", "Domain (Diablo)", 12, "WP-2.4", "[BACKLOG]"),
        ("WP-5.2", "MOD-5: Coursework & Gantt Hub", "Exam Countdown Urgency Clocks", "Real-time countdown widgets displaying remaining days with color urgency tags", "Frontend (Robin)", 10, "WP-5.1", "[BACKLOG]"),
        ("WP-5.3", "MOD-5: Coursework & Gantt Hub", "Multi-Milestone Coursework Decomposition", "Sub-milestone breakdown (Research, Draft, Code, Verification, Final Submission)", "Domain (Diablo)", 16, "WP-5.2", "[BACKLOG]"),
        ("WP-5.4", "MOD-5: Coursework & Gantt Hub", "Interactive Gantt Progress Bars", "Dynamic horizontal Gantt milestone visualization (0% to 100%)", "Frontend (Robin)", 14, "WP-5.3", "[BACKLOG]"),
        
        # MOD-6
        ("WP-6.1", "MOD-6: Timetable & Attendance Radar", "Weekly Academic Timetable Visualizer", "Interactive timetable grid with lecture time blocks, room/lab numbers, and instructors", "Frontend (Robin)", 16, "WP-5.4", "[BACKLOG]"),
        ("WP-6.2", "MOD-6: Timetable & Attendance Radar", "75% Attendance Deficit Defense Calculator", "Real-time attendance % calculation with proactive deficit alerts before 75% threshold", "Domain (Diablo)", 18, "WP-6.1", "[BACKLOG]"),
        ("WP-6.3", "MOD-6: Timetable & Attendance Radar", "Room & Lecture Schedule Clash Radar", "Overlapping lecture and exam slot conflict detection engine", "Domain (Diablo)", 12, "WP-6.2", "[BACKLOG]"),
        ("WP-6.4", "MOD-6: Timetable & Attendance Radar", "Attendance Gamification & XP Rewards", "Award +15 XP weekly and 'Academic Rigor' badge for maintaining >= 80% attendance", "Domain (Diablo)", 8, "WP-6.3", "[BACKLOG]"),
        
        # MOD-7
        ("WP-7.1", "MOD-7: Team Rooms & Quorum", "Capstone & Study Team Room Creation", "Team room creation, invite code generation, and member enrollment", "Backend (Kisuke)", 14, "WP-2.4", "[BACKLOG]"),
        ("WP-7.2", "MOD-7: Team Rooms & Quorum", "Shared M-of-N Quorum Sprint Contracts", "Configurable quorum check-in requirement to advance collective team streaks", "Domain (Diablo)", 16, "WP-7.1", "[BACKLOG]"),
        ("WP-7.3", "MOD-7: Team Rooms & Quorum", "Live Activity Feed & Member Check-in", "Real-time team check-in stream across Next.js API Gateway", "Backend (Kisuke)", 14, "WP-7.2", "[BACKLOG]"),
        ("WP-7.4", "MOD-7: Team Rooms & Quorum", "Peer Accountability Nudge Dispatch", "Automated peer reminder nudges sent to teammates 4h prior to daily cutoff", "Frontend (Robin)", 8, "WP-7.3", "[BACKLOG]"),
        
        # MOD-8
        ("WP-8.1", "MOD-8: Syncra Plus & Sparks Economy", "Entitlement Guard & Subscription Gating", "Free Scholar Base vs Syncra Plus subscription entitlement checks", "Security (Riza)", 12, "WP-2.4", "[BACKLOG]"),
        ("WP-8.2", "MOD-8: Syncra Plus & Sparks Economy", "'Syncra Sparks' Virtual Currency Ledger", "Double-entry token ledger tracking earned and purchased sparks balances", "Domain (Diablo)", 14, "WP-8.1", "[BACKLOG]"),
        ("WP-8.3", "MOD-8: Syncra Plus & Sparks Economy", "In-App Cosmetic & Perk Store", "Marketplace for redeeming sparks for Matcha themes, ringtones, badge frames, and shields", "Frontend (Robin)", 18, "WP-8.2", "[BACKLOG]"),
        ("WP-8.4", "MOD-8: Syncra Plus & Sparks Economy", "Payment Gateway & Webhook Verification", "Stripe REST API Sandbox and In-App Purchase cryptographic webhook verification", "Backend (Kisuke)", 18, "WP-8.3", "[BACKLOG]"),
        
        # MOD-9
        ("WP-9.1", "MOD-9: SuperAdmin Control Center", "Live Student CRM Ledger & Roster", "Searchable student directory with verified roll number, major, batch, and streak health", "Admin (Mayuri)", 18, "WP-2.4", "[BACKLOG]"),
        ("WP-9.2", "MOD-9: SuperAdmin Control Center", "Live OTP Monitor & One-Click Bypass", "Real-time OTP terminal with 5m countdown clocks and instant supervisor verification", "Admin (Mayuri)", 14, "WP-9.1", "[BACKLOG]"),
        ("WP-9.3", "MOD-9: SuperAdmin Control Center", "Emergency Shield & XP Override Ledger", "Manual administrative +1 Streak Recovery Shield grant modal and XP auditing", "Admin (Mayuri)", 12, "WP-9.2", "[BACKLOG]"),
        ("WP-9.4", "MOD-9: SuperAdmin Control Center", "Sync Telemetry & Queue Health Monitor", "Mutation queue throughput, error log auditing, and MongoDB connection metrics", "DevOps (Aizen)", 14, "WP-9.3", "[BACKLOG]")
    ]
    
    current_row = 2
    for item in wbs_data:
        fill = c_zebra_fill if current_row % 2 == 0 else c_white_fill
        for c_idx, val in enumerate(item, start=1):
            cell = ws2.cell(row=current_row, column=c_idx, value=val)
            cell.font = c_data_font
            cell.fill = fill
            cell.border = thin_border
            if c_idx in [1, 5, 6, 7, 8]:
                cell.alignment = Alignment(horizontal="center", vertical="center")
            else:
                cell.alignment = Alignment(horizontal="left", vertical="center")
        current_row += 1

    # Total Hours Formula Row
    ws2.cell(row=current_row, column=4, value="TOTAL ESTIMATED ENGINEERING HOURS:").font = c_bold_font
    ws2.cell(row=current_row, column=4).alignment = Alignment(horizontal="right")
    f_cell = ws2.cell(row=current_row, column=6, value=f"=SUM(F2:F{current_row-1})")
    f_cell.font = c_bold_font
    f_cell.alignment = Alignment(horizontal="center")
    
    # -------------------------------------------------------------
    # TAB 3: RACI Governance Matrix
    # -------------------------------------------------------------
    ws3 = wb.create_sheet(title="RACI Matrix")
    ws3.views.sheetView[0].showGridLines = True
    
    raci_headers = [
        "Module Code", "Module Name", "Siesta (PM)", "Kisuke (Arch)", "Diablo (Domain)",
        "Robin (UX)", "Aizen (DevOps)", "Yoruichi (QA)", "Riza (Sec)", "Mayuri (R&D)", "Yamamoto (Audit)"
    ]
    
    for c_idx, h in enumerate(raci_headers, start=1):
        cell = ws3.cell(row=1, column=c_idx, value=h)
        cell.font = c_header_font
        cell.fill = c_header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center")
        
    raci_rows = [
        ("MOD-1", "Architecture & Zero-Cost Foundation", "A", "R", "C", "C", "R", "C", "R", "I", "A"),
        ("MOD-2", "Onboarding & Student Authentication", "A", "C", "R", "R", "C", "R", "R", "I", "A"),
        ("MOD-3", "Daily Habits & Multi-Cadence Velocity", "A", "C", "R", "R", "I", "R", "I", "I", "A"),
        ("MOD-4", "Streak Calculus & 48h Recovery Shields", "A", "I", "R", "C", "I", "R", "I", "I", "A"),
        ("MOD-5", "Coursework & Milestone Gantt Hub", "A", "C", "R", "R", "I", "R", "I", "I", "A"),
        ("MOD-6", "Smart Timetable & 75% Attendance Radar", "A", "C", "R", "R", "I", "R", "I", "C", "A"),
        ("MOD-7", "Student Team Rooms & Quorum Contracts", "A", "R", "R", "C", "C", "R", "C", "I", "A"),
        ("MOD-8", "Syncra Plus & 'Syncra Sparks' Economy", "A", "R", "R", "R", "C", "R", "R", "C", "A"),
        ("MOD-9", "SuperAdmin Control Center & CRM", "A", "C", "C", "C", "R", "R", "R", "R", "A")
    ]
    
    for r_idx, r_data in enumerate(raci_rows, start=2):
        fill = c_zebra_fill if r_idx % 2 == 0 else c_white_fill
        for c_idx, val in enumerate(r_data, start=1):
            cell = ws3.cell(row=r_idx, column=c_idx, value=val)
            cell.font = c_data_font
            cell.fill = fill
            cell.border = thin_border
            cell.alignment = Alignment(horizontal="center" if c_idx != 2 else "left", vertical="center")

    # -------------------------------------------------------------
    # TAB 4: Sprint Milestones & Device Testing
    # -------------------------------------------------------------
    ws4 = wb.create_sheet(title="Sprint Milestones")
    ws4.views.sheetView[0].showGridLines = True
    
    sprint_headers = [
        "Sprint ID", "Sprint Name", "Target Work Packages", "Key Engineering Deliverable",
        "Hardware Target", "Status"
    ]
    
    for c_idx, h in enumerate(sprint_headers, start=1):
        cell = ws4.cell(row=1, column=c_idx, value=h)
        cell.font = c_header_font
        cell.fill = c_header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center")
        
    sprint_rows = [
        ("Sprint 1", "Project Inception & SRS Transformation", "WP-1.1, WP-1.2", "Monorepo scaffolding, Flutter 3.24+, Next.js Admin, CI/CD, Docs/SRS.docx", "CI/CD & Local Host", "[DONE]"),
        ("Sprint 2", "Interactive Onboarding & Student Auth Flow", "WP-2.1, WP-2.2, WP-2.3, WP-2.4", "Welcome Greeting, 3-slide Onboarding carousel, Login/Register forms, Guest Mode", "Sparx Note 20 (USB)", "[ACTIVE]"),
        ("Sprint 3", "Habit Velocity Engine & Streak Calculus", "WP-3.1..WP-3.4, WP-4.1..WP-4.4", "Habit CRUD, 7-day capsule strip, 48h Recovery Shield state machine", "Sparx Note 20 (USB)", "[PLANNED]"),
        ("Sprint 4", "Coursework Gantt & 75% Attendance Radar", "WP-5.1..WP-5.4, WP-6.1..WP-6.4", "Milestone Gantt bars, weekly timetable grid, 75% deficit danger radar", "Sparx Note 20 (USB)", "[PLANNED]"),
        ("Sprint 5", "Team Rooms & Syncra Plus Sparks Economy", "WP-7.1..WP-7.4, WP-8.1..WP-8.4", "Quorum sprint contracts, Sparks token ledger, cosmetic theme store", "Sparx Note 20 (USB)", "[PLANNED]"),
        ("Sprint 6", "SuperAdmin CRM & Final FYP Submission", "WP-9.1..WP-9.4", "Live OTP monitor terminal, student verification CRM, final APK release build", "Sparx Note 20 (USB)", "[PLANNED]")
    ]
    
    for r_idx, r_data in enumerate(sprint_rows, start=2):
        fill = c_zebra_fill if r_idx % 2 == 0 else c_white_fill
        for c_idx, val in enumerate(r_data, start=1):
            cell = ws4.cell(row=r_idx, column=c_idx, value=val)
            cell.font = c_data_font
            cell.fill = fill
            cell.border = thin_border
            cell.alignment = Alignment(horizontal="center" if c_idx in [1, 5, 6] else "left", vertical="center")

    # -------------------------------------------------------------
    # TAB 5: Zero-Cost Financial Model
    # -------------------------------------------------------------
    ws5 = wb.create_sheet(title="Zero-Cost Financial Model")
    ws5.views.sheetView[0].showGridLines = True
    
    cost_headers = [
        "Infrastructure Layer", "Vendor / Provider", "Quota / Resource Tier", "Target Usage", "Monthly Cost ($USD)"
    ]
    
    for c_idx, h in enumerate(cost_headers, start=1):
        cell = ws5.cell(row=1, column=c_idx, value=h)
        cell.font = c_header_font
        cell.fill = c_header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center")
        
    cost_rows = [
        ("Mobile Client Runtime", "Flutter SDK / Google", "Open Source BSD-3", "Cross-platform mobile compilation", 0.00),
        ("Web Hosting & API Gateway", "Vercel Free Tier", "100 GB Bandwidth, Serverless Functions", "Next.js Admin CRM & REST Gateway", 0.00),
        ("Persistence & Database", "MongoDB Atlas Shared", "512 MB Storage, M0 Sandbox Cluster", "Student profiles, habits, and ledger", 0.00),
        ("Transactional Email Delivery", "Resend API Free Tier", "3,000 Emails / Month, Sub-second OTP", "Student verification OTP codes", 0.00),
        ("Payment & Virtual Economy", "Stripe API Sandbox", "Test Mode Developer Environment", "Syncra Plus & Sparks transactions", 0.00),
        ("CI/CD Build Automation", "GitHub Actions", "2,000 Free Build Minutes / Month", "Android release APK compilation", 0.00),
        ("Version Control & Remote", "GitHub Private Repository", "Unlimited Private Repositories", "Monorepo source code & assets", 0.00)
    ]
    
    for r_idx, r_data in enumerate(cost_rows, start=2):
        fill = c_zebra_fill if r_idx % 2 == 0 else c_white_fill
        for c_idx, val in enumerate(r_data, start=1):
            cell = ws5.cell(row=r_idx, column=c_idx, value=val)
            cell.font = c_data_font
            cell.fill = fill
            cell.border = thin_border
            if c_idx == 5:
                cell.number_format = '$#,##0.00'
                cell.alignment = Alignment(horizontal="right", vertical="center")
            else:
                cell.alignment = Alignment(horizontal="left", vertical="center")

    total_cost_row = len(cost_rows) + 2
    ws5.cell(row=total_cost_row, column=4, value="TOTAL MONTHLY INFRASTRUCTURE COST:").font = c_bold_font
    ws5.cell(row=total_cost_row, column=4).alignment = Alignment(horizontal="right")
    tc_cell = ws5.cell(row=total_cost_row, column=5, value=f"=SUM(E2:E{total_cost_row-1})")
    tc_cell.font = c_bold_font
    tc_cell.number_format = '$#,##0.00'
    tc_cell.alignment = Alignment(horizontal="right")

    # Auto-fit column widths across all sheets
    for sheet in wb.worksheets:
        for col in sheet.columns:
            max_len = 0
            col_letter = get_column_letter(col[0].column)
            for cell in col:
                val_str = str(cell.value or '')
                if len(val_str) > max_len:
                    max_len = len(val_str)
            sheet.column_dimensions[col_letter].width = max(max_len + 4, 14)

    dst_wbs = r"c:\Users\User\Documents\Obsidian\ASE\Brain\01_Projects\FYP_01\Docs\WBS.xlsx"
    wb.save(dst_wbs)
    print(f"Successfully generated WBS.xlsx at {dst_wbs}")

if __name__ == '__main__':
    build_wbs()
