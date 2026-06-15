function [ Err, Warn ] = CreateTableInfoFile( TableNumber)
%CREATECALCULOGFILE この関数の概要をここに記述
%   詳細説明をここに記述

    global MAXPADINFO

    Err= 0 ;
    Warn = 0;
    
    [ Err, Warn, TableInfoFileName ] = GetTableInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    CreatedTime = clock;
    UpdatedTime = CreatedTime;
    PadCount = 0;
    RecentPadInfo = cell(MAXPADINFO, 1);
    OffsetPadInfo = struct('PadUsedTime', 0, 'WaferCount', 0);

    save(TableInfoFileName, 'CreatedTime', 'UpdatedTime', 'PadCount', 'RecentPadInfo', 'OffsetPadInfo'); 
end

