Enhancements & safe scripts

Files added

- advanced_sql/1_manipulate_tables_safe.sql — A non-destructive, transactional example that:
  - Creates `job_applied` only if it doesn't exist.
  - Uses a PRIMARY KEY on `job_id` and an UPSERT (Postgres `ON CONFLICT`) so the script is idempotent.
  - Includes quick validation SELECT statements.

Why this change

The original `advanced_sql/1_manipulate_tables.sql` creates, modifies, and ends by dropping the `job_applied`
table; that makes it destructive when the goal is learning or testing. The safe script preserves data and is
safe to re-run.

How to run (example commands for PowerShell on Windows)

1) Postgres (psql)

Set your environment or provide credentials interactively. Example (PowerShell):

$env:PGPASSWORD = "<your_password>"
psql -h localhost -U <username> -d <database> -f "c:\Users\singh\Documents\CODE\SQL_Project_Data_Job_Analysis\advanced_sql\1_manipulate_tables_safe.sql"

Notes:
- Replace <username>, <database>, and <your_password> with your values.
- You can omit setting PGPASSWORD and enter the password when prompted.

2) SQLite (quick local test)

SQLite syntax differs (BOOLEAN -> INTEGER and upsert syntax varies). To quickly test, create a small compatible
version of the script or use an interactive session. Example run (if the file is adapted for SQLite):

sqlite3 mytest.db < .\advanced_sql\1_manipulate_tables_safe.sql

Dialect notes & adaptations

- Booleans: Some engines (SQLite) don't have a native BOOLEAN type. Use INTEGER 0/1 or map TRUE/FALSE when
  reading results.
- Upsert:
  - Postgres: ON CONFLICT (pk) DO UPDATE ... (used in the safe script)
  - SQLite (>=3.24.0): supports ON CONFLICT ... DO UPDATE
  - MySQL: use INSERT ... ON DUPLICATE KEY UPDATE
- ALTER TABLE behaviors differ between engines. The safe script avoids complex ALTERs and DROPs.

Next steps (suggested)

- Add a short unit test script that runs the SQL against a disposable test database and verifies row counts.
- Add CI step to run the lightweight SQL against e.g. SQLite for syntax checks.
- If you'd like, I can produce a SQLite-adapted version of the script or a small Node/Python runner that
  executes the SQL and runs the validation queries programmatically.
