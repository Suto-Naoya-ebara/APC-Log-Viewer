function [ Err, Warn, BaseStdPressure ] = GetBaseStdPressure(GroupName, TableNumber)
%   GetLatestIniAreaThick Šî€•W€ˆ³—Í‚ğæ“¾‚·‚é
%   Ú×à–¾‚ğ‚±‚±‚É‹Lq

    [ Err, Warn, BaseStdPressure ] = GetGroupInfo( TableNumber, 'BaseStdPressure', GroupName );
    
end

