/*-----------------------------------------------------------------------------
 * test_utils.sas - smoke tests for macros/utils.sas
 *
 * Run with: sas -sysin tests/test_utils.sas -log test_utils.log
 * Pass criterion: log contains no "ERROR:" lines.
 *---------------------------------------------------------------------------*/

%include "../setup/libnames.sas";

/* %age_years */
%put NOTE: age 1990-06-15 -> 2024-06-15  = %age_years(input('1990-06-15', yymmdd10.), input('2024-06-15', yymmdd10.));
%put NOTE: age 1990-06-15 -> 2024-06-14  = %age_years(input('1990-06-15', yymmdd10.), input('2024-06-14', yymmdd10.));

/* %pct */
%put NOTE: pct 1/3   = %pct(1, 3);
%put NOTE: pct 0/0   = %pct(0, 0);
%put NOTE: pct 5/200 = %pct(5, 200);

/* %nobs */
data _t; do i = 1 to 17; output; end; run;
%put NOTE: nobs(_t) = %nobs(_t);

/* %assert_unique */
data _u;
    input k $ v;
    datalines;
    A 1
    B 2
    A 3
    ;
run;
%assert_unique(ds=_u, by=k);   /* expect ERROR-flavoured note */

data _u2;
    input k $ v;
    datalines;
    A 1
    B 2
    C 3
    ;
run;
%assert_unique(ds=_u2, by=k);  /* expect silent pass */

/* %safe_merge: right wins on collision */
data _l; input k $ x; datalines;
A 1
B 2
;
run;
data _r; input k $ x; datalines;
A 9
B 8
;
run;
proc sort data=_l; by k; run;
proc sort data=_r; by k; run;
%safe_merge(left=_l, right=_r, by=k, out=_m);
proc print data=_m; run;
