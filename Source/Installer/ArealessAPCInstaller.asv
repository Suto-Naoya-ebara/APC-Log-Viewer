function varargout = ArealessAPCInstaller(varargin)
% AREALESSAPCINSTALLER M-file for ArealessAPCInstaller.fig
%      AREALESSAPCINSTALLER by itself, creates a new AREALESSAPCINSTALLER or raises the
%      existing singleton*.
%
%      H = AREALESSAPCINSTALLER returns the handle to a new AREALESSAPCINSTALLER or the handle to
%      the existing singleton*.
%
%      AREALESSAPCINSTALLER('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in AREALESSAPCINSTALLER.M with the given input arguments.
%
%      AREALESSAPCINSTALLER('Property','Value',...) creates a new AREALESSAPCINSTALLER or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before ArealessAPCInstaller_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to ArealessAPCInstaller_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help ArealessAPCInstaller

% Last Modified by GUIDE v2.5 30-Jun-2020 15:06:28

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @ArealessAPCInstaller_OpeningFcn, ...
                   'gui_OutputFcn',  @ArealessAPCInstaller_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT

% --- Executes just before ArealessAPCInstaller is made visible.
function ArealessAPCInstaller_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to ArealessAPCInstaller (see VARARGIN)

% Choose default command line output for ArealessAPCInstaller
handles.output = 'Yes';

% Update handles structure
guidata(hObject, handles);

% Insert custom Title and Text if specified by the user
% Hint: when choosing keywords, be sure they are not easily confused 
% with existing figure properties.  See the output of set(figure) for
% a list of figure properties.
LogProcessServerFolder = 'C:\FREX300X\LogProcessServer\';
ArealessAPCWorkFolder = 'C:\Users\Ebara\Documents\';
CreateDebugFolder = 1;
LeaveExistingData = 0;

% if(nargin > 3)
%     for index = 1:2:(nargin-3),
%         if nargin-3==index, break, end
%         switch lower(varargin{index})
%          case 'title'
%           set(hObject, 'Name', varargin{index+1});
%          case 'string'
%           set(handles.text1, 'String', varargin{index+1});
%          case 'value'
%           set(handles.val_FromStep, 'String', varargin{index+1});
%         end
%     end
% end

mh = uimenu(hObject,'Label','File');
uimenu(mh,'Label','Load Installation Log', 'Callback',{@LoadInstallationLog_Click, handles});

SetLogProcessServerFolder(LogProcessServerFolder);
SetArealessAPCWorkFolder(ArealessAPCWorkFolder, handles);
SetCreateDebugFolder(CreateDebugFolder, handles);
SetLeaveExistingData(LeaveExistingData, handles);

set(handles.cb_LeaveExistingData, 'Visible', 'off');

set(hObject, 'Name', 'Arealess APC Installer Ver.1.0.3');

% Determine the position of the dialog - centered on the callback figure
% if available, else, centered on the screen
FigPos=get(0,'DefaultFigurePosition');
OldUnits = get(hObject, 'Units');
set(hObject, 'Units', 'pixels');
OldPos = get(hObject,'Position');
FigWidth = OldPos(3);
FigHeight = OldPos(4);
if isempty(gcbf)
    ScreenUnits=get(0,'Units');
    set(0,'Units','pixels');
    ScreenSize=get(0,'ScreenSize');
    set(0,'Units',ScreenUnits);

    FigPos(1)=1/2*(ScreenSize(3)-FigWidth);
    FigPos(2)=2/3*(ScreenSize(4)-FigHeight);
else
    GCBFOldUnits = get(gcbf,'Units');
    set(gcbf,'Units','pixels');
    GCBFPos = get(gcbf,'Position');
    set(gcbf,'Units',GCBFOldUnits);
    FigPos(1:2) = [(GCBFPos(1) + GCBFPos(3) / 2) - FigWidth / 2, ...
                   (GCBFPos(2) + GCBFPos(4) / 2) - FigHeight / 2];
end
FigPos(3:4)=[FigWidth FigHeight];
set(hObject, 'Position', FigPos);
set(hObject, 'Units', OldUnits);

% Show a question icon from dialogicons.mat - variables questIconData
% and questIconMap

% Make the GUI modal
%set(handles.figure1,'WindowStyle','modal')

% UIWAIT makes ArealessAPCInstaller wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = ArealessAPCInstaller_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
if strcmp(handles.output, 'Adapt') == 1
    varargout{2} = handles.value;
else
    varargout{2} = NaN;
end
% The figure can be deleted now
delete(handles.figure1);


% --- Executes on button press in pb_Cancel.
function pb_Cancel_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Cancel (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

handles.output = get(hObject,'String');

% Update handles structure
guidata(hObject, handles);

% Use UIRESUME instead of delete because the OutputFcn needs
% to get the updated handles structure.
uiresume(handles.figure1);


% --- Executes when user attempts to close figure1.
function figure1_CloseRequestFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

if isequal(get(handles.figure1, 'waitstatus'), 'waiting')
    % The GUI is still in UIWAIT, us UIRESUME
    uiresume(handles.figure1);
else
    % The GUI is no longer waiting, just close it
    delete(handles.figure1);
end


% --- Executes on key press over figure1 with no controls selected.
function figure1_KeyPressFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Check for "enter" or "escape"
if isequal(get(hObject,'CurrentKey'),'escape')
    % User said no by hitting escape
    handles.output = 'No';
    
    % Update handles structure
    guidata(hObject, handles);
    
    uiresume(handles.figure1);
end    
    
if isequal(get(hObject,'CurrentKey'),'return')
    uiresume(handles.figure1);
end    

% --- Executes on button press in pb_Install.
function pb_Install_Callback(hObject, eventdata, handles)
    LogProcessServerFolder = GetLogProcessServerFolder();
    ArealessAPCWorkFolder = GetArealessAPCWorkFolder(handles);
    [CreateDebugFolder] = GetCreateDebugFolder(handles);
    [LeaveExistingData] = GetLeaveExistingData(handles);

    if ~exist(LogProcessServerFolder, 'dir')
        errordlg([LogProcessServerFolder 'does not exist. Installation cannnot proceed.']);
        return
    end
    if ~exist(ArealessAPCWorkFolder, 'dir')
        errordlg([ArealessAPCWorkFolder 'does not exist. Please change folder where ArealessAPC softwares to be installed.']);
        return
    end
    
    set(handles.lb_InstallLog, 'String', '', 'Value', 1);
    [ Err ] = InstallArealessAPC(LogProcessServerFolder, ArealessAPCWorkFolder, CreateDebugFolder, LeaveExistingData);
    if Err == 0
        msgbox('Installation completed successfully.');
    else
        errordlg('Error happened during installation');
    end

function LoadInstallationLog_Click(hObject, eventdata, handles)
    if exist('InstallationLog.mat', 'file')
        data = load('InstallationLog.mat', 'CommentList');
        set(handles.lb_InstallLog, 'String', data.CommentList, 'Value', 1);
    else
        errordlg('Installation Log doesnot exist');
    end

function SetLogProcessServerFolder(in_LogProcessServerFolder)
    funcLogProcessServerFolder(1, in_LogProcessServerFolder);
    
function [out_LogProcessServerFolder] = GetLogProcessServerFolder()
    [out_LogProcessServerFolder] = funcLogProcessServerFolder(2);

function [out_LogProcessServerFolder] = funcLogProcessServerFolder(in_mode, in_LogProcessServerFolder)
    persistent p_LogProcessServerFolder

    out_LogProcessServerFolder = [];
    
    switch in_mode
        case 1
            p_LogProcessServerFolder = in_LogProcessServerFolder;
        case 2
            out_LogProcessServerFolder = p_LogProcessServerFolder;
    end

function SetArealessAPCWorkFolder(in_ArealessAPCWorkFolder, handles)
    if ~any(strcmp(in_ArealessAPCWorkFolder(end), {'\', '/'}))
        in_ArealessAPCWorkFolder = [in_ArealessAPCWorkFolder, '\'];
    end
    set(handles.val_ArealessAPCPath, 'String', in_ArealessAPCWorkFolder);

    
function [out_ArealessAPCWorkFolder] = GetArealessAPCWorkFolder(handles)
    out_ArealessAPCWorkFolder = get(handles.val_ArealessAPCPath, 'String');

function pb_ArealessAPCPath_Callback(hObject, eventdata, handles)

ArealessAPCWorkFolder = GetArealessAPCWorkFolder(handles);
title = 'Select Folder ArealessAPC softwares to be installed';

selpath = uigetdir(ArealessAPCWorkFolder,title);

if selpath ~= 0
    SetArealessAPCWorkFolder(selpath, handles);
end

function SetCreateDebugFolder(in_CreateDebugFolder, handles)
    set(handles.cb_CreateDebugFolder, 'Value', in_CreateDebugFolder);
    
function [out_CreateDebugFolder] = GetCreateDebugFolder(handles)
    out_CreateDebugFolder = get(handles.cb_CreateDebugFolder, 'Value');
    
function SetLeaveExistingData(in_LeaveExistingData, handles)
    set(handles.cb_LeaveExistingData, 'Value', in_LeaveExistingData);
    
function [out_LeaveExistingData] = GetLeaveExistingData(handles)
    out_LeaveExistingData = get(handles.cb_LeaveExistingData, 'Value');


% --- Executes on button press in cb_LeaveExistingData.
function cb_LeaveExistingData_Callback(hObject, eventdata, handles)
% hObject    handle to cb_LeaveExistingData (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of cb_LeaveExistingData


