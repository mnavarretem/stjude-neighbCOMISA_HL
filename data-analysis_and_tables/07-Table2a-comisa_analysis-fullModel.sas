
/*
=======================================================================================================
- STATISTICAL ASSOCIATIONS - CATEGORICAL ==============================================================
=======================================================================================================
*/

/*

COVARIATES
 Age 
 Sex 
 race_cat 
 bmi_cat

VARIABLES ADJUSTED P < 0.2
 Group_id
 ADI_2cat
 AQI_reg
 airPoll_PM25
 noisePoll
 
VARIABLES GROUP INTERACTION P < 0.05
 ADI_2cat
*/

proc logistic data=WORK.COMISA_DAT; *AIC= 298.103; *ROC= 0.7827;
	class Group_id (ref="0contr")
		Sex (ref="Male") 
		race_cat (ref="0White") 
		bmi_cat (ref="0normal") 
		ADI_2cat (ref="0mid_Lo")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		Group_id
		ADI_2cat
		AQI_reg
		airPoll_PM25
		noisePoll
		Group_id*ADI_2cat;
		
    /* Request odds ratios for direct effects */
    oddsratio Group_id;      /* Odds ratio for Group_id */
    oddsratio ADI_2cat;      /* Odds ratio for ADI_2cat */
		
	/* Request odds ratios for Group_id by each level of ADI_2cat */
	oddsratio Group_id / at(ADI_2cat=all) diff=ref;
	
	/* Request ROC curve and AUC */
    roc 'Model ROC';
    roccontrast;
		
    title "STATISTICAL ASSOCIATIONS - CATEGORICAL"; 
run;

/*
=======================================================================================================
- STATISTICAL ASSOCIATIONS - CONTINOUS ================================================================
=======================================================================================================
*/


/*

COVARIATES
 Age 
 Sex 
 race_cat 
 bmi_cat

VARIABLES ADJUSTED P < 0.2
 Group_id
 ADI_NATRAN
 AQI_reg
 airPoll_PM25
 noisePoll
 
VARIABLES GROUP INTERACTION P < 0.05
 ADI_NATRAN
*/

proc logistic data=WORK.COMISA_DAT; *AIC= 298.103; *ROC= 0.7827;
	class Group_id (ref="0contr")
		Sex (ref="Male") 
		race_cat (ref="0White") 
		bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat bmi_cat
		Group_id
		ADI_NATRAN
		AQI_reg
		airPoll_PM25
		noisePoll
		Group_id*ADI_NATRAN;
		
    /* Request odds ratios for direct effects */
    oddsratio Group_id;      /* Odds ratio for Group_id */
    oddsratio ADI_NATRAN;      /* Odds ratio for ADI_NATRAN */
   
	/* Request odds ratios for Group_id by each level of ADI_NATRAN */
	oddsratio ADI_NATRAN / at(Group_id=all) diff=ref;
	
	/* Request ROC curve and AUC */
    roc 'Model ROC';
    roccontrast;
		
    title "STATISTICAL ASSOCIATIONS - CONTINOUS"; 
run;
