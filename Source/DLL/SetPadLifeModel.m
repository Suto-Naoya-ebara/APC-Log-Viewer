function [ Err, Warn, PadLifeModelToSave ] = SetPadLifeModel( GroupName, PadLifeModel, TableNumber )
% SetPadLifeModel Saves PadLifeModel to GroupInfo or an external .mat file.
%
%   Input args:
%       GroupName   : APC recipe group name 
%       PadLifeModel: Struct containing model data or path
%       TableNumber : Table Number (1-4)
%
%   Output args:
%       Err         : Error Code (0: Success)
%       Warn        : Warning Code
%       PadLifeModelToSave : The actual data saved to GroupInfo (Path struct or full data)

    Err = 0;
    Warn = 0;
    PadLifeModelToSave = [];

    % 1. Validation: Check for NaNs in Removal Rate data
    if ~isempty(PadLifeModel) && isfield(PadLifeModel, 'ThickData')
        for i = 1:length(PadLifeModel.ThickData)
            item = PadLifeModel.ThickData{i};
            if isstruct(item) && isfield(item, 'RemRate')
                if any(isnan(item.RemRate(:)))
                    Err = -1;
                    return;
                end
            end
        end
    end

    % 2. Retrieve existing data and environment paths
    [Err, Warn, OriginPadLifeModel] = GetPadLifeModel(GroupName, TableNumber);
    if Err ~= 0, return; end

    [Err, WorkFolder] = GetWorkFolder();
    if Err ~= 0, return; end
    
    SubFolder = GetGroupInfoDetailFolder('PadLifeModel', TableNumber);
    PadLifeModelFolder = [WorkFolder SubFolder];
    TargetFilePath = [PadLifeModelFolder GroupName '.mat'];

    % 3. Determine Storage Mode (New Version vs. Old Version)
    % 0: Not exist Field, -1: Column missing, -2: File error
    % 1, 2, 3: Success states for New Version structure
    FieldStatus = CheckGroupInfoFieldName('PadLifeModel', 'PadLifeModelPath', TableNumber);
    IsNewVersionMode = (FieldStatus > 0);

    % 4. Transition Logic
    
    if isempty(PadLifeModel)
        % CASE: Input is empty -> Clean up
        if IsNewVersionMode
            % If it's new version, we must delete the physical file associated with this group
            if isstruct(OriginPadLifeModel) && isfield(OriginPadLifeModel, 'PadLifeModelPath')
                if exist(OriginPadLifeModel.PadLifeModelPath, 'file')
                    delete(OriginPadLifeModel.PadLifeModelPath);
                end
            elseif exist(TargetFilePath, 'file')
                % Fallback: delete file based on group name if path field was missing in origin
                delete(TargetFilePath);
            end
        end
        PadLifeModelToSave = [];

    else
        % CASE: Input is not empty -> Save data
        if IsNewVersionMode
            % Ensure directory exists
            if ~exist(PadLifeModelFolder, 'dir')
                mkdir(PadLifeModelFolder);
            end

            % Check for path mismatch: 
            % If the input struct already has a path different from our TargetFilePath,
            % we should delete the old file to prevent "ghost" files on the disk.
            if isfield(OriginPadLifeModel, 'PadLifeModelPath')
                ExistingPath = OriginPadLifeModel.PadLifeModelPath;
                if ~isempty(ExistingPath) && ~strcmp(ExistingPath, TargetFilePath)
                    if exist(ExistingPath, 'file')
                        delete(ExistingPath);
                    end
                end
            end
            %PadLifeModel=load(PadLifeModel.PadLifeModelPath);
            % Force the path to match the current GroupName and save
            PadLifeModel.PadLifeModelPath = TargetFilePath;

            % Save full structure to disk
            save(TargetFilePath, '-struct', 'PadLifeModel');

            % Prepare the pointer (path only) for the GroupInfo database
            PadLifeModelToSave = struct('PadLifeModelPath', TargetFilePath);
        else
            % Old version: Save the full struct directly into the database
            PadLifeModelToSave = PadLifeModel;
        end
    end

    % 5. Update the main GroupInfo database
    [ Err, Warn ] = SetGroupInfo( GroupName, 'PadLifeModel', PadLifeModelToSave, TableNumber );

end