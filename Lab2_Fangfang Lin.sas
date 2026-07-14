********************************************************************************************************************************/
Lab 2:

Objectives:

1.Investigate the methods that can be used to create derived variables from categorical variables.

2. Learn how to formats and convert between interval and categorical variables.

3. Create a derived variables.

4. Use Dummy coding of categorical variables, where we will show how categorical information can be used in analysis

/********************************************************************************************************************************/


/********************************************************************************************************************************/
* Task 1 : SAS Formats;
/* SAS formats are an advantageous way to assign a category name depending on the category code.  */
/* They are efficient for storage considerations and allow easy maintenance of category names. */
/********************************************************************************************************************************/

LIBNAME clean "/home/u64513219/BAN110/Lab2";
proc format;
    value gender 1= 'MALE'
                0= 'FEMALE'; 
    value $gender_c M='MALE'
                    F='FEMALE'; 
                    
run; 

DATA gender_example;
 INPUT Gender Gender2 $;
 DATALINES;
 1  M
 1  M
 0  F
 0  F
 1  M
 ;
RUN;

proc print data=gender_example;
    FORMAT Gender gender. Gender2 $gender_c.; 
run;

/*********************************************************************************/
/*17.2.3 Converting between Character and Numeric Formats
For some data management tasks it is necessary to convert the format of a variable from 
character to numeric or vice versa. It is advisable to explicitly convert them by 
using the functions INPUT or PUT.

The conversion from __character to numeric__ in our preceding gender example is done with
 the following statement:

NEW_VAR = INPUT(VAR, 2.);

The conversion from __numeric to character__ in our preceding gender example is done with
 the following statement:

NEW_VAR = PUT(VAR, 2.);*/

/*********************************************************************************/

data gender_example_new; 
    set gender_example; 
    gender_char=put(gender, 3.);
    gender_char_num= input(gender_char, 3.); 
run; 


proc print data=gender_example_new;
run;

/*********************************************************************************/
/*Q1. Activity
Given the patients dataset, define a format that converts gender to numerical formatted 
values as 0 for male and 1 for female.*/
/*********************************************************************************/
/* patients dataset was not provided in the course files,
   so a sample dataset is created here to demonstrate the methods */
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


proc format;
    value $gender_num 'M' = '0'
                      'F' = '1';
run;

proc print data=patients;
    format gender $gender_num.;
run;
/*********************************************************************************/
/*17.3 Derived Variables
derived variables for categorical data are mostly derived either from the frequency distribution
of values or from the extraction and combination of hierarchical codes. 
The most common derived variables are:

1. Extracting elements of hierarchical codes
2. Indicators for the most frequent group
3. IN variables in the SET statement to create binary indicator variables

17.3.1 Extracting Elements of Hierarchical Codes
Different digits or characters of numeric or alphanumeric codes can have certain meanings. 
These codes can be hierarchical or multidimensional.


In a hierarchical code different elements of the code can define different hierarchies. 
For example, a product code can contain the PRODUCTMAINGROUP code in the first character.

In the case of multidimensional codes different characters can contain different 
sub-classifications. For example a medical disease code contains in the first two digits 
the disease code and in the third and fourth digits a classification of the location in the body.

By extracting certain digits from a code, derived variables can be created. 
The following example shows a Product Code that contains the ProductMainGroup in the first digit,
and in the second and third digits the hierarchical underlying subproduct group. 
Extracting the code for the ProductMainGroup can be done as in the following example:
use proc print to display the dataset*/
/*********************************************************************************/

data codes;
   input ProductCode $ 3.;
datalines;
216              
305               
404               
233              
105               
311               
290              
;

data codes;
    set codes; 
    productmainGroup= SUBSTR(ProductCode, 1, 1) ; 
run; 


proc print data=codes; 
run; 

/*********************************************************************************/
/* Q2. Activity
use the codes dataset and create a new variable named productSubgroup based on extracting 
the second and third digit of the product code.

/*********************************************************************************/
data codes;
    set codes;
    productMainGroup = SUBSTR(ProductCode, 1, 1);   /* from the lab example */
    productSubgroup  = SUBSTR(ProductCode, 2, 2);   /* start at position 2, take 2 characters */
run;

proc print data=codes;
run;
/*********************************************************************************/
/*Q3. Activity
Use the patients dataset
create day, month, year columns based on visit
use proc print to display the dataset
Using functions to take apart date values:

day(date) returns the day of the month from a SAS date value (date)
month(date) returns the month from a SAS date value (date)
year(date) returns the year from a SAS date value (date)
ref: https://newonlinecourses.science.psu.edu/stat481/node/72/


/*********************************************************************************/
data patients_dates;
    set patients;
    day   = day(visit);
    month = month(visit);
    year  = year(visit);
run;

proc print data=patients_dates;
run;
/*********************************************************************************/
/*17.3.2 Indicators for Special Categories
A possibility to create a derived variable is to compare the value 
for a subject to the distribution of values for the populations.

Examples of these properties include the following:

1. The most frequent group
2. The group with the highest average for an interval variable

The creation process of such an indicator variable has two steps:

1. Identify the category. This is done by calculating a simple or advanced descriptive statistics.

2. Create the indicator variable.

If we want to create an indicator variable for the most common ProductMainGroup of the preceding
 example, we first use PROC FREQ to create a frequency table:
/*********************************************************************************/

proc freq data=codes order=freq; 
    table ProductMainGroup;
run; 

/*********************************************************************************/
/*Comments:

From the output, we see that ProductMainGroup 2 is the most frequent, Now, we can create the 
indicator variable can with the following statement:
    IF ProductMainGroup = '2' THEN ProductMainGroupMF = 1;
    ELSE ProductMainGroupMF =0;

With these derived variables we can create indicators that describe each subject in relation to
other subjects
/*********************************************************************************/

data codes; 
    set codes; 
    IF ProductMainGroup = '2' THEN ProductMainGroupMF = 1;
    ELSE ProductMainGroupMF =0;
run; 

proc print data=codes; 
run;

/*********************************************************************************/
/*17.3.3 Using IN Variables to Create Derived Variables
The logical IN variables in the SET statement of a DATA step easily allow you to create 
derived variables, which can be used for analysis. 
These variables are binary variables (indicators) because they hold the information whether 
a subject has an entry in a certain table or not.

In the following coding example we have data from the call center records and from Web usage. 
Both tables are already aggregated per customer and have only one row per customer. 
These two tables are merged with the CUSTOMER_BASE table. In the resulting data set, 
variables that indicate whether a subject has an entry in the corresponding table or not are 
created.*/
/*********************************************************************************/

proc sort data=customer_base out=customer_base;
     by CustomerID;
 run; 

 proc sort data=Call_center_aggr out=Call_center_aggr;
     by CustomerID;
 run; 

 proc sort data=Web_usage_aggr out=Web_usage_aggr;
     by CustomerID;
 run; 

DATA customer;
 MERGE customer_base (IN=in1)
       Call_center_aggr (IN=in2)
       Web_usage_aggr (IN=in3);
    BY CustomerID;
 HasCallCenterRecord = in2;
 HasWebUsage = in3;
RUN;


/*********************************************************************************/
/*17.5 Dummy Coding of Categorical Variables
While categorical information in variables such as REGION or GENDER is very straightforward
to understand for humans, statistical methods mostly can't deal with it. 
The simple reason is that statistical methods calculate measures such as estimates, 
weights, factors, or probabilities, and values such as MALE or NORTH CAROLINA can't be 
used in calculations.

To make use of this type of information in analytics, so-called dummy variables are built.
A set of dummy variables represents the content of a categorical variable by creating an 
indicator variable for (almost) each category of the categorical variable.

Linear regression:

Weight=β0+β1∗Height+β2∗Age+β3∗Sex_binary
/*********************************************************************************/


proc print data=sashelp.class;
 run;
 
 DATA CREATE_DUMMY;
 SET sashelp.class;
  SELECT (SEX);
  WHEN ('M')   SEX  =1;
  WHEN ('F') SEX=0;
  END;
RUN;
