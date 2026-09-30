# run_alter_om_status_override.py — AS-1892-N4-7 Э9:
# добавить om_status_override в AS_1892_DescribeAIS_ObjManual.
# Использование: python run_alter_om_status_override.py [server] [db]
# (по умолчанию dev_golden / golden). Идемпотентно: IF COL_LENGTH(...) IS NULL -> ALTER.
import sys

sys.path.insert(0, r"C:\AIS\AI\Prod\NEXT\NEXT4\Script")
import ase_query as aq

SQL = """IF COL_LENGTH('AS_1892_DescribeAIS_ObjManual','om_status_override') IS NULL
    EXEC('ALTER TABLE AS_1892_DescribeAIS_ObjManual ADD om_status_override varchar(30) NULL')"""


def main():
    server = sys.argv[1] if len(sys.argv) > 1 else "dev_golden"
    db = sys.argv[2] if len(sys.argv) > 2 else "golden"
    out = aq.run_sql(SQL, server=server, db=db)
    if "Msg " in out:
        print("ОШИБКА ALTER:\n" + out)
        return 1
    chk = aq.run_sql(
        "select count(*) from syscolumns where id = object_id('AS_1892_DescribeAIS_ObjManual') "
        "and name = 'om_status_override'",
        server=server, db=db)
    first = ""
    for line in chk.splitlines():
        line = line.strip()
        if line and not line.startswith("(") and "row affected" not in line:
            first = line
            break
    print(f"Проверка на {server}/{db} (ожидается 1 = колонка есть):", first or "нет данных")
    return 0 if first.strip() == "1" else 1


if __name__ == "__main__":
    sys.exit(main())