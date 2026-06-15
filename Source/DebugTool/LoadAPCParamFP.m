function [WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, Err ] ...
    = LoadAPCParamFP(WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, TableNumber, WorkFolder  )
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
                IniThickData.NumIniThickData=0;
                IniThickData.IniThick=[];
                IniThickData.Ini_X_Point=[];
                IniThickData.Ini_Y_Point=[];
            end
        end
        
        % TargetType                 制御タイプ　(0:残膜プロファイル、1:R.A.プロファイル)
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'TargetType', FileName, 'number');
        if Err == 0
            ControlOption.TargetType = ReturnedData;
        end
        
        % GRPValid
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'GRPValid', FileName, 'number');
        if Err == 0
            ControlOption.GRPValid = ReturnedData;
        else
            ControlOption.GRPValid = [];
        end
        
        % LRPValid 
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'LRPValid', FileName, 'number');
        if Err == 0
            ControlOption.LRPValid = ReturnedData;
        else
            ControlOption.LRPValid = [];
        end
        
        % Priority 
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'PriorityLevel', FileName, 'number');
        if Err == 0
            ControlOption.PriorityLevel = ReturnedData;
        else
            ControlOption.PriorityLevel = [];
        end
                
        % Lambda
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'Lambda', FileName, 'number');
        if Err == 0
            ControlOption.Lambda = ReturnedData;
        else
            ControlOption.Lambda = [];
        end

        % GRPMax 
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'GRPMax', FileName, 'number');
        if Err == 0
            ConstraintCondi.GRPMax = ReturnedData;
        else
            ConstraintCondi.GRPMax = [];
        end
        
        % GRPMin 
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'GRPMin', FileName, 'number');
        if Err == 0
            ConstraintCondi.GRPMin = ReturnedData;
        else
            ConstraintCondi.GRPMin = [];
        end
        
        % GRPSetMin
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'GRPSetMin', FileName, 'number');
        if Err == 0
            ConstraintCondi.GRPSetMin = ReturnedData;
        end
        
        % LRPMax
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'LRPMax', FileName, 'number');
        if Err == 0
            ConstraintCondi.LRPMax = ReturnedData;
        end
        
        % LRPMin
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'LRPMin', FileName, 'number');
        if Err == 0
            ConstraintCondi.LRPMin = ReturnedData;
        end
        
        % LRPSetMin
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'LRPSetMin', FileName, 'number');
        if Err == 0
            ConstraintCondi.LRPSetMin = ReturnedData;
        end
        
        % DiscrimCondi
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'flgDiscrimCondi1', FileName, 'number');
        if Err == 0   
            ConstraintCondi.flgDiscrimCondi1 = ReturnedData;
        end
        
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondiMax1', FileName, 'number');
        if Err == 0   
            ConstraintCondi.DiscrimCondiMax1 = ReturnedData;
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondiMin1', FileName, 'number');
        if Err == 0   
            ConstraintCondi.DiscrimCondiMin1 = ReturnedData;
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'flgDiscrimCondi2', FileName, 'number');
        if Err == 0   
            ConstraintCondi.flgDiscrimCondi2 = ReturnedData;
        end
        
        %         if Err == 0 && nSize == 3
%             ConstraintCondi.DiscrimCondi(1).FlgConstraint = ReturnedData(1);
%             ConstraintCondi.DiscrimCondi(2).FlgConstraint = ReturnedData(2);
%             ConstraintCondi.DiscrimCondi(3).FlgConstraint = ReturnedData(3);
%         else
%             ConstraintCondi.DiscrimCondi(1).FlgConstraint = 0;
%             ConstraintCondi.DiscrimCondi(2).FlgConstraint = 0;
%             ConstraintCondi.DiscrimCondi(3).FlgConstraint = 0;
%         end
% 
%         [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi1', FileName, 'number');
%         if Err == 0
%             ConstraintCondi.DiscrimCondi(1).Coeff = ReturnedData;
%         else
%             ConstraintCondi.DiscrimCondi(1).Coeff = [];
%         end    
% 
%         [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi2', FileName, 'number');
%         if Err == 0
%             ConstraintCondi.DiscrimCondi(2).Coeff = ReturnedData;
%         else
%             ConstraintCondi.DiscrimCondi(2).Coeff = [];
%         end
% 
%         [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi3', FileName, 'number');
%         if Err == 0
%             ConstraintCondi.DiscrimCondi(3).Coeff = ReturnedData;
%         else
%             ConstraintCondi.DiscrimCondi(3).Coeff = [];
%         end
%     end
    
        % StdPressCalcMode
        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'StdPressCalcMode', FileName, 'number');
        if Err == 0
            StdPressCondi.StdPressCalcMode = ReturnedData;
        end
        
        % AreaConsidInterference
        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'ArealessStartArea', FileName, 'number');
        if Err == 0   
            StdPressCondi.ArealessStartArea = ReturnedData;
        end
        
        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'ArealessEndArea', FileName, 'number');
        if Err == 0   
            StdPressCondi.ArealessEndArea = ReturnedData;
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'StdPressSelection', FileName, 'number');
        if Err == 0
            StdPressCondi.StdPressSelection = ReturnedData;
            if ReturnedData == 5
                ReturnedData
            end
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'StdPressGroupName', FileName, 'string');
        if Err == 0
            if isempty(ReturnedData)
                StdPressCondi.StdPressGroupName = {'';'';'';''};
            else
                StdPressCondi.StdPressGroupName = ReturnedData;
            end
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'StdPressAvg', FileName, 'number');
        if Err == 0
            StdPressCondi.StdPressAvg = ReturnedData;
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'EffectiveWaferCondi', FileName, 'number');
        if Err == 0
            StdPressCondi.EffectiveWaferCondi = ReturnedData;
        end
        
        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'EffectiveWaferValue', FileName, 'number');
        if Err == 0
            StdPressCondi.EffectiveWaferValue = ReturnedData;
        end
        
        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'flgRRCorrectFactor', FileName, 'number');
        if Err == 0
            StdPressCondi.flgRRCorrectFactor = ReturnedData;
        end

        [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'RRCorrectFactor', FileName, 'number');
        if Err == 0
            StdPressCondi.RRCorrectFactor = repmat(ReturnedData,1,4);
        end

    end

