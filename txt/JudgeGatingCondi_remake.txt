function varargout = JudgeGatingCondi_remake(varargin)
% JUDGEGATINGCONDI_REMAKE M-file for JudgeGatingCondi_remake.fig
%      JUDGEGATINGCONDI_REMAKE, by itself, creates a new JUDGEGATINGCONDI_REMAKE or raises the existing
%      singleton*.
%
%      H = JUDGEGATINGCONDI_REMAKE returns the handle to a new JUDGEGATINGCONDI_REMAKE or the handle to
%      the existing singleton*.
%
%      JUDGEGATINGCONDI_REMAKE('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in JUDGEGATINGCONDI_REMAKE.M with the given input arguments.
%
%      JUDGEGATINGCONDI_REMAKE('Property','Value',...) creates a new JUDGEGATINGCONDI_REMAKE or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before JudgeGatingCondi_remake_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to JudgeGatingCondi_remake_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help JudgeGatingCondi_remake

% Last Modified by GUIDE v2.5 29-May-2025 18:52:22

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @JudgeGatingCondi_remake_OpeningFcn, ...
                   'gui_OutputFcn',  @JudgeGatingCondi_remake_OutputFcn, ...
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


% --- Executes just before JudgeGatingCondi_remake is made visible.
function JudgeGatingCondi_remake_OpeningFcn(hObject, eventdata, handles, varargin)
handles.output = 'Adapt';

GatingCondi = [];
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

% Create controls
handles = InitialWindows(hObject);

guidata(hObject, handles);

UpdateWindow(handles);

% Center the dialog after all controls are created and sized
if isempty(gcbf)
    % No parent: center on screen
    ScreenUnits = get(0, 'Units');
    set(0, 'Units', 'pixels');
    ParentPos = get(0, 'ScreenSize');
    set(0, 'Units', ScreenUnits);

else
    % Center on parent figure
    ParentOldUnits = get(gcbf, 'Units');
    set(gcbf, 'Units', 'pixels');
    ParentPos = get(gcbf, 'Position');
    set(gcbf, 'Units', ParentOldUnits);

end
OldUnits = get(hObject, 'Units');
set(hObject, 'Units', 'pixels');
   
FigPos = get(hObject, 'Position');
FigPos(1) = ParentPos(1) + (ParentPos(3) - FigPos(3)) / 2;
FigPos(2) = ParentPos(2) + (ParentPos(4) - FigPos(4)) / 2;

set(hObject, 'Position', FigPos);
set(hObject, 'Units', OldUnits);

set(hObject,'WindowStyle','modal')
set(hObject, 'CloseRequestFcn', '');

uiwait(hObject);


% --- Outputs from this function are returned to the command line.
function varargout = JudgeGatingCondi_remake_OutputFcn(hObject, eventdata, handles) 
varargout{1} = handles.output;
varargout{2} = GetGatingCondi();
delete(hObject);

% --- Create all controls using CreateControl
function handles = InitialWindows(hObject)
%hObject is gating window
marginL = 1;

label_w = 30;
edit_w = 8;
cb_w = 3;
btn_w = 12;

h = 2;

v_gap = 0.5;
h_gap = 1;

fontsize = 10;

y = marginL;
handles.pb_Adapt = CreateControl('pushbutton', hObject, ...
    [marginL y btn_w h], 'pb_Adapt', 'Adapt', fontsize, @pb_Adapt_Callback);
handles.pb_Cancel = CreateControl('pushbutton', hObject, ...
    [marginL+btn_w+2 y btn_w h], 'pb_Cancel', 'Cancel', fontsize, @pb_Cancel_Callback);

y = y + h + v_gap;
handles.pnl_GatingCondition = CreateControl('uipanel', hObject, ...
    [marginL y label_w+edit_w+cb_w+6 (h+v_gap)*3], 'pnl_GatingCondition', 'Gating Condition', fontsize, []);

y = marginL;
handles.txt_NumGatingModel = CreateControl('text', handles.pnl_GatingCondition, ...
    [marginL+h_gap y-0.5 25 h], 'txt_NumGatingModel', 'Number of Gating Model:', fontsize, []);
set(handles.txt_NumGatingModel, 'HorizontalAlignment', 'left');

handles.val_NumGatingModel = CreateControl('edit', handles.pnl_GatingCondition, ...
    [marginL+h_gap+25+h_gap y edit_w h], 'val_NumGatingModel', '1', fontsize, @val_NumGatingModel_Callback);

y = y + h + v_gap;
handles.cb_JudgeGatingFlg = CreateControl('checkbox', handles.pnl_GatingCondition, ...
    [marginL+h_gap y cb_w h], 'cb_JudgeGatingFlg', '', fontsize, @cb_JudgeGatingFlg_Callback);

handles.txt_JudgeGatingFlg = CreateControl('text', handles.pnl_GatingCondition, ...
    [marginL+h_gap+cb_w+h_gap y-0.5 30 h], 'txt_JudgeGatingFlg', 'Gating Function Valid/Invalid', fontsize, []);
set(handles.txt_JudgeGatingFlg, 'HorizontalAlignment', 'left');



% Get all children (controls, panels, etc.)
allChildren = get(hObject, 'Children');

if isempty(allChildren)
    return; % No controls to resize around
end

% It's crucial to work with consistent units. We'll use 'characters' as it's common in GUIDE.
originalUnits = get(hObject, 'Units');
set(hObject, 'Units', 'characters');

% Store original units of children and set them to 'characters'
childrenUnits = get(allChildren, 'Units');
if ~iscell(childrenUnits) % Handle case of a single child
    childrenUnits = {childrenUnits};
end
set(allChildren, 'Units', 'characters');

maxRight = 0;
maxTop = 0;
for i = 1:length(allChildren)
    pos = get(allChildren(i), 'Position');
    % pos(1) is left, pos(2) is bottom, pos(3) is width, pos(4) is height
    rightEdge = pos(1) + pos(3);
    topEdge   = pos(2) + pos(4);
    
    if rightEdge > maxRight
        maxRight = rightEdge;
    end
    
    if topEdge > maxTop
        maxTop = topEdge;
    end
end

% Restore original units for all children
for i = 1:length(allChildren)
    set(allChildren(i), 'Units', childrenUnits{i});
end
% Define a margin for better appearance (in characters)
marginX = 2; 
marginY = 1;

% Get the current figure position to preserve its screen location (x, y)
figPos = get(hObject, 'Position');

% Set the new size, keeping the original bottom-left corner
figPos(3) = maxRight + marginX;
figPos(4) = maxTop + marginY;

set(hObject, 'Position', figPos);

% Restore original figure units
set(hObject, 'Units', originalUnits);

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
uiresume(ancestor(hObject, 'figure')); % Always use the parent figure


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
uiresume(ancestor(hObject, 'figure')); % Always use the parent figure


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
    


function val_NumGatingModel_Callback(hObject, eventdata)
    handles = guidata(hObject);
    GatingCondi = GetGatingCondi();
    NumGatingModel =  str2double(get(handles.val_NumGatingModel, 'String'));
    if ~isnan(NumGatingModel) && NumGatingModel>0 && round(NumGatingModel)==NumGatingModel
        GatingCondi.NumGatingModel = NumGatingModel;
        SetGatingCondi(GatingCondi);
    end
    UpdateWindow(handles);

function cb_JudgeGatingFlg_Callback(hObject, eventdata)
    handles = guidata(hObject);
    GatingCondi = GetGatingCondi();
    JudgeGatingFlg = get(handles.cb_JudgeGatingFlg, 'Value');
    GatingCondi.JudgeGatingFlg = JudgeGatingFlg;
    SetGatingCondi(GatingCondi);
    UpdateWindow(handles);


