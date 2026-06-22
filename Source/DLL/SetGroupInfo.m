function [ Err, Warn ] = SetGroupInfo( GroupName, FieldName, FieldValue, TableNumber )
%   SetGroupInfo GroupInfo にパラメータ(FieldName)を設定する
%   新形式（分割ファイル）と旧形式（一体型）の両方をサポート

    Err = 0;
    Warn = 0;
 
    % GroupInfoファイルの存在確認
    [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ExistFlag == 0
        [ Err, Warn ] = CreateGroupInfoFile( TableNumber );
        if Err ~= 0 || Warn ~= 0, return, end
    end
    
    % GroupInfoファイルのパスを取得
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    % GroupInfoファイルをロードして形式を判別
    tempdata = load(GroupInfoFileName);
    if isfield(tempdata, 'GroupInfo') ~= 1
        Err = 52;
        return
    end
    
    tempGroupInfo = tempdata.GroupInfo;
    NumGroupInfo = numel(tempGroupInfo);
    
    % 新形式か旧形式かを判別
    isNewFormat = false;
    if NumGroupInfo > 0
        if iscell(tempGroupInfo) && (isempty(tempGroupInfo{1}) || ischar(tempGroupInfo{1}))
            isNewFormat = true;
        elseif isstruct(tempGroupInfo)
            for i = 1:NumGroupInfo
                if ~isempty(tempGroupInfo(i).GroupName)
                    fields = fieldnames(tempGroupInfo(i));
                    nonEmptyCount = 0;
                    for j = 1:numel(fields)
                        if ~strcmp(fields{j}, 'GroupName') && ~isempty(tempGroupInfo(i).(fields{j}))
                            nonEmptyCount = nonEmptyCount + 1;
                        end
                    end
                    if nonEmptyCount == 0
                        isNewFormat = true;
                    end
                    break;
                end
            end
        end
    end
    
    % 新形式（分割ファイル）の場合
    if isNewFormat
        % GroupName一覧を抽出
        if iscell(tempGroupInfo)
            GroupNameList = tempGroupInfo;
        else
            GroupNameList = cell(NumGroupInfo, 1);
            for i = 1:NumGroupInfo
                GroupNameList{i} = tempGroupInfo(i).GroupName;
            end
        end
        
        % 該当グループを検索
        Index = find(strcmp(GroupName, GroupNameList), 1);
        
        if isempty(Index)
            % 新規グループの場合
            % インデックスファイルにGroupNameを追加
            GroupNameList = [GroupName; GroupNameList(1:end-1)];
            
            % 個別ファイルを作成
            [Err, Warn] = CreateGroupDetail(GroupName, TableNumber);
            if Err ~= 0 || Warn ~= 0, return, end
        end
        
        % 個別ファイルにフィールド値を保存
        % 既存のGroupInfo構造体を読み込んで更新
        [ErrLoad, WarnLoad, GroupDetail] = LoadGroupDetail(GroupName, TableNumber);
        if ErrLoad ~= 0 && ErrLoad ~= 1  % Err=1はファイルが存在しない（新規作成）
            Err = ErrLoad;
            Warn = WarnLoad;
            return
        end
        
        % フィールドを更新
        GroupDetail.(FieldName) = FieldValue;
        
        % GroupNameを保持（個別ファイルにも保存）
        if ~isfield(GroupDetail, 'GroupName')
            GroupDetail.GroupName = GroupName;
        end
        
        % タイムスタンプを準備
        % 既存ファイルがあれば既存のCreatedTimeを使用
        [ErrExist, WarnExist, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
        if ErrExist == 0 && exist(GroupDetailFileName, 'file') == 2
            existingData = load(GroupDetailFileName);
            if isfield(existingData, 'CreatedTime')
                CreatedTime = existingData.CreatedTime;
            else
                CreatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
            end
        else
            CreatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
        end
        UpdatedTimeDetail = datestr(now, 'yyyy-mm-dd HH:MM:SS');
        
        % GroupInfo構造体として保存
        [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, GroupDetail, CreatedTime, UpdatedTimeDetail);
        if Err ~= 0 || Warn ~= 0, return, end
        
        % インデックスファイルを更新（GroupName一覧とUpdatedTime）
        UpdatedTime = clock;
        
        % 構造体配列形式でインデックスファイルを保存（互換性のため）
        [DefaultGroupInfo] = GetDefaultGroupInfo();
        GroupInfo = repmat(DefaultGroupInfo, numel(GroupNameList), 1);
        for i = 1:numel(GroupNameList)
            GroupInfo(i).GroupName = GroupNameList{i};
        end
        
        if exist(GroupInfoFileName, 'file') == 0
            CreatedTime = UpdatedTime;
            save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo');
        else
            save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');
        end
        
        return
    end
    
    % 旧形式（一体型）の場合は従来のロジック
    [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if any(isfield(GroupInfo(1), {'GroupName', FieldName}) ~= 1)
        Err = 54;
        return
    end
    
    NumGroupInfo = numel(GroupInfo);
    
    [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
    if Err ~= 0 || Warn ~= 0, return, end
    
    Index = find(strcmp(GroupName, GroupNameList), 1);
    if isempty(Index) == 1
        fields = fieldnames(GroupInfo(1));
        for i_field = 1:numel(fields)
            if strcmp(fields{i_field}, 'GroupName')
                    tempGroupInfo_old.GroupName = GroupName;
            elseif strcmp(fields{i_field}, FieldName)
                    tempGroupInfo_old.(FieldName) = FieldValue;
            else
                    tempGroupInfo_old.(fields{i_field}) = [];
            end
        end
        GroupInfo = [tempGroupInfo_old; GroupInfo(1:end-1)];
    else
        if Index == 1
            GroupInfo(1).(FieldName) = FieldValue;
        else
            tempGroupInfo_old = GroupInfo(Index);
            tempGroupInfo_old.(FieldName) = FieldValue;
            GroupInfo = [tempGroupInfo_old; GroupInfo(setdiff(1:NumGroupInfo, Index)) ];
        end
    end
    
    UpdatedTime = clock;
    if exist(GroupInfoFileName, 'file') == 0
        CreatedTime = UpdatedTime;
        save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo');
    else
        save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');
    end

end

