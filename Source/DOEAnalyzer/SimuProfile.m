function varargout = SimuProfile(varargin)
% SIMUPROFILE MATLAB code for SimuProfile.fig
%      SIMUPROFILE, by itself, creates a new SIMUPROFILE or raises the existing
%      singleton*.
%
%      H = SIMUPROFILE returns the handle to a new SIMUPROFILE or the handle to
%      the existing singleton*.
%
%      SIMUPROFILE('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in SIMUPROFILE.M with the given input arguments.
%
%      SIMUPROFILE('Property','Value',...) creates a new SIMUPROFILE or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before SimuProfile_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to SimuProfile_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help SimuProfile

% Last Modified by GUIDE v2.5 23-Jan-2024 16:08:33

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @SimuProfile_OpeningFcn, ...
                   'gui_OutputFcn',  @SimuProfile_OutputFcn, ...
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


% --- Executes just before SimuProfile is made visible.
function SimuProfile_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to SimuProfile (see VARARGIN)
HeadInfo=varargin{1};
ABP=varargin{2};
ABPstr=varargin{3};
MoniRadius=varargin{4};
DoeCoeff=varargin{5};
ThickUnit=varargin{6};

SetHeadInfo(HeadInfo);
SetABP(ABP);
SetABPstr(ABPstr);
SetMoniRadius(MoniRadius);
SetDoeCoeff(DoeCoeff);
SetThickUnit(ThickUnit);

handles = InitializeWindow(hObject, eventdata, handles);
% Choose default command line output for SimuProfile
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);
set(handles.pnl_SimuProfile,'WindowStyle','modal')
uiwait(handles.pnl_SimuProfile);
% UIWAIT makes SimuProfile wait for user response (see UIRESUME)
% uiwait(handles.pnl_SimuProfile);
function [handles] = InitializeWindow(hObject, eventdata, handles)

    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP;
    
    set(handles.pnl_SimuProfile,'Position',[1,1,160,35]);
    set(handles.pnl_PressCondi,'Position',[2,8,60,25]);

    set(handles.pnl_ProfileGraph,'Position',[65,4,82,29]);
    set(handles.ax_SimuGraph,'Position',[12,3.5,66,23]);

    set(handles.lbl_Simu_Sigma, 'Position', [71,1,15,1.6]);
    set(handles.val_Simu_Sigma, 'Position', [86,1,15,1.9], 'Enable', 'inactive');
    set(handles.lbl_Simu_Range, 'Position', [105,1,15,1.6]);
    set(handles.val_Simu_Range, 'Position', [120,1,15,1.9], 'Enable', 'inactive');
    set(handles.pb_SimuSimulate, 'Position', [2,5,20,2.5]);
    set(handles.pb_SimuOutput, 'Position', [2,1,20,2.5]);
    set(handles.pb_Cancel, 'Position', [24,1,20,2.5]);
    
    xlabel(handles.ax_SimuGraph,'Radial Position [mm]');
    ylabel(handles.ax_SimuGraph,'Removal Rate Profile');
    
    ABPstr=GetABPstr();
    ABP=GetIniABP();

    for i_ab = 1 : length(ABPstr)

    row = ceil(i_ab / 4);  % Current row number
    col = mod(i_ab - 1, 4) + 1;  % Current column number (1 to 4)
  
    handles.hSimuABP(i_ab) = CreateControl('text', handles.pnl_PressCondi, [1+14*(col-1) 21-4*(row-1) 13 1.3], ['lbl_SimuABP' num2str(i_ab)], ABPstr(i_ab));
    CreateControl('edit', handles.pnl_PressCondi, [1+14*(col-1) 19.6-4*(row-1) 13 1.3], ['val_SimuABP' num2str(i_ab)], '');
    set(findobj(handles.pnl_PressCondi, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String', num2str(ABP(i_ab)));

    end




% --- Outputs from this function are returned to the command line.
function varargout = SimuProfile_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
%varargout{1} = handles.output;


% --- Executes on button press in pb_SimuSimulate.
function pb_SimuSimulate_Callback(hObject, eventdata, handles)
% hObject    handle to pb_SimuSimulate (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
    [MoniRadius] = GetMoniRadius();

    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP;

    if any(isnan(MoniRadius(:))) || any(MoniRadius(:)<0)
        errordlg('Error: Monitor points are inappropriate.')
        return
    end
    
    [tempDoeCoeff] = GetDoeCoeff();
    DoeCoeff = tempDoeCoeff.Coeff;
    if size(MoniRadius, 1) ~= size(DoeCoeff, 1)
        errordlg('Error: number of Monitor points and DOE Coefficients mismatch.')
        return
    elseif any(isnan(DoeCoeff(:)))
        errordlg('Error: Values of DOE Coefficients are inappropriate.')
        return
    end
    
    ABP = GetABP();

    if any(isnan(ABP(:))) || any(ABP(:)<0) || size(ABP,1) ~= size(DoeCoeff, 2)
        errordlg('Error: Set values of ABPs for profile simulation are inappropriate.')
        return
    end
    
    RRProfile = DoeCoeff*ABP;
    RRProfile = 60*RRProfile; % [#/s]から[#/min]に変換
    ThickUnit = GetThickUnit();

    switch ThickUnit % A/min⇒#/minに変換
        case 0
            ThickUnitStr='A';
        case 1 % #:nm
            RRProfile = RRProfile/10;
            ThickUnitStr='nm';
        case 2 % #:um
            RRProfile = RRProfile/10000;
            ThickUnitStr='um';
    end
    plot(handles.ax_SimuGraph,MoniRadius, RRProfile);
    xlabel('Radial Position [mm]');
    ylabel(['Removal Rate Profile [' ThickUnitStr '/min]']);
    grid('on');

    % Sigma, Rangeの計算
    sigma = 100*std(RRProfile)/mean(RRProfile);
    range = max(RRProfile) - min(RRProfile);
    set(handles.val_Simu_Sigma, 'String', num2str(sigma));
    set(handles.val_Simu_Range, 'String', num2str(range));

    SimuResults.MoniRadius = MoniRadius;
    SimuResults.RRProfile = RRProfile;
    SetSimuResults(SimuResults);
    
    %StatusComment('Profile simulation has completed.', handles);

% --- Executes on button press in pb_SimuOutput.
function pb_SimuOutput_Callback(hObject, eventdata, handles)
% hObject    handle to pb_SimuOutput (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    SimuResults = GetSimuResults();

    if all(isfield(SimuResults, {'MoniRadius', 'RRProfile'}))
        MoniRadius = SimuResults.MoniRadius;
        RRProfile = SimuResults.RRProfile;
        
        if size(MoniRadius, 1) ~= size(RRProfile, 1)
            errordlg('Error: Sizes of monitoring positions and profile data mismatch.');
            return 
        end
        
        %WorkFolder = GetWorkFolder();
        
        [fname, dpath, FilterIndex] = uiputfile({'*.csv', 'CSV File(*.csv)'}, 'Save simulation results');
        if FilterIndex == 1
            [fp] = fopen([dpath fname], 'w');
            if fp == 0
                errordlg('Error: File cannot open.');
                return
            end
            ThickUnit = GetThickUnit();

            switch ThickUnit % A/min⇒#/minに変換
                case 0
                    ThickUnitStr='A';
                case 1 % #:nm
                    RRProfile = RRProfile/10;
                    ThickUnitStr='nm';
                case 2 % #:um
                    RRProfile = RRProfile/10000;
                    ThickUnitStr='um';
            end
            fprintf(fp, ['Monitor Radius[mm], Removal Rate[' ThickUnitStr '/min]\n']);
            fclose(fp);
            dlmwrite([dpath fname], [MoniRadius RRProfile], '-append', 'delimiter', ',');
            %StatusComment('Saving simulation results has completed.');
        else
            errordlg('Saving simulation results was cancelled.');
            return
        end    
        
    else
        errordlg('Error: Simulation results do not exist.');
        return
    end    
catch
    errordlg('Error: Cannot export a simulated removal profile.');
end

% --- Executes on button press in pb_Cancel.
function pb_Cancel_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Cancel (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
%handles.output = get(hObject,'String');

% Update handles structure
%guidata(hObject, handles);

% Use UIRESUME instead of delete because the OutputFcn needs
% to get the updated handles structure.
close(gcf);


function val_Simu_Sigma_Callback(hObject, eventdata, handles)
% hObject    handle to val_Simu_Sigma (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_Simu_Sigma as text
%        str2double(get(hObject,'String')) returns contents of val_Simu_Sigma as a double


% --- Executes during object creation, after setting all properties.
function val_Simu_Sigma_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_Simu_Sigma (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function val_Simu_Range_Callback(hObject, eventdata, handles)
% hObject    handle to val_Simu_Range (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_Simu_Range as text
%        str2double(get(hObject,'String')) returns contents of val_Simu_Range as a double


% --- Executes during object creation, after setting all properties.
function val_Simu_Range_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_Simu_Range (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function SetHeadInfo(in_HeadInfo)
funcHeadInfo(1, in_HeadInfo);

function [out_HeadInfo] = GetHeadInfo()
[out_HeadInfo] = funcHeadInfo(2);

function [out_HeadInfo] = funcHeadInfo(in_mode, in_HeadInfo)
persistent NumAirBagp NumGRPp NumLRPp

switch in_mode
    case 1 % SetHeadInfo
        if isfield(in_HeadInfo, 'NumAirBag')
            NumAirBagp = in_HeadInfo.NumAirBag;
        end
        if isfield(in_HeadInfo, 'NumGRP')
            NumGRPp = in_HeadInfo.NumGRP;
        end
        if isfield(in_HeadInfo, 'NumLRP')
            NumLRPp = in_HeadInfo.NumLRP;
        end

    case 2 % GetHeadInfo
        out_HeadInfo.NumAirBag = NumAirBagp;
        out_HeadInfo.NumGRP = NumGRPp;
        out_HeadInfo.NumLRP = NumLRPp;
end

%For ABP
function SetABP(in_ABP)
    funcABP(1, in_ABP);

function out_ABP = GetIniABP()
    out_ABP = funcABP(2);

function out_ABP=GetABP()
    out_ABP=funcABP(3);

function out_ABP = funcABP(in_mode, in_ABP)
    persistent ABPp
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP;
    out_ABP = [];
    switch in_mode
        case 1 % SetinitialABP
            ABPp = in_ABP;
        case 2 % GetinitialABP
            out_ABP = ABPp;
        case 3
            handles = guidata(gcf);
            ABP = [zeros(NumAirBag+NumGRP+NumLRP, 1); 1];
            for i_ab = 1:NumAirBag+NumGRP+NumLRP
                ABP(i_ab) = str2double(get(findobj(handles.pnl_PressCondi, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String'));
            end
            out_ABP=ABP;
    end

%For ABPstr
function SetABPstr(in_ABPstr)
    funcABPstr(1, in_ABPstr);

function out_ABPstr = GetABPstr()
    out_ABPstr = funcABPstr(2);

function out_ABPstr = funcABPstr(in_mode, in_ABPstr)
    persistent ABPstrp
    out_ABPstr = [];
    switch in_mode
        case 1 % SetABPstr
            ABPstrp = in_ABPstr;
        case 2 % GetABPstr
            out_ABPstr = ABPstrp;
    end

%For MoniRadius
function SetMoniRadius(in_MoniRadius)
    funcMoniRadius(1, in_MoniRadius);

function out_MoniRadius = GetMoniRadius()
    out_MoniRadius = funcMoniRadius(2);

function out_MoniRadius = funcMoniRadius(in_mode, in_MoniRadius)
    persistent MoniRadiusp
    out_MoniRadius = [];
    switch in_mode
        case 1 % SetMoniRadius
            MoniRadiusp = in_MoniRadius;
        case 2 % GetMoniRadius
            out_MoniRadius = MoniRadiusp;
    end

%For DoeCoeff
function SetDoeCoeff(in_DoeCoeff)
    funcDoeCoeff(1, in_DoeCoeff);

function out_DoeCoeff = GetDoeCoeff()
    out_DoeCoeff = funcDoeCoeff(2);

% Functions ends with an `end` keyword here because the subsequent function shares the same scope otherwise.
function out_DoeCoeff = funcDoeCoeff(in_mode, in_DoeCoeff)
    persistent DoeCoeffp
    out_DoeCoeff = [];
    switch in_mode
        case 1 % SetDoeCoeff
            DoeCoeffp = in_DoeCoeff;
        case 2 % GetDoeCoeff
            out_DoeCoeff = DoeCoeffp;
    end

function SetThickUnit(in_ThickUnit)
funcThickUnit(1, in_ThickUnit);

function [out_ThickUnit] = GetThickUnit()
[out_ThickUnit] = funcThickUnit(2);

function [out_ThickUnit] = funcThickUnit(in_mode, in_ThickUnit)
persistent p_ThickUnit
out_ThickUnit = [];

switch in_mode
    case 1 % SetThickUnit
        p_ThickUnit = in_ThickUnit;
    case 2 % GetThickUnit
        out_ThickUnit = p_ThickUnit;
end

function SetSimuResults(in_SimuResults)
    funcSimuResults(1, in_SimuResults);

function [out_SimuResults] = GetSimuResults()
    [out_SimuResults] = funcSimuResults(2);

function InitializeSimuResults()
    funcSimuResults(3);
    
function [out_SimuResults] = funcSimuResults(in_mode, in_SimuResults)
    persistent SimuResultsp
    
    out_SimuResults = [];
    
    switch in_mode
        case 1 % SetSimuResults
            SimuResultsp = in_SimuResults;
            
        case 2 % GetSimuResults
            out_SimuResults = SimuResultsp;
            
        case 3 % InitializeSimuResults
            SimuResultsp = [];
    end
