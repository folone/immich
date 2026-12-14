import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/domain/models/exif.model.dart';
import 'package:immich_mobile/domain/utils/exposure_format.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/extensions/theme_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/presentation/pages/search/paginated_search.provider.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/sheet_tile.widget.dart';
import 'package:immich_mobile/providers/asset_viewer/asset_viewer.provider.dart';
import 'package:immich_mobile/repositories/asset_media.repository.dart';
import 'package:immich_mobile/routing/router.dart';
import 'package:immich_mobile/utils/bytes_units.dart';
import 'package:immich_mobile/utils/camera.utils.dart';

const _kSeparator = '  •  ';

class TechnicalDetails extends ConsumerWidget {
  final BaseAsset asset;
  final ExifInfo? exifInfo;

  const TechnicalDetails({super.key, required this.asset, this.exifInfo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exifInfo = this.exifInfo;
    final cameraTitle = _getCameraInfoTitle(exifInfo);
    final lensTitle = exifInfo?.lens != null && exifInfo!.lens!.isNotEmpty ? exifInfo.lens : null;
    final exposureSummary = exifInfo == null
        ? null
        : formatExposureSummary(
            iso: exifInfo.iso,
            focalLength: exifInfo.mm,
            exposureCompensation: exifInfo.exposureCompensation,
            fNumber: exifInfo.f,
            exposureTime: exifInfo.exposureTime,
          );
    final fileFormat = fileFormatLabel(asset.name);
    final secondaryStyle = context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceSecondary);

    return Column(
      children: [
        SheetTile(
          title: context.t.details,
          titleStyle: context.textTheme.labelLarge?.copyWith(color: context.colorScheme.onSurfaceSecondary),
        ),
        _buildFileInfoTile(
          context,
          ref,
          asset,
          exifInfo,
          trailing: cameraTitle == null ? _formatBadge(context, fileFormat) : null,
        ),
        if (cameraTitle != null) ...[
          const SizedBox(height: 16),
          SheetTile(
            title: cameraTitle,
            titleStyle: context.textTheme.labelLarge,
            leading: Icon(Icons.camera_alt_outlined, size: 24, color: context.textTheme.labelLarge?.color),
            trailing: _formatBadge(context, fileFormat),
            onTap: () => _openSearchProviderWithCameraDetails(context, ref, exifInfo!),
          ),
        ],
        if (lensTitle != null) ...[
          const SizedBox(height: 16),
          SheetTile(
            title: lensTitle,
            titleStyle: context.textTheme.labelLarge,
            leading: Icon(Icons.camera_outlined, size: 24, color: context.textTheme.labelLarge?.color),
          ),
        ],
        if (exposureSummary != null) ...[
          const SizedBox(height: 8),
          SheetTile(title: exposureSummary, titleStyle: secondaryStyle),
        ],
      ],
    );
  }

  Widget? _formatBadge(BuildContext context, String? label) {
    if (label == null) {
      return null;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: context.colorScheme.outline),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: Text(label, style: context.textTheme.labelSmall),
    );
  }

  void _openSearchProviderWithCameraDetails(BuildContext context, WidgetRef ref, ExifInfo exifInfo) {
    ref.invalidate(assetViewerProvider);
    ref.invalidate(paginatedSearchProvider);
    ref.read(searchPreFilterProvider.notifier)
      ..clear()
      ..setFilter(
        .new(
          people: {},
          location: const .new(),
          camera: .new(make: exifInfo.make, model: exifInfo.model),
          date: const .new(),
          display: const .new(isNotInAlbum: false, isArchive: false, isFavorite: false),
          rating: const .new(),
          mediaType: .other,
        ),
      );

    unawaited(context.navigateTo(const SearchRoute()));
  }

  Widget _buildFileInfoTile(
    BuildContext context,
    WidgetRef ref,
    BaseAsset asset,
    ExifInfo? exifInfo, {
    Widget? trailing,
  }) {
    final icon = Icon(
      asset.isImage ? Icons.image_outlined : Icons.videocam_outlined,
      size: 24,
      color: context.textTheme.labelLarge?.color,
    );
    final subtitle = _getFileInfo(asset, exifInfo);
    final subtitleStyle = context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceSecondary);

    if (asset is LocalAsset) {
      final assetMediaRepository = ref.read(assetMediaRepositoryProvider);
      return FutureBuilder<String?>(
        future: assetMediaRepository.getOriginalFilename(asset.id),
        builder: (context, snapshot) {
          return SheetTile(
            title: snapshot.data ?? asset.name,
            titleStyle: context.textTheme.labelLarge,
            leading: icon,
            trailing: trailing,
            subtitle: subtitle,
            subtitleStyle: subtitleStyle,
          );
        },
      );
    }

    return SheetTile(
      title: asset.name,
      titleStyle: context.textTheme.labelLarge,
      leading: icon,
      trailing: trailing,
      subtitle: subtitle,
      subtitleStyle: subtitleStyle,
    );
  }

  static String _getFileInfo(BaseAsset asset, ExifInfo? exifInfo) {
    final height = asset.height;
    final width = asset.width;
    final parts = <String>[
      ?formatMegapixels(width, height),
      if (width != null && height != null) '$width × $height',
      if (exifInfo?.fileSize != null) formatBytes(exifInfo!.fileSize!),
    ];
    return parts.join(_kSeparator);
  }

  static String? _getCameraInfoTitle(ExifInfo? exifInfo) {
    if (exifInfo == null) {
      return null;
    }
    return getCameraName(exifInfo.make, exifInfo.model);
  }
}
