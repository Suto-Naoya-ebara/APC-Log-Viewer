function [ Err, Warn ] = SetLatestRRCorrectFactor( GroupName, LatestRRCorrectFactor, TableNumber )
%   SetLatestIniAreaThick GroupNameの直近のIniAreaThickをファイルにバッファ
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       LatestRRCorrectFactor, 
%       TableNumber
%
%   Output args

    [ Err, Warn ] = SetGroupInfo( GroupName, 'LatestRRCorrectFactor', LatestRRCorrectFactor, TableNumber );
end

