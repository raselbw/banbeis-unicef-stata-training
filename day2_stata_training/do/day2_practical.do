* =============================================================
* Day 2 integrated practical | Name: ______ | Date: ______
* =============================================================
* 0. Setup
version 18.0                                                     // run as Stata 18
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all                                                      // empty memory
capture log close                                              // close any open log

log using "log/day2_practical.log", replace text               // start the log


* 1-3. Day 1 file: transform and fix the key
use "clean/institution_2025_stage1.dta", clear   // 242 records
gen school_type2 = lower(strtrim(school_type))   // same spelling
replace school_type2 = subinstr(school_type2, ".", "", .)
replace school_type2 = "government" if school_type2 == "govt"
replace school_type2 = "non-government" if inlist(school_type2, "non-govt", "non govt", "nongovt", "private")
assert inlist(school_type2, "government", "non-government")   // rule check
gen ptr = total_students / total_teachers if total_teachers > 0 & total_teachers < .        // pupil-teacher ratio
duplicates tag eiin, gen(dup)                    // repeated EIINs
drop if dup > 0 & inst_name == upper(inst_name)  // 2 capital-letter copies dropped for now (manual review)
drop dup
isid eiin                                        // key check: 240 schools
save "clean/institution_2025_key.dta", replace
gen year = 2025                                  // add the year
save "clean/inst_2025_y.dta", replace


* 4a. Append the 2024 school file
import delimited "raw/institution_2024.csv", stringcols(1) clear   // 236 schools
gen school_type2 = lower(school_type)            // same coding
gen ptr = total_students / total_teachers if total_teachers > 0 & total_teachers < .
gen year = 2024
append using "clean/inst_2025_y.dta"             // 476 rows
isid eiin year                                   // key check
save "clean/institution_panel.dta", replace


* 4b. Enrolment: append two years, then one row per school and year
import excel "raw/enrolment_2025.xlsx", sheet("enrol_2025") cellrange(A3) firstrow clear
duplicates drop                                  // 1,200 rows
save "clean/enrolment_2025.dta", replace
import excel "raw/enrolment_2024.xlsx", sheet("enrol_2024") firstrow clear
tostring eiin, replace format(%06.0f)            // number -> 6-character text
append using "clean/enrolment_2025.dta"          // 2,380 rows
isid eiin year grade                             // key check
save "clean/enrolment_2024_2025.dta", replace
collapse (sum) total, by(eiin year)              // 476 rows
rename total enrol_total                         // a clear name


* 4c. Merge enrolment totals into the school panel
merge 1:1 eiin year using "clean/institution_panel.dta"
assert _merge == 3
assert _N == 476
tabulate _merge                                  // 3 = 476
drop _merge


* 5. Save the final file
label data "School panel 2024-2025 (Day 2)"
save "clean/school_panel_2024_2025.dta", replace

log close                                        // close the log
*==============================================================================
* End of file
*==============================================================================
