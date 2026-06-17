function [ Err, Warn, GroupInfo ] = GetGroupInfo( TableNumber, FieldName, GroupName )
%   GETGROUPINFO GroupInfo データを取得する
%   新形式（分割ファイル）と旧形式（一体型）の両方をサポート
%
%   使用法:
%       [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber)
%           - 全グループの全フィールドを取得
%       [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber, FieldName)
%           - 全グループの特定フィールドを取得（セル配列）
%       [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber, FieldName, GroupName)
%           - 特定グループの特定フィールドを取得

    Err = 0;
    Warn = 0;
    GroupInfo = [];
    
    % 3引数の場合: 特定グループの特定フィールドを取得
    if exist('GroupName', 'var') == 1
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0, return, end
    
        [Err, Warn, tempFieldValue] = GetGroupInfo(TableNumber, FieldName);
        if Err ~= 0 || Warn ~= 0, return, end
    
        Index = find(strcmp(GroupName, GroupNameList), 1);
    
        if isempty(Index) == 1
            Warn = 1;
            return
        end
        GroupInfo = tempFieldValue{Index};
        return
    end
    
    % GroupInfoファイルのパスを取得
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end

    % ファイルが存在しない場合は作成
    if exist(GroupInfoFileName, 'file') == 0
        [ Err, Warn ] = CreateGroupInfoFile( TableNumber);
        if Err ~= 0 || Warn ~= 0
            Err = 51;
            return
        end
    end

    % GroupInfoファイルをロード
    tempdata = load(GroupInfoFileName);
    if isfield(tempdata, 'GroupInfo') ~= 1
        Err = 52;
        return
    end

    tempGroupInfo = tempdata.GroupInfo;
    NumGroupInfo = numel(tempGroupInfo);
    
    % 新形式か旧形式かを判別
    % 新形式の場合、GroupInfoはGroupName配列のみ、または構造体配列だがフィールドが少ない
    isNewFormat = false;
    if NumGroupInfo > 0
        % GroupInfoが文字列セル配列の場合は新形式
        if iscell(tempGroupInfo) && ischar(tempGroupInfo{1})
            isNewFormat = true;
        % 構造体配列で、GroupName以外のフィールドが空または存在しない場合は新形式
        elseif isstruct(tempGroupInfo)
            % 最初の非空グループをチェック
            for i = 1:NumGroupInfo
                if ~isempty(tempGroupInfo(i).GroupName)
                    % GroupName以外のフィールドをチェック
                    fields = fieldnames(tempGroupInfo(i));
                    nonEmptyCount = 0;
                    for j = 1:numel(fields)
                        if ~strcmp(fields{j}, 'GroupName') && ~isempty(tempGroupInfo(i).(fields{j}))
                            nonEmptyCount = nonEmptyCount + 1;
                        end
                    end
                    % GroupName以外のフィールドがほぼ空の場合は新形式
                    if nonEmptyCount == 0
                        isNewFormat = true;
                    end
                    break;
                end
            end
        end
    end
    
    % 旧形式（一体型）の場合は従来のロジック
    if ~isNewFormat
        if exist('FieldName', 'var') == 1
            if isfield(tempGroupInfo, FieldName) == 1
                GroupInfo = cell(NumGroupInfo, 1);
                for i_data = 1:NumGroupInfo
                    GroupInfo{i_data} = tempGroupInfo(i_data).(FieldName);
                end
            else
                Err = 53;
                return
            end
        else
            GroupInfo = tempGroupInfo;
        end
        return
    end
    
    % 新形式（分割ファイル）の場合
    % GroupName一覧を抽出
    if iscell(tempGroupInfo)
        GroupNameList = tempGroupInfo;
    else
        GroupNameList = cell(NumGroupInfo, 1);
        for i = 1:NumGroupInfo
            GroupNameList{i} = tempGroupInfo(i).GroupName;
        end
    end
    
    % GroupNameのみ取得の場合（高速パス）
    if exist('FieldName', 'var') == 1 && strcmp(FieldName, 'GroupName')
        GroupInfo = GroupNameList;
        return
    end
    
    % 特定フィールドまたは全フィールドを取得（個別ファイルから読み込み）
    if exist('FieldName', 'var') == 1
        % 特定フィールドのみ取得
        GroupInfo = cell(NumGroupInfo, 1);
        for i_data = 1:NumGroupInfo
            groupName = GroupNameList{i_data};
            if isempty(groupName)
                GroupInfo{i_data} = [];
                continue;
            end
            
            % 個別ファイルから指定フィールドをロード
            [err, warn, detail] = LoadGroupDetail(groupName, TableNumber, FieldName);
            if err == 0 && warn == 0 && isfield(detail, FieldName)
                GroupInfo{i_data} = detail.(FieldName);
            else
                GroupInfo{i_data} = [];
            end
        end
    else
        % 全フィールドを取得（構造体配列として返す）
        [DefaultGroupInfo] = GetDefaultGroupInfo();
        GroupInfo = repmat(DefaultGroupInfo, NumGroupInfo, 1);
        
        for i_data = 1:NumGroupInfo
            groupName = GroupNameList{i_data};
            GroupInfo(i_data).GroupName = groupName;
            
            if isempty(groupName)
                continue;
            end
            
            % 個別ファイルから全フィールドをロード
            [err, warn, detail] = LoadGroupDetail(groupName, TableNumber);
            if err == 0 && warn == 0
                % GroupName以外のフィールドをコピー
                fields = fieldnames(detail);
                for j = 1:numel(fields)
                    if ~strcmp(fields{j}, 'GroupName')
                        GroupInfo(i_data).(fields{j}) = detail.(fields{j});
                    end
                end
            end
        end
    end
    
end

