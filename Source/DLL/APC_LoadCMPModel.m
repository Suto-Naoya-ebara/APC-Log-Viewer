function [Err, CMPModel] = APC_LoadCMPModel(GroupName ,TableNumber,  WorkFolder)
Err = 0;
try
% if isfield(tempGroupName, 'GroupName') == 0
%     FileName = [WorkFolder 'CMPModel\''_CMPModel.csv'];
% else
    FileName = [WorkFolder 'APCParam\' GroupName '_T' num2str(TableNumber) '_CMPModel.csv'];
% end

data = csvread(FileName, 1,0);
tempradius = abs(data(:,1));
tempCoeffi = data(:,2:end);

NumPress = size(tempCoeffi, 2)-1;
tempA = tempCoeffi(:, 1:end-1);
tempB = tempCoeffi(:, end);

[tempradius, index] = sort(tempradius);
tempA = tempA(index, :);
tempB = tempB(index, :);

[tempradius, I, J] = unique(tempradius);
A = NaN * ones(numel(tempradius), NumPress);
B = NaN * ones(numel(tempradius), 1);
for i_radi = 1:numel(tempradius)
    A(i_radi, :) = mean(tempA(J(i_radi), :), 1);
    B(i_radi, :) = mean(tempB(J(i_radi), :), 1);
end
CMPModel.NumData = numel(tempradius);
CMPModel.radius = tempradius;
CMPModel.A = A;
CMPModel.B = B;

catch
    CMPModel=[];
    Err= 1007;
end