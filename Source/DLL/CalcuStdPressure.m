function [ StdPressure, KFactor ] = CalcuStdPressure( PoliCondi, PreThickData, PostThickData, CalcCondi, SubtractThick, CMPModel )
%CALCUSTDPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述

    StdPressure = [];
    KFactor = [];

    NumABP = CalcCondi.NumABP;
    AreaInnerRadius = CalcCondi.AreaInnerRadius;
    AreaOuterRadius = CalcCondi.AreaOuterRadius;
    
    if all(isfield(CMPModel, {'NumData', 'radius'}))
        DOE_NumData = CMPModel.NumData;
        DOE_Radii = CMPModel.radius;
        MatAreaToDOE = zeros(DOE_NumData, NumABP);
        for i_area = 1:NumABP
            MatAreaToDOE(DOE_Radii >= AreaInnerRadius(i_area) & DOE_Radii< AreaOuterRadius(i_area), i_area)=1;
        end
    else
        DOE_NumData = 0;
        DOE_Radii = [];
    end
    
    ProcessTime = PoliCondi.PoliTime;
    ABP = PoliCondi.ABP;
    GRP = PoliCondi.GRP;
    LRP = PoliCondi.LRP;
    
    PreThickUnit = PreThickData.ThickUnit;
    NumPreThickData = PreThickData.NumThickData;
    PreThick = PreThickData.Thick;
    Pre_X_Point = PreThickData.X_Point;
    Pre_Y_Point = PreThickData.Y_Point;
    
    PostThickUnit = PostThickData.ThickUnit;
    NumPostThickData = PostThickData.NumThickData;
    PostThick = PostThickData.Thick;
    Post_X_Point = PostThickData.X_Point;
    Post_Y_Point = PostThickData.Y_Point;
    
    if PreThickUnit == 1
        PreThick = PreThick*10;
    elseif PreThickUnit == 2
        PreThick = PreThick*10000;
    end
    
    if PostThickUnit == 1
        PostThick = PostThick*10;
    elseif PostThickUnit == 2
        PostThick = PostThick*10000;
    end
    
    Pre_R_Point = sqrt(Pre_X_Point.^2 + Pre_Y_Point.^2);
    Post_R_Point = sqrt(Post_X_Point.^2 + Post_Y_Point.^2);
    MoniRadii = unique([Pre_R_Point; Post_R_Point]);
    MatAreaToMoni = zeros(numel(MoniRadii), NumABP);
    for i_area = 1:NumABP
        MatAreaToMoni(MoniRadii >= AreaInnerRadius(i_area) & MoniRadii< AreaOuterRadius(i_area), i_area)=1;
    end
    
    % 研磨前膜厚データの変換
    if NumPreThickData > 0
        [ PreAreaThick ] = CalcuAreaThick( Pre_R_Point, PreThick, CalcCondi);
        [PreThickAtMoniRadii] = InterpThickData(Pre_R_Point, PreThick, MoniRadii);
    else
        PreAreaThick = [];
        PreThickAtMoniRadii = [];
    end
    
    % 研磨後膜厚データの変換
    if NumPostThickData > 0
        [ PostAreaThick ] = CalcuAreaThick( Post_R_Point, PostThick, CalcCondi);
        PostAreaThick = PostAreaThick + SubtractThick;
        [PostThickAtMoniRadii] = InterpThickData(Post_R_Point, PostThick, MoniRadii);
        SubtractThickAtMoniRadii = MatAreaToMoni*SubtractThick;
        PostThickAtMoniRadii = PostThickAtMoniRadii + SubtractThickAtMoniRadii;
    else
        PostAreaThick = [];
        PostThickAtMoniRadii = [];
    end
    
    %%%  標準圧力情報の計算
    if isempty(PreAreaThick) ~= 1 && isempty(PostAreaThick) ~= 1
        AreaS = pi * (AreaOuterRadius.^2 - AreaInnerRadius.^2);    
        AreaRemAmount = PreAreaThick - PostAreaThick;
        AverRemAmount = dot(AreaRemAmount, AreaS)/sum(AreaS);
    
        if any(AreaRemAmount <= 0) || ProcessTime <= 0 || any(ABP <= 0)
            StdPressure = [];
        else
            y0st = max(PreAreaThick) - min(PostAreaThick);
            T0st = ProcessTime * (y0st/AverRemAmount);
            u0st = ABP./AreaRemAmount*y0st*ProcessTime/T0st; 
            C = diag(y0st./T0st./u0st);
            D = zeros(NumABP, 1);
            
            StdPressure = struct('C',C,'D',D);
        end
    else
        StdPressure = [];
    end
    
    if isempty(PreThickAtMoniRadii) || isempty(PostThickAtMoniRadii) || isempty(DOE_Radii)
        KFactor = [];
    else
        DOE_A = CMPModel.A;
        DOE_B = CMPModel.B;
        ModelRemAmountAtDoeRadii = ProcessTime*(DOE_A*[ABP;GRP;LRP] + DOE_B);
        [ModelRemAmountAtMoniRadii] = InterpThickData(DOE_Radii, ModelRemAmountAtDoeRadii, MoniRadii);
        RemAmountAtMoniRadii = PreThickAtMoniRadii - PostThickAtMoniRadii;
        if any(RemAmountAtMoniRadii<0)
            KFactor = [];
        else
            KFactorAtMoniRadii = RemAmountAtMoniRadii./ModelRemAmountAtMoniRadii;
            KFactor = InterpThickData(MoniRadii, KFactorAtMoniRadii, DOE_Radii);
        end
    end
    