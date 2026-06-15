function [ out_Err, out_Warn, out_Version ] = SetWorkFolderAPC( in_WorkFolder )
%   SetWorkFolder 装置起動時にワークフォルダの設定をおこなう
%
%     Input args:
%       in_WorkFolder : Path of workfolder in which temporally files and log files would be saved
%
%     Output args:
%       Err : Error Code(正常時: 0を返す)
%       Warn : Warning Code(正常時: 0を返す)
%       Version

global g_MidData

out_Err = 0;
out_Warn = 0;
out_Version = [];

try
    if exist([in_WorkFolder '\Debug\AirbagPressAPC\'], 'dir') ~= 0
        save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-In.mat'], 'in_WorkFolder');
    elseif exist([in_WorkFolder '\Debug1\AirbagPressAPC\'], 'dir') ~= 0
        save([in_WorkFolder '\Debug1\AirbagPressAPC\SetWorkFolder-In.mat'], 'in_WorkFolder');
    end
    if exist([in_WorkFolder '\Debug3\'], 'dir') ~= 0
        FileName = [in_WorkFolder '\APCParam\AutoOutFile.ini'];
        [Err , out_Err, nSize] = ReadInifile( 'SetWorkFolder', 'out_Err', FileName, 'number');
        [Err , out_Warn, nSize] = ReadInifile( 'SetWorkFolder', 'out_Warn', FileName, 'number');
        [Err , out_Version, nSize] = ReadInifile( 'SetWorkFolder', 'out_Version', FileName, 'number');
        save([in_WorkFolder '\Debug3\AirbagPressAPC\SetWorkFolder-Out.mat'], ...
            'out_Err', 'out_Warn','out_Version');
        return
    end
    
    WorkFolder = Clone(in_WorkFolder);
    
    [ Err, Warn, Version, MidData ] = Sim_SetWorkFolder(WorkFolder);
    
    out_Err = Clone(Err);
    out_Warn = Clone(Warn);
    out_Version = Clone(Version);
    
    g_MidData = MidData;
    
catch
    out_Err = 9;
end
end