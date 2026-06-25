addpath('.\Source\Arealess APC Log Viewer');
addpath('.\Source\DLL');
addpath('.\Source\DOEAnalyzer');

mcc -W 'main:AirbagPressureAPCLogViewer,version=1.0.8.0' -T link:exe -e -d Exe_2020b_64bit ArealessAPCLogViewer.m
mcc -W 'main:AirbagPressureAPCLogViewer,version=1.0.8.0' -T link:exe -e -d Exe_2020b_64bit ArealessAPCLogViewer.m -o 'AirbagPressureAPCLogViewer'
% mcc -o 'AirbagPressureAPCLogViewer' -T -e -d Exe ArealessAPCLogViewer.m