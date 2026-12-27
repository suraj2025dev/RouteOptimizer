/// What a parcel label photo gives: the address text to search for, plus the recipient's name, phone and the
/// parcel's reference when they can be told apart. Pure logic; tested in test/label_parser_test.dart.
class LabelInfo {
  const LabelInfo({required this.addressLines, this.name, this.phone, this.reference});
  final List<String> addressLines;
  final String? name;
  final String? phone;
  final String? reference;

  String get addressText => addressLines.join(', ');

  /// What to search for, best first: the whole address, then without its last or first line. One stray line (a building
  /// name, a delivery note) is enough for the full text to find nothing.
  List<String> get searches => {
        addressText,
        if (addressLines.length > 1) ...[
          addressLines.sublist(0, addressLines.length - 1).join(', '),
          addressLines.sublist(1).join(', '),
        ],
      }.toList();

  Map<String, Object?> get stopFields => {
        'recipientName': ?name,
        'phone': ?phone,
        'referenceNumber': ?reference,
      };
}

class LabelParser {
  // Australian and Nepali phone numbers, with or without country code and spacing.
  static final _phone = RegExp(r'(?:\+?61[\s-]?|0)4\d{2}[\s-]?\d{3}[\s-]?\d{3}|(?:\+?61[\s-]?|0)[2378][\s-]?\d{4}[\s-]?\d{4}|(?:\+?977[\s-]?)?9[78]\d{8}|(?:\+?977[\s-]?)?0?1[\s-]?\d{7}');
  static final _toMarker = RegExp(r'^\s*(deliver\s*to|ship\s*to|to|recipient|consignee)\s*[:\-]?\s*', caseSensitive: false);
  static final _fromMarker = RegExp(r'^\s*(from|sender|return\s*address|shipper)\b', caseSensitive: false);
  static final _refLabel = RegExp(r'^\s*(ref|reference|tracking|track|order|awb|consignment|con\s*note|parcel\s*id)\b[^:]*[:#]?\s*(.*)$', caseSensitive: false);
  // Long letter+digit codes with no spaces look like tracking numbers / barcodes.
  static final _code = RegExp(r'^[A-Z0-9\-]{8,}$');
  static final _noise = RegExp(r'^\s*(phone|ph|mob|mobile|tel|weight|wt|kg|qty|pieces|date|page|fragile|handle with care|signature)\b', caseSensitive: false);
  static final _hasDigit = RegExp(r'\d');
  static final _streetWords = RegExp(
      r'\b(st|street|rd|road|ave|avenue|dr|drive|ct|court|pl|place|cres|crescent|hwy|highway|ln|lane|tce|terrace|pde|parade|blvd|way|cl|close|marg|chowk|tole|galli|path|nagar|ward|municipality|nsw|vic|qld|wa|sa|tas|act|nt|kathmandu|lalitpur|bhaktapur|pokhara)\b',
      caseSensitive: false);

  static LabelInfo parse(List<String> rawLines) {
    var lines = rawLines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    String? phone;
    for (final l in lines) {
      final m = _phone.firstMatch(l);
      if (m != null) {
        phone = m.group(0)!.replaceAll(RegExp(r'[\s-]'), '');
        break;
      }
    }

    String? reference;
    for (final l in lines) {
      final m = _refLabel.firstMatch(l);
      if (m != null && m.group(2)!.trim().isNotEmpty) {
        reference = m.group(2)!.trim();
        break;
      }
    }
    reference ??= lines.where((l) => _code.hasMatch(l) && _hasDigit.hasMatch(l) && RegExp('[A-Z]').hasMatch(l)).firstOrNull;

    // Prefer the block after a "To:" marker and before a "From:" marker.
    final toIdx = lines.indexWhere((l) => _toMarker.hasMatch(l));
    if (toIdx >= 0) {
      final rest = lines.sublist(toIdx);
      rest[0] = rest[0].replaceFirst(_toMarker, '');
      final end = rest.indexWhere((l) => _fromMarker.hasMatch(l), 1);
      lines = (end > 0 ? rest.sublist(0, end) : rest).where((l) => l.isNotEmpty).toList();
    } else {
      final fromIdx = lines.indexWhere((l) => _fromMarker.hasMatch(l));
      if (fromIdx >= 0) {
        // Skip the sender block: up to 4 lines after "From".
        lines = [...lines.sublist(0, fromIdx), ...lines.skip(fromIdx + 5)];
      }
    }

    final kept = lines
        .where((l) => !_noise.hasMatch(l) && !_refLabel.hasMatch(l) && !(_code.hasMatch(l) && _hasDigit.hasMatch(l)))
        .map((l) => phone == null ? l : l.replaceAll(_phone, '').trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // The name is the first line with no digits and no street words, if an address line follows it.
    String? name;
    final firstAddr = kept.indexWhere((l) => _hasDigit.hasMatch(l) || _streetWords.hasMatch(l));
    if (firstAddr > 0) {
      final candidate = kept[firstAddr - 1];
      if (candidate.split(' ').length <= 5) name = candidate;
    }
    final addressLines = firstAddr >= 0 ? kept.sublist(firstAddr).take(4) : kept.take(3);
    return LabelInfo(addressLines: addressLines.toList(), name: name, phone: phone, reference: reference);
  }
}
