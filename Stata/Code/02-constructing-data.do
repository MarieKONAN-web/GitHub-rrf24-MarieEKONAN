* RRF 2024 - Construction Data Template	
*-------------------------------------------------------------------------------	
* Data construction: HH 
*------------------------------------------------------------------------------- 
	// Load household-level data (HH)
	use "${data}/Intermediate/TZA_CCT_HH.dta", clear
	
	global data "/Users/kmydr/Documents/WGB couses Reproducible Research Fundamentals/Construction-Hands-on/Data"
		* Load TZA_CCT_baseline.csv
	import delimited "${data}/Intermediate/TZA_CCT_HH.csv", clear
	
	
	
	
	// Exercise 1: Plan construction outputs ----
		// Plan the following outputs:
			// 1. Area in acres.
			// 2. Household consumption (food and nonfood) in USD.
			// 3. Any HH member sick.
			// 4. Any HH member can read or write.
			// 5. Average sick days.
			// 6. Total treatment cost in USD.
			// 7. Total medical facilities.
			
			
	
	// Exercise 2: Standardize conversion values ----
		// Define standardized conversion values:
			// 1. Conversion factor for acres.
				// Equal to area farm if unit is acres, 
				// otherwise multiplied by value of hectare in acres
			// 2. USD conversion factor.
			
	* Area in acres.		
	
		global acre_conv 2.47
	
	di $acre_conv
	
	generate   area_acre = ar_farm  if ar_farm_unit == "Acre" , after(ar_farm)
	
	replace   area_acre = ar_farm * $acre_conv if ar_farm_unit == "Hectare" 
	
	lab var	area_acre "Farm area in acres"
	
	* Consumption in usd
	global usd 2300
	
	foreach cons_var in food_cons nonfood_cons {
		
		* Save labels 
		local `cons_var'_lab: variable label `cons_var'
		
		* generate vars
		gen `cons_var'_usd = `cons_var'/ $usd , after(`cons_var')
		
		* apply labels to new variables
		lab var `cons_var'_usd " `cons_var'_lab (USD)"
		
	}
	
	// Exercise 3: Handle outliers ----
		// you can use custom Winsorization function to handle outliers.
		ssc install winsor2

	local winvars food_cons nonfood_cons area_acre
	
	foreach win_var of local winvars {
		
		local `win_var'_lab: variable label `win_var'
		
		winsor2 	`win_var', cuts(0 95) suffix(_w)
		order 	`win_var'_w, after(`win_var')
		lab var `win_var'_w "``win_var'_lab' (Winsorized 0.05)"
		
	}
	
	// Save tempfile  	
	
	save "${data}/Intermediate/TZA_CCT_HH.dta", replace
*-------------------------------------------------------------------------------	
* Data construction: HH - mem
*------------------------------------------------------------------------------- 	
	// Exercise 4.1: Create indicators at household level ----
		// Instructions:
			// Collapse HH-member level data to HH level.
			// Plan to create the following indicators:
				// 1. Any member was sick.
				// 2. Any member can read/write.
				// 3. Average sick days.
				// 4. Total treatment cost in USD.
	use "${data}/Intermediate/TZA_CCT_HH.dta", clear
	
	
	collapse (max) any_sick = sick ///
         (max) any_read = read ///
         (mean) avg_sick_days = duration ///
         (sum) total_food_usd = food_cons_usd ///
         (sum) total_nonfood_usd = nonfood_cons_usd, by(vid)
				
	replace total_food_usd = 0 if mi(total_food_usd)
    replace total_nonfood_usd = 0 if mi(total_nonfood_usd)	
	
				//Cost in USD
	gen total_cost_usd = total_food_usd + total_nonfood_usd
 lab var total_cost_usd "Total consumption cost (USD)"

				// Add labels	
				
lab var any_sick "Any household member was sick"
lab var any_read "Any household member can read/write"
lab var avg_sick_days "Average sick days per household"

	
	drop treat_cost

				// Save tempfile  
	save "${data}/Intermediate/TZA_CCT_HH_men.dta", replace
	
*-------------------------------------------------------------------------------	
* Data construction: merge all hh datasets
*------------------------------------------------------------------------------- 	
		use "${data}/Intermediate/TZA_CCT_HH.dta", clear 

	// Exercise 5: Merge HH and HH-member data ----
		// Instructions:
			// Merge the household-level data with the HH-member level indicators.
	merge m:1 vid using "${data}/Intermediate/TZA_CCT_HH_men.dta", assert(3) nogen 
			
			// Merge hh and member data with the treatment data, ensure the treatment status is included in the final dataset.
			
			import delimited "${data}/Raw/treat_status.csv", clear
			tempfile treat
            save `treat'
			
			use "${data}/Intermediate/TZA_CCT_HH.dta", clear
            merge m:1 vid using `treat'
					
 	*merge 1:1 using ${data}/Intermediate/TZA_CCT_Treatment.dta", assert(3) nogen 

	
			//Save data
	save "${data}/Final/TZA_CCT_HH_F.dta", replace

*-------------------------------------------------------------------------------	
* Data construction: Secondary data
*------------------------------------------------------------------------------- 	
	use "${data}/Intermediate/TZA_amenity_tidy.dta", clear
	
	// Exercise 4.2: Data construction: Secondary data ----
		// Instructions:
			// Calculate the total number of medical facilities by summing relevant columns.
			// Apply appropriate labels to the new variables created.
			
	egen ??? = ???(??? ???)
	lab var ??? ???
	
	// Exercise 6: Save final dataset ----
		// Instructions:
			// Only keep the variables you will use for analysis.
			// Save the final dataset for further analysis.
			// Save both the HH dataset and the secondary data.

			//Save data
	save "${data}/Final/TZA_amenity_analysis.dta", replace

	
*************************************************************************** end!
	import delimited "${data}/Raw/treat_status.csv", clear
