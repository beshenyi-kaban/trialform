# trialform

A SAS macro library for generating CDISC ADaM analysis datasets and standard
clinical trial summary tables/listings (TLFs) from SDTM-like input data.

Targets SAS 9.4 / Viya. Designed for late-phase oncology and cardiovascular
studies but generic enough for any therapeutic area. Used in production at
several CRO clients for regulatory submissions.

## Layout

    setup/      libname allocation, options, autocall path
    formats/    PROC FORMAT catalogues (sex, race, AE severity, ...)
    macros/     reusable macros (ADSL, ADAE, AE incidence, demog summary, ...)
    programs/   driver programs that produce final TLFs
    tests/      lightweight regression checks

## Quick start

```sas
%include "setup/libnames.sas";
%include "formats/formats.sas";
options mautosource sasautos=("macros" %sysfunc(getoption(sasautos), 1, .));

%adsl(in=sdtm.dm, ex=sdtm.ex, out=adam.adsl);
%adae(in=sdtm.ae, adsl=adam.adsl, out=adam.adae);
%t_demog(in=adam.adsl, out=tlf.t_demog);
```

## Conventions

* Numeric date variables use SAS date (days since 1960-01-01) unless suffixed
  `DTM` (datetime, seconds) or `DTC` (ISO 8601 character).
* Treatment-emergent flag is `TRTEMFL='Y'`.
* Population flags follow ADaM: `SAFFL`, `ITTFL`, `EFFFL`.
* All macros are idempotent; re-running with the same inputs reproduces output
  bit-for-bit (ignoring `_N_` ordering and creation-time metadata).

## Caveats

* `%adae` assumes AE start dates are already imputed upstream when partial.
* Race/ethnicity collapsing follows FDA 2016 guidance; override via the
  `racefmt=` parameter.
* Banker's rounding is used for percentages to match SDTM-IG conventions.

## License

Proprietary. Internal use only.
