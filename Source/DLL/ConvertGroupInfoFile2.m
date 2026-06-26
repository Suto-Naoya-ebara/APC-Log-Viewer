function [Err, Warn, ConvertedFlg] = ConvertGroupInfoFile2(TableNumber, ConfirmationFlag)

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
    
    % 分割形式（新形式）をチェック
    if isstruct(data.GroupInfo) && numel(data.GroupInfo) > 0
        fields = fieldnames(data.GroupInfo(1));
        % フィールドが1つ（GroupNameのみ）であれば新形式
        isNewFormat = (numel(fields) == 1 && strcmp(fields{1}, 'GroupName'));
    else
        isNewFormat = false;
    end
    
    if isNewFormat
        % 新形式（分割形式）の場合
        % 各個別ファイルに対してデフォルト値とのマージを実施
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
    
    if nargin >= 2 && ConfirmationFlag == 1
        %selection = questdlg(['Group Information File of Table' TableNo2Str(TableNumber) ' is old version. Do you convert it to new format?'], 'Confirmation', 'Convert', 'Cancel', 'Convert');
        msg = sprintf(['Table %s: Check Group Information File?\n' ...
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
    
    movefile(GroupInfoFileName, [GroupInfoFileName(1:end-4) '_BU' strDate '.mat']) 
    
    [ Err, Warn ] = CreateGroupInfoFile( TableNumber, numel(data.GroupInfo));
    if Err~=0 || Warn~=0
        return
    end
    
    blankdata = load(GroupInfoFileName,'GroupInfo');
    % Get default values
    DefaultAlarmCondi = GetDefaultAlarmCondi();
    DefaultGatingCondi = GetDefaultGatingCondi();
    
    % Create waitbar
    h = waitbar(0, 'Start Processing');
    set(h, 'WindowStyle', 'modal','Name', ['Table ' TableNo2Str(TableNumber) ' Progress']);
    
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


        for i_field = 1:NumGroupInfoField
            fieldName = GroupInfoFieldName{i_field};
            % Skip if field not exist
            if ~isfield(data.GroupInfo(iGroup), fieldName)
                continue;
            end
            try
                %%%PadlifeModel 膨大対策
                if strcmp(fieldName, 'PadLifeModel')
                    if isstruct(data.GroupInfo(iGroup).PadLifeModel)&&...
                        ~isfield(data.GroupInfo(iGroup).PadLifeModel,'PadLifeModelPath')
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
                %%%PadlifeModel 膨大対策        
                if strcmp(fieldName, 'AlarmCondi')
                    blankdata.GroupInfo(iGroup).(fieldName) = MergeCondi(data.GroupInfo(iGroup).(fieldName), DefaultAlarmCondi);
                elseif strcmp(fieldName, 'GatingCondi')
                    blankdata.GroupInfo(iGroup).(fieldName) = MergeCondi(data.GroupInfo(iGroup).(fieldName), DefaultGatingCondi);
                else
                    blankdata.GroupInfo(iGroup).(fieldName) = data.GroupInfo(iGroup).(fieldName);
                end
            catch
                continue;
            end
        end
    end
    
    
    GroupInfo = blankdata.GroupInfo;
    CreatedTime = data.CreatedTime;
    UpdatedTime = data.UpdatedTime;
    
    waitbar(0.9, h, 'Data Saving');
    drawnow;
    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime','GroupInfo', '-append');

    waitbar(0.95, h, 'Data Checking');
    drawnow;
    if isequal(GroupInfo, data.GroupInfo)
        delete([GroupInfoFileName(1:end-4) '_BU' strDate '.mat']);
    end
    
    % Close waitbar safely
    if ishandle(h)
        delete(h);
    end
end

function [TableStr] = TableNo2Str(TableNo)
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


function outStruct = MergeCondi(srcStruct, defaultStruct)
% Merge source struct with default values
% MATLAB 2007b compatible

    if isempty(srcStruct)
        outStruct = [];
        return;
    end

    % Start with default
    outStruct = defaultStruct;

    % Overwrite with existing fields
    existFields = fieldnames(srcStruct);
    for i = 1:length(existFields)
        outStruct.(existFields{i}) = srcStruct.(existFields{i});
    end
end


function ConvertedFlg = ConvertGroupInfoFile2_NewFormat(TableNumber, ConfirmationFlag)
% 新形式（分割形式）のGroupInfoファイルに対するデフォルト値マージ処理
% 各個別ファイルを読み込んでデフォルト値とマージし、更新する

    ConvertedFlg = true;
    
    % 確認ダイアログ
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
    
    % GroupName一覧を取得
    [Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
    if Err ~= 0 || Warn ~= 0
        ConvertedFlg = false;
        return
    end
    
    % cell配列でない場合はエラー
    if ~iscell(GroupNameList)
        ConvertedFlg = false;
        return
    end
    
    % デフォルト値を取得
    DefaultAlarmCondi = GetDefaultAlarmCondi();
    DefaultGatingCondi = GetDefaultGatingCondi();
    
    % waitbar作成
    h = waitbar(0, 'Start Processing');
    set(h, 'WindowStyle', 'modal', 'Name', ['Table ' TableNo2Str(TableNumber) ' Progress']);
    
    % 各グループの個別ファイルを処理
    NumGroups = numel(GroupNameList);
    for iGroup = 1:NumGroups
        GroupName = GroupNameList{iGroup};
        
        % waitbar更新
        if ishandle(h)
            waitbar(iGroup / NumGroups, h, sprintf('Processing... %d/%d groups', iGroup, NumGroups));
            drawnow;
        else
            break;
        end
        
        % 個別ファイルが存在するかチェック
        [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TableNumber);
        if Err ~= 0 || Warn ~= 0 || ExistFlag == 0
            continue;
        end
        
        % 個別ファイルから全データをロード
        [Err, Warn, GroupDetail] = LoadGroupDetail(GroupName, TableNumber);
        if Err ~= 0 || Warn ~= 0
            continue;
        end
        
        % デフォルト値とマージ
        UpdatedFlg = false;
        if isfield(GroupDetail, 'AlarmCondi')
            MergedAlarmCondi = MergeCondi(GroupDetail.AlarmCondi, DefaultAlarmCondi);
            if ~isequal(MergedAlarmCondi, GroupDetail.AlarmCondi)
                GroupDetail.AlarmCondi = MergedAlarmCondi;
                UpdatedFlg = true;
            end
        end
        
        if isfield(GroupDetail, 'GatingCondi')
            MergedGatingCondi = MergeCondi(GroupDetail.GatingCondi, DefaultGatingCondi);
            if ~isequal(MergedGatingCondi, GroupDetail.GatingCondi)
                GroupDetail.GatingCondi = MergedGatingCondi;
                UpdatedFlg = true;
            end
        end
        
        % 更新があった場合のみ保存
        if UpdatedFlg
            [ErrExist, WarnExist, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
            if ErrExist == 0 && WarnExist == 0 && exist(GroupDetailFileName, 'file') == 2
                existingData = load(GroupDetailFileName);
                if isfield(existingData, 'CreatedTime')
                    CreatedTime = existingData.CreatedTime;
                else
                    CreatedTime = clock;
                end
            else
                CreatedTime = clock;
            end
            UpdatedTime = clock;
            GroupDetail.GroupName = GroupName;
            [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, GroupDetail, CreatedTime, UpdatedTime);
        end
    end
    
    % waitbar終了
    if ishandle(h)
        delete(h);
    end
end