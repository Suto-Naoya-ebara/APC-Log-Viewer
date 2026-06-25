function [ Err, Warn, FBRecipe, tempMidData ] = Sim_FeedbackPressure( WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, AlarmCondi, TableNumber )
%   FeedbackPressure : ?ﾝ定された?炎坙血・﨣ﾆ研・履歴から?ﾅ適なエアバック圧力値を計算する
%
%   入力引?・F
%       WfData                      ウエハ?﨣・\造体
%           .GroupName                  APCレシピグル?[プ名
%           .WaferID                    ウエハID
%           .PadUsedTime                パッド使用時間[s]
%           .flgFeedback                フィ?[ドバック計算をおこなうかのフラグ(0:計算をせずレシピ値を返す?A1:Feedback計算をおこなう)
%StrDate
%StartTime
%PadCount
%       IniThickData             ?炎坙血・﨣・\造体
%           .flgIniThick                ?炎坙血・ﾝ定方法(0:引?狽ﾅ?ﾝ定?A1:同一GroupNameの直近ウエハと同じ?A2:同一GroupName基?値)
%           .ThickUnit                  ?炎坙血冾ﾌ単位
%           .NumIniThickData            ?炎坙血凬f?[タの個?・
%           .IniThick                   膜厚値(flagIniThick=0の?・∠L効)
%           .Ini_X_Point                膜厚測定位置X?ﾀ標[mm](flagIniThick=0の?・∠L効)
%           .Ini_Y_Point                膜厚測定位置Y?ﾀ標[mm](flagIniThick=0の?・∠L効)
%       ControlOption               ?ｧ御オプション?\造体
%           .TargetType                 ?ｧ御タイプ?@(0:残膜プ・ファイル?A1:R.A.プ・ファイル)?@
%?@?@?@?@?@?@.ThickUnit                  タ?[ゲット膜厚の単位(0:A, 1:nm)
%           .TargetThick                タ?[ゲット膜厚
%           .TargetThickOffset          タ?[ゲットプ・ファイルオフセット値(フラットの?・№ﾍ全て0)
%           .SubtractThick              研・量調?ｮ値(他テ?[ブル?H程での研・量の補?ｳを想定)
%           .FixedParam                 ベ?[スレシピの固定?目(0:平均エアバッグ圧力?A1:研・時間)
%           .AverageArea                平均膜厚算?oに使用するエリア(0:不使用, 1:使用)
%           .GRPValid
%           .LRPValid
%           .Lambda
%           .LambdaAdjustFactor
%       ConstraintCondi             ?ｧ約???\造体
%           .umax                       圧力?繻ﾀ値[hPa]
%           .umin                       圧力下限値[hPa]
%           .udifftype                  隣?ﾚエリア圧力?ｷ計算タイプ
%           .udiffmax                   隣?ﾚエリア圧力?ｷ?繻ﾀ[hPa]
%           .udiffmin                   隣?ﾚエリア圧力?ｷ下限[hPa]
%       StdPressCondi               標?圧力???\造体
%           .StdPressGroupName          標?圧力グル?[プ名
%           .StdPressSelection          標?圧力?ﾝ定??(0:標?圧力?X?V値, 1:直近で使用した値, 2:標?圧力基?値,3:前回使用パッドの同一使用時間の値)
%           .StdPressAvg                標?圧力計算時使用ウエハ枚?納wfs](StdPressSelection=0の?・№ﾌみ有効)
%           .StdPressCalcMode?@?@?@?@?@?@標?圧力計算モ?[ド(StdPressSelection=0の?・№ﾌみ有効)(0:研・レ?[トが圧力に比例する?A1:研・レ?[トが圧力の一次関?・
%           .flgRRCorrectFactor         標?圧力補?ｳ係?・ﾝ定??(0:自動計算?A1:引?・ﾝ定)
%           .RRCorrectFactor            標?圧力補?ｳ係?・ﾝ定値(flgRRCorrectFactor=1の?・№ﾌみ有効)
%           .AreaConsidInterference     エリア干?ﾂ?l慮フラグ
%           .ChangeAmountGainFactor
%       BaseRecipe                ?@基?レシピ?\造体
%           .PoliTime                   研・時間[s]
%           .ABP                        エアバッグ圧力[hPa]
%           .GRP                        GRP圧力[hPa]
%           .LRP?@?@?@?@?@?@?@?@?@?@?@?@?@LRP圧力[hPa]
%       TableNumber                 ?ｧ御するテ?[ブル番?・
%
%   ?o力引?・F
%       Err                         エラ?[コ?[ド(?ｳ?・I了の?・№ﾍ0を返す)
%       Warn                        ・?[ニングコ?[ド(?ｳ?・I了の?・№ﾍ0を返す)
%       FBRecipe                    フィ?[ドバックレシピ?\造体
%           .PoliTime                   研・時間[s]
%           .ABP                        エアバッグ圧力[hPa]
%       tempMidData                     計算途中結果?\造体(シミュレ?[ション?ADebug用に使用)
    global MAXBUFSIZE BUFSIZEADDR
        
    %%% ?o力パラ・?[タの?炎匀ｻ 
    Err = 0; 
    Warn = 0;
    FBRecipe = BaseRecipe;
    tempMidData = [];
  
    [tempErr, WorkFolder] = GetWorkFolder();
    if tempErr ~= 0
        Err = 3;
        return 
    end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );

    FileName_SD = [WorkFolder FileName_SD];
    if exist(FileName_SD, 'file') == 0
        Err = 90;
        return
    end
    tempdata = load(FileName_SD, 'CalcCondi', 'LogLevel');
    if ~all(isfield(tempdata, {'CalcCondi', 'LogLevel'}))
        Err = 91;
        return
    end
    CalcCondi = tempdata.CalcCondi;
    LogLevel = tempdata.LogLevel;

    [ FileName_FP ] = GetTempFileName_FP( TableNumber );
    FileName_FP = [WorkFolder FileName_FP];
    if exist(FileName_FP, 'file') == 0
        Err = 92;
        return
    end
%     tempdata = load(FileName_FP, 'NumStoredData', 'WaferID',
%     'SubtractThick', 'BufSize', 'ModelInfo', 'PreThickData', 'MidData');
%     if any(isfield(tempdata, {'NumStoredData', 'WaferID', 'SubtractThick', 'BufSize', 'ModelInfo', 'PreThickData', 'MidData'}) ~= 1)
%         Err = 48;
%         return
%     end
    tempdata = load(FileName_FP, 'NumStoredData', 'WaferID', 'BufSize');
    if any(isfield(tempdata, {'NumStoredData', 'WaferID', 'BufSize'}) ~= 1)
        Err = 93;
        return
    end
        
    BufSize = tempdata.BufSize;
    NumStoredData = tempdata.NumStoredData;
    WaferID = tempdata.WaferID;
%     SubtractThick = tempdata.SubtractThick;
%     ModelInfo = tempdata.ModelInfo;
%     PreThickData = tempdata.PreThickData;
%     MidData = tempdata.MidData;
    
    [ Err ] = KeyInErrorCheck_FeedbackPressure( CalcCondi, WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, AlarmCondi, TableNumber );
    if Err ~= 0, return, end
            
    % ControlOption?\造体の入力チェック
    TargetThickUnit = ControlOption.ThickUnit;
    if TargetThickUnit == 9
        TargetThickUnit = IniThickData.ThickUnit;
    end
    if TargetThickUnit == 1
        ControlOption.TargetThick = ControlOption.TargetThick * 10;
        ControlOption.TargetThickOffset = ControlOption.TargetThickOffset * 10;
        ControlOption.SubtractThick = ControlOption.SubtractThick * 10;
    elseif TargetThickUnit == 2
        ControlOption.TargetThick = ControlOption.TargetThick * 10000;
        ControlOption.TargetThickOffset = ControlOption.TargetThickOffset * 10000;
        ControlOption.SubtractThick = ControlOption.SubtractThick * 10000;
    end

    AreaInnerRadius = CalcCondi.AreaInnerRadius;
    AreaOuterRadius = CalcCondi.AreaOuterRadius;
    AreaS = pi * ((AreaOuterRadius).^2 - (AreaInnerRadius).^2);
    NumABP = CalcCondi.NumABP;
    NumGRP = CalcCondi.NumGRP;
    NumLRP = CalcCondi.NumLRP;

    % WfData?\造体の読み?oし
    tempWaferID = WfData.WaferID;
    GroupName = strtrim(WfData.GroupName);
%     PadUsedTime = WfData.PadUsedTime;
%     
%     PadCount = WfData.PadCount;
%     StartTime = WfData.StartTime;
%     WaferCount = WfData.WaferCount;

    % ControlOption?\造体の読み?oし
    TargetType = ControlOption.TargetType;
    TargetThick = ControlOption.TargetThick;
    TargetThickOffset = ControlOption.TargetThickOffset;
    tempSubtractThick = ControlOption.SubtractThick;
    FixedParam = ControlOption.FixedParam;
    if FixedParam == 0 || FixedParam == 2
        AverageArea = ControlOption.AverageArea;
    end

    if ~isfield(ControlOption, 'FlgPriorityDecre') || isempty(ControlOption.FlgPriorityDecre)
        ControlOption.FlgPriorityDecre = 1;
    end

    if ~isfield(ControlOption, 'LambdaAdjustFactor') || isempty(ControlOption.LambdaAdjustFactor)
        ControlOption.LambdaAdjustFactor = ones(NumABP+NumGRP+NumLRP, 1);
    end
    GRPValid = ControlOption.GRPValid; % Added for rev.21
    LRPValid = ControlOption.LRPValid; % Added for rev.21
    Priority = ControlOption.PriorityLevel;
    FlgPriorityDecre = ControlOption.FlgPriorityDecre;
    Lambda = ControlOption.Lambda;
    LambdaAdjustFactor = ControlOption.LambdaAdjustFactor;
    Lambda = Lambda*LambdaAdjustFactor;

    % StdPressCondi?\造体のチェック
    StdPressCalcMode = StdPressCondi.StdPressCalcMode;
%     NumCtrlSeq = StdPressCondi.NumCtrlSeq;

    ConstraintsResult = [];

    if WfData.flgFeedback == 0
        FBRecipe = BaseRecipe;
        tempModelInfo = [];
    else
        % IniThickData?\造体
        if ControlOption.TargetType==0
            flgIniThick = IniThickData.flgIniThick;                                  

            switch flgIniThick
                case 0 % 入力引?狽ﾌ膜厚デ?[タを使用
                    % 1.0.10.3 Valid/Invalid SkipMeasurement Function
                    % flgSkipMeasurement 0:Invalid 1:Valid

                    % for small change of function, the flgSkipmeasurement 
                    % is not base on the ini file setting nor SystemConfig
                    % so thease code is comment.
%                     Default_InifileName1 = '.\AirbagPressureAPCLogViewer.ini';
%                     Default_InifileName2 = 'C:\FREX300X\LogProcessServer\AirbagPressureAPCLogViewer.ini';
%                     Default_InifileName3 = 'C:\EBARA\APC\MATLAB\AirbagPressureAPCLogViewer.ini';
%                     if exist(Default_InifileName1, 'file')
%                         InifileName = Default_InifileName1;
%                     elseif exist(Default_InifileName2, 'file')
%                         InifileName = Default_InifileName2;
%                     elseif exist(Default_InifileName3, 'file')
%                         InifileName = Default_InifileName3;
%                     else
%                         InifileName = '';
%                     end
%                     [ Err, ReturnedData, nSize ] = ReadInifile( 'Option', 'flgSkipMeasurement', InifileName, 'number');
%                     if Err == 0
%                         flgSkipMeasurement = ReturnedData;
%                     else
%                         flgSkipMeasurement = 0;
%                     end
%                     % If Sysconfig is valid, than overwrite it
%                     if  exist('C:\FREX300X\Tools\GetConfig\GetConfig.exe', 'file') ~= 0  % 300X
%                         ConfigID=200611;  %固定値のするのか
%                         ReadConfig = system(sprintf('%s %d', 'C:\FREX300X\Tools\GetConfig\GetConfig.exe', ConfigID)); % Terminalでの?o力恐れ
%                         if ReadConfig == 1
%                             flgSkipMeasurement = 1;
%                         elseif ReadConfig == 0
%                             flgSkipMeasurement = 0;
%                         end
%                     elseif  exist('C:\EBARA\APC\MATLAB\MATLABWORK\', 'file') ~= 0  % 300XA?@DLLの呼び方はまだ
%                         % the way get sysconfig is not clear
%                         flgSkipMeasurement = flgSkipMeasurement;
%                     end
                    if IniThickData.NumIniThickData == 0 && AlarmCondi.flgSkipMeasurement == 1
                        switch AlarmCondi.RefSkipMeasurementThick
                            case 0  % BasePreThick
                                [tempErr, tempWarn, BasePreThick] = GetBasePreThick(GroupName, TableNumber);
                                if tempErr == 0 && tempWarn == 0 && ~isempty(BasePreThick)  % only replace when BasePreThick is avaliable
                                    IniThickData.ThickUnit = BasePreThick.PreThickData.ThickUnit;
                                    IniThickData.NumIniThickData = BasePreThick.PreThickData.NumThickData;
                                    IniThickData.IniThick = BasePreThick.PreThickData.Thick;
                                    IniThickData.Ini_X_Point = BasePreThick.PreThickData.X_Point;
                                    IniThickData.Ini_Y_Point = BasePreThick.PreThickData.Y_Point;
                                end                            
                            case 1  % LatestPreThick
                                [tempErr, tempWarn, LatestPreThick] = GetLatestPreThick(GroupName, TableNumber);
                                if tempErr == 0 && tempWarn == 0 && ~isempty(LatestPreThick)  % only replace when LatestPreThick is avaliable
                                    IniThickData.ThickUnit = LatestPreThick.PreThickData.ThickUnit;
                                    IniThickData.NumIniThickData = LatestPreThick.PreThickData.NumThickData;
                                    IniThickData.IniThick = LatestPreThick.PreThickData.Thick;
                                    IniThickData.Ini_X_Point = LatestPreThick.PreThickData.X_Point;
                                    IniThickData.Ini_Y_Point = LatestPreThick.PreThickData.Y_Point;
                                end
                        end
                    end
                    % 1.0.10.03 end
                    if IniThickData.NumIniThickData == 0
                       Err = 61;
                       return
                    end
                    tempPreThickData = struct( ...	
                        'WaferID', WfData.WaferID, ...
                        'ThickUnit', IniThickData.ThickUnit, ...
                        'NumThickData', IniThickData.NumIniThickData, ...
                        'Thick', IniThickData.IniThick, ...
                        'X_Point', IniThickData.Ini_X_Point, ...
                        'Y_Point', IniThickData.Ini_Y_Point);

                case 1 % 同一GroupNameの直近のウエハのエリア膜厚値を使用
                    [tempErr, tempWarn, LatestPreThick] = GetLatestPreThick(GroupName, TableNumber);
                    if tempErr ~= 0 || tempWarn ~= 0 || isempty(LatestPreThick)
                        Err = 62; 
                        return 
                    else
                        tempPreThickData = LatestPreThick.PreThickData;
                    end

                case 2 % 同一GroupNameの基?エリア膜厚値を使用
                    [tempErr, tempWarn, BasePreThick] = GetBasePreThick(GroupName, TableNumber);
                    if tempErr ~= 0 || tempWarn ~= 0 || isempty(BasePreThick)
                        Err = 63;  
                        return 
                    else
                        tempPreThickData = BasePreThick.PreThickData;
                    end
            end
                        
            % ?炎坙血冾ﾌ異?嵓ｻ定
            if AlarmCondi.PreThickAlarmType ~= 0
                switch AlarmCondi.RefPreThick
                    case 0
                        [tempErr, tempWarn, RefPreThick] = GetBasePreThick(GroupName, TableNumber);
                    case 1
                        [tempErr, tempWarn, RefPreThick] = GetLatestPreThick(GroupName, TableNumber);
                end
                if tempErr == 0 && tempWarn == 0 && ~isempty(RefPreThick)
                    [AbnormalityJudge, AbnormalIndex] = CheckPreThickAbnormality(tempPreThickData, RefPreThick.PreThickData, AlarmCondi);
                    
                    NoDataInArea = 0;
                    if AlarmCondi.PreThickNoDataInArea
                        % 測定点が1つもないエリアが存?ﾝする?・№ﾍアラ?[ムをだす?B
                        AreaWithData = [];
                        PreThick_R = sqrt((tempPreThickData.X_Point).^2+(tempPreThickData.Y_Point).^2);
                        for i_pt = 1:tempPreThickData.NumThickData
                            if ~ismember(i_pt, AbnormalIndex)
                                AreaWithData = [AreaWithData; find(PreThick_R(i_pt)>AreaInnerRadius & PreThick_R(i_pt)<AreaOuterRadius)];
                            end
                        end
                        if ~isequal(unique(AreaWithData), (1:NumABP)')
                            NoDataInArea = 1;
                        end
                    end
                    
                    if AbnormalityJudge || NoDataInArea
                        switch AlarmCondi.PreThickAlarmType
                            case 1
                                tempPreThickData = RefPreThick.PreThickData;
                            case 2
                                Err = 6;
                                return
                            case 3
                                Warn = 6;
                                return
                        end
                    end
                end
            end
            
            if tempPreThickData.NumThickData == 0
                Err = 94;
                return 
            end
            %%%?@IniAreaThickの計算
            IniThickUnit = tempPreThickData.ThickUnit; 
            IniThick = tempPreThickData.Thick;
            if IniThickUnit == 1
                IniThick = IniThick * 10;
            elseif IniThickUnit == 2
                IniThick = IniThick * 10000;
            end
            Ini_X_Point = tempPreThickData.X_Point;
            Ini_Y_Point = tempPreThickData.Y_Point;
            Ini_R_Point = sqrt(Ini_X_Point.^2 + Ini_Y_Point.^2);
            [IniAreaThick] = CalcuAreaThick(Ini_R_Point, IniThick, CalcCondi);
        else
            tempPreThickData = [];
        end
    
        [ tempErr, tempWarn, LatestRecipe ] = GetLatestRecipe(GroupName, TableNumber);
        if tempErr ~= 0 || tempWarn ~= 0 || isempty(LatestRecipe)
            LatestRecipe = BaseRecipe;
        end
        
        NumCtrlSeq = numel(StdPressCondi.StdPressSelection);
        for i_seq = 1:NumCtrlSeq
            Err = 0; 
            Warn = 0;

            AppliedPriority = i_seq;
            TargetPoliTime = [];
            TargetRemAmount = [];
            PredictRemAmount = [];
            
%             AreaConsidInterference = [];
            DOE_NumData = [];
            DOE_Radii = [];
            IniDOEThick = [];
            tempModelInfo = [];
            
            StdPressSelection = StdPressCondi.StdPressSelection(i_seq);
            if iscell(StdPressCondi.StdPressGroupName)
                StdPressGroupName = strtrim(StdPressCondi.StdPressGroupName{i_seq});
            elseif size(StdPressCondi.StdPressGroupName,1) == NumCtrlSeq
                StdPressGroupName = strtrim(StdPressCondi.StdPressGroupName(i_seq, :));
            else
                StdPressGroupName = '';
            end
            StdPressGroupName=deblank(StdPressGroupName);
            if isempty(StdPressGroupName)
                StdPressGroupName = GroupName;
            end
            
%             if any(StdPressSelection == [1 4])
            StdPressAvg = StdPressCondi.StdPressAvg(i_seq);
%             else
%                 StdPressAvg = [];
%             end

            
            EffectiveWaferCondi = StdPressCondi.EffectiveWaferCondi(i_seq);
            EffectiveWaferValue = StdPressCondi.EffectiveWaferValue(i_seq);
            if EffectiveWaferValue == 0
                EffectiveWaferValue = 1000000;
            end
            
            %%% 標?圧力?﨣ﾌ取得
            switch StdPressSelection
                case 0 % None選択時
                    Err = 81;
                    continue
                case 1 % 同一StdPressGroupNameの標?圧力?X?V値を使用
%                     [Err, Warn, StdPressInfo] = UpdateStdPressure(StdPressGroupName, StdPressAvg, TableNumber);
                    [tempErr, tempWarn, tempModelInfo] = UpdateModelInfo(WfData, StdPressGroupName, StdPressAvg, ...
                        EffectiveWaferCondi, EffectiveWaferValue, WaferID, TableNumber);
                    if tempErr ~= 0 || tempWarn ~= 0 || isempty(tempModelInfo)
                        Err = 73;
                        continue
                    end
                case 2 % 同一GroupNameで直近に使用した標?圧力を使用
                    Effectiveness = CheckEffectiveModelInfo2(WfData,StdPressAvg,EffectiveWaferCondi,EffectiveWaferValue, StdPressGroupName, TableNumber);
                    if Effectiveness
                        [tempErr, tempWarn, LatestStdPressure] = GetLatestStdPressure(StdPressGroupName, TableNumber);
                        if tempErr ~= 0 || tempWarn ~= 0 || isempty(LatestStdPressure)
                            Err = 74;
                            continue
                        end
                        tempModelInfo = LatestStdPressure.ModelInfo;
                    else
                        Err = 74;   
                        continue
                    end
                case 3 % 同一StdPressGroupNameの基?標?圧力を使用
                    Effectiveness = CheckEffectiveModelInfo2(WfData,StdPressAvg,EffectiveWaferCondi,EffectiveWaferValue, StdPressGroupName, TableNumber);
                    if Effectiveness
                        [tempErr, tempWarn, BaseStdPressure] = GetBaseStdPressure(StdPressGroupName, TableNumber);
                        if tempErr ~= 0 || tempWarn ~= 0 || isempty(BaseStdPressure)
                            Err = 75; 
                            continue
                        end
                        tempModelInfo = BaseStdPressure.ModelInfo;
                    else
                        Err = 75;
                        continue
                    end
                case 4 % 同一StdPressGroupNameで前回使用パッドの同じ使用時間での標?圧力を使用
                    [tempErr, tempWarn, tempModelInfo] = GetPrevPadModelInfo(WfData, StdPressGroupName, StdPressAvg, ...
                        EffectiveWaferCondi, EffectiveWaferValue, CalcCondi, TableNumber);
                    if tempErr ~= 0 || tempWarn ~= 0 || isempty(tempModelInfo) 
                        Err = 76; 
                        continue
                    end
                    
                case 5 % Recipe Setting選択時
                    FBRecipe = BaseRecipe;
                    break
                    
                case 6 % PadLifeModel選択時
                    Effectiveness = CheckEffectiveModelInfo2(WfData,StdPressAvg,EffectiveWaferCondi,EffectiveWaferValue, StdPressGroupName, TableNumber);
                    if Effectiveness
                        [tempErr, tempWarn, tempModelInfo] = CalcuPadLifeModelInfo(WfData, StdPressGroupName, ...
                            0, 0, TableNumber);
                        if tempErr ~= 0 || tempWarn ~= 0 || isempty(tempModelInfo)
                            Err = 147;
                            continue
                        end    
                    else
                        Err = 147;
                        continue
                    end
                    
                case {7,8,9,10,11} % RefModel選択時
                    Effectiveness = CheckEffectiveModelInfo2(WfData,StdPressAvg,EffectiveWaferCondi,EffectiveWaferValue, StdPressGroupName, TableNumber);
                    if Effectiveness
                        RefModelNo = StdPressSelection-6;
                        [tempErr, tempWarn, RefStdPressure] = GetRefStdPressure(StdPressGroupName, RefModelNo, TableNumber);
                        if tempErr ~= 0 || tempWarn ~= 0 || isempty(RefStdPressure)
                            Err = 148; 
                            continue
                        end
                        tempModelInfo = RefStdPressure.ModelInfo;
                    else
                        Err = 148;
                        continue
                    end
                    
                case 12 % UpdateModel(Latest Group)
                    [tempErr, tempWarn, tempModelInfo, StdPressGroupName] = UpdateModelLatestGroupInfo(WfData, StdPressGroupName, StdPressAvg, ...
                        EffectiveWaferCondi, EffectiveWaferValue, WaferID, TableNumber);
                    if tempErr ~= 0 || tempWarn ~= 0 || isempty(tempModelInfo)
                        Err = 149;
                        continue
                    end
            end
            
            StdPressInfo = tempModelInfo.StdPressInfo;
            if isempty(StdPressInfo) 
                Err = 95; 
                continue
            end
            
            %%% 応答?s列補?ｳ係?狽ﾌ取得
            flgRRCorrectFactor = StdPressCondi.flgRRCorrectFactor(i_seq);
            if flgRRCorrectFactor == 0      % 自動計算の?・・
                if strcmp(GroupName, StdPressGroupName) == 1
                    RRCorrectFactor = ones(NumABP, 1);
                else
                    [tempErr, tempWarn, RRCorrectFactor, MoniModelInfo{1}, RefModelInfo{1}] = CalcRRCorrectFactor(GroupName, StdPressGroupName, TableNumber); % StdPressGroupNameの基?標?圧力に対するGroupNameの標?圧力の比の逆?・
                    if tempErr ~= 0 || tempWarn ~= 0
                        Err = 77; 
                        continue
                    end
                end
            elseif flgRRCorrectFactor == 1
                RRCorrectFactor = StdPressCondi.RRCorrectFactor(:, i_seq); % マニュアル?ﾝ定の?・・
            else % flgRRCorrectFactor == 2
                [tempErr, tempWarn, MoniModelInfo{1}] = CalcuPadLifeModelInfo(WfData, WfData.GroupName, ...
                        0, 0, TableNumber);
                if tempErr~=0 || tempWarn~=0
                    Err = 158;
                    continue
                end
                MoniC = MoniModelInfo{1}.StdPressInfo.C;
                
                NumModelWafer = numel(tempModelInfo.WaferID);
                RefC = 0;
                RefModelInfo = cell(NumModelWafer, 1);
                for iwf=1:NumModelWafer
                    refWfData = struct('GroupName', GroupName, 'WaferCount',tempModelInfo.WaferCount(iwf), 'PadUsedTime', tempModelInfo.PadUsedTime(iwf));
                    [tempErr, tempWarn, RefModelInfo{iwf}] = CalcuPadLifeModelInfo(refWfData, StdPressGroupName, ...
                    0, 0, TableNumber);
                    if tempErr~=0 || tempWarn~=0
                        [tempErr, tempWarn, BaseStdPressure] = GetBaseStdPressure(StdPressGroupName, TableNumber);
                        if tempErr ~= 0 || tempWarn ~= 0 || isempty(BaseStdPressure)
                            Err = 159; 
                            break
                        end
                        RefModelInfo{iwf} = BaseStdPressure.ModelInfo;
                    end
                    RefC = RefC + RefModelInfo{iwf}.StdPressInfo.C/NumModelWafer;
                end
                if Err ~= 0
                    continue
                end
                RRCorrectFactor = diag(MoniC)./diag(RefC);
            end
            
            %%% 応答?s列の計算
            [ResponseFactor] = CalcResponseFactor(StdPressInfo, RRCorrectFactor);

            %%% タ?[ゲット研・量の算?o
            switch TargetType
                case 0 %% 残膜プ・ファイル?ｧ御の?・・
                    %TargetAreaThick = TargetThick + TargetThickOffset;  % ?ｷし引き後のタ?[ゲットプ・ファイル
                    TargetRemAmount = IniAreaThick - TargetThick - TargetThickOffset - tempSubtractThick;   % タ?[ゲット研・量
                case 1 %% 研・量プ・ファイル?ｧ御の?・・
                    TargetRemAmount = TargetThick * ones(NumABP, 1) + TargetThickOffset - tempSubtractThick;   % タ?[ゲット研・量
            end

            if any(TargetRemAmount < 0)
                Err = 72;
                continue
            end

            BaseABP = BaseRecipe.ABP;
            BaseGRP = BaseRecipe.GRP;
            BaseLRP = BaseRecipe.LRP;
            
            % 暫定(要エリア干?ﾂ対応)
            %%% タ?[ゲット研・時間の取得
            switch FixedParam
                case 0 % 平均研・レ?[ト固定の?・・
                    TargetPoliTime = round(ModifyPoliTimeAsAvrABPFixed(TargetRemAmount, ResponseFactor, BaseABP, AreaS, AverageArea)*10)/10; % 平均エアバッグ圧力が変わらないように研・時間を
                case 1 % 研・時間固定の?・・
                    TargetPoliTime = BaseRecipe.PoliTime;
                case 2 % CLC連携
                    tempTargetPoliTime = BaseRecipe.PoliTime;
                    TargetPoliTime = round(ModifyPoliTimeAsAvrABPFixed(TargetRemAmount, ResponseFactor, BaseABP, AreaS, AverageArea)*10)/10; % 平均エアバッグ圧力が変わらないように研・時間を
            end

            %?@タ?[ゲット研・時間異?嵓ｻ定
            if AlarmCondi.ProcessTimeAlarmType ~= 0
                switch AlarmCondi.RefProcessTime
                    case 0 % RecipeSetting
                        RefProcessTime = BaseRecipe.PoliTime;
                    case 1 % LatestRecipe
                        RefProcessTime = LatestRecipe.PoliTime;
                end
                
                AbnormalityJudge = CheckProcessTimeAbnormality(TargetPoliTime, RefProcessTime, AlarmCondi);
                if AbnormalityJudge %&& any(StdPressSelection == [1,12])
                    switch  AlarmCondi.ProcessTimeAlarmType
                        case 1 % Errorとして次のPriority判定に?iむ
                            Err = 5;
                            continue
                        case 2 % Errorとして計算?I了
                            Err = 5;
                            break
                        case 3 % Warningとして計算?I了
                            Warn = 5;
                            break
                    end
                end
            end
            
           %% エリア干?ﾂ?l慮
            if StdPressCalcMode == 1 % エリア干?ﾂを?l慮する?・・
                
                AreaConsidInterference = zeros(NumABP, 1);
                AreaConsidInterference(StdPressCondi.ArealessStartArea:StdPressCondi.ArealessEndArea) = 1;

                %% NAC STRT 2019-02-12
                if isfield(tempModelInfo, 'CMPModel') && ~isempty(tempModelInfo.CMPModel)
                    CMPModel = tempModelInfo.CMPModel;
                else
                    Err = 83;
                    return
                end
                
                if isfield(tempModelInfo, 'KFactor') && ~isempty(tempModelInfo.KFactor)
                    KFactor = tempModelInfo.KFactor;
                else
                    Err = 84;
                    continue
                end

                %% NAC END 2019-02-12               
                DOE_NumData = CMPModel.NumData;
                DOE_Radii = CMPModel.radius;

                %%%?@IniDOEThickの計算
                if ControlOption.TargetType==0
                    if DOE_NumData ~= 0
                        [ tempErr, tempWarn, IniDOEThick ] = CalcuDOEThick( tempPreThickData, DOE_Radii );
                        if tempErr ~= 0 || tempWarn ~= 0
                            Err = 88;
                            continue
                        end
                    else
                        Err = 88;
                        continue
                    end
               end

                MatAreaToDOE = zeros(DOE_NumData, NumABP);
                for i_area = 1:NumABP
                    MatAreaToDOE(DOE_Radii >= AreaInnerRadius(i_area) & DOE_Radii< AreaOuterRadius(i_area), i_area)=1;
                end

                %%% 応答?s列補?ｳ係?狽ﾌ取得
                %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                %   暫定?FDOE Radii毎の計算
                %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
                if flgRRCorrectFactor == 0 % Automatic
                    if strcmp(GroupName, StdPressGroupName) == 1
                        RRCorrectFactorDOE = ones(DOE_NumData, 1);
                    else
                        RefCMPModel = RefModelInfo{1}.CMPModel;
                        RefKFactor = RefModelInfo{1}.KFactor;
                        if isempty(RefCMPModel)
                            Err = 155;
                            return
                        end                        
                        RefDOE_Radii = RefCMPModel.radius;
                        RefRemProfile = diag(RefKFactor) * (RefCMPModel.A * [BaseABP; BaseGRP; BaseLRP] + RefCMPModel.B);
                        RefRemProfile = interp1(RefDOE_Radii, RefRemProfile, DOE_Radii);
                        
                        MoniCMPModel = MoniModelInfo{1}.CMPModel;
                        MoniKFactor = MoniModelInfo{1}.KFactor;
                        if isempty(MoniCMPModel)
                            Err = 156;
                            return
                        end
                        MoniDOE_Radii = MoniCMPModel.radius;
                        MoniRemProfile = diag(MoniKFactor) * (MoniCMPModel.A * [BaseABP; BaseGRP; BaseLRP] + MoniCMPModel.B);
                        MoniRemProfile = interp1(MoniDOE_Radii, MoniRemProfile, DOE_Radii);

                        RRCorrectFactorDOE = MoniRemProfile./RefRemProfile;
                    end
                    
                elseif flgRRCorrectFactor == 1 % Manual Setting
                    RRCorrectFactorDOE = MatAreaToDOE * RRCorrectFactor; 
                    
                else % Pad Life Model
                    NumRefData = numel(RefModelInfo);
                    RefRemProfile = NaN*ones(DOE_NumData, NumRefData);
                    
                    for i_refdata = 1:NumRefData
                        RefKFactor = RefModelInfo{i_refdata}.KFactor;
                        RefRemProfile(:, i_refdata) = diag(RefKFactor) * (CMPModel.A * [BaseABP; BaseGRP; BaseLRP] + CMPModel.B);
                    end
                    RefRemProfile = mean(RefRemProfile,2);
                    
                    MoniCMPModel = MoniModelInfo{1}.CMPModel;
                    MoniKFactor = MoniModelInfo{1}.KFactor;
                    if isempty(MoniCMPModel)
                        Err = 157;
                        return
                    end
                    MoniDOE_Radii = MoniCMPModel.radius;
                    MoniRemProfile = diag(MoniKFactor) * (MoniCMPModel.A * [BaseABP; BaseGRP; BaseLRP] + MoniCMPModel.B);
                    MoniRemProfile = interp1(MoniDOE_Radii, MoniRemProfile, DOE_Radii);
                    
                    RRCorrectFactorDOE = MoniRemProfile./RefRemProfile;
                end

                ResponseFactorDOE.Radii = DOE_Radii;
                DOE_A = CMPModel.A;
                DOE_B = CMPModel.B;
                ResponseFactorDOE.C = diag(RRCorrectFactorDOE) * diag(KFactor) * DOE_A;
                ResponseFactorDOE.D = diag(RRCorrectFactorDOE) * diag(KFactor) * DOE_B;

                %%% タ?[ゲット研・量の算?o
                switch TargetType
                    case 0 %% 残膜プ・ファイル?ｧ御の?・・
                        %TargetDOEThick = TargetThick + MatAreaToDOE*(TargetThickOffset + SubtractThick);  % ?ｷし引き後のタ?[ゲットプ・ファイル
                        TargetRemAmountDOE = IniDOEThick - TargetThick - MatAreaToDOE*(TargetThickOffset + tempSubtractThick);   % タ?[ゲット研・量
                    case 1 %% 研・量プ・ファイル?ｧ御の?・・
                        %TargetDOEThick = IniDOEThick - TargetThick  - MatAreaToDOE*(TargetThickOffset-SubtractThick);
                        TargetRemAmountDOE = TargetThick  + MatAreaToDOE*(TargetThickOffset-tempSubtractThick);   % タ?[ゲット研・量
                end

                if any(TargetRemAmountDOE < 0)
                    Err = 82;
                    continue
                end

                [ResponseFactor, TargetRemAmount] ...
                    = IntegrateParamsWithAreaInteference(ResponseFactor, TargetRemAmount, ...
                    ResponseFactorDOE, TargetRemAmountDOE, ...
                    AreaInnerRadius, AreaOuterRadius, AreaConsidInterference);

                if any(LRPValid(:)==1)
                    IndexLRPValid = find(LRPValid(:)==1);
                    NumLRPValid = numel(IndexLRPValid);
                    OptimizeValid = repmat([ones(NumABP, 1); GRPValid; zeros(NumLRP, 1)], 1, NumLRPValid);
                    for i_condi = 1:NumLRPValid
                        OptimizeValid(NumABP + NumGRP + IndexLRPValid(i_condi), i_condi) = 1;
                    end
                else
                    OptimizeValid = [ones(NumABP, 1); GRPValid; LRPValid];
                end
            else
                ResponseFactor.C = [ResponseFactor.C zeros(NumABP, NumGRP+NumLRP)];
%                 tempABP = BaseABP;
%                 ABPMin = ConstraintCondi.umin;
%                 ABPMax = ConstraintCondi.umax;
%                 NumGRP = 0;
%                 NumLRP = 0;
%                 PoliRecipe.ABP = BaseABP;
%                 PoliRecipe.GRP = [];
%                 PoliRecipe.LRP = [];

%                 Priority = Priority(1:NumABP);
                OptimizeValid = [ones(NumABP, 1); zeros(NumGRP+NumLRP, 1)];
%                 ConstraintCondi.DiscrimCondi = [];
            end        

            tempABP = [BaseABP; BaseGRP; BaseLRP];
            ABPMin = [ConstraintCondi.umin; ...
                max(ConstraintCondi.GRPMin, ConstraintCondi.GRPSetMin); ...
                max(ConstraintCondi.LRPMin, ConstraintCondi.LRPSetMin)];
            ABPMax = [ConstraintCondi.umax; ...
                ConstraintCondi.GRPMax; ...
                ConstraintCondi.LRPMax];
            PoliRecipe.ABP = BaseABP;
            PoliRecipe.GRP = BaseGRP;
            PoliRecipe.LRP = BaseLRP;
            
            NumCondi = size(OptimizeValid, 2);
            ABP = repmat(tempABP, 1, NumCondi);
            fval = NaN * ones(NumCondi, 1);
            exitflg = NaN * ones(NumCondi, 1);

            for i_lrp = 1:NumCondi
                uniqPriority = unique(Priority(OptimizeValid(:, i_lrp)==1));
%                uniqPriority = unique(Priority(OptimizeValid==1));
                NumPriority = numel(uniqPriority);
                if FlgPriorityDecre == 1
                    NumOptimCount = 2*NumPriority-1;
                else
                    NumOptimCount = NumPriority;
                end

                for i_count = 1:NumOptimCount
                    i_priority = NumPriority-abs(i_count-NumPriority);
                    %%% 二次計画法演算?s列の?・ｬ
                    %[ Err, Warn, H, f, A, b, Aeq, beq] =
                    %CreateQPMatrixProfAPC(TargetRemAmount, TargetPoliTime, ResponseFactor, ConstraintCondi, OptimizeValid(:,i_lrp), PoliRecipe);
                    [ tempErr, tempWarn, H, f, A, b, Aeq, beq] = CreateQPMatrixProfAPC(TargetRemAmount, TargetPoliTime, ResponseFactor, ConstraintCondi, OptimizeValid(:,i_lrp) & (Priority==uniqPriority(i_priority)), PoliRecipe, Lambda);
                    if tempErr ~= 0 || tempWarn ~= 0
                        Err = 85;
                        break
                    end

                    %%% ?ﾅ適化演算部
                    options = optimset('LargeScale', 'off');
        %             [ABP(OptimizeValid(:,i_lrp)==1, i_lrp),fval(i_lrp),exitflg(i_lrp)] = quadprog(H, f, A, b,  Aeq, beq, ABPMin(OptimizeValid(:,i_lrp)==1), ABPMax(OptimizeValid(:,i_lrp)==1), [], options);
                    [tempABP,fval(i_lrp),exitflg(i_lrp)] = quadprog(H, f, A, b,  Aeq, beq, ABPMin((OptimizeValid(:,i_lrp)==1) & (Priority==uniqPriority(i_priority))), ABPMax((OptimizeValid(:,i_lrp)==1) & (Priority==uniqPriority(i_priority))), [], options);
                    if exitflg(i_lrp) ~= 1
                        break
                    end
                    ABP((OptimizeValid(:,i_lrp)==1)&(Priority==uniqPriority(i_priority)), i_lrp) = tempABP;
                    PoliRecipe.ABP = ABP(1:NumABP, i_lrp);
                    if NumGRP > 0
                        PoliRecipe.GRP = ABP(NumABP+1:NumABP+NumGRP, i_lrp);
                    else
                        PoliRecipe.GRP = [];
                    end
                    if NumLRP > 0
                        PoliRecipe.LRP = ABP(NumABP+NumGRP+1:NumABP+NumGRP+NumLRP, i_lrp);
                    else
                        PoliRecipe.LRP = [];
                    end
                end
            end

            if any(exitflg==1)  
                fval = fval(exitflg==1);
                ABP = ABP(:,exitflg==1);
                [fval, index] = sort(fval);
                ABP = ABP(:, index(1));
                
                ChangeAmountGainFactor = StdPressCondi.ChangeAmountGainFactor(i_seq);
                if ChangeAmountGainFactor~=1
                    LatestPoliTime = LatestRecipe.PoliTime;
                    LatestABP = [LatestRecipe.ABP; LatestRecipe.GRP; LatestRecipe.LRP];
                    
                    TargetPoliTime = (1-ChangeAmountGainFactor)*TargetPoliTime ...
                        + ChangeAmountGainFactor*LatestPoliTime;
                    ABP = (1-ChangeAmountGainFactor)*ABP ...
                        + ChangeAmountGainFactor*LatestABP;
                    
                    if NumGRP > 0
                        GRPAdjust = OptimizeValid(NumABP+1, index(1));
                        if GRPAdjust==1
                            ABP(NumABP+1) = max(ABP(NumABP+1), ConstraintCondi.GRPSetMin);
                        else
                            ABP(NumABP+1) = BaseGRP;
                        end
                    end
                    
                    if NumLRP > 0
                        LRPAdjust = OptimizeValid(NumABP+NumGRP+1:NumABP+NumGRP+NumLRP, index(1));
                        for i_lrp=1:NumLRP
                            if LRPAdjust(i_lrp)==1
                                ABP(NumABP+NumGRP+i_lrp) = max(ABP(NumABP+NumGRP+i_lrp), ConstraintCondi.LRPSetMin(i_lrp));
                            else
                                ABP(NumABP+NumGRP+i_lrp) = BaseLRP(i_lrp);
                            end
                        end
                    end
                    tempMidData.LatestRecipe = LatestRecipe;
                end
                                
                PredictRemAmount = (ResponseFactor.C * ABP + ResponseFactor.D) * TargetPoliTime;
                
                %%%%% LRPFree?ﾋ加圧時に備えて?A圧力?ﾝ定下限値のチェック機能追加が必要?H
                FBRecipe.ABP = round(ABP(1:NumABP));
                if NumGRP > 0
                    FBRecipe.GRP = round(ABP(NumABP+1:NumABP+NumGRP));
                else
                    FBRecipe.GRP = BaseGRP;
                end

                if NumLRP > 0
                    FBRecipe.LRP = round(ABP(NumABP+NumGRP+1:NumABP+NumGRP+NumLRP));
                else
                    FBRecipe.LRP = BaseLRP;
                end

                if FixedParam == 2 % CLC連携の?・・研・時間は変?Xしない)
                    TargetPoliTime = tempTargetPoliTime;
                end
                FBRecipe.PoliTime = TargetPoliTime;
                
                [ ConstraintsResult ] = CheckConstraints( FBRecipe, ConstraintCondi );
                
                
                
                if ~isempty(tempPreThickData) && tempPreThickData.NumThickData > 0
                    LatestPreThick = struct( ...  
                        'UpdateDate', WfData.StrDate, ...
                        'WaferID', tempWaferID, ...
                        'PreThickData', tempPreThickData);
                    [ tempErr, tempWarn ] = SetLatestPreThick( GroupName, LatestPreThick, TableNumber );
                    if tempErr ~= 0 || tempWarn ~= 0
                        Err = 79;
                        return
                    end
                end
                
                LatestStdPressure = struct( ...
                    'UpdateDate', WfData.StrDate, ...
                    'WaferID', tempWaferID, ...
                    'StartTime', WfData.StartTime, ...
                    'PadCount', WfData.PadCount, ...
                    'WaferCount', WfData.WaferCount, ...
                    'PadUsedTime', WfData.PadUsedTime, ...
                    'ModelInfo', tempModelInfo);
                [ tempErr, tempWarn ] = SetLatestStdPressure( GroupName, LatestStdPressure, TableNumber );
                if tempErr ~= 0 || tempWarn ~= 0
                    Err = 80;
                    return
                end
                
                % Latest Recipeの?ﾝ定
                LatestRecipe = struct( ...
                    'PoliTime', FBRecipe.PoliTime, ...
                    'ABP', FBRecipe.ABP, ...
                    'GRP', FBRecipe.GRP, ...
                    'LRP', FBRecipe.LRP, ...
                    'UpdateDate', WfData.StrDate, ...
                    'WaferID', tempWaferID);
                
                [ tempErr, tempWarn ] = SetLatestRecipe(GroupName, LatestRecipe, TableNumber);
                if tempErr ~= 0 || tempWarn ~= 0
                    Err = 96;
                    return
                end
                
                if LogLevel==1
                    tempMidData.AreaInnerRadius = AreaInnerRadius;
                    tempMidData.AreaOuterRadius = AreaOuterRadius;
                    tempMidData.NumABP = NumABP;
                    tempMidData.NumGRP = NumGRP;
                    tempMidData.NumLRP = NumLRP;
                    tempMidData.WaferID = tempWaferID;
%                     tempMidData.IniDOEThick = IniDOEThick;
%                     tempMidData.IniAreaThick = IniAreaThick;
                    tempMidData.SubtractThick = tempSubtractThick;
                    tempMidData.StdPressSelection = StdPressSelection;
                    tempMidData.StdPressInfo = StdPressInfo;
                    tempMidData.RRCorrectFactor = RRCorrectFactor;
                    tempMidData.ModelInfo = tempModelInfo;
                    tempMidData.TargetPoliTime = TargetPoliTime;
                    tempMidData.TargetRemAmount = TargetRemAmount;
                    tempMidData.DOE_NumData = DOE_NumData;
                    tempMidData.DOE_Radii = DOE_Radii;
                end
                break
            else
                Err = 78;
                continue
            end
        end
    end
    
    NumStoredData = NumStoredData+1;
    if NumStoredData > BufSize && BufSize < MAXBUFSIZE
        WaferID = [WaferID; cell(BUFSIZEADDR, 1)];
%         SubtractThick = [SubtractThick; cell(BUFSIZEADDR, 1)];
%         ModelInfo = [ModelInfo; cell(BUFSIZEADDR, 1)];
%         PreThickData = [PreThickData; cell(BUFSIZEADDR, 1)];
%         MidData = [MidData; cell(BUFSIZEADDR, 1)];
        BufSize = BufSize + BUFSIZEADDR;
    end
    
    WaferID{rem(NumStoredData-1, MAXBUFSIZE)+1} = tempWaferID;
%     SubtractThick{rem(NumStoredData-1, MAXBUFSIZE)+1} = tempSubtractThick;
%     ModelInfo{rem(NumStoredData-1, MAXBUFSIZE)+1} = tempModelInfo;
%     PreThickData{rem(NumStoredData-1, MAXBUFSIZE)+1} = tempPreThickData;
%     MidData{rem(NumStoredData-1, MAXBUFSIZE)+1} = tempMidData;
    
    UpdatedTime = clock;

    save(FileName_FP, '-append', 'UpdatedTime', 'NumStoredData', 'WaferID', 'BufSize');

    tempRecipe = struct('ControlOption', ControlOption, ...
        'ConstraintCondi', ConstraintCondi, ...
        'StdPressCondi', StdPressCondi, ...
        'BaseRecipe', BaseRecipe, ...
        'AlarmCondi', AlarmCondi);...
    
    tempResult=struct('Error', Err, ...
        'Warning', Warn, ...
        'FBRecipe', FBRecipe, ...
        'ConstraintCheck', ConstraintsResult);
    
    if exist('AppliedPriority', 'var') ~= 0
        tempMidData.AppliedPriority = AppliedPriority;
    end
    if exist('TargetRemAmount', 'var') ~= 0
        tempMidData.TargetRemAmount = TargetRemAmount;
    end
    if exist('PredictRemAmount', 'var') ~= 0
        tempMidData.PredictRemAmount = PredictRemAmount;
    end
    
    [ FP_WaferDataFileName ] = GetWaferDataFileNameFP(NumStoredData, TableNumber );
    FP_WaferDataFileName = [WorkFolder FP_WaferDataFileName];
    [ WaferDataName ] = GetWaferDataName( NumStoredData );
    tempWfData = struct('WaferID', tempWaferID, 'SubtractThick', tempSubtractThick, ...
        'PreThickData', tempPreThickData, 'ModelInfo', tempModelInfo, ...
        'Recipe', tempRecipe, 'Result', tempResult, ...
        'MidData', tempMidData);
    
    eval([WaferDataName '= tempWfData;']);
    if exist(FP_WaferDataFileName, 'file') == 0
        CreatedTime = UpdatedTime;
        save(FP_WaferDataFileName, 'CreatedTime');
    end
    
    save(FP_WaferDataFileName, '-append', 'UpdatedTime', WaferDataName);
    
end

