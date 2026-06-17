# DOE Analyzer 程式指南

## 1. 簡介
DOE Analyzer 是一套以 MATLAB GUI 實作的設計實驗（DOE）資料分析工具，支援資料載入、參數設定、回應係數計算、模擬與結果匯出，適用於半導體製程等領域。

## 2. 系統需求
- 作業系統：Windows 11
- MATLAB Runtime（依版本需求）
- 相關 CSV/Matlab 資料檔

## 3. 完整程式架構與分段說明

以下為 DOEAnalyzer.m 主要程式段落與功能說明：

### 主程式與 GUI 初始化
- `function varargout = DOEAnalyzer(varargin)`  
  主入口，處理 GUI 啟動、回傳 handle，分派 callback。

- `DOE_Analyzer_OpeningFcn`  
  GUI 初始化、參數預設、資料結構建立、視窗配置。

- `DOE_Analyzer_OutputFcn`  
  回傳 GUI 執行結果，處理 linkage 模式下的資料輸出。

### GUI 控制元件 Callback
- `pb_Adapt_Callback`  
  處理「適應/儲存」按鈕，根據模式儲存或匯出資料。

- `pb_Cancel_Callback`  
  處理「取消」按鈕，關閉視窗。

- `pb_LoadActualData_Callback`  
  載入 DOE 或 Response Data，解析 CSV/Mat 檔案，設定資料結構。

- `pb_LoadRespData2_Callback`  
  載入第二組回應係數資料，支援混合分析。

- `pb_ShowGraphDoeData_Callback`  
  繪製 DOE 資料圖表。

- `pb_ShowGraphDoeCoeff_Callback`  
  繪製回應係數圖表。

- `pb_Calculate_Callback`  
  執行回應係數計算，呼叫 `CalcCoeff`、`fitRespData` 等。

- `pb_Simulate_Callback`  
  執行移除率曲線模擬。

- `pb_SimuOutput_Callback`  
  匯出模擬結果至 CSV。

- `pb_MoniRadius_Set_Callback`  
  設定監控點半徑。

- `pb_MonitorPoint_Callback`  
  設定監控點。

- `cb_CheckAll_Callback`  
  勾選/取消所有氣囊選項。

### 資料與狀態管理
- `SetOpeMode` / `GetOpeMode`  
  設定/取得操作模式。

- `SetThickUnit` / `GetThickUnit` / `GetStrThickUnit`  
  設定/取得厚度單位。

- `SetHeadInfo` / `GetHeadInfo`  
  設定/取得頭部資訊（氣囊數、GRP、LRP）。

- `SetMonitorCondi` / `GetMonitorCondi`  
  設定/取得監控條件。

- `SetWorkFolder` / `GetWorkFolder`  
  設定/取得工作資料夾。

- `SetActualData` / `GetActualData` / `ClearActualData`  
  設定/取得/清除 DOE/Response Data。

- `SetRespData2` / `GetRespData2` / `ClearRespData2`  
  設定/取得/清除第二組回應係數。

- `SetBaseline` / `GetBaseline` / `ClearBaseline`  
  設定/取得/清除 baseline 資料。

- `SetDoeCoeff` / `GetDoeCoeff` / `ClearDoeCoeff`  
  設定/取得/清除回應係數。

- `SetLevelAdjustCondi` / `GetLevelAdjustCondi` / `ClearLevelAdjustCondi`  
  設定/取得/清除 Level Adjust 條件。

- `SetStatus` / `GetStatus`  
  設定/取得狀態。

### 資料處理與計算
- `CalcCoeff`  
  執行回應係數線性回歸計算。

- `fitRespData`  
  進行回應係數最佳化配適。

- `ReadDoeData` / `ReadRespData`  
  解析 DOE/Response Data 檔案。

### 視窗與狀態更新
- `InitializeWindow`  
  設定 GUI 控制元件位置與屬性。

- `UpdateWindow`  
  根據狀態更新 GUI 顯示與控制元件狀態。

- `StatusComment`  
  狀態列訊息顯示。

### 其他
- `LoadSimRespFile` / `SetSimRespFileList` / `GetSimRespFileList`  
  處理模擬回應係數檔案清單。

- `SimuProfile`  
  執行模擬曲線計算與繪圖。

- 各種 GUI 控制元件的 CreateFcn/Callback  
  處理元件建立與事件。

---

每個段落皆有明確職責，從 GUI 初始化、資料載入、參數設定、計算、模擬、繪圖、到資料匯出與狀態管理，完整支援 DOE 分析流程。
```plaintext
DOEAnalyzer (主程式)
├── DOE_Analyzer_OpeningFcn (初始化/GUI設定)
│   ├── GetDefaultParam
│   ├── SetOpeMode / SetHeadInfo / SetMonitorCondi / SetWorkFolder / SetThickUnit
│   ├── LoadSimRespFile
│   └── InitializeWindow
├── pb_LoadActualData_Callback (載入DOE資料)
├── pb_LoadRespData2_Callback (載入回應係數資料)
├── pb_Calculate_Callback (計算回應係數)
│   └── CalcCoeff / fitRespData
├── pb_ShowGraphDoeData_Callback (繪製DOE資料圖)
├── pb_ShowGraphDoeCoeff_Callback (繪製回應係數圖)
├── pb_Simulate_Callback (模擬移除率曲線)
├── pb_SimuOutput_Callback (匯出模擬結果)
├── pb_Adapt_Callback (適應/儲存)
├── pb_Cancel_Callback (取消/關閉)
├── Set/Get/Update/Status/HeadInfo/MonitorCondi/WorkFolder/ThickUnit 等公用函數
└── GUI 控制元件事件處理
```

## 4. 呼叫層級摘要
- **Level 0：外部介面/主程式**
  - DOEAnalyzer（GUI主入口）
- **Level 1：主要功能流程**
  - DOE_Analyzer_OpeningFcn（初始化）
  - pb_LoadActualData_Callback（資料載入）
  - pb_Calculate_Callback（回應係數計算）
  - pb_Simulate_Callback（模擬）
  - pb_SimuOutput_Callback（匯出）
- **Level 2：資料處理/計算**
  - CalcCoeff、fitRespData、ReadDoeData、ReadRespData
  - Set/Get/Update/Status/HeadInfo/MonitorCondi/WorkFolder/ThickUnit
- **Level 3：GUI 控制與狀態管理**
  - 控制元件事件、視窗更新、狀態列顯示等

## 5. 主要操作流程
1. 啟動 DOE Analyzer。
2. 載入 DOE 資料（CSV/Mat 檔）。
3. 設定監控點、參數與操作模式。
4. 計算回應係數，並可繪製 DOE/回應係數圖。
5. 進行移除率曲線模擬與結果匯出。
6. 可載入/儲存 baseline、回應係數等進階資料。

## 6. 重要功能說明
- **資料載入**：支援 DOE/回應係數/Baseline 等多種格式。
- **參數設定**：可調整監控點、厚度單位、平均次數等。
- **回應係數計算**：自動根據載入資料與參數進行線性回歸與最佳化。
- **模擬與繪圖**：可視化 DOE 結果、回應係數與模擬移除率。
- **結果匯出**：支援 CSV 匯出模擬與分析結果。

## 7. 疑難排解
- 啟動失敗：請確認 MATLAB Runtime 是否安裝正確。
- 資料格式錯誤：請檢查 CSV/Mat 檔案內容與欄位。
- 計算異常：確認參數設定與資料內容正確。

## 8. 附錄
- 主要變數與結構：Config、HeadInfo、MonitorCondi、DoeData、DoeCoeff、Baseline 等。
- 進階操作與自訂流程，請參考原始碼註解與 GUI 操作提示。

---
如需更詳細技術細節，請參考 `Source/DOEAnalyzer/DOEAnalyzer.m` 原始碼。
