function [ Err, Warn ] = SetBaseStdPressure( GroupName, BaseStdPressure, TableNumber )
%   SetLatestIniAreaThick 各GroupNameの基準StdPressureをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       BaseStdPressure ： 基準標準圧力
%       TableNumber : テーブル番号(1から4の整数)
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'BaseStdPressure', BaseStdPressure, TableNumber );

end

