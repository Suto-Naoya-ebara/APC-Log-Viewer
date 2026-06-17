function [ Err, Warn, Middata ] = Sim_InitializeData( CalcCondi, LogManageCondi, TableNumber, LogLevel )
%   InitializeData�@���������� 
%     �E�E�F�n�f�[�^�o�b�t�@���o�N�A�b�v����
%     �E�o�b�t�@����������A
%     �E���Z������ݒ肷��
%
%     Input args�F
%       CalcCondi �v�Z�����\����
%           .NumABP�@�F �G�A�o�b�O��
%           .NumGRP  : GRP��
%           .NumLRP  : LRP��
%           .AreaInnerRadius�@�F �G���A�������a
%           .AreaOuterRadius�@�F �G���A�O�����a
%           .MinDivisor�@�F �G���A�ו������ŏ�������
%           .MaxWidth�@: �G���A�ו��������������
%       LogManageCondi ���O�Ǘ������\����
%           .StorageDays : ���O�ۑ�����
%       TableNumber  : �e�[�u���ԍ�(A=1,B=2,C=3,D=4)
%
%     Output args:
%       Err : �G���[�R�[�h(���펞:0��Ԃ�)
%       Warn : ���[�j���O�R�[�h(���펞:0��Ԃ�)
%       Middata : �v�Z�r������(Simulator�p�o��)
%

    Err = 0; 
    Warn = 0;
    Middata = [];
    
    % ���͈����G���[�`�F�b�N
    [ Err ] = KeyInErrorCheck_InitializeData( CalcCondi, LogManageCondi, TableNumber );
    if Err ~= 0, return, end
    
    StorageDays = LogManageCondi.StorageDays;
    DataReset = LogManageCondi.DataReset;
    
    % ���[�N�t�H���_���̎擾
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    % Old�f�[�^�ۑ��t�H���_���̎擾
    [ Err, BufFolder ] = GetOldDataFolder(TableNumber );
    if Err ~= 0, return, end
  
    % StoreData�֐��p�o�b�t�@�t�@�C�����̎擾
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );
    
    % FeedbackPressure�֐��p�o�b�t�@�t�@�C�����̎擾
    [ FileName_FP ] = GetTempFileName_FP( TableNumber );
    
    % StoreData�֐��p�E�F�n�t�@�C�����w�b�_�̎擾
    [ HeaderName_SD ] = GetWaferDataHeaderSD( TableNumber );
    
    % FeedbackPressure�֐��p�E�F�n�t�@�C�����w�b�_�̎擾
    [ HeaderName_FP ] = GetWaferDataHeaderFP( TableNumber );
    
    % �g�����h�f�[�^�t�@�C�����̎擾
    [ TrendDataFileName ] = GetTrendDataFileName( TableNumber );
    
    % �C�x���g���O�t�@�C�����̎擾
    [ EventLogFileName ] = GetEventLogFileName( TableNumber );
    
    [ FileName_GD ] = GetGatingDataFileName( TableNumber );

    [tempErr, tempWarn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    
    % �p�b�h�J�E���g�̎擾
    [ tempErr, tempWarn, PadCount ] = GetPadCount(TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 20;
        return;
    end
    
    % �p�b�h�����X�V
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
    
    % �ʎZ�p�b�h���̎擾
    [ tempErr, tempWarn, TotalPadInfo ] = GetTotalPadInfo(TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 23;
        return;
    end
    Middata.TotalPadInfo = TotalPadInfo;
    
    % �p�b�h�J�E���g�X�V
    PadCount = PadCount+1;
    [ tempErr, tempWarn ] = SetPadCount(PadCount, TableNumber);
    if tempErr~=0 || tempWarn~=0
        Err = 21;
        return;
    end
    
    % Data Reset���f
    if ~DataReset ...
            && exist([WorkFolder FileName_SD], 'file')~=0 ...
            && exist([WorkFolder FileName_FP], 'file')~=0
        return
    end
    
    % Old�f�[�^�ۑ��p�t�H���_�̍쐬
    if exist(BufFolder, 'dir') == 0
        status = mkdir(BufFolder);
        if status ~= 1
            Err = 14;
            return;
        end
    end
    
    % �O�p�b�h�f�[�^��ۑ��t�H���_�Ɉړ�
    [Err] = ArchiveStoredData(WorkFolder, BufFolder, FileName_SD, FileName_FP, HeaderName_SD, HeaderName_FP, TrendDataFileName, EventLogFileName, GroupInfoFileName, FileName_GD);
    if Err ~= 0, return, end
    
    % �ۑ��t�H���_���̕ۑ����Ԃ��O�̃f�[�^���폜
    [Err] =  DeleteStoredData(BufFolder, StorageDays);
    if Err ~= 0, return, end
    
    % �������p�f�[�^�̐ݒ�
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

    % StoreData�֐��p�o�b�t�@�t�@�C���̍쐬
    save([WorkFolder FileName_SD], 'CreatedTime', 'UpdatedTime', 'CalcCondi', 'NumStoredData', 'BufSize', ...
        'ValidFlg', 'ResultFlg', 'GroupName', 'WaferID', ...
        'PadUsedTime', ...
        'StartTime', 'WaferCount', 'PadCount', ...
        'TotalPadUsedTime', 'TotalWaferCount', ...
        'LogLevel', 'LogManageCondi');
   
    % FeedbackPressure�֐��p�o�b�t�@�t�@�C���̍쐬
%     save([WorkFolder FileName_FP], 'CreatedTime', 'NumStoredData', 'BufSize', ...
%         'WaferID', 'IniRawThick', 'SubtractThick', 'ModelInfo', 'PreThickData', 'MidData');
    save([WorkFolder FileName_FP], 'CreatedTime', 'UpdatedTime', 'NumStoredData', 'BufSize', 'WaferID');
    
    TrendData = GetDefaultTrendData();
    
    % ���ʃt�B�[���h�̍X�V
    TrendData.CreatedTime = CreatedTime;
    TrendData.UpdatedTime = UpdatedTime;
    TrendData.NumStoredData = NumStoredData;
    TrendData.BufSize = BufSize;
    TrendData.WaferID = WaferID;
    
    save([WorkFolder TrendDataFileName], '-struct', 'TrendData');
    
    % GroupData�̕ϊ�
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

% �O�p�b�h�f�[�^��ۑ��t�H���_�Ɉړ�����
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
    
    % �ۑ��t�H���_�̍쐬
    if exist(BufFolder, 'dir') == 0
        status = mkdir(BufFolder);
        if status ~= 1
            Err = 15;
            return;
        end
    end
    
    % StoreData�֐��p�o�b�t�@�t�@�C���̈ړ�
    if exist([WorkFolder FileName_SD], 'file') ~= 0
        status = movefile([WorkFolder FileName_SD], BufFolder);
        if status ~= 1
            Err = 16;
            return;
        end
    end
    
    % FeedbackPressure�֐��p�o�b�t�@�t�@�C���̈ړ�
    if exist([WorkFolder FileName_FP], 'file') ~= 0
        status = movefile([WorkFolder FileName_FP], BufFolder);
        if status ~= 1
            Err = 17;
            return;
        end
    end
    
    % TrendData�p�o�b�t�@�t�@�C���̈ړ�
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
    
    % �C�x���g���O�t�@�C���̈ړ�
    if exist([WorkFolder EventLogFileName], 'file') ~= 0
        status = movefile([WorkFolder EventLogFileName], BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
    % GroupInfo�t�@�C���̃R�s�[
    if exist(GroupInfoFileName, 'file') ~= 0
        status = copyfile(GroupInfoFileName, BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
    
    %%%PadlifeModel �c��΍�
    TableNumber = str2num(BufFolder(end-1));
    
    % GroupInfoDetail Copy
    GroupInfoDetailCopy(WorkFolder, BufFolder, TableNumber);
    %%%PadlifeModel �c��΍�  
    
    % GatingData�t�@�C���̈ړ�
    if exist([WorkFolder FileName_GD], 'file') ~= 0
        status = movefile([WorkFolder FileName_GD], BufFolder);
        if status ~= 1
            Err = 28;
            return;
        end
    end
end

% �ۑ��t�H���_���̕ۑ����Ԃ��O�̃f�[�^���폜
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
%%%PadlifeModel �c��΍�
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
%%%PadlifeModel �c��΍�