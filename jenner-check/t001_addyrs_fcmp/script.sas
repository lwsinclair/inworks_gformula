/* Test the addyrs FCMP function from main.sas (lines 53-60).
   This function adds a (possibly fractional) number of years to a date,
   correctly handling leap-year fractional offsets via INTNX. Used in the
   INWORKS g-formula pipeline to compute follow-up end dates. */

PROC FCMP OUTLIB=work.misc.addyrs;
 FUNCTION addyrs(startdate, years);
  floor = INTNX('YEAR', startdate, years, "sameday");
  days = (years-FLOOR(years))*(INTNX('YEAR', floor, 1, 'sameday')-floor);
  enddate = floor+days;
 RETURN(enddate);
 ENDSUB;
RUN;
OPTIONS CMPLIB=work.misc;

* Exercise addyrs with a handful of typical g-formula inputs;
DATA test;
  start = '01JAN1950'd; * date of birth example;
  yrs_30 = addyrs(start, 30);     * exact 30 years;
  yrs_30_5 = addyrs(start, 30.5); * 30.5 years (mid year);
  yrs_45_25 = addyrs(start, 45.25); * 45 + 3 months;
  yrs_0 = addyrs(start, 0);
  FORMAT start yrs_30 yrs_30_5 yrs_45_25 yrs_0 MMDDYY10.;
RUN;

PROC PRINT DATA=test;
  TITLE "addyrs() FCMP function results";
RUN;
