version 18.0
* District Education Report | Run from the project folder
confirm file "do/01_setup.do"
clear all
set more off
capture log close
global root "`c(pwd)'"
global year 2025
capture mkdir "log"
log using "$root/log/project_$year.log", text replace
do "$root/do/01_setup.do"
do "$root/do/02_import.do"
do "$root/do/03_clean.do"
do "$root/do/04_restructure.do"
do "$root/do/05_analysis.do"
do "$root/do/06_export.do"
log close
