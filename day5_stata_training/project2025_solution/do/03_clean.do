version 18.0
use "clean/institution_imp.dta", clear

duplicates drop
assert _N == 242
duplicates tag eiin, generate(dup)
list eiin inst_name total_students if dup, sepby(eiin)
* Exercise convention only. Retain both disputed pairs in a review file.
preserve
keep if dup > 0
save "clean/eiin_review.dta", replace
restore
drop if dup > 0 & inst_name == upper(inst_name)
drop dup
isid eiin
assert _N == 240
replace total_teachers = "" if strtrim(total_teachers) == "NA"
destring total_teachers, replace
replace total_students = .a if total_students == -9
replace electricity = .b if electricity == 99
replace year_established = .b if year_established == 9999
replace year_established = .c if !missing(year_established) & !inrange(year_established,1,2025)
gen school_type2 = subinstr(lower(strtrim(school_type)), ".", "", .)
replace school_type2 = "government" if school_type2 == "govt"
replace school_type2 = "non-government" if inlist(school_type2,"non-govt","non govt","nongovt","private")
assert inlist(school_type2,"government","non-government")
gen byte flag_big = total_students > 5000 & total_students < .
gen byte flag_female = female_teachers > total_teachers if !missing(female_teachers,total_teachers)

save "clean/institution_clean.dta", replace

use "clean/enrolment_imp.dta", clear
duplicates drop
isid eiin grade
assert _N == 1200
replace girls = .a if girls == -9
replace boys = .b if boys == 999
gen byte flag_total = total != boys + girls if !missing(total,boys,girls)
save "clean/enrolment_clean.dta", replace

use "clean/teacher_imp.dta", clear
isid teacher_id
gen sex2 = upper(substr(strtrim(sex),1,1))
assert inlist(sex2,"F","M")
replace age = .b if age == 99
replace age = .c if !missing(age) & !inrange(age,18,65)
replace highest_qual = .b if highest_qual == 9
replace trained = .a if trained == -9
assert inlist(trained,1,2) if !missing(trained)
gen byte trained_yes = trained == 1 if !missing(trained)
save "clean/teacher_clean.dta", replace
