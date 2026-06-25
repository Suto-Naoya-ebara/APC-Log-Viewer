function [ Err, OldDataFolder ] = GetOldDataFolder(TableNumber )
%GETWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述

OldDataFolder = '';

[ Err, WorkFolder ] = GetWorkFolder();
if Err~=0, return, end

OldDataFolder = [WorkFolder 'OldData' num2str(TableNumber) '\'];
