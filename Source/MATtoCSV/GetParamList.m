function [ ParamList, LevelList] = GetParamList( ParamList, ParamName, Param, LevelList, Level)
%GETPARAMLIST この関数の概要をここに記述
%   詳細説明をここに記述

% if isempty(ParamList)
%     ParamList = {ParamName};
%     LevelList = Level;
% end
%else
    if isstruct(Param)
        fieldlist = fieldnames(Param);
        fieldnum = size(fieldlist, 1);
        if numel(Param) == 1
            if isempty(ParamList)
                ParamList = {ParamName};
                LevelList = Level;
            else
                ParamList = [ParamList;blanks(Level) ParamName];
                LevelList = [LevelList; Level];
            end
            for i_field = 1:fieldnum
                [ParamList, LevelList] = GetParamList( ParamList, fieldlist{i_field}, Param.(fieldlist{i_field}), LevelList, Level+1);
            end
        else
            for i_data = 1:numel(Param)
                if isempty(ParamList)
                    ParamList = {[ParamName '(' num2str(i_data) ')']};
                    LevelList = Level;
                else
                    ParamList = [ParamList;blanks(Level) ParamName '(' num2str(i_data) ')'];
                    LevelList = [LevelList; Level];
                end
                for i_field = 1:fieldnum
                    [ParamList, LevelList] = GetParamList( ParamList, fieldlist{i_field}, Param(i_data).(fieldlist{i_field}), LevelList, Level+1);
                end
            end
        end
    elseif iscell(Param)
%         if numel(Param) == 1
%             if isstruct(Param{1}) || iscell(Param{1})
%                 [ParamList, LevelList] = GetParamList( ParamList, [ParamName '{1'], Param{1}, LevelList, Level);
%             else
%                 if isempty(ParamList)
%                     ParamList = {ParamName};
%                     LevelList = Level;
%                 else
%                     ParamList = [ParamList;blanks(Level) ParamName];
%                     LevelList = [LevelList; Level];
%                 end
%             end
%         else
            for i_data = 1:numel(Param)
                if isstruct(Param{i_data}) || iscell(Param{i_data})
                    [ParamList, LevelList] = GetParamList( ParamList, [ParamName '{' num2str(i_data) '}'], Param{i_data}, LevelList, Level);
                else
                    if isempty(ParamList)
                        ParamList = {[ParamName '{' num2str(i_data) '}']};
                        LevelList = Level;
                    else
                        ParamList = [ParamList;blanks(Level) ParamName '{' num2str(i_data) '}'];
                        LevelList = [LevelList; Level];
                    end
                end
            end
%         end
    else 
        if isempty(ParamList)
            ParamList = {ParamName};
            LevelList = Level;
        else
            ParamList = [ParamList;blanks(Level) ParamName];
            LevelList = [LevelList; Level];
        end
    end
%end

