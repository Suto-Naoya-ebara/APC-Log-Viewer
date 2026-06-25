function [ out_Err, out_Warn ] = DeleteData( in_WfData, in_TableNumber )
%DELETEDATA この関数の概要をここに記述
%   詳細説明をここに記述

global g_MidData

out_Err = 0;
out_Warn = 0;

try    
    StrDate = datestr(now,'yyyymmddHHMMSSFFF');
    [ Err, WorkFolder ] = GetWorkFolder( );
    
    if Err == 0
        if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_TableNumber');
            FileName = [WorkFolder 'APCParam\AutoOutFile.ini'];            
            [Err , out_Err, nSize] = ReadInifile( 'DeleteData', 'out_Err', FileName, 'number');
            [Err , out_Warn, nSize] = ReadInifile( 'DeleteData', 'out_Warn', FileName, 'number');
            save([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn');
            return
        elseif exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            CalcuStartTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\DeleteData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_TableNumber', 'CalcuStartTime');
        end
    end
    
    WfData = Clone(in_WfData);
    TableNumber = Clone(in_TableNumber);
    
    [ Err, Warn, MidData ] = Sim_DeleteData( WfData, TableNumber );
    
    out_Err = Clone(Err);
    out_Warn = Clone(Warn);
    
    g_MidData = MidData;
    
    if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        if out_Err ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'MidData');
        elseif out_Warn ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'MidData');
        else
            CalcuEndTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'CalcuEndTime');
        end
    end
    
catch ME
    out_Err = 239;
    if exist('ME', 'var') ~= 0 && exist('WorkFolder', 'var') ~= 0 && exist('in_TableNumber', 'var') ~= 0 && exist('StrDate', 'var') ~= 0
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'ME');
        end
    end
end
end