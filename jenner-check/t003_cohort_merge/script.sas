/* Test the inw_readraw.sas pattern: read three raw XPT files (demographics,
   exposures, outcomes), sort each by worker id, MERGE BY WKERID with the
   IN= flag keeping only workers present in demographics.

   The real script reads XPT exports from disk via LIBNAME XPORT; here we
   substitute small inline DATALINES blocks with the same column shapes
   (wkerid + a few demographic / exposure / outcome variables) so the
   sort+merge logic exercises end-to-end. */

DATA cohort;
  INFILE DATALINES;
  INPUT wkerid sex cohort dob :date9. dlo :date9. bfu :date9.;
  FORMAT dob dlo bfu MMDDYY10.;
  DATALINES;
1 1 14 15JUN1932 12AUG1998 03MAR1960
2 2 14 22NOV1925 25JAN2003 14APR1955
3 1 13 09SEP1940 18JUL2005 27JUN1965
4 1  5 12JAN1928 11DEC2000 05NOV1958
5 2 13 30MAR1945 04OCT2002 19FEB1971
6 1 14 18JAN1922 28MAY1995 02SEP1952
;
RUN;

DATA exposure;
  INFILE DATALINES;
  INPUT wkerid hp1932 hp1933 hp1934 hp1935 hp1936;
  DATALINES;
1 0.5 0.6 0.7 0.8 0.9
2 0.0 0.0 0.1 0.2 0.3
3 0.0 0.0 0.0 0.0 0.0
4 1.2 1.1 1.0 0.9 0.8
5 0.0 0.0 0.0 0.4 0.5
6 0.3 0.4 0.5 0.6 0.7
;
RUN;

DATA deaths;
  INFILE DATALINES;
  INPUT wkerid vs cancer leuk lung;
  DATALINES;
1 1 0 0 0
2 1 1 0 1
3 0 0 0 0
4 1 1 0 0
5 1 0 1 0
6 0 0 0 0
;
RUN;

* Three pre-merge sorts (per the original script);
PROC SORT DATA=cohort;   BY WKERID; RUN;
PROC SORT DATA=exposure; BY WKERID; RUN;
PROC SORT DATA=deaths;   BY WKERID; RUN;

DATA inworks_merged;
  MERGE cohort(IN=ina) exposure deaths;
  BY WKERID;
  IF ina;
RUN;

PROC PRINT DATA=inworks_merged;
  TITLE "INWORKS person-level merged dataset (cohort+exposure+deaths)";
RUN;
