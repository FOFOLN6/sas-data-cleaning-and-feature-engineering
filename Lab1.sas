/*******************************************************************************/
/* Lab 1:

Objectives:
1. Load Data into SAS Enviroments 
2. Use PROC FREQ to Detect Character Variable Errors 
3. Basic methods for checking the validity of character data 
4. Use a DATA Step to Detect Character Data Errors 
5. Use Formats to Check for Invalid Values 
6. Counting missing values for all character variables

/***********************************************************************************/
/***********************************************************************************/ 
	* Task 1 : Reading the Patients.txt File;

/***********************************************************************************/
LIBNAME clean "/home/u64513219/BAN110/Week4";

DATA CLEAN.Out_Patients;
	INFILE "/home/u64513219/BAN110/Week4/Patients.txt";
	INPUT @1 PATNO    $3.
         @4 GENDER   $1.
         @5 VISIT MMDDYY10.
         @15 HR 3.
         @18 SBP 3.
         @21 DBP 3.
         @24 DX       $3.
         @27 AE       $1.;
	LABEL PATNO="Patient Number" GENDER="Gender" VISIT="Visit Date" 
		HR="Heart Rate" SBP="Systolic Blood Pressure" DBP="Diastolic Blood Pressure" 
		DX="Diagnosis Code" AE="Adverse Event?";
	FORMAT VISIT MMDDYY10.;
RUN;

proc sort data=CLEAN.PATIENTS;
	by Patno Visit;
run;

proc print data=CLEAN.OUT_PATIENTS;
	/*id Patno;*/
run;

/*********************************************************************************/
/*  Using PROC FREQ to Detect Character Variable Errors */
/* Task 2: Computing Frequencies Using PROC FREQ */
/*********************************************************************************/
data Check_Char;
	set Clean.Patients(keep=Patno Gender);
run;

title "Frequencies for Gender";

proc freq data=Check_Char;
	tables Gender;
run;


proc freq data=Clean.OUT_patients;
	tables AE;
run;



/************************************************************************************/
/************************************************************************************/
/* Q1. Activity  */
/* Reuse Task 2 Code (use PROC FREQ) to Detect Character Errors 
in variables Dx and AE */


/**********************************************************************/

proc freq data=Clean.OUT_patients;
	tables AE DX;
run;



/************************************************************************************/
/************************************************************************************/
/* Changing the Case of All Character Variables in a Data Set */
/* Task 3: Programming Technique to Perform an Operation on All Character Variables 
in a Data Set */
/************************************************************************************/
data Clean.Patients_Caps;
	set Clean.Patients;
	
	array Chars[*] _character_;
	do i=1 to dim(Chars);
		Chars[i]=upcase(Chars[i]);
	end;
	drop i;
	
	
run;

proc print data = clean.patients_caps;
where gender = 'F';
RUN;



/**********************************************************************************/
/**********************************************************************************/
/* Q2. Short answer question */
/* How many variables there are in the array Char[*]? 
/* List the names of the variables in the array Char[*]? */

/* Answer: There are 4 variables in the array Chars[*]: 
	PATNO, GENDER, DX, AE*/


/**********************************************************************************/



title "Listing the First 10 Observations in Data Set Patients_Caps";

proc print data=clean.Patients_Caps(obs=10) noobs;
run;


/************************************************************************************/
/************************************************************************************/
/*  Using a DATA Step to Detect Character Data Errors */
/* Task 4: Using a DATA NULL Step to Detect Invalid Character Data */
/********************************************************************************/
title "Listing of invalid patient numbers and data values";

data _null_;
	set clean.patients;
	file print;
	*check patno;

	if missing(patno) then
		put "patno missing obs" _n_;

	if notdigit(Patno) then
		put patno="is not digit" _n_;
	* check gender;

	if missing(gender) then
		put patno="is missing";
	else if gender not in ('M', 'F') then
		put patno="has an invalid gender value: " gender=;
	*check Dx;

	if missing(Dx) then
		put patno="has a missing value for Dx";

	if notdigit(trim(Dx)) and not missing(Dx) then
		put Patno="has invalid Dx value" Dx=;
	*check AE;

	if missing(AE) then
		put patno="has a missing value for AE";

	if AE not in ('0', '1') then
		put Patno="has invalid AE value" AE=;
run;

/***********************************************************************************/
/***********************************************************************************/
/* Q2. Short answer question */
/* Given the invalid values for Gender, specifically PATNO=003 has an invalid gender 
value:GENDER=X, What do you suggest using to identify this error? How you can fix the 
error? Write your code to identify? */
/*************************************************************************************/
/* Answer: I suggest using PROC FREQ to identify this error, because the frequency 
   table will show X as an unexpected value for Gender.
   Code to identify the error:*/
 
 proc freq data=Clean.OUT_patients;
   tables Gender;
run;
/*******************************************************************************/
/* Q3. Short answer question */
/* Given the following invalid value for gender: PATNO=010 has an invalid gender 
value:GENDER=f,What do you suggest to identify this error? How you can fix the error?
Write your code to identify the error */
/**************************************************************************/
/*Answer: I suggest using PROC FREQ to identify this error, because SAS is 
   case-sensitive, so 'f' and 'F' are treated as different values and 'f' will 
   appear as a separate entry in the frequency table.
   Code to identify the error: */;
   proc freq data=Clean.OUT_patients;
   tables Gender;
run;




/************************************************************************/
/************************************************************************/
/* Using PROC PRINT with a WHERE Statement to Identify Data Errors */
/* Task 5: Using PROC PRINT with a WHERE Statement to Check for Data Errors */
/****************************************************************************/
title "Using PROC Print to Identify Data Errors";

proc print data=Clean.patients;
	id Patno;
	var Gender;
	var AE;
	where notdigit(Patno) or gender not in ('M', 'F') or AE not in ('0', '1');
run;

/*****************************************************************************/
/*****************************************************************************/
/* Using Formats to Check for Invalid Values */
/* Task 6: Using a User-Defined Format to Check for Invalid Values of Gender */
/*****************************************************************************/
title "Listing Invalid Values of Gender";
* define a gender format;

proc format;
	value $gender_check 'M', 'F'='valid'
						    ' '=' missing' 
						   other='Error';
run;

* use proc freq to compute frequencies on the formatted values;

proc freq data=Clean.patients;
	tables Gender / nocum nopercent missing;
	format Gender $gender_check.;
run;

/********************************************************************************/
/********************************************************************************/
/* Task 7: Using a User-Defined Format to Identify Invalid Values */
*Using formats to identify data errors;

/********************************************************************************/
title "Listing Invalid Values of Gender";

proc format;
	value $Gender_Check 'M', 'F'='Valid' ' '='Missing' other='Error';
run;

data _null_;
	set clean.patients (keep=patno Gender);
	file print;

	if put(Gender, $gender_check.)='Missing' then
		put " Missing value for Gender for patient" Patno;
	else if put(Gender, $gender_check.)='Error' then
		put "missing value of gender=" Gender "for patient" patno;
run;

/*******************************************************************************/
/* Counting missing values for all character variables */
/* Task 7: Counting Missing Values for Character Variables __ */
title "Checking Missing Character Values";

Proc format;
	value $count_missing ' '='missing' other='Nonmissing';
run;

proc freq data=Clean.patients;
	tables _character_ / nocum missing;
	format _character_  $count_missing.;
run;

/*****************************************************************************/
/*****************************************************************************/
/* Q4. Text completion question */
/* A missing value for a categorical variable is represented with ___ */

/* Answer: A missing value for a categorical variable is represented with 
   a blank space (' ') */

/*****************************************************************************/
/*****************************************************************************/
/*****************************************************************************/
/*****************************************************************************/
/* Conclusions */
/* Most of the techniques for checking the validity of character data are
straightforward.For variables with only a few possible valid values (such as 
Gender or Race), PROC FREQ can determine if there are invalid values in the data set.
You can use a DATA NULL program to identify which subjects have invalid values.
In some cases, PROC PRINT followed by a WHERE statement can identify errors. 
Another way to identify invalid character data is to create a user-defined format*/
specifying what values are valid, invalid, or missing.
/********************************************************************************/
/********************************************************************************/
/********************************************************************************/