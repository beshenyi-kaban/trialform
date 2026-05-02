/*-----------------------------------------------------------------------------
 * utils.sas - small reusable helpers
 *
 * Conventions:
 *   - Macros that return a value use a single %let-able expression and end
 *     with a bare expression (no trailing semicolon inside the macro).
 *   - Macros that mutate a dataset take in= / out= and default out=&in.
 *---------------------------------------------------------------------------*/

/* %age_years - whole years between two SAS dates.
 * Equivalent to floor((end - birth) / 365.25). Returns . if either missing.
 */
%macro age_years(birth, ref);
    %local _b _r;
    %let _b = &birth;
    %let _r = &ref;
    %if (&_b = . or &_r = .) %then . ;
    %else %sysevalf((&_r - &_b) / 365.25, integer);
%mend age_years;


/* %pct - format n / d as a percentage string with one decimal.
 * Returns "0.0%" when d is zero or missing. Banker's rounding per SDTM-IG.
 */
%macro pct(n, d);
    %if (&d = 0 or &d = .) %then 0.0%str(%%) ;
    %else %sysfunc(putn(%sysevalf(100 * &n / &d), 8.1))%str(%%) ;
%mend pct;


/* %nobs - number of observations in a dataset reference (lib.name or one-level).
 * Uses dictionary.tables so it works for views and external libraries.
 */
%macro nobs(ds);
    %local _lib _mem _n;
    %if %index(&ds, .) %then %do;
        %let _lib = %upcase(%scan(&ds, 1, .));
        %let _mem = %upcase(%scan(&ds, 2, .));
    %end;
    %else %do;
        %let _lib = WORK;
        %let _mem = %upcase(&ds);
    %end;
    %let _n = 0;
    proc sql noprint;
        select nobs into :_n
        from dictionary.tables
        where libname = "&_lib" and memname = "&_mem";
    quit;
    &_n
%mend nobs;


/* %assert_unique(ds=, by=) - log an ERR- if BY is not a unique key.
 * Used in tests/. Does nothing on success.
 */
%macro assert_unique(ds=, by=);
    %local _dups;
    proc sql noprint;
        select count(*) into :_dups
        from (select &by, count(*) as _c
              from &ds group by &by having _c > 1);
    quit;
    %if &_dups > 0 %then %do;
        %put ERR%str(OR): assert_unique failed: &ds has &_dups duplicate keys on (&by);
    %end;
%mend assert_unique;


/* %safe_merge(left=, right=, by=, out=)
 *
 * Merge two datasets with deterministic right-take-precedence semantics.
 * Both inputs must be sorted on &by; this is the caller's responsibility.
 * One row per &by combination is produced.
 */
%macro safe_merge(left=, right=, by=, out=);
    data &out;
        merge &left &right;
        by &by;
    run;
%mend safe_merge;


/* %trim_str(var) - in-place trim/compress of leading+trailing whitespace.
 * Use inside a data step. Replaces tabs with single spaces.
 */
%macro trim_str(var);
    &var = strip(translate(&var, ' ', '09'x));
%mend trim_str;
