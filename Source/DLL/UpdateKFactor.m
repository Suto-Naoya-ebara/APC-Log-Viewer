function [ Err, Warn, KFactor ] = UpdateKFactor( StdPressGroupName, StdPressAvg, TableNumber )
%UPDATEKFACTORこの関数の概要をここに記述
%   詳細説明をここに記述
    Warn = 0;
    KFactor = [];

    
    
    [ Err, WorkFolder ] = GetWorkFolder();
    if Err~=0, return, end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );

    FileName_SD = [WorkFolder FileName_SD];
    
    tempdata = load(FileName_SD, 'ValidFlg', 'GroupName', 'NumStoredData', 'KFactor');
    NumStoredData = tempdata.NumStoredData;
    if NumStoredData < 1, Warn = 2; end
    ValidFlg = tempdata.ValidFlg(1:NumStoredData);
    GroupName = tempdata.GroupName(1:NumStoredData);
   %%
    KFactor = tempdata.KFactor(1:NumStoredData);
    Index = find(ValidFlg == 1 & strcmp(GroupName, StdPressGroupName) == 1 ...
        & isempty(KFactor)~=1, StdPressAvg, 'last');
    if isempty(Index)
        Warn = 3; 
        return
    end
    
    KFactor = cell2mat(tempdata.KFactor(Index));
    
    % Modified for Ver1.0.0.10 Bug fix, start
    if numel(Index) > 1
         KFactor = mean(reshape(KFactor, numel(KFactor)/numel(Index), numel(Index)), 2);
    end
    % Modified for Ver1.0.0.10 Bug fix, end
    if isempty(KFactor)
        Warn = 3;
    end
end

