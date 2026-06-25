function [ Err, Warn ] = SetLatestKFactor( GroupName, LatestKFactor, TableNumber )
%   SetBaseKFactor 各GroupNameの基準KFactorをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       LatestKFactor ： LatestK係数
%       TableNumber : テーブル番号(1から4の整数)
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'LatestKFactor', LatestKFactor, TableNumber );

end