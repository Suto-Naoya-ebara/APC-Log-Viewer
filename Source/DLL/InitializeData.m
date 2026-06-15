function [ out_Err, out_Warn, out_ReturnData ] = InitializeData( in_CalcCondi, in_LogManageCondi, in_TableNumber, in_LogLevel )
%   InitializeData　初期化処理
%     ・ウェハデータバッファをバックアップする
%     ・バッファ初期化する、
%     ・演算条件を設定する
%     ・Debugモードの場合はログファイルをクリア
%
%     Input args：
%       CalcCondi 計算条件構造体
%           .NumABP : エアバッグ数
%           .NumGRP : GRPの数
%           .NumLRP : LRPの数
%           .AreaInnerRadius　： エリア内側半径
%           .AreaOuterRadius　： エリア外側半径
%           .MinDivisor　： エリア細分割時最少分割数
%           .MaxWidth　: エリア細分割時分割幅上限
%       LogManageCondi
%           .StorageDays : ログ保存期間
%       TableNumber  : テーブル番号(A=1,B=2,C=3,D=4)
%
%     Output args:
%       Err : エラーコード(正常時:0を返す)
%       Warn : ワーニングコード(正常時:0を返す)
%

global g_MidData

% 出力値初期化
out_Err = 0;
out_Warn = 0;
out_ReturnData = struct('TotalPadUsedTime', [], 'TotalWaferCount', []);

try
    
    if exist('in_LogLevel', 'var')
        LogLevel = Clone(in_LogLevel);
    else
        LogLevel = 0;
    end
    
    StrDate = datestr(now,'yyyymmddHHMMSSFFF');
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0
        delete([WorkFolder 'Debug1\AirbagPressAPC\SetWorkFolder-Error(*).mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\SetWorkFolder-Warn(*).mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\StoreData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\FeedbackPressure-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug1\AirbagPressAPC\DeleteData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        
        save([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
            'in_CalcCondi', 'in_LogManageCondi', 'in_TableNumber');
        FileName = [WorkFolder 'Debug1\AirbagPressAPC\AutoOutFile.ini'];
        [Err , temp_Err, nSize] = ReadInifile( 'InitializeData', 'out_Err', FileName, 'number');
        if Err == 0
            out_Err = temp_Err;
        end
        [Err , temp_Warn, nSize] = ReadInifile( 'InitializeData', 'out_Warn', FileName, 'number');
        if Err == 0
            out_Warn = temp_Warn;
        end
        [Err , temp_TotalPadUsedTime, nSize] = ReadInifile( 'InitializeData', 'TotalPadUsedTime', FileName, 'number');
        if Err == 0
            out_ReturnData.TotalPadUsedTime = temp_TotalPadUsedTime;
        end
        [Err , temp_TotalWaferCount, nSize] = ReadInifile( 'InitializeData', 'TotalWaferCount', FileName, 'number');
        if Err == 0
            out_ReturnData.TotalWaferCount = temp_TotalWaferCount;
        end
        if out_Err ~= 0
            save([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData');
        elseif out_Warn ~= 0
            save([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData');
        else
            save([WorkFolder 'Debug1\AirbagPressAPC\InitializeData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData');
        end
        return
    elseif exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        CalcuStartTime = datestr(now,'yyyymmddHHMMSSFFF');
        delete([WorkFolder 'Debug\AirbagPressAPC\SetWorkFolder-Error(*).mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\SetWorkFolder-Warn(*).mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\InitializeData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\StoreData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\StoreData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\StoreData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\StoreData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\FeedbackPressure-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\DeleteData-In' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Out' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Error(*)' num2str(in_TableNumber) '_*.mat']);
        delete([WorkFolder 'Debug\AirbagPressAPC\DeleteData-Warn(*)' num2str(in_TableNumber) '_*.mat']);
        
        save([WorkFolder 'Debug\AirbagPressAPC\InitializeData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
            'in_CalcCondi', 'in_LogManageCondi', 'in_TableNumber', 'CalcuStartTime');
    end
    
    CalcCondi = Clone(in_CalcCondi);
    LogManageCondi = Clone(in_LogManageCondi);
    TableNumber = Clone(in_TableNumber);
    
    if ~isfield(LogManageCondi, 'DataReset')
        LogManageCondi.DataReset = 1;
    end
%     if ~isfield(LogManageCondi, 'PadUsedTime')
%         LogManageCondi.PadUsedTime = 3;
%     end
%     if ~isfield(LogManageCondi, 'WaferCount')
%         LogManageCondi.WaferCount = 5;
%     end
    LogManageCondi.PadEndTime = StrDate;
    [ Err, Warn, MidData ] = Sim_InitializeData( CalcCondi, LogManageCondi, TableNumber, LogLevel );
    if isfield(MidData, 'TotalPadInfo') && ~isempty(MidData.TotalPadInfo)
        out_ReturnData.TotalPadUsedTime = MidData.TotalPadInfo.PadUsedTime;
        out_ReturnData.TotalWaferCount = MidData.TotalPadInfo.WaferCount;
    end
    
    out_Err = Clone(Err);
    out_Warn = Clone(Warn);
    
    g_MidData = MidData;
    
    if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        if out_Err ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData', 'MidData');
        elseif out_Warn ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData', 'MidData');
        else
            CalcuEndTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'out_ReturnData', 'CalcuEndTime');
        end
    end
    
catch ME
    out_Err = 29;
    if exist('ME', 'var') ~= 0 && exist('WorkFolder', 'var') ~= 0 && exist('in_TableNumber', 'var') ~= 0 && exist('StrDate', 'var') ~= 0
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\InitializeData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'ME');
        end
    end
end
end

