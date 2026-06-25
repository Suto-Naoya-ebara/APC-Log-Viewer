function [Err, Warn, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber)
%   GetGroupDetailFileName 個別グループの詳細ファイルのパスを返す
%   GroupInfoを分割して保存するための個別ファイルのフルパスを生成する
%
%   入力:
%       GroupName - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）
%       GroupDetailFileName - 個別ファイルのフルパス

    Err = 0;
    Warn = 0;
    GroupDetailFileName = '';
    
    % 入力チェック
    if nargin < 2
        Err = 1;
        return
    end
    
    if isempty(GroupName) || ~ischar(GroupName)
        Err = 2;
        return
    end
    
    % ワークフォルダ取得
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    
    % サブフォルダパス取得
    SubFolderPath = GetGroupInfoDetailFolder('GroupInfo', TableNumber);
    
    % ファイル名を安全な形式に変換（特殊文字を置換）
    SafeGroupName = regexprep(GroupName, '[\\/:*?"<>|]', '_');
    
    % フルパス生成
    GroupDetailFileName = [WorkFolder SubFolderPath SafeGroupName '.mat'];
    
end
