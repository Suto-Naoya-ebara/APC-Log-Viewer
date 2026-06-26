function [ Err, Warn ] = CreateGroupInfoFile( TableNumber, in_MAXGROUPINFO)
%CREATEGROUPINFOFILE 新規のGroupInfoデータ配列を作成する
%   システム起動時などに GroupInfo.mat が存在しない場合、
%   空のデフォルトデータを用意して配列を初期化します。
%   （※新形式では、軽量なインデックスファイルを作成する役割を担います）
%
%   [入力引数]
%       TableNumber     : 対象のテーブル番号 (1〜4)
%       in_MAXGROUPINFO : (オプション) グループ情報の最大配列サイズ
%
%   [出力引数]
%       Err  : エラーコード
%       Warn : 警告コード

% グローバル変数（最大グループ数）の宣言
    global MAXGROUPINFO

    Err= 0 ;
    Warn = 0;

    if nargin == 2
        MAXGROUPINFO = in_MAXGROUPINFO;
    end
    
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err ~= 0 || Warn ~= 0, return, end
    CreatedTime = clock;
    UpdatedTime = CreatedTime;
    
%     tempGroupInfo = struct('GroupName','', 'LatestPreThick', [], 'BasePreThick', [], ...
%         'LatestStdPressure', [],'BaseStdPressure', [], ...
%         'CMPModel', [], ...
%         'RefBaseStdPressure', {cell(5,1)}, 'PadLifeModel', []);
%     tempGroupInfo = struct('GroupName','', 'LatestPreThick', [], 'BasePreThick', [], ...
%         'LatestStdPressure', [],'BaseStdPressure', [], ...
%         'CMPModel', [], ...
%         'RefStdPressure', [], 'PadLifeModel', [], ...
%         'LatestRecipe', [], ...
%         'AlarmCondi', []);

% デフォルト構造体（空のデータ）を取得
% 取得したデフォルト構造体を MAXGROUPINFO の数だけ複製し、配列を生成
    [ DefaultGroupInfo ] = GetDefaultGroupInfo();
    GroupInfo = repmat(DefaultGroupInfo, MAXGROUPINFO, 1);

    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo'); 
    end

