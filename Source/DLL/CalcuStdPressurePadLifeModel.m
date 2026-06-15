function [ StdPressure, KFactor ] = CalcuStdPressurePadLifeModel( PoliCondi, ThickData, CalcCondi, CMPModel )
%CALCUSTDPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述

    KFactor = [];
    
    ABP = PoliCondi.ABP;
    ThickUnit = ThickData.ThickUnit;
    RemRate = ThickData.RemRate;% Although NaN value cause error, the logviewer is already having fix bottom for padlifemodel.
    R_Point = ThickData.R_Point;% Although NaN value cause error, the logviewer is already having fix bottom for padlifemodel.
    %RemRate = ThickData.RemRate(~isnan(ThickData.RemRate));% bugfix when PadlifeModel has NaN values
    %R_Point = ThickData.R_Point(~isnan(ThickData.RemRate));% bugfix when PadlifeModel has NaN values
    NumABP = CalcCondi.NumABP;
    if all(isfield(CMPModel, 'radius'))
        DOE_Radii = CMPModel.radius;
    else
        DOE_Radii = [];
    end
    
    if ThickUnit == 1
        RemRate = RemRate*10;
    elseif ThickUnit == 2
        RemRate = RemRate*10000;
    end
    
    % 研磨前膜厚データの変換
    [ AreaRemRate ] = CalcuAreaThick( R_Point, RemRate, CalcCondi);
    C = diag(AreaRemRate./ABP(1:NumABP)/60);
    D = zeros(NumABP, 1);
    StdPressure = struct('C',C,'D',D);
    
    if ~isempty(DOE_Radii)
        DOE_A = CMPModel.A;
        DOE_B = CMPModel.B;
        ModelRemAmountAtDoeRadii = 60*(DOE_A*ABP + DOE_B);
        [ModelRemAmountAtMoniRadii] = InterpThickData(DOE_Radii, ModelRemAmountAtDoeRadii, R_Point);
        KFactorAtMoniRadii = RemRate./ModelRemAmountAtMoniRadii;
        KFactor = InterpThickData(R_Point, KFactorAtMoniRadii, DOE_Radii);
    end
    