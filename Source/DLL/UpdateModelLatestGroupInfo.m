function [ Err, Warn, ModelInfo, StdPressGroupName ] = UpdateModelLatestGroupInfo( WfData, StdPressGroupName, StdPressAvg, ...
                        EffectiveWaferCondi, EffectiveWaferValue, FP_WaferID, TableNumber )
%UPDATESTDPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述
    global MAXBUFSIZE
    
    Err = 0; 
    Warn = 0;
    ModelInfo = [];

    GroupName = WfData.GroupName;
    Source = WfData.Source;
    GatingEnabled = WfData.GatingEnabled;
    %%%Gating
    [ dmy, dmy, GatingResult ] = GetGatingResult( TableNumber, GroupName, Source );
    if ~isempty(GatingResult) && GatingEnabled
        StartTime = GatingResult.JudgeTime;
    else     
        StartTime = WfData.StartTime; 
    end
    %%%Gating 
    WaferCount = WfData.WaferCount;
    PadUsedTime = WfData.PadUsedTime;
    TotalWaferCount = WfData.TotalWaferCount;
    TotalPadUsedTime = WfData.TotalPadUsedTime;
    
    [ Err, WorkFolder ] = GetWorkFolder();
    if Err~=0, return, end
    SD_FileName = GetTempFileName_SD( TableNumber );
    
    tempdata = load([WorkFolder SD_FileName], 'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
        'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime');
    if any(~isfield(tempdata,{'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
        'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime'}))
        Err = 1;
        return
    end
    CalcCondi = tempdata.CalcCondi;
    NumStoredData = tempdata.NumStoredData;
    if NumStoredData < 1
        Err = 2; 
        return
    elseif NumStoredData <= MAXBUFSIZE
        tempIndex = NumStoredData:-1:1;
    elseif rem(NumStoredData, MAXBUFSIZE) == 0
        tempIndex = MAXBUFSIZE:-1:1;
    else
        tempIndex = [rem(NumStoredData-1, MAXBUFSIZE)+1:-1:1, MAXBUFSIZE:-1:rem(NumStoredData, MAXBUFSIZE)+1];
    end
    Model_WaferID = tempdata.WaferID;
    Model_ValidFlg = tempdata.ValidFlg;
    Model_GroupName = tempdata.GroupName;
    Model_WaferCount = tempdata.WaferCount;
    Model_TotalWaferCount = tempdata.TotalWaferCount;
    Model_PadUsedTime = tempdata.PadUsedTime;
    Model_TotalPadUsedTime = tempdata.TotalPadUsedTime;            
    Model_StartTime = tempdata.StartTime;
    
    %%% ここにGroupName候補抽出処理を追加
    CandiStdPressGroupName = Model_GroupName(tempIndex);
    [dmy, index] = unique(CandiStdPressGroupName);
    % CandiStdPressGroupName = [StdPressGroupName; CandiStdPressGroupName(sort(index))];
    CandiStdPressGroupName = CandiStdPressGroupName(sort(index));
    
    for i_group = 1:numel(CandiStdPressGroupName)
        StdPressGroupName=CandiStdPressGroupName{i_group};
        
        switch EffectiveWaferCondi
            case 0 % None
                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1);
            case 1 % WaferCount
                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                    & (TotalWaferCount+WaferCount)-(Model_TotalWaferCount(tempIndex)+Model_WaferCount(tempIndex))<=EffectiveWaferValue);
            case 2 % PadUsedTime
                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                    & (TotalPadUsedTime+PadUsedTime)-(Model_TotalPadUsedTime(tempIndex)+Model_PadUsedTime(tempIndex))<=EffectiveWaferValue*60);
            case 3 % StartTime
                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName) == 1 ...
                    & etime(repmat(StartTime,numel(tempIndex),1), cell2mat(Model_StartTime(tempIndex)))<=EffectiveWaferValue*60);
        end

        [ dmy, dmy, CMPModel ] = GetCMPModelAPC(GroupName, TableNumber);
        if ~isempty(CMPModel)
            CMPModel.GroupName = GroupName;
        else
            [ dmy, dmy, CMPModel ] = GetCMPModelAPC(StdPressGroupName, TableNumber);
            if ~isempty(CMPModel)
                CMPModel.GroupName = StdPressGroupName;
            end
        end

        NumAdaptedWafer = 0;
        AdaptedWaferID = cell(StdPressAvg, 1);
        AdaptedWaferCount = NaN * ones(StdPressAvg, 1);
        AdaptedPadUsedTime = NaN * ones(StdPressAvg, 1);
        AdaptedC = cell(1,1,StdPressAvg);
        AdaptedD = cell(1, StdPressAvg);
    %    repmat(struct('C',[],'D',[]),StdPressAvg, 1);
        AdaptedKFactor = cell(1, StdPressAvg);
        for i_candi = CandiIndex
            WaferID = Model_WaferID{i_candi};
            [ SD_WaferDataFileName ] = GetWaferDataFileNameSD(i_candi, TableNumber );
            [ SD_WaferDataName ] = GetWaferDataName( i_candi );
            tempdata2 = load([WorkFolder SD_WaferDataFileName], SD_WaferDataName);
            if ~isfield(tempdata2, SD_WaferDataName)
                continue
            end
            SD_WfData = tempdata2.(SD_WaferDataName);
            PoliCondi=SD_WfData.PoliCondi; 
            PreThickData=SD_WfData.PreThickData;
            PostThickData=SD_WfData.PostThickData;

            if any(strcmp(WaferID, FP_WaferID))
                index = find(strcmp(WaferID, FP_WaferID), 1);
                [ FP_WaferDataFileName ] = GetWaferDataFileNameFP(index, TableNumber );
                [ FP_WaferDataName ] = GetWaferDataName( index );
                tempdata = load([WorkFolder FP_WaferDataFileName], FP_WaferDataName);
                SubtractThick = tempdata.(FP_WaferDataName).SubtractThick;
            else
                SubtractThick = [];
            end
            if isempty(SubtractThick)
                continue
            end

            [ StdPressure, KFactor ] = CalcuStdPressure( PoliCondi, PreThickData, PostThickData, CalcCondi, SubtractThick, CMPModel );
            if ~isempty(StdPressure) && isempty(CMPModel)==isempty(KFactor)
                NumAdaptedWafer = NumAdaptedWafer+1;
                AdaptedWaferID{NumAdaptedWafer} = WaferID;
                AdaptedWaferCount(NumAdaptedWafer) = Model_WaferCount(i_candi);
                AdaptedPadUsedTime(NumAdaptedWafer) = Model_PadUsedTime(i_candi);
                AdaptedC{NumAdaptedWafer} = StdPressure.C;
                AdaptedD{NumAdaptedWafer} = StdPressure.D;
                AdaptedKFactor{NumAdaptedWafer} = KFactor;
            end
            if NumAdaptedWafer>=StdPressAvg
                break
            end
        end
        if NumAdaptedWafer>0
            ModelInfo.WaferID = AdaptedWaferID(1:NumAdaptedWafer);
            ModelInfo.WaferCount = AdaptedWaferCount(1:NumAdaptedWafer);
            ModelInfo.PadUsedTime = AdaptedPadUsedTime(1:NumAdaptedWafer);
            ModelInfo.CMPModel = CMPModel;
            ModelInfo.StdPressInfo.C = mean(cell2mat(AdaptedC(1:NumAdaptedWafer)), 3);
            ModelInfo.StdPressInfo.D = mean(cell2mat(AdaptedD(1:NumAdaptedWafer)), 2);
            ModelInfo.KFactor = mean(cell2mat(AdaptedKFactor(1:NumAdaptedWafer)),2);
            break
        end
    end
end

