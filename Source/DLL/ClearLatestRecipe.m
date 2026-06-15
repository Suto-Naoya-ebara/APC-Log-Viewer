function [ Err, Warn ] = ClearLatestRecipe(TableNumber)
%CLEARLATESTRECIPE この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 0;
    Warn = 0;
    
    [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0 || ExistFlag == 0, return, end
    
    [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if any(isfield(GroupInfo(1), {'GroupName', 'LatestRecipe'}) ~= 1)
        Err = 54;
        return
    end
    
    NumGroupInfo = numel(GroupInfo);
    
    for i_grp=1:NumGroupInfo
        if strcmp(GroupInfo(i_grp).GroupName, '')
            break
        end
        GroupInfo(i_grp).LatestRecipe = [];
    end
    
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    UpdatedTime = clock;
    save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');

end

