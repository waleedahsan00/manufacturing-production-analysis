# Manufacturing Production Analysis

Analysis of one year (2025) of production, downtime, quality and wastage data
for four metallizer machines across three shifts. The data is synthetic.

## Business questions
- Which machines and shifts fall short of target?
- What causes the most downtime?
- How does wastage change by month and machine?

## Key findings
- **K5000-C needs attention:** 70,527 downtime minutes, about 74% more than
  the average of the other three machines, and the highest wastage (4.40%).
- **Web breaks** are the top downtime reason (about 880 hours).
- **Shift B** has the lowest target achievement (82.6%; Shift C: 88.4%).
- **Wastage rose in January and August** (about 4.7% vs 3.6% in other months).
- Overall output was about 85.9% of target.

## Recommendations
1. Inspect K5000-C first.
2. Investigate the causes of web breaks.
3. Review what was different in January and August, and on Shift B.

## Dashboard
![Dashboard](images/dashboard.png)

## Tools
MySQL, Power BI

## Files
- `data/`: five CSV files (machines, shifts, production, downtime, quality)
- `queries.sql`: 12 analysis queries
- `dashboard.pbix`: Power BI report
