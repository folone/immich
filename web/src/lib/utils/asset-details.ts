const FILE_FORMATS: Record<string, string> = {
  jpg: 'JPEG',
  jpeg: 'JPEG',
  heic: 'HEIC',
  heif: 'HEIC',
  hif: 'HEIC',
  png: 'PNG',
  webp: 'WEBP',
  gif: 'GIF',
  tif: 'TIFF',
  tiff: 'TIFF',
  dng: 'DNG',
  avif: 'AVIF',
  jxl: 'JXL',
  nef: 'NEF',
  cr2: 'CR2',
  cr3: 'CR3',
  arw: 'ARW',
  orf: 'ORF',
  rw2: 'RW2',
  raf: 'RAF',
  raw: 'RAW',
  mp4: 'MP4',
  mov: 'MOV',
  avi: 'AVI',
  mkv: 'MKV',
  webm: 'WEBM',
};

const trimmed = (value: number, decimals: number) => String(Number(value.toFixed(decimals)));

export const fileFormatLabel = (fileName: string | null | undefined): string | undefined => {
  const extension = fileName?.split('.').pop()?.toLowerCase();
  if (!extension || extension === fileName?.toLowerCase() || !fileName?.includes('.')) {
    return undefined;
  }

  return FILE_FORMATS[extension] ?? (extension.length <= 4 ? extension.toUpperCase() : undefined);
};

export const formatExposureValue = (value: number): string => {
  const rounded = Number(value.toFixed(1));
  if (rounded === 0) {
    return '0 ev';
  }

  const body = trimmed(rounded, 1);
  return rounded > 0 ? `+${body} ev` : `${body} ev`;
};

const parseExposureSeconds = (value: string): number | undefined => {
  const trimmedValue = value.trim().toLowerCase();
  const milliseconds = /^([+-]?\d+(?:\.\d+)?)\s*ms$/.exec(trimmedValue);
  if (milliseconds) {
    const seconds = Number(milliseconds[1]) / 1000;
    return seconds > 0 && Number.isFinite(seconds) ? seconds : undefined;
  }

  const withoutUnit = trimmedValue.replace(/\s*s$/, '');
  const rational = /^([+-]?\d+(?:\.\d+)?)\s*\/\s*([+-]?\d+(?:\.\d+)?)$/.exec(withoutUnit);
  if (rational) {
    const denominator = Number(rational[2]);
    if (denominator === 0) {
      return undefined;
    }
    const seconds = Number(rational[1]) / denominator;
    return seconds > 0 && Number.isFinite(seconds) ? seconds : undefined;
  }

  const numeric = Number(withoutUnit);
  return numeric > 0 && Number.isFinite(numeric) ? numeric : undefined;
};

export const formatShutterSpeed = (exposureTime: string | null | undefined): string | undefined => {
  if (!exposureTime) {
    return undefined;
  }

  const seconds = parseExposureSeconds(exposureTime);
  if (seconds === undefined) {
    return undefined;
  }

  if (seconds >= 1) {
    return `${trimmed(seconds, 1)} s`;
  }

  const denominator = Math.round(1 / seconds);
  if (!Number.isFinite(denominator) || denominator <= 0) {
    return undefined;
  }

  return `1/${denominator} s`;
};

export const formatAperture = (fNumber: number | null | undefined): string | undefined => {
  if (fNumber === null || fNumber === undefined || !Number.isFinite(fNumber) || fNumber <= 0) {
    return undefined;
  }

  return `f/${trimmed(fNumber, 1)}`;
};

export const formatFocalLength = (focalLength: number | null | undefined): string | undefined => {
  if (focalLength === null || focalLength === undefined || !Number.isFinite(focalLength) || focalLength <= 0) {
    return undefined;
  }

  return `${trimmed(focalLength, 2)} mm`;
};

export const formatIso = (iso: number | null | undefined): string | undefined => {
  if (iso === null || iso === undefined || !Number.isFinite(iso) || iso <= 0) {
    return undefined;
  }

  return `ISO ${Math.round(iso)}`;
};

export const formatExposureSummary = (
  exif:
    | {
        iso?: number | null;
        focalLength?: number | null;
        exposureCompensation?: number | null;
        fNumber?: number | null;
        exposureTime?: string | null;
      }
    | null
    | undefined,
): string | undefined => {
  if (!exif) {
    return undefined;
  }

  const parts = [
    formatIso(exif.iso),
    formatFocalLength(exif.focalLength),
    exif.exposureCompensation === null || exif.exposureCompensation === undefined
      ? undefined
      : formatExposureValue(exif.exposureCompensation),
    formatAperture(exif.fNumber),
    formatShutterSpeed(exif.exposureTime),
  ].filter((part): part is string => part !== undefined);

  return parts.length > 0 ? parts.join(' | ') : undefined;
};
