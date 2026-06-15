function [NewVariable] = Clone(OldVariable)
%
%    Program for Actually Copying a Variable in Memory 
%
%            coded on Oct. 28, 2013    by Yoichi KOBAYASHI
%            modified on June 1, 2016  by Keita YAGI
%
%    Input
%        OldVariable:    original variable
%
%    Output
%        NewVariable:    deep copied variable
%

if isempty(OldVariable) ~= 1
    NewVariable = OldVariable;
    if isnumeric(NewVariable) == 1 || islogical(NewVariable) == 1
        NewVariable(1) = NewVariable(1)+1;
        NewVariable(1) = NewVariable(1)-1;
    elseif ischar(NewVariable)==1
        NewVariable(1) = '?';
        NewVariable(1) = OldVariable(1);
    elseif isstruct(NewVariable)==1
        field = fieldnames(NewVariable(1));
        NewVariable(1).(field{1}) = Clone(NewVariable(1).(field{1}));
    end
else
    NewVariable = [];
end
%
return