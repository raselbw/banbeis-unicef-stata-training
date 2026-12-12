*==============================================================================
* BANBEIS-UNICEF Training on STATA | Day 3 (6 December 2026)
* File    : day3_all_commands.do
* Purpose : Every command from the Day 3 Participant Notes (Sessions 1-4),
*           in the same order and with the same topic numbers.
* Needs   : clean/school_panel_2024_2025.dta   (made on Day 2)
*           clean/teacher_2025_stage1.dta      (made on Day 1)
*           clean/enrolment_2025_stage1.dta    (made on Day 1)
*           raw/intro_hs0.dta
*           (BANBEIS-style files are made-up training data)
* Version : Stata 18
* Run from the daily folder containing raw/, clean/ and do/. Save open work first.
*             The numbers after // are the results you should see.
*==============================================================================

version 18.0                       // run as Stata 18
confirm file "raw/institution_2025.csv"
foreach folder in clean log output {
    capture mkdir "`folder'"
}
clear all                        // start with empty memory
set more off                     // do not stop when the screen is full
capture log close                // close any open log

log using "log/day3_all_commands.log", replace text   // start the log


*##############################################################################
* SESSION 1  Descriptive statistics
*##############################################################################

*--- S1.1 The school file for today --------------------------------------------
use "clean/school_panel_2024_2025.dta", clear   // Day 2 output: 476 rows
keep if year == 2025                            // 2025 only: 240 schools
capture drop flag_big                           // remove the old flag if it is there
gen flag_big = total_students > 5000 & !missing(total_students)   // 1 school
label variable flag_big "Very large school (check)"
isid eiin
assert _N == 240
save "clean/schools_2025_day3.dta", replace     // today's school file

*--- S1.2 summarize ------------------------------------------------------------
summarize total_students total_teachers ptr     // N, mean, SD, min, max
* total_students: N 234, mean 808.2, max 25,480
* total_teachers: N 235, mean 18.1
* ptr           : N 230, mean 52.1, max 3,185

*--- S1.3 summarize, detail ----------------------------------------------------
summarize total_students, detail                // percentiles, skewness, kurtosis
* median (50%) 678; 25% 475; 75% 865; skewness 14.26

*--- S1.4 tabstat --------------------------------------------------------------
tabstat total_students total_teachers ptr, statistics(n mean median sd min max) columns(statistics) format(%9.1f)
tabstat total_students, statistics(p25 p75 iqr range variance skewness kurtosis)
* IQR 390; range 25,351

*--- S1.5 Mode -----------------------------------------------------------------
egen mode_teachers = mode(total_teachers)       // the most common value
summarize mode_teachers                         // 19 teachers (18 schools)
drop mode_teachers                              // we do not need it now

*--- S1.6 Mean, median and an extreme value -----------------------------------
tabstat total_students, statistics(n mean median sd skewness)              // mean 808.2, median 678
tabstat total_students if flag_big == 0, statistics(n mean median sd skewness)   // mean 702.3, median 671
tabstat ptr if flag_big == 0, statistics(n mean median sd)                 // N 229, mean 38.4, median 37.3

*--- S1.7 Correlation (hs0 data) ----------------------------------------------
use "raw/intro_hs0.dta", clear                  // 200 students
correlate read write math science               // N 195 (science has 5 missing)
* read-write 0.60; read-math 0.65; math-science 0.62
pwcorr read write math science, sig obs         // each pair uses all its records
* read-math 0.66 (N 200); read-science 0.62 (N 195)

*--- S1.8 Correlation with an extreme value -----------------------------------
use "clean/schools_2025_day3.dta", clear
correlate total_students total_teachers                  // r = 0.08 (N 230)
correlate total_students total_teachers if flag_big == 0 // r = 0.87 (N 229)

*--- S1.9 Statistics by group --------------------------------------------------
tabstat ptr if flag_big == 0, by(school_type2) statistics(n mean median sd)
* government: N 38, mean 40.4; non-government: N 191, mean 38.1
bysort district: summarize ptr if flag_big == 0
* Cumilla 37.8; Gazipur 38.1; Mymensingh 39.4 (mean of school PTRs)


*##############################################################################
* SESSION 2  Frequency tables, cross-tabs and missing values
*##############################################################################

*--- S2.1 One-way tables -------------------------------------------------------
use "clean/schools_2025_day3.dta", clear
tabulate school_type2                           // government 39, non-government 201
tab1 district inst_level                        // one table for each variable

*--- S2.2 Two-way tables and percentages --------------------------------------
tabulate district school_type2                  // counts only
tabulate district school_type2, row             // % of each district (row adds to 100)
* government: Cumilla 12.0%, Gazipur 14.6%, Mymensingh 21.7%
tabulate district school_type2, column          // % of each school type (column adds to 100)
tabulate district school_type2, cell            // % of all 240 schools
tabulate district school_type2, row chi2        // chi2(2) = 2.96, p = 0.228

*--- S2.3 tab2: many pairs at once ---------------------------------------------
tab2 district school_type2 inst_level           // 3 two-way tables

*--- S2.4 table: counts and sums in one table ---------------------------------
table (district) (school_type2), statistic(frequency) statistic(total total_students)
collect export "output/district_type.docx", replace
* Cumilla govt 9 schools, 5,845 students; Mymensingh non-govt 65 schools, 69,335 students

*--- S2.5 Missing values in tables ---------------------------------------------
tabulate electricity                            // missing is NOT shown: N 234
tabulate electricity, missing                   // Yes 216, No 18, Unknown 6
tabulate district electricity, row              // Cumilla 90.4% yes, Gazipur 92.5%, Mymensingh 93.8%

*--- S2.6 misstable ------------------------------------------------------------
misstable summarize total_students total_teachers ptr electricity year_established
misstable patterns total_students total_teachers electricity
misstable tree total_students total_teachers

*--- S2.7 Teachers: sex and training -------------------------------------------
use "clean/teacher_2025_stage1.dta", clear      // 4,317 teachers
tabulate sex                                    // 7 different spellings
gen sex2 = upper(substr(strtrim(sex), 1, 1))    // first letter, capital: "F" or "M"
tabulate sex sex2                               // check: every spelling goes to one group
tabulate sex2                                   // F 1,301; M 3,016
tabulate sex2 trained, row chi2                 // F 74.48% trained; M 75.77%; p = 0.366
tabulate highest_qual sex2, column              // qualification by sex

*--- S2.8 Enrolment: boys and girls by grade -----------------------------------
use "clean/enrolment_2025_stage1.dta", clear    // 1,200 rows
collapse (sum) boys girls, by(grade)            // one row per grade (missing are left out)
gen girls_pct = 100 * girls / (boys + girls)    // girls as % of students
format girls_pct %5.1f
list, noobs                                     // girls 51.7% to 52.7% in each grade


*##############################################################################
* SESSION 3  Group summaries and graphs
*##############################################################################

*--- S3.1 statsby --------------------------------------------------------------
use "clean/schools_2025_day3.dta", clear
statsby mean=r(mean) n=r(N), by(district) clear: summarize ptr if flag_big == 0
list                                            // Cumilla 37.8, Gazipur 38.1, Mymensingh 39.4

*--- S3.2 District PTR: the right way ------------------------------------------
use "clean/schools_2025_day3.dta", clear
drop if flag_big == 1                           // 1 school out (needs checking)
drop if missing(total_students, total_teachers) // 10 schools out (no PTR)
collapse (sum) total_students total_teachers (count) n_schools = total_students, by(district)
gen ptr_district = total_students / total_teachers   // all pupils / all teachers
format ptr_district %5.1f
list                                            // Cumilla 37.9, Gazipur 38.5, Mymensingh 39.9
save "clean/district_ptr_2025.dta", replace

*--- S3.3 Upazila PTR ----------------------------------------------------------
use "clean/schools_2025_day3.dta", clear
drop if flag_big == 1 | missing(total_students, total_teachers)
collapse (sum) total_students total_teachers, by(district upazila)
gen ptr_upazila = total_students / total_teachers
format ptr_upazila %5.1f
gsort -ptr_upazila                              // highest first
list district upazila ptr_upazila               // 13 upazilas: Bhaluka 42.8 ... Kapasia 33.8

*--- S3.4 Histogram ------------------------------------------------------------
use "clean/schools_2025_day3.dta", clear
histogram ptr if flag_big == 0, frequency title("Pupil-teacher ratio, 2025") xtitle("PTR")
graph export "output/g1_ptr_histogram.png", replace width(1800)

*--- S3.5 Bar chart ------------------------------------------------------------
graph bar (sum) total_students if flag_big == 0, over(district) ///
    title("Students by district, 2025") ytitle("Students") blabel(bar, format(%9.0fc)) ///
    bar(1, color(navy))                         // colour of the bars
graph export "output/g2_students_district.png", replace width(1800)
* bars: Cumilla 50,996; Gazipur 55,017; Mymensingh 57,620

*--- S3.6 Box plot -------------------------------------------------------------
graph box ptr if flag_big == 0, over(school_type2) title("PTR by school type, 2025")
graph export "output/g3_ptr_box.png", replace width(1800)

*--- S3.7 Pie chart ------------------------------------------------------------
graph pie, over(school_type2) plabel(_all percent, format(%4.1f)) title("Schools by type, 2025")
graph export "output/g4_type_pie.png", replace width(1800)
* government 16.3%, non-government 83.8%

*--- S3.8 Graph for each group: by() -------------------------------------------
histogram ptr if flag_big == 0, frequency by(district) xtitle("PTR")
graph export "output/g5_ptr_by_district.png", replace width(1800)

*--- S3.9 Stacked bar: boys and girls by grade ---------------------------------
use "clean/enrolment_2025_stage1.dta", clear
graph bar (sum) boys girls, over(grade) stack ///
    legend(label(1 "Boys") label(2 "Girls")) title("Students by grade and sex, 2025")
graph export "output/g6_grade_sex.png", replace width(1800)

*--- S3.10 Line graph: two years ------------------------------------------------
use "clean/school_panel_2024_2025.dta", clear
collapse (sum) enrol_total, by(district year)   // 6 rows
list                                            // Cumilla 48,955 -> 52,658
twoway (connected enrol_total year if district == "Cumilla")    ///
       (connected enrol_total year if district == "Gazipur")    ///
       (connected enrol_total year if district == "Mymensingh"), ///
       legend(order(1 "Cumilla" 2 "Gazipur" 3 "Mymensingh"))    ///
       xlabel(2024 2025) title("Enrolment by district") ytitle("Students")
graph export "output/g7_enrol_trend.png", replace width(1800)


*##############################################################################
* SESSION 4  Exporting results and a short analysis
*##############################################################################
* Stata 18 style: put text and numbers in parentheses, e.g. A1=("Mean").

*--- S4.1 putexcel: one result in one cell -------------------------------------
use "clean/schools_2025_day3.dta", clear
putexcel set "output/day3_tables.xlsx", sheet("summary") replace   // new file
putexcel A1=("Indicator") B1=("N") C1=("Mean") D1=("Median")
summarize ptr if flag_big == 0, detail          // results are kept in r()
putexcel A2=("PTR") B2=(r(N)) C2=(r(mean)) D2=(r(p50))
summarize total_students if flag_big == 0, detail
putexcel A3=("Students per school") B3=(r(N)) C3=(r(mean)) D3=(r(p50))

*--- S4.2 putexcel: a whole table (matrix) -------------------------------------
tabulate district school_type2, matcell(freq)   // counts saved in matrix "freq"
matrix list freq                                // 3 rows x 2 columns
putexcel set "output/day3_tables.xlsx", sheet("district_type") modify   // add a sheet
putexcel A1=("District") B1=("Government") C1=("Non-government")
putexcel A2=("Cumilla") A3=("Gazipur") A4=("Mymensingh")
putexcel B2=matrix(freq)                        // the numbers start in B2

*--- S4.3 export excel: a small data file --------------------------------------
use "clean/district_ptr_2025.dta", clear
export excel using "output/day3_tables.xlsx", sheet("district_ptr", replace) firstrow(variables)

*--- S4.4 A loop: the same table for many variables ---------------------------
use "clean/schools_2025_day3.dta", clear
foreach v of varlist district school_type2 inst_level {
    tabulate `v', matcell(f)                    // counts for this variable
    putexcel set "output/day3_tables.xlsx", sheet("`v'") modify
    putexcel A1=("`v'") B1=("Number")           // headings
    putexcel B2=matrix(f)                       // counts
    levelsof `v', local(cats)                   // the category names
    local r = 2                                 // start in row 2
    foreach c of local cats {
        putexcel A`r'=("`c'")                   // write one name
        local r = `r' + 1                       // next row
    }
}

* S4.5 Build a short Word report from the same data and graph.
use "clean/district_ptr_2025.dta", clear
putdocx begin
putdocx paragraph, style(Title)
putdocx text ("Pupil-teacher ratios by district, 2025")
putdocx table ratios = data(district n_schools total_students total_teachers ptr_district), varnames
putdocx paragraph
putdocx text ("Each ratio uses total pupils and teachers in the same eligible schools. We exclude the flagged school and incomplete pairs.")
putdocx paragraph
putdocx image "output/g1_ptr_histogram.png", width(5)
putdocx save "output/day3_report.docx", replace
* Fixed training data checks. Revisit these targets if you change the inputs.
assert _N == 3
assert abs(ptr_district - 50996/1345) < .001 if district == "Cumilla"
confirm file "output/day3_tables.xlsx"
confirm file "output/day3_report.docx"
confirm file "output/district_type.docx"
display as result "Day 3 checks passed."

log close                                       // close the log
*==============================================================================
* End of file
*==============================================================================
