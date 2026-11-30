
/*
=======================================================================================================
- DESCRIPTIVE STATISTICS ==============================================================================
=======================================================================================================
*/

/* Sort the dataset by Group_id */
proc sort data=WORK.COMISA_DAT;
	by Group_id;
run;


proc freq data=WORK.COMISA_DAT;
	tables comisa_cat;
	by Group_id;
    title "DESCRIPTIVE STATISTICS";
run;

/* Descriptive Analysis for Categorical Variables by Group*/
proc freq data=WORK.COMISA_DAT;
	tables Sex race_cat bmi_cat ADI_2cat/ missing;
	by Group_id;
run;

/* Descriptive Analysis for Continuous Variables by Group */
proc means data=WORK.COMISA_DAT mean std min max;
	var Age BMI ADI_NATRAN AHIOverall ISI PSQI epworth_summary;
	by Group_id;
run;

/* Descriptive Analysis for Continuous Variables by Group */
proc means data=WORK.COMISA_DAT mean std min max;
	var NatiWalk_Index Greenery_mean AQI_reg airPoll_PM25 
		airPoll_NO2 airPoll_SO2 noisePoll;
	by Group_id;
run;

/* GROUP DIFFERENCES ====================================================================================*/

/* Chi sq demographics between groups */
proc freq data=WORK.COMISA_DAT;
	tables Group_id*comisa_cat / nopercent norow nocol 
                      deviation expected chisq missing;
    title "GROUP DIFFERENCES";
run;

/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables Group_id*(Sex race_cat bmi_cat ADI_2cat) / chisq missing;
    title "GROUP DIFFERENCES";
run;

/* T-Test for demographics between groups */
proc ttest data=WORK.COMISA_DAT;
	class Group_id;
	var Age BMI;
    title "GROUP DIFFERENCES";
run;

/* T-Test for neighborhood between groups */
proc ttest data=WORK.COMISA_DAT;
	class Group_id;
	var ADI_NATRAN NatiWalk_Index Greenery_mean AQI_reg airPoll_PM25 
		airPoll_NO2 airPoll_SO2 noisePoll;
    title "GROUP DIFFERENCES";
run;

/* T-Test for sleep measures between groups */
proc ttest data=WORK.COMISA_DAT;
	class Group_id;
	var AHIOverall ISI PSQI epworth_summary FACIT;
    title "GROUP DIFFERENCES";
run;


/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables Group_id*(income marital educ empst_full insurance smoker vpa10 riskydrink) / chisq;
    title "GROUP DIFFERENCES FOR SENSITIVITY";
run;
  
/*
=======================================================================================================
- ENVIROMENTAL CATEGORIES==============================================================================
=======================================================================================================

The Air Quality Index (AQI) 
(AQI: 0 – 50, no health concern; 51 – 100 Moderate health concern; >100 Unhealthy). 
Noise pollution 
(Low: 0 – 50dB, Moderate: 50 – 70dB, High: > 70dB), 
Walkability Index was evaluated as the geocoded average distance in a 10-minute walk 
(Below Average Walkable: < 10.5, Above Average Walkable: 10.51 – 15.25, Most Walkable: > 15.26), 
Vegetation Index 
(Barren rock, sand, or snow: < 10.5, Sparse vegetation such as shrubs and grasslands or senescing crops: 0.2 – 0.5, dense vegetation like temperate and tropical forests or crops at their peak growth stage: > 0.5). 
*/

DATA WORK.COMISA_DAT;
    SET WORK.COMISA_DAT;
    
    /* Create a new variable for walkability categories */
    IF NatiWalk_Index < 10.5 THEN Walkability_Category = "0Below";
    ELSE IF NatiWalk_Index >= 10.5 THEN Walkability_Category = "1Above";
    ELSE Walkability_Category = ""; /* Handles missing or out-of-range values */
   
   
    /* Create a new variable for greenery categories */
    IF Greenery_mean <= 0.5 THEN Greenery_Category = "1Sparse";
    ELSE IF Greenery_mean > 0.5 THEN Greenery_Category = "2Dense";
    ELSE Greenery_Category = ""; /* Handles missing or out-of-range values */

   
    /* Create a new variable for AQI categories */
    IF AQI_reg <= 50 THEN AQI_Category = "0Good";
    ELSE IF 50 < AQI_reg <= 100 THEN AQI_Category = "1Moderate";
    ELSE IF AQI_reg > 100 THEN AQI_Category = "2Unhealthy";
    ELSE AQI_Category = ""; /* Handles missing or out-of-range values */

   
    /* Create a new variable for Noise categories */
    IF noisePoll <= 50 THEN noise_Category = "0Good";
    ELSE IF 50 < noisePoll <= 70 THEN noise_Category = "1Moderate";
    ELSE IF noisePoll > 70 THEN noise_Category = "2Unhealthy";
    ELSE noise_Category = ""; /* Handles missing or out-of-range values */
RUN;

/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables Group_id*(Walkability_Category Greenery_Category AQI_Category noise_Category) / chisq;
    title "Group differences for environmental categorical variables";
run;