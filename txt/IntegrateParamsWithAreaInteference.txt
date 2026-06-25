function [ResponseFactor, TargetRemAmount] = IntegrateParamsWithAreaInteference(ResponseFactor, TargetRemAmount, ...
            ResponseFactorDOE, TargetRemAmountDOE, ...
            AreaInnerRadius, AreaOuterRadius, AreaConsidInterference)
% IntegrateResponseFactor Area‰ž“šŒW”s—ñ‚ÆPoint‰ž“šŒW”s—ñ‚ðŒ‹‡‚·‚é

Area_C = ResponseFactor.C;
Area_D = ResponseFactor.D;

DOE_C = ResponseFactorDOE.C;
DOE_D = ResponseFactorDOE.D;
DOE_Radii = ResponseFactorDOE.Radii;

NumArea = numel(AreaConsidInterference);
NumRRP = size(DOE_C, 2)-size(Area_C, 2);

new_C = [];
new_D = [];
new_TargetRemAmount = [];

for i_area = 1:NumArea
    if AreaConsidInterference(i_area) == 1
        index = find(DOE_Radii>=AreaInnerRadius(i_area) & DOE_Radii < AreaOuterRadius(i_area));
        new_C = [new_C; DOE_C(index, :)];
        new_D = [new_D; DOE_D(index)];
        new_TargetRemAmount = [new_TargetRemAmount; TargetRemAmountDOE(index)];
    else
        new_C = [new_C; Area_C(i_area, :), zeros(1, NumRRP)];
        new_D = [new_D; Area_D(i_area)];
        new_TargetRemAmount = [new_TargetRemAmount; TargetRemAmount(i_area)];
    end
end

ResponseFactor.C = new_C;
ResponseFactor.D = new_D;
TargetRemAmount = new_TargetRemAmount;
