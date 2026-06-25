function [ Err ] = InstallArealessAPC(LogProcessServerFolder, ArealessAPCWorkFolder, CreateDebugFolder, LeaveExistingData)
    Err = 0;

    if nargin < 3
        CreateDebugFolder = 0;
    end
    
    AddComment(['Set LogProcessServerFolder to ' LogProcessServerFolder]);
    AddComment(['Set ArealessAPCWorkFolder to ' ArealessAPCWorkFolder]);
    
    % Backup用フォルダの作成
    BackUpFolder = [LogProcessServerFolder 'BackUp_ArealessAPC' datestr(now,'yyyymmddHHMMSSFFF') '\'];
    AddComment(['Creating Backup Folder : ' BackUpFolder]);
    status = mkdir(BackUpFolder);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    % 既存MatlabWorkフォルダのバックアップ
    AddComment('Check if MatlabWork folder exists.');
    if exist([LogProcessServerFolder 'MatlabWork'] ,'dir') ~= 0
        AddComment('Exists.');
        AddComment('Backupping MatlabWork folder.');
        if LeaveExistingData == 1
            status = copyfile([LogProcessServerFolder 'MatlabWork'], BackUpFolder);
        else
            status = movefile([LogProcessServerFolder 'MatlabWork'], BackUpFolder);
        end
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end

    % 新規MatlabWorkフォルダの作成
    AddComment('Check if MatlabWork folder exists.');
    if exist([LogProcessServerFolder 'MatlabWork'] ,'dir') ~= 0
        AddComment('Exists.');
    else
        AddComment('Not exist.');
        AddComment('Creating MatlabWork folder.');
        status = mkdir([LogProcessServerFolder 'MatlabWork']);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    end
    
    % APCParamフォルダの作成
    AddComment('Check if APCParam folder exists.');
    if exist([LogProcessServerFolder 'MatlabWork\APCParam'] ,'dir') ~= 0
        AddComment('Exists.');
    else
        AddComment('Not exist.');
        AddComment('Creating APCParam folder.');
        status = mkdir([LogProcessServerFolder 'MatlabWork\APCParam']);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    end
    
    % Debugフォルダの作成
    if CreateDebugFolder == 1
        if exist([LogProcessServerFolder 'MatlabWork\Debug'] ,'dir') ~= 0
            AddComment('Exists.');
        else
            AddComment('Not exist.');
            AddComment('Creating Debug folder.');
            status = mkdir([LogProcessServerFolder 'MatlabWork\Debug']);
            if status == 1
                AddComment('Done.');
            else
                Err = 1;
                AddComment('Error happended.');
                SaveInstalltionLog();
                return
            end
            status = mkdir([LogProcessServerFolder 'MatlabWork\Debug\AirbagPressAPC']);
            if status == 1
                AddComment('Done.');
            else
                Err = 1;
                AddComment('Error happended.');
                SaveInstalltionLog();
                return
            end
        end
    end
    
    % Mat2007b_AirbagPressureAPC_mcrの削除
    AddComment('Check if ''Mat2007b_AirbagPressureAPC_mcr'' folder exists.');
    if exist([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC_mcr'] ,'dir') ~= 0
        AddComment('Exists.');
        AddComment('Removing ''Mat2007b_AirbagPressureAPC_mcr'' folder.');
        status = rmdir([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC_mcr'], 's');
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end

    %　Mat2007b_AirbagPressureAPC.dllのバックアップ
    AddComment('Check if ''Mat2007b_AirbagPressureAPC.dll'' file exists.');
    if exist([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC.dll'], 'file')
        AddComment('Exists.');
        AddComment('Backupping ''Mat2007b_AirbagPressureAPC.dll'' file.');
        status = movefile([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC.dll'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    % Mat2007b_AirbagPressureAPC.ctfのバックアップ
    AddComment('Check if ''Mat2007b_AirbagPressureAPC.ctf'' file exists.');
    if exist([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC.ctf'], 'file')
        AddComment('Exists.');
        AddComment('Backupping ''Mat2007b_AirbagPressureAPC.ctf'' file.');
        status = movefile([LogProcessServerFolder 'Mat2007b_AirbagPressureAPC.ctf'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    % 新しいMatlabDLLをコピー
    AddComment('Copying ''Mat2007b_AirbagPressureAPC.dll'' file.');
    status = copyfile('.\Files\Mat2007b_AirbagPressureAPC.dll', LogProcessServerFolder);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    AddComment('Copying ''Mat2007b_AirbagPressureAPC.ctf'' file.');
    status = copyfile('.\Files\Mat2007b_AirbagPressureAPC.ctf', LogProcessServerFolder);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    AddComment(['Check if ''' ArealessAPCWorkFolder ''' folder exists.']);
    if exist(ArealessAPCWorkFolder, 'dir')
        AddComment('Exists.');
    else
        AddComment('Not exist.');
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
%         ArealessAPCWorkFolder = '.\';
%         AddComment(['Changed ArealessAPCWorkFolder to ' ArealessAPCWorkFolder]);
    end
    
    AddComment(['Check if ''' ArealessAPCWorkFolder 'ArealessAPC\' ''' folder exists.']);
    if exist([ArealessAPCWorkFolder 'ArealessAPC\'], 'dir')
        AddComment('Exists.');        
    else
        AddComment('Not exist.');
        AddComment(['Creating ''' ArealessAPCWorkFolder 'ArealessAPC\' ''' folder.']);
        status = mkdir([ArealessAPCWorkFolder 'ArealessAPC\']);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    end
    
    AddComment(['Check if ''' ArealessAPCWorkFolder 'ArealessAPC\Data\' ''' folder exists.']);
    if exist([ArealessAPCWorkFolder 'ArealessAPC\Data\'], 'dir')
        AddComment('Exists.');
    else
        AddComment('Not exist.');
        AddComment(['Creating ''' ArealessAPCWorkFolder 'ArealessAPC\Data\' ''' folder.']);
        status = mkdir([ArealessAPCWorkFolder 'ArealessAPC\Data\']);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    end

    % ArealessAPCRecipeEditorのバックアップ
    AddComment('Check if ''ArealessAPC\ArealessAPCRecipeEditor_mcr'' folder exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor_mcr'], 'dir')
        AddComment('Exists.');
        AddComment('Removing ''ArealessAPC\ArealessAPCRecipeEditor_mcr'' folder.');
        [status] = rmdir([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor_mcr'], 's');
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    AddComment('Check if ''ArealessAPC\ArealessAPCRecipeEditor.exe'' file exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor.exe'], 'file')
        AddComment('Exists.');
        AddComment('Backup ''ArealessAPCRecipeEditor.exe'' file.');
        status = movefile([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor.exe'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    AddComment('Check if ''ArealessAPC\ArealessAPCRecipeEditor.ctf'' file exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor.ctf'], 'file')
        AddComment('Exists.');
        AddComment('Backup ''ArealessAPCRecipeEditor.ctf'' file.');
        status = movefile([ArealessAPCWorkFolder 'ArealessAPC\ArealessAPCRecipeEditor.ctf'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end

    % AirbagPressureAPCLogViewerのバックアップ
    AddComment('Check if ''ArealessAPC\AirbagPressureAPCLogViewer_mcr'' folder exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer_mcr'], 'dir')
        AddComment('Exists.');
        AddComment('Removing ''ArealessAPC\AirbagPressureAPCLogViewer_mcr'' folder.');
        [status] = rmdir([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer_mcr'], 's');
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    AddComment('Check if ''ArealessAPC\AirbagPressureAPCLogViewer.exe'' file exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer.exe'], 'file')
        AddComment('Exists.');
        AddComment('Backup ''AirbagPressureAPCLogViewer.exe'' file.');
        status = movefile([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer.exe'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    AddComment('Check if ''ArealessAPC\AirbagPressureAPCLogViewer.ctf'' file exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer.ctf'], 'file')
        AddComment('Exists.');
        AddComment('Backup ''AirbagPressureAPCLogViewer.ctf'' file.');
        status = movefile([ArealessAPCWorkFolder 'ArealessAPC\AirbagPressureAPCLogViewer.ctf'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    % inisettings.iniをバックアップ
    AddComment('Check if ''ArealessAPC\inisettings.ini'' file exists.');
    if exist([ArealessAPCWorkFolder 'ArealessAPC\inisettings.ini'], 'file')
        AddComment('Exists.');
        AddComment('Backup ''inisettings.ini'' file.');
        status = movefile([ArealessAPCWorkFolder 'ArealessAPC\inisettings.ini'], BackUpFolder);
        if status == 1
            AddComment('Done.');
        else
            Err = 1;
            AddComment('Error happended.');
            SaveInstalltionLog();
            return
        end
    else
        AddComment('Not exist.');
    end
    
    % ArealessAPCRecipeEditor.exeをコピー
    AddComment('Copying ''ArealessAPCRecipeEditor.exe'' file.');
    status = copyfile('.\Files\ArealessAPCRecipeEditor.exe', [ArealessAPCWorkFolder 'ArealessAPC\']);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    AddComment('Copying ''ArealessAPCRecipeEditor.ctf'' file.');
    status = copyfile('.\Files\ArealessAPCRecipeEditor.ctf', [ArealessAPCWorkFolder 'ArealessAPC\']);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    % AirbagPressureAPCLogViewer.exeをコピー
    AddComment('Copying ''AirbagPressureAPCLogViewer.exe'' file.');
    status = copyfile('.\Files\AirbagPressureAPCLogViewer.exe', [ArealessAPCWorkFolder 'ArealessAPC\']);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    AddComment('Copying ''AirbagPressureAPCLogViewer.ctf'' file.');
    status = copyfile('.\Files\AirbagPressureAPCLogViewer.ctf', [ArealessAPCWorkFolder 'ArealessAPC\']);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
    
    AddComment('Copying ''inisettings.ini'' file.');
    status = copyfile('.\Files\inisettings.ini', [ArealessAPCWorkFolder 'ArealessAPC\']);
    if status == 1
        AddComment('Done.');
    else
        Err = 1;
        AddComment('Error happended.');
        SaveInstalltionLog();
        return
    end
      
    AddComment('Installation completed successfully');
    SaveInstalltionLog();
 
    
function AddComment(strComment)

    handles = guidata(gcf);

    CommentList = get(handles.lb_InstallLog, 'String');
    NumComment = numel(CommentList);
    CommentList{NumComment+1} = strComment;
    set(handles.lb_InstallLog, 'String', CommentList, 'Value', NumComment+1);
    drawnow;
    
function SaveInstalltionLog()
    handles = guidata(gcf);

    CommentList = get(handles.lb_InstallLog, 'String');
    save('InstallationLog.mat', 'CommentList');


    