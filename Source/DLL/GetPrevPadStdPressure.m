function [ Err, Warn, StdPressInfo ] = GetPrevPadStdPressure( StdPressGroupName, PadUsedTime, StdPressAvg, TableNumber )
%   GetPrevPadStdPressure この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 0;
    Warn = 0;
    StdPressInfo = [];

    NumExclude = 0;
    
    while 1
        [ Err, Warn, LogFileName ] = GetOldTempFileName( TableNumber, NumExclude );
        if Err ~= 0 || Warn ~= 0, return, end

        tempdata = load(LogFileName, 'ValidFlg', 'GroupName', 'NumStoredData', 'PadUsedTime', 'StdPressure');
        NumStoredData = tempdata.NumStoredData;
        ValidFlgList = tempdata.ValidFlg(1:NumStoredData);
        GroupNameList = tempdata.GroupName(1:NumStoredData);
    
        Index = find(ValidFlgList == 1 & strcmp(GroupNameList, StdPressGroupName) == 1);
    
        if isempty(Index) ~= 1
            PadUsedTimeList = tempdata.PadUsedTime(Index);
            StdPressInfoList = tempdata.StdPressure(Index);
            PrevIndex = find(PadUsedTimeList<=PadUsedTime, 1, 'last');
            if isempty(PrevIndex) ~= 1
                AverIndex = max(1, PrevIndex-StdPressAvg+1):min(numel(PadUsedTimeList), PrevIndex+StdPressAvg);
            else
                NextIndex = find(PadUsedTimeList>PadUsedTime, 1, 'first');
                AverIndex = NextIndex:min(numel(PadUsedTimeList), NextIndex+StdPressAvg-1);
            end
            
            StdPressInfo = cell2mat(StdPressInfoList(AverIndex));
            break
        end
        
        NumExclude = NumExclude + 1;
    end
end

