function [ Err, Warn, GroupInfo ] = GetGroupInfo( TableNumber, FieldName, GroupName )
%   GETGROUPINFO この関数の概要をここに記述
%   詳細説明をここに記述

    GroupInfo = [];
    
    if exist('GroupName', 'var') == 1
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0, return, end
    
        [Err, Warn, tempFieldValue] = GetGroupInfo(TableNumber, FieldName);
        if Err ~= 0 || Warn ~= 0, return, end
    
        Index = find(strcmp(GroupName, GroupNameList), 1);
    
        if isempty(Index) == 1
            Warn = 1;
            return
        end
        GroupInfo = tempFieldValue{Index};
        
    else
        [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
        if Err ~= 0 || Warn ~= 0, return, end
    
        if exist(GroupInfoFileName, 'file') == 0
            [ Err, Warn ] = CreateGroupInfoFile( TableNumber);
            if Err ~= 0 || Warn ~= 0
                Err = 51;
                return
            end
        end
    
        tempdata = load(GroupInfoFileName);
        if isfield(tempdata, 'GroupInfo') ~= 1
            Err = 52;
            return
        end
    
        tempGroupInfo = tempdata.GroupInfo;
        NumGroupInfo = numel(tempGroupInfo);
        
        if exist('FieldName', 'var') == 1
            if isfield(tempGroupInfo, FieldName) == 1
                GroupInfo = cell(NumGroupInfo, 1);
                for i_data = 1:NumGroupInfo
                    GroupInfo{i_data} = tempGroupInfo(i_data).(FieldName);
                end
            else
                Err = 53;
                return
            end
        else
            GroupInfo = tempGroupInfo;
        end
    end
    
    
end

