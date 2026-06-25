function [ Err, Warn ] = CreateGroupInfoFile( TableNumber, in_MAXGROUPINFO)
%CREATECALCULOGFILE この関数の概要をここに記述
%   詳細説明をここに記述
    global MAXGROUPINFO

    Err= 0 ;
    Warn = 0;

    if nargin == 2
        MAXGROUPINFO = in_MAXGROUPINFO;
    end
    
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    CreatedTime = clock;
    UpdatedTime = CreatedTime;
    
%     tempGroupInfo = struct('GroupName','', 'LatestPreThick', [], 'BasePreThick', [], ...
%         'LatestStdPressure', [],'BaseStdPressure', [], ...
%         'CMPModel', [], ...
%         'RefBaseStdPressure', {cell(5,1)}, 'PadLifeModel', []);
%     tempGroupInfo = struct('GroupName','', 'LatestPreThick', [], 'BasePreThick', [], ...
%         'LatestStdPressure', [],'BaseStdPressure', [], ...
%         'CMPModel', [], ...
%         'RefStdPressure', [], 'PadLifeModel', [], ...
%         'LatestRecipe', [], ...
%         'AlarmCondi', []);
    [ DefaultGroupInfo ] = GetDefaultGroupInfo();
    GroupInfo = repmat(DefaultGroupInfo, MAXGROUPINFO, 1);

    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo'); 
end

