function [ Err, Warn ] = SetBasePreThick( GroupName, BasePreThick, TableNumber )
%   SetLatestIniAreaThick 各GroupNameの基準IniAreaThickをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       BaseIniAreaThick ： 基準初期エリア膜厚
%       TableNumber : テーブル番号(1から4の整数)
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'BasePreThick', BasePreThick, TableNumber );
    
end

