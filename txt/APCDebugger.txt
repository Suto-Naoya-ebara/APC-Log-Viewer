function varargout = APCDebugger(varargin)
% APCDEBUGGER M-file for APCDebugger.fig
%      APCDEBUGGER, by itself, creates a new APCDEBUGGER or raises the existing
%      singleton*.
%
%      H = APCDEBUGGER returns the handle to a new APCDEBUGGER or the handle to
%      the existing singleton*.
%
%      APCDEBUGGER('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in APCDEBUGGER.M with the given input arguments.
%
%      APCDEBUGGER('Property','Value',...) creates a new APCDEBUGGER or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before APCDebugger_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to APCDebugger_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help APCDebugger

% Last Modified by GUIDE v2.5 25-Aug-2021 08:55:37

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @APCDebugger_OpeningFcn, ...
    'gui_OutputFcn',  @APCDebugger_OutputFcn, ...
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

% --- Executes just before APCDebugger is made visible.
function APCDebugger_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to APCDebugger (see VARARGIN)

% Choose default command line output for APCDebugger
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

global WORKFOLDER

EbaraLogo(handles);

%%% ワークフォルダの設定
%if isempty(WORKFOLDER) == 1
    WORKFOLDER = '.\DebugWork';
%end

SetDebugWorkFolder(handles, WORKFOLDER);
ClearStartTime(handles)

% UIWAIT makes APCDebugger wait for user response (see UIRESUME)
% uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = APCDebugger_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
% EbaraLogo(handles);

% --- Executes on button press in pb_SetWorkFolder.
function pb_SetWorkFolder_Callback(hObject, eventdata, handles)

WORKFOLDER =  GetDebugWorkFolder(handles);
WORKFOLDER = uigetdir(WORKFOLDER, 'Set Work Folder');
if WORKFOLDER == 0
    return
end
SetDebugWorkFolder(handles, WORKFOLDER)

function SetDebugWorkFolder(handles, WorkFolder)
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    set(handles.edt_WorkFolder, 'String', WorkFolder);
    
function [WorkFolder] = GetDebugWorkFolder(handles)
    WorkFolder = get(handles.edt_WorkFolder, 'String');

% --- Executes on button press in pb_SetDataFolder.
function pb_SetDataFolder_Callback(hObject, eventdata, handles)

    DATAFOLDER = GetDataFolder(handles);
    DATAFOLDER = uigetdir(DATAFOLDER, 'Set Data Folder');
    if DATAFOLDER == 0
        return
    end
    SetDataFolder(handles, DATAFOLDER);
    LoadDataList(handles);
    UpdateDataList(handles);

function pum_Table_Callback(hObject, eventdata, handles)
    UpdateDataList(handles);

function SetDataFolder(handles, DataFolder)
    if ~any(strcmp(DataFolder(end), {'\', '/'}))
        DataFolder = [DataFolder '\'];
    end
    set(handles.edt_DataFolder, 'String', DataFolder);
    
function [DataFolder] = GetDataFolder(handles)
    DataFolder = get(handles.edt_DataFolder, 'String');

function LoadDataList(handles)
    DATAFOLDER = GetDataFolder(handles);
    if exist(DATAFOLDER, 'dir') == 0
        return
    end
    
    FileInfo = dir(DATAFOLDER);
    NumLogFile = numel(FileInfo);
    FileNameList = {};
    DataDateList = {};
    ModeList = [];
    TableNoList = [];
    for i_file = 1:NumLogFile
        if FileInfo(i_file).isdir ~= 1
            filename = FileInfo(i_file).name;
            if isempty(strfind(filename, 'InitializeData-In')) ~= 1
                mode = 1;
                table = str2double(filename(numel('InitializeData-In')+1));
                DataDate = filename(numel('InitializeData-In')+3:end-numel('.mat'));
            elseif isempty(strfind(filename, 'FeedbackPressure-In')) ~= 1
                mode = 2;
                table = str2double(filename(numel('FeedbackPressure-In')+1));
                DataDate = filename(numel('FeedbackPressure-In')+3:end-numel('.mat'));
            elseif isempty(strfind(filename, 'StoreData-In')) ~= 1
                mode = 3;
                table = str2double(filename(numel('StoreData-In')+1));
                DataDate = filename(numel('StoreData-In')+3:end-numel('.mat'));
            else
                mode = 0;
                table = NaN;
                DataDate = '';
            end
            if mode>=1
                FileNameList = [FileNameList; filename];
                DataDateList = [DataDateList; DataDate];
                ModeList = [ModeList; mode];
                TableNoList = [TableNoList; table];
            end
        end
    end

    NumData = numel(FileNameList);
    [Dmy, Index1] = sort(ModeList);
    DataDateList = DataDateList(Index1);
    [DataDateList, Index2] = sort(DataDateList);

    Index = Index1(Index2);
    FileNameList = FileNameList(Index);
    ModeList = ModeList(Index);
    TableNoList = TableNoList(Index);

    FileList.NumData = NumData;
    FileList.FileNameList = FileNameList;
    FileList.DataDateList = DataDateList;
    FileList.ModeList = ModeList;
    FileList.TableNoList = TableNoList;

    SetFileList(FileList);

function SetFileList(in_FileList)
    funcFileList(1, in_FileList);

function [out_FileList] = GetFileList()
    [out_FileList] = funcFileList(2);

function [out_FileList] = funcFileList(in_mode, in_FileList)
    persistent FileListp
    
    out_FileList = [];
    
    switch in_mode
        case 1
            FileListp = in_FileList;
        case 2
            out_FileList = FileListp;
    end

function UpdateDataList(handles)
    val_Table = get(handles.pum_Table, 'Value');
    switch val_Table
        case 1
            TableNo = [1;2;3;4];
        case 2
            TableNo = 1;
        case 3
            TableNo = 2;
        case 4
            TableNo = 3;
        case 5
            TableNo = 4;
    end
    
    FileList = GetFileList();
    if isfield(FileList, {'NumData', 'FileNameList', 'TableNoList'})
        NumData = FileList.NumData;
        FileNameList = FileList.FileNameList;
        TableNoList = FileList.TableNoList;

        strFileNameList = {};
        for i_data = 1:NumData
            if any(TableNoList(i_data) == TableNo)
                 strFileNameList = [strFileNameList; FileNameList{i_data}];
            end
        end
        set(handles.param_list, 'String', strFileNameList);
    else
        set(handles.param_list, 'String', '');
    end
    set(handles.param_list, 'Value', 1);


% --- Executes on button press in SaveAsCSV.
function SaveAsCSV_Callback(hObject, eventdata, handles)

global WORKFOLDER


[fname, dpath, FilterIndex] = uiputfile({'*.txt'}, 'Save as txt', WORKFOLDER);

if FilterIndex == 0
    return
end

value = get(handles.text_param, 'String');
RowData = numel(value); 

[fp] = fopen([dpath fname], 'wt');
for i_row = 1:RowData
    fprintf(fp,'%s\n',value{i_row});
end
fclose(fp);

function pb_EditMatFile_Callback(hObject, eventdata, handles)
    strDataFolder = get(handles.edt_DataFolder, 'String');
    strFileList = get(handles.param_list, 'String');
    if isempty(strFileList)
        return;
    end 
    i_file = get(handles.param_list, 'Value');
    filename = strFileList{i_file};
    
    MATtoCSV('PATHNAME', strDataFolder, 'FILENAME', filename);
    
% --- Executes on button press in pb_Recalc.
function pb_Recalc_Callback(hObject, eventdata, handles)
% hObject    handle to pb_Recalc (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
    global g_middata
    
    WORKFOLDER =  GetDebugWorkFolder(handles);
    [DataFolder] = GetDataFolder(handles);
    
  
    strFileList = get(handles.param_list, 'String');
    NumFileList = numel(strFileList);

    i_file = get(handles.param_list, 'Value');
    
    [ out_Error, out_Warning, out_Version ] = SetWorkFolder( WORKFOLDER );
    
    DebugText = {};
    g_DebugComment = '';
    CalledFunc = '';
   
    hold(handles.Graph1, 'off');
    hold(handles.Graph2, 'off');
    cla(handles.Graph1(:), 'reset');
    cla(handles.Graph2(:), 'reset');
       
    
    NumDataFP=0;
    NumDataSD=0;
    defaultWaferCount = str2double(get(handles.val_WaferCount, 'String'));
    CalcuTimeFP = NaN*ones(defaultWaferCount,1);
    CalcuTimeSD = NaN*ones(defaultWaferCount,1);
    RepeatFlag = zeros(4, 1);
    while 1 
        if get(handles.cb_ChangeRecipe_FP, 'Value') == 1
            ChangeRecipe = 1;
        else
            ChangeRecipe = 0;
        end
        
        filename = strFileList{i_file};
        fullfilename = [DataFolder filename];
    
        if isempty(strfind(filename, 'InitializeData-In')) ~= 1
           
                
                data = load(fullfilename, 'in_CalcCondi', 'in_LogManageCondi', 'in_TableNumber');
                in_CalcCondi = data.in_CalcCondi;
                in_LogManageCondi = data.in_LogManageCondi;
                in_TableNumber = data.in_TableNumber;

                DataReset = get(handles.flgDataReset, 'Value');

                if ChangeRecipe == 1
                    in_LogManageCondi.DataReset = DataReset;
                    in_LogManageCondi.WaferCount = str2double(get(handles.val_WaferCountInitialize, 'String'));
                    in_LogManageCondi.PadUsedTime = str2double(get(handles.val_PadUsedTimeInitialize, 'String'));
                end

                if RepeatFlag(in_TableNumber) == 0
                    mode = 1;
                    [ out_Err, out_Warn ] = InitializeData( in_CalcCondi, in_LogManageCondi, in_TableNumber, 0 );
                
                    if DataReset == 1
                        ClearWaferCount(handles, 'Initialize');
                        ClearPadUsedTime(handles, 'Initialize');
                        ClearWaferCount(handles, 'FP');
                        ClearPadUsedTime(handles, 'FP');
                        ClearWaferCount(handles, 'SD');
                        ClearPadUsedTime(handles, 'SD');
                    end

                    CalledFunc = 'InitializeData';
                else
                    mode = 0;
                    RepeatFlag(in_TableNumber) = 0;
                end


        elseif strfind(filename, 'FeedbackPressure-In') == 1
            mode = 2;
            data = load(fullfilename, 'in_WfData', 'in_IniThickData', 'in_ControlOption', ...
                'in_ConstraintCondi', 'in_StdPressCondi', 'in_BaseRecipe', 'in_TableNumber');
            in_WfData = data.in_WfData;
            in_IniThickData = data.in_IniThickData;
            in_ControlOption = data.in_ControlOption;
            in_ConstraintCondi = data.in_ConstraintCondi;
            in_StdPressCondi = data.in_StdPressCondi;
            in_BaseRecipe = data.in_BaseRecipe;
            in_TableNumber = data.in_TableNumber;

            if ChangeRecipe == 1
                WaferCount = str2double(get(handles.val_WaferCountFP, 'String'));
%                 in_WfData.WaferID = num2str(WaferCount+1);
                in_WfData.WaferCount = WaferCount+1;
                in_WfData.PadUsedTime = str2double(get(handles.val_PadUsedTimeFP, 'String'));
                in_WfData.StartTime = datevec(get(handles.str_StartTimeFP, 'String'), 'yyyymmddHHMMSS');
                in_ControlOption.ThickUnit = 9;
%                 in_WfData.StartTime = get(handles.str_StartTimeFP, 'String');
                %% inifile パラメータ取得(Arealess 対応)
                
            end
            if exist([WORKFOLDER 'APCParam\'], 'dir') ~= 0
                [in_WfData, in_IniThickData, in_ControlOption, in_ConstraintCondi,  in_StdPressCondi, in_BaseRecipe] ...
                    = LoadAPCParamFP(in_WfData, in_IniThickData, in_ControlOption, in_ConstraintCondi,  in_StdPressCondi, in_BaseRecipe, in_TableNumber, WORKFOLDER );
            end
            
            NumDataFP=NumDataFP+1;
            tic;
            [ out_Err, out_Warn, out_PoliTime, out_ABP, out_GRP, out_LRP ] = FeedbackPressure2( in_WfData, in_IniThickData, ...
                in_ControlOption, in_ConstraintCondi, in_StdPressCondi, in_BaseRecipe, in_TableNumber );
            t2=toc;
            CalcuTimeFP(NumDataFP) = t2;
            
            AddWaferCount(handles, 'Initialize');
            AddPadUsedTime(handles, 'Initialize');
            AddWaferCount(handles, 'FP');
            AddPadUsedTime(handles, 'FP');
            AddStartTime(handles, 'FP');
            CalledFunc = 'FeedbackPressure';   
%             pause(1);

        elseif strfind(filename, 'StoreData-In') == 1
            mode = 3;
            data = load(fullfilename, 'in_WfData', 'in_PoliCondi', 'in_ThickData', 'in_TableNumber');
            in_WfData = data.in_WfData;
            in_PoliCondi = data.in_PoliCondi;
            in_ThickData = data.in_ThickData;
            in_TableNumber = data.in_TableNumber;

            
            if ChangeRecipe == 1
                WaferCount = str2double(get(handles.val_WaferCountSD, 'String'));
%                 in_WfData.WaferID = num2str(WaferCount+1);
                in_WfData.CtrlJobID = get(handles.str_CtrlJobID, 'String');
                in_WfData.ProcessJobID = get(handles.str_ProcessJobID, 'String');
                in_WfData.CarrierID = get(handles.str_CarrierID, 'String');
                in_WfData.SubstrateID = get(handles.str_SubstrateID, 'String');
                in_WfData.TotalRecipeID = get(handles.str_TotalRecipeID, 'String');
                in_WfData.LotID = get(handles.str_LotID, 'String');
                in_WfData.Source = get(handles.str_Source, 'String');
                in_WfData.Destination = get(handles.str_Destination, 'String');
                in_WfData.ProcessRoute = get(handles.str_ProcessRoute, 'String');
                in_WfData.CleanerRoute = get(handles.str_CleanerRoute, 'String');
                in_WfData.StartTime = get(handles.str_StartTimeSD, 'String');
                in_WfData.EndingTime = get(handles.str_StartTimeSD, 'String');
                in_WfData.WaferCount = WaferCount+1;
                in_WfData.PadUsedTime = str2double(get(handles.val_PadUsedTimeSD, 'String'));
            end
            if exist([WORKFOLDER 'APCParam\'], 'dir') ~= 0
                [in_WfData, in_PoliCondi, in_ThickData] ...
                    = LoadAPCParamSD(in_WfData, in_PoliCondi, in_ThickData, in_TableNumber, WORKFOLDER );
            end
            NumDataSD=NumDataSD+1;
            tic();
            [ out_Err, out_Warn ] = StoreData( in_WfData, in_PoliCondi, in_ThickData, in_TableNumber );
            t3=toc();
            CalcuTimeSD(NumDataSD) = t3;
            
            AddWaferCount(handles, 'SD');
            AddPadUsedTime(handles, 'SD');
            AddStartTime(handles, 'SD');
            CalledFunc = 'StoreData';
%             pause(1);
        else
            mode = 0;
        end
    
        if mode ~= 0
            DebugText = {['Called Function : ' CalledFunc]};
            DebugText = [DebugText; ['FileName : ' filename]];
            DebugText = [DebugText; '----------'];
            DebugText = [DebugText; '[Output]'];
            DebugText = [DebugText; ['Error = ' num2str(out_Err)]];
            DebugText = [DebugText; ['Warning = ' num2str(out_Warn)]];
            if mode == 2 % FeedbackPressure
                DebugText = [DebugText; 'FBRecipe.PoliTime = '; num2str(out_PoliTime)]; 
                DebugText = [DebugText; 'FBRecipe.ABP = '; num2str(out_ABP)];
                DebugText = [DebugText; 'FBRecipe.GRP = '; num2str(out_GRP)];
                DebugText = [DebugText; 'FBRecipe.LRP = '; num2str(out_LRP)];
            end
            DebugText = [DebugText; '----------'];
            DebugText = [DebugText; '[Input]'];
            switch mode
                case 1 % InitializeData
                    DebugText = [DebugText; 'CalcCondi.AreaInnerRadius = '; num2str(in_CalcCondi.AreaInnerRadius)];
                    DebugText = [DebugText; 'CalcCondi.AreaOuterRadius = '; num2str(in_CalcCondi.AreaOuterRadius)];
                    DebugText = [DebugText; 'CalcCondi.MinDivisor = '; num2str(in_CalcCondi.MinDivisor)];
                    DebugText = [DebugText; 'CalcCondi.MaxWidth = '; num2str(in_CalcCondi.MaxWidth)];
                    DebugText = [DebugText; 'TableNumber = '; num2str(in_TableNumber)];
                case 2 % FeedbackPressure
                    % ウエハ情報構造体
                    DebugText = [DebugText; 'WfData.GroupName = '; in_WfData.GroupName];                                            % APCレシピグループ名
                    DebugText = [DebugText; 'WfData.WaferID = '; in_WfData.WaferID];                                                % ウエハID
                    DebugText = [DebugText; 'WfData.PadUsedTime = '; num2str(in_WfData.PadUsedTime)];                               % パッド使用時間
                    % 初期膜厚情報構造体
                    DebugText = [DebugText; 'IniThickData.flgIniThick = '; num2str(in_IniThickData.flgIniThick)];                   % 初期膜厚設定方法(0:引数で設定、1:同一GroupNameの直近ウエハと同じ、2:同一GroupName基準値)
                    DebugText = [DebugText; 'IniThickData.NumIniThickData = '; num2str(in_IniThickData.NumIniThickData)];           % 初期膜厚データの個数
                    DebugText = [DebugText; 'IniThickData.IniThick = '; num2str(in_IniThickData.IniThick)];                         % 膜厚値(flagIniThick=0の場合有効)
                    DebugText = [DebugText; 'IniThickData.Ini_X_Point = '; num2str(in_IniThickData.Ini_X_Point)];                   % 膜厚測定位置X座標[mm](flagIniThick=0の場合有効)
                    DebugText = [DebugText; 'IniThickData.Ini_Y_Point = '; num2str(in_IniThickData.Ini_Y_Point)];                   % 膜厚測定位置Y座標[mm](flagIniThick=0の場合有効)
                    % 制御オプション構造体
                    DebugText = [DebugText; 'ControlOption.TargetType = '; num2str(in_ControlOption.TargetType)];                   % 制御タイプ　(0:残膜プロファイル、1:R.A.プロファイル)　
                    DebugText = [DebugText; 'ControlOption.TargetThick = '; num2str(in_ControlOption.TargetThick)];                 % ターゲット膜厚
                    DebugText = [DebugText; 'ControlOption.TargetThickOffset = '; num2str(in_ControlOption.TargetThickOffset)];     % ターゲットプロファイルオフセット値(フラットの場合は全て0)
                    DebugText = [DebugText; 'ControlOption.SubtractThick = '; num2str(in_ControlOption.SubtractThick)];             % 研磨量調整値(他テーブル工程での研磨量の補正を想定)
                    DebugText = [DebugText; 'ControlOption.FixedParam = '; num2str(in_ControlOption.FixedParam)];                   % ベースレシピの固定項目(0:平均エアバッグ圧力、1:研磨時間)
                    % 制約条件構造体
                    DebugText = [DebugText; 'ConstraintCondi.umax = '; num2str(in_ConstraintCondi.umax)];                           % 圧力上限値[hPa]
                    DebugText = [DebugText; 'ConstraintCondi.umin = '; num2str(in_ConstraintCondi.umin)];                           % 圧力下限値[hPa]
                    DebugText = [DebugText; 'ConstraintCondi.udifftype = '; num2str(in_ConstraintCondi.udifftype)];                 % 隣接エリア圧力差計算タイプ
                    DebugText = [DebugText; 'ConstraintCondi.udiffmax = '; num2str(in_ConstraintCondi.udiffmax)];                   % 隣接エリア圧力差上限[hPa]
                    DebugText = [DebugText; 'ConstraintCondi.udiffmin = '; num2str(in_ConstraintCondi.udiffmin)];                   % 隣接エリア圧力差下限[hPa]
                    % 標準圧力条件構造体
                    DebugText = [DebugText; 'StdPressCondi.StdPressGroupName = '; in_StdPressCondi.StdPressGroupName];              % 標準圧力グループ名
                    DebugText = [DebugText; 'StdPressCondi.StdPressSelection = '; num2str(in_StdPressCondi.StdPressSelection)];     % 標準圧力設定条件(0:標準圧力更新値, 1:直近で使用した値, 2:標準圧力基準値,3:前回使用パッドの同一使用時間の値)
                    DebugText = [DebugText; 'StdPressCondi.StdPressAvg = '; num2str(in_StdPressCondi.StdPressAvg)];                 % 標準圧力計算時使用ウエハ枚数[wfs](StdPressSelection=0の場合のみ有効)
                    DebugText = [DebugText; 'StdPressCondi.flgRRCorrectFactor = '; num2str(in_StdPressCondi.flgRRCorrectFactor)];   % 標準圧力補正係数設定条件(0:自動計算、1:引数設定)
                    DebugText = [DebugText; 'StdPressCondi.RRCorrectFactor = '; num2str(in_StdPressCondi.RRCorrectFactor)];         % 標準圧力補正係数設定値(flgRRCorrectFactor=1の場合のみ有効)
                    % 基準レシピ構造体
                    DebugText = [DebugText; 'BaseRecipe.PoliTime = '; num2str(in_BaseRecipe.PoliTime)];                   % 研磨時間[s]
                    DebugText = [DebugText; 'BaseRecipe.ABP = ';  num2str(in_BaseRecipe.ABP)];    % エアバッグ圧力 
                    DebugText = [DebugText; 'TableNumber = '; num2str(in_TableNumber)];
                case 3 % StoreData
                    DebugText = [DebugText; 'WfData.GroupName = '; in_WfData.GroupName];  
                    DebugText = [DebugText; 'WfData.WaferID = '; in_WfData.WaferID];  
                    DebugText = [DebugText; 'TableNumber = '; num2str(in_TableNumber)];
            end
        end

        
        set(handles.text_param, 'String', DebugText);
        i_file = i_file+1;
        if i_file > NumFileList
            flgRepeat =  get(handles.cb_RepeatCalc, 'Value');
            if flgRepeat == 1
                RepeatFlag(:) = flgRepeat;
                i_file = 1;
            else
                break
            end
        end
        
        set(handles.param_list, 'Value', i_file);
        set(handles.val_WaferCount, 'String', num2str(defaultWaferCount-NumDataFP));
        drawnow
        
        if mode == 2 && rem(NumDataFP, 1000) == 0
            copyfile(WORKFOLDER, [WORKFOLDER '_' num2str(NumDataFP)]);
            save('CalcuTime.mat', 'CalcuTimeFP', 'CalcuTimeSD');
        end
        
        ContinuousFlag = get(handles.cb_ContinuousCalc, 'Value');
        if ContinuousFlag ~= 1 || defaultWaferCount-NumDataFP<=0
            break
        end
        
    end
    CalcuTimeFP = CalcuTimeFP(1:NumDataFP);
    CalcuTimeSD = CalcuTimeSD(1:NumDataSD);
%     save('CalcuTime.mat', 'CalcuTimeFP', 'CalcuTimeSD');
%     save([WORKFOLDER 'LatestFile.mat'], 'filename');
    plot(handles.Graph1, (1:NumDataFP)', CalcuTimeFP, 'o-');
    plot(handles.Graph2, (1:NumDataSD)', CalcuTimeSD, 'o-');
    set(handles.val_WaferCount, 'String', num2str(defaultWaferCount));
    
function SetGraphAxis1(handles)
    XL = xlim(handles.Graph1);
    YL = ylim(handles.Graph1);
           
    XL_min = str2double(get(handles.grp1_x_min, 'String'));
    XL_max = str2double(get(handles.grp1_x_max, 'String'));
    YL_min = str2double(get(handles.grp1_y_min, 'String'));
    YL_max = str2double(get(handles.grp1_y_max, 'String'));
    if isnan(XL_min) ~= 1
        tempXL(1)=XL_min;
    else
        tempXL(1)=XL(1);
    end
    if isnan(XL_max) ~= 1
        tempXL(2)=XL_max;
    else
        tempXL(2)=XL(2);
    end
    if tempXL(1)>=tempXL(2)
        tempXL = XL;
    end
    if isnan(YL_min) ~= 1
        tempYL(1)=YL_min;
    else
        tempYL(1)=YL(1);
    end
    if isnan(YL_max) ~= 1
        tempYL(2)=YL_max;
    else
        tempYL(2)=YL(2);
    end
    if tempYL(1)>=tempYL(2)
        tempYL = YL;
    end
    xlim(handles.Graph1, tempXL);
    ylim(handles.Graph1, tempYL);    
    
function SetGraphAxis2(handles)
    XL = xlim(handles.Graph2);
    YL = ylim(handles.Graph2);
           
    XL_min = str2double(get(handles.grp2_x_min, 'String'));
    XL_max = str2double(get(handles.grp2_x_max, 'String'));
    YL_min = str2double(get(handles.grp2_y_min, 'String'));
    YL_max = str2double(get(handles.grp2_y_max, 'String'));
    if isnan(XL_min) ~= 1
        tempXL(1)=XL_min;
    else
        tempXL(1)=XL(1);
    end
    if isnan(XL_max) ~= 1
        tempXL(2)=XL_max;
    else
        tempXL(2)=XL(2);
    end
    if tempXL(1)>=tempXL(2)
        tempXL = XL;
    end
    if isnan(YL_min) ~= 1
        tempYL(1)=YL_min;
    else
        tempYL(1)=YL(1);
    end
    if isnan(YL_max) ~= 1
        tempYL(2)=YL_max;
    else
        tempYL(2)=YL(2);
    end
    if tempYL(1)>=tempYL(2)
        tempYL = YL;
    end
    xlim(handles.Graph2, tempXL);
    ylim(handles.Graph2, tempYL);
    
function grp1_x_min_Callback(hObject, eventdata, handles)
    SetGraphAxis1(handles);

function grp1_x_max_Callback(hObject, eventdata, handles)
    SetGraphAxis1(handles);

function grp1_y_min_Callback(hObject, eventdata, handles)
    SetGraphAxis1(handles);

function grp1_y_max_Callback(hObject, eventdata, handles)
    SetGraphAxis1(handles);

function grp2_x_min_Callback(hObject, eventdata, handles)
    SetGraphAxis2(handles);

function grp2_x_max_Callback(hObject, eventdata, handles)
    SetGraphAxis2(handles);

function grp2_y_min_Callback(hObject, eventdata, handles)
    SetGraphAxis2(handles);

function grp2_y_max_Callback(hObject, eventdata, handles)
    SetGraphAxis2(handles);    

function ph_StartTimeFP_Callback(hObject, eventdata, handles)
    set(handles.str_StartTimeFP, 'String', datestr(now,'yyyymmddHHMMSS'));

function pb_StartTimeSD_Callback(hObject, eventdata, handles)
    set(handles.str_StartTimeSD, 'String', datestr(now,'yyyymmddHHMMSS'));


function pb_WaferPolish_Add_Callback(hObject, eventdata, handles)
   
    AddWaferCount(handles, 'Initialize');
    AddPadUsedTime(handles, 'Initialize');
    
    AddWaferCount(handles, 'FP');
    AddPadUsedTime(handles, 'FP');
    AddStartTime(handles, 'FP');
    
    AddWaferCount(handles, 'SD');
    AddPadUsedTime(handles, 'SD');
    AddStartTime(handles, 'SD');
    
function ClearWaferCount(handles, func)
    switch func
        case 'Initialize'
            hdl = handles.val_WaferCountInitialize;
        case 'FP'
            hdl = handles.val_WaferCountFP;
        case 'SD'
            hdl = handles.val_WaferCountSD;
    end

    set(hdl, 'String', num2str(0));    
    
function AddWaferCount(handles, func)
    switch func
        case 'Initialize'
            hdl = handles.val_WaferCountInitialize;
        case 'FP'
            hdl = handles.val_WaferCountFP;
        case 'SD'
            hdl = handles.val_WaferCountSD;
    end

    WaferCount = str2double(get(hdl, 'String'));
    set(hdl, 'String', num2str(WaferCount+1));
 
function ClearPadUsedTime(handles, func)
    switch func
        case 'Initialize'
            hdl = handles.val_PadUsedTimeInitialize;
        case 'FP'
            hdl = handles.val_PadUsedTimeFP;
        case 'SD'
            hdl = handles.val_PadUsedTimeSD;
    end

    set(hdl, 'String', num2str(0));       
    
function AddPadUsedTime(handles, func)
    switch func
        case 'Initialize'
            hdl = handles.val_PadUsedTimeInitialize;
        case 'FP'
            hdl = handles.val_PadUsedTimeFP;
        case 'SD'
            hdl = handles.val_PadUsedTimeSD;
    end

    WaferPolish_PadUseTime = str2double(get(handles.val_WaferPolish_PadUseTime, 'String'));
    
    PadUsedTime = str2double(get(hdl, 'String'));
    set(hdl, 'String', num2str(PadUsedTime+WaferPolish_PadUseTime));    
   
function ClearStartTime(handles)
    strDate = datestr(now,'yyyymmddHHMMSS');
    set(handles.str_StartTimeFP, 'String', strDate);
set(handles.str_StartTimeSD, 'String', strDate);  
    
function AddStartTime(handles, func)
    switch func
        case 'FP'
            hdl = handles.str_StartTimeFP;
        case 'SD'
            hdl = handles.str_StartTimeSD;
    end
    
    WaferPolish_Interval = str2double(get(handles.val_WaferPolish_Interval, 'String'));
    strStartTime = get(hdl, 'String');        
    StartTime_Year = str2double(strStartTime(1:4));
    StartTime_Month = str2double(strStartTime(5:6));
    StartTime_Day = str2double(strStartTime(7:8));
    StartTime_Hour = str2double(strStartTime(9:10));
    StartTime_Minute = str2double(strStartTime(11:12));
    StartTime_Second = str2double(strStartTime(13:14));
    
    DateNumber = datenum(StartTime_Year,StartTime_Month,StartTime_Day);
    TimeNumber = StartTime_Hour*60*60 + StartTime_Minute*60 + StartTime_Second;
    TimeNumber = TimeNumber+WaferPolish_Interval;
    
    StartTime_Second = rem(TimeNumber,60);
    TimeNumber = floor(TimeNumber/60);
    StartTime_Min = rem(TimeNumber,60);
    TimeNumber = floor(TimeNumber/60);
    StartTime_Hour = rem(TimeNumber,24);
    DateNumber = DateNumber + floor(TimeNumber/24);
    StartTime = datevec(DateNumber);
    StartTime(4) = StartTime_Hour;
    StartTime(5) = StartTime_Min;
    StartTime(6) = StartTime_Second;
    %tempStartTime + seconds(Interval)
    strStartTime = datestr(StartTime,'yyyymmddHHMMSS');
    set(hdl, 'String', strStartTime);


% --- Executes on button press in cb_RepeatCalc.
function cb_RepeatCalc_Callback(hObject, eventdata, handles)
% hObject    handle to cb_RepeatCalc (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of cb_RepeatCalc



function val_WaferCount_Callback(hObject, eventdata, handles)
% hObject    handle to val_WaferCount (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of val_WaferCount as text
%        str2double(get(hObject,'String')) returns contents of val_WaferCount as a double


% --- Executes during object creation, after setting all properties.
function val_WaferCount_CreateFcn(hObject, eventdata, handles)
% hObject    handle to val_WaferCount (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in cb_SkipInitialize.
function cb_SkipInitialize_Callback(hObject, eventdata, handles)
% hObject    handle to cb_SkipInitialize (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of cb_SkipInitialize


