version 18.0
use "clean/district_report.dta", clear
local file "output/district_report_$year.xlsx"
putexcel set "`file'", sheet("indicators") replace
putexcel A1=("District") B1=("Schools") C1=("PTR") D1=("Girls %") E1=("Trained %") F1=("Electricity %"), bold
mkmat schools ptr girls_pct trained_pct electricity_pct, matrix(results)
putexcel B2=matrix(results)
forvalues i=1/4 {
    local row = `i'+1
    putexcel A`row'=(district[`i'])
}
putexcel C2:F5, nformat(number_d1)
putexcel A5:F5, bold
putexcel A7=("PTR uses 229 schools with paired counts, excluding the flagged school.")
putexcel A8=("Girls and boys use available counts. Training and electricity use valid responses.")
putexcel A9=("The total row uses pooled counts. Source: 2025 training data.")
export excel using "`file'", sheet("counts", replace) firstrow(variables)
graph bar (asis) ptr if district != "Total", over(district) blabel(bar, format(%5.1f)) ///
    title("Pupils per teacher by district, $year") ytitle("Pupils per teacher") bar(1,color(navy))
graph export "output/ptr_district_$year.png", width(1800) replace
