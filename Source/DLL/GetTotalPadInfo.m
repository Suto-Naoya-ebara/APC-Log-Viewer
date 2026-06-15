function [ Err, Warn, TotalPadInfo ] = GetTotalPadInfo(TableNumber)
%GETTOTALPADINFO この関数の概要をここに記述
%   詳細説明をここに記述
Err = 0;
Warn = 0;
TotalPadInfo = [];

[ Err, Warn, RecentPadInfo ] = GetTableInfo( TableNumber, 'RecentPadInfo' );
if Err~=0 || Warn~=0
    return
end

[ Err, Warn, OffsetPadInfo ] = GetTableInfo( TableNumber, 'OffsetPadInfo' );
if Err~=0 || Warn~=0
    return
end

TotalPadInfo.PadUsedTime = OffsetPadInfo.PadUsedTime;
TotalPadInfo.WaferCount = OffsetPadInfo.WaferCount;

structRecentPadInfo = cell2mat(RecentPadInfo(~cellfun('isempty', RecentPadInfo)));

if ~isempty(structRecentPadInfo)
    TotalPadInfo.PadUsedTime = TotalPadInfo.PadUsedTime ...
        + sum(arrayfun(@(x) (x.PadCount~=0) * x.ValidFlg * x.PadUsedTime, structRecentPadInfo));
    TotalPadInfo.WaferCount = TotalPadInfo.WaferCount ...
        + sum(arrayfun(@(x) (x.PadCount~=0) * x.ValidFlg * x.WaferCount, structRecentPadInfo));
end