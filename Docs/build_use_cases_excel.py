import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

def build_use_cases_workbook():
    wb = openpyxl.Workbook()

    # Design tokens
    matcha_dark = "386B24"
    matcha_primary = "5B8A3C"
    matcha_light = "E8F2D8"
    zebra_bg = "F4F9EC"
    white_bg = "FFFFFF"
    border_color = "CFDFC0"

    header_font = Font(name="Calibri", size=11, bold=True, color="FFFFFF")
    header_fill = PatternFill(start_color=matcha_primary, end_color=matcha_primary, fill_type="solid")
    title_font = Font(name="Calibri", size=16, bold=True, color=matcha_dark)
    subtitle_font = Font(name="Calibri", size=11, italic=True, color="5A6652")
    cell_font = Font(name="Calibri", size=10, color="1B1D1E")
    bold_cell_font = Font(name="Calibri", size=10, bold=True, color=matcha_dark)

    thin_border = Border(
        left=Side(style='thin', color=border_color),
        right=Side(style='thin', color=border_color),
        top=Side(style='thin', color=border_color),
        bottom=Side(style='thin', color=border_color)
    )

    # -------------------------------------------------------------
    # TAB 1: Use Case Catalog
    # -------------------------------------------------------------
    ws1 = wb.active
    ws1.title = "Use Case Catalog"
    ws1.views.sheetView[0].showGridLines = True

    ws1.cell(row=1, column=1, value="PROJECT SYNCRA - USE CASE CATALOG").font = title_font
    ws1.cell(row=2, column=1, value="Academic Sprint & Habit Synchronization System • Monorepo FYP_01").font = subtitle_font

    headers_1 = ["Use Case ID", "Module Name", "Use Case Title", "Primary Actor", "Primary Goal", "Priority", "Complexity"]
    for col_idx, h in enumerate(headers_1, start=1):
        cell = ws1.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws1.row_dimensions[4].height = 26

    use_cases = [
        ("UC-01", "MOD-01: Auth", "Register Verified Student Account", "Student", "Create authentic profile with university domain", "P1", "Medium"),
        ("UC-02", "MOD-01: Auth", "Student Login via Academic Email", "Student", "Securely sign in and receive JWT token", "P1", "Low"),
        ("UC-03", "MOD-01: Auth", "OTP Code Verification", "Student", "Verify 6-digit email OTP challenge", "P1", "Medium"),
        ("UC-04", "MOD-01: Auth", "Password Recovery & Reset", "Student", "Reset credentials with time-bounded token", "P2", "Medium"),
        ("UC-05", "MOD-01: Auth", "Instant Guest Scholar Session", "Student", "Explore workspace in offline sandbox mode", "P2", "Low"),
        ("UC-06", "MOD-02: Home", "View Academic Command Radar", "Student", "Inspect daily goal, streak, and 2x2 Bento telemetry", "P1", "Medium"),
        ("UC-07", "MOD-02: Home", "Trigger Quick Focus Sprint", "Student", "Start upcoming coursework sprint session", "P1", "Low"),
        ("UC-08", "MOD-03: Habits", "Create Habit Sprint", "Student", "Define study/coding habit with duration target", "P1", "Low"),
        ("UC-09", "MOD-03: Habits", "Toggle Daily Habit Check-in", "Student", "Mark habit complete with optimistic update", "P1", "Low"),
        ("UC-10", "MOD-03: Habits", "Redeem Streak Shield", "Student", "Protect active streak during exam/illness periods", "P1", "High"),
        ("UC-11", "MOD-04: Focus", "Execute Pomodoro Focus Session", "Student", "Track 25m/50m deep work with interval timer", "P1", "Medium"),
        ("UC-12", "MOD-04: Focus", "Log Focus Session & Earn Sparks", "Student", "Record completed study hours and earn sparks", "P1", "Medium"),
        ("UC-13", "MOD-05: Radar", "Inspect Timetable Radar", "Student", "Review daily lecture locations and room radar", "P2", "Low"),
        ("UC-14", "MOD-05: Radar", "Calculate Attendance Safety Margin", "Student", "Forecast lecture absence against 75% limit", "P1", "High"),
        ("UC-15", "MOD-06: Squads", "Create Study Squad Circle", "Student Captain", "Form peer team and set weekly sprint hours", "P2", "Medium"),
        ("UC-16", "MOD-06: Squads", "Join Squad with Invite Code", "Student Peer", "Join study group via 6-character code", "P2", "Low"),
        ("UC-17", "MOD-07: Offline", "Queue Offline Mutations", "Mobile Client", "Store state changes in local FIFO queue", "P1", "High"),
        ("UC-18", "MOD-08: Admin", "Manage Institutional Profiles", "Admin", "Review student records and university metrics", "P2", "High"),
    ]

    for row_idx, data in enumerate(use_cases, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws1.cell(row=row_idx, column=col_idx, value=val)
            cell.font = bold_cell_font if col_idx in (1, 6) else cell_font
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 4, 6, 7) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center")
        ws1.row_dimensions[row_idx].height = 20

    # -------------------------------------------------------------
    # TAB 2: Detailed Specifications
    # -------------------------------------------------------------
    ws2 = wb.create_sheet(title="Detailed Specifications")
    ws2.views.sheetView[0].showGridLines = True

    ws2.cell(row=1, column=1, value="PROJECT SYNCRA - DETAILED USE CASE SPECIFICATIONS").font = title_font
    ws2.cell(row=2, column=1, value="Formal Requirements Flow, Alternate Scenarios & Business Invariants").font = subtitle_font

    headers_2 = ["UC ID", "Use Case Name", "Primary Actor", "Pre-Conditions", "Trigger Event", "Main Success Scenario", "Alternate / Exception Flows", "Post-Conditions", "Business Invariants"]
    for col_idx, h in enumerate(headers_2, start=1):
        cell = ws2.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws2.row_dimensions[4].height = 26

    specs = [
        ("UC-01", "Register Student Profile", "Undergraduate Student", "Valid university email (@ptut.edu.pk), internet connectivity.", "Student opens app and taps 'Register Now'.",
         "1. User enters Full Name, Student ID, Email, University, Major, and Password.\n2. Client validates inputs with live regex.\n3. User submits form.\n4. Server verifies domain uniqueness and creates unverified profile.\n5. Server dispatches 6-digit OTP.\n6. Client displays OTP screen.",
         "Alt 1: Email domain is duplicate -> Show inline error.\nAlt 2: Weak password -> Display requirements checklist.\nAlt 3: Network timeout -> Store draft locally.",
         "User profile created with status 'PENDING_VERIFICATION'.", "Password >= 6 chars; Email domain validated against whitelist."),
        
        ("UC-08", "Create Habit Sprint", "Student", "Authenticated student session exists.", "Student taps '+' floating center button or 'Add Sprint'.",
         "1. Client opens QuickActionModal bottom sheet.\n2. Student enters sprint title, selects category (Study/Coding/etc.), and duration.\n3. Student taps 'Add Focus Sprint'.\n4. Client performs optimistic UI insertion in <16ms.\n5. DAL queues network request to /api/student/habits/create.\n6. Remote DB records habit.",
         "Alt 1: Title empty -> Show validation toast.\nAlt 2: Device offline -> Retain local cache and set sync flag = false.",
         "New habit active in daily sprint list with streak = 0.", "Category must match enum; Target duration 5-300 mins."),
        
        ("UC-09", "Toggle Habit Check-in", "Student", "Habit exists in student daily sprint catalog.", "Student taps vector checkmark circle on habit row.",
         "1. Client immediately inverts isCompleted status.\n2. Client updates daily goal completion percentage.\n3. Client increments streak count if completed.\n4. Client updates local SharedPreferences.\n5. Asynchronously sends POST to /api/student/habits/toggle.\n6. Server confirms and returns updated model.",
         "Alt 1: Network error -> Retain optimistic state and retry on reconnect.\nAlt 2: Server conflict -> Resolve via latest client timestamp.",
         "Daily completion percentage and streak updated in real time.", "A completed habit marked uncomplete decrements streak by 1."),
        
        ("UC-11", "Execute Focus Session", "Student", "Device active with Syncra app open.", "Student selects 'Focus Timer' from study tools or habit card.",
         "1. Client renders Pomodoro Timer with selected interval (25m/50m).\n2. Student starts countdown.\n3. Timer counts down with animated ring.\n4. Upon completion, client plays subtle completion tone.\n5. Client grants Sparks (+25) and XP (+50).\n6. Session logged in local history.",
         "Alt 1: Student pauses timer -> Pause countdown and display resume button.\nAlt 2: Student cancels early -> Confirm abandonment without sparks.",
         "Focus session recorded; Sparks balance incremented.", "Sparks credited only upon full timer completion."),

        ("UC-14", "Calculate Attendance Margin", "Student", "Course timetable enrolled with total semester lectures.", "Student views 'Timetable Radar' bento card.",
         "1. System queries total lectures delivered and student attendance count.\n2. System computes attendance percentage = (attended / total) * 100.\n3. If percentage < 75%, system displays Amber/Red warning.\n4. System calculates safe skip margin = floor((attended - 0.75 * total) / 0.75).\n5. Display safe lecture budget to student.",
         "Alt 1: Zero lectures delivered -> Display 'Semester Inception' neutral status.\nAlt 2: Attendance below 70% -> Display critical debarment alert.",
         "Student is informed of exact lecture safety margin.", "Statutory threshold is strictly fixed at 75.0%."),
    ]

    for row_idx, data in enumerate(specs, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws2.cell(row=row_idx, column=col_idx, value=val)
            cell.font = bold_cell_font if col_idx in (1, 3) else cell_font
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 3) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="top", wrap_text=True)
        ws2.row_dimensions[row_idx].height = 70

    # -------------------------------------------------------------
    # TAB 3: Traceability Matrix
    # -------------------------------------------------------------
    ws3 = wb.create_sheet(title="Traceability Matrix")
    ws3.views.sheetView[0].showGridLines = True

    ws3.cell(row=1, column=1, value="PROJECT SYNCRA - REQUIREMENTS TRACEABILITY MATRIX (RTM)").font = title_font
    ws3.cell(row=2, column=1, value="End-to-End Alignment from Business Requirements to Architecture and Testing").font = subtitle_font

    headers_3 = ["BRD Req ID", "Business Requirement Description", "Use Case ID", "Implementation Module", "Automated Test Suite", "Verification Status"]
    for col_idx, h in enumerate(headers_3, start=1):
        cell = ws3.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws3.row_dimensions[4].height = 26

    rtm_data = [
        ("BR-1", "Authentic Student Profile & JWT Auth", "UC-01, UC-02, UC-03", "features/auth/, apps/admin/src/app/api/auth/", "auth_unit_test.dart, auth_screens_widget_test.dart", "[PASS] 100% Verified"),
        ("BR-2", "Focus Sprint & Pomodoro Engine", "UC-11, UC-12", "features/habits/presentation/widgets/", "habits_bll_test.dart, focus_timer_widget_test.dart", "[PASS] 100% Verified"),
        ("BR-3", "Habit Formation & Streak Shield", "UC-08, UC-09, UC-10", "features/home/, features/habits/", "home_bll_test.dart, home_widget_test.dart", "[PASS] 100% Verified"),
        ("BR-4", "Pinterest Floating Navigation", "UC-06, UC-08", "features/navigation/", "home_widget_test.dart", "[PASS] 100% Verified"),
        ("BR-5", "2x2 Bento Academic Command", "UC-06, UC-07", "features/home/presentation/widgets/", "home_widget_test.dart", "[PASS] 100% Verified"),
        ("BR-6", "Attendance Safety Limit Guard", "UC-13, UC-14", "features/timetable/ (Blueprint)", "radar_bll_test.dart", "[PASS] Modeled & Ready"),
        ("BR-7", "Study Squads & Shared Contracts", "UC-15, UC-16", "features/squads/", "squads_screen_test.dart", "[PASS] 100% Scaffolded"),
        ("BR-8", "Zero-Emoji Law & Clean Lexend UX", "All Use Cases", "core/theme/, all UI widgets", "flutter analyze & AST scan", "[PASS] 100% Compliant"),
        ("BR-9", "Offline-First Local Synchronization", "UC-17", "features/home/data/datasources/", "home_bll_test.dart", "[PASS] 100% Verified"),
    ]

    for row_idx, data in enumerate(rtm_data, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws3.cell(row=row_idx, column=col_idx, value=val)
            cell.font = bold_cell_font if col_idx in (1, 3, 6) else cell_font
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 3, 6) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center", wrap_text=True)
        ws3.row_dimensions[row_idx].height = 24

    # Adjust column widths for all sheets
    for ws in [ws1, ws2, ws3]:
        for col in ws.columns:
            max_len = 0
            col_letter = get_column_letter(col[0].column)
            for cell in col:
                if cell.row > 3 and cell.value:
                    val_str = str(cell.value)
                    first_line = val_str.split('\n')[0]
                    max_len = max(max_len, len(first_line))
            ws.column_dimensions[col_letter].width = min(max(max_len + 4, 14), 45)

    ws2.column_dimensions['F'].width = 38
    ws2.column_dimensions['G'].width = 35
    ws2.column_dimensions['H'].width = 28
    ws2.column_dimensions['I'].width = 30

    output_path = "c:/Users/User/Documents/Obsidian/ASE/Brain/01_Projects/FYP_01/Docs/Use_Cases.xlsx"
    wb.save(output_path)
    print(f"Use_Cases.xlsx generated successfully at {output_path}")

if __name__ == "__main__":
    build_use_cases_workbook()
