function [  Err, Warn, H, f, A, b, Aeq, beq] = CreateQPMatrixProfAPC( TargetRemAmount, TargetPoliTime, ResponseFactor, ConstraintCondi, OptimizeValid, PoliRecipe, Lambda)
%   CreateQPMatrixProfAPC 二次計画法演算行列を作成する
%
%   Input args:
%       TargetRemAmount ((NumABP, 1)) : 目標研磨量[A]
%       TargetPoliTime : 目標研磨時間[s]
%       ResponseFactor
%           .C
%           .D
%       ConstraintCondi
%           .umax
%           .umin
%           .udifftype
%           .udiffmax
%           .udiffmin
%
%   Output args:
%       Err    エラーコード
%       H, f   二次計画法の評価関数の係数行列
%       A, b

% Initialization of output args for error case
Err = 0;
Warn = 0;
H = [];
f = []; 
A = [];  
b = [];  
Aeq = [];  
beq = []; 

TolError = 0.0001;

save('Input_1_0_4.mat', 'TargetRemAmount', 'TargetPoliTime', 'ResponseFactor', 'ConstraintCondi', 'OptimizeValid', 'PoliRecipe', 'Lambda');

umax = ConstraintCondi.umax;
umin = ConstraintCondi.umin;
udifftype = ConstraintCondi.udifftype;
udiffmax = ConstraintCondi.udiffmax;
udiffmin = ConstraintCondi.udiffmin;
%    NumABP = numel(umax+1);
%    NumABP = numel(udifftype)+1;
%    NumPress = numel(umax);
ABP = PoliRecipe.ABP;
RRP = [PoliRecipe.GRP; PoliRecipe.LRP];
NumABP = numel(ABP);
NumRRP = numel(RRP);

NumValid = sum(OptimizeValid==1);
IndexValidABP = find(OptimizeValid(1:NumABP)==1);
IndexValidRRP = find(OptimizeValid(NumABP+1:end)==1);
Valid_ABP = ABP(IndexValidABP);
Valid_RRP = RRP(IndexValidRRP);
Valid_C = ResponseFactor.C(:, OptimizeValid==1);

NumInvalid = sum(OptimizeValid==0);
IndexInvalidABP = find(OptimizeValid(1:NumABP)==0);
IndexInvalidRRP = find(OptimizeValid(NumABP+1:end)==0);
Invalid_ABP = ABP(IndexInvalidABP);
Invalid_RRP = RRP(IndexInvalidRRP);
Invalid_C = ResponseFactor.C(:, OptimizeValid==0);

Lambda = Lambda * mean(TargetRemAmount)/100;
Lambda = diag(Lambda(OptimizeValid==1));
tLambda = Lambda';

NumMoniPts = numel(ResponseFactor.D, 1);
Gamma = diag(ones(NumMoniPts, 1));
tGamma = Gamma';

%Invalid_TargetRemAmount = TargetPoliTime/60*Invalid_C*[Invalid_ABP; Invalid_RRP];
Invalid_TargetRemAmount = TargetPoliTime*Invalid_C*[Invalid_ABP; Invalid_RRP];

if isempty(Invalid_TargetRemAmount) ~= 1
    TargetRemAmount = TargetRemAmount-Invalid_TargetRemAmount;
end

%% 評価関数行列の導出
%C = TargetPoliTime/60*Valid_C; %% CLC code uses mins instead of seconds
C = TargetPoliTime*Valid_C; %% CLC code uses mins instead of seconds
tC = C';
% H = tC*C;  %% shows error because MATLAB symmetry checks >eps = 2.22e-16
H = tC*tGamma*Gamma*C/NumMoniPts+tLambda*Lambda/(numel(Valid_ABP)+numel(Valid_RRP));

%     H = (H+H')/2;
% f = tC*(ResponseFactor.D*TargetPoliTime-TargetRemAmount);
f = tC*tGamma*Gamma*(ResponseFactor.D*TargetPoliTime-TargetRemAmount)/NumMoniPts-tLambda*Lambda*[Valid_ABP; Valid_RRP]/(numel(Valid_ABP)+numel(Valid_RRP));

%% 制約条件行列の導出

NumCondi = 2*sum(udifftype==1) + 2*sum(udifftype==2) + 2*sum(udifftype==3);
if NumCondi > 0
    A1 = zeros(NumCondi, NumABP+NumRRP);
    b1 = zeros(NumCondi, 1);
    
    i_row = 0;
    for i_area = 1:NumABP-1
        switch udifftype(i_area)
            case 0  % 制約なし
                
            case 1  % |uk-u(k+1)| <= udiffmax
                if OptimizeValid(i_area) && OptimizeValid(i_area+1)
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area);
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area);
                elseif OptimizeValid(i_area)
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
%                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area)+ABP(i_area+1);
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
%                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area)-ABP(i_area+1);                    
                elseif OptimizeValid(i_area+1)
                    i_row = i_row+1;
%                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area)-ABP(i_area);
                    i_row = i_row+1;
%                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area)+ABP(i_area);
                else
%                     if ABP(i_area)-ABP(i_area+1)>udiffmax(i_area) || ABP(i_area+1)-ABP(i_area)>udiffmax(i_area)
                    if ABP(i_area)-ABP(i_area+1)>udiffmax(i_area)+TolError || ABP(i_area+1)-ABP(i_area)>udiffmax(i_area)+TolError
                        Err = 1;
                        return
                    end
                end
            case 2 % udiffmin <= uk-u(k+1) <= udiffmax
                if OptimizeValid(i_area) && OptimizeValid(i_area+1)
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area);
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = -udiffmin(i_area);
                elseif OptimizeValid(i_area)
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
%                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area)+ABP(i_area+1);
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
%                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = -udiffmin(i_area)-ABP(i_area+1);
                elseif OptimizeValid(i_area+1)
                    i_row = i_row+1;
%                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = udiffmax(i_area)-ABP(i_area);
                    i_row = i_row+1;
%                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = -udiffmin(i_area)+ABP(i_area);
                else
%                     if ABP(i_area)-ABP(i_area+1)>udiffmax(i_area) || ABP(i_area)-ABP(i_area+1)<udiffmin(i_area)
                    if ABP(i_area)-ABP(i_area+1)>udiffmax(i_area)+TolError || ABP(i_area)-ABP(i_area+1)<udiffmin(i_area)-TolError
                        Err = 1;
                        return
                    end
                end
            case 3 % udiffmin <= u(k+1)-uk <= udiffmax
                if OptimizeValid(i_area) && OptimizeValid(i_area+1)
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area);
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = -udiffmin(i_area);
                elseif OptimizeValid(i_area)
                    i_row = i_row+1;
                    A1(i_row, i_area) = -1;
%                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area)-ABP(i_area+1);
                    i_row = i_row+1;
                    A1(i_row, i_area) = 1;
%                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = -udiffmin(i_area)+ABP(i_area+1);
                elseif OptimizeValid(i_area+1)
                    i_row = i_row+1;
%                    A1(i_row, i_area) = -1;
                    A1(i_row, i_area+1) = 1;
                    b1(i_row) = udiffmax(i_area)+ABP(i_area);
                    i_row = i_row+1;
%                    A1(i_row, i_area) = 1;
                    A1(i_row, i_area+1) = -1;
                    b1(i_row) = -udiffmin(i_area)-ABP(i_area);
                else
%                     if ABP(i_area+1)-ABP(i_area)>udiffmax(i_area) || ABP(i_area+1)-ABP(i_area)<udiffmin(i_area)
                    if ABP(i_area+1)-ABP(i_area)>udiffmax(i_area)+TolError || ABP(i_area+1)-ABP(i_area)<udiffmin(i_area)-TolError
                        Err = 1;
                        return
                    end
                end
            otherwise
                Err = 1;
                return
        end
    end
    if i_row > 0
        A1 = A1(1:i_row, OptimizeValid==1);
        b1 = b1(1:i_row);
    else
        A1 = [];
        b1 = [];
    end
else
    A1 = [];
    b1 = [];
end

if ConstraintCondi.flgDiscrimCondi1
    % Min
    Coeff = ConstraintCondi.DiscrimCondiMin1* ones(1, NumRRP);
    A4(1,:)= -[  1/NumABP*ones(1, numel(IndexValidABP)), -Coeff(IndexValidRRP)];
    b4(1)= +[ 1/NumABP*ones(1, numel(IndexInvalidABP)), -Coeff(IndexInvalidRRP)]*[Invalid_ABP; Invalid_RRP];

    % Max
    Coeff = ConstraintCondi.DiscrimCondiMax1* ones(1, NumRRP);
    A3(1,:)= [  1/NumABP*ones(1, numel(IndexValidABP)), -Coeff(IndexValidRRP)];
    b3(1)= -[ 1/NumABP*ones(1, numel(IndexInvalidABP)), -Coeff(IndexInvalidRRP)]*[Invalid_ABP; Invalid_RRP];
else
    A3 = [];
    b3 = [];
    A4 = [];
    b4 = [];
end

if ConstraintCondi.flgDiscrimCondi2
    Aeq = [zeros(1, numel(IndexValidABP)), ones(1, IndexValidRRP) ];
    beq = sum(Valid_RRP);
end

A = [A1; A3; A4];
b = [b1; b3; b4];

if isempty(H) || any(isnan(H(:))) || isempty(f) || any(isnan(f(:))) ...
        || any(isnan(A(:))) || any(isnan(b(:)))  ...
        || any(isnan(Aeq(:))) || any(isnan(beq(:)))
    Err = 1;
    return
end

end
