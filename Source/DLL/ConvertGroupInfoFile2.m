function [Err, Warn, ConvertedFlg] = ConvertGroupInfoFile2(TableNumber, ConfirmationFlag)
%CONVERTGROUPINFOFILE2 ファイル形式判定と正規化を実施する
%
%   GroupInfo.mat の形式をチェックし、以下の処理を実行：
%   - 新形式（分割型）：各detail ファイルのデフォルト値マージ
%   - 旧形式（一体型）：新形式に変換（index ファイル化 + フィールド保持）
%
%   [入力引数]
%       TableNumber      : テーブル番号（1-4）
%       ConfirmationFlag : 確認ダイアログ表示フラグ（1=表示、0/省略=非表示）
%
%   [出力引数]
%       Err              : エラーコード（0=成功）
%       Warn             : 警告コード（0=正常）
%       ConvertedFlg     : 変換実行フラグ（true=実行、false=キャンセル）
%
%   [重要な動作]
%       - CreatedTime/UpdatedTime は旧形式から完全に保持
%       - バックアップファイルを _BU<timestamp>.mat で作成
%       - データ変更がなければバックアップを削除

    strDate = datestr(now,'yyyymmddHHMMSSFFF');
    ConvertedFlg = true;
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err~=0 || Warn~=0 || exist(GroupInfoFileName, 'file')==0
        return 
    end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        Err = 1;
        return
    end
    
    % ===== ファイル形式判定 =====
    % 新形式（分割型）：GroupInfo は GroupName フィールドのみを持つ index 構造
    % 旧形式（一体型）：GroupInfo は全フィールドを含む monolithic 構造
    if isstruct(data.GroupInfo) && numel(data.GroupInfo) > 0
        fields = fieldnames(data.GroupInfo(1));
        % フィールドが1つ（GroupNameのみ）であれば新形式
        isNewFormat = (numel(fields) == 1 && strcmp(fields{1}, 'GroupName'));
    else
        isNewFormat = false;
    end
    
    if isNewFormat
        % ===== 新形式パス：detail ファイルのメンテナンス =====
        % 既に分割形式の場合、各個別ファイルに対して
        % デフォルト値とのマージを実施して構造を最新化
        ConvertedFlg = ConvertGroupInfoFile2_NewFormat(TableNumber, ConfirmationFlag);
        return
    end
    
    % 以下は旧形式（一体型）の処理
    [ DefaultGroupInfo ] = GetDefaultGroupInfo( );
    GroupInfoFieldName = fieldnames(DefaultGroupInfo);
    NumGroupInfoField = numel(GroupInfoFieldName);
    
%     if all(isfield(data.GroupInfo, GroupInfoFieldName))
%         %%%PadlifeModel 膨大対策
%         if CheckGroupInfoFieldName('PadLifeModel','PadLifeModelPath',TableNumber)>0
%            return 
%         end
%         %%%PadlifeModel 膨大対策
%     end
    
    % ===== ユーザー確認ダイアログ =====
    if nargin >= 2 && ConfirmationFlag == 1
        % ConfirmationFlag=1 の場合のみダイアログ表示（時間がかかる処理のため確認）
        msg = sprintf(['Table %s: Check Group Information File?\n' ...
                   '\n' ...
                   '* This may take a while.\n' ...
                   '* Please make sure AirbagPressureAPC is not running.'], ...
                   TableNo2Str(TableNumber));
        selection = questdlg(msg, 'Confirmation', 'Yes', 'No', 'Yes');
        if strcmp(selection, 'No')
            % ユーザーが "No" を選択した場合は処理中止
            ConvertedFlg = false;
            return
        end
    end
    
    % ===== バックアップ作成と新形式ファイル初期化 =====
    % 元のファイルをバックアップ（タイムスタンプ付き）
    movefile(GroupInfoFileName, [GroupInfoFileName(1:end-4) '_BU' strDate '.mat']); 
    
    % 新形式の index ファイルを作成（空の状態）
    [ Err, Warn ] = CreateGroupInfoFile( TableNumber, numel(data.GroupInfo));
    if Err~=0 || Warn~=0
        return
    end
    
    % 新形式ファイルから GroupInfo を読み込み（以降にフィールドを詰める）
    blankdata = load(GroupInfoFileName,'GroupInfo');
    % デフォルト値を取得（AlarmCondi/GatingCondi のマージに使用）
    DefaultAlarmCondi = GetDefaultAlarmCondi();
    DefaultGatingCondi = GetDefaultGatingCondi();
    
    % ===== 進捗表示用ウェイトバー作成 =====
    h = waitbar(0, 'Start Processing');
    set(h, 'WindowStyle', 'modal','Name', ['Table ' TableNo2Str(TableNumber) ' Progress']);
    
    % ===== グループループ：各グループのフィールドをコピー/マージ =====
    for iGroup = numel(data.GroupInfo):-1:1
        % Skip if GroupName is empty
        if isempty(data.GroupInfo(iGroup).GroupName)
            continue;
        end
        
        % Check handle is valid
        if ~ishandle(h)
            break;
        end
        % Update waitbar
        waitbar(0.8*(1-iGroup/ numel(data.GroupInfo)), h, sprintf('Processing... %d groups left', iGroup));
        drawnow;


        % フィールド処理ループ
        for i_field = 1:NumGroupInfoField
            fieldName = GroupInfoFieldName{i_field};
            % 旧形式に該当フィールドが存在しなければスキップ
            if ~isfield(data.GroupInfo(iGroup), fieldName)
                continue;
            end
            try
                % ===== PadLifeModel の処理：構造体 → 外部ファイル化 =====
                % 旧形式で PadLifeModel が monolithic に含まれていた場合、
                % 外部ファイルに移動して、path 参照に変換
                if strcmp(fieldName, 'PadLifeModel')
                    if isstruct(data.GroupInfo(iGroup).PadLifeModel)&&...
                        ~isfield(data.GroupInfo(iGroup).PadLifeModel,'PadLifeModelPath')
                        % ========== NOTE: WorkFolder は未定義 ==========
                        % TODO: GetWorkFolder() で取得が必要
                        % 現在は呼び出し元で global に設定されていると仮定
                        PadLifeModelFolder=[WorkFolder GetGroupInfoDetailFolder('PadLifeModel',TableNumber)];
                        if ~exist(PadLifeModelFolder,'dir')
                            mkdir(PadLifeModelFolder);
                        end
                        tempGroupName=data.GroupInfo(iGroup).GroupName;
                        tempPadLifeModel = data.GroupInfo(iGroup).PadLifeModel;
                        tempPadLifeModel.PadLifeModelPath = [PadLifeModelFolder tempGroupName '.mat'];
                        save(tempPadLifeModel.PadLifeModelPath,'-struct','tempPadLifeModel');
                        data.GroupInfo(iGroup).PadLifeModel = struct('PadLifeModelPath', tempPadLifeModel.PadLifeModelPath);
                    end
                end
                        
                % ===== フィールド値のコピー/マージ =====
                if strcmp(fieldName, 'AlarmCondi')
                    % AlarmCondi：新デフォルト値とマージ（古い構造に新フィールドを追加）
                    blankdata.GroupInfo(iGroup).(fieldName) = MergeCondi(data.GroupInfo(iGroup).(fieldName), DefaultAlarmCondi);
                elseif strcmp(fieldName, 'GatingCondi')
                    % GatingCondi：新デフォルト値とマージ（古い構造に新フィールドを追加）
                    blankdata.GroupInfo(iGroup).(fieldName) = MergeCondi(data.GroupInfo(iGroup).(fieldName), DefaultGatingCondi);
                else
                    % その他フィールド：旧形式から直接コピー
                    blankdata.GroupInfo(iGroup).(fieldName) = data.GroupInfo(iGroup).(fieldName);
                end
            catch
                % エラー時はこのフィールドをスキップして続行
                continue;
            end
        end
    end
    
    
    % ===== CreatedTime/UpdatedTime の保持 =====
    % 旧形式から新形式へ変換する際、timestamp は完全に保持
    GroupInfo = blankdata.GroupInfo;
    CreatedTime = data.CreatedTime;
    UpdatedTime = data.UpdatedTime;
    
    % 新形式ファイルに保存
    waitbar(0.9, h, 'Data Saving');
    drawnow;
    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime','GroupInfo', '-append');

    % ===== バックアップの後処理 =====
    waitbar(0.95, h, 'Data Checking');
    drawnow;
    if isequal(GroupInfo, data.GroupInfo)
        % データが変わらなかった場合のみバックアップ削除
        delete([GroupInfoFileName(1:end-4) '_BU' strDate '.mat']);
    else
        % データが変わった場合（AlarmCondi/GatingCondi マージなど）は
        % バックアップを保持（restore 用）
    end
    
    % ウェイトバー終了
    if ishandle(h)
        delete(h);
    end
end

% ========================================================================
function [TableStr] = TableNo2Str(TableNo)
%TABLENO2STR テーブル番号を文字列に変換
%   テーブル番号 1-4 を対応する 'A'-'D' に変換
    switch TableNo
        case 1
            TableStr = 'A';
        case 2
            TableStr = 'B';
        case 3
            TableStr = 'C';
        case 4
            TableStr = 'D';    
    end
end


% ========================================================================
function outStruct = MergeCondi(srcStruct, defaultStruct)
%MERGECOND 古い条件構造体と新しいデフォルト値をマージ
%
%   旧形式のグループ情報に新しいフィールドが追加された場合、
%   既存の値は保持しながら、デフォルト値で新フィールドを埋める。
%
%   入力:
%       srcStruct      - 旧形式の条件構造体（不完全な可能性あり）
%       defaultStruct  - 新形式のデフォルト条件構造体（完全）
%
%   出力:
%       outStruct      - マージ結果（デフォルト + 旧データの上書き）

    if isempty(srcStruct)
        % 旧形式に該当フィールドがなければ、デフォルトのみ返す
        outStruct = [];
        return;
    end

    % ステップ1：デフォルト値で初期化
    outStruct = defaultStruct;

    % ステップ2：旧形式に存在するフィールドで上書き
    % これにより、新フィールドはデフォルト、既存フィールドは旧値を保持
    existFields = fieldnames(srcStruct);
    for i = 1:length(existFields)
        outStruct.(existFields{i}) = srcStruct.(existFields{i});
    end
end


% ========================================================================
function ConvertedFlg = ConvertGroupInfoFile2_NewFormat(TableNumber, ConfirmationFlag)
%CONVERTGROUPINFOFILE2_NEWFORMAT 新形式 detail ファイルのデフォルト値マージ
%
%   既に分割形式（新形式）の GroupInfo に対して、各 detail ファイルを読み込み、
%   新しいデフォルト値（AlarmCondi/GatingCondi）とマージして最新化する。
%   CreatedTime は保持される。
%
%   [入力引数]
%       TableNumber      : テーブル番号（1-4）
%       ConfirmationFlag : 確認ダイアログ表示フラグ（1=表示、0/省略=非表示）
%
%   [出力引数]
%       ConvertedFlg     : 処理実行フラグ（true=実行、false=キャンセル）

    ConvertedFlg = true;
    
    % ===== ユーザー確認ダイアログ =====
    if nargin >= 2 && ConfirmationFlag == 1
        msg = sprintf(['Table %s: Check Group Information Detail Files?\n' ...
                   '\n' ...
                   '* This may take a while.\n' ...
                   '* Please make sure AirbagPressureAPC is not running.'], ...
                   TableNo2Str(TableNumber));
        selection = questdlg(msg, 'Confirmation', 'Yes', 'No', 'Yes');
        if strcmp(selection, 'No')
            ConvertedFlg = false;
            return
        end
    end
    
    % ===== GroupName 一覧を取得 =====
    [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
    if Err ~= 0 || Warn ~= 0
        ConvertedFlg = false;
        return
    end
    
    % GroupNameList が cell 配列であることを確認
    if ~iscell(GroupNameList)
        ConvertedFlg = false;
        return
    end
    
    % ===== デフォルト値を取得 =====
    DefaultAlarmCondi = GetDefaultAlarmCondi();
    DefaultGatingCondi = GetDefaultGatingCondi();
    
    % ===== 進捗表示用ウェイトバー作成 =====
    h = waitbar(0, 'Start Processing');
    set(h, 'WindowStyle', 'modal', 'Name', ['Table ' TableNo2Str(TableNumber) ' Progress']);
    
    % ===== グループループ：各 detail ファイルをマージ処理 =====
    NumGroups = numel(GroupNameList);
    for iGroup = 1:NumGroups
        GroupName = GroupNameList{iGroup};
        
        % ウェイトバー更新
        if ishandle(h)
            waitbar(iGroup / NumGroups, h, sprintf('Processing... %d/%d groups', iGroup, NumGroups));
            drawnow;
        else
            break;
        end
        
        % 個別ファイルが存在するかチェック
        [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TableNumber);
        if Err ~= 0 || Warn ~= 0 || ExistFlag == 0
            continue;  % ファイルが存在しなければスキップ
        end
        
        % 個別ファイルから全データをロード
        [Err, Warn, GroupDetail] = LoadGroupDetail(GroupName, TableNumber);
        if Err ~= 0 || Warn ~= 0
            continue;  % ロード失敗時はスキップ
        end
        
        % ===== デフォルト値とのマージ =====
        UpdatedFlg = false;
        
        % AlarmCondi をマージ
        if isfield(GroupDetail, 'AlarmCondi')
            MergedAlarmCondi = MergeCondi(GroupDetail.AlarmCondi, DefaultAlarmCondi);
            if ~isequal(MergedAlarmCondi, GroupDetail.AlarmCondi)
                GroupDetail.AlarmCondi = MergedAlarmCondi;
                UpdatedFlg = true;  % 変更フラグを ON
            end
        end
        
        % GatingCondi をマージ
        if isfield(GroupDetail, 'GatingCondi')
            MergedGatingCondi = MergeCondi(GroupDetail.GatingCondi, DefaultGatingCondi);
            if ~isequal(MergedGatingCondi, GroupDetail.GatingCondi)
                GroupDetail.GatingCondi = MergedGatingCondi;
                UpdatedFlg = true;  % 変更フラグを ON
            end
        end
        
        % ===== マージ結果を保存（変更があった場合のみ）=====
        if UpdatedFlg
            [ErrExist, WarnExist, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
            if ErrExist == 0 && WarnExist == 0 && exist(GroupDetailFileName, 'file') == 2
                % 既存ファイルから CreatedTime を取得（保持）
                existingData = load(GroupDetailFileName);
                if isfield(existingData, 'CreatedTime')
                    CreatedTime = existingData.CreatedTime;
                else
                    CreatedTime = clock;
                end
            else
                CreatedTime = clock;
            end
            % UpdatedTime は新しく設定（マージ時刻を記録）
            UpdatedTime = clock;
            GroupDetail.GroupName = GroupName;
            [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, GroupDetail, CreatedTime, UpdatedTime);
        end
    end
    
    % ===== ウェイトバー終了 =====
    if ishandle(h)
        delete(h);
    end
end