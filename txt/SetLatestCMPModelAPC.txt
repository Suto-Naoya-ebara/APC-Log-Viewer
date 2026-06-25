function [ Err, Warn ] = SetLatestCMPModelAPC( GroupName, LatestCMPModel, TableNumber )
%   SetBaseKFactor 各GroupNameの基準KFactorをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       LatestCMPModel ： LatestCMPModel
%       TableNumber : テーブル番号(1から4の整数)
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'LatestCMPModel', LatestCMPModel, TableNumber );

end