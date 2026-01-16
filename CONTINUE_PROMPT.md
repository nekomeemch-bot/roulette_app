# ルーレットアプリ 続きから作業するためのプロンプト

## プロジェクト概要

旅行・外出時に使うイベント型ルーレットアプリです。
対象は20〜30代の大人（主に男性グループ）。

## プロジェクト場所

`c:\dev\roulette_app`

## 現在の実装状況

### ✅ 完了している機能

1. **データモデル・状態管理**
   - `lib/models/game_models.dart` - ゲームモデル定義
   - `lib/services/game_state_service.dart` - ゲーム状態管理サービス

2. **テーマ・デザインシステム**
   - `lib/theme/app_theme.dart` - アプリテーマ
   - `lib/theme/app_design_system.dart` - デザインシステム

3. **ウィジェット**
   - `lib/widgets/roulette_widget.dart` - ルーレットウィジェット
   - `lib/widgets/handdrawn_button.dart` - 手描き風ボタン
   - `lib/widgets/handdrawn_card.dart` - 手描き風カード
   - `lib/widgets/ng_record_widget.dart` - NG記録ウィジェット

4. **飲食店ゲーム**
   - `lib/screens/game_mode_selection_page.dart` - ゲームモード選択
   - `lib/screens/restaurant_game_setup_page.dart` - 事前設定画面
   - `lib/screens/restaurant_initial_order_page.dart` - 初回注文ルーレット
   - `lib/screens/restaurant_eating_page.dart` - 食事中フェーズ
   - `lib/screens/restaurant_gochisosama_page.dart` - ご馳走様ルーレット（永遠構造）

5. **車旅行ゲーム**
   - `lib/screens/car_travel_game_page.dart` - ミッション・縛りルーレット

6. **NG・貯金システム**
   - NG記録機能（食事中画面に統合済み）

### ⏳ 未実装の機能

1. **死のおごりルーレット（任意機能）**
   - 飲食店ゲーム終了後に確認ダイアログを表示
   - 「やる」を選択した場合のルーレット画面
   - `GameStateService.spinDeathTreatRoulette()` は実装済み

2. **初回注文ルーレットの改善**
   - 現在は1人ずつ順番に回す実装だが、全員分の結果を保存する仕組みが必要かも

3. **NG記録の5秒キャンセル機能**
   - `NGRecordWidget` のSnackBarに「キャンセル」ボタンはあるが、実際のキャンセル処理が未実装

## 仕様（重要）

### 共通思想
- 人を裁かない
- 罰を直接与えない
- 決定はすべて「運命（ルーレット）」に委ねる
- 強制ではなく「大人の判断」に任せる
- 注意書きによって節度を担保する

### 飲食店ゲームのフロー
1. 事前設定 ✅
2. 初回注文ルーレット（個人） ✅
3. 食事中（アプリは静か） ✅
4. ご馳走様ルーレット（永遠構造） ✅
5. 全員終了 or リタイア ✅
6. 任意：死のおごりルーレット ⏳

### 車旅行ゲーム
- ミッションルーレット ✅
- 縛りルーレット ✅
- 永遠構造は採用しない ✅

### NG・貯金システム
- NG発生時にワンタップで記録 ✅
- 誰がやったかを選択 ✅
- 金額は事前設定（例：100円 / 300円 / 自由） ✅
- 貯金は共通プールに加算 ✅
- 誤NG防止：NG登録後5秒間のキャンセル猶予 ⏳
- 自分のNGは自分で登録できない（未実装）

## 続きから作業するためのプロンプト

```
ルーレットアプリの続きを実装してください。

プロジェクト場所: c:\dev\roulette_app

現在の実装状況:
- 飲食店ゲームの基本フローは完成
- 車旅行ゲームは完成
- NG・貯金システムは基本機能完成

未実装の機能:
1. 死のおごりルーレット画面（任意機能）
   - 飲食店ゲーム終了時に確認ダイアログを表示
   - 「やる」を選択した場合のルーレット画面を実装
   - GameStateService.spinDeathTreatRoulette() は既に実装済み

2. NG記録の5秒キャンセル機能
   - NGRecordWidget のSnackBarの「キャンセル」ボタンの実装
   - GameStateService.cancelNGRecord() は既に実装済み

3. 自分のNGは自分で登録できない機能
   - NG記録ダイアログで、自分のIDを除外する処理

仕様は既存のコードとCONTINUE_PROMPT.mdを参照してください。
既存のコードスタイルに合わせて実装してください。
```

## ファイル構造

```
lib/
├── main.dart
├── models/
│   └── game_models.dart
├── screens/
│   ├── game_mode_selection_page.dart
│   ├── restaurant_game_setup_page.dart
│   ├── restaurant_initial_order_page.dart
│   ├── restaurant_eating_page.dart
│   ├── restaurant_gochisosama_page.dart
│   └── car_travel_game_page.dart
├── services/
│   └── game_state_service.dart
├── theme/
│   ├── app_theme.dart
│   └── app_design_system.dart
└── widgets/
    ├── roulette_widget.dart
    ├── handdrawn_button.dart
    ├── handdrawn_card.dart
    └── ng_record_widget.dart
```

## 注意事項

- データはメモリ内のみで保存（永続化なし）
- SharedPreferencesを使う場合は、キー名に「roulette_」プレフィックスを付けて既存アプリと分離
- 既存の「イラまっち」アプリ（`c:\dev\demo_app`）とは別プロジェクト
