function [ Err, Warn ] = SetCMPModelAPC( GroupName, CMPModel, TableNumber )
%   SetCMPModelAPC 指定グループの CMPModel を GroupInfo に保存する
%
%   入力引数
%       GroupName   : APC レシピグループ名
%       CMPModel    : 保存する CMP モデル情報
%       TableNumber : テーブル番号（1〜4の整数）
%
%   出力引数
%       Err  : エラーコード（正常時は 0）
%       Warn : 警告コード（正常時は 0）

    [ Err, Warn ] = SetGroupInfo( GroupName, 'CMPModel', CMPModel, TableNumber );
    
end

