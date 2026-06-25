function [ Err, Warn, StdPressInfo ] = UpdateStdPressure( StdPressGroupName, StdPressAvg, TableNumber )
%UPDATESTDPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 0; 
    Warn = 0;
    StdPressInfo = [];

    [ Err, WorkFolder ] = GetWorkFolder();
    if Err~=0, return, end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );

    FileName_SD = [WorkFolder FileName_SD];
    
    tempdata = load(FileName_SD, 'ValidFlg', 'GroupName', 'NumStoredData', 'StdPressure');
    NumStoredData = tempdata.NumStoredData;
    if NumStoredData < 1, Err = 2; end
    ValidFlg = tempdata.ValidFlg(1:NumStoredData);
    GroupName = tempdata.GroupName(1:NumStoredData);
    Index = find(ValidFlg == 1 & strcmp(GroupName, StdPressGroupName) == 1, StdPressAvg, 'last');
    if isempty(Index), Err = 2; end
    
    StdPressInfo = cell2mat(tempdata.StdPressure(Index));
    
end

