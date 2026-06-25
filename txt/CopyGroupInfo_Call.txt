function varargout = CopyGroupInfo_Call(varargin)
% COPYGROUPINFO_CALL M-file for CopyGroupInfo_Call.fig
%      COPYGROUPINFO_CALL by itself, creates a new COPYGROUPINFO_CALL or raises the
%      existing singleton*.
%
%      H = COPYGROUPINFO_CALL returns the handle to a new COPYGROUPINFO_CALL or the handle to
%      the existing singleton*.
%
%      COPYGROUPINFO_CALL('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in COPYGROUPINFO_CALL.M with the given input arguments.
%
%      COPYGROUPINFO_CALL('Property','Value',...) creates a new COPYGROUPINFO_CALL or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before CopyGroupInfo_Call_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to CopyGroupInfo_Call_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help CopyGroupInfo_Call

% Last Modified by GUIDE v2.5 17-Jan-2021 14:48:34

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @CopyGroupInfo_Call_OpeningFcn, ...
                   'gui_OutputFcn',  @CopyGroupInfo_Call_OutputFcn, ...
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

% --- Executes just before CopyGroupInfo_Call is made visible.
function CopyGroupInfo_Call_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to CopyGroupInfo_Call (see VARARGIN)

% Choose default command line output for CopyGroupInfo_Call
handles.output = 'Yes';

% Update handles structure
guidata(hObject, handles);

% Insert custom Title and Text if specified by the user
% Hint: when choosing keywords, be sure they are not easily confused 
% with existing figure properties.  See the output of set(figure) for
% a list of figure properties.
if(nargin > 3)
    for index = 1:2:(nargin-3),
        if nargin-3==index, break, end
        switch lower(varargin{index})
         case 'groupnamelist'
             SetGroupNameList(varargin{index+1});
         case 'groupname'
             set(handles.val_OriGroupName, 'String', varargin{index+1});
        end
    end
end

set(hObject, 'Name', 'Copy Group Information');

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


% Make the GUI modal
set(handles.figure1,'WindowStyle','modal')

% UIWAIT makes CopyGroupInfo_Call wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = CopyGroupInfo_Call_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
varargout{2} = get(handles.val_DestGroupName, 'String');
% The figure can be deleted now
delete(handles.figure1);

% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

tempDestGroupName = get(handles.val_DestGroupName, 'String');
if isempty(strtrim(tempDestGroupName))
    return 
end

handles.output = get(hObject,'String');

% Update handles structure
guidata(hObject, handles);

% Use UIRESUME instead of delete because the OutputFcn needs
% to get the updated handles structure.
uiresume(handles.figure1);

% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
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



function val_OriGroupName_Callback(hObject, eventdata, handles)
% hObject    handle to val_OriGroupName (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_OriGroupName as text
%        str2double(get(hObject,'String')) returns contents of val_OriGroupName as a double


% --- Executes during object creation, after setting all properties.
function val_OriGroupName_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_OriGroupName (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function val_DestGroupName_Callback(hObject, eventdata, handles)
% hObject    handle to val_DestGroupName (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_DestGroupName as text
%        str2double(get(hObject,'String')) returns contents of val_DestGroupName as a double

    
% --- Executes during object creation, after setting all properties.
function val_DestGroupName_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_DestGroupName (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


function pb_DestGroupName_Callback(hObject, eventdata, handles)
    [GroupNameList] = GetGroupNameList();
    if ~isempty(GroupNameList)
        [indx,tf] = listdlg('Name','Set Destination GroupName To Copy Group Informations', 'SelectionMode','single','ListString',GroupNameList,'ListSize',[500, 150]);
        if tf == 1
            GroupName = GroupNameList{indx};
            set(handles.val_DestGroupName, 'String', GroupName);
        end
    end


function SetGroupNameList(in_GroupNameList)
    funcGroupNameList(1, in_GroupNameList);

function [out_GroupNameList] = GetGroupNameList()
    [out_GroupNameList] = funcGroupNameList(2);

function [out_GroupNameList] = funcGroupNameList(in_mode, in_GroupNameList)
    persistent p_GroupNameList

    out_GroupNameList = [];
    
    switch in_mode
        case 1 % SetGroupNameList
            p_GroupNameList = in_GroupNameList;
            
        case 2
            out_GroupNameList = p_GroupNameList;
    end
    
    
