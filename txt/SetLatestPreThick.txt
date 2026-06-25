function [ Err, Warn ] = SetLatestPreThick( GroupName, LatestPreThick, TableNumber )
%   SetLatestIniAreaThick GroupNameの直近のIniAreaThickをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       LatestIniThick : Initial Thickness 
%       TableNumber : Table Number(1-4)
%
%   Output args
%       Err : Error Code
%       Warn : Warning Code

    [ Err, Warn ] = SetGroupInfo( GroupName, 'LatestPreThick', LatestPreThick, TableNumber );
    
end

