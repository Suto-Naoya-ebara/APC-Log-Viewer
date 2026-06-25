function [ Err, Warn, GatingWaferCount ] = GetGatingWaferCount(GroupName, TableNumber)
%   GETLATESTINIAREATHICK この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, GatingWaferCount ] = GetGroupInfo( TableNumber, 'GatingWaferCount', GroupName );
end

