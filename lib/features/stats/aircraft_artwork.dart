/// Prefer existing model-specific artwork, then a representative from the same
/// aircraft family. This is presentation-only: collection keys and flight data
/// retain the recorded model. Unknown labels and conflicting brands do not match.
String? aircraftArtworkAssetFor(String type) {
  var model = _normalizeArtworkLabel(type);
  String? brand;
  for (final prefix in _artworkBrandPrefixes) {
    final match = prefix.pattern.firstMatch(model);
    if (match == null) continue;
    brand = prefix.brand;
    model = model.substring(match.end);
    break;
  }
  model = _compactArtworkModel(model)
      .replaceFirst(RegExp(r'(?:FAMILY|系列)$'), '');
  model = _artworkAliases[model] ?? model;
  final directMatch =
      _matchArtworkModel(model, brand) ??
      _matchArtworkKnownVariant(model, brand);
  if (directMatch != null) return directMatch;

  // Some records omit the manufacturer letter. Try only numeric-leading
  // labels, then let the existing exact/family model rules validate the whole
  // candidate. This keeps registrations and malformed suffixes unmatched.
  if (RegExp(r'^\d').hasMatch(model)) {
    for (final prefix in _artworkNumericPrefixes) {
      if (brand != null && brand != prefix.brand) continue;
      final candidate = '${prefix.letter}$model';
      final normalized = _artworkAliases[candidate] ?? candidate;
      final match =
          _matchArtworkModel(normalized, prefix.brand) ??
          _matchArtworkKnownVariant(normalized, prefix.brand);
      if (match != null) return match;
    }
  }
  return null;
}

String? _matchArtworkModel(String model, String? brand) {
  final exact = _exactArtwork[model];
  if (exact != null) {
    return brand == null || brand == exact.brand ? exact.asset : null;
  }
  for (final family in _artworkFamilies) {
    if ((brand == null || brand == family.brand) &&
        family.pattern.hasMatch(model)) {
      return family.asset;
    }
  }
  return null;
}

// Customer and engine suffixes often differ from the commonly marketed model
// (e.g. 737-8L9 or A350-941). Match only structurally plausible variants,
// keeping unrelated strings, registrations and incompatible brands unmatched.
String? _matchArtworkKnownVariant(String model, String? brand) {
  for (final family in _knownVariantFamilies) {
    if ((brand == null || brand == family.brand) &&
        family.pattern.hasMatch(model)) {
      return family.asset;
    }
  }
  return null;
}

final _knownVariantFamilies = [
  (
    brand: 'airbus',
    pattern: RegExp(r'^A330[89]\d{2}$'),
    asset: 'assets/images/aircraft/a330-900neo-side-right-v2.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A35010\d{2}$'),
    asset: 'assets/images/aircraft/a350-1000-side-right-v1.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A3808\d{2}$'),
    asset: 'assets/images/aircraft/a380-800-side-right-v1.webp',
  ),

  (
    brand: 'airbus',
    pattern: RegExp(r'^A330[23]\d{2}X?$'),
    asset: 'assets/images/aircraft/a330-family-side-right-v1.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A3509\d{2}$'),
    asset: 'assets/images/aircraft/a350-900-side-right-v3.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B737(?:[1-9]|[1-9][0-9A-Z]{2}(?:ER|WL)?)$'),
    asset: 'assets/images/aircraft/b737-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B747[1-4][0-9A-Z]{2}$'),
    asset: 'assets/images/aircraft/b747-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B757[23][0-9A-Z]{2}$'),
    asset: 'assets/images/aircraft/b757-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B767[234][0-9A-Z]{2}(?:ER)?$'),
    asset: 'assets/images/aircraft/b767-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B777[23][0-9A-Z]{2}(?:ER|LR)?$'),
    asset: 'assets/images/aircraft/b777-300er-side-right-v1.webp',
  ),
];

String _normalizeArtworkLabel(String label) {
  // Full-width input is common in Chinese airline records and OCR output.
  var model =
      String.fromCharCodes(
            label.runes.map(
              (rune) => rune >= 0xFF01 && rune <= 0xFF5E ? rune - 0xFEE0 : rune,
            ),
          )
          .trim()
          .toUpperCase()
          .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
          .replaceAll(RegExp(r'[－–—−]'), '-')
          .replaceAll('（', '(')
          .replaceAll('）', ')');
  final annotation = RegExp(r'\s*\(\s*([^()]*)\s*\)\s*$');
  while (true) {
    final match = annotation.firstMatch(model);
    if (match == null) break;
    final token = match.group(1)!.trim().replaceAll(RegExp(r'\s+'), '');
    if (_artworkAnnotations.contains(token)) {
      model = model.substring(0, match.start).trimRight();
      continue;
    }
    // N/NX are model suffixes, not disposable notes: preserve the neo
    // generation when a provider puts the suffix inside parentheses.
    if (const {'N', 'NX', 'X'}.contains(token)) {
      final base = model.substring(0, match.start).trimRight();
      model = _compactArtworkModel(base).endsWith(token) ? base : '$base$token';
    }
    break;
  }
  return model;
}

const _artworkAnnotations = {
  '大',
  '中',
  '小',
  '宽体',
  '窄体',
  '大型',
  '中型',
  '小型',
  '大型机',
  '中型机',
  '小型机',
  '宽体客机',
  '窄体客机',
  'WIDEBODY',
  'NARROWBODY',
  'SL',
  'SHARKLET',
  'SHARKLETS',
  'WL',
  'WINGLETS',
};

String _compactArtworkModel(String value) =>
    value.replaceAll(RegExp(r'[\s-]'), '');

const _artworkNumericPrefixes = [
  (brand: 'airbus', letter: 'A'),
  (brand: 'boeing', letter: 'B'),
  (brand: 'embraer', letter: 'E'),
  (brand: 'comac', letter: 'C'),
];

final _artworkBrandPrefixes = [
  (
    brand: 'airbus',
    pattern: RegExp(r'^(?:AIRBUS(?=\s|[A0-9])\s*|空中客车\s*|空客\s*)'),
  ),
  (brand: 'boeing', pattern: RegExp(r'^(?:BOEING(?=\s|[B0-9])\s*|波音\s*)')),
  (brand: 'embraer', pattern: RegExp(r'^(?:EMBRAER\s+|巴西航空工业\s*|巴航\s*)')),
  (brand: 'comac', pattern: RegExp(r'^(?:COMAC\s+|中国商飞\s*|商飞\s*)')),
];

final _exactArtwork = {
  for (final entry in _airbusArtwork.entries)
    _compactArtworkModel(entry.key): (brand: 'airbus', asset: entry.value),
  for (final entry in _boeingArtwork.entries)
    _compactArtworkModel(entry.key): (brand: 'boeing', asset: entry.value),
  for (final entry in _embraerArtwork.entries)
    _compactArtworkModel(entry.key): (brand: 'embraer', asset: entry.value),
};

// Common provider designators, plus the previous ARJ21 name. These aliases only
// choose artwork; they never rewrite or merge a user's recorded aircraft types.
const _artworkAliases = {
  'A19N': 'A319NEO',
  'A20N': 'A320NEO',
  'A21N': 'A321NEO',
  'BCS1': 'A220100',
  'BCS3': 'A220300',
  'CS100': 'A220100',
  'CS300': 'A220300',
  'A332': 'A330200',
  'A333': 'A330300',
  'A338': 'A330800',
  'A339': 'A330900NEO',
  'A359': 'A350900',
  'A35K': 'A3501000',
  'A388': 'A380800',
  'B738': 'B737800',
  'B739': 'B737900',
  'B37M': 'B737MAX7',
  'B38M': 'B737MAX8',
  'B39M': 'B737MAX9',
  'B744': 'B747400',
  'B748': 'B7478',
  'B752': 'B757200',
  'B753': 'B757300',
  'B762': 'B767200',
  'B763': 'B767300',
  'B764': 'B767400',
  'B77W': 'B777300ER',
  'B77L': 'B777200LR',
  'B772': 'B777200',
  'B773': 'B777300',
  'B788': 'B7878',
  'B789': 'B7879',
  'B78X': 'B78710',
  'E290': 'E190E2',
  'E295': 'E195E2',
  'ARJ21': 'C909',
  'ARJ21700': 'C909700',
  'ARJ21700ER': 'C909ER',
  'ARJ21700STD': 'C909STD',
};

final _artworkFamilies = [
  (
    brand: 'airbus',
    pattern: RegExp(r'^A220(?:100|300)?$'),
    asset: 'assets/images/aircraft/a220-family-side-right-v2.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A321(?:NEO(?:LR|XLR)?|N|[12]\d{2}NX?|LR|XLR)$'),
    asset: 'assets/images/aircraft/a321neo-side-right-v2.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A(?:319|320)(?:NEO|N|[12]\d{2}N)$'),
    asset: 'assets/images/aircraft/a320neo-family-side-right-v2.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A321(?:[12]\d{2}|CEO)?$'),
    asset: 'assets/images/aircraft/a321-family-side-right-v1.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A(?:318|319|320)(?:[12]\d{2}|CEO)?$'),
    asset: 'assets/images/aircraft/a320-family-side-right-v1.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A330(?:NEO|(?:800|900)(?:NEO)?)$'),
    asset: 'assets/images/aircraft/a330-900neo-side-right-v2.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A330(?:(?:200|300)(?:CEO)?|CEO)?$'),
    asset: 'assets/images/aircraft/a330-family-side-right-v1.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A350(?:900(?:ULR)?)?$'),
    asset: 'assets/images/aircraft/a350-900-side-right-v3.webp',
  ),
  (
    brand: 'airbus',
    pattern: RegExp(r'^A380(?:800)?$'),
    asset: 'assets/images/aircraft/a380-800-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B737MAX(?:[789]|10|8200)?$'),
    asset: 'assets/images/aircraft/b737-max-8-side-right-v2.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B737(?:NG|[678]00|900(?:ER)?)?$'),
    asset: 'assets/images/aircraft/b737-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B747(?:[1234]00|8(?:I|INTERCONTINENTAL)?)?$'),
    asset: 'assets/images/aircraft/b747-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B757(?:[23]00)?$'),
    asset: 'assets/images/aircraft/b757-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B767(?:[234]00(?:ER)?)?$'),
    asset: 'assets/images/aircraft/b767-family-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B777(?:200(?:ER|LR)?|300(?:ER)?)?$'),
    asset: 'assets/images/aircraft/b777-300er-side-right-v1.webp',
  ),
  (
    brand: 'boeing',
    pattern: RegExp(r'^B787(?:8|9|10)?$'),
    asset: 'assets/images/aircraft/b787-9-side-right-v1.webp',
  ),
  (
    brand: 'embraer',
    pattern: RegExp(r'^E(?:190|195)E2$'),
    asset: 'assets/images/aircraft/e190-e2-side-right-v1.webp',
  ),
  (
    brand: 'embraer',
    pattern: RegExp(r'^E(?:170|175|190|195)(?:E1|STD|LR|AR)?$'),
    asset: 'assets/images/aircraft/ejet-e1-family-side-right-v1.webp',
  ),
  (
    brand: 'comac',
    pattern: RegExp(r'^C919(?:100|STD|ER)?$'),
    asset: 'assets/images/aircraft/c919-family-side-right-v1.webp',
  ),
  (
    brand: 'comac',
    pattern: RegExp(r'^C909(?:700|STD|ER)?$'),
    asset: 'assets/images/aircraft/c909-family-side-right-v1.webp',
  ),
];

const _airbusArtwork = {
  'A320-200': 'assets/images/aircraft/a320-200-side-right-v2.webp',
  'A321LR': 'assets/images/aircraft/a321lr-side-right-v1.webp',
  'A321NEO': 'assets/images/aircraft/a321neo-side-right-v2.webp',
  'A330-300': 'assets/images/aircraft/a330-300-side-right-v1.webp',
  'A330-900NEO': 'assets/images/aircraft/a330-900neo-side-right-v2.webp',
  'A350-900': 'assets/images/aircraft/a350-900-side-right-v3.webp',
  'A350-1000': 'assets/images/aircraft/a350-1000-side-right-v1.webp',
  'A380-800': 'assets/images/aircraft/a380-800-side-right-v1.webp',
};

const _boeingArtwork = {
  'B737 MAX 8': 'assets/images/aircraft/b737-max-8-side-right-v2.webp',
  'B737 MAX 9': 'assets/images/aircraft/b737-max-9-side-right-v2.webp',
  'B737-800': 'assets/images/aircraft/b737-800-side-right-v2.webp',
  'B777-300ER': 'assets/images/aircraft/b777-300er-side-right-v1.webp',
  'B787-8': 'assets/images/aircraft/b787-8-side-right-v1.webp',
  'B787-10': 'assets/images/aircraft/b787-10-side-right-v1.webp',
  'B787-9': 'assets/images/aircraft/b787-9-side-right-v1.webp',
};

const _embraerArtwork = {
  'E190-E2': 'assets/images/aircraft/e190-e2-side-right-v1.webp',
};

String aircraftArtworkHeroTag(String key) => 'aircraft-exhibit-$key';
