function varargout = MATtoCSV(varargin)
% MATTOCSV M-file for MATtoCSV.fig
%      MATTOCSV, by itself, creates a new MATTOCSV or raises the existing
%      singleton*.
%
%      H = MATTOCSV returns the handle to a new MATTOCSV or the handle to
%      the existing singleton*.
%
%      MATTOCSV('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MATTOCSV.M with the given input arguments.
%
%      MATTOCSV('Property','Value',...) creates a new MATTOCSV or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before MATtoCSV_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to MATtoCSV_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help MATtoCSV

% Last Modified by GUIDE v2.5 15-Jul-2022 14:15:29

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
    'gui_Singleton',  gui_Singleton, ...
    'gui_OpeningFcn', @MATtoCSV_OpeningFcn, ...
    'gui_OutputFcn',  @MATtoCSV_OutputFcn, ...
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


% --- Executes just before MATtoCSV is made visible.
function MATtoCSV_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to MATtoCSV (see VARARGIN)

% Choose default command line output for MATtoCSV
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

    %global WORKFOLDER

    ClearMemory(); % 保持メモリのクリア
    
    %%% ワークフォルダの設定
    WorkFolder = './';
    fname = '';
    
    [WorkFolder] = GetDefaultParam();
    
    EbaraLogo(handles);
    set(handles.pb_SaveAsMat, 'Enable', 'off');
    set(handles.pb_SaveAsCSV, 'Enable', 'off');
    set(handles.pb_SaveAsCSVAllData, 'Enable', 'off');

    if nargin > 3
        for i_arg=4:2:nargin
            if strcmpi(varargin{i_arg-3}, 'pathname') == 1 % 読み込みデータのパス設定
                WorkFolder = varargin{i_arg-2};
            elseif strcmpi(varargin{i_arg-3}, 'filename') == 1 % 読み込みデータのファイル名設定
                fname = varargin{i_arg-2};
            end
        end
    end
    
    SetWorkFolder(WorkFolder);
    if isempty(WorkFolder) ~= 1 && ~isempty(fname) && exist([WorkFolder fname], 'file') ~= 0
        LoadData(handles, fname); 
    end
    
    cb_EditData_Callback(hObject, eventdata, handles);

% UIWAIT makes MATtoCSV wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = MATtoCSV_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;
% EbaraLogo(handles);

function [WorkFolder] = GetDefaultParam()
    WorkFolder = './';

% --- Executes on button press in button_select_matfile.
function button_select_matfile_Callback(hObject, eventdata, handles)

    dpath = GetWorkFolder(); % ワークフォルダの変更

    [fname, dpath, FilterIndex] = uigetfile('*.mat', 'Load mat file', dpath);

    if FilterIndex == 0 %キャンセルボタン押下時
        return
    end
    SetWorkFolder(dpath);
    LoadData(handles, fname);
    
function LoadData(handles, fname)    
    ClearMemory(); % 保持メモリのクリア
    dpath = GetWorkFolder(); % ワークフォルダの変更

    data = load([dpath,fname]); % MATファイルのデータ読み込み

    ParamName = 'data';
    [ParamList, LevelList] = GetParamList([], ParamName, data, [], 0);
    ParamList{1,1} = 'Select Below Parameter List';
    SetData_memory(data);
    SetParamList_memory(ParamList);
    SetLevelList_memory(LevelList);

    set(handles.edit_select_matfile, 'String', fname);
    set(handles.param_list, 'String', ParamList, 'Value', 1);
    set(handles.pb_SaveAsMat, 'Enable', 'on');
    set(handles.pb_SaveAsCSVAllData, 'Enable', 'on');
    param_list_Callback([], [], handles);

% パラメータリスト選択項目変更時の処理
function param_list_Callback(hObject, eventdata, handles)

    data = GetData_memory();
    if isempty(data)
        return
    end

    LevelList = GetLevelList_memory();
    ParamList = GetParamList_memory();

    NumData = numel(LevelList);
    Select_Num = get(handles.param_list, 'Value');
    Level = LevelList(Select_Num);

    if Select_Num == 1
        set(handles.text_param, 'String', '');
        set(handles.edt_EditData, 'Enable', 'off', 'String', '');
        set(handles.pb_SaveAsCSV, 'Enable', 'off');
        
        return
    elseif Select_Num < NumData && LevelList(Select_Num+1) > Level
        set(handles.text_param, 'String', 'This Parameter is a structure.');
        set(handles.edt_EditData, 'Enable', 'off', 'String', '');
        set(handles.pb_SaveAsCSV, 'Enable', 'off');
        return
    end

    ParamArray = cell(Level, 1);
    tempLevel = Level;
    for i_data = Select_Num:-1:1
        if LevelList(i_data) == tempLevel
            ParamArray{tempLevel} = strtrim(ParamList{i_data});
            if tempLevel == 1
                break
            else
                tempLevel = tempLevel - 1;
            end
        end
    end

    value = data;
    for i_level = 1:Level
        startIndex1 = strfind(ParamArray{i_level}, '(');
        endIndex1 = strfind(ParamArray{i_level}, ')');
        startIndex2 = strfind(ParamArray{i_level}, '{');
        endIndex2 = strfind(ParamArray{i_level}, '}');
        if isempty(startIndex1) ~= 1 && isempty(endIndex1) ~= 1
            tempParam = ParamArray{i_level};
            tempIndex = str2double(tempParam(startIndex1+1:endIndex1-1));
            tempParam = tempParam(1:startIndex1-1);
            value = value.(tempParam);
            value = value(tempIndex);
        elseif isempty(startIndex2) ~= 1 && isempty(endIndex2) ~= 1
            tempParam = ParamArray{i_level};
            tempIndex = str2double(tempParam(startIndex2+1:endIndex2-1));
            tempParam = tempParam(1:startIndex2-1);
            value = value.(tempParam);
            value = value{tempIndex};
        else
            value = value.(ParamArray{i_level});
        end
    end

    if ischar(value) == 1
        set(handles.text_param, 'String', value);
    elseif isnumeric(value) == 1 || islogical(value) == 1
        set(handles.text_param, 'String', num2str(value));
    elseif iscell(value) == 1
        set(handles.text_param, 'String', value);
    end

    set(handles.text_param, 'Value', 1);
    text_param_Callback(hObject, eventdata, handles);
    set(handles.pb_SaveAsCSV, 'Enable', 'on');

    SetValue_memory(value);

% パラメータ値の選択行変更時の処理
function text_param_Callback(hObject, eventdata, handles)

    if get(handles.cb_EditData, 'Value') == get(handles.cb_EditData, 'Max')
        Num_Select = get(handles.text_param, 'Value');
        str_Value = get(handles.text_param, 'String');
        if iscell(str_Value)
            Value = str_Value{Num_Select};
        else
            Value = str_Value(Num_Select, :);
        end
        set(handles.edt_EditData, 'Enable', 'on', 'String', Value);
    end    

% パラメータ変更チェックボックス操作時の処理
function cb_EditData_Callback(hObject, eventdata, handles)

    if get(handles.cb_EditData, 'Value') == get(handles.cb_EditData, 'Max')
        set(handles.edt_EditData, 'Enable', 'on', 'String', '');
        param_list_Callback(hObject, eventdata, handles)
    else
        set(handles.edt_EditData, 'Enable', 'off', 'String', '');
    end

%　パラメータ値編集時の処理
function edt_EditData_Callback(hObject, eventdata, handles)
try
    
    data = GetData_memory();
    if isempty(data)
        return
    end

    LevelList = GetLevelList_memory();
    ParamList = GetParamList_memory();

    NumData = numel(LevelList);

    Select_Num = get(handles.param_list, 'Value');
    Level = LevelList(Select_Num);
    Param = ParamList{Select_Num};

    Select_ParamRow = get(handles.text_param, 'Value');

    ParamArray = cell(Level, 1);
    tempLevel = Level;
    for i_data = Select_Num:-1:1
        if LevelList(i_data) == tempLevel
            ParamArray{tempLevel} = strtrim(ParamList{i_data});
            if tempLevel == 1
                break
            else
                tempLevel = tempLevel - 1;
            end
        end
    end

    for i_level = Level:-1:1
        value = data;
        for i_level2 = 1:i_level
            value = value.(ParamArray{i_level2});
        end

        if i_level == Level
            value(Select_ParamRow, :) = str2num(get(handles.edt_EditData, 'String'));
            eval([strtrim(ParamArray{i_level}) '= value;']);
        else
            eval([strtrim(ParamArray{i_level}) '= value;']);
            eval([strtrim(ParamArray{i_level}) '.' strtrim(ParamArray{i_level+1}) '=' strtrim(ParamArray{i_level+1}) ';']);
        end
    end
    eval(['data.' strtrim(ParamArray{i_level}) '=' strtrim(ParamArray{i_level}) ';']);

    SetData_memory(data);
    param_list_Callback(hObject, eventdata, handles);

catch
    errordlg('Input value is inappropriate.');
    text_param_Callback(hObject, eventdata, handles);
end

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   ファイル出力部
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CSVファイルとして出力
function pb_SaveAsCSV_Callback(hObject, eventdata, handles)

    value = GetValue_memory();
    dpath = GetWorkFolder();
    
    [fname, dpath, FilterIndex] = uiputfile({'*.csv'}, 'Save as CSV', dpath);

    if FilterIndex == 0
        return
    end

%     SetWorkFolder(dpath); % ワークフォルダの変更

%     [fp] = fopen([dpath fname], 'w');
    dlmwrite([dpath fname], value, '-append', 'delimiter', ',');
%     fclose(fp);

% MATファイルとして出力
function pb_SaveAsMat_Callback(hObject, eventdata, handles)

    fname = get(handles.edit_select_matfile, 'String');
    dpath = GetWorkFolder();
    
    [fname, dpath, FilterIndex] = uiputfile({'*.mat'}, 'Save as MAT', [dpath fname]);

    if FilterIndex == 0
        return
    end

    SetWorkFolder(dpath); % ワークフォルダの変更

    data = GetData_memory();
    LevelList = GetLevelList_memory();
    ParamList = GetParamList_memory();

    NumData = numel(LevelList);
    flg1st = 1;
    for i_data = 1:NumData
        if LevelList(i_data) == 1
            eval([strtrim(ParamList{i_data}) '= data.' strtrim(ParamList{i_data}) ';']);
            if flg1st == 1
                save([dpath fname], strtrim(ParamList{i_data}));
            else
                save([dpath fname], '-append', strtrim(ParamList{i_data}));
            end
            flg1st = 0;
        end
    end
    
% --- Executes on button press in pb_SaveAsCSVAllData.
function pb_SaveAsCSVAllData_Callback(hObject, eventdata, handles)
    dpath = GetWorkFolder();
    
    [fname, dpath, FilterIndex] = uiputfile({'*.csv'}, 'Save as CSV', dpath);

    if FilterIndex == 0
        return
    end

    ParamList = get(handles.param_list, 'String');
    NumParamList = numel(ParamList);
    [fp] = fopen([dpath fname], 'w');
    for i_param = 1:NumParamList
        set(handles.param_list, 'Value', i_param);
        drawnow
        param_list_Callback(hObject, eventdata, handles);
        ParamName = ParamList{i_param};
        str_Value = get(handles.text_param, 'String');
        
        fprintf(fp, '%s\r\n', ParamName);
        for i_row = 1:size(str_Value,1)
            fprintf(fp, ',%s\r\n', str_Value(i_row, :));
        end
        fprintf(fp, '\r\n');
    end
    fclose(fp);
    
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   保持メモリへのデータ書き込み/読み出し
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function ClearMemory()
    SetData_memory([]);
    SetParamList_memory([]);
    SetLevelList_memory([]);

function SetData_memory(in_data)
    funcData_memory(1, in_data);

function [out_data] = GetData_memory()
    [out_data] = funcData_memory(2);

function [out_data] = funcData_memory(in_mode, in_data)
    persistent p_data

    out_data = [];

    switch in_mode
        case 1
            p_data = in_data;
        case 2
            out_data = p_data;
    end

function SetLevelList_memory(in_LevelList)
    funcLevelList_memory(1, in_LevelList);

function [out_LevelList] = GetLevelList_memory()
    [out_LevelList] = funcLevelList_memory(2);

function [out_LevelList] = funcLevelList_memory(in_mode, in_LevelList)
    persistent p_LevelList

    out_LevelList = [];

    switch in_mode
        case 1  % SetData
            p_LevelList = in_LevelList;
        case 2  % GetData
            out_LevelList = p_LevelList;
    end

function SetParamList_memory(in_ParamList)
    funcParamList_memory(1, in_ParamList);

function [out_ParamList] = GetParamList_memory()
    [out_ParamList] = funcParamList_memory(2);

function [out_ParamList] = funcParamList_memory(in_mode, in_ParamList)
    persistent p_ParamList

    out_ParamList = [];

    switch in_mode
        case 1
            p_ParamList = in_ParamList;
        case 2
            out_ParamList = p_ParamList;
    end

function SetValue_memory(in_Value)
    funcValue_memory(1, in_Value);

function [out_Value] = GetValue_memory()
    [out_Value] = funcValue_memory(2);

function [out_Value] = funcValue_memory(in_mode, in_Value)
    persistent p_Value

    out_Value = [];

    switch in_mode
        case 1
            p_Value = in_Value;
        case 2
            out_Value = p_Value;
    end

% WorkFolderの保持メモリ管理
function SetWorkFolder(in_WorkFolder)
    funcWorkFolder(1, in_WorkFolder);

function [out_WorkFolder] = GetWorkFolder
    [out_WorkFolder] = funcWorkFolder(2);

function [out_WorkFolder] = funcWorkFolder(in_mode, in_WorkFolder)
    persistent WorkFolderp
    
    out_WorkFolder = '';
    
    switch in_mode
        case 1 % SetWorkFolder
            WorkFolderp = in_WorkFolder;
        case 2 % GetWorkFolder
            out_WorkFolder = WorkFolderp;
    end
    





