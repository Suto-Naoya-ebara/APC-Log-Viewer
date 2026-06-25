function [ EventLogFileName ] = GetEventLogFileName( TableNumber )
%GETEVENTLOGNAME この関数の概要をここに記述
%   詳細説明をここに記述

EventLogFileName = ['EventLog' num2str(TableNumber) '.txt'];