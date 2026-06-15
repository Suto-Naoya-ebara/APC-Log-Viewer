function varargout = DOEAnalyzer(varargin)
% DOE_Analyzer M-file for DOE_Analyzer.fig
%      DOE_Analyzer by itself, creates a new DOE_Analyzer or raises the
%      existing singleton*.
%
%      H = DOE_Analyzer returns the handle to a new DOE_Analyzer or the handle to
%      the existing singleton*.
%
%      DOE_Analyzer('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in DOE_Analyzer.M with the given input arguments.
%
%      DOE_Analyzer('Property','Value',...) creates a new DOE_Analyzer or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before DOE_Analyzer_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to DOE_Analyzer_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help DOE_Analyzer

% Last Modified by GUIDE v2.5 15-Mar-2024 15:07:14

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @DOE_Analyzer_OpeningFcn, ...
    'gui_OutputFcn',  @DOE_Analyzer_OutputFcn, ...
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

% --- Executes just before DOE_Analyzer is made visible.
function DOE_Analyzer_OpeningFcn(hObject, eventdata, handles, varargin)
% Choose default command line output for DOE_Analyzer
handles.output = 'Yes';

%%%%% Default�ݒ� %%%%%
[Config, HeadInfo, MonitorCondi, WorkFolder] = GetDefaultParam();
OpeMode=Config.OpeMode;
DoeData = [];
DoeCoeff = [];
ThickUnit = 0;



if(nargin > 3)
    for index = 1:2:(nargin-3)
        if nargin-3==index, break, end

        switch lower(varargin{index})
            case 'title'
                set(hObject, 'Name', varargin{index+1});
            case 'opemode' % ���͈������̃I�y���[�V�������[�h�`�F�b�N
                % ('linkage'�̏ꍇ�͘A�g���[�h����)
                OpeMode = varargin{index+1};
            case 'monicondi'
                MonitorCondi = varargin{index+1};
            case 'headinfo'
                HeadInfo = varargin{index+1};
            case 'doedata'
                DoeData = varargin{index+1};
            case 'doecoeff'
                DoeCoeff = varargin{index+1};
            case 'thickunit'
                ThickUnit = varargin{index+1};
            case 'workfolder'
                WorkFolder = varargin{index+1};
            case 'calcucondi'
                CalcuCondi = varargin{index+1};
            case 'mode'
                OpeMode = varargin{index+1};
            case 'path'
                path = varargin{index+1};
        end
    end
end
save('Input_DOEAnalyzer.mat');

if strcmpi(OpeMode, 'clc')
    [HeadInfo, MonitorCondi, WorkFolder, ThickUnit, h] = ReadDOEAnalyzerTmp(path);
    if h~=0
        %         set(h,'deleteFcn',{'CloseAppli', gcf})
        handles.output = 'No';
        guidata(hObject, handles);
        return
    end
end

SetOpeMode(OpeMode);
SetHeadInfo(HeadInfo);
SetMonitorCondi(handles,MonitorCondi);
SetWorkFolder(WorkFolder);
SetThickUnit(ThickUnit);
LoadSimRespFile();
% ��ʏ�����
handles = InitializeWindow(hObject, eventdata, handles);
% �ێ��������̃N���A
ClearActualData();
ClearDoeCoeff();
ClearRespData2();
ClearBaseline();
ClearLevelAdjustCondi();
% ���j���[�o�[�̐ݒ�
% mh1 = uimenu(hObject,'Label','FILE');
%     uimenu(mh1,'Label','Create format file of DOE results','Accelerator','C', ...
%         'Callback',{@Load_CreateFormatFile_Click});
SetStatus(1);
NumPress = HeadInfo.NumAirBag+HeadInfo.NumGRP+HeadInfo.NumLRP;
ValidFlg = zeros(NumPress, 1);
SetABPValidity(ValidFlg);

if isempty(DoeData) ~= 1      %%set doe data from APC
    SetActualData(1,DoeData);
    set(handles.txt_ActualData, 'String','DOE Data from ABP-APC');
    MoniRadius = unique(round(DoeData.Radius *10)/10);
    SetMoniRadius(MoniRadius);
    NumPress = HeadInfo.NumAirBag+HeadInfo.NumGRP+HeadInfo.NumLRP;
    ValidFlg = NaN * ones(NumPress, 1);
    for i_press = 1:NumPress
        if max(DoeData.Condi(i_press, :))-min(DoeData.Condi(i_press, :)) >= 1
            ValidFlg(i_press) = 1;
        else
            ValidFlg(i_press) = 0;
        end
        set(handles.hABP(i_press), 'String', DoeData.PressName{i_press});
    end
    SetABPValidity(ValidFlg);
    SetStatus(2);

    if isempty(DoeCoeff) ~= 1
        SetDoeCoeff(DoeCoeff, handles);
        SetStatus(3);
    end
end

if isfield(MonitorCondi,'GRPValid') && isfield(MonitorCondi,'LRPValid')
    ValidFlg = ValidFlg & [ones(HeadInfo.NumAirBag,1); MonitorCondi.GRPValid; MonitorCondi.LRPValid];
end
SetABPValidity(ValidFlg);

AppliName='DOE Analyzer';
Version=GetDOEAnalyzerInfo();
set(hObject,'Name',[AppliName ' Ver.' Version]);

UpdateWindow(handles);
handles.flginitialize = 1;
StatusComment('Ready');

% Determine the position of the dialog - centered on the callback figure
% if available, else, centered on the screen
FigPos=get(0,'DefaultFigurePosition');
OldUnits = get(hObject, 'Units');
set(hObject, 'Units', 'pixels');
OldPos = get(hObject,'Position');
FigWidth = OldPos(3);
FigHeight = OldPos(4);
% if isempty(gcbf)
ScreenUnits=get(0,'Units');
set(0,'Units','pixels');
ScreenSize=get(0,'ScreenSize');
set(0,'Units',ScreenUnits);

FigPos(1)=1/2*(ScreenSize(3)-FigWidth);
FigPos(2)=2/3*(ScreenSize(4)-FigHeight);
% else
%     GCBFOldUnits = get(gcbf,'Units');
%     set(gcbf,'Units','pixels');
%     GCBFPos = get(gcbf,'Position');
%     set(gcbf,'Units',GCBFOldUnits);
%     FigPos(1:2) = [(GCBFPos(1) + GCBFPos(3) / 2) - FigWidth / 2, ...
%                    (GCBFPos(2) + GCBFPos(4) / 2) - FigHeight / 2];
% end
FigPos(3:4)=[FigWidth FigHeight];
set(hObject, 'Position', FigPos);
set(hObject, 'Units', OldUnits);

% Update handles structure
guidata(hObject, handles);

% Make the GUI modal
set(handles.pnl_DOEAnalyzer,'WindowStyle','modal')
set(gcf, 'Visible', 'on');


% UIWAIT makes DOE_Analyzer wait for user response (see UIRESUME)
uiwait(handles.pnl_DOEAnalyzer);

% --- Outputs from this function are returned to the command line.
function varargout = DOE_Analyzer_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
OpeMode = GetOpeMode();
% if GetOpeMode() == 1 % DOE��͌��ʂ�߂�l�ɐݒ�
if strcmpi(OpeMode, 'linkage') % DOE��͌��ʂ�߂�l�ɐݒ�
    Results.time = 0;
    Results.radius = GetMoniRadius();
    Results.DoeCoeff = GetDoeCoeff();
    Results.DoeData = GetActualData();
    varargout{2} = Results;
    % else
    %     Results = [];
end
% varargout{2} = Results;
% The figure can be deleted now
close(figure(1));
close(figure(2));
close(figure(3));
delete(handles.pnl_DOEAnalyzer);

% --- Executes on button press in pb_Adapt.
function pb_Adapt_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Adapt (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    handles.output = get(hObject,'String');

    % Update handles structure
    guidata(hObject, handles);
    OpeMode = GetOpeMode();
    % Use UIRESUME instead of delete because the OutputFcn needs
    % to get the updated handles structure.
    if strcmpi(OpeMode, 'linkage') % �A�g���[�h�̏ꍇ
        uiresume(handles.pnl_DOEAnalyzer);
    else % �P�ƃ��[�h�̏ꍇ
        MoniRadius = GetMoniRadius();
        tempDoeCoeff = GetDoeCoeff();
        DoeCoeff = tempDoeCoeff.Coeff;
        [DoeData,RespData] = GetActualData();

        WorkFolder = GetWorkFolder();
        [fname, dpath, FilterIndex] = uiputfile({'*.csv', 'CSV File(*.csv)'; '*.mat', 'Matlab Files(*.mat)'},'Save as','Response Data');
        if FilterIndex == 1
            SetWorkFolder(dpath);
            [fp] = fopen([dpath fname], 'w');
            if fp == 0
                StatusComment('Error: File cannot open.');
                return
            end
            %             if isempty(DoeData)
            %                 PressName=RespData.Label;
            %             else
            %                 PressName = DoeData.PressName;
            %             end
            PressName=tempDoeCoeff.Label;
            NumPressName = size(PressName, 1);
            strlabel='Monitor Radius[mm]';
            for i_press = 1:NumPressName
                strlabel = [strlabel ',' PressName{i_press}];
            end
            if NumPressName<size(DoeCoeff,2)
                strlabel = [strlabel ',Offset'];
            end
            fprintf(fp, [strlabel '\n']);
            fclose(fp);
            dlmwrite([dpath fname], [MoniRadius DoeCoeff], '-append', 'delimiter', ',');
        elseif FilterIndex == 2
            CMPModel.time = 0;
            CMPModel.radius = MoniRadius;
            CMPModel.Coeffi = DoeCoeff;
            [ABP] = GetSimuABP();
            PoliRcp.abp = ABP;
            save([dpath fname], 'CMPModel', 'PoliRcp');
        end
    end
catch
    errordlg('Error happened during creating a response factor file.')
end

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
uiresume(handles.pnl_DOEAnalyzer);

% --- Executes when user attempts to close pnl_DOEAnalyzer.
function pnl_DOEAnalyzer_CloseRequestFcn(hObject, eventdata, handles)
% hObject    handle to pnl_DOEAnalyzer (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

if isequal(get(handles.pnl_DOEAnalyzer, 'waitstatus'), 'waiting')
    % The GUI is still in UIWAIT, us UIRESUME
    uiresume(handles.pnl_DOEAnalyzer);
else
    % The GUI is no longer waiting, just close it
    delete(handles.pnl_DOEAnalyzer);
end

%% �p�����[�^�����l�̐ݒ�
function [Config, HeadInfo, MonitorCondi, WorkFolder] = GetDefaultParam()
Config.OpeMode='standalone';

HeadInfo.NumAirBag = 10; % �G�A�o�b�O��
HeadInfo.NumGRP = 1; % GRP��
HeadInfo.NumLRP = 2; % LRP��

MonitorCondi.InRadiusDoe = 0.5;
MonitorCondi.PitchRadiusDoe = 1;
MonitorCondi.NumRadiusDoe = 148;

WorkFolder = './Data';


%% CLC���[�h�N���� Temporal File �̓ǂݏo��
function [HeadInfo, MonitorCondi, ResponseFilePath, ThickUnit, err] = ReadDOEAnalyzerTmp(path)
HeadInfo = [];
MonitorCondi = [];
ResponseFilePath = [];
ThickUnit = [];
err = 0;

if exist(path, 'file')
    [ Err, ReturnedData, nSize ] = ReadInifile( 'HeadInfo', 'NumABP', path, 'number');
    if ~Err
        NumAirBag = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'HeadInfo', 'NumGRP', path, 'number');
    if ~Err
        NumGRP = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'HeadInfo', 'NumLRP', path, 'number');
    if ~Err
        NumLRP = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'HeadInfo', 'AreaWidth', path, 'number');
    if ~Err
        AreaWidth = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'CmpSpec', 'EdgeProfInRadius', path, 'number');
    if ~Err
        EdgeProfInRadius = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'CmpSpec', 'EdgeProfOutRadius', path, 'number');
    if ~Err
        EdgeProfOutRadius = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'CmpSpec', 'EdgeProfDivisionNum', path, 'number');
    if ~Err
        EdgeProfDivisionNum = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'CmpSpec', 'ThickUnit', path, 'number');
    if ~Err
        ThickUnit = ReturnedData;
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    [ Err, ReturnedData, nSize ] = ReadInifile( 'ResponseFile', 'Path', path, 'string');
    if ~Err
        ResponseFilePath = ReturnedData{1};
    else
        err=errordlg('DOEAnalyzer temporal file inappropriate');
        return
    end

    PitchRadiusDoe = (EdgeProfOutRadius-EdgeProfInRadius)/EdgeProfDivisionNum;
    InRadiusDoe = EdgeProfInRadius+PitchRadiusDoe/2;
    NumRadiusDoe = floor((min(sum(AreaWidth),EdgeProfOutRadius)-PitchRadiusDoe/2)/PitchRadiusDoe)+1;

    HeadInfo = struct('NumAirBag', NumAirBag, 'NumGRP', NumGRP, 'NumLRP', NumLRP);
    MonitorCondi = struct('InRadiusDoe', InRadiusDoe, 'PitchRadiusDoe', PitchRadiusDoe, 'NumRadiusDoe', NumRadiusDoe);
else
    err=errordlg('DOEAnalyzer temporal file was not found');
    return
end

%% ��ʐ���
%----- ��ʂ̏����� -----
function [handles] = InitializeWindow(hObject, eventdata, handles)
OpeMode = GetOpeMode();


[HeadInfo] = GetHeadInfo();
NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
NumGRP = HeadInfo.NumGRP; % GRP��
NumLRP = HeadInfo.NumLRP; % LRP��
set(handles.pnl_DOEAnalyzer, 'Position', [1, 1, 130, 54]);

% set(handles.pnl_data, 'Position', [0.5,39, 129.5,15]);

%simulation DOE Data

set(handles.pnl_ActualData, 'Position', [1,28, 128,25.5]);

% DOE�f�[�^�̒P�ʐݒ�
set(handles.lbl_DOEUnitRemRate, 'Position',  [3.5,0,20,1.5]);
set(handles.str_DOEUnitRemRate, 'Position', [25,0.2, 10, 1.6], 'Enable', 'inactive', 'String', [GetStrThickUnit() '/min']);

% DOE�f�[�^�̓ǂݏo��
set(handles.pnl_LoadActualData, 'Position', [1, 17, 125, 6.8]);
set(handles.pb_LoadActualData, 'Position', [53,2,20,2.5]);
set(handles.pb_LoadActualData, 'Callback',{@pb_LoadActualData_Callback,handles});
set(handles.txt_ActualData, 'Position', [1,2,50,2.5],'Enable', 'inactive');
set(handles.pb_LevelAdjust, 'Position', [78,2,20,2.5]);
set(handles.pb_ShowGraphDoeData,'Position', [103,2,20,2.5]);

% DOE�f�[�^�␳

%set(handles.pop_fittingmode,'Position',[1, 0.3, 16, 2]);

%set(handles.pnl_AnalyzeCondi, 'Position', [1, 26, 128, 18]);
% Monitor�_�̐ݒ�
set(handles.pnl_MoniPts, 'Position', [1, 9, 125, 7]);
set(handles.val_MonitorRadius, 'Position', [1,3,123,1.6]);
set(handles.lbl_InRadiusMoni, 'Position', [19,0.5,20,1.3]);
set(handles.val_InRadiusMoni, 'Position', [39,0.5,7,1.6]);
set(handles.lbl_PitchRadiusMoni, 'Position', [46,0.5,16,1.3]);
set(handles.val_PitchRadiusMoni, 'Position', [62,0.5,7,1.6]);
set(handles.lbl_NumRadiusMoni, 'Position', [69,0.5,13,1.3]);
set(handles.val_NumRadiusMoni, 'Position', [82,0.5,7,1.6]);
set(handles.pb_MoniRadius_Set, 'Position', [90,0.5,12,2]);
set(handles.pb_MonitorPoint, 'Position', [103,0.5,21,2]);

set(handles.pnl_AirBagSelect,'Position', [1, 2.5, 125, 6]);
set(handles.cb_CheckAll, 'Position', [110, 1,14,1.3]);
set(handles.lbl_NumAver, 'Position', [72,0.5,18,1.3]);
set(handles.val_NumAver, 'Position', [90,0.5,8,1.6]);
set(handles.unt_NumAver, 'Position', [98.5,0.5,30,1.3]);

set(handles.pnl_RespData2, 'Position', [1,21.5, 128, 6]);
set(handles.pb_LoadRespData2, 'Position', [54,1,20,2.5]);
set(handles.popup_HybridFile, 'Position', [2,0,50,3.5]);
%set(handles.popup_HybridFile,'Visible','On');
set(handles.popup_HybridFile,'String',GetSimRespFileList());
set(handles.pb_ShowRespData2,'Position', [105,1,20,2.5]);
set(handles.pb_ShowRespData2, 'Callback',{@pb_ShowRespData2_Callback,handles});

set(handles.pnl_RespAdjust, 'Position', [1,9, 128, 12]);
set(handles.pnl_LoadBaselineData, 'Position', [1, 3.6, 125, 6.8]);
set(handles.pb_LoadBaselineData,'Position',[53,2.2,20,2.5]);
set(handles.pb_LoadBaselineData, 'Callback',{@pb_LoadBaselineData_Callback,handles});
set(handles.txt_BaselineFile, 'Position', [1,2.2,50,2.5],'Enable', 'inactive');
set(handles.pb_ShowBaselineData,'Position', [103,2.2,20,2.5]);
set(handles.pb_ShowBaselineData, 'Callback',{@pb_ShowBaselineData_Callback,handles});
set(handles.lbl_BaseUnitRemRate, 'Position',  [3.5,0,20,1.5]);
set(handles.str_BaseUnitRemRate, 'Position', [25,0.2, 10, 1.6], 'Enable', 'inactive', 'String', [GetStrThickUnit() '/min']);

set(handles.popup_RespAdjust, 'Position', [36,0,28,2.5]);
set(handles.txt_RespAdjust, 'Position', [0,0,35,2.2]);


set(handles.pb_Calculate, 'Position', [2,5.5,20,2.5]);
set(handles.pb_ShowGraphDoeCoeff, 'Position', [55,5.5,20,2.5]);
set(handles.pb_Simulate, 'Position', [106,5.5,20,2.5]);
set(handles.pb_Simulate, 'Callback',{@pb_Simulate_Callback,handles});

set(handles.pb_Adapt, 'Position', [80,2,20,2.5]);
set(handles.pb_Cancel, 'Position', [106,2,20,2.5]);

set(handles.edt_StatusComment, 'Position', [1,0.2,128,1.6]);
%
% �G�A�o�b�O�`�F�b�N�{�b�N�X�̕\��
NumABP = NumAirBag;
for i_ab = 1:NumABP
    if NumAirBag == 1
        strAB = 'ABP';
    else
        strAB = ['ABP' num2str(i_ab)];
    end
    handles.hABP(i_ab) = CreateControl('checkbox', handles.pnl_AirBagSelect, [2+12*(i_ab-1) 3 11 1.3], ['cb_ABP' num2str(i_ab)], strAB);

end

NumRRP = NumGRP+NumLRP;
for i_ab = 1:NumRRP
    if i_ab <= NumGRP
        if NumGRP == 1
            if NumLRP == 0
                strAB = 'RRP';
            else
                strAB = 'GRP';
            end
        else
            if NumLRP == 0
                strAB = ['RRP' num2str(i_ab)];
            else
                strAB = ['GRP' num2str(i_ab)];
            end
        end
    else
        if NumLRP == 1
            strAB = 'LRP';
        else
            strAB = ['LRP' num2str(i_ab-NumGRP)];
        end
    end
    handles.hABP(i_ab+NumABP) = CreateControl('checkbox', handles.pnl_AirBagSelect, [2+12*(i_ab-1) 1 11 1.3], ['cb_ABP' num2str(NumABP+i_ab)], strAB);

end

%     if GetOpeMode() == 1 % '�A�g���[�h�ŋN�������ꍇ'
if strcmpi(OpeMode, 'linkage') % '�A�g���[�h�ŋN�������ꍇ'
    set(handles.pb_Adapt, 'String', 'Adapt');
%     set(handles.val_MonitorRadius, 'Enable', 'on');
%     set(handles.val_InRadiusMoni, 'Enable', 'on');
%     set(handles.val_PitchRadiusMoni, 'Enable', 'on');
%     set(handles.val_NumRadiusMoni, 'Enable', 'on');
%     set(handles.pb_MoniRadius_Set, 'Enable', 'on');
%     set(handles.pb_MonitorPoint, 'Enable', 'on');

    pb_MoniRadius_Set_Callback(hObject, eventdata, handles);

    if NumGRP > 0
        for i_ab = 1:NumGRP
            if MonitorCondi.GRPValid(i_ab) == 1
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(NumAirBag+i_ab)]), 'Enable', 'on');
                %set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+i_ab)]), 'Enable', 'on');
            else
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(NumAirBag+i_ab)]), 'Enable', 'off');
                %set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+i_ab)]), 'Enable', 'off');
            end
        end
    end

    if NumLRP >0
        for i_ab = 1:NumLRP
            if MonitorCondi.LRPValid(i_ab) == 1
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'on');
                %set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'on');
            else
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'off');
                %set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'off');
            end
        end
    end
elseif strcmpi(OpeMode, 'clc') % 'CLC���[�h�ŋN�������ꍇ'
    pb_MoniRadius_Set_Callback(hObject, eventdata, handles);
end

%----- ��ʂ̍X�V -----
function UpdateWindow(handles)

status = GetStatus();
OpeMode = GetOpeMode();

%     if OpeMode == 1 % �A�g���[�h
    if strcmpi(OpeMode, 'linkage') % �A�g���[�h
        set(handles.val_MonitorRadius, 'Enable', 'off');
        set(handles.val_InRadiusMoni, 'Enable', 'off');
        set(handles.val_PitchRadiusMoni, 'Enable', 'off');
        set(handles.val_NumRadiusMoni, 'Enable', 'off');
        set(handles.pb_MoniRadius_Set, 'Enable', 'off');
        set(handles.pb_MonitorPoint, 'Enable', 'off');

%    elseif OpeMode == 2 % CLC���[�h
    elseif strcmpi(OpeMode, 'clc') % CLC���[�h
        set(handles.val_MonitorRadius, 'Enable', 'off');
        set(handles.val_InRadiusMoni, 'Enable', 'off');
        set(handles.val_PitchRadiusMoni, 'Enable', 'off');
        set(handles.val_NumRadiusMoni, 'Enable', 'off');
        set(handles.pb_MoniRadius_Set, 'Enable', 'off');
        set(handles.pb_MonitorPoint, 'Enable', 'off');
        
    else % �P�ƃ��[�h
        set(handles.val_MonitorRadius, 'Enable', 'on');
        set(handles.val_InRadiusMoni, 'Enable', 'on');
        set(handles.val_PitchRadiusMoni, 'Enable', 'on');
        set(handles.val_NumRadiusMoni, 'Enable', 'on');
        switch status
            case 1 %�N������
                set(handles.pb_MoniRadius_Set, 'Enable', 'on');
                set(handles.pb_MonitorPoint, 'Enable', 'off');
            case 2 %DOE���ʓǂݍ��݌�
                set(handles.pb_MoniRadius_Set, 'Enable', 'on');
                set(handles.pb_MonitorPoint, 'Enable', 'on');
            case 3 %�d��A�v�Z��
                set(handles.pb_MoniRadius_Set, 'Enable', 'on');
                set(handles.pb_MonitorPoint, 'Enable', 'on');
            case 4 
                set(handles.pb_MoniRadius_Set, 'Enable', 'on');
                set(handles.pb_MonitorPoint, 'Enable', 'on');
        end
    end
switch status
    case 1 %�N������
        set(handles.pb_LoadActualData, 'Enable', 'on');
        set(handles.pb_LevelAdjust,'Enable', 'off');
        set(handles.pb_ShowGraphDoeData, 'Enable', 'off');
        set(handles.pb_MoniRadius_Set, 'Enable', 'off');
        set(handles.pb_MonitorPoint, 'Enable', 'off');
        set(handles.pb_Calculate, 'Enable', 'off');
        set(handles.pb_LoadRespData2,'Enable','off');
        set(handles.popup_HybridFile,'Enable','off');
        set(handles.pb_ShowRespData2,'Enable','off');
        set(handles.cb_CheckAll,'Enable', 'off');
        set(handles.pb_Calculate, 'Enable','off');
        set(handles.pb_ShowGraphDoeCoeff, 'Enable','off');
        set(handles.pb_Simulate,'Enable','off');
        set(handles.pb_Adapt,'Enable','off');
        set(handles.pb_LoadBaselineData,'Enable','off');
        set(handles.txt_BaselineFile, 'Enable','off');
        set(handles.pb_ShowBaselineData,'Enable','off');
        set(handles.popup_RespAdjust, 'Enable','off');
        set(handles.txt_RespAdjust, 'Enable','off');

    case 2 %Actual Data�ǂݍ��݌�
        set(handles.pb_LoadActualData, 'Enable', 'on');
        set(handles.pb_LevelAdjust,'Enable', 'on');
        set(handles.pb_ShowGraphDoeData, 'Enable', 'on');
        set(handles.pb_MoniRadius_Set, 'Enable', 'on');
        set(handles.pb_MonitorPoint, 'Enable', 'on');
        set(handles.pb_Calculate, 'Enable', 'on');
        set(handles.pb_LoadRespData2,'Enable','on');
        set(handles.popup_HybridFile,'Enable','on');
        set(handles.cb_CheckAll,'Enable', 'on');
        set(handles.pb_ShowGraphDoeCoeff, 'Enable','off');
        set(handles.pb_Simulate,'Enable','off');
        set(handles.pb_Adapt,'Enable','off');
        set(handles.pb_LoadBaselineData,'Enable','on');
        set(handles.txt_BaselineFile, 'Enable','on');

    case 3 %�d��A�v�Z��
        set(handles.pb_MoniRadius_Set, 'Enable', 'on');
        set(handles.pb_MonitorPoint, 'Enable', 'on');
        set(handles.pb_Calculate, 'Enable', 'on');
        set(handles.pb_Adapt, 'Enable', 'on');
        set(handles.pb_ShowGraphDoeCoeff, 'Enable','on');
        set(handles.pb_Simulate,'Enable','on');

    case 4 %After baseline load
        set(handles.pb_LoadBaselineData,'Enable','on');
        set(handles.txt_BaselineFile, 'Enable','on');
        set(handles.pb_ShowBaselineData,'Enable','on');
        set(handles.popup_RespAdjust, 'Enable','on');
        set(handles.txt_RespAdjust, 'Enable','on');
        set(handles.pb_LoadRespData2,'Enable','on');
        set(handles.popup_HybridFile,'Enable','on');
        %
end

%----- Status�̊Ǘ��� -----
function SetStatus(in_status)
funcStatus(1, in_status);

function [out_status] = GetStatus()
[out_status] = funcStatus(2);

function [out_status] = funcStatus(in_mode, in_status)
persistent statusp

out_status = [];

switch in_mode
    case 1 % SetStatus
        statusp = in_status;
    case 2 % GetStatus
        out_status = statusp;
end

%% Load Response data file for combining
% --- Executes on button press in pb_LoadRespData2.
function pb_LoadRespData2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_LoadRespData2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    RespData=GetRespData2();
    if ~isempty(RespData)
        ClearRespData2();
        set(handles.pb_LoadRespData2,'String','Load');
        set(handles.popup_HybridFile, 'Value', 1);
        set(handles.popup_HybridFile, 'String',GetSimRespFileList());
        set(handles.pb_ShowRespData2,'Enable', 'off');
        return
    end

    WorkFolder = GetWorkFolder();

    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'CSV Files (*.csv)'},'Load Response coefficients Data', WorkFolder);

    if FilterIndex == 0
        StatusComment('Loading data is cancelled.');
        return
    else
        SetWorkFolder(dpath);
        FileName = [dpath fname];
        [fp] = fopen(FileName);
        if fp <= 0, return; end % File??�e��???��???��
        tempdata = textscan(fp, '%s', 'delimiter', '\n');
        fclose(fp);
        tempdata=tempdata{1};
        [RespModel,err]=ReadRespData(tempdata);
        if err==0
            SetRespData2(RespModel);
            set(handles.popup_HybridFile, 'Value', 1);
            set(handles.popup_HybridFile, 'String', fname);
            set(handles.pb_ShowRespData2,'Enable', 'on');
            StatusComment('Response data file is loaded for combining');
            set(handles.pb_LoadRespData2,'String','Unload');
        elseif err==-1
            StatusComment('Error:Incorrect number of airbag response.');
            ClearRespData2();
            set(handles.popup_HybridFile, 'Value', 1);
            set(handles.popup_HybridFile, 'String',GetSimRespFileList());
            set(handles.pb_ShowRespData2,'Enable', 'off');
        else
            StatusComment('Error:Response data file may be broken.');
            ClearRespData2();
            set(handles.popup_HybridFile, 'Value', 1);
            set(handles.popup_HybridFile, 'String',GetSimRespFileList());
            set(handles.pb_ShowRespData2,'Enable', 'off');
        end
    end
catch
    errordlg('Error Loading Response Data File');
    ClearRespData2();
    set(handles.popup_HybridFile, 'Value', 1);
    set(handles.popup_HybridFile, 'String',GetSimRespFileList());
    set(handles.pb_ShowRespData2,'Enable', 'off');
end

%% DOE�f�[�^�̐ݒ蕔
%----- DOE�f�[�^�̃t�@�C���Ǎ��ݕ� -----
function pb_LoadActualData_Callback(hObject, eventdata, handles)
try
    %Huang: need to BK the data before catch error
    WorkFolder = GetWorkFolder();

    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'csv�t�@�C��'}, 'Load DOE Data', WorkFolder);
    if FilterIndex == 0
        StatusComment('Loading data is cancelled.');
        return
    end
    SetWorkFolder(dpath);
    FileName=[dpath fname];
    [fp] = fopen(FileName);

    if fp <= 0, return; end % File??�e��???��???��
    tempdata = textscan(fp, '%s', 'delimiter', '\n');
    fclose(fp);
    tempdata=tempdata{1};
    temp = cellfun(@(str) ~isempty(str),strfind(tempdata,'..')) | cellfun(@(str) str(1) == ',', tempdata);
    
    % Huang:better to combine the NumAirbag,NubGRP,NumLRP to a function to
    % that make it readable
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP;
    %Checkt the data format that is Response Model or DOE Data
    if sum(temp)<=0 %Huang:if there is no empty cell
        [RespModel,err]=ReadRespData(tempdata);
        if err==0
            %Set the response Data here
            ClearActualData();
            SetActualData(2,RespModel);
            % set the coresponse data of Res
            MoniRadius = unique(round(RespModel.radius*10)/10);
            SetMoniRadius(MoniRadius);

            ValidFlg = ones(NumAirBag+NumGRP+NumLRP,1);

            for i_numAirBag=1:length(ValidFlg)
                if all(RespModel.A(:,i_numAirBag)==0)
                    ValidFlg(i_numAirBag)=0;
                end
            end

            SetABPValidity(ValidFlg);
            % set the visiable setting of data
            set(handles.txt_ActualData, 'String', fname);
            StatusComment('Actual Response data is loaded.');
            ClearLevelAdjustCondi();
            SetStatus(2);
            UpdateWindow(handles);
            set(handles.pb_LevelAdjust,'Enable', 'off');
        elseif err==-1
            StatusComment('Error:Incorrect number of airbag response.');
            SetStatus(1);
            set(handles.txt_ActualData, 'String','');
            UpdateWindow(handles);
        else
            StatusComment('Error: Response data file may be broken.');
            SetStatus(1);
            set(handles.txt_ActualData, 'String','');
            UpdateWindow(handles);
        end
    elseif temp(2+NumAirBag+NumGRP+NumLRP+1) && ~temp(end) % 2tile+NumberofABP+Nextline should have atleast one empty cell and last cell should have data
        StatusComment('DOE data is loading.');
        [DoeData,err]=ReadDoeData(tempdata);
        if err==-2
            SetStatus(1);
            set(handles.txt_ActualData, 'String','');
            UpdateWindow(handles);
        else
            ClearActualData();
            SetActualData(1,DoeData);
            set(handles.txt_ActualData, 'String', fname);
            MoniRadius = unique(round(DoeData.Radius*10)/10);
            SetMoniRadius(MoniRadius);

            ValidFlg = NaN * ones(size(DoeData.Condi,1), 1);
            for i_press = 1:size(DoeData.PressName,1)
                if max(DoeData.Condi(i_press, :))-min(DoeData.Condi(i_press, :)) >= 1
                    ValidFlg(i_press) = 1;
                else
                    ValidFlg(i_press) = 0;
                end
            end
            SetABPValidity(ValidFlg);
            %             set(handles.str_DOEUnitRemRate,'Enable', 'inactive', 'String', [GetStrThickUnit() '/min']);
            %             set(handles.str_BaseUnitRemRate, 'Enable', 'inactive', 'String', [GetStrThickUnit() '/min']);
            StatusComment('DOE data is loaded.');
            ClearLevelAdjustCondi();
            SetStatus(2);
            UpdateWindow(handles);
        end
    else
        errordlg('Error: Cannot recognize the format of CSV File.');
        SetStatus(1);
        set(handles.txt_ActualData, 'String','');
        UpdateWindow(handles);
    end

catch ME
    StatusComment(' ');
    errordlg(['Unexpected Error: Cannot read Data File.']);
    SetStatus(1);
    set(handles.txt_ActualData, 'String','');
    UpdateWindow(handles);
end

function SetABPValidity(ValidFlg)
handles = guidata(gcf);

NumPress = numel(ValidFlg);
for i_press = 1:NumPress
    if ValidFlg(i_press) == 1
        set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'on');
        %             set(findobj(handles.pnl_RespData2, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'on');
        %             set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 1);
    else
        set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'off');
        set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 0);
        %             set(findobj(handles.pnl_RespData2, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'off');
    end
end

%----- DOE�f�[�^�̃O���t�\�� -----
function pb_ShowGraphDoeData_Callback(hObject, eventdata, handles)
try
    [DoeData,RespData] = GetActualData();
    hf = figure(1);

    if ~isempty(DoeData)
        clf;
        DoeData_Label = DoeData.Label;
        DoeData_Radius = DoeData.Radius;
        DoeData_RR = DoeData.RR;

        if isempty(DoeData_RR)
            StatusComment('Error: Level adjust parameters are inappropriate.');
            return
        elseif size(DoeData_Radius, 1) ~= size(DoeData_RR, 1) || isempty(DoeData_Radius)
            StatusComment('Error: DOE data may be broken.');
            return
        elseif any(isnan(DoeData_Radius(:))) || any(DoeData_Radius(:)<0)
            StatusComment('Error: Monitor positions of DOE data may be broken.');
            return
        elseif any(isnan(DoeData_RR(:))) || any(DoeData_RR(:)<0)
            StatusComment('Error: Removal rate of DOE data may be broken.');
            return
        end
        set(hf, 'Name','DOE Profile Data','NumberTitle','off');
        plot(DoeData_Radius, DoeData_RR);
        xlabel('Radial position [mm]');
        ylabel(['Removal Rate [' GetStrThickUnit() '/min]']);
        grid('on');
        legend(DoeData_Label, 'Location', 'NorthEastOutside');
        StatusComment('Plots of DOE Results are shown.', handles);

    elseif ~isempty(RespData)
        clf;
        set(hf, 'Name','Actual Response Coefficients','NumberTitle','off');
        ShowRespData(RespData);
        StatusComment('Plots of Actual Response Coefficients are shown.', handles);
    end

catch
    errordlg('Error: Cannot show DOE profile.');
end

%% ���j�^�[�ʒu�̃A�N�Z�X�֐�
%----- ���j�^�[���a�ʒu�̐ݒ� -----
function pb_MoniRadius_Set_Callback(hObject, eventdata, handles)
try
    InRadiusMoni = str2double(get(handles.val_InRadiusMoni, 'String'));
    PitchRadiusMoni = str2double(get(handles.val_PitchRadiusMoni, 'String'));
    NumRadiusMoni = str2double(get(handles.val_NumRadiusMoni, 'String'));

    if isnan(InRadiusMoni) || InRadiusMoni<0
        StatusComment('Error: Inner radius of monitor points is inappropriate');
        return
    end
    if isnan(PitchRadiusMoni) || PitchRadiusMoni<=0
        StatusComment('Error: Pitch of monitor points is inappropriate');
        return
    end
    if isnan(NumRadiusMoni) || NumRadiusMoni<=0 || NumRadiusMoni ~= round(NumRadiusMoni)
        StatusComment('Error: Number of monitor points is inappropriate');
        return
    end

    temp_MoniRadius = (InRadiusMoni:PitchRadiusMoni:InRadiusMoni+PitchRadiusMoni*(floor(NumRadiusMoni)-1))';
    SetMoniRadius(temp_MoniRadius);

    StatusComment('Monitor Points are set.');
catch
    errordlg('Error: Cannot set monitor points.');
end

%----- Default�l�ɐݒ� -----
function pb_MonitorPoint_Callback(hObject, eventdata, handles)
try
    [DoeData,RespData] = GetActualData();

    if isempty(DoeData) && isempty(RespData)
        StatusComment('Actual Data is not loaded');
        return
    elseif ~isempty(DoeData)
        MoniRadius = DoeData.Radius;
    elseif ~isempty(RespData)
        MoniRadius = RespData.radius;
    end

    SetMoniRadius(MoniRadius);

    StatusComment('Monitor Points are set.');
catch
    errordlg('Error: Cannot set monitor points.');
end

%----- ���j�^�ʒu��ύX�����ꍇ�̏��� -----
function val_MonitorRadius_Callback(hObject, eventdata, handles)
try
    status = GetStatus();

    if status > 2
        StatusComment('Monitoring positions have been changed');
        SetStatus(2);
        UpdateWindow(handles);
    end
catch
    errordlg('Error: Cannot change monitor points.');
end

%----- ��A�v�Z���郂�j�^�_�̔��a�ʒu��ݒ� -----
function SetMoniRadius(in_MoniRadius)
handles = guidata(gcf);
temp_MoniRadius = reshape(in_MoniRadius, 1, numel(in_MoniRadius));
set(handles.val_MonitorRadius, 'String', num2str(temp_MoniRadius));

%----- ��A�v�Z���郂�j�^�_�̔��a�ʒu���擾 -----
function [out_MoniRadius] = GetMoniRadius()
handles = guidata(gcf);
temp_MoniRadius = str2num(get(handles.val_MonitorRadius, 'String'));
out_MoniRadius = reshape(temp_MoniRadius, numel(temp_MoniRadius), 1);

%% NAC LOOK HERE*********************************************
%% �d��A�v�Z��
%----- ��A���͌v�Z -----
function pb_Calculate_Callback(hObject, eventdata, handles)
try
    StatusComment('Calculating Response Coefficients...');
    tempMoniRadius = GetMoniRadius();
    [DoeData,RespData] = GetActualData();
    RespData2=GetRespData2();
    Baseline=GetBaseline();
    [HeadInfo] = GetHeadInfo();

    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP; % LRP��

    NumPress_total=NumAirBag+NumGRP+NumLRP;

    indx=zeros(NumPress_total,1);
    for i_ab = 1:NumPress_total
        if get(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value') ...
                == get(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Max')
            indx(i_ab, 1) = 1;
        end
    end

    if any(indx(:)) ~= 1
        StatusComment('No ABP item is checked.');
        return
    end

    if ~isempty(DoeData)

        DOE_Coeff2 = NaN * ones(numel(tempMoniRadius), NumPress_total+1);

        NumAve = str2double(get(handles.val_NumAver, 'String')); % from MOVIN AVERAGE TESXTBOX
        if isnan(NumAve) || NumAve < 1 || rem(NumAve+1,2) ~= 0
            StatusComment('Number of moving average is inappropriate.');
            return
        end

        tempDoeData_Condi = DoeData.Condi;
        Base_Radius2 = round(DoeData.Radius*10)/10;

        %%% ���W�ϊ� %%%
        DoeData_RR = DoeData.RR/60; % [#/min]����[#/s]�ɕϊ�
        ThickUnit = GetThickUnit();
        switch ThickUnit % [#/s]����[A/s]�ɕϊ�
            case 1 %  #:nm
                DoeData_RR = DoeData_RR * 10;
            case 2 %  #:um
                DoeData_RR = DoeData_RR * 10000;
        end

        NumPress = size(tempDoeData_Condi, 1);
        NumRadius = size(Base_Radius2, 1);

        if isempty(DoeData_RR)
            StatusComment('Offset parameters are illegal.', handles);
            return
        end

        DoeData_Condi = tempDoeData_Condi(indx==1, :);

        %         if ~isempty(Baseline) && flgSimu==0
        %             Base_RR=Baseline.RR;
        %             Base_Condi=Baseline.Condi;
        %             Base_Radius=Baseline.Radius;
        %
        %             for i_numbase=1:size(Base_RR,2)
        %                 Base_RRinterp(:,i_numbase)=interp1(Base_Radius,Base_RR(:,i_numbase),DoeData_Radius,'linear');
        %             end
        %
        %             tempBaseline=Base_RRinterp/60;
        %             DoeData_RR = DoeData_RR.*(tempBaseline./DoeData_RR(:,1));
        %         end

        for i_radius = 1:NumRadius
            [out_coeff, err] = CalcCoeff(DoeData_Condi', DoeData_RR(i_radius,:)');
            if err ~= 0 || any(isnan(out_coeff(:)))
                StatusComment('DOE Conditions are illegal.');
                return
            end
            temp_Base_RR(:, i_radius) = out_coeff';
        end

        [uniqBase_Radius, ia, ic] = unique(Base_Radius2);
        if numel(ia)~=numel(ic)
            uniqBase_RR = NaN * ones(sum(indx, 1)+1, numel(uniqBase_Radius) );
            for i_rad = 1:numel(ia)
                uniqBase_RR(:, i_rad) = mean(temp_Base_RR(:, ic==i_rad), 2);
            end
        else
            uniqBase_RR = temp_Base_RR(:, ia);
        end
        Base_Radius2 = uniqBase_Radius;

        temp_Base_RR = uniqBase_RR;
        if Base_Radius2(1) > min(tempMoniRadius)
            Base_Radius2 = [min(tempMoniRadius); Base_Radius2];
            temp_Base_RR = [temp_Base_RR(:, 1), temp_Base_RR];
        end
        if Base_Radius2(end) < max(tempMoniRadius)
            Base_Radius2 = [Base_Radius2; max(tempMoniRadius)];
            temp_Base_RR = [temp_Base_RR, temp_Base_RR(:, end)];
        end
        NumRadius = size(Base_Radius2, 1);

        DOE_Coeff = zeros(NumPress+1, NumRadius);
        DOE_Coeff(indx==1, :) = temp_Base_RR(2:end, :);
        DOE_Coeff(end, :) = temp_Base_RR(1,:);

        DOE_Coeff2 = NaN * ones(numel(tempMoniRadius), size(DOE_Coeff, 1));
        % ���W�̕ϊ�
        for i_numpress = 1:size(DOE_Coeff, 1)
            DOE_Coeff2(:, i_numpress) = interp1(Base_Radius2, DOE_Coeff(i_numpress, :)', tempMoniRadius, 'linear');
        end

        if NumAve ~= 1
            ConvMat = zeros(numel( tempMoniRadius));
            for i_row = 1:numel( tempMoniRadius)
                startcol = max(1, i_row-(NumAve-1)/2);
                endcol = min(numel( tempMoniRadius), i_row+(NumAve-1)/2);
                ConvMat(i_row, startcol:endcol) = 1/(endcol-startcol+1);
            end
            DOE_Coeff2 = ConvMat * DOE_Coeff2;
        end

        DoeCoeff.Coeff = DOE_Coeff2;
        DoeCoeff.indx = indx;
        DoeCoeff.NumAve = NumAve;
        DoeCoeff.Label=DoeData.PressName;
    elseif ~isempty(RespData)
        RespSize=size(RespData.A,1);
        RespNum=size(RespData.A,2);
        %DoeCoeff.Coeff=zeros(RespSize,RespNum);
        RespRadius=RespData.radius;
        temp_Resp=[RespData.A RespData.Offset]';

        if RespRadius(1) > min(tempMoniRadius)
            RespRadius = [min(tempMoniRadius); RespRadius];
            temp_Resp = [temp_Resp(:,1), temp_Resp];
        end
        if RespRadius(end) < max(tempMoniRadius)
            RespRadius = [RespRadius; max(tempMoniRadius)];
            temp_Resp = [temp_Resp, temp_Resp(:, end)];
        end

        for i_numResp=1:RespNum
            if indx(i_numResp) 
                DoeCoeff.Coeff(:,i_numResp)=interp1(RespRadius, temp_Resp(i_numResp,:)', tempMoniRadius, 'linear');
            end
        end

        if ~isempty(RespData.Offset)
            DoeCoeff.Coeff(:,i_numResp+1)=interp1(RespRadius, temp_Resp(end,:)', tempMoniRadius, 'linear');
        else
            DoeCoeff.Coeff(:,i_numResp+1)=0;
        end
        DoeCoeff.indx = indx;
        DoeCoeff.NumAve = 1;
        DoeCoeff.Label=RespData.Label;
    end

    if ~isempty(RespData2)

        SimResp=RespData2.A';
        SimRadius=RespData2.radius;

         if SimRadius(1) > min(tempMoniRadius)
            SimRadius = [min(tempMoniRadius); SimRadius];
            SimResp = [SimResp(:,1), SimResp];
        end
        if SimRadius(end) < max(tempMoniRadius)
            SimRadius = [SimRadius; max(tempMoniRadius)];
            SimResp = [SimResp, SimResp(:, end)];
        end

        for i_numpress=1:size(SimResp,1)
            SimResp_interp(:, i_numpress) = interp1(SimRadius, SimResp(i_numpress,:)', tempMoniRadius, 'linear');
        end

        DoeCoeff.Coeff(:,indx~=1)=SimResp_interp(:,indx~=1);

    end
    if ~isempty(Baseline)

        Base_RR=Baseline.RR';
        Base_Condi=Baseline.Condi;
        Base_Radius=Baseline.Radius;

        [uniqBase_Radius, ia, ic] = unique(Base_Radius);
        if numel(ia)~=numel(ic)
            uniqBase_RR = NaN * ones(sum(indx, 1)+1, numel(uniqBase_Radius) );
            for i_rad = 1:numel(ia)
                uniqBase_RR(:, i_rad) = mean(Base_RR(:, ic==i_rad), 2);
            end
        else
            uniqBase_RR = Base_RR(:, ia);
        end
        Base_Radius2 = uniqBase_Radius;

        temp_Base_RR = uniqBase_RR;
        if Base_Radius2(1) > min(tempMoniRadius)
            Base_Radius2 = [min(tempMoniRadius); Base_Radius2];
            temp_Base_RR = [temp_Base_RR(:, 1), temp_Base_RR];
        end
        if Base_Radius2(end) < max(tempMoniRadius)
            Base_Radius2 = [Base_Radius2; max(tempMoniRadius)];
            temp_Base_RR = [temp_Base_RR, temp_Base_RR(:, end)];
        end

        for i_numbase=1:size(temp_Base_RR,1)
            Base_RRinterp(:,i_numbase)=interp1(Base_Radius2,temp_Base_RR(i_numbase,:)',tempMoniRadius,'linear');
        end

        tempBaseline=Base_RRinterp/60;  %%A/min��A/sec�@

        RespAdjustMode=get(handles.popup_RespAdjust, 'Value');

        switch RespAdjustMode
            case 1
                [coeff_opt,off_opt]=fitRespData(DoeCoeff,tempBaseline,Base_Condi);
                DoeCoeff.Coeff=[coeff_opt,off_opt];
            case 2
                for i_base=1:size(Base_Condi,2)
                    DOE_RR = DoeCoeff.Coeff * [Base_Condi(:,i_base); 1];
                    K(:,i_base) = tempBaseline(:,i_base)./DOE_RR;
                end
                DoeCoeff.Coeff = diag(mean(K,2))*DoeCoeff.Coeff;
            case 3
                for i_base=1:size(Base_Condi,2)
                    DOE_RR = DoeCoeff.Coeff * [Base_Condi(:,i_base); 1];
                    deltaB(:,i_base) = tempBaseline(:,i_base)-DOE_RR;
                end
                DoeCoeff.Coeff(:, end) = DoeCoeff.Coeff(:, end)+mean(deltaB,2);
        end
    end

    SetDoeCoeff(DoeCoeff, handles);

    StatusComment('Calculation of Response Coefficients has completed.',handles);

    SetStatus(3);
    UpdateWindow(handles);
catch
    errordlg('Error: Cannot calculate response factors.');
end

%% TODO need to check this
%----- �d��A���͉��Z�� -----
function [out_coeff, err] = CalcCoeff(in_dataABP, in_dataRR)

try
    % ���͈���
    err=0;

    airbagnum = size(in_dataABP, 2);
    datanum = size(in_dataABP, 1);

    tmpMat = NaN * ones(airbagnum + 1, airbagnum+1);
    tmpCon = NaN * ones(airbagnum + 1, 1);

    tmp_dataABP = [ones(datanum, 1) in_dataABP];

    for i = 1:airbagnum+1
        for j=1:airbagnum+1
            tmpMat(i,j) = sum(tmp_dataABP(:, i) .* tmp_dataABP(:, j), 1);
        end
        tmpCon(i, 1) = sum(tmp_dataABP(:, i) .* in_dataRR, 1);
    end
    out_coeff = inv(tmpMat) * tmpCon;

catch
    out_coeff = [];
    err=-1;
end

function [coeff_opt,off_opt]=fitRespData(DoeCoeff,Baseline,Pressure)
numbasecondi=size(Pressure,2);
numpress=size(Pressure,1);
nummoni=size(DoeCoeff.Coeff,1);
RespData_temp=DoeCoeff.Coeff(:,1:end-1);
fitting_indx=DoeCoeff.indx;
RespDataToHybrid=GetRespData2();


funfit=@(x,off)sum(mean(abs((([RespData_temp*diag(x)]*Pressure)+off*ones(1,numbasecondi))-Baseline)));

x10 = ones(numpress, 1);  % Initial guess for x:fitting coefficient
off0 = zeros(nummoni, 1); % Initial guess for offset

% for i_condi=1:numpress
%     if max(Pressure(i_condi,:))-min(Pressure(i_condi,:))==0
%         fitting_indx(i_condi)=1;
%     end
% end
% Combine the variables into a single vector
x0 = [x10;off0];
% simindx = ~fitting_indx;
% Define constraints (if any)
Aeq = zeros(numpress+nummoni,numpress+nummoni);
beq=zeros(numpress+nummoni,1);
%j=1;
if ~isempty(RespDataToHybrid)
    for i=1:size(fitting_indx)     %to make coefficient of real data=1 in case of hybrid
        if fitting_indx(i)==1
            Aeq(i,i)=1;
            beq(i)=1;
            %j=j+1;
        end
    end
end

for i=1:size(fitting_indx) %to make coefficient with no response=1
    if all(RespData_temp(:,i)==0)
        Aeq(i,i)=1;
        beq(i)=1;
       % j=j+1;
    end
end

Aineq = zeros(numpress,numpress+nummoni);
for i=1:numpress      %to make coefficient non-negative
    Aineq(i,i)=-1;
end
bineq = zeros(numpress,1);

% Define the objective function as a function of a single variable
obj_fun = @(x) funfit(x(1:numpress), x(numpress+1:end));

options = optimset('Display', 'iter', ...
    'MaxFunEvals', 1000000, ...
    'Diagnostics', 'on', ...
    'TolFun', 1e-15, ...
    'TolCon', 1e-15, ...
    'TolX', 1e-15, ...
    'LargeScale', 'on', ...
    'MaxIter', 1000000, ...
    'Hessian', 'off');

if numbasecondi>1
    for i=1:numpress %to make coefficient with no pressure change=1
        if  max(Pressure(i,:))-min(Pressure(i,:))==0
            Aeq(i,i)=1;
            beq(i)=1;
            % j=j+1;
        end
    end
    [x_opt] = fmincon(obj_fun, x0, Aineq, bineq,Aeq,beq,[],[],[],options);

    % Extract the optimized values of x1 and A
    coeff_opt =RespData_temp*diag(x_opt(1:numpress));
    off_opt=x_opt(numpress+1:end);

elseif numbasecondi==1
    for i_condi=1:numpress
        if Pressure(i_condi)==0
            Aeq(i_condi,i_condi)=1;
            beq(i_condi)=1;
        end
    end
    for i_moni=numpress+1:numpress+nummoni %%to make offset=0 for only 1 base condi
        Aeq(i_moni,i_moni)=1;
        beq(i_moni)=0;
    end
    [x_opt] = fmincon(obj_fun, x0, Aineq, bineq,Aeq,beq,[],[],[],options);

    % Extract the optimized values of x1 and A
    coeff_opt =RespData_temp*diag(x_opt(1:numpress));
    off_opt=Baseline-coeff_opt*Pressure;
end



% elseif numbasecondi==1
%     funfit=@(x)sum(mean(abs(([RespData_temp*diag(x)]*Pressure-Baseline))));
% 
% % Initial guess for x1 and A
% x0 = ones(numpress, 1);  % Initial guess for x
% 
% % Define lower and upper bounds for variables if needed
% lb_x = zeros(numpress,1); % Lower bounds for x
% 
% % Define constraints (if any)
% j=1;
% for i_condi=1:numpress
%     if Pressure(i_condi)==0
%         Aeq(j,i_condi)=1;
%         beq(j)=1;
%         j=j+1;
%     end
% end
% % Aeq = []; % No equality constraints
% % beq = [];
% Aineq = []; % No inequality constraints
% bineq = [];
% 
% % Define the objective function as a function of a single variable
% obj_fun = @(x) funfit(x);
% nonlcon= @(x)nonlincon(x(1:numpress),fitting_indx);
% options = optimoptions('fmincon', 'Display', 'iter','MaxFunctionEvaluations',1000000000000,'EnableFeasibilityMode',true,'PlotFcns',@optimplotfval, 'Display', 'iter','FiniteDifferenceType','central','FiniteDifferenceStepSize',1e-6);
% % Solve the optimization problem
% [x_opt] = fmincon(obj_fun, x0, Aineq, bineq, Aeq, beq,[lb_x], [],[],options);
% 
% % Extract the optimized values of x1 and A
% coeff_opt =RespData_temp*diag(x_opt);
% off_opt = mean(Baseline,2)-RespData_temp*diag(x_opt)*mean(Pressure,2);
% end


%----- DOE�����W���̃O���t�\�� -----
function pb_ShowGraphDoeCoeff_Callback(hObject, eventdata, handles)
try
    [MoniRadius] = GetMoniRadius();

    [tempDoeCoeff] = GetDoeCoeff();
    DoeCoeff = tempDoeCoeff.Coeff;
    PressName=tempDoeCoeff.Label;
    if size(MoniRadius, 1) ~= size(DoeCoeff, 1)
        StatusComment('Error: Number of monitor positions and response Coeeficients mismatch.')
        return
    end

    hf = figure(2);
    set(hf, 'Name','Response Factor','NumberTitle','off');
    ax = plotyy(MoniRadius,DoeCoeff(:,1:end-1),MoniRadius,DoeCoeff(:,end));
    xlabel('Radial position [mm]');
    ylabel(ax(1), 'Response Factor [A/s/hPa]');
    ylabel(ax(2), 'Offset [A/s]');
    legend(PressName);
    grid('on');

    StatusComment('Plots of Response Coefficients have been shown.', handles);
catch
    errordlg('Error: Cannot show a graph of resposnse factors.');
end

%----- �S�`�F�b�N/���� -----
function cb_CheckAll_Callback(hObject, eventdata, handles)
try
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP; % LRP��

    NumABP = NumAirBag+NumGRP+NumLRP;

    if get(handles.cb_CheckAll, 'Value') == get(handles.cb_CheckAll, 'Max')
        for i_ab = 1:NumABP
            if strcmp(get(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Enable'), 'on') == 1
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value', 1);
            end
        end
    else
        for i_ab = 1:NumABP
            if strcmp(get(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Enable'), 'on') == 1
                set(findobj(handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value', 0);
            end
        end
    end
catch
    errordlg('Error: Cannot change checked items.');
end

%% �v���t�@�C���V�~�����[�V����
%----- Simulation�̃G�A�o�b�O���ݒ� -----
function SetSimuABP(ABP)
handles = guidata(gcf);

[HeadInfo] = GetHeadInfo();
NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
NumGRP = HeadInfo.NumGRP; % GRP��
NumLRP = HeadInfo.NumLRP; % LRP��

NumABP = NumAirBag+NumGRP+NumLRP;

if numel(ABP) ~= NumABP || any(isnan(ABP(:))) || any(ABP(:)<0)
    StatusComment('Value of ABP is inappropriate');
    return
end

for i_ab = 1:NumABP
    set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String', num2str(ABP(i_ab)));
end

%----- Simulation�̃G�A�o�b�O���擾 -----
function [ABP] = GetSimuABP()
handles = guidata(gcf);

[HeadInfo] = GetHeadInfo();
NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
NumGRP = HeadInfo.NumGRP; % GRP��
NumLRP = HeadInfo.NumLRP; % LRP��

ABP = [zeros(NumAirBag+NumGRP+NumLRP, 1); 1];
for i_ab = 1:NumAirBag+NumGRP+NumLRP
    ABP(i_ab) = str2double(get(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String'));
end

%----- Simulate�{�^���������̓��� -----
function pb_SimuSimulate_Callback(hObject, eventdata, handles)
try
    [MoniRadius] = GetMoniRadius();
    if any(isnan(MoniRadius(:))) || any(MoniRadius(:)<0)
        StatusComment('Error: Monitor points are inappropriate.')
        return
    end
    [tempDoeCoeff] = GetDoeCoeff();
    DoeCoeff = tempDoeCoeff.Coeff;
    if size(MoniRadius, 1) ~= size(DoeCoeff, 1)
        StatusComment('Error: number of Monitor points and DOE Coefficients mismatch.')
        return
    elseif any(isnan(DoeCoeff(:)))
        StatusComment('Error: Values of DOE Coefficients are inappropriate.')
        return
    end

    ABP = GetSimuABP();
    if any(isnan(ABP(:))) || any(ABP(:)<0) || size(ABP,1) ~= size(DoeCoeff, 2)
        StatusComment('Error: Set values of ABPs for profile simulation are inappropriate.')
        return
    end

    RRProfile = DoeCoeff*ABP;
    RRProfile = 60*RRProfile; % [#/s]����[#/min]�ɕϊ�
    ThickUnit = GetThickUnit();
    switch ThickUnit % A/min��#/min�ɕϊ�
        case 1 % #:nm
            RRProfile = RRProfile/10;
        case 2 % #:um
            RRProfile = RRProfile/10000;
    end

    hf = figure(3);
    set(hf, 'Name','Simulated Removal Profile','NumberTitle','off');
    plot(MoniRadius, RRProfile);
    xlabel('Radial Position [mm]');
    ylabel(['Removal Rate [' GetStrThickUnit() '/min]']);
    grid('on');

    % Sigma, Range�̌v�Z
    sigma = 100*std(RRProfile)/mean(RRProfile);
    range = max(RRProfile) - min(RRProfile);
    set(handles.val_Simu_Sigma, 'String', num2str(sigma));
    set(handles.val_Simu_Range, 'String', num2str(range));

    % �V�~�����[�V�������ʂ�ێ��������ɃR�s�[
    SimuResults.MoniRadius = MoniRadius;
    SimuResults.RRProfile = RRProfile;
    SetSimuResults(SimuResults);

    StatusComment('Profile simulation has completed.', handles);
    SetStatus(4);
    UpdateWindow(handles);
catch
    errordlg('Error: Cannot simulate a removal profile.');
end

%----- Simulation���ʂ�CSV�o�� -----
function pb_SimuOutput_Callback(hObject, eventdata, handles)
try
    SimuResults = GetSimuResults();

    if all(isfield(SimuResults, {'MoniRadius', 'RRProfile'}))
        MoniRadius = SimuResults.MoniRadius;
        RRProfile = SimuResults.RRProfile;

        if size(MoniRadius, 1) ~= size(RRProfile, 1)
            StatusComment('Error: Sizes of monitoring positions and profile data mismatch.');
            return
        end

        WorkFolder = GetWorkFolder();

        [fname, dpath, FilterIndex] = uiputfile({'*.csv', 'CSV File(*.csv)'}, 'Save simulation results', WorkFolder);
        if FilterIndex == 1
            [fp] = fopen([dpath fname], 'w');
            if fp == 0
                StatusComment('Error: File cannot open.');
                return
            end
            fprintf(fp, ['Monitor Radius[mm], Removal Rate[' GetStrThickUnit() '/min]\n']);
            fclose(fp);
            dlmwrite([dpath fname], [MoniRadius RRProfile], '-append', 'delimiter', ',');
            StatusComment('Saving simulation results has completed.');
        else
            StatusComment('Saving simulation results was cancelled.');
            return
        end

    else
        StatusComment('Error: Simulation results do not exist.');
        return
    end
catch
    errordlg('Error: Cannot export a simulated removal profile.');
end

%% �ێ��������ւ̃A�N�Z�X�֐�
%----- ���샂�[�h�ւ̃A�N�Z�X�֐� -----
function [] = SetOpeMode(in_opemode)
%     if strcmpi(in_opemode, 'linkage')
%         OpeMode = 1;
%     elseif strcmpi(in_opemode, 'clc')
%         OpeMode = 2;
%     else
%         OpeMode = 0;
%     end
if any(strcmpi(in_opemode, {'standalone', 'linkage', 'clc', 'apc'}))
    OpeMode = in_opemode;
else
    OpeMode = 'other';
end
funcOpeMode(1, OpeMode);

function [out_opemode] = GetOpeMode()
[out_opemode] = funcOpeMode(2);

function [out_opemode] = funcOpeMode(in_mode, in_opemode)
persistent OpeModep

out_opemode = [];

switch in_mode
    case 1 % SetOpeMode
        OpeModep = in_opemode;
    case 2 % GetOpeMode
        out_opemode = OpeModep;
end

%----- �����P�ʐݒ�̊Ǘ��� -----
function SetThickUnit(in_ThickUnit)
funcThickUnit(1, in_ThickUnit);

function [out_ThickUnit] = GetThickUnit()
[out_ThickUnit] = funcThickUnit(2);

function [out_StrThickUnit] = GetStrThickUnit()
[out_StrThickUnit] = funcThickUnit(3);

function [out_ThickUnit] = funcThickUnit(in_mode, in_ThickUnit)
persistent p_ThickUnit
out_ThickUnit = [];

switch in_mode
    case 1 % SetThickUnit
        p_ThickUnit = in_ThickUnit;
    case 2 % GetThickUnit
        out_ThickUnit = p_ThickUnit;
    case 3
        switch p_ThickUnit
            case 0
                out_ThickUnit = 'A';
            case 1
                out_ThickUnit = 'nm';
            case 2
                out_ThickUnit = 'um';
            otherwise
                out_ThickUnit = 'None';
        end

end

%----- Head���̊Ǘ��� -----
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
        if isfield(in_HeadInfo, 'NumABP')
            NumAirBagp = in_HeadInfo.NumABP;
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

%----- ���j�^�_�����̈ꎞ�ۑ��� -----
function SetMonitorCondi(handles,in_MonitorCondi)
%handles = guidata(gcf);
funcMonitorCondi(1,in_MonitorCondi);

if isfield(in_MonitorCondi, 'InRadiusDoe')
    set(handles.val_InRadiusMoni, 'String', num2str(in_MonitorCondi.InRadiusDoe));
end
if isfield(in_MonitorCondi, 'PitchRadiusDoe')
    set(handles.val_PitchRadiusMoni, 'String', num2str(in_MonitorCondi.PitchRadiusDoe));
end
if isfield(in_MonitorCondi, 'NumRadiusDoe')
    set(handles.val_NumRadiusMoni, 'String', num2str(in_MonitorCondi.NumRadiusDoe));
end

function [out_MonitorCondi] = GetMonitorCondi(handles)
out_MonitorCondi = funcMonitorCondi(2);

out_MonitorCondi.InRadiusDoe = str2double(get(handles.val_InRadiusMoni, 'String'));
out_MonitorCondi.PitchRadiusDoe = str2double(get(handles.val_PitchRadiusMoni, 'String'));
out_MonitorCondi.NumRadiusDoe = str2double(get(handles.val_NumRadiusMoni, 'String'));

function [out_MonitorCondi] = funcMonitorCondi(in_mode, in_MonitorCondi)
persistent p_GRPValid p_LRPValid

out_MonitorCondi = [];
switch in_mode
    case 1
        if isfield(in_MonitorCondi, 'GRPValid')
            p_GRPValid = in_MonitorCondi.GRPValid;
        end
        if isfield(in_MonitorCondi, 'LRPValid')
            p_LRPValid = in_MonitorCondi.LRPValid;
        end
    case 2
        out_MonitorCondi.GRPValid = p_GRPValid;
        out_MonitorCondi.LRPValid = p_LRPValid;
end



%----- DOE�������ʂւ̃A�N�Z�X -----
function SetActualData(in_datatype,in_ActualData)
funcActualData(1,in_datatype,in_ActualData);

function [out_DoeData,out_RespData] = GetActualData()
[out_DoeData,out_RespData] = funcActualData(2);

function ClearActualData()
funcActualData(3);

function [out_DoeData,out_RespData] = funcActualData(in_mode,in_datatype,in_ActualData)
persistent DoeDatap RespDatap

out_DoeData=[];
out_RespData=[];

switch in_mode
    case 1 % SetDoeData
        switch in_datatype
            case 1
                DoeDatap = in_ActualData;
            case 2
                RespDatap=in_ActualData;
        end
    case 2 % GetDoeData
        out_DoeData = DoeDatap;

        if ~isempty(out_DoeData)
            [RadiusFrom,RadiusTo] = GetLevelAdjustCondi();

            if isempty(RadiusFrom)
                RadiusFrom=NaN;
            end
            if isempty(RadiusTo)
                RadiusTo=NaN;
            end
            index = [];
            if isnan(RadiusFrom)~=1 && isnan(RadiusTo)~=1
                index = find(out_DoeData.Radius >= RadiusFrom & out_DoeData.Radius <= RadiusTo);
            end
            if isempty(index) ~= 1
                NumRadii = size(out_DoeData.RR, 1);
                DoeData_Offset = mean(out_DoeData.RR(index, :), 1);
                DoeData_Offset = DoeData_Offset(1) - DoeData_Offset;
                out_DoeData.RR = out_DoeData.RR + repmat(DoeData_Offset, NumRadii, 1);
            end
        end

        out_RespData=RespDatap;

    case 3 % ClearDoeData
        DoeDatap = [];
        RespDatap=[];
end
%%
function SetRespData2(in_RespData)
funcRespData(1, in_RespData);

function [out_RespData] = GetRespData2()
[out_RespData] = funcRespData(2);

function ClearRespData2()
funcRespData(3);

function [out_RespData] = funcRespData(in_mode, in_RespData)
persistent RespDatap

switch in_mode
    case 1 % SetRespData
        RespDatap = in_RespData;
    case 2 % GetDoeData
        out_RespData = RespDatap;
    case 3 % ClearDoeData
        RespDatap = [];
end
%%
%2 point baseline data access
function SetBaseline(in_baseline)
funcBaseline(1, in_baseline);

function [out_baseline] = GetBaseline()
[out_baseline] = funcBaseline(2);

function ClearBaseline()
funcBaseline(3);

function [out_Baseline] = funcBaseline(in_mode, in_Baseline)
persistent Baselinep

switch in_mode
    case 1
        Baselinep = in_Baseline;
    case 2
        out_Baseline = Baselinep;
    case 3
        Baselinep = [];
end

%----- �d��A���͌���(�����W��)�ւ̃A�N�Z�X�֐� -----
function SetDoeCoeff(in_DoeCoeff, in_handles)
funcDoeCoeff(1,in_DoeCoeff, in_handles);

function [out_DoeCoeff] = GetDoeCoeff()
[out_DoeCoeff] = funcDoeCoeff(2);

function ClearDoeCoeff()
funcDoeCoeff(3);

function [out_DoeCoeff] = funcDoeCoeff(in_mode,in_DoeCoeff, in_handles)
persistent DoeCoeffp

out_DoeCoeff = [];
switch in_mode
    case 1 % SetDoeCoeff

        indx = in_DoeCoeff.indx;
        for i_press = 1:numel(indx)
            if indx(i_press) == 1
                set(findobj(in_handles.pnl_AirBagSelect, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 1);
            end
        end

        NumAve = in_DoeCoeff.NumAve;
        set(in_handles.val_NumAver, 'String', num2str(NumAve));

        DoeCoeffp = in_DoeCoeff;

    case 2 % GetDoeCoeff
        out_DoeCoeff = DoeCoeffp;

    case 3 % ClearDoeCoeff
        DoeCoeffp = [];

end


% WorkFolder�ւ̃A�N�Z�X�֐�
function SetWorkFolder(in_WorkFolder)
funcWorkFolder(1, in_WorkFolder);

function [out_WorkFolder] = GetWorkFolder()
[out_WorkFolder] = funcWorkFolder(2);

function [out_WorkFolder] = funcWorkFolder(in_mode, in_WorkFolder)
persistent WorkFolderp

out_WorkFolder = [];

switch in_mode
    case 1 % SetWorkFolder
        WorkFolderp = in_WorkFolder;

    case 2 % GetWorkFolder
        out_WorkFolder = WorkFolderp;
end


%% DOE���ʃt�@�C���t�H�[�}�b�g�̍쐬
function Load_CreateFormatFile_Click(hObject, eventdata)
NumDOECondi = 10;
HeadInfo = GetHeadInfo();

[fname, dpath] = uiputfile({'*.csv', 'DOE result format file(*.csv)'}, 'Create format file of DOE results');
if isequal(fname,0) || isequal(dpath,0)
    disp('User pressed cancel');
else
    fid = fopen([dpath fname], 'w');
    if fid~=0
        str = [];
        for i_condi=1:NumDOECondi
            str = [str ',' num2str(i_condi)];
        end
        fprintf(fid, '%s\n', str);

        str = ',Base';
        for i_condi=2:NumDOECondi
            str = [str ',DOE' num2str(i_condi)];
        end
        fprintf(fid, '%s\n', str);

        fclose(fid);
    end
end

%% Status bar �ւ̃R�����g�\��
function StatusComment(in_strComment, in_handles)
if exist('in_handles', 'var') ~= 0
    handles = in_handles;
else
    handles = guidata(gcf);
end

set(handles.edt_StatusComment, 'String', in_strComment);
drawnow;


% --- Executes when pnl_ActualData is resized.
function pnl_ActualData_SizeChangedFcn(hObject, eventdata, handles)
% hObject    handle to pnl_ActualData (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% --- Executes on button press in pb_LoadBaselineDatsetstatusa.
function pb_LoadBaselineData_Callback(hObject, eventdata, handles)
% hObject    handle to pb_LoadBaselineData (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try

    Baseline=GetBaseline();
    if ~isempty(Baseline)
        ClearBaseline();
        set(handles.pb_LoadBaselineData,'String','Load');
        set(handles.pb_ShowBaselineData,'Enable','off');
        set(handles.popup_RespAdjust, 'Enable','off');
        set(handles.txt_RespAdjust, 'Enable','off');
        set(handles.txt_BaselineFile, 'String','');
        return
    end

    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP; % LRP��

    WorkFolder = GetWorkFolder();

    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'csv�t�@�C��'}, 'Load Baseline Data for Fitting', WorkFolder);
    if FilterIndex == 0
        StatusComment('Loading data is cancelled.');
        return
    end 
        SetWorkFolder(dpath);
        fid = fopen([dpath fname], 'r');
        row = 0;
        flgLabel = 0;
        flgCondi = 0;
        flgRR = 0;
        Baseline_Condi = [];
        Baseline_Radius = [];
        Baseline_RR = [];
        Baseline_PressName = {};
        while 1
            row = row+1;
            tline = fgetl(fid);
            if ~ischar(tline), break, end
            delimindx = strfind(tline, ',');
            numdata = numel(delimindx) + 1;

            if row == 2
                flgLabel = 1; flgCondi = 0; flgRR = 0;
            elseif row >= 3 && flgCondi==0 && flgRR==0
                flgLabel = 0; flgCondi = 1; flgRR = 0;
            elseif flgCondi==1 && numdata > numel(tline) % ��s�̏ꍇ
                flgLabel = 0; flgCondi = 0; flgRR = 1;
            end

            if numdata ~= 0
                sindex = [1 delimindx+1];
                endindex = [delimindx-1 length(tline)];
                col = 0;
                tempBaselineLabel = cell(numdata, 1);
                tempBaseline = [];

                for i_data = 1:numdata
                    col = col+1;
                    if flgLabel == 1
                        tempBaselineLabel{col, 1} = tline(sindex(i_data):endindex(i_data));
                    elseif flgCondi == 1
                        if col == 1
                            tempBaselinePressName = tline(sindex(i_data):endindex(i_data));
                        else
                            tempBaseline(1, col-1) = str2double(tline(sindex(i_data):endindex(i_data)));
                        end
                    elseif flgRR ==1
                        if col == 1
                            tempBaselineRadius = str2double(tline(sindex(i_data):endindex(i_data)));
                        else
                            tempBaseline(1, col-1) = str2double(tline(sindex(i_data):endindex(i_data)));
                        end
                    end
                end

                if flgRR ==1 && isnan(tempBaselineRadius) ~= 1
                    Baseline_Radius = [Baseline_Radius; tempBaselineRadius];
                    Baseline_RR = [Baseline_RR; tempBaseline];
                elseif flgCondi == 1
                    Baseline_PressName = [Baseline_PressName; tempBaselinePressName];
                    Baseline_Condi = [Baseline_Condi; tempBaseline];
                elseif flgLabel == 1
                    Baseline_Label = tempBaselineLabel;
                end

            end
        end
        fclose(fid);

        Baseline_Condi = Baseline_Condi(:, sum(isnan(Baseline_Condi),1)~=size(Baseline_Condi,1));
        [NumPress, NumCondi] = size(Baseline_Condi);
        Baseline_Label = Baseline_Label(2:NumCondi+1, 1);
        Baseline_RR = Baseline_RR(:, sum(isnan(Baseline_RR),1)~=size(Baseline_RR,1));

        if size(Baseline_Condi,1) ~= size(Baseline_PressName, 1) ...
                || size(Baseline_Condi,2) ~= size(Baseline_Label, 1) ...
                || size(Baseline_Condi,2) ~= size(Baseline_RR, 2) ...
                || size(Baseline_RR, 1) ~= size(Baseline_Radius, 1) ...
                || size(Baseline_PressName, 1) ~= NumAirBag+ NumGRP+ NumLRP
                
            StatusComment('Error: Baseline data file may be broken.');
            ClearBaseline();
            set(handles.txt_BaselineFile, 'String','');
            set(handles.pb_ShowBaselineData,'Enable','off');
            set(handles.popup_RespAdjust, 'Enable','off');
            set(handles.txt_RespAdjust, 'Enable','off');
            return
        end

        Baseline.Condi = Baseline_Condi;
        Baseline.Label = Baseline_Label;
        Baseline.PressName = Baseline_PressName;
        Baseline.Radius = Baseline_Radius;
        thickunit=GetThickUnit();
        if thickunit==2
            Baseline.RR = Baseline_RR*100;
        elseif thickunit==1
            Baseline.RR = Baseline_RR*10; % nm/min->A/min
        elseif thickunit==0
            Baseline.RR=Baseline_RR;
        end

        SetBaseline(Baseline);
        %         set(handles.pb_LoadRespData2,'Enable', 'on');
        %         set(handles.pb_LoadBaselineData,'Enable', 'on');
        %         set(handles.pb_showBaseline,'Enable','on');
        SetStatus(4);
        StatusComment('Baseline data is loaded for fitting.');
        set(handles.txt_BaselineFile, 'String',fname);
        set(handles.pb_LoadBaselineData,'String','Unload');
        UpdateWindow(handles);
catch
    errordlg('Error: Cannot read Baseline Data File.');
    ClearBaseline();
    set(handles.pb_ShowBaselineData,'Enable','off');
    set(handles.popup_RespAdjust, 'Enable','off');
    set(handles.txt_RespAdjust, 'Enable','off');
    set(handles.txt_BaselineFile, 'String','');
end


% --- Executes on button press in pb_ShowRespModel.
function pb_ShowRespData2_Callback(hObject, eventdata, handles)
% hObject    handle to pb_ShowRespModel (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    tempRespCoeff = GetRespData2();
    hf = figure(6);
    set(hf, 'Name','Response Factor to combine','NumberTitle','off');
    ShowRespData(tempRespCoeff);
    StatusComment('Plot of Response Model for fitting has been shown.', handles);
catch
    errordlg('Error: Cannot show a graph of Response Model.');
end


% --- Executes on button press in pb_showBaseline.
function pb_ShowBaselineData_Callback(hObject, eventdata, handles)
% hObject    handle to pb_showBaseline (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    tempBaseline= GetBaseline();
    Baseline = tempBaseline.RR;
    Radius=tempBaseline.Radius;
    Label = tempBaseline.Label;

    hf = figure(7);
    set(hf, 'Name','Fitting Baseline','NumberTitle','off');
    ax=plot(Radius,Baseline);
    xlabel('Radial position [mm]');
    ylabel(['Removal Rate [' GetStrThickUnit() '/min]']);
    legend(Label);
    grid('on');

    StatusComment('Plot of Baseline for fitting has been shown.', handles);
catch
    errordlg('Error: Cannot show a graph of Baseline.');
end


% --- Executes on selection change in pop_fittingmode.
function pop_fittingmode_Callback(hObject, eventdata, handles)
% hObject    handle to pop_fittingmode (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns pop_fittingmode contents as cell array
%        contents{get(hObject,'Value')} returns selected item from pop_fittingmode


% --- Executes during object creation, after setting all properties.
function pop_fittingmode_CreateFcn(hObject, eventdata, handles)
% hObject    handle to pop_fittingmode (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pb_LoadActualResp.
function pb_LoadActualResp_Callback(hObject, eventdata, handles)
% hObject    handle to pb_LoadActualResp (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on button press in pb_LevelAdjust.
function pb_LevelAdjust_Callback(hObject, eventdata, handles)
% hObject    handle to pb_LevelAdjust (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
prompt = {'Start Radius(mm)','End Radius(mm)'};
dlg_title = 'Set Level Adjust Condi';
num_lines = 1;
[StartRadius,EndRadius]=GetLevelAdjustCondi();
if isempty(StartRadius)
    StartRadius=NaN;
end
if isempty(EndRadius)
    EndRadius=NaN;
end
defaultants={num2str(StartRadius),num2str(EndRadius)};
options.Resize='on';
options.WindowStyle='normal';

answer = inputdlg(prompt,dlg_title,num_lines,defaultants,options);

if isempty(answer) ~= 1
    StartRadius = str2double(answer{1});
    EndRadius=str2double(answer{2});
    SetLevelAdjustCondi(StartRadius,EndRadius);
end

function SetLevelAdjustCondi(in_StartRadius,in_EndRadius)
funcLevelAdjustCondi(1,in_StartRadius,in_EndRadius);

function [out_StartRadius,out_EndRadius] = GetLevelAdjustCondi()
[out_StartRadius,out_EndRadius] = funcLevelAdjustCondi(2);

function ClearLevelAdjustCondi()
funcLevelAdjustCondi(3);

function [out_StartRadius,out_EndRadius] = funcLevelAdjustCondi(in_mode,in_StartRadius,in_EndRadius)
persistent StartRadiusp EndRadiusp

switch in_mode
    case 1 %
        StartRadiusp = in_StartRadius;
        EndRadiusp=in_EndRadius;
    case 2 % GetDoeData
        out_StartRadius = StartRadiusp;
        out_EndRadius=EndRadiusp;
    case 3
        StartRadiusp = NaN;
        EndRadiusp=NaN;
end


% --- Executes on button press in pb_Simulate.
function pb_Simulate_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Simulate (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
if GetOpeMode() == 1 % �A�g���[�h�̏ꍇ
    uiresume(handles.pnl_DOEAnalyzer);
else % �P�ƃ��[�h�̏ꍇ
    MoniRadius = GetMoniRadius();
    DoeCoeff = GetDoeCoeff();
    [HeadInfo] = GetHeadInfo();
    ThickUnit=GetThickUnit();
    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP;
    NumABP=NumAirBag+NumGRP+NumLRP;
    DoeData = GetActualData();
    if isempty(DoeData)
        BaselineData=GetBaseline();
        if isempty(BaselineData)
            ABP=200*ones(NumAirBag+NumGRP,1);
            ABP=[ABP;zeros(NumLRP,1)];
            ABPstr=DoeCoeff.Label(1:NumABP);
        else
            ABP=mean(BaselineData.Condi,2);
            ABPstr=BaselineData.PressName;
        end
    else
        ABP=DoeData.Condi(:,1);
        ABPstr=DoeData.PressName;
    end
end

SimuProfile(HeadInfo,ABP,ABPstr,MoniRadius,DoeCoeff,ThickUnit);


% --- Executes during object creation, after setting all properties.
function str_DOEUnitRemRate_CreateFcn(hObject, eventdata, handles)
% hObject    handle to str_DOEUnitRemRate (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end





% --- Executes during object creation, after setting all properties.
function txt_ActualData_CreateFcn(hObject, eventdata, handles)
% hObject    handle to txt_ActualData (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end




% --- Executes during object creation, after setting all properties.
function popup_RespAdjust_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popup_RespAdjust (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



% --- Executes during object creation, after setting all properties.
function str_BaseUnitRemRate_CreateFcn(hObject, eventdata, handles)
% hObject    handle to str_BaseUnitRemRate (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popup_HybridFile.
function popup_HybridFile_Callback(hObject, eventdata, handles)
% hObject    handle to popup_HybridFile (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popup_HybridFile contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popup_HybridFile
%  [~, ~, ext] = fileparts(fname);
%     if strcmp(ext, '.csv')
%     end
contents = cellstr(get(hObject,'String'));
% --- Executes during object deletion, before destroying properties.
[fileNamesDisp,fileNames,folderpath] = GetSimRespFileList();
selectedFile=contents{get(hObject,'Value')};
index = find(cellfun(@(str) strcmp(str, selectedFile), fileNamesDisp), 1);

FileName = [folderpath '\' fileNames{index}];
[fp] = fopen(FileName);
if fp <= 0, return; end % File??�e��???��???��
tempdata = textscan(fp, '%s', 'delimiter', '\n');
fclose(fp);
tempdata=tempdata{1};

[RespModel,err]=ReadRespData(tempdata);
if err==0
    SetRespData2(RespModel);
    set(handles.pb_ShowRespData2,'Enable', 'on');
    StatusComment('Response data file is loaded');
    set(handles.pb_LoadRespData2,'String','Unload');
else
    StatusComment(['Error: Response data file may be broken. Error code= ' num2str(err) ]);
    ClearRespData2();
    set(handles.popup_HybridFile, 'Value', 1);
    set(handles.popup_HybridFile, 'String',GetSimRespFileList());
    set(handles.pb_ShowRespData2,'Enable', 'off');
    set(handles.pb_LoadRespData2,'String','Load');
end
%
function LoadSimRespFile()
try
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
    NumGRP = HeadInfo.NumGRP; % GRP��
    NumLRP = HeadInfo.NumLRP; % LRP��
    OpeMode=GetOpeMode();
    
    fullpath='./';
    
    switch OpeMode
        case 'standalone'
            fullpath='./';  %% for simulator, standalone
            
        case  'apc'  %%for APC/CLC
            if exist('C:\FREX300X\LogProcessServer\MatlabWork\Data\','dir') % for ABPAPC in 300X
                fullpath='C:\FREX300X\LogProcessServer\MatlabWork\Data\';
            elseif exist('C:\EBARA\APC\MatlabWork\Data\','dir') % for ABPAPC in 300XA
                fullpath='C:\EBARA\APC\MATLAB\MATLABWORK\Data\';
            end
        case  'clc'
%             if isdir('') % for ME?
%                 fullpath='';
%             end
    end

    % [SimResppath, name, extension] = fileparts(fullpath);
    foldername = 'Simulation Response Files\';
    % Create the full folder path
    folderPath = fullfile(fullpath, foldername);
   
   
  %  fileList = [''; dir(fullfile(folderPath, '*.mat'))];
   %  tempvar= dir(fullfile(folderPath, '*.csv'));
  %    filelist = [filelist; tempvar];
    %fileList = [fileList; dir(fullfile(folderPath, '*.csv'))];
  %  fileNames=[];
    % Extract file names from the file list
  % for ifile=1:length(fileList)
  %  fileNames =[fileNames;fileList(ifile).name];
  % end
    fileList = [''; dir(fullfile(folderPath, '*.mat'))];
    fileList = [fileList; dir(fullfile(folderPath, '*.csv'))];

    % Extract file names from the file list
     fileNames =cell(length(fileList),1);

    for i = 1:length(fileList)
        pattern = '^simresp_(\d+)Area(\d)(\d)_(.*)';
        tokens = regexpi(fileList(i).name, pattern, 'tokens');

        if ~isempty(tokens)
            % Extract the results from the nested cell array
            results = tokens{1};

            % Convert to numbers
            num1 = str2double(results{1}); % The multi-digit number (e.g., 10)
            num2 = str2double(results{2}); % The first digit after A (e.g., 9)
            num3 = str2double(results{3}); % The second digit after A (e.g., 8)
            if (num1 == NumAirBag) && (num2==NumGRP) && (num3==NumLRP)
                fileNames{i} = fileList(i).name;
            end
        end
    end
    % Remove empty elements, if any
    fileNames = fileNames(~cellfun('isempty', fileNames));

    %fileNames = [{''}; fileNames];% Add a blank option as the default selection
    %fileNames2display=
    %fileNames=tramsfilename(fileNames);
    SetSimRespFileList(fileNames,folderPath);

   
   
catch ME
    disp(getReport(ME))
end

function [] = SetSimRespFileList(fileNames,folderpath)

funcSimRespFileList(1, fileNames,folderpath);

function [fileNamesDisp,fileNames,folderpath] = GetSimRespFileList()
[fileNamesDisp,fileNames,folderpath] = funcSimRespFileList(2);

function [out_fileNamesDisp, out_fileNames, out_folderpath] = funcSimRespFileList(in_mode,in_fileNames,in_folderpath)
persistent fileNamesDispp fileNamesp folderpathp

out_fileNamesDisp = [];
out_fileNames=[];
out_folderpath=[];
Namedisp=[{''}];
switch in_mode
    case 1 % SetOpeMode
        fileNamesp = [{''}; in_fileNames];
        folderpathp= in_folderpath;

        for i = 1:length(in_fileNames)
            pattern = '^simresp_(\d+)Area(\d)(\d)_(.*)';
            tokens = regexpi(in_fileNames{i}, pattern, 'tokens');
            results = tokens{1};
            Namedisp{i+1}=results{4};            %
        end

        fileNamesDispp=Namedisp;
    case 2 % GetOpeMode
        out_fileNames = fileNamesp;
        out_folderpath= folderpathp;
        out_fileNamesDisp=fileNamesDispp;
end

function [RespModel,err]=ReadRespData(tempdata)

[HeadInfo] = GetHeadInfo();
NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
NumGRP = HeadInfo.NumGRP; % GRP��
NumLRP = HeadInfo.NumLRP;
err=0;
RespModel=[];
%
data  = tempdata;
datasize = size(data,1);
if datasize==1
    err=-9;
    return
end
ResponseFactor = [];

for i_data = 1:datasize
    %??�h�f??????
    str = strtrim(data{i_data});
    tempdata = textscan(str, '%s', 'delimiter', ',');
    if isempty(tempdata)
        err=-1;
        return
    end

    if i_data==1
        tempLabel=tempdata{:};
        if size(tempLabel,1)<(NumAirBag+NumGRP+NumLRP+1) || size(tempLabel,1)>(NumAirBag+NumGRP+NumLRP+2)
            err=-1;
            return
        end
    else
        tempResponseFactor = str2double(tempdata{:});
        tempResponseFactor = tempResponseFactor(isnan(tempResponseFactor)==0);
        ResponseFactor = [ResponseFactor; tempResponseFactor'];
    end
end

% for test
% temptime = [temptime; 60000];
% tempCoeffi(:, :, 2) = tempCoeffi * 0.5;

RespModel.radius = ResponseFactor(:,1);
RespModel.Label=tempLabel(2:end);
if size(ResponseFactor,2)==NumAirBag+NumGRP+NumLRP+2
    RespModel.A = ResponseFactor(:,2:end-1);
    RespModel.Offset = ResponseFactor(:,end);
elseif size(ResponseFactor,2)==NumAirBag+NumGRP+NumLRP+1
    RespModel.A = ResponseFactor(:,2:end);
    RespModel.Offset = [];
end
function [DoeData,err]=ReadDoeData(data)

[HeadInfo] = GetHeadInfo();
NumAirBag = HeadInfo.NumAirBag; % �G�A�o�b�O��
NumGRP = HeadInfo.NumGRP; % GRP��
NumLRP = HeadInfo.NumLRP;
err=0;
numRows = length(data);
tempdata = textscan(strtrim(data{1}), '%s', 'delimiter', ',');
numCols = numel(tempdata{1});
tempcells = cell(numRows, numCols);
for i_data=1:numRows
    str = strtrim(data{i_data});
    tempdata = textscan(str, '%s', 'delimiter', ',');
    tempcells(i_data, 1:numel(tempdata{1})) = tempdata{1};
end
rowHasEmptyCell = any(cellfun('isempty', tempcells), 2);
rowIndices = find(rowHasEmptyCell);
if any(cellfun('isempty', tempcells(2,2:numCols)), 2)
    StatusComment('Error: DOE data file may be broken.');
    return
elseif rowIndices(find(rowIndices>2,1))-3 ~= NumAirBag+NumGRP+NumLRP
    StatusComment('Error: Incorrect number of airbag pressure.');
    return
end
%check it is response format
startrow = rowIndices(find(rowIndices>2,1));
for i = find(rowIndices==NumAirBag+NumGRP+NumLRP+3):numel(rowIndices)-1
    % Check if the next number is not one larger than the current number
    if rowIndices(i) <startrow
        continue
    elseif rowIndices(i+1) - rowIndices(i) == 1
        % The current number is at the end of a continuous interval
        startrow = rowIndices(i+1);
    else
        break;
    end
end
if startrow+1>=numRows
    return
else
    DoeData.Condi = cellfun(@str2num,tempcells(3:NumAirBag+NumGRP+NumLRP+2,2:numCols));
    DoeData.Label = tempcells(2,2:numCols)';%use transpose
    DoeData.PressName = tempcells(3:NumAirBag+NumGRP+NumLRP+2,1);%use transpose

    DoeData.Radius = cellfun(@str2num,tempcells(startrow+1:numRows,1));
    DoeData.RR = cellfun(@str2num,tempcells(startrow+1:numRows,2:numCols));
end


if size(DoeData.Condi,1) ~= size(DoeData.PressName, 1) ...
        || size(DoeData.Condi,2) ~= size(DoeData.Label, 1) ...
        || size(DoeData.Condi,2) ~= size(DoeData.RR, 2) ...
        || size(DoeData.RR, 1) ~= size(DoeData.Radius, 1)
    StatusComment('Error: DOE data file may be broken.');
    err=-2;
    return
end

function ShowRespData(RespData)
RespCoeff = RespData.A;
Offset=RespData.Offset;
Radius=RespData.radius;
Label = RespData.Label;

if isempty(Offset)
    ax=plot(Radius,RespCoeff);
    xlabel('Radial position [mm]');
    ylabel('Response Factor [A/s/hPa]');
elseif ~isempty(Offset)
    ax = plotyy(Radius,RespCoeff,Radius,Offset);
    xlabel('Radial position [mm]');
    ylabel(ax(1), 'Response Factor [A/s/hPa]');
    ylabel(ax(2), 'Offset [A/s]');
end
legend(Label);
grid('on');
