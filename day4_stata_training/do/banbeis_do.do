version 18.0
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all
set more off

*******encode*****



use "raw/banbeis_data.dta", clear

ds, has(type string)                    // find all text variables
local textvars `r(varlist)'             // keep their names in a list

foreach v of local textvars {
    replace `v' = strtrim(`v')          // remove extra spaces ("Secondary " -> "Secondary")
    encode `v', gen(`v'_n)              // new number variable with labels
    drop `v'                            // remove the old text variable
    rename `v'_n `v'                    // give the new variable the old name
}

describe                                // all 7 are now numbers with value labels
label list                              // see the codes for each variable

save "clean/banbeis_data_encoded.dta", replace
