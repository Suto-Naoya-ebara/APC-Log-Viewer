function [ Err, Warn ] = CopyGroupInfo( OriGroupName, DestGroupName, TableNumber )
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
    
    NumGroupInfo = numel(GroupInfo);
    
    [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
    if Err ~= 0 || Warn ~= 0, return, end
    
    OriIndex = find(strcmp(OriGroupName, GroupNameList), 1);
    DestIndex = find(strcmp(DestGroupName, GroupNameList), 1);
    if isempty(OriIndex)
        Err = 55;
        return
    end
        
    tempGroupInfo = GroupInfo(OriIndex);
    tempGroupInfo.GroupName = DestGroupName;
    if isempty(DestIndex)
        GroupInfo = [tempGroupInfo; GroupInfo(1:end-1)];
    else
        if DestIndex == 1
            GroupInfo(1) = tempGroupInfo;
        else
            GroupInfo = [tempGroupInfo; GroupInfo(setdiff(1:NumGroupInfo, DestIndex)) ];
        end
    end
    [ Err, Warn, NewPadLifeModel ] = GetPadLifeModel(OriGroupName,TableNumber);
    SetPadLifeModel(DestGroupName,NewPadLifeModel,TableNumber);
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if exist(GroupInfoFileName, 'file') == 0
        save(GroupInfoFileName, 'GroupInfo');
    else
        save(GroupInfoFileName, '-append', 'GroupInfo');
    end

end

