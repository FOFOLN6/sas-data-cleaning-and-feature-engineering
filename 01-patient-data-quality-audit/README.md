# Patient Data Quality Audit

A SAS program that audits a raw clinical-visit file, reports every error, and produces a clean dataset ready for analysis.

## The Data

`patients.txt` is a fixed-width text file with 31 patient visits:

| Column | Position | Meaning | Valid values |
|---|---|---|---|
| Patno | 1–3 | Patient number | 3 digits, no duplicates |
| Gender | 4 | Gender | M or F |
| Visit | 5–14 | Visit date | a real date (MM/DD/YYYY) |
| HR | 15–17 | Heart rate | 40–100 |
| SBP | 18–20 | Systolic blood pressure | 80–200 |
| DBP | 21–23 | Diastolic blood pressure | 60–120 |
| Dx | 24–26 | Diagnosis code | numeric |
| AE | 27 | Adverse event | 0 or 1 |

## What the Audit Found

**25 of the 31 records (81%) have at least one problem.**

| Variable | Problems found |
|---|---|
| Patno | 1 missing, 1 non-numeric (`XX5`), 3 patient numbers repeated (`002`, `003`, `006`), 1 exact duplicate row |
| Gender | 1 missing; invalid values `X`, `2` and lower-case `f` (twice) |
| Visit | 2 missing; 6 impossible or badly formatted dates (`08/32/1998`, `13/13/1998`, `15/12/1999`, `99/99/9999`, `NOTAVAIL`, two-digit year `10/12/98`) |
| HR | 3 missing; 7 out of range (as low as 10, as high as 900) |
| SBP | 4 missing; 6 out of range (20 to 400) |
| DBP | 3 missing; 4 out of range (8 to 200) |
| Dx | 8 missing; 2 non-numeric (`X`) |
| AE | 1 missing; 1 invalid (`A`) |

## Approach

1. **Read** the fixed-width file with column positions and informats (`INFILE` / `INPUT`).
2. **Frequency check:** `PROC FREQ` shows every distinct code, so unexpected values stand out.
3. **Format check:** user-defined formats label each value as Valid, Missing or Error.
4. **Exception report:** a `DATA _NULL_` step prints one line per problem, so each error can be traced to a patient.
5. **Range checks** for heart rate and blood pressure.
6. **Duplicate check:** `PROC SORT` with `NODUPRECS` (exact copies) and `NODUPKEY` (repeated patient numbers).
7. **Missing-value summary** for every variable at once using `_ALL_` and formats.
8. **Clean:** convert text to upper case (`f` → `F`), set invalid codes and out-of-range readings to missing, drop rows without a valid patient number, and remove exact duplicates.

## Files

- `patient_data_quality_audit.sas` – the full audit and cleaning program
- `patients.txt` – raw data

## Run It

Set `%let path = ...` at the top of the program to the folder containing `patients.txt`, then run it in SAS Studio.
