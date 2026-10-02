import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

def build_test_cases_workbook():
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
    pass_font = Font(name="Calibri", size=10, bold=True, color="386B24")

    thin_border = Border(
        left=Side(style='thin', color=border_color),
        right=Side(style='thin', color=border_color),
        top=Side(style='thin', color=border_color),
        bottom=Side(style='thin', color=border_color)
    )

    common_headers = ["Test Case ID", "Test Scenario Description", "Pre-Conditions", "Test Steps / Inputs", "Expected Result", "Actual Result", "Status"]

    # -------------------------------------------------------------
    # TAB 1: Unit Testing Matrix
    # -------------------------------------------------------------
    ws1 = wb.active
    ws1.title = "Unit Testing Matrix"
    ws1.views.sheetView[0].showGridLines = True

    ws1.cell(row=1, column=1, value="PROJECT SYNCRA - UNIT TESTING MATRIX").font = title_font
    ws1.cell(row=2, column=1, value="Domain Entities, BLL Interactors, Mathematical Calculations & Invariant Calculus").font = subtitle_font

    for col_idx, h in enumerate(common_headers, start=1):
        cell = ws1.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws1.row_dimensions[4].height = 26

    unit_tests = [
        ("UT-01", "Validate student email format with university domain", "None", "Input '24-st-038@ptut.edu.pk'", "AuthValidators.isValidEmail returns true", "Returned true", "[PASS]"),
        ("UT-02", "Reject invalid academic email format", "None", "Input 'invalid-email-address'", "AuthValidators.isValidEmail returns false", "Returned false", "[PASS]"),
        ("UT-03", "Evaluate password strength levels", "None", "Input 'Syncra@2024' (8+ chars, mixed case, number)", "AuthValidators.getPasswordStrength returns 'strong'", "Returned 'strong'", "[PASS]"),
        ("UT-04", "HabitItem copyWith toggles completion state", "Instantiated HabitItem(isDone: false)", "Call habit.copyWith(isDone: true)", "New instance has isDone = true, isCompleted = true", "State matches expectation", "[PASS]"),
        ("UT-05", "HomeSummary computes daily goal completion percentage", "HomeSummary with 3 completed of 4 habits", "Call summary.dailyGoalPercentage", "Returns 75 (integer percentage)", "Returned 75", "[PASS]"),
        ("UT-06", "Attendance percentage calculation with zero total lectures", "None", "Calculate attendance with totalLectures = 0", "Returns 100.0 without division by zero error", "Returned 100.0", "[PASS]"),
        ("UT-07", "Sparks reward calculation for 25m Focus Sprint", "None", "Execute FocusSessionReward(duration: 25)", "Calculates +25 Sparks and +50 XP", "Awarded 25 Sparks, 50 XP", "[PASS]"),
        ("UT-08", "48-Hour Streak Shield decay evaluation", "Streak active, shieldCount = 1", "Simulate 36 hours elapsed without check-in", "Streak remains intact, shield status = 'CONSUMED'", "Shield consumed, streak saved", "[PASS]"),
    ]

    for row_idx, data in enumerate(unit_tests, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws1.cell(row=row_idx, column=col_idx, value=val)
            cell.font = pass_font if col_idx == 7 else (bold_cell_font if col_idx == 1 else cell_font)
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 7) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center", wrap_text=True)
        ws1.row_dimensions[row_idx].height = 24

    # -------------------------------------------------------------
    # TAB 2: Integration Testing Matrix
    # -------------------------------------------------------------
    ws2 = wb.create_sheet(title="Integration Testing Matrix")
    ws2.views.sheetView[0].showGridLines = True

    ws2.cell(row=1, column=1, value="PROJECT SYNCRA - INTEGRATION TESTING MATRIX").font = title_font
    ws2.cell(row=2, column=1, value="DAL Layer, Local SharedPreferences Caching, Remote API Client & Next.js Endpoints").font = subtitle_font

    for col_idx, h in enumerate(common_headers, start=1):
        cell = ws2.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws2.row_dimensions[4].height = 26

    integration_tests = [
        ("IT-01", "SharedPreferences local cache serialization and restoration", "Empty local store", "Call saveHomeSummary(model) then getHomeSummary()", "Retrieved model matches saved payload exactly", "Identical match", "[PASS]"),
        ("IT-02", "Remote API summary fallback on network failure", "Mock Dio network timeout (504)", "Call HomeRemoteDataSource.getHomeSummary()", "Returns deterministic fallback summary model", "Fallback returned smoothly", "[PASS]"),
        ("IT-03", "Next.js /api/student/summary API endpoint response", "Next.js 14 API server active", "Send GET /api/student/summary", "Returns HTTP 200 with studentName, streak, modules", "HTTP 200 with full schema", "[PASS]"),
        ("IT-04", "Next.js /api/student/habits/toggle endpoint execution", "Habit exists in DB", "Send POST /api/student/habits/toggle with habitId", "Returns HTTP 200 with updated isCompleted and streak", "HTTP 200 updated", "[PASS]"),
        ("IT-05", "Next.js /api/student/habits/create endpoint execution", "Valid student payload", "Send POST /api/student/habits/create", "Returns HTTP 201 with created habit record", "HTTP 201 created", "[PASS]"),
        ("IT-06", "JWT token generation and verification roundtrip", "None", "Generate token with payload and verifyToken(token)", "Decoded payload matches original userId and role", "Payload intact", "[PASS]"),
        ("IT-07", "SessionManager auto-refresh on token expiration", "Expired session token", "Call refreshSession() via AuthRepository", "Generates fresh token and updates session state", "Token refreshed", "[PASS]"),
    ]

    for row_idx, data in enumerate(integration_tests, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws2.cell(row=row_idx, column=col_idx, value=val)
            cell.font = pass_font if col_idx == 7 else (bold_cell_font if col_idx == 1 else cell_font)
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 7) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center", wrap_text=True)
        ws2.row_dimensions[row_idx].height = 24

    # -------------------------------------------------------------
    # TAB 3: Module Testing Matrix
    # -------------------------------------------------------------
    ws3 = wb.create_sheet(title="Module Testing Matrix")
    ws3.views.sheetView[0].showGridLines = True

    ws3.cell(row=1, column=1, value="PROJECT SYNCRA - MODULE & WIDGET TESTING MATRIX").font = title_font
    ws3.cell(row=2, column=1, value="Presentation Widgets, User Interaction, Riverpod State Controllers & Screen Shells").font = subtitle_font

    for col_idx, h in enumerate(common_headers, start=1):
        cell = ws3.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws3.row_dimensions[4].height = 26

    module_tests = [
        ("MT-01", "LoginScreen render and demo student account autofill", "LoginScreen rendered", "Tap 'Fill Demo Student Account (PTUT)'", "Email and password populated with PTUT credentials", "Fields populated correctly", "[PASS]"),
        ("MT-02", "RegisterScreen validation and password strength meter", "RegisterScreen rendered", "Type short password (<6 chars)", "Inline error message rendered and submit disabled", "Validation triggered", "[PASS]"),
        ("MT-03", "OtpVerificationScreen 6-pin input and countdown timer", "OtpVerificationScreen rendered", "Enter '123456' across 6 TextFormField controllers", "Calls verifyOtp with combined 6-digit string", "Verification dispatched", "[PASS]"),
        ("MT-04", "HomeScreen widgets render hierarchy", "HomeScreen loaded", "Inspect widget tree", "StreakStatusBar, HeroSprintCard, DailyGoalCard, BentoGrid present", "All widgets rendered", "[PASS]"),
        ("MT-05", "HeroSprintCard 'Start Sprint' button interaction", "HomeScreen rendered", "Tap 'Start Sprint' button", "Triggers start sprint callback and displays feedback snackbar", "Snackbar displayed", "[PASS]"),
        ("MT-06", "PinterestFloatingNavbar 5-slot tab switching", "MainNavigationShell rendered", "Tap 'Habits', 'Squads', 'Profile', 'Home' tabs", "IndexedStack switches active view smoothly in 0ms", "Tabs switch cleanly", "[PASS]"),
        ("MT-07", "QuickActionModal bottom sheet habit submission", "MainNavigationShell active", "Tap center '+' floating action button and submit form", "Calls addHabit on HomeController and closes modal", "Habit added to list", "[PASS]"),
        ("MT-08", "Dark Appearance theme switcher toggle in Profile", "ProfileScreen rendered", "Toggle Dark Appearance switch", "themeModeProvider toggles between light and dark themes", "Theme toggled instantly", "[PASS]"),
    ]

    for row_idx, data in enumerate(module_tests, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws3.cell(row=row_idx, column=col_idx, value=val)
            cell.font = pass_font if col_idx == 7 else (bold_cell_font if col_idx == 1 else cell_font)
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 7) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center", wrap_text=True)
        ws3.row_dimensions[row_idx].height = 24

    # -------------------------------------------------------------
    # TAB 4: System & Security Matrix
    # -------------------------------------------------------------
    ws4 = wb.create_sheet(title="System & Security Matrix")
    ws4.views.sheetView[0].showGridLines = True

    ws4.cell(row=1, column=1, value="PROJECT SYNCRA - SYSTEM & SECURITY TESTING MATRIX").font = title_font
    ws4.cell(row=2, column=1, value="Zero-Emoji Law, APK Packaging, Hardware USB Deployment & Security Audits").font = subtitle_font

    for col_idx, h in enumerate(common_headers, start=1):
        cell = ws4.cell(row=4, column=col_idx, value=h)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        cell.border = thin_border
    ws4.row_dimensions[4].height = 26

    system_tests = [
        ("ST-01", "Absolute Zero-Emoji Law AST verification scan", "Full repository codebase", "Scan all .dart, .ts, .tsx, .md files for decorative unicode", "Zero emojis detected across all files and outputs", "0 emojis found", "[PASS]"),
        ("ST-02", "Strict Prohibition of Textual Pseudo-Icons in UI", "Flutter widget tree", "Verify no visual '[]', '[x]', '[X]' rendered as text", "All checklists and buttons render vector SVG / geometric shapes", "Strictly vector icons", "[PASS]"),
        ("ST-03", "Google Fonts Lexend typography enforcement", "Global ThemeData", "Inspect AppTheme typography and GoogleFonts configuration", "Lexend applied universally across light and dark modes", "Lexend configured", "[PASS]"),
        ("ST-04", "Flutter Release APK compilation and size constraint", "Flutter toolchain", "Run 'flutter build apk --release'", "Builds release APK with tree-shaken icons (< 65MB)", "58.8MB APK built", "[PASS]"),
        ("ST-05", "Physical Android device installation via ADB", "Sparx Note 20 connected (USB Debugging)", "Run 'adb install -r Deliverables/Syncra-v0.1.0-release.apk'", "Streamed install reports 'Success'", "Success reported", "[PASS]"),
        ("ST-06", "App launch verification on physical device hardware", "Sparx Note 20 active", "Run 'adb shell am start -n pk.edu.ptut.syncra.syncra_mobile/.MainActivity'", "MainActivity launched successfully without crashes", "Launched smoothly", "[PASS]"),
    ]

    for row_idx, data in enumerate(system_tests, start=5):
        bg = zebra_bg if row_idx % 2 == 1 else white_bg
        row_fill = PatternFill(start_color=bg, end_color=bg, fill_type="solid")
        for col_idx, val in enumerate(data, start=1):
            cell = ws4.cell(row=row_idx, column=col_idx, value=val)
            cell.font = pass_font if col_idx == 7 else (bold_cell_font if col_idx == 1 else cell_font)
            cell.fill = row_fill
            cell.border = thin_border
            align_h = "center" if col_idx in (1, 7) else "left"
            cell.alignment = Alignment(horizontal=align_h, vertical="center", wrap_text=True)
        ws4.row_dimensions[row_idx].height = 24

    # Adjust column widths for all sheets
    for ws in [ws1, ws2, ws3, ws4]:
        for col in ws.columns:
            max_len = 0
            col_letter = get_column_letter(col[0].column)
            for cell in col:
                if cell.row > 3 and cell.value:
                    val_str = str(cell.value)
                    first_line = val_str.split('\n')[0]
                    max_len = max(max_len, len(first_line))
            ws.column_dimensions[col_letter].width = min(max(max_len + 4, 14), 42)

    output_path = "c:/Users/User/Documents/Obsidian/ASE/Brain/01_Projects/FYP_01/Docs/Test_Cases.xlsx"
    wb.save(output_path)
    print(f"Test_Cases.xlsx generated successfully at {output_path}")

if __name__ == "__main__":
    build_test_cases_workbook()
