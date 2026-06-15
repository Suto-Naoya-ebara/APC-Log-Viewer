function [ Err, Warn, RefStdPressure ] = GetRefStdPressure(GroupName, DataNo, TableNumber)
%   GetLatestIniAreaThick Šî€•W€ˆ³—Í‚ğæ“¾‚·‚é
%   Ú×à–¾‚ğ‚±‚±‚É‹Lq
    RefStdPressure = [];
    
    [ Err, Warn, tempRefStdPressure ] = GetGroupInfo( TableNumber, 'RefStdPressure', GroupName );
    if Err~=0 || Warn~=0
        return
    end
    
    if isempty(tempRefStdPressure)
        tempRefStdPressure = cell(5, 1);
    end
    
    RefStdPressure = tempRefStdPressure{DataNo};
end

