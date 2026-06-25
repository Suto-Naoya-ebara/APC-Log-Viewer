function [ Err, Warn, LatestCMPModel ] = GetLatestCMPModelAPC(GroupName, TableNumber)
%GETCMPMODEL この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, LatestCMPModel ] = GetGroupInfo( TableNumber, 'LatestCMPModel', GroupName );