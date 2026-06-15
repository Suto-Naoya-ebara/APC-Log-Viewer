function [Abnormality] = CheckRemProfAbnormality(StdPressInfo, KFactor, RefStdPressInfo, RefKFactor, AlarmCondi)

    Abnormality = 0;

    NumArea = size(StdPressInfo.C, 2);
    NumArealessPt = size(RefKFactor, 1);
    
    if NumArea>0 
        AbnormalAreaCount = numel(find(diag(StdPressInfo.C)-diag(RefStdPressInfo.C) > diag(RefStdPressInfo.C) * AlarmCondi.RemProfIncMax/100 ...
            | diag(RefStdPressInfo.C)-diag(StdPressInfo.C) > diag(RefStdPressInfo.C) * AlarmCondi.RemProfDecMax/100));
        if AlarmCondi.RemProfAbnormalAreaCountMax > 0
            Abnormality = AbnormalAreaCount>=AlarmCondi.RemProfAbnormalAreaCountMax;
        end
    end
    
    if Abnormality == 0 && NumArealessPt > 0
        AbnormalArealessPtCount = numel(find(KFactor-RefKFactor > RefKFactor * AlarmCondi.RemProfIncMax/100 ...
            | RefKFactor-KFactor > RefKFactor * AlarmCondi.RemProfDecMax/100));
        if AlarmCondi.RemProfAbnormalArealessPtCountMax > 0
            Abnormality = AbnormalArealessPtCount>=AlarmCondi.RemProfAbnormalArealessPtCountMax;
        end
    end

end