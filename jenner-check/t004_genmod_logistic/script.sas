/* Test the PROC GENMOD logistic regression pattern from inw_gformula.sas
   (lines 137-160, %MODELS macro). The g-formula fits one binomial-link
   logistic for leaving employment, one for cause-1 (cancer) death, and
   one for cause-2 (non-cancer) death; the parameter estimates feed the
   downstream Monte Carlo simulation.

   Real script fits against the anpy person-period dataset created by
   inw_mkpydat.sas; this bundle substitutes a small mock cohort with the
   same shape (cohort indicators, sex, SES level, dose, person-time, and
   a binary cause-1 death) so the PROC GENMOD DESCENDING + LOGIT link +
   ODS OUTPUT ParameterEstimates pattern exercises end-to-end. */

DATA mock_anpy;
  INFILE DATALINES;
  INPUT wkerid usa uk frn female ses outage dose_cum d_cancer;
  DATALINES;
1 1 0 0 0 1 45.2  12.5 0
2 1 0 0 1 2 52.1  18.7 0
3 1 0 0 0 3 61.5  22.3 1
4 1 0 0 1 1 38.7   5.4 0
5 0 1 0 0 2 47.3  14.1 0
6 0 1 0 1 3 55.8  28.2 1
7 0 1 0 0 4 49.6   8.9 0
8 0 1 0 1 1 62.1  19.4 1
9 0 0 1 0 2 41.4  10.2 0
10 0 0 1 1 3 58.7  25.6 1
11 1 0 0 0 1 44.8  11.7 0
12 1 0 0 1 2 50.3  16.5 0
13 0 1 0 0 3 53.9  23.8 1
14 0 1 0 1 4 46.1   7.2 0
15 0 0 1 0 2 60.4  20.1 1
16 0 0 1 1 1 42.5   9.8 0
17 1 0 0 0 3 56.7  17.9 0
18 0 1 0 1 2 48.2  13.4 0
19 0 0 1 0 4 51.6  21.5 1
20 1 0 0 1 1 39.8   6.3 0
;
RUN;

* Cause-1 (cancer) mortality model - mirrors the real %MODELS macro
  with a reduced predictor set so PROC GENMOD has enough degrees of
  freedom on the mock data;
PROC GENMOD DATA=mock_anpy DESCENDING;
  MODEL d_cancer = usa uk female outage dose_cum
    / D=B LINK=LOGIT;
  ODS OUTPUT ParameterEstimates=y1_model
    (KEEP = parameter estimate WHERE=(parameter NE "Scale"));
RUN;

PROC PRINT DATA=y1_model;
  TITLE "Cause-1 (cancer) mortality logistic — parameter estimates";
RUN;
