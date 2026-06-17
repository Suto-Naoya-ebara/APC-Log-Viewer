# Source Folder - Function Call Hierarchy

## Main Entry Points (DLL Interface Functions)

### 1. **FeedbackPressure2** (Main Entry Point)
Primary function for calculating optimal airbag pressure feedback control.

**Direct Calls:**
- `Clone` - Deep copy input parameters
- `GetWorkFolder` - Get working directory
- `ReadInifile` - Read INI configuration files
- `GetAlarmCondi` / `GetDefaultAlarmCondi` - Get alarm conditions
- `GetPadCount` - Get pad usage count
- `GetTotalPadInfo` - Get total pad information
- `Sim_FeedbackPressure` - Core simulation logic
- `SetLatestPreThick` - Store latest thickness data
- `SetLatestStdPressure` - Store latest standard pressure
- `SetLatestRecipe` - Store latest recipe

**Call Flow:**
```
FeedbackPressure2
├── GetWorkFolder
├── Clone (multiple parameters)
├── GetAlarmCondi / GetDefaultAlarmCondi
├── GetPadCount
├── GetTotalPadInfo
└── Sim_FeedbackPressure ★ (Core Logic)
    ├── GetWorkFolder
    ├── GetTempFileName_SD/FP
    ├── KeyInErrorCheck_FeedbackPressure
    ├── GetBasePreThick / GetLatestPreThick
    ├── CheckPreThickAbnormality
    ├── CalcuAreaThick
    ├── GetLatestRecipe
    ├── UpdateModelInfo / UpdateModelLatestGroupInfo
    ├── CheckEffectiveModelInfo2
    ├── GetLatestStdPressure / GetBaseStdPressure
    ├── GetPrevPadModelInfo
    ├── CalcuPadLifeModelInfo
    ├── GetRefStdPressure
    ├── CalcRRCorrectFactor
    ├── CalcResponseFactor
    ├── CalcuDOEThick
    ├── IntegrateParamsWithAreaInteference
    ├── ModifyPoliTimeAsAvrABPFixed
    ├── CheckProcessTimeAbnormality
    ├── CreateQPMatrixProfAPC
    ├── CheckConstraints
    ├── SetLatestPreThick
    ├── SetLatestStdPressure
    ├── SetLatestRecipe
    └── GetWaferDataFileNameFP
```

---

### 2. **InitializeData** (Initialization Entry Point)
Initializes the APC system and creates necessary data structures.

**Direct Calls:**
- `Clone` - Copy input parameters
- `GetWorkFolder` - Get working directory
- `Sim_InitializeData` - Core initialization logic

**Call Flow:**
```
InitializeData
└── Sim_InitializeData ★
    ├── KeyInErrorCheck_InitializeData
    ├── GetWorkFolder
    ├── CreateGroupInfoFile / ExistGroupInfoFile
    ├── CreateTableInfoFile / ExistTableInfoFile
    ├── GetTempFileName_SD/FP
    ├── GetRawDataFileName
    ├── GetTrendDataFileName
    ├── GetEventLogFileName
    ├── GetWaferDataHeaderSD/FP
    └── ArchiveStoredData (internal function)
```

---

### 3. **StoreData** (Data Storage Entry Point)
Stores wafer polishing data and updates models.

**Direct Calls:**
- `Clone` - Copy input parameters
- `GetWorkFolder` - Get working directory
- `Sim_StoreData` - Core storage logic

**Call Flow:**
```
StoreData
└── Sim_StoreData ★
    ├── GetWorkFolder
    ├── GetTempFileName_SD/FP
    ├── KeyInErrorCheck_StoreData
    ├── CalcuAreaThick
    ├── CheckValidity
    ├── CalcuRemProfile
    ├── InterpThickData
    ├── GetCMPModelAPC / APC_LoadCMPModel
    ├── CalcuStdPressure / CalcuStdPressurePadLifeModel
    ├── CheckRemProfAbnormality
    ├── UpdateKFactor
    ├── UpdateStdPressure
    ├── SetPadLifeModel
    ├── GetGroupInfo
    ├── SetGroupInfo
    ├── AddEventLog
    └── GetWaferDataFileNameSD
```

---

### 4. **JudgeGating** (Gating Judgment Entry Point)
Judges whether wafer data should be used for model updates.

**Direct Calls:**
- `Clone` - Copy input parameters
- `GetWorkFolder` - Get working directory
- `Sim_JudgeGating` - Core gating logic

**Call Flow:**
```
JudgeGating
└── Sim_JudgeGating ★
    ├── KeyInErrorCheck_JudgeGating
    ├── GetWorkFolder
    ├── GetTempFileName_SD
    ├── GetGatingCondi / GetDefaultGatingCondi
    ├── GetGatingWaferCount
    ├── SetGatingWaferCount
    ├── SetGatingResult
    └── GetLatestStdPressure
```

---

### 5. **DeleteData** (Data Deletion Entry Point)
Deletes wafer data from the system.

**Call Flow:**
```
DeleteData
└── Sim_DeleteData ★
    ├── GetWorkFolder
    ├── GetTempFileName_SD/FP
    ├── GetGroupInfo
    ├── SetGroupInfo
    └── GetRawDataFileName
```

---

## Core Calculation Functions (Level 2)

### **CalcuStdPressure**
Calculates standard pressure from polishing conditions and thickness data.

**Called by:** Sim_StoreData

**Calls:**
- `CalcuAreaThick` - Convert thickness profile to area thickness
- `CheckValidity` - Validate input data
- `InterpThickData` - Interpolate thickness data

---

### **CalcRRCorrectFactor**
Calculates removal rate correction factor between groups.

**Called by:** Sim_FeedbackPressure

**Calls:**
- `GetBaseStdPressure` - Get base standard pressure
- `CalcuPadLifeModelInfo` - Calculate pad life model info

---

### **CreateQPMatrixProfAPC**
Creates quadratic programming matrices for optimization.

**Called by:** Sim_FeedbackPressure

**Calls:** (Mathematical matrix operations - no function calls)

---

### **CalcuPadLifeModelInfo**
Calculates pad life model information.

**Called by:** Multiple functions

**Calls:**
- `GetPadLifeModel` - Get pad life model data
- `GetGroupInfo` - Get group information

---

## Data Access Functions (Level 3)

### **Get* Functions** (Data Retrieval)
All functions starting with "Get" retrieve data from files:

- `GetGroupInfo` → Reads GroupInfo file
- `GetTableInfo` → Reads TableInfo file
- `GetLatestStdPressure` → Reads latest standard pressure
- `GetBaseStdPressure` → Reads base standard pressure
- `GetLatestPreThick` → Reads latest pre-thickness
- `GetBasePreThick` → Reads base pre-thickness
- `GetLatestRecipe` → Reads latest recipe
- `GetPadLifeModel` → Reads pad life model
- `GetCMPModelAPC` → Reads CMP model
- `GetAlarmCondi` → Reads alarm conditions
- `GetGatingCondi` → Reads gating conditions

**Common Pattern:**
```
Get* Function
├── GetGroupInfoFileName / GetTableInfoFileName
└── File loading operations
```

---

### **Set* Functions** (Data Storage)
All functions starting with "Set" store data to files:

- `SetGroupInfo` → Writes GroupInfo file
- `SetTableInfo` → Writes TableInfo file
- `SetLatestStdPressure` → Writes latest standard pressure
- `SetBaseStdPressure` → Writes base standard pressure
- `SetLatestPreThick` → Writes latest pre-thickness
- `SetBasePreThick` → Writes base pre-thickness
- `SetLatestRecipe` → Writes latest recipe
- `SetPadLifeModel` → Writes pad life model
- `SetCMPModelAPC` → Writes CMP model
- `SetAlarmCondi` → Writes alarm conditions
- `SetGatingCondi` → Writes gating conditions

**Common Pattern:**
```
Set* Function
├── GetGroupInfoFileName / GetTableInfoFileName
├── CheckGroupInfoFieldName (validation)
└── File saving operations
```

---

## Utility Functions (Level 4)

### **File Name Generation**
- `GetGroupInfoFileName` - Generate GroupInfo file path
- `GetTableInfoFileName` - Generate TableInfo file path
- `GetTempFileName_SD/FP` - Generate temporary file paths
- `GetWaferDataFileNameSD/FP` - Generate wafer data file paths
- `GetRawDataFileName` - Generate raw data file path
- `GetTrendDataFileName` - Generate trend data file path
- `GetEventLogFileName` - Generate event log file path

### **Data Processing**
- `Clone` - Deep copy variables
- `CalcuAreaThick` - Calculate area thickness from profile
- `InterpThickData` - Interpolate thickness data
- `CalcuRemProfile` - Calculate removal profile
- `CheckValidity` - Validate polishing data
- `CheckConstraints` - Check constraint violations
- `CheckPreThickAbnormality` - Check pre-thickness abnormality
- `CheckProcessTimeAbnormality` - Check process time abnormality
- `CheckRemProfAbnormality` - Check removal profile abnormality

### **Configuration**
- `GetWorkFolder` / `SetWorkFolder` - Manage working directory
- `ReadInifile` - Read INI configuration files
- `GetDefaultAlarmCondi` - Get default alarm conditions
- `GetDefaultGatingCondi` - Get default gating conditions
- `GetDefaultGroupInfo*` - Get default group information

---

## Call Level Summary

### **Level 0: External Interface**
- `FeedbackPressure2` (Main DLL export)
- `InitializeData` (Main DLL export)
- `StoreData` (Main DLL export)
- `JudgeGating` (Main DLL export)
- `DeleteData` (Main DLL export)

### **Level 1: Core Simulation**
- `Sim_FeedbackPressure` (Core feedback logic)
- `Sim_InitializeData` (Core initialization logic)
- `Sim_StoreData` (Core storage logic)
- `Sim_JudgeGating` (Core gating logic)
- `Sim_DeleteData` (Core deletion logic)

### **Level 2: Calculation Functions**
- `CalcuStdPressure` / `CalcuStdPressurePadLifeModel`
- `CalcRRCorrectFactor`
- `CalcResponseFactor`
- `CalcuPadLifeModelInfo`
- `CreateQPMatrixProfAPC`
- `UpdateModelInfo` / `UpdateModelLatestGroupInfo`
- `UpdateStdPressure` / `UpdateKFactor`
- `ModifyPoliTimeAsAvrABPFixed`

### **Level 3: Data Access**
- All `Get*` functions (45+ functions)
- All `Set*` functions (20+ functions)
- `CheckEffectiveModelInfo` / `CheckEffectiveModelInfo2`
- `GetPrevPadStdPressure` / `GetPrevPadKFactor` / `GetPrevPadModelInfo`

### **Level 4: Utilities**
- File name generation functions (10+ functions)
- Data processing functions (`Clone`, `CalcuAreaThick`, `InterpThickData`, etc.)
- Validation functions (`CheckValidity`, `CheckConstraints`, `CheckAbnormality*`)
- Configuration functions (`GetWorkFolder`, `ReadInifile`, `GetDefault*`)

---

## Key Dependencies

### **Most Called Functions:**
1. `GetWorkFolder` - Called by almost all main functions
2. `Clone` - Called by all entry points for parameter copying
3. `GetGroupInfo` / `SetGroupInfo` - Central data repository access
4. `CalcuAreaThick` - Core thickness calculation used everywhere
5. `InterpThickData` - Data interpolation used in multiple calculations

### **Highest Level Functions (No Dependencies):**
- `Clone` - Pure data copy
- `ReadInifile` - Windows API wrapper
- File name generation functions
- Default value getters (`GetDefault*`)

---

## Function Categories by Purpose

### **Control Flow:**
Entry Points → Sim_* Functions → Calculation Functions → Data Access → Utilities

### **Data Flow:**
External Call → Validation → Calculation → Storage → Logging
