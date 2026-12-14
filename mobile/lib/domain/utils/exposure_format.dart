const _fileFormats = <String, String>{
  'jpg': 'JPEG',
  'jpeg': 'JPEG',
  'heic': 'HEIC',
  'heif': 'HEIC',
  'hif': 'HEIC',
  'png': 'PNG',
  'webp': 'WEBP',
  'gif': 'GIF',
  'tif': 'TIFF',
  'tiff': 'TIFF',
  'dng': 'DNG',
  'avif': 'AVIF',
  'jxl': 'JXL',
  'nef': 'NEF',
  'cr2': 'CR2',
  'cr3': 'CR3',
  'arw': 'ARW',
  'orf': 'ORF',
  'rw2': 'RW2',
  'raf': 'RAF',
  'raw': 'RAW',
  'mp4': 'MP4',
  'mov': 'MOV',
  'avi': 'AVI',
  'mkv': 'MKV',
  'webm': 'WEBM',
};

final _milliseconds = RegExp(r'^([+-]?\d+(?:\.\d+)?)\s*ms$');
final _rational = RegExp(r'^([+-]?\d+(?:\.\d+)?)\s*/\s*([+-]?\d+(?:\.\d+)?)$');

String _trimmed(double value, int decimals) {
  final factor = _pow10(decimals);
  final rounded = (value * factor).round() / factor;
  if (rounded == rounded.roundToDouble()) {
    return rounded.toInt().toString();
  }
  var text = rounded.toStringAsFixed(decimals);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  return text.endsWith('.') ? text.substring(0, text.length - 1) : text;
}

int _pow10(int decimals) {
  var factor = 1;
  for (var i = 0; i < decimals; i++) {
    factor *= 10;
  }
  return factor;
}

String? fileFormatLabel(String? fileName) {
  if (fileName == null || !fileName.contains('.')) {
    return null;
  }
  final extension = fileName.split('.').last.toLowerCase();
  if (extension.isEmpty || extension == fileName.toLowerCase()) {
    return null;
  }
  return _fileFormats[extension] ?? (extension.length <= 4 ? extension.toUpperCase() : null);
}

String formatExposureValue(double value) {
  final rounded = (value * 10).round() / 10;
  if (rounded == 0) {
    return '0 ev';
  }
  final body = _trimmed(rounded, 1);
  return rounded > 0 ? '+$body ev' : '$body ev';
}

double? parseExposureSeconds(String? value) {
  if (value == null) {
    return null;
  }
  final trimmedValue = value.trim().toLowerCase();
  if (trimmedValue.isEmpty) {
    return null;
  }
  final milliseconds = _milliseconds.firstMatch(trimmedValue);
  if (milliseconds != null) {
    final seconds = double.parse(milliseconds.group(1)!) / 1000;
    return seconds > 0 ? seconds : null;
  }

  final withoutUnit = trimmedValue.replaceFirst(RegExp(r'\s*s$'), '');
  final rational = _rational.firstMatch(withoutUnit);
  if (rational != null) {
    final denominator = double.parse(rational.group(2)!);
    if (denominator == 0) {
      return null;
    }
    final seconds = double.parse(rational.group(1)!) / denominator;
    return seconds > 0 && seconds.isFinite ? seconds : null;
  }

  final numeric = double.tryParse(withoutUnit);
  return numeric != null && numeric > 0 && numeric.isFinite ? numeric : null;
}

String? formatShutterSpeed(String? exposureTime) {
  final seconds = parseExposureSeconds(exposureTime);
  if (seconds == null) {
    return null;
  }
  if (seconds >= 1) {
    return '${_trimmed(seconds, 1)} s';
  }
  final denominator = (1 / seconds).round();
  if (denominator <= 0) {
    return null;
  }
  return '1/$denominator s';
}

String? formatAperture(double? fNumber) {
  if (fNumber == null || !fNumber.isFinite || fNumber <= 0) {
    return null;
  }
  return 'f/${_trimmed(fNumber, 1)}';
}

String? formatFocalLength(double? focalLength) {
  if (focalLength == null || !focalLength.isFinite || focalLength <= 0) {
    return null;
  }
  return '${_trimmed(focalLength, 2)} mm';
}

String? formatIso(int? iso) {
  if (iso == null || iso <= 0) {
    return null;
  }
  return 'ISO $iso';
}

String? formatMegapixels(int? width, int? height) {
  if (width == null || height == null || width <= 0 || height <= 0) {
    return null;
  }
  final megapixels = ((width * height) / 1000000).round();
  if (megapixels <= 0) {
    return null;
  }
  return '$megapixels MP';
}

String? formatExposureSummary({
  int? iso,
  double? focalLength,
  double? exposureCompensation,
  double? fNumber,
  String? exposureTime,
}) {
  final parts = <String>[
    ?formatIso(iso),
    ?formatFocalLength(focalLength),
    if (exposureCompensation != null) formatExposureValue(exposureCompensation),
    ?formatAperture(fNumber),
    ?formatShutterSpeed(exposureTime),
  ];
  if (parts.isEmpty) {
    return null;
  }
  return parts.join(' | ');
}
