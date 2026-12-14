import {
  fileFormatLabel,
  formatAperture,
  formatExposureSummary,
  formatExposureValue,
  formatFocalLength,
  formatShutterSpeed,
} from '#lib/utils/asset-details.ts';

describe('exposure details', () => {
  it.each([
    [0, '0 ev'],
    [-0, '0 ev'],
    [0.04, '0 ev'],
    [0.7, '+0.7 ev'],
    [-1.3, '-1.3 ev'],
    [1, '+1 ev'],
    [-2, '-2 ev'],
    [1 / 3, '+0.3 ev'],
    [2 / 3, '+0.7 ev'],
  ])('formats %s EV as %s', (value, expected) => {
    expect(formatExposureValue(value)).toBe(expected);
  });

  it.each([
    ['1/250', '1/250 s'],
    ['0.004', '1/250 s'],
    ['1/8000', '1/8000 s'],
    ['0.5', '1/2 s'],
    ['1/3', '1/3 s'],
    ['2', '2 s'],
    ['2.5', '2.5 s'],
    ['100ms', '1/10 s'],
    ['1/250 s', '1/250 s'],
    [null, undefined],
    ['', undefined],
    ['bulb', undefined],
  ])('formats shutter speed %s as %s', (value, expected) => {
    expect(formatShutterSpeed(value)).toBe(expected);
  });

  it('formats aperture and focal length without trailing zeros', () => {
    expect(formatAperture(2)).toBe('f/2');
    expect(formatAperture(2.8)).toBe('f/2.8');
    expect(formatAperture(null)).toBeUndefined();
    expect(formatFocalLength(40)).toBe('40 mm');
    expect(formatFocalLength(4.38)).toBe('4.38 mm');
    expect(formatFocalLength(0)).toBeUndefined();
  });

  it('joins the exposure row and hides missing values', () => {
    expect(
      formatExposureSummary({
        iso: 2800,
        focalLength: 40,
        exposureCompensation: 0,
        fNumber: 2,
        exposureTime: '1/250',
      }),
    ).toBe('ISO 2800 | 40 mm | 0 ev | f/2 | 1/250 s');

    expect(formatExposureSummary({ iso: 100, exposureCompensation: -1.3 })).toBe('ISO 100 | -1.3 ev');
    expect(formatExposureSummary({})).toBeUndefined();
    expect(formatExposureSummary(null)).toBeUndefined();
  });

  it.each([
    ['IMG_0001.JPG', 'JPEG'],
    ['photo.heic', 'HEIC'],
    ['scan.dng', 'DNG'],
    ['clip.mp4', 'MP4'],
    ['notes.txt', 'TXT'],
    ['no-extension', undefined],
    ['.hidden', undefined],
  ])('labels %s as %s', (fileName, expected) => {
    expect(fileFormatLabel(fileName)).toBe(expected);
  });
});
