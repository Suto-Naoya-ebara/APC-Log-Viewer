function [ Err, Warn, TableInfo ] = GetTableInfo( TableNumber, FieldName )
%   GETGROUPINFO この関数の概要をここに記述
%   詳細説明をここに記述

    TableInfo = [];
    
    [ Err, Warn, TableInfoFileName ] = GetTableInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0
        return
    end

    if exist(TableInfoFileName, 'file') == 0
        [ Err, Warn ] = CreateTableInfoFile( TableNumber);
        if Err ~= 0 || Warn ~= 0
            Err = 51;
            return
        end
    end

    tempdata = load(TableInfoFileName);
    
    if exist('FieldName', 'var') == 1
        if isfield(tempdata, FieldName) == 1
            TableInfo = tempdata.(FieldName);
        else
            Err = 53;
            return
        end
    else
        TableInfo = tempdata;
    end
    
end

