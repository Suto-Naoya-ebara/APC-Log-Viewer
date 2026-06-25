function ErrorListWindow(TableNumber, GroupName, WorkFolder)
%ERRORLISTWINDOW Display wafers where AppliedPriority is not 1
%
% Usage:
%   ErrorListWindow(TableNumber, GroupName, WorkFolder)
%
% Input:
%   TableNumber - Table number
%   GroupName   - Group name to filter
%   WorkFolder  - Work folder path

    % Default values
    if nargin < 1
        TableNumber = 1;
    end
    if nargin < 2
        GroupName = '';
    end
    if nargin < 3
        WorkFolder = pwd;
    end

    % Add trailing slash if needed
    if ~isempty(WorkFolder)
        if WorkFolder(end) ~= '\' && WorkFolder(end) ~= '/'
            WorkFolder = [WorkFolder '\'];
        end
    end

    %% Create Figure
    figWidth = 140;
    figHeight = 30;

    hFig = figure('Name', 'Error List - AppliedPriority Not 1', ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none', ...
        'Units', 'characters', ...
        'Position', [10 5 figWidth figHeight], ...
        'Resize', 'on', ...
        'Tag', 'ErrorListWindow');

    %% Store parameters in figure UserData
    userData.TableNumber = TableNumber;
    userData.GroupName = GroupName;
    userData.WorkFolder = WorkFolder;
    set(hFig, 'UserData', userData);

    %% Create Header Text
    headerStr = 'StartTime            	WaferID      	Error	Warn	Priority	LotName';
    CreateControl('text', hFig, [2 figHeight-3 figWidth-4 1.5], ...
        'text_header', headerStr, [], []);

    %% Create Listbox (with scrollbars automatically)
    hListbox = uicontrol(hFig, 'Style', 'listbox', ...
        'Units', 'characters', ...
        'Position', [2 4 figWidth-4 figHeight-7], ...
        'Tag', 'listbox_errors', ...
        'String', {}, ...
        'FontName', 'FixedWidth', ...
        'FontSize', 9, ...
        'BackgroundColor', 'white', ...
        'Max', 2);

    %% Create Buttons
    btnWidth = 15;
    btnHeight = 2;
    btnY = 1;

    CreateControl('pushbutton', hFig, [2 btnY btnWidth btnHeight], ...
        'btn_refresh', 'Refresh', [], ...
        {@Callback_Refresh, hFig});

    CreateControl('pushbutton', hFig, [2+btnWidth+2 btnY btnWidth btnHeight], ...
        'btn_export', 'Export', [], ...
        {@Callback_Export, hFig});

    CreateControl('pushbutton', hFig, [figWidth-btnWidth-2 btnY btnWidth btnHeight], ...
        'btn_close', 'Close', [], ...
        {@Callback_Close, hFig});

    %% Search and Display
    SearchAndDisplay(hFig);

end

%% ========== CALLBACK FUNCTIONS ==========

function Callback_Refresh(hObject, eventdata, hFig)
    SearchAndDisplay(hFig);
end

function Callback_Close(hObject, eventdata, hFig)
    delete(hFig);
end

function Callback_Export(hObject, eventdata, hFig)
    ExportToFile(hFig);
end

%% ========== SEARCH FUNCTION ==========

function SearchAndDisplay(hFig)
%SEARCHANDDISPLAY Search FP data and display results

    % Get parameters
    userData = get(hFig, 'UserData');
    TableNumber = userData.TableNumber;
    GroupName = userData.GroupName;
    WorkFolder = userData.WorkFolder;

    % Get listbox handle
    hListbox = findobj(hFig, 'Tag', 'listbox_errors');

    % Initialize result list
    resultList = {};

    %% Load FP index file
    FP_FileName = [WorkFolder GetTempFileName_FP(TableNumber)];

    if exist(FP_FileName, 'file') == 0
        resultList{1} = 'FeedbackPressure data file not found.';
        set(hListbox, 'String', resultList, 'Value', 1);
        return;
    end

    try
        tempFP = load(FP_FileName);
    catch
        resultList{1} = 'Failed to load FeedbackPressure data file.';
        set(hListbox, 'String', resultList, 'Value', 1);
        return;
    end

    % Get NumStoredData
    if ~isfield(tempFP, 'NumStoredData')
        resultList{1} = 'No stored data found.';
        set(hListbox, 'String', resultList, 'Value', 1);
        return;
    end
    NumStoredData = tempFP.NumStoredData;

    % Get arrays from index file
    FP_GroupName = GetFieldSafe(tempFP, 'GroupName', {});
    FP_LotName = GetFieldSafe(tempFP, 'LotName', {});
    FP_StartTime = GetFieldSafe(tempFP, 'StartTime', {});
    FP_WaferID = GetFieldSafe(tempFP, 'WaferID', {});

    %% Search through all data
    errorCount = 0;

    for idx = 1:NumStoredData

        % Filter by GroupName
        if ~isempty(GroupName)
            if idx <= numel(FP_GroupName)
                if ~strcmp(FP_GroupName{idx}, GroupName)
                    continue;
                end
            end
        end

        % Load wafer data file
        waferData = LoadWaferDataFP(TableNumber, WorkFolder, idx);

        if isempty(waferData)
            continue;
        end

        % Get AppliedPriority
        appliedPriority = NaN;
        if isfield(waferData, 'MidData')
            if isfield(waferData.MidData, 'AppliedPriority')
                appliedPriority = waferData.MidData.AppliedPriority;
            end
        end

        % Skip if AppliedPriority is 1 or NaN
        if isnan(appliedPriority) || appliedPriority == 1
            continue;
        end

        % Get StartTime
        startTime = '';
        if idx <= numel(FP_StartTime)
            if isnumeric(FP_StartTime(idx)) && FP_StartTime(idx) > 0
                startTime = datestr(FP_StartTime(idx), 'yyyy/mm/dd HH:MM:SS');
            elseif iscell(FP_StartTime) && ~isempty(FP_StartTime{idx})
                startTime = FP_StartTime{idx};
            end
        end

        % Get WaferID
        waferID = '';
        if isfield(waferData, 'WaferID')
            waferID = waferData.WaferID;
        elseif isfield(waferData, 'PreThickData')
            if isfield(waferData.PreThickData, 'WaferID')
                waferID = waferData.PreThickData.WaferID;
            end
        elseif idx <= numel(FP_WaferID)
            waferID = FP_WaferID{idx};
        end

        % Get Error and Warning
        errorVal = 0;
        warnVal = 0;
        if isfield(waferData, 'Result')
            if isfield(waferData.Result, 'Error')
                errorVal = waferData.Result.Error;
            end
            if isfield(waferData.Result, 'Warning')
                warnVal = waferData.Result.Warning;
            end
        end

        % Get LotName
        lotName = '';
        if idx <= numel(FP_LotName)
            if iscell(FP_LotName)
                lotName = FP_LotName{idx};
            end
        end

        % Format line with tabs
        lineStr = sprintf('%s\t%s\t%d\t%d\t%d\t%s', ...
            PadString(startTime, 20), ...
            PadString(waferID, 12), ...
            errorVal, warnVal, appliedPriority, lotName);

        errorCount = errorCount + 1;
        resultList{errorCount} = lineStr;
    end

    %% Update listbox
    if errorCount == 0
        resultList{1} = 'No wafers found with AppliedPriority not equal to 1.';
    end

    set(hListbox, 'String', resultList, 'Value', 1);

    % Update title with count
    titleStr = sprintf('Error List - AppliedPriority Not 1 (%d found)', errorCount);
    set(hFig, 'Name', titleStr);

end

%% ========== HELPER FUNCTIONS ==========

function waferData = LoadWaferDataFP(TableNumber, WorkFolder, idx)
%LOADWAFERDATAFP Load wafer data from FP file

    waferData = [];

    try
        fileName = [WorkFolder GetWaferDataFileNameFP(idx, TableNumber)];

        if exist(fileName, 'file') == 0
            return;
        end

        dataName = GetWaferDataName(idx);
        tempData = load(fileName, dataName);

        if isfield(tempData, dataName)
            waferData = tempData.(dataName);
        end
    catch
        waferData = [];
    end
end

function value = GetFieldSafe(structure, fieldName, defaultValue)
%GETFIELDSAFE Get field value safely

    if isfield(structure, fieldName)
        value = structure.(fieldName);
    else
        value = defaultValue;
    end
end

function outStr = PadString(inStr, len)
%PADSTRING Pad string to fixed length

    if isempty(inStr)
        inStr = '';
    end

    if length(inStr) >= len
        outStr = inStr(1:len);
    else
        outStr = [inStr repmat(' ', 1, len - length(inStr))];
    end
end

%% ========== EXPORT FUNCTION ==========

function ExportToFile(hFig)
%EXPORTTOFILE Export list to text file

    hListbox = findobj(hFig, 'Tag', 'listbox_errors');
    listContent = get(hListbox, 'String');

    if isempty(listContent)
        msgbox('No data to export.', 'Export', 'warn');
        return;
    end

    % Get save file name
    [fileName, pathName] = uiputfile('*.txt', 'Save Error List');

    if isequal(fileName, 0)
        return;
    end

    fullPath = [pathName fileName];

    try
        fid = fopen(fullPath, 'w');

        if fid == -1
            msgbox('Cannot create file.', 'Error', 'error');
            return;
        end

        % Write header
        fprintf(fid, 'StartTime\tWaferID\tError\tWarning\tAppliedPriority\tLotName\n');
        fprintf(fid, '%s\n', repmat('-', 1, 70));

        % Write data
        for i = 1:numel(listContent)
            fprintf(fid, '%s\n', listContent{i});
        end

        fclose(fid);

        msgbox(['Exported to: ' fullPath], 'Export Complete');

    catch ME
        msgbox(['Export failed: ' ME.message], 'Error', 'error');
    end
end