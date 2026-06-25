function varargout = DOE_Analyzer(varargin)
% DOE_ANALYZER M-file for DOE_Analyzer.fig
%      DOE_ANALYZER by itself, creates a new DOE_ANALYZER or raises the
%      existing singleton*.
%
%      H = DOE_ANALYZER returns the handle to a new DOE_ANALYZER or the handle to
%      the existing singleton*.
%
%      DOE_ANALYZER('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in DOE_ANALYZER.M with the given input arguments.
%
%      DOE_ANALYZER('Property','Value',...) creates a new DOE_ANALYZER or raises the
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

% Last Modified by GUIDE v2.5 14-Sep-2018 10:07:44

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

%%%%% Default設定 %%%%%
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
            case 'opemode' % 入力引き数のオペレーションモードチェック
                % ('linkage'の場合は連携モード扱い)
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
        end
    end
end

SetOpeMode(OpeMode);
SetHeadInfo(HeadInfo);
SetMonitorCondi(MonitorCondi);
SetWorkFolder(WorkFolder);
SetThickUnit(ThickUnit);

% 画面初期化
handles = InitializeWindow(hObject, eventdata, handles);
InitializeSimuResults();
% 保持メモリのクリア
ClearDoeData();
ClearDoeCoeff();

% メニューバーの設定
% mh1 = uimenu(hObject,'Label','FILE');
%     uimenu(mh1,'Label','Create format file of DOE results','Accelerator','C', ...
%         'Callback',{@Load_CreateFormatFile_Click});
SetStatus(1);

if isempty(DoeData) ~= 1
    SetDoeData(DoeData);
     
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
        set(handles.hSimuABP(i_press), 'String', DoeData.PressName{i_press});
    end
    SetABPValidity(ValidFlg);
    SetStatus(2);
            
    if isempty(DoeCoeff) ~= 1
        SetDoeCoeff(DoeCoeff, handles);
        SetStatus(3);
    end
         
end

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
set(handles.figure1,'WindowStyle','modal')

% UIWAIT makes DOE_Analyzer wait for user response (see UIRESUME)
uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = DOE_Analyzer_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;

if GetOpeMode() == 1 % DOE解析結果を戻り値に設定
    Results.time = 0;
    Results.radius = GetMoniRadius();
    Results.DoeCoeff = GetDoeCoeff();
    Results.DoeData = GetDoeData();
else
    Results = [];
end
varargout{2} = Results;
% The figure can be deleted now
close(figure(1));
close(figure(2));
close(figure(3));
delete(handles.figure1);

% --- Executes on button press in pb_Adapt.
function pb_Adapt_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Adapt (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
try
    handles.output = get(hObject,'String');

    % Update handles structure
    guidata(hObject, handles);

    % Use UIRESUME instead of delete because the OutputFcn needs
    % to get the updated handles structure.
    if GetOpeMode() == 1 % 連携モードの場合
        uiresume(handles.figure1);
    else % 単独モードの場合
        MoniRadius = GetMoniRadius();
        tempDoeCoeff = GetDoeCoeff();
        DoeCoeff = tempDoeCoeff.Coeff;
        DoeData = GetDoeData();
        WorkFolder = GetWorkFolder();
        [fname, dpath, FilterIndex] = uiputfile({'*.csv', 'CSV File(*.csv)'; '*.mat', 'Matlab Files(*.mat)'}, 'Save DOE Analyze Data', WorkFolder);
        if FilterIndex == 1
            SetWorkFolder(dpath);
            [fp] = fopen([dpath fname], 'w');
            if fp == 0
                StatusComment('Error: File cannot open.');
                return
            end

            PressName = DoeData.PressName;
            NumPressName = size(PressName, 1);
            strlabel='Monitor Radius[mm]';
            for i_press = 1:NumPressName
                strlabel = [strlabel ',' PressName{i_press}];
            end
            strlabel = [strlabel ',Offset'];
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

%% パラメータ初期値の設定
function [Config, HeadInfo, MonitorCondi, WorkFolder] = GetDefaultParam()
    Config.OpeMode='standalone';

    HeadInfo.NumAirBag = 8; % エアバッグ数
    HeadInfo.NumGRP = 1; % GRP数
    HeadInfo.NumLRP = 2; % LRP数
    
    MonitorCondi.InRadiusDoe = 0.5;
    MonitorCondi.PitchRadiusDoe = 1;
    MonitorCondi.NumRadiusDoe = 148;
    
    WorkFolder = './Data';
    
    
%% 画面制御
%----- 画面の初期化 -----
function [handles] = InitializeWindow(hObject, eventdata, handles)

    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP; % LRP数
    
    set(handles.figure1, 'Position', [1, 1, 130, 54]);
    
    set(handles.pnl_DoeData, 'Position', [1, 39, 128, 13]);
    
    
    % DOEデータの単位設定
    set(handles.lbl_UnitRemRate, 'Position', [63, 9, 30, 1.3]);
    set(handles.str_UnitRemRate, 'Position', [93, 9, 10, 1.6], 'Enable', 'inactive', 'String', [GetStrThickUnit() '/min']);
    
    % DOEデータの読み出し
    set(handles.pb_LoadDoeData, 'Position', [105,9,18,2]);
    
    % DOEデータ補正
    set(handles.pnl_AdjustCondi, 'Position', [1, 3, 126, 6]);
    set(handles.lbl_LevelAdjustWLFrom, 'Position', [98, 3, 10, 1.3]);
    set(handles.val_LevelAdjustWLFrom, 'Position', [98, 1, 10, 1.6]);
    set(handles.lbl_LevelAdjustWLTo, 'Position', [110, 3, 10, 1.3]);
    set(handles.val_LevelAdjustWLTo, 'Position', [110, 1, 10, 1.6]);
    set(handles.cb_LevelAdjust, 'Position', [80, 1, 18, 2]);
    set(handles.pb_ShowGraphDoeData, 'Position', [109, 0.5, 16, 2]);

    set(handles.pnl_AnalyzeCondi, 'Position', [1, 20, 128, 18]);
    % Monitor点の設定
    set(handles.pnl_MoniPts, 'Position', [1, 9, 126, 7]);
    set(handles.val_MonitorRadius, 'Position', [1,3,123,1.6]);
    set(handles.lbl_InRadiusMoni, 'Position', [19,0.5,20,1.3]);
    set(handles.val_InRadiusMoni, 'Position', [39,0.5,7,1.6]);
    set(handles.lbl_PitchRadiusMoni, 'Position', [46,0.5,16,1.3]);
    set(handles.val_PitchRadiusMoni, 'Position', [62,0.5,7,1.6]);
    set(handles.lbl_NumRadiusMoni, 'Position', [69,0.5,13,1.3]);
    set(handles.val_NumRadiusMoni, 'Position', [82,0.5,7,1.6]);
    set(handles.pb_MoniRadius_Set, 'Position', [90,0.5,16,2]);
    set(handles.pb_MonitorPoint, 'Position', [107,0.5,16,2]);
    
    set(handles.cb_CheckAll, 'Position', [110, 4,14,1.3]);
    set(handles.lbl_NumAver, 'Position', [10,1,18,1.3]);
    set(handles.val_NumAver, 'Position', [28,1,8,1.6]);
    set(handles.unt_NumAver, 'Position', [37,1,30,1.3]);
    set(handles.pb_Calculate, 'Position', [92,1,16,2]);
    set(handles.pb_ShowGraphDoeCoeff, 'Position', [109,1,16,2]);
    
    % Simulationパネルの表示
    set(handles.pnl_Simulate, 'Position', [1,8,128,11]);
    set(handles.lbl_Simu_Sigma, 'Position', [41,0.5,12,1.3]);
    set(handles.val_Simu_Sigma, 'Position', [53,0.5,12,1.6]);
    set(handles.lbl_Simu_Range, 'Position', [65,0.5,12,1.3], 'String', ['Range [' GetStrThickUnit() ']']);
    set(handles.val_Simu_Range, 'Position', [77,0.5,12,1.6]);
    set(handles.pb_SimuSimulate, 'Position', [92,0.5,16,2]);
    set(handles.pb_SimuOutput, 'Position', [109,0.5,16,2]);
    
    set(handles.pb_Adapt, 'Position', [74,3,24,2.5]);
    set(handles.pb_Cancel, 'Position', [100,3,24,2.5]);
    set(handles.edt_StatusComment, 'Position', [0,0,80,1.6]);
    
    % エアバッグチェックボックスの表示
    NumABP = NumAirBag;
    for i_ab = 1:NumABP
        if NumAirBag == 1
            strAB = 'ABP';
        else
            strAB = ['ABP' num2str(i_ab)];
        end
        handles.hABP(i_ab) = CreateControl('checkbox', handles.pnl_AnalyzeCondi, [5+12*(i_ab-1) 6 11 1.3], ['cb_ABP' num2str(i_ab)], strAB);
        handles.hSimuABP(i_ab) = CreateControl('text', handles.pnl_Simulate, [5+12*(i_ab-1) 8 11 1.3], ['lbl_SimuABP' num2str(i_ab)], strAB);
        CreateControl('edit', handles.pnl_Simulate, [5+12*(i_ab-1) 6.5 11 1.3], ['val_SimuABP' num2str(i_ab)], '');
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
        handles.hABP(i_ab+NumABP) = CreateControl('checkbox', handles.pnl_AnalyzeCondi, [5+12*(i_ab-1) 4 11 1.3], ['cb_ABP' num2str(NumABP+i_ab)], strAB);
        handles.hSimuABP(i_ab+NumABP) = CreateControl('text', handles.pnl_Simulate, [5+12*(i_ab-1) 5 11 1.3], ['lbl_SimuABP' num2str(NumABP+i_ab)], strAB);
        CreateControl('edit', handles.pnl_Simulate, [5+12*(i_ab-1) 3.5 11 1.3], ['val_SimuABP' num2str(NumABP+i_ab)], '');
    end
    
    if GetOpeMode() == 1 % '連携モードで起動した場合'
        set(handles.pb_Adapt, 'String', 'Adapt');
        set(handles.val_MonitorRadius, 'Enable', 'on');
        set(handles.val_InRadiusMoni, 'Enable', 'on');
        set(handles.val_PitchRadiusMoni, 'Enable', 'on');
        set(handles.val_NumRadiusMoni, 'Enable', 'on');
        set(handles.pb_MoniRadius_Set, 'Enable', 'on');
        set(handles.pb_MonitorPoint, 'Enable', 'on');
%        set(handles.pb_SavePointList, 'Enable', 'off');
     
%         [MonitorCondi] = GetMonitorCondi();
%         InRadiusDoe = MonitorCondi.InRadiusDoe;
%         PitchRadiusDoe = MonitorCondi.PitchRadiusDoe;
%         NumRadiusDoe = MonitorCondi.NumRadiusDoe;
%         set(handles.val_InRadiusMoni, 'String', num2str(InRadiusDoe));
%         set(handles.val_PitchRadiusMoni, 'String', num2str(PitchRadiusDoe));
%         set(handles.val_NumRadiusMoni, 'String', num2str(NumRadiusDoe));
        pb_MoniRadius_Set_Callback(hObject, eventdata, handles);
        
        if NumGRP > 0
            for i_ab = 1:NumGRP
                if MonitorCondi.GRPValid(i_ab) == 1
                    set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(NumAirBag+i_ab)]), 'Enable', 'on');
                    set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+i_ab)]), 'Enable', 'on');
                else
                    set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(NumAirBag+i_ab)]), 'Enable', 'off');
                    set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+i_ab)]), 'Enable', 'off');
                end
            end
        end
        
        if NumLRP >0
            for i_ab = 1:NumLRP
                if MonitorCondi.LRPValid(i_ab) == 1
                    set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'on');
                    set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'on');
                else
                    set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'off');
                    set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(NumAirBag+NumGRP+i_ab)]), 'Enable', 'off');
                end
            end
        end
    end

%     guidata(hObject, handles);

    
%----- 画面の更新 -----
function UpdateWindow(handles)

    status = GetStatus();

    switch status
        case 1 %起動直後
            set(handles.pb_LoadDoeData, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeData, 'Enable', 'off');
            set(handles.pb_MoniRadius_Set, 'Enable', 'on');
            set(handles.pb_MonitorPoint, 'Enable', 'off');
            set(handles.pb_Calculate, 'Enable', 'off');
            set(handles.pb_ShowGraphDoeCoeff, 'Enable', 'off');
            set(handles.pb_SimuSimulate, 'Enable', 'off');
            set(handles.pb_SimuOutput, 'Enable', 'off');
            set(handles.pb_Adapt, 'Enable', 'off');
        case 2 %DOE結果読み込み後
            set(handles.pb_LoadDoeData, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeData, 'Enable', 'on');
            set(handles.pb_MoniRadius_Set, 'Enable', 'on');
            set(handles.pb_MonitorPoint, 'Enable', 'on');
            set(handles.pb_Calculate, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeCoeff, 'Enable', 'off');
            set(handles.pb_SimuSimulate, 'Enable', 'off');
            set(handles.pb_SimuOutput, 'Enable', 'off');
            set(handles.pb_Adapt, 'Enable', 'off');
        case 3 %重回帰計算後
            set(handles.pb_LoadDoeData, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeData, 'Enable', 'on');
            set(handles.pb_MoniRadius_Set, 'Enable', 'on');
            set(handles.pb_MonitorPoint, 'Enable', 'on');
            set(handles.pb_Calculate, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeCoeff, 'Enable', 'on');
            set(handles.pb_SimuSimulate, 'Enable', 'on');
            set(handles.pb_SimuOutput, 'Enable', 'off');
            set(handles.pb_Adapt, 'Enable', 'on');
        case 4 %プロファイルシミュレート後
            set(handles.pb_LoadDoeData, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeData, 'Enable', 'on');
            set(handles.pb_MoniRadius_Set, 'Enable', 'on');
            set(handles.pb_MonitorPoint, 'Enable', 'on');
            set(handles.pb_Calculate, 'Enable', 'on');
            set(handles.pb_ShowGraphDoeCoeff, 'Enable', 'on');
            set(handles.pb_SimuSimulate, 'Enable', 'on');
            set(handles.pb_SimuOutput, 'Enable', 'on');
            set(handles.pb_Adapt, 'Enable', 'on');
    end
    
    
%----- Statusの管理部 -----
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


%% DOEデータの設定部    
%----- DOEデータのファイル読込み部 -----
function pb_LoadDoeData_Callback(hObject, eventdata, handles)
try
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP; % LRP数

    WorkFolder = GetWorkFolder();

    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'csvファイル'}, 'Load DOE Data', WorkFolder);
    if FilterIndex ~= 0
        SetWorkFolder(dpath);
        fid = fopen([dpath fname], 'r');
        row = 0;
        flgLabel = 0;
        flgCondi = 0;
        flgRR = 0;
        DoeData_Condi = [];
        DoeData_Radius = [];
        DoeData_RR = [];
        DoeData_PressName = {};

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
            elseif flgCondi==1 && numdata > numel(tline) % 空行の場合
                flgLabel = 0; flgCondi = 0; flgRR = 1;
            end

            if numdata ~= 0
                sindex = [1 delimindx+1];
                endindex = [delimindx-1 length(tline)];
                col = 0;
                tempDoeLabel = cell(numdata, 1);
                tempDoeData = [];

                for i_data = 1:numdata
                    col = col+1;
                    if flgLabel == 1
                        tempDoeLabel{col, 1} = tline(sindex(i_data):endindex(i_data));
                    elseif flgCondi == 1
                        if col == 1
                            tempDoePressName = tline(sindex(i_data):endindex(i_data));
                        else
                            tempDoeData(1, col-1) = str2double(tline(sindex(i_data):endindex(i_data)));
                        end
                    elseif flgRR ==1
                        if col == 1
                            tempDoeRadius = str2double(tline(sindex(i_data):endindex(i_data)));
                        else
                            tempDoeData(1, col-1) = str2double(tline(sindex(i_data):endindex(i_data)));
                        end
                    end
                end

                if flgRR ==1 && isnan(tempDoeRadius) ~= 1
                    DoeData_Radius = [DoeData_Radius; tempDoeRadius];
                    DoeData_RR = [DoeData_RR; tempDoeData];
                elseif flgCondi == 1
                    DoeData_PressName = [DoeData_PressName; tempDoePressName];
                    DoeData_Condi = [DoeData_Condi; tempDoeData];
                elseif flgLabel == 1
                    DoeData_Label = tempDoeLabel;
                end

            end
        end
        fclose(fid);

        DoeData_Condi = DoeData_Condi(:, sum(isnan(DoeData_Condi),1)~=size(DoeData_Condi,1));
        [NumPress, NumCondi] = size(DoeData_Condi);
        DoeData_Label = DoeData_Label(2:NumCondi+1, 1);
        DoeData_RR = DoeData_RR(:, sum(isnan(DoeData_RR),1)~=size(DoeData_RR,1));

        if size(DoeData_Condi,1) ~= size(DoeData_PressName, 1) ...
                || size(DoeData_Condi,2) ~= size(DoeData_Label, 1) ...
                || size(DoeData_Condi,2) ~= size(DoeData_RR, 2) ...
                || size(DoeData_RR, 1) ~= size(DoeData_Radius, 1) ...
                || size(DoeData_PressName, 1) ~= NumAirBag+ NumGRP+ NumLRP
            StatusComment('Error: DOE data file may be broken.');
            SetStatus(1);
            UpdateWindow(handles);
            return
        end

        DoeData.Condi = DoeData_Condi;
        DoeData.Label = DoeData_Label;
        DoeData.PressName = DoeData_PressName;
        DoeData.Radius = DoeData_Radius;
        DoeData.RR = DoeData_RR;

        SetDoeData(DoeData);
        MoniRadius = unique(round(DoeData_Radius*10)/10);
        SetMoniRadius(MoniRadius);

        ValidFlg = NaN * ones(NumPress, 1);
        for i_press = 1:NumPress
            if max(DoeData_Condi(i_press, :))-min(DoeData_Condi(i_press, :)) >= 1
                ValidFlg(i_press) = 1;
            else
                ValidFlg(i_press) = 0;
            end
        end
        SetABPValidity(ValidFlg);

        StatusComment('DOE data are loaded.');
        SetStatus(2);
        UpdateWindow(handles);
    else
        StatusComment('Loading DOE data is cancelled.');
    end
catch
    errordlg('Error: Cannot read DOE Data File.');
    SetStatus(1);
    UpdateWindow(handles);
end

function SetABPValidity(ValidFlg)
    handles = guidata(gcf);

    NumPress = numel(ValidFlg);
    for i_press = 1:NumPress
        if ValidFlg(i_press) == 1
            set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'on');
%             set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 1);
        else
            set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Enable', 'off');
            set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 0);
        end
    end
    
%----- DOEデータのグラフ表示 -----
function pb_ShowGraphDoeData_Callback(hObject, eventdata, handles)
try
    DoeData = GetDoeData();
        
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
    hf = figure(1);
    set(hf, 'Name','DOE Profile Data','NumberTitle','off');
    plot(DoeData_Radius, DoeData_RR);
    xlabel('Radial position [mm]');
    ylabel(['Removal Rate [' GetStrThickUnit() '/min]']);
    grid('on');
    legend(DoeData_Label, 'Location', 'NorthEastOutside');
    
    StatusComment('Plots of DOE Results are shown.', handles);
catch
    errordlg('Error: Cannot show DOE profile.');
end

%% モニター位置のアクセス関数
%----- モニター半径位置の設定 -----   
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

%----- Default値に設定 -----
function pb_MonitorPoint_Callback(hObject, eventdata, handles)
try
    [DoeData] = GetDoeData();
    if isempty(DoeData)
        StatusComment('DOE data is empty.');
        return
    end
    MoniRadius = DoeData.Radius;
    SetMoniRadius(MoniRadius);
    
    StatusComment('Monitor Points are set.');
catch
    errordlg('Error: Cannot set monitor points.');
end

%----- モニタ位置を変更した場合の処理 -----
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

%----- 回帰計算するモニタ点の半径位置を設定 -----
function SetMoniRadius(in_MoniRadius)
    handles = guidata(gcf);
    temp_MoniRadius = reshape(in_MoniRadius, 1, numel(in_MoniRadius));
    set(handles.val_MonitorRadius, 'String', num2str(temp_MoniRadius));
    
%----- 回帰計算するモニタ点の半径位置を取得 -----    
function [out_MoniRadius] = GetMoniRadius()
    handles = guidata(gcf);
    temp_MoniRadius = str2num(get(handles.val_MonitorRadius, 'String'));
    out_MoniRadius = reshape(temp_MoniRadius, numel(temp_MoniRadius), 1);
        
 %% NAC LOOK HERE*********************************************       
%% 重回帰計算部
%----- 回帰分析計算 -----
function pb_Calculate_Callback(hObject, eventdata, handles)
try
    tempMoniRadius = GetMoniRadius();
    DoeData = GetDoeData();
    
    tempDoeData_Condi = DoeData.Condi;
    DoeData_Radius = round(DoeData.Radius*10)/10;
    
    %%% 座標変換 %%%
    DoeData_RR = DoeData.RR/60; % [#/min]から[#/s]に変換
    ThickUnit = GetThickUnit();
    switch ThickUnit % [#/s]から[A/s]に変換
        case 1 %  #:nm 
            DoeData_RR = DoeData_RR * 10;
        case 2 %  #:um
            DoeData_RR = DoeData_RR * 10000;
    end
    
    NumPress = size(tempDoeData_Condi, 1);
    NumRadius = size(DoeData_Radius, 1);
        
    if isempty(DoeData_RR)
        StatusComment('Offset parameters are illegal.', handles);
        return
    end
    
    indx = zeros(NumPress, 1);
    
    for i_ab = 1:NumPress
        if get(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value') ...
                == get(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Max')
            indx(i_ab, 1) = 1;
        end
    end
    if any(indx(:)) ~= 1
        StatusComment('No ABP item is checked.');
        return
    end
    
    NumAve = str2double(get(handles.val_NumAver, 'String')); % from MOVIN AVERAGE TESXTBOX
    if isnan(NumAve) || NumAve < 1 || rem(NumAve+1,2) ~= 0
        StatusComment('Number of moving average is inappropriate.');
        return
    end
     
    temp_DOE_Coeff = NaN * ones(sum(indx, 1)+1, NumRadius);
    DoeData_Condi = tempDoeData_Condi(indx==1, :);
    
    for i_radius = 1:NumRadius
        [out_coeff, err] = CalcCoeff(DoeData_Condi', DoeData_RR(i_radius,:)');
        if err ~= 0 || any(isnan(out_coeff(:)))
            StatusComment('DOE Conditions are illegal.');
            return
        end
        temp_DOE_Coeff(:, i_radius) = out_coeff';
    end
    
    [uniqDoeData_Radius, ia, ic] = unique(DoeData_Radius);
    if numel(ia)~=numel(ic)
        uniqDOE_Coeff = NaN * ones(sum(indx, 1)+1, numel(uniqDoeData_Radius) );
        for i_rad = 1:numel(ia)
            uniqDOE_Coeff(:, i_rad) = mean(temp_DOE_Coeff(:, ic==i_rad), 2);
        end
    else
        uniqDOE_Coeff = temp_DOE_Coeff(:, ia);
    end
    DoeData_Radius = uniqDoeData_Radius;
    
    temp_DOE_Coeff = uniqDOE_Coeff;
    if DoeData_Radius(1) > min(tempMoniRadius)
        DoeData_Radius = [min(tempMoniRadius); DoeData_Radius];
        temp_DOE_Coeff = [temp_DOE_Coeff(:, 1), temp_DOE_Coeff];
    end
    if DoeData_Radius(end) < max(tempMoniRadius)
        DoeData_Radius = [DoeData_Radius; max(tempMoniRadius)];
        temp_DOE_Coeff = [temp_DOE_Coeff, temp_DOE_Coeff(:, end)];
    end
    NumRadius = size(DoeData_Radius, 1);
    
    DOE_Coeff = zeros(NumPress+1, NumRadius);
    DOE_Coeff(indx==1, :) = temp_DOE_Coeff(2:end, :);
    DOE_Coeff(end, :) = temp_DOE_Coeff(1,:);
    
    DOE_Coeff2 = NaN * ones(numel(tempMoniRadius), size(DOE_Coeff, 1));
    % 座標の変換
    for i_numpress = 1:size(DOE_Coeff, 1)
        DOE_Coeff2(:, i_numpress) = interp1(DoeData_Radius, DOE_Coeff(i_numpress, :)', tempMoniRadius, 'linear');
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
    SetDoeCoeff(DoeCoeff, handles);
    
    SetSimuABP(tempDoeData_Condi(:, 1));
    
    StatusComment('Calculation of Response Coefficients has completed.');
    
    SetStatus(3);
    UpdateWindow(handles);
catch
    errordlg('Error: Cannot calculate response factors.');
end

%% TODO need to check this   
%----- 重回帰分析演算部 -----
function [out_coeff, err] = CalcCoeff(in_dataABP, in_dataRR)

    try
        % 入力引数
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
    
%----- DOE応答係数のグラフ表示 -----
function pb_ShowGraphDoeCoeff_Callback(hObject, eventdata, handles)
try    
    [MoniRadius] = GetMoniRadius();
    DoeData = GetDoeData();
    PressName = DoeData.PressName;
    [tempDoeCoeff] = GetDoeCoeff();
    DoeCoeff = tempDoeCoeff.Coeff;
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

%----- 全チェック/解除 -----
function cb_CheckAll_Callback(hObject, eventdata, handles)
try
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP; % LRP数
    
    NumABP = NumAirBag+NumGRP+NumLRP;
    
    if get(handles.cb_CheckAll, 'Value') == get(handles.cb_CheckAll, 'Max')
        for i_ab = 1:NumABP
            if strcmp(get(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Enable'), 'on') == 1
                set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value', 1);
            end
        end
    else
        for i_ab = 1:NumABP
            if strcmp(get(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Enable'), 'on') == 1
                set(findobj(handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_ab)]), 'Value', 0);
            end
        end
    end    
catch
    errordlg('Error: Cannot change checked items.'); 
end

%% プロファイルシミュレーション
%----- Simulationのエアバッグ圧設定 -----
function SetSimuABP(ABP)
    handles = guidata(gcf);

    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP; % LRP数
    
    NumABP = NumAirBag+NumGRP+NumLRP;
    
    if numel(ABP) ~= NumABP || any(isnan(ABP(:))) || any(ABP(:)<0) 
        StatusComment('Value of ABP is inappropriate');
        return
    end
    
    for i_ab = 1:NumABP
        set(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String', num2str(ABP(i_ab)));
    end

%----- Simulationのエアバッグ圧取得 -----
function [ABP] = GetSimuABP()
    handles = guidata(gcf);
    
    [HeadInfo] = GetHeadInfo();
    NumAirBag = HeadInfo.NumAirBag; % エアバッグ数
    NumGRP = HeadInfo.NumGRP; % GRP数
    NumLRP = HeadInfo.NumLRP; % LRP数
    
    ABP = [zeros(NumAirBag+NumGRP+NumLRP, 1); 1];
    for i_ab = 1:NumAirBag+NumGRP+NumLRP
        ABP(i_ab) = str2double(get(findobj(handles.pnl_Simulate, 'Tag', ['val_SimuABP' num2str(i_ab)]), 'String'));
    end

%----- Simulateボタン押下時の動作 -----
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
    RRProfile = 60*RRProfile; % [#/s]から[#/min]に変換
    ThickUnit = GetThickUnit();
    switch ThickUnit % A/min⇒#/minに変換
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
    
    % Sigma, Rangeの計算
    sigma = 100*std(RRProfile)/mean(RRProfile);
    range = max(RRProfile) - min(RRProfile);
    set(handles.val_Simu_Sigma, 'String', num2str(sigma));
    set(handles.val_Simu_Range, 'String', num2str(range));
    
    % シミュレーション結果を保持メモリにコピー
    SimuResults.MoniRadius = MoniRadius;
    SimuResults.RRProfile = RRProfile;
    SetSimuResults(SimuResults);
    
    StatusComment('Profile simulation has completed.', handles);
    SetStatus(4);
    UpdateWindow(handles);
catch
    errordlg('Error: Cannot simulate a removal profile.');
end

%----- Simulation結果のCSV出力 -----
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

%% 保持メモリへのアクセス関数
%----- 動作モードへのアクセス関数 -----
function [] = SetOpeMode(in_opemode)
    if strcmp(in_opemode, 'linkage') == 1
        OpeMode = 1;
    else
        OpeMode = 0;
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

%----- 膜厚単位設定の管理部 -----    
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
        
%----- Head情報の管理部 -----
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
    
%----- モニタ点条件の一時保存部 -----
function SetMonitorCondi(in_MonitorCondi)
    handles = guidata(gcf);
    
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
    
    out_MonitorCondi.InRadiusDoe = str2double(get(handles.val_InRadiusMoni, 'String'));
    out_MonitorCondi.PitchRadiusDoe = str2double(get(handles.val_PitchRadiusMoni, 'String'));
    out_MonitorCondi.NumRadiusDoe = str2double(get(handles.val_NumRadiusMoni, 'String'));
   
%----- DOE実験結果へのアクセス -----
function SetDoeData(in_DoeData)
    funcDoeData(1, in_DoeData);

function [out_DoeData] = GetDoeData()
    [out_DoeData] = funcDoeData(2);
    
function ClearDoeData()
     funcDoeData(3);
    
function [out_DoeData] = funcDoeData(in_mode, in_DoeData)
    persistent DoeDatap
    
    switch in_mode
        case 1 % SetDoeData
            DoeDatap = in_DoeData;
        case 2 % GetDoeData
            out_DoeData = DoeDatap;
            
            handles = guidata(gcf);
            
            if get(handles.cb_LevelAdjust, 'Value') == get(handles.cb_LevelAdjust, 'Max')
                NumRadii = size(out_DoeData.RR, 1);
                
                RadiusFrom = str2double(get(handles.val_LevelAdjustWLFrom, 'String'));
                RadiusTo = str2double(get(handles.val_LevelAdjustWLTo, 'String'));
                
                index = [];
                if isnan(RadiusFrom)~=1 && isnan(RadiusTo)~=1
                    index = find(out_DoeData.Radius >= RadiusFrom & out_DoeData.Radius <= RadiusTo);
                end
                if isempty(index) ~= 1
                    DoeData_Offset = mean(out_DoeData.RR(index, :), 1);
                    DoeData_Offset = DoeData_Offset(1) - DoeData_Offset;
                    out_DoeData.RR = out_DoeData.RR + repmat(DoeData_Offset, NumRadii, 1);
                else
                    out_DoeData.RR = [];
                    return;
                end
            end
            
        case 3 % ClearDoeData
            DoeDatap = [];
    end

%----- 重回帰分析結果(応答係数)へのアクセス関数 -----
function SetDoeCoeff(in_DoeCoeff, in_handles)
    funcDoeCoeff(1, in_DoeCoeff, in_handles);

function [out_DoeCoeff] = GetDoeCoeff()
    [out_DoeCoeff] = funcDoeCoeff(2);

function ClearDoeCoeff()    
    funcDoeCoeff(3);
    
function [out_DoeCoeff] = funcDoeCoeff(in_mode, in_DoeCoeff, in_handles)
    persistent DoeCoeffp
    
    out_DoeCoeff = [];
    switch in_mode
        case 1 % SetDoeCoeff
            
            indx = in_DoeCoeff.indx;
            for i_press = 1:numel(indx)
                if indx(i_press) == 1
                    set(findobj(in_handles.pnl_AnalyzeCondi, 'Tag', ['cb_ABP' num2str(i_press)]), 'Value', 1);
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
    
%----- シミュレーション結果へのアクセス関数 -----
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

% WorkFolderへのアクセス関数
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
    
    
%% DOE結果ファイルフォーマットの作成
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
    
%% Status bar へのコメント表示
function StatusComment(in_strComment, in_handles)
    if exist('in_handles', 'var') ~= 0
        handles = in_handles;
    else
        handles = guidata(gcf); 
    end
    
    set(handles.edt_StatusComment, 'String', in_strComment);
    drawnow;

