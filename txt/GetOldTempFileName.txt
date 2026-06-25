function [ Err, Warn, OldTempFileName ] = GetOldTempFileName( TableNumber, NumExclude )
%   GetGroupInfoFileName path‚ðŠÜ‚ß‚½GroupInfoƒtƒ@ƒCƒ‹–¼‚ð•Ô‚·
%
%   
    Err = 0;
    Warn = 0;
    OldTempFileName = '';
    
    if exist('NumExclude', 'var') == 0
         NumExclude = 0;
    end
    
    [Err, OldLogFolder] = GetOldDataFolder(TableNumber);
    if Err ~= 0, return, end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );
    
    LogList = dir(OldLogFolder);
    NumLogData = numel(LogList);
    if NumLogData-NumExclude < 1
        Warn = 4;
        return
    end
    OldLogFolder = [OldLogFolder LogList(end-NumExclude).name '\'];
    OldTempFileName = [OldLogFolder FileName_SD];
    
end
