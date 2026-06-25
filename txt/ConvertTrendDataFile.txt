function [Err, Warn] = ConvertTrendDataFile(TableNumber, WorkFolder)
%CONVERTTRENDDATAFILE Convert TrendData file to add new fields
%
% Usage:
%   [Err, Warn] = ConvertTrendDataFile(TableNumber)
%   [Err, Warn] = ConvertTrendDataFile(TableNumber, WorkFolder)

    Err = 0;
    Warn = 0;
    strDate = datestr(now, 'yyyymmddHHMMSS');
    
    %% Step 1: Get WorkFolder
    if nargin < 2
        [ErrWork, WorkFolder] = GetWorkFolder();
        if ErrWork ~= 0
            Err = 1;
            return
        end
    end
    % R2007b compat: Use explicit concatenation or check chars
    if WorkFolder(end) ~= '\' && WorkFolder(end) ~= '/'
        WorkFolder = [WorkFolder '\'];
    end

    %% Step 2: Load TrendData file
    TrendDataFileName = [WorkFolder GetTrendDataFileName(TableNumber)];
    if exist(TrendDataFileName, 'file') == 0, Err = 2; return; end

    try
        trendData = load(TrendDataFileName);
    catch
        Err = 3; return;
    end

    %% Step 2.5: Check if conversion is needed
    defData = GetDefaultTrendData();
    defaultFields = fieldnames(defData);
    currentFields = fieldnames(trendData);
    
    missingFields = setdiff(defaultFields, currentFields);

    % No missing fields (Current >= Default) -> SKIP
    if isempty(missingFields)
        return;
    end

    %% Step 3: Get Data Info
    [bufSize, numStoredData] = GetBufferInfo(trendData);
    
    if isfield(trendData, 'WaferID')
        Trend_WaferID = trendData.WaferID;
    else
        Trend_WaferID = cell(bufSize, 1);
    end

    %% Step 4: Create backup
    backupFileName = [TrendDataFileName(1:end-4) '_BU' strDate '.mat'];
    try
        copyfile(TrendDataFileName, backupFileName);
    catch
        Err = 4;
        return
    end

    %% Step 5: Load SD and FP data
    [SD_WaferCount, SD_ModelCount, FP_ModelCount, FP_AppliedPriority, ...
     FP_ErrCode, FP_refID, FP_PredictErr] = LoadExternalData(...
        TableNumber, WorkFolder, Trend_WaferID, bufSize, numStoredData);

    %% Step 6: Create new data structure
    newData = CreateNewTrendData(trendData, bufSize, numStoredData, ...
        SD_WaferCount, SD_ModelCount, FP_AppliedPriority, ...
        FP_ErrCode, FP_refID, FP_PredictErr);

    %% Step 7: Save new data
    try
        save(TrendDataFileName, '-struct', 'newData');
    catch
        Err = 5;
        return
    end

    %% Step 8: Delete backup if no changes
    if CompareStructs(newData, trendData)
        delete(backupFileName);
    end
end

%% ========== Main Helper Function (R2007b Compatible) ==========

function [SD_WaferCount, SD_ModelCount, FP_ModelCount, FP_AppliedPriority, ...
          FP_ErrCode, FP_refID, FP_PredictErr] = LoadExternalData(...
    TableNumber, WorkFolder, Trend_WaferID, bufSize, numStoredData)

    % Initialize outputs
    SD_WaferCount = zeros(bufSize, 1);
    SD_ModelCount = zeros(bufSize, 1);
    FP_ModelCount = zeros(bufSize, 1);
    FP_AppliedPriority = NaN(bufSize, 1);
    
    FP_ErrCode = NaN(bufSize, 1);
    FP_refID = cell(bufSize, 1);
    FP_PredictErr = NaN(bufSize, 1); % Initialize as NaN scalar array
    
    limit = min(numStoredData, numel(Trend_WaferID));
    if limit == 0, return; end

    %% 1. Load SD file
    SD_FileName = [WorkFolder GetTempFileName_SD(TableNumber)];
    SD_WaferID = {};
    SD_WaferCountData = [];

    if exist(SD_FileName, 'file') ~= 0
        try
            tempSD = load(SD_FileName, 'WaferID', 'WaferCount');
            if isfield(tempSD, 'WaferID')
                SD_WaferID = tempSD.WaferID; 
                SD_WaferID = SanitizeWaferIDs(SD_WaferID);
            end
            if isfield(tempSD, 'WaferCount'), SD_WaferCountData = tempSD.WaferCount; end
        catch
        end
    end

    %% 2. Load FP file
    FP_FileName = [WorkFolder GetTempFileName_FP(TableNumber)];
    FP_WaferID = {};
    
    if exist(FP_FileName, 'file') ~= 0
        try
            tempFP = load(FP_FileName, 'WaferID');
            if isfield(tempFP, 'WaferID')
                FP_WaferID = tempFP.WaferID; 
                FP_WaferID = SanitizeWaferIDs(FP_WaferID);
            end
        catch
        end
    end
    
    %% 3. Prepare Lookups
    validSDKeys = {};
    validSDValues = [];
    
    if ~isempty(SD_WaferID)
        [uSD, uIdx] = unique(SD_WaferID, 'last');
        validMask = ~strcmp(uSD, '');
        if any(validMask)
            validSDKeys = uSD(validMask);
            validSDValues = uIdx(validMask);
        end
    end
    
    validFPKeys = {};
    validFPValues = [];
    
    if ~isempty(FP_WaferID)
        [uFP, uIdx] = unique(FP_WaferID, 'last');
        validMask = ~strcmp(uFP, '');
        if any(validMask)
            validFPKeys = uFP(validMask);
            validFPValues = uIdx(validMask);
        end
    end

    %% 4. Match Trend Data
    targetIDs = Trend_WaferID(1:limit);
    targetIDs = SanitizeWaferIDs(targetIDs);
    
    if ~isempty(validSDKeys)
        [tf, loc] = ismember(targetIDs, validSDKeys);
        foundIndices = find(tf); 
        matchedIndicesInSD = validSDValues(loc(foundIndices));
        SD_ModelCount(foundIndices) = matchedIndicesInSD;
        validMaskWC = matchedIndicesInSD <= numel(SD_WaferCountData);
        dstIndices = foundIndices(validMaskWC);
        srcIndices = matchedIndicesInSD(validMaskWC);
        SD_WaferCount(dstIndices) = SD_WaferCountData(srcIndices);
    end
    
    if ~isempty(validFPKeys)
        [tf, loc] = ismember(targetIDs, validFPKeys);
        foundIndices = find(tf);
        matchedIndicesInFP = validFPValues(loc(foundIndices));
        FP_ModelCount(foundIndices) = matchedIndicesInFP;
    end
    
    %% 5. Optimize Priority Loading (Group by File)
    uniqueFPIndices = unique(FP_ModelCount(FP_ModelCount > 0));
    numToLoad = numel(uniqueFPIndices);
    
    FP_PredictRem_Matched = cell(bufSize, 1);
    
    if numToLoad > 0
        fileNames = cell(numToLoad, 1);
        for i = 1:numToLoad
            fileNames{i} = GetWaferDataFileNameFP(uniqueFPIndices(i), TableNumber);
        end
        
        [sortedFileNames, sortIdx] = sort(fileNames);
        sortedIndices = uniqueFPIndices(sortIdx);
        
        priorityLookup = NaN(max(uniqueFPIndices), 1);
        errorLookup = NaN(max(uniqueFPIndices), 1);
        refIDLookup = cell(max(uniqueFPIndices), 1);
        predictRemLookup = cell(max(uniqueFPIndices), 1);
        
        currentFileName = '';
        currentFileIndices = [];
        
        for k = 1:numToLoad
            thisFileName = sortedFileNames{k};
            thisIndex = sortedIndices(k);
            
            if ~strcmp(thisFileName, currentFileName)
                if ~isempty(currentFileName)
                    [priorityLookup, errorLookup, refIDLookup, predictRemLookup] = ...
                        LoadBatchValuesFP(WorkFolder, currentFileName, currentFileIndices, ...
                        priorityLookup, errorLookup, refIDLookup, predictRemLookup);
                end
                currentFileName = thisFileName;
                currentFileIndices = thisIndex;
            else
                currentFileIndices(end+1) = thisIndex; %#ok<AGROW>
            end
        end
        
        if ~isempty(currentFileName)
            [priorityLookup, errorLookup, refIDLookup, predictRemLookup] = ...
                LoadBatchValuesFP(WorkFolder, currentFileName, currentFileIndices, ...
                priorityLookup, errorLookup, refIDLookup, predictRemLookup);
        end

        % Assign FP results back to main array
        validMask = FP_ModelCount > 0;
        indices = FP_ModelCount(validMask);
        safeSubsetMask = indices <= numel(priorityLookup);
        fullRowIndices = find(validMask);
        
        targetRows = fullRowIndices(safeSubsetMask);
        safeIndices = indices(safeSubsetMask);
        
        FP_AppliedPriority(targetRows) = priorityLookup(safeIndices);
        FP_ErrCode(targetRows) = errorLookup(safeIndices);
        FP_refID(targetRows) = refIDLookup(safeIndices);
        FP_PredictRem_Matched(targetRows) = predictRemLookup(safeIndices);
    end

    %% 6. Load SD Measurement Data and Calculate PredictError 
    uniqueSDIndices = unique(SD_ModelCount(SD_ModelCount > 0));
    numSDToLoad = numel(uniqueSDIndices);
    
    % Store Measurement Removal Data AND Radius Data
    measRemLookup = cell(max([uniqueSDIndices; 0]), 1);
    measRadLookup = cell(max([uniqueSDIndices; 0]), 1);
    
    if numSDToLoad > 0
        fileNamesSD = cell(numSDToLoad, 1);
        for i = 1:numSDToLoad
            fileNamesSD{i} = GetWaferDataFileNameSD(uniqueSDIndices(i), TableNumber);
        end
        
        [sortedFileNamesSD, sortIdxSD] = sort(fileNamesSD);
        sortedIndicesSD = uniqueSDIndices(sortIdxSD);
        
        currentFileName = '';
        currentFileIndices = [];
        
        for k = 1:numSDToLoad
            thisFileName = sortedFileNamesSD{k};
            thisIndex = sortedIndicesSD(k);
            
            if ~strcmp(thisFileName, currentFileName)
                if ~isempty(currentFileName)
                    [measRemLookup, measRadLookup] = LoadBatchValuesSD(WorkFolder, currentFileName, currentFileIndices, measRemLookup, measRadLookup);
                end
                currentFileName = thisFileName;
                currentFileIndices = thisIndex;
            else
                currentFileIndices(end+1) = thisIndex; %#ok<AGROW>
            end
        end
        if ~isempty(currentFileName)
            [measRemLookup, measRadLookup] = LoadBatchValuesSD(WorkFolder, currentFileName, currentFileIndices, measRemLookup, measRadLookup);
        end
    end
    
    % Interpolate Predict data using Prediction Radius (1:N) vs Measurement Radius (X, Y coords)
    for i = 1:bufSize
        sdIdx = SD_ModelCount(i);
        if sdIdx > 0 && sdIdx <= numel(measRemLookup)
            measRem = measRemLookup{sdIdx};
            measRad = measRadLookup{sdIdx};
            predVal = FP_PredictRem_Matched{i};
            
            % If the measurement exists and predict exists
            if ~isempty(measRem) && ~isempty(measRad) && ~isempty(predVal) && numel(measRem) > 1 && numel(predVal) > 1
                try
                    measRem = measRem(:);
                    measRad = measRad(:);
                    predVal = predVal(:);
                    
                    % Prediction Radius assumed to be 1:1:numel(predVal)
                    if iscell(predVal), predVal = predVal{1}; end
                    predRad = (1:numel(predVal))';
                    
                    % Interpolate Predict Removal data onto the actual Measurement Radius
                    % Note: predRad is strictly monotonically increasing so interp1 works natively
                    predVal_interp = interp1(predRad, predVal, measRad, 'linear', 'extrap');
                    
                    errData = predVal_interp - measRem;
                    errData = errData(~isnan(errData)); 
                    
                    if ~isempty(errData)
                        FP_PredictErr(i) = std(errData);
                    end
                catch
                    % Failsafe ensures FP_PredictErr stays NaN
                end
            end
        end
    end
end

function [priorityLookup, errorLookup, refIDLookup, predictRemLookup] = LoadBatchValuesFP(WorkFolder, fName, indices, priorityLookup, errorLookup, refIDLookup, predictRemLookup)
    fullPath = [WorkFolder fName];
    if exist(fullPath, 'file')
        try
            S = load(fullPath);
            for j = 1:length(indices)
                idx = indices(j);
                vName = GetWaferDataName(idx);
                if isfield(S, vName)
                    wData = S.(vName);
                    if isfield(wData, 'MidData') && isfield(wData.MidData, 'AppliedPriority')
                        priorityLookup(idx) = wData.MidData.AppliedPriority;
                    end
                    if isfield(wData, 'Result') && isfield(wData.Result, 'Error')
                        errorLookup(idx) = wData.Result.Error;
                    end
                    if isfield(wData, 'ModelInfo') && isfield(wData.ModelInfo, 'WaferID')
                        refIDLookup{idx} = wData.ModelInfo.WaferID;
                    end
                    if isfield(wData, 'MidData') && isfield(wData.MidData, 'PredictRemAmount')
                        predictRemLookup{idx} = wData.MidData.PredictRemAmount;
                    end
                end
            end
        catch
        end
    end
end

function [measRemLookup, measRadLookup] = LoadBatchValuesSD(WorkFolder, fName, indices, measRemLookup, measRadLookup)
    fullPath = [WorkFolder fName];
    if exist(fullPath, 'file')
        try
            S = load(fullPath);
            for j = 1:length(indices)
                idx = indices(j);
                vName = GetWaferDataName(idx);
                if isfield(S, vName)
                    wData = S.(vName);
                    
                    % Safe isfield checks for R2007b (avoiding cell array usage)
                    hasPre = isfield(wData, 'PreThickData') && isfield(wData.PreThickData, 'Thick') && ...
                             isfield(wData.PreThickData, 'X_Point') && isfield(wData.PreThickData, 'Y_Point') && isfield(wData.PreThickData, 'ThickUnit');
                             
                    hasPost = isfield(wData, 'PostThickData') && isfield(wData.PostThickData, 'Thick') && ...
                              isfield(wData.PostThickData, 'X_Point') && isfield(wData.PostThickData, 'Y_Point') && isfield(wData.PostThickData, 'ThickUnit');
                              
                    if hasPre && hasPost
                        try
                            % USE EXISTING FUNCTION: Automatically handles unit conversion & point matching
                            RemThickData = CalcuRemProfile(wData.PreThickData, wData.PostThickData);
                            
                            measRemLookup{idx} = RemThickData.Thick;
                            measRadLookup{idx} = sqrt(RemThickData.X_Point.^2 + RemThickData.Y_Point.^2);
                        catch
                            % Silently skip if calculation fails for this wafer
                        end
                    end
                end
            end
        catch
        end
    end
end


%% ========== Other Helper Functions ==========

function cleanIDs = SanitizeWaferIDs(rawIDs)
    if isempty(rawIDs)
        cleanIDs = {};
        return;
    end

    if isnumeric(rawIDs)
        cleanIDs = cellstr(num2str(rawIDs));
        return;
    end

    if iscell(rawIDs)
        cleanIDs = rawIDs;
        isNum = cellfun(@isnumeric, cleanIDs);
        if any(isNum(:))
             cleanIDs(isNum) = cellfun(@num2str, cleanIDs(isNum), 'UniformOutput', false);
        end
        isChar = cellfun(@ischar, cleanIDs);
        if ~all(isChar(:))
            cleanIDs(~isChar) = {''};
        end
        cleanIDs = cleanIDs(:);
    else
        try
            if ischar(rawIDs)
                cleanIDs = cellstr(rawIDs);
            else
                cleanIDs = cell(size(rawIDs));
                cleanIDs(:) = {''};
            end
        catch
            cleanIDs = cell(size(rawIDs));
            cleanIDs(:) = {''};
        end
    end
end

function [bufSize, numStoredData] = GetBufferInfo(trendData)
    bufSize = 0;
    numStoredData = 0;
    if isfield(trendData, 'BufSize')
        bufSize = trendData.BufSize;
    end
    if isfield(trendData, 'NumStoredData')
        numStoredData = trendData.NumStoredData;
    end
    if bufSize == 0
        if isfield(trendData, 'PoliTime')
            bufSize = numel(trendData.PoliTime);
        elseif isfield(trendData, 'Rem_Mean')
            bufSize = numel(trendData.Rem_Mean);
        end
    end
end

function newData = CreateNewTrendData(trendData, bufSize, numStoredData, ...
    SD_WaferCount, SD_ModelCount, FP_AppliedPriority, ...
    FP_ErrCode, FP_refID, FP_PredictErr)
    
    newData = trendData;
    
    defData = GetDefaultTrendData();
    defFields = fieldnames(defData);
    customFields = {'ErrCode'; 'refID'; 'PredictErr'};
    allFieldsToProcess = [defFields(:); customFields];
    
    for i = 1:numel(allFieldsToProcess)
        fname = allFieldsToProcess{i};
        if ~isfield(newData, fname)
            newData.(fname) = CreateField(fname, trendData, bufSize, numStoredData, ...
                SD_WaferCount, SD_ModelCount, FP_AppliedPriority, ...
                FP_ErrCode, FP_refID, FP_PredictErr);
        end
    end
end

function value = CreateField(fname, trendData, bufSize, numStoredData, ...
    SD_WaferCount, SD_ModelCount, FP_AppliedPriority, ...
    FP_ErrCode, FP_refID, FP_PredictErr)
    switch fname
        case 'Rate_Mean'
            value = CalcRate(trendData, 'Rem_Mean', bufSize, numStoredData);
        case 'Rate_Range'
            value = CalcRate(trendData, 'Rem_Range', bufSize, numStoredData);
        case 'Rate_Sigma'
            value = CalcRate(trendData, 'Rem_Sigma', bufSize, numStoredData);
        case 'ModelCount'
            value = SD_ModelCount; 
        case 'WaferCount'
            value = SD_WaferCount;
        case 'AppliedPriority'
            value = FP_AppliedPriority;
            
        case 'ErrCode'
            value = FP_ErrCode;
        case 'refID'
            value = FP_refID;
        case 'PredictErr'
            value = FP_PredictErr;
            
        case {'Trend_CtrlJobID', 'Trend_ProcessJobID', 'Trend_SubstrateID', 'Trend_LotID'}
            value = cell(bufSize, 1);
        otherwise
            value = [];
    end
end

function rateField = CalcRate(trendData, remFieldName, bufSize, numStoredData)
    rateField = NaN(bufSize, 1);
    if ~isfield(trendData, remFieldName) || ~isfield(trendData, 'PoliTime'), return; end
    remField = trendData.(remFieldName);
    poliTime = trendData.PoliTime;
    if isempty(remField) || isempty(poliTime) || numel(remField) ~= numel(poliTime), return; end
    
    for k = 1:numStoredData
        if poliTime(k) > 0 && ~isnan(remField(k))
            rateField(k) = remField(k) / poliTime(k);
        end
    end
end

function isEq = CompareStructs(S1, S2)
    isEq = false;
    f1 = fieldnames(S1);
    f2 = fieldnames(S2);

    if ~isequal(sort(f1), sort(f2))
        return
    end

    for i = 1:numel(f1)
        if ~CompareArrays(S1.(f1{i}), S2.(f1{i}))
            return
        end
    end
    isEq = true;
end

function isEq = CompareArrays(A, B)
    if ~isequal(size(A), size(B)) || ~strcmp(class(A), class(B))
        isEq = false; return;
    end
    if isempty(A) && isempty(B), isEq = true; return; end
    if isnumeric(A) && isnumeric(B)
        isEq = all(A(:) == B(:) | (isnan(A(:)) & isnan(B(:)))); return;
    end
    if iscell(A) && iscell(B)
        for k = 1:numel(A)
            if ~CompareArrays(A{k}, B{k}), isEq = false; return; end
        end
        isEq = true; return;
    end
    isEq = isequal(A, B);
end