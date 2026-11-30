
/*
=======================================================================================================
- COMPUTE INTERACTION EFFECTS - CATEGORICAL ===========================================================
=======================================================================================================
*/

/* - Get the N counts for the table headers */
proc freq data=WORK.COMISA_DAT;
    tables ADI_2cat * Group_id * comisa_cat / nocol norow nopercent nocum;
    title "Table Counts: N with/without outcome";
run;

/* - Logistic Regression for Stratified ORs and Multiplicative Interaction */
proc logistic data=WORK.COMISA_DAT;
    class Group_id (ref="0contr") 
          Sex (ref="Male") 
          race_cat (ref="0White") 
          bmi_cat (ref="0normal") 
          ADI_2cat (ref="0mid_Lo") / param=ref;

    model comisa_cat(event="1") = Age Sex race_cat bmi_cat 
                                  AQI_reg airPoll_PM25 noisePoll
                                  Group_id ADI_2cat Group_id*ADI_2cat; 

    oddsratio Group_id / at(ADI_2cat=ALL) diff=REF ; 
    oddsratio ADI_2cat / at(Group_id=ALL) diff=REF ;
        
	/* 1- COMPARE VS REFERENCE; Ref: Low ADI Controls */
  
	/* - Survivor Low vs. Control Low (Main Effect of Group) */
	estimate 'Cell: Survivor Low vs Control Low' 
	         Group_id 1 / exp cl;
	
	/* - Control High vs. Control Low (Main Effect of ADI) */
	estimate 'Cell: Control High vs Control Low' 
	         ADI_2cat 1 / exp cl;
	
	/* - Survivor High vs. Control Low */
	estimate 'Cell: Survivor High vs Control Low' 
	         Group_id 1 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 2- GRUOP EFFECTS */
	
	/* -Group Effect within Low ADI */
	estimate 'Stratum: Group Effect (in Low ADI)' 
	         Group_id 1 / exp cl;
	
	/* -Group Effect within High ADI */
	estimate 'Stratum: Group Effect (in High ADI)' 
	         Group_id 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 3- WITHIN EFFECTS */
	
	/* - ADI Effect within Controls */
	estimate 'Stratum: ADI Effect (in Controls)' 
	         ADI_2cat 1 / exp cl;
	
	/* - ADI Effect within Survivors */
	/* Formula: ADI + Interaction */
	/* Logic: Does ADI matter if you are already a Survivor? */
	estimate 'Stratum: ADI Effect (in Survivors)' 
	         ADI_2cat 1 
	         Group_id*ADI_2cat 1 / exp cl;
	
	/* 4- INTERACTIONS*/
	
	/* - Multiplicative Interaction (Ratio of Odds Ratios) */
	estimate 'Interaction: Multiplicative Scale' 
	         Group_id*ADI_2cat 1 / exp cl;
	
    title "Logistic Model with ORs and CIs";
run;


/* - Compute Logistic Regression for RERI Additive Interaction */
data WORK.FOR_RERI;
    set WORK.COMISA_DAT;

    if comisa_cat = '1' then Y=1; else Y=0;

    /* Group */
    if Group_id = '0contr' then G_Surv=0; else G_Surv=1;

    /* ADI */
    if ADI_2cat = '0mid_Lo' then A_HighADI=0; else A_HighADI=1;

    /* Interaction */
    GA_Int = G_Surv * A_HighADI;
    
    /* Covariates */
    if Sex = 'Female' then Sex_F=1; else Sex_F=0;
    if race_cat = '0White' then Race_Other=0; else Race_Other=1;
    if bmi_cat = '2obese' then BMI_Obese=1; else BMI_Obese=0;

run;

/* - Run NLMIXED to compute RERI */
proc nlmixed data=WORK.FOR_RERI;
    /* Initialize parameters based on apriori weigths */
    parms b0 = -14.2642 
          b1 =  1.8201   /* Group (Survivor) Main Effect */
          b2 =  0.9156   /* ADI (High) Main Effect */
          b3 = -2.4734   /* Interaction Term */
          
          /* Covariates */
          c_age   = 0.0551   /* Age */
          c_sex   = -0.0982  /* Sex: Female */
          c_race  = -1.1577  /* Race: Other */
          c_bmi   = 1.1243   /* Obesity: Obese */
          c_pm25  = 0.5137   /* PM2.5 */
          c_aqi   = -0.00451 /* AQI */
          c_noise = 0.1007;  /* Noise */

    /* Linear Predictor */
    eta = b0 + 
          (b1 * G_Surv) +      /* Beta: Group */
          (b2 * A_HighADI) +   /* Beta: ADI */
          (b3 * GA_Int) +      /* Beta: Interaction */
          
          /* Covariates */
          (c_age   * Age) + 
          (c_sex   * Sex_F) + 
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
