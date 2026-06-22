function [Err, Warn] = ConvertGroupInfoToDetail(TableNumber)
%   ConvertGroupInfoToDetail 一体型GroupInfoファイルを分割形式に変換する
%   
%   既存の一体型GroupInfo[1-4].matを検出し、インデックスファイル+個別詳細ファイル
%   の新形式に変換する。PadLifeModel外部化と同様のパターンを使用。
%
%   入力:
%       TableNumber - テーブル番号（1-4）
%   出力:
%       Err - エラーコード（0=正常, 1=パラメータエラー, 2=ファイルエラー）
%       Warn - 警告コード（0=正常）
%
%   処理フロー:
%   1. 既存GroupInfo.matをロード
%   2. 一体型形式かチェック（GroupName配列が空でない）
%   3. バックアップファイル作成
%   4. 個別詳細ファイル作成（各グループ）
%   5. インデックスファイル作成（GroupName配列のみ）

    Err = 0;
    Warn = 0;
    
    % 入力チェック
    if nargin < 1
        Err = 1;
        return
    end
    
    % TableNumberの範囲チェック
    if TableNumber < 1 || TableNumber > 4
        Err = 1;
        return
    end
    
    % ワークフォルダとファイル名取得
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    [Err, Warn, GroupInfoFileName] = GetGroupInfoFileName(TableNumber);
    if Err ~= 0, return, end
    
    % ファイル存在確認
    if exist(GroupInfoFileName, 'file') ~= 2
        Err = 2;
        return
    end
    
    try
        % 既存ファイルをロード
        data = load(GroupInfoFileName);
        
        % 既に新形式かチェック
        % 新形式の場合、GroupInfoはGroupNameフィールドのみの構造体配列
        if isstruct(data.GroupInfo) == 1
            fields = fieldnames(data.GroupInfo(1));
            % GroupNameフィールドのみ存在する場合は新形式
            if numel(fields) == 1 && strcmp(fields{1}, 'GroupName')
                % 既に変換済み
                Warn = 1;
                return
            end
        end
        
        % 一体型形式の場合、GroupName配列が構造体配列
        if ~isstruct(data.GroupInfo) || numel(data.GroupInfo) == 0
            % データが無効
            Err = 2;
            return
        end
        
        % バックアップファイル作成
        BackupFileName = [GroupInfoFileName(1:end-4) '_BU' datestr(now, 'yyyymmddHHMMSSFFF') '.mat'];
        copyfile(GroupInfoFileName, BackupFileName);
        
        % 個別ファイル用フォルダ作成
        DetailFolder = [WorkFolder GetGroupInfoDetailFolder('GroupInfo', TableNumber)];
        if ~exist(DetailFolder, 'dir')
            mkdir(DetailFolder);
        end
        
        % GroupName配列を準備（インデックスファイル用）
        GroupNameList = cell(numel(data.GroupInfo), 1);
        ConvertedCount = 0;
        
        % 各グループを個別ファイルに保存
        for iGroup = 1:numel(data.GroupInfo)
            if ~isempty(data.GroupInfo(iGroup).GroupName)
                GroupName = data.GroupInfo(iGroup).GroupName;
                GroupNameList{iGroup} = GroupName;
                
                % 個別ファイルに保存するデータを準備（GroupName以外の全フィールド）
                FieldData = struct();
                fields = fieldnames(data.GroupInfo(iGroup));
                for iField = 1:numel(fields)
                    fieldName = fields{iField};
                    % GroupNameはインデックスファイルに保存するので除外
                    if ~strcmp(fieldName, 'GroupName')
                        FieldData.(fieldName) = data.GroupInfo(iGroup).(fieldName);
                    end
                end
                
                % UpdatedTimeを記録
                FieldData.UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
                if ~isfield(FieldData, 'CreatedTime') || isempty(FieldData.CreatedTime)
                    FieldData.CreatedTime = FieldData.UpdatedTime;
                end
                
                % 個別ファイルに保存
                [ErrSave, WarnSave] = SaveGroupDetail(GroupName, TableNumber, FieldData);
                if ErrSave == 0
                    ConvertedCount = ConvertedCount + 1;
                end
            else
                GroupNameList{iGroup} = '';
            end
        end
        
        % 空のセルを削除
        GroupNameList = GroupNameList(~cellfun(@isempty, GroupNameList));
        
        % インデックスファイル作成（GroupNameフィールドのみの構造体配列）
        % 新形式: 構造体配列でGroupNameのみ保持、他フィールドは個別ファイルに分離
        GroupInfo = repmat(struct('GroupName', ''), numel(GroupNameList), 1);
        for i = 1:numel(GroupNameList)
            GroupInfo(i).GroupName = GroupNameList{i};
        end
        
        CreatedTime = data.CreatedTime;
        UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
        
        % 新形式で保存（構造体配列、GroupNameのみ）
        save(GroupInfoFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');
        
        % 変換ログを記録
        LogFolder = [WorkFolder 'Log\AirbagPressAPC\'];
        if ~exist(LogFolder, 'dir')
            mkdir(LogFolder);
        end
        LogFileName = [LogFolder 'ConvertGroupInfoToDetail_Table' num2str(TableNumber) ...
                      '_' datestr(now, 'yyyymmddHHMMSS') '.txt'];
        fid = fopen(LogFileName, 'w');
        if fid ~= -1
            fprintf(fid, 'GroupInfo Conversion Log\n');
            fprintf(fid, '========================\n');
            fprintf(fid, 'TableNumber: %d\n', TableNumber);
            fprintf(fid, 'Conversion Time: %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
            fprintf(fid, 'Source File: %s\n', GroupInfoFileName);
            fprintf(fid, 'Backup File: %s\n', BackupFileName);
            fprintf(fid, 'Detail Folder: %s\n', DetailFolder);
            fprintf(fid, 'Total Groups: %d\n', numel(data.GroupInfo));
            fprintf(fid, 'Converted Groups: %d\n', ConvertedCount);
            fprintf(fid, '========================\n');
            fclose(fid);
        end
        
    catch
        % エラーハンドリング（MATLAB 2007b互換）
        ErrMsg = lasterr;
        Err = 2;
        
        % エラーログを保存
        LogFolder = [WorkFolder 'Log\AirbagPressAPC\'];
        if ~exist(LogFolder, 'dir')
            mkdir(LogFolder);
        end
        ErrorLogFile = [LogFolder 'ConvertGroupInfoError_' datestr(now, 'yyyymmddHHMMSSFFF') '.mat'];
        save(ErrorLogFile, 'ErrMsg', 'TableNumber');
    end
    
end
