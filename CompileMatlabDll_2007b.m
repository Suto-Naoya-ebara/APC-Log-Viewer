addpath(genpath('.\Source\DLL'));
try
    mcc -g -W lib:Mat2007b_AirbagPressureAPC -T link:lib -d Lib_2007b_32bit ...
    SetWorkFolder.m InitializeData.m StoreData.m DeleteData.m FeedbackPressure2.m JudgeGating.m MatDllVersion.rc
catch ME % RES File Copy
    sourceFolder = '.\Lib_2007b_32bit\';
    targetFolder = '.\';
    
    % Specify the name of the .res file you want to copy
    fileName = 'MatDllVersion.res';
    
    % Create the full source and target file paths
    sourceFile = [sourceFolder fileName];
    targetFile = [targetFolder fileName];
    
    % Copy the file to the upper folder
    copyfile(sourceFile, targetFile);
    mcc -g -W lib:Mat2007b_AirbagPressureAPC -T link:lib -d Lib_2007b_32bit ...
    SetWorkFolder.m InitializeData.m StoreData.m DeleteData.m FeedbackPressure2.m JudgeGating.m MatDllVersion.rc
end 