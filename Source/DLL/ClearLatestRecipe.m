function [ Err, Warn ] = ClearLatestRecipe(TableNumber)
%CLEARLATESTRECIPE 全グループのLatestRecipeフィールドをクリアする
%   新形式（分割ファイル）と旧形式（一体型）の両方をサポート
%   MATLAB 2007b-2020b互換
    Err = 0;
    Warn = 0;
    
    [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0 || ExistFlag == 0, return, end
    
    % GroupInfoファイルをロードして形式判定
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        Err = 54;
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
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0, return, end
        
        % 各グループの個別ファイルのLatestRecipeをクリア
        for i_grp = 1:numel(GroupNameList)
            groupName = GroupNameList{i_grp};
            if isempty(groupName)
                continue;
            end
            
            % 個別ファイルが存在するかチェック
            [errExist, warnExist, existFlag] = ExistGroupDetail(groupName, TableNumber);
            if errExist == 0 && warnExist == 0 && existFlag == 1
                % LatestRecipeフィールドを空に設定
                FieldData = struct();
                FieldData.LatestRecipe = [];
                [errSave, warnSave] = SaveGroupDetail(groupName, TableNumber, FieldData);
                if errSave ~= 0 || warnSave ~= 0
                    % 個別ファイルの保存エラーは警告として記録
                    Warn = 1;
                end
            end
        end
        
        % インデックスファイルのUpdatedTimeを更新
        UpdatedTime = clock;
        save(GroupInfoFileName, '-append', 'UpdatedTime');
    else
        % 旧形式（一体型）の処理
        [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
        if Err ~= 0 || Warn ~= 0, return, end
        
        if any(isfield(GroupInfo(1), {'GroupName', 'LatestRecipe'}) ~= 1)
            Err = 54;
            return
        end
        
        NumGroupInfo = numel(GroupInfo);
        
        for i_grp=1:NumGroupInfo
            if strcmp(GroupInfo(i_grp).GroupName, '')
                break
            end
            GroupInfo(i_grp).LatestRecipe = [];
        end
        
        UpdatedTime = clock;
        save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');
    end

end

