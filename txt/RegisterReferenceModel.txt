function varargout = RegisterReferenceModel(varargin)
% REGISTERREFERENCEMODEL M-file for RegisterReferenceModel.fig
%      REGISTERREFERENCEMODEL, by itself, creates a new REGISTERREFERENCEMODEL or raises the existing
%      singleton*.
%
%      H = REGISTERREFERENCEMODEL returns the handle to a new REGISTERREFERENCEMODEL or the handle to
%      the existing singleton*.
%
%      REGISTERREFERENCEMODEL('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in REGISTERREFERENCEMODEL.M with the given input arguments.
%
%      REGISTERREFERENCEMODEL('Property','Value',...) creates a new REGISTERREFERENCEMODEL or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before RegisterReferenceModel_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to RegisterReferenceModel_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help RegisterReferenceModel

% Last Modified by GUIDE v2.5 07-Jul-2022 00:19:19

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @RegisterReferenceModel_OpeningFcn, ...
                   'gui_OutputFcn',  @RegisterReferenceModel_OutputFcn, ...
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


% --- Executes just before RegisterReferenceModel is made visible.
function RegisterReferenceModel_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to RegisterReferenceModel (see VARARGIN)

% Choose default command line output for RegisterReferenceModel
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

RefStdPressure = [];
if(nargin > 3)
    for index = 1:2:(nargin-3),
        if nargin-3==index, break, end
        switch lower(varargin{index})
         case 'title'
          set(hObject, 'Name', varargin{index+1});
         case 'string'
          set(handles.text1, 'String', varargin{index+1});
        case 'refstdpressure'
         RefStdPressure = varargin{index+1};
        end
    end
end

for iRefData = 1:numel(RefStdPressure)
    if ~isempty(RefStdPressure{iRefData})
        if isfield(RefStdPressure{iRefData}, 'WaferID')
            set(handles.(['val_WaferID' num2str(iRefData)]), 'String', RefStdPressure{iRefData}.WaferID);
        end
        if isfield(RefStdPressure{iRefData}, 'ModelInfo') ...
                && ~isempty(RefStdPressure{iRefData}.ModelInfo.CMPModel) && ~isempty(RefStdPressure{iRefData}.ModelInfo.KFactor)
            set(handles.(['val_ArealessModel' num2str(iRefData)]), 'String', 'Registered');
        else
            set(handles.(['val_ArealessModel' num2str(iRefData)]), 'String', 'Not registered');
        end
        if isfield(RefStdPressure{iRefData}, 'UpdateDate')
            UpdateDate = RefStdPressure{iRefData}.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.(['val_UpdateDate' num2str(iRefData)]), 'String', strUpdateDate);
        end
    else
        set(handles.(['val_WaferID' num2str(iRefData)]), 'String', '');
        set(handles.(['val_ArealessModel' num2str(iRefData)]), 'String', '');
        set(handles.(['val_UpdateDate' num2str(iRefData)]), 'String', '');
    end
end

% UIWAIT makes RegisterReferenceModel wait for user response (see UIRESUME)
% uiwait(handles.figure1);
% Make the GUI modal
set(handles.figure1,'WindowStyle','modal')

% UIWAIT makes untitled wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = RegisterReferenceModel_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;

if get(handles.rb_RefModel1, 'Value')
    RefModelNo = 1;
elseif get(handles.rb_RefModel2, 'Value')
    RefModelNo = 2;
elseif get(handles.rb_RefModel3, 'Value')
    RefModelNo = 3;
elseif get(handles.rb_RefModel4, 'Value')
    RefModelNo = 4;
elseif get(handles.rb_RefModel5, 'Value')
    RefModelNo = 5;
end
varargout{2} = RefModelNo;
    
% The figure can be deleted now
delete(handles.figure1);

% --- Executes on button press in pb_Cancel.
function pb_Cancel_Callback(hObject, eventdata, handles)
handles.output = get(hObject,'String');

guidata(hObject, handles);

uiresume(handles.figure1);



% --- Executes on button press in pb_Adapt.
function pb_Adapt_Callback(hObject, eventdata, handles)
handles.output = get(hObject,'String');

guidata(hObject, handles);

uiresume(handles.figure1);



function val_WaferID2_Callback(hObject, eventdata, handles)
% hObject    handle to val_WaferID2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_WaferID2 as text
%        str2double(get(hObject,'String')) returns contents of val_WaferID2 as a double


% --- Executes during object creation, after setting all properties.
function val_WaferID2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_WaferID2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


