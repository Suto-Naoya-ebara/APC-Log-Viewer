function varargout = JudgeGatingCondi(varargin)
% JUDGEGATINGCONDI M-file for JudgeGatingCondi.fig
%      JUDGEGATINGCONDI by itself, creates a new JUDGEGATINGCONDI or raises the
%      existing singleton*.
%
%      H = JUDGEGATINGCONDI returns the handle to a new JUDGEGATINGCONDI or the handle to
%      the existing singleton*.
%
%      JUDGEGATINGCONDI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in JUDGEGATINGCONDI.M with the given input arguments.
%
%      JUDGEGATINGCONDI('Property','Value',...) creates a new JUDGEGATINGCONDI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before JudgeGatingCondi_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to JudgeGatingCondi_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help JudgeGatingCondi

% Last Modified by GUIDE v2.5 27-Feb-2023 13:43:56

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @JudgeGatingCondi_OpeningFcn, ...
                   'gui_OutputFcn',  @JudgeGatingCondi_OutputFcn, ...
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

% --- Executes just before JudgeGatingCondi is made visible.
function JudgeGatingCondi_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to JudgeGatingCondi (see VARARGIN)

% Choose default command line output for JudgeGatingCondi
handles.output = 'Adapt';

% Update handles structure
guidata(hObject, handles);

GatingCondi = [];

% Insert custom Title and Text if specified by the user
% Hint: when choosing keywords, be sure they are not easily confused 
% with existing figure properties.  See the output of set(figure) for
% a list of figure properties.
if(nargin > 3)
    for index = 1:2:(nargin-3)
        if nargin-3==index, break, end
        switch lower(varargin{index})
         case 'title'
          set(hObject, 'Name', varargin{index+1});
         case 'gatingcondi'
          GatingCondi = varargin{index+1};
        end
    end
end

if isempty(GatingCondi)
    GatingCondi = GetDefaultGatingCondi();
end

SetGatingCondi(GatingCondi);
UpdateWindow(handles);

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
set(hObject, 'CloseRequestFcn', '');
% UIWAIT makes JudgeGatingCondi wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = JudgeGatingCondi_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
varargout{2} = GetGatingCondi();

% The figure can be deleted now
delete(handles.figure1);

% --- Executes on button press in pb_Adapt.
function pb_Adapt_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Adapt (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

handles.output = get(hObject,'String');

% Update handles structure
guidata(hObject, handles);

% Use UIRESUME instead of delete because the OutputFcn needs
% to get the updated handles structure.
uiresume(handles.figure1);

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

function SetGatingCondi(in_GatingCondi)
    funcGatingCondi(1, in_GatingCondi);

function [out_GatingCondi] = GetGatingCondi()
    [out_GatingCondi] = funcGatingCondi(2);

function [out_GatingCondi] = funcGatingCondi(in_mode, in_GatingCondi)
    persistent p_GatingCondi
    
    out_GatingCondi = [];
    
    switch in_mode
        case 1 % SetGatingCondi
            p_GatingCondi = in_GatingCondi;
        case 2 % GetGatingCondi
            out_GatingCondi = p_GatingCondi;
    end
        
function UpdateWindow(handles)
    GatingCondi = GetGatingCondi;
    
    if isfield(GatingCondi, 'NumGatingModel')
        set(handles.val_NumGatingModel, 'String', num2str(GatingCondi.NumGatingModel));
    end
    
    if isfield(GatingCondi, 'JudgeGatingFlg')
        set(handles.cb_JudgeGatingFlg, 'Value', GatingCondi.JudgeGatingFlg);
    end
    


function val_NumGatingModel_Callback(hObject, eventdata, handles)
    GatingCondi = GetGatingCondi();
    NumGatingModel =  str2double(get(handles.val_NumGatingModel, 'String'));
    if ~isnan(NumGatingModel) && NumGatingModel>0 && round(NumGatingModel)==NumGatingModel
        GatingCondi.NumGatingModel = NumGatingModel;
        SetGatingCondi(GatingCondi);
    end
    UpdateWindow(handles);

function cb_JudgeGatingFlg_Callback(hObject, eventdata, handles)
    GatingCondi = GetGatingCondi();
    JudgeGatingFlg = get(handles.cb_JudgeGatingFlg, 'Value');
    GatingCondi.JudgeGatingFlg = JudgeGatingFlg;
    SetGatingCondi(GatingCondi);
    UpdateWindow(handles);







