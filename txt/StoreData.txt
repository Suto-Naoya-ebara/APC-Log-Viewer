function [ out_Err, out_Warn ] = StoreData( in_WfData, in_PoliCondi, in_ThickData, in_TableNumber )
%   StoreData : ウエハ情報をBufferファイルに保存　(ファイル管理方法要修正)
%
%   Input args
%       WfData                      : ウエハ情報構造体
%           .GroupName              : APCレシピのグループ名
%           .WaferID                : Wafer ID
%           .PadUsedTime            : パッド使用時間[s]
%           .flgBaseIniThick        : 当該GroupNameの初期膜厚基準データに設定するフラグ
%           .flgBaseStdPressure     : 当該GroupNameの標準圧力基準データに設定するフラグ
%           .flgStoreData           : CMPモデルに使用するかを設定するフラグ　0:使用しない、1:使用する
%           .PolishingProcessResult : 研磨が正常に終了したかのフラグ　0:正常終了、0以外：異常終了
%           .CtrlJobID
%           .ProcessJobID
%           .CarrierID
%           .SubstrateID
%           .TotalRecipeID
%           .Source
%           .Destination
%           .ProcessRoute
%           .CleanerRoute
%           .LotID
%           .StartTime
%           .EndingTime
%           .WaferCount
%       PoliCondi                   : 研磨条件構造体
%           .PoliTime               : 実研磨時間[s]
%           .ABP                    : エアバッグ圧力平均値[hPa]
%           .GRP                    : GRP圧力[hPa]
%           .LRP                    : LRP圧力[hPa]
%       ThickData                   : 膜厚情報構造体
%           .ThickUnit              : 膜厚単位設定フラグ(0:A, 1:nm)
%           .NumPreThickData
%           .NumPostThickData
%           .PreThick               : Pre膜厚[A/nm]
%           .PostThick              : Post膜厚[A/nm]
%           .Pre_X_Point            : Pre膜厚の測定位置X座標[mm]
%           .Pre_Y_Point            : Pre膜厚の測定位置Y座標[mm]
%           .Post_X_Point           : Post膜厚の測定位置X座標[mm]
%           .Post_Y_Point           : Post膜厚の測定位置Y座標[mm]
%       TableNumber                 : テーブル番号(1/2/3/4)
%
%   Output args

global g_MidData

out_Err = 0;
out_Warn = 0;

try
    StrDate = datestr(now,'yyyymmddHHMMSSFFF');
    [Err, WorkFolder] = GetWorkFolder();
    
    if Err == 0    
        if exist([WorkFolder 'Debug1\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug1\AirbagPressAPC\StoreData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_PoliCondi', 'in_ThickData', 'in_TableNumber');            
            FileName = [WorkFolder 'Debug1\AirbagPressAPC\AutoOutFile.ini'];            
            [Err , temp_Err, nSize] = ReadInifile( 'StoreData', 'out_Err', FileName, 'number');
            if Err == 0
                out_Err = temp_Err;
            end
            [Err , temp_Warn, nSize] = ReadInifile( 'StoreData', 'out_Warn', FileName, 'number');
            if Err == 0
                out_Warn = temp_Warn;
            end
            if out_Err ~= 0
                save([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn');
            elseif out_Warn ~= 0
                save([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn');
            else
                save([WorkFolder 'Debug1\AirbagPressAPC\StoreData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                    'out_Err', 'out_Warn');
            end     
            return
        elseif exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            CalcuStartTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-In' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'in_WfData', 'in_PoliCondi', 'in_ThickData', 'in_TableNumber', 'CalcuStartTime');
        end
    end
    
    WfData = Clone(in_WfData);
    
    PoliCondi = Clone(in_PoliCondi);
    ThickData = Clone(in_ThickData);
    TableNumber = Clone(in_TableNumber);
    
    % 計算結果異常判定機能
    if exist('in_AlarmCondi', 'var')
        AlarmCondi = Clone(in_AlarmCondi);
    else
        [ tempErr, tempWarn, tempAlarmCondi ] = GetAlarmCondi(WfData.GroupName, TableNumber);
        if tempErr==0 && tempWarn==0 && ~isempty(tempAlarmCondi)
            AlarmCondi = tempAlarmCondi;
        else
            AlarmCondi = GetDefaultAlarmCondi();
        end
    end
    
    WfData.StrDate = StrDate;
    [ tempErr, tempWarn, WfData.PadCount ] = GetPadCount(TableNumber);
    if tempErr~=0 || tempWarn~=0
        out_Err = 49;
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn');
        end
        return
    end
    
    [ Err, Warn, MidData ] = Sim_StoreData( WfData, PoliCondi, ThickData, AlarmCondi, TableNumber );
    
    out_Err = Clone(Err);
    out_Warn = Clone(Warn);
    g_MidData = MidData;
    
    if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
        if out_Err ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'MidData');
        elseif out_Warn ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-Warn(' num2str(out_Warn) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'MidData');
        else
            CalcuEndTime = datestr(now,'yyyymmddHHMMSSFFF');
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-Out' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'out_Err', 'out_Warn', 'CalcuEndTime');
        end
    end
    
catch ME
    out_Err = 59;
    if exist('ME', 'var') ~= 0 && exist('WorkFolder', 'var') ~= 0 && exist('in_TableNumber', 'var') ~= 0 && exist('StrDate', 'var') ~= 0
        if exist([WorkFolder 'Debug\AirbagPressAPC\'], 'dir') ~= 0
            save([WorkFolder 'Debug\AirbagPressAPC\StoreData-Error(' num2str(out_Err) ')' num2str(in_TableNumber) '_' StrDate '.mat'], ...
                'ME');
        end
    end
end
end

