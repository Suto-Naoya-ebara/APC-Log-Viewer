function [Effectiveness] = CheckEffectiveModelInfo2(WfData,StdPressAvg,EffectiveWaferCondi,EffectiveWaferValue, StdPressGroupName, TableNumber)

    
    global MAXBUFSIZE

    Effectiveness = 0;
    
    if EffectiveWaferCondi == 0
        Effectiveness = 1;
    else
    
        StartTime = WfData.StartTime;
        WaferCount = WfData.WaferCount;
        PadUsedTime = WfData.PadUsedTime;
        TotalWaferCount = WfData.TotalWaferCount;
        TotalPadUsedTime = WfData.TotalPadUsedTime;

        [ Err, WorkFolder ] = GetWorkFolder();
        if Err~=0, return, end
        SD_FileName = GetTempFileName_SD( TableNumber );

        tempdata = load([WorkFolder SD_FileName], 'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
            'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime');
        if any(~isfield(tempdata,{'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
            'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime'}))
            return
        end

        NumStoredData = tempdata.NumStoredData;
        if NumStoredData < 1
            Effectiveness = 0;
            return
        elseif NumStoredData <= MAXBUFSIZE
            tempIndex = NumStoredData:-1:1;
        elseif rem(NumStoredData, MAXBUFSIZE) == 0
            tempIndex = MAXBUFSIZE:-1:1;
        else
            tempIndex = [rem(NumStoredData-1, MAXBUFSIZE)+1:-1:1, MAXBUFSIZE:-1:rem(NumStoredData, MAXBUFSIZE)+1];
        end
        Model_ValidFlg = tempdata.ValidFlg;
        Model_GroupName = tempdata.GroupName;
        if EffectiveWaferValue == 0
            CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1);
        elseif EffectiveWaferCondi == 1 % WaferCount
            Model_WaferCount = tempdata.WaferCount;
            Model_TotalWaferCount = tempdata.TotalWaferCount;
            CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                & (TotalWaferCount+WaferCount)-(Model_TotalWaferCount(tempIndex)+Model_WaferCount(tempIndex))<=EffectiveWaferValue);
        elseif EffectiveWaferCondi == 2 % PadUsedTime
            Model_PadUsedTime = tempdata.PadUsedTime;
            Model_TotalPadUsedTime = tempdata.TotalPadUsedTime;
            CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                & (TotalPadUsedTime+PadUsedTime)-(Model_TotalPadUsedTime(tempIndex)+Model_PadUsedTime(tempIndex))<=EffectiveWaferValue*60);
        else % StartTime
            Model_StartTime = tempdata.StartTime;
            CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                & etime(repmat(StartTime,numel(tempIndex),1), cell2mat(Model_StartTime(tempIndex)))<=EffectiveWaferValue*60);
        end
        if numel(CandiIndex)>=StdPressAvg
            Effectiveness = 1;
        end
    end