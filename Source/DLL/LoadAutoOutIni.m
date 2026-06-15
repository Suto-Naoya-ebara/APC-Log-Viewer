function [QParam_out, Err ] ...
    = LoadAutoOutIni(WorkFolder,in_FunName,in_ParamName)
FileName = [WorkFolder 'APCParam\AutoOutFile.ini'];
switch in_FunName
    case 'SetWorkFolder'
        switch in_ParamName
            case 'out_Err'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'SetWorkFolder', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Warn'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'SetWorkFolder', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Version'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'SetWorkFolder', 'out_Version', FileName, 'number');
                if Err == 0
                    out_Version  = ReturnedData;
                end
                QParam_out = out_Version ;
            case 'SetWorkFolder_check'
                                [ Err, ReturnedData, nSize ] = ReadInifile( 'SetWorkFolder', 'SetWorkFolder_check', FileName, 'number');
                if Err == 0
                    SetWorkFolder_check  = ReturnedData;
                end
                QParam_out = SetWorkFolder_check ;
            otherwise
                Err = 1000;
                return
        end
    case 'InitializeData'
        switch in_ParamName
            case 'out_Err'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'InitializeData', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Warn'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'InitializeData', 'out_Warn ', FileName, 'number');
                if Err == 0
                    out_Warn= ReturnedData;
                end
                QParam_out = out_Warn;
                            case 'InitializeData_check'
                                [ Err, ReturnedData, nSize ] = ReadInifile( 'InitializeData', 'InitializeData_check', FileName, 'number');
                if Err == 0
                    InitializeData_check  = ReturnedData;
                end
                QParam_out = InitializeData_check ;
                
            otherwise
                Err = 1000;
                return
        end
    case 'StoreData'
        switch in_ParamName
            case 'out_Err'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'StoreData', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Warn'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'StoreData', 'out_Warn ', FileName, 'number');
                if Err == 0
                    out_Warn= ReturnedData;
                end
                QParam_out = out_Warn;
                        case 'StoreData_check'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'StoreData', 'StoreData_check ', FileName, 'number');
                if Err == 0
                    StoreData_check= ReturnedData;
                end
                QParam_out = StoreData_check;    
            otherwise
                Err = 1000;
                return
        end
    case 'DeleteData'
        switch in_ParamName
            case 'out_Err'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'DeleteData', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Warn'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'DeleteData', 'out_Warn ', FileName, 'number');
                if Err == 0
                    out_Warn= ReturnedData;
                end
                QParam_out = out_Warn;
                            case 'DeleteData_check'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'DeleteData', 'DeleteData_check ', FileName, 'number');
                if Err == 0
                    DeleteData_check= ReturnedData;
                end
                QParam_out = DeleteData_check;
            otherwise
                Err = 1000;
                return
        end
    case 'FeedbackPressure2'
        switch in_ParamName
            case 'out_Err'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_Err', FileName, 'number');
                if Err == 0
                    out_Err  = ReturnedData;
                end
                QParam_out = out_Err ;
            case 'out_Warn'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_Warn ', FileName, 'number');
                if Err == 0
                    out_Warn= ReturnedData;
                end
                QParam_out = out_Warn;
            case 'out_PoliTime'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_PoliTime', FileName, 'number');
                if Err == 0
                    out_PoliTime  = ReturnedData;
                end
                QParam_out = out_PoliTime ;
            case 'out_ABP'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_ABP ', FileName, 'number');
                if Err == 0
                    out_ABP= ReturnedData;
                end
                QParam_out = out_ABP;
            case 'out_GRP'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_GRP', FileName, 'number');
                if Err == 0
                    out_GRP  = ReturnedData;
                end
                QParam_out = out_GRP ;
            case 'out_LRP'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'out_LRP ', FileName, 'number');
                if Err == 0
                    out_LRP= ReturnedData;
                end
                QParam_out = out_LRP;
                            case 'FeedbackPressure2_check'
                [ Err, ReturnedData, nSize ] = ReadInifile( 'FeedbackPressure2', 'FeedbackPressure2_check ', FileName, 'number');
                if Err == 0
                    FeedbackPressure2_check= ReturnedData;
                end
                QParam_out = FeedbackPressure2_check;
            otherwise
                Err = 1000;
                return
        end
    otherwise
        Err = 1000;
        return
end

