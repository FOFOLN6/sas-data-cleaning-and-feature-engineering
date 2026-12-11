# Derived Variables and Dummy Coding in SAS

Raw categorical data (codes like `M`/`F`, product codes like `216`, dates) is easy for people to read but hard for reports and models to use. This program shows seven ways to turn it into useful variables.

| # | Technique | Example |
|---|---|---|
| 1 | **Formats** show readable labels without changing the stored data | `1` displays as `MALE` |
| 2 | **PUT / INPUT** convert between numeric and character | numeric `1` ↔ text `"1"` |
| 3 | **SUBSTR** extracts parts of hierarchical codes | product `216` → main group `2`, subgroup `16` |
| 4 | **Date functions** split a date into parts | `10/21/2024` → day 21, month 10, year 2024 |
| 5 | **Data-driven flag** marks the most frequent group | `PROC FREQ` finds the top group and `CALL SYMPUTX` stores it in a macro variable, so the flag updates automatically when the data changes |
| 6 | **IN= indicators** show whether a customer appears in another table | `HasCallCenterRecord`, `HasWebUsage` = 1 or 0 |
| 7 | **Dummy coding** for modelling | `Sex_Male` = 1/0, then used in a regression: Weight = Height + Age + Sex_Male |

## Files

- `derived_variables_and_dummy_coding.sas` – the full program

## Run It

No setup needed: all data is created inside the program or comes from the built-in `SASHELP.CLASS` dataset. Open the file in SAS Studio and run it.
