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
tempGroupInfo = data.GroupInfo;
NumGroupInfo = numel(tempGroupInfo);

isNewFormat = false;
if NumGroupInfo > 0
    if isstruct(tempGroupInfo)
        fields = fieldnames(tempGroupInfo(1));
        % フィールドが1つ（GroupNameのみ）であれば新形式
        if numel(fields) == 1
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
        %             if errExist == 0 && warnExist == 0 && existFlag == 1
        %                 % LatestRecipeフィールドを空に設定
        %                 FieldData = struct();
        %                 FieldData.LatestRecipe = [];
        %                 [errSave, warnSave] = SaveGroupDetail(groupName, TableNumber, FieldData);
        %                 if errSave ~= 0 || warnSave ~= 0
        %                     % 個別ファイルの保存エラーは警告として記録
        %                     Warn = 1;
        %                 end
        % 1. 現在の個別ファイルの全データをロードする
        [loadErr, loadWarn, GroupDetail] = LoadGroupDetail(groupName, TableNumber);
        
        if loadErr == 0
            % 2. LatestRecipeフィールドのみを空にする
            GroupDetail.LatestRecipe = [];
            
            % 3. タイムスタンプを用意する
            if isfield(GroupDetail, 'CreatedTime')
                CreatedTime = GroupDetail.CreatedTime;
            else
                CreatedTime = clock;
            end
            UpdatedTime = clock;
            
            % 4. 仕様通り5つの引数でSaveGroupDetailを呼び出して保存する
            [saveErr, saveWarn] = SaveGroupDetail(groupName, TableNumber, GroupDetail, CreatedTime, UpdatedTime);
            
            % エラーハンドリング（必要に応じて警告を記録）
            if saveErr ~= 0
                Warn = 1;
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
end
    
