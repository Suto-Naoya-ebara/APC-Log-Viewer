addpath('.\Source\Arealess APC Log Viewer');
addpath('.\Source\DLL');
addpath('.\Source\DOEAnalyzer');

try
    mcc -o 'AirbagPressureAPCLogViewer' -e -d Exe_2007b_32bit ArealessAPCLogViewer.m LogViewerVersion.rc
    % mcc -o 'AirbagPressureAPCLogViewer' -e -d Exe ArealessAPCLogViewer.m                  
catch ME % RES File Copy
    sourceFolder = '.\Exe_2007b_32bit\';
    targetFolder = '.\';
    
    % Specify the name of the .res file you want to copy
    fileName = 'LogViewerVersion.res';
    
    % Create the full source and target file paths
    sourceFile = [sourceFolder fileName];
    targetFile = [targetFolder fileName];
    
    % Copy the file to the upper folder
    copyfile(sourceFile, targetFile);
    mcc -o 'AirbagPressureAPCLogViewer' -e -d Exe_2007b_32bit ArealessAPCLogViewer.m LogViewerVersion.rc
end 