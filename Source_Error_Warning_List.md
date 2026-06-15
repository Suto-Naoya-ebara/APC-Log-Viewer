# Source Folder - Error and Warning Code List

## Overview
This document lists all error and warning codes used in the APC system, organized by function hierarchy level.

---

## LEVEL 0: Main Entry Points (DLL Interface)

### **FeedbackPressure2**
| Code | Type | Description |
|------|------|-------------|
| 86 | Error | Failed to get pad count |
| 87 | Error | Failed to get total pad information |
| 89 | Error | Exception caught during execution |

### **InitializeData**
| Code | Type | Description |
|------|------|-------------|
| 29 | Error | Exception caught during initialization |

### **StoreData**
| Code | Type | Description |
|------|------|-------------|
| 239 | Error | Exception caught during data storage |

### **JudgeGating**
| Code | Type | Description |
|------|------|-------------|
| 253 | Error | Initial error state |
| 259 | Error | Exception caught during gating judgment |

### **DeleteData**
| Code | Type | Description |
|------|------|-------------|
| 239 | Error | Exception caught during data deletion |

---

## LEVEL 1: Core Simulation Functions

### **Sim_FeedbackPressure** (Core Feedback Logic)
| Code | Type | Description |
|------|------|-------------|
| 3 | Error | Failed to get work folder |
| 5 | Error | Process time abnormality detected |
| 6 | Error | Pre-thickness abnormality (Type 2: Error and exit) |
| 61 | Error | No initial thickness data provided |
| 62 | Error | Failed to get latest pre-thickness |
| 63 | Error | Failed to get base pre-thickness |
| 72 | Error | Target removal amount is negative |
| 73 | Error | Failed to update model information |
| 74 | Error | Failed to get latest/effective standard pressure |
| 75 | Error | Failed to get base standard pressure |
| 76 | Error | Failed to get previous pad model information |
| 77 | Error | Failed to calculate RR correction factor |
| 78 | Error | Optimization failed for all conditions |
| 79 | Error | Failed to set latest pre-thickness |
| 80 | Error | Failed to set latest standard pressure |
| 81 | Error | None selection for standard pressure |
| 82 | Error | Target DOE removal amount is negative |
| 83 | Error | CMP Model is empty |
| 84 | Error | K-Factor is empty |
| 85 | Error | Failed to create QP matrix |
| 88 | Error | Failed to calculate DOE thickness / No DOE data |
| 90 | Error | Temporary file (SD) does not exist |
| 91 | Error | Missing required fields in SD file |
| 92 | Error | Temporary file (FP) does not exist |
| 93 | Error | Missing required fields in FP file |
| 94 | Error | Pre-thickness data count is zero |
| 95 | Error | Standard pressure info is empty |
| 96 | Error | Failed to set latest recipe |
| 147 | Error | Failed to get pad life model info (Selection 6) |
| 148 | Error | Failed to get reference model (Selection 7-11) |
| 149 | Error | Failed to update model with latest group (Selection 12) |
| 155 | Error | Reference CMP Model is empty |
| 156 | Error | Monitor CMP Model is empty |
| 157 | Error | Monitor CMP Model is empty (Pad life model) |
| 158 | Error | Failed to calculate pad life model info for monitor |
| 159 | Error | Failed to get base standard pressure for reference |
| 6 | Warning | Pre-thickness abnormality (Type 3: Warning and exit) |
| 5 | Warning | Process time abnormality (Type 3: Warning and exit) |

### **Sim_InitializeData** (Core Initialization Logic)
| Code | Type | Description |
|------|------|-------------|
| 14 | Error | Failed to create buffer folder |
| 15 | Error | Failed to archive stored data file (SD) |
| 16 | Error | Failed to archive stored data file (FP) |
| 17 | Error | Failed to archive trend data file |
| 18 | Error | Failed to archive wafer data files |
| 19 | Error | Failed to archive event log file |
| 20 | Error | Key-in error check failed |
| 21 | Error | Failed to get work folder |
| 22 | Error | Failed to check group info file existence |
| 23 | Error | Failed to check table info file existence |
| 25 | Error | Failed to create group info file |
| 26 | Error | Failed to create table info file |
| 27 | Error | Failed to get table info file name |
| 28 | Error | Failed to archive group info file / gating data file |

### **Sim_StoreData** (Core Storage Logic)
| Code | Type | Description |
|------|------|-------------|
| 4 | Error | Failed to get work folder |
| 30 | Error | Failed to get temp file name (SD) |
| 31 | Error | Temp file (SD) does not exist |
| 32 | Error | Missing required fields in SD file |
| 33 | Error | Failed to calculate area thickness |
| 37 | Error | Failed to get CMP model |
| 38 | Error | Failed to calculate standard pressure |
| 39 | Error | Removal profile abnormality detected |
| 40 | Error | Failed to set pad life model |
| 41 | Error | Failed to update K-Factor |
| 235 | Error | Temp file (SD) does not exist (duplicate?) |
| 34 | Warning | Gating judgment = 0 (data not used) |
| 35 | Warning | Wafer polishing process result = 1 (NG) |
| 36 | Warning | Store data flag = 0 (data not stored) |

### **Sim_JudgeGating** (Core Gating Logic)
| Code | Type | Description |
|------|------|-------------|
| 252 | Error | Failed to get work folder |
| 254 | Error | Failed to get temp file name (SD) |
| 255 | Error | Temp file (SD) does not exist |
| 256 | Error | Missing required fields in SD file |
| 257 | Error | Failed to get gating conditions |
| 258 | Error | Failed to set gating result |

### **Sim_DeleteData** (Core Deletion Logic)
| Code | Type | Description |
|------|------|-------------|
| 4 | Error | Failed to get work folder |
| 235 | Error | Temp file (SD) does not exist |
| 236 | Error | Missing required fields in SD file |
| 237 | Error | Invalid WfData structure |
| 238 | Error | Invalid table number |
| 13 | Warning | Wafer ID not found in stored data |

---

## LEVEL 2: Calculation Functions

### **CalcRRCorrectFactor** (Removal Rate Correction)
| Code | Type | Description |
|------|------|-------------|
| 5 | Warning | Failed to get monitor group base standard pressure |
| 6 | Warning | Invalid monitor model info structure |
| 7 | Warning | Failed to calculate monitor pad life model |
| 8 | Warning | Invalid reference model info structure |

### **CalcuPadLifeModelInfo** (Pad Life Model Calculation)
| Code | Type | Description |
|------|------|-------------|
| 1 | Error | Missing CalcCondi field |
| 2 | Error | Failed to get pad life model or no data |
| 3 | Error | Invalid effective wafer condition |
| 1 | Warning | No valid wafer data within range |

### **CreateQPMatrixProfAPC** (QP Matrix Creation)
| Code | Type | Description |
|------|------|-------------|
| 1 | Error | Constraint violation or invalid matrix |

### **APC_LoadCMPModel** (CMP Model Loading)
| Code | Type | Description |
|------|------|-------------|
| 1007 | Error | Failed to load CMP model file |

### **UpdateKFactor** (K-Factor Update)
| Code | Type | Description |
|------|------|-------------|
| 2 | Warning | No stored data available |
| 3 | Warning | No valid data found / K-Factor is empty |

---

## LEVEL 3: Data Access Functions

### **GetGroupInfo** (Get Group Information)
| Code | Type | Description |
|------|------|-------------|
| 51 | Error | Failed to get group info file name |
| 52 | Error | GroupInfo field not found in file |
| 53 | Error | Requested field not found in GroupInfo |
| 1 | Warning | Group name not found |

### **SetGroupInfo** (Set Group Information)
| Code | Type | Description |
|------|------|-------------|
| 54 | Error | Required field not found in GroupInfo |

### **GetTableInfo** (Get Table Information)
| Code | Type | Description |
|------|------|-------------|
| 51 | Error | Failed to get table info file name |
| 53 | Error | Requested field not found in TableInfo |

### **SetTableInfo** (Set Table Information)
| Code | Type | Description |
|------|------|-------------|
| 54 | Error | Requested field not found in TableInfo |

### **ClearLatestRecipe** (Clear Latest Recipe)
| Code | Type | Description |
|------|------|-------------|
| 54 | Error | Required fields not found in GroupInfo |

### **CopyGroupInfo** (Copy Group Information)
| Code | Type | Description |
|------|------|-------------|
| 55 | Error | Origin group name not found |

### **ConvertGroupInfoFile** / **ConvertGroupInfoFile2**
| Code | Type | Description |
|------|------|-------------|
| 1 | Error | Failed to get group info file name |

### **GetGatingResult** (Get Gating Result)
| Code | Type | Description |
|------|------|-------------|
| 250 | Warning | Gating data file does not exist |
| 251 | Warning | Required data not found in gating file |
| 259 | Warning | Exception during gating result retrieval |

### **SetGatingResult** (Set Gating Result)
| Code | Type | Description |
|------|------|-------------|
| 259 | Error | Exception during gating result setting |

### **GetOldLogFolderName** / **GetOldTempFileName**
| Code | Type | Description |
|------|------|-------------|
| 4 | Warning | Not enough log data available |

### **GetPrevPadModelInfo** (Get Previous Pad Model Info)
| Code | Type | Description |
|------|------|-------------|
| 2 | Error | No stored data available |

### **AddEventLog** (Add Event Log)
| Code | Type | Description |
|------|------|-------------|
| 241 | Error | Failed to add event log entry |

### **SetWorkFolder** / **SetWorkFolderAPC**
| Code | Type | Description |
|------|------|-------------|
| 9 | Error | Exception during work folder setting |

---

## LEVEL 4: Utility & Validation Functions

### **KeyInErrorCheck_FeedbackPressure** (Input Validation)
| Code | Type | Description |
|------|------|-------------|
| 60 | Error | Invalid standard pressure selection |
| 64 | Error | Missing required fields in CalcCondi |
| 65 | Error | Missing required fields in WfData |
| 66 | Error | Missing required fields in IniThickData |
| 67 | Error | Missing required fields in ControlOption |
| 68 | Error | Missing required fields in ConstraintCondi |
| 69 | Error | Missing required fields in StdPressCondi |
| 70 | Error | Missing required fields in BaseRecipe |
| 71 | Error | Invalid table number |
| 97 | Error | Missing required fields in AlarmCondi |
| 140-146 | Error | Invalid CalcCondi values (NumABP, NumGRP, NumLRP, radii, divisor, width) |
| 150-154 | Error | Invalid WfData values (GroupName, WaferID, times, counts, flags) |
| 160-169 | Error | Invalid IniThickData values |
| 170-180 | Error | Invalid ControlOption values |
| 181-196 | Error | Invalid ConstraintCondi values |
| 197-205 | Error | Invalid StdPressCondi values |
| 206-217 | Error | Invalid AlarmCondi values |
| 210-214 | Error | Invalid BaseRecipe values |
| 215 | Error | Invalid ChangeAmountGainFactor |

### **KeyInErrorCheck_InitializeData** (Initialization Validation)
| Code | Type | Description |
|------|------|-------------|
| 11 | Error | Missing required fields in CalcCondi |
| 12 | Error | Missing required fields in LogManageCondi |
| 13 | Error | Invalid table number |
| 220-226 | Error | Invalid CalcCondi values |
| 227-228 | Error | Invalid LogManageCondi values |

### **KeyInErrorCheck_StoreData** (Storage Validation)
| Code | Type | Description |
|------|------|-------------|
| 42 | Error | Missing required fields in CalcCondi |
| 43 | Error | Missing required fields in WfData |
| 44 | Error | Missing required fields in PoliCondi |
| 45 | Error | Missing required fields in ThickData |
| 46 | Error | Invalid table number |
| 50 | Error | Missing required fields in AlarmCondi |
| 100-106 | Error | Invalid CalcCondi values |
| 107-139 | Error | Invalid WfData values |
| 114-117 | Error | Invalid PoliCondi values |
| 118-126 | Error | Invalid ThickData values |
| 127-138 | Error | Invalid auxiliary field values (IDs, times) |
| 229-234 | Error | Invalid AlarmCondi values |

### **KeyInErrorCheck_JudgeGating** (Gating Validation)
| Code | Type | Description |
|------|------|-------------|
| 60 | Warning | Invalid standard pressure selection |
| 65 | Warning | Missing required fields in WfData |
| 69 | Warning | Missing required fields in StdPressCondi |
| 71 | Warning | Invalid table number |
| 150 | Warning | Invalid GroupName format |
| 152-154 | Warning | Invalid WfData values |
| 197-200 | Warning | Invalid StdPressCondi values |

### **LoadAutoOutIni** (INI File Loading)
| Code | Type | Description |
|------|------|-------------|
| 1000 | Error | Invalid format in auto output INI file |

---

## Error Code Summary by Range

### **1-10: System/General Errors**
- 1-3: Basic initialization and system errors
- 4: Work folder access errors
- 9: Exception during work folder setting

### **11-28: Initialization Errors**
- 11-13: Input validation errors
- 14-19: File archiving errors
- 20-28: Initialization process errors

### **29: Exception in Main Entry Point**
- 29: InitializeData exception

### **30-41: Store Data Errors**
- 30-33: File and data access errors
- 34-36: Gating and process result warnings
- 37-41: Model and calculation errors

### **42-50: Store Data Validation**
- 42-46: Input structure validation
- 50: Alarm condition validation

### **51-60: Data Access Errors**
- 51-55: Get/Set GroupInfo/TableInfo errors
- 60: Standard pressure selection error

### **61-96: Feedback Pressure Errors**
- 61-63: Pre-thickness data errors
- 64-71: Input validation errors
- 72-85: Calculation and optimization errors
- 86-96: File access and setting errors

### **97-139: Detailed Input Validation**
- 97-99: Alarm condition errors
- 100-139: Detailed parameter validation

### **140-217: Extended Validation**
- 140-169: CalcCondi, WfData, IniThickData validation
- 170-217: ControlOption, Constraint, StdPress, Alarm validation

### **220-234: Additional Validation**
- 220-234: Extended parameter validation for StoreData

### **235-259: Data Management**
- 235-239: File access and deletion errors
- 250-259: Gating result errors

### **1000-1007: Special Errors**
- 1000: INI file format error
- 1007: CMP model load error

---

## Warning Code Summary

### **1-8: Model and Calculation Warnings**
- 1: No valid wafer data in range
- 2-3: No stored data / K-Factor warnings
- 4: Insufficient log data
- 5-8: RR correction factor calculation warnings

### **13: Data Not Found**
- 13: Wafer ID not found

### **34-36: Process Status Warnings**
- 34: Gating judgment = 0
- 35: Polishing process result NG
- 36: Store data flag = 0

### **60-217: Input Validation Warnings**
- Same as error codes but used in gating context

### **250-259: Gating Result Warnings**
- 250-251: Gating data file issues
- 259: Exception during gating operations

---

## Critical Error Codes (Must Address Immediately)

| Code | Location | Severity | Description |
|------|----------|----------|-------------|
| 89 | FeedbackPressure2 | CRITICAL | Exception in main entry point |
| 29 | InitializeData | CRITICAL | Exception in initialization |
| 239 | StoreData/DeleteData | CRITICAL | Exception in data operations |
| 259 | JudgeGating | CRITICAL | Exception in gating |
| 1007 | APC_LoadCMPModel | CRITICAL | CMP model load failure |

---

## Error Code Usage by Function Type

### **Entry Points (High Priority)**
- 9, 29, 86, 87, 89, 239, 253, 259

### **Core Logic (Medium-High Priority)**
- 3-6, 13-28, 30-41, 61-96, 147-159, 235-238, 252-258

### **Data Access (Medium Priority)**
- 51-55, 241, 250-251

### **Validation (Low-Medium Priority)**
- 11-13, 42-50, 60, 64-71, 97-234

### **Utilities (Low Priority)**
- 1-2, 1000, 1007

---

## Notes

1. **Error codes 1-259** are actively used in the system
2. **Error code 1000** is reserved for INI file format errors
3. **Error code 1007** is reserved for CMP model loading errors
4. **Warning codes** generally indicate non-fatal issues that allow continued operation
5. **Duplicate codes** (e.g., 4, 51, 54, 235) are used in different contexts - consider refactoring
6. **Error ranges** are generally organized by function hierarchy level
