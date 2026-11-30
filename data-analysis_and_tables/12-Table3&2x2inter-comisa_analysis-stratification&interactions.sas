/*
=======================================================================================================
- STRATIFIED ANALYSIS - CATEGORICAL ===================================================================
=======================================================================================================
*/

/* Create subsets from WORK.FOR_RERI */
data WORK.RERI_FEMALES WORK.RERI_MALES WORK.RERI_OBESE WORK.RERI_NON_OBESE;
    set WORK.FOR_RERI;

    /* 1. Create Female Dataset (Sex_F = 1) */
    if Sex_F = 1 then output WORK.RERI_FEMALES;

    /* 2. Create Male Dataset (Sex_F = 0) */
    if Sex_F = 0 then output WORK.RERI_MALES;

    /* 3. Create Obese Dataset (BMI_Obese = 1) */
    if BMI_Obese = 1 then output WORK.RERI_OBESE;

    /* 4. Create Non-Obese Dataset (BMI_Obese = 0) */
    if BMI_Obese = 0 then output WORK.RERI_NON_OBESE;
run;

/* - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . */

/* Sort the data by Sex for stratification */
proc sort data=WORK.COMISA_DAT;
    by Sex;
run;

/* Get the N counts for the table headers */
proc freq data=WORK.COMISA_DAT;
    tables Sex * ADI_2cat * Group_id * comisa_cat / nocol norow nopercent nocum;
    title "Table Counts: N with/without outcome";
run;

/* Logistic regression stratified by Sex */
proc logistic data=WORK.COMISA_DAT;
    by Sex;
	class Group_id (ref="0contr")
		race_cat (ref="0White") 
		bmi_cat (ref="0normal") 
		ADI_2cat (ref="0mid_Lo")/ param=ref;
	model comisa_cat(event="1")= Age race_cat bmi_cat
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
	
    title "STRATIFIED ANALYSIS - CATEGORICAL"; 
    
    /* ======== INTERACTION TABLE =========== */  
	/* 1- COMPARE REFERENCE	 */
	/* - Main Effect of Group */
	estimate 'Cell: Survivor Low vs Control Low' 
	         Group_id 1 / exp cl;
	
	/* - Main Effect of ADI */
	estimate 'Cell: Control High vs Control Low' 
	         ADI_2cat 1 / exp cl;
	
	/* - Survivor High vs. Control Low */
	estimate 'Cell: Survivor High vs Control Low' 
	         Group_id 1 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 2- STRATIFIED ROWS */
	
	/* - Group Effect within Low ADI */
	estimate 'Stratum: Group Effect (in Low ADI)' 
	         Group_id 1 / exp cl;
	
	/* - Group Effect within High ADI */
	estimate 'Stratum: Group Effect (in High ADI)' 
	         Group_id 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 3- STRATIFIED COLUMNS */
	
	/* - ADI Effect within Controls */
	estimate 'Stratum: ADI Effect (in Controls)' 
	         ADI_2cat 1 / exp cl;
	
	/* - ADI Effect within Survivors */
	estimate 'Stratum: ADI Effect (in Survivors)' 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 4- INTERACTIONS */
	
	/* - Multiplicative Interaction (Ratio of Odds Ratios) */
	estimate 'Interaction: Multiplicative Scale' 
	         Group_id*ADI_2cat 1 / exp cl;	
run;


/* NLMIXED for RERI - MALES  No needed because no signif interaction*/

/* Run NLMIXED for RERI - FEMALES */
proc nlmixed data=WORK.RERI_FEMALES;
    /* Initialize parameters */
    parms b0 = -10.9511 
          b1 =  2.6573   /* Group (Survivor) Main Effect */
          b2 =  1.1793   /* ADI (High) Main Effect */
          b3 = -3.9244   /* Interaction Term */
          
          /* Covariates  */
          c_age   = 0.0683   /* Age */
          c_race  = -0.94  /* Race: Other */
          c_bmi   = 1.6821   /* Obesity: Obese */
          c_pm25  = 0.164   /* PM2.5 */
          c_aqi   = 0.0315 /* AQI */
          c_noise = 0.0436;  /* Noise */

    /* Linear Predictor */
    eta = b0 + 
          (b1 * G_Surv) +      /* Beta: Group */
          (b2 * A_HighADI) +   /* Beta: ADI */
          (b3 * GA_Int) +      /* Beta: Interaction */
          
          /* Covariates */
          (c_age   * Age) + 
          (c_race  * Race_Other) + 
          (c_bmi   * BMI_Obese) +   /* Single dummy for Obesity */
          (c_aqi   * AQI_reg) + 
          (c_pm25  * airPoll_PM25) + 
          (c_noise * noisePoll); 

    /* Logistic Link Function */
    p = exp(eta) / (1 + exp(eta));
    model Y ~ binary(p);

    /* - Interaction on ADDITIVE scale (RERI) */
    estimate 'RERI' exp(b1 + b2 + b3) - exp(b1) - exp(b2) + 1;

    /* - Interaction on MULTIPLICATIVE scale (Ratio of ORs) */
    estimate 'Multiplicative Interaction' exp(b3);
    
	title "Adjusted RERI Calculation (Two-Level BMI)";

run;

/* - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . */

/* Sort the data by bmi_cat for stratification */
proc sort data=WORK.COMISA_DAT;
    by bmi_cat;
run;

/* Get the N counts for the table headers */
proc freq data=WORK.COMISA_DAT;
    tables bmi_cat * ADI_2cat * Group_id * comisa_cat / nocol norow nopercent nocum;
    title "Table Counts: N with/without outcome";
run;

/* Logistic regression stratified by bmi_cat */
proc logistic data=WORK.COMISA_DAT;
    by bmi_cat;
	class Group_id (ref="0contr")
		Sex (ref="Male") 
		race_cat (ref="0White") 
		ADI_2cat (ref="0mid_Lo")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat
		Group_id
		ADI_2cat
		AQI_reg
		airPoll_PM25
		noisePoll
		Group_id*ADI_2cat;
		
    oddsratio Group_id;      /* Odds ratio for Group_id */
    oddsratio ADI_2cat;      /* Odds ratio for ADI_2cat */
		
	oddsratio Group_id / at(ADI_2cat=all) diff=ref;
	
    title "STRATIFIED ANALYSIS - CATEGORICAL"; 
    
    
    /* ======== INTERACTION TABLE =========== */
	/* 1- COMPARE REFERENCE	 */
	/* - Main Effect of Group */
	estimate 'Cell: Survivor Low vs Control Low' 
	         Group_id 1 / exp cl;
	
	/* - Main Effect of ADI */
	estimate 'Cell: Control High vs Control Low' 
	         ADI_2cat 1 / exp cl;
	
	/* - Survivor High vs. Control Low */
	estimate 'Cell: Survivor High vs Control Low' 
	         Group_id 1 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 2- STRATIFIED ROWS */
	
	/* - Group Effect within Low ADI */
	estimate 'Stratum: Group Effect (in Low ADI)' 
	         Group_id 1 / exp cl;
	
	/* - Group Effect within High ADI */
	estimate 'Stratum: Group Effect (in High ADI)' 
	         Group_id 1 
	         Group_id*ADI_2cat 1 / exp cl;

	/* 3- STRATIFIED COLUMNS */
	
	/* - ADI Effect within Controls */
	estimate 'Stratum: ADI Effect (in Controls)' 
	         ADI_2cat 1 / exp cl;
	
	/* - ADI Effect within Survivors */
	estimate 'Stratum: ADI Effect (in Survivors)' 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 4- INTERACTIONS */
	
	/* - Multiplicative Interaction (Ratio of Odds Ratios) */
	estimate 'Interaction: Multiplicative Scale' 
	         Group_id*ADI_2cat 1 / exp cl;
run;


/* Run NLMIXED for RERI - NON_OBESE*/
proc nlmixed data=WORK.RERI_NON_OBESE;
    /* Initialize parameters */
    parms b0 = -17.1379 
          b1 =  2.5112   /* Group (Survivor) Main Effect */
          b2 =  0.7142   /* ADI (High) Main Effect */
          b3 = -2.2822   /* Interaction Term */
          
          /* Covariates  */
          c_age   = 0.0773   /* Age */
          c_sex   = -0.4316  /* Sex: Female */
          c_race  = -1.232  /* Race: Other */
          c_pm25  = 0.625   /* PM2.5 */
          c_aqi   = -0.0529 /* AQI */
          c_noise = 0.1515;  /* Noise */

    /* Linear Predictor */
    eta = b0 + 
          (b1 * G_Surv) +      /* Beta: Group */
          (b2 * A_HighADI) +   /* Beta: ADI */
          (b3 * GA_Int) +      /* Beta: Interaction */
          
          /* Covariates */
          (c_age   * Age) + 
          (c_race  * Race_Other) + 
          (c_sex   * Sex_F) + 
          (c_aqi   * AQI_reg) + 
          (c_pm25  * airPoll_PM25) + 
          (c_noise * noisePoll); 

    /* Logistic Link Function */
    p = exp(eta) / (1 + exp(eta));
    model Y ~ binary(p);

    /* - Interaction on ADDITIVE scale (RERI) */
    estimate 'RERI' exp(b1 + b2 + b3) - exp(b1) - exp(b2) + 1;

    /* - Interaction on MULTIPLICATIVE scale (Ratio of ORs) */
    estimate 'Multiplicative Interaction' exp(b3);
    
	title "Adjusted RERI Calculation (Two-Level BMI)";

run;

/* Run NLMIXED for RERI - OBESE*/
proc nlmixed data=WORK.RERI_OBESE;
    /* Initialize parameters */
    parms b0 = -14.151 
          b1 =  1.1919   /* Group (Survivor) Main Effect */
          b2 =  0.829   /* ADI (High) Main Effect */
          b3 = -2.1292   /* Interaction Term */
          
          /* Covariates  */
          c_age   = 0.0406   /* Age */
          c_sex   = 0.1014  /* Sex: Female */
          c_race  = -1.1658  /* Race: Other */
          c_pm25  = 0.3935   /* PM2.5 */
          c_aqi   = 0.0777 /* AQI */
          c_noise = 0.0888;  /* Noise */

    /* Linear Predictor */
    eta = b0 + 
          (b1 * G_Surv) +      /* Beta: Group */
          (b2 * A_HighADI) +   /* Beta: ADI */
          (b3 * GA_Int) +      /* Beta: Interaction */
          
          /* Covariates */
          (c_age   * Age) + 
          (c_race  * Race_Other) + 
          (c_sex   * Sex_F) + 
          (c_aqi   * AQI_reg) + 
          (c_pm25  * airPoll_PM25) + 
          (c_noise * noisePoll); 

    /* Logistic Link Function */
    p = exp(eta) / (1 + exp(eta));
    model Y ~ binary(p);

    /* - Interaction on ADDITIVE scale (RERI) */
    estimate 'RERI' exp(b1 + b2 + b3) - exp(b1) - exp(b2) + 1;

    /* - Interaction on MULTIPLICATIVE scale (Ratio of ORs) */
    /* Formula: exp(b3) */
    estimate 'Multiplicative Interaction' exp(b3);
    
	title "Adjusted RERI Calculation (Two-Level BMI)";

run;

/* - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . - . */

/* Sort the dataset by Group_id */
proc sort data=WORK.COMISA_DAT;
	by Group_id;
run;

/* Descriptive Analysis for Categorical Variables */
proc freq data=WORK.COMISA_DAT;
	tables Sex bmi_cat/;
	by Group_id;
	
    title "STRATIFIED ANALYSIS - DESCRIPTIVE"; 
run;


/* Get the N counts for the table headers */
proc freq data=WORK.COMISA_DAT;
    tables Group_id * comisa_cat * bmi_cat * Sex   / nocol norow nopercent nocum;
    title "Table Counts: N with/without outcome";
run;

/*
=======================================================================================================
- STRATIFIED ANALYSIS - CONTINOUS =====================================================================
=======================================================================================================
*/
/* Sort the data by Sex for stratification */
proc sort data=WORK.COMISA_DAT;
    by Sex;
run;

/* Logistic regression stratified by Sex */
proc logistic data=WORK.COMISA_DAT;
    by Sex;
	class Group_id (ref="0contr")
		race_cat (ref="0White") 
		bmi_cat (ref="0normal")/ param=ref;
	model comisa_cat(event="1")= Age race_cat bmi_cat
		Group_id
		ADI_NATRAN
		AQI_reg
		airPoll_PM25
		noisePoll
		Group_id*ADI_NATRAN;
		
    /* Request odds ratios for direct effects */
    oddsratio Group_id;      /* Odds ratio for Group_id */
    oddsratio ADI_NATRAN;      /* Odds ratio for ADI_2cat */
		
	/* Request odds ratios for Group_id by each level of ADI_NATRAN */
	oddsratio ADI_NATRAN / at(Group_id=all) diff=ref;
	
    title "STRATIFIED ANALYSIS - CONTINOUS"; 
run;

/* Sort the data by bmi_cat for stratification */
proc sort data=WORK.COMISA_DAT;
    by bmi_cat;
run;

/* Logistic regression stratified by bmi_cat */
proc logistic data=WORK.COMISA_DAT;
    by bmi_cat;
	class Group_id (ref="0contr")
		Sex (ref="Male") 
		race_cat (ref="0White")/ param=ref;
	model comisa_cat(event="1")= Age Sex race_cat
		Group_id
		ADI_NATRAN
		AQI_reg
		airPoll_PM25
		noisePoll
		Group_id*ADI_NATRAN;
		
    /* Request odds ratios for direct effects */
    oddsratio Group_id;      /* Odds ratio for Group_id */
    oddsratio ADI_NATRAN;      /* Odds ratio for ADI_2cat */
		
	/* Request odds ratios for Group_id by each level of ADI_NATRAN */
	oddsratio ADI_NATRAN / at(Group_id=all) diff=ref;
	
    title "STRATIFIED ANALYSIS - CONTINOUS"; 
run;


/* Sort the dataset by Group_id */
proc sort data=WORK.COMISA_DAT;
	by Group_id;
run;

/* Descriptive Analysis for Categorical Variables */
proc freq data=WORK.COMISA_DAT;
	tables Sex bmi_cat/;
	by Group_id;
	
    title "STRATIFIED ANALYSIS - DESCRIPTIVE CONTINOUS";
run;
