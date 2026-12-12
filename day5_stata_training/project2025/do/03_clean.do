version 18.0
use "clean/institution_imp.dta", clear
* TODO Remove exact duplicates. Review the two EIIN conflicts and document the provisional choice.
* Recode missing values, harmonise school type and flag large schools. Check isid eiin.
* Save institution_clean.dta. Clean enrolment_imp and teacher_imp separately.
* Target 240 schools, 1,200 grades and 4,317 teachers. See Day 1 and Day 2.
* Remove this stop when the module is complete.
display as error "Exercise incomplete: 03_clean"
exit 198
