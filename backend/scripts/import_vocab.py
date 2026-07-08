#!/usr/bin/env python3
"""Import 人教版PEP小学初中英语词汇表.xlsx into PostgreSQL."""
import sys
from pathlib import Path

import openpyxl

GRADE_REALM = {
    "三年级": 2, "四年级": 2,
    "五年级": 3, "六年级": 3,
    "七年级": 4, "八年级": 4,
    "九年级": 5,
}

GRADE_DIFF = {
    "三年级": 1, "四年级": 1,
    "五年级": 2, "六年级": 2,
    "七年级": 3, "八年级": 3,
    "九年级": 4,
}

def get_realm(grade: str) -> int:
    for k, v in GRADE_REALM.items():
        if k in grade:
            return v
    return 2

def get_diff(grade: str) -> int:
    for k, v in GRADE_DIFF.items():
        if k in grade:
            return v
    return 1

def esc(val):
    if val is None:
        return "NULL"
    s = str(val).replace("'", "''")
    return f"'{s}'"

def main():
    xlsx_path = Path(__file__).resolve().parent.parent.parent / "人教版PEP小学初中英语词汇表.xlsx"
    wb = openpyxl.load_workbook(xlsx_path, read_only=True)
    ws = wb["总词汇表"]

    rows = list(ws.iter_rows(min_row=2, values_only=True))
    total = len(rows)
    print(f"Total rows: {total}", file=sys.stderr)

    sql_lines = [
        "BEGIN;",
        "INSERT INTO vocabulary (word, pos, phonetic, definition_cn, textbook_tags, realm_id, difficulty, created_at) VALUES"
    ]

    values = []
    count = 0
    for row in rows:
        if len(row) < 6:
            continue
        _, word, phonetic, pos, def_cn, grade = row
        if not word or not str(word).strip():
            continue
        word = str(word).strip()
        phonetic = str(phonetic).strip() if phonetic else ""
        pos = str(pos).strip() if pos else ""
        def_cn = str(def_cn).strip() if def_cn else ""
        grade = str(grade).strip() if grade else ""
        realm_id = get_realm(grade)
        diff = get_diff(grade)

        values.append(f"({esc(word)},{esc(pos)},{esc(phonetic)},{esc(def_cn)},{esc(grade)},{realm_id},{diff},NOW())")
        count += 1
        if count % 500 == 0:
            print(f"  {count}/{total}", file=sys.stderr)

    sql_lines.append(",\n".join(values))
    sql_lines.append(";")
    sql_lines.append("COMMIT;")

    out_path = Path(__file__).resolve().parent / "import_vocab.sql"
    out_path.write_text("\n".join(sql_lines), encoding="utf-8")
    wsl = "/mnt/d/AI_CODING/EnglishLearn/backend/scripts/import_vocab.sql"
    print(f"\nSQL file: {out_path}  ({count} rows)", file=sys.stderr)
    print(f"Run: wsl -d Ubuntu -e bash -c \"psql -h localhost -U dev -d english_cultivation -f '{wsl}'\"", file=sys.stderr)

if __name__ == "__main__":
    main()
