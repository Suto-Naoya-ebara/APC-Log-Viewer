function varargout = AnormalyDetectCondi(varargin)
% ANORMALYDETECTCONDI M-file for AnormalyDetectCondi.fig
%      ANORMALYDETECTCONDI by itself, creates a new ANORMALYDETECTCONDI or raises the
%      existing singleton*.
%
%      H = ANORMALYDETECTCONDI returns the handle to a new ANORMALYDETECTCONDI or the handle to
%      the existing singleton*.
%
%      ANORMALYDETECTCONDI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in ANORMALYDETECTCONDI.M with the given input arguments.
%
%      ANORMALYDETECTCONDI('Property','Value',...) creates a new ANORMALYDETECTCONDI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before AnormalyDetectCondi_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to AnormalyDetectCondi_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help AnormalyDetectCondi

% Last Modified by GUIDE v2.5 25-Jun-2025 19:22:36

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @AnormalyDetectCondi_OpeningFcn, ...
                   'gui_OutputFcn',  @AnormalyDetectCondi_OutputFcn, ...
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

% --- Executes just before AnormalyDetectCondi is made visible.
function AnormalyDetectCondi_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to AnormalyDetectCondi (see VARARGIN)

% Choose default command line output for AnormalyDetectCondi
handles.output = 'Adapt';

% Update handles structure
guidata(hObject, handles);

AlarmCondi = [];

% Insert custom Title and Text if specified by the user
% Hint: when choosing keywords, be sure they are not easily confused 
% with existing figure properties.  See the output of set(figure) for
% a list of figure properties.
if(nargin > 3)
    for index = 1:2:(nargin-3),
        if nargin-3==index, break, end
        switch lower(varargin{index})
         case 'title'
          set(hObject, 'Name', varargin{index+1});
         case 'alarmcondi'
          AlarmCondi = varargin{index+1};
        end
    end
end

if isempty(AlarmCondi)
    AlarmCondi = GetDefaultAlarmCondi();
end

SetAlarmCondi(AlarmCondi);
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

% UIWAIT makes AnormalyDetectCondi wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = AnormalyDetectCondi_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
varargout{2} = GetAlarmCondi();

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

function SetAlarmCondi(in_AlarmCondi)
    funcAlarmCondi(1, in_AlarmCondi);

function [out_AlarmCondi] = GetAlarmCondi()
    [out_AlarmCondi] = funcAlarmCondi(2);

function [out_AlarmCondi] = funcAlarmCondi(in_mode, in_AlarmCondi)
    persistent p_AlarmCondi
    
    out_AlarmCondi = [];
    
    switch in_mode
        case 1 % SetAlarmCondi
            p_AlarmCondi = in_AlarmCondi;
        case 2 % GetAlarmCondi
            out_AlarmCondi = p_AlarmCondi;
    end
        
function UpdateWindow(handles)
    AlarmCondi = GetAlarmCondi;
    
    if isfield(AlarmCondi, 'ProcessTimeAlarmType')
        set(handles.pum_ProcessTime_AlarmType, 'Value', AlarmCondi.ProcessTimeAlarmType+1);
    end
    
    if isfield(AlarmCondi, 'RefProcessTime')
        set(handles.pum_ProcessTime_RefCondi, 'Value', AlarmCondi.RefProcessTime+1);
    end
    
    if isfield(AlarmCondi, 'ProcessTimeUnit')
        set(handles.pum_ProcessTime_ThresholdUnit, 'Value', AlarmCondi.ProcessTimeUnit+1);
        if AlarmCondi.ProcessTimeUnit==0
            set(handles.lbl_ProcessTime_IncMax, 'String', 'Increment Max [s]');
            set(handles.lbl_ProcessTime_DecMax, 'String', 'Decrement Max [s]');
        else
            set(handles.lbl_ProcessTime_IncMax, 'String', 'Increment Max [%]');
            set(handles.lbl_ProcessTime_DecMax, 'String', 'Decrement Max [%]');
        end
    end
    
    if isfield(AlarmCondi, 'ProcessTimeIncMax')
        set(handles.val_ProcessTime_IncMax, 'String', num2str(AlarmCondi.ProcessTimeIncMax));
    end
    
    if isfield(AlarmCondi, 'ProcessTimeDecMax')
        set(handles.val_ProcessTime_DecMax, 'String', num2str(AlarmCondi.ProcessTimeDecMax));
    end
    
    if isfield(AlarmCondi, 'PreThickAlarmType')
        set(handles.pum_PreThick_AlarmType, 'Value', AlarmCondi.PreThickAlarmType+1);
    end
    
    if isfield(AlarmCondi, 'RefPreThick')
        set(handles.pum_PreThick_RefCondi, 'Value', AlarmCondi.RefPreThick+1);
    end
    
    if isfield(AlarmCondi, 'PreThickIncMax')
        set(handles.val_PreThick_IncMax, 'String', num2str(AlarmCondi.PreThickIncMax));
    end
    
    if isfield(AlarmCondi, 'PreThickDecMax')
        set(handles.val_PreThick_DecMax, 'String', num2str(AlarmCondi.PreThickDecMax));
    end
    
    if isfield(AlarmCondi, 'PreThickAbnormalDataCountMax')
        set(handles.val_PreThick_AbnormalCountMax, 'String', num2str(AlarmCondi.PreThickAbnormalDataCountMax));
    end
    
    if isfield(AlarmCondi, 'PreThickNoDataInArea')
        set(handles.cb_PreThick_NoDataInArea, 'Value', AlarmCondi.PreThickNoDataInArea);
    end
    
    if isfield(AlarmCondi, 'RemProfAlarmType')
        set(handles.pum_RemProf_AlarmType, 'Value', AlarmCondi.RemProfAlarmType+1);
    end
    
    if isfield(AlarmCondi, 'RefRemProf')
        set(handles.pum_RemProf_RefCondi, 'Value', AlarmCondi.RefRemProf+1);
    end
    
    if isfield(AlarmCondi, 'RemProfIncMax')
        set(handles.val_RemProf_IncMax, 'String', num2str(AlarmCondi.RemProfIncMax));
    end
    
    if isfield(AlarmCondi, 'RemProfDecMax')
        set(handles.val_RemProf_DecMax, 'String', num2str(AlarmCondi.RemProfDecMax));
    end
    
    if isfield(AlarmCondi, 'RemProfAbnormalAreaCountMax')
        set(handles.val_RemProf_AbnormalAreaMax, 'String', num2str(AlarmCondi.RemProfAbnormalAreaCountMax));
    end
    
    if isfield(AlarmCondi, 'RemProfAbnormalArealessPtCountMax')
        set(handles.val_RemProf_AbnormalArealessPtMax, 'String', num2str(AlarmCondi.RemProfAbnormalArealessPtCountMax));
    end
    
    if isfield(AlarmCondi, 'flgSkipMeasurement')
        set(handles.cb_flgSkipMeasurement, 'Value', AlarmCondi.flgSkipMeasurement);
    end
    
    if isfield(AlarmCondi, 'RefSkipMeasurementThick')
        set(handles.pum_SkipMeasurement_RefCondi, 'Value', AlarmCondi.RefSkipMeasurementThick+1);
    end
    



function pum_ProcessTime_AlarmType_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    ProcessTimeAlarmType = get(handles.pum_ProcessTime_AlarmType, 'Value')-1;
    AlarmCondi.ProcessTimeAlarmType = ProcessTimeAlarmType;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    

function pum_ProcessTime_RefCondi_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RefProcessTime = get(handles.pum_ProcessTime_RefCondi, 'Value')-1;
    AlarmCondi.RefProcessTime = RefProcessTime;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);

function pum_ProcessTime_ThresholdUnit_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    ProcessTimeUnit = get(handles.pum_ProcessTime_ThresholdUnit, 'Value')-1;
    AlarmCondi.ProcessTimeUnit = ProcessTimeUnit;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    
function val_ProcessTime_IncMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    ProcessTimeIncMax =  str2double(get(handles.val_ProcessTime_IncMax, 'String'));
    if ~isnan(ProcessTimeIncMax) && ProcessTimeIncMax>=0
        AlarmCondi.ProcessTimeIncMax = ProcessTimeIncMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);
    
function val_ProcessTime_DecMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    ProcessTimeDecMax =  str2double(get(handles.val_ProcessTime_DecMax, 'String'));
    if ~isnan(ProcessTimeDecMax) && ProcessTimeDecMax>=0
        AlarmCondi.ProcessTimeDecMax = ProcessTimeDecMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function pum_PreThick_AlarmType_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    PreThickAlarmType = get(handles.pum_PreThick_AlarmType, 'Value')-1;
    AlarmCondi.PreThickAlarmType = PreThickAlarmType;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    
function pum_PreThick_RefCondi_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RefPreThick = get(handles.pum_PreThick_RefCondi, 'Value')-1;
    AlarmCondi.RefPreThick = RefPreThick;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    
function val_PreThick_IncMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    PreThickIncMax =  str2double(get(handles.val_PreThick_IncMax, 'String'));
    if ~isnan(PreThickIncMax) && PreThickIncMax>=0
        AlarmCondi.PreThickIncMax = PreThickIncMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function val_PreThick_DecMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    PreThickDecMax =  str2double(get(handles.val_PreThick_DecMax, 'String'));
    if ~isnan(PreThickDecMax) && PreThickDecMax>=0
        AlarmCondi.PreThickDecMax = PreThickDecMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function val_PreThick_AbnormalCountMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    PreThickAbnormalDataCountMax =  str2double(get(handles.val_PreThick_AbnormalCountMax, 'String'));
    if ~isnan(PreThickAbnormalDataCountMax) && PreThickAbnormalDataCountMax>=0 && round(PreThickAbnormalDataCountMax)==PreThickAbnormalDataCountMax
        AlarmCondi.PreThickAbnormalDataCountMax = PreThickAbnormalDataCountMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function cb_PreThick_NoDataInArea_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    PreThickNoDataInArea = get(handles.cb_PreThick_NoDataInArea, 'Value');
    AlarmCondi.PreThickNoDataInArea = PreThickNoDataInArea;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);

function pum_RemProf_AlarmType_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RemProfAlarmType = get(handles.pum_RemProf_AlarmType, 'Value')-1;
    AlarmCondi.RemProfAlarmType = RemProfAlarmType;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);

function pum_RemProf_RefCondi_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RefRemProf = get(handles.pum_RemProf_RefCondi, 'Value')-1;
    AlarmCondi.RefRemProf = RefRemProf;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);

function val_RemProf_IncMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RemProfIncMax =  str2double(get(handles.val_RemProf_IncMax, 'String'));
    if ~isnan(RemProfIncMax) && RemProfIncMax>=0
        AlarmCondi.RemProfIncMax = RemProfIncMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function val_RemProf_DecMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RemProfDecMax =  str2double(get(handles.val_RemProf_DecMax, 'String'));
    if ~isnan(RemProfDecMax) && RemProfDecMax>=0
        AlarmCondi.RemProfDecMax = RemProfDecMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function val_RemProf_AbnormalAreaMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RemProfAbnormalAreaCountMax =  str2double(get(handles.val_RemProf_AbnormalAreaMax, 'String'));
    if ~isnan(RemProfAbnormalAreaCountMax) && RemProfAbnormalAreaCountMax>=0 && round(RemProfAbnormalAreaCountMax)==RemProfAbnormalAreaCountMax
        AlarmCondi.RemProfAbnormalAreaCountMax = RemProfAbnormalAreaCountMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

function val_RemProf_AbnormalArealessPtMax_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RemProfAbnormalArealessPtCountMax =  str2double(get(handles.val_RemProf_AbnormalArealessPtMax, 'String'));
    if ~isnan(RemProfAbnormalArealessPtCountMax) && RemProfAbnormalArealessPtCountMax>=0 && round(RemProfAbnormalArealessPtCountMax)==RemProfAbnormalArealessPtCountMax
        AlarmCondi.RemProfAbnormalArealessPtCountMax = RemProfAbnormalArealessPtCountMax;
        SetAlarmCondi(AlarmCondi);
    end
    UpdateWindow(handles);

    
function cb_flgSkipMeasurement_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    flgSkipMeasurement = get(handles.cb_flgSkipMeasurement, 'Value');
    AlarmCondi.flgSkipMeasurement = flgSkipMeasurement;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    
function pum_SkipMeasurement_RefCondi_Callback(hObject, eventdata, handles)
    AlarmCondi = GetAlarmCondi();
    RefSkipMeasurementThick = get(handles.pum_SkipMeasurement_RefCondi, 'Value')-1;
    AlarmCondi.RefSkipMeasurementThick = RefSkipMeasurementThick;
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);
    
function pb_SetToDefault_Callback(hObject, eventdata, handles)
    AlarmCondi = GetDefaultAlarmCondi();
    SetAlarmCondi(AlarmCondi);
    UpdateWindow(handles);






