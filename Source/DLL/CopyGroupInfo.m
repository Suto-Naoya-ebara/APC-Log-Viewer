function [ Err, Warn ] = CopyGroupInfo( OriGroupName, DestGroupName, TableNumber )
%   CopyGroupInfo グループデータを別のグループにコピーする
%   新形式（分割ファイル）と旧形式（一体型）の両方をサポート
%   MATLAB 2007b-2020b互換

    Err = 0;
    Warn = 0;
 
    [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ExistFlag == 0
        [ Err, Warn ] = CreateGroupInfoFile( TableNumber );
        if Err ~= 0 || Warn ~= 0, return, end
    end
    
    % GroupInfoファイルをロードして形式判定
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        Err = 55;
        return
    end
    
    % 新形式か旧形式かを判別
    isNewFormat = false;
    if isstruct(data.GroupInfo) && numel(data.GroupInfo) > 0
        fields = fieldnames(data.GroupInfo(1));
        % フィールドが1つ（GroupNameのみ）であれば新形式
        if numel(fields) == 1 && strcmp(fields{1}, 'GroupName')
            isNewFormat = true;
        end
    end
    
    if isNewFormat
        % 新形式（分割ファイル）の処理
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0, return, end
        
        % ソースグループが存在するかチェック
        OriIndex = -1;
        for i = 1:numel(GroupNameList)
            if strcmp(OriGroupName, GroupNameList{i})
                OriIndex = i;
                break;
            end
        end
        
        if OriIndex == -1
            Err = 55;
            return
        end
        
        % ソースグループの個別ファイルから全データを取得
        [Err, Warn, OriGroupData] = LoadGroupDetail(OriGroupName, TableNumber);
        if Err ~= 0 || Warn ~= 0
            Err = 55;
            return
        end
        
        % デスティネーショングループの個別ファイルに保存
        OriGroupData.GroupName = DestGroupName;
        
        [ErrExist, WarnExist, DestDetailFileName] = GetGroupDetailFileName(DestGroupName, TableNumber);
        if ErrExist == 0 && WarnExist == 0 && exist(DestDetailFileName, 'file') == 2
            existingData = load(DestDetailFileName);
            if isfield(existingData, 'CreatedTime')
                CreatedTimeDetail = existingData.CreatedTime;
            else
                CreatedTimeDetail = clock;
            end
        else
            CreatedTimeDetail = clock;
        end
        UpdatedTimeDetail = clock;
        
        [Err, Warn] = SaveGroupDetail(DestGroupName, TableNumber, OriGroupData, CreatedTimeDetail, UpdatedTimeDetail);
        if Err ~= 0 || Warn ~= 0, return, end
        
        % インデックスファイルのGroupNameを更新
        DestIndex = -1;
        for i = 1:numel(GroupNameList)
            if strcmp(DestGroupName, GroupNameList{i})
                DestIndex = i;
                break;
            end
        end
        
        if DestIndex == -1
            % 新規グループの場合、配列の先頭に追加
            GroupNameList = [DestGroupName; GroupNameList(1:end-1)];
        end
        
        % インデックスファイルを更新
        [DefaultGroupInfo] = GetDefaultGroupInfo();
        GroupInfo = repmat(DefaultGroupInfo, numel(GroupNameList), 1);
        for i = 1:numel(GroupNameList)
            GroupInfo(i).GroupName = GroupNameList{i};
        end
        
        UpdatedTime = clock;
        if isfield(data, 'CreatedTime')
            CreatedTime = data.CreatedTime;
            save(GroupInfoFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');
        else
            CreatedTime = UpdatedTime;
            save(GroupInfoFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');
        end
    else
        % 旧形式（一体型）の処理
        [Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
        if Err ~= 0 || Warn ~= 0, return, end
        
        NumGroupInfo = numel(GroupInfo);
        
        [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
        if Err ~= 0 || Warn ~= 0, return, end
        
        OriIndex = find(strcmp(OriGroupName, GroupNameList), 1);
        DestIndex = find(strcmp(DestGroupName, GroupNameList), 1);
        if isempty(OriIndex)
            Err = 55;
            return
        end
            
        tempGroupInfo = GroupInfo(OriIndex);
        tempGroupInfo.GroupName = DestGroupName;
        if isempty(DestIndex)
            GroupInfo = [tempGroupInfo; GroupInfo(1:end-1)];
        else
            if DestIndex == 1
                GroupInfo(1) = tempGroupInfo;
            else
                GroupInfo = [tempGroupInfo; GroupInfo(setdiff(1:NumGroupInfo, DestIndex)) ];
            end
        end
        [ Err, Warn, NewPadLifeModel ] = GetPadLifeModel(OriGroupName,TableNumber);
        SetPadLifeModel(DestGroupName,NewPadLifeModel,TableNumber);
        
        if exist(GroupInfoFileName, 'file') == 0
            save(GroupInfoFileName, 'GroupInfo');
        else
            save(GroupInfoFileName, '-append', 'GroupInfo');
        end
    end

end

