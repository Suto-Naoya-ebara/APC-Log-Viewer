function [ Err, Warn, Middata ] = Sim_InitializeData( CalcCondi, LogManageCondi, TableNumber, LogLevel )
%   InitializeData 初期化処理
%     ・ウェハデータバッファをバックアップし、
%     ・バッファを初期化し、
%     ・計算条件を設定する
%
%     Input args:
%       CalcCondi 計算条件構造体
%           .NumABP  : エアバッグ数
%           .NumGRP  : GRP数
%           .NumLRP  : LRP数
%           .AreaInnerRadius  : エリア内側半径
%           .AreaOuterRadius  : エリア外側半径
%           .MinDivisor  : エリア分割数最小分割数
%           .MaxWidth : エリア分割数最大幅
%       LogManageCondi ログ管理条件構造体
%           .StorageDays : ログ保存日数
%       TableNumber  : テーブル番号(A=1,B=2,C=3,D=4)
%
%     Output args:
%       Err : エラーコード(正常時:0を返す)
%       Warn : ワーニングコード(正常時:0を返す)
%       Middata : 計算中間データ(Simulator用出力)
%

    Err = 0; 
    Warn = 0;
    Middata = [];
    
    % 入力引数エラーチェック
    [ Err ] = KeyInErrorCheck_InitializeData( CalcCondi, LogManageCondi, TableNumber );
    if Err ~= 0, return, end
    
    StorageDays = LogManageCondi.StorageDays;
    DataReset = LogManageCondi.DataReset;
    
    % ワークフォルダ名の取得
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    % Oldデータ保存フォルダ名の取得
    [ Err, BufFolder ] = GetOldDataFolder(TableNumber );
    if Err ~= 0, return, end
  
    % StoreData関数用バッファファイル名の取得
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );
    
    % FeedbackPressure関数用バッファファイル名の取得
    [ FileName_FP ] = GetTempFileName_FP( TableNumber );
    
    % StoreData関数用ウェハファイル名ヘッダの取得
    [ HeaderName_SD ] = GetWaferDataHeaderSD( TableNumber );
    
    % FeedbackPressure関数用ウェハファイル名ヘッダの取得
    [ HeaderName_FP ] = GetWaferDataHeaderFP( TableNumber );
    
    % トレンドデータファイル名の取得
    [ TrendDataFileName ] = GetTrendDataFileName( TableNumber );
    
    % イベントログファイル名の取得
    [ EventLogFileName ] = GetEventLogFileName( TableNumber );
    
    [ FileName_GD ] = GetGatingDataFileName( TableNumber );

    [tempErr, tempWarn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    
    % パッドカウント値の取得
    [ tempErr, tempWarn, PadCount ] = GetPadCount(TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 20;
        return;
    end
    
    % パッド情報更新
    PadInfo = struct( ...
        'ValidFlg', 1, ...
        'PadCount', PadCount, ...
        'PadUsedTime', LogManageCondi.PadUsedTime, ...
        'WaferCount', LogManageCondi.WaferCount, ...
        'EndTime', LogManageCondi.PadEndTime);
    [tempErr, tempWarn] = AddPadInfo(PadInfo, TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 22;
        return;
    end
    
    % 通算パッド情報の取得
    [ tempErr, tempWarn, TotalPadInfo ] = GetTotalPadInfo(TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 23;
        return;
    end
    Middata.TotalPadInfo = TotalPadInfo;
    
    % パッドカウント更新
    PadCount = PadCount+1;
    [ tempErr, tempWarn ] = SetPadCount(PadCount, TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 21;
        return;
    end
    
    % Data Reset判定
    if ~DataReset ...
            && exist([WorkFolder FileName_SD], 'file')~=0 ...
            && exist([WorkFolder FileName_FP], 'file')~=0
        return
    end
    
    % Oldデータ保存用フォルダの作成
    if exist(BufFolder, 'dir') == 0
        status = mkdir(BufFolder);
        if status ~= 1
            Err = 14;
            return;
        end
    end
    
    % 前パッドデータを保存フォルダに移動
    [Err] = ArchiveStoredData(WorkFolder, BufFolder, FileName_SD, FileName_FP, HeaderName_SD, HeaderName_FP, TrendDataFileName, EventLogFileName, GroupInfoFileName, FileName_GD);
    if Err ~= 0, return, end
    
    % 保存フォルダ内の保存日数以前のデータを削除
    [Err] =  DeleteStoredData(BufFolder, StorageDays);
    if Err ~= 0, return, end
    
    % 初期化用データの設定
    CreatedTime = clock;
    UpdatedTime = CreatedTime;
    NumStoredData = 0;
    BufSize = 0;
    ValidFlg = [];
    ResultFlg = [];
    GroupName = {};
    WaferID = {};
    PadUsedTime = [];
    TotalPadUsedTime = [];
%     StdPressure = {};
%     KFactor = {};
    StartTime = {};
    WaferCount = [];
    TotalWaferCount = [];
    PadCount = [];
%     IniAreaThick = {};
%     DOERadii = {};
%     IniDOEThick = {};
%     IniRawThick = {};
%     SubtractThick = {};
%     ModelInfo = {};
%     PreThickData = {};
%     MidData = {};
    
    Pre_ThickUnit = [];
    Pre_Mean = [];
    Pre_Range = [];
    Pre_Sigma = [];
    Post_ThickUnit = [];
    Post_Mean = [];
    Post_Range = [];
    Post_Sigma = [];
    Rem_ThickUnit = [];
    Rem_Mean = [];
    Rem_Range = [];
    Rem_Sigma = [];
    PoliTime = [];
    ABP = [];
    GRP = [];
    LRP = [];
    ConstraintCheck = [];
    Trend_CtrlJobID = {}; 
    Trend_ProcessJobID = {};
    Trend_SubstrateID = {};
    Trend_LotID = {};
    Trend_StartTime = {}; 
    Trend_EndingTime = {};

    % StoreData関数用バッファファイルの作成
    save([WorkFolder FileName_SD], 'CreatedTime', 'UpdatedTime', 'CalcCondi', 'NumStoredData', 'BufSize', ...
        'ValidFlg', 'ResultFlg', 'GroupName', 'WaferID', ...
        'PadUsedTime', ...
        'StartTime', 'WaferCount', 'PadCount', ...
        'TotalPadUsedTime', 'TotalWaferCount', ...
        'LogLevel', 'LogManageCondi');
   
    % FeedbackPressure関数用バッファファイルの作成
%     save([WorkFolder FileName_FP], 'CreatedTime', 'NumStoredData', 'BufSize', ...
%         'WaferID', 'IniRawThick', 'SubtractThick', 'ModelInfo', 'PreThickData', 'MidData');
    save([WorkFolder FileName_FP], 'CreatedTime', 'UpdatedTime', 'NumStoredData', 'BufSize', 'WaferID');
    
    TrendData = GetDefaultTrendData();
    
    % 結果フィールドの更新
    TrendData.CreatedTime = CreatedTime;
    TrendData.UpdatedTime = UpdatedTime;
    TrendData.NumStoredData = NumStoredData;
    TrendData.BufSize = BufSize;
    TrendData.WaferID = WaferID;
    
    save([WorkFolder TrendDataFileName], '-struct', 'TrendData');
    
    % GroupDataの変換
    [tempErr, tempWarn, ExistFlag] = ExistGroupInfoFile(TableNumber);
    if tempErr == 0 && tempWarn == 0 && ExistFlag == 0
        [ tempErr, tempWarn ] = CreateGroupInfoFile(TableNumber);
    end
    if tempErr || tempWarn
        Err = 25;
        return
    end
    
    % 一体型GroupInfoを分割形式に自動変換
    % GroupInfoファイルが一体型形式（構造体配列）の場合、新形式に変換
    [tempErr, tempWarn, GroupInfo] = GetGroupInfo(TableNumber, [], 'GroupName');
    if tempErr == 0 && tempWarn == 0
        % GroupInfoが構造体配列（一体型）かチェック
        if isstruct(GroupInfo) && numel(GroupInfo) > 0
            % 一体型形式を検出 → 自動変換
            [tempErr, tempWarn] = ConvertGroupInfoToDetail(TableNumber);
            if tempErr ~= 0 || tempWarn ~= 0
                % 変換失敗してもエラーにはせず、警告のみ
                Warn = 28;
            end
        end
    end
    
    %[tempErr, tempWarn] = ConvertGroupInfoFile(TableNumber);
    [tempErr, tempWarn] = ConvertGroupInfoFile2(TableNumber);
    if tempErr || tempWarn
        Err = 26;
        return
    end
    
    [ tempErr, tempWarn ] = ClearLatestRecipe(TableNumber);
    if tempErr || tempWarn
        Err = 27;
        return
    end
end

% 前パッドデータを保存フォルダに移動する
function [Err] = ArchiveStoredData(WorkFolder, BufFolder, FileName_SD, FileName_FP, HeaderName_SD, HeaderName_FP, TrendDataFileName, EventLogFileName, GroupInfoFileName, FileName_GD)
    Err = 0;
    
    Clock = clock;
    Year = int2str(Clock(1));
    Mon = int2str(Clock(2));    if numel(Mon)==1, Mon = ['0' Mon]; end
    Day = int2str(Clock(3));    if numel(Day)==1, Day = ['0' Day]; end
    Hr = int2str(Clock(4));    if numel(Hr)==1, Hr = ['0' Hr]; end
    Min = int2str(Clock(5));    if numel(Min)==1, Min = ['0' Min]; end
    Sec = int2str(Clock(6));    if numel(Sec)==1, Sec = ['0' Sec]; end
    
    BufFolder = [BufFolder Year Mon Day Hr Min Sec '\'];
    
    % 保存フォルダの作成
    if exist(BufFolder, 'dir') == 0
        status = mkdir(BufFolder);
        if status ~= 1
            Err = 15;
            return;
        end
    end
    
    % StoreData関数用バッファファイルの移動
    if exist([WorkFolder FileName_SD], 'file') ~= 0
        status = movefile([WorkFolder FileName_SD], BufFolder);
        if status ~= 1
            Err = 16;
            return;
        end
    end
    
    % FeedbackPressure関数用バッファファイルの移動
    if exist([WorkFolder FileName_FP], 'file') ~= 0
        status = movefile([WorkFolder FileName_FP], BufFolder);
        if status ~= 1
            Err = 17;
            return;
        end
    end
    
    % TrendData用バッファファイルの移動
    if exist([WorkFolder TrendDataFileName], 'file') ~= 0
        status = movefile([WorkFolder TrendDataFileName], BufFolder);
        if status ~= 1
            Err = 19;
            return;
        end
    end
    
    RawDataList = dir(WorkFolder);
    NumRawData = numel(RawDataList);
    
    for i_file = 1:NumRawData
        index_SD = strfind(RawDataList(i_file).name, HeaderName_SD);
        index_FP = strfind(RawDataList(i_file).name, HeaderName_FP);
        if (~isempty(index_SD) && index_SD==1) || (~isempty(index_FP) && index_FP==1)
            status = movefile([WorkFolder RawDataList(i_file).name], BufFolder);
            if status ~= 1
                Err = 18;
                return;
            end
        end
    end
    
    % イベントログファイルの移動
    if exist([WorkFolder EventLogFileName], 'file') ~= 0
        status = movefile([WorkFolder EventLogFileName], BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
    % GroupInfoファイルのコピー
    if exist(GroupInfoFileName, 'file') ~= 0
        status = copyfile(GroupInfoFileName, BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
    
    %%%PadlifeModel 暫定対策
    TableNumber = str2num(BufFolder(end-1));
    
    % GroupInfoDetail Copy
    GroupInfoDetailCopy(WorkFolder, BufFolder, TableNumber);
    %%%PadlifeModel 暫定対策
    
    % GatingDataファイルの移動
    if exist([WorkFolder FileName_GD], 'file') ~= 0
        status = movefile([WorkFolder FileName_GD], BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
end

% 保存フォルダ内の保存日数以前のデータを削除
function [Err] = DeleteStoredData(BufFolder, StorageDays)
    Err = 0;
    
    Clock = clock;
    
    RawDataList = dir(BufFolder);
    NumData = numel(RawDataList);

    for i_data = 1:NumData
        foldername = RawDataList(i_data).name;
        if isdir([BufFolder foldername]) == 1 && numel(foldername) >= 14
            Year = str2double(foldername(1:4));
            Mon = str2double(foldername(5:6));
            Day = str2double(foldername(7:8));
            Hr = str2double(foldername(9:10));
            Min = str2double(foldername(11:12));
            Sec = str2double(foldername(13:end));
            LogDate = [Year Mon Day Hr Min Sec];
            if any(isnan(LogDate(:))) ~= 1
                if etime(Clock, LogDate) > StorageDays*60*60*24
                    status = rmdir([BufFolder foldername], 's');
                    if status ~= 1
                        Err = 24;
                        return;
                    end
                end
            end
        end
    end
    
end
%%%PadlifeModel 暫定対策
function GroupInfoDetailCopy(WorkFolder, BufFolder, TableNumber)
    try
        if exist([WorkFolder 'GroupInfoDetail'], 'dir') == 0
            return
        end
        
        GroupInfoFileName = [WorkFolder 'GroupInfo' num2str(TableNumber) '.mat'];
        if exist(GroupInfoFileName, 'file') == 0
            return
        end
        data = load(GroupInfoFileName);
        if ~isfield(data, 'GroupInfo')
            return
        end
        GroupInfoFieldName = fieldnames(data.GroupInfo);
        NumGroupInfoField = numel(GroupInfoFieldName);
        if NumGroupInfoField>0
            for i_field = 1:NumGroupInfoField
                srcFolderPath = [WorkFolder GetGroupInfoDetailFolder(GroupInfoFieldName{i_field},TableNumber)];
                dstFolderPath = [BufFolder GetGroupInfoDetailFolder(GroupInfoFieldName{i_field},TableNumber)];
                if ~exist(srcFolderPath, 'dir')
                    continue;
                end
                if ~exist(dstFolderPath, 'dir')
                    mkdir(dstFolderPath);
                end
                copyfile(srcFolderPath, dstFolderPath);
            end
        end
    catch ME
        return
    end
end
%%%PadlifeModel 暫定対策