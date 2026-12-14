import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/recovery/models/anatomy_body.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/anatomy_mesh_decoder.dart';

class MuscleMapService {
  MuscleMapService({ProfileService? profileService})
    : _profileService = profileService ?? ProfileService();

  final ProfileService _profileService;

  static final Map<AnatomyBody, AnatomyMesh> _meshes = {};
  static final Map<AnatomyBody, Future<AnatomyMesh>> _loading = {};
  static AnatomyBody? _body;
  static String? _bodyOwner;
  static final ValueNotifier<AnatomyMesh?> _current = ValueNotifier(null);
  static bool _licensed = false;
  static const String _licensePackage = 'BodyParts3D';

  AnatomyMesh? get mesh => _meshes[_body];

  static Listenable get changes => _current;

  static void _store(AnatomyBody body, AnatomyMesh mesh) {
    _meshes[body] = mesh;
    if (_body == body) _current.value = mesh;
  }

  static Future<void> useBiologicalSex(Object? biologicalSex) async {
    if (biologicalSex is! String) return;
    final body = _body = AnatomyBody.of(biologicalSex);
    final loading = _loading[body] ??= _decode(body);
    try {
      _store(body, await loading);
    } catch (e) {
      _loading.remove(body);
      debugPrint('MuscleMapService preload failed: $e');
    }
  }

  @visibleForTesting
  static void reset() {
    _meshes.clear();
    _loading.clear();
    _body = null;
    _bodyOwner = null;
    _current.value = null;
  }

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
    final body = await _resolveBody();
    final loading = _loading[body] ??= _decode(body);
    try {
      _store(body, await loading);
    } catch (_) {
      _loading.remove(body);
      rethrow;
    }
  }

  Future<AnatomyBody> _resolveBody() async {
    final owner = _profileService.userId;
    final known = _body;
    if (known != null && owner == _bodyOwner) return known;
    try {
      final account = await _profileService.loadAccount();
      _bodyOwner = owner;
      return _body = AnatomyBody.of(account.biologicalSex);
    } catch (e) {
      debugPrint('MuscleMapService body lookup failed: $e');
      return _body = known ?? AnatomyBody.male;
    }
  }

  static Future<AnatomyMesh> _decode(AnatomyBody body) async {
    final data = await rootBundle.load(body.asset);
    return AnatomyMeshDecoder.decode(data);
  }
}
