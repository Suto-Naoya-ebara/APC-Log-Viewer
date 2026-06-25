function [ Err, Warn, Judgement, ReturnData, tempMidData] = Sim_JudgeGating( WfData, StdPressCondi, TableNumber )
%   FeedbackPressure : 設定された初期膜厚情報と研磨履歴から最適なエアバック圧力値を計算する
%
%   入力引数：
%       WfData                      ウエハ情報構造体
%           .GroupName                  APCレシピグループ名
%           .PadUsedTime                パッド使用時間[s]
%           .flgFeedback                フィードバック計算をおこなうかのフラグ(0:計算をせずレシピ値を返す、1:Feedback計算をおこなう)
%           .WaferCount
%           .Source
%       StdPressCondi               標準圧力条件構造体
%           .StdPressGroupName          標準圧力グループ名
%           .StdPressSelection          標準圧力設定条件(0:標準圧力更新値, 1:直近で使用した値, 2:標準圧力基準値,3:前回使用パッドの同一使用時間の値)
%           .StdPressAvg                標準圧力計算時使用ウエハ枚数[wfs](StdPressSelection=0の場合のみ有効)
%           .EffectiveWaferCondi
%           .EffectiveWaferValue
%       TableNumber                 制御するテーブル番号
%
%   中間引数:
%       StrDate
%       StartTime
%   出力引数：
%       Err                         エラーコード(正常終了の場合は0を返す)
%       Warn                        ワーニングコード(正常終了の場合は0を返す)
%       FBRecipe                    フィードバックレシピ構造体
%           .PoliTime                   研磨時間[s]
%           .ABP                        エアバッグ圧力[hPa]
%       tempMidData                     計算途中結果構造体(シミュレーション、Debug用に使用)
            
    global MAXBUFSIZE
    %%% 出力パラメータの初期化 
    Err = 0; 
    Warn = [];
    Judgement = [];
    ReturnData = [];
    tempMidData = [];

    StartTime = clock();
    StrDate = datestr(now,'yyyymmddHHMMSSFFF'); 
    [tempErr, WorkFolder] = GetWorkFolder();
    if tempErr ~= 0
        Err = 3;
        return 
    end
    
    %戻り値の仮設定
    NumTable = numel(TableNumber);
    Warn = zeros(NumTable,1);
    Judgement = ones(NumTable,1);
    ReturnData = struct('AppliedPriority', num2cell(ones(NumTable,1)));
    
    for i_table = 1:NumTable
        GroupName_Wf = WfData(i_table).GroupName;
        PadUsedTime_Wf = WfData(i_table).PadUsedTime;
        flgFeedback_Wf = WfData(i_table).flgFeedback;
        WaferCount_Wf = WfData(i_table).WaferCount;
        Source_Wf = WfData(i_table).Source;

        
        [ tempErr, tempWarn, TotalPadInfo ] = GetTotalPadInfo(i_table);
        if tempErr~=0 || tempWarn~=0
            Warn(i_table) = 87;
        end
        TotalPadUsedTime_Wf = TotalPadInfo.PadUsedTime;
        TotalWaferCount_Wf = TotalPadInfo.WaferCount;

        StdPressSelection_Wf = StdPressCondi(i_table).StdPressSelection(1);
        if iscell(StdPressCondi(i_table).StdPressGroupName)
            StdPressGroupName_Wf = StdPressCondi(i_table).StdPressGroupName{1};
        elseif size(StdPressCondi(i_table).StdPressGroupName,1)==numel(StdPressCondi(i_table).StdPressSelection)
            StdPressGroupName_Wf = strtrim(StdPressCondi(i_table).StdPressGroupName(1,:));
        else
            StdPressGroupName_Wf = '';
        end    
        %StdPressAvg_Wf = StdPressCondi(i_table).StdPressAvg(1);
        EffectiveWaferCondi_Wf = StdPressCondi(i_table).EffectiveWaferCondi(1);
        EffectiveWaferValue_Wf = StdPressCondi(i_table).EffectiveWaferValue(1);
        
        StdPressGroupName_Wf=deblank(StdPressGroupName_Wf);
        if isempty(StdPressGroupName_Wf)
            StdPressGroupName_Wf = GroupName_Wf;
        end
        
        tableno =  TableNumber(i_table);

        [ tempErr, tempWarn, GatingCondi ] = GetGatingCondi(GroupName_Wf, tableno);
        if tempErr ~= 0 || tempWarn ~= 0 || isempty(GatingCondi)
            Warn(i_table) = 252; 
            GatingCondi = GetDefaultGatingCondi;
        end

        % Default Gating Data
        GroupData = WfData(i_table);
        JudgeResult = Judgement(i_table);
        JudgeTime = StartTime;
        SetGatingResult(tableno, JudgeResult,GroupData ,JudgeTime,Source_Wf);
            
        [ Err, Warn(i_table) ] = KeyInErrorCheck_JudgeGating(WfData(i_table), StdPressCondi(i_table),tableno);
        
        if flgFeedback_Wf==0 || ~any(ismember(StdPressSelection_Wf,[1,12])) || GatingCondi.NumGatingModel<0 || ~GatingCondi.JudgeGatingFlg
            % GatingData.JudgeResultの更新
            Judgement(i_table)=0;
            JudgeResult = 0;
        else            
            grpindex = arrayfun(@(x) strcmp(x.GroupName, StdPressGroupName_Wf), GroupData);% get the number of same group name list
            
            if isempty(grpindex) || grpindex<=0 %count of groupname is empty
                JudgeResult = 1;
                Judgement(i_table)=1;%wait
            else
                % check the model is avaliable
                %Ref_WfData = GroupData(grpindex);
                
                FileName_SD = [WorkFolder GetTempFileName_SD( tableno )];
                if exist(FileName_SD, 'file') == 0
                    % No SD Data
                    Warn(i_table) = 40; 
                    SetGatingResult(tableno, JudgeResult,GroupData ,JudgeTime,Source_Wf);
                    continue
                end
                tempdata = load(FileName_SD, 'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
                    'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime');
                if any(~isfield(tempdata,{'CalcCondi', 'WaferID', 'ValidFlg', 'GroupName', 'NumStoredData', ...
                    'StartTime', 'PadCount', 'WaferCount', 'PadUsedTime', 'TotalWaferCount', 'TotalPadUsedTime'}))
                    Warn(i_table) = 40;
                    SetGatingResult(tableno, JudgeResult,GroupData ,JudgeTime,Source_Wf);
                    continue
                end
                %CalcCondi = tempdata.CalcCondi;
                NumStoredData = tempdata.NumStoredData;
                if NumStoredData < 1
                    Warn(i_table) = 41; 
                    SetGatingResult(tableno, JudgeResult,GroupData ,JudgeTime,Source_Wf);
                    continue
                elseif NumStoredData <= MAXBUFSIZE
                    tempIndex = NumStoredData:-1:1;
                elseif rem(NumStoredData, MAXBUFSIZE) == 0
                    tempIndex = MAXBUFSIZE:-1:1;
                else
                    tempIndex = [rem(NumStoredData-1, MAXBUFSIZE)+1:-1:1, MAXBUFSIZE:-1:rem(NumStoredData, MAXBUFSIZE)+1];
                end
                
                Model_ValidFlg = tempdata.ValidFlg;
                Model_GroupName = tempdata.GroupName;
                Model_WaferCount = tempdata.WaferCount;
                Model_TotalWaferCount = tempdata.TotalWaferCount;
                Model_PadUsedTime = tempdata.PadUsedTime;
                Model_TotalPadUsedTime = tempdata.TotalPadUsedTime;        
                Model_StartTime = tempdata.StartTime;
                
                switch StdPressSelection_Wf
                    case 1 % UpdateModel
                        switch EffectiveWaferCondi_Wf
                            case 0 % None
                                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1);
                            case 1 % WaferCount
                                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                    & (TotalWaferCount_Wf+WaferCount_Wf)-(Model_TotalWaferCount(tempIndex)+Model_WaferCount(tempIndex))<=EffectiveWaferValue_Wf);
                            case 2 % PadUsedTime
                                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                    & (TotalPadUsedTime_Wf+PadUsedTime_Wf)-(Model_TotalPadUsedTime(tempIndex)+Model_PadUsedTime(tempIndex))<=EffectiveWaferValue_Wf*60);
                            case 3 % StartTime
                                CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                    & etime(repmat(StartTime,numel(tempIndex),1), cell2mat(Model_StartTime(tempIndex)))<=EffectiveWaferValue_Wf*60);
                        end
                    case 12 % UpdateLatestModel
                        %%% ここにGroupName候補抽出処理を追加
                        CandiStdPressGroupName = Model_GroupName(tempIndex);
                        [dmy, index] = unique(CandiStdPressGroupName);
                        % CandiStdPressGroupName = [StdPressGroupName; CandiStdPressGroupName(sort(index))];
                        CandiStdPressGroupName = CandiStdPressGroupName(sort(index));
                        
                        for i_group = 1:numel(CandiStdPressGroupName)
                            StdPressGroupName_Wf=CandiStdPressGroupName{i_group};
                            
                            switch EffectiveWaferCondi_Wf
                                case 0 % None
                                    CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1);
                                case 1 % WaferCount
                                    CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                        & (TotalWaferCount_Wf+WaferCount_Wf)-(Model_TotalWaferCount(tempIndex)+Model_WaferCount(tempIndex))<=EffectiveWaferValue_Wf);
                                case 2 % PadUsedTime
                                    CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                        & (TotalPadUsedTime_Wf+PadUsedTime_Wf)-(Model_TotalPadUsedTime(tempIndex)+Model_PadUsedTime(tempIndex))<=EffectiveWaferValue_Wf*60);
                                case 3 % StartTime
                                    CandiIndex = tempIndex(Model_ValidFlg(tempIndex) == 1 & strcmp(Model_GroupName(tempIndex), StdPressGroupName_Wf) == 1 ...
                                        & etime(repmat(StartTime,numel(tempIndex),1), cell2mat(Model_StartTime(tempIndex)))<=EffectiveWaferValue_Wf*60);
                            end 
                        end
                end
                if numel(CandiIndex)>= GatingCondi.NumGatingModel
                    Judgement(i_table)=0;
                    JudgeResult=0;
                else
                    Judgement(i_table)=1;
                end
            end
        end
        SetGatingResult(tableno, JudgeResult,GroupData ,JudgeTime,Source_Wf);
    end
end

