import 'package:balade/features/navigation/public/status_text.dart';

/// How the status of a gift voucher reads, for who holds it as for who manages it.
StatusTone giftVoucherStatusTone(String status) => switch (status) {
  'cancelled' || 'expired' => StatusTone.over,
  'exhausted' => StatusTone.plain,
  _ => StatusTone.good,
};
