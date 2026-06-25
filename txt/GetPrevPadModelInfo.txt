function [ Err, Warn, ModelInfo ] = GetPrevPadModelInfo(WfData, StdPressGroupName, StdPressAvg, EffectiveWaferCondi, EffectiveWaferValue,  CalcCondi, TableNumber )
%   GetPrevPadStdPressure この関数の概要をここに記述
%   詳細説明をここに記述
    global MAXBUFSIZE

    Err = 0;
    Warn = 0;
    ModelInfo = [];

    GroupName = WfData.GroupName;
    StartTime = WfData.StartTime;
    WaferCount = WfData.WaferCount;
    PadUsedTime = WfData.PadUsedTime;
    PadCount = WfData.PadCount;
    NumExclude = -1;
    
    [ dmy, dmy, CMPModel ] = GetCMPModelAPC(GroupName, TableNumber);
    if ~isempty(CMPModel)
        CMPModel.GroupName = GroupName;
    else
        [ dmy, dmy, CMPModel ] = GetCMPModelAPC(StdPressGroupName, TableNumber);
        if ~isempty(CMPModel)
            CMPModel.GroupName = StdPressGroupName;
        end
    end
    
    [ FileName_SD ] = GetTempFileName_SD( TableNumber );
    while 1
        if NumExclude == -1
            [ Err, WorkFolder ] = GetWorkFolder();
            if Err~=0, return, end
            LogFileName = [WorkFolder FileName_SD];
        else
            [ Err, Warn, WorkFolder ] = GetOldLogFolderName( TableNumber, NumExclude );
            if Err ~= 0 || Warn ~= 0, return, end
            LogFileName = [WorkFolder FileName_SD];
        end
        if ~exist(LogFileName, 'file')
            NumExclude = NumExclude + 1;
            continue
        end
            
        tempdata = load(LogFileName, 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
            'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime');
        NumStoredData = tempdata.NumStoredData;
        if NumStoredData < 1, Err = 2; end
    
        if NumStoredData <= MAXBUFSIZE
            tempIndex = 1:NumStoredData;
        else
            tempIndex = 1:MAXBUFSIZE;
        end
        Model_WaferID = tempdata.WaferID(tempIndex);
        Model_ValidFlg = tempdata.ValidFlg(tempIndex);
        Model_GroupName = tempdata.GroupName(tempIndex);
        Model_PadCount = tempdata.PadCount(tempIndex);
    
        UniqPadCount = sort(unique(Model_PadCount), 'descend');
        CandiIndex = [];
        for i_pad = UniqPadCount
            if i_pad ~= PadCount
                switch EffectiveWaferCondi
                    case 0 % None
                        CandiIndex = tempIndex(Model_ValidFlg == 1 & strcmp(Model_GroupName, StdPressGroupName) == 1 ...
                            & Model_PadCount==i_pad);
                    case 1 % WaferCount
                        Model_WaferCount = tempdata.WaferCount(tempIndex);
                        CandiIndex = tempIndex(Model_ValidFlg == 1 & strcmp(Model_GroupName, StdPressGroupName) == 1 ...
                            & Model_PadCount==i_pad ...
                            & abs(WaferCount-Model_WaferCount)<=EffectiveWaferValue);
                    case 2 % PadUsedTime
                        Model_PadUsedTime = tempdata.PadUsedTime(tempIndex);
                        CandiIndex = tempIndex(Model_ValidFlg == 1 & strcmp(Model_GroupName, StdPressGroupName) == 1 ...
                            & Model_PadCount==i_pad ...
                            & abs(PadUsedTime-Model_PadUsedTime) <= EffectiveWaferValue*60);
                    case 3 % StartTime
                        Model_StartTime = tempdata.StartTime(tempIndex);
                        CandiIndex = tempIndex(Model_ValidFlg == 1 & strcmp(Model_GroupName, StdPressGroupName) == 1 ...
                            & Model_PadCount==i_pad ...
                            & etime(cell2mat(Model_StartTime),StartTime)<=EffectiveWaferValue*60);
                end

                if isempty(CandiIndex) ~= 1
                    PadUsedTimeList = tempdata.PadUsedTime(CandiIndex);
                    [PrevIndex, index] = sort(abs(PadUsedTimeList-PadUsedTime));
                    CandiIndex = CandiIndex(index);

                    NumAdaptedWafer = 0;
                    AdaptedWaferID = cell(StdPressAvg, 1);
                    AdaptedC = cell(1,1,StdPressAvg);
                    AdaptedD = cell(1, StdPressAvg);
                    AdaptedKFactor = cell(1, StdPressAvg);
                    for i_data = CandiIndex
                        WaferID = Model_WaferID{i_data};
                        [ SD_WaferDataFileName ] = GetWaferDataFileNameSD(i_data, TableNumber );
                        [ SD_WaferDataName ] = GetWaferDataName( i_data );
                        SD_tempdata = load([WorkFolder SD_WaferDataFileName], SD_WaferDataName);
                        SD_WaferData = SD_tempdata.(SD_WaferDataName);
                        PoliCondi = SD_WaferData.PoliCondi; 
                        PreThickData = SD_WaferData.PreThickData;
                        PostThickData = SD_WaferData.PostThickData;
                        
                        [ FP_WaferDataFileName ] = GetWaferDataFileNameFP(i_data, TableNumber );
                        [ FP_WaferDataName ] = GetWaferDataName( i_data );
                        FP_tempdata = load([WorkFolder FP_WaferDataFileName], FP_WaferDataName);
                        if isfield(FP_tempdata, FP_WaferDataName) && isfield(FP_tempdata.(FP_WaferDataName), 'SubtractThick')
                            SubtractThick = FP_tempdata.(FP_WaferDataName).SubtractThick;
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
                        ModelInfo.CMPModel = CMPModel;
                        ModelInfo.StdPressInfo.C = mean(cell2mat(AdaptedC(1:NumAdaptedWafer)), 3);
                        ModelInfo.StdPressInfo.D = mean(cell2mat(AdaptedD(1:NumAdaptedWafer)), 2);
                        ModelInfo.KFactor = mean(cell2mat(AdaptedKFactor(1:NumAdaptedWafer)),2);
                        return
                    end
                end
            end
        end

        NumExclude = NumExclude + 1;
    end
end

