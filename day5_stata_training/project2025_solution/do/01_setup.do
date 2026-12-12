version 18.0
foreach dir in clean output {
    capture mkdir "`dir'"
}
confirm file "raw/institution_$year.csv"
confirm file "raw/enrolment_$year.xlsx"
confirm file "raw/teacher_$year.dta"
