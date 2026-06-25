function [ Err, Warn, GatingCondi ] = GetGatingCondi(GroupName, TableNumber)
%GETGATINGCONDI この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, GatingCondi ] = GetGroupInfo( TableNumber, 'GatingCondi', GroupName );
    
end

