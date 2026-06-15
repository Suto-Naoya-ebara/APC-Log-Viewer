function [Err, Warn, RRCorrectFactor, TargetModelInfo, RefModelInfo] = CalcRRCorrectFactor(GroupName, StdPressGroupName, TableNumber)
%CALCRRCORRECTFACTOR この関数の概要をここに記述
%   詳細説明をここに記述

    RRCorrectFactor = [];
    TargetModelInfo = []; 
    RefModelInfo = [];

    [ Err, Warn, StdPressure ] = GetBaseStdPressure(GroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0
        Warn = 5; 
        return
    elseif ~isfield(StdPressure, 'ModelInfo') ...
            || ~isfield(StdPressure.ModelInfo, 'StdPressInfo') ...
            || any(isfield(StdPressure.ModelInfo.StdPressInfo, {'C', 'D'})~=1)
        Warn = 6;
        return
    else
        TargetModelInfo = StdPressure.ModelInfo;
        C = TargetModelInfo.StdPressInfo.C;
    end
    
    [ Err, Warn, RefStdPressure ] = GetBaseStdPressure(StdPressGroupName, TableNumber);
    if Err ~= 0 || Warn ~= 0
        Warn = 7; 
        return
    elseif ~isfield(RefStdPressure, 'ModelInfo') ...
            || ~isfield(RefStdPressure.ModelInfo, 'StdPressInfo') ...
            || any(isfield(RefStdPressure.ModelInfo.StdPressInfo, {'C', 'D'})~=1)
        Warn = 8;
        return
    else
        RefModelInfo = RefStdPressure.ModelInfo;
        ref_C = RefModelInfo.StdPressInfo.C;
    end
         
    RRCorrectFactor = diag(C)./diag(ref_C);
    
end

