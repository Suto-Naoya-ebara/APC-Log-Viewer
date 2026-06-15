function [ Err, Warn] = SetGatingResult( TableNumber, JudgeResult,GroupData ,JudgeTime,Source)
%   GETGROUPINFO この関数の概要をここに記述
%   詳細説明をここに記述

    Err = 0;
    Warn = 0;

    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    try
        UpdatedTime = clock();
        GatingResult.JudgeResult = JudgeResult;
        GatingResult.GroupData = GroupData;
        GatingResult.JudgeTime = JudgeTime;
        GatingResult.Source = Source;
        %Save Log File
        [ GatingDataFileName ] = GetGatingDataFileName(TableNumber);
        FileName_GD = [WorkFolder GatingDataFileName];
        if exist(FileName_GD, 'file') == 0
            GatingResults=GatingResult;
            save(FileName_GD, 'UpdatedTime', 'GatingResults');
        else
            GatingResults = load(FileName_GD,'GatingResults');
            GatingResults = GatingResults.GatingResults;
            % GatingResult.Sourceが既に存在するかチェック
            if  numel(GatingResults)
                index = arrayfun(@(x) strcmp(x.Source, Source), GatingResults);  % Sourceと同じ名前のインデックスを検索
                if ~isempty(index) && ismember(1,index)
                    GatingResults(index) = GatingResult;  % 同じ名前のGatingResultを上書きする
                else
                    GatingResults(end + 1) = GatingResult;  % GatingResultsの末尾にGatingResultを追加する
                end
            else
                GatingResults = GatingResult;  % GatingResultsの末尾にstructを追加する
            end
            save(FileName_GD, 'UpdatedTime', 'GatingResults', '-append');
        end
    catch
        Err = 259;
    end