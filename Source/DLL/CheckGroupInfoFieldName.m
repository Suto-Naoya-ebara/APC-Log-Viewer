function [fieldExists] = CheckGroupInfoFieldName(GroupInfoColumnName,CheckFieldName,TableNumber)
	%%%
	%TableNumber is Numeric
	%Check the GroupInfoDetail is coverted or not
    %fieldExists = 
    %               -2:cannot open GroupInfo File
    %               -1:Not exist GroupInfo Column Name
    %               0:Not exist Field Name
    %               1:all data empty
    %               2:any Exist Field Name
    %               3:all Exist Field Name
	%%%
    % Initial that the field Name is not exist at all.
    fieldExists = 0;
    % Load GroupInfo File
    [ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );
    if Err~=0 || Warn~=0 || exist(GroupInfoFileName, 'file')==0
        fieldExists = -2;
        return 
    end
    
    data = load(GroupInfoFileName);
    if ~isfield(data, 'GroupInfo')
        fieldExists = -2;
        return
    end    
    if ~isfield(data.GroupInfo(1), GroupInfoColumnName)
        fieldExists = -1;
    end
    data = data.GroupInfo;
    % check all data is empty that is default blank
    if all(arrayfun(@(x) isempty(x.(GroupInfoColumnName)), data))
        fieldExists = 1;
    end
    % check any data has field
    if any(arrayfun(@(x) isstruct(x.(GroupInfoColumnName)) && isfield(x.(GroupInfoColumnName), CheckFieldName), data))
        fieldExists = 2;
    end
    % check all data has field
    if all(arrayfun(@(x) isstruct(x.(GroupInfoColumnName)) && isfield(x.(GroupInfoColumnName), CheckFieldName), data))
        fieldExists = 3;
    end
