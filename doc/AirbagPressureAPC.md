# This is the markdown file of Airbag Pressure APC

# The file saved in Mathwork
## GroupInfo
|Lv1|Lv2|Lv3|Type|Default Value|
|---|---|---|---|---|	
|GroupName
|LatestIniThick
|   |UpdateDate
|	|WaferID
|	|IniThickData		
|	|	|flgIniThick	
|	|	|ThickUnit	
|	|	|NumIniThickData	
|	|	|IniThick	
|	|	|Ini_X_Point	
|	|	|Ini_Y_Point	
|BaseIniThick			
|	|UpdateDate		
|	|WaferID		
|	|IniThickData		
|	|	|flgIniThick	
|	|	|ThickUnit	
|	|	|NumIniThickData	
|	|	|IniThick	
|	|	|Ini_X_Point	
|	|	|Ini_Y_Point	
|LatestStdPressure			
|	|UpdateDate		
|	|WaferID		
|	|StdPressInfo		
|	|	|WaferID	
|	|	|y0st	
|	|	|T0st	
|	|	|u0st	
|	|CMPModel		
|	|	|GroupName	
|	|	|FileName	
|	|	|Comment	
|	|	|NumData	
|	|	|radius	
|	|   |A	
|	|	|B	
|	|	|CMPModel_Label	
|	|DOE_K		
|BaseStdPressure			
|	|UpdateDate		
|	|WaferID		
|	|StdPressInfo		
|	|	|WaferID	
|	|	|y0st	
|	|	|T0st	
|	|	|u0st	
|	|CMPModel		
|	|	|GroupName	
|	|	|FileName	
|	|	|Comment	
|	|	|NumData	
|	|	|radius	
|	|	|A	
|	|	|B	
|	|	|CMPModel_Label	
|	|DOE_K		
|CMPModel			
|	|GroupName		
|	|FileName		
|	|Comment		
|	|NumData		
|	|radius		
|	|A		
|	|B		
|	|CMPModel_Label		
|RefStdPressure			
|			
|PadLifeModel			
|			
|LatestRecipe			
|			
|AlarmCondi			
|	|ProcessTimeAlarmType		
|	|RefProcessTime		
|	|ProcessTimeUnit		
|	|ProcessTimeIncMax		
|	|ProcessTimeDecMax		
|	|PreThickAlarmType		
|	|RefPreThick		
|	|PreThickUnit		
|	|PreThickIncMax		
|	|PreThickDecMax		
|   |PreThickAbnormalDataCountMax		
|	|PreThickNoDataInArea		
|	|RemProfAlarmType		
|	|RefRemProf		
|	|RemProfIncMax		
|	|RemProfDecMax		
|	|RemProfAbnormalAreaCountMax		
|	|RemProfAbnormalArealessPtCountMax	
|GatingCondi	same as Anomaly	
|   |GatingON/OFF

## FP /FeedbackPressure
|	|CreatedTime
|	|UpdatedTime
|	|NumStoredData
|	|BufSize
|	|WaferID
|	|Pre_ThickUnit
|	|Pre_Mean
|	|Pre_Range
|	|Pre_Sigma
|	|Post_ThickUnit
|	|Post_Mean
|	|Post_Range
|	|Post_Sigma
|	|Rem_ThickUnit
|	|Rem_Mean
|	|Rem_Range
|	|Rem_Sigma
|	|PoliTime
|	|ABP
|	|GRP
|	|LRP
|	|ConstraintCheck
|	|Trend_CtrlJobID
|	|Trend_ProcessJobID
|	|Trend_SubstrateID
|	|Trend_LotID
|	|Trend_StartTime
|	|Trend_EndingTime
## SD /StoreData
|	|CreatedTime
|	|UpdatedTime
|	|CalcCondi
|	|NumStoredData
|	|BufSize
|	|ValidFlg
|	|ResultFlg
|	|GroupName
|	|WaferID
|	|PadUsedTime
|	|StartTime
|	|WaferCount
|	|PadCount
|	|TotalPadUsedTime
|	|TotalWaferCount
|	|LogLevel
|	|LogManageCondi
## TD /TrendData
|	|CreatedTime
|	|UpdatedTime
|	|NumStoredData
|	|BufSize
|	|WaferID
|	|Pre_ThickUnit
|	|Pre_Mean
|	|Pre_Range
|	|Pre_Sigma
|	|Post_ThickUnit
|	|Post_Mean
|	|Post_Range
|	|Post_Sigma
|	|Rem_ThickUnit
|	|Rem_Mean
|	|Rem_Range
|	|Rem_Sigma
|	|PoliTime
|	|ABP
|	|GRP
|	|LRP
|	|ConstraintCheck
|	|Trend_CtrlJobID
|	|Trend_ProcessJobID
|	|Trend_SubstrateID
|	|Trend_LotID
|	|Trend_StartTime
|	|Trend_EndingTime

## GD /GroupData
```
├── 
├── 
├── 
├── 
├── 
├── 
└── 
    ├── 
    ├── 
    ├── 
    └── 
        ├── 
        ├── 
        └── 
```
# Gating
JudgeResults：GatingOK FeedbackNG：計算した結果をそのまま流用