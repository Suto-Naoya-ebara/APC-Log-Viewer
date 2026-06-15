function [ Err ] = KeyInErrorCheck_StoreData( CalcCondi, WfData, PoliCondi, ThickData, AlarmCondi, TableNumber )
%KEYINERRORCHECK_FEEDBACKPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述

    Err = 0;

    
    %%% 入力引数のエラーチェック
    if isstruct(CalcCondi) ~= 1 ...
            || isfield(CalcCondi, 'NumABP') ~= 1 ...
            || isfield(CalcCondi, 'NumGRP') ~= 1 ...
            || isfield(CalcCondi, 'NumLRP') ~= 1 ...
            || isfield(CalcCondi, 'AreaInnerRadius') ~= 1 ...
            || isfield(CalcCondi, 'AreaOuterRadius') ~= 1 ...
            || isfield(CalcCondi, 'MinDivisor') ~= 1 ...
            || isfield(CalcCondi, 'MaxWidth') ~= 1
        Err = 42;
        return
    end 
    
    % WfData構造体のチェック
    if isstruct(WfData) ~= 1 ...
            || isfield(WfData, 'GroupName') ~= 1 ...
            || isfield(WfData, 'WaferID') ~= 1 ...
            || isfield(WfData, 'PadUsedTime') ~= 1 ...
            || isfield(WfData, 'flgBaseIniThick') ~= 1 ...
            || isfield(WfData, 'flgBaseStdPressure') ~= 1 ...
            || isfield(WfData, 'flgStoreData') ~= 1 ...
            || isfield(WfData, 'PolishingProcessResult') ~= 1 ...
            || isfield(WfData, 'CtrlJobID') ~= 1 ...
            || isfield(WfData, 'ProcessJobID') ~= 1 ...
            || isfield(WfData, 'CarrierID') ~= 1 ...
            || isfield(WfData, 'SubstrateID') ~= 1 ...
            || isfield(WfData, 'TotalRecipeID') ~= 1 ...
            || isfield(WfData, 'Source') ~= 1 ...
            || isfield(WfData, 'Destination') ~= 1 ...
            || isfield(WfData, 'ProcessRoute') ~= 1 ...
            || isfield(WfData, 'CleanerRoute') ~= 1 ...
            || isfield(WfData, 'LotID') ~= 1 ...
            || isfield(WfData, 'StartTime') ~= 1 ...
            || isfield(WfData, 'EndingTime') ~= 1 ...
            || isfield(WfData, 'WaferCount') ~= 1
        Err = 43;
        return
    end

    % PoliCondi構造体のチェック
    if isstruct(PoliCondi) ~= 1 ...
            || isfield(PoliCondi, 'PoliTime') ~= 1 ...
            || isfield(PoliCondi, 'ABP') ~= 1 ...
            || isfield(PoliCondi, 'GRP') ~= 1 ...
            || isfield(PoliCondi, 'LRP') ~= 1
        Err = 44;
        return
    end
    
    % ThickData構造体のチェック
    if isstruct(ThickData) ~= 1 ...
            || isfield(ThickData, 'ThickUnit') ~= 1 ...
            || isfield(ThickData, 'NumPreThickData') ~= 1 ...
            || isfield(ThickData, 'NumPostThickData') ~= 1 ...
            || isfield(ThickData, 'PreThick') ~= 1 ...
            || isfield(ThickData, 'PostThick') ~= 1 ...
            || isfield(ThickData, 'Pre_X_Point') ~= 1 ...
            || isfield(ThickData, 'Pre_Y_Point') ~= 1 ...
            || isfield(ThickData, 'Post_X_Point') ~= 1 ...
            || isfield(ThickData, 'Post_Y_Point') ~= 1
        Err = 45;
        return
    end
   
    % AlarmCondi構造体のチェック
    if isstruct(AlarmCondi) ~= 1 ...
            || isfield(AlarmCondi, 'RemProfAlarmType') ~= 1 ...
            || isfield(AlarmCondi, 'RefRemProf') ~= 1 ...
            || isfield(AlarmCondi, 'RemProfIncMax') ~= 1 ...
            || isfield(AlarmCondi, 'RemProfDecMax') ~= 1 ...
            || isfield(AlarmCondi, 'RemProfAbnormalAreaCountMax') ~= 1 ...
            || isfield(AlarmCondi, 'RemProfAbnormalArealessPtCountMax') ~= 1
        Err = 50;
        return
    end
    
    if ~any(TableNumber==[1, 2, 3, 4])
        Err = 46;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumABP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumABP) ...
            || CalcCondi.NumABP < 1 ...
            || round(CalcCondi.NumABP)~=CalcCondi.NumABP
        Err = 100;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumGRP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumGRP) ...
            || CalcCondi.NumGRP < 1 ...
            || round(CalcCondi.NumGRP)~=CalcCondi.NumGRP
        Err = 101;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumLRP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumLRP) ...
            || CalcCondi.NumLRP < 0 ...
            || round(CalcCondi.NumLRP)~=CalcCondi.NumLRP
        Err = 102;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaInnerRadius);
    if nRow ~= CalcCondi.NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaInnerRadius)) ...
            || any(CalcCondi.AreaInnerRadius<0)
        Err = 103;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaOuterRadius);
    if nRow ~= CalcCondi.NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaOuterRadius)) ...
            || any(CalcCondi.AreaOuterRadius-CalcCondi.AreaInnerRadius<0)
        Err = 104;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.MinDivisor);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.MinDivisor) ...
            || CalcCondi.MinDivisor < 1 ...
            || any(round(CalcCondi.MinDivisor)~=CalcCondi.MinDivisor)
        Err = 105;
        return
    end

    [nRow, nCol] = size(CalcCondi.MaxWidth);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.MaxWidth) ...
            || CalcCondi.MaxWidth <= 0
        Err = 106;
        return
    end
    
    [nRow, nCol] = size(WfData.GroupName);
    if ~ischar(WfData.GroupName) || nCol == 0
        Err = 107;
        return
    end
    
    [nRow, nCol] = size(WfData.WaferID);
    if ~ischar(WfData.WaferID) || nCol == 0
        Err = 108;
        return
    end
    
    [nRow, nCol] = size(WfData.PadUsedTime);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WfData.PadUsedTime) ...
            || WfData.PadUsedTime < 0
        Err = 109;
        return
    end
    
    [nRow, nCol] = size(WfData.flgBaseIniThick);
    if nRow ~= 1 || nCol ~= 1 || ~any(WfData.flgBaseIniThick == [0, 1])
        Err = 110;
        return
    end
    
    [nRow, nCol] = size(WfData.flgBaseStdPressure);
    if nRow ~= 1 || nCol ~= 1 || ~any(WfData.flgBaseStdPressure == [0, 1])
        Err = 111;
        return
    end
    
    [nRow, nCol] = size(WfData.flgStoreData);
    if nRow ~= 1 || nCol ~= 1 || ~any(WfData.flgStoreData == [0, 1])
        Err = 112;
        return
    end
    
    [nRow, nCol] = size(WfData.PolishingProcessResult);
    if nRow ~= 1 || nCol ~= 1 || ~any(WfData.PolishingProcessResult == [0, 1])
        Err = 113;
        return
    end
    
    [nRow, nCol] = size(PoliCondi.PoliTime);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(PoliCondi.PoliTime) ...
            || PoliCondi.PoliTime<0
        Err = 114;
        return
    end
    
    [nRow, nCol] = size(PoliCondi.ABP);
    if nRow ~= CalcCondi.NumABP || (nRow>0 && nCol~=1) ...
            || any(isnan(PoliCondi.ABP)) ...
            || any(PoliCondi.ABP<0)
        Err = 115;
        return
    end
    
    [nRow, nCol] = size(PoliCondi.GRP);
    if nRow ~= CalcCondi.NumGRP || (nRow>0 && nCol~=1) ...
            || any(isnan(PoliCondi.GRP)) ...
            || any(PoliCondi.GRP<0)
        Err = 116;
        return
    end
    
    [nRow, nCol] = size(PoliCondi.LRP);
    if nRow ~= CalcCondi.NumLRP || (nRow>0 && nCol~=1) ...
            || any(isnan(PoliCondi.LRP)) ...
            || any(PoliCondi.LRP<0)
        Err = 117;
        return
    end
    
    [nRow, nCol] = size(ThickData.ThickUnit);
    if nRow ~= 1 || nCol ~= 1 || ~any(ThickData.ThickUnit == [0, 1, 2])
        Err = 118;
        return
    end
    
    [nRow, nCol] = size(ThickData.NumPreThickData);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(ThickData.NumPreThickData) ...
            || ThickData.NumPreThickData < 0 ...
            || ThickData.NumPreThickData~=round(ThickData.NumPreThickData)
        Err = 119;
        return
    end
    
    [nRow, nCol] = size(ThickData.NumPostThickData);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(ThickData.NumPostThickData) ...
            || ThickData.NumPostThickData < 0 ...
            || ThickData.NumPostThickData~=round(ThickData.NumPostThickData)
        Err = 120;
        return
    end
    
    [nRow, nCol] = size(ThickData.PreThick);
    if nRow ~= ThickData.NumPreThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.PreThick))
        Err = 121;
        return
    end
    
    [nRow, nCol] = size(ThickData.PostThick);
    if nRow ~= ThickData.NumPostThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.PostThick))
        Err = 122;
        return
    end
    
    [nRow, nCol] = size(ThickData.Pre_X_Point);
    if nRow ~= ThickData.NumPreThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.Pre_X_Point))
        Err = 123;
        return
    end
    
    [nRow, nCol] = size(ThickData.Pre_Y_Point);
    if nRow ~= ThickData.NumPreThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.Pre_Y_Point))
        Err = 124;
        return
    end
    
    [nRow, nCol] = size(ThickData.Post_X_Point);
    if nRow ~= ThickData.NumPostThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.Post_X_Point))
        Err = 125;
        return
    end
    
    [nRow, nCol] = size(ThickData.Post_Y_Point);
    if nRow ~= ThickData.NumPostThickData || (nRow>0 && nCol~=1) ...
            || any(isnan(ThickData.Post_Y_Point))
        Err = 126;
        return
    end

    % CtrlJobID
    CtrlJobID = WfData.CtrlJobID;
    [nRow, nCol] = size(CtrlJobID);
    if nRow ~= 1 || nCol == 0 || ~ischar(CtrlJobID)
        Err = 127;
        return
    end
    
    % ProcessJobID
    ProcessJobID = WfData.ProcessJobID;
    [nRow, nCol] = size(ProcessJobID);
    if nRow ~= 1 || nCol == 0 || ~ischar(ProcessJobID)
        Err = 128;
        return
    end
    
    % CarrierID
    CarrierID = WfData.CarrierID;
    [nRow, nCol] = size(CarrierID);
    if nRow ~= 1 || nCol == 0 || ~ischar(CarrierID)
        Err = 129;
        return
    end
    
    % SubstrateID
    SubstrateID = WfData.SubstrateID;
    [nRow, nCol] = size(SubstrateID);
    if nRow ~= 1 || nCol == 0 || ~ischar(SubstrateID)
        Err = 130;
        return
    end
    
    % TotalRecipeID
    TotalRecipeID = WfData.TotalRecipeID;
    [nRow, nCol] = size(TotalRecipeID);
    if nRow ~= 1 || nCol == 0 || ~ischar(TotalRecipeID)
        Err = 131;
        return
    end
    
    % Source
    Source = WfData.Source;
    [nRow, nCol] = size(Source);
    if nRow ~= 1 || nCol == 0 || ~ischar(Source)
        Err = 132;
        return
    end
    
    % Destination
    Destination = WfData.Destination;
    [nRow, nCol] = size(Destination);
    if nRow ~= 1 || nCol == 0 || ~ischar(Destination)
        Err = 133;
        return
    end
    
    % ProcessRoute
    ProcessRoute = WfData.ProcessRoute;
    [nRow, nCol] = size(ProcessRoute);
    if nRow ~= 1 || nCol == 0 || ~ischar(ProcessRoute)
        Err = 134;
        return
    end
    
    % CleanerRoute
    CleanerRoute = WfData.CleanerRoute;
    [nRow, nCol] = size(CleanerRoute);
    if nRow ~= 1 || nCol == 0 || ~ischar(CleanerRoute)
        Err = 135;
        return
    end
    
    % LotID
    LotID = WfData.LotID;
    [nRow, nCol] = size(LotID);
    if nRow == 1 && ~ischar(LotID)
%    if nRow ~= 1 || nCol == 0 || ~ischar(WfData.LotID)
        Err = 136;
        return
    end
    
    % StartTime
    StartTime = WfData.StartTime;
    [nRow, nCol] = size(StartTime);
    if nRow ~= 1 || nCol ~= 14 || ~ischar(StartTime)
        Err = 137;
        return
    end
    
    % EndingTime
    EndingTime = WfData.EndingTime;
    [nRow, nCol] = size(EndingTime);
    if nRow ~= 1 || nCol ~= 14 || ~ischar(EndingTime)
        Err = 138;
        return
    end
    
    % WaferCount
    WaferCount = WfData.WaferCount;
    [nRow, nCol] = size(WaferCount);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WaferCount) ...
            || WaferCount~=round(WaferCount)
        Err = 139;
        return
    end
    
    %%% Alarm Condition
    % RemProfAlarmType
    [nRow, nCol] = size(AlarmCondi.RemProfAlarmType);
    if nRow ~= 1 || nCol ~= 1 ...
            || ~any(AlarmCondi.RemProfAlarmType == [0, 1])
        Err = 229;
        return
    end

    % RefRemProf
    [nRow, nCol] = size(AlarmCondi.RefRemProf);
    if nRow ~= 1 || nCol ~= 1 ...
            || ~any(AlarmCondi.RefRemProf == [0, 1])
        Err = 230;
        return
    end
    
    % RemProfIncMax
    [nRow, nCol] = size(AlarmCondi.RemProfIncMax);
    if nRow ~= 1 || nCol ~= 1 ...
            || AlarmCondi.RemProfIncMax < 0
        Err = 231;
        return
    end
    
    % RemProfDecMax
    [nRow, nCol] = size(AlarmCondi.RemProfDecMax);
    if nRow ~= 1 || nCol ~= 1 ...
            || AlarmCondi.RemProfDecMax < 0
        Err = 232;
        return
    end
    
    % RemProfAbnormalAreaCountMax
    [nRow, nCol] = size(AlarmCondi.RemProfAbnormalAreaCountMax);
    if nRow ~= 1 || nCol ~= 1 ...
            || AlarmCondi.RemProfAbnormalAreaCountMax < 0
        Err = 233;
        return
    end
    
    % RemProfAbnormalArealessPtCountMax
    [nRow, nCol] = size(AlarmCondi.RemProfAbnormalArealessPtCountMax);
    if nRow ~= 1 || nCol ~= 1 ...
            || AlarmCondi.RemProfAbnormalArealessPtCountMax < 0
        Err = 234;
        return
    end
    


