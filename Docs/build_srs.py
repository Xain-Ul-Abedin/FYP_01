import docx
import html
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import parse_xml, OxmlElement
from docx.oxml.ns import nsdecls, qn
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

def update_srs():
    src_path = r'Brain\01_Projects\FYP_01\Docs\SRS.docx'
    dst_path = r'Brain\01_Projects\FYP_01\Docs\SRS.docx'
    doc = docx.Document(src_path)

    # 1. Update Table 0 (Metadata Table)
    t0 = doc.tables[0]
    for row in t0.rows:
        key = row.cells[0].text.strip()
        if 'Roll Number' in key or 'Student ID' in key:
            row.cells[1].text = 'PTUT-F21-BSE-042'
        elif 'Official Student Email' in key:
            row.cells[1].text = 'zainulabedinwolf@gmail.com'
        elif 'Supervisor' in key:
            row.cells[0].text = 'Department / Institution:'
            row.cells[1].text = 'Department of Software Engineering, Punjab Tianjin University of Technology (PTUT), Lahore'
        elif 'Client Platform' in key:
            row.cells[1].text = 'iOS 15+ / Android 10+ (Flutter 3.24+ / Dart 3.5+, Clean Architecture, Riverpod, Drift SQLite, flutter_secure_storage)'
        elif 'Backend & Admin Engine' in key:
            row.cells[1].text = 'Unified Next.js 14 Fullstack (SuperAdmin CRM + Central REST API Gateway) / Vercel Edge'
        elif 'Database Architecture' in key:
            row.cells[1].text = 'Hybrid: Local Drift SQLite 3.45+ (Client) + MongoDB Atlas M0 (Cloud Persistence)'
        elif 'Document Release State' in key:
            row.cells[1].text = 'Version 2.0.0 (Release Ready Prototype 1 Showcase)'

    # 2. Clean Paragraphs across document
    for p in doc.paragraphs:
        t = p.text
        if 'academic project supervisors, external evaluators' in t:
            p.text = t.replace('academic project supervisors, external evaluators', 'academic evaluators, system architects')
        elif 'project supervisor' in t.lower():
            p.text = t.replace('project supervisor', 'evaluator').replace('Project Supervisor', 'Evaluation Jury')

    # 3. Clean Table Cells
    for tbl in doc.tables:
        for row in tbl.rows:
            for cell in row.cells:
                if 'campus supervisor demos' in cell.text:
                    cell.text = cell.text.replace('campus supervisor demos', 'campus academic showcases and live demonstrations')
                elif 'Sir Umar Hayat' in cell.text:
                    cell.text = cell.text.replace('Sir Umar Hayat', 'Department of Software Engineering, PTUT Lahore')

    doc.save(dst_path)
    print(f'Successfully updated and cleaned SRS.docx at {dst_path}')

if __name__ == '__main__':
    update_srs()
