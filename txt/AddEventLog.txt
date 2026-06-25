function [ Err ] = AddEventLog( strEventLog, TableNumber )
%ADDEVENTLOG この関数の概要をここに記述
%   詳細説明をここに記述

[tempErr, WorkFolder] = GetWorkFolder();
if tempErr~=0
    Err = 241; 
end
EventLogFileName = [WorkFolder GetEventLogFileName( TableNumber )];

fid = fopen(EventLogFileName, 'a');
fprintf(fid,[datestr(clock(),'yyyy/mm/dd HH:MM:SS.FFF') ' %s \r\n'], strEventLog);
fclose(fid);