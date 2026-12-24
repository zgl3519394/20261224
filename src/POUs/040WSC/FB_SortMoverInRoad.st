// PATH: _root/Device/Plc Logic/Application/POUs/040WSC/FB_SortMoverInRoad
// === DECLARATION ===
FUNCTION_BLOCK FB_SortMoverInRoad
VAR_INPUT
	ascending : BOOL;//0:降序 1:升序
	p_List	: POINTER TO ARRAY[0..config.MAX_MOVER] OF INT;
END_VAR
VAR
	i,j:INT;
	temp:INT;
	pos1,pos2:LREAL;
	swapped : BOOL;
END_VAR

// === IMPLEMENTATION ===
//用于对指定road上的动子进行排序，主要针对混线road

IF ascending THEN//升序
	FOR i:=1 TO p_List^[0]-1 BY 1 DO
		FOR j:= 1 TO p_List^[0]-i BY 1 DO
			pos1 := control.BasicStatus[p_List^[j]].Status.ActPosition;
			pos2 := control.BasicStatus[p_List^[j+1]].Status.ActPosition;
			IF pos1 > pos2 THEN
				temp := p_List^[j];
				p_List^[j] := p_List^[j+1];
				p_List^[j+1] := temp;
			END_IF
		END_FOR
	END_FOR
ELSE//降序
	FOR i:=1 TO p_List^[0]-1 BY 1 DO
		FOR j:= 1 TO p_List^[0]-i BY 1 DO
			pos1 := control.BasicStatus[p_List^[j]].Status.ActPosition;
			pos2 := control.BasicStatus[p_List^[j+1]].Status.ActPosition;
			IF pos1 < pos2 THEN
				temp := p_List^[j];
				p_List^[j] := p_List^[j+1];
				p_List^[j+1] := temp;
			END_IF
		END_FOR
	END_FOR
END_IF
