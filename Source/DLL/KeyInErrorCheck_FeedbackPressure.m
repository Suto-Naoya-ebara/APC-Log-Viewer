function [ Err ] = KeyInErrorCheck_FeedbackPressure( CalcCondi, WfData, IniThickData, ControlOption, ConstraintCondi, StdPressCondi, BaseRecipe, AlarmCondi, TableNumber )
%KEYINERRORCHECK_FEEDBACKPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述

    Err = 0;

    if isstruct(CalcCondi) ~= 1 ...
            || isfield(CalcCondi, 'NumABP') ~= 1 ...
            || isfield(CalcCondi, 'NumGRP') ~= 1 ...
            || isfield(CalcCondi, 'NumLRP') ~= 1 ...
            || isfield(CalcCondi, 'AreaInnerRadius') ~= 1 ...
            || isfield(CalcCondi, 'AreaOuterRadius') ~= 1 ...
            || isfield(CalcCondi, 'MinDivisor') ~= 1 ...
            || isfield(CalcCondi, 'MaxWidth') ~= 1
        Err = 64;
        return
    end 
    
    %%% 入力引数のエラーチェック
    % WfData構造体のチェック
    if isstruct(WfData) ~= 1 ...
            || isfield(WfData, 'GroupName') ~= 1 ...
            || isfield(WfData, 'WaferID') ~= 1 ...
            || isfield(WfData, 'PadUsedTime') ~= 1 ...
            || isfield(WfData, 'flgFeedback') ~= 1 ...
            || isfield(WfData, 'WaferCount') ~= 1 ...
            || isfield(WfData, 'TotalWaferCount') ~= 1 ...
            || isfield(WfData, 'TotalPadUsedTime') ~= 1 ...
            || isfield(WfData, 'Source') ~= 1 ...
            || isfield(WfData, 'GatingEnabled') ~= 1
        Err = 65;
        return
    end
    
    % IniThicknessData構造体のチェック
    if ~isstruct(IniThickData) ...
            || ~isfield(IniThickData, 'flgIniThick')
        Err = 66;
        return
    elseif IniThickData.flgIniThick == 0 ...
            && (isfield(IniThickData, 'ThickUnit') ~= 1 ...
            || isfield(IniThickData, 'NumIniThickData') ~= 1 ...
            || isfield(IniThickData, 'IniThick') ~= 1 ...
            || isfield(IniThickData, 'Ini_X_Point') ~= 1 ...
            || isfield(IniThickData, 'Ini_Y_Point') ~= 1)
        Err = 66;
        return
    end
    
    % ControlOption構造体のチェック
    if isstruct(ControlOption) ~= 1 ...
            || isfield(ControlOption, 'TargetType') ~= 1 ...
            || isfield(ControlOption, 'ThickUnit') ~= 1 ...
            || isfield(ControlOption, 'TargetThick') ~= 1 ...
            || isfield(ControlOption, 'TargetThickOffset') ~= 1 ...
            || isfield(ControlOption, 'SubtractThick') ~= 1 ...
            || isfield(ControlOption, 'FixedParam') ~= 1 ...
            || isfield(ControlOption, 'AverageArea') ~= 1 ...
            || isfield(ControlOption, 'Lambda') ~= 1 ...
            || isfield(ControlOption, 'PriorityLevel') ~= 1 ...
            || isfield(ControlOption, 'GRPValid') ~= 1 ...
            || isfield(ControlOption, 'LRPValid') ~= 1
        Err = 67;
        return
    end
    
    % ConstraintCondi構造体のチェック
    if isstruct(ConstraintCondi) ~= 1 ...
            || isfield(ConstraintCondi, 'umax') ~= 1 ...
            || isfield(ConstraintCondi, 'umin') ~= 1 ...
            || isfield(ConstraintCondi, 'udifftype') ~= 1 ...
            || isfield(ConstraintCondi, 'udiffmax') ~= 1 ...
            || isfield(ConstraintCondi, 'udiffmin') ~= 1 ...
            || isfield(ConstraintCondi, 'GRPSetMin') ~= 1 ...
            || isfield(ConstraintCondi, 'LRPSetMin') ~= 1 ...
            || isfield(ConstraintCondi, 'GRPMax') ~= 1 ...
            || isfield(ConstraintCondi, 'GRPMin') ~= 1 ...
            || isfield(ConstraintCondi, 'LRPMax') ~= 1 ...
            || isfield(ConstraintCondi, 'LRPMin') ~= 1 ...
            || isfield(ConstraintCondi, 'flgDiscrimCondi1') ~= 1 ...
            || isfield(ConstraintCondi, 'DiscrimCondiMax1') ~= 1 ...
            || isfield(ConstraintCondi, 'DiscrimCondiMin1') ~= 1 ...
            || isfield(ConstraintCondi, 'flgDiscrimCondi2') ~= 1
        Err = 68;
        return
    end

    % StdPressCondi構造体のチェック
    if isstruct(StdPressCondi) ~= 1 ...
            || isfield(StdPressCondi, 'StdPressSelection') ~= 1 ...
            || isfield(StdPressCondi, 'StdPressGroupName') ~= 1 ...
            || isfield(StdPressCondi, 'StdPressAvg') ~= 1 ...
            || isfield(StdPressCondi, 'EffectiveWaferCondi') ~= 1 ...
            || isfield(StdPressCondi, 'EffectiveWaferValue') ~= 1 ...
            || isfield(StdPressCondi, 'flgRRCorrectFactor') ~= 1 ...
            || isfield(StdPressCondi, 'RRCorrectFactor') ~= 1 ...
            || isfield(StdPressCondi, 'StdPressCalcMode') ~= 1 ...
            || isfield(StdPressCondi, 'ArealessStartArea') ~= 1 ...
            || isfield(StdPressCondi, 'ArealessEndArea') ~= 1 ...
            || isfield(StdPressCondi, 'ChangeAmountGainFactor') ~= 1
        Err = 69;
        return
    end

    % 基準レシピ構造体のチェック
    if isstruct(BaseRecipe) ~= 1 ...
            || isfield(BaseRecipe, 'PoliTime') ~= 1 ...
            || isfield(BaseRecipe, 'ABP') ~= 1 ...
            || isfield(BaseRecipe, 'GRP') ~= 1 ...
            || isfield(BaseRecipe, 'LRP') ~= 1 ...
            || isfield(BaseRecipe, 'flgLRPFree') ~= 1
        Err = 70;
        return
    end
    
    % アラーム条件構造体のチェック
    if isstruct(AlarmCondi) ~= 1 ...
            || isfield(AlarmCondi, 'ProcessTimeAlarmType') ~= 1 ...
            || isfield(AlarmCondi, 'RefProcessTime') ~= 1 ...
            || isfield(AlarmCondi, 'ProcessTimeUnit') ~= 1 ...
            || isfield(AlarmCondi, 'ProcessTimeIncMax') ~= 1 ...
            || isfield(AlarmCondi, 'ProcessTimeDecMax') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickAlarmType') ~= 1 ...
            || isfield(AlarmCondi, 'RefPreThick') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickUnit') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickIncMax') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickDecMax') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickAbnormalDataCountMax') ~= 1 ...
            || isfield(AlarmCondi, 'PreThickNoDataInArea') ~= 1
        Err = 97;
        return
    end
    
    % テーブル番号のチェック
    if ~any(TableNumber==[1, 2, 3, 4])
        Err = 71;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumABP);
    NumABP = CalcCondi.NumABP;
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(NumABP) ...
            || NumABP < 1 ...
            || round(NumABP)~=NumABP
        Err = 140;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumGRP);
    NumGRP = CalcCondi.NumGRP;
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(NumGRP) ...
            || NumGRP < 1 ...
            || round(NumGRP)~=NumGRP
        Err = 141;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumLRP);
    NumLRP = CalcCondi.NumLRP;
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(NumLRP) ...
            || NumLRP < 0 ...
            || round(NumLRP)~=NumLRP
        Err = 142;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaInnerRadius);
    if nRow ~= NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaInnerRadius))...
            || any(CalcCondi.AreaInnerRadius<0)
        Err = 143;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaOuterRadius);
    if nRow ~= NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaOuterRadius)) ...
            || any(CalcCondi.AreaOuterRadius-CalcCondi.AreaInnerRadius<0)
        Err = 144;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.MinDivisor);
    if nRow ~= 1 || nCol ~= 1 ...
        || isnan(CalcCondi.MinDivisor) ...
        || CalcCondi.MinDivisor < 1 ...
        || round(CalcCondi.MinDivisor)~=CalcCondi.MinDivisor
        Err = 145;
        return
    end

    [nRow, nCol] = size(CalcCondi.MaxWidth);
    if nRow ~= 1 || nCol ~= 1 ...
        || isnan(CalcCondi.MaxWidth) ...
        || CalcCondi.MaxWidth <= 0
        Err = 146;
        return
    end
    
    [nRow, nCol] = size(BaseRecipe.PoliTime);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(BaseRecipe.PoliTime) ...
            || BaseRecipe.PoliTime<0
        Err = 210;
        return 
    end

    [nRow, nCol] = size(BaseRecipe.ABP);
    if nRow ~= NumABP || nCol ~= 1 ...
            || any(isnan(BaseRecipe.ABP)) ...
            || any(BaseRecipe.ABP<0)
        Err = 211;
        return 
    end

    [nRow, nCol] = size(BaseRecipe.GRP);
    if nRow ~= NumGRP || nCol ~= 1 ...
            || any(isnan(BaseRecipe.GRP)) ...
            || any(BaseRecipe.GRP<0)
        Err = 212;
        return 
    end

    [nRow, nCol] = size(BaseRecipe.LRP);
    if nRow ~= NumLRP ...
            || (NumLRP>0 && nCol ~= 1) ...
            || any(isnan(BaseRecipe.LRP)) ...
            || any(BaseRecipe.LRP<0)
        Err = 213;
        return 
    end
    
    [nRow, nCol] = size(WfData.GroupName);
    if nRow ~= 1 || nCol == 0 ...
            || ~ischar(WfData.GroupName)
        Err = 150;
        return
    end
    
    [nRow, nCol] = size(WfData.WaferID);
    if  nRow ~= 1 || nCol == 0 ...
            || ~ischar(WfData.WaferID)
        Err = 151;
        return
    end
    
    [nRow, nCol] = size(WfData.PadUsedTime);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WfData.PadUsedTime) ...
            || WfData.PadUsedTime < 0
        Err = 152;
        return
    end
    
    [nRow, nCol] = size(WfData.WaferCount);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WfData.WaferCount) ...
            || WfData.WaferCount < 0
        Err = 153;
        return
    end
    
    [nRow, nCol] = size(WfData.flgFeedback);
    if nRow ~= 1 || nCol ~= 1 ...
            || ~any(WfData.flgFeedback == [0, 1])
        Err = 154;
        return
    end
        
    if WfData.flgFeedback == 1 
        % ControlOption
        [nRow, nCol] = size(ControlOption.TargetType);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(ControlOption.TargetType == [0, 1])
            Err = 170;
            return
        end
        
        [nRow, nCol] = size(ControlOption.ThickUnit);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(ControlOption.ThickUnit == [0, 1, 2, 9])
            Err = 171;
            return
        end
        
        [nRow, nCol] = size(ControlOption.TargetThick);
        if nRow ~= 1 || nCol ~= 1 ...
                || isnan(ControlOption.TargetThick)
            Err = 172;
            return
        end
        
        [nRow, nCol] = size(ControlOption.TargetThickOffset);
        if nRow ~= NumABP || nCol ~= 1 ...
                || any(isnan(ControlOption.TargetThickOffset))
            Err = 173;
            return
        end
        
        [nRow, nCol] = size(ControlOption.SubtractThick);
        if nRow ~= NumABP || nCol ~= 1 ...
                || any(isnan(ControlOption.SubtractThick))
            Err = 174;
            return
        end
        
        [nRow, nCol] = size(ControlOption.FixedParam);
        FixedParam = ControlOption.FixedParam;
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(FixedParam == [0, 1])
            Err = 175;
            return
        end
        
        if FixedParam == 0
             [nRow, nCol] = size(ControlOption.AverageArea);
            if nRow ~= NumABP || nCol ~= 1 ...
                    || ~all(ControlOption.AverageArea==0|ControlOption.AverageArea==1) ...
                    || all(ControlOption.AverageArea == 0)
                Err = 176;
                return
            end
        end
        
        [nRow, nCol] = size(ControlOption.Lambda);
        if nRow ~= 1 || nCol ~= 1 ...
                || isnan(ControlOption.Lambda) ...
                || ControlOption.Lambda<0
            Err = 177;
            return
        end
        
        [nRow, nCol] = size(ControlOption.PriorityLevel);
        if nRow ~= NumABP+NumGRP+NumLRP || nCol ~= 1 ...
                || any(isnan(ControlOption.PriorityLevel))
            Err = 178;
            return
        end
        
        [nRow, nCol] = size(ControlOption.GRPValid);
        if nRow ~= NumGRP || nCol ~= 1 ...
                || ~all(ControlOption.GRPValid==0 | ControlOption.GRPValid==1)
            Err = 179;
            return
        end
        
        [nRow, nCol] = size(ControlOption.LRPValid);
        if nRow ~= NumLRP ...
                || (NumLRP > 0 && nCol ~= 1) ...
                || ~all(ControlOption.LRPValid==0 | ControlOption.LRPValid==1)
            Err = 180;
            return
        end
        
        % ConstraintCondi
        [nRow, nCol] = size(ConstraintCondi.umax);
        if nRow ~= NumABP || nCol ~= 1 ...
                || any(isnan(ConstraintCondi.umax)) ...
                || ~all(ConstraintCondi.umax>=0)
            Err = 181;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.umin);
        if nRow ~= NumABP || nCol ~= 1 ...
                || any(isnan(ConstraintCondi.umin)) ...
                || ~all(ConstraintCondi.umin>=0) ...
                || ~all(ConstraintCondi.umax - ConstraintCondi.umin>=0)
            Err = 182;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.udifftype);
        udifftype = ConstraintCondi.udifftype;
        if nRow ~= NumABP-1 || nCol ~= 1 ...
                || ~all(udifftype==0 | udifftype==1 ...
                | udifftype==2 | udifftype==3)
            Err = 183;
            return
        end

        [nRow, nCol] = size(ConstraintCondi.udiffmax);
        udiffmax = ConstraintCondi.udiffmax;
        if nRow ~= NumABP-1 || nCol ~= 1
            Err = 184;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.udiffmin);
        udiffmin = ConstraintCondi.udiffmin;
        if nRow ~= NumABP-1 || nCol ~= 1
            Err = 185;
            return
        end
        
        for i_condi = 1:NumABP-1
            switch udifftype(i_condi)
                case 1
                    if isnan(udiffmax(i_condi)) || udiffmax(i_condi)<0
                        Err = 186;
                        return
                    end
                case 2
                    if isnan(udiffmax(i_condi)) || udiffmax(i_condi)<0 ...
                            || isnan(udiffmin(i_condi)) || udiffmin(i_condi)<0 ...
                            || udiffmax(i_condi)<udiffmin(i_condi)
                        Err = 186;
                        return
                    end
                case 3
                    if isnan(udiffmax(i_condi)) || udiffmax(i_condi)<0 ...
                            || isnan(udiffmin(i_condi)) || udiffmin(i_condi)<0 ...
                            || udiffmax(i_condi)<udiffmin(i_condi)
                        Err = 186;
                        return
                    end
            end
        end
            
        [nRow, nCol] = size(ConstraintCondi.GRPSetMin);
        if nRow ~= NumGRP || nCol ~= 1 ...
                || any(isnan(ConstraintCondi.GRPSetMin)) ...
                || any(ConstraintCondi.GRPSetMin<0)
            Err = 187;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.LRPSetMin);
        if nRow ~= NumLRP ...
                || (NumLRP > 0 && nCol ~= 1) ...
                || any(isnan(ConstraintCondi.LRPSetMin)) ...
                || any(ConstraintCondi.LRPSetMin<0)
            Err = 188;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.GRPMax);
        if nRow ~= NumGRP || nCol ~= 1 ...
                || any(isnan(ConstraintCondi.GRPMax)) ...
                || ~all(ConstraintCondi.GRPMax>=0)
            Err = 189;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.GRPMin);
        if nRow ~= NumGRP || nCol ~= 1 ...
                || any(isnan(ConstraintCondi.GRPMin)) ...
                || ~all(ConstraintCondi.GRPMin>=0) ...
                || any(ConstraintCondi.GRPMax - ConstraintCondi.GRPMin<0)
            Err = 190;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.LRPMax);
        if nRow ~= NumLRP ...
                || (NumLRP>0 && nCol ~= 1) ...
                || any(isnan(ConstraintCondi.LRPMax)) ... 
                || ~all(ConstraintCondi.LRPMax>=0)
            Err = 191;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.LRPMin);
        if nRow ~= NumLRP ...
                || (NumLRP > 0 && nCol ~= 1) ...
                || any(isnan(ConstraintCondi.LRPMin)) ... 
                || ~all(ConstraintCondi.LRPMin>=0) ...
                || any(ConstraintCondi.LRPMax - ConstraintCondi.LRPMin<0)
            Err = 192;
            return
        end
        
        [nRow, nCol] = size(ConstraintCondi.flgDiscrimCondi1);
        flgDiscrimCondi1 = ConstraintCondi.flgDiscrimCondi1;
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(ConstraintCondi.flgDiscrimCondi1==[0,1])
            Err = 193;
            return
        end
        
        if flgDiscrimCondi1 == 1
            [nRow, nCol] = size(ConstraintCondi.DiscrimCondiMax1);
            if nRow ~= 1 || nCol ~= 1 ...
                    || isnan(ConstraintCondi.DiscrimCondiMax1) ...
                    || ConstraintCondi.DiscrimCondiMax1<0
                Err = 194;
                return
            end
            
            [nRow, nCol] = size(ConstraintCondi.DiscrimCondiMin1);
            if nRow ~= 1 || nCol ~= 1 ...
                    || isnan(ConstraintCondi.DiscrimCondiMin1) ...
                    || ConstraintCondi.DiscrimCondiMin1<0 ...
                    || ConstraintCondi.DiscrimCondiMax1<ConstraintCondi.DiscrimCondiMin1
                Err = 195;
                return
            end
        end
        
        [nRow, nCol] = size(ConstraintCondi.flgDiscrimCondi2);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(ConstraintCondi.flgDiscrimCondi2==[0,1])
            Err = 196;
            return
        end

        [nRow, nCol] = size(StdPressCondi.StdPressSelection);
        if nCol ~= 1 || all(StdPressCondi.StdPressSelection==0) ...
                || ~all(StdPressCondi.StdPressSelection==0 | StdPressCondi.StdPressSelection==1 ...
                | StdPressCondi.StdPressSelection==2 | StdPressCondi.StdPressSelection==3 ...
                | StdPressCondi.StdPressSelection==4 | StdPressCondi.StdPressSelection==5 ...
                | StdPressCondi.StdPressSelection==6 | StdPressCondi.StdPressSelection==7 ...
                | StdPressCondi.StdPressSelection==8 | StdPressCondi.StdPressSelection==9 ...
                | StdPressCondi.StdPressSelection==10 | StdPressCondi.StdPressSelection==11 ...
                | StdPressCondi.StdPressSelection==12)
            Err = 60;
            return
        end
        NumStdPressCondi = nRow;
        
        if ~isempty(StdPressCondi.StdPressGroupName) && size(StdPressCondi.StdPressGroupName, 1)~= NumStdPressCondi
            Err = 197;
            return
        end
            
        [nRow, nCol] = size(StdPressCondi.StdPressAvg);
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || any(isnan(StdPressCondi.StdPressAvg)) ...
                || any(StdPressCondi.StdPressAvg<1) ...
                || any(StdPressCondi.StdPressAvg~=round(StdPressCondi.StdPressAvg))
            Err = 198;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.EffectiveWaferCondi);
        EffectiveWaferCondi = StdPressCondi.EffectiveWaferCondi;
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || ~all(StdPressCondi.EffectiveWaferCondi==0 | StdPressCondi.EffectiveWaferCondi==1 ...
                | StdPressCondi.EffectiveWaferCondi==2 | StdPressCondi.EffectiveWaferCondi==3)
            Err = 199;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.EffectiveWaferValue);
        EffectiveWaferValue = StdPressCondi.EffectiveWaferValue;
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || any(isnan(EffectiveWaferValue(EffectiveWaferCondi~=0))) ...
                || any(EffectiveWaferValue(EffectiveWaferCondi~=0)<=0) ...
                || any(EffectiveWaferValue(EffectiveWaferCondi~=0)~=round(EffectiveWaferValue(EffectiveWaferCondi~=0)))
            Err = 200;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.flgRRCorrectFactor);
        flgRRCorrectFactor = StdPressCondi.flgRRCorrectFactor;
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || ~all(StdPressCondi.flgRRCorrectFactor==0 | StdPressCondi.flgRRCorrectFactor==1 ...
                | StdPressCondi.flgRRCorrectFactor==2)
            Err = 201;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.RRCorrectFactor);
        RRCorrectFactor = StdPressCondi.RRCorrectFactor;
        if nRow ~= NumABP || nCol ~= NumStdPressCondi
            Err = 202;
            return
        else
            for i_condi = 1:NumStdPressCondi
                if flgRRCorrectFactor(i_condi) == 1 ...
                        && (any(isnan(RRCorrectFactor(:, i_condi))) || any(RRCorrectFactor(:, i_condi)==0))
                    Err = 202;
                    return
                end
            end
        end
        
        [nRow, nCol] = size(StdPressCondi.ChangeAmountGainFactor);
        ChangeAmountGainFactor = StdPressCondi.ChangeAmountGainFactor;
        if nRow ~= NumStdPressCondi || nCol ~= 1 || any(ChangeAmountGainFactor < 0)
            Err = 215;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.StdPressCalcMode);
        StdPressCalcMode = StdPressCondi.StdPressCalcMode;
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(StdPressCondi.StdPressCalcMode==[0,1])
            Err = 203;
            return
        end
        
        if StdPressCalcMode == 1 
            [nRow, nCol] = size(StdPressCondi.ArealessStartArea);
            if nRow ~= 1 || nCol ~= 1 ...
                    || isnan(StdPressCondi.ArealessStartArea) ...
                    || StdPressCondi.ArealessStartArea < 1 ...
                    || StdPressCondi.ArealessStartArea > NumABP ...
                    || StdPressCondi.ArealessStartArea ~= round(StdPressCondi.ArealessStartArea)
                Err = 204;
                return
            end
        
            [nRow, nCol] = size(StdPressCondi.ArealessEndArea);
            if nRow ~= 1 || nCol ~= 1 ...
                    || isnan(StdPressCondi.ArealessEndArea) ...
                    || StdPressCondi.ArealessEndArea < 1 ...
                    || StdPressCondi.ArealessEndArea > NumABP ...
                    || StdPressCondi.ArealessEndArea ~= round(StdPressCondi.ArealessEndArea) ...
                    || StdPressCondi.ArealessStartArea > StdPressCondi.ArealessEndArea
                Err = 205;
                return
            end
        end
        
        if StdPressCondi.StdPressCalcMode == 1
            if any(ControlOption.LRPValid==1 & BaseRecipe.flgLRPFree)
                Err = 214;
                return 
            end
        end
        
        [nRow, nCol] = size(IniThickData.flgIniThick);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(IniThickData.flgIniThick == [0, 1, 2])
            Err = 160;
            return
        end
        
        if IniThickData.flgIniThick == 0 && ControlOption.TargetType==0 && AlarmCondi.flgSkipMeasurement == 0
            [nRow, nCol] = size(IniThickData.ThickUnit);
            if nRow ~= 1 || nCol ~= 1 ...
                    || ~any(IniThickData.ThickUnit == [0, 1, 2])
                Err = 161;
                return
            end

            [nRow, nCol] = size(IniThickData.NumIniThickData);
            NumIniThickData = IniThickData.NumIniThickData;
            if nRow ~= 1 || nCol ~= 1 ...
                    || isnan(NumIniThickData) ...
                    || NumIniThickData <= 0 ...
                    || NumIniThickData~=round(NumIniThickData)
                Err = 162;
                return
            end

            [nRow, nCol] = size(IniThickData.IniThick);
            if nRow ~= NumIniThickData || nCol ~= 1 ...
                    || any(isnan(IniThickData.IniThick))
                Err = 163;
                return
            end
            
            [nRow, nCol] = size(IniThickData.Ini_X_Point);
            if nRow ~= NumIniThickData || nCol ~= 1 ...
                    || any(isnan(IniThickData.Ini_X_Point))
                Err = 164;
                return
            end
            
            [nRow, nCol] = size(IniThickData.Ini_Y_Point);
            if nRow ~= NumIniThickData || nCol ~= 1 ...
                    || any(isnan(IniThickData.Ini_Y_Point))
                Err = 165;
                return
            end

        end
        
        %%% Alarm Condition
        [nRow, nCol] = size(AlarmCondi.ProcessTimeAlarmType);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.ProcessTimeAlarmType == [0, 1, 2, 3])
            Err = 98;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.RefProcessTime);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.RefProcessTime == [0, 1])
            Err = 166;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.ProcessTimeUnit);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.ProcessTimeUnit == [0, 1])
            Err = 167;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.ProcessTimeIncMax);
        if nRow ~= 1 || nCol ~= 1 ...
                || AlarmCondi.ProcessTimeIncMax < 0
            Err = 168;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.ProcessTimeDecMax);
        if nRow ~= 1 || nCol ~= 1 ...
                || AlarmCondi.ProcessTimeDecMax < 0
            Err = 169;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickAlarmType);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.PreThickAlarmType == [0, 1, 2, 3])
            Err = 99;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.RefPreThick);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.RefPreThick == [0, 1])
            Err = 206;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickUnit);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.PreThickUnit == [0, 1])
            Err = 207;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickIncMax);
        if nRow ~= 1 || nCol ~= 1 ...
                || AlarmCondi.PreThickIncMax < 0
            Err = 208;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickDecMax);
        if nRow ~= 1 || nCol ~= 1 ...
                || AlarmCondi.PreThickDecMax < 0
            Err = 209;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickAbnormalDataCountMax);
        if nRow ~= 1 || nCol ~= 1 ...
                || AlarmCondi.PreThickAbnormalDataCountMax < 0
            Err = 216;
            return
        end
        
        [nRow, nCol] = size(AlarmCondi.PreThickNoDataInArea);
        if nRow ~= 1 || nCol ~= 1 ...
                || ~any(AlarmCondi.PreThickNoDataInArea == [0, 1])
            Err = 217;
            return
        end
        
    end
    
    