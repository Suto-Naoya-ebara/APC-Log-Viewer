function TargetPoliTime = ModifyPoliTimeAsAvrABPFixed(TargetRemAmount, ResponseFactor, BaseABP, AreaS, AverageArea)
%MODIFYPOLITIMEASAVRABPFIXED この関数の概要をここに記述
%   詳細説明をここに記述

    TargetRemAmount = TargetRemAmount(AverageArea==1);
    
    C = ResponseFactor.C;
    D = ResponseFactor.D;
    C = C(AverageArea==1, AverageArea==1);
    D = D(AverageArea==1);
    BaseABP = BaseABP(AverageArea==1);
    AreaS = AreaS(AverageArea==1);
    
%    TargetPoliTime = (TargetRemAmount-D)/(A*BaseABP);
%     TargetPoliTime = dot(TargetRemAmount-D, AreaS)/dot(C*BaseABP, AreaS);
    TargetPoliTime = dot(TargetRemAmount, AreaS)/dot(C*BaseABP+D, AreaS);

end

