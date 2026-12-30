# Contract Pipeline Analytics

**Where are contract requests getting stuck, and who are they waiting on?**

At the end of 2026 there were 152 open requests, 69 more than a year earlier. The team closed more work than the year before, but requests came in faster.

[**See the Live Report**](https://jayveemarcelo.com/work/contract-pipeline) on my site, along with how I built it.

![The Workload Overview page. 152 requests were open at the end of 2026, 69 more than a year earlier. 938 arrived and 816 were completed.](images/overview.webp)

The data is generated. No real company, supplier, or person is behind the numbers.

## What the Report Shows

- **More came in than went out.** 938 requests arrived in 2026 and 816 were completed. Another 52 were canceled.
- **Security reviews take a bigger share of the time.** They rose 6 points to 15%, while time with suppliers fell 4 points to 36%.
- **Fewer were signed by the date the business needed.** 59%, down 13 points.

![The Time by Step page. Security and Privacy slowed the most, from 7 to 12 days for a typical request.](images/time-by-step.webp)

## What's Here

| Folder | What It Holds |
|---|---|
| `report/` | The Power BI project: nine pages, the data model, and every measure, saved as text files |
| `data/` | The CSV files behind the report, and the results of the checks |
| `sql/` | The same numbers worked out a second time in SQL |
| `dax/` | The three calculations worth reading first |

## The Data Model

Four tables hold what happened. Request Details and Contract Manager filter all four, so a filter means the same thing on every page.

| Table | One Row Is | Rows |
|---|---|---:|
| Request | A contract request, with its dates and value | 2,043 |
| Step | One step a request went through | 13,188 |
| RFP | One bidding event | 303 |
| Comment | One update left on a request | 6,625 |

Step List adds who each step waits on, and Calendar filters requests by the date they arrived.

## The Calculation Behind the Headline

```dax
Open =
VAR _E = [Period end]
RETURN
    CALCULATE (
        COUNTROWS ( Request ),
        REMOVEFILTERS ( 'Calendar' ),
        KEEPFILTERS ( Request[Received date] <= _E ),
        KEEPFILTERS ( ISBLANK ( Request[Closed date] ) || Request[Closed date] > _E )
    )
```

A request is open on a date if it had arrived by then and hadn't closed yet. Counting it this way gives the backlog on any day, without saving a copy of the list every night.

The report also has a **View As** picker that shows what a leader or one contract manager would see. It isn't security. A public report has no sign-in, so it can't tell who is looking. Where people do sign in, that job belongs to row-level security.

## How It Was Checked

I worked the numbers out again in SQL, and they match the report.

| Check | Expected | Actual |
|---|---:|---:|
| Backlog a year earlier, plus received, minus closed | 152 | 152 |
| Days in each step against total days to sign | 88,737 | 88,737 |
| Open, assigned requests with one step in progress | 147 | 147 |
| Request count before and after joining the details | 2,043 | 2,043 |

## Try It

**The report:** download this repository, extract it, and open `report/Contract Pipeline Analytics.pbip` in Power BI Desktop on Windows. Select Refresh once. The data is stored in the model, so there is nothing to connect.

**The SQL checks:**

```
pip install duckdb
python data/run.py
```

## Limitations

- It shows a method. It says nothing about a real company's contracts.
- 2026 runs through December 28 and is compared with the same days in 2025.
- Past needed date compares a request with the date the business asked for. It isn't a service target.
- The Backlog page is arithmetic from the last six full months. It isn't a forecast.

## Rights

© 2026 Jayvee Marcelo. All rights reserved. You're welcome to download the files and look through them. Please ask me before you reuse or republish them.
