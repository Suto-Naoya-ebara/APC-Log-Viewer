function [ Err, Warn, LatestRecipe ] = GetLatestRecipe(GroupName, TableNumber)
%GETLATESTINIAREATHICK この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, LatestRecipe ] = GetGroupInfo( TableNumber, 'LatestRecipe', GroupName );
    
end

