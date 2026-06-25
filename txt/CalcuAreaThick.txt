function [ AreaThick ] = CalcuAreaThick( Radius, Thick, CalcCondi)
%   CalcuAreaThick : Convert thickness profile to area thickness
%
%   Input Arguments:
%       Radius, 
%       Thick, 
%       CalcCondi
%           .AreaInnerRadius
%           .AreaOuterRadius
%           .MinDivisor
%           .MaxWidth
%
%   Output Arguments:
%       Err
%       Warn
%       AreaThick

    % 出力値の初期化
    AreaThick = [];

    AreaInnerRadius = CalcCondi.AreaInnerRadius;
    AreaOuterRadius = CalcCondi.AreaOuterRadius;
    MinDivisor = CalcCondi.MinDivisor;
    MaxWidth = CalcCondi.MaxWidth;
        
    AreaNum = size(AreaInnerRadius, 1);
    AreaThick = NaN * ones(AreaNum, 1);
     
    %%% 同一半径のデータを平均する。
    [Radius,ia,ic] = unique(Radius);
    
    if numel(ia) == numel(ic)
        Thick = Thick(ia);
    else
        C = zeros(numel(ia), numel(ic));
        for i_col = 1:numel(ic)
            C(ic(i_col), i_col) = 1/sum(ic==ic(i_col));
        end
        Thick = C*Thick;
    end
    
    %%% 最内測定点の処理
    if min(Radius) > 0
        Radius = [0; Radius];
        Thick = [Thick(1); Thick];
    end
    
    %%% 最外測定点の処理
    Radius = [Radius; 1000];
    Thick = [Thick; Thick(end)];

    %%% 補間してエリア膜厚を算出
    for i_area = 1: AreaNum
        InnerRadius = AreaInnerRadius(i_area);
        OuterRadius = AreaOuterRadius(i_area);
        NumDiv = max(MinDivisor, ceil((OuterRadius-InnerRadius)/MaxWidth));
        DivWidth = (OuterRadius-InnerRadius)/NumDiv;
        MoniRadi = InnerRadius + DivWidth*((1:NumDiv)'-0.5);
                
        AreaThick(i_area) ...
            = mean(interp1(Radius, Thick, MoniRadi));
    end
    
    
