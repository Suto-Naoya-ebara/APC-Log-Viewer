function [out_Err, out_Warn, out_Judgement, out_ReturnData] = JudgeGating(in_WfData, in_StdPressCondi, in_TableNumber)
%JUDGEGATING この関数の概要をここに記述
%   詳細説明をここに記述
    global g_MidData

    out_Err = 0; 
    out_Warn = 0;
    out_Judgement = [];
    out_ReturnData = [];

    try
        StartTime = clock();
        StrDate = datestr(now,'yyyymmddHHMMSSFFF'); 
        [Err, WorkFolder] = GetWorkFolder(); 
             
        if Err == 0    
            if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0            
                InputFileName = [WorkFolder 'Debug1\AirbagPressAPC\JudgeGating-In_' StrDate '.mat'];
                save(InputFileName, 'in_WfData', 'in_StdPressCondi', 'in_TableNumber');
                
                OutputSetFileName = [WorkFolder 'Debug1\AirbagPressAPC\AutoOutFile.ini'];
                if ExistSectionInInifile('JudgeGating', OutputSetFileName)
                    [Err , temp_Err, nSize] = ReadInifile( 'JudgeGating', 'out_Err', OutputSetFileName, 'number');
                    if Err == 0
                         out_Err = temp_Err;
                    end
                    [Err , temp_Warn, nSize] = ReadInifile( 'JudgeGating', 'out_Warn', OutputSetFileName, 'number');
                    if Err == 0
                         out_Warn = temp_Warn;
                    end
    
                    [Err , temp_Judgement, nSize] = ReadInifile( 'JudgeGating', 'out_Judgement', OutputSetFileName, 'number');
                    if Err == 0
                         out_Judgement = temp_Judgement;
                    end
    
                    [Err , temp_AppliedPriority, nSize] = ReadInifile( 'JudgeGating', 'AppliedPriority', OutputSetFileName, 'number');
                    if Err == 0
                         out_ReturnData = repmat(struct('AppliedPriority', NaN), numel(temp_AppliedPriority), 1);
                         for idx = 1:numel(temp_AppliedPriority)
                             out_ReturnData(idx).AppliedPriority = temp_AppliedPriority(idx);
                         end
                    end
    
                    if out_Err ~= 0
                        OutputFileName = [WorkFolder 'Debug1\AirbagPressAPC\JudgeGating-Error_' StrDate '.mat'];
                    else
                        OutputFileName = [WorkFolder 'Debug1\AirbagPressAPC\JudgeGating-Out_' StrDate '.mat'];
                    end
                    save(OutputFileName, 'out_Err', 'out_Warn', 'out_Judgement', 'out_ReturnData');
    
                    return
                end
            end
            if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
                InputFileName = [WorkFolder 'Debug\AirbagPressAPC\JudgeGating-In_' StrDate '.mat'];
                save(InputFileName, 'in_WfData', 'in_StdPressCondi', 'in_TableNumber');
            end
        end
        
        %%% 入力値のDeep Copy
        WfData = Clone(in_WfData);
        StdPressCondi = Clone(in_StdPressCondi);
        TableNumber = Clone(in_TableNumber);
        
        [out_Err, out_Warn, out_Judgement, out_ReturnData, MidData] = Sim_JudgeGating(WfData, StdPressCondi, TableNumber);
        
        g_MidData = MidData;
        
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            in_TableNumber_concatenated = '';
            for i = 1:length(in_TableNumber)
                in_TableNumber_concatenated = strcat(in_TableNumber_concatenated, num2str(in_TableNumber(i)));
            end
    
            out_Judgement_concatenated = '';
            for i = 1:length(out_Judgement)
                out_Judgement_concatenated = strcat(out_Judgement_concatenated,  num2str(out_Judgement(i)));
            end
    
    
            if isfield(in_WfData, 'Source') && numel(in_WfData)>0 && ~isempty(in_WfData(1).Source)
                Source = ['_' in_WfData(1).Source '_' in_TableNumber_concatenated '_' out_Judgement_concatenated];
            else
                Source = ['_Unknown_' in_TableNumber_concatenated '_' out_Judgement_concatenated];
            end
            OutputFileName = [WorkFolder 'Debug\AirbagPressAPC\JudgeGating-Out_' StrDate Source '.mat'];
            CalcuTime = clock()-StartTime;
            JudgeTime = StrDate;
            save(OutputFileName, 'out_Err', 'out_Warn', 'out_Judgement', 'out_ReturnData', 'MidData','CalcuTime', 'JudgeTime')
        end
    catch ME % 未作成
        out_Err = 259;
        if exist('ME', 'var') ~= 0 && exist('WorkFolder', 'var') ~= 0
            if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
                save([WorkFolder 'Debug\AirbagPressAPC\JudgeGating-Error(' num2str(out_Err) ')_' StrDate '.mat'], ...
                    'ME');
            end
        end
    end    
end

