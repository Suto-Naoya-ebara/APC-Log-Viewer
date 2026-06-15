function [ Err, Warn, Middata ] = Sim_StoreData( WfData, PoliCondi, ThickData, AlarmCondi, TableNumber )
%   StoreData : ウエハ情報をBufferファイルに保存　(ファイル管理方法要修正)
%   
%   Input args
%       WfData                      : ウエハ情報構造体
%           .GroupName              : APCレシピのグループ名
%           .WaferID                : Wafer ID
%           .PadUsedTime            : パッド使用時間[s]
%           .flgBaseIniThick        : 当該GroupNameの初期膜厚基準データに設定するフラグ
%           .flgBaseStdPressure     : 当該GroupNameの標準圧力基準データに設定するフラグ
%           .flgStoreData           : CMPモデルに使用するかを設定するフラグ　0:使用しない、1:使用する
%           .PolishingProcessResult : 研磨が正常に終了したかのフラグ　0:正常終了、0以外：異常終了
%       PoliCondi                   : 研磨条件構造体
%           .PoliTime               : 実研磨時間[s]
%           .ABP                    : エアバッグ圧力Act値[hPa]
%           .GRP                    : GRP Act値[hPa]
%           .LRP                    : LRP Act値[hPa]
%       ThickData                   : 膜厚情報構造体
%           .ThickUnit              : 膜厚単位設定フラグ(0:A, 1:nm)
%           .PreThick               : Pre膜厚[A/nm]
%           .PostThick              : Post膜厚[A/nm]
%           .Pre_X_Point            : Pre膜厚の測定位置X座標[mm]
%           .Pre_Y_Point            : Pre膜厚の測定位置Y座標[mm]
%           .Post_X_Point           : Post膜厚の測定位置X座標[mm]
%           .Post_Y_Point           : Post膜厚の測定位置Y座標[mm]
%       TableNumber                 : テーブル番号(1/2/3/4)
%
%   Output args
    global MAXBUFSIZE BUFSIZEADDR

    Err = 0;
    Warn = 0;
    Middata = [];
    
%    RAWDATA_FILESIZE = 100;
%    BUFSIZEADDR = 2000;
%    MAXBUFSIZE = 10000;
    
    [tempErr, WorkFolder] = GetWorkFolder();
    if tempErr ~= 0
        Err = 2;
        return
    end
    
    % SD(StoreData)データファイルの読み出し
    [ SD_FileName ] = GetTempFileName_SD( TableNumber );
    SD_FileName = [WorkFolder SD_FileName];
    if exist(SD_FileName, 'file') == 0
        Err = 40;
        return
    end
    tempdata = load(SD_FileName, 'ValidFlg', 'ResultFlg', 'GroupName', 'WaferID', ...
        'NumStoredData', 'BufSize', ...
        'CalcCondi', 'PadUsedTime', ...
        'StartTime', 'WaferCount', 'PadCount', ... % Added for Ver.1.0.0.16
        'TotalPadUsedTime', 'TotalWaferCount', ...
        'LogLevel');
    if any(isfield(tempdata, {'ValidFlg', 'ResultFlg', 'GroupName', 'WaferID', ...
            'NumStoredData', 'BufSize', ...
            'CalcCondi', 'PadUsedTime', ...
            'StartTime', 'WaferCount', 'PadCount', ... % Added for Ver.1.0.0.16
            'TotalPadUsedTime', 'TotalWaferCount', ...
            'LogLevel'}) ~= 1)
        Err = 41;
        return
    end
    NumStoredData = tempdata.NumStoredData;
    BufSize = tempdata.BufSize;
    ValidFlg = tempdata.ValidFlg;
    ResultFlg = tempdata.ResultFlg;
    GroupName = tempdata.GroupName;
    WaferID = tempdata.WaferID;
    PadUsedTime = tempdata.PadUsedTime;
    TotalPadUsedTime = tempdata.TotalPadUsedTime;
    CalcCondi = tempdata.CalcCondi;
    LogLevel = tempdata.LogLevel;
    % Added for Ver.1.0.0.16, start
    StartTime = tempdata.StartTime;
    WaferCount = tempdata.WaferCount;
    TotalWaferCount = tempdata.TotalWaferCount;
    PadCount = tempdata.PadCount;
    % Added for Ver.1.0.0.16, end
    
    % FP(FeedbackPressure)データファイルの読み出し
    [ FP_FileName ] = GetTempFileName_FP( TableNumber );
    FP_FileName = [WorkFolder FP_FileName];
    if exist(FP_FileName, 'file') == 0
        Err = 47;
        return
    end
    tempdata = load(FP_FileName, 'NumStoredData', 'WaferID');
    if any(isfield(tempdata, {'NumStoredData', 'WaferID'}) ~= 1)
        Err = 48;
        return
    end
    FP_NumStoredData = tempdata.NumStoredData;
    FP_WaferID = tempdata.WaferID;
   
    [ Err ] = KeyInErrorCheck_StoreData( CalcCondi, WfData, PoliCondi, ThickData, AlarmCondi, TableNumber );
    if Err ~= 0, return, end
    
    NumABP = CalcCondi.NumABP;
    NumGRP = CalcCondi.NumGRP;
    NumLRP = CalcCondi.NumLRP;
%     AreaInnerRadius = CalcCondi.AreaInnerRadius;
%     AreaOuterRadius = CalcCondi.AreaOuterRadius;
    
    flgStoreData = WfData.flgStoreData;
    tempPolishingProcessResult = WfData.PolishingProcessResult;
    tempGroupName = WfData.GroupName;
    tempWaferID = WfData.WaferID;
    tempPadUsedTime = WfData.PadUsedTime;
    flgBaseIniThick = WfData.flgBaseIniThick;
    flgBaseStdPressure = WfData.flgBaseStdPressure;
    strStartTime = WfData.StartTime;
    valWaferCount = WfData.WaferCount;
    valPadCount = WfData.PadCount;
    
    [ tempErr, tempWarn, TotalPadInfo ] = GetTotalPadInfo(TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 49;
        return
    end
    tempTotalPadUsedTime = TotalPadInfo.PadUsedTime;
    valTotalWaferCount = TotalPadInfo.WaferCount;
    
    % Trend Data 情報読み込み
    [ TrendDataFileName ] = GetTrendDataFileName( TableNumber );
    TrendDataFileName = [WorkFolder TrendDataFileName];
    if exist(TrendDataFileName, 'file') == 0
        Err = 55;
        return
    end
	try
		% Load all fields
		tempdata = load(TrendDataFileName);

		% Check if ALL default fields exist (Strict Check)
		defaultData = GetDefaultTrendData();
		defaultFields = fieldnames(defaultData);

		if any(~isfield(tempdata, defaultFields))
			Err = 56; return;
		end
		Pre_ThickUnit = tempdata.Pre_ThickUnit;
		Pre_Mean = tempdata.Pre_Mean;
		Pre_Range = tempdata.Pre_Range;
		Pre_Sigma = tempdata.Pre_Sigma;
		Post_ThickUnit = tempdata.Post_ThickUnit;
		Post_Mean = tempdata.Post_Mean;
		Post_Range = tempdata.Post_Range;
		Post_Sigma = tempdata.Post_Sigma;
		Rem_ThickUnit = tempdata.Rem_ThickUnit;
		Rem_Mean = tempdata.Rem_Mean;
		Rem_Range = tempdata.Rem_Range;
		Rem_Sigma = tempdata.Rem_Sigma;
		PoliTime = tempdata.PoliTime;
		ABP = tempdata.ABP;
		GRP = tempdata.GRP;
		LRP = tempdata.LRP;
		ConstraintCheck = tempdata.ConstraintCheck;
		Trend_CtrlJobID = tempdata.Trend_CtrlJobID;
		Trend_ProcessJobID = tempdata.Trend_ProcessJobID;
		Trend_SubstrateID = tempdata.Trend_SubstrateID;
		Trend_LotID = tempdata.Trend_LotID;
		Trend_StartTime = tempdata.Trend_StartTime;
		Trend_EndingTime = tempdata.Trend_EndingTime;
        % Newly Added Fields 26.Feb.02 Huang
		ModelCount = tempdata.ModelCount;
		AppliedPriority = tempdata.AppliedPriority;
		Rate_Mean = tempdata.Rate_Mean;
		Rate_Range = tempdata.Rate_Range;
		Rate_Sigma = tempdata.Rate_Sigma;
        ErrCode = tempdata.ErrCode;
        refID = tempdata.refID;
        PredictErr = tempdata.PredictErr;
				
    catch
        Err = 56; return;
    end
    
    tempValidFlg = flgStoreData;
    if tempPolishingProcessResult == 1
        tempValidFlg = 0;
    end
        
    if FP_NumStoredData <= MAXBUFSIZE
        FP_IndexWaferID = find(strcmp(FP_WaferID(1:FP_NumStoredData), tempWaferID), 1, 'last');
    else
        FP_IndexWaferID = find(strcmp(FP_WaferID(1:rem(FP_NumStoredData-1, MAXBUFSIZE)+1), tempWaferID), 1, 'last');
        if isempty(FP_IndexWaferID) && rem(FP_NumStoredData, MAXBUFSIZE)~=0
            FP_IndexWaferID = find(strcmp(FP_WaferID(rem(FP_NumStoredData-1, MAXBUFSIZE)+1+1:end), tempWaferID), 1, 'last');
            FP_IndexWaferID = FP_IndexWaferID+rem(FP_NumStoredData-1, MAXBUFSIZE)+1;
        end
    end
    if ~isempty(FP_IndexWaferID)
        [ FP_WaferDataFileName ] = GetWaferDataFileNameFP(FP_IndexWaferID, TableNumber );
        FP_WaferDataFileName = [WorkFolder FP_WaferDataFileName];
        [ FP_WaferDataName ] = GetWaferDataName( FP_IndexWaferID );
        if exist(FP_WaferDataFileName, 'file')~=0 
            tempdata = load(FP_WaferDataFileName, FP_WaferDataName);
            FP_WaferData = tempdata.(FP_WaferDataName);
            if FP_WaferData.Result.Error~=0
                tempValidFlg = 0;
            end
        else
            FP_WaferData = [];
            tempValidFlg = 0;
        end
        
    else
        FP_WaferData = [];
        tempValidFlg = 0;
    end
    if isfield(FP_WaferData, 'SubtractThick')
        SubtractThick = FP_WaferData.SubtractThick;
    else
        SubtractThick = zeros(NumABP, 1);
    end
    
    % pre膜厚の変換
    PreWaferID = tempWaferID;
    PreThickUnit = ThickData.ThickUnit;
    NumPreThickData = ThickData.NumPreThickData;
    PreThick = ThickData.PreThick;
    Pre_X_Point = ThickData.Pre_X_Point;
    Pre_Y_Point = ThickData.Pre_Y_Point;
    if NumPreThickData==0 && isfield(FP_WaferData, 'PreThickData') 
        FP_PreThickData = FP_WaferData.PreThickData;
        PreWaferID = FP_PreThickData.WaferID;
        PreThickUnit = FP_PreThickData.ThickUnit;
        NumPreThickData = FP_PreThickData.NumThickData;
        PreThick = FP_PreThickData.Thick;
        Pre_X_Point = FP_PreThickData.X_Point;
        Pre_Y_Point = FP_PreThickData.Y_Point;
    end
    PreThickData.WaferID = PreWaferID;
    PreThickData.ThickUnit = PreThickUnit;
    PreThickData.NumThickData = NumPreThickData;
    PreThickData.Thick = PreThick;
    PreThickData.X_Point = Pre_X_Point;
    PreThickData.Y_Point = Pre_Y_Point;
    
    if NumPreThickData > 0
        tempPre_ThickUnit = PreThickUnit;
        tempPre_Mean = round(mean(PreThick)*100)/100;
        tempPre_Range = round((max(PreThick)-min(PreThick))*100)/100;
        tempPre_Sigma = round(std(PreThick)*100)/100;
    else
        tempPre_ThickUnit = NaN;
        tempPre_Mean = NaN;
        tempPre_Range = NaN;
        tempPre_Sigma = NaN; 
    end
    
    % post膜厚の変換
    PostWaferID = tempWaferID;
    PostThickUnit = ThickData.ThickUnit;
    NumPostThickData = ThickData.NumPostThickData;
    PostThick = ThickData.PostThick;
    Post_X_Point = ThickData.Post_X_Point;
    Post_Y_Point = ThickData.Post_Y_Point;
    
    PostThickData.WaferID = PostWaferID;
    PostThickData.ThickUnit = PostThickUnit;
    PostThickData.NumThickData = NumPostThickData;
    PostThickData.Thick = PostThick;
    PostThickData.X_Point = Post_X_Point;
    PostThickData.Y_Point = Post_Y_Point;
    
    if NumPostThickData > 0
        tempPost_ThickUnit = PostThickUnit;
        tempPost_Mean = round(mean(PostThick)*100)/100;
        tempPost_Range = round((max(PostThick)-min(PostThick))*100)/100;
        tempPost_Sigma = round(std(PostThick)*100)/100;
    else
        tempPost_ThickUnit = NaN;
        tempPost_Mean = NaN;
        tempPost_Range = NaN;
        tempPost_Sigma = NaN; 
    end
     
    flgInvalid = CheckValidity(PoliCondi, PreThickData, PostThickData);
    if flgInvalid ~= 0
        tempValidFlg = 0;
        tempRem_ThickUnit = NaN;
        tempRem_Mean = NaN;
        tempRem_Range = NaN;
        tempRem_Sigma = NaN;
        tempRate_Mean = NaN;
        tempRate_Range = NaN;
        tempRate_Sigma = NaN;
    else
        RemThickData = CalcuRemProfile(PreThickData, PostThickData);
        
        tempRem_ThickUnit = RemThickData.ThickUnit;
        RemThick = RemThickData.Thick;
        tempRem_Mean = round(mean(RemThick)*100)/100;
        tempRem_Range = round((max(RemThick)-min(RemThick))*100)/100;
        tempRem_Sigma = round(std(RemThick)*100)/100;
        tempRate_Mean = round((tempRem_Mean/PoliCondi.PoliTime)*10000)/10000;
        tempRate_Range = round((tempRem_Range/PoliCondi.PoliTime)*10000)/10000;
        tempRate_Sigma = round((tempRem_Sigma/PoliCondi.PoliTime)*10000)/10000;
    end
    
    % RemovalProfile異常判定
    if tempValidFlg == 1 && AlarmCondi.RemProfAlarmType ~= 0
        switch AlarmCondi.RefRemProf
            case 0 % BaseModel
                [tempErr, tempWarn, BaseStdPressure] = GetBaseStdPressure(WfData.GroupName, TableNumber);
                if tempErr==0 && tempWarn==0 && ~isempty(BaseStdPressure)
                    RefModelInfo = BaseStdPressure.ModelInfo;
                else
                    RefModelInfo = [];
                end
            case 1 % LatestModel
                [tempErr, tempWarn, LatestStdPressure] = GetLatestStdPressure(WfData.GroupName, TableNumber);
                if tempErr==0 && tempWarn==0 && ~isempty(LatestStdPressure)
                    RefModelInfo = LatestStdPressure.ModelInfo;
                else
                    RefModelInfo = [];
                end
        end
        if ~isempty(RefModelInfo)
            [ StdPressInfo, KFactor ] = CalcuStdPressure( PoliCondi, PreThickData, PostThickData, CalcCondi, SubtractThick, RefModelInfo.CMPModel );
            Abnormality = CheckRemProfAbnormality(StdPressInfo, KFactor, RefModelInfo.StdPressInfo, RefModelInfo.KFactor, AlarmCondi);
            if Abnormality == 1 && AlarmCondi.RemProfAlarmType == 1
                tempValidFlg = 0;
            end
        end
    end
    
    if isfield(FP_WaferData, 'Result')  && ~isempty(FP_WaferData.Result.ConstraintCheck)
        resultConstraint = FP_WaferData.Result.ConstraintCheck;
        if any(resultConstraint.umax) || any(resultConstraint.umin) ...
                || any(resultConstraint.udiff) ...
                || any(resultConstraint.GRPMax) || any(resultConstraint.GRPMin) ...
                || any(resultConstraint.LRPMax) || any(resultConstraint.LRPMin) ...
                || any(resultConstraint.DiscrimCondiMax1) || any(resultConstraint.DiscrimCondiMin1)
            tempConstraintCheck = 1;
        else
            tempConstraintCheck = 0;
        end
    else
        tempConstraintCheck = 0;
    end
	if isfield(FP_WaferData, 'MidData')  && ~isempty(FP_WaferData.MidData.AppliedPriority)
		tempAppliedPriority = FP_WaferData.MidData.AppliedPriority;
    else
        tempAppliedPriority = 0;
    end
    
	if isfield(FP_WaferData, 'Result')  && ~isempty(FP_WaferData.Result.Error)
		tempErrCode = FP_WaferData.Result.Error;
    else
        tempErrCode = NaN;
    end
    if isfield(FP_WaferData, 'MidData')  && ~isempty(FP_WaferData.MidData.PredictRemAmount)
        if ~isempty(RemThick)
            measRad = sqrt(RemThickData.X_Point.^2 + RemThickData.Y_Point.^2);

            predVal = FP_WaferData.MidData.PredictRemAmount;
            if iscell(predVal), predVal = predVal{1}; end % Extract if it's a cell array

            predRad = 1:1:numel(predVal);
            predVal_interp = interp1(predRad(:), predVal(:), measRad(:), 'linear', 'extrap');

            % 2. FIX: Use RemThick instead of undefined measRem
            errData = predVal_interp(:) - RemThick(:);
            errData = errData(~isnan(errData)); 

            if ~isempty(errData)
                tempPredictErr = std(errData);
            else
                tempPredictErr = NaN;
            end
        else
            tempPredictErr = NaN;
        end
    else
        tempPredictErr = NaN;
    end
	if isfield(FP_WaferData, 'ModelInfo')  && ~isempty(FP_WaferData.ModelInfo) ...
            && isfield(FP_WaferData.ModelInfo, 'WaferID')  && ~isempty(FP_WaferData.ModelInfo.WaferID)
		temprefID = FP_WaferData.ModelInfo.WaferID;
    else
        temprefID = [];
    end

    
    
    % StartTimeの変換
    StartTime_Year = str2double(strStartTime(1:4));
    StartTime_Month = str2double(strStartTime(5:6));
    StartTime_Day = str2double(strStartTime(7:8));
    StartTime_Hour = str2double(strStartTime(9:10));
    StartTime_Minute = str2double(strStartTime(11:12));
    StartTime_Second = str2double(strStartTime(13:14));
    tempStartTime = [StartTime_Year, StartTime_Month, StartTime_Day, StartTime_Hour, StartTime_Minute, StartTime_Second];
    
    % 入力生データをバッファ
    tempWaferInfo = struct( ...
        'CtrlJobID', WfData.CtrlJobID, ...
        'ProcessJobID', WfData.ProcessJobID, ...
        'CarrierID', WfData.CarrierID, ...
        'SubstrateID', WfData.SubstrateID, ...
        'TotalRecipeID', WfData.TotalRecipeID, ...
        'Source', WfData.Source, ...
        'Destination', WfData.Destination, ...
        'ProcessRoute', WfData.ProcessRoute, ...
        'CleanerRoute', WfData.CleanerRoute, ...
        'LotID', WfData.LotID, ...
        'StartTime', WfData.StartTime, ...
        'EndingTime', WfData.EndingTime);

    tempRecipe = struct( ...
        'flgStoreData', flgStoreData, ...
        'flgBaseIniThick',  flgBaseIniThick, ...
        'flgBaseStdPressure', flgBaseStdPressure);
    
    %%% StoreDataログファイルに保存
    NumStoredData = NumStoredData+1;
    
    if NumStoredData > BufSize && BufSize < MAXBUFSIZE
        BufSize = BufSize + BUFSIZEADDR;
        ValidFlg = [ValidFlg ; NaN * ones(BUFSIZEADDR, 1)];
        ResultFlg = [ResultFlg ; NaN * ones(BUFSIZEADDR, 1)];
        GroupName = [GroupName; cell(BUFSIZEADDR, 1)];
        WaferID = [WaferID; cell(BUFSIZEADDR, 1)];
        PadUsedTime = [PadUsedTime; NaN * ones(BUFSIZEADDR, 1)];
        TotalPadUsedTime = [TotalPadUsedTime; NaN * ones(BUFSIZEADDR, 1)];
        StartTime = [StartTime; cell(BUFSIZEADDR, 1)];
        WaferCount = [WaferCount; NaN * ones(BUFSIZEADDR, 1)];
        TotalWaferCount = [TotalWaferCount; NaN * ones(BUFSIZEADDR, 1)];
        PadCount = [PadCount; NaN * ones(BUFSIZEADDR, 1)];
        Pre_ThickUnit = [Pre_ThickUnit; NaN * ones(BUFSIZEADDR, 1)];
        Pre_Mean = [Pre_Mean; NaN * ones(BUFSIZEADDR, 1)];
        Pre_Range = [Pre_Range; NaN * ones(BUFSIZEADDR, 1)];
        Pre_Sigma = [Pre_Sigma; NaN * ones(BUFSIZEADDR, 1)];
        Post_ThickUnit = [Post_ThickUnit; NaN * ones(BUFSIZEADDR, 1)];
        Post_Mean = [Post_Mean; NaN * ones(BUFSIZEADDR, 1)];
        Post_Range = [Post_Range; NaN * ones(BUFSIZEADDR, 1)];
        Post_Sigma = [Post_Sigma; NaN * ones(BUFSIZEADDR, 1)];
        Rem_ThickUnit = [Rem_ThickUnit; NaN * ones(BUFSIZEADDR, 1)];
        Rem_Mean = [Rem_Mean; NaN * ones(BUFSIZEADDR, 1)];
        Rem_Range = [Rem_Range; NaN * ones(BUFSIZEADDR, 1)];
        Rem_Sigma = [Rem_Sigma; NaN * ones(BUFSIZEADDR, 1)];
        PoliTime = [PoliTime; NaN * ones(BUFSIZEADDR, 1)];
        ABP = [ABP, NaN * ones(NumABP, BUFSIZEADDR)];
        GRP = [GRP, NaN * ones(NumGRP, BUFSIZEADDR)];
        LRP = [LRP, NaN * ones(NumLRP, BUFSIZEADDR)];
        ConstraintCheck = [ConstraintCheck; NaN * ones(BUFSIZEADDR, 1)];
        Trend_CtrlJobID = [Trend_CtrlJobID; cell(BUFSIZEADDR, 1)];
        Trend_ProcessJobID = [Trend_ProcessJobID; cell(BUFSIZEADDR, 1)];
        Trend_SubstrateID = [Trend_SubstrateID; cell(BUFSIZEADDR, 1)];
        Trend_LotID = [Trend_LotID; cell(BUFSIZEADDR, 1)];
        Trend_StartTime = [Trend_StartTime; cell(BUFSIZEADDR, 1)];
        Trend_EndingTime = [Trend_EndingTime; cell(BUFSIZEADDR, 1)];
		
		ModelCount = [ModelCount; NaN * ones(BUFSIZEADDR, 1)];
		AppliedPriority = [AppliedPriority; NaN * ones(BUFSIZEADDR, 1)];
		Rate_Mean = [Rate_Mean; NaN * ones(BUFSIZEADDR, 1)];
		Rate_Range = [Rate_Range; NaN * ones(BUFSIZEADDR, 1)];
		Rate_Sigma = [Rate_Sigma; NaN * ones(BUFSIZEADDR, 1)];
        ErrCode = [ErrCode; NaN * ones(BUFSIZEADDR, 1)];
        refID = [refID;cell(BUFSIZEADDR, 1)];
        PredictErr = [PredictErr; NaN * ones(BUFSIZEADDR, 2)];
    end
    
    DataIndx = rem(NumStoredData-1, MAXBUFSIZE)+1;
    ValidFlg(DataIndx) = tempValidFlg; 
    ResultFlg(DataIndx) = tempPolishingProcessResult;
    GroupName{DataIndx} = tempGroupName;
    WaferID{DataIndx} = tempWaferID;
    PadUsedTime(DataIndx) = tempPadUsedTime;
    TotalPadUsedTime(DataIndx) = tempTotalPadUsedTime;
    StartTime{DataIndx} = tempStartTime;
    WaferCount(DataIndx) = valWaferCount;
    TotalWaferCount(DataIndx) = valTotalWaferCount;
    PadCount(DataIndx) = valPadCount;
    Pre_ThickUnit(DataIndx) = tempPre_ThickUnit;
    Pre_Mean(DataIndx) = tempPre_Mean;
    Pre_Range(DataIndx) = tempPre_Range;
    Pre_Sigma(DataIndx) = tempPre_Sigma;
    Post_ThickUnit(DataIndx) = tempPost_ThickUnit;
    Post_Mean(DataIndx) = tempPost_Mean;
    Post_Range(DataIndx) = tempPost_Range;
    Post_Sigma(DataIndx) = tempPost_Sigma;
    Rem_ThickUnit(DataIndx) = tempRem_ThickUnit;
    Rem_Mean(DataIndx) = tempRem_Mean;
    Rem_Range(DataIndx) = tempRem_Range;
    Rem_Sigma(DataIndx) = tempRem_Sigma;
    PoliTime(DataIndx) = PoliCondi.PoliTime;
    if NumABP > 0
        ABP(:, DataIndx) = PoliCondi.ABP;
    end
    if NumGRP > 0
        GRP(:, DataIndx) = PoliCondi.GRP;
    end
    if NumLRP > 0
        LRP(:, DataIndx) = PoliCondi.LRP;
    end
    ConstraintCheck(DataIndx) = tempConstraintCheck;
    Trend_CtrlJobID{DataIndx} = WfData.CtrlJobID;
    Trend_ProcessJobID{DataIndx} = WfData.ProcessJobID;
    Trend_SubstrateID{DataIndx} = WfData.SubstrateID;
    Trend_LotID{DataIndx} = WfData.LotID;
    Trend_StartTime{DataIndx} = WfData.StartTime;
    Trend_EndingTime{DataIndx} = WfData.EndingTime;
    Rate_Mean(DataIndx) = tempRate_Mean;
    Rate_Range(DataIndx) = tempRate_Range;
    Rate_Sigma(DataIndx) = tempRate_Sigma;
	ModelCount(DataIndx) = DataIndx;
	AppliedPriority(DataIndx) = tempAppliedPriority;
    ErrCode(DataIndx) = tempErrCode;
    refID{DataIndx} = temprefID;
    PredictErr(DataIndx) = tempPredictErr;
        
    UpdatedTime = clock;

    save(SD_FileName, '-append', 'UpdatedTime', ...
        'NumStoredData', 'BufSize', 'ValidFlg', 'ResultFlg', 'GroupName', 'WaferID',  ...
        'PadUsedTime', 'TotalPadUsedTime', 'StartTime', 'WaferCount', 'TotalWaferCount', 'PadCount');
    
    save(TrendDataFileName, '-append', 'UpdatedTime', ...
        'NumStoredData', 'BufSize', 'WaferID',  ...
        'Pre_ThickUnit', 'Pre_Mean', 'Pre_Range', 'Pre_Sigma', ...
        'Post_ThickUnit', 'Post_Mean', 'Post_Range', 'Post_Sigma', ...
        'Rem_ThickUnit', 'Rem_Mean', 'Rem_Range', 'Rem_Sigma', ...
        'PoliTime', 'ABP', 'GRP', 'LRP', ...
        'ConstraintCheck', ...
        'Trend_CtrlJobID', 'Trend_ProcessJobID', 'Trend_SubstrateID', ...
        'Trend_LotID', 'Trend_StartTime', 'Trend_EndingTime', ...
        'ModelCount','WaferCount','AppliedPriority', ...
        'Rate_Mean', 'Rate_Range', 'Rate_Sigma', ...
        'ErrCode', 'refID', 'PredictErr');
    
    [ WaferDataFileName_SD ] = GetWaferDataFileNameSD(NumStoredData, TableNumber );
    WaferDataFileName_SD = [WorkFolder WaferDataFileName_SD];
    [ WaferDataName ] = GetWaferDataName( NumStoredData );
    tempWfData = struct('WaferID', tempWaferID, 'PoliCondi', PoliCondi, ...
        'PreThickData', PreThickData, 'PostThickData', PostThickData, ...
        'WaferInfo', tempWaferInfo, 'Recipe', tempRecipe);
    
    eval([WaferDataName '= tempWfData;']);
    if exist(WaferDataFileName_SD, 'file') == 0
        CreatedTime = UpdatedTime;
        save(WaferDataFileName_SD, 'CreatedTime');
    end
    
    save(WaferDataFileName_SD, '-append', WaferDataName, 'UpdatedTime');
    
    % Latest Recipeの設定
%     if tempValidFlg
%         SetLatestRecipe(tempGroupName,PoliCondi,TableNumber);
%     end
    
    Err1 = 0;
    Err2 = 0;
    Err3 = 0;
    
    if flgStoreData == 1 && tempValidFlg == 0
        Err1 = 1;
    end
    
    %%%  基準研磨前膜厚の設定
    [tempErr, dmy, tempBasePreThick] = GetBasePreThick(tempGroupName, TableNumber);
    if tempErr ~= 0
        Err = 31; 
        return 
    end
    if flgBaseIniThick == 1 || isempty(tempBasePreThick)
        if ~isempty(FP_IndexWaferID) && isfield(FP_WaferData, 'PreThickData')  && tempPolishingProcessResult == 0
            FP_PreThickData = FP_WaferData.PreThickData;
            if ~isempty(FP_PreThickData) && FP_PreThickData.NumThickData > 0
                BasePreThick.PreThickData = FP_PreThickData;                
            elseif ~isempty(PreThickData) && PreThickData.NumThickData > 0
                BasePreThick.PreThickData = PreThickData;   
            else
                BasePreThick = [];
            end
            if ~isempty(BasePreThick)
                BasePreThick.WaferID = tempWaferID;
                BasePreThick.UpdateDate = WfData.StrDate;
                [ tempErr, tempWarn ] = SetBasePreThick( tempGroupName, BasePreThick, TableNumber );
                if tempErr ~= 0 || tempWarn ~= 0, Err=30; return, end
            elseif flgBaseIniThick == 1
                Err2=1; 
            end
        elseif flgBaseIniThick == 1
            Err2=1;
        end
    end
    
    %%%  基準標準圧力、基準モデル補正係数の設定
    
    if flgBaseStdPressure == 1
        if tempValidFlg == 1 && isfield(FP_WaferData, 'ModelInfo')
            FP_ModelInfo = FP_WaferData.ModelInfo;
            if ~isempty(FP_ModelInfo)
                BaseStdPressure = struct( ...
                    'UpdateDate', WfData.StrDate, ...
                    'WaferID', tempWaferID, ...
                    'StartTime', tempStartTime, ...
                    'PadCount', valPadCount, ...
                    'WaferCount', valWaferCount, ...
                    'PadUsedTime', tempPadUsedTime, ...
                    'ModelInfo', FP_ModelInfo);
                [ tempErr, tempWarn ] = SetBaseStdPressure( tempGroupName, BaseStdPressure, TableNumber );
                if tempErr ~= 0 || tempWarn ~= 0, Err=32; return, end
            else
                Err3 = 1;
            end
        else
            Err3 = 1;
        end
    end
   
    [Err, dmy, BaseStdPressure] = GetBaseStdPressure(tempGroupName, TableNumber);
    if Err ~= 0
        Err = 33;
        return
    end      
    if isempty(BaseStdPressure) && tempValidFlg 
        % CMPモデル(DOE応答係数)の読出し
        [ dmy, dmy, CMPModel ] = GetCMPModelAPC(tempGroupName, TableNumber);
        if ~isempty(CMPModel)
            CMPModel.GroupName = tempGroupName;
        end
        
        [ StdPressInfo, KFactor ] = CalcuStdPressure( PoliCondi, PreThickData, PostThickData, CalcCondi, SubtractThick, CMPModel );
        if ~isempty(StdPressInfo) && isempty(CMPModel) == isempty(KFactor)
            ModelInfo.WaferID = {tempWaferID};
            ModelInfo.WaferCount = valWaferCount;
            ModelInfo.PadUsedTime = tempPadUsedTime;
            ModelInfo.StdPressInfo = StdPressInfo;
            ModelInfo.CMPModel = CMPModel;
            ModelInfo.KFactor = KFactor;

            BaseStdPressure = struct( ...
                'UpdateDate', WfData.StrDate, ...
                'WaferID', tempWaferID, ...
                'StartTime', tempStartTime, ...
                'PadCount', valPadCount, ...
                'WaferCount', valWaferCount, ...
                'PadUsedTime', tempPadUsedTime, ...
                'ModelInfo', ModelInfo);

            [tempErr, tempWarn] = SetBaseStdPressure( tempGroupName, BaseStdPressure, TableNumber );
            if tempErr ~= 0 || tempWarn ~= 0, Err=32; return, end
        end
    end

    if Err1~=0 || Err2~=0 || Err3~=0
        if tempPolishingProcessResult == 0
            if Err1~=0
                Err = 34;
            elseif Err2~=0
                Err = 35;
            elseif Err3~=0
                Err = 36;
            end
        else
            if Err1~=0
                Warn = 34;
            elseif Err2~=0
                Warn = 35;
            elseif Err3~=0
                Warn = 36;
            end
        end
        return
    end
    
%     if LogLevel == 1
%         % 生データ
%         Middata.NumABP = CalcCondi.NumABP;
%         Middata.NumGRP = CalcCondi.NumGRP;
%         Middata.NumLRP = CalcCondi.NumLRP;
% %         Middata.PreRadii = Pre_R_Point;
%         Middata.PreThick = PreThick;
%         Middata.PostRadii = Post_R_Point;
%         Middata.PostThick = PostThick;
%         
%         %エリア膜厚
%         Middata.PreAreaThick = PreAreaThick;
% %         Middata.PostAreaThick = PostAreaThick;
%         Middata.AreaInnerRadius = AreaInnerRadius;
%         Middata.AreaOuterRadius = AreaOuterRadius;
%         
%         % モニター膜厚
% %         Middata.DOERadii = DOE_Radii;
% %         Middata.PreDOEThick = PreThickAtDoeRadii;
%         Middata.PostDOEThick = PostThickAtDoeRadii;
%         
% %         Middata.KFactor = KFactorAtDoeRadii;
% %         Middata.StdPressInfo = StdPressInfo;
%         
%     end
end

