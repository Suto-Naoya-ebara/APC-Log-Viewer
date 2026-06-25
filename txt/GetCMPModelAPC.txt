function [ Err, Warn, CMPModel ] = GetCMPModelAPC(GroupName, TableNumber)
%GETCMPMODEL この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, CMPModel ] = GetGroupInfo( TableNumber, 'CMPModel', GroupName );