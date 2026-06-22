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
LatestStdPressure = [100, 200, 300]
AlarmCondi = {...}
LatestRecipe = {...}
...（GroupName以外の全フィールド）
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
├── ProductA.mat (LatestStdPressure, AlarmCondi, ...)
├── ProductB.mat (LatestStdPressure, AlarmCondi, ...)
└── ProductC.mat (LatestStdPressure, AlarmCondi, ...)
```

## 実装上の注意点

1. **ConvertGroupInfoToDetail.m**
   - インデックスファイル保存時にGroupNameのみの構造体配列を作成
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
✅ GroupName以外のフィールドは**削除**（個別ファイルに分離）  
✅ 既存コードの`GroupInfo(i).GroupName`アクセスは**無修正で動作**  

## 次のステップ

1. ConvertGroupInfoToDetail.mの修正（構造体配列で保存）
2. GetGroupInfo.mの形式判定ロジック修正
3. テストケースの実行と検証
4. Phase 3実装の完了
