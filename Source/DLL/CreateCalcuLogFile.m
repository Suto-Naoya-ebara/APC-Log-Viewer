function [ Error ] = CreateGroupInfoFile( TableNumber )
%CREATECALCULOGFILE この関数の概要をここに記述
%   詳細説明をここに記述

    MAXGROUPINFO = 1000;
    
    Error=0;
    
    [Error, WorkFolder] = GetWorkFolder();
    if Error ~= 0, return, end
    GroupInfoFileName = [WorkFolder GetGroupInfoFileName( TableNumber )];

    if exist(GroupInfoFileName, 'file') ~= 0
        return
    end
    
    GroupInfo = repmat(struct('GroupName','', 'IniAreaThick', [], 'BaseStdPressure', []), MAXGROUPINFO, 1);

    save(GroupInfoFileName, 'GroupInfo'); 
   
end

