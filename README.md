# MavenFlix Subscription Analysis (SQL)

Subscription records for MavenFlix, a fictitious streaming platform, September 2022 to 8th September 2023. Source: Maven Analytics data playground (public domain).

## Key findings
Paid subscriptions only (133 unpaid records excluded).

- Active subscriptions grew from 182 (end of September 2022) to 1,043 (end of August 2023)
- 29.1% of eligible customers kept a subscription for 5 months or more (16.8% of all paying customers)
- Highest monthly retention: July 2023 (82.0%)
- Lowest monthly retention: October 2022 (69.8%)

## Run it (SQLite)
    sqlite3 mavenflix.db ".read load.sql"
    sqlite3 -header -column mavenflix.db ".read analysis.sql"
