/// ゲームモード
enum GameMode {
  restaurant, // 飲食店ゲーム
  carTravel,  // 車旅行ゲーム
}

/// 店レート
enum RestaurantRate {
  cheap,   // 安
  normal,  // 普通
  expensive, // 高
}

/// 初回注文制限方式
enum InitialOrderLimitType {
  amount,  // 金額指定
  count,   // 品数指定
}

/// 参加者
class Participant {
  final String id;
  final String nickname;
  bool hasFinished; // ご馳走様を引いたか
  bool hasRetired;  // リタイアしたか

  Participant({
    required this.id,
    required this.nickname,
    this.hasFinished = false,
    this.hasRetired = false,
  });

  Participant copyWith({
    String? id,
    String? nickname,
    bool? hasFinished,
    bool? hasRetired,
  }) {
    return Participant(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      hasFinished: hasFinished ?? this.hasFinished,
      hasRetired: hasRetired ?? this.hasRetired,
    );
  }
}

/// 飲食店ゲーム設定
class RestaurantGameConfig {
  final int participantCount;
  final List<Participant> participants;
  final RestaurantRate restaurantRate;
  final InitialOrderLimitType initialOrderLimitType;
  final int? initialOrderAmount;      // 金額指定の場合
  final int? initialOrderCount;       // 品数指定の場合
  final int additionalAdjustmentAmount; // 追加調整額（デフォルト500円）

  RestaurantGameConfig({
    required this.participantCount,
    required this.participants,
    required this.restaurantRate,
    required this.initialOrderLimitType,
    this.initialOrderAmount,
    this.initialOrderCount,
    this.additionalAdjustmentAmount = 500,
  });

  RestaurantGameConfig copyWith({
    int? participantCount,
    List<Participant>? participants,
    RestaurantRate? restaurantRate,
    InitialOrderLimitType? initialOrderLimitType,
    int? initialOrderAmount,
    int? initialOrderCount,
    int? additionalAdjustmentAmount,
  }) {
    return RestaurantGameConfig(
      participantCount: participantCount ?? this.participantCount,
      participants: participants ?? this.participants,
      restaurantRate: restaurantRate ?? this.restaurantRate,
      initialOrderLimitType: initialOrderLimitType ?? this.initialOrderLimitType,
      initialOrderAmount: initialOrderAmount ?? this.initialOrderAmount,
      initialOrderCount: initialOrderCount ?? this.initialOrderCount,
      additionalAdjustmentAmount: additionalAdjustmentAmount ?? this.additionalAdjustmentAmount,
    );
  }
}

/// 飲食店ゲーム状態
enum RestaurantGamePhase {
  setup,              // 事前設定
  initialOrder,       // 初回注文ルーレット
  eating,             // 食事中
  gochisosama,        // ご馳走様ルーレット
  finished,           // 終了
  deathTreat,         // 死のおごりルーレット（任意）
}

/// ご馳走様ルーレット結果
enum GochisosamaResult {
  gochisosama,        // ご馳走様（終了許可）
  continueAddItem,    // 継続：追加1品
  continueAddAmount,  // 継続：+追加調整額
}

/// NG記録
class NGRecord {
  final String id;
  final String participantId;
  final String participantNickname;
  final int amount;
  final DateTime timestamp;
  bool isCancelled; // キャンセルされたか

  NGRecord({
    required this.id,
    required this.participantId,
    required this.participantNickname,
    required this.amount,
    required this.timestamp,
    this.isCancelled = false,
  });

  NGRecord copyWith({
    String? id,
    String? participantId,
    String? participantNickname,
    int? amount,
    DateTime? timestamp,
    bool? isCancelled,
  }) {
    return NGRecord(
      id: id ?? this.id,
      participantId: participantId ?? this.participantId,
      participantNickname: participantNickname ?? this.participantNickname,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      isCancelled: isCancelled ?? this.isCancelled,
    );
  }
}

/// NG・貯金システム設定
class NGSystemConfig {
  final int defaultNGAmount; // デフォルトNG金額（例：100円 / 300円）

  NGSystemConfig({
    this.defaultNGAmount = 100,
  });

  NGSystemConfig copyWith({
    int? defaultNGAmount,
  }) {
    return NGSystemConfig(
      defaultNGAmount: defaultNGAmount ?? this.defaultNGAmount,
    );
  }
}

/// 車旅行ゲーム：ミッションタイプ
enum MissionType {
  roleAssignment,    // 役割決定
  choiceDestiny,     // 選択の運命化
  observation,       // 観察・判断系
}

/// 車旅行ゲーム：縛りタイプ
enum ConstraintType {
  wordEnding,        // 語尾縛り
  roleplay,          // なりきり
  conversationRule,  // 会話ルール
}

/// 縛りルーレット結果
class ConstraintResult {
  final ConstraintType type;
  final String content;      // 縛り内容（後から差し替え可能）
  final int durationMinutes; // 拘束時間（分）

  ConstraintResult({
    required this.type,
    required this.content,
    required this.durationMinutes,
  });
}

/// ミッションルーレット結果
class MissionResult {
  final MissionType type;
  final String content; // ミッション内容（後から差し替え可能）

  MissionResult({
    required this.type,
    required this.content,
  });
}
