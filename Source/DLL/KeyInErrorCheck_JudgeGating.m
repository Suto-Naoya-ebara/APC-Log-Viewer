function [ Err, Warn ] = KeyInErrorCheck_JudgeGating( WfData, StdPressCondi, TableNumber )
%KEYINERRORCHECK_FEEDBACKPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 253;
    Warn = 0;

    
    %%% 入力引数のエラーチェック
    % WfData構造体のチェック
    if isstruct(WfData) ~= 1 ...
            || isfield(WfData, 'GroupName') ~= 1 ...
            || isfield(WfData, 'PadUsedTime') ~= 1 ...
            || isfield(WfData, 'flgFeedback') ~= 1 ...
            || isfield(WfData, 'WaferCount') ~= 1 ...
            || isfield(WfData, 'Source') ~= 1
        Warn = 65;
        return
    end

    % StdPressCondi構造体のチェック
    if isstruct(StdPressCondi) ~= 1 ...
            || isfield(StdPressCondi, 'StdPressSelection') ~= 1 ...
            || isfield(StdPressCondi, 'StdPressGroupName') ~= 1 ...
            || isfield(StdPressCondi, 'StdPressAvg') ~= 1 ...
            || isfield(StdPressCondi, 'EffectiveWaferCondi') ~= 1 ...
            || isfield(StdPressCondi, 'EffectiveWaferValue') ~= 1
        Warn = 69;
        return
    end
    
    % テーブル番号のチェック
    if ~any(TableNumber==[1, 2, 3, 4])
        Warn = 71;
        return
    end
    
    [nRow, nCol] = size(WfData.GroupName);
    if nRow ~= 1 || nCol == 0 ...
            || ~ischar(WfData.GroupName)
        Warn = 150;
        return
    end

    
    [nRow, nCol] = size(WfData.PadUsedTime);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WfData.PadUsedTime) ...
            || WfData.PadUsedTime < 0
        Warn = 152;
        return
    end
    
    [nRow, nCol] = size(WfData.WaferCount);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(WfData.WaferCount) ...
            || WfData.WaferCount < 0
        Warn = 153;
        return
    end
    
    [nRow, nCol] = size(WfData.flgFeedback);
    if nRow ~= 1 || nCol ~= 1 ...
            || ~any(WfData.flgFeedback == [0, 1])
        Warn = 154;
        return
    end
        
    if WfData.flgFeedback == 1 
        [nRow, nCol] = size(StdPressCondi.StdPressSelection);
        if nCol ~= 1 ...
                || ~all(StdPressCondi.StdPressSelection==0 | StdPressCondi.StdPressSelection==1 ...
                | StdPressCondi.StdPressSelection==2 | StdPressCondi.StdPressSelection==3 ...
                | StdPressCondi.StdPressSelection==4 | StdPressCondi.StdPressSelection==5 ...
                | StdPressCondi.StdPressSelection==6 | StdPressCondi.StdPressSelection==7 ...
                | StdPressCondi.StdPressSelection==8 | StdPressCondi.StdPressSelection==9 ...
                | StdPressCondi.StdPressSelection==10 | StdPressCondi.StdPressSelection==11 ...
                | StdPressCondi.StdPressSelection==12)
            Warn = 60;
            return
        end
        NumStdPressCondi = nRow;
        
        if ~isempty(StdPressCondi.StdPressGroupName) && size(StdPressCondi.StdPressGroupName, 1)~= NumStdPressCondi
            Warn = 197;
            return
        end
            
        [nRow, nCol] = size(StdPressCondi.StdPressAvg);
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || any(isnan(StdPressCondi.StdPressAvg)) ...
                || any(StdPressCondi.StdPressAvg<1) ...
                || any(StdPressCondi.StdPressAvg~=round(StdPressCondi.StdPressAvg))
            Warn = 198;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.EffectiveWaferCondi);
        EffectiveWaferCondi = StdPressCondi.EffectiveWaferCondi;
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || ~all(StdPressCondi.EffectiveWaferCondi==0 | StdPressCondi.EffectiveWaferCondi==1 ...
                | StdPressCondi.EffectiveWaferCondi==2 | StdPressCondi.EffectiveWaferCondi==3)
            Warn = 199;
            return
        end
        
        [nRow, nCol] = size(StdPressCondi.EffectiveWaferValue);
        EffectiveWaferValue = StdPressCondi.EffectiveWaferValue;
        if nRow ~= NumStdPressCondi || nCol ~= 1 ...
                || any(isnan(EffectiveWaferValue(EffectiveWaferCondi~=0))) ...
                || any(EffectiveWaferValue(EffectiveWaferCondi~=0)<=0) ...
                || any(EffectiveWaferValue(EffectiveWaferCondi~=0)~=round(EffectiveWaferValue(EffectiveWaferCondi~=0)))
            Warn = 200;
            return
        end
    end
    Err = 0;
    
    