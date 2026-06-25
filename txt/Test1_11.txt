clear all
clc

SetWorkFolder('MatlabWork');

DataFolder = '.\TestData\';

data = load([DataFolder 'InitializeData-In3.mat']);

[ out_Err, out_Warn, out_ReturnData ] = InitializeData( data.in_CalcCondi, data.in_LogManageCondi, data.in_TableNumber );

for i_wf=1:4
    data = load([DataFolder 'FeedbackPressure-In3_' num2str(i_wf) '.mat']);
    data.in_ControlOption.TargetType=0;
    data.in_StdPressCondi.StdPressSelection(1)=1;
    data.in_StdPressCondi.StdPressSelection(2)=3;
    data.in_StdPressCondi.StdPressSelection(3)=5;
    data.in_WfData.GroupName = 'Test11';
    data.in_StdPressCondi.EffectiveWaferCondi(1)=0;
    data.in_BaseRecipe.PoliTime = 440;
    [ out_Err, out_Warn, out_PoliTime, out_ABP, out_GRP, out_LRP ] = FeedbackPressure2( data.in_WfData, data.in_IniThickData, data.in_ControlOption, data.in_ConstraintCondi, data.in_StdPressCondi, data.in_BaseRecipe, data.in_TableNumber )
    
    data = load([DataFolder 'StoreData-In3_' num2str(i_wf) '.mat']);
    data.in_WfData.GroupName = 'Test11';
    if out_Err~=0 || out_Warn~=0
        data.in_WfData.PolishingProcessResult = 1;
    end
    [ out_Err, out_Warn ] = StoreData( data.in_WfData, data.in_PoliCondi, data.in_ThickData, data.in_TableNumber )
end