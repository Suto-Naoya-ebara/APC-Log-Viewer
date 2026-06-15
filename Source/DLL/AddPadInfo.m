function [Err, Warn] = AddPadInfo(PadInfo, TableNumber)

[ Err, Warn, RecentPadInfo ] = GetTableInfo( TableNumber, 'RecentPadInfo' );
if Err~=0 || Warn~=0
    return
end

[ Err, Warn, OffsetPadInfo ] = GetTableInfo( TableNumber, 'OffsetPadInfo' );
if Err~=0 || Warn~=0
    return
end

old_PadInfo = RecentPadInfo{end};
RecentPadInfo(2:end) = RecentPadInfo(1:end-1);
RecentPadInfo{1} = PadInfo;
if ~isempty(old_PadInfo) && old_PadInfo.PadCount>0 && old_PadInfo.ValidFlg
    OffsetPadInfo.PadUsedTime = OffsetPadInfo.PadUsedTime+old_PadInfo.PadUsedTime;
    OffsetPadInfo.WaferCount = OffsetPadInfo.WaferCount+old_PadInfo.WaferCount;
end

[ Err, Warn ] = SetTableInfo( 'RecentPadInfo', RecentPadInfo, TableNumber );
if Err~=0 || Warn~=0
    return
end

[ Err, Warn ] = SetTableInfo( 'OffsetPadInfo', OffsetPadInfo, TableNumber );
if Err~=0 || Warn~=0
    return
end