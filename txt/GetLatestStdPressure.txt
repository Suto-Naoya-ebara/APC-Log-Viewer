function [ Err, Warn, LatestStdPressure ] = GetLatestStdPressure(GroupName, TableNumber)
%GETLATESTINIAREATHICK この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, LatestStdPressure ] = GetGroupInfo( TableNumber, 'LatestStdPressure', GroupName );
    
end

