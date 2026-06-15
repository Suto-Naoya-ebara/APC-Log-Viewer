function [ Err, Warn ] = SetCMPModelAPC( GroupName, CMPModel, TableNumber )
%   SetLatestIniAreaThick 各GroupNameの基準IniAreaThickをGroupInfoファイルに保存
%   
%   Input args
%       GroupName : APCレシピグループ名 
%       DOECoeff ： DOE応答係数構造体
%       TableNumber : テーブル番号(1から4の整数)
%
%   Output args
%       Err : エラーコード(正常な場合は0)
%       Warn : ワーニングコード(正常な場合は0)

    [ Err, Warn ] = SetGroupInfo( GroupName, 'CMPModel', CMPModel, TableNumber );
    
end

