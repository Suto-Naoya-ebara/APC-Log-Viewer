# GroupInfo.mat の CreatedTime / UpdatedTime 書き込みタイミング比較

## 対象
- GroupInfo.mat に保存されるトップレベル変数 `CreatedTime` と `UpdatedTime`
- 比較対象: 旧形式（一体型）と新形式（分割ファイル）

## 形式の前提
- 旧形式: GroupInfo.mat 内にグループ詳細データを一体で保持
- 新形式: GroupInfo.mat はインデックス（主に GroupName 一覧）で、詳細は GroupInfoDetail 側に分離

## 比較サマリ

| 操作 | 旧形式（一体型） | 新形式（分割） |
|---|---|---|
| 初期作成 | `CreatedTime=clock`、`UpdatedTime=CreatedTime` を保存 | 同じ |
| SetGroupInfo 実行時 | `UpdatedTime=clock` を毎回更新。新規作成時のみ `CreatedTime` も設定 | インデックス GroupInfo.mat の `UpdatedTime=clock` を更新。ファイル新規時のみ `CreatedTime` も設定 |
| CopyGroupInfo 実行時 | `GroupInfo` のみ保存（`CreatedTime`/`UpdatedTime` は更新しない） | `UpdatedTime=clock` を設定し、`CreatedTime` は既存値を維持（無ければ `UpdatedTime` を代入） |
| ClearLatestRecipe 実行時 | `UpdatedTime=clock` を更新して保存 | インデックス GroupInfo.mat の `UpdatedTime=clock` を更新 |
| 変換処理実行時 | 旧ファイルの時刻を引き継ぐ、または再設定して保存 | 同じ（変換先ファイルに再保存） |

## 関数別の書き込みタイミング

### 1) 初期作成
- 関数: Source/DLL/CreateGroupInfoFile.m
- タイミング: GroupInfo.mat が存在しないときの生成時
- 挙動:
  - `CreatedTime = clock`
  - `UpdatedTime = CreatedTime`
  - `save(..., 'CreatedTime', 'UpdatedTime', 'GroupInfo')`

### 2) グループ情報更新（SetGroupInfo）
- 関数: Source/DLL/SetGroupInfo.m

#### 旧形式
- タイミング: 任意フィールド更新時
- 挙動:
  - `UpdatedTime = clock` を設定して保存
  - GroupInfo.mat が新規作成となるケースのみ `CreatedTime = UpdatedTime` を同時保存

#### 新形式
- タイミング: 任意フィールド更新時
- 挙動（インデックス GroupInfo.mat）:
  - `UpdatedTime = clock` を設定して保存
  - インデックス新規作成時のみ `CreatedTime = UpdatedTime` を同時保存
- 補足（詳細ファイル側）:
  - 既存詳細ファイルがある場合はその `CreatedTime` を維持
  - `UpdatedTimeDetail = clock` を毎回更新

### 3) グループコピー（CopyGroupInfo）
- 関数: Source/DLL/CopyGroupInfo.m

#### 旧形式
- タイミング: コピー実行時
- 挙動:
  - `GroupInfo` だけを保存
  - GroupInfo.mat の `CreatedTime` / `UpdatedTime` は更新しない

#### 新形式
- タイミング: コピー実行時
- 挙動（インデックス GroupInfo.mat）:
  - `UpdatedTime = clock`
  - 既存 `CreatedTime` があれば維持、無ければ `CreatedTime = UpdatedTime`
  - `save(..., 'GroupInfo', 'CreatedTime', 'UpdatedTime')`
- 補足（詳細ファイル側）:
  - 宛先詳細ファイルの `CreatedTime` は既存値を維持（無ければ `clock`）
  - `UpdatedTimeDetail = clock`

### 4) LatestRecipe クリア（ClearLatestRecipe）
- 関数: Source/DLL/ClearLatestRecipe.m

#### 旧形式
- タイミング: 全グループの LatestRecipe クリア後
- 挙動:
  - `UpdatedTime = clock`
  - `save(..., '-append', 'UpdatedTime', 'GroupInfo')`

#### 新形式
- タイミング: 個別処理ループ後
- 挙動（インデックス GroupInfo.mat）:
  - `UpdatedTime = clock`
  - `save(..., '-append', 'UpdatedTime')`

## 変換処理での扱い（新旧共通で発生）
- Source/DLL/ConvertGroupInfoFile.m
- Source/DLL/ConvertGroupInfoFile2.m
- Source/DLL/ConvertGroupInfoToDetail.m
- Source/DLL/ConvertPadLifeModeltoDetail.m

主な挙動:
- 既存データの `CreatedTime` / `UpdatedTime` を読み出し、変換後ファイルへ再保存
- 一部処理では `UpdatedTime = clock` に更新して保存

## 実装上の差分ポイント
- 旧形式は CopyGroupInfo 実行時に GroupInfo.mat の `UpdatedTime` が更新されない。
- 新形式は、インデックス GroupInfo.mat の `UpdatedTime` は更新されるが、詳細更新の実体は GroupInfoDetail 側にある。
- そのため新形式では「インデックス時刻」と「各詳細ファイル時刻」の2層で管理される。

## 参照した主ファイル
- Source/DLL/CreateGroupInfoFile.m
- Source/DLL/SetGroupInfo.m
- Source/DLL/CopyGroupInfo.m
- Source/DLL/ClearLatestRecipe.m
- Source/DLL/ConvertGroupInfoFile.m
- Source/DLL/ConvertGroupInfoFile2.m
- Source/DLL/ConvertGroupInfoToDetail.m
- Source/DLL/ConvertPadLifeModeltoDetail.m
- Source/DLL/SaveGroupDetail.m
