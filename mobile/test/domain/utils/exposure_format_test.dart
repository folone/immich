import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/domain/utils/exposure_format.dart';

void main() {
  group('exposure details', () {
    test('formats exposure compensation', () {
      expect(formatExposureValue(0), '0 ev');
      expect(formatExposureValue(-0.0), '0 ev');
      expect(formatExposureValue(0.04), '0 ev');
      expect(formatExposureValue(0.7), '+0.7 ev');
      expect(formatExposureValue(-1.3), '-1.3 ev');
      expect(formatExposureValue(1), '+1 ev');
      expect(formatExposureValue(-2), '-2 ev');
      expect(formatExposureValue(1 / 3), '+0.3 ev');
      expect(formatExposureValue(2 / 3), '+0.7 ev');
    });

    test('formats shutter speed as a fraction', () {
      expect(formatShutterSpeed('1/250'), '1/250 s');
      expect(formatShutterSpeed('0.004'), '1/250 s');
      expect(formatShutterSpeed('1/8000'), '1/8000 s');
      expect(formatShutterSpeed('0.5'), '1/2 s');
      expect(formatShutterSpeed('1/3'), '1/3 s');
      expect(formatShutterSpeed('2'), '2 s');
      expect(formatShutterSpeed('2.5'), '2.5 s');
      expect(formatShutterSpeed('100ms'), '1/10 s');
      expect(formatShutterSpeed('1/250 s'), '1/250 s');
      expect(formatShutterSpeed(null), isNull);
      expect(formatShutterSpeed(''), isNull);
      expect(formatShutterSpeed('bulb'), isNull);
    });

    test('formats aperture and focal length without trailing zeros', () {
      expect(formatAperture(2), 'f/2');
      expect(formatAperture(2.8), 'f/2.8');
      expect(formatAperture(null), isNull);
      expect(formatFocalLength(40), '40 mm');
      expect(formatFocalLength(4.38), '4.38 mm');
      expect(formatFocalLength(0), isNull);
    });

    test('joins the exposure row and hides missing values', () {
      expect(
        formatExposureSummary(iso: 2800, focalLength: 40, exposureCompensation: 0, fNumber: 2, exposureTime: '1/250'),
        'ISO 2800 | 40 mm | 0 ev | f/2 | 1/250 s',
      );
      expect(formatExposureSummary(iso: 100, exposureCompensation: -1.3), 'ISO 100 | -1.3 ev');
      expect(formatExposureSummary(), isNull);
    });

    test('labels file formats', () {
      expect(fileFormatLabel('IMG_0001.JPG'), 'JPEG');
      expect(fileFormatLabel('photo.heic'), 'HEIC');
      expect(fileFormatLabel('scan.dng'), 'DNG');
      expect(fileFormatLabel('clip.mp4'), 'MP4');
      expect(fileFormatLabel('notes.txt'), 'TXT');
      expect(fileFormatLabel('no-extension'), isNull);
      expect(fileFormatLabel('.hidden'), isNull);
      expect(formatMegapixels(6048, 4032), '24 MP');
      expect(formatMegapixels(10, 10), isNull);
    });
  });
}
