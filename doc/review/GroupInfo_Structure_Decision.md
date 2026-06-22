# GroupInfo 構造体形式の決定

## 日付
2026-06-22

## 背景

Phase 3実装において、GroupInfo.matを一体型から分割形式に変換する際、当初はインデックスファイルをcell配列で保存する設計でした。しかし、既存コードとの互換性を考慮し、構造体配列形式を維持することに決定しました。

## 問題点（当初の実装）

### 旧形式（一体型）
```matlab
GroupInfo(1).GroupName = 'ProductA'
GroupInfo(1).LatestStdPressure = [100, 200, 300]
GroupInfo(1).AlarmCondi = {...}
...（全フィールドが一体型ファイルに格納）
```

### 当初の新形式（分割）
```matlab
GroupInfo = {'ProductA'; 'ProductB'; ...}  % cell配列
```

### 問題
- 既存コードが `GroupInfo(i).GroupName` のような構造体配列アクセスを前提
- cell配列に変更すると**多数の既存コードの修正が必要**
- 依存関係アナライザーによると241ファイル、1383の依存関係が存在

## 新しい実装方針

### 新形式（分割・構造体配列維持）
```matlab
GroupInfo(1).GroupName = 'ProductA'
GroupInfo(2).GroupName = 'ProductB'
GroupInfo(3).GroupName = 'ProductC'
% GroupName以外のフィールドは存在しない
% 実データは個別ファイル（MatlabWork\GroupInfoDetail\GroupInfo[1-4]\<GroupName>.mat）に保存
```

### 個別ファイル（詳細データ）
```matlab
% MatlabWork\GroupInfoDetail\GroupInfo1\ProductA.mat
GroupName = 'ProductA'
LatestStdPressure = [100, 200, 300]
AlarmCondi = {...}
LatestRecipe = {...}
...（全フィールド）
```

## 形式判定方法

### 旧形式の判定
```matlab
% GroupInfo構造体配列に複数フィールドが存在
if isstruct(GroupInfo) && numel(GroupInfo) > 0
    fields = fieldnames(GroupInfo(1));
    if numel(fields) > 1
        % 旧形式（一体型）
    end
end
```

### 新形式の判定
```matlab
% GroupInfo構造体配列にGroupNameフィールドのみ存在
if isstruct(GroupInfo) && numel(GroupInfo) > 0
    fields = fieldnames(GroupInfo(1));
    if numel(fields) == 1 && strcmp(fields{1}, 'GroupName')
        % 新形式（分割）
    end
end
```

## メリット

1. **既存コードの互換性**
   - `GroupInfo(i).GroupName` はそのまま動作
   - 構造体配列アクセスパターンが維持される
   - 既存の28個のラッパー関数が無修正で動作

2. **エラーの明確性**
   - 他のフィールドにアクセスすると「フィールドが存在しない」エラー
   - Phase 1の抽象化層（LoadGroupDetail/SaveGroupDetail）が正しく機能

3. **段階的な移行**
   - 既存コードは段階的に新API（LoadGroupDetail等）に移行可能
   - 互換性を保ちながらパフォーマンス改善

## ファイル構造

### インデックスファイル（~10KB）
```
MatlabWork\GroupInfo1.mat
├── GroupInfo(1).GroupName = 'ProductA'
├── GroupInfo(2).GroupName = 'ProductB'
└── GroupInfo(3).GroupName = 'ProductC'
└── CreatedTime, UpdatedTime
```

### 詳細ファイル（各~1MB）
```
MatlabWork\GroupInfoDetail\GroupInfo1\
├── ProductA.mat (GroupName, LatestStdPressure, AlarmCondi, ...)
├── ProductB.mat (GroupName, LatestStdPressure, AlarmCondi, ...)
└── ProductC.mat (GroupName, LatestStdPressure, AlarmCondi, ...)
```

## 実装上の注意点

1. **ConvertGroupInfoToDetail.m**
   - インデックスファイル保存時にGroupNameのみの構造体配列を作成
   - 個別ファイルには全フィールド（GroupNameを含む）を保存
   - cell配列ではなく構造体配列で保存

2. **GetGroupInfo.m**
   - 形式判定ロジックをcell配列チェックから構造体フィールド数チェックに変更
   - 新形式の場合、GroupName以外のフィールドは個別ファイルから読み込み

3. **後方互換性**
   - 旧形式のGroupInfo.matも引き続きサポート
   - 自動変換時にバックアップファイル作成

## 決定事項

✅ 新形式でも**構造体配列形式を維持**  
✅ インデックスファイルには**GroupNameフィールドのみ**保存  
✅ 個別ファイルには**全フィールド（GroupNameを含む）**を保存  
✅ 既存コードの`GroupInfo(i).GroupName`アクセスは**無修正で動作**  

## 個別ファイルの内部構造の統一（追加決定）

### 背景
Phase 3実装時、SaveGroupDetail.mが `-struct` オプションでフィールドを直接展開して保存していたため、個別ファイルの構造が従来のGroupInfo.matと異なっていました。

### 問題点（当初の個別ファイル形式）
```matlab
% MatlabWork\GroupInfoDetail\GroupInfo1\ProductA.mat
LatestStdPressure = [100, 200, 300]  % 直接
AlarmCondi = {...}                   % 直接
LatestRecipe = {...}                 % 直接
CreatedTime = '2026-06-22 10:00:00' % 直接
UpdatedTime = '2026-06-22 10:00:00' % 直接
```

### 望ましい形式（従来のGroupInfo.matと同じ構造）
```matlab
% MatlabWork\GroupInfoDetail\GroupInfo1\ProductA.mat
GroupInfo.LatestStdPressure = [100, 200, 300]
GroupInfo.AlarmCondi = {...}
GroupInfo.LatestRecipe = {...}
CreatedTime = '2026-06-22 10:00:00'
UpdatedTime = '2026-06-22 10:00:00'
```

### 修正内容

#### 1. SaveGroupDetail.m
**関数シグネチャ変更:**
```matlab
% 変更前
function [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, FieldData)

% 変更後
function [Err, Warn] = SaveGroupDetail(GroupName, TableNumber, GroupInfo, CreatedTime, UpdatedTime)
```

**保存方式変更:**
```matlab
% 変更前: -struct オプションでフィールドを展開
save(GroupDetailFileName, '-struct', 'FieldData');

% 変更後: GroupInfo構造体として保存
save(GroupDetailFileName, 'GroupInfo', 'CreatedTime', 'UpdatedTime');
```

#### 2. LoadGroupDetail.m
**読み込みロジック変更:**
```matlab
% 変更前
GroupDetail = load(GroupDetailFileName);  % 全フィールドを直接ロード

% 変更後
data = load(GroupDetailFileName);
if isfield(data, 'GroupInfo')
    GroupDetail = data.GroupInfo;  % GroupInfo構造体を取り出し
else
    % 互換性のため、既存形式もサポート
    GroupDetail = data;
end
```

#### 3. ConvertGroupInfoToDetail.m
**データ準備方法変更:**
```matlab
% 変更前: フィールドを個別に抽出
FieldData = struct();
fields = fieldnames(data.GroupInfo(iGroup));
for iField = 1:numel(fields)
    fieldName = fields{iField};
    if ~strcmp(fieldName, 'GroupName')
        FieldData.(fieldName) = data.GroupInfo(iGroup).(fieldName);
    end
end
FieldData.UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');

% 変更後: GroupInfo構造体として準備
GroupInfo = data.GroupInfo(iGroup);
GroupInfo = rmfield(GroupInfo, 'GroupName');
CreatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
UpdatedTime = datestr(now, 'yyyy-mm-dd HH:MM:SS');
[ErrSave, WarnSave] = SaveGroupDetail(GroupName, TableNumber, GroupInfo, CreatedTime, UpdatedTime);
```

### メリット

1. **構造の一貫性**
   - 個別ファイルと元のGroupInfo.matが同じ構造を持つ
   - デバッグ時に理解しやすい

2. **将来の拡張性**
   - GroupInfo構造体に追加フィールドを容易に追加可能
   - CreatedTime/UpdatedTimeが構造体から独立

3. **互換性の維持**
   - 従来のGroupInfo.mat形式を踏襲
   - 既存ツールでの解析が容易

### 決定事項

✅ 個別ファイルは**GroupInfo構造体 + CreatedTime + UpdatedTime**の形式で保存  
✅ SaveGroupDetailの関数シグネチャを変更（5引数）  
✅ LoadGroupDetailで両形式をサポート（互換性維持）  
✅ ConvertGroupInfoToDetailで構造体として渡す  

## 次のステップ

1. ~~ConvertGroupInfoToDetail.mの修正（構造体配列で保存）~~ ✅ 完了
2. ~~GetGroupInfo.mの形式判定ロジック修正~~ ✅ 完了
3. SaveGroupDetail.m/LoadGroupDetail.mの構造統一修正 ← **次の作業**
4. テストケースの実行と検証
5. Phase 3実装の完了
