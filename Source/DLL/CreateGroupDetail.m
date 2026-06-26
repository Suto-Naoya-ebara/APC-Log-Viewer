function [Err, Warn] = CreateGroupDetail(GroupName, TableNumber, CreatedTime, UpdatedTime)
%   CreateGroupDetail 新しい個別グループの詳細ファイルを作成する
%   デフォルト値で初期化された空の詳細ファイルを作成
%
%   入力:
%       GroupName   - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%       CreatedTime - 作成時刻（オプション）- 省略時は clock
%       UpdatedTime - 更新時刻（オプション）- 省略時は CreatedTime
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）

    Err = 0;
    Warn = 0;
    
    % 既に存在する場合は何もしない
    [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ExistFlag == 1
        return  % 既に存在する場合は正常終了
    end
    
    % デフォルトのGroupInfo構造を取得
    [DefaultGroupInfo] = GetDefaultGroupInfo();
    
    % GroupName以外のフィールドで初期化
    fieldNames = fieldnames(DefaultGroupInfo);
    DetailData = struct();
    
    for i = 1:numel(fieldNames)
        fieldName = fieldNames{i};
        % GroupName以外のフィールドをコピー
        if ~strcmp(fieldName, 'GroupName')
            DetailData.(fieldName) = DefaultGroupInfo.(fieldName);
        end
    end
    
    % 作成時刻を記録（オプショナル引数がなければ現在時刻を使用）
    if exist('CreatedTime', 'var') == 0 || isempty(CreatedTime)
        CreatedTime = clock;
    end
    
    if exist('UpdatedTime', 'var') == 0 || isempty(UpdatedTime)
        UpdatedTime = CreatedTime;
    end
    
    DetailData.CreatedTime = CreatedTime;
    DetailData.UpdatedTime = UpdatedTime;
    
    % ファイルに保存
    [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, DetailData, CreatedTime, UpdatedTime);
    if Err ~= 0 || Warn ~= 0, return, end
    
end
