
/*
=======================================================================================================
- MULTIPLE IMPUTATION ANALYSIS - CATEGORICAL & SES variables ==========================================
=======================================================================================================
*/

/*..................................................................
  STEP 1: MULTIPLE IMPUTATION (FCS)
  - Outcome (comisa_cat) 
  - Calculation based on DOI: 10.1016/j.jclinepi.2006.01.009
*/
proc mi data=WORK.COMISA_DAT nimpute=21 seed=841226 out=mi_data;
    /* Define categorical variables (Outcome + Predictors) */
    class comisa_cat Group_id Sex race_cat bmi_cat ADI_2cat 
          income empst_full insurance smoker vpa10 riskydrink;

    /* Variables to impute + Variables used to predict missingness */
    var comisa_cat Age Sex race_cat bmi_cat Group_id ADI_2cat 
        AQI_reg airPoll_PM25 noisePoll income empst_full 
        insurance smoker vpa10 riskydrink;

    /* Fully Conditional Specification */
    fcs reg(Age AQI_reg airPoll_PM25 noisePoll)
        /* Use 'classeffects=include' to use other categorical vars as predictors */
        logistic(Sex Group_id income empst_full insurance smoker vpa10 riskydrink / classeffects=include)
        discrim(race_cat bmi_cat ADI_2cat / classeffects=include);
run;


/*..................................................................
  STEP 2: FIT LOGISTIC MODEL PER IMPUTATION */

ods exclude all; /* Suppress output window to speed up */
ods output Estimates=est_slices 
           ParameterEstimates=est_main;

proc logistic data=mi_data;
    by _Imputation_;
    class Group_id (ref="0contr")
          Sex (ref="Male") 
          race_cat (ref="0White") 
          bmi_cat (ref="0normal") 
          ADI_2cat (ref="0mid_Lo")
          income (ref="2hig")
          empst_full (ref="1")
          insurance (ref="1yes")
          smoker (ref="0Never")
          vpa10 (ref="1")
          riskydrink (ref="0nriskDrink")
          / param=ref;

    model comisa_cat(event="1")= 
          Age Sex race_cat bmi_cat
          Group_id ADI_2cat
          AQI_reg airPoll_PM25 noisePoll
          Group_id*ADI_2cat  /* Interaction Term */
          income empst_full insurance smoker vpa10 riskydrink;

    /* --- INTERACTION --- */
    /* - Group Effect at ADI = Low (Ref) */
    estimate 'Group_ADI_Low' Group_id 1 / exp;

    /* - Group Effect at ADI = High */
    estimate 'Group_ADI_High' Group_id 1 Group_id*ADI_2cat 1 / exp;
run;
ods exclude none;


/*..................................................................
  STEP 3: POOLING INTERACTIONS */
 
proc sort data=est_slices; by _Imputation_ Label; run;

proc transpose data=est_slices out=slices_est(drop=_NAME_);
    by _Imputation_; id Label; var Estimate;
run;

proc transpose data=est_slices out=slices_se(drop=_NAME_) prefix=SE_;
    by _Imputation_; id Label; var StdErr;
run;

data slices_ready;
    merge slices_est slices_se;
    by _Imputation_;
run;

ods output ParameterEstimates=pooled_slices_raw;
proc mianalyze data=slices_ready;
    modeleffects Group_ADI_Low    Group_ADI_High;
    stderr       SE_Group_ADI_Low SE_Group_ADI_High;
run;

/* Compute Final ORs */
data final_slices;
    set pooled_slices_raw;
    OR = exp(Estimate);
    LCL_OR = exp(LCLMean);
    UCL_OR = exp(UCLMean);
    
    keep Parm Estimate OR LCL_OR UCL_OR Probt;
run;


/*..................................................................
  STEP 4: POOLING MAIN EFFECTS (Updated to keep Beta)
*/
proc sort data=est_main; 
    by Variable ClassVal0 ClassVal1; 
run;

ods output ParameterEstimates=pooled_main_raw;
proc mianalyze data=est_main;
    by Variable ClassVal0 ClassVal1;
    modeleffects Estimate;
    stderr StdErr;
run;

/* Calculate Final ORs for Main Effects */
data final_main;
    set pooled_main_raw;
    length Effect $50;
    if missing(ClassVal0) then Effect=Variable;
    else Effect=catx('_', Variable, ClassVal0);
    
    OR = exp(Estimate);
    LCL_OR = exp(LCLMean);
    UCL_OR = exp(UCLMean);
    
    /* ADDED 'Estimate' to the KEEP list */
    keep Effect Estimate OR LCL_OR UCL_OR Probt;
run;


/*..................................................................
  STEP 5: DISPLAY FINAL RESULTS (With Beta Estimates)
*/
title "1. Stratum-Specific Odds Ratios (Interaction)";
proc print data=final_slices noobs label;
    var Parm Estimate OR LCL_OR UCL_OR Probt;
    label Parm="Comparison" 
          Estimate="Beta (Log-Odds)" 
          OR="OR" 
          LCL_OR="95% Low" 
          UCL_OR="95% High"
          Probt="P-Value";
    format Estimate 8.4 OR LCL_OR UCL_OR 8.2 Probt PVALUE6.4;
run;

title "2. Main Effects (Covariates)";
proc print data=final_main noobs label;
    var Effect Estimate OR LCL_OR UCL_OR Probt;
    label Effect="Variable" 
          Estimate="Beta (Log-Odds)" 
          OR="OR" 
          LCL_OR="95% Low" 
          UCL_OR="95% High"
          Probt="P-Value";
    format Estimate 8.4 OR LCL_OR UCL_OR 8.2 Probt PVALUE6.4;
run;


/*
=======================================================================================================
- MULTIPLE IMPUTATION ANALYSIS - CONTINOUS & SES variables ==========================================
=======================================================================================================
*/
/*=====================================================================
  STEP 1: MULTIPLE IMPUTATION (Same as before, ensures data exists)
  =====================================================================*/
proc mi data=WORK.COMISA_DAT nimpute=21 seed=841226 out=mi_dataCont;
    class comisa_cat Group_id Sex race_cat bmi_cat 
          income empst_full insurance smoker vpa10 riskydrink;
    var comisa_cat Age Sex race_cat bmi_cat Group_id ADI_NATRAN 
        AQI_reg airPoll_PM25 noisePoll income empst_full 
        insurance smoker vpa10 riskydrink;
    fcs reg(Age AQI_reg airPoll_PM25 noisePoll ADI_NATRAN)
        logistic(Sex Group_id income empst_full insurance smoker vpa10 riskydrink / classeffects=include)
        discrim(race_cat bmi_cat / classeffects=include);
run;


/*=====================================================================
  STEP 2: FIT LOGISTIC MODEL (Corrected Estimates)
  - Objective: Calculate the slope (OR) of ADI for Controls and Cases separately.
  =====================================================================*/
ods exclude all; 
ods output Estimates=est_slices_ADI 
           ParameterEstimates=est_mainCont;

proc logistic data=mi_dataCont;
    by _Imputation_;
    class Group_id (ref="0contr")
          Sex (ref="Male") 
          race_cat (ref="0White") 
          bmi_cat (ref="0normal") 
          income (ref="2hig")
          empst_full (ref="1")
          insurance (ref="1yes")
          smoker (ref="0Never")
          vpa10 (ref="1")
          riskydrink (ref="0nriskDrink")
          / param=ref;

    model comisa_cat(event="1")= 
          Age Sex race_cat bmi_cat
          Group_id ADI_NATRAN
          AQI_reg airPoll_PM25 noisePoll
          Group_id*ADI_NATRAN  /* Interaction Term */
          income empst_full insurance smoker vpa10 riskydrink;

    /* --- CORRECTED INTERACTION DECOMPOSITION --- */
    
    /* 1. Effect of ADI among CONTROLS (Reference Group)
       Formula: Beta(ADI) */
    estimate 'ADI_Slope_Controls' ADI_NATRAN 1 / exp;

    /* 2. Effect of ADI among CASES 
       Formula: Beta(ADI) + Beta(Interaction) */
    estimate 'ADI_Slope_Cases'    ADI_NATRAN 1 Group_id*ADI_NATRAN 1 / exp;
run;
ods exclude none;


/*=====================================================================
  STEP 3: POOLING INTERACTION SLICES
  =====================================================================*/
proc sort data=est_slices_ADI; by _Imputation_ Label; run;

/* Transpose Log-Odds */
proc transpose data=est_slices_ADI out=slices_estADI(drop=_NAME_);
    by _Imputation_; id Label; var Estimate;
run;

/* Transpose SE */
proc transpose data=est_slices_ADI out=slices_seADI(drop=_NAME_) prefix=SE_;
    by _Imputation_; id Label; var StdErr;
run;

data slices_readyADI;
    merge slices_estADI slices_seADI;
    by _Imputation_;
run;

ods output ParameterEstimates=pooled_slices_ADI;
proc mianalyze data=slices_readyADI;
    /* Names match the Estimate Labels */
    modeleffects ADI_Slope_Controls    ADI_Slope_Cases;
    stderr       SE_ADI_Slope_Controls SE_ADI_Slope_Cases;
run;

data final_slicesADI;
    set pooled_slices_ADI;
    OR = exp(Estimate);
    LCL_OR = exp(LCLMean);
    UCL_OR = exp(UCLMean);
    keep Parm Estimate OR LCL_OR UCL_OR Probt;
run;


/*=====================================================================
  STEP 4: POOLING MAIN EFFECTS (Corrected)
  - Removed ClassVal1 because there are no cat*cat interactions
  =====================================================================*/
proc sort data=est_mainCont; 
    /* Sort only by Variable and the first class value */
    by Variable ClassVal0; 
run;

ods output ParameterEstimates=pooled_main_Cont;
proc mianalyze data=est_mainCont;
    /* Pool by Variable and ClassVal0 only */
    by Variable ClassVal0;
    
    modeleffects Estimate;
    stderr StdErr;
run;

data final_mainCont;
    set pooled_main_Cont;
    length Effect $50;
    
    /* Clean up the Effect Label logic since ClassVal1 is gone */
    if missing(ClassVal0) then Effect=Variable;
    else Effect=catx('_', Variable, ClassVal0);
    
    OR = exp(Estimate);
    LCL_OR = exp(LCLMean);
    UCL_OR = exp(UCLMean);
    
    keep Effect Estimate OR LCL_OR UCL_OR Probt;
run;

/*=====================================================================
  STEP 5: DISPLAY FINAL RESULTS
  =====================================================================*/
title "1. Effect of ADI (Continuous) within each Group";
proc print data=final_slicesADI noobs label;
    var Parm Estimate OR LCL_OR UCL_OR Probt;
    label Parm="Group Subpopulation" 
          Estimate="Beta (ADI Slope)" 
          OR="OR (per unit ADI)" 
          LCL_OR="95% Low" 
          UCL_OR="95% High"
          Probt="P-Value";
    format Estimate 8.4 OR LCL_OR UCL_OR 8.2 Probt PVALUE6.4;
run;

title "2. Main Effects (Covariates)";
proc print data=final_mainCont noobs label;
    var Effect Estimate OR LCL_OR UCL_OR Probt;
    label Effect="Variable" 
          Estimate="Beta (Log-Odds)" 
          OR="OR" 
          LCL_OR="95% Low" 
          UCL_OR="95% High"
          Probt="P-Value";
    format Estimate 8.4 OR LCL_OR UCL_OR 8.2 Probt PVALUE6.4;
run;