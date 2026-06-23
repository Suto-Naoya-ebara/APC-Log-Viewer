# GroupInfo分割によるパフォーマンス改善計画

## TL;DR

GroupInfoファイル（GroupInfo1.mat～GroupInfo4.mat、1～4はTableNumber）のサイズが膨大で読み込みタイムアウトが発生している問題を解決するため、データを分割する。GroupNameのみを含む軽量なインデックスファイルと、各グループの詳細情報を個別に保存するファイル群に分離し、必要な時だけ読み込む遅延ロード方式を採用する。既存のPadLifeModel外部化パターンを拡張し、全GroupInfoに適用する。

**対象ファイル**:

- GroupInfo1.mat（Table 1: A）
- GroupInfo2.mat（Table 2: B）
- GroupInfo3.mat（Table 3: C）
- GroupInfo4.mat（Table 4: D）

## システム要件

### MATLAB互換性

**本プログラムは、MATLAB 2007b-2020bで動作することを要件として実装する。**

これは13年の期間をカバーする非常に広範な互換性要件であり、以下の制約が発生する：

#### 使用禁止の構文・関数

- `contains()` → `strfind()` + `isempty()` を使用
- `string型` ("text") → `char配列` ('text') を使用
- `catch ME` → `catch` + `lasterr` を使用
- `strjoin()` → 手動でループ連結を実装

#### 使用可能な構文・関数

- `save(file, '-struct', 'データ')` — 構造体の保存
- `load(file)` — データの読み込み
- `regexprep()` — 正規表現置換
- `isempty()`, `ischar()`, `isstruct()` — 型チェック
- `exist(file, 'file')` — ファイル存在確認
- `fieldnames()` — 構造体フィールド名取得

**テストの考慮事項**: 全てのテストスクリプトはMATLAB 2007b互換構文で記述する。

## ステップ

### フェーズ1: コアデータアクセス層の変更

1. **GetGroupInfo関数の拡張** (Source/DLL/GetGroupInfo.m)

   - GroupNameのみ取得時: インデックスファイル（GroupInfo1.mat等）から読み込み
   - 特定フィールド取得時: 該当グループの個別ファイルから読み込み
   - 全グループ取得時: インデックス+必要に応じて個別ファイルを読み込み
   - 遅延ロード方式を実装し、要求されたフィールドのみロード
   - 従来の一体型ファイル形式も読み込み可能（後方互換性）
2. **SetGroupInfo関数の拡張** (Source/DLL/SetGroupInfo.m)

   - GroupNameの追加/更新: インデックスファイルを更新
   - フィールドの更新: 該当グループの個別ファイルに保存
   - ファイルが存在しない場合は自動作成
   - UpdatedTimeを個別ファイルとインデックスファイル両方に記録
3. **新規ヘルパー関数の作成**

   - `GetGroupDetailFileName(GroupName, TableNumber)`: 個別ファイルのパス生成
   - `LoadGroupDetail(GroupName, TableNumber, FieldNames)`: 指定フィールドのみロード
   - `SaveGroupDetail(GroupName, TableNumber, FieldData)`: 個別ファイルに保存
   - `ExistGroupDetail(GroupName, TableNumber)`: 個別ファイルの存在確認
   - `CreateGroupDetail(GroupName, TableNumber)`: 個別ファイルの新規作成
   - *並行実施可*: これら5つの関数は独立して実装可能

### フェーズ2: データ変換機能の実装

4. **ConvertGroupInfoToDetail関数の作成** (Source/DLL/ConvertGroupInfoToDetail.m)

   - 既存の一体型GroupInfo[1-4].matを検出
   - バックアップファイル作成: GroupInfo1_BU`<timestamp>`.mat 等
   - インデックスファイル生成: GroupName配列のみを含む新GroupInfo[1-4].mat
   - 個別ファイル生成: GroupInfoDetail\GroupInfo[1-4]\<GroupName>.mat に各グループを保存
   - 変換成功/失敗のログ記録
   - *depends on 1-3*: GetGroupInfo/SetGroupInfoの新実装が必要
5. **Sim_InitializeData/起動時の自動変換統合** (Source/DLL/Sim_InitializeData.m)

   - 起動時に一体型ファイル形式を検出
   - ConvertGroupInfoToDetail()を自動呼び出し
   - 変換失敗時は警告コードで通知（システム停止せず）
   - 注: InitializeData.mは単なるラッパーのため編集不要
   - *depends on 4*
6. **ConvertGroupInfoFile2の更新**

   - 新形式（分割ファイル）への変換ロジック追加
   - 既存のPadLifeModel外部化処理との統合
   - *depends on 4*

### フェーズ3: 既存機能の互換性確保

7. **特殊操作関数の更新** (*parallel with step 8*)

   - ClearLatestRecipe.m: インデックス+個別ファイル両方をクリア
   - CopyGroupInfo.m: ソースグループの個別ファイルをコピーしてターゲットグループを作成
   - CheckGroupInfoFieldName.m: 新形式のフィールド存在チェック対応
   - *depends on 1-3*
8. **Get/Setラッパー関数の検証** (*parallel with step 7*)

   - GetLatestStdPressure, SetLatestStdPressure 等28個の関数
   - GetGroupInfo/SetGroupInfoの新実装により自動的に新形式対応
   - 単体テストで動作確認（特に遅延ロードの動作）
   - *depends on 1-3*

### フェーズ4: DLLレイヤーの検証

9. **計算エンジン関数の統合テスト**
   - FeedbackPressure2.m / Sim_FeedbackPressure.m
   - StoreData.m
   - InitializeData.m / Sim_InitializeData.m
   - 各関数が新形式で正常動作することを確認
   - タイムアウト問題が解決していることを確認
   - *depends on 1-3, 7-8*

### フェーズ5: UIレイヤーの検証と最終統合

10. **LogViewer UIの統合テスト**

    - ArealessAPCLogViewer.m の各機能
    - CopyGroupInfo_Call.m のGUI動作
    - グループコピー、標準圧力クリア、ファイル変換の動作確認
    - *depends on 9*
11. **パフォーマンステストと最適化**

    - 大規模データ（多数のグループ）での読み込み時間計測
    - タイムアウト問題の解消を確認
    - メモリ使用量の削減を確認
    - 必要に応じてキャッシュ機構追加を検討
    - *depends on 10*

## 関連ファイル

### コア変更対象

- [Source/DLL/GetGroupInfo.m](Source/DLL/GetGroupInfo.m) — 読み込みロジックを分割ファイル対応に拡張、遅延ロード実装
- [Source/DLL/SetGroupInfo.m](Source/DLL/SetGroupInfo.m) — 書き込みロジックを分割ファイル対応に変更
- [Source/DLL/GetGroupInfoDetailFolder.m](Source/DLL/GetGroupInfoDetailFolder.m) — GroupInfo個別ファイル用フォルダパス生成に拡張

### 新規作成

- Source/DLL/GetGroupDetailFileName.m — 個別ファイルのパス生成
- Source/DLL/LoadGroupDetail.m — 個別ファイルからのロード
- Source/DLL/SaveGroupDetail.m — 個別ファイルへの保存
- Source/DLL/ExistGroupDetail.m — 個別ファイルの存在確認
- Source/DLL/CreateGroupDetail.m — 個別ファイルの新規作成
- Source/DLL/ConvertGroupInfoToDetail.m — 一体型→分割形式変換

### 変換・初期化関連

- [Source/DLL/ConvertGroupInfoFile2.m](Source/DLL/ConvertGroupInfoFile2.m) — 新形式対応ロジック追加
- [Source/DLL/Sim_InitializeData.m](Source/DLL/Sim_InitializeData.m) — 自動変換統合（実装箇所）
- [Source/DLL/InitializeData.m](Source/DLL/InitializeData.m) — Sim_InitializeDataを呼び出すラッパー（変更なし）

### 特殊操作関数（7個）

- [Source/DLL/ClearLatestRecipe.m](Source/DLL/ClearLatestRecipe.m) — 個別ファイルクリア対応
- [Source/DLL/CopyGroupInfo.m](Source/DLL/CopyGroupInfo.m) — 個別ファイルコピー対応
- [Source/DLL/CheckGroupInfoFieldName.m](Source/DLL/CheckGroupInfoFieldName.m) — 新形式チェック対応
- [Source/DLL/CreateGroupInfoFile.m](Source/DLL/CreateGroupInfoFile.m) — インデックスファイル作成に変更
- [Source/DLL/ExistGroupInfoFile.m](Source/DLL/ExistGroupInfoFile.m) — インデックスファイル確認に対応

### Get/Setラッパー（28個）

- Source/DLL/GetAlarmCondi.m, SetAlarmCondi.m
- Source/DLL/GetBasePreThick.m, SetBasePreThick.m
- Source/DLL/GetBaseStdPressure.m, SetBaseStdPressure.m
- Source/DLL/GetCMPModelAPC.m, SetCMPModelAPC.m
- Source/DLL/GetGatingCondi.m, SetGatingCondi.m
- Source/DLL/GetLatestStdPressure.m, SetLatestStdPressure.m
- Source/DLL/GetPadLifeModel.m, SetPadLifeModel.m — 既存の外部化ロジックとの統合確認
- その他22個のGet/Set関数 — 自動対応、検証のみ必要

### DLLモジュール（8個）

- [Source/DLL/FeedbackPressure2.m](Source/DLL/FeedbackPressure2.m) — SetLatestStdPressure呼び出し
- [Source/DLL/Sim_FeedbackPressure.m](Source/DLL/Sim_FeedbackPressure.m) — SetLatestStdPressure呼び出し
- [Source/DLL/StoreData.m](Source/DLL/StoreData.m) — GetAlarmCondi等呼び出し

### UIレイヤー（2個）

- [Source/Arealess APC Log Viewer/ArealessAPCLogViewer.m](Source/Arealess%20APC%20Log%20Viewer/ArealessAPCLogViewer.m) — CopyGroupInfo, SetGroupInfo, SetLatestStdPressure, ConvertGroupInfoFile2呼び出し
- [Source/Arealess APC Log Viewer/CopyGroupInfo_Call.m](Source/Arealess%20APC%20Log%20Viewer/CopyGroupInfo_Call.m) — GUIダイアログ

### 参考実装

- [Source/DLL/ConvertPadLifeModeltoDetail.m](Source/DLL/ConvertPadLifeModeltoDetail.m) — PadLifeModel外部化の実装パターン参考

## 検証

### 単体テスト

1. GetGroupInfo/SetGroupInfo:

   - 新形式ファイルの読み書き正常動作
   - 旧形式（一体型）ファイルの読み込み互換性
   - 存在しないグループへの書き込み（新規作成）
   - GroupNameのみ取得時の高速動作
   - 特定フィールドのみ取得時のパフォーマンス
2. ConvertGroupInfoToDetail:

   - 大規模データの変換成功
   - バックアップファイル作成確認
   - 変換前後のデータ整合性
3. 特殊操作関数:

   - ClearLatestRecipe: 個別ファイルとインデックス両方がクリアされる
   - CopyGroupInfo: ソースとターゲットの個別ファイルが正しくコピーされる

### 統合テスト

1. FeedbackPressure2実行: 標準圧力計算→保存→読み込みの一連の流れ
2. ArealessAPCLogViewer起動:
   - 旧形式ファイルが自動変換される
   - グループ一覧が正常表示される
   - グループコピー機能が動作する

### パフォーマンステスト

1. 読み込み時間計測:

   - 旧形式（一体型）vs 新形式（分割）の比較
   - 1グループのみ取得時の速度
   - 全グループ取得時の速度
   - **目標**: タイムアウト（現在発生）→ 1秒以内に改善
2. メモリ使用量:

   - GroupName一覧表示時のメモリ使用量
   - 個別グループ編集時のメモリ使用量
   - **目標**: 必要なデータのみロードによりメモリ使用量を大幅削減
3. 書き込み速度:

   - 1フィールド更新時の速度
   - **目標**: ファイル全体の再保存不要により高速化

### 回帰テスト

1. 既存の28個のGet/Setラッパー関数が全て正常動作
2. DLL計算エンジン（FeedbackPressure2, StoreData等）が正常動作
3. UI操作（グループコピー、クリア等）が正常動作

## 決定事項

### データ構造

- **インデックスファイル**: GroupInfo1.mat～GroupInfo4.mat

  - 含む内容: GroupName配列、CreatedTime、UpdatedTime
  - パス: MatlabWork\GroupInfo[1-4].mat（従来と同じ）
- **個別詳細ファイル**: `<GroupName>`.mat

  - 含む内容: 1グループの全フィールド（GroupName除く）
  - パス: MatlabWork\GroupInfoDetail\GroupInfo[1-4]\<GroupName>.mat
  - フォルダ構造: PadLifeModelパターンを拡張（GetGroupInfoDetailFolderを使用）

### 互換性戦略

- 既存の一体型GroupInfo[1-4].matファイルを検出したら自動的に新形式に変換
- 変換時にバックアップファイル作成: GroupInfo1_BU`<timestamp>`.mat 等
- GetGroupInfo関数は旧形式と新形式の両方を読み込み可能（自動判別）

### パフォーマンス戦略

- 遅延ロード: GroupNameのみ必要な場合はインデックスファイルのみ読み込み
- オンデマンドロード: 特定フィールド取得時は該当グループの個別ファイルのみ読み込み
- 書き込み最適化: フィールド更新時はファイル全体ではなく個別ファイルのみ更新

### 実装優先順位

1. コアデータアクセス層（GetGroupInfo/SetGroupInfo + 5個のヘルパー）
2. 変換機能（ConvertGroupInfoToDetail + 自動変換統合）
3. 既存機能の互換性確保（特殊操作関数 + Get/Setラッパー検証）
4. DLLレイヤー検証
5. UIレイヤー検証とパフォーマンステスト

## 追加考慮事項

### ロールバック機能

- バックアップファイルから旧形式に戻すツール（必要に応じて）
- ConvertGroupInfoToDetail にmode引数追加: 0=検証のみ、1=ロールバック、2=変換実行（ConvertPadLifeModeltoDetailパターン）

### エラーハンドリング

- 個別ファイルが破損している場合の検出とリカバリ
- インデックスファイルと個別ファイルの不整合検出
- 変換中のエラー発生時のロールバック

### 将来の拡張性

- キャッシュ機構（頻繁にアクセスされるグループをメモリに保持）
- 並列読み込み（複数グループを並行してロード）
- 圧縮（.matファイルの圧縮オプション使用）
