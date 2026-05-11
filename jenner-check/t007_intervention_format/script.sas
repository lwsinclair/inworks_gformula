/* Test the PROC FORMAT custom value labels from inw_gformula.sas
   (lines 10-31). The g-formula reports cumulative incidence under each
   counterfactual intervention; the `intform` format maps the numeric
   intervention identifier (positive values = annual exposure caps in
   mSv, negative = deterministic assigned doses, -999 = never exposed)
   to a human-readable letter-prefixed label that the reporting code
   sorts on. */

PROC FORMAT;
 VALUE cohort
  14="US"
  13="UK"
   5="France"
  .="Overall";
 VALUE intform
  .1  = 'b) <0.1 mSv'
  .5  = 'c) <0.5 mSv'
  .75 = 'd) <0.75 mSv'
  1   = 'e) <1 mSv'
  2   = 'f) <2 mSv'
  3   = 'g) <3 mSv'
  5   = 'h) <5 mSv'
  10  = 'i) <10 mSv'
  -1  = 'j) =1 mSv'
  -2  = 'k) =2 mSv'
  -3  = 'l) =3 mSv'
  -10 = 'm) =10 mSv'
  -20 = 'n) =20 mSv'
  -999= 'o) Never exposed'
  ;
RUN;

/* Build an intervention summary mirroring the gformula2 output (the */
/* INTS macro variable in main.sas spans the negative-deterministic */
/* doses and -999 = never exposed; we cover both sign branches and */
/* a couple of the positive-cap values for completeness) */
DATA results;
  INFILE DATALINES;
  INPUT cohort intervention ci_cancer;
  DATALINES;
14 -999 0.082
14   -1 0.094
14   -2 0.108
14  -10 0.157
14  -20 0.231
13 -999 0.071
13   -1 0.082
13   -2 0.094
13  -10 0.142
13  -20 0.214
 5 -999 0.064
 5   -1 0.074
 5   -2 0.087
 5  -10 0.134
 5  -20 0.205
;
RUN;

PROC PRINT DATA=results;
  FORMAT cohort cohort. intervention intform.;
  TITLE "Cumulative incidence of cancer death by country and intervention";
RUN;

PROC SORT DATA=results;
  BY cohort intervention;
RUN;
