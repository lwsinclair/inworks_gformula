/* Test the PROC PHREG survival-curve pattern from inw_survcurve.sas
   %mksurvdata macro (lines 10-111). The g-formula simulation produces a
   table of (entry_age, exit_age, cause-1 event, cause-2 event) tuples
   from which competing-risks cumulative incidence curves are derived
   using a Cox model fit to no covariates with TIES=EFRON, plus the
   Breslow baseline-hazard estimator written out by OUTPUT SURVIVAL=.

   Real script consumes the gformula2 simulation output (millions of
   pseudo-person-time rows); this bundle substitutes a small synthetic
   set with the same (agest, ageend, d_multi) shape so the PHREG fit
   and baseline-hazard extraction exercise end-to-end. */

DATA sim_endpoints;
  CALL STREAMINIT(101);
  DO i = 1 TO 80;
    agest = 18 + 25*RAND('UNIFORM');
    ageend = agest + 30 + 25*RAND('UNIFORM');
    sex   = MOD(i, 2);
    cohort_us = (MOD(i, 3) = 0);
    u = RAND('UNIFORM');
    /* 12% cancer (d_multi=1), 18% non-cancer (d_multi=2), 70% censored */
    IF u < 0.12 THEN d_multi = 1;
    ELSE IF u < 0.30 THEN d_multi = 2;
    ELSE d_multi = 0;
    /* Tie-breaking jitter (mirrors the breakties=1 path) */
    IF d_multi > 0 THEN ageend = ageend - 0.0001*RAND('UNIFORM');
    OUTPUT;
    DROP i u;
  END;
RUN;

PROC PHREG DATA=sim_endpoints;
  MODEL (agest, ageend)*d_multi(0) = sex cohort_us / TIES=EFRON;
  OUTPUT OUT=surv_curve(KEEP=d_multi agest ageend surv_y atrisk)
    SURVIVAL=surv_y ATRISK=atrisk / METHOD=BRESLOW;
  TITLE "Cox proportional-hazards fit on competing-risks endpoints";
RUN;

PROC SORT DATA=surv_curve(WHERE=(d_multi > 0)) OUT=surv_jumps;
  BY ageend;
RUN;

PROC PRINT DATA=surv_jumps(OBS=20);
  TITLE "First 20 event-time rows from the Breslow survival estimate";
RUN;
