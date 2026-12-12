District Education Report 2025  |  Stata 18
Set the working directory to this folder and run do "do/00_master.do".
Save any open data first. Close exported workbooks before rerunning.
The files in raw/ must remain unchanged. Only use the supplied 2025 cohort for these checks.
Worked solution
Review clean/eiin_review.dta. The exercise provisionally keeps mixed-case names in the two disputed pairs. Confirm against source records before real reporting.
Schools with missing counts, nonpositive teacher counts or flagged size are excluded from PTR only. Use available girls and boys separately. Exclude missing training and electricity responses from their own denominators.
Check output/district_report_2025.xlsx, output/ptr_district_2025.png and log/project_2025.log.
