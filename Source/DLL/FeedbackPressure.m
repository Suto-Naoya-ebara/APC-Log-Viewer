function [ out_Err, out_Warn, out_FBRecipe ] = FeedbackPressure( in_WfData, in_IniThickData, in_ControlOption, in_ConstraintCondi, in_StdPressCondi, in_BaseRecipe, in_TableNumber )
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
%       in_ConstraintCondi          制約条件構造体
%           .umax                       圧力上限値[hPa]
%           .umin                       圧力下限値[hPa]
%           .udifftype                  隣接エリア圧力差計算タイプ
%           .udiffmax                   隣接エリア圧力差上限[hPa]
%           .udiffmin                   隣接エリア圧力差下限[hPa]
%       in_StdPressCondi            標準圧力条件構造体
%           .StdPressSelection          標準圧力設定条件(0:標準圧力更新値, 1:直近で使用した値, 2:標準圧力基準値,3:前回使用パッドの同一使用時間の値)
%           .StdPressGroupName          標準圧力グループ名
%           .StdPressAvg                標準圧力計算時使用ウエハ枚数[wfs](StdPressSelection=0の場合のみ有効)
%           .StdPressCalcMode　　　　　　標準圧力計算モード(StdPressSelection=0の場合のみ有効)(0:研磨レートが圧力に比例する、1:研磨レートが圧力の一次関数)
%           .flgRRCorrectFactor         標準圧力補正係数設定条件(0:自動計算、1:引数設定)
%           .RRCorrectFactor            標準圧力補正係数設定値(flgRRCorrectFactor=1の場合のみ有効)
%       in_BaseRecipe               基準レシピ構造体
%           .PoliTime                   研磨時間[s]
%           .ABP                        エアバッグ圧力[hPa]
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
    out_FBRecipe = [];
    
    try
    Err = 0;
    Warn = 0;
        
    BufSizeAddr = 2000;
    
    [dmy, WorkFolder] = GetWorkFolder();
    StrDate = datestr(now,'yyyymmddHHMMSSFFF');
    
    if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0        
        save([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
            'in_WfData', 'in_IniThickData', 'in_ControlOption', 'in_ConstraintCondi', ...
            'in_StdPressCondi', 'in_BaseRecipe', 'in_TableNumber');
        out_FBRecipe = Clone(in_BaseRecipe);
        out_Err = 0; 
        out_Warn = 0;
        return
        
    elseif exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
            'in_WfData', 'in_IniThickData', 'in_ControlOption', 'in_ConstraintCondi', ...
            'in_StdPressCondi', 'in_BaseRecipe', 'in_TableNumber');
    end
    
    %%% inifile パラメータ取得
    if exist([WorkFolder 'IniFile\'], 'dir') ~= 0
        [in_ControlOption, in_ConstraintCondi,  in_StdPressCondi, Err ] ...
            = LoadAPCParamIni(in_ControlOption, in_ConstraintCondi,  in_StdPressCondi, WorkFolder );        
    end 
    if Err ~= 0, return, end
    
    %%% 入力値のDeep Copy
    WfData = Clone(in_WfData);
    IniThickData = Clone(in_IniThickData); 
    ControlOption = Clone(in_ControlOption);
    ConstraintCondi = Clone(in_ConstraintCondi);
    StdPressCondi = Clone(in_StdPressCondi);
    BaseRecipe = Clone(in_BaseRecipe);
    TableNumber = Clone(in_TableNumber);
    
    if isstruct(WfData) ~= 1 || isfield(WfData, 'flgFeedback') ~= 1
        Err = 61;
    else
        if WfData.flgFeedback == 0
            FBRecipe = BaseRecipe;
        else
            [ Err, Warn, FBRecipe, MidData ] = Sim_FeedbackPressure( WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, TableNumber );
        end
    end
    
    out_Err = Clone(Err); 
    out_Warn = Clone(Warn);
    
    if Err == 0 && Warn == 0
        out_FBRecipe = Clone(FBRecipe);
    else
        out_FBRecipe = BaseRecipe;
    end
    
    [ FileName_FP ] = GetTempFileName_FP( TableNumber );
    FileName_FP = [WorkFolder FileName_FP];
    tempdata = load(FileName_FP, 'WaferID', 'NumStoredData', 'IniThickArea', 'SubtractThick');
    if any(isfield(tempdata, {'WaferID', 'NumStoredData', 'IniThickArea', 'SubtractThick'}) ~= 1)
         out_Err = 41;
         return
    end
    NumStoredData = tempdata.NumStoredData;
    WaferID = tempdata.WaferID;
    IniThickArea = tempdata.IniThickArea;
    SubtractThick = tempdata.SubtractThick;
    
    NumStoredData = NumStoredData+1;
    
    BufSize = numel(WaferID);
    if NumStoredData > BufSize
        WaferID = [WaferID; cell(BufSizeAddr, 1)];
        IniThickArea = [IniThickArea; cell(BufSizeAddr, 1)];
        SubtractThick = [SubtractThick; cell(BufSizeAddr, 1)];
    end
    
    if isfield(MidData, 'WaferID') == 1
        tempWaferID = MidData.WaferID;
    else
        tempWaferID = '';
    end
    if isfield(MidData, 'IniThickArea') == 1
        IniThickArea = MidData.IniThickArea;
    else
        IniThickArea = [];
    end
    if isfield(MidData, 'SubtractThick') == 1
        tempSubtractThick = MidData.SubtractThick;
    else
        tempSubtractThick = '';
    end

    WaferID{NumStoredData} = tempWaferID;
    IniThickArea{NumStoredData} = tempIniThickArea;
    SubtractThick{NumStoredData} = tempSubtractThick;
     
    save(FileName_SD, '-append', 'NumStoredData', 'BufSize', ...
        'WaferID', 'IniThickArea', 'SubtractThick');
    
    
    if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
            'out_Err', 'out_Warn', 'out_FBRecipe');
        if exist('MidData', 'var') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                '-append', 'MidData');
        end
    end
    
    
    
    if exist('MidData', 'var') ~= 0
        g_MidData = MidData;
    end
    
    catch
        out_FBRecipe = Clone(in_BaseRecipe);
        out_Err = 89;
    end
end


