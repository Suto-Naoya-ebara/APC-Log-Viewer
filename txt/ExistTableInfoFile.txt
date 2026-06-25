function [ Err, Warn, ExistFlag ] = ExistTableInfoFile( TableNumber )
%   ExistGroupInfoFile グループInfoファイルが存在するかを確認する
%   詳細説明をここに記述

    Err = 0;
    Warn = 0;
    ExistFlag = NaN;

    [ Err, Warn, TableInfoFileName ] = GetTableInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if exist(TableInfoFileName, 'file') == 0
        ExistFlag = 0;
    else
        ExistFlag = 1;
    end
    
end

