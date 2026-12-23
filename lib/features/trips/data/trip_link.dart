class TripLink {
  const TripLink._(this.routeCode, this.date);

  final String routeCode;
  final DateTime date;

  static TripLink? parse(Uri uri) {
    if (uri.scheme != 'tdbshuttle' ||
        uri.authority != 'tripes' ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return null;
    }
    final params = uri.queryParametersAll;
    if (params['route']?.length != 1 || params['date']?.length != 1) {
      return null;
    }
    final code = params['route']!.single.toUpperCase();
    final raw = params['date']!.single;
    if (!RegExp(r'^[A-Z]{3}-[A-Z]{3}$').hasMatch(code) ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
      return null;
    }
    final date = DateTime.tryParse(raw);
    // DateTime normalizes invalid days, e.g. February 30, into the next month.
    if (date == null || date.toIso8601String().split('T').first != raw) {
      return null;
    }
    return TripLink._(code, date);
  }
}
