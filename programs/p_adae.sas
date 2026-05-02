/*-----------------------------------------------------------------------------
 * p_adae.sas - driver: build adam.adae from sdtm.ae + adam.adsl
 *---------------------------------------------------------------------------*/

%include "../setup/libnames.sas";
%include "../formats/formats.sas";

%adae(in=sdtm.ae, adsl=adam.adsl, out=adam.adae);
%ae_incidence(in=adam.adae, adsl=adam.adsl, out=tlf.ae_inc, te_only=Y);

/* Quick incidence preview. */
proc print data=tlf.ae_inc(obs=20) noobs label;
    var AESOC AEDECOD TRT01A N PCT;
run;
