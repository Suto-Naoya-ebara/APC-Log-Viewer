function [ Err, Warn ] = SetRefStdPressure( GroupName, RefStdPressure, DataNo, TableNumber )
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

    [ Err, Warn, tempRefStdPressure ] = GetGroupInfo( TableNumber, 'RefStdPressure', GroupName );
    if Err~=0 || Warn~=0
        return
    end
    if isempty(tempRefStdPressure)
        tempRefStdPressure = cell(5,1);
    end

    tempRefStdPressure{DataNo} = RefStdPressure;
    [ Err, Warn ] = SetGroupInfo( GroupName, 'RefStdPressure', tempRefStdPressure, TableNumber );

end

