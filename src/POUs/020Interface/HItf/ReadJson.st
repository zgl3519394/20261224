// PATH: _root/Device/Plc Logic/Application/POUs/020Interface/HItf/ReadJson
// === IMPLEMENTATION ===
CASE _nStep  OF 
	0:
		IF _bload THEN
 			_nStep := 20;
		END_IF
		 
    20:
	     IF _bLoad  THEN
			 _bLoaded :=_fbJson.LoadDocumentFromFile(sFile := sFoePathConfig , bExec:=_bLoad,hrErrorCode=>readjsonerror);
		 ELSE
			 _nStep:=30;
		 END_IF 
		 
    30:
	        _sJsonRoot:=_fbJson.GetDocumentRoot();
		    _sjsonProp := _fbJson.FindMemberPath(_sJsonRoot, 'file_path_mapping');
            _nArraySize := UDINT_TO_UINT(_fbJson.GetArraySize( _sjsonProp));
			IF (_nArraySize<>0) THEN
				FOR  _nIndex := 0 TO _nArraySize - 1  DO
				  _pathIndex := 10;
                  _pJsonValue := _fbJson.GetArrayValueByIdx(_sjsonProp,_nIndex);
				  _sJsonSubRoot:=_fbJson.FindMemberPath(_pJsonValue, 'index');
				  IF (_sJsonSubRoot <> 0) THEN
						_pathIndex  := STRING_TO_UDINT(_fbJson.GetString(_sJsonSubRoot));
					
				  END_IF
				  _sJsonSubRoot:=_fbJson.FindMemberPath(_pJsonValue, 'path');
				  IF (_sJsonSubRoot <> 0) AND _pathIndex  < 10 THEN
						config.firmPath[_pathIndex] := _fbJson.GetString(_sJsonSubRoot);
				  END_IF
				END_FOR
			END_IF 
		  _nStep:=40;
	    
   40:
		_fbDoneTon(IN:=FALSE , PT:= T#500MS, Q=> , ET=> );
	   _nStep:=50;
   
   50:
        _fbDoneTon(IN:=TRUE , PT:= T#500MS, Q=> , ET=> );
		IF _fbDoneTon.Q  THEN   
            _nStep:=0;
			_fbDoneTon(IN:=FALSE , PT:= T#500MS, Q=> , ET=> );
        END_IF 
		
END_CASE
