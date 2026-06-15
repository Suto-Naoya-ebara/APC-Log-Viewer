function [ Err ] = KeyInErrorCheck_InitializeData( CalcCondi, LogManageCondi, TableNumber )
%KEYINERRORCHECK_FEEDBACKPRESSURE この関数の概要をここに記述
%   詳細説明をここに記述

    Err = 0;

        %%% 入力引数のエラーチェック
    if isstruct(CalcCondi) ~= 1 ...
            || isfield(CalcCondi, 'NumABP') ~= 1 ...
            || isfield(CalcCondi, 'NumGRP') ~= 1 ...
            || isfield(CalcCondi, 'NumLRP') ~= 1 ...
            || isfield(CalcCondi, 'AreaInnerRadius') ~= 1 ...
            || isfield(CalcCondi, 'AreaOuterRadius') ~= 1 ...
            || isfield(CalcCondi, 'MinDivisor') ~= 1 ...
            || isfield(CalcCondi, 'MaxWidth') ~= 1
        Err = 11;
        return
    end 
    
    if ~isstruct(LogManageCondi) ...
            || ~isfield(LogManageCondi, 'StorageDays') ...
            || ~isfield(LogManageCondi, 'DataReset')
        Err = 12;
        return
    end
    
    if ~any(TableNumber==[1, 2, 3, 4])
        Err = 13;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumABP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumABP) ...
            || CalcCondi.NumABP < 1 ...
            || round(CalcCondi.NumABP)~=CalcCondi.NumABP
        Err = 220;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumGRP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumGRP) ...
            || CalcCondi.NumGRP < 1 ...
            || round(CalcCondi.NumGRP)~=CalcCondi.NumGRP
        Err = 221;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.NumLRP);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.NumLRP) ...
            || CalcCondi.NumLRP < 0 ...
            || round(CalcCondi.NumLRP)~=CalcCondi.NumLRP
        Err = 222;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaInnerRadius);
    if nRow ~= CalcCondi.NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaInnerRadius)) ...
            || any(CalcCondi.AreaInnerRadius<0)
        Err = 223;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.AreaOuterRadius);
    if nRow ~= CalcCondi.NumABP || nCol ~= 1 ...
            || any(isnan(CalcCondi.AreaOuterRadius)) ...
            || any(CalcCondi.AreaOuterRadius-CalcCondi.AreaInnerRadius<0)
        Err = 224;
        return
    end
    
    [nRow, nCol] = size(CalcCondi.MinDivisor);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.MinDivisor) ...
            || CalcCondi.MinDivisor < 1 ...
            || round(CalcCondi.MinDivisor)~=CalcCondi.MinDivisor
        Err = 225;
        return
    end

    [nRow, nCol] = size(CalcCondi.MaxWidth);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(CalcCondi.MaxWidth) ...
            || CalcCondi.MaxWidth <= 0
        Err = 226;
        return
    end
    
    [nRow, nCol] = size(LogManageCondi.StorageDays);
    if nRow ~= 1 || nCol ~= 1 ...
            || isnan(LogManageCondi.StorageDays) ...
            || LogManageCondi.StorageDays < 0
        Err = 227;
        return
    end
    
    [nRow, nCol] = size(LogManageCondi.DataReset);
    if nRow ~= 1 || nCol ~= 1 ...
        || ~any(LogManageCondi.DataReset == [0, 1])
        Err = 228;
        return
    end
    
    
    
    
