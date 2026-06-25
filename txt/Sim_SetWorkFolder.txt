function [ Err, Warn, Version, middata ] = Sim_SetWorkFolder( WorkFolder )
%   SetWorkFolder 装置起動時にワークフォルダの設定をおこなう
%
%     Input args:
%       WorkFolder : Path of folder in which temporally files and log files are saved
%   
%     Output args:
%       Err : Error Code(正常時:0を返す)
%       Warn : Warning Code(正常時:0を返す)
%       Version
    global MAXBUFSIZE BUFSIZEADDR WAFERDATA_FILESIZE MAXGROUPINFO MAXPADINFO

    Err = 0;
    Warn = 0;
    middata = [];
    
    MAXBUFSIZE = 10000;
    BUFSIZEADDR = 2000;
    WAFERDATA_FILESIZE = 100;
    MAXGROUPINFO = 1000;
    MAXPADINFO = 10;
    
    %%% バージョン情報を返す
%    Version = '1.0.00'; % 初期版
%    Version = '1.0.01'; % 180124 FeedbackPressure読み出し時に出力値をDebugフォルダに出力するように変更
%    Version = '1.0.02'; % エリア干渉考慮機能追加
%    Version = '1.0.03'; % GRP, LRP制御機能追加
%    Version = '1.0.13'; % GRP, LRP制御機能追加
%    Version = '1.0.14'; % ConstraintCondi部分の不具合修正
%    Version = '1.0.15'; % 複数条件設定機能追加(評価版)
%    Version = '1.0.16'; % 複数条件設定機能追加(リリース版)
%    Version = '1.0.17'; % 不具合修正(XA対応版)
%    Version = '1.0.18'; % RefModel機能追加、PadLifeModel機能追加
%    Version = '1.0.19'; % 異Grpup間のFB、ControlGain機能追加
%    Version = '1.0.20'; % 異常検知機能追加
%    Version = '1.0.21'; % Gating
%    Version = '1.0.22'; % NaN対応
%    Version = '1.0.23'; % LargePadLifeModel
    Version = '1.0.24'; % Min Polish Amount
    
    %%% Workフォルダを設定する。フォルダが無い場合は作成する。
    if isdir(WorkFolder) ~= 1
        status = mkdir(WorkFolder);
        if status ~= 1
            Err = 1;
            return;
        end
    end
    
    %　ワークフォルダ名を内部メモリに保持
    funcWorkFolder( 1, WorkFolder );
    
end