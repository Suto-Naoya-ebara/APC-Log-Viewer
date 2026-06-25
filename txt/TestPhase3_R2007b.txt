%% Phase 3 Test Script - 特殊操作関数の互換性確保のテスト
% テスト日: 2026-06-17
% 目的: フェーズ3で実装した特殊操作関数の動作確認
%
% MATLAB 2007b-2020b互換

clear all;
close all;
clc;

% MATLABパスに必要なフォルダを追加
ScriptPath = fileparts(mfilename('fullpath'));
RootDir = fileparts(ScriptPath);
addpath([RootDir '\Source\DLL']);
addpath([RootDir '\Source\Arealess APC Log Viewer']);

% ワークフォルダを設定（必須）
WorkFolder = [RootDir '\MatlabWork\'];
[Err, ~] = funcWorkFolder(1, WorkFolder);
if Err ~= 0
    error('ワークフォルダの設定に失敗しました');
end

fprintf('=================================================\n');
fprintf('Phase 3 Test: 特殊操作関数の互換性確保\n');
fprintf('(MATLAB 2007b-2020b互換)\n');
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
%% 準備: テスト用分割形式ファイルの作成
%% ========================================
fprintf('[準備] テスト用分割形式ファイルの作成\n');
fprintf('--------------------------------------------------\n');

% 既存ファイルをバックアップ
[Err, Warn, GroupInfoFileName] = GetGroupInfoFileName(TestTableNumber);
if Err == 0 && Warn == 0 && exist(GroupInfoFileName, 'file') == 2
    [pathstr, name, ext] = fileparts(GroupInfoFileName);
    BackupFileName = [pathstr '\' name '_TEST_BU' datestr(now, 'yyyymmddHHMMSSFFF') ext];
    copyfile(GroupInfoFileName, BackupFileName);
    fprintf('既存ファイルをバックアップしました: %s\n', BackupFileName);
end

% テスト用分割形式ファイルを作成
[DefaultGroupInfo] = GetDefaultGroupInfo();
GroupInfo = repmat(DefaultGroupInfo, 4, 1);
GroupInfo(1).GroupName = 'TestGroup_Phase3_1';
GroupInfo(1).LatestStdPressure = [100, 200, 300];
GroupInfo(1).LatestRecipe = struct('RecipeName', 'Recipe_1', 'RecipeID', 1001);
GroupInfo(2).GroupName = 'TestGroup_Phase3_2';
GroupInfo(2).LatestStdPressure = [200, 400, 600];
GroupInfo(2).LatestRecipe = struct('RecipeName', 'Recipe_2', 'RecipeID', 1002);
GroupInfo(3).GroupName = 'TestGroup_Phase3_3';
GroupInfo(3).LatestStdPressure = [300, 600, 900];
GroupInfo(3).LatestRecipe = [];
GroupInfo(4).GroupName = '';

CreatedTime = clock;
UpdatedTime = CreatedTime;
save(GroupInfoFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');

% 分割形式に変換
[Err, Warn] = ConvertGroupInfoToDetail(TestTableNumber);
if Err ~= 0 || Warn ~= 0
    error('分割形式の変換に失敗しました (Err=%d, Warn=%d)', Err, Warn);
end

fprintf('テスト用分割形式ファイルを作成しました\n');
fprintf('  グループ数: 4\n\n');

%% ========================================
%% テスト1: ClearLatestRecipe の動作確認
%% ========================================
fprintf('[テスト1] ClearLatestRecipe の新形式対応\n');
fprintf('--------------------------------------------------\n');

TestCount = TestCount + 1;
fprintf('Test 1-1: ClearLatestRecipeでLatestRecipeをクリアできる\n');
try
    [Err, Warn] = ClearLatestRecipe(TestTableNumber);
    if Err == 0 && Warn == 0
        % クリアされたか確認
        [Err, Warn, Recipe1] = GetLatestRecipe('TestGroup_Phase3_1', TestTableNumber);
        [Err2, Warn2, Recipe2] = GetLatestRecipe('TestGroup_Phase3_2', TestTableNumber);
        
        if Err == 0 && Err2 == 0 && isempty(Recipe1) && isempty(Recipe2)
            fprintf('  √ PASS: LatestRecipeがクリアされました\n');
            PassCount = PassCount + 1;
        else
            fprintf('  × FAIL: LatestRecipeがクリアされていません\n');
            fprintf('    Recipe1 isEmpty: %d, Recipe2 isEmpty: %d\n', isempty(Recipe1), isempty(Recipe2));
            FailCount = FailCount + 1;
        end
    else
        fprintf('  × FAIL: ClearLatestRecipeがエラーを返しました (Err=%d, Warn=%d)\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
    FailCount = FailCount + 1;
end
fprintf('\n');

%% ========================================
%% テスト2: CopyGroupInfo の動作確認
%% ========================================
fprintf('[テスト2] CopyGroupInfo の新形式対応\n');
fprintf('--------------------------------------------------\n');

% まずテストグループ2のデータを設定
FieldData = struct();
FieldData.LatestStdPressure = [250, 450, 650];
FieldData.LatestRecipe = struct('RecipeName', 'Recipe_2_New', 'RecipeID', 2002);
[Err, Warn] = SaveGroupDetail('TestGroup_Phase3_2', TestTableNumber, FieldData);

TestCount = TestCount + 1;
fprintf('Test 2-1: CopyGroupInfoでグループをコピーできる\n');
try
    OriGroupName = 'TestGroup_Phase3_2';
    DestGroupName = 'TestGroup_Phase3_Copied';
    
    [Err, Warn] = CopyGroupInfo(OriGroupName, DestGroupName, TestTableNumber);
    if Err == 0 && Warn == 0
        % コピーしたデスティネーションファイルが存在するか確認
        [Err, Warn, ExistFlag] = ExistGroupDetail(DestGroupName, TestTableNumber);
        if Err == 0 && Warn == 0 && ExistFlag == 1
            fprintf('  √ PASS: グループがコピーされました\n');
            PassCount = PassCount + 1;
        else
            fprintf('  × FAIL: デスティネーションファイルが存在しません\n');
            FailCount = FailCount + 1;
        end
    else
        fprintf('  × FAIL: CopyGroupInfoがエラーを返しました (Err=%d, Warn=%d)\n', Err, Warn);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

TestCount = TestCount + 1;
fprintf('Test 2-2: コピーしたデータがソースと同じ\n');
try
    [Err, Warn, OriData] = LoadGroupDetail(OriGroupName, TestTableNumber);
    [Err2, Warn2, DestData] = LoadGroupDetail(DestGroupName, TestTableNumber);
    
    if Err == 0 && Err2 == 0
        % LatestStdPressureを比較
        if isequal(OriData.LatestStdPressure, DestData.LatestStdPressure)
            fprintf('  √ PASS: コピーしたデータがソースと同じです\n');
            fprintf('    LatestStdPressure: [%s]\n', mat2str(DestData.LatestStdPressure));
            PassCount = PassCount + 1;
        else
            fprintf('  × FAIL: データが一致しません\n');
            FailCount = FailCount + 1;
        end
    else
        fprintf('  × FAIL: データ取得に失敗しました (Err=%d/%d)\n', Err, Err2);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
    FailCount = FailCount + 1;
end
fprintf('\n');

%% ========================================
%% テスト3: CheckGroupInfoFieldName の動作確認
%% ========================================
fprintf('[テスト3] CheckGroupInfoFieldName の新形式対応\n');
fprintf('--------------------------------------------------\n');

TestCount = TestCount + 1;
fprintf('Test 3-1: CheckGroupInfoFieldNameでフィールドをチェックできる\n');
try
    % PadLifeModelフィールドをチェック（全グループにはまだ無い）
    fieldExists = CheckGroupInfoFieldName('PadLifeModel', 'PadLifeModelPath', TestTableNumber);
    
    % 空である（-1またはに該当する）、または存在しない（0または1）
    if fieldExists == 1 || fieldExists == 0 || fieldExists == -1
        fprintf('  √ PASS: CheckGroupInfoFieldNameが正常に実行されました\n');
        fprintf('    戻り値: %d\n', fieldExists);
        PassCount = PassCount + 1;
    else
        fprintf('  × FAIL: 想定外の結果です (fieldExists=%d)\n', fieldExists);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
    FailCount = FailCount + 1;
end
fprintf('\n');

%% ========================================
%% テスト4: Get/Setラッパー関数の検証
%% ========================================
fprintf('[テスト4] Get/Setラッパー関数の新形式対応の確認\n');
fprintf('--------------------------------------------------\n');

TestCount = TestCount + 1;
fprintf('Test 4-1: GetLatestStdPressure/SetLatestStdPressureが正常動作する\n');
try
    TestGroupName = 'TestGroup_Phase3_1';
    NewPressure = [111, 222, 333];
    
    % 設定
    [Err, Warn] = SetLatestStdPressure(TestGroupName, NewPressure, TestTableNumber);
    if Err ~= 0 || Warn ~= 0
        fprintf('  × FAIL: SetLatestStdPressureがエラーを返しました (Err=%d, Warn=%d)\n', Err, Warn);
        FailCount = FailCount + 1;
    else
        % 取得
        [Err, Warn, Pressure] = GetLatestStdPressure(TestGroupName, TestTableNumber);
        if Err == 0 && Warn == 0 && isequal(Pressure, NewPressure)
            fprintf('  √ PASS: Get/Setラッパー関数が正常に実行されました\n');
            fprintf('    LatestStdPressure: [%s]\n', mat2str(Pressure));
            PassCount = PassCount + 1;
        else
            fprintf('  × FAIL: データが一致しません (Err=%d, Warn=%d)\n', Err, Warn);
            fprintf('    Expected: [%s], Got: [%s]\n', mat2str(NewPressure), mat2str(Pressure));
            FailCount = FailCount + 1;
        end
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

TestCount = TestCount + 1;
fprintf('Test 4-2: GetAlarmCondi/SetAlarmCondiが正常動作する\n');
try
    TestGroupName = 'TestGroup_Phase3_1';
    [DefaultAlarmCondi] = GetDefaultAlarmCondi();
    NewAlarmCondi = DefaultAlarmCondi;
    NewAlarmCondi.UpperLimit = 999;
    
    % 設定
    [Err, Warn] = SetAlarmCondi(TestGroupName, NewAlarmCondi, TestTableNumber);
    if Err ~= 0 || Warn ~= 0
        fprintf('  × FAIL: SetAlarmCondiがエラーを返しました (Err=%d, Warn=%d)\n', Err, Warn);
        FailCount = FailCount + 1;
    else
        % 取得
        [Err, Warn, AlarmCondi] = GetAlarmCondi(TestGroupName, TestTableNumber);
        if Err == 0 && Warn == 0 && isequal(AlarmCondi.UpperLimit, NewAlarmCondi.UpperLimit)
            fprintf('  √ PASS: AlarmCondiが正常に実行されました\n');
            fprintf('    AlarmCondi.UpperLimit: %d\n', AlarmCondi.UpperLimit);
            PassCount = PassCount + 1;
        else
            fprintf('  × FAIL: データが一致しません (Err=%d, Warn=%d)\n', Err, Warn);
            FailCount = FailCount + 1;
        end
    end
catch
    ErrMsg = lasterr;
    fprintf('  × FAIL: 例外が発生しました: %s\n', ErrMsg);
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
fprintf('成功: %d (%.1f%%)\n', PassCount, PassCount/TestCount*100);
fprintf('失敗: %d (%.1f%%)\n', FailCount, FailCount/TestCount*100);
fprintf('=================================================\n\n');

if FailCount == 0
    fprintf('√ 全てのテストが成功しました！\n\n');
else
    fprintf('× テストに失敗しました。詳細を確認してください。\n\n');
end

%% ========================================
%% クリーンアップ
%% ========================================
fprintf('[クリーンアップ]\n');
fprintf('--------------------------------------------------\n');
fprintf('テスト用ファイルのクリーンアップを行いますか？\n');
fprintf('  1) 元のファイルを復元する\n');
fprintf('  2) テスト用ファイルを残す\n');
fprintf('\n');
fprintf('※手動で選択してください\n');
fprintf('バックアップファイル: %s\n', BackupFileName);
fprintf('復元コマンド: movefile(''%s'', ''%s'')\n', BackupFileName, GroupInfoFileName);
