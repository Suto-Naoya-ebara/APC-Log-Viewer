function [ Err, Warn ] = SetLatestStdPressure( GroupName, LatestStdPressure, TableNumber )
%   SetLatestIniAreaThick 各GroupNameの最新のIniAreaThickをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       LatestStdPressure :
%       TableNumber : 
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'LatestStdPressure', LatestStdPressure, TableNumber );
end

