*==============================================================================
* BANBEIS-UNICEF Training on STATA | Day 2 (5 December 2026)
* File    : day2_all_commands.do
* Purpose : Every command from the Day 2 Participant Notes (Sessions 1-4),
*           in the same order and with the same topic numbers.
* Needs   : clean/institution_2025_stage1.dta (made by day1_all_commands.do)
*           raw/intro_hs0.dta, raw/institution_2024.csv, raw/enrolment_2025.xlsx,
*           raw/enrolment_2024.xlsx, raw/teacher_2025.dta, raw/upazila_codes.csv
*           (BANBEIS-style files and upazila codes are made-up training data)
* Version : Stata 18
* Run from the daily folder containing raw/, clean/ and do/. Save open work first.
*             The numbers after // are the results you should see.
* Note    : Commands that are meant to show an error use "capture noisily":
*           you see the red message, but the do-file keeps running.
*==============================================================================

version 18.0                       // run as Stata 18
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all                        // start with empty memory
set more off                     // do not stop when the screen is full
capture log close                // close any open log

log using "log/day2_all_commands.log", replace text   // start the log


*##############################################################################
* SESSION 1  Transforming variables and checking them
*##############################################################################

*--- S1.1 Review of Day 1 ------------------------------------------------------
*use "clean/institution_2025_stage1.dta", clear   // the Day 1 output
*count                                         // 242 records
*notes list                                    // the changes we made on Day 1

*--- S1.2 generate -------------------------------------------------------------
use "raw/intro_hs0.dta", clear
generate total_score = read + write + math    // add three scores
generate avg_score = total_score / 3          // average of three scores
summarize total_score avg_score               // mean total 157.65; mean average 52.55

*--- S1.3 replace --------------------------------------------------------------
generate pass = 0 if avg_score < .                             // 0 for valid scores
replace pass = 1 if avg_score >= 50 & avg_score < .           // 1 if the average is 50 or more
tabulate pass                                 // 118 students pass

label define passlab 0 "Fail" 1 "Pass"
label values pass passlab
tabulate pass                                 // now shows Fail 82, Pass 118

*--- S1.4 recode ---------------------------------------------------------------
recode read (min/39 = 1 "Low") (40/59 = 2 "Middle") (60/max = 3 "High"), gen(read_band)
tabulate read_band                            // Low 22, Middle 122, High 56

*--- S1.5 encode and decode ----------------------------------------------------
*encode: text → numbers
*decode: numbers → text
encode prgtype, gen(program)                  // academic = 1, general = 2, vocati = 3
label list program                            // see the codes
tab program
decode program, gen(program_text)             // back to text

*--- S1.6 destring and tostring ------------------------------------------------
tostring id, gen(id_text)                     // number -> text
destring id_text, gen(id_back)                // text -> number
assert id_back == id                          // check: nothing changed


*--- S1.8 Fix inconsistent spellings -------------------------------------------
/*Now data set*/
use "clean/institution_2025_stage1.dta", clear

/*Note: strtrim() removes spaces at the start and end of the text. " Govt " becomes "Govt".
lower() changes all letters to small letters. "GOVT" becomes "govt".*/ 
gen school_type2 = lower(strtrim(school_type))              // lower():small letters, strtrim(): no extra spaces
replace school_type2 = subinstr(school_type2, ".", "", .)   // "govt." -> "govt"
replace school_type2 = "government" if school_type2 == "govt"
replace school_type2 = "non-government" ///
    if inlist(school_type2, "non-govt", "non govt", "nongovt", "private")
tabulate school_type school_type2                           // check every old value
tabulate school_type2                                       // government 39, non-government 203
* Decision: "private" (5 schools) treated as non-government (confirmed)


gen area2 = upper(substr(strtrim(area), 1, 1))  // first letter: R or U
replace area2 = "Rural" if area2 == "R"
replace area2 = "Urban" if area2 == "U"
tabulate area2                                  // Rural 182, Urban 60
encode school_type2, gen(mgmt)                  // text → numbers with labels; government = 1, non-government = 2
label variable mgmt "management type"

*--- S1.9 Logical conditions ---------------------------------------------------
count if inlist(district, "Gazipur", "Cumilla") // inlist(): is one of these values;159 schools

*--- S1.10 Analysis variables --------------------------------------------------
gen ptr = total_students / total_teachers if total_teachers > 0 & total_teachers < .                  // pupil-teacher ratio
gen female_share = 100 * female_teachers / total_teachers  // % female teachers
gen school_age = 2025 - year_established                  // age of the school in years
label variable ptr "Pupil-teacher ratio"
summarize ptr, detail          // 232 schools; median 37.3; one school 3,185 (check!)
count if inrange(ptr, 20, 60)  // 225 schools
preserve                                       // record level -> summary file // keep a hidden copy: 242 school records
collapse (sum) total_students, by(district)    // one row per district: 3 rows
list                // Cumilla 51,541; Gazipur 55,778; Mymensingh 83,100
restore                                        // back to 242 school records

*--- S1.11 assert --------------------------------------------------------------
assert inlist(school_type2, "government", "non-government")   // true: no message
assert ptr > 0 if !missing(ptr)                                // true
capture noisily assert female_teachers <= total_teachers if !missing(female_teachers, total_teachers) 
count if flag_female == 1
assert r(N) == 3
save "clean/institution_2025_day2.dta", replace    // save for Session 2


*##############################################################################
* SESSION 2  Keys and merging files
*##############################################################################

* Warm-up "Puzzle Pieces of Data" (answers): 1 upazila_codes = variables (merge m:1);
* 2 institution_2024 = observations (append); 3 teacher count = variables (merge 1:1);
* 4 enrolment_2024 = observations (append); 5 enrolment_2025 = variables (merge 1:m)

*--- S2.2 Unique key -----------------------------------------------------------
use "clean/institution_2025_day2.dta", clear
capture noisily isid eiin                     // error: eiin is not unique (from Day 1)
duplicates tag eiin, gen(dup)                 // mark repeated EIINs
list eiin inst_name total_students if dup > 0, sepby(eiin)   // 2 EIINs, 4 records
drop if dup > 0 & inst_name == upper(inst_name)   // 2 records dropped for now: which copy is right is not known (manual review with BANBEIS)
drop dup
isid eiin                                     // no message: now eiin is unique
count                                         // 240 schools
save "clean/institution_2025_key.dta", replace

*--- S2.3 Why not m:m? ----------------------------------------------------------
use "clean/enrolment_2025_stage1.dta", clear
capture noisily isid eiin                     // error: 5 rows per school (one per grade)
use "clean/teacher_2025_stage1.dta", clear
capture noisily isid eiin                     // error: many teachers per school
* merge m:m would pair grade rows with teacher rows in file order: meaningless.
* Fix: collapse to one row per key first (S2.7), then merge m:1 or 1:m.

import excel "raw/enrolment_2025.xlsx", sheet("enrol_2025") cellrange(A3) firstrow clear
duplicates drop                               // 1,203 -> 1,200 (exact copies)
isid eiin grade                               // no message: eiin + grade is unique
save "clean/enrolment_2025.dta", replace

*--- S2.5 m:1 merge: upazila codes ---------------------------------------------
import delimited "raw/upazila_codes.csv", clear
isid upazila                                  // one row per upazila
save "clean/upazila_codes.dta", replace

use "clean/institution_2025_key.dta", clear
merge m:1 upazila using "clean/upazila_codes.dta"   // many schools : one upazila
tabulate _merge                               // 1 = 18, 2 = 2, 3 = 222

*--- S2.6 Unmatched records -----------------------------------------------------
tabulate upazila if _merge != 3               // Muradnagar (master); Muradnogor, Homna (using)

import delimited "raw/upazila_codes.csv", clear
replace upazila = "Muradnagar" if upazila == "Muradnogor"   // spelling fix
save "clean/upazila_codes.dta", replace
use "clean/institution_2025_key.dta", clear
merge m:1 upazila using "clean/upazila_codes.dta"
tabulate _merge                               // 3 = 240, 2 = 1 (Homna only)
drop if _merge == 2                           // Homna has no schools: not needed
drop _merge
save "clean/institution_2025_merged.dta", replace

*--- S2.7 1:1 merge: teacher count per school ----------------------------------
use "raw/teacher_2025.dta", clear
collapse (count) n_teachers_roster = teacher_id, by(eiin)   // count teachers per school
count                                         // 240 schools
save "clean/teacher_count.dta", replace

use "clean/institution_2025_merged.dta", clear
merge 1:1 eiin using "clean/teacher_count.dta"   // one school : one school
tabulate _merge                               // 3 = 240
count if n_teachers_roster != total_teachers & !missing(total_teachers)   // 0
count if missing(total_teachers)              // 5: the roster has a number for them
drop _merge

*--- S2.8 m:1 and 1:m merge with enrolment --------------------------------------
use "clean/enrolment_2025.dta", clear         // 1,200 rows: school x grade
merge m:1 eiin using "clean/institution_2025_merged.dta", keepusing(district school_type2)
tabulate _merge                               // 3 = 1,200
drop _merge

use "clean/institution_2025_merged.dta", clear   // 240 schools
merge 1:m eiin using "clean/enrolment_2025.dta"  // one school : many grades
tabulate _merge                               // 3 = 1,200

*--- S2.9 Reconcile ------------------------------------------------------------
tabstat total, statistics(sum n)              // sum 166,614 in 1,200 rows


*##############################################################################
* SESSION 3  Appending files and reshaping data
*##############################################################################

*--- S3.1 Check the files before appending -------------------------------------
use "clean/institution_2025_key.dta", clear   // 2025: 240 schools
describe eiin school_type total_students
import delimited "raw/institution_2024.csv", stringcols(1) clear   // 2024: 236 schools
describe eiin school_type total_students
tabulate school_type                          // Government 39, Non-Government 197

*--- S3.2 Append the institution files -----------------------------------------
use "clean/institution_2025_key.dta", clear
gen year = 2025                               // which year each record is from
save "clean/inst_2025_y.dta", replace

import delimited "raw/institution_2024.csv", stringcols(1) clear
gen school_type2 = lower(school_type)         // same coding as 2025
gen area2 = area
gen year = 2024

append using "clean/inst_2025_y.dta"          // put 2025 under 2024
count                                         // 476 = 236 + 240
tabulate year                                 // 2024: 236, 2025: 240
isid eiin year                                // no message: eiin + year is unique
save "clean/institution_panel.dta", replace

*--- S3.3 Panel-style data -----------------------------------------------------
capture drop n_years
bysort eiin: gen n_years = _N                 // how many years each school appears
tabulate n_years                              // 2 years: 472 rows (236 schools); 1 year: 4 rows
list eiin inst_name year if n_years == 1      // 4 new schools in 2025

*--- S3.4 Append enrolment: fix the type first ----------------------------------
import excel "raw/enrolment_2024.xlsx", sheet("enrol_2024") firstrow clear   // 1,180 rows
describe eiin                                 // a NUMBER here: leading zeros are lost
capture noisily append using "clean/enrolment_2025.dta"   // error: number here, text there
tostring eiin, replace format(%06.0f)         // 62571 -> "062571"
assert strlen(eiin) == 6
append using "clean/enrolment_2025.dta"
count                                         // 2,380 = 1,180 + 1,200
isid eiin year grade                          // eiin + year + grade is unique
tabstat total, by(year) statistics(sum)       // 2024: 155,511; 2025: 166,614
save "clean/enrolment_2024_2025.dta", replace

*--- S3.6 reshape wide ---------------------------------------------------------
use "clean/enrolment_2025.dta", clear         // 1,200 rows (long)
keep eiin grade total                         // keep only what we reshape
reshape wide total, i(eiin) j(grade)          // one row per school
count                                         // 240 rows
describe                                      // total6 total7 total8 total9 total10
egen school_total = rowtotal(total6-total10)  // add across the row
tabstat school_total, statistics(sum)         // 166,614: same as before

*--- S3.7 reshape long ---------------------------------------------------------
drop school_total
reshape long total, i(eiin) j(grade)          // back to one row per school and grade
count                                         // 1,200 rows again

*--- S3.8 School by year -------------------------------------------------------
use "clean/enrolment_2024_2025.dta", clear
collapse (sum) total, by(eiin year)           // one row per school and year: 476 rows
save "clean/enrol_school_year.dta", replace
reshape wide total, i(eiin) j(year)           // total2024 total2025: 240 rows
count if missing(total2024)                   // 4 new schools have no 2024 data


*##############################################################################
* SESSION 4  One do-file for cleaning and restructuring
*##############################################################################
* (The same steps as Sessions 1-3, written as one organised practical.)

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

* Fixed training data checks. Revisit these targets if you change the inputs.
isid eiin year
assert _N == 476
quietly summarize enrol_total if year == 2025, meanonly
assert r(sum) == 166614
display as result "Day 2 checks passed."

log close                                        // close the log
*==============================================================================
* End of file
*==============================================================================
