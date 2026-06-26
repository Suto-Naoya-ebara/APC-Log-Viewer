function varargout = ArealessAPCLogViewer(varargin)
% AREALESSAPCLOGVIEWER M-file for ArealessAPCLogViewer.fig
%      AREALESSAPCLOGVIEWER, by itself, creates a new AREALESSAPCLOGVIEWER or raises the existing
%      singleton*.
%
%      H = AREALESSAPCLOGVIEWER returns the handle to a new AREALESSAPCLOGVIEWER or the handle to
%      the existing singleton*.
%
%      AREALESSAPCLOGVIEWER('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in AREALESSAPCLOGVIEWER.M with the given input arguments.
%
%      AREALESSAPCLOGVIEWER('Property','Value',...) creates a new AREALESSAPCLOGVIEWER or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before ArealessAPCLogViewer_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to ArealessAPCLogViewer_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help ArealessAPCLogViewer

% Last Modified by GUIDE v2.5 17-Sep-2020 16:34:32

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @ArealessAPCLogViewer_OpeningFcn, ...
                   'gui_OutputFcn',  @ArealessAPCLogViewer_OutputFcn, ...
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

% --- Executes just before ArealessAPCLogViewer is made visible.
function ArealessAPCLogViewer_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to ArealessAPCLogViewer (see VARARGIN)

%AREALESSAPCLOGVIEWER_OPENINGFCN GUI表示直前のアプリケーション初期化処理
%
%   GUIコンポーネントが画面に表示される直前に自動で実行される関数です。
%   環境ごとのパスの解決、INIファイルからの設定読み込み、UI部品の動的配置、
%   および起動時の初回データロードを順次行います。
%
%   Input Arguments:
%     hObject   - 現在のフィギュア（ウィンドウ）のハンドル
%     eventdata - 将来のMATLABバージョン用に予約されたイベントデータ
%     handles   - UI部品のハンドルやユーザーデータを格納した構造体
%     varargin  - 起動時に渡される追加のコマンドライン引数

    % ---------------------------------------------------------
    % 1. グローバル変数とシステム制限の初期化
    % ---------------------------------------------------------

% Choose default command line output for ArealessAPCLogViewer
global MAXBUFSIZE WAFERDATA_FILESIZE

MAXBUFSIZE = 10000;             % メモリに保持するウェハデータの最大数制限
WAFERDATA_FILESIZE = 100;       % ウェハデータファイルの分割・管理サイズ制限

    % ---------------------------------------------------------
    % 2. 設定ファイル (INIファイル) のパス探索
    % ---------------------------------------------------------
[Default, ITM] = GetDefaultParam();

    % 環境の違いを吸収するため、優先順位をつけてINIファイルを探す
    % 第1候補(InifileName1): カレントディレクトリ(実行ファイルのすぐ横)を最優先で確認
    
if exist(Default.InifileName1, 'file')~=0
    InifileName = Default.InifileName1;
    % 第2候補(InifileName2): 本番装置(FREX300X)の所定パス
elseif exist(Default.InifileName2, 'file')~=0
    InifileName = Default.InifileName2;
    % 第3候補(InifileName3): 開発・テスト環境の所定パス
elseif exist(Default.InifileName3, 'file')~=0
    InifileName = Default.InifileName3;
else
    InifileName = '';
end
SetInifileName(InifileName);    % 決定したINIファイルのパスをシステムに登録

    % ---------------------------------------------------------
    % 3. 作業フォルダ (WorkFolder) のパス探索
    % ---------------------------------------------------------
    % ログデータが格納されているディレクトリも同様に優先順位をつけて探す
if exist(Default.WorkFolder1, 'dir')~=0
    Default.WorkFolder = Default.WorkFolder1;
elseif exist(Default.WorkFolder2, 'dir')~=0
    Default.WorkFolder = Default.WorkFolder2;
elseif exist(Default.WorkFolder3, 'dir')~=0
    Default.WorkFolder = Default.WorkFolder3;
else
    Default.WorkFolder = '';
end

    % ---------------------------------------------------------
    % 4. パラメータの読み込みとシステムへの適用
    % ---------------------------------------------------------
    % 見つけたINIファイルから設定値を読み込み、DefaultとITM構造体を上書きする
[Default, ITM] = LoadIniSet(Default, ITM);

SetAirbagNum(Default.NumABP,Default.NumGRP,Default.NumLRP);
SetThickUnit(ITM.ThickUnit);

    % ---------------------------------------------------------
    % 5. 画面(UI)の初期化と動的構築
    % ---------------------------------------------------------
set(0, 'language', 'en');                       % UI言語を英語に固定
handles = CreateWindow(hObject, handles);       % パネルやボタン等のUI部品を動的に作成・配置

    % 決定した作業フォルダを画面上部のテキストボックスに表示する
set(handles.edt_WorkFolder,'string', Default.WorkFolder);
    % サブフォルダ（DataFolder）の指定があればシステムにセットする
if ~strcmp(strtrim(Default.DataFolder), '')
    SetDataFolder(strtrim(Default.DataFolder));
end

    % ---------------------------------------------------------
    % 6. ウィンドウ装飾と変数の初期化
    % ---------------------------------------------------------
EbaraLogo(handles,'margin', [15, 35]);  % 会社ロゴを指定のマージンで描画

    % グラフ描画用のラインハンドルを空で初期化
handles.hLine1 = [];
handles.hLine2 = [];
handles.output = hObject;

 % ウィンドウのタイトルバーを設定
set(hObject, 'Name', 'AirbagPressureAPCLogViewer');

    % ---------------------------------------------------------
    % 7. 初回表示の自動セットアップ
    % ---------------------------------------------------------
    % 起動時に最初に表示する画面を「トレンドデータパネル」に設定
% StatusComment('Ready')
SetPanelStatus('TrendData');

    % プログラムから「Update」ボタンの処理を直接呼び出し、
    % 起動と同時に自動でログデータを読み込んでグラフを描画させる
pb_UpdateGroupInfo_Callback(hObject, eventdata);

    % ---------------------------------------------------------
    % 8. ハンドル構造体の保存
    % ---------------------------------------------------------
    % CreateWindow等で追加されたUI部品の情報をシステムに保存し、
    % 他のコールバック関数からアクセスできるようにする
% Update handles structure
guidata(hObject, handles);

% UIWAIT makes ArealessAPCLogViewer wait for user response (see UIRESUME)
% uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = ArealessAPCLogViewer_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure

varargout{1} = handles.output;

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%     パラメータ初期化
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% パラメータDefault値の設定
function [Default, ITM] = GetDefaultParam()
%GETDEFAULTPARAM システムパラメータおよびパスのデフォルト値を設定・取得する
%
%   [Default, ITM] = GetDefaultParam()
%
%   ArealessAPCLogViewerの起動時に呼び出され、設定ファイル(INIファイル)の
%   保存先や作業フォルダのパス候補、各種設定の初期値を定義します。
%   実行環境の違い（FREX300X装置環境やローカル開発環境など）を吸収するため、
%   複数のパス候補を構造体として返します。
%
%   Output Arguments:
%     Default - システムのパス候補や基本設定を格納した構造体
%       .InifileName1~3 : INIファイル（AirbagPressureAPCLogViewer.ini）の検索パス候補
%       .WorkFolder1~3  : ログデータが保存されている作業フォルダの検索パス候補
%       .DataFolder     : データのサブフォルダ名 (例: 'Data')
%       .TableNo        : 起動時に選択されるデフォルトのテーブル番号 (例: 1)
%
%     ITM - 膜厚モニタ（ITM）などに関する初期状態を格納するための構造体
%           ※後続のLoadIniSet関数で値が上書き・設定されます。

    % ---------------------------------------------------------
    % 1. 戻り値の構造体の初期化
    % ---------------------------------------------------------
    Default = [];
    ITM = [];
    
    Default_NumABP = 10;
    Default_NumGRP = 1;
    Default_NumLRP = 2;
    % ---------------------------------------------------------
    % 2. INIファイル (AirbagPressureAPCLogViewer.ini) のパス候補設定
    % ---------------------------------------------------------
    % 起動時に読み込む設定ファイルの場所を優先順位をつけて定義します。
    % (InifileName1 はコード外で定義されているか、必要に応じて追加してください)
    % Default_InifileName2 = 'C:\FREX300X\LogProcessServer\MatlabWork\AirbagPressureAPCLogViewer.ini';
    Default_InifileName1 = '.\AirbagPressureAPCLogViewer.ini';
    Default_InifileName2 = 'C:\FREX300X\LogProcessServer\AirbagPressureAPCLogViewer.ini';
    Default_InifileName3 = 'C:\EBARA\APC\MATLAB\AirbagPressureAPCLogViewer.ini';
    
    
    % ---------------------------------------------------------
    % 3. 作業フォルダ (WorkFolder) のパス候補設定
    % ---------------------------------------------------------
    % APCのログデータが保存されているルートディレクトリの候補を定義します。
    Default_WorkFolder1 = 'C:\FREX300X\LogProcessServer\MatlabWork\';
    Default_WorkFolder2 = 'C:\FREX300X\LogProcessServer\MatlabWork\';
    Default_WorkFolder3 = 'C:\EBARA\APC\MATLAB\MATLABWORK\';
    % ---------------------------------------------------------
    % 4. その他のデフォルトパラメータ設定
    % ---------------------------------------------------------
    Default_DataFolder = 'Data\';
    Default_TableNo = 1;
   
    ITM_ThickUnit = 0; % 0:A, 1:nm, 2:um
    
    Default.NumABP = Default_NumABP;
    Default.NumGRP = Default_NumGRP;
    Default.NumLRP = Default_NumLRP;
    
    Default.InifileName1 =  Default_InifileName1;
    Default.InifileName2 =  Default_InifileName2;
    Default.InifileName3 =  Default_InifileName3;
    Default.WorkFolder1 = Default_WorkFolder1;
    Default.WorkFolder2 = Default_WorkFolder2;
    Default.WorkFolder3 = Default_WorkFolder3;
    Default.DataFolder = Default_DataFolder;
    Default.TableNo = Default_TableNo;
    ITM.ThickUnit = ITM_ThickUnit;

% パラメータ値をIniファイルから取得
function [Default, ITM] = LoadIniSet(Default, ITM)

    FileName = GetInifileName();
% Default  
    % NumABP
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'NumABP', FileName, 'number');
    if Err == 0
        Default.NumABP = ReturnedData;
    end
    
    % NumGRP
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'NumGRP', FileName, 'number');
    if Err == 0
       Default.NumGRP = ReturnedData;
    end
    
    % NumLRP 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'NumLRP', FileName, 'number');
    if Err == 0 
        Default.NumLRP = ReturnedData;
    end
    
    % WorkFolder 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'WorkFolder', FileName, 'string');
    if Err == 0 
        Default.WorkFolder  = char(ReturnedData);
    end
    
    % DataFolder 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'DataFolder', FileName, 'string');
    if Err == 0 
        Default.DataFolder  = char(ReturnedData);
    end
   
    % TableNo
    [ Err, ReturnedData, nSize ] = ReadInifile( 'Default', 'TableNo', FileName, 'number');
    if Err == 0 
        Default.TableNo = ReturnedData;
    end

% ITM Setting    
    % ThickUnit
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ITM', 'ThickUnit', FileName, 'number');
    if Err == 0 
        ITM.ThickUnit = ReturnedData;
    end

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%     画面作成
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [handles] = CreateWindow(hObject, handles)
%CREATEWINDOW アプリケーションのメインGUIを動的に構築する
%
%   [handles] = CreateWindow(hObject, handles)
%
%   .figファイル（GUIDEレイアウト）に依存せず、プログラム実行時に
%   メインウィンドウのサイズを定義し、画面を構成する3つの主要ブロック
%   （メニューバー、フォルダ設定部、メインパネル）を生成する関数を
%   順番に呼び出して画面全体を構築します。
%
%   Input Arguments:
%     hObject - 現在のフィギュア（メインウィンドウ）のハンドル
%     handles - UI部品の情報を格納するハンドル構造体
%
%   Output Arguments:
%     handles - 構築後に（必要に応じて）更新されたハンドル構造体

    % ---------------------------------------------------------
    % 1. メイン画面のサイズと位置の設定
    % ---------------------------------------------------------
    % 現在アクティブなフィギュア（ウィンドウ）のハンドルを取得します。
    hParent = gcf;
    
    % ウィンドウの描画位置とサイズを [left, bottom, width, height] で直接指定します。
    %Feature:Show_UserLevel
    set(hParent, 'Position', [0, 50, 191, 57]);
    
    % ---------------------------------------------------------
    % 2. 各UIブロックの動的生成（サブ関数の呼び出し）
    % ---------------------------------------------------------
    % ① 画面上部のメニューバー（User Level, Graph Settings等）を作成します。
    CreateSettingMenu(hParent);
    
    % ② フォルダ設定部（APC Log InformationパネルとWorkFolder入力欄）を作成します。
    %Feature:Show_UserLevel
    CreateFileNameWindow(hParent);
    
    % ③ 画面下部の機能別メインパネル（TrendData, WaferData, GroupInfo）を作成します。
    CreateArealessAPCLogWindow(hParent);

    CreateControl('pushbutton', hParent, [85, 52, 14, 2.5], 'pb_TrendData','Trend Data',12, {@SetPanelStatus_Callback, 'TrendData'});
    CreateControl('pushbutton', hParent, [100, 52, 14, 2.5], 'pb_PolishData','Wafer Data',12, {@SetPanelStatus_Callback, 'WaferData'});
    CreateControl('pushbutton', hParent, [115, 52, 14, 2.5], 'pb_GroupInfo','Group Info',12, {@SetPanelStatus_Callback, 'GroupInfo'});
    
    CreateControl('text', hParent, [130, 54, 12, 1.1], 'txt_Table','Table:');
    h = CreateControl('edit', hParent, [142, 54, 4, 1.3], 'edit_Table');
    set(h, 'Enable', 'inactive');
    CreateControl('text', hParent, [130, 52.5, 12, 1.1], 'txt_GroupName','Group name:');
    h = CreateControl('edit', hParent, [142, 52.5, 48, 1.3], 'edit_GroupName');
    set(h, 'Enable', 'on', 'Callback',{@lb_GroupNameList_Callback} );
    CreateControl('text', hParent, [130, 51, 12, 1.1], 'txt_WaferID','Wafer ID:');
    h = CreateControl('edit', hParent, [142, 51, 12, 1.3], 'edit_WaferID');
    set(h, 'Enable', 'inactive');
        
    % Statusコメント表示
    hdl=CreateControl('text', hParent, [0, 0, 150, 1.6], 'edt_Comment', '');
    set(hdl, 'Enable', 'inactive');

    % EbaraLogo表示
    axes('Parent', hParent, 'Units', 'pixel', ...
         'Position', [20, 20, 20, 30], ...
         'Tag', 'EbaraLogo');

    handles = guihandles;
    guidata(hObject, handles);

%Feature:Show_UserLevel
function CreateSettingMenu(in_hParent)
%CREATESETTINGMENU Create Settings menu with submenus
%
% Usage:
%   CreateSettingMenu(hFigure)
%
% Menu Structure:
%   Settings
%   ├── User Level
%   └── Graph Settings (hidden when UserLevel = 'User')
%       ├── Wafer Mask
%       │   ├── Display Invalid Wafer  [checkbox]
%       │   └── Display Error Wafer    [checkbox]
%       └── Trend X axis Options
%           ├── NumWafer             [radio - default]
%           ├── ModelCount           [radio]
%           └── WaferCount           [radio]
%
% TrendXAxisOption: 1=NumWafer, 2=ModelCount, 3=WaferCount (default=1)
% DisplayOption: 0=None, 1=InvalidWafer, 2=ErrorWafer, 3=Both (default=0)

    % IMPORTANT: In R2007b, don't use 'handles' from guidata before they are created.
    % Create the top-level menu directly.
    hSettings = uimenu('Parent', in_hParent, 'Label', 'Settings');

    % Create 'User Level' submenu
    uimenu('Parent', hSettings, ...
           'Label', 'User Level', ...
           'Tag', 'menu_UserLevel', ...
           'Callback', @menu_UserLevel_Callback);

    % Create 'Graph Settings' submenu
    % R2007b FIX: Set 'Visible' property during creation to avoid Root error
    hGraphSettings = uimenu('Parent', hSettings, ...
                           'Label', 'Graph Settings', ...
                           'Tag', 'menu_GraphSettings', ...
                           'Visible', 'off'); 

    % --- Wafer Mask Section ---
    hWaferMask = uimenu('Parent', hGraphSettings, ...
                        'Label', 'Wafer Mask', ...
                        'Separator', 'on', ...
                        'Tag', 'menu_WaferMask');

    uimenu('Parent', hWaferMask, ...
           'Label', 'Display Invalid Wafer', ...
           'Tag', 'menu_DisplayInvalidWafer', ...
           'Checked', 'off', ...
           'Callback', {@menu_DisplayOption_Callback, 1});

    uimenu('Parent', hWaferMask, ...
           'Label', 'Display Error Wafer', ...
           'Tag', 'menu_DisplayErrorWafer', ...
           'Checked', 'off', ...
           'Callback', {@menu_DisplayOption_Callback, 2});

    % --- Trend X axis Section ---
    hTrendX = uimenu('Parent', hGraphSettings, ...
                     'Label', 'Trend X axis Options', ...
                     'Separator', 'on', ...
                     'Tag', 'menu_TrendXAxis');

    uimenu('Parent', hTrendX, 'Label', 'NumWafer', 'Tag', 'menu_NumWafer', 'Checked', 'on', 'Callback', {@menu_TrendXAxisOption_Callback, 1});
    uimenu('Parent', hTrendX, 'Label', 'ModelCount', 'Tag', 'menu_ModelCount', 'Callback', {@menu_TrendXAxisOption_Callback, 2});
    uimenu('Parent', hTrendX, 'Label', 'WaferCount', 'Tag', 'menu_WaferCount', 'Callback',{@menu_TrendXAxisOption_Callback, 3});
    uimenu('Parent', hTrendX, 'Label', 'WaferID', 'Tag', 'menu_WaferID', 'Callback',{@menu_TrendXAxisOption_Callback, 4});

    % Re-sync all handles into the figure's guidata
    new_handles = guihandles(in_hParent);
    guidata(in_hParent, new_handles);

function CreateFileNameWindow(in_hParent)
%CREATEFILENAMEWINDOW フォルダ設定部（APC Log Information）のUIを動的に構築する
%
%   CreateFileNameWindow(in_hParent)
%
%   画面上部に配置される作業フォルダ管理用のパネル、テキストボックス、
%   および変更ボタンをプログラム実行時に動的に作成・配置します。
%   .figファイルを使用せず、CreateControl関数を介して座標とサイズを
%   直接指定しているのが特徴です。
%
%   Input Arguments:
%     in_hParent - 部品を配置する親ウィンドウ（フィギュア）のハンドル

    % ---------------------------------------------------------
    % 1. ベースとなるパネル（枠）の作成
    % ---------------------------------------------------------
    % 親ウィンドウ上に「APC Log Information」というタイトルのパネルを配置します。
    % 返り値のハンドル(hParent5)を保持し、以降の部品はこのパネルの中に配置します。
    hParent5 = CreateControl('uipanel', in_hParent, [1, 52, 83, 4], 'pnl_FileName', 'APC Log Information', 10);
    
    % ---------------------------------------------------------
    % 2. テキストラベルの作成
    % ---------------------------------------------------------
    % 入力欄の説明として「WorkFolder」という文字ラベルを配置します。
    CreateControl('text', hParent5, [1, 0.5, 11, 1.3], 'txt_WorkFolder', 'WorkFolder');
    
    % ---------------------------------------------------------
    % 3. テキストボックス（パス表示欄）の作成と入力制限
    % ---------------------------------------------------------
    % 作業フォルダのパスを表示するエディットボックスを作成します。
    % 初期値としてカレントディレクトリ内の '.\APCWork' をセットします。
    h=CreateControl('edit', hParent5, [13, 0.5, 64, 1.6], 'edt_WorkFolder', '.\APCWork\');
    set(h, 'Enable', 'inactive');
    
    % ---------------------------------------------------------
    % 4. フォルダ変更ボタン（...）の作成と処理の紐付け
    % ---------------------------------------------------------
    % テキストボックスの右隣に、作業フォルダを変更するためのボタンを配置します。
    % 第7引数に {@pb_ChangeWorkFolder_Callback} を渡すことで、
    % ボタンがクリックされた時に実行される処理（コールバック）をプログラム上で紐付けています。
    CreateControl('pushbutton', hParent5, [77, 0.5, 4, 1.6], 'pb_ChangeWorkFolder', '...', [], {@pb_ChangeWorkFolder_Callback});

function CreateArealessAPCLogWindow(in_hParent)
    [NumABP, NumGRP, NumLRP] = GetAirbagNum();

    hParent = CreateControl('uipanel', in_hParent, [1, 2, 189, 49], 'pnl_ArealessAPCRecipe', 'Arealess APC Log Data', 10);
    menu_TableNo = {'A', 'B', 'C', 'D'};
    CreateControl('popupmenu', hParent, [1, 45, 20, 1.6], 'pum_TableNo', menu_TableNo,10, {@pum_TableNo_Callback});
    CreateControl('pushbutton', hParent, [21, 45, 10, 1.6], 'pb_UpdateGroupInfo','Update',10, {@pb_UpdateGroupInfo_Callback});
    
    h = CreateControl('text', hParent, [1, 42.5, 18, 1.3], 'txt_GroupNameList','Group Name List:');
    set(h, 'HorizontalAlignment', 'left'); 
    h = CreateControl('listbox', hParent, [1, 24, 30, 18.5], 'lb_GroupNameList','');
    set(h, 'Callback', {@lb_GroupNameList_Callback});
    h = CreateControl('text', hParent, [1, 21.1, 18, 1.3], 'txt_OldDataFolder','Wafer ID List:');
    set(h, 'HorizontalAlignment', 'left'); 
    CreateControl('popupmenu', hParent, [1, 19.5, 30, 1.6], 'pum_OldDataFolder',{'Current'}, [], {@pum_OldDataFolder_Callback});
    h = CreateControl('listbox', hParent, [1, 1, 30, 18.5], 'lb_WaferList','');
    set(h, 'Max', 2, 'Callback', {@lb_WaferList_Callback});  
    
    %%% Trend Data Panel
    hParent1_Data = CreateControl('uipanel', hParent, [33, 0.5, 125, 47], 'pnl_TrendData_Data', 'Data', 10);
    menu_TrendItem={'Process Time', 'Airbag Pressure', ...
        'Initial/Mean', 'Initial/Range', 'Initial/Sigma', ...
        'Remain/Mean', 'Remain/Range', 'Remain/Sigma', ...
        'Removal/Mean', 'Removal/Range', 'Removal/Sigma'};    
    h1 = CreateControl('popupmenu', hParent1_Data, [1, 31, 20, 1.6], 'pum_TrendData1',menu_TrendItem, [], {@pum_TrendData_Callback, 1});
    set(h1, 'Value', 1);
    axes('Parent', hParent1_Data, 'Units', 'Characters', ...
          'Position', [10 20 79 10],...
          'Tag', 'grp_TrendData1');
    h1 = CreateControl('popupmenu', hParent1_Data, [1, 16, 20, 1.6], 'pum_TrendData2',menu_TrendItem, [], {@pum_TrendData_Callback, 2});
    set(h1, 'Value', 2);
    axes('Parent', hParent1_Data, 'Units', 'Characters', ...
          'Position', [10 5 79 10],...
          'Tag', 'grp_TrendData2');    
    hParent1_Operate = CreateControl('uipanel', hParent, [160, 21, 27, 26.5], 'pnl_TrendData_Operate', 'Operation', 10);  
    CreateControl('pushbutton', hParent1_Operate, [1, 21.5, 24, 2.6], 'pb_ExportTrendData','CSV Output',10, {@pb_ExportTrendData_Callback});
    CreateControl('pushbutton', hParent1_Operate, [1, 15.5, 24, 2.6], 'pb_InvalidateTrendData','Invalidate Wafer Data',10, {@pb_InvalidateData_Callback});
    
    %%% Wafer Data Panel
    hParent2 = CreateControl('uipanel', hParent, [33, 0.5, 125, 47], 'pnl_WaferData_Data', 'Data', 10);
    menu_ProfileItem={'Remain Profile', 'Removal Profile'};
    
    h2 = CreateControl('popupmenu', hParent2, [1, 31, 20, 1.6], 'pum_ProfileItem',menu_ProfileItem, [], {@pum_ProfileItem_Callback});
    set(h2, 'Value', 1);
    axes('Parent', hParent2, 'Units', 'Characters', ...
          'Position', [10 4 79 26],...
          'Tag', 'grp_Profile');
    hParent2_Operate = CreateControl('uipanel', hParent, [160, 21, 27, 26.5], 'pnl_WaferData_Operate', 'Operation', 10);  
    CreateControl('pushbutton', hParent2_Operate, [1, 21.5, 24, 2.6], 'pb_SetAsBaseModel','Set As Base Model',10, {@pb_SetAsBaseModel_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 18.5, 24, 2.6], 'pb_SetAsRefModel','Set As Ref Model',10, {@pb_SetAsRefModel_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 15.5, 24, 2.6], 'pb_AddToPadLifeModel','Add to Pad Life Model',10, {@pb_AddToPadLifeModel_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 12.5, 24, 2.6], 'pb_SetAsBaseIniProfile','Set As Base Pre-Profile',10, {@pb_SetAsBaseIniProfile_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 9.5, 24, 2.6], 'pb_SendToDoeAnalyzer','Send To DOE Analyzer',10, {@pb_SendToDoeAnalyzer_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 6.5, 24, 2.6], 'pb_ShowReferencedWafer','Show Referenced Wafers',10, {@pb_ShowReferencedWafer_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 3.5, 24, 2.6], 'pb_ExportWaferData','CSV Output',10, {@pb_ExportWaferData_Callback});
    CreateControl('pushbutton', hParent2_Operate, [1, 0.5, 24, 2.6], 'pb_InvalidateWaferData','Invalidate Wafer Data',10, {@pb_InvalidateData_Callback});
    
    %%% Group Info Panel
    hParent4 = CreateControl('uipanel', hParent, [33, 0.5, 125, 47], 'pnl_GroupInfo', 'Data', 10);
    
    % Latest Pre-Profile
    h4 = CreateControl('uipanel', hParent4, [1, 38, 60, 7], 'pnl_GroupInfo', 'Latest Pre-Profile', 9);
    CreateControl('text', h4, [0, 3.5, 10, 1.3], 'txt_LatestPreThick_WaferID','Wafer ID:');
    h4_1 = CreateControl('edit', h4, [10, 3.5, 15, 1.6], 'val_LatestPreThick_WaferID','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 3.5, 13, 1.3], 'txt_LatestPreThick_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 3.5, 20, 1.6], 'val_LatestPreThick_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('pushbutton', h4, [44, 0.5, 14, 1.6], 'pb_DeleteLatestPreThick','Delete',10, {@pb_DeleteIniThickModel_Callback, 'LatestPreThick'});
    
    % Latest Model
    h4 = CreateControl('uipanel', hParent4, [1, 31, 60, 7], 'pnl_GroupInfo_LatestModel', 'Latest Model', 9);
    CreateControl('text', h4, [0, 3.5, 10, 1.3], 'txt_LatestModel_WaferID','Wafer ID:');
    h4_1 = CreateControl('edit', h4, [10, 3.5, 15, 1.6], 'val_LatestModel_WaferID','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 3.5, 13, 1.3], 'txt_LatestModel_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 3.5, 20, 1.6], 'val_LatestModel_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [1, 0.5, 14, 1.3], 'txt_LatestModel_ArealessModel','Arealess Model:');
    h4_1 = CreateControl('edit', h4, [16, 0.5, 16, 1.6], 'val_LatestModel_ArealessModel','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('pushbutton', h4, [44, 0.5, 14, 1.6], 'pb_DeleteLatestModel','Delete',10, {@pb_DeleteIniThickModel_Callback, 'LatestStdPressure'});

    % Latest Recipe
    h4 = CreateControl('uipanel', hParent4, [1, 24, 60, 7], 'pnl_GroupInfo_LatestRecipe', 'Latest Recipe', 9);
    CreateControl('text', h4, [0, 3.5, 10, 1.3], 'txt_LatestRecipe_WaferID','Wafer ID:');
    h4_1 = CreateControl('edit', h4, [10, 3.5, 15, 1.6], 'val_LatestRecipe_WaferID','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 3.5, 13, 1.3], 'txt_LatestRecipe_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 3.5, 20, 1.6], 'val_LatestRecipe_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('pushbutton', h4, [44, 0.5, 14, 1.6], 'pb_DeleteLatestRecipe','Delete',10, {@pb_DeleteIniThickModel_Callback, 'LatestRecipe'});
    
    % Base Pre-Profile
    h4 = CreateControl('uipanel', hParent4, [63, 38, 60, 7], 'pnl_GroupInfo', 'Base Pre-Profile', 9);
    CreateControl('text', h4, [0, 3.5, 10, 1.3], 'txt_BasePreThick_WaferID','Wafer ID:');
    h4_1 = CreateControl('edit', h4, [10, 3.5, 15, 1.6], 'val_BasePreThick_WaferID','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 3.5, 13, 1.3], 'txt_BasePreThick_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 3.5, 20, 1.6], 'val_BasePreThick_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('pushbutton', h4, [44, 0.5, 14, 1.6], 'pb_DeleteBasePreThick','Delete',10, {@pb_DeleteIniThickModel_Callback, 'BasePreThick'});
    
    % Base Model
    h4 = CreateControl('uipanel', hParent4, [63, 31, 60, 7], 'pnl_GroupInfo', 'Base Model', 9);
    CreateControl('text', h4, [0, 3.5, 10, 1.3], 'txt_BaseModel_WaferID','Wafer ID:');
    h4_1 = CreateControl('edit', h4, [10, 3.5, 15, 1.6], 'val_BaseModel_WaferID','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 3.5, 13, 1.3], 'txt_BaseModel_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 3.5, 20, 1.6], 'val_BaseModel_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [1, 0.5, 14, 1.3], 'txt_BaseModel_ArealessModel','Arealess Model:');
    h4_1 = CreateControl('edit', h4, [16, 0.5, 16, 1.6], 'val_BaseModel_ArealessModel','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('pushbutton', h4, [44, 0.5, 14, 1.6], 'pb_DeleteBaseModel','Delete',10, {@pb_DeleteIniThickModel_Callback, 'BaseStdPressure'});
    
    % Referencef Model
    h4 = CreateControl('uipanel', hParent4, [1, 0.5, 60, 13.5], 'pnl_GroupInfo_RefModel', 'Reference Model', 9);
    
    CreateControl('text', h4, [9, 10.5, 11, 1.1], 'txt_RefModel_WaferID','Wafer ID');
    CreateControl('text', h4, [20.5, 10.5, 15, 1.1], 'txt_RefModel_ArealessModel','Arealess Model');
    CreateControl('text', h4, [36, 10.5, 19, 1.1], 'txt_RefModel_UpdateDate','Update date');

    CreateControl('text', h4, [0, 8.5, 9, 1.3], 'txt_RefModel1','Model 1:');
    h4_1 = CreateControl('edit', h4, [9, 8.5, 11, 1.6], 'val_RefModel1_WaferID','');
    h4_2 = CreateControl('edit', h4, [20.5, 8.5, 15, 1.6], 'val_RefModel1_ArealessModel','');
    h4_3 = CreateControl('edit', h4, [36, 8.5, 19, 1.6], 'val_RefModel1_UpdateDate','');
    CreateControl('pushbutton', h4, [55.5, 8.5, 3, 1.6], 'pb_RefModel1','...',10, {@pb_DeleteIniThickModel_Callback, 'RefStdPressure1'});
    set(h4_1, 'Enable', 'inactive');
    set(h4_2, 'Enable', 'inactive');
    set(h4_3, 'Enable', 'inactive');
    
    CreateControl('text', h4, [0, 6.5, 9, 1.3], 'txt_RefModel2','Model 2:');
    h4_1 = CreateControl('edit', h4, [9, 6.5, 11, 1.6], 'val_RefModel2_WaferID','');
    h4_2 = CreateControl('edit', h4, [20.5, 6.5, 15, 1.6], 'val_RefModel2_ArealessModel','');
    h4_3 = CreateControl('edit', h4, [36, 6.5, 19, 1.6], 'val_RefModel2_UpdateDate','');
    CreateControl('pushbutton', h4, [55.5, 6.5, 3, 1.6], 'pb_RefModel2','...',10, {@pb_DeleteIniThickModel_Callback, 'RefStdPressure2'});
    set(h4_1, 'Enable', 'inactive');
    set(h4_2, 'Enable', 'inactive');
    set(h4_3, 'Enable', 'inactive');
    
    CreateControl('text', h4, [0, 4.5, 9, 1.3], 'txt_RefModel3','Model 3:');
    h4_1 = CreateControl('edit', h4, [9, 4.5, 11, 1.6], 'val_RefModel3_WaferID','');
    h4_2 = CreateControl('edit', h4, [20.5, 4.5, 15, 1.6], 'val_RefModel3_ArealessModel','');
    h4_3 = CreateControl('edit', h4, [36, 4.5, 19, 1.6], 'val_RefModel3_UpdateDate','');
    CreateControl('pushbutton', h4, [55.5, 4.5, 3, 1.6], 'pb_RefModel3','...',10, {@pb_DeleteIniThickModel_Callback, 'RefStdPressure3'});
    set(h4_1, 'Enable', 'inactive');
    set(h4_2, 'Enable', 'inactive');
    set(h4_3, 'Enable', 'inactive');
    
    CreateControl('text', h4, [0, 2.5, 9, 1.3], 'txt_RefModel4','Model 4:');
    h4_1 = CreateControl('edit', h4, [9, 2.5, 11, 1.6], 'val_RefModel4_WaferID','');
    h4_2 = CreateControl('edit', h4, [20.5, 2.5, 15, 1.6], 'val_RefModel4_ArealessModel','');
    h4_3 = CreateControl('edit', h4, [36, 2.5, 19, 1.6], 'val_RefModel4_UpdateDate','');
    CreateControl('pushbutton', h4, [55.5, 2.5, 3, 1.6], 'pb_RefModel4','...',10, {@pb_DeleteIniThickModel_Callback, 'RefStdPressure4'});
    set(h4_1, 'Enable', 'inactive');
    set(h4_2, 'Enable', 'inactive');
    set(h4_3, 'Enable', 'inactive');
    
    CreateControl('text', h4, [0, 0.5, 9, 1.3], 'txt_RefModel5','Model 5:');
    h4_1 = CreateControl('edit', h4, [9, 0.5, 11, 1.6], 'val_RefModel5_WaferID','');
    h4_2 = CreateControl('edit', h4, [20.5, 0.5, 15, 1.6], 'val_RefModel5_ArealessModel','');
    h4_3 = CreateControl('edit', h4, [36, 0.5, 19, 1.6], 'val_RefModel5_UpdateDate','');
    CreateControl('pushbutton', h4, [55.5, 0.5, 3, 1.6], 'pb_RefModel5','...',10, {@pb_DeleteIniThickModel_Callback, 'RefStdPressure5'});
    set(h4_1, 'Enable', 'inactive');
    set(h4_2, 'Enable', 'inactive');
    set(h4_3, 'Enable', 'inactive');
   
    % Pad Life Model
    h4 = CreateControl('uipanel', hParent4, [63, 14, 60, 10], 'pnl_GroupInfo_PadLifeModel', 'Pad Life Model', 9);

    CreateControl('text', h4, [0, 6.5, 10, 1.3], 'txt_PadLifeModel_Status','Status:');
    h4_1 = CreateControl('edit', h4, [10, 6.5, 14, 1.6], 'edit_PadLifeModel_Status');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 6.5, 13, 1.3], 'txt_PadLifeModel_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 6.5, 20, 1.6], 'val_PadLifeModel_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [0, 4.5, 10, 1.3], 'txt_PadLifeModel_FileName','File Name:');
    h4_1 = CreateControl('edit', h4, [10, 4.5, 48, 1.6], 'edit_PadLifeModel_FileName');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [0, 2.5, 10, 1.3], 'txt_PadLifeModel_Count','Count:');
    h4_1 = CreateControl('edit', h4, [10, 2.5, 14, 1.6], 'edit_PadLifeModel_Count');
    set(h4_1, 'Enable', 'inactive');
    h4_1 = CreateControl('text', h4, [24, 2.5, 10, 1.3], 'txt_PadLifeModel_Duplicate_Exist','Duplicate!');
    set(h4_1, 'ForegroundColor','red');
    h4_1 = CreateControl('text', h4, [35, 2.5, 10, 1.3], 'txt_PadLifeModel_NaN_Exist','NaN Exist!');
    set(h4_1, 'ForegroundColor','red');
    CreateControl('pushbutton', h4, [46, 2.5, 6, 1.6], 'pb_FixPadLifeModel','Fix',10, {@pb_FixPadLifeModel_Callback});
    
    CreateControl('pushbutton', h4, [1, 0.5, 14, 1.6], 'pb_LoadPadLifeModel','Load',10, {@pb_LoadPadLifeModel_Callback});
    CreateControl('pushbutton', h4, [15.5, 0.5, 14, 1.6], 'pb_EditPadLifeModel','Edit',10, {@pb_EditPadLifeModel_Callback});
    CreateControl('pushbutton', h4, [30, 0.5, 14, 1.6], 'pb_ExportPadLifeModel','Export',10, {@pb_ExportPadLifeModel_Callback});
    CreateControl('pushbutton', h4, [44.4, 0.5, 14, 1.6], 'pb_DeletePadLifeModel','Delete',10, {@pb_DeleteIniThickModel_Callback, 'PadLifeModel'});

    % Arealess Model
    h4 = CreateControl('uipanel', hParent4, [1, 14, 60, 10], 'pnl_GroupInfo_ArealessModel', 'Arealess Model', 9);
    CreateControl('text', h4, [0, 6.5, 10, 1.3], 'txt_Status','Status:');
    h4_1 = CreateControl('edit', h4, [10, 6.5, 14, 1.6], 'edit_Status');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [25, 6.5, 13, 1.3], 'txt_CMPModel_UpdateDate','Update date:');
    h4_1 = CreateControl('edit', h4, [38, 6.5, 20, 1.6], 'val_CMPMode_UpdateDate','');
    set(h4_1, 'Enable', 'inactive');
    CreateControl('text', h4, [0, 4.5, 10, 1.3], 'txt_CMPModel_FileName','File Name:');
    h4_1 = CreateControl('edit', h4, [10, 4.5, 48, 1.6], 'edit_CMPModel_FileName');
    set(h4_1, 'Enable', 'inactive');
    h4_1 = CreateControl('text', h4, [0, 2.5, 10, 1.3], 'txt_CMPModel_Comment','Comment:');
    set(h4_1, 'Visible', 'off');
    h4_1 = CreateControl('edit', h4, [10, 2.5, 54, 1.6], 'edit_CMPModel_Comment');
    set(h4_1, 'Enable', 'inactive', 'Visible', 'off');
    CreateControl('pushbutton', h4, [1, 0.5, 14, 1.6], 'pb_LoadCMPModel','Load',10, {@pb_LoadCMPModel_Callback});
    CreateControl('pushbutton', h4, [15.5, 0.5, 14, 1.6], 'pb_ShowCMPModel','Show',10, {@pb_ShowCMPModel_Callback});
    CreateControl('pushbutton', h4, [30, 0.5, 14, 1.6], 'pb_ExportCMPModel','Export',10, {@pb_ExportCMPModel_Callback});
    CreateControl('pushbutton', h4, [44.4, 0.5, 14, 1.6], 'pb_DeleteCMPModel','Delete',10, {@pb_DeleteCMPModel_Callback});
  
    hParent4_Operate = CreateControl('uipanel', hParent, [160, 21, 27, 26.5], 'pnl_GroupInfo_Operate', 'Operation', 10);  
    CreateControl('pushbutton', hParent4_Operate, [1, 21.5, 24, 2.6], 'pb_CreateGroupInfo','Create New Group',10, {@pb_CreateGroupInfo_Callback});
    CreateControl('pushbutton', hParent4_Operate, [1, 18.5, 24, 2.6], 'pb_CopyGroupInfo','Copy Group',10, {@pb_CopyGroupInfo_Callback});
    hP4_O_Gating = CreateControl('pushbutton', hParent4_Operate, [1, 15.5, 24, 2.6], 'pb_JudgeGating','Judge Gating',10, {@pb_JudgeGating_Callback});
    CreateControl('pushbutton', hParent4_Operate, [1, 12.5, 24, 2.6], 'pb_AnomalyDetection','Anomaly Detection',10, {@pb_AnomalyDetection_Callback});
    
    % Gating判定ボタンは設定により表示/非表示を切り替える。DefaultはVisible Offなので、以下で判定
    set(hP4_O_Gating, 'Visible', 'off');
    flgGating = 0;
    if  exist('C:\FREX300X\Tools\GetConfig\GetConfig.exe', 'file') ~= 0  % 300X
        ConfigID=2006;  % 固定値のみ対応
        ReadConfig = system(sprintf('%s %d', 'C:\FREX300X\Tools\GetConfig\GetConfig.exe', ConfigID));% Terminalでの出力結果
        if ReadConfig == 1
            flgGating = 1;
        elseif ReadConfig == 0
            flgGating = 0;
        end
    elseif  exist('C:\EBARA\APC\MATLAB\MATLABWORK\', 'file') ~= 0   % 300XA機種：DLLの呼び出し方法は未定
        % the way get sysconfig is not clear
        flgGating = flgGating;
    end
    if flgGating == 1
       set(hP4_O_Gating, 'Visible', 'on');
    else
        set(hP4_O_Gating, 'Visible', 'off');
    end
    % 1.0.10.03 end

    %%% CMP Model Panel
    hParent3 = CreateControl('uipanel', hParent, [33, 0.5, 125, 47], 'pnl_CMPModel', 'Arealess Model', 10);
      
    axes('Parent', hParent3, 'Units', 'Characters', ...
          'OuterPosition', [1 1 125 45],...
          'Tag', 'grp_CMPModel')
    hParent3_Operate = CreateControl('uipanel', hParent, [160, 21, 27, 26.5], 'pnl_CMPModel_Operate', 'Operation', 10);  
    CreateControl('pushbutton', hParent3_Operate, [1, 21.5, 24, 2.6], 'pb_CMPModel_Register','Register',10, {@pb_CMPModel_Register_Callback});
    CreateControl('pushbutton', hParent3_Operate, [1, 18.5, 24, 2.6], 'pb_CMPModel_Back','Back',10, {@pb_CMPModel_Back_Callback});
    
    % Common  
    hParent0_1 = CreateControl('uipanel', hParent, [35, 40, 121, 6], 'pnl_WaferData_Information', 'Wafer Informations', 10);
    h0 = CreateControl('text', hParent0_1, [1, 2.5, 14, 1.3], 'lbl_WaferData_CtrlJobID','Ctrl Job ID');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [16, 2.5, 29, 1.6], 'val_WaferData_CtrlJobID','Ctrl Job ID');
    set(h0, 'Horizontal', 'left', 'Enable', 'inactive');
    h0 = CreateControl('text', hParent0_1, [1, 0.5, 14, 1.3], 'lbl_WaferData_ProcessJobID','Process Job ID');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [16, 0.5, 29, 1.6], 'val_WaferData_ProcessJobID','Process Job ID');
    set(h0, 'Horizontal', 'left', 'Enable', 'inactive');
    h0 = CreateControl('text', hParent0_1, [45, 2.5, 13, 1.3], 'lbl_WaferData_SubstrateID','Substrate ID');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [59, 2.5, 29, 1.6], 'val_WaferData_SubstrateID','Substrate ID');
    set(h0, 'Horizontal', 'left', 'Enable', 'inactive');
    h0 = CreateControl('text', hParent0_1, [45, 0.5, 13, 1.3], 'lbl_WaferData_LotID','Lot ID');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [59, 0.5, 29, 1.6], 'val_WaferData_LotID','Lot ID');
    set(h0, 'Horizontal', 'left', 'Enable', 'inactive');
    h0 = CreateControl('text', hParent0_1, [88, 2.5, 10, 1.3], 'lbl_WaferData_StartTime','Start Time');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [99, 2.5, 20, 1.6], 'val_WaferData_StartTime','Start Time');
    set(h0, 'Enable', 'inactive');
    h0 = CreateControl('text', hParent0_1, [88, 0.5, 10, 1.3], 'lbl_WaferData_EndTime','End Time');
    set(h0, 'HorizontalAlignment', 'right'); 
    h0 = CreateControl('edit', hParent0_1, [99, 0.5, 20, 1.6], 'val_WaferData_EndTime','End Time');
    set(h0, 'Enable', 'inactive');
    
    hParent0_2 = CreateControl('uipanel', hParent, [35, 34, 121, 5.5], 'pnl_ProcessCondi', 'Process Conditions', 10);
    CreateControl('text', hParent0_2, [1, 2.1, 7, 1.3], 'txt_Time', 'Time[s]');
    h0=CreateControl('edit', hParent0_2, [1, 0.5, 7, 1.6], 'edit_Time','');
    set(h0, 'Enable', 'Inactive');
    for i_abp=1:NumABP
        CreateControl('text', hParent0_2, [1+8*i_abp, 2.1, 7, 1.3], ['txt_ABP' num2str(i_abp)], ['A' num2str(i_abp) 'P']);
        h0 = CreateControl('edit', hParent0_2, [1+8*i_abp, 0.5, 7, 1.6], ['edit_ABP' num2str(i_abp)],'');
        set(h0, 'Enable', 'Inactive');
    end
    for i_abp=1:NumGRP
        CreateControl('text', hParent0_2, [1+8*(i_abp+NumABP), 2.1, 7, 1.3], ['txt_GRP' num2str(i_abp)], GetGrpName(i_abp));
        h0 = CreateControl('edit', hParent0_2, [1+8*(i_abp+NumABP), 0.5, 7, 1.6], ['edit_GRP' num2str(i_abp)],'');
        set(h0, 'Enable', 'Inactive');
    end
    for i_abp=1:NumLRP
        CreateControl('text', hParent0_2, [1+8*(i_abp+NumABP+NumGRP), 2.1, 7, 1.3], ['txt_LRP' num2str(i_abp)], GetLrpName(i_abp));
        h0 = CreateControl('edit', hParent0_2, [1+8*(i_abp+NumABP+NumGRP), 0.5, 7, 1.6], ['edit_LRP' num2str(i_abp)],'');
        set(h0, 'Enable', 'Inactive');
    end

    hParent2_1 = CreateControl('uipanel', hParent, [130, 0.5, 26, 33], 'pnl_WaferData_Values', 'Characteristics', 10);

    % Initial thickness section
    h2 = CreateControl('text', hParent2_1, [1, 30.2, 16, 1.3], 'txt_WaferData_PreThick','Initial thickness');
    set(h2, 'Horizontal', 'left');
    CreateControl('text', hParent2_1, [1, 28.5, 8, 1.3], 'txt_WaferData_PreMean','Mean');
    h2 = CreateControl('edit', hParent2_1, [9, 28.5, 10, 1.6], 'val_WaferData_PreMean','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 28.5, 3, 1.3], 'unit_WaferData_PreMean','');
    CreateControl('text', hParent2_1, [1, 26.5, 8, 1.3], 'txt_WaferData_PreRange','Range');
    h2 = CreateControl('edit', hParent2_1, [9, 26.5, 10, 1.6], 'val_WaferData_PreRange','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 26.5, 3, 1.3], 'unit_WaferData_PreRange','');
    CreateControl('text', hParent2_1, [1, 24.5, 8, 1.3], 'txt_WaferData_PreSigma','Sigma');
    h2 = CreateControl('edit', hParent2_1, [9, 24.5, 10, 1.6], 'val_WaferData_PreSigma','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 24.5, 3, 1.3], 'unit_WaferData_PreSigma','');

    % Remain thickness section
    h2 = CreateControl('text', hParent2_1, [1, 22.2, 16, 1.3], 'txt_WaferData_PostThick','Remain thickness');
    set(h2, 'Horizontal', 'left');
    CreateControl('text', hParent2_1, [1, 20.5, 8, 1.3], 'txt_WaferData_PostMean','Mean');
    h2 = CreateControl('edit', hParent2_1, [9, 20.5, 10, 1.6], 'val_WaferData_PostMean','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 20.5, 3, 1.3], 'unit_WaferData_PostMean','');
    CreateControl('text', hParent2_1, [1, 18.5, 8, 1.3], 'txt_WaferData_PostRange','Range');
    h2 = CreateControl('edit', hParent2_1, [9, 18.5, 10, 1.6], 'val_WaferData_PostRange','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 18.5, 3, 1.3], 'unit_WaferData_PostRange','');
    CreateControl('text', hParent2_1, [1, 16.5, 8, 1.3], 'txt_WaferData_PostSigma','Sigma');
    h2 = CreateControl('edit', hParent2_1, [9, 16.5, 10, 1.6], 'val_WaferData_PostSigma','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 16.5, 3, 1.3], 'unit_WaferData_PostSigma','');

    % Removal thickness section
    h2 = CreateControl('text', hParent2_1, [1, 14.2, 16, 1.3], 'txt_WaferData_RemThick','Removal thickness');
    set(h2, 'Horizontal', 'left');
    CreateControl('text', hParent2_1, [1, 12.5, 8, 1.3], 'txt_WaferData_RemMean','Mean');
    h2 = CreateControl('edit', hParent2_1, [9, 12.5, 10, 1.6], 'val_WaferData_RemMean','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 12.5, 3, 1.3], 'unit_WaferData_RemMean','');
    CreateControl('text', hParent2_1, [1, 10.5, 8, 1.3], 'txt_WaferData_RemRange','Range');
    h2 = CreateControl('edit', hParent2_1, [9, 10.5, 10, 1.6], 'val_WaferData_RemRange','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 10.5, 3, 1.3], 'unit_WaferData_RemRange','');
    CreateControl('text', hParent2_1, [1, 8.5, 8, 1.3], 'txt_WaferData_RemSigma','Sigma');
    h2 = CreateControl('edit', hParent2_1, [9, 8.5, 10, 1.6], 'val_WaferData_RemSigma','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 8.5, 3, 1.3], 'unit_WaferData_RemSigma','');

    % Rate section
    h2 = CreateControl('text', hParent2_1, [1, 6.2, 16, 1.3], 'txt_WaferData_Rate','Rate');
    set(h2, 'Horizontal', 'left');
    CreateControl('text', hParent2_1, [1, 4.5, 8, 1.3], 'txt_WaferData_RateMean','Mean');
    h2 = CreateControl('edit', hParent2_1, [9, 4.5, 10, 1.6], 'val_WaferData_RateMean','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 4.5, 5.5, 1.3], 'unit_WaferData_RateMean','');
    CreateControl('text', hParent2_1, [1, 2.5, 8, 1.3], 'txt_WaferData_RateRange','Range');
    h2 = CreateControl('edit', hParent2_1, [9, 2.5, 10, 1.6], 'val_WaferData_RateRange','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 2.5, 5.5, 1.3], 'unit_WaferData_RateRange','');
    CreateControl('text', hParent2_1, [1, 0.5, 8, 1.3], 'txt_WaferData_RateSigma','Sigma');
    h2 = CreateControl('edit', hParent2_1, [9, 0.5, 10, 1.6], 'val_WaferData_RateSigma','');
    set(h2, 'Enable', 'inactive');
    CreateControl('text', hParent2_1, [19, 0.5, 5.5, 1.3], 'unit_WaferData_RateSigma','');   
    
    %%% Graph Range Panel
    hParent10 = CreateControl('uipanel', hParent, [160, 8, 27, 12], 'pnl_GraphRange', 'Graph Range', 10);
    CreateControl('checkbox', hParent10, [1, 8, 14, 2], 'cb_AutoRange', 'Auto range', 10, {@UpdateGraphRange_Callback});
    CreateControl('text', hParent10, [9, 6, 7, 1.3], 'txt_Min','Min');
    CreateControl('text', hParent10, [17, 6, 7, 1.3], 'txt_Max','Max');
    
    CreateControl('text', hParent10, [1, 4.3, 8, 1.3], 'txt_X_Axis','X-axis');
    CreateControl('edit', hParent10, [9, 4.3, 7, 1.6], 'edit_X_Min','',[],{@UpdateGraphRange_Callback});
    CreateControl('edit', hParent10, [17, 4.3, 7, 1.6], 'edit_X_Max','',[],{@UpdateGraphRange_Callback});
    
    CreateControl('text', hParent10, [1, 2.4, 7, 1.3], 'txt_Y1_Axis','Y1-axis');
    CreateControl('edit', hParent10, [9, 2.4, 7, 1.6], 'edit_Y1_Min','',[],{@UpdateGraphRange_Callback});
    CreateControl('edit', hParent10, [17, 2.4, 7, 1.6], 'edit_Y1_Max','',[],{@UpdateGraphRange_Callback});
    
    CreateControl('text', hParent10, [1, 0.5, 7, 1.3], 'txt_Y2_Axis','Y2-axis');
    CreateControl('edit', hParent10, [9, 0.5, 7, 1.6], 'edit_Y2_Min','',[],{@UpdateGraphRange_Callback});
    CreateControl('edit', hParent10, [17, 0.5, 7, 1.6], 'edit_Y2_Max','',[],{@UpdateGraphRange_Callback});

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%     画面操作
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function menu_DisplayOption_Callback(hObject, eventdata, optionBit)
%MENU_DISPLAYOPTION_CALLBACK Toggle Display Option
%
% Input:
%   hObject   - Menu handle
%   eventdata - Event data (unused)
%   optionBit - 1 for InvalidWafer, 2 for ErrorWafer
%
% Usage in CreateSettingMenu:
%   'Callback', {@menu_DisplayOption_Callback, 1}  % Invalid Wafer
%   'Callback', {@menu_DisplayOption_Callback, 2}  % Error Wafer

    currentOption = GetDisplayOption();
    switch optionBit
        case 1
            if IsDisplayInvalidWafer()
                newOption = currentOption - optionBit;
                % force Error wafer be masked
                if IsDisplayErrorWafer()
                    newOption = newOption - 2;
                end
            else
                newOption = currentOption + optionBit;
            end

        case 2
            if IsDisplayErrorWafer()
                newOption = currentOption - optionBit;
            else
                newOption = currentOption + optionBit;
                % force all the wafer be displayed
                if ~IsDisplayInvalidWafer()
                    newOption = newOption + 1;
                end
            end
        otherwise
    end

    % Clamp value (0 to 3)
    if newOption < 0
        newOption = 0;
    end
    if newOption > 3
        newOption = 3;
    end

    SetDisplayOption(newOption);
    UpdateMenu();
    UpdateWaferList();
    UpdateWindow();
    
function menu_TrendXAxisOption_Callback(hObject, eventdata, optionValue)
%MENU_TRENDXAXISOPTION_CALLBACK Select Trend X Axis Option
%
% Input:
%   hObject     - Menu handle
%   eventdata   - Event data (unused)
%   optionValue - 1 for NumWafer, 2 for ModelCount, 3 for WaferCount
%
% Usage in CreateSettingMenu:
%   'Callback', {@menu_TrendXAxisOption_Callback, 1}  % NumWafer
%   'Callback', {@menu_TrendXAxisOption_Callback, 2}  % ModelCount
%   'Callback', {@menu_TrendXAxisOption_Callback, 3}  % WaferCount
%   'Callback', {@menu_TrendXAxisOption_Callback, 4}  % WaferID
    % Save state
    SetTrendXAxisOption(optionValue);
    UpdateMenu();
    UpdateWindow();

% ワークフォルダ変更ボタン
function pb_ChangeWorkFolder_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    CurrentWorkFolder = get(handles.edt_WorkFolder, 'string');
    selpath = uigetdir(CurrentWorkFolder, 'Select Workfolder');
    if ~isempty(selpath) && ~any(strcmp(selpath(end), {'\', '/'}))
        selpath = [selpath '\'];
    end
    if selpath ~= 0
        set(handles.edt_WorkFolder, 'string', selpath);
        SetFormatCheck([]);
        pb_UpdateGroupInfo_Callback(hObject, eventdata);
    end
catch
    errordlg('Error happened during changing workfolder.');
end

% Updateボタン押下時の処理
function pb_UpdateGroupInfo_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    for i_tbl = 1:4
        [ Err, Warn, ExistFlag ] = ExistGroupInfoFile( i_tbl );
        if ExistFlag == 1
            % 一体型GroupInfoを分割形式に自動変換（最優先で実行）
            % GroupInfoファイルが一体型形式（構造体配列）の場合、新形式に変換
            [tempErr, tempWarn, GroupInfo] = GetGroupInfo(i_tbl);
            if tempErr == 0 && tempWarn == 0
                % GroupInfoが旧形式（一体型）かチェック
                % 旧形式: フィールドが複数存在
                % 新形式: GroupNameフィールドのみ
                if isstruct(GroupInfo) == 1
                    fields = fieldnames(GroupInfo(1));
                    % フィールドが2つ以上ある場合は旧形式（一体型）→ 変換必要
                    if numel(fields) > 1
                        [tempErr, tempWarn] = ConvertGroupInfoToDetail(i_tbl);
                        if tempErr == 0 && tempWarn == 0
                            fprintf('Table %d: GroupInfo を新形式（分割ファイル）に変換しました\n', i_tbl);
                            % 変換後のデータを再ロード（ファイルとメモリの一貫性を保つ）
                            [tempErr, tempWarn, GroupInfo] = GetGroupInfo(i_tbl);
                        end
                    end
                end
            end
            
            % フォーマットチェック済みの場合は以降の処理をスキップ
            if GetFormatCheck(i_tbl)
                continue;
            end
            
            % PadLifeModelの外部化（既存処理）
            %ConvertGroupInfoFile(i_tbl, 1);  % 変換に時間がかかりすぎるため使用しない
            [tempErr, tempWarn, ConvertedFlg] = ConvertGroupInfoFile2(i_tbl, 1);  % setGroupInfoが毎回全GroupInfoを保存する必要があるため
            if ~ConvertedFlg, continue; end
            % Get subfolders
            OldDataPath = [WorkFolder 'OldData' num2str(i_tbl) '\'];
            tempOldDataFolder = dir(OldDataPath);

            % Preallocate with max possible size
            tempfolderList = cell(length(tempOldDataFolder) + 1, 1);
            tempfolderList{1} = WorkFolder;

            % Fill subfolder paths
             idx = 2;
             for k = 1:length(tempOldDataFolder)
                 if tempOldDataFolder(k).isdir && ~strcmp(tempOldDataFolder(k).name, '.') && ~strcmp(tempOldDataFolder(k).name, '..')
                     tempfolderList{idx} = fullfile(OldDataPath, tempOldDataFolder(k).name);
                     if ~isempty(tempfolderList{idx}) && ~any(strcmp(tempfolderList{idx}(end), {'\', '/'})) 
                        tempfolderList{idx} = [tempfolderList{idx} '\'];
                     end
                     idx = idx + 1;
                 end
             end

            % Create waitbar
             h = waitbar(0, 'Start Checking TrendData');
             set(h, 'WindowStyle', 'modal','Name', ['Table ' TableNo2Str(i_tbl) ' TrendData Progress']);
            % Search in all folders (skip empty cells)
            for i = 1:length(tempfolderList)
                
                % Update waitbar
                 waitbar((i/ length(tempfolderList)), h, sprintf('Processing... %d files left', (length(tempfolderList)-i+1)));
                 drawnow;
                if isempty(tempfolderList{i})
                    continue;
                end
                [Err, Warn] =  ConvertTrendDataFile(i_tbl,tempfolderList{i});
            end
                
            % Close waitbar safely
            if ishandle(h)
                delete(h);
            end
        end
        SetFormatCheck(i_tbl);
    end
    
    StatusComment('');
    UpdateGroupNameList();
    UpdateWaferList();
    UpdateWindow();
catch ME
    errordlg('Error happened during reloading log data.');
end

% Table選択変更時の処理
function pum_TableNo_Callback(hObject, eventdata)
try
    StatusComment('');
    UpdateGroupNameList();
    UpdateWaferList();
    UpdateWindow();
catch
    errordlg('Error happened during changing table number.');
end

% Groupname選択変更時の処理
function lb_GroupNameList_Callback(hObject, eventdata)
try
    StatusComment('');
    UpdateWaferList();
    UpdateWindow();
catch
    errordlg('Error happened during selecting groupname.');
end

% データフォルダ選択変更時の処理
function pum_OldDataFolder_Callback(hObject, eventdata)
try
    StatusComment('');
    UpdateWaferList();
    UpdateWindow();
catch
    errordlg('Error happened during selecting data folder.');
end

% WaferID選択変更時の処理
function lb_WaferList_Callback(hObject, eventdata)
try
    StatusComment('');
    UpdateWindow();   
catch ME
    errordlg('Error happened during selecting wafer list.');
end

% パネルStatus変更時の処理
function SetPanelStatus_Callback(hObject, eventdata, PanelStatus)
try
    StatusComment('');
    SetPanelStatus(PanelStatus);
    UpdateWindow();
catch ME
    errordlg('Error happened during changing panel status.');
end

function UpdateMenu()
    handles = guidata(gcf);
    % Uncheck all
    set(handles.menu_NumWafer, 'Checked', 'off');
    set(handles.menu_ModelCount, 'Checked', 'off');
    set(handles.menu_WaferCount, 'Checked', 'off');
    set(handles.menu_WaferID, 'Checked', 'off');
    switch GetTrendXAxisOption()
        case 1
            set(handles.menu_NumWafer, 'Checked', 'on');
        case 2
            set(handles.menu_ModelCount, 'Checked', 'on');
        case 3
            set(handles.menu_WaferCount, 'Checked', 'on');
        case 4
            set(handles.menu_WaferID, 'Checked', 'on');
        otherwise
            set(handles.menu_NumWafer, 'Checked', 'on');
    end
    if IsDisplayInvalidWafer()
        set(handles.menu_DisplayInvalidWafer, 'Checked', 'on');
    else
        set(handles.menu_DisplayInvalidWafer, 'Checked', 'off');
    end

    if IsDisplayErrorWafer()
        set(handles.menu_DisplayErrorWafer, 'Checked', 'on');
    else
        set(handles.menu_DisplayErrorWafer, 'Checked', 'off');
    end

% グループネームリストを更新
function UpdateGroupNameList()
    handles=guidata(gcf);

    WORKFOLDER = get(handles.edt_WorkFolder, 'string');
    if ~isempty(WORKFOLDER) && ~any(strcmp(WORKFOLDER(end), {'\', '/'})) 
        WORKFOLDER = [WORKFOLDER '\'];
    end
    TableNo = GetTableNo();
    GroupInfoFileName = [WORKFOLDER 'GroupInfo' num2str(TableNo) '.mat'];
    
    if exist(GroupInfoFileName, 'file')~=0
        data = load(GroupInfoFileName);
        GroupInfo = data.GroupInfo;
        NumGroupInfo = numel(GroupInfo);
        GroupNameList = cell(NumGroupInfo, 1);
        numgroup = 0;
        for i_group = 1:NumGroupInfo
            if ~isempty(GroupInfo(i_group).GroupName)
                numgroup = numgroup+1;
                GroupNameList{numgroup} = GroupInfo(i_group).GroupName;
            else
                break
            end
        end
        GroupNameList = GroupNameList(1:numgroup);
    else
        GroupNameList = {};
    end
    
    tempGroupNameList = get(handles.lb_GroupNameList, 'String');
    if ~isequal(GroupNameList, tempGroupNameList)
        set(handles.lb_GroupNameList, 'String', GroupNameList, 'Value', 1);
    end
% DataフォルダとWaferIDリストを更新
function UpdateWaferList()  
    global MAXBUFSIZE
    
    handles=guidata(gcf);
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~isempty(WorkFolder) && ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    
    TableNo = GetTableNo();

    menu_GroupNameList = get(handles.lb_GroupNameList, 'String');
    val_GroupNameList=get(handles.lb_GroupNameList, 'Value');
    OldDataFolderList = {'Current'};
    if ~isempty(menu_GroupNameList) && ~isempty(val_GroupNameList) && val_GroupNameList <= numel(menu_GroupNameList)
        groupname = menu_GroupNameList{val_GroupNameList};
    else
        set(handles.pum_OldDataFolder, 'String', OldDataFolderList, 'Value', 1);
        set(handles.lb_WaferList, 'String', {}, 'Value', 1);
        return
    end

    tempOldDataFolderList = get(handles.pum_OldDataFolder, 'String');
    
    OldDataFolder = dir([WorkFolder 'OldData' num2str(TableNo)]);
    for i_datafolder = numel(OldDataFolder):-1:1
        if OldDataFolder(i_datafolder).isdir && ~any(strcmp(OldDataFolder(i_datafolder).name, {'.', '..'}))
            OldDataFolderList = [OldDataFolderList; OldDataFolder(i_datafolder).name];
        end
    end
    if ~isequal(OldDataFolderList, tempOldDataFolderList)
        set(handles.pum_OldDataFolder, 'String', OldDataFolderList, 'Value', 1);
    end
    
    val_OldDataFolder = get(handles.pum_OldDataFolder, 'Value');
    str_OldDataFolder = OldDataFolderList{val_OldDataFolder};
    if ~strcmp(str_OldDataFolder, 'Current')
        WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' str_OldDataFolder '\'];
    end

    % SD(StoreData)データファイルの読み出し
    tempFileName_SD = GetTempFileName_SD( TableNo );
    FileName_SD = [WorkFolder tempFileName_SD];
    if exist(FileName_SD, 'file') == 0
        set(handles.lb_WaferList, 'String', {}, 'Value', 1);
        return
    end
    data_SD = load(FileName_SD, 'NumStoredData', 'GroupName', 'WaferID', 'ValidFlg', 'ResultFlg');
    
    if ~all(isfield(data_SD, {'NumStoredData', 'GroupName', 'WaferID', 'ValidFlg', 'ResultFlg'}))
        set(handles.lb_WaferList, 'String', {}, 'Value', 1);
        errordlg(['Error:' tempFileName_SD ' may not match version.']);
        return
    end

    NumStoredData = data_SD.NumStoredData;
    if NumStoredData <= MAXBUFSIZE
        Indx = 1:NumStoredData;
    else
        Indx = [rem(NumStoredData-1, MAXBUFSIZE)+1+1:MAXBUFSIZE, 1:rem(NumStoredData-1, MAXBUFSIZE)+1];
    end
    GroupName = data_SD.GroupName(Indx);
    WaferID = data_SD.WaferID(Indx);
    switch GetDisplayOption()
        case 1
            ValidFlg = ~data_SD.ResultFlg(Indx);
        case 3
            ValidFlg = ones(numel(data_SD.ValidFlg(Indx)),1);
        otherwise
            ValidFlg = data_SD.ValidFlg(Indx);
    end
    IndexWafer = find(strcmp(GroupName, groupname) & ValidFlg==1);
    
    if isempty(IndexWafer)
        set(handles.lb_WaferList, 'String', {}, 'Value', 1);
        return
    end
    
    WaferIDList = WaferID(IndexWafer);
    tempWaferIDList = get(handles.lb_WaferList, 'String');
    if ~isequal(WaferIDList, tempWaferIDList)
        set(handles.lb_WaferList, 'String', WaferIDList, 'Value', 1);
    end

% データ表示パネルを更新
function UpdateWindow() 
    handles = guidata(gcf);
    handles.hLine1 = [];
    handles.hLine2 = [];
    
    set(handles.pb_ChangeWorkFolder, 'Enable', 'on');
    set(handles.pb_TrendData, 'Enable', 'on');
    set(handles.pb_PolishData, 'Enable', 'on');
    set(handles.pb_GroupInfo, 'Enable', 'on');
    set(handles.pum_TableNo, 'Enable', 'on');
    set(handles.pb_UpdateGroupInfo, 'Enable', 'on');
    set(handles.lb_GroupNameList, 'Enable', 'on');
    set(handles.pum_OldDataFolder, 'Enable', 'on');
    set(handles.lb_WaferList, 'Enable', 'on');
    
    set(handles.pnl_TrendData_Data, 'Visible', 'off');
    set(handles.pnl_TrendData_Operate, 'Visible', 'off');   
    set(handles.pnl_WaferData_Data, 'Visible', 'off');
    set(handles.pnl_WaferData_Operate, 'Visible', 'off');
    set(handles.pnl_GroupInfo, 'Visible', 'off');
    set(handles.pnl_GroupInfo_Operate, 'Visible', 'off');
    set(handles.pnl_CMPModel, 'Visible', 'off');
    set(handles.pnl_CMPModel_Operate, 'Visible', 'off');
    
    set(handles.txt_OldDataFolder, 'Visible', 'off');
    set(handles.pum_OldDataFolder, 'Visible', 'off');
    set(handles.lb_WaferList, 'Visible', 'off');
   
    set(handles.pnl_WaferData_Information, 'Visible', 'off');
    set(handles.pnl_ProcessCondi, 'Visible', 'off');
    set(handles.pnl_WaferData_Values, 'Visible', 'off');
    set(handles.pnl_GraphRange, 'Visible', 'off');
   
    set(handles.edit_Table, 'String', '');
    set(handles.edit_GroupName, 'String', '');
    set(handles.edit_WaferID, 'String', '');
    
    set(handles.edit_Table, 'String', GetTableStr());
    
    
    menuGroupName = get(handles.lb_GroupNameList, 'String');
    valGroupName = get(handles.lb_GroupNameList, 'Value');
    if ~isempty(menuGroupName) && ~isempty(valGroupName)
        strGroupName = menuGroupName{valGroupName};
        set(handles.edit_GroupName, 'String', strGroupName);
    end
    
    [PanelStatus] = GetPanelStatus();
    if ~isempty(PanelStatus)
        switch PanelStatus
            case 'TrendData'
                set(handles.pnl_ArealessAPCRecipe, 'Title', 'Trend Data');
                set(handles.pnl_TrendData_Data, 'Visible', 'on');
                set(handles.pnl_TrendData_Operate, 'Visible', 'on');
                set(handles.txt_OldDataFolder, 'Visible', 'on');
                set(handles.pum_OldDataFolder, 'Visible', 'on');
                set(handles.lb_WaferList, 'Visible', 'on');
                set(handles.pnl_WaferData_Information, 'Visible', 'on');
                set(handles.pnl_ProcessCondi, 'Visible', 'on');
                set(handles.pnl_WaferData_Values, 'Visible', 'on');
                set(handles.pnl_GraphRange, 'Visible', 'on');
                handles = UpdateTrendDataWindow(handles);
                
            case 'WaferData'
                set(handles.pnl_ArealessAPCRecipe, 'Title', 'Wafer Data');
                set(handles.pnl_WaferData_Data, 'Visible', 'on');
                set(handles.pnl_WaferData_Operate, 'Visible', 'on');
                set(handles.txt_OldDataFolder, 'Visible', 'on');
                set(handles.pum_OldDataFolder, 'Visible', 'on');
                set(handles.lb_WaferList, 'Visible', 'on');
                set(handles.pnl_WaferData_Information, 'Visible', 'on');
                set(handles.pnl_ProcessCondi, 'Visible', 'on');
                set(handles.pnl_WaferData_Values, 'Visible', 'on');
                set(handles.pnl_GraphRange, 'Visible', 'on');
                handles = UpdateWaferDataWindow(handles);
                
            case 'GroupInfo'
                set(handles.pnl_ArealessAPCRecipe, 'Title', 'Group Information');
                handles = UpdateGroupInfoWindow(handles);
                set(handles.pnl_GroupInfo, 'Visible', 'on');
                set(handles.pnl_GroupInfo_Operate, 'Visible', 'on');
                
            case 'CMPModel'
                set(handles.pb_ChangeWorkFolder, 'Enable', 'off');
                set(handles.pb_TrendData, 'Enable', 'off');
                set(handles.pb_PolishData, 'Enable', 'off');
                set(handles.pb_GroupInfo, 'Enable', 'off');
                set(handles.pum_TableNo, 'Enable', 'off');
                set(handles.pb_UpdateGroupInfo, 'Enable', 'off');
                set(handles.lb_GroupNameList, 'Enable', 'off');
                set(handles.pum_OldDataFolder, 'Enable', 'off');
                set(handles.lb_WaferList, 'Enable', 'off');
                set(handles.pb_CMPModel_Register, 'Enable', 'off');
                set(handles.pnl_ArealessAPCRecipe, 'Title', 'CMP Model');
                set(handles.pnl_CMPModel, 'Visible', 'on');
                set(handles.pnl_CMPModel_Operate, 'Visible', 'on');
                set(handles.pnl_GraphRange, 'Visible', 'on');
                handles = UpdateCMPModelWindow(handles, 'CMPModel');
                
            case 'CMPModel_Register'
                set(handles.pb_ChangeWorkFolder, 'Enable', 'off');
                set(handles.pb_TrendData, 'Enable', 'off');
                set(handles.pb_PolishData, 'Enable', 'off');
                set(handles.pb_GroupInfo, 'Enable', 'off');
                set(handles.pum_TableNo, 'Enable', 'off');
                set(handles.pb_UpdateGroupInfo, 'Enable', 'off');
                set(handles.lb_GroupNameList, 'Enable', 'off');
                set(handles.pum_OldDataFolder, 'Enable', 'off');
                set(handles.lb_WaferList, 'Enable', 'off');
                set(handles.pb_CMPModel_Register, 'Enable', 'on');
                set(handles.pnl_ArealessAPCRecipe, 'Title', 'CMP Model');
                set(handles.pnl_CMPModel, 'Visible', 'on');
                set(handles.pnl_CMPModel_Operate, 'Visible', 'on');
                set(handles.pnl_GraphRange, 'Visible', 'on');
                handles = UpdateCMPModelWindow(handles, 'CMPModel_Register');    
        end
    end
    guidata(gcf, handles);
    UpdateGraphRange(handles);

%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%     TrendDataパネルの表示
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Trend Dataパネルを更新
function [handles] = UpdateTrendDataWindow(handles)
    
    set(handles.pb_ExportTrendData, 'Enable', 'off');
    set(handles.pb_InvalidateTrendData, 'Enable', 'off');
    set(handles.pb_SendToDoeAnalyzer, 'Enable', 'off');
    ClearTrendData();
    ClearTrendDataWindow(handles);
    ClearWaferInformation(handles);

    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~isempty(WorkFolder) && ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    
    TableNo = GetTableNo();
    
    OldDataFolder = GetOldDataFolder();
    if isempty(OldDataFolder)
        return
    end

    if ~strcmp(OldDataFolder, 'Current')
        WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' OldDataFolder];
    end

    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    [ Err, WorkFolder ] = GetWorkFolder();
    if Err ~= 0
        errordlg('Error happened during calling GetWorkFolder function.');
        return
    end    

    strWaferIDList = get(handles.lb_WaferList, 'String');
    valWaferIDList = get(handles.lb_WaferList, 'Value');
    if isempty(strWaferIDList)
        return;
    end
    
    SelWaferIDList = strWaferIDList(valWaferIDList);
    if ~isempty(SelWaferIDList)
        set(handles.pb_ExportTrendData, 'Enable', 'on');
        set(handles.pb_InvalidateTrendData, 'Enable', 'on');
        ShowWaferInformation(handles, WorkFolder, TableNo, SelWaferIDList);
    end
    
    handles = ShowTrendData(handles, WorkFolder, TableNo, strWaferIDList, SelWaferIDList);

% Trend Dataの表示
function [handles] = ShowTrendData(handles, WorkFolder, TableNo, WaferIDList, SelWaferIDList)         
    % TrendDataファイルの読み出し
    FileName_TrendData = GetTrendDataFileName(TableNo);
    FileName_TrendData = [WorkFolder FileName_TrendData];
    if exist(FileName_TrendData, 'file') == 0
        errordlg('Error: TrendData file does not exist.');
        return
    end
    
    data = load(FileName_TrendData, 'NumStoredData', 'BufSize', 'WaferID', ...
        'Pre_ThickUnit', 'Pre_Mean', 'Pre_Range', 'Pre_Sigma', ...
        'Post_ThickUnit', 'Post_Mean', 'Post_Range', 'Post_Sigma', ...
        'Rem_ThickUnit', 'Rem_Mean', 'Rem_Range', 'Rem_Sigma', ...
        'PoliTime', 'ABP', 'GRP', 'LRP', ...
        'ConstraintCheck', ...
        'Trend_CtrlJobID', 'Trend_ProcessJobID', 'Trend_SubstrateID', ...
        'Trend_LotID', 'Trend_StartTime', 'Trend_EndingTime', ...
        'Rate_Mean', 'Rate_Range', 'Rate_Sigma', ...
        'ModelCount','WaferCount','AppliedPriority', ...
        'ErrCode', 'refID', 'PredictErr');
    if ~all(isfield(data,{'NumStoredData', 'BufSize', 'WaferID', ...
        'Pre_ThickUnit', 'Pre_Mean', 'Pre_Range', 'Pre_Sigma', ...
        'Post_ThickUnit', 'Post_Mean', 'Post_Range', 'Post_Sigma', ...
        'Rem_ThickUnit', 'Rem_Mean', 'Rem_Range', 'Rem_Sigma', ...
        'PoliTime', 'ABP', 'GRP', 'LRP', ...
        'ConstraintCheck', ...
        'Trend_CtrlJobID', 'Trend_ProcessJobID', 'Trend_SubstrateID', ...
        'Trend_LotID', 'Trend_StartTime', 'Trend_EndingTime', ...
        'Rate_Mean', 'Rate_Range', 'Rate_Sigma', ...
        'ModelCount','WaferCount','AppliedPriority', ...
        'ErrCode', 'refID', 'PredictErr'}))
        return
    end
    NumStoredData = data.NumStoredData;
    BufSize = data.BufSize;
    tempWaferID = data.WaferID(1:min(NumStoredData, BufSize));

    [Lia,Locb] = ismember(WaferIDList, tempWaferID);
    IndexWafer = Locb(Lia==1);
    
    NumWafer = numel(IndexWafer);
    WaferID = data.WaferID(IndexWafer);
    Pre_ThickUnit = data.Pre_ThickUnit(IndexWafer);
    Pre_Mean = data.Pre_Mean(IndexWafer);
    Pre_Range = data.Pre_Range(IndexWafer);
    Pre_Sigma = data.Pre_Sigma(IndexWafer);
    Post_ThickUnit = data.Post_ThickUnit(IndexWafer);
    Post_Mean = data.Post_Mean(IndexWafer);
    Post_Range = data.Post_Range(IndexWafer);
    Post_Sigma = data.Post_Sigma(IndexWafer);
    Rem_ThickUnit = data.Rem_ThickUnit(IndexWafer);
    Rem_Mean = data.Rem_Mean(IndexWafer);
    Rem_Range = data.Rem_Range(IndexWafer);
    Rem_Sigma = data.Rem_Sigma(IndexWafer);
    PoliTime = data.PoliTime(IndexWafer);
    ABP = data.ABP(:, IndexWafer);
    GRP = data.GRP(:, IndexWafer);
    LRP = data.LRP(:,IndexWafer);
    ConstraintCheck = data.Pre_ThickUnit(IndexWafer);
    CtrlJobID = data.Trend_CtrlJobID(IndexWafer);
    ProcessJobID = data.Trend_ProcessJobID(IndexWafer);
    SubstrateID = data.Trend_SubstrateID(IndexWafer);
    LotID = data.Trend_LotID(IndexWafer);
    StartTime = data.Trend_StartTime(IndexWafer);
    EndingTime = data.Trend_EndingTime(IndexWafer);
    ModelCount = data.ModelCount(IndexWafer);
    WaferCount = data.WaferCount(IndexWafer);
    AppliedPriority = data.AppliedPriority(IndexWafer);
    Rate_Mean = data.Rate_Mean(IndexWafer);
    Rate_Range = data.Rate_Range(IndexWafer);
    Rate_Sigma = data.Rate_Sigma(IndexWafer);
    ErrCode =  data.ErrCode(IndexWafer);
    refID =  data.refID(IndexWafer);
    PredictErr =  data.PredictErr(IndexWafer);
        
    [Lia,Locb] = ismember(SelWaferIDList,WaferID);
    IndexSelWafer = Locb(Lia==1);
    
    TrendData = struct( ...
        'NumWafer', NumWafer, ...
        'WaferID', {WaferID}, ...
        'Pre_ThickUnit', Pre_ThickUnit, ...
        'Pre_Mean', Pre_Mean, ...
        'Pre_Range', Pre_Range, ...
        'Pre_Sigma', Pre_Sigma, ...
        'Post_ThickUnit', Post_ThickUnit, ...
        'Post_Mean', Post_Mean, ...
        'Post_Range', Post_Range, ...
        'Post_Sigma', Post_Sigma, ...
        'Rem_ThickUnit', Rem_ThickUnit, ...
        'Rem_Mean', Rem_Mean, ...
        'Rem_Range', Rem_Range, ...
        'Rem_Sigma', Rem_Sigma, ...
        'PoliTime', PoliTime, ...
        'ABP', ABP, ...
        'GRP', GRP, ...
        'LRP', LRP, ...
        'ConstraintCheck', ConstraintCheck, ...
        'CtrlJobID', {CtrlJobID}, ...
        'ProcessJobID', {ProcessJobID}, ...
        'SubstrateID', {SubstrateID}, ...
        'LotID', {LotID}, ...
        'StartTime', {StartTime}, ...
        'EndingTime', {EndingTime}, ...
        'IndexSelWafer', IndexSelWafer, ...
        'ModelCount', ModelCount, ...
        'WaferCount', WaferCount, ...
        'AppliedPriority', AppliedPriority, ...
        'Rate_Mean', Rate_Mean, ...
        'Rate_Range', Rate_Range, ...
        'Rate_Sigma', Rate_Sigma, ...        
        'ErrCode',  ErrCode, ...
        'refID',  {refID}, ...
        'PredictErr', PredictErr);
    SetTrendData(TrendData);
    
    for i_graph = 1:2
        handles = UpdateTrendDataGraph(handles, i_graph);
    end

% TrendDataグラフ表示項目変更時の処理
function pum_TrendData_Callback(hObject, eventdata, graphno)
try
    handles = guidata(gcf);
    StatusComment('');
    UpdateTrendDataGraph(handles, graphno);
catch
    errordlg('Error happened during showing trend data graph.');
end

% TrendData計算結果の保存確認
function ClearTrendData()
    funcTrendData(0);

function SetTrendData(in_TrendData)
    funcTrendData(1, in_TrendData);
    
function [out_TrendData] = GetTrendData()
    [out_TrendData] = funcTrendData(2);
    
function [out_TrendData] = funcTrendData(in_mode, in_TrendData)
    persistent p_TrendData
    
    out_TrendData = [];
    
    if ~isstruct(p_TrendData)
        p_TrendData = [];
    end
    
    switch in_mode
        case 0
            p_TrendData = [];
        case 1 % SetTrendData
            p_TrendData = in_TrendData;
        case 2 % GetTrendData
            out_TrendData = p_TrendData;
    end
    
function [handles] = UpdateTrendDataGraph(handles, graphno)
    TrendData = GetTrendData();
    if isempty(TrendData)
        return
    end
    
    menu_TrendItem = get(handles.(['pum_TrendData' num2str(graphno)]), 'String');
    val_TrendItem = get(handles.(['pum_TrendData' num2str(graphno)]), 'Value');
    str_TrendItem = menu_TrendItem{val_TrendItem};
    lineStyle = '-o';
    switch GetTrendXAxisOption
        case 1
            X_Val = 1:TrendData.NumWafer;
            X_Label = 'Wafer No.';
        case 2
            X_Val = TrendData.ModelCount';
            X_Label = 'Model No.';
        case 3
            X_Val = TrendData.WaferCount';
            X_Label = 'Wafer Count.';
        case 4
            X_Val =str2double(TrendData.WaferID');
            X_Label = 'Wafer ID No.';
        otherwise
            X_Val = 1:TrendData.NumWafer;
            X_Label = 'Wafer No.';
    end
            
    Inner_Radious = [0;Get_AreaOuterRadius(handles)];
    Inner_Radious = Inner_Radious(1:end-1);
    Outer_Radious = [Get_AreaOuterRadius(handles)];
    Area_Coeff = (Outer_Radious.^2-Inner_Radious.^2)/(max(Outer_Radious)^2);
    TrendData.AveABP = Area_Coeff'*TrendData.ABP;
    switch str_TrendItem
        case 'Process Time'
            Y_Val = (TrendData.PoliTime)';
            Y_Label = 'Process Time [s]';
        case 'Airbag Pressure'
            Y_Val = [TrendData.ABP; TrendData.GRP; TrendData.LRP];
            Y_Label = 'Airbag Pressure [hPa]';
        case 'Initial/Mean' 
            Y_Val = TrendData.Pre_Mean';
            Y_Label = 'Mean of Thickness';
        case 'Initial/Range' 
            Y_Val = TrendData.Pre_Range';
            Y_Label = 'Range of Thickness ';
        case 'Initial/Sigma'
            Y_Val = TrendData.Pre_Sigma';
            Y_Label = 'Standard Deviation of Thickness';
        case 'Remain/Mean' 
            Y_Val = TrendData.Post_Mean';
            Y_Label = 'Mean of Thickness';
        case 'Remain/Range' 
            Y_Val = TrendData.Post_Range';
            Y_Label = 'Range of Thickness ';
        case 'Remain/Sigma'
            Y_Val = TrendData.Post_Sigma';
            Y_Label = 'Standard Deviation of Thickness';      
        case 'Removal/Mean' 
            Y_Val = TrendData.Rem_Mean';
            Y_Label = 'Mean of Thickness';
        case 'Removal/Range' 
            Y_Val = TrendData.Rem_Range';
            Y_Label = 'Range of Thickness ';
        case 'Removal/Sigma'
            Y_Val = TrendData.Rem_Sigma';
            Y_Label = 'Standard Deviation of Thickness';
        case 'Thickness/Mean' 
            Y_Val = [TrendData.Pre_Mean'; TrendData.Post_Mean'];
            Y_Label = 'Mean of Thickness';
        case 'Thickness/Range' 
            Y_Val = [TrendData.Pre_Range'; TrendData.Post_Range'];
            Y_Label = 'Range of Thickness ';
        case 'Thickness/Sigma'
            Y_Val = [TrendData.Pre_Sigma'; TrendData.Post_Sigma'];
            Y_Label = 'Standard Deviation of Thickness';      
        case 'Rate/Mean' 
            Y_Val = TrendData.Rem_Mean'./TrendData.PoliTime'*60;
            Y_Label = 'Mean of Rate';
        case 'Rate/Range' 
            Y_Val = TrendData.Rem_Range'./TrendData.PoliTime'*60;
            Y_Label = 'Range of Rate ';
        case 'Rate/Sigma'
            Y_Val = TrendData.Rem_Sigma'./TrendData.PoliTime'*60;
            Y_Label = 'Standard Deviation of Rate';
        case 'Airbag Pressure/Mean'
            Y_Val = TrendData.AveABP;
            Y_Label = 'Airbag Pressure [hPa]';      
        case 'Model/Mean' 
            Y_Val = TrendData.Rate_Mean'./TrendData.AveABP;
            Y_Label = 'Mean of Model';
        case 'Model/Range' 
            Y_Val = TrendData.Rate_Rang'./TrendData.AveABP;
            Y_Label = 'Range of Model ';
        case 'Model/Sigma'
            Y_Val = TrendData.Rate_Sigma'./TrendData.AveABP;
            Y_Label = 'Standard Deviation of Model';
        case 'Priority'
            Y_Val = TrendData.AppliedPriority';
            Y_Label = 'Used Priority';
        case 'Error'
            Y_Val = TrendData.ErrCode';
            Y_Label = 'Occur Error';
        case 'Refer Wafer'
            Y_Val =  transRefID(TrendData.refID);
            Y_Label = 'refID';
            lineStyle = 'o';
        case 'Predict Error'
            Y_Val = TrendData.PredictErr';
            Y_Label = 'Predict Error of Remain Profile';
    end
    handles.(['hLine' num2str(graphno)]) = handles.(['grp_TrendData' num2str(graphno)]);
    cla(handles.(['grp_TrendData' num2str(graphno)]), 'reset');
    hold(handles.(['grp_TrendData' num2str(graphno)]), 'on');
    plot(handles.(['grp_TrendData' num2str(graphno)]),X_Val,Y_Val, lineStyle, 'MarkerSize', 4);
    
    IndexSelWafer = TrendData.IndexSelWafer;
    if ~isempty(IndexSelWafer)
        plot(handles.(['grp_TrendData' num2str(graphno)]),ones(size(Y_Val,1), 1)*X_Val(IndexSelWafer), Y_Val(:,IndexSelWafer), 'ro', 'MarkerFaceColor', 'red');
    end
    xlabel(handles.(['grp_TrendData' num2str(graphno)]), X_Label);
    ylabel(handles.(['grp_TrendData' num2str(graphno)]), Y_Label);
    % --- Feature: Dynamic_X_Grid_Control ---
        if ~isempty(handles.(['grp_TrendData' num2str(graphno)]))
            % 1. Get the current X-axis limits after auto-scale or manual input
            x_lim = get(handles.(['grp_TrendData' num2str(graphno)]), 'XLim');
            x_width = x_lim(2) - x_lim(1);
            
            % 2. Determine the spacing based on the span of the X-axis
            if x_width <= 20
                x_spacing = 1;      % Narrow range (e.g., 130-140): Grid every 1 unit
            elseif x_width <= 100
                x_spacing = 5;      % Medium range: Grid every 5 units
            elseif x_width <= 200
                x_spacing = 10;     % Large range (e.g., 0-150): Grid every 10 units
            else
                x_spacing = 50;     % Very large range: Grid every 50 units
            end
            
            % 3. Calculate tick positions aligned to the spacing
            % ceil/floor ensures ticks land on clean integers
            first_tick = ceil(x_lim(1) / x_spacing) * x_spacing;
            last_tick = floor(x_lim(2) / x_spacing) * x_spacing;
            new_x_ticks = first_tick : x_spacing : last_tick;
            
            % 4. Apply ticks to axes (Grid lines follow the Ticks automatically)
            set(handles.(['grp_TrendData' num2str(graphno)]), 'XTick', new_x_ticks);
            set(handles.(['grp_TrendData' num2str(graphno)]), 'XGrid', 'on');
        end
        % --- End Feature ---
    grid(handles.(['grp_TrendData' num2str(graphno)]), 'on');

function yMatrix  = transRefID(cellData)

    n = length(cellData);

    % Convert and find max length
    temp = cell(n, 1);
    maxLen = 1;
    for i = 1:n
        temp{i} = toNum(cellData{i});
        if length(temp{i}) > maxLen
            maxLen = length(temp{i});
        end
    end

    % Fill matrix
    yMatrix = NaN(n, maxLen);
    for i = 1:n
        if ~isnan(temp{i}(1))
            yMatrix(i, 1:length(temp{i})) = temp{i};
        end
    end

    % Transpose
    yMatrix = yMatrix';

function y = toNum(c)
    if isempty(c)
        y = NaN;
    elseif ischar(c)
        if strcmpi(c, 'Padlife')
            y = -1;
        else
            y = str2num(c);
            if isempty(y), y = -1; end
        end
    elseif iscell(c)
        y = [];
        for j = 1:length(c)
            y = [y, str2num(c{j})];
        end
        if isempty(y), y = -1; end
    elseif isnumeric(c)
        y = c(:)';
    else
        y = NaN;
    end

function ClearTrendDataWindow(handles)
    cla(handles.grp_TrendData1, 'reset');
    cla(handles.grp_TrendData2, 'reset');
    
% トレンドデータファイル出力ボタン押下時の処理
function pb_ExportTrendData_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder,'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if exist(WorkFolder, 'dir') ~= 0 && exist(DataFolder, 'dir') == 0
        mkdir(DataFolder);
    end
    
    TableNo = GetTableNo();
    OldDataFolder = GetOldDataFolder();
    groupname = GetGroupName();
    
    TrendData = GetTrendData();
    if TrendData.NumWafer == 0
        StatusComment('No data exists in a log file');
        return
    elseif numel(TrendData.IndexSelWafer) == 0
        StatusComment('No data is selected in a Wafer ID List.');
        return
    end
    NumABP = size(TrendData.ABP,1);
    NumGRP = size(TrendData.GRP,1);
    NumLRP = size(TrendData.LRP,1);
    WaferID = TrendData.WaferID;
    IndexSelWafer = TrendData.IndexSelWafer;
    strWaferID = 'WaferID';
    strStartTime = 'StartTime';
    strPoliTime = 'Process Time[s]';
    strABP = cell(NumABP+NumGRP+NumLRP, 1);
    for i_abp = 1:NumABP
        strABP{i_abp} = ['A' num2str(i_abp) 'P[hPa]'];
    end
    for i_abp = 1:NumGRP
        strABP{NumABP+i_abp} = [GetGrpName(i_abp, TableNo, OldDataFolder) '[hPa]'];
    end
    for i_abp = 1:NumLRP
        strABP{NumABP+NumGRP+i_abp} = [GetLrpName(i_abp, TableNo, OldDataFolder) '[hPa]'];
    end
    strPreThickMean = 'Pre Thickness_Mean';
    strPreThickRange = 'Pre Thickness_Range';
    strPreThickSTD = 'Pre Thickness_STD';
    strPostThickMean = 'Post Thickness_Mean';
    strPostThickRange = 'Post Thickness_Range';
    strPostThickSTD = 'Post Thickness_STD';
    strRemThickMean = 'Removal Thickness_Mean';
    strRemThickRange = 'Removal Thickness_Range';
    strRemThickSTD = 'Removal Thickness_STD';
    
    for i_wf = 1:numel(IndexSelWafer)
        strWaferID = [strWaferID ',' WaferID{IndexSelWafer(i_wf)} ]; 
        tempStartTime = datevec(TrendData.StartTime{IndexSelWafer(i_wf)}, 'yyyymmddHHMMSS');
        strStartTime = [strStartTime ',' datestr(tempStartTime, 'yy/mm/dd HH:MM:SS')];
        strPoliTime = [strPoliTime ',' num2str(TrendData.PoliTime(IndexSelWafer(i_wf)))];
        for i_abp = 1:NumABP
            strABP{i_abp} = [strABP{i_abp} ',' num2str(TrendData.ABP(i_abp,IndexSelWafer(i_wf)))];
        end
        for i_abp = 1:NumGRP
            strABP{NumABP+i_abp} = [strABP{NumABP+i_abp} ',' num2str(TrendData.GRP(i_abp,IndexSelWafer(i_wf)))];
        end
        for i_abp = 1:NumLRP
            strABP{NumABP+NumGRP+i_abp} = [strABP{NumABP+NumGRP+i_abp} ',' num2str(TrendData.LRP(i_abp,IndexSelWafer(i_wf)))];
        end
        strPreThickMean = [strPreThickMean ',' num2str(TrendData.Pre_Mean(IndexSelWafer(i_wf)))];
        strPreThickRange = [strPreThickRange ',' num2str(TrendData.Pre_Range(IndexSelWafer(i_wf)))];
        strPreThickSTD = [strPreThickSTD ',' num2str(TrendData.Pre_Sigma(IndexSelWafer(i_wf)))];
        strPostThickMean = [strPostThickMean ',' num2str(TrendData.Post_Mean(IndexSelWafer(i_wf)))];
        strPostThickRange = [strPostThickRange ',' num2str(TrendData.Post_Range(IndexSelWafer(i_wf)))];
        strPostThickSTD = [strPostThickSTD ',' num2str(TrendData.Post_Sigma(IndexSelWafer(i_wf)))];
        strRemThickMean = [strRemThickMean ',' num2str(TrendData.Rem_Mean(IndexSelWafer(i_wf)))];
        strRemThickRange = [strRemThickRange ',' num2str(TrendData.Rem_Range(IndexSelWafer(i_wf)))];
        strRemThickSTD = [strRemThickSTD ',' num2str(TrendData.Rem_Sigma(IndexSelWafer(i_wf)))];
    end
    
    [fname,dpath, FilterIndex] = uiputfile('*.csv','Save Trend Data', [DataFolder '\TrendData_Table' TableNo2Str(TableNo) '_' groupname]);
    if FilterIndex~=0
        [fp] = fopen([dpath fname], 'w');
        if fp == 0
            errordlg('Error: File cannot open.');
            return
        end

        fprintf(fp, ['Table,' TableNo2Str(TableNo) '\r\n']);
        fprintf(fp, ['Group Name,' groupname '\r\n']);
        fprintf(fp, '\r\n');
        fprintf(fp, [strWaferID '\r\n']);
        fprintf(fp, [strStartTime '\r\n']);
        fprintf(fp, [strPoliTime '\r\n']);
        for i_abp = 1:NumABP+NumGRP+NumLRP
            fprintf(fp, [strABP{i_abp} '\r\n']);
        end    
        fprintf(fp, '\r\n');    
        fprintf(fp, [strPreThickMean '\r\n']);
        fprintf(fp, [strPreThickRange '\r\n']);
        fprintf(fp, [strPreThickSTD '\r\n']);
        fprintf(fp, [strPostThickMean '\r\n']);
        fprintf(fp, [strPostThickRange '\r\n']);
        fprintf(fp, [strPostThickSTD '\r\n']);
        fprintf(fp, [strRemThickMean '\r\n']);
        fprintf(fp, [strRemThickRange '\r\n']);
        fprintf(fp, [strRemThickSTD '\r\n']);
        fclose(fp);
        StatusComment(['Trend data was exported to ' fname '.']);
    end    
catch
    errordlg('Error happened during exporting trend data.');
end
    
%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%     WaferDataパネルの表示
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [handles] = UpdateWaferDataWindow(handles)   
    
    set(handles.pb_SetAsBaseModel, 'Enable', 'off');
    set(handles.pb_SetAsRefModel, 'Enable', 'off');
    set(handles.pb_AddToPadLifeModel, 'Enable', 'off');
    set(handles.pb_SetAsBaseIniProfile, 'Enable', 'off');
    set(handles.pb_ShowReferencedWafer, 'Enable', 'off');
    set(handles.pb_ExportWaferData, 'Enable', 'off');   
    set(handles.pb_InvalidateWaferData, 'Enable', 'off'); 
    ClearWaferData();
    ClearWaferDataWindow(handles);
    ClearWaferInformation(handles);
    
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    
    TableNo = GetTableNo();
    
    OldDataFolder = GetOldDataFolder(); 
    if isempty(OldDataFolder)
        return
    end
    
    if ~strcmp(OldDataFolder, 'Current')
        WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' OldDataFolder];
    end
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end       
    [ Err, WorkFolder ] = GetWorkFolder();
    if Err ~= 0
        errordlg(['Error happened during calling GetWorkFolder function. Error code: ' num2str(Err)]);
        return
    end    
    
    strWaferIDList = get(handles.lb_WaferList, 'String');
    valWaferIDList = get(handles.lb_WaferList, 'Value');
    if isempty(strWaferIDList)
        return;
    end
    
    SelWaferIDList = strWaferIDList(valWaferIDList);
    if ~isempty(SelWaferIDList)
        set(handles.pb_ExportWaferData, 'Enable', 'on');
        set(handles.pb_InvalidateWaferData, 'Enable', 'on'); 
        ShowWaferInformation(handles, WorkFolder, TableNo, SelWaferIDList);
    end
    
    handles = ShowWaferData(handles, WorkFolder, TableNo, SelWaferIDList);
    
    % Run the Pre/Post check
    WaferData = GetWaferData();
    isValidPrePost = CheckAllWafersHavePreAndPost(WaferData);
    
    if numel(SelWaferIDList)==1
        [ tempFileName_FP ] = GetTempFileName_FP( TableNo );
        FileName_FP = [WorkFolder tempFileName_FP];
        if exist(FileName_FP, 'file') == 0
            errordlg(['Error:' tempFileName_FP ' does not exist.']);
            return
        end
        data_FP = load(FileName_FP, 'NumStoredData', 'BufSize', 'WaferID');
        if any(~isfield(data_FP, {'NumStoredData', 'BufSize', 'WaferID'}))
            errordlg(['Error:' tempFileName_FP ' may not match version.']);
            return
        end
        NumStoredData_FP = data_FP.NumStoredData;
        BufSize_FP = data_FP.BufSize;
        IndexWafer_FP = find(strcmp(data_FP.WaferID(1:min(NumStoredData_FP, BufSize_FP)), SelWaferIDList));
        
        if ~isempty(IndexWafer_FP)
            tempFileName_SD = GetTempFileName_SD( TableNo );
            FileName_SD = [WorkFolder tempFileName_SD];
            if exist(FileName_SD, 'file') == 0
                errordlg(['Error:' tempFileName_SD ' does not exist.']);
                return
            end
            data_SD = load(FileName_SD, 'CalcCondi', 'ValidFlg', 'GroupName', 'WaferID', 'NumStoredData', 'BufSize', ...
                'CalcCondi', 'PadUsedTime', 'StartTime', 'PadCount', 'WaferCount',  ...
                'LogLevel');
    
            if ~all(isfield(data_SD, {'CalcCondi', 'ValidFlg', 'GroupName', 'WaferID', 'NumStoredData', 'BufSize', ...
                    'CalcCondi', 'PadUsedTime', 'StartTime', 'PadCount', 'WaferCount', ...
                    'LogLevel'}))
                errordlg(['Error:' tempFileName_SD ' may not match version.']);
                return
            end
    
            CalcCondi = data_SD.CalcCondi;
            WaferID_SD = data_SD.WaferID;
            NumStoredData_SD = data_SD.NumStoredData;
            BufSize_SD = data_SD.BufSize;
            IndexWafer_SD = find(ismember(WaferID_SD(1:min(NumStoredData_SD, BufSize_SD)), SelWaferIDList));
            
            PadUsedTime = data_SD.PadUsedTime(IndexWafer_SD);
            StartTime = data_SD.StartTime{IndexWafer_SD};
            PadCount = data_SD.PadCount(IndexWafer_SD);
            WaferCount = data_SD.WaferCount(IndexWafer_SD);
            
            [ tempFP_WaferDataFileName ] = GetWaferDataFileNameFP(IndexWafer_FP(1), TableNo );
            FP_WaferDataFileName = [WorkFolder tempFP_WaferDataFileName];
            if exist(FP_WaferDataFileName, 'file') == 0
                errordlg(['Error:' tempFP_WaferDataFileName ' does not exist.']);
                return 
            end
            [ WaferDataName ] = GetWaferDataName( IndexWafer_FP(1) );
            waferdata_FP = load(FP_WaferDataFileName, WaferDataName);
            if any(~isfield(waferdata_FP, WaferDataName))
                errordlg(['Error:' tempFP_WaferDataFileName ' may not match version.']);
                return
            end
            FP_WaferData = waferdata_FP.(WaferDataName);
            IniRawThick_FP = FP_WaferData.PreThickData;
            ModelInfo_FP = FP_WaferData.ModelInfo;

            if all(isfield(ModelInfo_FP, {'WaferID', 'StdPressInfo', 'CMPModel', 'KFactor'}))
                BaseStdPressure.WaferID = SelWaferIDList{1};
                BaseStdPressure.StartTime = StartTime;
                BaseStdPressure.PadCount = PadCount;
                BaseStdPressure.WaferCount = WaferCount;
                BaseStdPressure.PadUsedTime = PadUsedTime;
                BaseStdPressure.ModelInfo = ModelInfo_FP;
                SetBaseStdPressureAPC(BaseStdPressure);
                set(handles.pb_SetAsBaseModel, 'Enable', 'on');
                set(handles.pb_SetAsRefModel, 'Enable', 'on');
            else
                [ tempSD_WaferDataFileName ] = GetWaferDataFileNameSD(IndexWafer_SD, TableNo );
                SD_WaferDataFileName = [WorkFolder tempSD_WaferDataFileName];
                if exist(SD_WaferDataFileName, 'file') == 0
                    errordlg(['Error:' tempSD_WaferDataFileName ' does not exist.']);
                    return 
                end
                [ WaferDataName ] = GetWaferDataName( IndexWafer_SD );
                waferdata_SD = load(SD_WaferDataFileName, WaferDataName);
                if ~isfield(waferdata_SD, WaferDataName)
                    errordlg(['Error:' tempSD_WaferDataFileName ' may not match version.']);
                    return 
                end
                SD_WaferData = waferdata_SD.(WaferDataName);
                PoliCondi = SD_WaferData.PoliCondi;
                PreThickData = SD_WaferData.PreThickData;
                PostThickData = SD_WaferData.PostThickData;
                
                if isfield(FP_WaferData, 'SubtractThick')
                    SubtractThick = FP_WaferData.SubtractThick;
                else
                    SubtractThick = zeros(CalcCondi.NumABP, 1);
                end
                
                % CMPモデル(DOE解析用)の読み出し
                GroupName = get(handles.edit_GroupName, 'String');
                [ dmy, dmy, CMPModel ] = GetCMPModelAPC(GroupName, TableNo);
                if ~isempty(CMPModel)
                    CMPModel.GroupName = GroupName;
                end
                
                [ StdPressInfo, KFactor ] = CalcuStdPressure( PoliCondi, PreThickData, PostThickData, CalcCondi, SubtractThick, CMPModel );
                
                if ~isempty(StdPressInfo) && isempty(CMPModel) == isempty(KFactor)
                    ModelInfo.WaferID = SelWaferIDList;
                    ModelInfo.WaferCount = WaferCount;
                    ModelInfo.PadUsedTime = PadUsedTime;
                    ModelInfo.StdPressInfo = StdPressInfo;
                    ModelInfo.CMPModel = CMPModel;
                    ModelInfo.KFactor = KFactor;

                    BaseStdPressure = struct( ...
                        'WaferID', SelWaferIDList{1}, ...
                        'StartTime', StartTime, ...
                        'PadCount', PadCount, ...
                        'WaferCount', WaferCount, ...
                        'PadUsedTime', PadUsedTime, ...
                        'ModelInfo', ModelInfo);
            
                    SetBaseStdPressureAPC(BaseStdPressure);
                    set(handles.pb_SetAsBaseModel, 'Enable', 'on');
                    set(handles.pb_SetAsRefModel, 'Enable', 'on');
                end
            end

            if all(isfield(IniRawThick_FP, {'WaferID', 'ThickUnit', 'NumThickData', 'Thick', 'X_Point', 'Y_Point'})) ...
                    && IniRawThick_FP.NumThickData > 0
                BasePreThick = [];
                BasePreThick.PreThickData = IniRawThick_FP;
                BasePreThick.WaferID = SelWaferIDList{1};
                SetBasePreThickAPC(BasePreThick);
                set(handles.pb_SetAsBaseIniProfile, 'Enable', 'on');
            else
                [ tempSD_WaferDataFileName ] = GetWaferDataFileNameSD(IndexWafer_SD, TableNo );
                SD_WaferDataFileName = [WorkFolder tempSD_WaferDataFileName];
                if exist(SD_WaferDataFileName, 'file') == 0
                    errordlg(['Error:' tempSD_WaferDataFileName ' does not exist.']);
                    return 
                end
                [ WaferDataName ] = GetWaferDataName( IndexWafer_SD );
                tempdata = load(SD_WaferDataFileName, WaferDataName);
                if ~isfield(tempdata, WaferDataName)
                    errordlg(['Error:' tempSD_WaferDataFileName ' may not match version.']);
                    return 
                end
                SD_WaferData = tempdata.(WaferDataName);
                if SD_WaferData.PreThickData.NumThickData>0
                    BasePreThick = struct('PreThickData', SD_WaferData.PreThickData, ...
                        'WaferID', SelWaferIDList{1});
                    SetBasePreThickAPC(BasePreThick);
                    set(handles.pb_SetAsBaseIniProfile, 'Enable', 'on');
                end
            end

            if isfield(ModelInfo_FP, 'WaferID') && numel(ModelInfo_FP.WaferID)>0
                SetReferencedWafer(ModelInfo_FP.WaferID);
                set(handles.pb_ShowReferencedWafer, 'Enable', 'on');
            end
        end
    end
    
    if numel(SelWaferIDList)>=1
        [WaferData] = GetWaferData();
        if ~any(cellfun(@(x) isempty(x), WaferData.RemThickData))
            set(handles.pb_AddToPadLifeModel, 'Enable', 'on');
            set(handles.pb_SendToDoeAnalyzer, 'Enable', 'on');
        end
    end
    
function [handles] = ShowWaferData(handles, WorkFolder, TableNo, SelWaferIDList)
    % SD(StoreData)データファイルの読み出し
    tempFileName_SD = GetTempFileName_SD( TableNo );
    FileName_SD = [WorkFolder tempFileName_SD];
    if exist(FileName_SD, 'file') == 0
        errordlg(['Error:' tempFileName_SD ' does not exist.']);
        return
    end
    
    data_SD = load(FileName_SD, 'WaferID', 'NumStoredData', 'BufSize', 'WaferCount', 'PadUsedTime');
    
    if ~all(isfield(data_SD, {'WaferID', 'NumStoredData', 'BufSize', 'WaferCount', 'PadUsedTime'}))
        errordlg(['Error:' tempFileName_SD ' may not match version.']);
        return
    end
    NumStoredData_SD = data_SD.NumStoredData;
    BufSize_SD = data_SD.BufSize;
    WaferID_SD = data_SD.WaferID(1:min(NumStoredData_SD, BufSize_SD));
    
    [Lia,Locb] = ismember(SelWaferIDList, WaferID_SD);
    IndexSelWafer = Locb(Lia==1);
    WaferCount = data_SD.WaferCount(IndexSelWafer);
    PadUsedTime = data_SD.PadUsedTime(IndexSelWafer);
    
    if isempty(IndexSelWafer)
        return
    end
    
    % FP(FeedbackPressure)データファイルの読み出し
    tempFileName_FP = GetTempFileName_FP( TableNo );
    FileName_FP = [WorkFolder tempFileName_FP];
    if exist(FileName_FP, 'file') ~= 0
        data_FP = load(FileName_FP, 'WaferID', 'NumStoredData', 'BufSize');
        NumStoredData_FP = data_FP.NumStoredData;
        BufSize_FP = data_FP.BufSize;
        WaferID_FP = data_FP.WaferID(1:min(NumStoredData_FP, BufSize_FP));
    else
        WaferID_FP = {};
    end
    
    [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableNo, GetOldDataFolder());
    
    NumWafer = numel(IndexSelWafer);
    WaferID = cell(NumWafer, 1);
    PoliTime = NaN*ones(NumWafer, 1);
    ABP = NaN*ones(NumABP+NumGRP+NumLRP, NumWafer);
    NumPreThickData = NaN*ones(NumWafer, 1);
    NumPostThickData = NaN*ones(NumWafer, 1);
    PreThickness = [];
    PostThickness = [];
    PrePoint = [];
    PostPoint = [];
    ThickUnit = NaN*ones(NumWafer, 1);
    
    RemThickData = cell(NumWafer, 1);
    SubtractThick = NaN*ones(NumABP, NumWafer);
    PredictThickness=cell(NumWafer, 1);
    
    for i_wafer = 1:NumWafer
        [ WaferDataFileName_SD ] = GetWaferDataFileNameSD(IndexSelWafer(i_wafer), TableNo );
        [ WaferDataName_SD ] = GetWaferDataName(IndexSelWafer(i_wafer) );
        
        if exist([WorkFolder WaferDataFileName_SD], 'file') == 0
            errordlg(['Error:' WaferDataFileName_SD ' does not exist.']);
            return
        end
        data = load([WorkFolder WaferDataFileName_SD], WaferDataName_SD); %#ok<NASGU>
        if ~isfield(data, WaferDataName_SD)
            errordlg(['Error:' WaferDataFileName_SD ' may not match version.']);
            return
        end
        WfData_SD = data.(WaferDataName_SD); %#ok<NASGU>
        WaferID{i_wafer} = WfData_SD.WaferID;
        
        PoliTime(i_wafer) = WfData_SD.PoliCondi.PoliTime;
        ABP(:, i_wafer) = [WfData_SD.PoliCondi.ABP; WfData_SD.PoliCondi.GRP; WfData_SD.PoliCondi.LRP];
        PreThickData = WfData_SD.PreThickData;
        PostThickData = WfData_SD.PostThickData;
        
        hasPre = ~isempty(PreThickData) && PreThickData.NumThickData > 0;
        hasPost = ~isempty(PostThickData) && PostThickData.NumThickData > 0;
        
        % =======================================================
        % [LOGIC] OPTIMIZED FILTER
        % Requirement: Must have at least one profile (hasAny).
        %              If not "Remain Mode", must have both (hasAll).
        % =======================================================
        hasAny = hasPre || hasPost;
        hasAll = hasPre && hasPost;
        % Check if we are in "Remain Profile" mode
        ProfileItemNo = get(handles.pum_ProfileItem, 'Value');
        ProfileItems = get(handles.pum_ProfileItem, 'String');
        CurrentProfileItem = ProfileItems{ProfileItemNo};
        isRemainMode = strcmp(CurrentProfileItem, 'Remain Profile');
        
        if ~( hasAny && (isRemainMode || hasAll) )
             continue;
        end
        
        
%         ThickUnit(i_wafer) = PreThickData.ThickUnit;
%         NumPreThickData(i_wafer) = PreThickData.NumThickData;
%         NumPostThickData(i_wafer) = PostThickData.NumThickData;
%         PreThick = PreThickData.Thick;
%         PostThick = PostThickData.Thick;
%         
%         Pre_X_Point = round(PreThickData.X_Point*10)/10;
%         Pre_Y_Point = round(PreThickData.Y_Point*10)/10;
%         Post_X_Point = round(PostThickData.X_Point*10)/10;
%         Post_Y_Point = round(PostThickData.Y_Point*10)/10;
%         
%         if isempty(PrePoint)
%             PrePoint = [Pre_X_Point, Pre_Y_Point];
%             PreThickness = NaN * ones(size(PrePoint, 1), NumWafer);
%             PreThickness(:, i_wafer) = PreThick;
%         else
%             NewPoint = setdiff([Pre_X_Point, Pre_Y_Point], PrePoint, 'rows');
%             if ~isempty(NewPoint)
%                 PrePoint = [PrePoint; NewPoint];
%                 PreThickness = [PreThickness; NaN*ones(size(NewPoint, 1), NumWafer)];
%             end
%             [Lia,Locb] = ismember([Pre_X_Point, Pre_Y_Point], PrePoint, 'rows');
%             PreThickness(Locb(Lia~=0), i_wafer) = PreThick(Lia~=0);
%         end
%         if isempty(PostPoint)
%             PostPoint = [Post_X_Point, Post_Y_Point];
%             PostThickness = NaN * ones(size(PostPoint, 1), NumWafer);
%             PostThickness(:, i_wafer) = PostThick;
%         else
%             NewPoint = setdiff([Post_X_Point, Post_Y_Point], PostPoint, 'rows');
%             if ~isempty(NewPoint)
%                 PostPoint = [PostPoint; NewPoint];
%                 PostThickness = [PostThickness; NaN*ones(size(NewPoint, 1), NumWafer)];
%             end
%             [Lia,Locb] = ismember([Post_X_Point, Post_Y_Point], PostPoint, 'rows');
%             PostThickness(Locb(Lia~=0), i_wafer) = PostThick(Lia~=0);
%         end
%         if ~isempty(PreThickData) && PreThickData.NumThickData>0 && ~isempty(PostThickData) && PostThickData.NumThickData>0
%             RemThickData{i_wafer} = CalcuRemProfile(PreThickData, PostThickData);
%         end
% --- [Get Unit] ---
        if hasPre
            ThickUnit(i_wafer) = PreThickData.ThickUnit;
        elseif hasPost
            ThickUnit(i_wafer) = PostThickData.ThickUnit;
        end

        % --- [Process PRE Data] ---
        % Only run this block if Pre data exists
        if hasPre
            NumPreThickData(i_wafer) = PreThickData.NumThickData;
            PreThick = PreThickData.Thick;
            
            Pre_X_Point = round(PreThickData.X_Point*10)/10;
            Pre_Y_Point = round(PreThickData.Y_Point*10)/10;
            
            if isempty(PrePoint)
                % First time finding Pre data: Initialize matrix
                PrePoint = [Pre_X_Point, Pre_Y_Point];
                PreThickness = NaN * ones(size(PrePoint, 1), NumWafer); 
                PreThickness(:, i_wafer) = PreThick;
            else
                % Update existing list
                NewPoint = setdiff([Pre_X_Point, Pre_Y_Point], PrePoint, 'rows');
                if ~isempty(NewPoint)
                    PrePoint = [PrePoint; NewPoint];
                    PreThickness = [PreThickness; NaN*ones(size(NewPoint, 1), NumWafer)];
                end
                [Lia, Locb] = ismember([Pre_X_Point, Pre_Y_Point], PrePoint, 'rows');
                PreThickness(Locb(Lia~=0), i_wafer) = PreThick(Lia~=0);
            end
        end
        
        % --- [Process POST Data] ---
        % Only run this block if Post data exists
        if hasPost
            NumPostThickData(i_wafer) = PostThickData.NumThickData;
            PostThick = PostThickData.Thick;
            
            Post_X_Point = round(PostThickData.X_Point*10)/10;
            Post_Y_Point = round(PostThickData.Y_Point*10)/10;
            
            if isempty(PostPoint)
                PostPoint = [Post_X_Point, Post_Y_Point];
                PostThickness = NaN * ones(size(PostPoint, 1), NumWafer);
                PostThickness(:, i_wafer) = PostThick;
            else
                NewPoint = setdiff([Post_X_Point, Post_Y_Point], PostPoint, 'rows');
                if ~isempty(NewPoint)
                    PostPoint = [PostPoint; NewPoint];
                    PostThickness = [PostThickness; NaN*ones(size(NewPoint, 1), NumWafer)];
                end
                [Lia, Locb] = ismember([Post_X_Point, Post_Y_Point], PostPoint, 'rows');
                PostThickness(Locb(Lia~=0), i_wafer) = PostThick(Lia~=0);
            end
        end
        
        % --- [Process REMOVAL] ---
        % Only if BOTH exist
        if hasPre && hasPost
            RemThickData{i_wafer} = CalcuRemProfile(PreThickData, PostThickData);
        end
        
        index_FP = find(strcmp(WfData_SD.WaferID, WaferID_FP), 1);        
        if ~isempty(index_FP)
            [ WaferDataFileName_FP ] = GetWaferDataFileNameFP(index_FP, TableNo );
            [ WaferDataName_FP ] = GetWaferDataName(index_FP );
            if exist([WorkFolder WaferDataFileName_FP], 'file') == 0
                errordlg(['Error:' WaferDataFileName_FP ' does not exist.']);
                return
            end
            data = load([WorkFolder WaferDataFileName_FP], WaferDataName_FP); %#ok<NASGU>
            if ~isfield(data, WaferDataName_FP)
                errordlg(['Error:' WaferDataFileName_FP ' may not match version.']);
                return
            end
            WfData_FP = data.(WaferDataName_FP); %#ok<NASGU>
            SubtractThick(:, i_wafer) = WfData_FP.SubtractThick;
            if hasPre && ~isempty(WfData_FP.MidData.PredictRemAmount)
                pre_radius = sqrt(sum(PrePoint.^2, 2));
                [pre_radius, idx] = sort(pre_radius);
                pre_thick = interp1(pre_radius, PreThickness(idx, i_wafer), (1:148)', 'linear', 'extrap');

                % Handle both cell and double
                tmp = WfData_FP.MidData.PredictRemAmount;
                if iscell(tmp)
                    tmp = tmp{1};
                end
                tmp = tmp(:); % Force column vector

                % Calculate the true center radius for each airbag zone
                area_radius = Get_AreaOuterRadius(handles);
                area_radius = area_radius(:); % Ensure column vector
                inner_radius = [0; area_radius(1:end-1)]; % Shift to get inner bounds, R(0) = 0
                true_radius = (area_radius + inner_radius) / 2; % Midpoint of each zone
                
                % Safety check: ensure we can interpolate
                if numel(true_radius) == numel(tmp)
                    % Interpolate tmp into the 1:148 grid using the true_radius
                    tmp_interp = interp1(true_radius, tmp, (1:148)', 'linear', 'extrap');
                elseif numel(tmp) == 148
                    % If tmp is already 148 elements, no interpolation needed
                    tmp_interp = tmp;
                else
                    % Fallback in case of unexpected data size
                    tmp_interp = zeros(148, 1);
                end

                % Store in cell array
                PredictThickness{i_wafer,1} = pre_thick(:) - tmp_interp(:);
            end
        else
            SubtractThick(:, i_wafer) = zeros(NumABP, 1);
            %PredictThickness{i_wafer,1} = [];
        end
    end
    
    WaferData = struct('NumWafer', NumWafer, 'WaferID', {WaferID}, 'WaferCount', WaferCount, 'PadUsedTime', PadUsedTime, ...
        'PoliTime', PoliTime, 'ABP', ABP, ...
        'NumPreThickData', NumPreThickData, 'NumPostThickData', NumPostThickData, ...
        'PrePoint', PrePoint, 'PreThickness', PreThickness, 'PostPoint', PostPoint, 'PostThickness', PostThickness, ...
        'ThickUnit', ThickUnit, 'RemThickData', {RemThickData}, 'SubtractThick', SubtractThick, ...
        'PredictThickness', {PredictThickness});
    SetWaferData(WaferData);
    
    [handles] = UpdateWaferDataGraph(handles);
    
function pum_ProfileItem_Callback(hObject, eventdata)
try
    handles = guidata(gcf);
    StatusComment('');
    ClearWaferDataWindow(handles);
    UpdateWaferDataGraph(handles);
catch
    errordlg('Error happened during updating wafer data.');
end

function [handles] = UpdateWaferDataGraph(handles)
    
    WaferData = GetWaferData();
    if isempty(WaferData)
        return
    end
    ProfileItemNo = get(handles.pum_ProfileItem, 'Value');
    ProfileItems = get(handles.pum_ProfileItem, 'String');
    CurrentProfileItem = ProfileItems{ProfileItemNo};
    
    switch CurrentProfileItem
        case 'Remain Profile'
            if numel(unique(WaferData.ThickUnit)) == 1
                switch unique(WaferData.ThickUnit)
                    case 0
                        strThickUnit = 'A';
                    case 1
                        strThickUnit = 'nm';
                    case 2
                        strThickUnit = 'um';
                    otherwise
                        strThickUnit = '';
                end
            else
                strThickUnit = '';
            end

            % Safely check Pre-profile
            if ~isempty(WaferData.PrePoint)
                Pre_R_Point = sqrt(sum(WaferData.PrePoint.^2,2));
                [Pre_R_Point, index_pre] = sort(Pre_R_Point);
                PreThickness = WaferData.PreThickness(index_pre, :);
            else
                PreThickness = [];
            end
            
            % Safely check Post-profile
            if ~isempty(WaferData.PostPoint)
                Post_R_Point = sqrt(sum(WaferData.PostPoint.^2,2));
                [Post_R_Point, index_post] = sort(Post_R_Point);
                PostThickness = WaferData.PostThickness(index_post, :);
            else
                PostThickness = [];
            end

            h_pre = []; h_post = []; % Initialize empty handles
            for i_wafer =1:WaferData.NumWafer
                if ~isempty(PreThickness)
                    validindex = ~isnan(PreThickness(:,i_wafer));
                    p1 = plot(handles.grp_Profile, Pre_R_Point(validindex), PreThickness(validindex,i_wafer), 'bo-');
                    if isempty(h_pre) && ~isempty(p1), h_pre = p1(1); end % Save first valid handle
                end
                if ~isempty(PostThickness)
                    validindex = ~isnan(PostThickness(:,i_wafer));
                    p2 = plot(handles.grp_Profile, Post_R_Point(validindex), PostThickness(validindex,i_wafer), 'go-');
                    if isempty(h_post) && ~isempty(p2), h_post = p2(1); end % Save first valid handle
                end
            end
            
            % Dynamically build the legend safely
            h_leg = []; str_leg = {};
            if ~isempty(h_pre),  h_leg(end+1) = h_pre;  str_leg{end+1} = 'Initial thickness'; end
            if ~isempty(h_post), h_leg(end+1) = h_post; str_leg{end+1} = 'Remain thickness';  end
            
            if ~isempty(h_leg)
                legend(handles.grp_Profile, h_leg, str_leg, 'location','northoutside','Orientation','horizontal');
            else
                legend(handles.grp_Profile, 'off'); % Hide legend if nothing plotted
            end
            xlabel(handles.grp_Profile,'Radial position [mm]');
            ylabel(handles.grp_Profile,['Thickness [' strThickUnit ']']);
        case 'Removal Profile'
            RemThickData = WaferData.RemThickData;
            NumWafer = numel(RemThickData);
            switch RemThickData{1}.ThickUnit
                case 0
                    strThickUnit = 'A';
                case 1
                    strThickUnit = 'nm';
                case 2
                    strThickUnit = 'um';
                otherwise
                    strThickUnit = '';
            end
            for i_wafer =1:NumWafer
                if ~isempty(RemThickData{i_wafer})
                    NumThickData = RemThickData{i_wafer}.NumThickData;
                    if NumThickData>0
                        X_Point = RemThickData{i_wafer}.X_Point;
                        Y_Point = RemThickData{i_wafer}.Y_Point;
                        RemThick = RemThickData{i_wafer}.Thick;
                        R_Point = sqrt(X_Point.^2+Y_Point.^2);
                        [R_Point, index] = sort(R_Point);
                        RemThick = RemThick(index);
                        validindex = ~isnan(RemThick);
                        plot(handles.grp_Profile, R_Point(validindex), RemThick(validindex), 'go-');
                    end
                end
            end
            legend( handles.grp_Profile,{'Removal thickness'}, 'location','northoutside','Orientation','horizontal');
            xlabel(handles.grp_Profile,'Radial position [mm]');
            ylabel(handles.grp_Profile,['Thickness [' strThickUnit ']']);
        case 'Rate Profile'
            RemThickData = WaferData.RemThickData;
            PoliTime = WaferData.PoliTime/60; %Unit is minute
            NumWafer = numel(RemThickData);
            switch RemThickData{1}.ThickUnit
                case 0
                    strThickUnit = 'A';
                case 1
                    strThickUnit = 'nm';
                case 2
                    strThickUnit = 'um';
                otherwise
                    strThickUnit = '';
            end
            for i_wafer =1:NumWafer
                if ~isempty(RemThickData{i_wafer})
                    NumThickData = RemThickData{i_wafer}.NumThickData;
                    if NumThickData>0
                        X_Point = RemThickData{i_wafer}.X_Point;
                        Y_Point = RemThickData{i_wafer}.Y_Point;
                        RemThick = RemThickData{i_wafer}.Thick;
                        R_Point = sqrt(X_Point.^2+Y_Point.^2);
                        [R_Point, index] = sort(R_Point);
                        RemRate = RemThick(index)./PoliTime(i_wafer);
                        validindex = ~isnan(RemRate);
                        plot(handles.grp_Profile, R_Point(validindex), RemRate(validindex), 'go-');
                    end
                end
            end
            legend( handles.grp_Profile,{'Removal Rate'}, 'location','northoutside','Orientation','horizontal');
            xlabel(handles.grp_Profile,'Radial position [mm]');
            ylabel(handles.grp_Profile,['Removal Rate [' strThickUnit ']/min']);
        case 'Model Profile'
            RemThickData = WaferData.RemThickData;
            PoliTime = WaferData.PoliTime/60; %Unit is minute
            NumWafer = numel(RemThickData);
            switch RemThickData{1}.ThickUnit
                case 0
                    strThickUnit = 'A';
                case 1
                    strThickUnit = 'nm';
                case 2
                    strThickUnit = 'um';
                otherwise
                    strThickUnit = '';
            end
            for i_wafer =1:NumWafer
                if ~isempty(RemThickData{i_wafer})
                    NumThickData = RemThickData{i_wafer}.NumThickData;
                    if NumThickData>0
                        X_Point = RemThickData{i_wafer}.X_Point;
                        Y_Point = RemThickData{i_wafer}.Y_Point;
                        RemThick = RemThickData{i_wafer}.Thick;
                        R_Point = sqrt(X_Point.^2+Y_Point.^2);
                        [R_Point, index] = sort(R_Point);
                        RemRate = RemThick(index)./PoliTime(i_wafer);
                        validindex = ~isnan(RemRate);
                        plot(handles.grp_Profile, R_Point(validindex), RemRate(validindex), 'go-');
                    end
                end
            end
            legend( handles.grp_Profile,{'Removal Rate'}, 'location','northoutside','Orientation','horizontal');
            xlabel(handles.grp_Profile,'Radial position [mm]');
            ylabel(handles.grp_Profile,['Removal Rate [' strThickUnit ']/min']);
        case 'Predict Profile'
            if numel(unique(WaferData.ThickUnit)) == 1
                switch unique(WaferData.ThickUnit)
                    case 0
                        strThickUnit = 'A';
                    case 1
                        strThickUnit = 'nm';
                    case 2
                        strThickUnit = 'um';
                    otherwise
                        strThickUnit = '';
                end
            else
                strThickUnit = '';
            end

            % 1. Safely handle PostPoint if missing
            if ~isempty(WaferData.PostPoint)
                Post_R_Point = sqrt(sum(WaferData.PostPoint.^2,2));
                [Post_R_Point, index_post] = sort(Post_R_Point);
                PostThickness = WaferData.PostThickness(index_post, :);
            else
                Post_R_Point = [];
                PostThickness = [];
            end
            h_pred = []; h_post = []; % Initialize empty handles
            for i_wafer =1:WaferData.NumWafer
                if ~isempty(WaferData.PredictThickness) && ~isempty(WaferData.PredictThickness{i_wafer})
                    p1 = plot(handles.grp_Profile, 1:1:148, WaferData.PredictThickness{i_wafer}, 'b-');
                    if isempty(h_pred) && ~isempty(p1), h_pred = p1(1); end % Save first valid handle
                end
                
                if ~isempty(PostThickness)
                    validindex = ~isnan(PostThickness(:,i_wafer));
                    p2 = plot(handles.grp_Profile, Post_R_Point(validindex), PostThickness(validindex,i_wafer), 'go');
                    if isempty(h_post) && ~isempty(p2), h_post = p2(1); end % Save first valid handle
                end
            end
            
            % Dynamically build the legend safely
            h_leg = []; str_leg = {};
            if ~isempty(h_pred), h_leg(end+1) = h_pred; str_leg{end+1} = 'Predict thickness'; end
            if ~isempty(h_post), h_leg(end+1) = h_post; str_leg{end+1} = 'Remain thickness';  end
            
            if ~isempty(h_leg)
                legend(handles.grp_Profile, h_leg, str_leg, 'location','northoutside','Orientation','horizontal');
            else
                legend(handles.grp_Profile, 'off');
            end
            xlabel(handles.grp_Profile,'Radial position [mm]');
            ylabel(handles.grp_Profile,['Thickness [' strThickUnit ']']);
    end
    % Feature:Show_Airbag_Area
    if  ~strcmp(getUserLevel(),'User')
        [AreaOuterRadius] = Get_AreaOuterRadius(handles);
        yLimits = get(handles.grp_Profile, 'YLim');
        hold on;
        for i = 1:numel(AreaOuterRadius)
            plot(handles.grp_Profile, ...
                [AreaOuterRadius(i) AreaOuterRadius(i)], yLimits, ...
                'r--', 'HandleVisibility', 'off','Tag','ShowAreaBondary');
        end
        hold off;
    end
    % Feature:Show_Airbag_Area
    % --- Feature: Dynamic_X_Grid_Control ---
    if ~isempty(handles.grp_Profile)
        % 1. Get the current X-axis limits after auto-scale or manual input
        x_lim = get(handles.grp_Profile, 'XLim');
        x_width = x_lim(2) - x_lim(1);
        
        % 2. Determine the spacing based on the span of the X-axis
        if x_width <= 20
            x_spacing = 1;      % Narrow range (e.g., 130-140): Grid every 1 unit
        elseif x_width <= 100
            x_spacing = 5;      % Medium range: Grid every 5 units
        elseif x_width <= 200
            x_spacing = 10;     % Large range (e.g., 0-150): Grid every 10 units
        else
            x_spacing = 50;     % Very large range: Grid every 50 units
        end
        
        % 3. Calculate tick positions aligned to the spacing
        % ceil/floor ensures ticks land on clean integers
        first_tick = ceil(x_lim(1) / x_spacing) * x_spacing;
        last_tick = floor(x_lim(2) / x_spacing) * x_spacing;
        new_x_ticks = first_tick : x_spacing : last_tick;
        
        % 4. Apply ticks to axes (Grid lines follow the Ticks automatically)
        set(handles.grp_Profile, 'XTick', new_x_ticks);
        set(handles.grp_Profile, 'XGrid', 'on');
    end
    % --- End Feature ---
    grid(handles.grp_Profile, 'on');
    handles.hLine1 = handles.grp_Profile;
    handles.hLine2 = [];

function ClearWaferData()
    funcWaferData(0);
    
function SetWaferData(in_WaferData)
    funcWaferData(1, in_WaferData);
    
function [out_WaferData] = GetWaferData()
    [out_WaferData] = funcWaferData(2);
    
function [out_WaferData] = funcWaferData(in_mode, in_WaferData)
    persistent p_WaferData
    
    out_WaferData = [];
    
    if ~isstruct(p_WaferData)
        p_WaferData = [];
    end
    
    switch in_mode
        case 0
            p_WaferData = [];
        case 1 % SetWaferData
            p_WaferData = in_WaferData;
        case 2 % GetWaferData
            out_WaferData = p_WaferData;
    end

function ClearWaferDataWindow(handles)
    cla(handles.grp_Profile, 'reset');
    hold(handles.grp_Profile, 'on');
    
function pb_ExportWaferData_Callback(hObject, eventdata)     
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder,'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    TableStr = GetTableStr();
    OldDataFolder = GetOldDataFolder();
    groupname = get(handles.edit_GroupName, 'String');

    WaferData = GetWaferData();
    if WaferData.NumWafer==0
        return
    end
    
    [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableStr, OldDataFolder);
    strWaferID = ',WaferID';
    strWaferCount = ',WaferCount';
    strPadUsedTime = ',Pad Used Time[s]';
    strPoliTime = ',Process Time[s]';
    strABP = cell(NumABP+NumGRP+NumLRP, 1);
    for i_abp = 1:NumABP
        strABP{i_abp} = [',A' num2str(i_abp) 'P[hPa]'];
    end
    for i_abp = 1:NumGRP
        strABP{NumABP+i_abp} = [',' GetGrpName(i_abp, TableStr, OldDataFolder) '[hPa]'];
    end
    for i_abp = 1:NumLRP
        strABP{NumABP+NumGRP+i_abp} = [',' GetLrpName(i_abp, TableStr, OldDataFolder) '[hPa]'];
    end
    strLabelThick =  'X Coordinate[mm],Y Coordinate[mm]';
    
    for i_wf = 1:WaferData.NumWafer
        strWaferID = [strWaferID ',' WaferData.WaferID{i_wf} ]; 
        strLabelThick = [strLabelThick ',' WaferData.WaferID{i_wf} ];
        strWaferCount = [strWaferCount ',' num2str(WaferData.WaferCount(i_wf))];
        strPadUsedTime = [strPadUsedTime ',' num2str(WaferData.PadUsedTime(i_wf)) ];
        strPoliTime = [strPoliTime ',' num2str(WaferData.PoliTime(i_wf))];
        for i_abp =1:NumABP+NumGRP+NumLRP
            strABP{i_abp} = [strABP{i_abp} ',' num2str(WaferData.ABP(i_abp,i_wf))];
        end
    end
    
    [fname,dpath, FilterIndex] = uiputfile('*.csv','Save Wafer Data', [DataFolder '\WaferData_Table' TableStr '_' groupname]);
    if FilterIndex~=0
        [fp] = fopen([dpath fname], 'w');
        if fp < 0
            errordlg('Error: File cannot open.');
            return
        end
        
        fprintf(fp, ['Table,' TableStr '\r\n']);
        fprintf(fp, ['Group Name,' groupname '\r\n']);
        fprintf(fp, '\r\n');
        
        fprintf(fp, 'Process Conditions \r\n');
        fprintf(fp, [strWaferID '\r\n']);
        fprintf(fp, [strWaferCount '\r\n']);
        fprintf(fp, [strPadUsedTime '\r\n']);
        fprintf(fp, [strPoliTime '\r\n']);
        for i_abp = 1:NumABP+NumGRP+NumLRP
            fprintf(fp, [strABP{i_abp} '\r\n']);
        end    
        fprintf(fp, '\r\n');
        fprintf(fp, 'Initial thickness\r\n');
        fprintf(fp, [strLabelThick '\r\n']);
        
        fclose(fp);
        % Safely write Pre-profile
        if ~isempty(WaferData.PrePoint)
            dlmwrite([dpath fname],[WaferData.PrePoint WaferData.PreThickness],'-append');
        end
        
        [fp] = fopen([dpath fname], 'a');
        if fp < 0
            errordlg('Error: File cannot open.');
            return
        end
        fprintf(fp, '\r\n');
        fprintf(fp, 'Remain thickness\r\n');
        fprintf(fp, [strLabelThick '\r\n']);
        fclose(fp);
        
        % Safely write Post-profile
        if ~isempty(WaferData.PostPoint)
            dlmwrite([dpath fname],[WaferData.PostPoint WaferData.PostThickness],'-append');
        end
        StatusComment(['Wafer data was exported to ' fname '.']);
    end    
catch
    errordlg('Error happened during exporting wafer data.');
end
    
function pb_SetAsBaseModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    BaseStdPressure = GetBaseStdPressureAPC();
    BaseStdPressure.UpdateDate = datestr(now,'yyyymmddHHMMSSFFF');
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end       
    
    [ Err, Warn, CMPModel ] = GetCMPModelAPC(GroupName, TableNo);
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling GetCMPModelAPC function.');
        return
    end
    if ~isempty(CMPModel)
        if isempty(BaseStdPressure) || isempty(BaseStdPressure.ModelInfo) || isempty(BaseStdPressure.ModelInfo.CMPModel)
            errordlg('Cannot set as BaseModel, because the model data does not have arealess model info.');
            return
        end
    end
    
    [ Err, Warn ] = SetBaseStdPressure( GroupName, BaseStdPressure, TableNo );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetBaseStdPressure function.');
        return
    end    
    StatusComment('Model data of this wafer was set as a base model');
catch
    errordlg('Error happened during setting base model.');
end

function pb_SetAsRefModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    RefStdPressure = cell(5,1);
    for iRefData = 1:5
        [ Err, Warn, tempRefStdPressure ] = GetRefStdPressure(GroupName, iRefData, TableNo);
        if Err == 0 && Warn == 0 && ~isempty(tempRefStdPressure)
            RefStdPressure{iRefData} = tempRefStdPressure;
        end
    end
    
    [Result, RefModelNo] = RegisterReferenceModel('RefStdPressure', RefStdPressure);
    if strcmp(Result, 'Adapt')
        RefStdPressure = GetBaseStdPressureAPC();
        RefStdPressure.UpdateDate = datestr(now,'yyyymmddHHMMSSFFF');
        [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
        if Err ~= 0 || Warn ~= 0
            errordlg('Error happened during calling SetWorkFolder function.');
            return
        end       
        
        [ Err, Warn, CMPModel ] = GetCMPModelAPC(GroupName, TableNo);
        if Err ~= 0 || Warn ~= 0
            errordlg('Error happened during calling GetCMPModelAPC function.');
            return
        end
        if ~isempty(CMPModel)
            if isempty(RefStdPressure) || isempty(RefStdPressure.ModelInfo) || isempty(RefStdPressure.ModelInfo.CMPModel)
                errordlg('Cannot set as RefModel, because the model data does not have arealess model info.');
                return
            end
        end
        
        [ Err, Warn ] = SetRefStdPressure( GroupName, RefStdPressure, RefModelNo, TableNo );
        if Err ~= 0 || Warn ~= 0
            errordlg('Error happened during calling SetRefStdPressure function.');
            return
        end    
        StatusComment('Model data of this wafer was set as a reference model');
    else
        StatusComment('Reference model setting was canceled');
    end
catch
    errordlg('Error happened during setting reference model.');
end

function pb_AddToPadLifeModel_Callback(hObject, eventdata)
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [WaferData] = GetWaferData();
    
    [ SD_FileName ] = GetTempFileName_SD( TableNo );
    SD_FileName = [WorkFolder, SD_FileName];
    if exist(SD_FileName, 'file') ~= 0
        data = load(SD_FileName, 'CalcCondi');
        if isfield(data, 'CalcCondi');
            CalcCondi = data.CalcCondi;
        end
    else
        errordlg('Error happened during loading calculation conditions.');
        return
    end
    
    [ Err, Warn ] = AddPadLifeModelData( GroupName, WaferData, CalcCondi, TableNo );
    if Err == -1
        StatusComment('New PadLifeModel can not add because the NaN exist.');    
    elseif Err~=0 || Warn~=0
        StatusComment('Error happend during updating PadLifeModel');    
    else
        StatusComment('PadLifeModel was updated');
    end

function [ Err, Warn ] = AddPadLifeModelData( GroupName, ModelData, CalcCondi, TableNumber )
%ADDPADLIFEMODELDATA この関数の概要をここに記述
%   詳細説明をここに記述

    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(GroupName, TableNumber);
    if Err~=0 || Warn~=0
        return
    end
    
    if isempty(PadLifeModel)
        PadLifeModel.NumWaferData = 0;
        PadLifeModel.WaferID = {};
        PadLifeModel.UpdateDate = {};
        PadLifeModel.PadUsedTime = [];
        PadLifeModel.WaferCount = [];
        PadLifeModel.PoliCondi = {};
        PadLifeModel.ThickData = {};
    end

    NumWaferData = PadLifeModel.NumWaferData;
    WaferID = PadLifeModel.WaferID;
    UpdateDate = PadLifeModel.UpdateDate;
    PadUsedTime = PadLifeModel.PadUsedTime;
    WaferCount = PadLifeModel.WaferCount;
    PoliCondi = PadLifeModel.PoliCondi;
    ThickData = PadLifeModel.ThickData;

    NumModelData = ModelData.NumWafer;

    nArea = CalcCondi.NumABP;
    AreaInnerRadius = CalcCondi.AreaInnerRadius;
    AreaOuterRadius = CalcCondi.AreaOuterRadius;
    
    strUpdateDate = datestr(now,'yyyymmddHHMMSSFFF');
    for iModelData = 1:NumModelData
        if ~isempty(ModelData.RemThickData{iModelData})
            NumWaferData = NumWaferData+1;
            WaferID = [WaferID; ModelData.WaferID{iModelData}];
            UpdateDate = [UpdateDate; strUpdateDate];
            PadUsedTime = [PadUsedTime; ModelData.PadUsedTime(iModelData)];
            WaferCount = [WaferCount; ModelData.WaferCount(iModelData)];
            PoliCondi = [PoliCondi; struct('ABP', ModelData.ABP(:, iModelData))];
            PoliTime = ModelData.PoliTime(iModelData);
            RemThickData = ModelData.RemThickData{iModelData};
            SubtractThick = ModelData.SubtractThick(:, iModelData);
            
            ThickUnit = RemThickData.ThickUnit;
            RemThick = RemThickData.Thick;
            X_Point = RemThickData.X_Point;
            Y_Point = RemThickData.Y_Point;
            R_Point = sqrt(X_Point.^2+Y_Point.^2);
            
            for iArea = 1:nArea
                index = (R_Point>=AreaInnerRadius(iArea) & R_Point<AreaOuterRadius(iArea));
                RemThick(index) = RemThick(index) - SubtractThick(iArea);
            end
            index = (R_Point>=AreaOuterRadius(nArea));
            RemThick(index) = RemThick(index) - SubtractThick(nArea);
            
            [R_Point, ia, ic] = unique(R_Point);
            RemRate = NaN * ones(numel(R_Point), 1);
            for iPt = 1:numel(R_Point)
                RemRate(iPt) = mean(RemThick(ic==iPt))*60/PoliTime;
            end
            if NumWaferData>1
                Model_R_Point = ThickData{1}.R_Point;
                % because interp1 cannot check with outer point, the NaN record in PadLifeModel
                % Make sure the lower bound is fix
                if R_Point(1)>Model_R_Point(1)
                    R_Point = [Model_R_Point(1);R_Point;];
                    RemRate = [RemRate(1);RemRate;];
                end
                % Make sure the upper bound is fix
                if R_Point(end)<Model_R_Point(end)
                    R_Point = [R_Point;Model_R_Point(end);];
                    RemRate = [RemRate;RemRate(end);];
                end
                RemRate = interp1(R_Point, RemRate, Model_R_Point);
                R_Point = Model_R_Point;
            end
            
            NumThickData = numel(R_Point);
            ThickData = [ThickData; struct('ThickUnit', ThickUnit, 'NumThickData', NumThickData, ...
                'R_Point',R_Point, 'RemRate', RemRate)]; %#ok<AGROW>
        end
    end

    [WaferCount, index] = sort(WaferCount);
    WaferID = WaferID(index);
    UpdateDate = UpdateDate(index);
    PadUsedTime = PadUsedTime(index);
    PoliCondi = PoliCondi(index);
    ThickData = ThickData(index);

    PadLifeModel.NumWaferData = NumWaferData;
    PadLifeModel.WaferID = WaferID;
    PadLifeModel.UpdateDate = UpdateDate;
    PadLifeModel.PadUsedTime = PadUsedTime;
    PadLifeModel.WaferCount = WaferCount;
    PadLifeModel.PoliCondi = PoliCondi;
    PadLifeModel.ThickData = ThickData;
    % Need to do something that same data should be removed.
    [PadLifeModel]=removeDuplicatePadLifeModels(PadLifeModel);
    %
    [ Err, Warn ] = SetPadLifeModel( GroupName, PadLifeModel, TableNumber );    
    
function pb_SetAsBaseIniProfile_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    BasePreThick = GetBasePreThickAPC();
    BasePreThick.UpdateDate = datestr(now,'yyyymmddHHMMSSFFF');
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end 
    [ Err, Warn ] = SetBasePreThick( GroupName, BasePreThick, TableNo );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetBasePreThick function.');
        return
    end 
    StatusComment('Pre-profile of this wafer was set as a base pre-profile');
catch
    errordlg('Error happened during setting base pre-profile.');
end
   
function pb_SendToDoeAnalyzer_Callback(hObject, eventdata)
try
    StatusComment('');
    ActivateDOEAnalyzer();
catch ME
    errordlg('Error happened during activating DOEAnalyzer.');
end

function ActivateDOEAnalyzer()
    handles =guidata(gcf);
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if exist(DataFolder, 'dir')==0
        mkdir(DataFolder);
    end
    
    TableNo = GetTableNo();
    OldDataFolder = GetOldDataFolder();
    [abnum, grpnum, lrpnum] = GetAirbagNum(TableNo, OldDataFolder);
    
    if abnum==0
        return
    end
    
    HeadInfo.NumAirBag = abnum;
    HeadInfo.NumGRP = grpnum;
    HeadInfo.NumLRP = lrpnum;

    WaferData = GetWaferData();
    
    if ~isempty(WaferData) 
        tempThickUnit = WaferData.ThickUnit;
        uniqThickUnit = unique(tempThickUnit);
        if numel(uniqThickUnit) == 1
            ThickUnit = uniqThickUnit;
        else
            errordlg('Error: Thickness unit must be same for all wafers.');
            return
        end
            
        DoeData_Condi = WaferData.ABP;
        DoeData_Label = WaferData.WaferID;
        DoeData_PressName = cell(abnum + grpnum + lrpnum, 1);
        for i_ab=1:abnum
            DoeData_PressName{i_ab} = ['ABP' num2str(i_ab)];
        end
        for i_grp=1:grpnum
            DoeData_PressName{i_grp+abnum} = GetGrpName(i_grp, TableNo, OldDataFolder);
        end
        for i_lrp=1:lrpnum
            DoeData_PressName{i_lrp+abnum+grpnum} = GetLrpName(i_lrp, TableNo, OldDataFolder);
        end

        PoliTime = WaferData.PoliTime;
        PrePoint = WaferData.PrePoint;
        PreThickness = WaferData.PreThickness;
        PostPoint = WaferData.PostPoint;
        PostThickness = WaferData.PostThickness;
        
        % PreThicknessの変換
        [PreRadius, PreThickness] = ConvertThicknessTable(PrePoint, PreThickness);
        if isempty(PreRadius), return, end
        
        % PostThicknessの変換
        [PostRadius, PostThickness] = ConvertThicknessTable(PostPoint, PostThickness);
        if isempty(PreRadius), return, end
        
        DoeData_Radius = PreRadius;
        if ~isequal(PreRadius, PostRadius)
            NumData = size(PreThickness, 2);
            tempPostThickness = NaN * ones(size(PreThickness));
            for i_data = 1:NumData
                tempPostThickness(:, i_data) = interp1(PostRadius, PostThickness(:, i_data), PreRadius);
                if PreRadius(1)<PostRadius(1)
                    tempPostThickness(PreRadius<PostRadius(1), i_data) = PostThickness(1, i_data);
                end
                if PreRadius(end)>PostRadius(end)
                    tempPostThickness(PreRadius>PostRadius(end), i_data) = PostThickness(end, i_data);
                end
            end
            
            PostThickness = tempPostThickness;
        end
        DoeData_RR = (PreThickness-PostThickness)*diag(60./PoliTime);
        
        DoeData = struct('Condi', DoeData_Condi, ...
            'Label', {DoeData_Label}, ...
            'PressName', {DoeData_PressName}, ...
            'Radius', DoeData_Radius, ...
            'RR', DoeData_RR);
        
    else
        DoeData = [];
        ThickUnit = GetThickUnit();
    end
    
    if isempty(DoeData)
        DOEAnalyzer('Title', 'DOE Analyzer', 'OpeMode', 'apc', ...
            'WorkFolder', DataFolder, 'headinfo', HeadInfo);
    else
        DOEAnalyzer('Title', 'DOE Analyzer', 'OpeMode', 'apc', ...
            'WorkFolder', DataFolder, 'headinfo', HeadInfo, 'ThickUnit', ThickUnit, ...
            'DoeData', DoeData);   
    end

function [Radius, out_Thickness] = ConvertThicknessTable(Point, Thickness)    
    Radius = [];
    out_Thickness = [];

    [NumPoint, NumData] = size(Thickness);

    [uniqRadius, ia, ic] = unique(sqrt(sum(Point.^2, 2)));
    if numel(ia) == numel(ic)
        uniqThickness = Thickness(ia, :);
    else
        uniqThickness = NaN * ones(numel(uniqRadius), NumData);
        for i_data = 1:NumData
            for index = 1:numel(uniqRadius)
                tempThick = Thickness(ic==index, i_data);
                if ~all(isnan(tempThick))
                    uniqThickness(index, i_data) = mean(tempThick(~isnan(tempThick)));
                end
            end
        end
    end

    NaNIndex = find(any(isnan(uniqThickness),1));
    for i_nanindex = NaNIndex
        tempThick = uniqThickness(:, i_nanindex);
        if all(isnan(tempThick))
            return
        end
        tempThick = interp1(uniqRadius(~isnan(tempThick)), tempThick(~isnan(tempThick)), uniqRadius);
        startindex = find(~isnan(tempThick), 1);
        endindex = find(~isnan(tempThick), 1, 'last');
        if startindex>1
            tempThick(1:startindex-1) = tempThick(startindex);
        end
        if endindex<numel(tempThick)
            tempThick(endindex+1:end) = tempThick(endindex);
        end
        uniqThickness(:, i_nanindex) = tempThick;
    end
    
    Radius = uniqRadius;
    out_Thickness = uniqThickness;
    
function pb_ShowReferencedWafer_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    ReferencedWafer = GetReferencedWafer();
    [indx,tf] = listdlg('PromptString','List of referenced wafers.',...
    'SelectionMode','single','ListString',ReferencedWafer);
    if tf == 1 && numel(indx) == 1
        TableNo = GetTableNo();
        RefWaferID = ReferencedWafer{indx};
        WorkFolder = get(handles.edt_WorkFolder, 'String');
        if ~any(strcmp(WorkFolder(end), {'\', '/'}))
            WorkFolder = [WorkFolder '\'];
        end
        CurrFolderIndx =  get(handles.pum_OldDataFolder, 'Value');
        FolderNameList = get(handles.pum_OldDataFolder, 'String');
        for i_dir = CurrFolderIndx:numel(FolderNameList)
            FolderName = FolderNameList{i_dir};
            if strcmp(FolderName, 'Current')
                FolderName = WorkFolder;
            else
                FolderName = [WorkFolder 'OldData' num2str(TableNo) '\' FolderName '\'];
            end
            if exist(FolderName, 'dir') ~= 0
                FileName_SD = GetTempFileName_SD( TableNo );
                FileName_SD = [FolderName FileName_SD];
                if exist(FileName_SD, 'file') == 0
                    continue
                end
                data_SD = load(FileName_SD, 'NumStoredData', 'BufSize', 'GroupName', 'WaferID', 'ValidFlg');
                [Lia,Locb] = ismember(RefWaferID, data_SD.WaferID(1:min(data_SD.NumStoredData, data_SD.BufSize)));
                if Lia == 1
                    if data_SD.ValidFlg(Locb) == 1
                        set(handles.pum_OldDataFolder, 'Value', i_dir);
                        UpdateWaferList();
                        menuWaferList = get(handles.lb_WaferList, 'String');
                        valWaferList = find(strcmp(menuWaferList,RefWaferID));
                        if ~isempty(valWaferList)
                            set(handles.lb_WaferList, 'Value', valWaferList);
                            UpdateWindow();
                            return
                        end
                    else
                        return
                    end
                end
            end
        end
        StatusComment('Data of referenced wafer does not remain.');
    end
catch
    errordlg('Error happened during showing referenced wafer list.');
end

% Wafer描画表示パネルをクリア    
function ClearWaferInformation(handles)    
    [MaxNumABP, MaxNumGRP, MaxNumLRP] = GetAirbagNum();
    [NumABP, NumGRP, NumLRP] = GetAirbagNum(GetTableNo(), GetOldDataFolder());
    %[NumABP, NumGRP, NumLRP] = GetAirbagNum();
    
    set(handles.edit_Time, 'String', '');
%     for i_abp=1:NumABP
%         set(handles.(['edit_ABP' num2str(i_abp)]), 'String', '');
%     end
%     for i_abp=1:NumGRP
%         set(handles.(['edit_GRP' num2str(i_abp)]), 'String', '');
%     end
%     for i_abp=1:NumLRP
%         set(handles.(['edit_LRP' num2str(i_abp)]), 'String', '');
%     end
    
    for i_abp = 1:MaxNumABP
        if i_abp <= NumABP && strcmp(get(handles.(['txt_ABP' num2str(i_abp)]), 'Visible'), 'off')
            set(handles.(['txt_ABP' num2str(i_abp)]), 'Visible', 'on');
            set(handles.(['edit_ABP' num2str(i_abp)]), 'Visible', 'on');
        elseif i_abp > NumABP && strcmp(get(handles.(['txt_ABP' num2str(i_abp)]), 'Visible'), 'on')
            set(handles.(['txt_ABP' num2str(i_abp)]), 'Visible', 'off');
            set(handles.(['edit_ABP' num2str(i_abp)]), 'Visible', 'off');
        end
        set(handles.(['edit_ABP' num2str(i_abp)]), 'String', '');
    end
    for i_abp = 1:MaxNumGRP
        if i_abp <= NumGRP && strcmp(get(handles.(['txt_GRP' num2str(i_abp)]), 'Visible'), 'off')
            set(handles.(['txt_GRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+i_abp), 2.1, 7, 1.3]);
            set(handles.(['edit_GRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+i_abp), 0.5, 7, 1.6]);
        elseif i_abp <= NumGRP
            set(handles.(['txt_GRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+i_abp), 2.1, 7, 1.3]);
            set(handles.(['edit_GRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+i_abp), 0.5, 7, 1.6]);
        elseif i_abp > NumGRP && strcmp(get(handles.(['txt_GRP' num2str(i_abp)]), 'Visible'), 'on')
            set(handles.(['txt_GRP' num2str(i_abp)]), 'Visible', 'off');
            set(handles.(['edit_GRP' num2str(i_abp)]), 'Visible', 'off');
        end
        set(handles.(['edit_GRP' num2str(i_abp)]), 'String', '');
    end    
    for i_abp = 1:MaxNumLRP
        if i_abp <= NumLRP && strcmp(get(handles.(['txt_LRP' num2str(i_abp)]), 'Visible'), 'off')
            set(handles.(['txt_LRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+NumGRP+i_abp), 2.1, 7, 1.3]);
            set(handles.(['edit_LRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+NumGRP+i_abp), 0.5, 7, 1.6]);
        elseif i_abp <= NumLRP
            set(handles.(['txt_LRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+NumGRP+i_abp), 2.1, 7, 1.3]);
            set(handles.(['edit_LRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+NumGRP+i_abp), 0.5, 7, 1.6]);
        elseif i_abp > NumLRP && strcmp(get(handles.(['txt_LRP' num2str(i_abp)]), 'Visible'), 'on')
            set(handles.(['txt_LRP' num2str(i_abp)]), 'Visible', 'off');
            set(handles.(['edit_LRP' num2str(i_abp)]), 'Visible', 'off');
        end
        set(handles.(['edit_LRP' num2str(i_abp)]), 'String', '');
    end
    
    set(handles.val_WaferData_CtrlJobID, 'String', '');
    set(handles.val_WaferData_ProcessJobID, 'String', '');
    set(handles.val_WaferData_SubstrateID, 'String', '');
    set(handles.val_WaferData_LotID, 'String', '');
    set(handles.val_WaferData_StartTime, 'String', '');
    set(handles.val_WaferData_EndTime, 'String', '');

    set(handles.val_WaferData_PreMean, 'String', '');
    set(handles.unit_WaferData_PreMean, 'String', '');

    set(handles.val_WaferData_PreRange, 'String', '');
    set(handles.unit_WaferData_PreRange, 'String', '');

    set(handles.val_WaferData_PreSigma, 'String', '');
    set(handles.unit_WaferData_PreSigma, 'String', '');

    set(handles.val_WaferData_PostMean, 'String', '');
    set(handles.unit_WaferData_PostMean, 'String', '');

    set(handles.val_WaferData_PostRange, 'String', '');
    set(handles.unit_WaferData_PostRange, 'String', '');

    set(handles.val_WaferData_PostSigma, 'String', '');
    set(handles.unit_WaferData_PostSigma, 'String', '');
    
    set(handles.val_WaferData_RemMean, 'String', '');
    set(handles.unit_WaferData_RemMean, 'String', '');

    set(handles.val_WaferData_RemRange, 'String', '');
    set(handles.unit_WaferData_RemRange, 'String', '');

    set(handles.val_WaferData_RemSigma, 'String', '');
    set(handles.unit_WaferData_RemSigma, 'String', '');
    
    set(handles.val_WaferData_RateMean, 'String', '');
    set(handles.unit_WaferData_RateMean, 'String', '');

    set(handles.val_WaferData_RateRange, 'String', '');
    set(handles.unit_WaferData_RateRange, 'String', '');

    set(handles.val_WaferData_RateSigma, 'String', '');
    set(handles.unit_WaferData_RateSigma, 'String', '');
    
function ShowWaferInformation(handles, WorkFolder, TableNo, WaferIDList)  
%     [MaxNumABP, MaxNumGRP, MaxNumLRP] = GetAirbagNum();
    [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableNo, GetOldDataFolder());

%     for i_abp = 1:MaxNumABP
%         if i_abp <= NumABP && strcmp(get(handles.(['txt_ABP' num2str(i_abp)]), 'Visible'), 'off')
%             set(handles.(['txt_ABP' num2str(i_abp)]), 'Visible', 'on');
%             set(handles.(['edit_ABP' num2str(i_abp)]), 'Visible', 'on');
%         elseif i_abp > NumABP && strcmp(get(handles.(['txt_ABP' num2str(i_abp)]), 'Visible'), 'on')
%             set(handles.(['txt_ABP' num2str(i_abp)]), 'Visible', 'off');
%             set(handles.(['edit_ABP' num2str(i_abp)]), 'Visible', 'off');
%         end
%     end
%     for i_abp = 1:MaxNumGRP
%         if i_abp <= NumGRP && strcmp(get(handles.(['txt_GRP' num2str(i_abp)]), 'Visible'), 'off')
%             set(handles.(['txt_GRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+i_abp), 2.1, 7, 1.3]);
%             set(handles.(['edit_GRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+i_abp), 0.5, 7, 1.6]);
%         elseif i_abp <= NumGRP
%             set(handles.(['txt_GRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+i_abp), 2.1, 7, 1.3]);
%             set(handles.(['edit_GRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+i_abp), 0.5, 7, 1.6]);
%         elseif i_abp > NumGRP && strcmp(get(handles.(['txt_GRP' num2str(i_abp)]), 'Visible'), 'on')
%             set(handles.(['txt_GRP' num2str(i_abp)]), 'Visible', 'off');
%             set(handles.(['edit_GRP' num2str(i_abp)]), 'Visible', 'off');
%         end
%     end    
%     for i_abp = 1:MaxNumLRP
%         if i_abp <= NumLRP && strcmp(get(handles.(['txt_LRP' num2str(i_abp)]), 'Visible'), 'off')
%             set(handles.(['txt_LRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+NumGRP+i_abp), 2.1, 7, 1.3]);
%             set(handles.(['edit_LRP' num2str(i_abp)]), 'Visible', 'on', 'Position', [1+8*(NumABP+NumGRP+i_abp), 0.5, 7, 1.6]);
%         elseif i_abp <= NumLRP
%             set(handles.(['txt_LRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+NumGRP+i_abp), 2.1, 7, 1.3]);
%             set(handles.(['edit_LRP' num2str(i_abp)]), 'Position', [1+8*(NumABP+NumGRP+i_abp), 0.5, 7, 1.6]);
%         elseif i_abp > NumLRP && strcmp(get(handles.(['txt_LRP' num2str(i_abp)]), 'Visible'), 'on')
%             set(handles.(['txt_LRP' num2str(i_abp)]), 'Visible', 'off');
%             set(handles.(['edit_LRP' num2str(i_abp)]), 'Visible', 'off');
%         end
%     end
    
    % TrendDataファイルの読み出し
    FileName_TrendData = GetTrendDataFileName(TableNo);
    FileName_TrendData = [WorkFolder FileName_TrendData];
    data = load(FileName_TrendData, 'NumStoredData', 'BufSize', 'WaferID', ...
        'Pre_ThickUnit', 'Pre_Mean', 'Pre_Range', 'Pre_Sigma', ...
        'Post_ThickUnit', 'Post_Mean', 'Post_Range', 'Post_Sigma', ...
        'Rem_ThickUnit', 'Rem_Mean', 'Rem_Range', 'Rem_Sigma', ...
        'PoliTime', 'ABP', 'GRP', 'LRP', ...
        'ConstraintCheck', ...
        'Trend_CtrlJobID', 'Trend_ProcessJobID', 'Trend_SubstrateID', ...
        'Trend_LotID', 'Trend_StartTime', 'Trend_EndingTime', ...
        'ModelCount','WaferCount','AppliedPriority', ...
        'ErrCode', 'refID', 'PredictErr');
    
    NumStoredData = data.NumStoredData;
    BufSize = data.BufSize;
    tempWaferID = data.WaferID(1:min(NumStoredData, BufSize));

    IndexWafer = find(ismember(tempWaferID,WaferIDList));
    NumWafer = numel(IndexWafer);
    WaferID = data.WaferID(IndexWafer);
    Trend_CtrlJobID = data.Trend_CtrlJobID(IndexWafer);
    Trend_ProcessJobID = data.Trend_ProcessJobID(IndexWafer);
    Trend_SubstrateID = data.Trend_SubstrateID(IndexWafer);
    Trend_LotID = data.Trend_LotID(IndexWafer);
    Trend_StartTime = data.Trend_StartTime(IndexWafer);
    Trend_EndingTime = data.Trend_EndingTime(IndexWafer);
    
    Pre_ThickUnit = data.Pre_ThickUnit(IndexWafer);
    Pre_Mean = data.Pre_Mean(IndexWafer);
    Pre_Range = data.Pre_Range(IndexWafer);
    Pre_Sigma = data.Pre_Sigma(IndexWafer);
    Post_ThickUnit = data.Post_ThickUnit(IndexWafer);
    Post_Mean = data.Post_Mean(IndexWafer);
    Post_Range = data.Post_Range(IndexWafer);
    Post_Sigma = data.Post_Sigma(IndexWafer);
    Rem_ThickUnit = data.Rem_ThickUnit(IndexWafer);
    Rem_Mean = data.Rem_Mean(IndexWafer);
    Rem_Range = data.Rem_Range(IndexWafer);
    Rem_Sigma = data.Rem_Sigma(IndexWafer);
    PoliTime = data.PoliTime(IndexWafer);
    ABP = data.ABP(:, IndexWafer);
    GRP = data.GRP(:, IndexWafer);
    LRP = data.LRP(:,IndexWafer);
    if NumWafer > 0
        
        if NumWafer == 1
            set(handles.edit_WaferID, 'String', WaferID);
            set(handles.val_WaferData_CtrlJobID, 'String', Trend_CtrlJobID);
            set(handles.val_WaferData_ProcessJobID, 'String', Trend_ProcessJobID);
            set(handles.val_WaferData_SubstrateID, 'String', Trend_SubstrateID);
            set(handles.val_WaferData_LotID, 'String', Trend_LotID);
            set(handles.val_WaferData_StartTime, 'String', datestr(datevec(Trend_StartTime, 'yyyymmddHHMMSS'), 'yy/mm/dd HH:MM:SS'));
            set(handles.val_WaferData_EndTime, 'String', datestr(datevec(Trend_EndingTime, 'yyyymmddHHMMSS'), 'yy/mm/dd HH:MM:SS'));
                    
        else
            set(handles.edit_WaferID, 'String', 'etc');
            
            if all(cellfun(@(x) strcmp(x,Trend_CtrlJobID{1}), Trend_CtrlJobID))
                set(handles.val_WaferData_CtrlJobID, 'String', Trend_CtrlJobID{1});
            else
                set(handles.val_WaferData_CtrlJobID, 'String', 'etc');
            end
            
            if all(cellfun(@(x) strcmp(x,Trend_ProcessJobID{1}), Trend_ProcessJobID))
                set(handles.val_WaferData_ProcessJobID, 'String', Trend_ProcessJobID{1});
            else
                set(handles.val_WaferData_ProcessJobID, 'String', 'etc');
            end
            
            if all(cellfun(@(x) strcmp(x,Trend_SubstrateID{1}), Trend_SubstrateID))
                set(handles.val_WaferData_SubstrateID, 'String', Trend_SubstrateID{1});
            else
                set(handles.val_WaferData_SubstrateID, 'String', 'etc');
            end
            
            if all(cellfun(@(x) strcmp(x,Trend_LotID{1}), Trend_LotID))
                set(handles.val_WaferData_LotID, 'String', Trend_LotID{1});
            else
                set(handles.val_WaferData_LotID, 'String', 'etc');
            end

            set(handles.val_WaferData_StartTime, 'String', datestr(datevec(Trend_StartTime{1}, 'yyyymmddHHMMSS'), 'yy/mm/dd HH:MM:SS'));
            set(handles.val_WaferData_EndTime, 'String', datestr(datevec(Trend_EndingTime{end}, 'yyyymmddHHMMSS'), 'yy/mm/dd HH:MM:SS'));
        end
        
        if numel(unique(PoliTime)) == 1
            set(handles.edit_Time, 'String', num2str(unique(PoliTime)),'ForegroundColor', 'black');
        else
            set(handles.edit_Time, 'String', 'etc');
            set(handles.edit_Time, 'String', num2str(mean(PoliTime)),'ForegroundColor', 'blue');
        end
        for i_abp=1:NumABP
            if numel(unique(ABP(i_abp, :))) == 1
                set(handles.(['edit_ABP' num2str(i_abp)]), 'String', num2str(unique(ABP(i_abp, :))),'ForegroundColor', 'black');
            else
                set(handles.(['edit_ABP' num2str(i_abp)]), 'String', 'etc');
                set(handles.(['edit_ABP' num2str(i_abp)]), 'String', num2str(mean(ABP(i_abp, :))),'ForegroundColor', 'blue');
            end
        end
        for i_abp=1:NumGRP
            if numel(unique(GRP(i_abp, :))) == 1
                set(handles.(['edit_GRP' num2str(i_abp)]), 'String', num2str(unique(GRP(i_abp, :))));
            else
                set(handles.(['edit_GRP' num2str(i_abp)]), 'String', 'etc');
                set(handles.(['edit_GRP' num2str(i_abp)]), 'String', num2str(mean(GRP(i_abp, :))));
            end
        end
        for i_abp=1:NumLRP
            if numel(unique(LRP(i_abp, :))) == 1
                set(handles.(['edit_LRP' num2str(i_abp)]), 'String', num2str(unique(LRP(i_abp, :))));
            else
                set(handles.(['edit_LRP' num2str(i_abp)]), 'String', 'etc');
                set(handles.(['edit_LRP' num2str(i_abp)]), 'String', num2str(mean(LRP(i_abp, :))));
            end
        end

        if numel(unique(Pre_ThickUnit)) == 1
            switch unique(Pre_ThickUnit)
                case 0
                    strThickUnit = 'A';
                case 1
                    strThickUnit = 'nm';
                case 2
                    strThickUnit = 'um';
                otherwise
                    strThickUnit = '';
            end
        else
            strThickUnit = '';
        end
        
        if numel(unique(Pre_Mean(:))) == 1
            set(handles.val_WaferData_PreMean, 'String', num2str(unique(Pre_Mean(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PreMean, 'String', 'etc');
            set(handles.val_WaferData_PreMean, 'String', num2str(mean(Pre_Mean(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PreMean, 'String', ['[' strThickUnit ']']);

        if numel(unique(Pre_Range(:))) == 1
            set(handles.val_WaferData_PreRange, 'String', num2str(unique(Pre_Range(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PreRange, 'String', 'etc');
            set(handles.val_WaferData_PreRange, 'String', num2str(mean(Pre_Range(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PreRange, 'String', ['[' strThickUnit ']']);

        if numel(unique(Pre_Sigma(:))) == 1
            set(handles.val_WaferData_PreSigma, 'String', num2str(unique(Pre_Sigma(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PreSigma, 'String', 'etc');
            set(handles.val_WaferData_PreSigma, 'String', num2str(mean(Pre_Sigma(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PreSigma, 'String', ['[' strThickUnit ']']);

        if numel(unique(Pre_ThickUnit)) == 1
            switch unique(Pre_ThickUnit)
                case 0
                    strThickUnit = 'A';
                case 1
                    strThickUnit = 'nm';
                case 2
                    strThickUnit = 'um';
                otherwise
                    strThickUnit = '';
            end
        else
            strThickUnit = '';
        end
        
        if numel(unique(Post_Mean(:))) == 1
            set(handles.val_WaferData_PostMean, 'String', num2str(unique(Post_Mean(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PostMean, 'String', 'etc');
            set(handles.val_WaferData_PostMean, 'String', num2str(mean(Post_Mean(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PostMean, 'String', ['[' strThickUnit ']']);

        if numel(unique(Post_Range(:))) == 1
            set(handles.val_WaferData_PostRange, 'String', num2str(unique(Post_Range(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PostRange, 'String', 'etc');
            set(handles.val_WaferData_PostRange, 'String', num2str(mean(Post_Range(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PostRange, 'String', ['[' strThickUnit ']']);

        if numel(unique(Post_Sigma(:))) == 1
            set(handles.val_WaferData_PostSigma, 'String', num2str(unique(Post_Sigma(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_PostSigma, 'String', 'etc');
            set(handles.val_WaferData_PostSigma, 'String', num2str(mean(Post_Sigma(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_PostSigma, 'String', ['[' strThickUnit ']']);
        
        if numel(unique(Rem_Mean(:))) == 1
            set(handles.val_WaferData_RemMean, 'String', num2str(unique(Rem_Mean(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_RemMean, 'String', 'etc');
            set(handles.val_WaferData_RemMean, 'String', num2str(mean(Rem_Mean(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_RemMean, 'String', ['[' strThickUnit ']']);

        if numel(unique(Rem_Range(:))) == 1
            set(handles.val_WaferData_RemRange, 'String', num2str(unique(Rem_Range(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_RemRange, 'String', 'etc');
            set(handles.val_WaferData_RemRange, 'String', num2str(mean(Rem_Range(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_RemRange, 'String', ['[' strThickUnit ']']);

        if numel(unique(Rem_Sigma(:))) == 1
            set(handles.val_WaferData_RemSigma, 'String', num2str(unique(Rem_Sigma(:))),'ForegroundColor', 'black');
        else
            set(handles.val_WaferData_RemSigma, 'String', 'etc');
            set(handles.val_WaferData_RemSigma, 'String', num2str(mean(Rem_Sigma(:))),'ForegroundColor', 'blue');
        end
        set(handles.unit_WaferData_RemSigma, 'String', ['[' strThickUnit ']']);
        
        
    end
    % Calculate rate
    % Define Rate unit
    strRateUnit = [strThickUnit '/s'];

    % Find valid indices using AND logic
    % Handle empty arrays: if empty, validIdx will be empty, numValid = 0
    numTotal = numel(IndexWafer);
    if isempty(Rem_Mean) || isempty(PoliTime)
        numValid = 0;
    else
        validIdx = (PoliTime(:) > 0) & (~isnan(Rem_Mean(:)));
        numValid = sum(validIdx);
    end

    if numValid == 0
        % No valid data - display blank
        set(handles.val_WaferData_RateMean, 'String', '', 'ForegroundColor', 'black');
        set(handles.unit_WaferData_RateMean, 'String', '');
        set(handles.val_WaferData_RateRange, 'String', '', 'ForegroundColor', 'black');
        set(handles.unit_WaferData_RateRange, 'String', '');
        set(handles.val_WaferData_RateSigma, 'String', '', 'ForegroundColor', 'black');
        set(handles.unit_WaferData_RateSigma, 'String', '');
    else
        % Calculate Rate statistics
        Rate_Mean = mean(Rem_Mean(validIdx) ./ PoliTime(validIdx));
        Rate_Range = mean(Rem_Range(validIdx) ./ PoliTime(validIdx));
        Rate_Sigma = mean(Rem_Sigma(validIdx) ./ PoliTime(validIdx));

        % Determine text color
        % Black: only one wafer OR all data valid
        % Green: partial data (some invalid)
        if numTotal == 1 
            textColor = 'black';
        elseif numValid == numTotal
            textColor = 'blue';
        else
            textColor = 'green';
        end

        % Display Rate Mean
        set(handles.val_WaferData_RateMean, 'String', num2str(Rate_Mean), 'ForegroundColor', textColor);
        set(handles.unit_WaferData_RateMean, 'String', ['[' strRateUnit ']']);

        % Display Rate Range
        set(handles.val_WaferData_RateRange, 'String', num2str(Rate_Range), 'ForegroundColor', textColor);
        set(handles.unit_WaferData_RateRange, 'String', ['[' strRateUnit ']']);

        % Display Rate Sigma
        set(handles.val_WaferData_RateSigma, 'String', num2str(Rate_Sigma), 'ForegroundColor', textColor);
        set(handles.unit_WaferData_RateSigma, 'String', ['[' strRateUnit ']']);
    end
    
function pb_InvalidateData_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('' );
    
    strWaferIDList = get(handles.lb_WaferList, 'String');
    valWaferIDList = get(handles.lb_WaferList, 'Value');
    if isempty(strWaferIDList) || isempty(valWaferIDList)
        return;
    end
    WaferIDList = strWaferIDList(valWaferIDList);
    
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    
    TableNo = GetTableNo();
    
    OldDataFolder = GetOldDataFolder(); 
    if isempty(OldDataFolder)
        return
    end
    
    if ~strcmp(OldDataFolder, 'Current')
        WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' OldDataFolder];
        if ~any(strcmp(WorkFolder(end), {'\', '/'}))
            WorkFolder = [WorkFolder '\'];
        end
    end

    [ SD_FileName ] = GetTempFileName_SD( TableNo );
    SD_FileName = [WorkFolder, SD_FileName];
    if exist(SD_FileName, 'file') == 0
        errordlg('A log file of StoreData misses');
        return
    end

    data = load(SD_FileName, 'NumStoredData', 'BufSize', 'WaferID', 'ValidFlg');
    if any(~isfield(data, {'NumStoredData', 'BufSize', 'WaferID', 'ValidFlg'}))
        errordlg('A software version may mismatch.');
        return
    end
    NumStoredData = data.NumStoredData;
    BufSize = data.BufSize;
    WaferID = data.WaferID(1:min(NumStoredData, BufSize));
    ValidFlg = data.ValidFlg;
    ValidFlg(ismember(WaferID,WaferIDList)) = 0;
    
    if numel(WaferIDList) == 1
        selection = questdlg('Really invalidate a wafer data?', 'Confirmation', 'Invalidate', 'Cancel', 'Cancel');
    else
        selection = questdlg('Really invalidate wafers data?', 'Confirmation', 'Invalidate', 'Cancel', 'Cancel');
    end
    if strcmp(selection, 'Cancel');
        return
    end 
    
    save(SD_FileName, '-append', 'ValidFlg');
    strComment = 'Data of WaferID(';
    for i_wafer = 1:numel(WaferIDList)
         strComment = [strComment WaferIDList{i_wafer}];
         if i_wafer~= numel(WaferIDList)
             strComment = [strComment ','];
         end
    end
    strComment = [strComment ') were invalidated.'];
    StatusComment(strComment);
    
    
    UpdateWaferList();
    UpdateWindow();
catch
    errordlg('Error happened during invalidaing wafer data.'); 
end
    
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   GroupInformation Windowの表示
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function handles = UpdateGroupInfoWindow(handles)
    set(handles.edit_Table, 'String', '');
    set(handles.edit_GroupName, 'String', '');
    set(handles.pb_CopyGroupInfo, 'Enable', 'off');
    set(handles.pb_JudgeGating, 'Enable', 'off');
    set(handles.pb_AnomalyDetection, 'Enable', 'off');

    set(handles.val_LatestModel_WaferID, 'String', '');
    set(handles.val_LatestModel_UpdateDate, 'String', '');
    set(handles.val_LatestModel_ArealessModel, 'String', '');
    set(handles.pb_DeleteLatestModel, 'Enable', 'off');
    
    set(handles.val_LatestPreThick_WaferID, 'String', '');
    set(handles.val_LatestPreThick_UpdateDate, 'String', '');
    set(handles.pb_DeleteLatestPreThick, 'Enable', 'off');
    
    set(handles.val_LatestRecipe_WaferID, 'String', '');
    set(handles.val_LatestRecipe_UpdateDate, 'String', '');
    set(handles.pb_DeleteLatestRecipe, 'Enable', 'off');
    
    set(handles.val_BaseModel_WaferID, 'String', '');
    set(handles.val_BaseModel_UpdateDate, 'String', '');
    set(handles.val_BaseModel_ArealessModel, 'String', '');
    set(handles.pb_DeleteBaseModel, 'Enable', 'off');
    
    set(handles.val_BasePreThick_WaferID, 'String', '');
    set(handles.val_BasePreThick_UpdateDate, 'String', '');
    set(handles.pb_DeleteBasePreThick, 'Enable', 'off');
    
    set(handles.edit_Status, 'String', '');
    set(handles.val_CMPMode_UpdateDate, 'String', '');
    set(handles.edit_CMPModel_FileName, 'String', '');
    set(handles.edit_CMPModel_Comment, 'String', '');
    set(handles.pb_LoadCMPModel, 'Enable', 'off');
    set(handles.pb_ShowCMPModel, 'Enable', 'off');
    set(handles.pb_ExportCMPModel, 'Enable', 'off');
    set(handles.pb_DeleteCMPModel','Enable', 'off');
    
    for iRefModel = 1:5
        set(handles.(['val_RefModel' num2str(iRefModel) '_WaferID']), 'String', '');
        set(handles.(['val_RefModel' num2str(iRefModel) '_UpdateDate']), 'String', '');
        set(handles.(['val_RefModel' num2str(iRefModel) '_ArealessModel']), 'String', '');
        set(handles.(['pb_RefModel' num2str(iRefModel)]), 'Enable', 'off');
    end
    
    set(handles.edit_PadLifeModel_Status, 'String', '');
    set(handles.val_PadLifeModel_UpdateDate, 'String', '');
    set(handles.edit_PadLifeModel_FileName, 'String', '');
    set(handles.edit_PadLifeModel_Count, 'String', '');
    set(handles.txt_PadLifeModel_NaN_Exist,'Visible','off');
    set(handles.txt_PadLifeModel_Duplicate_Exist,'Visible','off');
    set(handles.pb_FixPadLifeModel,'Visible','off','Enable','off');
    set(handles.pb_LoadPadLifeModel, 'Enable', 'off');
    set(handles.pb_EditPadLifeModel, 'Visible', 'off', 'Enable', 'off');
    set(handles.pb_ExportPadLifeModel, 'Enable', 'off');
    set(handles.pb_DeletePadLifeModel, 'Enable', 'off');
    
    
    
    TableNo = GetTableNo();
    set(handles.edit_Table, 'String', TableNo2Str(TableNo));
    
    menu_GroupNameList = get(handles.lb_GroupNameList, 'String');
    val_GroupNameList=get(handles.lb_GroupNameList, 'Value');
    if ~isempty(menu_GroupNameList) && ~isempty(val_GroupNameList) && val_GroupNameList <= numel(menu_GroupNameList)
        groupname = menu_GroupNameList{val_GroupNameList};
        set(handles.edit_GroupName, 'String', groupname);
        set(handles.pb_CopyGroupInfo, 'Enable', 'on');
        set(handles.pb_JudgeGating, 'Enable', 'on');
        set(handles.pb_AnomalyDetection, 'Enable', 'on');
    else
        return
    end
    
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end  
    
    [Err, Warn, LatestStdPressure] = GetLatestStdPressure(groupname, TableNo);
    if Err==0 && Warn==0 && ~isempty(LatestStdPressure)
        if isfield(LatestStdPressure, 'WaferID')
            WaferID = LatestStdPressure.WaferID;
            set(handles.val_LatestModel_WaferID, 'String', WaferID);
        end
        if isfield(LatestStdPressure, 'UpdateDate')
            UpdateDate = LatestStdPressure.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_LatestModel_UpdateDate, 'String', strUpdateDate);
        end
        if isfield(LatestStdPressure, 'ModelInfo') ...
            && ~isempty(LatestStdPressure.ModelInfo.CMPModel) && ~isempty(LatestStdPressure.ModelInfo.KFactor)
            set(handles.val_LatestModel_ArealessModel, 'String', 'Registered');
        else
            set(handles.val_LatestModel_ArealessModel, 'String', 'Not registered');
        end
        set(handles.pb_DeleteLatestModel, 'Enable', 'on');
    end

    [Err, Warn, LatestPreThick] = GetLatestPreThick(groupname, TableNo);
    if Err==0 && Warn==0 && ~isempty(LatestPreThick)
        if isfield(LatestPreThick, 'WaferID')
            WaferID = LatestPreThick.WaferID;
            set(handles.val_LatestPreThick_WaferID, 'String', WaferID);
        end
        if isfield(LatestPreThick, 'UpdateDate')
            UpdateDate = LatestPreThick.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_LatestPreThick_UpdateDate, 'String', strUpdateDate);
        end
        set(handles.pb_DeleteLatestPreThick, 'Enable', 'on');
    end
    
    [Err, Warn, LatestRecipe] = GetLatestRecipe(groupname, TableNo);
    if Err==0 && Warn==0 && ~isempty(LatestRecipe)
        if isfield(LatestRecipe, 'WaferID')
            WaferID = LatestRecipe.WaferID;
            set(handles.val_LatestRecipe_WaferID, 'String', WaferID);
        end
        if isfield(LatestRecipe, 'UpdateDate')
            UpdateDate = LatestRecipe.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_LatestRecipe_UpdateDate, 'String', strUpdateDate);
        end
        set(handles.pb_DeleteLatestRecipe, 'Enable', 'on');
    end
    
    [Err, Warn, BaseStdPressure] = GetBaseStdPressure(groupname, TableNo);
    if Err==0 && Warn==0 && ~isempty(BaseStdPressure)
        if isfield(BaseStdPressure, 'WaferID')
            WaferID = BaseStdPressure.WaferID;
            set(handles.val_BaseModel_WaferID, 'String', WaferID);
        end
        if isfield(BaseStdPressure, 'UpdateDate')
            UpdateDate = BaseStdPressure.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_BaseModel_UpdateDate, 'String', strUpdateDate);
        end
        if isfield(BaseStdPressure, 'ModelInfo') ...
            && ~isempty(BaseStdPressure.ModelInfo.CMPModel) && ~isempty(BaseStdPressure.ModelInfo.KFactor)
            set(handles.val_BaseModel_ArealessModel, 'String', 'Registered');
        else
            set(handles.val_BaseModel_ArealessModel, 'String', 'Not registered');
        end
        set(handles.pb_DeleteBaseModel, 'Enable', 'on');
    end
    
    [Err, Warn, BasePreThick] = GetBasePreThick(groupname, TableNo);
    if Err==0 && Warn==0 && ~isempty(BasePreThick)
        if isfield(BasePreThick, 'WaferID')
            WaferID = BasePreThick.WaferID;
            set(handles.val_BasePreThick_WaferID, 'String', WaferID);
        end
        if isfield(BasePreThick, 'UpdateDate')
            UpdateDate = BasePreThick.UpdateDate;
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_BasePreThick_UpdateDate, 'String', strUpdateDate);
        end
        set(handles.pb_DeleteBasePreThick, 'Enable', 'on');
    end
    
    for iRefModel = 1:5
        [ Err, Warn, RefStdPressure ] = GetRefStdPressure(groupname, iRefModel, TableNo);
        if Err==0 && Warn==0 && ~isempty(RefStdPressure)
            if isfield(RefStdPressure, 'WaferID')
                WaferID = RefStdPressure.WaferID;
                set(handles.(['val_RefModel' num2str(iRefModel) '_WaferID']), 'String', WaferID);
            end
            if isfield(RefStdPressure, 'UpdateDate')
                UpdateDate = RefStdPressure.UpdateDate;
                strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
                set(handles.(['val_RefModel' num2str(iRefModel) '_UpdateDate']), 'String', strUpdateDate);
            end
            if isfield(RefStdPressure, 'ModelInfo') ...
                && ~isempty(RefStdPressure.ModelInfo.CMPModel) && ~isempty(RefStdPressure.ModelInfo.KFactor)
                set(handles.(['val_RefModel' num2str(iRefModel) '_ArealessModel']), 'String', 'Registered');
            else
                set(handles.(['val_RefModel' num2str(iRefModel) '_ArealessModel']), 'String', 'Not registered');
            end
            set(handles.(['pb_RefModel' num2str(iRefModel)]), 'Enable', 'on');
        end
    end
    
    % Pad Life Model
    set(handles.pb_LoadPadLifeModel, 'Enable', 'on');
    set(handles.pb_ExportPadLifeModel, 'Enable', 'on');
    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(groupname, TableNo);
    if Err == 0 && Warn == 0 && ~isempty(PadLifeModel) && PadLifeModel.NumWaferData>0
        set(handles.edit_PadLifeModel_Status, 'String', 'Registered');
        if isfield(PadLifeModel, 'UpdateDate')
            [minval, index] = max(arrayfun(@(x) str2double(x{1}), PadLifeModel.UpdateDate));
            UpdateDate = PadLifeModel.UpdateDate{index};
            strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
            set(handles.val_PadLifeModel_UpdateDate, 'String', strUpdateDate);
        end
        if isfield(PadLifeModel, 'FileName')
            set(handles.edit_PadLifeModel_FileName, 'String', PadLifeModel.FileName);
        end
        if isfield(PadLifeModel, 'NumWaferData')
            set(handles.edit_PadLifeModel_Count, 'String', PadLifeModel.NumWaferData);
        end
        if isfield(PadLifeModel, 'ThickData')
            if any(cellfun(@(x) any(isnan(x.RemRate)), PadLifeModel.ThickData))
                set(handles.txt_PadLifeModel_NaN_Exist,'Visible','on');
                set(handles.pb_FixPadLifeModel,'Visible','on','Enable','on');
            end 
        end
        if isfield(PadLifeModel, 'WaferCount')
            if numel(PadLifeModel.WaferCount)~=numel(unique(PadLifeModel.WaferCount))
                set(handles.txt_PadLifeModel_Duplicate_Exist,'Visible','on');
                set(handles.pb_FixPadLifeModel,'Visible','on','Enable','on');
            end
        end
        set(handles.pb_EditPadLifeModel, 'Enable', 'on');
        set(handles.pb_DeletePadLifeModel, 'Enable', 'on');
    else
        set(handles.edit_PadLifeModel_Status, 'String', 'Not registered');
    end
    
    [ Err, Warn, CMPModel ] = GetCMPModelAPC(groupname, TableNo);
    set(handles.pb_LoadCMPModel, 'Enable', 'on');
    if Err == 0 && Warn == 0
        if ~isempty(CMPModel)
            set(handles.edit_Status, 'String', 'Registered');
            if isfield(CMPModel, 'UpdateDate')
                UpdateDate = CMPModel.UpdateDate;
                strUpdateDate = [UpdateDate(1:4) '/' UpdateDate(5:6) '/' UpdateDate(7:8) ' ' UpdateDate(9:10) ':' UpdateDate(11:12) ':' UpdateDate(13:14)];
                set(handles.val_CMPMode_UpdateDate, 'String', strUpdateDate);
            end
            if isfield(CMPModel, 'FileName')
                set(handles.edit_CMPModel_FileName, 'String', CMPModel.FileName);
            end
            if isfield(CMPModel, 'Comment')
                set(handles.edit_CMPModel_Comment, 'String', CMPModel.Comment);
            end
            set(handles.pb_ShowCMPModel, 'Enable', 'on');
            set(handles.pb_ExportCMPModel, 'Enable', 'on');
            set(handles.pb_DeleteCMPModel','Enable', 'on');
        else
            set(handles.edit_Status, 'String', 'Not registered');
        end
    end
    
function pb_CreateGroupInfo_Callback(hObject, eventdata)    
try
    handles=guidata(gcf);

    StatusComment('');
    TableNo = GetTableNo();

    GroupNameList = get(handles.lb_GroupNameList, 'String');
    
    prompt = {''};
    dlgtitle = 'Input New Group Name';
    dims = [1 50];
    definput = {''};
    
    while 1
        answer = inputdlg(prompt,dlgtitle,dims,definput);

        if ~isempty(answer)
            GroupName = strtrim(answer{1});
            if ~isempty(GroupName) && ~ismember(GroupName, GroupNameList)
                [ Err, Warn ] = SetGroupInfo( GroupName, 'GroupName', GroupName, TableNo );
                if Err == 0 && Warn == 0
                    UpdateGroupNameList();
                    UpdateWindow();
                    StatusComment(['A new group ''' GroupName ''' was created.'])
                    break
                else
                    errordlg('Error happened during creating new group information.');
                    return
                end
            elseif ismember(GroupName, GroupNameList)
                prompt = ['Groupname:' GroupName ' already exists.'];
            else
                prompt = {'Notice : Input data is empty'};
            end
            definput = {GroupName};
        else
            break
        end
    end
catch
    errordlg('Error happened during creating new group information.');
end

function pb_CopyGroupInfo_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    TableNo = GetTableNo();
    GroupNameList = get(handles.lb_GroupNameList, 'String');
    GroupName = get(handles.edit_GroupName, 'String');
    GroupName = strtrim(GroupName);
    [Status, DestGroupName] = CopyGroupInfo_Call('GroupNameList', GroupNameList, 'GroupName', GroupName);
    if strcmp(Status, 'Paste')
        DestGroupName = strtrim(DestGroupName);
        if isempty(GroupName) || isempty(DestGroupName) 
            return
        end
        if ismember(DestGroupName, GroupNameList)
            selection = questdlg(['Groupname: ' DestGroupName ' already exists. Overwrite it?'], 'Confirmation', 'Overwrite', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
        end
        
        [ Err, Warn ] = CopyGroupInfo( GroupName, DestGroupName, TableNo );
        if Err == 0 && Warn == 0
            UpdateGroupNameList();
            UpdateWindow();
            StatusComment(['Group information of ''' GroupName ''' was copied to ''' DestGroupName '''.'])
        else
            errordlg('Error happened during copying group information.');
            return
        end
    end
catch
    errordlg('Error happened during copying a group information.');
end


function pb_JudgeGating_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end 
    
    [ Err, Warn, GatingCondi ] = GetGatingCondi(GroupName, TableNo);
    if Err ~= 0 || Warn ~= 0
        errordlg('Error: GroupInfo file is irregular format.');
        return
    end 
    if isempty(GatingCondi)
        GatingCondi = GetDefaultGatingCondi();
    end

    [result, RetGatingCondi] = JudgeGatingCondi_remake('Title', 'Gating Condition', 'GatingCondi', GatingCondi);
    %[result, RetGatingCondi] = JudgeGatingCondi('Title', 'Judge Gating Condition', 'GatingCondi', GatingCondi);
    
    if strcmp(result, 'Adapt')
        [ Err, Warn ] = SetGatingCondi( GroupName, RetGatingCondi, TableNo );
        if Err ~= 0 || Warn ~= 0
            errordlg('Error happened during calling SetGatingCondi function.');
            return
        end 
        UpdateWindow();
        StatusComment('Judge Gating Condition was Changed.')
    end
catch
    errordlg('Error happened during setting judge gating conditions.');
end

function pb_AnomalyDetection_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end 
    
    [ Err, Warn, AlarmCondi ] = GetAlarmCondi(GroupName, TableNo);
    if Err ~= 0 || Warn ~= 0
        errordlg('Error: GroupInfo file is irregular format.');
        return
    end 
    if isempty(AlarmCondi)
        AlarmCondi = GetDefaultAlarmCondi();
    end
    [result, RetAlarmCondi] = AnormalyDetectCondi('Title', 'Anomaly Detect Condition', 'AlarmCondi', AlarmCondi);
    if strcmp(result, 'Adapt')
        [ Err, Warn ] = SetAlarmCondi( GroupName, RetAlarmCondi, TableNo );
        if Err ~= 0 || Warn ~= 0
            errordlg('Error happened during calling SetAlarmCondi function.');
            return
        end 
        UpdateWindow();
        StatusComment('Anomaly Detect Condition was Changed.')
    end
catch
    errordlg('Error happened during setting abnomaly detect conditions.');
end

function pb_DeleteIniThickModel_Callback(hObject, eventdata, ModelName)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    switch ModelName
        case 'LatestStdPressure'
            selection = questdlg('Really delete latest model data?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
            [ Err, Warn ] = SetLatestStdPressure( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting latest model data.');
                return
            end
            StatusComment('Latest model data was deleted.');
        
        case 'LatestPreThick'
            selection = questdlg('Really delete latest pre-profile data?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
            [ Err, Warn ] = SetLatestPreThick( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting latest pre-profile data.');
                return
            end
            StatusComment('Latest pre-profile data was deleted.');
            
        case 'LatestRecipe'
            selection = questdlg('Really delete latest recipe data?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
            [ Err, Warn ] = SetLatestRecipe( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting latest recipe data.');
                return
            end
            StatusComment('Latest recipe data was deleted.');
            
        case 'BaseStdPressure'
            selection = questdlg('Really delete base model data?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
            [ Err, Warn ] = SetBaseStdPressure( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting base model data.');
                return
            end
            StatusComment('Base model data was deleted.');
            
        case 'BasePreThick'
            selection = questdlg('Really delete base pre-profile data?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end 
            [ Err, Warn ] = SetBasePreThick( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting base pre-profile data.');
                return
            end
            StatusComment('Base pre-profile data was deleted.');
         
        case 'RefStdPressure1'
            selection = questdlg('Really delete ReferenceModel1?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetRefStdPressure( GroupName, [], 1, TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting ReferenceModel1.');
                return
            end
            StatusComment('ReferenceModel1 was deleted.');
            
        case 'RefStdPressure2'
            selection = questdlg('Really delete ReferenceModel2?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetRefStdPressure( GroupName, [], 2, TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting ReferenceModel2.');
                return
            end
            StatusComment('ReferenceModel2 was deleted.');
            
        case 'RefStdPressure3'
            selection = questdlg('Really delete ReferenceModel3?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetRefStdPressure( GroupName, [], 3, TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting ReferenceModel3.');
                return
            end
            StatusComment('ReferenceModel3 was deleted.'); 
            
        case 'RefStdPressure4'
            selection = questdlg('Really delete ReferenceModel4?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetRefStdPressure( GroupName, [], 4, TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting ReferenceModel4.');
                return
            end
            StatusComment('ReferenceModel4 was deleted.');
            
        case 'RefStdPressure5'
            selection = questdlg('Really delete ReferenceModel5?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetRefStdPressure( GroupName, [], 5, TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting ReferenceModel5.');
                return
            end
            StatusComment('ReferenceModel5 was deleted.');
            
        case 'PadLifeModel'
            selection = questdlg('Really delete Pad Life Model?', 'Confirmation', 'Delete', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel');
                return
            end
            [ Err, Warn ] = SetPadLifeModel( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting Pad Life Model.');
                return
            end
            StatusComment('Pad Life Model was deleted.');
    end
    
    UpdateWindow();
catch
    errordlg('Error happened during deleting group data.');
end

function pb_LoadCMPModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if exist(DataFolder, 'dir') == 0
        DataFolder = WorkFolder;
    end
    
%     GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableNo);
    NumPress = NumABP + NumGRP + NumLRP;
    
    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'csv�t�@�C��'}, 'Load Arealess Model Data', DataFolder);
    
    if FilterIndex == 1
        fid = fopen([dpath fname], 'r');
        tline = fgetl(fid);
        fclose(fid);
        delimindx = strfind(tline, ',');
        numdata = numel(delimindx) + 1;
        sindex = [1 delimindx+1];
        endindex = [delimindx-1 length(tline)];
        tempDoeLabel = cell(numdata, 1);
        col = 0;
        for i_data = 1:numdata    
            col = col+1;
            tempDoeLabel{col, 1} = tline(sindex(i_data):endindex(i_data));
        end
        
        [CMPModel] = LoadCMPModel(dpath, fname);
        CMPModel.CMPModel_Label=tempDoeLabel(2:end);
        if  size(CMPModel.A, 2) ~= NumPress
            errordlg('Error: Number of airbags mismatches.')
            return;
        end
        if any(isnan(CMPModel.A(:))) || any(isnan(CMPModel.B(:)))
            errordlg('Error: Model file has irregular data.')
            return;
        end
        
        SetTempCMPModel(CMPModel);
        
        SetPanelStatus_Callback(hObject, eventdata,'CMPModel_Register');
     
        UpdateWindow();  
    end
catch
    errordlg('Error happened during loading CMP model.');
end

function [CMPModel] = LoadCMPModel(dpath, fname)
    data = csvread([dpath fname], 1,0);
    tempradius = abs(data(:,1));
    tempCoeffi = data(:,2:end);
    
    NumPress = size(tempCoeffi, 2)-1;
    tempA = tempCoeffi(:, 1:end-1);
    tempB = tempCoeffi(:, end);

    [tempradius, index] = sort(tempradius);
    tempA = tempA(index, :);
    tempB = tempB(index, :);

    [tempradius, I, J] = unique(tempradius);
    A = NaN * ones(numel(tempradius), NumPress);
    B = NaN * ones(numel(tempradius), 1);
    for i_radi = 1:numel(tempradius)
        A(i_radi, :) = mean(tempA(J==i_radi, :), 1);
        B(i_radi, :) = mean(tempB(J==i_radi, :), 1);
    end
    CMPModel.NumData = numel(tempradius);
    CMPModel.radius = tempradius;
    CMPModel.A = A;
    CMPModel.B = B;
    CMPModel.FileName = fname;
    CMPModel.Comment = '';    
    
function SetTempCMPModel(in_CMPModel)
    funcTempCMPModel(1, in_CMPModel);

function [out_CMPModel] = GetTempCMPModel()
    [out_CMPModel] = funcTempCMPModel(2);

function [out_CMPModel] = funcTempCMPModel(in_mode, in_CMPModel)
    persistent p_CMPModel
    
    out_CMPModel = [];
    
    switch in_mode
        case 1 % SetTempCMPModel
            p_CMPModel = in_CMPModel;
            
        case 2 % GetTempCMPModel
            out_CMPModel = p_CMPModel;
    end

function pb_ShowCMPModel_Callback(hObject, eventdata)  
try
    StatusComment('');
    SetPanelStatus_Callback(hObject, eventdata,'CMPModel');
catch
    errordlg('Error happened during showing CMP model.');
end

function pb_ExportCMPModel_Callback(hObject, eventdata)     
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder,'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if ~any(strcmp(DataFolder(end), {'\', '/'}))
        DataFolder = [DataFolder, '\'];
    end
    if exist(DataFolder, 'dir') == 0
        mkdir(DataFolder);
    end
    
    TableNo = GetTableNo();
    groupname = get(handles.edit_GroupName, 'String');
    Status = get(handles.edit_Status, 'String');
    
    if strcmp(groupname, '') 
        errordlg('Error: groupname is illegal.');
        return
    elseif ~strcmp(Status, 'Registered')
        errordlg('Error: Status is illegal.');
        return
    end

    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, CMPModel ] = GetCMPModelAPC(groupname, TableNo);
    if Err == 0 && Warn == 0
        if isempty(CMPModel) || any(~isfield(CMPModel, {'NumData', 'A', 'B', 'radius', 'CMPModel_Label'}))
            warndlg('CMP model is empty');
            return
        end
    else
        errordlg('Error: Groupinfo file may be broken.');
        return
    end
    
%     NumData = CMPModel.NumData;
    A = CMPModel.A;
    B = CMPModel.B;
    radius = CMPModel.radius;
    CMPModel_Label = CMPModel.CMPModel_Label;
    
    if isfield(CMPModel, 'FileName') && ~isempty(CMPModel.FileName)
        FileName = CMPModel.FileName;
    else
        FileName = [ArealessModel_Table' TableNo2Str(TableNo) '_' groupname];
    end
    [fname,dpath, FilterIndex] = uiputfile('*.csv','Save Arealess Model file',[DataFolder FileName]);
    if FilterIndex~=0
        [fp] = fopen([dpath fname], 'w');
        if fp == 0
            errordlg('Error: File cannot open.');
            return
        end
        
        PressName = CMPModel_Label;
        NumPressName = size(PressName, 1);
        strlabel='Monitor Radius[mm]';
        for i_press = 1:NumPressName
            strlabel = [strlabel ',' CMPModel_Label{i_press}];
        end
        fprintf(fp, [strlabel '\n']);
        fclose(fp);
        dlmwrite([dpath fname], [radius, A, B], '-append', 'delimiter', ',');
        StatusComment(['Arealess model data was exported to ' fname '.']);
    end
catch
    errordlg('Error happened during exporting arealess model data.');
end

function pb_DeleteCMPModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder,'string');
    TableNo = GetTableNo();
    groupname = get(handles.edit_GroupName, 'String');
    Status = get(handles.edit_Status, 'String');
    
    if strcmp(groupname, '') 
        errordlg('Error: groupname is illegal.');
        return
    elseif ~strcmp(Status, 'Registered')
        errordlg('Error: Status is illegal.');
        return
    end

    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, CMPModel ] = GetCMPModelAPC(groupname, TableNo);
    if Err == 0 && Warn == 0
        if isempty(CMPModel) || any(~isfield(CMPModel, {'NumData', 'A', 'B', 'radius', 'CMPModel_Label'}))
            warndlg('CMP model is empty');
            return
        end
    else
        errordlg('Error: Groupinfo file may be broken.');
        return
    end
    
    selection = questdlg(['Delete Arealess Model of Table:' TableNo2Str(TableNo) ', Groupname:' groupname '?'], 'Confirmation', 'Delete it', 'Cancel', 'Cancel');
    if strcmp(selection, 'Cancel');
        return
    end
    
    selection = questdlg(['Really delete CMP Model of Table:' TableNo2Str(TableNo) ', Groupname:' groupname '?'], 'Reconfirmation', 'Delete it', 'Cancel', 'Cancel');
    if strcmp(selection, 'Cancel');
        return
    end
    
    [ Err, Warn ] = SetCMPModelAPC( groupname, [], TableNo );
    if Err ~= 0 || Warn ~= 0
        errordlg(['Error happened during deleting CMP Model of Table:' TableNo2Str(TableNo) ', Groupname:' groupname '.']);
        UpdateGroupNameList();
        UpdateWindow();  
        return
    end
    
    UpdateGroupNameList();
    UpdateWindow();  
    StatusComment('Arealess model data was deleted.');
catch
    errordlg('Error happened during deleting CMP model data.');
end

% PadLifeModel
function pb_LoadPadLifeModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if exist(DataFolder, 'dir') == 0
        DataFolder = WorkFolder;
    end
    
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(GroupName, TableNo);
    if Err~=0 || Warn~=0
        errordlg('Error: Cannot load current PadLifeModel.')
        return;
    end

    if ~isempty(PadLifeModel)
        selection = questdlg('Pad Life Model would be overwritten. Really continue?', 'Confirmation', 'Overwrite', 'Cancel', 'Cancel');
        if strcmp(selection, 'Cancel');
            return
        end
    end

    [fname, dpath, FilterIndex] = uigetfile({'*.csv', 'csv�t�@�C��'}, 'Load Pad Life Model Data', DataFolder);
    
    if FilterIndex == 1
        [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableNo);
        NumPress = NumABP + NumGRP + NumLRP;
        [Err, PadLifeModel] = LoadPadlifeModel([dpath, fname], NumPress);
        
        PadLifeModel.FileName = fname;
        
        [ Err, Warn ] = SetPadLifeModel( GroupName, PadLifeModel, TableNo );
        if Err == -1
            errordlg('Error: Cannot Set PadLifeModel with NaN Exist.')
            return;
        elseif Err~=0 || Warn~=0
            errordlg('Error: Cannot Set PadLifeModel.')
            return;
        end
        UpdateWindow();  
    end
catch
    errordlg('Error happened during loading Pad Life Model.');
end
function pb_FixPadLifeModel_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if exist(DataFolder, 'dir') == 0
        DataFolder = WorkFolder;
    end
    
    GroupName = get(handles.edit_GroupName, 'String');
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(GroupName, TableNo);
    if Err~=0 || Warn~=0
        errordlg('Error: Cannot load current PadLifeModel.')
        return;
    end

    for i=1:PadLifeModel(1).NumWaferData
        ThickData=PadLifeModel(1).ThickData{i};
        Model_R_Point=ThickData.R_Point;
        RemRate = ThickData.RemRate(~isnan(ThickData.RemRate));
        R_Point = ThickData.R_Point(~isnan(ThickData.RemRate));
        if R_Point(1)>Model_R_Point(1)
            R_Point = [Model_R_Point(1);R_Point;];
            RemRate = [RemRate(1);RemRate;];
        end
        if R_Point(end)<Model_R_Point(end)
            R_Point = [R_Point;Model_R_Point(end);];
            RemRate = [RemRate;RemRate(end);];
        end
        PadLifeModel(1).ThickData{i}.RemRate = interp1(R_Point, RemRate, Model_R_Point);
        PadLifeModel(1).ThickData{i}.R_Point = Model_R_Point;
    end
    [PadLifeModel]=removeDuplicatePadLifeModels(PadLifeModel);
    [ Err, Warn ] = SetPadLifeModel( GroupName, PadLifeModel, TableNo );
    if Err == -1
        errordlg('Error: Cannot Set PadLifeModel with NaN Exist.')
        return;
    elseif Err~=0 || Warn~=0
        errordlg('Error: Cannot Set PadLifeModel.')
        return;
    end
    UpdateWindow();  
catch
    errordlg('Error happened during fix Pad Life Model.');
end

function [Err, PadLifeModel] = LoadPadlifeModel(fileName, NumPress)
    Err = 0;
    PadLifeModel = [];
    
    row = 0;
    nData = 0;
    iABP = 0;
        
    WaferID = {};
    WaferCount = [];
    PadUsedTime = [];
    ABP = [];
    
    fid = fopen(fileName, 'r');
    while 1
        row=row+1;
        tline = fgetl(fid);
        if ~ischar(tline)
            break
        end

        delimindx = strfind(tline, ',');
        if isempty(delimindx)
            break
        end
        
        strItem = tline(1:delimindx(1)-1);
        switch lower(strItem(strItem~=' '))
            case 'caseno'
                for iData = 1:numel(delimindx)
                    sindex = delimindx(iData)+1;
                    if iData<numel(delimindx)
                        eindex = delimindx(iData+1)-1;
                    else
                        eindex = numel(tline);
                    end
                    if isnan(str2double(tline(sindex:eindex)))
                        break
                    else
                        nData = nData+1;
                    end
                end
                WaferID = cell(nData, 1);
                WaferCount = NaN * ones(nData, 1);
                PadUsedTime = NaN * ones(nData, 1);
                ABP = NaN * ones(NumPress, nData);
            case 'waferid'
                for iData = 1:nData
                    sindex = delimindx(iData)+1;
                    if iData<numel(delimindx)
                        eindex = delimindx(iData+1)-1;
                    else
                        eindex = numel(tline);
                    end
                    WaferID{iData} = tline(sindex:eindex);
                end
                
            case 'wafercount'
                for iData = 1:nData
                    sindex = delimindx(iData)+1;
                    if iData<numel(delimindx)
                        eindex = delimindx(iData+1)-1;
                    else
                        eindex = numel(tline);
                    end
                    WaferCount(iData) = str2double(tline(sindex:eindex));
                end
                
            case 'padusedtime'
                for iData = 1:nData
                    sindex = delimindx(iData)+1;
                    if iData<numel(delimindx)
                        eindex = delimindx(iData+1)-1;
                    else
                        eindex = numel(tline);
                    end
                    PadUsedTime(iData) = str2double(tline(sindex:eindex));
                end    
                
            case 'radius'
                break
                
            otherwise
                if ~isempty(lower(strItem(strItem~=' '))) && iABP<NumPress
                    iABP = iABP+1;
                    for iData = 1:nData
                        sindex = delimindx(iData)+1;
                        if iData<numel(delimindx)
                            eindex = delimindx(iData+1)-1;
                        else
                            eindex = numel(tline);
                        end
                        ABP(iABP, iData) = str2double(tline(sindex:eindex));
                    end
                end
        end
        
    end
    fclose(fid);
    
    thickdata = csvread(fileName, row, 0);
    
    ThickData = cell(nData, 1);
    R_Point = thickdata(:,1);
    ThickUnit = GetThickUnit();
    NumThickData = numel(R_Point);
    PoliCondi = cell(nData, 1);
    
    for i_Data = 1:nData
        ThickData{i_Data}.ThickUnit = ThickUnit;
        ThickData{i_Data}.NumThickData = NumThickData;
        ThickData{i_Data}.R_Point = R_Point;
        ThickData{i_Data}.RemRate = thickdata(:,i_Data+1);
        PoliCondi{i_Data}.ABP = ABP(:, i_Data);
    end
    
    [WaferCount, index] = sort(WaferCount);
    
    PadLifeModel.NumWaferData = nData;
    PadLifeModel.UpdateDate = repmat({datestr(now,'yyyymmddHHMMSSFFF')}, nData, 1);
    PadLifeModel.WaferID = WaferID(index);
    PadLifeModel.WaferCount = WaferCount;
    PadLifeModel.PadUsedTime = PadUsedTime(index);
    PadLifeModel.PoliCondi = PoliCondi(index);
    PadLifeModel.ThickData = ThickData(index);
    % Need to do something that same data should be removed.
    [PadLifeModel]=removeDuplicatePadLifeModels(PadLifeModel);
    %

function pb_ExportPadLifeModel_Callback(hObject, eventdata)     
try
    handles=guidata(gcf);
    StatusComment('');
    WorkFolder = get(handles.edt_WorkFolder,'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    DataFolder = GetDataFolder();
    DataFolder = [WorkFolder DataFolder];
    if ~any(strcmp(DataFolder(end), {'\', '/'}))
        DataFolder = [DataFolder, '\'];
    end
    if exist(DataFolder, 'dir') == 0
        mkdir(DataFolder);
    end
    
    TableNo = GetTableNo();
    groupname = get(handles.edit_GroupName, 'String');
    Status = get(handles.edit_PadLifeModel_Status, 'String');
    
    if strcmp(groupname, '') 
        errordlg('Error: groupname is illegal.');
        return
%     elseif ~strcmp(Status, 'Registered')
%         errordlg('Error: Status is illegal.');
%         return
    end

    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, PadLifeModel ] = GetPadLifeModel(groupname, TableNo);
    if Err == 0 && Warn == 0 
        if isempty(PadLifeModel)
            PadLifeModel.NumWaferData = 0;
        end
    else
        errordlg('Error: Groupinfo file may be broken.');
        return
    end
    
    if isfield(PadLifeModel, 'FileName') && ~isempty(PadLifeModel.FileName)
        FileName = PadLifeModel.FileName;
    else
        FileName = ['PadLifeModel_Table' TableNo2Str(TableNo) '_' groupname];
    end
    [fname,dpath, FilterIndex] = uiputfile('*.csv','Save Pad Life Model file',[DataFolder FileName]);
    if FilterIndex~=0
        [NumABP, NumGRP, NumLRP] = GetAirbagNum(TableNo);
        nData = PadLifeModel.NumWaferData;
        
        [fp] = fopen([dpath fname], 'w');
        if fp == 0
            errordlg('Error: File cannot open.');
            return
        end
        
        strlabel='Case No';
        for i_Data = 1:nData
            strlabel = [strlabel ',' num2str(i_Data)];
        end
        fprintf(fp, [strlabel '\r\n']);
        
        strlabel='Wafer ID';
        for i_Data = 1:nData
            strlabel = [strlabel ',' PadLifeModel.WaferID{i_Data}];
        end
        fprintf(fp, [strlabel '\r\n']);
        
        strlabel='Wafer Count';
        for i_Data = 1:nData
            strlabel = [strlabel ',' num2str(PadLifeModel.WaferCount(i_Data))];
        end
        fprintf(fp, [strlabel '\r\n']);
        
        for i_ab = 1:NumABP
            strlabel = ['A' num2str(i_ab) 'P'];
            for i_Data = 1:nData
                ABP = PadLifeModel.PoliCondi{i_Data}.ABP;
                strlabel = [strlabel ',' num2str(ABP(i_ab))];
            end
            fprintf(fp, [strlabel '\r\n']);
        end
        
        if NumGRP>0
            strlabel = 'GRP';
            for i_Data = 1:nData
                ABP = PadLifeModel.PoliCondi{i_Data}.ABP;
                strlabel = [strlabel ',' num2str(ABP(NumABP+1))];
            end
            fprintf(fp, [strlabel '\r\n']);
        end
        
        for i_ab = 1:NumLRP
            strlabel = ['LRP' num2str(i_ab)];
            for i_Data = 1:nData
                ABP = PadLifeModel.PoliCondi{i_Data}.ABP;
                strlabel = [strlabel ',' num2str(ABP(NumABP+NumGRP+i_ab))];
            end
            fprintf(fp, [strlabel '\r\n']);
        end
        
        strlabel = '';
        for i_Data = 1:nData
                strlabel = [strlabel ','];
        end
        fprintf(fp, [strlabel '\r\n']);
        
        strlabel = 'Radius';
        for i_Data = 1:nData
            strlabel = [strlabel ','];
        end
        fprintf(fp, [strlabel '\r\n']);
        
        if PadLifeModel.NumWaferData > 0
            NumThickData = PadLifeModel.ThickData{1}.NumThickData;
            for iThick = 1:NumThickData
                R_Point = PadLifeModel.ThickData{1}.R_Point;
                strlabel = num2str(R_Point(iThick));
                for i_Data = 1:nData
                    RemRate = PadLifeModel.ThickData{i_Data}.RemRate;
                    strlabel = [strlabel ',' num2str(RemRate(iThick))];
                end
                fprintf(fp, [strlabel '\r\n']);
            end
        end
        
        fclose(fp);
        
        StatusComment(['Pad Life Model data was exported to ' fname '.']);
    end
catch
    errordlg('Error happened during exporting Pad Life Model data.');
end    
    
%% CMP Model Windowの表示
function handles = UpdateCMPModelWindow(handles, Status)
    
    cla(handles.grp_CMPModel, 'reset');
    
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    TableNo = GetTableNo();
    GroupName = GetGroupName();
    if isempty(GroupName)
        return
    end
        
    switch Status
        case 'CMPModel'
            [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during calling SetWorkFolder function.');
                return
            end     
            
            [ Err, Warn, CMPModel ] = GetCMPModelAPC(GroupName, TableNo);
            if Err ~= 0 || Warn ~= 0
                errordlg(['Error happened during calling GetCMPModelAPC function. Error code: ' num2str(Err)]);
                return
            end 
        case 'CMPModel_Register'
            CMPModel = GetTempCMPModel();
    end
    
    if ~isempty(CMPModel)
        handles = PlotCMPModel(handles, CMPModel);
    end
    
function [handles] = PlotCMPModel(handles, CMPModel)
    
    if all(isfield(CMPModel, {'NumData', 'A', 'B', 'radius', 'CMPModel_Label'}))
        NumData = CMPModel.NumData;
        radius = CMPModel.radius;
        C = CMPModel.A;
        D = CMPModel.B;
        CMPModel_Label = CMPModel.CMPModel_Label;
        
        hAx = plotyy(handles.grp_CMPModel, radius, C, radius, D);
        
        xlabel('Radial position [mm]');
        strYAxis = 'Response factor [A/(s*hPa)]';
        ylabel(hAx(1),strYAxis);
        ylabel(hAx(2),'Offset [A/s]');
        grid on
        legend( hAx(1),CMPModel_Label(1:end-1), 'location','north','Orientation','horizontal');
        % Feature:Show_Airbag_Area
        if  ~strcmp(getUserLevel(),'User')
            hold on
            [AreaOuterRadius] = Get_AreaOuterRadius(handles);
            if ~isempty(AreaOuterRadius)
                for i = 1:numel(AreaOuterRadius)
                    yLimits = get(handles.grp_CMPModel, 'YLim');
                    plot(handles.grp_CMPModel, [AreaOuterRadius(i) AreaOuterRadius(i)], yLimits, 'r--', 'HandleVisibility', 'off','Tag','ShowAreaBondary');
                end
            end
            hold off
        end
        % Feature:Show_Airbag_Area
		handles.hLine1 = hAx(1);
        handles.hLine2 = hAx(2);
        
    else
        errordlg('CMP Model is empty.');
        return
    end
    
function pb_CMPModel_Register_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    CMPModel = GetTempCMPModel();
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    GroupName = GetGroupName();
    TableNo = GetTableNo();
    
    [ Err, Warn ] = SetWorkFolderAPC( WorkFolder );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetWorkFolder function.');
        return
    end    
    
    [ Err, Warn, OldCMPModel ] = GetCMPModelAPC(GroupName, TableNo);
    if ~isempty(OldCMPModel)
        selection = questdlg(['Overwrite CMP Model of Table:' TableNo2Str(TableNo) ', Groupname:' GroupName '?'], 'Confirmation', 'Overwrite', 'Cancel', 'Cancel');
        if strcmp(selection, 'Cancel');
            return
        end
    end

    flgClearLatestStdPressure = 0;
    [ Err, Warn, LatestStdPressure ] = GetLatestStdPressure(GroupName, TableNo);
    if Err==0 && Warn==0 && ~isempty(LatestStdPressure) && ~isempty(LatestStdPressure.ModelInfo) && isempty(LatestStdPressure.ModelInfo.CMPModel) 
        flgClearLatestStdPressure = 1;
    end

    flgClearBaseStdPressure = 0;
    [ Err, Warn, BaseStdPressure ] = GetBaseStdPressure(GroupName, TableNo);
    if Err==0 && Warn==0 && ~isempty(BaseStdPressure) && ~isempty(BaseStdPressure.ModelInfo) && isempty(BaseStdPressure.ModelInfo.CMPModel) 
        flgClearBaseStdPressure = 1;
    end

    flgClearRefStdPressure = 0;
    for i_ref = 1:5
        [ Err, Warn, RefStdPressure ] = GetRefStdPressure(GroupName, i_ref, TableNo);
        if Err==0 && Warn==0 && ~isempty(RefStdPressure) && ~isempty(RefStdPressure.ModelInfo) && isempty(RefStdPressure.ModelInfo.CMPModel) 
            flgClearRefStdPressure = 1;
            break
        end
    end
    
    if flgClearBaseStdPressure || flgClearLatestStdPressure || flgClearRefStdPressure
        if flgClearBaseStdPressure
            strquest = 'Base Model will be deleted. Will you continue?';
            selection = questdlg(strquest, 'Confirmation', 'Continue', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel')
                return
            end
        end
        if flgClearLatestStdPressure
            strquest = 'Latest Model will be deleted. Will you continue?';
            selection = questdlg(strquest, 'Confirmation', 'Continue', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel')
                return
            end
        end
        if flgClearRefStdPressure
            strquest = 'Reference Model will be deleted. Will you continue?';
            selection = questdlg(strquest, 'Confirmation', 'Continue', 'Cancel', 'Cancel');
            if strcmp(selection, 'Cancel')
                return
            end
        end
        
        if flgClearLatestStdPressure
            [ Err, Warn ] = SetLatestStdPressure( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting latest model data.');
                return
            end
        end
        if flgClearBaseStdPressure
            [ Err, Warn ] = SetBaseStdPressure( GroupName, [], TableNo );
            if Err ~= 0 || Warn ~= 0
                errordlg('Error happened during deleting base model data.');
                return
            end
        end
        if flgClearRefStdPressure
            for i_ref = 1:5
                [ Err, Warn, RefStdPressure ] = GetRefStdPressure(GroupName, i_ref, TableNo);
                if Err==0 && Warn==0 && ~isempty(RefStdPressure) && ~isempty(RefStdPressure.ModelInfo) && isempty(RefStdPressure.ModelInfo.CMPModel) 
                    SetRefStdPressure( GroupName, [], i_ref, TableNo );
                end
            end
        end
    end
    
    CMPModel.UpdateDate = datestr(now, 'yyyymmddHHMMSS');
    [ Err, Warn ] = SetCMPModelAPC( GroupName, CMPModel, TableNo );
    if Err ~= 0 || Warn ~= 0
        errordlg('Error happened during calling SetCMPModel function.');
        return
    end
        
    UpdateWindow();  
    SetPanelStatus_Callback(hObject, eventdata, 'GroupInfo');
    StatusComment('Arealess model was registered');
catch
    errordlg('Error happened during registering CMP model data.');
end

function pb_CMPModel_Back_Callback(hObject, eventdata)
try
    StatusComment('');
    SetPanelStatus_Callback(hObject, eventdata, 'GroupInfo');
catch
    errordlg('Error happened during rollbacking CMP model data.');
end

function UpdateGraphRange_Callback(hObject, eventdata)
try
    handles=guidata(gcf);
    StatusComment('');
    UpdateGraphRange(handles);
catch
    errordlg('Error happened during updating graph range.');
end

function UpdateGraphRange(handles)
    % Feature:Show_Airbag_Area
    oldAreaBondary = findall(handles.hLine1, 'Tag', 'ShowAreaBondary');

    if ~isempty(oldAreaBondary)
        delete(oldAreaBondary);
    end
    % Feature:Show_Airbag_Area
    if ~isempty(handles.hLine1)
        xlim(handles.hLine1, 'auto');
        ylim(handles.hLine1, 'auto');
    end
    if ~isempty(handles.hLine2)
        xlim(handles.hLine2, 'auto');
        ylim(handles.hLine2, 'auto');
    end
    if get(handles.cb_AutoRange, 'Value') ~= get(handles.cb_AutoRange, 'Max')
        xmin = str2double(get(handles.edit_X_Min, 'String'));
        xmax = str2double(get(handles.edit_X_Max, 'String'));
        ymin1 = str2double(get(handles.edit_Y1_Min, 'String'));
        ymax1 = str2double(get(handles.edit_Y1_Max, 'String'));
        ymin2 = str2double(get(handles.edit_Y2_Min, 'String'));
        ymax2 = str2double(get(handles.edit_Y2_Max, 'String'));
        
        if ~isempty(handles.hLine1)
            % --- Process X Axis ---
            newXLim = get(handles.hLine1, 'XLim');
            if ~isnan(xmin), newXLim(1) = xmin; end
            if ~isnan(xmax), newXLim(2) = xmax; end
            
            if newXLim(1) < newXLim(2)
                set(handles.hLine1, 'XLim', newXLim);
            end

            % --- Process Y1 Axis ---
            newYLim1 = get(handles.hLine1, 'YLim');
            if ~isnan(ymin1), newYLim1(1) = ymin1; end
            if ~isnan(ymax1), newYLim1(2) = ymax1; end
            
            if newYLim1(1) < newYLim1(2)
                set(handles.hLine1, 'YLim', newYLim1);
            end
        end

        if ~isempty(handles.hLine2)
            % --- Sync X Axis with hLine1 ---
            set(handles.hLine2, 'XLim', get(handles.hLine1, 'XLim'));

            % --- Process Y2 Axis ---
            newYLim2 = get(handles.hLine2, 'YLim');
            if ~isnan(ymin2), newYLim2(1) = ymin2; end
            if ~isnan(ymax2), newYLim2(2) = ymax2; end
            
            if newYLim2(1) < newYLim2(2)
                set(handles.hLine2, 'YLim', newYLim2);
            end
        end
    end
    % --- Feature: Dynamic_X_Grid_Control ---
    if ~isempty(handles.hLine1)
        % 1. Get the current X-axis limits after auto-scale or manual input
        x_lim = get(handles.hLine1, 'XLim');
        x_width = x_lim(2) - x_lim(1);

        % 2. Determine the spacing based on the span of the X-axis
        if x_width <= 20
            x_spacing = 1;      % Narrow range (e.g., 130-140): Grid every 1 unit
        elseif x_width <= 100
            x_spacing = 5;      % Medium range: Grid every 5 units
        elseif x_width <= 200
            x_spacing = 10;     % Large range (e.g., 0-150): Grid every 10 units
        else
            x_spacing = 50;     % Very large range: Grid every 50 units
        end

        % 3. Calculate tick positions aligned to the spacing
        % ceil/floor ensures ticks land on clean integers
        first_tick = ceil(x_lim(1) / x_spacing) * x_spacing;
        last_tick = floor(x_lim(2) / x_spacing) * x_spacing;
        new_x_ticks = first_tick : x_spacing : last_tick;

        % 4. Apply ticks to axes (Grid lines follow the Ticks automatically)
        set(handles.hLine1, 'XTick', new_x_ticks);
        set(handles.hLine1, 'XGrid', 'on');

        % 5. Synchronize hLine2 if it exists
        if ~isempty(handles.hLine2)
            set(handles.hLine2, 'XTick', new_x_ticks);
            set(handles.hLine2, 'XGrid', 'on');
        end
    end
    % --- End Feature: Dynamic_X_Grid_Control ---
    % Feature:Show_Airbag_Area
    if  ~strcmp(getUserLevel(),'User') && isempty(handles.hLine2)
        [AreaOuterRadius] = Get_AreaOuterRadius(handles);
        yLimits = get(handles.grp_Profile, 'YLim');
        hold on;
        for i = 1:numel(AreaOuterRadius)
            plot(handles.grp_Profile, ...
                [AreaOuterRadius(i) AreaOuterRadius(i)], yLimits, ...
                'r--', 'HandleVisibility', 'off','Tag','ShowAreaBondary');
        end
        hold off;
    end
    % Feature:Show_Airbag_Area
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   共通処理部
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%% Polishingエアバッグ数のアクセス関数
function SetAirbagNum(in_airbagnum, in_grpnum, in_lrpnum)
switch nargin
    case 1
        funcAirbagNum(1, in_airbagnum);
    case 2
        funcAirbagNum(1, in_airbagnum, in_grpnum);
    case 3
        funcAirbagNum(1, in_airbagnum, in_grpnum, in_lrpnum);
end

function [out_airbagnum, out_grpnum, out_lrpnum] = GetAirbagNum(TableNo, strOldDataFolder)
    out_airbagnum = 0;
    out_grpnum = 0; 
    out_lrpnum = 0;
    
    if nargin == 0
        [out_airbagnum, out_grpnum, out_lrpnum] = funcAirbagNum(2);
        return
    else
        if ischar(TableNo)
            TableStr = TableNo;
            TableNo = TableStr2No(TableNo);
        else
            [TableStr] = TableNo2Str(TableNo);
        end
        
        
        handles = guidata(gcf);
        if isfield(handles, 'edt_WorkFolder')
            WorkFolder = get(handles.edt_WorkFolder, 'String');
            if ~isempty(WorkFolder) && ~any(strcmp(WorkFolder(end), {'\', '/'}))
                WorkFolder = [WorkFolder, '\'];
            end
            
            if nargin >= 2 && ~strcmp(strOldDataFolder, 'Current')
                WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' strOldDataFolder];
                if ~any(strcmp(WorkFolder(end), {'\', '/'}))
                    WorkFolder = [WorkFolder '\'];
                end
            end
            [ SD_FileName ] = GetTempFileName_SD( TableNo );
            SD_FileName = [WorkFolder, SD_FileName];
            if exist(SD_FileName, 'file') ~= 0
                data = load(SD_FileName, 'CalcCondi');
                if isfield(data, 'CalcCondi');
                    CalcCondi = data.CalcCondi;
                    out_airbagnum = CalcCondi.NumABP;
                    out_grpnum = CalcCondi.NumGRP;
                    out_lrpnum = CalcCondi.NumLRP;
                    return
                end
            end
        end
        InifileName = GetInifileName();
        [ Err, ReturnedData ] = ReadInifile( ['TableInfo_' TableStr], 'NumABP', InifileName, 'number');
        if Err == 0 
            out_airbagnum = ReturnedData;
        end
        [ Err, ReturnedData ] = ReadInifile( ['TableInfo_' TableStr], 'NumGRP', InifileName, 'number');
        if Err == 0 
            out_grpnum = ReturnedData;
        end
        [ Err, ReturnedData ] = ReadInifile( ['TableInfo_' TableStr], 'NumLRP', InifileName, 'number');
        if Err == 0 
            out_lrpnum = ReturnedData;
        end
    end
    
function [out_airbagnum, out_grpnum, out_lrpnum] = funcAirbagNum(in_mode, in_airbagnum, in_grpnum, in_lrpnum)
persistent AirbagNump GrpNump LrpNump

out_airbagnum = [];
out_grpnum = [];
out_lrpnum = [];

if any(isnan([AirbagNump GrpNump LrpNump]))
    AirbagNump = [];
    GrpNump = [];
    LrpNump = [];
end
switch in_mode
    case 1 % SetAirbagNum
        AirbagNump = in_airbagnum;
        if nargin >= 3
            GrpNump = in_grpnum;
        end
        if nargin >= 4
            LrpNump = in_lrpnum;
        end
    case 2 % GetAirbagNum
        out_airbagnum = AirbagNump;
        out_grpnum = GrpNump;
        out_lrpnum = LrpNump;
end

% GRP数の取得
function [out_grpname] = GetGrpName(in_grpno, in_TableNo, strOldDataFolder)
if nargin == 1
    [airbagnum, grpnum, lrpnum] = GetAirbagNum();
elseif nargin == 2
    [airbagnum, grpnum, lrpnum] = GetAirbagNum(in_TableNo);
else
    [airbagnum, grpnum, lrpnum] = GetAirbagNum(in_TableNo, strOldDataFolder);
end
if in_grpno > grpnum
    out_grpname = 'None';
    return
end

if lrpnum == 0
    out_grpname = 'RRP';
else
    out_grpname = 'GRP';
end
if in_grpno >=2
    out_grpname = [out_grpname num2str(in_grpno)];
end

% LRP数の取得
function [out_lrpname] = GetLrpName(in_lrpno, in_TableNo, strOldDataFolder)
if nargin == 1
    [airbagnum, grpnum, lrpnum] = GetAirbagNum();
elseif nargin == 2
    [airbagnum, grpnum, lrpnum] = GetAirbagNum(in_TableNo);
else
    [airbagnum, grpnum, lrpnum] = GetAirbagNum(in_TableNo, strOldDataFolder);
end
    
if in_lrpno > lrpnum
    out_lrpname = 'None';
    return
end

if lrpnum == 1
    out_lrpname = 'LRP';
elseif lrpnum == 2
    if in_lrpno == 1
%        out_lrpname = 'LRP LE';
        out_lrpname = 'LRP TE';
    elseif in_lrpno == 2
%        out_lrpname = 'LRP TE';
        out_lrpname = 'LRP LE';
    end
else
    out_lrpname = ['LRP' num2str(in_lrpno)];
end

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
        
function SetBaseStdPressureAPC(in_BaseStdPressure)
    funcBaseStdPressureAPC(1, in_BaseStdPressure);

function [out_BaseStdPressure] = GetBaseStdPressureAPC()
    [out_BaseStdPressure] = funcBaseStdPressureAPC(2);

function [out_BaseStdPressure] = funcBaseStdPressureAPC(in_mode, in_BaseStdPressure)
    persistent p_BaseStdPressure
    
    out_BaseStdPressure = [];
    switch in_mode
        case 1 % SetBaseStdPressureAPC
            p_BaseStdPressure = in_BaseStdPressure;
        case 2 % GetBaseStdPressureAPC
            out_BaseStdPressure = p_BaseStdPressure;
    end
    
function SetBasePreThickAPC(in_BasePreThick)
    funcBasePreThickAPC(1, in_BasePreThick);

function [out_BasePreThick] = GetBasePreThickAPC()
    [out_BasePreThick] = funcBasePreThickAPC(2);

function [out_BasePreThick] = funcBasePreThickAPC(in_mode, in_BasePreThick)
    persistent p_BasePreThick
    
    out_BasePreThick = [];
    switch in_mode
        case 1 % SetBasePreThickAPC
            p_BasePreThick = in_BasePreThick;
        case 2 % GetBasePreThickAPC
            out_BasePreThick = p_BasePreThick;
    end
    
function SetReferencedWafer(in_ReferencedWafer)
    funcReferencedWafer(1, in_ReferencedWafer);

function [out_ReferencedWafer] = GetReferencedWafer()
    [out_ReferencedWafer] = funcReferencedWafer(2);

function [out_ReferencedWafer] = funcReferencedWafer(in_mode, in_ReferencedWafer)
    persistent p_ReferencedWafer

    out_ReferencedWafer = [];
    
    switch in_mode
        case 1
            p_ReferencedWafer = in_ReferencedWafer;
        case 2
            out_ReferencedWafer = p_ReferencedWafer;
    end
    
% Table番号取得    
function [TableStr] = TableNo2Str(TableNo)
    switch TableNo
        case 1
            TableStr = 'A';
        case 2
            TableStr = 'B';
        case 3
            TableStr = 'C';
        case 4
            TableStr = 'D';    
    end
            
function [TableNo] = TableStr2No(TableStr)
    switch TableStr
        case 'A'
            TableNo = 1;
        case 'B'
            TableNo = 2;
        case 'C'
            TableNo = 3;
        case 'D'
            TableNo = 4;    
    end
    
function [TableNo] = GetTableNo()
    handles = guidata(gcf);
    TableNo = get(handles.pum_TableNo, 'Value');

function [TableStr] = GetTableStr()
    [TableStr] = TableNo2Str(GetTableNo());
    
function [OldDataFolder] = GetOldDataFolder()  
    handles = guidata(gcf);
    strOldDataFolder = get(handles.pum_OldDataFolder, 'String');
    valOldDataFolder = get(handles.pum_OldDataFolder, 'Value');    
    if isempty(strOldDataFolder) || isempty(valOldDataFolder)
        OldDataFolder = '';
        return
    end
    if iscell(strOldDataFolder)
        OldDataFolder = strOldDataFolder{valOldDataFolder};
    else
        OldDataFolder = strOldDataFolder;
    end

function [GroupName] = GetGroupName()
    handles = guidata(gcf);
    menu_GroupNameList = get(handles.lb_GroupNameList, 'String');
    val_GroupNameList=get(handles.lb_GroupNameList, 'Value');
    if ~isempty(menu_GroupNameList) && ~isempty(val_GroupNameList) && val_GroupNameList <= numel(menu_GroupNameList)
        GroupName = menu_GroupNameList{val_GroupNameList};
    else
        GroupName = '';
    end
    
function [out_InifileName] = GetInifileName()
    [out_InifileName] = funcInifileName(2);
    
function SetInifileName(in_InifileName)
    funcInifileName(1, in_InifileName);

function [out_InifileName] = funcInifileName(in_mode, in_InifileName)
    persistent p_InifileName
    
    out_InifileName = '';
    
    switch in_mode
        case 1
            p_InifileName = in_InifileName;
        case 2
            out_InifileName = p_InifileName;
    end
    
function SetDataFolder( in_DataFolder )
%SETWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述
    funcDataFolder( 1, in_DataFolder );

function [out_DataFolder] = GetDataFolder()
%SETWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述
    [out_DataFolder] = funcDataFolder( 2 );    
    
function [ out_DataFolder ] = funcDataFolder( in_mode, in_DataFolder )
%FUNCWORKFOLDER この関数の概要をここに記述
%   詳細説明をここに記述
    persistent p_DataFolder
    
    out_DataFolder = '';
    
    switch in_mode
        case 1 % SetDataFolder
            p_DataFolder = in_DataFolder;
            
        case 2 % GetDataFolder
            out_DataFolder = p_DataFolder;
    end

% Panel Statusの設定    
function SetPanelStatus(in_PanelStatus)
    funcPanelStatus(1, in_PanelStatus);
    
function [out_PanelStatus] = GetPanelStatus()
    [out_PanelStatus] = funcPanelStatus(2);
    
function [out_PanelStatus] = funcPanelStatus(in_mode, in_PanelStatus)
    persistent p_PanelStatus
    
    out_PanelStatus = [];
    switch in_mode
        case 1
            p_PanelStatus = in_PanelStatus;
        case 2
            out_PanelStatus = p_PanelStatus;
    end
    
function StatusComment(in_Comment)
    handles = guidata(gcf);
    set(handles.edt_Comment, 'String', in_Comment);
    
function [PadLifeModel] = removeDuplicatePadLifeModels(PadLifeModel)
    WaferCount=PadLifeModel.WaferCount;
    PoliCondi=PadLifeModel.PoliCondi;
    ThickData=PadLifeModel.ThickData;
    NumWaferData=PadLifeModel.NumWaferData;
    % Initialize a boolean array to track unique data
    isUnique = true(1, NumWaferData);

    % Loop through each element in the index
    for i = 1:NumWaferData - 1
        if ~isUnique(i) % If the current data has been identified as a duplicate, skip it
            continue;
        end
        for j = i + 1:NumWaferData
            if WaferCount(i) ~= WaferCount(j) % If the counts are different, stop checking for duplicates
                break;
            end
            if ~isUnique(j) % If the current data has been identified as a duplicate, skip it
                continue;
            end
            % If the condition and thickness data (rounded to 4 decimal places) are the same, mark the data as a duplicate
            if isequal(PoliCondi(i), PoliCondi(j)) && ...
               isequal(round(ThickData{i}.RemRate * 10000), round(ThickData{j}.RemRate * 10000))
                isUnique(j) = false;
            end
        end
    end
    % Remove Duplicate PadLifeModels
    
    PadLifeModel.NumWaferData=sum(isUnique);
    PadLifeModel.UpdateDate=PadLifeModel.UpdateDate(isUnique);
    PadLifeModel.WaferID=PadLifeModel.WaferID(isUnique);
    PadLifeModel.WaferCount=PadLifeModel.WaferCount(isUnique);
    PadLifeModel.PadUsedTime=PadLifeModel.PadUsedTime(isUnique);
    PadLifeModel.PoliCondi=PadLifeModel.PoliCondi(isUnique);
    PadLifeModel.ThickData=PadLifeModel.ThickData(isUnique);
    
%Feature:Show_Airbag_Area
function [AreaOuterRadius] = Get_AreaOuterRadius(handles)
    AreaOuterRadius = [];
    %Setting the WorkFolder
    WorkFolder = get(handles.edt_WorkFolder, 'string');
    if ~any(strcmp(WorkFolder(end), {'\', '/'}))
        WorkFolder = [WorkFolder '\'];
    end
    
    TableNo = GetTableNo();
    
    OldDataFolder = GetOldDataFolder(); 
    if isempty(OldDataFolder)
        return
    end
    
    if ~strcmp(OldDataFolder, 'Current')
        WorkFolder = [WorkFolder 'OldData' num2str(TableNo) '\' OldDataFolder];
        if ~any(strcmp(WorkFolder(end), {'\', '/'}))
            WorkFolder = [WorkFolder '\'];
        end
    end
    %Read the tempSD to get AreaOuterRadius
    tempFileName_SD = GetTempFileName_SD( TableNo );
    FileName_SD = [WorkFolder tempFileName_SD];
    if exist(FileName_SD, 'file') == 0
        errordlg(['Error:' tempFileName_SD ' does not exist.']);
        return
    end
    data_SD = load(FileName_SD, 'CalcCondi');

    if ~all(isfield(data_SD, {'CalcCondi'}))
        errordlg(['Error:' tempFileName_SD ' may not match version.']);
        return
    end

    CalcCondi = data_SD.CalcCondi;
    AreaOuterRadius = CalcCondi.AreaOuterRadius;
%Feature:Show_Airbag_Area
%Feature:Show_UserLevel
function menu_UserLevel_Callback(hObject, eventdata)
    % Get current level
    currentLevel = getUserLevel();

    % If currentLevel is empty, set default
    if isempty(currentLevel)
        currentLevel = 'User';
    end

    % Create input dialog
    prompt = {'Enter user level:'};
    dlg_title = 'User Level';
    num_lines = 1;
    defaultans = {currentLevel};

    % Show input dialog
    answer = inputdlg(prompt, dlg_title, num_lines, defaultans);

    % Process the input if user didn't cancel
    if ~isempty(answer)
        userInput = answer{1};

        % Validate input (only Engineer or Expert allowed)
        if strcmp(userInput, 'Engineer') || strcmp(userInput, 'Expert')
            % Valid input
        else
            userInput = 'User';
        end
        setUserLevel(userInput);

        handles=guidata(gcf);
        switch getUserLevel
            case 'User'
                % Reset Menu values
                SetDisplayOption(0);
                SetTrendXAxisOption(1);
                
                set(handles.menu_GraphSettings, 'Visible', 'off');
            otherwise
                set(handles.menu_GraphSettings, 'Visible', 'on');
        end
        UpdateMenu();

        switch getUserLevel
            case 'User'
                menu_TrendItem={'Process Time', 'Airbag Pressure', ...
                    'Initial/Mean', 'Initial/Range', 'Initial/Sigma', ...
                    'Remain/Mean', 'Remain/Range', 'Remain/Sigma', ...
                    'Removal/Mean', 'Removal/Range', 'Removal/Sigma'};
                menu_ProfileItem={'Remain Profile', 'Removal Profile'};
            otherwise
                menu_TrendItem={'Process Time', 'Airbag Pressure', ...
                    'Initial/Mean', 'Initial/Range', 'Initial/Sigma', ...
                    'Remain/Mean', 'Remain/Range', 'Remain/Sigma', ...
                    'Removal/Mean', 'Removal/Range', 'Removal/Sigma', ...
                    'Rate/Mean', 'Rate/Range', 'Rate/Sigma', ...
                    'Model/Mean', 'Model/Range', 'Model/Sigma', ...
                    'Airbag Pressure/Mean', 'Priority',...
                    'Error', 'Refer Wafer', 'Predict Error'};
                menu_ProfileItem={'Remain Profile', 'Removal Profile', 'Rate Profile','Model Profile', 'Predict Profile'};
        end
        
        set(handles.(['pum_TrendData' num2str(1)]), 'String', menu_TrendItem);
        set(handles.(['pum_TrendData' num2str(2)]), 'String', menu_TrendItem);
        set(handles.('pum_ProfileItem'), 'String', menu_ProfileItem);
        set(handles.(['pum_TrendData' num2str(1)]), 'Value', 1);
        set(handles.(['pum_TrendData' num2str(2)]), 'Value', 1);
        set(handles.('pum_ProfileItem'), 'Value', 1);
        
        UpdateWindow(); 
    end

% UserLevel Setting
function setUserLevel(in_UserLevel)
    funcUserLevel(1, in_UserLevel);

function out_UserLevel = getUserLevel()
    out_UserLevel = funcUserLevel(2);

function out_UserLevel = funcUserLevel(in_mode, in_UserLevel)
    persistent p_UserLevel

    % Initialize p_UserLevel if it's empty
    if isempty(p_UserLevel)
        p_UserLevel = 'User';
    end
    out_UserLevel = [];
    switch in_mode
        case 1
            p_UserLevel = in_UserLevel;
        case 2
            out_UserLevel = p_UserLevel;
    end
%Feature:Show_UserLevel


%% ========== Trend X Axis Option ==========
% 1 = NumWafer (default)
% 2 = ModelCount
% 3 = WaferCount
% 4 = Wafer ID

function SetTrendXAxisOption(in_Value)
%SETTRENDXAXISOPTION Set Trend X axis option
    funcTrendXAxisOption(1, in_Value);



function out_Value = GetTrendXAxisOption()
%GETTRENDXAXISOPTION Get Trend X axis option
    out_Value = funcTrendXAxisOption(2, []);



function out_Value = funcTrendXAxisOption(in_mode, in_Value)
%FUNCTRENDXAXISOPTION Persistent storage for Trend X axis option
    persistent p_TrendXAxisOption

    out_Value = [];
    switch in_mode
        case 1  % Set
            p_TrendXAxisOption = in_Value;
        case 2  % Get
            if isempty(p_TrendXAxisOption)
                p_TrendXAxisOption = 1;
            end
            out_Value = p_TrendXAxisOption;
    end



function xAxisName = GetTrendXAxisName()
%GETTRENDXAXISNAME Get X axis option name as string

    xAxisOption = GetTrendXAxisOption();
    switch xAxisOption
        case 1
            xAxisName = 'NumWafer';
        case 2
            xAxisName = 'ModelCount';
        case 3
            xAxisName = 'WaferCount';
        case 4
            xAxisName = 'WaferID';
        otherwise
            xAxisName = 'NumWafer';
    end



%% ========== Display Option ==========
% 0 = None
% 1 = Display Invalid Wafer only
% 2 = Display Error Wafer only
% 3 = Both (1 + 2)

function SetDisplayOption(in_Value)
%SETDISPLAYOPTION Set Display option
    funcDisplayOption(1, in_Value);



function out_Value = GetDisplayOption()
%GETDISPLAYOPTION Get Display option
    out_Value = funcDisplayOption(2, []);


function out_Value = funcDisplayOption(in_mode, in_Value)
%FUNCDISPLAYOPTION Persistent storage for Display option
    persistent p_DisplayOption

    out_Value = [];
    switch in_mode
        case 1  % Set
            p_DisplayOption = in_Value;
        case 2  % Get
            if isempty(p_DisplayOption)
                p_DisplayOption = 0;
            end
            out_Value = p_DisplayOption;
    end



function isEnabled = IsDisplayInvalidWafer()
%ISDISPLAYINVALIDWAFER Check if Display Invalid Wafer is enabled
    displayOption = GetDisplayOption();
    isEnabled = (displayOption == 1) || (displayOption == 3);



function isEnabled = IsDisplayErrorWafer()
%ISDISPLAYERRORWAFER Check if Display Error Wafer is enabled
    displayOption = GetDisplayOption();
    isEnabled = (displayOption == 2) || (displayOption == 3);

function SetFormatCheck(in_Value)
    funcFormatCheck(1, in_Value);

function out_Value = GetFormatCheck(in_Value)
    out_Value = funcFormatCheck(2, in_Value);

function out_Value = funcFormatCheck(in_mode, in_Value)
    persistent p_CheckedTable
    
    % Initialize if it's the very first time
    if isempty(p_CheckedTable)
        p_CheckedTable = []; 
    end

    out_Value = false; % Default return

    switch in_mode
        case 1  % SET: Add number to list
            % Only add if it is NOT already in the list (prevents duplicates)
            if isempty(in_Value)
                p_CheckedTable = []; 
            elseif ~any(p_CheckedTable == in_Value)
                p_CheckedTable(end+1) = in_Value; 
            end
        case 2  % GET: Check if exists
            % Check if in_Value matches any number in the list
                % 0 = Need Check / False
                % 1 = Already Checked / True
                out_Value = any(p_CheckedTable == in_Value);
    end

function isValid = CheckAllWafersHavePreAndPost(WaferData)
    isValid = false;
    if isempty(WaferData) || WaferData.NumWafer == 0
        return;
    end
    
    % Check if all selected wafers have valid Pre and Post data
    hasPre = ~isnan(WaferData.NumPreThickData) & (WaferData.NumPreThickData > 0);
    hasPost = ~isnan(WaferData.NumPostThickData) & (WaferData.NumPostThickData > 0);
    
    % Must be true for ALL selected wafers
    isValid = all(hasPre) && all(hasPost);
