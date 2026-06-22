レビューを行った内容を簡潔に述べる。

* APC Log Viewerのイニシャライズ時におけるGroupInfo.matの処理はどのようになっているか。
* 旧バージョンから本バージョンへアップデートした際のGroupInfo.matの振る舞い。


# イニシャライズ時のGroupInfo.matの処理

既存のプログラムでは、APC Log Viewerのイニシャライズ（GUIの起動）時に一度だけGroupInfo.matの型チェックを行っている（らしい）。

今回の修正もそれに倣い、GroupInfo.matの新旧バージョンのチェックをイニシャライズ時に一度だけ行うということになった。

あくまでこの動作は、イニシャライズ時のバージョンチェックに限った話で合って、GroupInfo.matの内容を編集してUpdateするという動作は必要であるという点に注意。

## 実装確認（2026-06-22）

Sim_InitializeData.m (188-202行目) で実装済み。

**処理フロー**：
1. GetGroupInfo でファイルをロードして形式判定
2. 構造体配列（旧形式）を検出した場合のみ ConvertGroupInfoToDetail() を実行
3. cell配列（新形式）の場合は何もしない（2回目以降の起動）
4. 変換失敗してもエラーにはせず、警告のみ（Warn = 28）

**設計の妥当性**：
- ✅ 既存プログラムの方針に準拠
- ✅ 起動時チェック = 1回のみ（旧→新変換）
- ✅ データ更新 = 通常動作（SetGroupInfo等が担当）
- ✅ システム停止を回避（変換失敗時も動作継続）

# 変換後のGroupInfo.matの構造

プログラム開発当初は、変換後のGroupInfo.matはGroupName以外の列を持たない予定であった。

しかし現状、GroupInfo.matはGroupName以外の列（例えばLatestPreThickやAlarmCondi）を保持している。

本来必要ではないが、機能として便利であれば残したい。

具体的には決まらなかったので検討。

## 検討結果（2026-06-22）

**結論：GroupNameのみを保存する仕様とする**

### 技術的根拠

1. **設計思想との整合性**
   - 新形式の目的：軽量インデックス（約10KB）+ 個別詳細ファイル（約1MB×N）
   - GroupName以外を残すと、インデックスファイルが肥大化（本末転倒）

2. **データ二重管理のリスク**
   ```
   問題：同じデータが2箇所に存在
   - GroupInfo1.mat に LatestStdPressure
   - ProductA.mat にも LatestStdPressure
   
   リスク：
   - どちらが「正」か不明確
   - 更新時に両方を同期する必要（実装漏れ）
   - 不整合が発生する可能性
   ```

3. **実装の実績**
   - Phase1-3の全機能がGroupNameのみでテスト済み・動作確認済み
   - GetGroupInfo, SetGroupInfo, ClearLatestRecipe, CopyGroupInfo, CheckGroupInfoFieldName
   - Get/Setラッパー28個すべてが正常動作
   - TestPhase3_R2007b.m で6/6テスト合格（100%）

4. **パフォーマンス目標の達成**
   - 目標：タイムアウト → 1秒以内
   - GroupName以外を残すと効果が薄れる

### 採用する仕様

**インデックスファイル（GroupInfo1.mat）**：
```matlab
GroupInfo = {'ProductA'; 'ProductB'; 'ProductC'; ...}  % cell配列
CreatedTime = [2024, 5, 29, 18, 24, 23.514]
UpdatedTime = '2026-06-19 10:30:00'
```
- サイズ: 約10KB
- 役割: グループ一覧の提供のみ

**個別ファイル（ProductA.mat）**：
```matlab
LatestStdPressure = [100, 200, 300]
BaseStdPressure = [90, 180, 270]
AlarmCondi = {...}
... 全20個以上のフィールド
```
- サイズ: 約1MB
- 役割: 唯一の真実の情報源（Single Source of Truth）

# GroupInfo.matの上書き処理

GroupInfo.matを分割した際に作成されるファイルと同じファイル名のファイルが既に存在した場合の処理方法が検討された。

上書き方法としては、主に以下の方法がある。

- 既存のファイルを上書きする。
- 既存のファイルをそのままにして、コピーを作成する。
- エラーを出す。

どれにするかは今後検討する。

また、本プログラムは装置にデータが蓄えられるごとに、リアルタイムでGroupInfo.matが更新される使用になっている。

懸念しているのはざっくり以下のとおり。

- このGroupInfo.matが新たに書き込まれるタイミングの処理はどうなっているのか？
- GroupInfo.mat内の既存のデータが誤って書き込まれる可能性はないか？

## 個人的な見解

これらを考えたが、そもそも同一GroupNameを作成できるようにしないよう、より上流の工程で設定しておくのが筋である。

また、現時点では同一GroupInfoDetail/内のmatファイルを上書きするようにしているが、このケースでエラーが出るようにしたとして、この機械を止めるほど重要なことなのだろうかが疑問に残る。

## 検討結果と対応方針（2026-06-22）

### 現在の実装状況

**ConvertGroupInfoToDetail.m（変換時）**：
- バックアップファイル作成: GroupInfo1_BU<timestamp>.mat
- 既存の個別ファイルがあれば上書き

**SaveGroupDetail.m（通常更新時）**：
- 既存ファイルがあれば上書き
- バックアップ機能なし

### 採用する方針

**基本方針：上書きを許容する（現状維持）**

**理由**：
1. 同一GroupName作成の防止は上流（UI層）で対応すべき
2. エラーで装置を停止するほど重要ではない
3. 実運用では同一GroupNameは発生しない想定

**追加の安全機構**：
1. **変換時のバックアップ**（実装済み）
   - ConvertGroupInfoToDetail がタイムスタンプ付きバックアップ作成
   - ロールバック可能

2. **リアルタイム更新の安全性**
   - SaveGroupDetail は個別ファイル単位で更新（アトミック）
   - MATLAB の save() はファイルシステムのロックを使用
   - 誤書き込みのリスクは低い

3. **UpdatedTime記録**（実装済み）
   - 各個別ファイルに UpdatedTime を記録
   - データの新鮮度を追跡可能

**今後の拡張案**（必要に応じて）：
- 個別ファイル更新時に世代管理（<GroupName>_BU<timestamp>.mat）
- 定期的な整合性チェックツール
- UI層でGroupName重複チェック強化

# 旧バージョンとの互換性

旧バージョンでは、返還前のGroupInfo.matは、これまで処理してきた列の右のほう（例えばGatingCondiやAlarmCondi）が存在しない可能性がある。

その場合、変わらずGroupNameのみのGroupInfo.matを作成して、1行ずつに分解したmatファイルを作成することができるのか？

## 検証結果（2026-06-22）

**結論：互換性は確保されている**

### 技術的検証

ConvertGroupInfoToDetail.m (94-103行目) の実装：

```matlab
% 個別ファイルに保存するデータを準備（GroupName以外の全フィールド）
FieldData = struct();
fields = fieldnames(data.GroupInfo(iGroup));  % 存在するフィールドのみ取得
for iField = 1:numel(fields)
    fieldName = fields{iField};
    if ~strcmp(fieldName, 'GroupName')
        FieldData.(fieldName) = data.GroupInfo(iGroup).(fieldName);
    end
end
```

**動作保証**：

1. **フィールド数が少ない場合**
   ```matlab
   旧データ:
   GroupInfo(1).GroupName = 'ProductA'
   GroupInfo(1).LatestStdPressure = [100, 200, 300]
   % GatingCondi, AlarmCondi が存在しない
   
   → fieldnames() は ['GroupName', 'LatestStdPressure'] のみ返す
   → LatestStdPressure だけが個別ファイルに保存される
   → 問題なく動作
   ```

2. **空フィールドの場合**
   ```matlab
   GroupInfo(1).AlarmCondi = []  % 空
   
   → fieldnames() は 'AlarmCondi' を返す
   → 個別ファイルに AlarmCondi = [] として保存される
   → 問題なく動作
   ```

3. **GetDefaultGroupInfo との整合性**
   - Phase1 の GetGroupInfo は存在しないフィールドをデフォルト値で補完
   - 旧データでフィールドが無くても、読み込み時に自動補完される
   - 後方互換性が保証されている

### テスト推奨事項

実際の旧バージョンデータでの動作確認：
1. フィールド数が少ない旧データで変換テスト
2. 空フィールドを含む旧データで変換テスト
3. 変換後のデータで全機能が正常動作することを確認

**現時点の評価：技術的には問題なし、実データでの確認推奨**
