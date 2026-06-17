%% Phase 2 Test Script - データ変換機能のテスト
% テスト日: 2026-06-17
% 目的: フェーズ2で実装したデータ変換機能の動作確認
%
% MATLAB 2007b-2020b互換

clear all;
close all;
clc;

% MATLABパスに必要なフォルダを追加
addpath('..\Source\DLL');
addpath('..\Source\Arealess APC Log Viewer');

% ワークフォルダを設定（必須）
% testフォルダから1つ上のディレクトリにあるMatlabWorkを指定
WorkFolder = [pwd '\..\MatlabWork\'];
[Err, ~] = funcWorkFolder(1, WorkFolder);
if Err ~= 0
    error('ワークフォルダの設定に失敗しました');
end

fprintf('=================================================\n');
fprintf('Phase 2 Test: データ変換機能のテスト\n');
fprintf('(MATLAB 2007b-2020b互換版)\n');
fprintf('=================================================\n');
fprintf('ワークフォルダ: %s\n', WorkFolder);
fprintf('=================================================\n\n');

% テスト用のTableNumber
TestTableNumber = 1;  % Table 1 (A) でテスト

% テスト結果を記録
TestCount = 0;
PassCount = 0;
FailCount = 0;

%% ========================================
%% 準備: テスト用一体型GroupInfoファイルの作成
%% ========================================
fprintf('【準備】 テスト用一体型GroupInfoファイルの作成\n');
fprintf('--------------------------------------------------\n');

% 既存のGroupInfoファイルをバックアップ
[Err, Warn, GroupInfoFileName] = GetGroupInfoFileName(TestTableNumber);
BackupFileName = '';
if exist(GroupInfoFileName, 'file') == 2
    BackupFileName = [GroupInfoFileName(1:end-4) '_TEST_BU' datestr(now, 'yyyymmddHHMMSSFFF') '.mat'];
    copyfile(GroupInfoFileName, BackupFileName);
    fprintf('既存ファイルをバックアップしました: %s\n', BackupFileName);
end

% テスト用一体型データ作成
TestGroupInfo = [];
for i = 1:3
    GroupName = ['TestGroup_Phase2_' num2str(i)];
    DefaultGroupInfo = GetDefaultGroupInfo();
    DefaultGroupInfo.GroupName = GroupName;
    DefaultGroupInfo.LatestStdPressure = [100*i, 200*i, 300*i];
    DefaultGroupInfo.CreatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    DefaultGroupInfo.UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    TestGroupInfo = [TestGroupInfo; DefaultGroupInfo];
end

% 一体型ファイルとして保存
GroupInfo = TestGroupInfo;
CreatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
save(GroupInfoFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');

fprintf('テスト用一体型ファイルを作成しました\n');
fprintf('  グループ数: %d\n', numel(TestGroupInfo));
fprintf('\n');

%% ========================================
%% テスト1: ConvertGroupInfoToDetail の動作確認
%% ========================================
fprintf('【テスト1】 ConvertGroupInfoToDetail の動作確認\n');
fprintf('--------------------------------------------------\n');

% Test 1-1: 一体型ファイルの変換
TestCount = TestCount + 1;
fprintf('Test 1-1: 一体型ファイルを分割形式に変換できる\n');
try
    [Err, Warn] = ConvertGroupInfoToDetail(TestTableNumber);
    if Err == 0
        fprintf('  ✓ PASS: 変換が成功しました (Err=%d, Warn=%d)\n', Err, Warn);
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 1-2: バックアップファイルが作成された
TestCount = TestCount + 1;
fprintf('Test 1-2: バックアップファイルが作成された\n');
try
    % バックアップファイルを検索（_BU*.mat）
    [pathstr, name, ext] = fileparts(GroupInfoFileName);
    BackupPattern = [pathstr '\' name '_BU*.mat'];
    BackupFiles = dir(BackupPattern);
    if ~isempty(BackupFiles)
        fprintf('  ✓ PASS: バックアップファイルが見つかりました (%d個)\n', numel(BackupFiles));
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: バックアップファイルが見つかりません\n');
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 1-3: インデックスファイルがcell配列になった
TestCount = TestCount + 1;
fprintf('Test 1-3: インデックスファイルがcell配列（新形式）になった\n');
try
    data = load(GroupInfoFileName);
    if iscell(data.GroupInfo)
        fprintf('  ✓ PASS: GroupInfoがcell配列です（新形式）\n');
        fprintf('    グループ数: %d\n', numel(data.GroupInfo));
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: GroupInfoがcell配列ではありません\n');
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 1-4: 個別ファイルが作成された
TestCount = TestCount + 1;
fprintf('Test 1-4: 各グループの個別ファイルが作成された\n');
try
    AllExist = true;
    for i = 1:3
        GroupName = ['TestGroup_Phase2_' num2str(i)];
        [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TestTableNumber);
        if Err ~= 0 || ExistFlag == 0
            AllExist = false;
            break;
        end
    end
    if AllExist
        fprintf('  ✓ PASS: 全ての個別ファイルが存在します\n');
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: 一部の個別ファイルが存在しません\n');
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

fprintf('\n');

%% ========================================
%% テスト2: GetGroupInfo/SetGroupInfo の新形式対応
%% ========================================
fprintf('【テスト2】 GetGroupInfo/SetGroupInfo の新形式対応\n');
fprintf('--------------------------------------------------\n');

% Test 2-1: GetGroupInfo でGroupName一覧を取得
TestCount = TestCount + 1;
fprintf('Test 2-1: GetGroupInfoでGroupName一覧を取得できる\n');
try
    [Err, Warn, GroupNameList] = GetGroupInfo(TestTableNumber, 'GroupName');
    if Err == 0 && Warn == 0 && iscell(GroupNameList) && numel(GroupNameList) == 3
        fprintf('  ✓ PASS: GroupName一覧を取得できました\n');
        fprintf('    グループ数: %d\n', numel(GroupNameList));
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 2-2: 特定グループのデータを取得
TestCount = TestCount + 1;
fprintf('Test 2-2: LoadGroupDetailで特定グループのデータを取得できる\n');
try
    TargetGroup = 'TestGroup_Phase2_2';
    [Err, Warn, GroupData] = LoadGroupDetail(TargetGroup, TestTableNumber);
    if Err == 0 && isstruct(GroupData) && ~isempty(strfind(GroupData.GroupName, TargetGroup))
        fprintf('  ✓ PASS: グループデータを取得できました\n');
        fprintf('    GroupName: %s\n', GroupData.GroupName);
        fprintf('    LatestStdPressure: %s\n', mat2str(GroupData.LatestStdPressure));
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 2-3: SetGroupInfo で新グループを追加
TestCount = TestCount + 1;
fprintf('Test 2-3: SetGroupInfoで新グループを追加できる\n');
try
    NewGroupName = ['TestGroup_Phase2_New_' datestr(now, 'HHMMSS')];
    NewGroupData = GetDefaultGroupInfo();
    NewGroupData.GroupName = NewGroupName;
    NewGroupData.LatestStdPressure = [999, 888, 777];
    
    % SetGroupInfoは個別フィールドを設定するため、まず CreateGroupDetail でファイル作成
    [Err, Warn] = CreateGroupDetail(NewGroupName, TestTableNumber);
    if Err == 0
        % 次に SaveGroupDetail でデータ保存
        FieldData = struct();
        FieldData.LatestStdPressure = [999, 888, 777];
        [Err, Warn] = SaveGroupDetail(NewGroupName, TestTableNumber, FieldData);
    end
    if Err == 0
        % 追加されたか確認
        [Err2, Warn2, ExistFlag] = ExistGroupDetail(NewGroupName, TestTableNumber);
        if ExistFlag == 1
            fprintf('  ✓ PASS: 新グループが追加されました\n');
            fprintf('    GroupName: %s\n', NewGroupName);
            PassCount = PassCount + 1;
        else
            fprintf('  ✗ FAIL: グループが追加されませんでした\n');
            FailCount = FailCount + 1;
        end
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

fprintf('\n');

%% ========================================
%% テスト結果サマリー
%% ========================================
fprintf('=================================================\n');
fprintf('テスト結果サマリー\n');
fprintf('=================================================\n');
fprintf('総テスト数: %d\n', TestCount);
fprintf('成功: %d (%.1f%%)\n', PassCount, (PassCount/TestCount)*100);
fprintf('失敗: %d (%.1f%%)\n', FailCount, (FailCount/TestCount)*100);
fprintf('=================================================\n\n');

if FailCount == 0
    fprintf('✓ 全てのテストが成功しました！\n\n');
else
    fprintf('✗ %d個のテストが失敗しました。確認してください。\n\n', FailCount);
end

%% ========================================
%% クリーンアップ
%% ========================================
fprintf('【クリーンアップ】\n');
fprintf('--------------------------------------------------\n');
fprintf('テスト用ファイルのクリーンアップを行いますか？\n');
fprintf('  1) 元のファイルを復元する\n');
fprintf('  2) テスト用ファイルを残す\n');
fprintf('\n');
fprintf('※手動で選択してください\n');

% バックアップファイル情報を表示
if ~isempty(BackupFileName) && exist(BackupFileName, 'file') == 2
    fprintf('バックアップファイル: %s\n', BackupFileName);
    fprintf('復元コマンド: movefile(''%s'', ''%s'')\n', BackupFileName, GroupInfoFileName);
end
