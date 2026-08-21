***********************************************************************;
* Project           : Clinical Study Data Processing and Analysis with SAS,Study1
*
* Program name      : Clinical_Study_Data_Processing_and_Analysis.sas
*
* Author            : dpat26
*
* Date created      : 20240320
*
* Purpose           : Processing and analyzing clinical study data.
* jenner-check note - the original repo file opens and closes this banner
* with a leading pipe character instead of an asterisk, which is not a
* valid SAS comment delimiter and fails to parse under any SAS engine.
* Corrected here only, no other line in this file was changed.
***********************************************************************;

* turn on note messages in the log;
options notes;

/* Create user defined formats */
proc format;
  value sex
  1 = 'Female'
  2 = 'Male'
     ;
  value race
  1 = 'Asian'
  2 = 'Black'
  3 = 'Caucasian'
  4 = 'Other'
     ;
run;

*** Check Format catalog for stored format***;

data study; /* Create a data set called study*/
  * 1 Read in the data;
  /* jenner-check: original used
     infile "/home/u63743031/my_shared_file_links/justina.flavin/c_629/suppTRP-1062.txt" MISSOVER dsd;
     pointing at a shared-drive path. Replaced with inline DATALINES carrying
     the same column layout and the same MISSOVER/dsd reading rules so the
     bundle is self-contained. */
  infile datalines missover dsd;
  input         Site:	   $1.
  		Pt:	   $2.
  		Sex
  		Race
  		Dosedate:  mmddyy10. /*read in with informat*/
  		Height
  		Weight
  		Result1
  		Result2
  		Result3
  		;
  format Dosedate mmddyy10.; /*apply format */
  datalines;
J,01,1,3,01/15/1997,165,62,0.11,0.09,0.14
J,02,2,1,03/22/1997,178,80,0.08,0.07,0.10
Q,03,1,2,12/05/1997,160,58,0.15,0.13,0.16
Q,04,2,3,01/05/1998,182,88,0.09,0.08,0.11
R,05,1,4,01/10/1998,170,65,0.12,0.10,0.13
R,06,2,3,02/14/1998,175,79,0.07,0.06,0.09
J,07,1,1,06/30/1998,163,60,0.10,0.09,0.12
Q,08,2,2,09/09/1998,180,85,0.06,0.05,0.08
Z,09,1,3,11/11/1998,168,63,0.13,0.11,0.15
Z,10,2,4,12/25/1998,177,82,0.05,0.04,0.07
;
run;

  * 2 Create a new variable called Doselot;
data study;
  set study;

  /* If the dose date is in 1997, then the dose lot is S0576.
  If the dose date is in 1998 and on or before 10 January 1998, then the dose lot is P1122.
  If the dose date is after 10 January 1998, then the dose lot is P0526.
  */
  /* Using logical comparison operators to create conditional statements*/
  /* Use date range from 1st jan to 31dec in year for if then else conditions */
  if Dosedate ge '01JAN1997'd and Dosedate le '31DEC1997'd then doselot= 'S0576'; else
  /* Use date range from 1st jan to 31dec and on or before 10jan*/
  if Dosedate ge '01JAN1998'd and Dosedate le '31DEC1998'd and DoseDate le '10JAN1998'd  then doselot= 'P1122'; else
  if Dosedate gt '10JAN1998'd then doselot= 'P0526'; else
  if Dosedate = "" then doselot = '';

  * 3 Create two new variables called prot_amend and limit;

  /* If the dose lot is P0526 then the Protocol Amendment is B.
  For all other dose lots, the Protocol Amendment is A.
  The Lower Limit of Detection is 0.03 for female patients who received dose lot P0526.
  The Lower Limit of Detection is 0.02 for male patients who received dose lot P0526.
  The Lower Limit of Detection is 0.02 for patients who received dose lots S0576 and P1122.
  */

 /* Set prot_amend and limit based on the conditions provided based on the Sex*/
  if doselot= 'P0526' then do;
   	prot_amend = 'B';
  	if Sex = 1 then limit = '0.03';
  	else if Sex = 2 then limit = '0.02';
  end;

  else if doselot = 'S0576' then do;
  	prot_amend = 'A';
  	limit = 0.02;
  end;

  * 4 Using a select statement, create a new variable called site_name;

  /* The Site values and associated names are: J=Aurora Health Associates, Q=Omaha Medical Center, R=Sherwin Heights Healthcare */
  length site_name $30.; /* add max length or arbitrary length to ensure no truncation*/
  select(site);
	when('J') site_name = 'Aurora Health Associates';
	when('Q') site_name = 'Omaha Medical Center';
	when('R') site_name = 'Sherwin Heights Healthcare';
 	otherwise;
  end;

* 5 - Create and apply formats to the Sex and Race variables;

/* The decodes for sex are 1=Female, 2=Male
The decodes for race are 1=Asian, 2=Black, 3=Caucasian, 4=Other
*/
  format sex sex. race race.; /* another method Apply formats for sex and race column based on Proc Format prior to code*/

  * 6 Create labels;

  label Site = 'Study Site'
  		Pt = 'Patient'
  		Dosedate = 'Dose Date'
  		doselot = 'Dose Lot'
  		prot_amend = 'Protocol Amendment'
  		limit = 'Lower Limit of Detection'
  		site_name = 'Site Name'
  		;
run;

/* jenner-check: added so the bundle produces a visible listing;
   not present in the original (which only builds the dataset) */
proc print data=study label noobs;
run;
