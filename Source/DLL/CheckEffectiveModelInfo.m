function [Effectiveness] = CheckEffectiveModelInfo(WfData,StdPressure,EffectiveWaferCondi,EffectiveWaferValue)

    Effectiveness = 0;
    
    StartTime = WfData.StartTime;
    PadCount = WfData.PadCount;
    WaferCount = WfData.WaferCount;
    PadUsedTime = WfData.PadUsedTime;

    Model_StartTime = StdPressure.StartTime;
    Model_PadCount = StdPressure.PadCount;
    Model_WaferCount = StdPressure.WaferCount;
    Model_PadUsedTime = StdPressure.PadUsedTime;

    
    switch EffectiveWaferCondi
        case 0 % None
            Effectiveness = 1;
        case 1 % WaferCount [wf]
            if PadCount == Model_PadCount && WaferCount-Model_WaferCount <= EffectiveWaferValue
                Effectiveness = 1;
            end
        case 2 % PadUsedTime [min]
            if PadCount == Model_PadCount && PadUsedTime-Model_PadUsedTime <= EffectiveWaferValue*60
                Effectiveness = 1;
            end
        case 3 % StartTime [min]
            if etime(StartTime,Model_StartTime) <= EffectiveWaferValue*60
                Effectiveness = 1;
            end
    end