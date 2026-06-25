function [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber )
%   GetGroupInfoFileName path‚ðŠÜ‚ß‚½GroupInfoƒtƒ@ƒCƒ‹–¼‚ð•Ô‚·
%
%   
    Err = 0;
    Warn = 0;
    GroupInfoFileName = '';
    
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    GroupInfoFileName = [WorkFolder 'GroupInfo' num2str(TableNumber) '.mat'];
end

