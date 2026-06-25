function [ Err, Warn, ModelInfo ] = CalcuPadLifeModelInfo( WfData, StdPressGroupName, ...
                        EffectiveWaferCondi, EffectiveWaferValue, TableNumber)
%CALCUPADLIFEMODELINFO この関数の概要をここに記述
%   詳細説明をここに記述

    Err = 0; 
    Warn = 0;
    ModelInfo = [];
    
    GroupName = WfData.GroupName;
    WaferCount = WfData.WaferCount;
    PadUsedTime = WfData.PadUsedTime;
    
    [ Err, WorkFolder ] = GetWorkFolder();
    if Err~=0, return, end
    SD_FileName = GetTempFileName_SD( TableNumber );
    
    tempdata = load([WorkFolder SD_FileName], 'CalcCondi');
    if any(~isfield(tempdata, 'CalcCondi'))
        Err = 1;
        return
    end
    CalcCondi = tempdata.CalcCondi;
    
    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(StdPressGroupName, TableNumber);
    if Err~=0 || Warn~=0 || isempty(PadLifeModel) || PadLifeModel.NumWaferData==0
        Err = 2;
        return
    end
    
    Model_PadUsedTime = PadLifeModel.PadUsedTime;
    Model_WaferCount = PadLifeModel.WaferCount;
    Model_PoliCondi = PadLifeModel.PoliCondi;
    Model_ThickData = PadLifeModel.ThickData;

    
    switch EffectiveWaferCondi
        case {0, 1} % WaferCount
            [Model_WaferCount, tempindex] = sort(Model_WaferCount);
            if EffectiveWaferValue > 0
                tempindex = tempindex(abs(Model_WaferCount-WaferCount)<=EffectiveWaferValue);
            end
            upperIndex = min(tempindex(Model_WaferCount(tempindex)>=WaferCount));
            if ~isempty(upperIndex)
                diffUpperWaferCondi = Model_WaferCount(upperIndex)-WaferCount;
            end
            
            lowerIndex = max(tempindex(Model_WaferCount(tempindex)<=WaferCount));
            if ~isempty(lowerIndex)
                diffLowerWaferCondi = WaferCount- Model_WaferCount(lowerIndex);
            end
            
        case 2 % PadUsedTime
            [Model_PadUsedTime, tempindex] = sort(Model_PadUsedTime);
            if EffectiveWaferValue > 0
                tempindex = tempindex(abs(Model_PadUsedTime-PadUsedTime)<=EffectiveWaferValue*60);
            end
            upperIndex = min(tempindex(Model_PadUsedTime(tempindex)>=PadUsedTime));
            if ~isempty(upperIndex)
                diffUpperWaferCondi = Model_PadUsedTime(upperIndex)-PadUsedTime;
            end
            
            lowerIndex = max(tempindex(Model_PadUsedTime(tempindex)<=PadUsedTime));
            if ~isempty(lowerIndex)
                diffLowerWaferCondi = PadUsedTime - Model_PadUsedTime(lowerIndex);
            end
            
        otherwise
            Err = 3;
            return
    end
    
    [ dmy, dmy, CMPModel ] = GetCMPModelAPC(GroupName, TableNumber);
    if ~isempty(CMPModel)
        CMPModel.GroupName = GroupName;
    else
        [ dmy, dmy, CMPModel ] = GetCMPModelAPC(StdPressGroupName, TableNumber);
        if ~isempty(CMPModel)
            CMPModel.GroupName = StdPressGroupName;
        end
    end
    
    if ~isempty(upperIndex)
        [ upperStdPressure, upperKFactor ] = CalcuStdPressurePadLifeModel( Model_PoliCondi{upperIndex}, Model_ThickData{upperIndex}, CalcCondi, CMPModel );
    end
    
    if ~isempty(lowerIndex)
        [ lowerStdPressure, lowerKFactor ] = CalcuStdPressurePadLifeModel( Model_PoliCondi{lowerIndex}, Model_ThickData{lowerIndex}, CalcCondi, CMPModel );
    end
    
    if ~isempty(upperIndex) && ~isempty(lowerIndex)
        if diffUpperWaferCondi ~= 0 || diffLowerWaferCondi ~= 0
            StdPressInfo.C = (diffLowerWaferCondi*upperStdPressure.C + diffUpperWaferCondi*lowerStdPressure.C)/(diffUpperWaferCondi+diffLowerWaferCondi);
            StdPressInfo.D = (diffLowerWaferCondi*upperStdPressure.D + diffUpperWaferCondi*lowerStdPressure.D)/(diffUpperWaferCondi+diffLowerWaferCondi);
            KFactor = (diffLowerWaferCondi*upperKFactor + diffUpperWaferCondi*lowerKFactor)/(diffUpperWaferCondi+diffLowerWaferCondi);
        else
            StdPressInfo.C = (upperStdPressure.C + lowerStdPressure.C)/2;
            StdPressInfo.D = (upperStdPressure.D + lowerStdPressure.D)/2;
            KFactor = (upperKFactor + lowerKFactor)/2;
        end
    elseif ~isempty(upperIndex)
        StdPressInfo = upperStdPressure;
        KFactor = upperKFactor;        
    elseif ~isempty(lowerIndex)
        StdPressInfo = lowerStdPressure;
        KFactor = lowerKFactor;
    else % isempty(upperIndex) && isempty(lowerIndex)
        Warn = 1;
        return
    end
    ModelInfo = struct('WaferID', 'PadLifeModel', 'WaferCount', WaferCount, 'PadUsedTime', PadUsedTime, 'StdPressInfo', StdPressInfo, 'CMPModel', CMPModel, 'KFactor', KFactor);
    
    
    
    
    
    
    
    
    
    
    
    
    
    