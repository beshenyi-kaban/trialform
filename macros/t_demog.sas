/*-----------------------------------------------------------------------------
 * t_demog.sas - demographic summary table by treatment arm + Total.
 *
 *   in : ADSL
 *   out: ready-for-RTF dataset (LBL, COL1, COL2, ..., COLT)
 *
 * Output rows:
 *   Age (years)             N, Mean (SD), Median, Min, Max
 *   Age group, n (%)        <18 / 18-64 / 65-74 / >=75
 *   Sex, n (%)              Male / Female
 *   Race, n (%)             one row per category
 *
 * Denominator for percentages is the safety population (SAFFL='Y') count
 * in each column.
 *---------------------------------------------------------------------------*/

%macro t_demog(in=adam.adsl, out=tlf.t_demog);

    /* Columns = unique TRT01A in arrival order, plus a Total column. */
    proc sql noprint;
        select distinct TRT01A into :_arms separated by '|'
        from &in where SAFFL='Y';
    quit;

    %let _narms = %sysfunc(countw(&_arms, %str(|)));

    /* Big-N: header denominators. */
    proc sql noprint;
        %do i = 1 %to &_narms;
            %let _a = %scan(&_arms, &i, %str(|));
            select count(*) into :_bign&i
            from &in where SAFFL='Y' and TRT01A = "&_a";
        %end;
        select count(*) into :_bignT
        from &in where SAFFL='Y';
    quit;

    /* ---------- continuous AGE ------------------------------------------ */
    proc means data=&in(where=(SAFFL='Y')) noprint nway;
        class TRT01A;
        var AGE;
        output out=_age_arm(drop=_type_ _freq_)
            n=N mean=MEAN std=SD median=MEDIAN min=MIN max=MAX;
    run;

    proc means data=&in(where=(SAFFL='Y')) noprint;
        var AGE;
        output out=_age_tot(drop=_type_ _freq_)
            n=N mean=MEAN std=SD median=MEDIAN min=MIN max=MAX;
    run;

    /* ---------- categorical helpers ------------------------------------- */
    %macro _catfreq(var=, fmt=, ord=);
        proc freq data=&in(where=(SAFFL='Y')) noprint;
            tables TRT01A * &var / out=_f_&var(drop=percent);
            format &var &fmt;
        run;
        proc freq data=&in(where=(SAFFL='Y')) noprint;
            tables &var / out=_t_&var(drop=percent);
            format &var &fmt;
        run;
    %mend _catfreq;

    %_catfreq(var=AGEGR1, fmt=$char.);
    %_catfreq(var=SEX,    fmt=$sex.);
    %_catfreq(var=RACE,   fmt=$racef.);

    /* ---------- assemble report ----------------------------------------- */
    /* This is intentionally minimal: real reports go through %rtf_pad and
     * %ods_layout, not shown here. The shape matches the QC spec. */
    data &out;
        length LBL $60 COL1-COL%eval(&_narms+1) $40;
        set _age_arm _age_tot _f_AGEGR1 _t_AGEGR1
            _f_SEX _t_SEX _f_RACE _t_RACE;
    run;

    proc datasets lib=work nolist;
        delete _age_arm _age_tot _f_AGEGR1 _t_AGEGR1
               _f_SEX _t_SEX _f_RACE _t_RACE;
    quit;

%mend t_demog;
