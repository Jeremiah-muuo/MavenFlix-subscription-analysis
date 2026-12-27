-- Load the CSV into SQLite: sqlite3 mavenflix.db ".read load.sql"
DROP TABLE IF EXISTS raw;
.import --csv data/subscriptions.csv raw
