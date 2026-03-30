*Do File Assignment

clear all
set more off
use "final-data.dta", clear


*Cleaning
drop if missing(totalassets)
drop if totalassets<=0
encode stock, gen(firm_id)
gen date_num = date(enddate, "YMD")
format date_num %td
drop if missing(date_num)
duplicates tag firm_id date_num, gen(dup_fd)
xtset firm_id date_num

*Generate Used Variables
gen ebitda=ebit+depreciation
gen ebitda_ta=ebitda/totalassets
gen log_ta=ln(totalassets)
gen debt_ratio=totalliab/totalassets
gen cash_ta=cash/totalassets
gen re_ta=retainedearnings/totalassets
drop if missing(issuanceofstock, ebitda_ta, log_ta, debt_ratio, cash_ta, re_ta)
gen byte flag_bad_debt = (debt_ratio<0 | debt_ratio>2) if !missing(debt_ratio)

*Basic OLS Regression
reg issuanceofstock ebitda_ta log_ta cash_ta re_ta
estat hettest
regress issuanceofstock ebitda_ta log_ta cash_ta re_ta, vce(cluster firm_id)
estat vif


*Fixed Effects, controlling for firm and year
xtreg issuanceofstock ebitda_ta log_ta cash_ta re_ta, fe vce(cluster firm_id)


*Return on Assets (ROA)
gen roa = netincome/totalassets
regress issuanceofstock roa log_ta cash_ta re_ta
estat vif

*Issuance over TA for scale
gen issuance_scaled = issuanceofstock / totalassets
regress issuance_scaled ebitda_ta log_ta cash_ta re_ta
estat vif

regress issuance_scaled ebitda_ta log_ta cash_ta
estat vif

*Out of Sample Validation
set seed 23
gen u = runiform()
gen train = (u < 0.8)

regress issuance_scaled ebitda_ta cash_ta if train
predict yhat if !train
corr issuance_scaled yhat if !train

regress issuance_scaled ebitda_ta cash_ta
estat vif




regress issuance_scaled ebitda_ta cash_ta re_ta



