version 18.0
use "clean/enrolment_clean.dta", clear
quietly summarize girls, meanonly
local girls_before = r(sum)
collapse (sum) girls boys, by(eiin)
quietly summarize girls, meanonly
assert r(sum) == `girls_before'
isid eiin
save "clean/enrol_school.dta", replace
use "clean/teacher_clean.dta", clear
collapse (sum) trained_n=trained_yes (count) answered=trained_yes, by(eiin)
isid eiin
save "clean/training_school.dta", replace
use "clean/institution_clean.dta", clear
foreach f in enrol_school training_school {
    merge 1:1 eiin using "clean/`f'.dta"
    tabulate _merge
    assert _merge == 3
    drop _merge
}
assert _N == 240
save "clean/schools.dta", replace
