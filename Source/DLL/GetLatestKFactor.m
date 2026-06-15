function [ Err, Warn, LatestKFactor ] = GetLatestKFactor( GroupName, TableNumber )
%GETLATESTKFACTOR この関数の概要をここに記述
%   詳細説明をここに記述

        [ Err, Warn, LatestKFactor ] = GetGroupInfo( TableNumber, 'LatestKFactor', GroupName );
end
