%% Phase 1 Test Script - GroupInfo分割機能のテスト
% テスト日: 2026-06-17
% 目的: フェーズ1で実装した8つの関数の動作確認
% MATLAB 2007b-2020b互換版

clear all;
close all;
clc;

% MATLABパスに必要なフォルダを追加
addpath('.\Source\DLL');
addpath('.\Source\Arealess APC Log Viewer');

% ワークフォルダを設定（必須）
% funcWorkFolder(mode, folder): mode=1で設定、mode=2で取得
% 注意: funcWorkFolderCommonではなく、DLL用のfuncWorkFolderを使用
WorkFolder = [pwd '\MatlabWork\'];
[Err, ~] = funcWorkFolder(1, WorkFolder);  % ワークフォルダを設定
if Err ~= 0
    error('ワークフォルダの設定に失敗しました');
end

% 設定確認
[Err, TestWorkFolder] = funcWorkFolder(2, '');
if Err ~= 0 || isempty(TestWorkFolder)
    error('ワークフォルダの取得に失敗しました');
end

fprintf('=================================================\n');
fprintf('Phase 1 Test: GroupInfo分割機能のテスト\n');
fprintf('(MATLAB 2007b-2020b互換版)\n');
fprintf('=================================================\n');
fprintf('ワークフォルダ: %s\n', TestWorkFolder);
fprintf('=================================================\n\n');

% テスト用のTableNumber
TestTableNumber = 1;  % Table 1 (A) でテスト

% テスト結果を記録
TestCount = 0;
PassCount = 0;
FailCount = 0;

%% ========================================
%% 単体テスト1: GetGroupDetailFileName
%% ========================================
fprintf('【単体テスト1】 GetGroupDetailFileName のテスト\n');
fprintf('--------------------------------------------------\n');

% Test 1-1: 正常なGroupNameでパスが生成される
TestCount = TestCount + 1;
fprintf('Test 1-1: 正常なGroupNameでパスが生成される\n');
try
    [Err, Warn, path] = GetGroupDetailFileName('TestGroup', TestTableNumber);
    % MATLAB 2007b互換: contains() の代わりに strfind() を使用
    if Err == 0 && Warn == 0 && ~isempty(path) && ~isempty(strfind(path, 'TestGroup.mat'))
        fprintf('  ✓ PASS: パスが正常に生成されました\n');
        fprintf('    Path: %s\n', path);
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d, Path=%s\n', Err, Warn, path);
        FailCount = FailCount + 1;
    end
catch
    % MATLAB 2007b互換: catch ME の代わりに catch + lasterr を使用
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 1-2: 特殊文字を含むGroupNameが安全に変換される
TestCount = TestCount + 1;
fprintf('Test 1-2: 特殊文字を含むGroupNameが安全に変換される\n');
try
    [Err, Warn, path] = GetGroupDetailFileName('Test/Group*Name?', TestTableNumber);
    if Err == 0 && Warn == 0 && ~isempty(path) && ~isempty(strfind(path, 'Test_Group_Name_.mat'))
        fprintf('  ✓ PASS: 特殊文字が安全に変換されました\n');
        fprintf('    Path: %s\n', path);
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d, Path=%s\n', Err, Warn, path);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 1-3: 空のGroupNameでエラーが返される
TestCount = TestCount + 1;
fprintf('Test 1-3: 空のGroupNameでエラーが返される\n');
try
    [Err, Warn, path] = GetGroupDetailFileName('', TestTableNumber);
    if Err ~= 0
        fprintf('  ✓ PASS: 期待通りエラーが返されました (Err=%d)\n', Err);
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: エラーが返されませんでした (Err=%d)\n', Err);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

fprintf('\n');

%% ========================================
%% 単体テスト2: ExistGroupDetail
%% ========================================
fprintf('【単体テスト2】 ExistGroupDetail のテスト\n');
fprintf('--------------------------------------------------\n');

% Test 2-1: 存在しないファイルで ExistFlag=0 が返される
TestCount = TestCount + 1;
fprintf('Test 2-1: 存在しないファイルでExistFlag=0が返される\n');
try
    [Err, Warn, ExistFlag] = ExistGroupDetail('NonExistentGroup_XYZ123', TestTableNumber);
    if Err == 0 && Warn == 0 && ExistFlag == 0
        fprintf('  ✓ PASS: 存在しないファイルを正しく判定\n');
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: Err=%d, Warn=%d, ExistFlag=%d\n', Err, Warn, ExistFlag);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

fprintf('\n');

%% ========================================
%% 単体テスト3: CreateGroupDetail
%% ========================================
fprintf('【単体テスト3】 CreateGroupDetail のテスト\n');
fprintf('--------------------------------------------------\n');

% Test 3-1: 新規グループの詳細ファイルが作成される
TestCount = TestCount + 1;
fprintf('Test 3-1: 新規グループの詳細ファイルが作成される\n');
TestGroupName = ['TestGroup_' datestr(now, 'yyyymmddHHMMSS')];
try
    [Err, Warn] = CreateGroupDetail(TestGroupName, TestTableNumber);
    if Err == 0 && Warn == 0
        % ファイルが実際に作成されたか確認
        [Err2, Warn2, ExistFlag] = ExistGroupDetail(TestGroupName, TestTableNumber);
        if ExistFlag == 1
            fprintf('  ✓ PASS: 詳細ファイルが正常に作成されました\n');
            fprintf('    GroupName: %s\n', TestGroupName);
            PassCount = PassCount + 1;
        else
            fprintf('  ✗ FAIL: ファイルが作成されませんでした\n');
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

% Test 3-2: 既存グループで冪等性が保たれる
TestCount = TestCount + 1;
fprintf('Test 3-2: 既存グループで冪等性が保たれる（再作成してもエラーにならない）\n');
try
    [Err, Warn] = CreateGroupDetail(TestGroupName, TestTableNumber);
    if Err == 0 && Warn == 0
        fprintf('  ✓ PASS: 冪等性が確認されました（再作成でもエラーなし）\n');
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

fprintf('\n');

%% ========================================
%% 単体テスト4: SaveGroupDetail
%% ========================================
fprintf('【単体テスト4】 SaveGroupDetail のテスト\n');
fprintf('--------------------------------------------------\n');

% Test 4-1: 新規フィールドを保存できる
TestCount = TestCount + 1;
fprintf('Test 4-1: 新規フィールドを保存できる\n');
try
    FieldData = struct();
    FieldData.LatestStdPressure = [100, 200, 300];
    FieldData.TestField = 'TestValue';
    
    [Err, Warn] = SaveGroupDetail(TestGroupName, TestTableNumber, FieldData);
    if Err == 0 && Warn == 0
        fprintf('  ✓ PASS: フィールドが正常に保存されました\n');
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

% Test 4-2: 既存ファイルに追加保存（マージ）できる
TestCount = TestCount + 1;
fprintf('Test 4-2: 既存ファイルに追加保存（マージ）できる\n');
try
    FieldData2 = struct();
    FieldData2.CMPModel = [1, 2, 3, 4, 5];
    
    [Err, Warn] = SaveGroupDetail(TestGroupName, TestTableNumber, FieldData2);
    if Err == 0 && Warn == 0
        fprintf('  ✓ PASS: フィールドが追加保存されました\n');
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

fprintf('\n');

%% ========================================
%% 単体テスト5: LoadGroupDetail
%% ========================================
fprintf('【単体テスト5】 LoadGroupDetail のテスト\n');
fprintf('--------------------------------------------------\n');

% Test 5-1: 全フィールドを正常にロードできる
TestCount = TestCount + 1;
fprintf('Test 5-1: 全フィールドを正常にロードできる\n');
try
    [Err, Warn, GroupDetail] = LoadGroupDetail(TestGroupName, TestTableNumber);
    if Err == 0 && Warn == 0 && isstruct(GroupDetail)
        fprintf('  ✓ PASS: 全フィールドがロードされました\n');
        fprintf('    フィールド数: %d\n', numel(fieldnames(GroupDetail)));
        
        % MATLAB 2007b互換: strjoin() の代わりに手動で連結
        fields = fieldnames(GroupDetail);
        fieldStr = '';
        for i = 1:numel(fields)
            if i > 1
                fieldStr = [fieldStr ', '];
            end
            fieldStr = [fieldStr fields{i}];
        end
        fprintf('    フィールド: %s\n', fieldStr);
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

% Test 5-2: 特定フィールドのみを正常にロードできる
TestCount = TestCount + 1;
fprintf('Test 5-2: 特定フィールドのみを正常にロードできる\n');
try
    [Err, Warn, GroupDetail] = LoadGroupDetail(TestGroupName, TestTableNumber, 'LatestStdPressure');
    if Err == 0 && Warn == 0 && isfield(GroupDetail, 'LatestStdPressure')
        fprintf('  ✓ PASS: 特定フィールドがロードされました\n');
        fprintf('    LatestStdPressure: %s\n', mat2str(GroupDetail.LatestStdPressure));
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

% Test 5-3: 複数フィールドを正常にロードできる
TestCount = TestCount + 1;
fprintf('Test 5-3: 複数フィールドを正常にロードできる\n');
try
    [Err, Warn, GroupDetail] = LoadGroupDetail(TestGroupName, TestTableNumber, {'LatestStdPressure', 'CMPModel'});
    if Err == 0 && Warn == 0 && isfield(GroupDetail, 'LatestStdPressure') && isfield(GroupDetail, 'CMPModel')
        fprintf('  ✓ PASS: 複数フィールドがロードされました\n');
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

% Test 5-4: 存在しないファイルでエラーが返される
TestCount = TestCount + 1;
fprintf('Test 5-4: 存在しないファイルでエラーが返される\n');
try
    [Err, Warn, GroupDetail] = LoadGroupDetail('NonExistentGroup_XYZ999', TestTableNumber);
    if Err ~= 0
        fprintf('  ✓ PASS: 期待通りエラーが返されました (Err=%d)\n', Err);
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: エラーが返されませんでした (Err=%d)\n', Err);
        FailCount = FailCount + 1;
    end
catch
    ErrMsg = lasterr;
    fprintf('  ✗ FAIL: Exception - %s\n', ErrMsg);
    FailCount = FailCount + 1;
end

% Test 5-5: GroupNameが自動的に追加される
TestCount = TestCount + 1;
fprintf('Test 5-5: GroupNameが自動的に追加される\n');
try
    [Err, Warn, GroupDetail] = LoadGroupDetail(TestGroupName, TestTableNumber, 'LatestStdPressure');
    if Err == 0 && Warn == 0 && isfield(GroupDetail, 'GroupName') && strcmp(GroupDetail.GroupName, TestGroupName)
        fprintf('  ✓ PASS: GroupNameが自動的に追加されました\n');
        PassCount = PassCount + 1;
    else
        fprintf('  ✗ FAIL: GroupNameが追加されていません\n');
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

% テスト用ファイルのクリーンアップ確認
fprintf('テスト用ファイルのクリーンアップ\n');
fprintf('作成されたテストグループ: %s\n', TestGroupName);
fprintf('クリーンアップしますか？ (手動で削除してください)\n');
[Err, Warn, path] = GetGroupDetailFileName(TestGroupName, TestTableNumber);
fprintf('ファイルパス: %s\n', path);
