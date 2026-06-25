function [ Err, Warn, TableInfoFileName ] = GetTableInfoFileName( TableNumber )
%   GetGroupInfoFileName path‚ðŠÜ‚ß‚½GroupInfoƒtƒ@ƒCƒ‹–¼‚ð•Ô‚·
%
%   
    Err = 0;
    Warn = 0;
    TableInfoFileName = '';
    
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    TableInfoFileName = [WorkFolder 'TableInfo' num2str(TableNumber) '.mat'];
end

