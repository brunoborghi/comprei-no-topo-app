import 'dart:typed_data';

final class AssetLogoImage {
  const AssetLogoImage({required this.bytes, required this.isSvg});

  final Uint8List bytes;
  final bool isSvg;
}

abstract interface class AssetLogos {
  AssetLogoImage? cached(String ticker);
  Future<AssetLogoImage?> load(String ticker);
  void reject(String ticker, AssetLogoImage image);
  void clear();
}
