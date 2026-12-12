*==============================================================================
* BANBEIS-UNICEF Training on STATA | Day 4 (7 December 2026)
* File    : day4_all_commands.do
* Purpose : Every command from the Day 4 Participant Notes (Sessions 1-4),
*           in the same order and with the same topic numbers.
* Needs   : clean/schools_2025_day3.dta        (made on Day 3)
*           clean/school_panel_2024_2025.dta   (made on Day 2)
*           clean/teacher_2025_stage1.dta      (made on Day 1)
*           raw/intro_hs0.dta, raw/timeseries_ppi.dta (Katchova)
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

log using "log/day4_all_commands.log", replace text   // start the log


*##############################################################################
* SESSION 1  Regression logic and simple linear models
*##############################################################################

*--- S1.1 A first example (hs0) ------------------------------------------------
use "raw/intro_hs0.dta", clear                  // 200 students
pwcorr write read, sig obs                      // r = 0.60, N 200
twoway (scatter write read) (lfit write read)   // points and the straight line
regress write read                              // slope 0.55, constant 23.96, R2 0.36

*--- S1.2 predict --------------------------------------------------------------
predict write_hat                               // predicted writing score
predict write_res, residuals                    // observed - predicted
list id read write write_hat write_res in 1/5   // compare observed and predicted
summarize write write_hat write_res             // mean residual = 0

*--- S1.3 School data: teachers and students -----------------------------------
use "clean/schools_2025_day3.dta", clear        // 240 schools (Day 3 file)
pwcorr total_teachers total_students if flag_big == 0, sig obs   // r = 0.87, N 229
regress total_teachers total_students if flag_big == 0
* students: 0.0179 (p < 0.001); constant 5.54; R2 0.757; N 229
* 100 more students -> about 1.8 more teachers
predict teach_hat if e(sample)                  // predicted teachers
list eiin total_students total_teachers teach_hat in 1/5
twoway (scatter total_teachers total_students if flag_big == 0) ///
       (lfit total_teachers total_students if flag_big == 0),   ///
       title("Teachers and students, 2025") ytitle("Teachers") xtitle("Students")
graph export "output/d4_g1_scatter.png", replace width(1800)


*##############################################################################
* SESSION 2  Multiple regression and categorical predictors
*##############################################################################

*--- S2.1 Text categories into numbers -----------------------------------------
use "clean/schools_2025_day3.dta", clear
encode school_type2, gen(type)                  // 1 government, 2 non-government
encode inst_level, gen(level)                   // 1 School and College, 2 Secondary
encode district, gen(dist)                      // 1 Cumilla, 2 Gazipur, 3 Mymensingh
label list type level dist                      // check the codes

*--- S2.2 Simple and multiple models -------------------------------------------
regress total_teachers total_students if flag_big == 0
estimates store m1                              // keep the results as m1
regress total_teachers total_students i.type i.level i.dist if flag_big == 0
estimates store m2                              // keep the results as m2
testparm i.dist                                 // do districts matter together? F(2,223) = 0.63, p = 0.534
* students 0.0145; non-government +0.32 (p 0.549); Secondary -4.95 (p < 0.001)
* Gazipur -0.34; Mymensingh -0.55; R2 0.819; adj. R2 0.815; N 229

*--- S2.3 Change the reference category ----------------------------------------
regress total_teachers total_students ib2.type i.level i.dist if flag_big == 0
* now the base is non-government: government -0.32 (same size, other sign)

*--- S2.4 Compare models -------------------------------------------------------
estimates table m1 m2, b(%9.4f) se stats(N r2 r2_a)
* students: 0.0179 (m1) -> 0.0145 (m2)

*--- S2.5 Omitted variable: hs0 example ----------------------------------------
use "raw/intro_hs0.dta", clear
regress write read                              // read 0.55
regress write read math                         // read 0.31, math 0.40


*##############################################################################
* SESSION 3  Diagnostics and model checks
*##############################################################################

*--- S3.1 Fit the model again --------------------------------------------------
use "clean/schools_2025_day3.dta", clear
encode school_type2, gen(type)
encode inst_level, gen(level)
encode district, gen(dist)
regress total_teachers total_students i.type i.level i.dist if flag_big == 0

*--- S3.2 Multicollinearity ----------------------------------------------------
estat vif                                       // all below 1.5; mean VIF 1.35

*--- S3.3 Residual pattern -----------------------------------------------------
rvfplot, yline(0)                               // residuals vs fitted values
graph export "output/d4_g2_rvfplot.png", replace width(1800)
estat hettest                                   // chi2(1) = 3.93, p = 0.048: spread not quite equal

*--- S3.4 Information criteria -------------------------------------------------
estat ic                                        // AIC 1158.4, BIC 1179.0
quietly regress total_teachers total_students if flag_big == 0
estat ic                                        // AIC 1217.7, BIC 1224.5 (higher = worse)

*--- S3.5 Unusual and influential schools --------------------------------------
regress total_teachers total_students i.type i.level i.dist if flag_big == 0
predict rstu if e(sample), rstudent             // externally studentized residual
predict cook if e(sample), cooksd               // Cook's distance
predict lev  if e(sample), leverage             // leverage
list eiin district total_students total_teachers rstu if abs(rstu) > 3 & !missing(rstu)
* 1 school: EIIN 129979 (Gazipur)
count if cook > 4/e(N) & !missing(cook)          // 10 schools; largest Cook's D 0.09
lvr2plot                                        // leverage vs residual squared
graph export "output/d4_g3_lvr2plot.png", replace width(1800)

*--- S3.6 What one bad record does ---------------------------------------------
regress total_teachers total_students i.type i.level i.dist   // with the big school: N 230
* students 0.0001 (p 0.598); R2 0.485 -> the link with students disappears
predict cook_all, cooksd
summarize cook_all                              // max about 855 (the big school)

*--- S3.7 Missing values change the sample -------------------------------------
regress total_teachers total_students i.type i.level i.dist if flag_big == 0
count if e(sample)                              // 229
regress total_teachers total_students i.type i.level i.dist electricity if flag_big == 0
count if e(sample)                              // 223: 6 schools have no electricity value
gen in_m3 = e(sample)                           // mark this sample
regress total_teachers total_students i.type i.level i.dist if in_m3 == 1
* same 223 schools: now the two models can be compared fairly

*--- S3.8 Robust standard errors -----------------------------------------------
regress total_teachers total_students i.type i.level i.dist if flag_big == 0, vce(robust)
* same coefficients; SE for students 0.0007 -> 0.0008


*##############################################################################
* SESSION 4  Other model families and reporting results
*##############################################################################

*--- S4.1 Logistic regression: a yes/no outcome --------------------------------
use "clean/teacher_2025_stage1.dta", clear      // 4,317 teachers
gen sex2 = upper(substr(strtrim(sex), 1, 1))    // F or M (as on Day 3)
assert inlist(sex2,"F","M")
gen female = (sex2 == "F")                      // 1 female, 0 male
gen trained_yes = (trained == 1) if !missing(trained)   // 1 yes, 0 no
tabulate trained trained_yes, missing           // check the new variable
logit trained_yes i.female                      // female -0.069 (p 0.366); N 4,302
logistic trained_yes i.female                   // odds ratio 0.93
margins female                                  // male 75.8%, female 74.5% trained

*--- S4.2 Panel model: the same schools in two years ---------------------------
use "clean/school_panel_2024_2025.dta", clear   // 476 rows
drop if total_students > 5000 & !missing(total_students)   // the big school's 2025 row
destring eiin, gen(school_id)                   // number id for xtset
xtset school_id year                            // panel: school and year
xtdescribe                                      // 240 schools: 235 with 2 years, 5 with 1
xtsum total_students                            // SD overall 332.1, between 330.5, within 15.1
regress total_students i.year                   // pooled: 2025 +27.5 (p 0.371)
xtreg total_students i.year, fe                 // fixed effects: 2025 +23.7 (p < 0.001)
estimates store fe                              // keep FE results
xtreg total_students i.year, re                 // random effects: 2025 +23.7 (p < 0.001)
estimates store re                              // keep RE results
hausman fe re                                   // chi2(1) about 0.65, p about 0.42: insufficient evidence against RE
* (FE and RE give almost the same result here; see the trainer study note)

*--- S4.3 Time-series model: one series over time ------------------------------
use "raw/timeseries_ppi.dta", clear             // producer price index, 169 quarters
tsset t                                         // time variable (quarters)
tsline ppi                                      // the level goes up over time
tsline D.ppi                                    // the change from the last quarter
dfuller ppi, trend lags(0)                      // p = 0.966: cannot reject a unit root
dfuller D.ppi, drift lags(0)                    // p < 0.001: stationary -> use d = 1
ac D.ppi                                        // autocorrelation graph
pac D.ppi                                       // partial autocorrelation graph
corrgram D.ppi, lags(12)                        // the same numbers in a table
arima ppi, arima(1,1,1)                         // AR(1) 0.72, MA(1) -0.25; N 168
estat ic                                        // AIC 393.2, BIC 405.7
arima ppi, arima(2,1,3)                         // a bigger model
estat ic                                        // AIC 390.4, BIC 412.3
quietly arima ppi, arima(1,1,1)                 // back to the simpler model
predict res, residuals                          // one-step residuals
wntestq res                                     // white-noise test (about Q = 60, p = 0.02)
summarize t                                     // last time point
local last = r(max)
tsappend, add(4)                                // add 4 empty future quarters
local first = `last' + 1
predict ppi_f, y dynamic(`first')            // forecast the level of ppi
list t ppi ppi_f in -6/l                        // last 2 observed + 4 forecasts (about 103.0 to 102.9)

*--- S4.4 Export a regression table with putexcel ------------------------------
* outreg2 and esttab are user-written (need internet installation): we use putexcel
use "clean/schools_2025_day3.dta", clear
encode school_type2, gen(type)
encode inst_level, gen(level)
encode district, gen(dist)
regress total_teachers total_students i.type i.level i.dist if flag_big == 0
matrix res = r(table)'                          // turn the results table
matrix res = res[1..., 1..6]                    // keep b, se, t, p, CI low, CI high
putexcel set "output/day4_regression.xlsx", sheet("model2") replace
putexcel A1=("Variable") B1=("Coef.") C1=("Std. Err.") D1=("t") E1=("P>|t|") F1=("95% CI low") G1=("95% CI high")
putexcel B2=matrix(res)                         // the numbers
local names : rownames res                      // the row names
local r = 2
foreach nm of local names {
    putexcel A`r'=("`nm'")                      // one name per row
    local r = `r' + 1
}
putexcel A`r'=("N") B`r'=(e(N))                 // number of schools
local r = `r' + 1
putexcel A`r'=("R-squared") B`r'=(e(r2))        // goodness of fit

*--- S4.5 Save the model -------------------------------------------------------
estimates save "output/day4_model2", replace    // model results (.ster file)
* later: estimates use "output/day4_model2"  then  estimates replay

* Fixed training data checks. Revisit these targets if you change the inputs.
assert e(N) == 229
confirm file "output/day4_model2.ster"
confirm file "output/day4_regression.xlsx"
display as result "Day 4 checks passed."

log close                                       // close the log
*==============================================================================
* End of file
*==============================================================================
