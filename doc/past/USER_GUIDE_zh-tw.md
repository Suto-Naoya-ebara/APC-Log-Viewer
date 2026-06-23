# Airbag Pressure APC 使用者指南

## 1. 簡介
Airbag Pressure APC 是一套用於空氣壓力自動過程控制的軟體，支援數據分析、模型管理與異常檢測，適用於半導體製程等領域。

## 2. 系統需求
- 支援作業系統：Windows 11
- 需安裝 MATLAB Runtime（依照版本需求）
- 其他依賴：請參考安裝包內說明

## 3. 安裝說明
1. 解壓縮下載的壓縮檔（如 `ABPAPC1.0.11.01_64bit.zip`）。
2. 執行安裝程式（如 `ArealessAPCInstaller.rc` 或相關安裝腳本）。
3. 依照畫面指示完成安裝。

## 4. 快速開始
1. 啟動主程式（如 `AirbagPressureAPCLogViewer.exe`）。
2. 載入或建立新的資料組（GroupInfo）。
3. 依需求執行數據分析、模型運算或異常檢測。

## 5. 主要功能模組
### GroupInfo
- 管理群組資訊、初始厚度、標準壓力、模型參數等。
- 參數結構請參考下方「資料欄位說明」。

### FeedbackPressure
- 儲存與管理壓力回饋數據。
- 包含前後厚度、壓力、時間等統計資訊。

### StoreData
- 儲存運算過程與結果資料。
- 包含群組名稱、晶圓編號、墊片使用時間等。

### TrendData
- 管理趨勢數據，支援長期監控與分析。

### GroupData
- 結構化儲存多層級群組相關資料。

## 6. 典型操作流程
1. 載入資料或建立新群組。
2. 設定參數並執行分析。
3. 檢視結果與異常警示。
4. 匯出報告或儲存分析結果。

## 7. 進階功能
- Gating（閘控）與異常判斷：自動判斷數據是否異常，並標記處理。
- 參數自訂：可依需求調整各項運算參數。

## 8. 疑難排解
- 啟動失敗：確認 MATLAB Runtime 是否安裝正確。
- 資料無法載入：檢查檔案格式與路徑。
- 其他問題：請參考安裝包內說明或聯絡技術支援。

## 8.1 程式架構圖與呼叫層級

### 程式架構區塊圖
```plaintext
外部介面 (DLL)
├── FeedbackPressure2
├── InitializeData
├── StoreData
├── JudgeGating
└── DeleteData
    │
    └─→ 核心模組 (Sim_*)
        ├── Sim_FeedbackPressure
        ├── Sim_InitializeData
        ├── Sim_StoreData
        ├── Sim_JudgeGating
        └── Sim_DeleteData
            │
            └─→ 計算/資料處理
                ├── CalcuStdPressure / CalcuStdPressurePadLifeModel
                ├── CalcRRCorrectFactor
                ├── CalcuPadLifeModelInfo
                ├── CreateQPMatrixProfAPC
                ├── UpdateModelInfo
                ├── UpdateStdPressure
                └── ModifyPoliTimeAsAvrABPFixed
                    │
                    └─→ 資料存取/公用工具
                        ├── Get* / Set* 函數
                        ├── Clone
                        ├── CalcuAreaThick
                        ├── InterpThickData
                        ├── CheckValidity
                        ├── CheckConstraints
                        ├── ReadInifile
                        └── 其他檔名產生/驗證/預設值函數
```

### 呼叫層級摘要
- **Level 0：外部介面**  
  FeedbackPressure2、InitializeData、StoreData、JudgeGating、DeleteData
- **Level 1：核心模擬邏輯**  
  Sim_FeedbackPressure、Sim_InitializeData、Sim_StoreData、Sim_JudgeGating、Sim_DeleteData
- **Level 2：計算/模型函數**  
  CalcuStdPressure、CalcRRCorrectFactor、CalcuPadLifeModelInfo、CreateQPMatrixProfAPC、UpdateModelInfo 等
- **Level 3：資料存取**  
  各類 Get* / Set* 函數、CheckEffectiveModelInfo、GetPrevPadModelInfo 等
- **Level 4：公用工具**  
  Clone、CalcuAreaThick、InterpThickData、CheckValidity、CheckConstraints、ReadInifile 等

## 9. 附錄
### 資料欄位說明（摘錄自 AirbagPressureAPC.md）
- GroupInfo：群組名稱、初始厚度、標準壓力、模型參數等。
- FeedbackPressure：前後厚度、壓力、時間等。
- StoreData：運算條件、群組名稱、墊片使用時間等。
- TrendData：趨勢統計資料。
- GroupData：多層級結構化資料。

---

如需更詳細的資料結構與參數說明，請參考 `AirbagPressureAPC.md` 文件。
