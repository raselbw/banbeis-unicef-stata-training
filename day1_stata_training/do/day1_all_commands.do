*==============================================================================
* BANBEIS-UNICEF Training on STATA | Day 1 (4 December 2026)
* File    : day1_all_commands.do
* Purpose : Every command from the Day 1 Participant Notes (Sessions 1-4),
*           in the same order and with the same topic numbers.
* Data    : raw/intro_hs0.dta and raw/intro_hs0.csv (200 students)
*           raw/institution_2025.csv, raw/enrolment_2025.xlsx,
*           raw/teacher_2025.dta (made-up BANBEIS-style training data)
* Version : Stata 18
* Run from the daily folder containing raw/, clean/ and do/. Save open work first.
*             The numbers after // are the results you should see.
* Rule    : Never change files in raw/. Every change is made in code.
*==============================================================================

version 18.0                       // run as Stata 18
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all                        // start with empty memory
set more off                     // do not stop when the screen is full
capture log close                // close any open log


*##############################################################################
* SESSION 1  Getting started with STATA
*##############################################################################

*--- S1.6 Working directory ---------------------------------------------------
pwd                              // show the current folder
*cd "day1_stata_training"      // go to the project folder (edit if needed)

dir                              // List files and folders in the main directory
dir "raw/*"                      // List files inside the raw folder


*--- S1.11 Log file (one log for the whole day) -------------------------------
log using "log/day1_all_commands.log", replace text   // start the log

*--- S1.7 How a command is written --------------------------------------------
use "raw/intro_hs0.dta", clear   // load the practice data first
summarize read write math        // mean, min, max of three scores
summarize read if prgtype == "academic"   // only academic students
tabulate prgtype                 // academic 105, general 45, vocati 50
* Summarize read                 // capital S gives an error (try it in class)
* help summarize                 // opens the help file

*--- S1.8 browse or edit? ------------------------------------------------------
* browse                         // look only (opens a window)
* edit                           // never use edit to change data

*--- S1.9 Do-file Editor -------------------------------------------------------
* doedit                         // opens the Do-file Editor

*--- S1.10 Comments ------------------------------------------------------------
* A full-line comment
summarize read                   // a comment after a command
/* a comment over
   several lines */
summarize read write ///
    math                         // /// continues a command on the next line

*--- S1.12 First do-file (main steps) -----------------------------------------
use "raw/intro_hs0.dta", clear   // practice data
describe                         // 200 observations, 11 variables
summarize read write math        // mean read = 52.23


*##############################################################################
* SESSION 2  Importing data and checking it
*##############################################################################

*--- S2.3 Import a CSV file ----------------------------------------------------
import delimited "raw/intro_hs0.csv", clear                // read the CSV file
describe                                                   // 200 records, 11 variables

import delimited "raw/institution_2025.csv", clear         // EIIN read as a number (wrong)
count if eiin < 100000                                     // 9 EIINs lost their first 0

import delimited "raw/institution_2025.csv", stringcols(1) clear   // EIIN stays as text (right)

*--- S2.4 Import an Excel file (names are on row 3) --------------------------
import excel "raw/enrolment_2025.xlsx", sheet("enrol_2025") cellrange(A3) firstrow clear
count                                                      // 1,203

*--- S2.5 Open and save STATA files -------------------------------------------
use "raw/intro_hs0.dta", clear                             // open the STATA file
save "clean/intro_hs0.dta", replace                        // save a copy in clean

*--- S2.6 Export data ----------------------------------------------------------
export delimited using "output/intro_hs0.csv", replace     // write a CSV file
export excel using "output/intro_hs0.xlsx", firstrow(variables) replace   // write an Excel file
import excel "output/intro_hs0.xlsx", firstrow clear       // read it back
count                                                      // 200

*--- S2.7 describe -------------------------------------------------------------
use "raw/intro_hs0.dta", clear                             // open the STATA file
describe                                                   // list the variables

*--- S2.8 codebook -------------------------------------------------------------
codebook prgtype                                           // details of one variable
codebook, compact                                          // a short line for every variable

*--- S2.9 summarize, list, browse ---------------------------------------------
summarize                                                  // mean, minimum, maximum
summarize read, detail                                     // more statistics
list id gender read in 1/5                                 // show the first 5 rows
* browse                                                   // look at the data (do not edit)

*--- S2.10 count ---------------------------------------------------------------
count                                                      // all records: 200
count if prgtype == "academic"                             // 105
count if missing(science)                                  // 5 missing science scores

*--- S2.11 Variable types ------------------------------------------------------
describe prgtype                                           // str = text ("vocati")

*--- S2.12 Record counts of the other files -----------------------------------
use "raw/teacher_2025.dta", clear                          // teacher file
count                                                      // 4,317

*--- S2.13 EIIN checks ---------------------------------------------------------
import delimited "raw/institution_2025.csv", stringcols(1) clear   // EIIN stays as text
count                                                      // 246
describe eiin                                              // must be str (text)
count if strlen(eiin) != 6                                 // must be 0
assert strlen(eiin) == 6                                   // stops if an EIIN is not 6 characters
codebook eiin                                              // 240 unique values in 246 records

*--- S2.14 Rename and order ----------------------------------------------------
use "raw/intro_hs0.dta", clear                             // open the STATA file
rename gender female                                       // new name: female
order id female                                            // put these variables first

*--- S2.15 Labels --------------------------------------------------------------
label variable female "Female (1 = yes, 0 = no)"           // confirm the coding with the source
label variable schtyp "Type of school"                     // describe the variable
label data "hs0 student data - labelled"                   // describe the whole dataset
describe                                                   // list the variables

*--- S2.16 Save ----------------------------------------------------------------
save "clean/hs0_labelled.dta", replace                     // save in clean

import delimited "raw/institution_2025.csv", stringcols(1) clear   // EIIN stays as text
label variable eiin "EIIN (6-character code)"              // describe the variable
save "clean/institution_2025_imported.dta", replace        // save in clean


*##############################################################################
* SESSION 3  Labels, sorting and finding problems (no fixing yet)
*##############################################################################
import delimited "raw/institution_2025.csv", stringcols(1) clear   // EIIN stays as text

*--- S3.2 Variable labels ------------------------------------------------------
label variable total_students "Total students"             // describe the variable
label variable electricity "Electricity connection"        // describe the variable

*--- S3.3 Value labels ---------------------------------------------------------
label define yesno 0 "No" 1 "Yes"                          // step 1: define
label values electricity yesno                             // step 2: attach
tabulate electricity, missing                              // 99 has no label (6 records)

*--- S3.4 List the labels ------------------------------------------------------
label list yesno                                           // show the codes and names
use "raw/intro_hs0.dta", clear                             // open the STATA file
label list rl                                              // race labels: codes 1 to 4 only
tabulate race                                              // code 5 has no label (2 students)
import delimited "raw/institution_2025.csv", stringcols(1) clear   // back to the institution file

*--- S3.5 Sort -----------------------------------------------------------------
sort district upazila eiin                                 // put records in order

*--- S3.6 bysort ---------------------------------------------------------------
bysort district: count                                     // Cumilla 78, Gazipur 83, Mymensingh 85
bysort district: summarize total_students                  // students in each district

*--- S3.7 Keep and drop --------------------------------------------------------
preserve                                                   // remember the full data
    keep if inst_level == "Secondary"                      // keep only Secondary
    count                                                  // 193
restore                                                    // get the full data back
count                                                      // 246 again

*--- S3.8 Missing values -------------------------------------------------------
misstable summarize                                        // missing numbers ( . )
count if missing(total_students)                           // 3 blank cells
count if total_students == -9                              // 3 more: -9 means no response
count if total_teachers == "NA"                            // 5: text that means missing

*--- S3.9 Duplicates -----------------------------------------------------------
duplicates report eiin                                     // 6 extra records with the same EIIN
duplicates report                                          // 4 are exact copies
duplicates tag eiin, generate(dup)                         // dup > 0 means a repeated EIIN
list eiin inst_name total_students if dup > 0, sepby(eiin) // show the repeated EIINs
drop dup                                                   // remove the helper variable

*--- S3.10 codebook checks -----------------------------------------------------
codebook year_established electricity                      // look at smallest and largest values

*--- S3.11 Inconsistent codes --------------------------------------------------
tabulate school_type, missing                              // 11 spellings for 2 types
tabulate area, missing                                     // Rural, rural, R, Urban, U

*--- S3.12 Unusual and extreme values -----------------------------------------
summarize total_students, detail                           // percentiles and extremes
list eiin inst_name total_students if total_students > 5000 & !missing(total_students)   // 1 school: 25,480
tabulate year_established if year_established < 1900 | year_established > 2025          // 0, 2031, 9999

*--- S3.13 Record identifier ---------------------------------------------------
capture noisily isid eiin                                  // error expected: EIIN is not unique yet


*##############################################################################
* SESSION 4  Handling missing values and building one do-file
*##############################################################################
import delimited "raw/institution_2025.csv", stringcols(1) clear   // EIIN stays as text
* Course codes: .a = no response (-9); .b = not reported/unknown (99, 999, 9999);
*               .c = impossible value, to be checked

*--- S4.2 Text missing: "NA" ---------------------------------------------------
replace total_teachers = "" if total_teachers == "NA"      // 5 changes
destring total_teachers, replace                           // now it is a number

*--- S4.3 Missing codes to missing values -------------------------------------
clonevar total_students_raw = total_students               // keep the original first
clonevar year_est_raw = year_established                   // keep the original
replace total_students = .a if total_students == -9        // 3 changes
replace electricity = .b if electricity == 99              // 6 changes
replace year_established = .b if year_established == 9999  // 3 changes
* Short way for one variable (same result): mvdecode electricity, mv(99=.b)
label define yesno 0 "No" 1 "Yes" .b "Unknown (code 99)", replace   // names for the codes
label values electricity yesno                             // attach the names

*--- S4.4 The missing-value trap -----------------------------------------------
count if year_established > 2025                           // 4 (wrong)
count if year_established > 2025 & !missing(year_established)   // 1 (right)

*--- S4.5 Remove exact duplicates ---------------------------------------------
duplicates drop                                            // removes 4 exact copies: 246 -> 242

*--- S4.6 Impossible years -----------------------------------------------------
replace year_established = .c if (year_established == 0 | year_established > 2025) ///
    & !missing(year_established)                           // 3 changes

*--- S4.7 Write down why -------------------------------------------------------
notes year_established: 0 and future years set to .c. Original in year_est_raw.
notes total_students: -9 changed to .a (no response).
notes list                                                 // show all notes

*--- S4.8 Flag, do not delete --------------------------------------------------
gen flag_female = female_teachers > total_teachers ///
    if !missing(female_teachers, total_teachers)           // 3 schools
gen flag_big = total_students > 5000 & !missing(total_students)   // 1 school
duplicates tag eiin, generate(dup)                         // dup > 0 means a repeated EIIN
gen flag_dup = dup > 0                                     // 4 records
drop dup                                                   // remove the helper variable
export excel eiin inst_name district flag_* using "output/issue_list.xlsx" ///
    if flag_female == 1 | flag_big | flag_dup, firstrow(variables) replace

*--- S4.10 Save for Day 2 -----------------------------------------------------
label variable eiin "EIIN (6-character code)"              // describe the variable
compress                                                   // smaller storage types
label data "Institution file 2025 - stage 1 cleaned (Day 1)"
save "clean/institution_2025_stage1.dta", replace          // save for Day 2


*##############################################################################
* EXTRA PRACTICE (for fast participants): enrolment and teacher files
*##############################################################################
import excel "raw/enrolment_2025.xlsx", sheet("enrol_2025") cellrange(A3) firstrow clear
duplicates drop                                            // 1,203 -> 1,200
replace girls = .a if girls == -9                          // 8 changes
replace boys  = .b if boys  == 999                         // 5 changes
gen flag_total = total != boys + girls if !missing(boys, girls)
count if flag_total == 1                                   // 10 totals do not add up
save "clean/enrolment_2025_stage1.dta", replace            // save in clean

use "raw/teacher_2025.dta", clear                          // teacher file
tabulate sex, missing                                      // 7 spellings (fixed on Day 2)
clonevar age_raw = age                                     // keep the original
replace age = .b if age == 99                              // 5 changes
replace age = .c if (age < 18 | age > 65) & !missing(age)  // 6 changes (ages 0 and 150)
replace highest_qual = .b if highest_qual == 9             // 12 changes
replace trained = .a if trained == -9                      // 15 changes
label define qual_lbl 1 "HSC" 2 "Bachelor's" 3 "Master's" 4 "PhD" .b "Not reported (code 9)", replace
label values highest_qual qual_lbl                         // attach the names
label define trained_lbl 1 "Yes" 2 "No" .a "No response (-9)", replace
label values trained trained_lbl                           // attach the names
save "clean/teacher_2025_stage1.dta", replace              // save in clean

* Fixed training data checks. Revisit these targets if you change the inputs.
assert _N == 4317
isid teacher_id
confirm file "clean/institution_2025_stage1.dta"
confirm file "clean/enrolment_2025_stage1.dta"
confirm file "output/issue_list.xlsx"
display as result "Day 1 checks passed."

log close                                                  // close the log
*==============================================================================
* End of file
*==============================================================================
