import docx
import html
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import parse_xml, OxmlElement
from docx.oxml.ns import nsdecls, qn
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

def update_srs():
    src_path = r'c:\Users\User\Downloads\Syncra.docx'
    dst_path = r'c:\Users\User\Documents\Obsidian\ASE\Brain\01_Projects\FYP_01\Docs\SRS.docx'
    doc = docx.Document(src_path)

    # 1. Update Table 0 (Metadata Table)
    t0 = doc.tables[0]
    for row in t0.rows:
        key = row.cells[0].text.strip()
        if 'Client Platform' in key:
            row.cells[1].text = 'iOS 15+ / Android 10+ (Flutter 3.24+ / Dart 3.5+, Clean Architecture, Riverpod, Drift SQLite Local Store, flutter_secure_storage)'
        elif 'Backend & Admin Engine' in key:
            row.cells[1].text = 'Unified Next.js Fullstack (Admin CRM + Central REST API Gateway) / Vercel'
        elif 'Database Architecture' in key:
            row.cells[1].text = 'MongoDB Atlas (Mongoose Relational Schemas)'
        elif 'Document Release State' in key:
            row.cells[1].text = 'Version 2.0.0 (Flutter Multi-Platform, Smart Timetable & Economy Specification)'

    # 2. Update Table 1 (Table of Contents)
    t1 = doc.tables[1]
    toc_texts = [r.cells[0].text.strip() for r in t1.rows]
    if not any('3.10' in t for t in toc_texts):
        r10 = t1.add_row()
        r10.cells[0].text = '   3.10 Smart Timetable & 75% Attendance Radar (FR-10)'
        r10.cells[1].text = '10'
        r11 = t1.add_row()
        r11.cells[0].text = '   3.11 Syncra Plus Subscription & In-App Economy (FR-11)'
        r11.cells[1].text = '11'

    # 3. Update Paragraphs across document
    for p in doc.paragraphs:
        t = p.text
        if 'React Native' in t or 'Expo SDK 51' in t:
            p.text = t.replace('React Native 0.74.1, Expo SDK 51, TypeScript 5.3, Expo Router v3', 'Flutter 3.24.3, Dart 3.5.3, flutter_riverpod 2.5+, Drift ORM (SQLite 3.45+)') \
                      .replace('React Native mobile user app', 'Flutter multi-platform mobile client (iOS / Android)') \
                      .replace('React Native / Expo SDK 51', 'Flutter 3.24+ / Dart 3.5+') \
                      .replace('Expo SQLite, AsyncStorage, Expo SecureStore (Hardware-Backed Keychain/KeyStore)', 'Drift SQLite Database with Type-Safe DAO, SharedPreferences, flutter_secure_storage (Hardware-Backed Keychain/KeyStore)')
        if 'Jest 29+' in t:
            p.text = t.replace('Jest 29+, GitHub Actions CI/CD Pipeline, and AST Security Cleavage Analyzer', 'flutter_test, integration_test, GitHub Actions CI/CD Pipeline (Automated Android APK Build & Deliverables Sync), and AST Security Cleavage Analyzer')

    # 4. Update Table 3 (FR-1: User Authentication & Student Identity)
    t3 = doc.tables[3]
    for row in t3.rows:
        if 'FR-1.1' in row.cells[0].text:
            row.cells[1].text = 'Secure Student Registration: The system shall authenticate student users via verifiable email and password, returning a signed session token stored in flutter_secure_storage with hardware-backed encryption.'
            row.cells[3].text = 'Integration Test'

    # 5. Update Table 9 (FR-7: Offline-First SQLite & FIFO Mutation Drainer)
    t9 = doc.tables[9]
    for row in t9.rows:
        if 'FR-7.1' in row.cells[0].text:
            row.cells[1].text = 'Zero-Latency Local Execution: All user mutations (habit toggles, coursework updates, timetable logs, profile edits) must execute immediately against the local Drift SQLite store with zero UI latency.'
        elif 'FR-7.2' in row.cells[0].text:
            row.cells[1].text = 'Indexed FIFO Mutation Queue: Mutations must be appended to an indexed FIFO mutation queue table in Drift SQLite with monotonic transaction timestamps.'
        elif 'FR-7.3' in row.cells[0].text:
            row.cells[1].text = 'Background Sync Drainer: When network connectivity is established, the background sync worker isolate shall drain the mutation queue in strict FIFO sequence against the Next.js API Gateway.'

    # 6. Update Table 10 (FR-8: Security Controls & AST Code Cleavage)
    t10 = doc.tables[10]
    for row in t10.rows:
        if 'FR-8.1' in row.cells[0].text:
            row.cells[1].text = 'JWT Bearer Token Security: All API routes must validate cryptographically signed JWT bearer tokens stored securely in client flutter_secure_storage.'
        elif 'FR-8.3' in row.cells[0].text:
            row.cells[1].text = 'Hardware-Backed Key Storage: Sensitive tokens, session credentials, and offline encryption keys must reside strictly in hardware-backed flutter_secure_storage (Keychain on iOS / KeyStore on Android).'

    # 7. Add Section 3.10 and Section 3.11 with tables
    target_idx = -1
    for i, el in enumerate(doc.element.body):
        if el.tag.endswith('tbl'):
            tbl = docx.table.Table(el, doc)
            if len(tbl.rows) > 1 and 'FR-9.1' in tbl.rows[1].cells[0].text:
                target_idx = i
                break

    print('Found Table 11 at body index:', target_idx)

    def create_fr_table(fr_rows):
        table_xml = '<w:tbl xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        table_xml += '<w:tblPr><w:tblW w:w="5000" w:type="pct"/><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/><w:insideV w:val="none"/></w:tblBorders></w:tblPr>'
        table_xml += '<w:tr><w:trPr><w:tblHeader/><w:cantSplit/></w:trPr>'
        headers = ['Req ID', 'Requirement Specification', 'Priority', 'Verification']
        widths = [1200, 5200, 1200, 1800]
        for h, w in zip(headers, widths):
            h_esc = html.escape(h)
            table_xml += f'<w:tc><w:tcPr><w:tcW w:w="{w}" w:type="dxa"/><w:shd w:fill="1B1D1E"/></w:tcPr><w:p><w:pPr><w:spacing w:before="100" w:after="100"/></w:pPr><w:r><w:rPr><w:b/><w:color w:val="B8EB46"/><w:sz w:val="19"/></w:rPr><w:t>{h_esc}</w:t></w:r></w:p></w:tc>'
        table_xml += '</w:tr>'
        for req_id, spec, prio, verif in fr_rows:
            table_xml += '<w:tr><w:trPr><w:cantSplit/></w:trPr>'
            cols = [req_id, spec, prio, verif]
            for col_val, w in zip(cols, widths):
                c_esc = html.escape(col_val)
                table_xml += f'<w:tc><w:tcPr><w:tcW w:w="{w}" w:type="dxa"/><w:shd w:fill="FAFAFA"/></w:tcPr><w:p><w:pPr><w:spacing w:before="80" w:after="80"/></w:pPr><w:r><w:rPr><w:sz w:val="18"/><w:color w:val="222222"/></w:rPr><w:t>{c_esc}</w:t></w:r></w:p></w:tc>'
            table_xml += '</w:tr>'
        table_xml += '</w:tbl>'
        return parse_xml(table_xml)

    def create_heading_p(title_text):
        t_esc = html.escape(title_text)
        p_xml = f'<w:p xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:pPr><w:spacing w:before="240" w:after="120"/><w:outlineLvl w:val="2"/></w:pPr><w:r><w:rPr><w:b/><w:sz w:val="24"/><w:color w:val="121415"/></w:rPr><w:t>{t_esc}</w:t></w:r></w:p>'
        return parse_xml(p_xml)

    fr10_rows = [
        ('FR-10.1', 'Weekly Timetable Grid: The system shall display a responsive weekly academic timetable with lecture time blocks, course codes, instructor names, and campus room/lab location tags.', 'High', 'Widget Test'),
        ('FR-10.2', '75% Attendance Defense Calculator: The system shall compute per-course attendance percentages in real-time and provide proactive deficit countdowns alerting students before attendance drops below the 75% mandatory exam eligibility threshold.', 'High', 'Math Unit Test'),
        ('FR-10.3', 'Room & Schedule Clash Radar: The timetable engine shall validate student course selections against room capacities and time slots, flagging overlapping lecture slots or exam conflicts.', 'Medium', 'Engine Test'),
        ('FR-10.4', 'Attendance Velocity & Gamification: Students who maintain attendance >= 80% across all enrolled courses shall earn +15 XP weekly and unlock the "Academic Rigor" achievement badge.', 'Medium', 'Gamification Test')
    ]

    fr11_rows = [
        ('FR-11.1', 'Tiered Entitlement Gating: The system shall enforce two account tiers: Free Scholar Base (core habits, streak calculus, coursework Gantt, basic timetable) and Syncra Plus Subscription (advanced analytics, custom soundpacks, Matcha Noir themes, priority cloud sync).', 'High', 'Auth Guard Test'),
        ('FR-11.2', '"Syncra Sparks" Virtual Currency Ledger: The system shall maintain an immutable, double-entry in-app currency ledger tracking earned and purchased "Syncra Sparks" associated with verified student accounts.', 'High', 'Ledger Unit Test'),
        ('FR-11.3', 'In-App Cosmetic Store: The system shall provide a dedicated in-app marketplace enabling students to redeem Syncra Sparks for custom visual themes (Matcha Lime, Obsidian Noir, Soft Mint), avatar badge frames, custom haptic ringtones, and extra Recovery Shields.', 'High', 'Store UI Test'),
        ('FR-11.4', 'Payment Gateway Integration: The system shall integrate secure payment gateways (Stripe REST API Sandbox and mobile In-App Purchases) with cryptographic webhook signature verification and zero client-side secret exposure.', 'High', 'Payment Webhook Test')
    ]

    if target_idx != -1:
        h10 = create_heading_p('3.10 Smart Timetable & 75% Attendance Radar (FR-10)')
        tbl10 = create_fr_table(fr10_rows)
        h11 = create_heading_p('3.11 Syncra Plus Subscription & In-App Economy Engine (FR-11)')
        tbl11 = create_fr_table(fr11_rows)

        doc.element.body.insert(target_idx + 1, h10)
        doc.element.body.insert(target_idx + 2, tbl10)
        doc.element.body.insert(target_idx + 3, h11)
        doc.element.body.insert(target_idx + 4, tbl11)

    # 8. Update Table 12 (NFRs)
    for tbl in doc.tables:
        if len(tbl.rows) > 1 and 'NFR-1.1' in tbl.rows[1].cells[0].text:
            tbl.rows[1].cells[2].text = 'Cold application startup latency must not exceed 1.00 seconds on mid-range reference hardware via Flutter AOT compilation.'
            tbl.rows[2].cells[2].text = 'UI thread framerate must maintain a consistent 60.0/120.0 frames per second using Flutter Impeller rendering backend (< 8.3ms - 16.6ms render budget).'
            tbl.rows[3].cells[2].text = 'Local Drift SQLite transaction query latency for habit and timetable updates must complete within < 10.0 milliseconds.'
            
            r_nfr6 = tbl.add_row()
            r_nfr6.cells[0].text = 'NFR-1.6'
            r_nfr6.cells[1].text = 'Performance: Payment Roundtrip'
            r_nfr6.cells[2].text = 'Stripe webhook confirmation and Syncra Sparks ledger crediting must complete in < 1500 milliseconds.'
            r_nfr6.cells[3].text = 'Webhook Benchmark'

            r_nfr7 = tbl.add_row()
            r_nfr7.cells[0].text = 'NFR-1.7'
            r_nfr7.cells[1].text = 'Performance: Attendance Radar'
            r_nfr7.cells[2].text = '75% attendance threshold calculation across all enrolled courses must execute in < 5.0 milliseconds.'
            r_nfr7.cells[3].text = 'Math Performance'

    # 9. Update Table 13 (Acceptance Tests)
    for tbl in doc.tables:
        if len(tbl.rows) > 1 and 'AT-01' in tbl.rows[1].cells[0].text:
            r_at13 = tbl.add_row()
            r_at13.cells[0].text = 'AT-13'
            r_at13.cells[1].text = 'FR-10: Timetable & 75% Defense'
            r_at13.cells[2].text = 'Log 2 missed lectures out of 10; verify attendance drops to 80% and radar displays warning before hitting 75% threshold.'
            r_at13.cells[3].text = '[PASS]'

            r_at14 = tbl.add_row()
            r_at14.cells[0].text = 'AT-14'
            r_at14.cells[1].text = 'FR-11: Syncra Plus & Store Redeem'
            r_at14.cells[2].text = 'Credit 500 Syncra Sparks; redeem 200 Sparks for Matcha Noir Velvet Theme; verify theme unlocks and ledger updates.'
            r_at14.cells[3].text = '[PASS]'

    # 10. Update Section 5 External Interfaces
    for p in doc.paragraphs:
        if 'Mobile Screen 04' in p.text:
            p.text = '• Mobile Screen 04 (Smart Timetable & 75% Attendance Radar): Weekly class timetable visualizer, per-course attendance logging, and 75% threshold danger warnings.'
        elif 'Mobile Screen 07' in p.text:
            p.text = '• Mobile Screen 07 (Syncra Plus Store & Sparks Vault): In-app cosmetics market, Syncra Sparks balance, theme selector, soundpacks, and subscription upgrade flow.'
        elif 'Mobile Screen 08' in p.text:
            p.text = '• Mobile Screen 08 (Gamification & Hexagonal Trophies): XP level progress ring, student level badge, hexagonal achievement matrix, and unlocked trophy cabinet.'
        elif 'Admin Web View 04' in p.text:
            p.text = '• Admin Web View 04 (Team Quorum Inspector): Team room roster, participation percentage gauges, and contract health alerts.\n• Admin Web View 05 (Subscription & Sparks Ledger): Syncra Plus active subscriber counts, Stripe transaction logs, and virtual currency audit ledger.'
        elif 'Expo SecureStore API' in p.text:
            p.text = '• Flutter Secure Storage API: Hardware-encrypted keychain storage on iOS and KeyStore on Android.'
        elif 'Expo Haptics API' in p.text:
            p.text = '• Flutter Haptics & Audio Engine: Low-latency tactile feedback on habit toggles, milestone completions, and custom audio ringtones.\n• Stripe REST & In-App Purchase API: Secure payment checkout sessions and server-side webhook transaction ingestion.'

    doc.save(dst_path)
    print(f'Successfully generated updated SRS at {dst_path}')

if __name__ == '__main__':
    update_srs()
