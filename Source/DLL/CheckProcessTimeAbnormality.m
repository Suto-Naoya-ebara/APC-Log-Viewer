function [AbnormalityJudge] = CheckProcessTimeAbnormality(ProcessTime, RefProcessTime, AlarmCondi)

    AbnormalityJudge = 0;

    if AlarmCondi.ProcessTimeUnit==0
        if ProcessTime-RefProcessTime>AlarmCondi.ProcessTimeIncMax || RefProcessTime-ProcessTime>AlarmCondi.ProcessTimeDecMax
            AbnormalityJudge = 1;
        end 
    elseif AlarmCondi.ProcessTimeUnit==1
        if ProcessTime-RefProcessTime>RefProcessTime*AlarmCondi.ProcessTimeIncMax/100 || RefProcessTime-ProcessTime>RefProcessTime*AlarmCondi.ProcessTimeDecMax/100
            AbnormalityJudge = 1;
        end  
    end

end