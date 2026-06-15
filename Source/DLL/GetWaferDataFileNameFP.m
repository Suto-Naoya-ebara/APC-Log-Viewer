function [ WaferDataFileName ] = GetWaferDataFileNameFP(WaferNo, TableNumber )
%   GetGroupInfoFileName path‚ðŠÜ‚ß‚½GroupInfoƒtƒ@ƒCƒ‹–¼‚ð•Ô‚·
%
%   
    global MAXBUFSIZE WAFERDATA_FILESIZE
    
    [ WaferDataHeader ] = GetWaferDataHeaderFP( TableNumber );
    WaferDataFileName = [WaferDataHeader num2str(WAFERDATA_FILESIZE*ceil((rem(WaferNo-1, MAXBUFSIZE)+1)/WAFERDATA_FILESIZE)) '.mat'];
end
