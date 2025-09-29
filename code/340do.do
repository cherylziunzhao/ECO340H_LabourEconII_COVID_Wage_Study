clear all
* Set directory 
cd "/Users/cherylz/Desktop/ECO340/340 THA"
* Open a log, save as .txt
log using "340log" , text replace
* Load data
use "1922lfs.dta", clear

******************************** PART1 *****************************************
* Generate dummy variables for the five educational groups
gen less_hs = (educ <= 1)
gen hs_grad = (educ == 2)
gen postsec = (educ == 3 | educ == 4)
gen bachelor = (educ == 5)
gen graduate = (educ == 6)
* Create a combined year-month numeric variable, e.g., 202003 for March 2020
gen ym = survyear*100 + survmnth
* Generate pre and post COVID-19 dummy
gen post_covid = ym >= 202003

* Dummy for living as couple
gen couple = (marstat == 1 | marstat == 2)
* Dummy for employed 
gen employed = (lfsstat == 1 | lfsstat == 2)
* Dummy for union membership 
gen union_member = (union == 1)
* Dummy for immigrant 
gen immigrant = (immig == 1 | immig == 2)
* Dummy for male 
gen male = (sex == 1)

preserve
* Collapse the data by education level and time relative to Covid
collapse (mean) hrlyearn couple employed union_member immigrant male, by(educ post_covid)
export excel using "340t1.xlsx", replace

******************************** PART2 *****************************************
restore 
* Emperical Framework: Different groups with different education levels are treated in the same period when lock down took place in Canada. 
* Dummy Variables for Year 
forvalues y = 2019/2022 {
    gen year_`y' = (survyear == `y')
}
* DID regression without clustering at age group level 
regress hrlyearn i.post_covid##i.less_hs employed union_member couple immigrant male i.year_* [aweight=fweight], robust
outreg2 using "340t2.xls", ctitle("`x'") se 2aster replace keep(1.post_covid 1.less_hs 1.post_covid#1.less_hs) addtext(FE, YES)
regress hrlyearn i.post_covid##i.hs_grad employed union_member couple immigrant male i.year_* [aweight=fweight], robust
outreg2 using "340t2.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.hs_grad 1.post_covid#1.hs_grad) addtext(FE, YES)
regress hrlyearn i.post_covid##i.postsec employed union_member couple immigrant male i.year_* [aweight=fweight], robust
outreg2 using "340t2.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.postsec 1.post_covid#1.postsec) addtext(FE, YES)
regress hrlyearn i.post_covid##i.bachelor employed union_member couple immigrant male i.year_* [aweight=fweight], robust
outreg2 using "340t2.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.bachelor 1.post_covid#1.bachelor) addtext(FE, YES)
regress hrlyearn i.post_covid##i.graduate employed union_member couple immigrant male i.year_* [aweight=fweight], robust
outreg2 using "340t2.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.graduate 1.post_covid#1.graduate) addtext(FE, YES)

* DID regression with clustering at age group level 
regress hrlyearn i.post_covid##i.less_hs employed union_member couple immigrant male i.year_* [aweight=fweight], vce(cluster age_12)
outreg2 using "340t3.xls", ctitle("`x'") se 2aster replace keep(1.post_covid 1.less_hs 1.post_covid#1.less_hs) addtext(FE, YES)
regress hrlyearn i.post_covid##i.hs_grad employed union_member couple immigrant male i.year_* [aweight=fweight], vce(cluster age_12)
outreg2 using "340t3.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.hs_grad 1.post_covid#1.hs_grad) addtext(FE, YES)
regress hrlyearn i.post_covid##i.postsec employed union_member couple immigrant male i.year_* [aweight=fweight], vce(cluster age_12)
outreg2 using "340t3.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.postsec 1.post_covid#1.postsec) addtext(FE, YES)
regress hrlyearn i.post_covid##i.bachelor employed union_member couple immigrant male i.year_* [aweight=fweight], vce(cluster age_12)
outreg2 using "340t3.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.bachelor 1.post_covid#1.bachelor) addtext(FE, YES)
regress hrlyearn i.post_covid##i.graduate employed union_member couple immigrant male i.year_* [aweight=fweight], vce(cluster age_12)
outreg2 using "340t3.xls", ctitle("`x'") se 2aster append keep(1.post_covid 1.graduate 1.post_covid#1.graduate) addtext(FE, YES)

******************************** PART3 *****************************************
* Generate a new categorical variable based on existing dummies and label them
gen educ_cat = .
replace educ_cat = 1 if less_hs == 1
replace educ_cat = 2 if hs_grad == 1
replace educ_cat = 3 if postsec == 1
replace educ_cat = 4 if bachelor == 1
replace educ_cat = 5 if graduate == 1
label define educ_cat 1 "Less than High School" 2 "High School Graduate" 3 "Post-Secondary" 4 "Bachelor's" 5 "Graduate"
label values educ_cat educ_cat
* Convert `ym` to a date variable to make it easier to subset the data
gen date = ym(survyear, survmnth)
format date %tm

* Subset the data to include only observations from November 2019 to January 2022
gen include_period = inrange(date, ym(2019,11), ym(2022,1))
save 340new.dta, replace

* Collapse the data within this period 
collapse (mean) hrlyearn if include_period, by(date educ_cat) 
* Plot the results for the selected period
twoway (connected hrlyearn date if educ_cat == 1, mcolor(black) msymbol(O)) ///
       (connected hrlyearn date if educ_cat == 2, mcolor(blue) msymbol(T)) ///
       (connected hrlyearn date if educ_cat == 3, mcolor(red) msymbol(S)) ///
       (connected hrlyearn date if educ_cat == 4, mcolor(orange) msymbol(D)) ///
       (connected hrlyearn date if educ_cat == 5, mcolor(purple) msymbol(d)) ///
       , xlabel(, grid valuelabel angle(45)) ylabel(, grid) legend(order(1 "Less than High School" 2 "High School Graduate" 3 "Post-Secondary" 4 "Bachelor's" 5 "Graduate") rows(1) position(12) size(small)) title("Figure 1:Hourly Earnings Trends by Education Level (2019–2022)") xtitle("Time") ytitle("Average Hourly Earnings") 

graph export "340g1.pdf", replace

******************************** PART4 *****************************************
* Male
use "340new.dta", clear
collapse (mean) hrlyearn if include_period, by(date educ_cat sex) 
keep if sex == 1
* Plot the results for the selected period
twoway (connected hrlyearn date if educ_cat == 1, mcolor(black) msymbol(O)) ///
       (connected hrlyearn date if educ_cat == 2, mcolor(blue) msymbol(T)) ///
       (connected hrlyearn date if educ_cat == 3, mcolor(red) msymbol(S)) ///
       (connected hrlyearn date if educ_cat == 4, mcolor(orange) msymbol(D)) ///
       (connected hrlyearn date if educ_cat == 5, mcolor(purple) msymbol(d)) ///
       , xlabel(, grid valuelabel angle(45)) ylabel(, grid) legend(order(1 "Less than High School" 2 "High School Graduate" 3 "Post-Secondary" 4 "Bachelor's" 5 "Graduate") rows(1) position(12) size(small)) title("Impact on Earnings For Male") xtitle("Time") ytitle("Average Hourly Earnings") name(g1, replace)
graph export "340g2.pdf", replace
* Female
use "340new.dta", clear
collapse (mean) hrlyearn if include_period, by(date educ_cat sex) 
keep if sex == 2
* Plot the results for the selected period
twoway (connected hrlyearn date if educ_cat == 1, mcolor(black) msymbol(O)) ///
       (connected hrlyearn date if educ_cat == 2, mcolor(blue) msymbol(T)) ///
       (connected hrlyearn date if educ_cat == 3, mcolor(red) msymbol(S)) ///
       (connected hrlyearn date if educ_cat == 4, mcolor(orange) msymbol(D)) ///
       (connected hrlyearn date if educ_cat == 5, mcolor(purple) msymbol(d)) ///
       , xlabel(, grid valuelabel angle(45)) ylabel(, grid) legend(order(1 "Less than High School" 2 "High School Graduate" 3 "Post-Secondary" 4 "Bachelor's" 5 "Graduate") rows(1) position(12) size(small)) title("Impact on Earnings For Female") xtitle("Time") ytitle("Average Hourly Earnings") name(g2, replace)
graph export "340g3.pdf", replace
* Combine the two graphs above into one
net install grc1leg,from( http://www.stata.com/users/vwiggins/)
grc1leg g1 g2 , legendfrom(g1) title("Figure 2:Gender-Specific Earnings by Education: A Comparative View")

log close
