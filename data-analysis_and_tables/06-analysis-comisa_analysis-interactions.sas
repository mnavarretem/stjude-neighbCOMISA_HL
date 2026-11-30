/*
=======================================================================================================
- INTERACTION ADJUSTED ASSOCIATIONS ===================================================================
- AGE, GENDER, RACE, OBESITY        ===================================================================
=======================================================================================================
*/

/* Run Interaction Logistic Regressions*/

* Obesity;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") bmi_cat (ref="0normal") 
		race_cat (ref="0White") Sex (ref="Male")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat
		bmi_cat Group_id bmi_cat*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;


/* Run Univariate Logistic Regressions with neighborhood factors*/
* ADI_continuous;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") 
		race_cat (ref="0White") Sex (ref="Male")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat
		ADI_NATRAN Group_id ADI_NATRAN*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* ADI_2cat;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr") ADI_2cat (ref="0mid_Lo") 
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")=Age Sex race_cat bmi_cat
		ADI_2cat Group_id ADI_2cat*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Wakability;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		NatiWalk_Index Group_id NatiWalk_Index*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Greenery;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		Greenery_mean Group_id Greenery_mean*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Air quality Index;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		AQI_reg Group_id AQI_reg*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Air quality Index;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		AQI_euc Group_id AQI_euc*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Air pollution PM25;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_PM25 Group_id airPoll_PM25*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Air pollution NO2;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_NO2 Group_id airPoll_NO2*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Air pollution SO2;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		airPoll_SO2 Group_id airPoll_SO2*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;

* Noise pollution;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")
		race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") / param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		noisePoll Group_id noisePoll*Group_id;
		
    title "INTERACTION ADJUSTED ASSOCIATIONS";
run;
