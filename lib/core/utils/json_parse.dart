/// Safe JSON value parsers — handle String / int / double / null gracefully.
/// Use these instead of direct `as int` casts when the API may return
/// numeric values as strings (common in Laravel/PHP backends).

/// Safely converts [v] to [int]. Accepts int, double, or String.
int parseInt(dynamic v, [int fallback = 0]) {
  if (v == null)    return fallback;
  if (v is int)     return v;
  if (v is double)  return v.toInt();
  if (v is String)  return int.tryParse(v) ?? fallback;
  return fallback;
}

/// Safely converts [v] to [int?]. Returns null if value is null or unparseable.
int? parseIntNullable(dynamic v) {
  if (v == null)    return null;
  if (v is int)     return v;
  if (v is double)  return v.toInt();
  if (v is String)  return int.tryParse(v);
  return null;
}

/// Safely converts [v] to [double].
double parseDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null)    return fallback;
  if (v is double)  return v;
  if (v is int)     return v.toDouble();
  if (v is String)  return double.tryParse(v) ?? fallback;
  return fallback;
}

/// Safely converts [v] to [String] (calls toString on non-null values).
String parseString(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

/// Safely converts [v] to [bool].
bool parseBool(dynamic v, [bool fallback = false]) {
  if (v == null)    return fallback;
  if (v is bool)    return v;
  if (v is int)     return v != 0;
  if (v is String)  return v == 'true' || v == '1';
  return fallback;
}
