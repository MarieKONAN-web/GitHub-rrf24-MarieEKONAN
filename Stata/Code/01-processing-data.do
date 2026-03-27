* RRF 2024 - Processing Data Template	
*-------------------------------------------------------------------------------	
* Loading data
*-------------------------------------------------------------------------------  
* Set global

global data "/Users/kmydr/Documents/WGB couses Reproducible Research Fundamentals/Construction-Hands-on/Data/Raw"


	* Load TZA_CCT_baseline.dta
	 *use "${data}/", clear
	 
	* Load TZA_CCT_baseline.csv
	import delimited "${data}/TZA_CCT_baseline.csv", clear
	
*-------------------------------------------------------------------------------	
* Checking for unique ID and fixing duplicates
*------------------------------------------------------------------------------- 		

* I used the duplicates report command on the variables key and hhid to identify a suitable unique identifier. I selected key as the main ID because it contains no duplicates, while hhid presents duplicated observations.
	
	duplicates report key
	duplicates report hhid
	
	browse if hhid ==  1045 
	browse if hhid == 1607
	
	* Identify duplicates 
	ieduplicates key using "${outputs}/duplicates.xlsx", ///
					uniquevars(key) ///
					keepvars(_all) ///
					nodaily
					
				
*-------------------------------------------------------------------------------	
* Define locals to store variables for each level
*------------------------------------------------------------------------------- 							
	
	* IDs
	local ids key hhid	
	
	* Unit: household
	local hh_vars vid enid floor roof walls water enegry rel_head female_head ///
hh_size n_child_5 n_child_17 n_adult n_elder read sick food_cons ///
nonfood_cons farm ar_farm ar_farm_unit crop crop_other crop_prp ///
livestock_now livestock_before drought_flood crop_damage ///
trust_mem trust_lead assoc health duration submissionday

	
	* Unit: Household-memebr
	local hh_mem
	
	
	* define locals with suffix and for reshape
	foreach mem in `hh_mem' {
		
		local mem_vars 		
		local reshape_mem	
	}
		
	
*-------------------------------------------------------------------------------	
* Tidy Data: HH
*-------------------------------------------------------------------------------	

	preserve 
		
		* Keep HH vars
		keep `ids' `hh_vars'
		
		* Check if data type is string
		ds, has(type string)		
		
		* Fix data types 
		
		destring read, replace ignore("NA")
		destring ar_farm, replace ignore("NA")
		destring crop, replace ignore("NA")
		destring crop_prp , replace ignore("NA")
		
		* numeric should be numeric
		* dates should be in the date format
		* Categorical should have value labels 
		
				
		
		* Turn numeric variables with negative values into missings
		ds, has(type numeric)
		global numVars `r(varlist)'

		foreach numVar of global numVars {
			
		replace `numVar' = . if `numVar' < 0
		}	
		
		* Explore variables for outliers
		sum  `hh_vars', detail
		
		* dropping, ordering, labeling before saving
		drop 	???
				
		order 	 key hhid
		
		lab var hhid "Household ID"
        lab var hh_size "Household size"
        lab var food_cons "Food consumption"
        lab var nonfood_cons "Non-food consumption"
		
		isid key
		
		* Save data		
		iesave 	"${data}/Intermediate/hh_clean.dta", ///
				idvars(key)  version(18.0) replace ///
				report(path("${outputs}/hh_clean_report.csv") replace)  
		
	restore
	
*-------------------------------------------------------------------------------	
* Tidy Data: HH-member 
*-------------------------------------------------------------------------------*

	preserve 

		keep `ids' `mem_vars'

		* tidy: reshape tp hh-mem level 
		reshape long `reshape_mem', i(key) j(member)
		
		* clean variable names 
		rename *_ *
		
		* drop missings 
		drop if mi(`reshape_mem')
		
		* Cleaning using iecodebook
		// recode the non-responses to extended missing
		// add variable/value labels
		// create a template first, then edit the template and change the syntax to 
		// iecodebook apply
		iecodebook template 	using ///
								"${outputs}/hh_mem_codebook.xlsx"
								
		isid key					
		
		* Save data: Use iesave to save the clean data and create a report 
		iesave "${data}/Intermediate/hh_mem_clean.dta", ///
    idvars(key) ///
    version(18.0) replace ///
    report(path("${outputs}/hh_mem_clean_report.csv") replace)		
	restore			
	
*-------------------------------------------------------------------------------	
* Tidy Data: Secondary data
*------------------------------------------------------------------------------- 	
	
	* Import secondary data 
	???
	
	* reshape  
	reshape ???
	
	* rename for clarity
	rename ???
	
	* Fix data types
	encode ???
	
	* Label all vars 
	lab var district "District"
	???
	???
	???
	
	* Save
	keeporder ???
	
	save "${data}/Intermediate/???.dta", replace

	
****************************************************************************end!
	
