import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/region_settings/repository/region_repo.dart';
import 'package:zeina/locator.dart';
import 'package:zeina/models/settings/region_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

int intFromAny(dynamic value) {
  if (value is int) return value;
  if (value is String) return value.asInt;
  if (value is double) return value.toInt();
  return 0;
}

double doubleFromAny(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return value.asDouble;
  return 0;
}

num numFromAny(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;

  return 0;
}

extension StringEx on String {
  int get asInt => isEmpty ? 0 : int.tryParse(this) ?? 0;

  double get asDouble => double.tryParse(this) ?? 0.0;

  String showUntil(int end, [int start = 0]) {
    return length >= end ? '${substring(start, end)}...' : this;
  }

  String ifEmpty([String onEmpty = 'EMPTY']) {
    return isEmpty ? onEmpty : this;
  }

  bool get isValidEmail {
    final reg = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    return reg.hasMatch(this);
  }

  bool get isValidPhone {
    final reg = RegExp(r"^[\+]?([0-9]{2})?[0-9]{11}$");
    return reg.hasMatch(this);
  }

  String get titleCaseSingle => '${this[0].toUpperCase()}${substring(1)}';
  String get toTitleCase => split(' ').map((e) => e.titleCaseSingle).join(' ');

  /// Keeps the "+" of a phone number on the left inside Arabic text.
  String get asPhone => isEmpty ? this : '\u2066$this\u2069';

  /// The server's word for a product with no sizes or colours; not for shoppers.
  bool get isRealVariant => trim().isNotEmpty && trim().toLowerCase() != 'default';

  /// The server sends states as English words. Unknown words come back as they are.
  String get trWord {
    final tr = TR.current;
    return switch (trim().toLowerCase()) {
      'paid' => tr.word_paid,
      'unpaid' => tr.word_unpaid,
      'cash on delivary' || 'cash on delivery' => tr.cash_on_delivery,
      'pending' => tr.pending,
      'success' => tr.status_success,
      'cancel' || 'canceled' => tr.status_cancelled,
      'accepted' => tr.word_accepted,
      'rejected' => tr.word_rejected,
      'expired' => tr.word_expired,
      'redeemed' => tr.word_redeemed,
      'running' => tr.word_open,
      'answered' || 'replied' => tr.word_answered,
      'closed' => tr.word_closed,
      'low' => tr.word_low,
      'medium' => tr.word_medium,
      'high' => tr.word_high,
      'all' => tr.word_all,
      _ => this,
    };
  }

  Color? toColorK([Color? fallbackColor]) {
    String hexColor = replaceAll("#", "");
    final color = int.tryParse("0xFF$hexColor");
    if (color == null) return fallbackColor;
    return Color(color);
  }
}

extension ConvertInt on num {
  String formate({
    Currency? currency,
    bool useBase = false,
    bool useSymbol = true,
    bool rateCheck = false,
  }) {
    final dbCur = useBase ? locate<RegionRepo>().getBaseCurrency() : locate<RegionRepo>().getCurrency();

    final cur = currency ?? dbCur;
    var value = this;

    if (cur != null && rateCheck) value = value * cur.rate;
    final sym = (cur?.symbol ?? '').replaceAll(RegExp('[,.]+'), '');
    // escape single quotes in the symbol and name so they can be used as
    // literal text in ICU number patterns (single quote is the ICU escape)
    final escapedSym = sym.replaceAll("'", "''");

    final name = cur == null ? '' : " '${cur.name.replaceAll("'", "''")}'";

    final pattern = useSymbol ? _pattern(escapedSym) : "##,##,##,##,##0$name";

    return NumberFormat.currency(
      decimalDigits: this is int ? 0 : 2,
      customPattern: pattern,
    ).format(value);
  }

  num formateSelf({
    Currency? currency,
    bool useBase = false,
    bool rateCheck = false,
  }) {
    final dbCur = useBase ? locate<RegionRepo>().getBaseCurrency() : locate<RegionRepo>().getCurrency();

    final cur = currency ?? dbCur;
    num value = this;

    if (cur != null && rateCheck) value = value * cur.rate;

    return value;
  }

  String currency(Currency currency, [bool calculateRate = false]) {
    final cur = currency;
    var value = this;

    if (calculateRate) value = value * cur.rate;
    return NumberFormat.currency(
      decimalDigits: this is int ? 0 : 2,
      customPattern: _pattern(currency.symbol),
    ).format(value);
  }

  String _pattern(String symbol) {
    final onLeft = locate<SharedPreferences>().getBool(PrefKeys.currencyOnLeft) ?? true;

    // remove dots from symbol, then escape single quotes so symbol is treated
    // as literal text in the ICU pattern (use single-quotes around literals)
    symbol = symbol.replaceAll('.', '');
    final escaped = symbol.replaceAll("'", "''");

    final pattern = onLeft ? "'$escaped'##,##,##,##,##0" : "##,##,##,##,##0'$escaped'";

    return pattern;
  }
}

extension DateTimeFormat on DateTime {
  String formatDate(BuildContext context, [String pattern = 'dd-MM-yyyy']) {
    final locale = Localizations.localeOf(context);
    // Arabic month names, but the same 0-9 digits as the prices.
    return DateFormat(pattern, locale.languageCode)
        .format(this)
        .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}');
  }

  String formate([String pattern = 'dd-MM-yyyy']) {
    return DateFormat(pattern).format(this);
  }

  String welcomeMassage(BuildContext context) {
    final hour = this.hour;
    String massage = '';

    if (hour >= 0 && hour < 6) {
      massage = TR.current.night;
    } else if (hour >= 6 && hour < 11) {
      massage = TR.current.morning;
    } else if (hour >= 11 && hour < 16) {
      massage = TR.current.noon;
    } else if (hour >= 16 && hour < 18) {
      massage = TR.current.evening;
    } else if (hour >= 18 && hour < 24) {
      massage = TR.current.night;
    }

    return massage;
  }
}

extension IterableEx<T> on Iterable<T> {
  List<T> takeFirst([int listLength = 10]) {
    final itemCount = length;
    final takeCount = itemCount > listLength ? listLength : itemCount;
    return take(takeCount).toList();
  }
}

extension ListEx<T> on List<T?> {
  List<T> removeNull() {
    return where((e) => e != null).map((e) => e!).toList();
  }
}

extension MaterialStateSet on Set<WidgetState> {
  bool get isHovered => contains(WidgetState.hovered);
  bool get isFocused => contains(WidgetState.focused);
  bool get isPressed => contains(WidgetState.pressed);
  bool get isDragged => contains(WidgetState.dragged);
  bool get isSelected => contains(WidgetState.selected);
  bool get isScrolledUnder => contains(WidgetState.scrolledUnder);
  bool get isDisabled => contains(WidgetState.disabled);
  bool get isError => contains(WidgetState.error);
}

extension WidgetEx on Widget {
  Widget conditionalExpanded(bool condition, [int flex = 1]) => condition ? Expanded(flex: flex, child: this) : this;
}

extension AnimationEx on Animation<double> {
  Animation<double> withCurve(Curve curve) => CurvedAnimation(parent: this, curve: curve);
}

/// Extension methods for Map
extension MapEx<K, V> on Map<K, V> {
  V? firstNoneNull() => isEmpty ? null : values.firstWhereOrNull((e) => e != null);

  V? valueOrFirst(String? key, String? defKey, [V? defaultValue]) {
    return this[key] ?? this[defKey] ?? defaultValue;
  }

  Map<K, V> nonNull() {
    return {...this}..removeWhere((key, value) => value == null);
  }

  Map<K, V> removeNullAndEmpty() {
    return {...this}..removeWhere((k, v) => v == null || (v is String && v.isEmpty));
  }

  int parseInt(String key, [int fallBack = 0]) {
    final it = this[key];
    if (it == null) return fallBack;
    if (it is num) return it.toInt();
    if (it is String) return int.tryParse(it) ?? fallBack;
    return fallBack;
  }

  double parseDouble(String key, [double fallBack = 0.0]) {
    final it = this[key];
    if (it == null) return fallBack;
    if (it is num) return it.toDouble();
    if (it is String) return double.tryParse(it) ?? fallBack;
    return fallBack;
  }

  num parseNum(String key, [num fallBack = 0]) {
    final it = this[key];
    if (it == null) return fallBack;
    if (it is num) return it;
    if (it is String) return num.tryParse(it) ?? fallBack;
    return fallBack;
  }

  bool parseBool<T>(String key, [bool onNull = false]) {
    final it = this[key];
    if (it is bool) return it;
    if (it == null) return onNull;

    if (it == '1' || it == 1) return true;
    if (it == '0' || it == 0) return false;
    if (it is String) return bool.tryParse(it) ?? onNull;

    return onNull;
  }

  V? converter(K key, V Function(V value) converter, [V? defaultValue]) {
    final it = this[key];
    if (it == null) return defaultValue;
    if (it is Map && it.isEmpty) return defaultValue;
    if (it is List && it.isEmpty) return defaultValue;
    return converter(it);
  }

  V? notNullOrEmpty(K key) {
    final it = this[key];
    if (it == null) return null;
    if (it is String && it.isEmpty) return null;
    return it;
  }
}

extension FutureResEx<T> on Future<Response<T>> {
  Future<Response<T>> logData() {
    return doAndReturn(
      (r) {
        Logger.json(r.data, r.requestOptions.uri.path);

        final data = r.requestOptions.data;
        final body = {};

        if (data is FormData) {
          for (var field in data.fields) {
            body.addAll({field.key: field.value});
          }
          Logger.json(body, 'body of ${r.requestOptions.uri.path}');
        }
      },
    );
  }
}

extension FutureEx<T> on Future<T> {
  /// Do some task and return the value of the future
  Future<T> doAndReturn(void Function(T data) task) => then((r) {
        task(r);
        return r;
      });
}
