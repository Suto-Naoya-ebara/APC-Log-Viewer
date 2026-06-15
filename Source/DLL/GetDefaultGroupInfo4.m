function [ DefaultGroupInfo ] = GetDefaultGroupInfo4( )
%GETDEFAULTGROUPINFO この関数の概要をここに記述
%   詳細説明をここに記述

DefaultGroupInfo = struct('GroupName','', 'LatestPreThick', [], 'BasePreThick', [], ...
        'LatestStdPressure', [],'BaseStdPressure', [], ...
        'CMPModel', []);