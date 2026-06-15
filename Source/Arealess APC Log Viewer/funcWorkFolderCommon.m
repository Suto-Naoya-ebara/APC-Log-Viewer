function [ out_WorkFolder ] = funcWorkFolderCommon( in_mode, in_WorkFolder )
%FUNCWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述
    persistent WorkFolderp
    
    out_WorkFolder = '';
    
    switch in_mode
        case 1 % SetWorkFolder
            WorkFolderp = in_WorkFolder;
            
        case 2 % GetWorkFolder
            out_WorkFolder = WorkFolderp;
    end

end

