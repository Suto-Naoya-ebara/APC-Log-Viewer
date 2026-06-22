function [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, GroupInfo, CreatedTime, UpdatedTime)
%   SaveGroupDetail 個別グループの詳細ファイルにデータを保存する
%   従来のGroupInfo.matと同じ構造（GroupInfo + CreatedTime + UpdatedTime）で保存
%
%   入力:
%       GroupName - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%       GroupInfo - 保存するデータ（構造体、GroupNameフィールドを含まない）
%       CreatedTime - 作成日時（文字列またはdatenum）
%       UpdatedTime - 更新日時（文字列またはdatenum）
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）

    Err = 0;
    Warn = 0;
    
    % 入力チェック
    if nargin < 5
        Err = 1;
        return
    end
    
    if ~isstruct(GroupInfo)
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
        % GroupInfo構造体として保存（従来のGroupInfo.mat形式と同じ構造）
        save(GroupDetailFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');
        
    catch ME
        Err = 4;  % ファイル保存エラー
        warning('SaveGroupDetail: Failed to save file: %s\nError: %s', ...
                GroupDetailFileName, ME.message);
        return
    end
    
end
