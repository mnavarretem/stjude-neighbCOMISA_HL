
/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES  BY GROUP ==================================================================
=======================================================================================================
*/

/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables ADI_2cat*(Sex race_cat bmi_cat comisa_cat) / chisq missing;
                      
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY GROUP";                              
run;

/* T-Test for demographics between ADI categories*/
proc ttest data=WORK.COMISA_DAT;
	class ADI_2cat;	
	var Age BMI;	   
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY GROUP";          

run;

/* T-Test for neighborhood between ADI categories */
proc ttest data=WORK.COMISA_DAT;
	class ADI_2cat;	
	var AHIOverall ISI PSQI epworth_summary FACIT;	
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY GROUP";          

run;

/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES BY BEHAVIOR ==============================================================
=======================================================================================================
*/


/* T-Test for neighborhood between ADI categories */
proc ttest data=WORK.COMISA_DAT;
	class ADI_2cat;
	var dep_t anx_t som_t gsi_t;   
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY BEHAVIOR";          

run;

/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables ADI_2cat*(pdep panx psom pgsi) / chisq;                      
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY GROUP";    
    
run;


DATA WORK.COMISA_DAT;
    SET WORK.COMISA_DAT;
    
    /* Create a variables for sf36 categories */
    IF 0 <= pfnorm < 40 THEN pf_cat= "0low";
    ELSE IF pfnorm >= 40  THEN pf_cat = "1normal";
    ELSE pf_cat = ""; 
      
    IF 0 <= rpnorm < 40 THEN rp_cat= "0low";
    ELSE IF rpnorm >= 40  THEN rp_cat = "1normal";
    ELSE rp_cat = ""; 
   
    IF 0 <= bpnorm < 40 THEN bp_cat= "0low";
    ELSE IF bpnorm >= 40  THEN bp_cat = "1normal";
    ELSE bp_cat = ""; 
   
    IF 0 <= ghnorm < 40 THEN gh_cat= "0low";
    ELSE IF ghnorm >= 40  THEN gh_cat = "1normal";
    ELSE gh_cat = ""; 
   
    /* Create a new variable for sf36 categories */
    IF 0 <= vtnorm < 40 THEN vt_cat= "0low";
    ELSE IF vtnorm >= 40  THEN vt_cat = "1normal";
    ELSE vt_cat = ""; 
   
    IF 0 <= renorm < 40 THEN re_cat= "0low";
    ELSE IF renorm >= 40  THEN re_cat = "1normal";
    ELSE re_cat = ""; 
   
    IF 0 <= mhnorm < 40 THEN mh_cat= "0low";
    ELSE IF mhnorm >= 40  THEN mh_cat = "1normal";
    ELSE mh_cat = ""; 
   
    IF 0 <= pcs <= 40 THEN pc_cat= "0low";
    ELSE IF pcs >= 40  THEN pc_cat = "1normal";
    ELSE pc_cat = ""; 
   
    IF 0 <= mcs <= 40 THEN mc_cat= "0low";
    ELSE IF mcs >= 40  THEN mc_cat = "1normal";
    ELSE mc_cat = ""; 

RUN;


/* T-Test for neighborhood between ADI categories */
proc ttest data=WORK.COMISA_DAT;
	class ADI_2cat;
	var pfnorm rpnorm bpnorm ghnorm vtnorm sfnorm renorm mhnorm pcs mcs;
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY BEHAVIOR";          

run;

/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT;
	tables ADI_2cat*(pf_cat rp_cat bp_cat gh_cat vt_cat re_cat mh_cat pc_cat mc_cat) / chisq;                      
	by Group_id;  
	
    title "NEIGHBOURHOOD DIFFERENCES BY GROUP";    
    
run;


/*
=======================================================================================================
- NEIGHBOURHOOD DIFFERENCES BY TREATMENT =============================================================
=======================================================================================================
*/

data WORK.COMISA_DAT_RENAMED;
    set WORK.COMISA_DAT;
    rename 'Vinca-alkaloids'n = Vinca_alkaloids;
run;

DATA WORK.COMISA_DAT_RENAMED;
    SET WORK.COMISA_DAT_RENAMED;
    
    /* Create a new variable for head radiation categories */
    IF 0 <= maxsegrtdose < 2000 THEN head_rx_cat= "0low";
    ELSE IF 2000 <= maxsegrtdose < 30  THEN head_rx_cat = "1med";
    ELSE IF maxsegrtdose >= 3000  THEN head_rx_cat = "2high";
    ELSE head_rx_cat = ""; 
      
    /* Create a new variable for neck radiation categories */
    IF 0 <= NeckMaxTD_s < 2000 THEN neck_rx_cat= "0low";
    ELSE IF 2000 <= NeckMaxTD_s < 3000  THEN neck_rx_cat = "1med";
    ELSE IF NeckMaxTD_s >= 3000  THEN neck_rx_cat = "2high";
    ELSE neck_rx_cat = ""; 
      
    /* Create a new variable for chest radiation categories */
    IF 0 <= ChestMaxTD_s < 2000 THEN chest_rx_cat= "0low";
    ELSE IF 2000 <= ChestMaxTD_s < 3000  THEN chest_rx_cat = "1med";
    ELSE IF ChestMaxTD_s >= 3000  THEN chest_rx_cat = "2high";
    ELSE chest_rx_cat = "";
      
    /* Create a new variable for abdomen radiation categories */
    IF 0 <= AbdMaxTD_s < 2000 THEN abdomen_rx_cat= "0low";
    ELSE IF 2000 <= AbdMaxTD_s < 3000  THEN abdomen_rx_cat = "1med";
    ELSE IF AbdMaxTD_s >= 3000  THEN abdomen_rx_cat = "2high";
    ELSE abdomen_rx_cat = ""; 

RUN;


/* T-Test for demographics between groups */
proc ttest data=WORK.COMISA_DAT_RENAMED;
	class ADI_2cat;
    where Group_id='1cases';
	var timesincetreat cumdose;
	
    title "RADIATION DIFFERENCES BY NEIGHBORHOOD FOR CASES";
run;


/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT_RENAMED;
    where Group_id='1cases';
	tables ADI_2cat*(Head Neck Chest Abdomen) / chisq;
	
    title "RADIATION DIFFERENCES BY NEIGHBORHOOD FOR CASES";                              
run;


/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT_RENAMED;
    where Group_id='1cases';
	tables ADI_2cat*(head_rx_cat neck_rx_cat chest_rx_cat abdomen_rx_cat) / chisq;
                 	
    title "RADIATION DIFFERENCES BY NEIGHBORHOOD FOR CASES";                              
run;


/* Group differences for categorical variables */
proc freq data=WORK.COMISA_DAT_RENAMED;
    where Group_id='1cases';
	tables ADI_2cat*(Vinca_alkaloids  Anthracyclines Antimetabolites Alkylating_Agents Epipodophyllotoxins Corticosteroids Other Other_Antitumor_Antibiotics) / chisq;
                      	
    title "CHEMOTHERAPY DIFFERENCES BY NEIGHBORHOOD FOR CASES";                              
run;
