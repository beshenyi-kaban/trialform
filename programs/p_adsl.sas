/*-----------------------------------------------------------------------------
 * p_adsl.sas - driver: build adam.adsl from sdtm.dm + sdtm.ex
 *---------------------------------------------------------------------------*/

%include "../setup/libnames.sas";
%include "../formats/formats.sas";

%adsl(in=sdtm.dm, ex=sdtm.ex, out=adam.adsl);

/* Sanity: every randomized subject has a TRT01P. */
proc sql;
    title "ADSL QC: randomized subjects without TRT01P";
    select USUBJID, ARMCD
    from adam.adsl
    where missing(TRT01P) and ARMCD ne 'SCRNFAIL';
quit;
title;
