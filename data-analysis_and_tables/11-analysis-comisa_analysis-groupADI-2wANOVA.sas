/* Two-Way ANOVA with Post-hoc Analysis (Tukey's Adjustment) */

/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES BY SLEEP ==============================================================
=======================================================================================================
*/

proc glm data=WORK.COMISA_DAT;
    class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr")
    race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") ;
    
	model AHIOverall ISI PSQI epworth_summary FACIT = Age Sex race_cat bmi_cat 
													ADI_2cat | Group_id/solution;
run;

/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES BY BEHAVIOR - BSI-18 ======================================================
=======================================================================================================
*/

proc glm data=WORK.COMISA_DAT;
    class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr")
    race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") ;
    
	model dep_t anx_t som_t gsi_t = Age Sex race_cat bmi_cat 
													ADI_2cat | Group_id/solution;
run;


/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES BY BEHAVIOR - SF-32 ======================================================
=======================================================================================================
*/

proc glm data=WORK.COMISA_DAT;
    class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr")
    race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") ;
    
	model pfnorm rpnorm bpnorm ghnorm vtnorm sfnorm renorm mhnorm pcs mcs  = Age Sex race_cat bmi_cat 
													ADI_2cat | Group_id/solution;
run;


/*
=======================================================================================================
- INTERACTION EFFECTS FOR SELECTED VARIABLES  ======================================================
=======================================================================================================
*/

proc glm data=WORK.COMISA_DAT;
    class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr")
    race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") ;
    
	model ISI PSQI FACIT = Age Sex race_cat bmi_cat 
						 ADI_2cat | Group_id/solution;
						 
    lsmeans ADI_2cat | Group_id / pdiff adjust=tukey;
run;


/*
=======================================================================================================
- INTERACTION EFFECTS FOR SELECTED VARIABLES  ======================================================
=======================================================================================================
*/

proc glm data=WORK.COMISA_DAT;
    class ADI_2cat (ref="0mid_Lo") Group_id (ref="0contr")
    race_cat (ref="0White") Sex (ref="Male") bmi_cat (ref="0normal") ;
    
	model ISI PSQI FACIT = Age Sex race_cat bmi_cat 
						 ADI_2cat | Group_id/solution;
						 
    lsmeans ADI_2cat | Group_id / pdiff adjust=tukey;
run;