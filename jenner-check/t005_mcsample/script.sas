/* Test the PROC SURVEYSELECT Monte Carlo resampling pattern used in
   inw_gformula.sas (line 204) and inw_mkpydat.sas (line 22). The
   gformula draws an MC sample (unrestricted random sampling, method=URS,
   OUTHITS so the duplicates are flattened to repeat observations) from
   the baseline-observation table before running the simulation loop.

   The real script uses nmc_main=80000; here we use a small SAMPSIZE
   appropriate for a 100-row OBS-capped run so the structure of the
   sampling step is exercised without exhausting the demo quota. */

DATA anfirst;
  CALL STREAMINIT(42);
  DO wkerid = 1 TO 50;
    sex = MOD(wkerid, 2) + 1;
    cohort = CHOOSEN(MOD(wkerid, 3) + 1, 5, 13, 14);
    yob = 1900 + ROUND(40 + 20*RAND('UNIFORM'));
    dose_cum = ROUND(30*RAND('UNIFORM'), 0.1);
    wyr_cum = ROUND(40*RAND('UNIFORM'), 0.1);
    OUTPUT;
  END;
RUN;

PROC SURVEYSELECT DATA=anfirst OUT=mcsample
                  SAMPSIZE=80 METHOD=URS OUTHITS SEED=12345;
  TITLE "Initial MC sample of baseline observations";
RUN;

PROC FREQ DATA=mcsample;
  TABLES cohort;
RUN;

PROC MEANS DATA=mcsample N MEAN STD MIN MAX;
  VAR yob dose_cum wyr_cum;
  TITLE "Summary stats on MC-resampled baseline observations";
RUN;
