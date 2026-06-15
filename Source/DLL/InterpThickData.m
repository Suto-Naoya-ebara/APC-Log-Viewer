function [ To_Thick ] = InterpThickData( From_Radii, From_Thick, To_Radii )
%CALCUDOETHICK この関数の概要をここに記述
%   詳細説明をここに記述

    % 出力値の初期化
    To_Thick = [];
        
    %%% 同一半径のデータを平均する。
    [Radii,ia,ic] = unique(From_Radii);
    
    if numel(ia) == numel(ic)
        Thick = From_Thick(ia);
    else
        C = zeros(numel(ia), numel(ic));
        for i_col = 1:numel(ic)
            C(ic(i_col), i_col) = 1/sum(ic==ic(i_col));
        end
        Thick = C*From_Thick;
    end
    
    %%% 最内測定点の処理
    if min(Radii) > min(To_Radii)
        Radii = [min(To_Radii); Radii];
        Thick = [Thick(1); Thick];
    end
    
    %%% 最外測定点の処理
    if max(Radii) < max(To_Radii)
        Radii = [Radii; max(To_Radii)];
        Thick = [Thick; Thick(end)];
    end
    
    To_Thick = interp1(Radii, Thick, To_Radii);