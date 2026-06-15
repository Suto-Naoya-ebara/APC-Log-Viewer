function [ Err, Warn ] = SetGroupInfo( GroupName, FieldName, FieldValue, TableNumber )
%   SetGroupInfo GroupInfoファイルにパラメータ(FieldName)を設定する
%   詳細説明をここに記述

    Err = 0;
    Warn = 0;
 
    [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ExistFlag == 0
        [ Err, Warn ] = CreateGroupInfoFile( TableNumber );
        if Err ~= 0 || Warn ~= 0, return, end
    end
    
    [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if any(isfield(GroupInfo(1), {'GroupName', FieldName}) ~= 1)
        Err = 54;
        return
    end
    
    NumGroupInfo = numel(GroupInfo);
    
    [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
    if Err ~= 0 || Warn ~= 0, return, end
    
    Index = find(strcmp(GroupName, GroupNameList), 1);
    if isempty(Index) == 1
        fields = fieldnames(GroupInfo(1));
        for i_field = 1:numel(fields)
            if strcmp(fields{i_field}, 'GroupName')
                    tempGroupInfo.GroupName = GroupName;
            elseif strcmp(fields{i_field}, FieldName)
                    tempGroupInfo.(FieldName) = FieldValue;
            else
                    tempGroupInfo.(fields{i_field}) = [];
            end
        end
        GroupInfo = [tempGroupInfo; GroupInfo(1:end-1)];
    else
        if Index == 1
            GroupInfo(1).(FieldName) = FieldValue;
        else
            tempGroupInfo = GroupInfo(Index);
            tempGroupInfo.(FieldName) = FieldValue;
            GroupInfo = [tempGroupInfo; GroupInfo(setdiff(1:NumGroupInfo, Index)) ];
        end
    end
    
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    UpdatedTime = clock;
    if exist(GroupInfoFileName, 'file') == 0
        CreatedTime = UpdatedTime;
        save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo');
    else
        save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');
    end

end

