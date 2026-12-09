# Late, Early, or Not at All

**577,262 flights, one month, and the numbers that fool travelers**

A data story about U.S. domestic flight delays and cancellations in June 2023, built with SQL on a MySQL database in AWS and published as a Quarto website.

**Live site:** https://nm1237.github.io/DSAN6300_project/

## What's inside

| Path | Contents |
|---|---|
| `index.qmd` | The story page: delays, the calendar effect, "worst airport" rankings, and cancellations |
| `methods.qmd` | Methods & SQL: data pipeline, star schema, data-quality fixes, every query with row counts |
| `data/` | The submitted `.sql` file and query results (`q1`–`q7` CSVs), plus supplementary queries and results (`s1`–`s4`) |
| `images/` | Banner photo and pipeline diagram |
| `_quarto.yml`, `styles.css`, `_credits.md` | Site settings, styling, and the shared credits block |

## Pipeline

`al_perf.csv` → EC2 (`scp`) → MySQL on AWS RDS (`mysqlimport`) → star schema with one fact table and six dimension tables → SQL in MySQL Workbench → CSV results → Quarto + Python (Plotly) charts → GitHub Pages

## Data

U.S. Department of Transportation, Bureau of Transportation Statistics: *Reporting Carrier On-Time Performance (1987–present)*, June 2023.

## Course

DSAN 6300 Database Systems and SQL, Georgetown University · Noelle Martell

## Build locally

```bash
quarto render
```

Requires Quarto and Python with `pandas` and `plotly`.

Banner photo: Joe Ravi, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), cropped.
