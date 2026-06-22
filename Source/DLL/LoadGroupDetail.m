function [Err, Warn, GroupDetail] = LoadGroupDetail(GroupName, TableNumber, FieldNames)
%   LoadGroupDetail 個別グループの詳細ファイルから指定されたフィールドをロードする
%
%   入力:
%       GroupName - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%       FieldNames - ロードするフィールド名（文字列、またはセル配列）
%                    省略時は全フィールドをロード
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）
%       GroupDetail - ロードされたデータ（構造体）

    Err = 0;
    Warn = 0;
    GroupDetail = struct();
    
    % 個別ファイルの存在確認
    [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    if ExistFlag == 0
        Err = 1;  % ファイルが存在しない
        return
    end
    
    % ファイルパス取得
    [Err, Warn, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    try
        % ファイルをロード
        data = load(GroupDetailFileName);
        
        % 新形式（GroupInfo構造体）か旧形式（直接フィールド）かを判定
        if isfield(data, 'GroupInfo')
            % 新形式: GroupInfo構造体を取り出し
            tempData = data.GroupInfo;
        else
            % 旧形式: 互換性のため、CreatedTime/UpdatedTime以外をGroupInfoとして扱う
            tempData = data;
            if isfield(tempData, 'CreatedTime')
                tempData = rmfield(tempData, 'CreatedTime');
            end
            if isfield(tempData, 'UpdatedTime')
                tempData = rmfield(tempData, 'UpdatedTime');
            end
        end
        
        % FieldNamesが指定されている場合
        if exist('FieldNames', 'var') && ~isempty(FieldNames)
            % 文字列の場合はセル配列に変換
            if ischar(FieldNames)
                FieldNames = {FieldNames};
            end
            
            % 指定されたフィールドのみ抽出
            GroupDetail = struct();
            for i = 1:numel(FieldNames)
                fieldName = FieldNames{i};
                if isfield(tempData, fieldName)
                    GroupDetail.(fieldName) = tempData.(fieldName);
                end
            end
        else
            % 全フィールドを返す
            GroupDetail = tempData;
        end
        
        % GroupNameを追加（常に含める）
        if ~isfield(GroupDetail, 'GroupName')
            GroupDetail.GroupName = GroupName;
        end
        
    catch ME
        Err = 2;  % ファイル読み込みエラー
        warning('LoadGroupDetail: Failed to load file: %s\nError: %s', ...
                GroupDetailFileName, ME.message);
        return
    end
    
end
