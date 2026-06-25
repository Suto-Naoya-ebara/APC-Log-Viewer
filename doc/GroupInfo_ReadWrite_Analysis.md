# GroupInfo.mat 読み込み・書き込みメカニズム解説

## 目次

1. [概要](#概要)
2. [データ構造](#データ構造)
3. [ファイル管理システム](#ファイル管理システム)
4. [読み込みメカニズム](#読み込みメカニズム)
5. [書き込みメカニズム](#書き込みメカニズム)
6. [ファイルのライフサイクル](#ファイルのライフサイクル)
7. [関数リファレンス](#関数リファレンス)

---

## 概要

`GroupInfo.mat`は、APC（Airbag Pressure Control）システムにおいて、各グループの設定情報と履歴データを保存するためのMATLABバイナリファイルです。複数のテーブル（`GroupInfo1.mat`, `GroupInfo2.mat`, ...）として管理され、LRU（Least Recently Used）キャッシュ方式で最近使用したグループを優先的に扱います。

### 保存場所

```
WorkFolder（実行時設定） + GroupInfo + テーブル番号 + .mat
```

例: `C:\APC\Data\GroupInfo1.mat`

---

## データ構造

### ファイル内容

各`GroupInfo.mat`ファイルには以下の変数が保存されています：

```matlab
% タイムスタンプ
CreatedTime   : [年 月 日 時 分 秒] - ファイル作成日時
UpdatedTime   : [年 月 日 時 分 秒] - 最終更新日時

% グループ情報（構造体配列）
GroupInfo(1:MAXGROUPINFO) : 各グループのパラメータ
```

### GroupInfo構造体のフィールド

[GetDefaultGroupInfo.m](Source/DLL/GetDefaultGroupInfo.m)で定義されるデフォルト構造：

| フィールド名          | 説明               | 初期値            |
| --------------------- | ------------------ | ----------------- |
| `GroupName`         | グループ名（キー） | `''` (空文字列) |
| `LatestPreThick`    | 最新の事前厚さ     | `[]` (空配列)   |
| `BasePreThick`      | 基準事前厚さ       | `[]`            |
| `LatestStdPressure` | 最新の標準圧力     | `[]`            |
| `BaseStdPressure`   | 基準標準圧力       | `[]`            |
| `CMPModel`          | CMPモデル情報      | `[]`            |
| `RefStdPressure`    | 参照標準圧力       | `[]`            |
| `PadLifeModel`      | パッドライフモデル | `[]`            |
| `LatestRecipe`      | 最新レシピ         | `[]`            |
| `AlarmCondi`        | アラーム条件       | `[]`            |
| `GatingCondi`       | ゲーティング条件   | `[]`            |

### 配列構造とLRUキャッシュ

```
GroupInfo(1)   ← 最近使用したグループ（MRU: Most Recently Used）
GroupInfo(2)   ← 2番目に最近使用
GroupInfo(3)
    ⋮
GroupInfo(N)   ← 最も古いグループ（LRU: Least Recently Used）
```

**特徴:**

- 固定サイズの配列（`MAXGROUPINFO`で定義）
- 更新されたグループは常に配列の先頭に移動
- 新規グループ追加時は最後の要素が削除される

---

## ファイル管理システム

### 関連関数の関係図

```mermaid
graph TB
    subgraph "ファイル名管理"
        GetWorkFolder["GetWorkFolder()"]
        funcWorkFolder["funcWorkFolder()"]
        GetGroupInfoFileName["GetGroupInfoFileName()"]
      
        GetWorkFolder --> funcWorkFolder
        funcWorkFolder --> GetGroupInfoFileName
    end
  
    subgraph "ファイル存在確認"
        ExistGroupInfoFile["ExistGroupInfoFile()"]
        ExistGroupInfoFile --> GetGroupInfoFileName
    end
  
    subgraph "ファイル作成"
        CreateGroupInfoFile["CreateGroupInfoFile()"]
        GetDefaultGroupInfo["GetDefaultGroupInfo()"]
      
        CreateGroupInfoFile --> GetDefaultGroupInfo
        CreateGroupInfoFile --> GetGroupInfoFileName
    end
  
    subgraph "読み込み"
        GetGroupInfo["GetGroupInfo()"]
        GetGroupInfo --> ExistGroupInfoFile
        GetGroupInfo --> CreateGroupInfoFile
        GetGroupInfo --> GetGroupInfoFileName
    end
  
    subgraph "書き込み"
        SetGroupInfo["SetGroupInfo()"]
        ClearLatestRecipe["ClearLatestRecipe()"]
      
        SetGroupInfo --> GetGroupInfo
        SetGroupInfo --> ExistGroupInfoFile
        SetGroupInfo --> CreateGroupInfoFile
        SetGroupInfo --> GetGroupInfoFileName
      
        ClearLatestRecipe --> GetGroupInfo
        ClearLatestRecipe --> ExistGroupInfoFile
        ClearLatestRecipe --> GetGroupInfoFileName
    end
  
    style GetGroupInfo fill:#e1f5ff
    style SetGroupInfo fill:#ffe1e1
    style ClearLatestRecipe fill:#ffe1e1
```

---

## 読み込みメカニズム

### GetGroupInfo関数の動作

[GetGroupInfo.m](Source/DLL/GetGroupInfo.m)は3つの使用パターンがあります。

#### パターン1: 全データ取得

```matlab
[Err, Warn, GroupInfo] = GetGroupInfo(TableNumber);
```

**処理フロー:**

```mermaid
flowchart TD
    Start([開始]) --> GetFileName[ファイル名取得]
    GetFileName --> CheckExist{ファイル存在?}
  
    CheckExist -->|No| CreateFile[ファイル作成]
    CreateFile --> LoadFile[ファイル読み込み]
    CheckExist -->|Yes| LoadFile
  
    LoadFile --> CheckField{GroupInfo<br/>フィールド存在?}
    CheckField -->|No| Error52[エラー52]
    CheckField -->|Yes| Return[GroupInfo返却]
  
    Error52 --> End([終了])
    Return --> End
  
    style Start fill:#90EE90
    style End fill:#FFB6C1
    style Error52 fill:#FF6B6B
    style Return fill:#87CEEB
```

**コード解説:**

```matlab
% ファイル名を取得
[ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );

% ファイルが存在しない場合は作成
if exist(GroupInfoFileName, 'file') == 0
    [ Err, Warn ] = CreateGroupInfoFile( TableNumber);
    if Err ~= 0 || Warn ~= 0
        Err = 51;  % ファイル作成失敗
        return
    end
end

% ファイルからデータを読み込み
tempdata = load(GroupInfoFileName);

% GroupInfoフィールドの存在確認
if isfield(tempdata, 'GroupInfo') ~= 1
    Err = 52;  % GroupInfoフィールドなし
    return
end

% 構造体配列を返す
GroupInfo = tempdata.GroupInfo;
```

#### パターン2: 特定フィールド取得

```matlab
[Err, Warn, FieldValueList] = GetGroupInfo(TableNumber, FieldName);
```

**動作:**

```matlab
% 全データ取得後、指定フィールドをセル配列で返す
tempGroupInfo = tempdata.GroupInfo;
NumGroupInfo = numel(tempGroupInfo);

if isfield(tempGroupInfo, FieldName) == 1
    GroupInfo = cell(NumGroupInfo, 1);  % セル配列を準備
    for i_data = 1:NumGroupInfo
        GroupInfo{i_data} = tempGroupInfo(i_data).(FieldName);
    end
else
    Err = 53;  % フィールドが存在しない
end
```

**例:**

```matlab
% すべてのGroupNameをセル配列で取得
[Err, Warn, GroupNameList] = GetGroupInfo(1, 'GroupName');
% 結果: {'Group1', 'Group2', '', '', ...}
```

#### パターン3: 特定グループの特定フィールド取得

```matlab
[Err, Warn, FieldValue] = GetGroupInfo(TableNumber, FieldName, GroupName);
```

**処理フロー:**

```mermaid
flowchart TD
    Start([開始]) --> GetAllNames[全GroupName取得]
    GetAllNames --> GetAllFields[全FieldValue取得]
    GetAllFields --> Search{GroupName<br/>検索}
  
    Search -->|見つからない| Warn1[警告1]
    Search -->|見つかった| GetIndex[インデックス取得]
  
    GetIndex --> Extract[該当値を抽出]
    Extract --> Return[値を返す]
  
    Warn1 --> End([終了])
    Return --> End
  
    style Start fill:#90EE90
    style End fill:#FFB6C1
    style Warn1 fill:#FFD700
    style Return fill:#87CEEB
```

**コード:**

```matlab
% 再帰的に呼び出して全データ取得
[Err, Warn, GroupNameList] = GetGroupInfo(TableNumber, 'GroupName');
[Err, Warn, tempFieldValue] = GetGroupInfo(TableNumber, FieldName);

% GroupNameで検索
Index = find(strcmp(GroupName, GroupNameList), 1);

if isempty(Index) == 1
    Warn = 1;  % グループが見つからない
    return
end

% 該当インデックスの値を返す
GroupInfo = tempFieldValue{Index};
```

---

## 書き込みメカニズム

### SetGroupInfo関数の動作

[SetGroupInfo.m](Source/DLL/SetGroupInfo.m)は、指定されたグループの特定フィールドに値を設定します。

#### 関数シグネチャ

```matlab
[ Err, Warn ] = SetGroupInfo( GroupName, FieldName, FieldValue, TableNumber )
```

#### 完全な処理フロー

```mermaid
flowchart TD
    Start([開始]) --> Init[エラー・警告を0に初期化]
    Init --> CheckFile{ファイル存在確認}
  
    CheckFile -->|存在しない| CreateFile[CreateGroupInfoFile]
    CheckFile -->|存在する| LoadData[GetGroupInfo<br/>全データ読み込み]
    CreateFile --> LoadData
  
    LoadData --> ValidateField{フィールド妥当性チェック}
    ValidateField -->|NG| Error54[エラー54]
    ValidateField -->|OK| GetNames[全GroupName取得]
  
    GetNames --> Search{GroupName検索}
  
    Search -->|新規グループ| NewGroup[新規グループ作成]
    Search -->|既存グループ| ExistGroup[既存グループ更新]
  
    NewGroup --> InitFields[全フィールド初期化]
    InitFields --> SetGroupName[GroupName設定]
    SetGroupName --> SetFieldValue[FieldValue設定]
    SetFieldValue --> AddToFront[配列先頭に追加<br/>最後の要素削除]
  
    ExistGroup --> CheckIndex{先頭にある?}
    CheckIndex -->|Yes Index=1| UpdateDirect[直接更新]
    CheckIndex -->|No| UpdateMove[更新して先頭に移動]
  
    AddToFront --> Save[ファイル保存]
    UpdateDirect --> Save
    UpdateMove --> Save
  
    Save --> UpdateTime[UpdatedTime記録]
    UpdateTime --> End([終了])
    Error54 --> End
  
    style Start fill:#90EE90
    style End fill:#FFB6C1
    style Error54 fill:#FF6B6B
    style Save fill:#87CEEB
```

#### ケーススタディ1: 新規グループの追加

**状況:** `GroupInfo`に`"GroupA"`が存在しない場合

**初期状態:**

```
GroupInfo(1) = {GroupName: 'GroupX', Pressure: 100, ...}
GroupInfo(2) = {GroupName: 'GroupY', Pressure: 150, ...}
GroupInfo(3) = {GroupName: '', ...}  (空エントリ)
```

**実行:**

```matlab
SetGroupInfo('GroupA', 'Pressure', 200, 1)
```

**処理:**

```matlab
% 1. 全フィールド名を取得
fields = fieldnames(GroupInfo(1));
% 結果: {'GroupName', 'LatestPreThick', 'Pressure', ...}

% 2. 新しい構造体を作成
for i_field = 1:numel(fields)
    if strcmp(fields{i_field}, 'GroupName')
        tempGroupInfo.GroupName = 'GroupA';
    elseif strcmp(fields{i_field}, 'Pressure')
        tempGroupInfo.Pressure = 200;
    else
        tempGroupInfo.(fields{i_field}) = [];  % その他は空
    end
end

% 3. 先頭に挿入、最後を削除
GroupInfo = [tempGroupInfo; GroupInfo(1:end-1)];
```

**結果:**

```
GroupInfo(1) = {GroupName: 'GroupA', Pressure: 200, ...}  ← 新規追加
GroupInfo(2) = {GroupName: 'GroupX', Pressure: 100, ...}
GroupInfo(3) = {GroupName: 'GroupY', Pressure: 150, ...}
% 元のGroupInfo(3)は削除される
```

#### ケーススタディ2: 既存グループの更新（先頭以外）

**初期状態:**

```
GroupInfo(1) = {GroupName: 'GroupX', Pressure: 100, ...}
GroupInfo(2) = {GroupName: 'GroupY', Pressure: 150, ...}
GroupInfo(3) = {GroupName: 'GroupZ', Pressure: 120, ...}
```

**実行:**

```matlab
SetGroupInfo('GroupZ', 'Pressure', 300, 1)
```

**処理:**

```matlab
% 1. GroupZのインデックスを検索
Index = 3

% 2. 該当グループを取り出して更新
tempGroupInfo = GroupInfo(3);
tempGroupInfo.Pressure = 300;

% 3. 先頭に移動、他は順序維持
GroupInfo = [tempGroupInfo; GroupInfo(setdiff(1:3, 3))];
% setdiff(1:3, 3) = [1, 2]
```

**結果:**

```
GroupInfo(1) = {GroupName: 'GroupZ', Pressure: 300, ...}  ← 先頭に移動
GroupInfo(2) = {GroupName: 'GroupX', Pressure: 100, ...}
GroupInfo(3) = {GroupName: 'GroupY', Pressure: 150, ...}
```

#### ケーススタディ3: 既存グループの更新（既に先頭）

**初期状態:**

```
GroupInfo(1) = {GroupName: 'GroupA', Pressure: 100, ...}
GroupInfo(2) = {GroupName: 'GroupB', Pressure: 150, ...}
```

**実行:**

```matlab
SetGroupInfo('GroupA', 'Pressure', 250, 1)
```

**処理:**

```matlab
% 1. Index = 1（先頭）
% 2. 移動不要、直接更新
GroupInfo(1).Pressure = 250;
```

**結果:**

```
GroupInfo(1) = {GroupName: 'GroupA', Pressure: 250, ...}  ← そのまま更新
GroupInfo(2) = {GroupName: 'GroupB', Pressure: 150, ...}
```

### ファイル保存処理

```matlab
% ファイル名取得
[ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber );

% 更新時刻を記録
UpdatedTime = clock;  % [年, 月, 日, 時, 分, 秒]

% ファイルが存在しない場合（通常はあり得ない）
if exist(GroupInfoFileName, 'file') == 0
    CreatedTime = UpdatedTime;
    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo');
else
    % 既存ファイルに追記（CreatedTimeは保持）
    save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');
end
```

**`-append`オプションの動作:**

- 既存の変数はそのまま保持
- 指定した変数だけを更新
- この場合、`CreatedTime`は元の値を保持し、`UpdatedTime`と`GroupInfo`のみ更新

---

## ファイルのライフサイクル

### 完全なライフサイクル図

```mermaid
stateDiagram-v2
    [*] --> NotExist: システム起動
  
    NotExist --> Creating: CreateGroupInfoFile呼び出し
    Creating --> Created: MAXGROUPINFO個の<br/>空エントリ作成
  
    Created --> Reading: GetGroupInfo呼び出し
    Reading --> Created: データ取得
  
    Created --> Writing: SetGroupInfo呼び出し
    Writing --> Updated: グループ追加/更新<br/>LRU並び替え
  
    Updated --> Reading: GetGroupInfo呼び出し
    Reading --> Updated: データ取得
  
    Updated --> Writing: SetGroupInfo呼び出し
    Writing --> Updated: 継続的な更新
  
    Updated --> Clearing: ClearLatestRecipe呼び出し
    Clearing --> Updated: 特定フィールドクリア
  
    Updated --> Converting: ConvertGroupInfoFile呼び出し
    Converting --> Backup: 旧ファイルをバックアップ
    Backup --> Created: 新形式で再作成
  
    Updated --> [*]: プログラム終了
```

### 各状態の詳細

#### 1. **NotExist（存在しない）**

- システム起動直後
- 初回実行時
- ファイルが削除された後

#### 2. **Creating（作成中）**

```matlab
[ Err, Warn ] = CreateGroupInfoFile( TableNumber )
```

- `GetDefaultGroupInfo()`でデフォルト構造を取得
- `repmat()`で`MAXGROUPINFO`個複製
- `CreatedTime`と`UpdatedTime`を記録
- `.mat`ファイルとして保存

**作成されるファイル内容:**

```matlab
CreatedTime = [2026, 6, 15, 10, 30, 0]
UpdatedTime = [2026, 6, 15, 10, 30, 0]
GroupInfo(1:MAXGROUPINFO) = デフォルト構造体
```

#### 3. **Created/Updated（作成済み/更新済み）**

- 通常の運用状態
- 読み込み・書き込みが可能
- タイムスタンプが記録される

#### 4. **Reading（読み込み中）**

- `load()`でファイル読み込み
- メモリ上に`GroupInfo`構造体配列を展開
- ファイル自体は変更されない

#### 5. **Writing（書き込み中）**

- メモリ上でデータを編集
- `save()`でファイルに書き戻し
- `UpdatedTime`を更新

#### 6. **Clearing（クリア中）**

```matlab
[ Err, Warn ] = ClearLatestRecipe(TableNumber)
```

- 全グループの`LatestRecipe`フィールドを空配列に設定
- 他のフィールドは保持

#### 7. **Converting（変換中）**

```matlab
[Err, Warn] = ConvertGroupInfoFile(TableNumber, ConfirmationFlag)
```

- フォーマット変更時に使用
- 旧ファイルを`GroupInfo1_BU20260615.mat`のようにバックアップ
- 新形式で再作成

---

## 関数リファレンス

### ファイル管理関数

#### GetWorkFolder

```matlab
[ Err, out_WorkFolder ] = GetWorkFolder()
```

- **機能:** 作業フォルダパスを取得
- **戻り値:**
  - `Err`: エラーコード（2=未設定）
  - `out_WorkFolder`: 作業フォルダパス

#### SetWorkFolder

```matlab
[ out_Err, out_Warn, out_Version ] = SetWorkFolder( in_WorkFolder )
```

- **機能:** 作業フォルダを設定（システム初期化時に1回呼び出し）
- **引数:** `in_WorkFolder` - 作業フォルダパス
- **内部処理:** `funcWorkFolder(1, WorkFolder)`を呼び出し

#### GetGroupInfoFileName

```matlab
[ Err, Warn, GroupInfoFileName ] = GetGroupInfoFileName( TableNumber )
```

- **機能:** `GroupInfo.mat`のフルパスを生成
- **引数:** `TableNumber` - テーブル番号（1, 2, 3, ...）
- **戻り値:** `GroupInfoFileName` - 例: `C:\APC\Data\GroupInfo1.mat`

#### ExistGroupInfoFile

```matlab
[ Err, Warn, ExistFlag ] = ExistGroupInfoFile( TableNumber )
```

- **機能:** ファイルの存在確認
- **戻り値:** `ExistFlag` - 0=存在しない, 1=存在する

#### CreateGroupInfoFile

```matlab
[ Err, Warn ] = CreateGroupInfoFile( TableNumber, in_MAXGROUPINFO )
```

- **機能:** 新規`GroupInfo.mat`ファイル作成
- **引数:**
  - `TableNumber` - テーブル番号
  - `in_MAXGROUPINFO` (オプション) - 配列サイズ指定
- **処理:**
  1. デフォルト構造体を`MAXGROUPINFO`個複製
  2. タイムスタンプを記録
  3. ファイルに保存

---

### 読み込み関数

#### GetGroupInfo（パターン1: 全データ）

```matlab
[Err, Warn, GroupInfo] = GetGroupInfo(TableNumber)
```

- **機能:** 全`GroupInfo`構造体配列を取得
- **戻り値:** `GroupInfo(1:N)` - 構造体配列

**使用例:**

```matlab
[Err, Warn, AllGroups] = GetGroupInfo(1);
for i = 1:numel(AllGroups)
    disp(AllGroups(i).GroupName);
end
```

#### GetGroupInfo（パターン2: 特定フィールド）

```matlab
[Err, Warn, FieldValueList] = GetGroupInfo(TableNumber, FieldName)
```

- **機能:** 全グループの特定フィールドをセル配列で取得
- **戻り値:** `FieldValueList{1:N}` - セル配列

**使用例:**

```matlab
[Err, Warn, PressureList] = GetGroupInfo(1, 'LatestStdPressure');
% 結果: {100, 150, [], [], ...}
```

#### GetGroupInfo（パターン3: 特定グループの特定フィールド）

```matlab
[Err, Warn, FieldValue] = GetGroupInfo(TableNumber, FieldName, GroupName)
```

- **機能:** 指定グループの特定フィールド値を取得
- **戻り値:** `FieldValue` - スカラーまたは配列

**使用例:**

```matlab
[Err, Warn, Pressure] = GetGroupInfo(1, 'LatestStdPressure', 'GroupA');
% 結果: 100
```

---

### 書き込み関数

#### SetGroupInfo

```matlab
[ Err, Warn ] = SetGroupInfo( GroupName, FieldName, FieldValue, TableNumber )
```

- **機能:** 指定グループの特定フィールドに値を設定
- **引数:**
  - `GroupName` - グループ名（存在しなければ新規作成）
  - `FieldName` - フィールド名
  - `FieldValue` - 設定する値
  - `TableNumber` - テーブル番号
- **動作:**
  - 新規グループ → 先頭に追加、最後を削除
  - 既存グループ → 更新して先頭に移動

**使用例:**

```matlab
% 圧力値を設定
[Err, Warn] = SetGroupInfo('GroupA', 'LatestStdPressure', 150.5, 1);

% CMPモデルを設定
ModelData = struct('Type', 'Linear', 'Params', [1.2, 3.4]);
[Err, Warn] = SetGroupInfo('GroupB', 'CMPModel', ModelData, 1);
```

#### ClearLatestRecipe

```matlab
[ Err, Warn ] = ClearLatestRecipe(TableNumber)
```

- **機能:** 全グループの`LatestRecipe`フィールドをクリア
- **用途:** レシピ履歴のリセット

**使用例:**

```matlab
% テーブル1の全レシピ履歴をクリア
[Err, Warn] = ClearLatestRecipe(1);
```

---

## エラーコード一覧

| コード | 意味                      | 発生箇所                                |
| ------ | ------------------------- | --------------------------------------- |
| 2      | 作業フォルダ未設定        | `GetWorkFolder`                       |
| 51     | ファイル作成失敗          | `GetGroupInfo`                        |
| 52     | GroupInfoフィールド不存在 | `GetGroupInfo`                        |
| 53     | 指定フィールド不存在      | `GetGroupInfo`                        |
| 54     | フィールド妥当性エラー    | `SetGroupInfo`, `ClearLatestRecipe` |

## 警告コード

| コード | 意味                     | 発生箇所                     |
| ------ | ------------------------ | ---------------------------- |
| 1      | グループ名が見つからない | `GetGroupInfo` (パターン3) |

---

## LRUキャッシュのメリット

### なぜLRU方式を採用しているのか？

1. **アクセス効率の向上**

   - 最近使用したグループは配列の先頭にあるため検索が速い
   - `GroupInfo(1)`へのアクセスが最も頻繁
2. **容量制限**

   - `MAXGROUPINFO`で配列サイズを固定
   - 古いグループは自動的に削除される
3. **データの鮮度管理**

   - 頻繁に使用するグループのデータが保持される
   - 使用頻度の低いグループは自然に削除

### 実際の動作例

**シナリオ:** `MAXGROUPINFO = 3`、以下の順序でアクセス

```
初期状態: [空, 空, 空]

SetGroupInfo('A', ...) → [A, 空, 空]
SetGroupInfo('B', ...) → [B, A, 空]
SetGroupInfo('C', ...) → [C, B, A]
SetGroupInfo('D', ...) → [D, C, B]  ← Aが削除される
SetGroupInfo('B', ...) → [B, D, C]  ← Bが先頭に移動
SetGroupInfo('C', ...) → [C, B, D]  ← Cが先頭に移動
```

---

## パフォーマンス考慮事項

### ファイルI/O

- **読み込み:** `load()`は.matファイル全体を読み込むため、ファイルサイズが大きいと遅い
- **書き込み:** `-append`モードでも内部的には全体を書き直す

### 最適化のヒント

1. **頻繁なアクセスを避ける**

   ```matlab
   % ❌ 悪い例: 毎回ファイルから読み込み
   for i = 1:1000
       [~, ~, value] = GetGroupInfo(1, 'Pressure', 'GroupA');
   end

   % ✅ 良い例: 一度読み込んでメモリ上で処理
   [~, ~, AllGroups] = GetGroupInfo(1);
   Index = find(strcmp({AllGroups.GroupName}, 'GroupA'), 1);
   for i = 1:1000
       value = AllGroups(Index).Pressure;
   end
   ```
2. **バッチ更新**

   ```matlab
   % 複数フィールドを更新する場合は、GetGroupInfo → 編集 → save
   [~, ~, GroupInfo] = GetGroupInfo(1);
   GroupInfo(1).Pressure = 100;
   GroupInfo(1).Temperature = 25;
   save(GroupInfoFileName, '-append', 'GroupInfo', 'UpdatedTime');
   ```

---

## まとめ

`GroupInfo.mat`システムは以下の特徴を持つ、堅牢なデータ管理メカニズムです：

✅ **自動ファイル管理** - 存在しなければ自動作成
✅ **LRUキャッシュ** - 最近使用したデータを優先
✅ **タイムスタンプ管理** - 作成日時と更新日時を記録
✅ **柔軟な読み込み** - 全体、特定フィールド、特定値の取得が可能
✅ **エラーハンドリング** - 各ステップで適切なエラーコードを返す

このシステムを使用することで、APCプログラムは効率的にグループ設定を管理し、過去の履歴を保持しながら新しいデータを追加できます。

---

## 参考: 主要ファイル一覧

| ファイル名                                               | 役割               |
| -------------------------------------------------------- | ------------------ |
| [SetWorkFolder.m](Source/DLL/SetWorkFolder.m)               | 作業フォルダ設定   |
| [GetWorkFolder.m](Source/DLL/GetWorkFolder.m)               | 作業フォルダ取得   |
| [GetGroupInfoFileName.m](Source/DLL/GetGroupInfoFileName.m) | ファイル名生成     |
| [ExistGroupInfoFile.m](Source/DLL/ExistGroupInfoFile.m)     | 存在確認           |
| [CreateGroupInfoFile.m](Source/DLL/CreateGroupInfoFile.m)   | ファイル作成       |
| [GetDefaultGroupInfo.m](Source/DLL/GetDefaultGroupInfo.m)   | デフォルト構造定義 |
| [GetGroupInfo.m](Source/DLL/GetGroupInfo.m)                 | 読み込み           |
| [SetGroupInfo.m](Source/DLL/SetGroupInfo.m)                 | 書き込み           |
| [ClearLatestRecipe.m](Source/DLL/ClearLatestRecipe.m)       | レシピクリア       |
