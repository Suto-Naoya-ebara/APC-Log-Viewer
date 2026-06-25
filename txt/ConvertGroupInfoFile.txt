function [Err, Warn] = ConvertGroupInfoFile(TableNumber, ConfirmationFlag)

    strDate = datestr(now,'yyyymmddHHMMSSFFF');
    
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err~=0 || Warn~=0 || exist(GroupInfoFileName, 'file')==0
        return 
    end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        Err = 1;
        return
    end
    
    [ DefaultGroupInfo ] = GetDefaultGroupInfo( );
    GroupInfoFieldName = fieldnames(DefaultGroupInfo);
    NumGroupInfoField = numel(GroupInfoFieldName);
    
    if all(isfield(data.GroupInfo, GroupInfoFieldName))
        return
    end
    
    if nargin >= 2 && ConfirmationFlag == 1
        selection = questdlg(['Group Information File of Table' TableNo2Str(TableNumber) ' is old version. Do you convert it to new format?'], 'Confirmation', 'Convert', 'Cancel', 'Convert');
        if strcmp(selection, 'Cancel')
            return
        end 
    end
    
    movefile(GroupInfoFileName, [GroupInfoFileName(1:end-4) '_BU' strDate '.mat']) 
    
    [ Err, Warn ] = CreateGroupInfoFile( TableNumber, numel(data.GroupInfo));
    if Err~=0 || Warn~=0
        return
    end
    
    for iGroup = numel(data.GroupInfo):-1:1
        if ~isempty(data.GroupInfo(iGroup).GroupName)
            for i_field=1:NumGroupInfoField
                if isfield(data.GroupInfo(iGroup), GroupInfoFieldName{i_field})
                    [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, GroupInfoFieldName{i_field}, data.GroupInfo(iGroup).(GroupInfoFieldName{i_field}), TableNumber );
                    if Err~=0 || Warn~=0
                        return
                    end
                end
            end
            
%             if isfield(data.GroupInfo(iGroup), 'LatestPreThick')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'LatestPreThick', data.GroupInfo(iGroup).LatestPreThick, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'BasePreThick')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'BasePreThick', data.GroupInfo(iGroup).BasePreThick, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'LatestStdPressure')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'LatestStdPressure', data.GroupInfo(iGroup).LatestStdPressure, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'BaseStdPressure')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'BaseStdPressure', data.GroupInfo(iGroup).BaseStdPressure, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'CMPModel')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'CMPModel', data.GroupInfo(iGroup).CMPModel, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'RefStdPressure')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'RefStdPressure', data.GroupInfo(iGroup).RefStdPressure, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'PadLifeModel')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'PadLifeModel', data.GroupInfo(iGroup).PadLifeModel, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'LatestRecipe')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'LatestRecipe', data.GroupInfo(iGroup).LatestRecipe, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
%             if isfield(data.GroupInfo(iGroup), 'AlarmCondi')
%                 [ Err, Warn ] = SetGroupInfo( data.GroupInfo(iGroup).GroupName, 'AlarmCondi', data.GroupInfo(iGroup).AlarmCondi, TableNumber );
%                 if Err~=0 || Warn~=0
%                     return
%                 end
%             end
        end
    end
    
    CreatedTime = data.CreatedTime;
    UpdatedTime = data.UpdatedTime;
    
    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', '-append');
end

function [TableStr] = TableNo2Str(TableNo)
    switch TableNo
        case 1
            TableStr = 'A';
        case 2
            TableStr = 'B';
        case 3
            TableStr = 'C';
        case 4
            TableStr = 'D';    
    end
end