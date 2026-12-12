*==============================================================================
* BANBEIS-UNICEF Training on STATA | Day 5 (8 December 2026)
* File    : day5_all_commands.do
* Purpose : Every command from the Day 5 Participant Notes (Sessions 1-2 and
*           the Session 3-4 run commands), in the same order.
* Needs   : clean/schools_2025_day3.dta, clean/enrolment_2025_stage1.dta,
*           raw/institution_2024.csv, raw/institution_2025.csv,
*           do/ptr_report_template.do
*           Project folder project2025 (Sessions 3-4)
* Version : Stata 18
* Run from the daily folder containing raw/, clean/ and do/. Save open work first.
*             The numbers after // are the results you should see.
*==============================================================================

version 18.0
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all
set more off
capture log close
global root "`c(pwd)'"                    // current daily folder
log using "log/day5_all_commands.log", replace text


*##############################################################################
* SESSION 1  Macros, loops and repeated analysis
*##############################################################################

*--- S1.1 Manual vs automated --------------------------------------------------
use "clean/schools_2025_day3.dta", clear
* Manual: one command for each district
summarize ptr if district == "Cumilla"    & flag_big == 0   // mean 37.8
summarize ptr if district == "Gazipur"    & flag_big == 0   // mean 38.1
summarize ptr if district == "Mymensingh" & flag_big == 0   // mean 39.4
* Automated: one loop for all districts
foreach d in Cumilla Gazipur Mymensingh {
    quietly summarize ptr if district == "`d'" & flag_big == 0
    display "`d'" _col(15) %6.1f r(mean) _col(25) r(N) " schools"
}

*--- S1.2 Local macros ---------------------------------------------------------
local yr 2025                             // a local holds text
display "Year: `yr'"                      // Year: 2025
local vars total_students total_teachers ptr
summarize `vars'                          // same as typing the 3 names
local n_dist = 3                          // with = : Stata calculates first
display `n_dist' * 2                      // 6

*--- S1.3 Global macros --------------------------------------------------------
global raw   "$root/raw"                  // paths set once
global clean "$root/clean"
use "$clean/schools_2025_day3.dta", clear
display "$raw"                            // path to raw inputs

*--- S1.4 foreach over a list from the data: levelsof -------------------------
levelsof district, local(dlist)           // "Cumilla" "Gazipur" "Mymensingh"
foreach d of local dlist {
    quietly count if district == "`d'"
    display "`d'" _col(15) r(N) " schools"   // 75, 82, 83
}

*--- S1.5 foreach over variables -----------------------------------------------
foreach v of varlist total_students total_teachers ptr electricity {
    quietly count if missing(`v')
    display "`v'" _col(20) r(N) " missing"   // 6, 5, 10, 6
}

*--- S1.6 forvalues: numbers ---------------------------------------------------
use "clean/enrolment_2025_stage1.dta", clear
forvalues g = 6/10 {
    quietly summarize girls if grade == `g'
    local girls = r(sum)
    quietly summarize boys if grade == `g'
    local boys = r(sum)
    display "Grade `g'" _col(12) %5.1f 100 * `girls' / (`girls' + `boys') " % girls"
}
* 52.7, 52.1, 52.0, 52.3, 51.7

*--- S1.7 Loop over years: import ----------------------------------------------
forvalues y = 2024/2025 {
    import delimited "raw/institution_`y'.csv", stringcols(1) clear
    gen year = `y'
    display "`y': " _N " rows"            // 2024: 236; 2025: 246
    save "clean/inst_import_`y'.dta", replace
}

*--- S1.8 Loop over files in a folder -------------------------------------------
local files : dir "raw" files "institution_*.csv"
display `"`files'"'                       // the two file names
foreach f of local files {
    import delimited "raw/`f'", stringcols(1) clear
    display "`f'" _col(25) _N " rows"
}

*--- S1.9 Systematic output names ----------------------------------------------
use "clean/schools_2025_day3.dta", clear
foreach d of local dlist {
    histogram ptr if district == "`d'" & flag_big == 0, frequency ///
        title("PTR, `d', 2025") xtitle("PTR")
    local slug = lower("`d'")
    graph export "output/ptr_hist_`slug'_2025.png", replace width(1800)
}
* 3 files: ptr_hist_cumilla_2025.png, ptr_hist_gazipur_2025.png, ptr_hist_mymensingh_2025.png

*--- S1.10 Check the automated result against a manual one ---------------------
quietly summarize ptr if district == "Cumilla" & flag_big == 0
local manual = r(mean)                    // manual result
statsby mean = r(mean), by(district) clear: summarize ptr if flag_big == 0
isid district
assert _N == 3
assert abs(mean - `manual') < .001 if district == "Cumilla"    // CHECK: automated = manual (no message)
list                                      // 37.8, 38.1, 39.4


*##############################################################################
* SESSION 2  Modular do-files and reusable templates
*##############################################################################

*--- S2.1 A reusable template with one argument -------------------------------
do "do/ptr_report_template.do" 2024       // PTR 36.1, 37.7, 38.3
do "do/ptr_report_template.do" 2025       // PTR 37.9, 38.5, 39.9 (same as Day 3)

*--- S2.2 Version and file names -----------------------------------------------
display c(stata_version)                  // installed Stata release
display c(current_date)                   // today's date
use "clean/schools_2025_day3.dta", clear
isid eiin
save "clean/schools_2025_v1.dta", replace // version number in the file name

*--- S2.3 Optional: program define ---------------------------------------------
use "clean/schools_2025_day3.dta", clear
capture program drop pct_missing          // remove an old copy
program define pct_missing                // a new command of our own
    syntax varlist                        // it takes variable names
    foreach v of local varlist {
        quietly count if missing(`v')
        display "`v'" _col(20) r(N) " missing" _col(35) %5.1f 100 * r(N) / _N " %"
    }
end
pct_missing total_students total_teachers electricity   // 6 (2.5%), 5 (2.1%), 6 (2.5%)


*##############################################################################
* SESSION 3-4  Integrated project (separate folder)
*##############################################################################
* Fixed training data checks. Revisit these targets if you change the inputs.
assert _N == 240
confirm file "output/ptr_district_2024.xlsx"
confirm file "output/ptr_district_2025.xlsx"
confirm file "output/ptr_hist_cumilla_2025.png"
display as result "Day 5 checks passed."

log close
* Run separately from this daily folder after completing the exercises:
* cd "project2025"
* do "do/00_master.do"
*==============================================================================
* End of file
*==============================================================================
