function [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, FieldData)
%   SaveGroupDetail 個別グループの詳細ファイルにデータを保存する
%
%   入力:
%       GroupName - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%       FieldData - 保存するデータ（構造体）
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）

    Err = 0;
    Warn = 0;
    
    % 入力チェック
    if nargin < 3
        Err = 1;
        return
    end
    
    if ~isstruct(FieldData)
        Err = 2;
        return
    end
    
    % ファイルパス取得
    [Err, Warn, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    % ディレクトリが存在しない場合は作成
    [dirPath, ~, ~] = fileparts(GroupDetailFileName);
    if ~exist(dirPath, 'dir')
        [success, msg] = mkdir(dirPath);
        if ~success
            Err = 3;
            warning('SaveGroupDetail: Failed to create directory: %s\nError: %s', ...
                    dirPath, msg);
            return
        end
    end
    
    try
        % 既存ファイルがある場合は読み込んでマージ
        if exist(GroupDetailFileName, 'file') == 2
            existingData = load(GroupDetailFileName);
            % 新しいフィールドで既存データを更新
            fieldNames = fieldnames(FieldData);
            for i = 1:numel(fieldNames)
                existingData.(fieldNames{i}) = FieldData.(fieldNames{i});
            end
            FieldData = existingData;
        end
        
        % UpdatedTimeを記録
        FieldData.UpdatedTime = clock;
        
        % ファイルに保存（-struct オプションで構造体の各フィールドを個別変数として保存）
        save(GroupDetailFileName, '-struct', 'FieldData');
        
    catch ME
        Err = 4;  % ファイル保存エラー
        warning('SaveGroupDetail: Failed to save file: %s\nError: %s', ...
                GroupDetailFileName, ME.message);
        return
    end
    
end
