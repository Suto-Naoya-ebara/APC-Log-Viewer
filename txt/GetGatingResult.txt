function [ Err, Warn, GatingResult ] = GetGatingResult( TableNumber, GroupName ,Source)
%   GETGROUPINFO この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 0;
    Warn = 0;
    GatingResult = [];
    
    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return, end
    try
        [ GatingDataFileName ] = GetGatingDataFileName(TableNumber);
        FileName_GD = [WorkFolder GatingDataFileName];
    
        if exist(FileName_GD, 'file') == 0
            Warn = 250;
        else
            GatingResults = load(FileName_GD);
            GatingResults = GatingResults.GatingResults;
            % GatingResult.Sourceが既に存在するかチェック
            if  numel(GatingResults)
                index = arrayfun(@(x) strcmp(x.Source, Source), GatingResults);  % Sourceと同じ名前のインデックスを検索
                if ~isempty(index) && ismember(1,index) && strcmp(GatingResults(index).GroupData.GroupName ,GroupName)
                        GatingResult = GatingResults(index);  % 同じ名前のGatingResultを上書きする
                else
                    Warn = 251;% Need Check
                end
            else
                Warn = 251;% Need Check
            end
        end
    catch
        Warn=259;
    end