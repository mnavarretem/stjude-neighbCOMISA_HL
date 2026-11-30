/*
=======================================================================================================
- UNIVARIATE ASSOCIATIONS =============================================================================
=======================================================================================================
*/

/* Run Univariate Logistic Regressions*/

* Group;
proc logistic data=WORK.COMISA_DAT;
	class Group_id (ref="0contr")/ param=ref;
	model comisa_cat(event="1")=Group_id;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Age;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=Age;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Sex;
proc logistic data=WORK.COMISA_DAT;
	class Sex (ref="Male")/ param=ref;
	model comisa_cat(event="1")=Sex;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Race;
proc logistic data=WORK.COMISA_DAT;
	class race_cat (ref="0White")/ param=ref;
	model comisa_cat(event="1")=race_cat;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* bmi;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=BMI;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Obesity;
proc logistic data=WORK.COMISA_DAT;
	class bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")=bmi_cat;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* ADI (Continous);
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=ADI_NATRAN;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

/* Run Univariate Logistic Regressions with neighborhood factors*/
* ADI_2cat;
proc logistic data=WORK.COMISA_DAT;
	class ADI_2cat (ref="0mid_Lo")/ param=ref;
	model comisa_cat(event="1")=ADI_2cat;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;


* Wakability;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=NatiWalk_Index;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

proc logistic data=WORK.COMISA_DAT;  
    class Walkability_Category (ref="0Below")/ param=ref;
	model comisa_cat(event="1")= Walkability_Category;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Greenery;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=Greenery_mean;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

proc logistic data=WORK.COMISA_DAT;
	class Greenery_Category (ref="0low")/ param=ref;
	model comisa_cat(event="1")=Greenery_Category ;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Air quality Index;
* AQI_reg;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=AQI_reg;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

proc logistic data=WORK.COMISA_DAT;
	class AQI_Category (ref="0Good")/ param=ref;
	model comisa_cat(event="1")=AQI_Category;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Air pollution PM25;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=airPoll_PM25;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Air pollution NO2;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=airPoll_NO2;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Air pollution SO2;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=airPoll_SO2;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

* Noise pollution;
proc logistic data=WORK.COMISA_DAT;
	model comisa_cat(event="1")=noisePoll;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;

proc logistic data=WORK.COMISA_DAT;
	class noise_Category (ref="0Good")/ param=ref;
	model comisa_cat(event="1")=noise_Category ;
	
    title "UNIVARIATE ASSOCIATIONS";   
run;
