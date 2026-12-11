/******************************************************************************
  Patient Data Quality Audit
  ---------------------------------------------------------------------------
  Goal:   Find and fix errors in a raw clinical-visit file before analysis.
  Input:  patients.txt (fixed-width text, one row per patient visit)
  Output: CLEAN.PATIENTS        - raw data as read
          CLEAN.PATIENTS_CLEAN  - validated, de-duplicated data

  Validation rules
    Patno   3 digits, not missing, no duplicate visits
    Gender  M or F
    Visit   a real calendar date
    HR      heart rate 40-100
    SBP     systolic blood pressure 80-200
    DBP     diastolic blood pressure 60-120
    Dx      numeric diagnosis code
    AE      adverse event flag 0 or 1
******************************************************************************/

/* Change this to the folder that holds patients.txt */
%let path = /home/your_user_id/sas-data-analytics/01-patient-data-quality-audit;
libname clean "&path";


/*=============================================================================
  1. Read the raw file
=============================================================================*/
data clean.patients;
    infile "&path/patients.txt" truncover;
    input @1  Patno  $3.
          @4  Gender $1.
          @5  Visit  mmddyy10.
          @15 HR     3.
          @18 SBP    3.
          @21 DBP    3.
          @24 Dx     $3.
          @27 AE     $1.;
    label Patno  = "Patient Number"
          Gender = "Gender"
          Visit  = "Visit Date"
          HR     = "Heart Rate"
          SBP    = "Systolic Blood Pressure"
          DBP    = "Diastolic Blood Pressure"
          Dx     = "Diagnosis Code"
          AE     = "Adverse Event?";
    format Visit mmddyy10.;
run;

title "Raw patient data";
proc print data=clean.patients;
run;


/*=============================================================================
  2. Frequency check of categorical variables
     Any value other than the expected codes shows up as its own row.
=============================================================================*/
title "Frequencies of categorical variables (including missing)";
proc freq data=clean.patients;
    tables Gender Dx AE / nocum missing;
run;


/*=============================================================================
  3. Format-based check: label every value as Valid, Missing or Error
=============================================================================*/
proc format;
    value $gender_chk 'M', 'F' = 'Valid'
                      ' '      = 'Missing'
                      other    = 'Error';
    value $ae_chk     '0', '1' = 'Valid'
                      ' '      = 'Missing'
                      other    = 'Error';
run;

title "Gender and AE: valid vs invalid";
proc freq data=clean.patients;
    tables Gender AE / nocum missing;
    format Gender $gender_chk. AE $ae_chk.;
run;


/*=============================================================================
  4. Exception report: list every problem, patient by patient
=============================================================================*/
title "Exception report: invalid or missing values";
data _null_;
    set clean.patients;
    file print;

    /* Patient number */
    if missing(Patno) then put "Row " _n_ ": Patno is missing";
    else if notdigit(trim(Patno)) then put "Row " _n_ ": Patno " Patno "is not numeric";

    /* Character codes */
    if missing(Gender) then put Patno= "Gender is missing";
    else if Gender not in ('M', 'F') then put Patno= "invalid " Gender=;

    if missing(Dx) then put Patno= "Dx is missing";
    else if notdigit(trim(Dx)) then put Patno= "invalid " Dx=;

    if missing(AE) then put Patno= "AE is missing";
    else if AE not in ('0', '1') then put Patno= "invalid " AE=;

    /* Date (invalid dates such as 13/13/1998 are read as missing) */
    if missing(Visit) then put Patno= "Visit date is missing or invalid";

    /* Numeric ranges */
    if missing(HR) then put Patno= "HR is missing";
    else if not (40 <= HR <= 100) then put Patno= "HR out of range " HR=;

    if missing(SBP) then put Patno= "SBP is missing";
    else if not (80 <= SBP <= 200) then put Patno= "SBP out of range " SBP=;

    if missing(DBP) then put Patno= "DBP is missing";
    else if not (60 <= DBP <= 120) then put Patno= "DBP out of range " DBP=;
run;


/*=============================================================================
  5. Duplicate check
=============================================================================*/
/* Rows that are exact copies of another row */
proc sort data=clean.patients out=work.sorted noduprecs dupout=work.exact_duplicates;
    by _all_;
run;

/* Patient numbers that appear more than once */
proc sort data=clean.patients out=work.one_per_patient nodupkey dupout=work.repeated_patno;
    by Patno;
run;

title "Exact duplicate rows";
proc print data=work.exact_duplicates;
run;

title "Patient numbers that appear more than once";
proc print data=work.repeated_patno;
run;


/*=============================================================================
  6. Missing-value count for every variable
=============================================================================*/
proc format;
    value $miss ' ' = 'Missing' other = 'Present';
    value  miss  .  = 'Missing' other = 'Present';
run;

title "Missing vs present values, all variables";
proc freq data=clean.patients;
    tables _all_ / nocum missing;
    format _character_ $miss. _numeric_ miss.;
run;


/*=============================================================================
  7. Clean the data
     - standardize text to upper case (fixes 'f' -> 'F')
     - set invalid codes and out-of-range readings to missing
     - drop rows with no valid patient number
     - remove exact duplicate rows
=============================================================================*/
data work.patients_fixed;
    set clean.patients;

    array chars[*] _character_;
    do i = 1 to dim(chars);
        chars[i] = upcase(chars[i]);
    end;
    drop i;

    if missing(Patno) or notdigit(trim(Patno)) then delete;

    if Gender not in ('M', 'F') then call missing(Gender);
    if AE     not in ('0', '1') then call missing(AE);
    if notdigit(trim(Dx))       then call missing(Dx);

    if not missing(HR)  and not (40 <= HR  <= 100) then call missing(HR);
    if not missing(SBP) and not (80 <= SBP <= 200) then call missing(SBP);
    if not missing(DBP) and not (60 <= DBP <= 120) then call missing(DBP);
run;

proc sort data=work.patients_fixed out=clean.patients_clean noduprecs;
    by Patno Visit;
run;

title "Clean patient data";
proc print data=clean.patients_clean;
run;

title "Check: frequencies after cleaning";
proc freq data=clean.patients_clean;
    tables Gender Dx AE / nocum missing;
run;

title;
