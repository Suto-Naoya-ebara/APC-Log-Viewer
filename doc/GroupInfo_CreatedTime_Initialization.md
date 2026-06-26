# GroupInfo の CreatedTime 初期化タイミング

## 概要

GroupInfo.mat における `CreatedTime` の作成・更新タイミングを整理したドキュメント。
旧形式と新形式で異なる振る舞いを記載。

## 旧形式 (GroupInfo*.mat 単一ファイル)

### CreatedTime が**作成される**タイミング

GroupInfo*.mat ファイルが**存在しない**状態で、初めて save されるとき **のみ**。


| 場面                  | 処理                                                                                                                                         | CreatedTime                      |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------- |
| ファイル新規作成      | `CreateGroupInfoFile()` が呼ばれる内部で `CreatedTime = clock` を設定→ `save(GroupInfoFileName, 'CreatedTime', ...)`                        | **新規生成**                     |
| グループ情報追加/更新 | `SetGroupInfo()` の old format path`if exist(GroupInfoFileName, 'file') == 0` → CreatedTime 作成`else` → `-append` で UpdatedTime のみ更新 | 初回時のみ新規生成以降は**保持** |

### CreatedTime が**保持される**タイミング

ファイル存在時の更新では、`-append` フラグで UpdatedTime のみを上書き。
CreatedTime は一切触らない = **初期値を永続保持**。

```matlab
% SetGroupInfo.m lines 158-162 (old format)
UpdatedTime = clock;
if exist(GroupInfoFileName, 'file') == 0
    CreatedTime = UpdatedTime;
    save(GroupInfoFileName, 'CreatedTime', 'UpdatedTime', 'GroupInfo');
else
    save(GroupInfoFileName, '-append', 'UpdatedTime', 'GroupInfo');  % CreatedTime は保存対象外
end
```

---

## 新形式 (インデックスファイル + detail ファイル分割)

### パターン1: 旧形式からの変換時

旧形式に存在する CreatedTime を**引き継ぐ**。


| 処理                              | CreatedTime の扱い                                                                                                  |
| ----------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `ConvertGroupInfoToDetail()` 実行 | 旧ファイルから`BaseCreatedTime = data.CreatedTime` を抽出→ index ファイルに割り当て→ 全 detail ファイルに割り当て |
| 結果                              | **旧形式の CreatedTime を完全に保持**                                                                               |

```matlab
% ConvertGroupInfoToDetail.m lines 87-95
BaseCreatedTime = data.CreatedTime;
BaseUpdatedTime = data.UpdatedTime;

if isempty(BaseCreatedTime), BaseCreatedTime = clock; end
if isempty(BaseUpdatedTime), BaseUpdatedTime = clock; end

% ... 後の処理で BaseCreatedTime/BaseUpdatedTime を詰めていく ...
```

### パターン2: 新形式での新グループ追加時

index ファイルの CreatedTime を**引き継ぐ**。


| 処理                                         | CreatedTime の扱い                                                                                        |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `SetGroupInfo()` 新形式パス で新グループ作成 | index ファイルから`IndexCreatedTime` を抽出→ `CreateGroupDetail()` に渡す→ 新 detail ファイルに割り当て |
| 結果                                         | **index ファイルの CreatedTime を detail に統一**                                                         |

```matlab
% SetGroupInfo.m lines 62-68
IndexCreatedTime = clock;  % デフォルト
if exist(IndexFileName, 'file') == 2
    load(IndexFileName, 'CreatedTime');
    if exist('CreatedTime', 'var')
        IndexCreatedTime = CreatedTime;
    end
end
[Err, Warn] = CreateGroupDetail(GroupName, TableNumber, IndexCreatedTime, IndexCreatedTime);
```

### パターン3: 完全新規作成時（変換対象なし）

新しく `clock` で生成。


| 処理                                              | CreatedTime の扱い                                                               |
| --------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `CreateGroupInfoFile()` で新規 index ファイル作成 | `CreatedTime = clock` を新規生成→ `save(GroupInfoFileName, 'CreatedTime', ...)` |
| 結果                                              | **新しい CreatedTime を生成**                                                    |

```matlab
% CreateGroupInfoFile.m lines 27-28
CreatedTime = clock;
UpdatedTime = CreatedTime;
```

---

## UpdatedTime との関係


| 形式   | CreatedTime                       | UpdatedTime                    |
| -------- | ----------------------------------- | -------------------------------- |
| 旧形式 | 初回作成時に set → 以降不変      | 毎回 update 時に`clock` で更新 |
| 新形式 | 旧形式から引き継ぎ or 初期`clock` | 毎回 update 時に`clock` で更新 |

CreatedTime は **"そのデータが最初に記録された時刻"** として、一度設定されたら変わらない。

---

## 設計原則

**新形式への変換時も、新形式運用時も、CreatedTime は元の値を保持し続ける。**

→ プロジェクト目的「極力データの中身を変えずに、形式だけ変更する」を実現。
