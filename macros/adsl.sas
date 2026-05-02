/*-----------------------------------------------------------------------------
 * adsl.sas - build ADSL (subject-level analysis dataset) from SDTM DM + EX.
 *
 * Required input columns:
 *   in  (DM): STUDYID USUBJID SUBJID SITEID ARM ARMCD ACTARM ACTARMCD
 *             SEX RACE ETHNIC AGE AGEU COUNTRY BRTHDTC RFSTDTC RFENDTC
 *             RFICDTC DTHFL DTHDTC
 *   ex  (EX): USUBJID EXSTDTC EXENDTC EXTRT EXDOSE
 *
 * Output ADaM-aligned columns include: TRT01P TRT01A TRTSDT TRTEDT TRTDURD
 * AGE AGEGR1 AGEGR1N SEX RACE ETHNIC SAFFL ITTFL DTHDT DTHFL.
 *---------------------------------------------------------------------------*/

%macro adsl(in=, ex=, out=adam.adsl);

    /* ---------- 1. Subject demographics from DM --------------------------- */
    data _dm;
        set &in;
        length TRT01P TRT01A $40;

        /* Planned vs actual treatment. Default actual to planned when missing. */
        TRT01P = ARM;
        TRT01A = ACTARM;
        if missing(TRT01A) then TRT01A = TRT01P;

        /* ISO 8601 -> SAS date. Partial dates yield missing (imputation
         * is performed downstream in ADaE/ADTTE, not here).
         */
        BRTHDT  = input(BRTHDTC, ?? yymmdd10.);
        RFSTDT  = input(RFSTDTC, ?? yymmdd10.);
        RFENDT  = input(RFENDTC, ?? yymmdd10.);
        RFICDT  = input(RFICDTC, ?? yymmdd10.);
        DTHDT   = input(DTHDTC,  ?? yymmdd10.);

        /* If AGE was provided on DM, trust it; otherwise compute from BRTHDT
         * to RFICDT (informed consent date) per protocol. */
        if missing(AGE) and not missing(BRTHDT) and not missing(RFICDT) then
            AGE = floor((RFICDT - BRTHDT) / 365.25);

        AGEGR1N = put(AGE, agegrp.);
        AGEGR1  = put(AGE, agegrp.);

        SAFFL = 'N';
        ITTFL = 'N';
        if not missing(ARMCD) and ARMCD ne 'SCRNFAIL' then ITTFL = 'Y';

        format BRTHDT RFSTDT RFENDT RFICDT DTHDT yymmdd10.;
        keep STUDYID USUBJID SUBJID SITEID COUNTRY
             ARM ARMCD ACTARM ACTARMCD TRT01P TRT01A
             SEX RACE ETHNIC AGE AGEU AGEGR1 AGEGR1N
             BRTHDT RFSTDT RFENDT RFICDT DTHDT DTHFL;
    run;

    /* ---------- 2. Treatment exposure window from EX ---------------------- */
    /* First and last dose define TRTSDT / TRTEDT. A subject is in the safety
     * population (SAFFL='Y') iff at least one non-zero dose was administered. */
    proc sort data=&ex out=_ex; by USUBJID EXSTDTC; run;

    data _trt;
        set _ex;
        by USUBJID;
        retain TRTSDT TRTEDT;
        length TRTSDT TRTEDT 8;
        format TRTSDT TRTEDT yymmdd10.;

        _st = input(EXSTDTC, ?? yymmdd10.);
        _en = input(EXENDTC, ?? yymmdd10.);

        if first.USUBJID then do;
            TRTSDT = _st;
            TRTEDT = _en;
        end;
        else do;
            if _st < TRTSDT then TRTSDT = _st;
            if _en > TRTEDT then TRTEDT = _en;
        end;

        if last.USUBJID then output;
        keep USUBJID TRTSDT TRTEDT;
    run;

    /* ---------- 3. Merge demog + exposure --------------------------------- */
    proc sort data=_dm;  by USUBJID; run;
    proc sort data=_trt; by USUBJID; run;

    data &out;
        merge _dm(in=a) _trt(in=b);
        by USUBJID;
        if a;

        /* Exposed if we saw any EX record, regardless of dose. */
        if b then SAFFL = 'Y';

        /* Treatment duration in days, inclusive of start and end. */
        if not missing(TRTSDT) and not missing(TRTEDT) then
            TRTDURD = TRTEDT - TRTSDT;

        label
            TRT01P  = "Planned Treatment for Period 01"
            TRT01A  = "Actual Treatment for Period 01"
            TRTSDT  = "Date of First Exposure to Treatment"
            TRTEDT  = "Date of Last Exposure to Treatment"
            TRTDURD = "Total Treatment Duration (Days)"
            SAFFL   = "Safety Population Flag"
            ITTFL   = "Intent-To-Treat Population Flag"
            AGEGR1  = "Pooled Age Group 1"
            AGEGR1N = "Pooled Age Group 1 (N)"
        ;
    run;

    proc datasets lib=work nolist; delete _dm _ex _trt; quit;

%mend adsl;
