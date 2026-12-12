version 18.0
use "clean/enrolment_clean.dta", clear
* TODO Compare girls before and after collapse by eiin. Sum available boys separately.
* Aggregate trained responses and valid responses from teacher_clean by eiin.
* Merge each summary 1:1 into institution_clean. Assert all match. Save clean/schools.dta.
* Remove this stop when the module is complete.
display as error "Exercise incomplete: 04_restructure"
exit 198
