function [ ResponseFactor ] = CalcResponseFactor( StdPressInfo, RRCorrectFactor )
%   CalcResponseFactor この関数の概要をここに記述
%   詳細説明をここに記述
    
    ResponseFactor = struct('C', [], 'D', []);
    
%     NumArea = numel(RRCorrectFactor);
%     NumAver = numel(StdPressInfo);
%     
%     y0st = NaN * ones(1, NumAver);
%     T0st = NaN * ones(1, NumAver);
%     u0st = NaN * ones(NumArea, NumAver);
%     
%     for i_aver = 1:NumAver
%         y0st(i_aver) = StdPressInfo(i_aver).y0st;
%         T0st(i_aver) = StdPressInfo(i_aver).T0st;
% %         u0st(:, i_aver) = StdPressInfo(i_aver).u0st;
% %     end
%     
%     C = diag(RRCorrectFactor) * diag(mean(repmat(y0st./T0st, NumArea, 1)./u0st, 2));
%     D = zeros(NumArea, 1);
    
    ResponseFactor.C = diag(RRCorrectFactor)*StdPressInfo.C;
    ResponseFactor.D = diag(RRCorrectFactor)*StdPressInfo.D; 
end

