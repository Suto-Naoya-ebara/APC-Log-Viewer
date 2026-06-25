function [AbnormalityJudge, AbnormalIndex] = CheckPreThickAbnormality(PreThickData, RefPreThickData, AlarmCondi)

    AbnormalityJudge = 0;

    % PreThickDataã®å‰å?ç?
    switch PreThickData.ThickUnit
        case 0
            PreThick = PreThickData.Thick;
        case 1
            PreThick = PreThickData.Thick*10;
        case 2
            PreThick = PreThickData.Thick*10000;
    end
    PreThick_R = sqrt((PreThickData.X_Point).^2+(PreThickData.Y_Point).^2);
    
    
    % RefPreThickDataã®å‰å?ç?
    switch RefPreThickData.ThickUnit
        case 0
            RefPreThick = RefPreThickData.Thick;
        case 1
            RefPreThick = RefPreThickData.Thick*10;
        case 2
            RefPreThick = RefPreThickData.Thick*10000;
    end
    RefPreThick_R = sqrt((RefPreThickData.X_Point).^2+(RefPreThickData.Y_Point).^2);
    
    [RefPreThick_R,ia,ic] = unique(RefPreThick_R);
    if numel(ia) == numel(ic)
        RefPreThick = RefPreThick(ia);
    else
        C = zeros(numel(ia), numel(ic));
        for i_col = 1:numel(ic)
            C(ic(i_col), i_col) = 1/sum(ic==ic(i_col));
        end
        RefPreThick = C*RefPreThick;
    end
    
    if RefPreThick_R(1) > min(PreThick_R)
        RefPreThick_R = [min(PreThick_R); RefPreThick_R];
        RefPreThick = [RefPreThick(1); RefPreThick];
    end
    
    if RefPreThick_R(end) < max(PreThick_R)
        RefPreThick_R = [RefPreThick_R; max(PreThick_R)];
        RefPreThick = [RefPreThick; RefPreThick(end)];
    end
    
    RefPreThick = interp1(RefPreThick_R, RefPreThick, PreThick_R);
    
    AlarmCondi_PreThickUnit = AlarmCondi.PreThickUnit;
    
    if AlarmCondi_PreThickUnit == 0
        switch PreThickData.ThickUnit
            case 0
                AlarmCondi_PreThickIncMax = AlarmCondi.PreThickIncMax;
                AlarmCondi_PreThickDecMax = AlarmCondi.PreThickDecMax;
            case 1
                AlarmCondi_PreThickIncMax = AlarmCondi.PreThickIncMax*10;
                AlarmCondi_PreThickDecMax = AlarmCondi.PreThickDecMax*10;
            case 2
                AlarmCondi_PreThickIncMax = AlarmCondi.PreThickIncMax*10000;
                AlarmCondi_PreThickDecMax = AlarmCondi.PreThickDecMax*10000;
        end
        AbnormalIndex = find(((PreThick-RefPreThick)>AlarmCondi_PreThickIncMax) ...
            | ((RefPreThick-PreThick)>AlarmCondi_PreThickDecMax));
    else %if AlarmCondi_PreThickUnit == 1
        AlarmCondi_PreThickIncMax = AlarmCondi.PreThickIncMax;
        AlarmCondi_PreThickDecMax = AlarmCondi.PreThickDecMax;
        AbnormalIndex = find(((PreThick-RefPreThick)>RefPreThick*AlarmCondi_PreThickIncMax/100) ...
            | ((RefPreThick-PreThick)>RefPreThick*AlarmCondi_PreThickDecMax/100));
    end
    
    if AlarmCondi.PreThickAbnormalDataCountMax>0
        AbnormalityJudge = numel(AbnormalIndex) >= AlarmCondi.PreThickAbnormalDataCountMax;
    end
end