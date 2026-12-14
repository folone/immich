import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/domain/models/asset/base_asset.model.dart';
import 'package:immich_mobile/domain/models/exif.model.dart';
import 'package:immich_mobile/presentation/widgets/asset_viewer/asset_details/technical_details.widget.dart';

import '../../../widget_tester_extensions.dart';

void main() {
  final asset = RemoteAsset(
    id: 'asset-1',
    name: 'ZF_0001.JPG',
    ownerId: 'user-1',
    checksum: 'abc',
    type: AssetType.image,
    createdAt: DateTime.utc(2024, 6, 1),
    updatedAt: DateTime.utc(2024, 6, 1),
    width: 6048,
    height: 4032,
    isEdited: false,
  );

  testWidgets('shows the exposure row, file format, and megapixels', (tester) async {
    await tester.pumpConsumerWidget(
      TechnicalDetails(
        asset: asset,
        exifInfo: const ExifInfo(
          make: 'NIKON CORPORATION',
          model: 'NIKON Z f',
          lens: 'NIKKOR Z 40mm f/2',
          iso: 2800,
          mm: 40,
          f: 2,
          exposureSeconds: 1 / 250,
          exposureCompensation: 0,
          fileSize: 7300000,
        ),
      ),
    );

    expect(find.text('NIKON Z f'), findsOneWidget);
    expect(find.text('JPEG'), findsOneWidget);
    expect(find.text('NIKKOR Z 40mm f/2'), findsOneWidget);
    expect(find.textContaining('24 MP'), findsOneWidget);
    expect(find.textContaining('6048 × 4032'), findsOneWidget);
    expect(find.text('ISO 2800 | 40 mm | 0 ev | f/2 | 1/250 s'), findsOneWidget);
  });

  testWidgets('hides exposure values that are missing', (tester) async {
    await tester.pumpConsumerWidget(
      TechnicalDetails(
        asset: asset.copyWith(name: 'scan.png'),
        exifInfo: const ExifInfo(make: 'Flatbed', exposureCompensation: 0.7),
      ),
    );

    expect(find.text('PNG'), findsOneWidget);
    expect(find.text('+0.7 ev'), findsOneWidget);
    expect(find.textContaining('ISO'), findsNothing);
    expect(find.textContaining('mm'), findsNothing);
  });
}
