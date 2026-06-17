function [fieldExists] = CheckGroupInfoFieldName(GroupInfoColumnName,CheckFieldName,TableNumber)
	%%%
	%TableNumber is Numeric
	%Check the GroupInfoDetail is coverted or not
    %fieldExists = 
    %               -2:cannot open GroupInfo File
    %               -1:Not exist GroupInfo Column Name
    %               0:Not exist Field Name
    %               1:all data empty
    %               2:any Exist Field Name
    %               3:all Exist Field Name
    %
    %   新形式（分割ファイル）と旧形式（一体型）の両方をサポート
    %   MATLAB 2007b-2020b互換
	%%%
    % Initial that the field Name is not exist at all.
    fieldExists = 0;
    % Load GroupInfo File
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err~=0 || Warn~=0 || exist(GroupInfoFileName, 'file')==0
        fieldExists = -2;
        return 
    end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        fieldExists = -2;
        return
    end
    
    % 新形式か旧形式かを判別
    isNewFormat = false;
    if iscell(data.GroupInfo) && ~isempty(data.GroupInfo)
        % cell配列の場合は新形式
        isNewFormat = true;
    elseif isstruct(data.GroupInfo) && numel(data.GroupInfo) > 0
        % 構造体配列でGroupName以外が空の場合は新形式
        if ~isempty(data.GroupInfo(1).GroupName)
            fields = fieldnames(data.GroupInfo(1));
            nonEmptyCount = 0;
            for j = 1:numel(fields)
                fieldName = fields{j};
                if ~strcmp(fieldName, 'GroupName') && ~isempty(data.GroupInfo(1).(fieldName))
                    nonEmptyCount = nonEmptyCount + 1;
                end
            end
            if nonEmptyCount == 0
                isNewFormat = true;
            end
        end
    end
    
    if isNewFormat
        % 新形式（分割ファイル）の処理
        % GroupName一覧を取得
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0
            fieldExists = -2;
            return
        end
        
        % 個別ファイルをチェック
        emptyCount = 0;
        existCount = 0;
        totalCount = 0;
        
        for i = 1:numel(GroupNameList)
            groupName = GroupNameList{i};
            if isempty(groupName)
                continue;
            end
            
            totalCount = totalCount + 1;
            
            % 個別ファイルが存在するかチェック
            [errExist, warnExist, existFlag] = ExistGroupDetail(groupName, TableNumber);
            if errExist ~= 0 || warnExist ~= 0 || existFlag == 0
                continue;
            end
            
            % 個別ファイルから全データを取得
            [errLoad, warnLoad, GroupDetail] = LoadGroupDetail(groupName, TableNumber);
            if errLoad ~= 0 || warnLoad ~= 0
                continue;
            end
            
            % GroupInfoColumnNameフィールドをチェック
            if ~isfield(GroupDetail, GroupInfoColumnName)
                % フィールドが存在しない
                continue;
            end
            
            columnData = GroupDetail.(GroupInfoColumnName);
            
            % 空の場合
            if isempty(columnData)
                emptyCount = emptyCount + 1;
            % 構造体の場合、CheckFieldNameをチェック
            elseif isstruct(columnData) && isfield(columnData, CheckFieldName)
                existCount = existCount + 1;
            end
        end
        
        % 結果の判定
        if totalCount == 0
            fieldExists = -1;  % データが無い
        elseif emptyCount == totalCount
            fieldExists = 1;  % 全て空
        elseif existCount > 0 && existCount < totalCount
            fieldExists = 2;  % 一部に存在
        elseif existCount == totalCount
            fieldExists = 3;  % 全てに存在
        else
            fieldExists = 0;  % FieldNameが存在しない
        end
    else
        % 旧形式（一体型）の処理
        if ~isfield(data.GroupInfo(1), GroupInfoColumnName)
            fieldExists = -1;
            return
        end
        dataGroupInfo = data.GroupInfo;
        % check all data is empty that is default blank
        if all(arrayfun(@(x) isempty(x.(GroupInfoColumnName)), dataGroupInfo))
            fieldExists = 1;
        end
        % check any data has field
        if any(arrayfun(@(x) isstruct(x.(GroupInfoColumnName)) && isfield(x.(GroupInfoColumnName), CheckFieldName), dataGroupInfo))
            fieldExists = 2;
        end
        % check all data has field
        if all(arrayfun(@(x) isstruct(x.(GroupInfoColumnName)) && isfield(x.(GroupInfoColumnName), CheckFieldName), dataGroupInfo))
            fieldExists = 3;
        end
    end
end
