function [ GatingDataFileName ] = GetGatingDataFileName(tableno)
%   GetGroupInfoFileName pathを含めたGroupInfoファイル名を返す
%
%   
       
% 一回4Tableで指令してくれるので、Table毎に分ける必要がない
    GatingDataFileName = ['GatingData' num2str(tableno) '.mat'];
%    GatingDataFileName = ['GatingData.mat'];
end
