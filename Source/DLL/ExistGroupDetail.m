function [Err, Warn, ExistFlag] = ExistGroupDetail(GroupName, TableNumber)
%   ExistGroupDetail 個別グループの詳細ファイルが存在するかチェックする
%
%   入力:
%       GroupName - グループ名（文字列）
%       TableNumber - テーブル番号（数値）
%   出力:
%       Err - エラーコード（0=正常）
%       Warn - 警告コード（0=正常）
%       ExistFlag - 存在フラグ（1=存在する、0=存在しない）

    Err = 0;
    Warn = 0;
    ExistFlag = 0;
    
    % 個別ファイルのパスを取得
    [Err, Warn, GroupDetailFileName] = GetGroupDetailFileName(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0, return, end
    
    % ファイルの存在を確認
    if exist(GroupDetailFileName, 'file') == 2
        ExistFlag = 1;
    end
    
end
