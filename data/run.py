"""Loads the CSVs, runs sql/ in DuckDB, checks the results and writes data/results.json.
Run: pip install duckdb && python data/run.py
"""
import json, pathlib, duckdb
ROOT = pathlib.Path(__file__).parent.parent
db = duckdb.connect()
MONEY = ["Contract value"]
for f in sorted((ROOT / "data").glob("*.csv")):
    head = f.open().readline().strip().split(",")
    fix = ", ".join(f'"{c}"::DECIMAL(14,2) AS "{c}"' for c in head if c in MONEY)
    db.execute(f"CREATE TABLE {f.stem.lower().replace(' ', '_')} AS SELECT * {f'REPLACE ({fix})' if fix else ''} FROM read_csv('{f}', sample_size=-1)")
sql = lambda n: (ROOT / "sql" / n).read_text()
db.execute(sql("01_model.sql"))
one = lambda s: float(db.execute(s).fetchone()[0] or 0)
def rows(name):
    c = db.execute(sql(name)); cols = [d[0] for d in c.description]
    return [{k: v if isinstance(v, (str, int)) or v is None else round(float(v), 4) for k, v in zip(cols, r)} for r in c.fetchall()]
backlog, steps, sign = rows("02_backlog.sql"), rows("03_time_by_step.sql"), rows("04_time_to_sign.sql")
before, now = backlog
checks = [
  ["Backlog a year earlier, plus received, minus completed and canceled, equals the backlog now", now["open_requests"], one("""SELECT COUNT(*) FILTER (received <= a.last_day AND (closed IS NULL OR closed > a.last_day))
     + COUNT(*) FILTER (received > a.last_day) - COUNT(*) FILTER (closed > a.last_day) FROM pipeline, (SELECT last_day FROM period WHERE year = 2025) a""")],
  ["Step days on completed requests equal their days to sign", one("SELECT SUM(cycle_days) FROM pipeline WHERE status = 'Completed'"), one("""SELECT SUM("Days") FROM step JOIN pipeline ON request_key = "RequestKey" WHERE status = 'Completed'""")],
  ["Every open, assigned request has one step in progress", one("SELECT COUNT(*) FROM pipeline WHERE status = 'Open'"), one("""SELECT COUNT(*) FROM step JOIN pipeline ON request_key = "RequestKey" WHERE status = 'Open' AND "Finished" IS NULL""")],
  ["Shares of 2026 step time add up to 1", 1, round(sum(s["share_of_time"] for s in steps if s["year"] == 2026), 2)],
  ["Request count before and after joining the details", one("SELECT COUNT(*) FROM request"), one("SELECT COUNT(*) FROM pipeline")],
]
for n, a, b in checks: assert abs(a - b) < .005, (n, a, b)
res = {"backlog": backlog, "time_by_step": steps, "time_to_sign": sign, "checks": checks}
(ROOT / "data/results.json").write_text(json.dumps(res, indent=1)); print(json.dumps(res, indent=1))
