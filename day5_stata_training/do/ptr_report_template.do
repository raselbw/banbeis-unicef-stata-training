version 18.0
* Run from day5_stata_training. Example: do "do/ptr_report_template.do" 2024
args year
if "`year'" == "" local year 2025
if !inlist("`year'","2024","2025") {
    display as error "Choose 2024 or 2025."
    exit 198
}
import delimited "raw/institution_`year'.csv", stringcols(1) clear
if "`year'" == "2025" {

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

}
else {
    isid eiin
    assert _N == 236
    gen byte flag_big = total_students > 5000 & total_students < .
}
keep if !flag_big & !missing(total_students,total_teachers) & total_teachers > 0
collapse (sum) total_students total_teachers (count) schools=total_students, by(district)
isid district
assert _N == 3
gen double ptr = total_students/total_teachers
format ptr %6.1f
sort district
list, noobs
export excel using "output/ptr_district_`year'.xlsx", firstrow(variables) replace
