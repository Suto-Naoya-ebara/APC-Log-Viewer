function [WfData, PoliCondi, ThickData, Err ] ...
    = LoadAPCParamSD(WfData, PoliCondi, ThickData, TableNumber, WorkFolder  )
%LoadAPCParamIni この関数の概要をここに記述
%   詳細説明をここに記述
    if isfield(WfData, 'GroupName') == 0
        FileName = [WorkFolder 'APCParam\''_APCParam.ini'];
    else
        GroupName = WfData.GroupName;
        FileName = [WorkFolder 'APCParam\' GroupName '_T' num2str(TableNumber) '_APCParam.ini'];        
    end
    % inifilemode 
    % 0:inifile使用しない 
    % 1:inifile使用 

    
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Common', 'EnableTestMode', FileName, 'number');
    if Err == 0         
        EnableTestMode = ReturnedData;
    else
        EnableTestMode = 0;
    end
    
    if EnableTestMode==1
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ITMSetting', 'PreMeasurement', FileName, 'number');
        if Err == 0
            PreMeasurement = ReturnedData;
            if PreMeasurement == 0
                ThickData.NumPreThickData=0;
                ThickData.PreThick=[];
                ThickData.Pre_X_Point=[];
                ThickData.Pre_Y_Point=[];
            end
        end
        
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ITMSetting', 'PostMeasurement', FileName, 'number');
        if Err == 0
            PostMeasurement = ReturnedData;
            if PostMeasurement == 0
                ThickData.NumPostThickData=0;
                ThickData.PostThick=[];
                ThickData.Post_X_Point=[];
                ThickData.Post_Y_Point=[];
            end
        end
        
        % flgBaseIniThick
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlSetting', 'flgBaseIniThick', FileName, 'number');
        if Err == 0
            WfData.flgBaseIniThick = ReturnedData;
        end
        
        % flgBaseStdPressure
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlSetting', 'flgBaseStdPressure', FileName, 'number');
        if Err == 0
            WfData.flgBaseStdPressure = ReturnedData;
        end
        
        % LRPValid 
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlSetting', 'flgStoreData', FileName, 'number');
        if Err == 0
            WfData.flgStoreData = ReturnedData;
        end
        
        
    end

