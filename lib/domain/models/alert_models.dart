enum AlertChannel {
  spend('spend', 'Spend Alerts'),
  otp('otp', 'One-Time Codes'),
  limit('limit', 'Limits'),
  bills('bills', 'Bills'),
  income('income', 'Income'),
  summary('summary', 'Daily Summary');

  const AlertChannel(this.key, this.label);

  final String key;
  final String label;
}

class AlertActionItem {
  const AlertActionItem({
    required this.label,
    required this.type,
    required this.value,
    this.isPrimaryMint = false,
  });

  final String label;

  /// Supported types: 'route', 'markNotSpend', 'copyOtp', 'dismiss'.
  final String type;
  final String value;
  final bool isPrimaryMint;

  Map<String, Object?> toPlatformMap() => {
        'label': label,
        'type': type,
        'value': value,
        'style': isPrimaryMint ? 'mint' : 'default',
      };
}

class RichAlertCard {
  const RichAlertCard({
    required this.id,
    required this.channel,
    required this.timeLabel,
    required this.titleMarkup,
    required this.line1Markup,
    this.line2Markup,
    required this.route,
    this.actions = const [],
    this.timeoutMs,
    this.transactionId,
    this.cardAccountId,
    this.otpCode,
    required this.createdAt,
  });

  final String id;
  final AlertChannel channel;
  final String timeLabel;
  final String titleMarkup;
  final String line1Markup;
  final String? line2Markup;
  final String route;
  final List<AlertActionItem> actions;
  final int? timeoutMs;
  final String? transactionId;
  final String? cardAccountId;
  final String? otpCode;
  final DateTime createdAt;

  int get nativeNotificationId => (id.hashCode.abs() % 90000) + 3000;

  Map<String, Object?> toPlatformPayload() => {
        'id': nativeNotificationId,
        'channelKey': channel.key,
        'timeLabel': timeLabel,
        'titleMarkup': titleMarkup,
        'line1Markup': line1Markup,
        'line2Markup': line2Markup,
        'route': route,
        'actions': actions.map((a) => a.toPlatformMap()).toList(growable: false),
        'timeoutMs': timeoutMs,
      };
}

class EphemeralOtpAlert {
  const EphemeralOtpAlert({
    required this.bankName,
    required this.code,
    required this.receivedAt,
  });

  final String bankName;
  final String code;
  final DateTime receivedAt;
}
