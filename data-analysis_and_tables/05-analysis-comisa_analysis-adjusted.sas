
/*
=======================================================================================================
- ADJUSTED ASSOCIATIONS =============================================================================
=======================================================================================================
*/

* Group;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		Group_id;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Obesity;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat 
		bmi_cat;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

/* Run Logistic Regressions with neighborhood factors*/
* ADI_continuous;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		ADI_NATRAN;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* ADI_2cat;
proc logistic data=WORK.COMISA_DAT;
	class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		ADI_2cat;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Wakability;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		NatiWalk_Index;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Greenery;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		Greenery_mean;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Air quality Index;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		AQI_reg;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Air pollution PM25;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_PM25;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Air pollution NO2;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_NO2;
run;

* Air pollution SO2;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_SO2;
		
    title "ADJUSTED ASSOCIATIONS";  
run;

* Noise pollution;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") Sex (ref="Male") race_cat (ref="0White") bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		noisePoll;
		
    title "ADJUSTED ASSOCIATIONS";  
run;