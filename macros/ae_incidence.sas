/*-----------------------------------------------------------------------------
 * ae_incidence.sas - subject-level AE incidence by SOC / preferred term.
 *
 *   in   : ADAE  (must contain USUBJID TRT01A AESOC AEDECOD TRTEMFL AESER)
 *   adsl : ADSL  (used to determine column denominators via SAFFL='Y')
 *   out  : one row per (AESOC, AEDECOD), columns N (count) + PCT per arm.
 *
 * Counts each subject at most once per term (max severity is selected upstream
 * if needed; this macro is purely an incidence counter).
 *---------------------------------------------------------------------------*/

%macro ae_incidence(in=adam.adae, adsl=adam.adsl, out=tlf.ae_inc, te_only=Y);

    /* Filter to TE if requested. */
    data _ae;
        set &in;
        %if %upcase(&te_only) = Y %then %do;
            where TRTEMFL = 'Y';
        %end;
        keep USUBJID TRT01A AESOC AEDECOD AESER;
    run;

    /* Subject-level dedupe: one row per USUBJID*TRT01A*AESOC*AEDECOD. */
    proc sort data=_ae nodupkey;
        by USUBJID AESOC AEDECOD;
    run;

    /* Denominators by arm. */
    proc sql noprint;
        create table _bign as
        select TRT01A, count(distinct USUBJID) as BIGN
        from &adsl
        where SAFFL = 'Y'
        group by TRT01A;
    quit;

    /* Counts. */
    proc sql;
        create table _cnt as
        select a.AESOC, a.AEDECOD, a.TRT01A, count(*) as N,
               b.BIGN as BIGN
        from _ae as a left join _bign as b
        on a.TRT01A = b.TRT01A
        group by a.AESOC, a.AEDECOD, a.TRT01A;
    quit;

    data &out;
        set _cnt;
        if BIGN > 0 then PCT = round(100 * N / BIGN, 0.1);
        format PCT 5.1;
    run;

    proc datasets lib=work nolist; delete _ae _bign _cnt; quit;

%mend ae_incidence;
