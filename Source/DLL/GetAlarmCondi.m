function [ Err, Warn, AlarmCondi ] = GetAlarmCondi(GroupName, TableNumber)
%GETALARMCONDI この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, AlarmCondi ] = GetGroupInfo( TableNumber, 'AlarmCondi', GroupName );
    
end

