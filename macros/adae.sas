/*-----------------------------------------------------------------------------
 * adae.sas - build ADAE (adverse events analysis dataset).
 *
 * Inputs
 *   in    : SDTM AE dataset
 *   adsl  : ADSL (must contain USUBJID TRTSDT TRTEDT TRT01A SAFFL DTHDT)
 *
 * Output adds AESTDT AEENDT TRTEMFL AESEVN AETOXGRN ASTDY AENDY analysis flags.
 * Treatment-emergent definition: AE start on or after first dose, on or before
 * 30 days after last dose (or last dose for non-fatal events).
 *---------------------------------------------------------------------------*/

%macro adae(in=, adsl=, out=adam.adae);

    proc sort data=&in   out=_ae;   by USUBJID AESEQ; run;
    proc sort data=&adsl out=_adsl(keep=USUBJID TRTSDT TRTEDT TRT01A SAFFL DTHDT);
        by USUBJID;
    run;

    data &out;
        merge _ae(in=a) _adsl(in=b);
        by USUBJID;
        if a and b;          /* AE rows for known subjects only */

        length TRTEMFL $1;

        AESTDT = input(AESTDTC, ?? yymmdd10.);
        AEENDT = input(AEENDTC, ?? yymmdd10.);

        /* Study days. ASTDY is days from first dose; day of first dose = 1. */
        if not missing(AESTDT) and not missing(TRTSDT) then do;
            ASTDY = AESTDT - TRTSDT + 1;
        end;
        if not missing(AEENDT) and not missing(TRTSDT) then do;
            AENDY = AEENDT - TRTSDT + 1;
        end;

        /* Numeric toxicity grade and severity rank for sorting. */
        AETOXGRN = input(AETOXGR, ?? best.);
        select (upcase(AESEV));
            when ('MILD')     AESEVN = 1;
            when ('MODERATE') AESEVN = 2;
            when ('SEVERE')   AESEVN = 3;
            otherwise         AESEVN = .;
        end;

        /* Treatment-emergent flag.
         * On or after first dose AND within 30 days of last dose. If TRTEDT is
         * missing (subject never dosed) the AE cannot be treatment-emergent. */
        TRTEMFL = 'N';
        if not missing(AESTDT) and not missing(TRTSDT) then do;
            if AESTDT >= TRTSDT and AESTDT <= TRTEDT + 30 then TRTEMFL = 'Y';
        end;

        /* Serious AE flag passthrough; default 'N' if missing. */
        if missing(AESER) then AESER = 'N';

        label
            AESTDT   = "Analysis Start Date"
            AEENDT   = "Analysis End Date"
            ASTDY    = "Analysis Start Relative Day"
            AENDY    = "Analysis End Relative Day"
            AETOXGRN = "CTCAE Grade (N)"
            AESEVN   = "Severity (N)"
            TRTEMFL  = "Treatment Emergent Analysis Flag"
        ;
        format AESTDT AEENDT yymmdd10.;
    run;

    proc datasets lib=work nolist; delete _ae _adsl; quit;

%mend adae;
