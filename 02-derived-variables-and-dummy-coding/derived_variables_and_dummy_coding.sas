/******************************************************************************
  Derived Variables and Dummy Coding in SAS
  ---------------------------------------------------------------------------
  Turning raw categorical data into variables that reports and statistical
  models can use:
    1. Formats: show readable labels without changing stored codes
    2. Converting between character and numeric (PUT / INPUT)
    3. Extracting parts of hierarchical product codes (SUBSTR)
    4. Splitting dates into day, month and year
    5. A data-driven flag for the most frequent group
    6. Indicators for whether a customer appears in another table (IN=)
    7. Dummy coding, then using the dummy in a regression
  All data is created inside this program or comes from SASHELP,
  so it runs as is.
******************************************************************************/


/*=============================================================================
  1. Formats: map codes to labels
=============================================================================*/
proc format;
    value  gender_n  1 = 'MALE'   0 = 'FEMALE';
    value $gender_c 'M' = 'MALE' 'F' = 'FEMALE';
    value $gender01 'M' = '0'    'F' = '1';
run;

data gender_example;
    input Gender Gender2 $;
    datalines;
1 M
1 M
0 F
0 F
1 M
;
run;

title "Stored codes displayed with formats";
proc print data=gender_example;
    format Gender gender_n. Gender2 $gender_c.;
run;


/*=============================================================================
  2. Convert between numeric and character
     PUT   : numeric -> character
     INPUT : character -> numeric
=============================================================================*/
data gender_converted;
    set gender_example;
    gender_char = put(Gender, 1.);
    gender_num  = input(gender_char, 1.);
run;

title "PUT and INPUT conversions";
proc print data=gender_converted;
run;

proc contents data=gender_converted varnum;
run;


/*=============================================================================
  Sample patient visits used in sections 2b and 4
=============================================================================*/
data patients;
    input id gender $ visit : mmddyy10.;
    format visit mmddyy10.;
    datalines;
1 M 10/21/2024
2 F 03/15/2025
3 F 07/02/2024
4 M 11/30/2025
5 F 01/08/2026
6 M 05/19/2025
;
run;

title "Gender shown as 0 (male) / 1 (female)";
proc print data=patients;
    format gender $gender01.;
run;


/*=============================================================================
  3. Hierarchical codes
     Product code: 1st digit = main group, 2nd-3rd digits = subgroup
=============================================================================*/
data codes;
    input ProductCode $3.;
    ProductMainGroup = substr(ProductCode, 1, 1);
    ProductSubgroup  = substr(ProductCode, 2, 2);
    datalines;
216
305
404
233
105
311
290
;
run;

title "Main group and subgroup extracted from product codes";
proc print data=codes;
run;


/*=============================================================================
  4. Date parts
=============================================================================*/
data patient_dates;
    set patients;
    visit_day   = day(visit);
    visit_month = month(visit);
    visit_year  = year(visit);
run;

title "Visit date split into day, month and year";
proc print data=patient_dates;
run;


/*=============================================================================
  5. Flag the most frequent group
     The top group is found from the data, not typed in by hand,
     so the flag stays correct if the data changes.
=============================================================================*/
proc freq data=codes order=freq noprint;
    tables ProductMainGroup / out=group_freq;
run;

data _null_;
    set group_freq(obs=1);
    call symputx('top_group', ProductMainGroup);
run;

%put NOTE: Most frequent product main group is &top_group;

data codes_flagged;
    set codes;
    MostFrequentGroup = (ProductMainGroup = "&top_group");
run;

title "Flag for the most frequent main group (&top_group)";
proc print data=codes_flagged;
run;


/*=============================================================================
  6. IN= indicators: does each customer appear in other tables?
=============================================================================*/
data customer_base;
    input CustomerID Region $;
    datalines;
101 East
102 West
103 East
104 North
105 West
;
run;

data call_center;
    input CustomerID Calls;
    datalines;
102 3
104 1
;
run;

data web_usage;
    input CustomerID Visits;
    datalines;
101 12
102 5
105 8
;
run;

proc sort data=customer_base; by CustomerID; run;
proc sort data=call_center;   by CustomerID; run;
proc sort data=web_usage;     by CustomerID; run;

data customer;
    merge customer_base (in=in_base)
          call_center   (in=in_call)
          web_usage     (in=in_web);
    by CustomerID;
    if in_base;                       /* keep customers from the base table only */
    HasCallCenterRecord = in_call;    /* 1 if the customer called, else 0 */
    HasWebUsage         = in_web;     /* 1 if the customer used the website */
run;

title "Customer table with channel indicators";
proc print data=customer;
run;


/*=============================================================================
  7. Dummy coding and using it in a model
     Regression cannot use 'M'/'F' directly, so create a 0/1 dummy.
=============================================================================*/
data class_dummy;
    set sashelp.class;
    Sex_Male = (Sex = 'M');           /* 1 = male, 0 = female */
run;

title "SASHELP.CLASS with a dummy variable for sex";
proc print data=class_dummy;
run;

title "Weight = Height + Age + Sex_Male";
proc reg data=class_dummy;
    model Weight = Height Age Sex_Male;
run;
quit;

title;
