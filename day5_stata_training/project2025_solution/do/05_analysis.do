version 18.0
use "clean/schools.dta", clear
gen byte eligible = !flag_big & !missing(total_students,total_teachers) & total_teachers > 0
gen double pupils = total_students if eligible
gen double teachers = total_teachers if eligible
gen byte schools = 1
gen byte elec_answer = !missing(electricity)
gen byte elec_yes = electricity == 1
quietly summarize girls, meanonly
local girls_before = r(sum)
local sums schools eligible pupils teachers girls boys trained_n answered elec_yes elec_answer
collapse (sum) `sums', by(district)
assert _N == 3
quietly summarize girls, meanonly
assert r(sum) == `girls_before'
* Form a pooled total from counts before computing any ratios.
sort district
set obs 4
replace district = "Total" in 4
foreach v of local sums {
    quietly summarize `v' in 1/3, meanonly
    replace `v' = r(sum) in 4
}
assert schools[4] == 240 & eligible[4] == 229
assert answered[4] == 4302 & elec_answer[4] == 234
assert teachers > 0 & girls+boys > 0 & answered > 0 & elec_answer > 0
gen double ptr = pupils/teachers
gen double girls_pct = 100*girls/(girls+boys)
gen double trained_pct = 100*trained_n/answered
gen double electricity_pct = 100*elec_yes/elec_answer
format ptr *_pct %6.1f
order district schools ptr girls_pct trained_pct electricity_pct
list district schools ptr girls_pct trained_pct electricity_pct, noobs
save "clean/district_report.dta", replace
