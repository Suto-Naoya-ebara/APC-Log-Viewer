function [ControlOption, ConstraintCondi,  StdPressCondi, Err ] ...
    = LoadAPCParamIni_TEST(WfData, ControlOption, ConstraintCondi,  StdPressCondi, TableNumber, WorkFolder )
%LoadAPCParamIni この関数の概要をここに記述
%   詳細説明をここに記述
    if isfield(WfData, 'GroupName') == 0
        FileName = [WorkFolder 'IniFile\''_APCParam.ini'];
    else
        GroupName = WfData.GroupName;
        FileName = [WorkFolder 'IniFile\' GroupName '_T' num2str(TableNumber) '_APCParam.ini'];        
    end
    
    % GRPValid
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'GRPValid', FileName, 'number');
%     if Err == 0 && isfield(ControlOption, 'GRPValid')==0
%         if ReturnedData ==1 || ReturnedData ==0            
        ControlOption.GRPValid = ReturnedData;
%         else
%             Err == 1000000
%         end
%     end
    
    % LRPValid 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ControlOption', 'LRPValid', FileName, 'number');
%     if Err == 0 && isfield(ControlOption, 'LRPValid')==0
        ControlOption.LRPValid = ReturnedData;
%     end
    
    % GRPMax 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'GRPMax', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'GRPMax')==0
        ConstraintCondi.GRPMax = ReturnedData;
%     end
    
    % GRPMin 
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'GRPMin', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'GRPMin')==0
        ConstraintCondi.GRPMin = ReturnedData;
%     end
%     
    % LRPMax
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'LRPMax', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'LRPMax')==0
        ConstraintCondi.LRPMax = ReturnedData;
%     end
    
    % LRPMin
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'LRPMin', FileName, 'number');
%     if Err == 0 && isfield( ConstraintCondi, 'LRPMin')==0
        ConstraintCondi.LRPMin = ReturnedData;
%     end
    
    % StdPressCalcMode    
    [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'StdPressCalcMode', FileName, 'number');
%     if Err == 0 && isfield(StdPressCondi, 'StdPressCalcMode')==0
        StdPressCondi.StdPressCalcMode = ReturnedData;
%     elseif isnan(StdPressCondi.StdPressCalcMode)
%         StdPressCondi.StdPressCalcMode = ReturnedData;
%     end
     
    % AreaConsidInterference
    [ Err, ReturnedData, nSize ] = ReadInifile( 'StdPressCondi', 'AreaConsidInterference', FileName, 'number');
%     if Err == 0 && isfield(StdPressCondi, 'AreaConsidInterference')==0
        StdPressCondi.AreaConsidInterference = ReturnedData;
%     end
    
    % DiscrimCondi
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi1', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'DiscrimCondi1')==0
        ConstraintCondi.DiscrimCondi1 = ReturnedData;
%     end    
    [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi2', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'DiscrimCondi2')==0
        ConstraintCondi.DiscrimCondi2 = ReturnedData;
%     end    
        [ Err, ReturnedData, nSize ] = ReadInifile( 'ConstraintCondi', 'DiscrimCondi3', FileName, 'number');
%     if Err == 0 && isfield(ConstraintCondi, 'DiscrimCondi3')==0
        ConstraintCondi.DiscrimCondi3 = ReturnedData;
%     end
    

