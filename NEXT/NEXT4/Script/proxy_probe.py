# proxy_probe.py — AS-1892: bulk-получение remote-определений (sp_helpobjectdef без параметров).
# Только SELECT/метаданные через ase_query (isql). Запуск:
#   python C:\AIS\AI\Prod\NEXT\NEXT4\Script\proxy_probe.py
import sys

sys.path.insert(0, r"C:\AIS\AI\Prod\NEXT\NEXT4\Script")
import ase_query as aq


def main():
    print("=== 1) sp_helpobjectdef (все определения golden) ===")
    aq.run_sql("exec sp_helpobjectdef", headers=True, show=7000)

    print("=== 2) sp_helpobjectdef (все определения mis) ===")
    aq.run_sql("exec mis..sp_helpobjectdef", headers=True, show=7000)
    return 0


if __name__ == "__main__":
    sys.exit(main())
