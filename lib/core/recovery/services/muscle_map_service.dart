import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/anatomy_mesh_decoder.dart';

class MuscleMapService {
  static AnatomyMesh? _mesh;
  static Future<AnatomyMesh>? _loading;
  static bool _licensed = false;
  static const String _licensePackage = 'BodyParts3D';

  AnatomyMesh? get mesh => _mesh;

  static void registerLicense() {
    if (_licensed) return;
    _licensed = true;
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString(AppImages.anatomyAttribution);
      yield LicenseEntryWithLineBreaks(const [_licensePackage], text);
    });
  }

  Future<void> load() async {
    registerLicense();
    if (_mesh != null) return;
    final loading = _loading ??= _decode();
    try {
      _mesh = await loading;
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  static Future<AnatomyMesh> _decode() async {
    final data = await rootBundle.load(AppImages.anatomyModel);
    return AnatomyMeshDecoder.decode(data);
  }
}
