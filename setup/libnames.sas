/*-----------------------------------------------------------------------------
 * libnames.sas - allocate study libraries
 *
 * Edit STUDYROOT below per environment. Do not check site-specific paths into
 * version control.
 *---------------------------------------------------------------------------*/

%let studyroot = /studies/PROTO-417;

libname sdtm   "&studyroot/sdtm"   access=readonly;
libname adam   "&studyroot/adam";
libname tlf    "&studyroot/output/tlf";
libname raw    "&studyroot/raw"    access=readonly;

/* Work area for intermediate datasets shared across programs in a single run. */
libname xwork  "%sysfunc(pathname(work))";

options
    mprint mlogic symbolgen
    nofmterr
    missing=' '
    dkricond=error
    dkrocond=warn
    validvarname=v7
    nocenter
    linesize=132
    pagesize=60
;

/* Pin the macro autocall path so %adsl, %adae, etc. resolve without %include. */
filename _trmacs "&studyroot/../trialform/macros";
options sasautos=(_trmacs sasautos) mautosource;
