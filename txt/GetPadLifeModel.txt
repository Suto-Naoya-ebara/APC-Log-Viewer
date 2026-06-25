function [ Err, Warn, PadLifeModel ] = GetPadLifeModel(GroupName, TableNumber)
%   GETLATESTINIAREATHICK この関数の概要をここに記述
%   詳細説明をここに記述
    Err = 0;
    Warn = 0;
    PadLifeModel = [];
        
    [ Err, Warn, tempPadLifeModel ] = GetGroupInfo( TableNumber, 'PadLifeModel', GroupName );
    if ~isempty(tempPadLifeModel)  && isstruct(tempPadLifeModel) && ...
            isfield(tempPadLifeModel, 'PadLifeModelPath') && ...
            ischar(tempPadLifeModel.PadLifeModelPath) && ~isempty(tempPadLifeModel.PadLifeModelPath)

            if exist(tempPadLifeModel.PadLifeModelPath, 'file') && ...
                strcmp(tempPadLifeModel.PadLifeModelPath(end-3:end), '.mat')
                PadLifeModel = load(tempPadLifeModel.PadLifeModelPath);
            else
                PadLifeModel = [];
            end
    else
        PadLifeModel = tempPadLifeModel;%empty or version<1.0.23
    end
end

