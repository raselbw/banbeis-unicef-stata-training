version 18.0
import delimited "raw/institution_$year.csv", stringcols(1) clear
assert _N == 246
assert strlen(eiin) == 6
save "clean/institution_imp.dta", replace
import excel "raw/enrolment_$year.xlsx", sheet("enrol_$year") cellrange(A3) firstrow clear
assert _N == 1203
save "clean/enrolment_imp.dta", replace
use "raw/teacher_$year.dta", clear
assert _N == 4317
save "clean/teacher_imp.dta", replace
