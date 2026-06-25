function [ Err, Warn, DOEThick ] = CalcuDOEThick( PreThickData, DOE_Radii )
% CalcuIniAreaThick 初期エリア膜厚を計算する
%   詳細説明をここに記述

    Err = 0; 
    Warn = 0;

    % IniThickData構造体
    ThickUnit = PreThickData.ThickUnit; 
    Thick = PreThickData.Thick;
    
    if ThickUnit == 1
        Thick = Thick * 10;
    elseif ThickUnit == 2
        Thick = Thick * 10000;
    end

    X_Point = PreThickData.X_Point;
    Y_Point = PreThickData.Y_Point;
    R_Point = sqrt(X_Point.^2 + Y_Point.^2);
    
    [DOEThick ] = InterpThickData( R_Point, Thick, DOE_Radii );
    
    
    
