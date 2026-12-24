// PATH: _root/Device/Plc Logic/Application/GVLs/GVL_io
// === DECLARATION ===
{attribute 'qualified_only'}
VAR_GLOBAL CONSTANT
	cyliderGroupNum : UINT:=15;//系统控制模式，掉电存储变量
	IOMasterNum : UINT:=2;//IO主站数量
END_VAR

VAR_GLOBAL
	cyOut :ARRAY[1..IOMasterNum, 1..cyliderGroupNum] OF USINT;
	cyIn  AT%I*:ARRAY[1..IOMasterNum,1..cyliderGroupNum] OF BYTE;
    IOInit :ARRAY[1..IOMasterNum] OF USINT;
   
     Module1_1_1cyIn  AT%I*: BYTE;
     Module1_1_2cyIn  AT%I*: BYTE;
	 Module1_2_1cyIn  AT%I*: BYTE;
	 Module1_2_2cyIn  AT%I*: BYTE;
	 Module1_3_1cyIn  AT%I*: BYTE;
	 Module1_3_2cyIn  AT%I*: BYTE;
	 Module1_4_1cyIn  AT%I*: BYTE;
	 Module1_4_2cyIn  AT%I*: BYTE;
	 
	 
	 Module2_1_1cyIn : BYTE;
     Module2_1_2cyIn  AT%I*: BYTE;
	 Module2_2_1cyIn : BYTE;
	 Module2_2_2cyIn  AT%I*: BYTE;
	 Module2_3_1cyIn : BYTE;
	 Module2_3_2cyIn  AT%I*: BYTE;
	 Module2_4_1cyIn : BYTE;
	 Module2_4_2cyIn  AT%I*: BYTE;
	 
	 Module2_5_1cyIn  AT%I*: BYTE;
     Module2_5_2cyIn  AT%I*: BYTE;
	 Module2_6_1cyIn  AT%I*: BYTE;
	 Module2_6_2cyIn  AT%I*: BYTE;
	 Module2_7_1cyIn  AT%I*: BYTE;
	 Module2_7_2cyIn  AT%I*: BYTE;
	 Module2_8_1cyIn  AT%I*: BYTE;
	 Module2_8_2cyIn  AT%I*: BYTE;
	 Module2_9_1cyIn  AT%I*: BYTE;
	 Module2_9_2cyIn  AT%I*: BYTE;
	 
	 
	 
	 Group5Cy1GoWork:  BOOL;
	 Group5Cy1GoHome:  BOOL;
	 Group5Cy2GoWork:  BOOL;
	 Group5Cy2GoHome:  BOOL;
	 Group5Cy3GoWork:  BOOL;
	 Group5Cy3GoHome:  BOOL;
	 Group5Cy4GoWork:  BOOL;
	 Group5Cy4GoHome:  BOOL;
	 
	 
	 
	 
	 Group6Cy1GoWork:  BOOL;
	 Group6Cy1GoHome:  BOOL;
	 Group6Cy2GoWork:  BOOL;
	 Group6Cy2GoHome:  BOOL;
	 Group6Cy3GoWork:  BOOL;
	 Group6Cy3GoHome:  BOOL;
	 Group6Cy4GoWork:  BOOL;
	 Group6Cy4GoHome:  BOOL;
	  
	 Group7Cy1GoWork:  BOOL;
	 Group7Cy1GoHome:  BOOL;
	 Group7Cy2GoWork:  BOOL;
	 Group7Cy2GoHome:  BOOL;
	 Group7Cy3GoWork:  BOOL;
	 Group7Cy3GoHome:  BOOL;
	 Group7Cy4GoWork:  BOOL;
	 Group7Cy4GoHome:  BOOL;
	 
	 Group8Cy1GoWork:  BOOL;
	 Group8Cy1GoHome:  BOOL;
	 Group8Cy2GoWork:  BOOL;
	 Group8Cy2GoHome:  BOOL;
	 Group8Cy3GoWork:  BOOL;
	 Group8Cy3GoHome:  BOOL;
	 Group8Cy4GoWork:  BOOL;
	 Group8Cy4GoHome:  BOOL;
	  
	  gasSourceOpen:BOOL;//气源打开
	  cyLiftLeft:BOOL;
	  cyDownLeft:BOOL;
	  cyLiftRight:BOOL;
	  cyDownRight:BOOL;
	  cyCrashLeft:BOOL;
	  cyCrashRight:BOOL;
	
//	HwInput AT%I*:ARRAY[0..100] OF USINT;
//	HwOutput AT%Q*:ARRAY[0..100] OF USINT;
	RunMode AT %Q*:INT;
	HmiCtrl AT %Q*:UDINT;
	
	EloDI1_8    AT %I*:USINT;
	EloDI1_16    AT %I*:USINT;
	EloDI2_8    AT %I*:USINT;
	EloDI2_16 :USINT;
	
	EloDo1_8 :USINT;
	EloDo1_16 :USINT;
	
	Group5Cy1Home  :BOOL;
	Group5Cy2Home  :BOOL;
	Group5Cy3Home  :BOOL;
	Group5Cy4Home  :BOOL;
	Group6Cy1Home  :BOOL;
	Group6Cy2Home  :BOOL;
	Group6Cy3Home  :BOOL;
	Group6Cy4Home  :BOOL;
	Group7Cy1Home  :BOOL;
	Group7Cy2Home  :BOOL;
	Group7Cy3Home  :BOOL;
	Group7Cy4Home  :BOOL;
	Group8Cy1Home  :BOOL;
	Group8Cy2Home  :BOOL;
	Group8Cy3Home  :BOOL;
	Group8Cy4Home  :BOOL;
	
	LiftUpLeftSen  :BOOL;
	LiftUpRightSen  :BOOL;
	LiftDownLeftSen  :BOOL;
	LiftDownRightSen  :BOOL;
	LiftUpDownSen1  :BOOL;
	LiftUpDownSen2  :BOOL;
	//bLift1Up    :BOOL;
	
	

END_VAR



