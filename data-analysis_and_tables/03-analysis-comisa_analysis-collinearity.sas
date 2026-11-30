 
/*
=======================================================================================================
- TEST FOR COLLINEARITY ===============================================================================
=======================================================================================================
*/

data WORK.COMISA_DUMMY;
	set work.comisa_dat;
	
	if Sex = 'Female' then Sex_num = 0; else Sex_num = 1;
	if bmi_cat = '0normal' then bmi_num = 0; else bmi_num = 1;
	if race_cat = '0White' then race_num = 0; else race_num = 1;
	if ADI_Quintile_cat = '0ADI5_Lo' then ADI_num = 0; else ADI_num = 1;
    title "TEST FOR COLLINEARITY";
	
run; 

/* Output Tolerances Table */
ods output Tolerances=ToleranceTable;
proc GLM data=WORK.COMISA_DUMMY;
	model comisa_cat = GROUP Age 
		Sex_num race_num bmi_num ADI_num NatiWalk_Index Greenery_mean AQI_reg airPoll_PM25 airPoll_NO2 airPoll_SO2 noisePoll
		/tolerance;
run;
quit;

ods output close;

/* Calculate VIF */
data VIFTable;
    set ToleranceTable;
    VIF = 1 / TypeIITolerance; 
run;

/* Print the Results */
proc print data=VIFTable;
    var Variable TypeIITolerance VIF;
    title "Tolerance and VIF for Predictors";
run;
         
