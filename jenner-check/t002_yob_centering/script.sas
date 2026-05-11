/* Test the time-fixed transformation block from MACROS.sas TFTRANSFORM
   (lines 222-230). Centers year-of-birth on 1900 and builds five
   indicator bands used throughout the g-formula models. Pure DATA-step
   arithmetic. */

DATA yobs;
  INPUT wkerid yob;
  DATALINES;
1 1918
2 1925
3 1933
4 1942
5 1957
6 1962
7 1970
8 1905
9 1949
10 1938
;
RUN;

DATA centered;
  SET yobs;
  /* Centered variable as in TFTRANSFORM */
  yobcen = yob - 1900;
  /* Five YOB indicator bands */
  yobcat1 = (1800 <= yob and yob < 1920);
  yobcat2 = (1920 <= yob and yob < 1930);
  yobcat3 = (1930 <= yob and yob < 1940);
  yobcat4 = (1940 <= yob and yob < 1950);
  yobcat5 = (1950 <= yob);

  /* Additional time-varying transforms from TVtimeTRANSFORM (lines 291-296) */
  outyear = 1985;
  outage  = 42.5;
  inyear  = 1984.6;
  outyear_awcen = outyear - 1960;
  indecade      = FLOOR(inyear/10)*10;
  outagecen     = outage - 45;
  ybya          = yobcen*(outage - 60);
RUN;

PROC PRINT DATA=centered;
  TITLE "Year-of-birth centering + indicator bands from TFTRANSFORM";
RUN;

PROC FREQ DATA=centered;
  TABLES yobcat1 yobcat2 yobcat3 yobcat4 yobcat5;
RUN;
