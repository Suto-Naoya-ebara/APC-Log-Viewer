function [ ConstraintsResult ] = CheckConstraints( FBRecipe, ConstraintCondi )
%CHECKCONSTRAINTS この関数の概要をここに記述
%   詳細説明をここに記述
    TOLPRESSURE = 0.01;

%     ConstraintsResult = [];
    
%     PoliTime = FBRecipe.PoliTime;
    ABP = FBRecipe.ABP;
    GRP = FBRecipe.GRP;
    LRP = FBRecipe.LRP;
    
    umax = ConstraintCondi.umax;
    umin = ConstraintCondi.umin;
    udifftype = ConstraintCondi.udifftype;
    udiffmax = ConstraintCondi.udiffmax;
    udiffmin = ConstraintCondi.udiffmin;
    GRPSetMin = ConstraintCondi.GRPSetMin;
    LRPSetMin = ConstraintCondi.LRPSetMin;
    GRPMax = ConstraintCondi.GRPMax;
    GRPMin = ConstraintCondi.GRPMin;
    LRPMax = ConstraintCondi.LRPMax;
    LRPMin = ConstraintCondi.LRPMin;
    flgDiscrimCondi1 = ConstraintCondi.flgDiscrimCondi1;
    DiscrimCondiMax1 = ConstraintCondi.DiscrimCondiMax1;
    DiscrimCondiMin1 = ConstraintCondi.DiscrimCondiMin1;
    
    result_umax = ABP>umax-TOLPRESSURE;
    result_umin = ABP<umin+TOLPRESSURE;
    result_udiff = (udifftype == 1 & abs(ABP(2:end)-ABP(1:end-1))>udiffmax-TOLPRESSURE) ...
        | (udifftype == 2 & (ABP(1:end-1)-ABP(2:end)>udiffmax-TOLPRESSURE | ABP(1:end-1)-ABP(2:end)<udiffmin+TOLPRESSURE)) ...
        | (udifftype == 3 & (ABP(2:end)-ABP(1:end-1)>udiffmax-TOLPRESSURE | ABP(2:end)-ABP(1:end-1)<udiffmin+TOLPRESSURE));

    result_GRPMax = GRP>GRPMax-TOLPRESSURE;
    result_GRPMin = GRP<max(GRPMin,GRPSetMin)+TOLPRESSURE;
   
    result_LRPMax = LRP>LRPMax-TOLPRESSURE;
    result_LRPMin = LRP<max(LRPMin,LRPSetMin)+TOLPRESSURE;
    result_DiscrimCondiMax1 = flgDiscrimCondi1 && mean(ABP) > DiscrimCondiMax1*sum([GRP;LRP], 1)-TOLPRESSURE;
    result_DiscrimCondiMin1 = flgDiscrimCondi1 && mean(ABP) < DiscrimCondiMin1*sum([GRP;LRP], 1)+TOLPRESSURE;

    ConstraintsResult = struct( ...
        'umax', result_umax, ...
        'umin', result_umin, ...
        'udiff', result_udiff, ...
        'GRPMax', result_GRPMax, ...
        'GRPMin', result_GRPMin, ...
        'LRPMax', result_LRPMax, ...
        'LRPMin', result_LRPMin, ...
        'DiscrimCondiMax1', result_DiscrimCondiMax1, ...
        'DiscrimCondiMin1', result_DiscrimCondiMin1);