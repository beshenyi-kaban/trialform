/*-----------------------------------------------------------------------------
 * p_t_demog.sas - driver: produce demographic summary table.
 *---------------------------------------------------------------------------*/

%include "../setup/libnames.sas";
%include "../formats/formats.sas";

%t_demog(in=adam.adsl, out=tlf.t_demog);

ods rtf file="&studyroot/output/tlf/t_demog.rtf" bodytitle;
title1 "Table 14.1.1";
title2 "Demographic and Baseline Characteristics - Safety Population";

proc report data=tlf.t_demog nowd missing;
    columns LBL COL1 COL2 COL3;
    define LBL  / display ' ';
    define COL1 / display 'Arm A';
    define COL2 / display 'Arm B';
    define COL3 / display 'Total';
run;

ods rtf close;
