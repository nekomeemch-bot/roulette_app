import 'package:roulette_app/models/game_models.dart';
import 'dart:math';

/// ゲーム状態管理サービス
/// 
/// 注意：現在はメモリ内のみで保存されています。
/// 永続化する場合は、SharedPreferencesを使用し、
/// キー名に「roulette_」プレフィックスを付けて既存アプリと分離してください。
class GameStateService {
  // シングルトン
  static final GameStateService _instance = GameStateService._internal();
  factory GameStateService() => _instance;
  GameStateService._internal();

  // 飲食店ゲーム状態
  RestaurantGameConfig? _restaurantConfig;
  RestaurantGamePhase _restaurantPhase = RestaurantGamePhase.setup;
  int _currentParticipantIndex = 0;
  final List<NGRecord> _ngRecords = [];
  int _totalSavings = 0; // 貯金プール
  NGSystemConfig _ngConfig = NGSystemConfig();

  // ゲッター
  RestaurantGameConfig? get restaurantConfig => _restaurantConfig;
  RestaurantGamePhase get restaurantPhase => _restaurantPhase;
  int get currentParticipantIndex => _currentParticipantIndex;
  List<NGRecord> get ngRecords => _ngRecords.where((r) => !r.isCancelled).toList();
  int get totalSavings => _totalSavings;
  NGSystemConfig get ngConfig => _ngConfig;

  /// 飲食店ゲーム設定を初期化
  void initializeRestaurantGame(RestaurantGameConfig config) {
    _restaurantConfig = config;
    _restaurantPhase = RestaurantGamePhase.setup;
    _currentParticipantIndex = 0;
    _ngRecords.clear();
    _totalSavings = 0;
  }

  /// フェーズを進める
  void setRestaurantPhase(RestaurantGamePhase phase) {
    _restaurantPhase = phase;
  }

  /// 現在の参加者を取得
  Participant? getCurrentParticipant() {
    if (_restaurantConfig == null) return null;
    if (_currentParticipantIndex >= _restaurantConfig!.participants.length) {
      return null;
    }
    return _restaurantConfig!.participants[_currentParticipantIndex];
  }

  /// 次の参加者に進む
  void moveToNextParticipant() {
    if (_restaurantConfig == null) return;
    _currentParticipantIndex++;
    if (_currentParticipantIndex >= _restaurantConfig!.participants.length) {
      _currentParticipantIndex = 0; // ループ
    }
  }

  /// 参加者の状態を更新
  void updateParticipant(String participantId, {bool? hasFinished, bool? hasRetired}) {
    if (_restaurantConfig == null) return;
    final index = _restaurantConfig!.participants.indexWhere((p) => p.id == participantId);
    if (index == -1) return;

    final participant = _restaurantConfig!.participants[index];
    _restaurantConfig = _restaurantConfig!.copyWith(
      participants: List.from(_restaurantConfig!.participants)
        ..[index] = participant.copyWith(
          hasFinished: hasFinished,
          hasRetired: hasRetired,
        ),
    );
  }

  /// 全員が終了またはリタイアしたかチェック
  bool areAllParticipantsFinished() {
    if (_restaurantConfig == null) return false;
    return _restaurantConfig!.participants.every(
      (p) => p.hasFinished || p.hasRetired,
    );
  }

  /// ご馳走様ルーレットを回す
  GochisosamaResult spinGochisosamaRoulette() {
    final random = Random();
    // ご馳走様：30%、継続（追加1品）：35%、継続（追加調整額）：35%
    final roll = random.nextDouble();
    if (roll < 0.3) {
      return GochisosamaResult.gochisosama;
    } else if (roll < 0.65) {
      return GochisosamaResult.continueAddItem;
    } else {
      return GochisosamaResult.continueAddAmount;
    }
  }

  /// 初回注文ルーレット（金額指定の場合）
  int spinInitialOrderAmountRoulette() {
    if (_restaurantConfig == null || _restaurantConfig!.initialOrderAmount == null) {
      return 0;
    }
    final random = Random();
    // 設定金額の50%〜150%の範囲でランダム
    final base = _restaurantConfig!.initialOrderAmount!;
    final min = (base * 0.5).round();
    final max = (base * 1.5).round();
    return min + random.nextInt(max - min + 1);
  }

  /// 初回注文ルーレット（品数指定の場合）
  int spinInitialOrderCountRoulette() {
    if (_restaurantConfig == null || _restaurantConfig!.initialOrderCount == null) {
      return 0;
    }
    final random = Random();
    // 設定品数の50%〜150%の範囲でランダム
    final base = _restaurantConfig!.initialOrderCount!;
    final min = (base * 0.5).round();
    final max = (base * 1.5).round();
    return min + random.nextInt(max - min + 1);
  }

  /// NG記録を追加
  /// 戻り値: 追加された記録のID（キャンセル時に使用）
  String addNGRecord(String participantId, String participantNickname, int amount) {
    final record = NGRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      participantId: participantId,
      participantNickname: participantNickname,
      amount: amount,
      timestamp: DateTime.now(),
    );
    _ngRecords.add(record);
    _totalSavings += amount;
    return record.id;
  }

  /// NG記録をキャンセル（5秒以内）
  void cancelNGRecord(String recordId) {
    final index = _ngRecords.indexWhere((r) => r.id == recordId);
    if (index == -1) return;
    final record = _ngRecords[index];
    if (record.isCancelled) return;

    // 5秒以内かチェック
    final now = DateTime.now();
    final diff = now.difference(record.timestamp);
    if (diff.inSeconds > 5) return;

    _ngRecords[index] = record.copyWith(isCancelled: true);
    _totalSavings -= record.amount;
  }

  /// 死のおごりルーレットを回す
  String spinDeathTreatRoulette() {
    // 後から差し替え可能なデータ駆動設計
    final options = [
      '全員でおごり',
      '運転手がおごり',
      '最年長がおごり',
      '最年少がおごり',
      'ランダム1人がおごり',
    ];
    final random = Random();
    return options[random.nextInt(options.length)];
  }

  /// 車旅行ゲーム：ミッションルーレットを回す
  MissionResult spinMissionRoulette() {
    final random = Random();
    final missionTypes = MissionType.values;
    final type = missionTypes[random.nextInt(missionTypes.length)];

    // 後から差し替え可能なデータ駆動設計
    final contents = {
      MissionType.roleAssignment: [
        'ナビゲーターを決める',
        '音楽DJを決める',
        '休憩タイマーを決める',
      ],
      MissionType.choiceDestiny: [
        '次の休憩場所をルーレットで決める',
        'ランチ場所を運命に委ねる',
      ],
      MissionType.observation: [
        '次の信号まで静かに観察',
        '次の車のナンバーを当てる',
      ],
    };

    final typeContents = contents[type] ?? ['ミッション'];
    final content = typeContents[random.nextInt(typeContents.length)];

    return MissionResult(type: type, content: content);
  }

  /// 車旅行ゲーム：縛りルーレットを回す
  ConstraintResult spinConstraintRoulette() {
    final random = Random();
    final constraintTypes = ConstraintType.values;
    final type = constraintTypes[random.nextInt(constraintTypes.length)];

    // 後から差し替え可能なデータ駆動設計
    final contents = {
      ConstraintType.wordEnding: [
        '語尾に「ですわ」をつける',
        '語尾に「〜でござる」をつける',
        '語尾に「〜なのじゃ」をつける',
      ],
      ConstraintType.roleplay: [
        '関西弁で話す',
        '江戸っ子口調で話す',
        'お嬢様口調で話す',
      ],
      ConstraintType.conversationRule: [
        '質問形式のみで会話',
        '必ず「〜だと思う」で終わる',
        '数字を言ってはいけない',
      ],
    };

    final typeContents = contents[type] ?? ['縛り'];
    final content = typeContents[random.nextInt(typeContents.length)];

    // 拘束時間もルーレットで決定（5分〜30分）
    final durationMinutes = 5 + random.nextInt(26);

    return ConstraintResult(
      type: type,
      content: content,
      durationMinutes: durationMinutes,
    );
  }

  /// NGシステム設定を更新
  void updateNGConfig(NGSystemConfig config) {
    _ngConfig = config;
  }

  /// リセット
  void reset() {
    _restaurantConfig = null;
    _restaurantPhase = RestaurantGamePhase.setup;
    _currentParticipantIndex = 0;
    _ngRecords.clear();
    _totalSavings = 0;
  }
}
