function [ WaferDataName ] = GetWaferDataName( WaferNo )
%   GetGroupInfoFileName path‚ðŠÜ‚ß‚½GroupInfoƒtƒ@ƒCƒ‹–¼‚ð•Ô‚·
%
%   
    global MAXBUFSIZE
    
    WaferDataName = ['WfData_' num2str(rem(WaferNo-1, MAXBUFSIZE)+1)];
end
