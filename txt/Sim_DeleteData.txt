function [ Err, Warn, MidData ] = Sim_DeleteData( WfData, TableNumber )
%SIM_DELETEDATA この関数の概要をここに記述
%   詳細説明をここに記述
    global MAXBUFSIZE
    
    Err = 0;
    Warn = 0;
    MidData = [];

    if isstruct(WfData) ~= 1 ...
            || isfield(WfData, 'WaferID') ~= 1
        Err = 237;
        return
    end
    
    if ~any(TableNumber==[1, 2, 3, 4])
        Err = 238;
        return
    end
    
    tempWaferID = WfData.WaferID;
    
    [ tempErr, WorkFolder ] = GetWorkFolder();
    if tempErr~=0
        Err = 4;
        return
    end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );
    
    FileName_SD = [WorkFolder FileName_SD];
    
    if exist(FileName_SD, 'file') == 0
        Err = 235;
        return
    end
    
    tempdata = load(FileName_SD, 'ValidFlg', 'WaferID', 'NumStoredData');
    if any(isfield(tempdata, {'ValidFlg', 'WaferID', 'NumStoredData'}) == 0)
        Err = 236;
        return
    end
    
    NumStoredData = tempdata.NumStoredData;
    ValidFlg = tempdata.ValidFlg;
    
    if NumStoredData <= MAXBUFSIZE
        WaferID = tempdata.WaferID(1:NumStoredData);
        Index = find(strcmp(WaferID, tempWaferID), 1, 'last');
    else
        WaferID = tempdata.WaferID(1:rem(NumStoredData-1, MAXBUFSIZE)+1);
        Index = find(strcmp(WaferID, tempWaferID), 1, 'last');
        if isempty(Index) && rem(NumStoredData, MAXBUFSIZE)~=0
            WaferID = tempdata.WaferID(rem(NumStoredData-1, MAXBUFSIZE)+1+1:end);
            Index = find(strcmp(WaferID, tempWaferID), 1, 'last');
            Index = Index+rem(NumStoredData-1, MAXBUFSIZE)+1;
        end
    end
    
    if ~isempty(Index)
        ValidFlg(Index) = 0;
        save(FileName_SD, 'ValidFlg', '-append');
    else
        Warn = 13;
        return
    end
            