function [ Err, Warn ] = SetTableInfo( FieldName, FieldValue, TableNumber )
%   SetGroupInfo GroupInfoファイルにパラメータ(FieldName)を設定する
%   詳細説明をここに記述

    Err = 0;
    Warn = 0;
 
    [ Err, Warn, ExistFlag ] = ExistTableInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ~ExistFlag
        [ Err, Warn ] = CreateTableInfoFile( TableNumber );
        if Err ~= 0 || Warn ~= 0, return, end
    end
    
    [Err, Warn, TableInfo] = GetTableInfo(TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ~isfield(TableInfo, FieldName)
        Err = 54;
        return
    end
    
    [ Err, Warn, TableInfoFileName ] = GetTableInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    UpdatedTime = clock;
    eval([FieldName '= FieldValue;']);
    save(TableInfoFileName, '-append', 'UpdatedTime', FieldName);
end

