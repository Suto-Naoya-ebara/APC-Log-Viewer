 function [ out_Err, out_Warn, out_Version ] = SetWorkFolder( in_WorkFolder )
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
    if exist([in_WorkFolder '\Debug1\AirbagPressAPC\'], 'dir') ~= 0
        save([in_WorkFolder '\Debug1\AirbagPressAPC\SetWorkFolder-In.mat'], 'in_WorkFolder');
    elseif exist([in_WorkFolder '\Debug\AirbagPressAPC\'], 'dir') ~= 0
        CalcuStartTime = datestr(now,'yyyymmddHHMMSSFFF');
        save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-In.mat'], 'in_WorkFolder', 'CalcuStartTime');
    end
    
    WorkFolder = Clone(in_WorkFolder);
    
    [ Err, Warn, Version, MidData ] = Sim_SetWorkFolder(WorkFolder);
    
    out_Err = Clone(Err);
    out_Warn = Clone(Warn);
    out_Version = Clone(Version);
    
    g_MidData = MidData;
    
    if exist([in_WorkFolder '\Debug1\AirbagPressAPC\'], 'dir') ~= 0
        FileName = [in_WorkFolder 'Debug1\AirbagPressAPC\AutoOutFile.ini'];
        [Err , temp_Err, nSize] = ReadInifile( 'SetWorkFolder', 'out_Err', FileName, 'number');
        if Err == 0
            out_Err = temp_Err;
        end
        [Err , temp_Warn, nSize] = ReadInifile( 'SetWorkFolder', 'out_Warn', FileName, 'number');
        if Err == 0
            out_Warn = temp_Warn;
        end
        [Err , temp_Version, nSize] = ReadInifile( 'SetWorkFolder', 'out_Version', FileName, 'number');
        if Err == 0
            out_Version = temp_Version;
        end
        if out_Err ~= 0
            save([in_WorkFolder '\Debug1\AirbagPressAPC\SetWorkFolder-Error(' num2str(out_Err) ').mat'], ...
                'out_Err', 'out_Warn', 'out_Version', 'MidData');
        elseif out_Warn ~= 0
            save([in_WorkFolder '\Debug1\AirbagPressAPC\SetWorkFolder-Warn(' num2str(out_Warn) ').mat'], ...
                'out_Err', 'out_Warn', 'out_Version', 'MidData');
        else
            save([in_WorkFolder '\Debug1\AirbagPressAPC\SetWorkFolder-Out.mat'], ...
                'out_Err', 'out_Warn', 'out_Version');
        end
        return
    elseif exist([in_WorkFolder '\Debug\AirbagPressAPC\'], 'dir') ~= 0
        if out_Err ~= 0
            save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-Error(' num2str(out_Err) ').mat'], ...
                'out_Err', 'out_Warn', 'out_Version', 'MidData');
        elseif out_Warn ~= 0
            save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-Warn(' num2str(out_Warn) ').mat'], ...
                'out_Err', 'out_Warn', 'out_Version', 'MidData');
        else
            CalcuEndTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-Out.mat'], ...
                'out_Err', 'out_Warn', 'out_Version', 'CalcuEndTime');
        end
    end
    
catch ME
    out_Err = 9;
    if exist('ME', 'var') ~= 0 && exist('in_WorkFolder', 'var') ~= 0 
        if exist([in_WorkFolder '\Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([in_WorkFolder '\Debug\AirbagPressAPC\SetWorkFolder-Error(' num2str(out_Err) ').mat'], ...
                'ME');
        end
    end
end
end