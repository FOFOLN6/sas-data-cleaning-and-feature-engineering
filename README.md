# SAS Data Analytics

Data cleaning and feature engineering projects in SAS: the steps that turn raw, messy records into data you can trust and model.

| # | Project | What it does | Key SAS techniques |
|---|---|---|---|
| 01 | [Patient Data Quality Audit](01-patient-data-quality-audit/) | Audits a raw clinical-visit file, finds errors in **25 of 31 records**, and produces a clean dataset | INFILE/INPUT, PROC FREQ, user-defined formats, DATA _NULL_ exception reports, range checks, PROC SORT NODUPKEY / NODUPRECS, arrays |
| 02 | [Derived Variables and Dummy Coding](02-derived-variables-and-dummy-coding/) | Turns categorical codes and dates into model-ready variables, then uses a dummy variable in a regression | PROC FORMAT, PUT/INPUT, SUBSTR, date functions, macro variables (CALL SYMPUTX), MERGE with IN=, PROC REG |

## Why it matters

Analysis is only as good as its data. These projects cover the work that comes before any chart or model:
- **Finding errors:** invalid codes, impossible dates, out-of-range measurements, duplicates and missing values
- **Fixing them with clear rules** and keeping a record of what was found
- **Creating new variables** that reports and statistical models can use

## How to Run

1. Open [SAS OnDemand for Academics](https://welcome.oda.sas.com/) (free) and go to SAS Studio.
2. Upload the project folder.
3. In each `.sas` file, set `%let path = ...` to your folder (project 01 only; project 02 creates its own data).
4. Run the program.

## Tools

SAS 9.4 / SAS Studio · Base SAS · SAS/STAT

## Author

**Liora Lin**
[LinkedIn](https://www.linkedin.com/in/fangfang99) · [GitHub](https://github.com/FOFOLN6)
