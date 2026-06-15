function [ out_Err, out_Warn, out_PoliTime, out_ABP, out_GRP, out_LRP ] = FeedbackPressure2( in_WfData, in_IniThickData, in_ControlOption, in_ConstraintCondi, in_StdPressCondi, in_BaseRecipe, in_TableNumber )
%   FeedbackPressure : 設定された初期膜厚情報と研磨履歴から最適なエアバック圧力値を計算する
%
%   入力引数：
%       in_WfData                   ウエハ情報構造体
%           .GroupName                  APCレシピグループ名
%           .WaferID                    ウエハID
%           .PadUsedTime                パッド使用時間[s]
%           .flgFeedback                フィードバック計算をおこなうかのフラグ(0:計算をせずレシピ値を返す、1:Feedback計算をおこなう)
%       in_IniThickData             初期膜厚情報構造体
%           .flgIniThick                初期膜厚設定方法(0:引数で設定、1:同一GroupNameの直近ウエハと同じ、2:同一GroupName基準値)
%           .ThickUnit                  初期膜厚の単位
%           .NumIniThickData            初期膜厚データの個数
%           .IniThick                   膜厚値(flagIniThick=0の場合有効)
%           .Ini_X_Point                膜厚測定位置X座標[mm](flagIniThick=0の場合有効)
%           .Ini_Y_Point                膜厚測定位置Y座標[mm](flagIniThick=0の場合有効)
%       in_ControlOption            制御オプション構造体
%           .TargetType                 制御タイプ　(0:残膜プロファイル、1:R.A.プロファイル)
%　　　　　　.ThickUnit                  ターゲット膜厚の単位(0:A, 1:nm)
%           .TargetThick                ターゲット膜厚
%           .TargetThickOffset          ターゲットプロファイルオフセット値(フラットの場合は全て0)
%           .SubtractThick              研磨量調整値(他テーブル工程での研磨量の補正を想定)
%           .FixedParam                 ベースレシピの固定項目(0:平均エアバッグ圧力、1:研磨時間)
%           .AverageArea                平均膜厚算出に使用するエリア(0:不使用, 1:使用)
%           .Lambda
%           .LambdaAdjustFactor
%       in_ConstraintCondi          制約条件構造体
%           .umax                       圧力上限値[hPa]
%           .umin                       圧力下限値[hPa]
%           .udifftype                  隣接エリア圧力差計算タイプ
%           .udiffmax                   隣接エリア圧力差上限[hPa]
%           .udiffmin                   隣接エリア圧力差下限[hPa]
%       in_StdPressCondi            標準圧力条件構造体
%           .StdPressSelection          標準圧力設定条件(0:設定なし, 1:標準圧力更新値, 2:直近で使用した値, 3:標準圧力基準値,4:前回使用パッドの同一使用時間の値,5:HMI Recipe設定値, 6:パッドライフモデル,7-11:参照モデル1-5,12:UpdateModel(Latest))
%           .StdPressGroupName          標準圧力グループ名
%           .StdPressAvg                標準圧力計算時使用ウエハ枚数[wfs](StdPressSelection=0の場合のみ有効)
%           .StdPressCalcMode　　　　　　標準圧力計算モード(StdPressSelection=0の場合のみ有効)(0:研磨レートが圧力に比例する、1:研磨レートが圧力の一次関数)
%           .flgRRCorrectFactor         標準圧力補正係数設定条件(0:自動計算、1:引数設定)
%           .RRCorrectFactor            標準圧力補正係数設定値(flgRRCorrectFactor=1の場合のみ有効)
%       in_BaseRecipe               基準レシピ構造体
%           .PoliTime                   研磨時間[s]
%           .ABP                        エアバッグ圧力[hPa]
%           .GRP                        GRP圧力[hPa]
%           .LRP　　　　　　　　　　　　　LRP圧力[hPa]
%       in_TableNumber              制御するテーブル番号
%
%   出力引数：
%       out_Err                     エラーコード(正常終了の場合は0を返す)
%       out_Warn                    ワーニングコード(正常終了の場合は0を返す)
%       out_FBRecipe                フィードバックレシピ構造体
%           .PoliTime                   研磨時間[s]
%           .ABP                        エアバッグ圧力[hPa]

global g_MidData

%%% 出力パラメータの初期化
out_Err = 0;
out_Warn = 0;
out_PoliTime = Clone(in_BaseRecipe.PoliTime);
out_ABP = Clone(in_BaseRecipe.ABP);
out_GRP = Clone(in_BaseRecipe.GRP);
out_LRP = Clone(in_BaseRecipe.LRP);
%    out_FBRecipe = [];

try
%     
    StartTime = clock();
    StrDate = datestr(now,'yyyymmddHHMMSSFFF'); 
    [Err, WorkFolder] = GetWorkFolder(); 
         
    if Err == 0    
        if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_IniThickData', 'in_ControlOption', 'in_ConstraintCondi', ...
                'in_StdPressCondi', 'in_BaseRecipe', 'in_TableNumber');
            FileName = [WorkFolder 'Debug1\AirbagPressAPC\AutoOutFile.ini'];
            [Err , temp_Err, nSize] = ReadInifile( 'FeedbackPressure2', 'out_Err', FileName, 'number');
            if Err == 0
                 out_Err = temp_Err;
            end
            [Err , temp_Warn, nSize] = ReadInifile( 'FeedbackPressure2', 'out_Warn', FileName, 'number');
            if Err == 0
                 out_Warn = temp_Warn;
            end
            [Err , temp_PoliTime, nSize] = ReadInifile( 'FeedbackPressure2', 'out_PoliTime', FileName, 'number');
            if Err == 0
                 out_PoliTime = temp_PoliTime;
            end
            [Err , temp_ABP, nSize] = ReadInifile( 'FeedbackPressure2', 'out_ABP', FileName, 'number');
            if Err == 0
                 out_ABP = temp_ABP;
            end
            [Err , temp_GRP, nSize] = ReadInifile( 'FeedbackPressure2', 'out_GRP', FileName, 'number');
            if Err == 0
                 out_GRP = temp_GRP;
            end
            [Err , temp_LRP, nSize] = ReadInifile( 'FeedbackPressure2', 'out_LRP', FileName, 'number');
            if Err == 0
                 out_LRP = temp_LRP;
            end

            if out_Err ~= 0
                save([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP');
            elseif out_Warn ~= 0
                save([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP');
            else
                save([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP');
            end

        elseif exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            FileName = [WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure2_Input.ini'];
            [Err , StdPressSelection, nSize] = ReadInifile( 'StdPressCondi', 'StdPressSelection', FileName, 'number');
            if Err==0
                in_StdPressCondi.StdPressSelection = StdPressSelection;
            end
            [Err , ChangeAmountGainFactor, nSize] = ReadInifile( 'StdPressCondi', 'ChangeAmountGainFactor', FileName, 'number');
            if Err==0
                in_StdPressCondi.ChangeAmountGainFactor = ChangeAmountGainFactor;
            end
            [Err , FixedParam, nSize] = ReadInifile( 'ControlOption', 'FixedParam', FileName, 'number');
            if Err==0
                in_ControlOption.FixedParam = FixedParam;
            end

            CalcuStartTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_IniThickData', 'in_ControlOption', 'in_ConstraintCondi', ...
                'in_StdPressCondi', 'in_BaseRecipe', 'in_TableNumber', 'CalcuStartTime');


        end
    end
    
%     %% inifile パラメータ取得(Arealess 対応)
%     if exist([WorkFolder 'APCParam\'], 'dir') ~= 0
%         [in_ControlOption, in_ConstraintCondi,  in_StdPressCondi] ...
%             = LoadAPCParamIni(in_WfData, in_ControlOption, in_ConstraintCondi,  in_StdPressCondi,in_TableNumber, WorkFolder );
%     end
    %%% 入力値のDeepCopy
    WfData = Clone(in_WfData);
    IniThickData = Clone(in_IniThickData);
    ControlOption = Clone(in_ControlOption);
    ConstraintCondi = Clone(in_ConstraintCondi);
    StdPressCondi = Clone(in_StdPressCondi);
    BaseRecipe = Clone(in_BaseRecipe);
    TableNumber = Clone(in_TableNumber);

    % 計算結果異常判定機能
    if exist('in_AlarmCondi', 'var')
        AlarmCondi = Clone(in_AlarmCondi);
    else
        [ tempErr, tempWarn, tempAlarmCondi ] = GetAlarmCondi(WfData.GroupName, TableNumber);
        if tempErr==0 && tempWarn==0 && ~isempty(tempAlarmCondi)
            AlarmCondi = tempAlarmCondi;
        else
            AlarmCondi = GetDefaultAlarmCondi();
        end
    end
    
    if ~isfield(StdPressCondi, 'ChangeAmountGainFactor')
        StdPressCondi.ChangeAmountGainFactor = ones(size(StdPressCondi.StdPressSelection));
    end
    
    flgLRPFree = BaseRecipe.LRP<0;
    BaseRecipe.flgLRPFree = flgLRPFree;
    if numel(flgLRPFree)>0
    	BaseRecipe.LRP(flgLRPFree) = 0;
    end
    
    WfData.StrDate = StrDate;
    if ~isfield(WfData, 'StartTime')
        WfData.StartTime = StartTime;
    end
    
    [ tempErr, tempWarn, WfData.PadCount ] = GetPadCount(TableNumber);
    if tempErr~=0 || tempWarn~=0
        out_LRP = LRPCorrect(out_LRP, ConstraintCondi.LRPSetMin);
        out_Err = 86;
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP');
        end
        return
    end
    
    [ tempErr, tempWarn, TotalPadInfo ] = GetTotalPadInfo(TableNumber);
    if tempErr~=0 || tempWarn~=0
        out_LRP = LRPCorrect(out_LRP, ConstraintCondi.LRPSetMin);
        out_Err = 87;
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP');
        end
        return
    end
    WfData.TotalPadUsedTime = TotalPadInfo.PadUsedTime;
    WfData.TotalWaferCount = TotalPadInfo.WaferCount;
    
    [ out_Err, out_Warn, FBRecipe, MidData ] = Sim_FeedbackPressure( WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, AlarmCondi, TableNumber );
    if out_Err ~= 0 || out_Warn ~= 0
        out_LRP = LRPCorrect(out_LRP, ConstraintCondi.LRPSetMin);
    else
        out_PoliTime = FBRecipe.PoliTime;
        out_ABP = FBRecipe.ABP;
        out_GRP = FBRecipe.GRP;
        out_LRP = LRPCorrect(FBRecipe.LRP, ConstraintCondi.LRPSetMin);
    end
    
    g_MidData = MidData;
    
    if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        if out_Err ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP', 'MidData');
        elseif out_Warn ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP', 'MidData');
        else
            CalcuEndTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_PoliTime', 'out_ABP', 'out_GRP', 'out_LRP', 'CalcuEndTime');
        end
    end
    
catch ME
    out_Err = 89;
    if exist('ME', 'var') ~= 0 && exist('WorkFolder', 'var') ~= 0 && exist('in_TableNumber', 'var') ~= 0 && exist('StrDate', 'var') ~= 0
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'ME');
        end
    end
end
end

function [LRP] = LRPCorrect(LRP, LRPSetMin)
    if numel(LRP>0)
        LRP = max(LRP, LRPSetMin);
    end
end
