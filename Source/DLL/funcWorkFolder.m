function [ out_Error, out_WorkFolder ] = funcWorkFolder( in_mode, in_WorkFolder )
%FUNCWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述
persistent WorkFolderp

out_Error = 0;
out_WorkFolder = '';

switch in_mode
    case 1 % SetWorkFolder
        if strcmp(in_WorkFolder(end), '\') ~= 1
            in_WorkFolder = [in_WorkFolder '\'];
        end
        WorkFolderp = in_WorkFolder;
        
    case 2 % GetWorkFolder
        if isempty(WorkFolderp) == 0
            out_WorkFolder = WorkFolderp;
        else
            out_Error = 2;
        end
end