function [ Err, Warn, LatestRRCorrectFactor ] = GetLatestRRCorrectFactor(GroupName, TableNumber)
%GetLatestRRCorrectFactor この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, LatestRRCorrectFactor ] = GetGroupInfo( TableNumber, 'LatestRRCorrectFactor', GroupName );
    
end

