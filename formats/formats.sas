/*-----------------------------------------------------------------------------
 * formats.sas - study-wide PROC FORMAT catalogue
 *
 * Loaded by every driver program. Keep entries alphabetical within a value
 * statement so diffs stay clean during review.
 *---------------------------------------------------------------------------*/

proc format library=work.formats;

    value $sex
        'M'  = 'Male'
        'F'  = 'Female'
        'U'  = 'Unknown'
        ' '  = 'Unknown'
        other= 'Unknown'
    ;

    value $racef
        'WHITE'                            = 'White'
        'BLACK OR AFRICAN AMERICAN'        = 'Black or African American'
        'ASIAN'                            = 'Asian'
        'AMERICAN INDIAN OR ALASKA NATIVE' = 'American Indian/Alaska Native'
        'NATIVE HAWAIIAN OR OTHER PACIFIC ISLANDER' = 'Native Hawaiian/Pac. Isl.'
        'MULTIPLE','OTHER',' '             = 'Other'
    ;

    /* AE severity: CTCAE grade -> label. Grade 5 = death. */
    value aesev
        1   = 'Mild'
        2   = 'Moderate'
        3   = 'Severe'
        4   = 'Life-threatening'
        5   = 'Fatal'
        .   = 'Not recorded'
    ;

    /* Age group used in demog tables. Boundaries inclusive on the lower end. */
    value agegrp
        low - <18  = '<18'
        18  -  64  = '18-64'
        65  -  74  = '65-74'
        75  - high = '>=75'
    ;

    /* Yes/No display. Treat anything not 'Y' as 'No' for table footers. */
    value $yn
        'Y' = 'Yes'
        'N' = 'No'
        ' ' = 'No'
        other = 'No'
    ;

run;

options fmtsearch=(work.formats);
