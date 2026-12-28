enum ReleasePlatform { android, ios }

class MobileRelease {
  const MobileRelease._(this.storeUrl, this._version, this.buildNumber);

  final String? storeUrl;
  final List<int> _version;
  final int buildNumber;

  static String? _appleListing(Object? url) {
    if (url is! String ||
        !url.startsWith('https://apps.apple.com/') ||
        RegExp(r'[\s\\]').hasMatch(url)) {
      return null;
    }
    final uri = Uri.tryParse(url);
    final path = RegExp(r'^/(?:[a-z]{2}/)?app/(?:[^/]+/)?id[0-9]+/?$');
    return uri != null && path.hasMatch(uri.path) ? url : null;
  }

  static List<int>? _parseVersion(String version) {
    if (!RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) return null;
    final parts = version
        .split('.')
        .map(int.tryParse)
        .whereType<int>()
        .toList();
    return parts.length == 3 ? parts : null;
  }

  static MobileRelease? parse(ReleasePlatform platform, Object? data) {
    if (data
        case {
          'platform': String name,
          'version': String version,
          'build_number': int build,
        }
        when name == platform.name && build > 0) {
      final parts = _parseVersion(version);
      if (parts == null) return null;
      final url = data['app_store_url'];
      final storeUrl = switch (platform) {
        ReleasePlatform.android =>
          'https://play.google.com/store/apps/details?id=com.dco.dco_mobile',
        ReleasePlatform.ios => _appleListing(url),
      };
      return MobileRelease._(storeUrl, parts, build);
    }
    return null;
  }

  bool isNewerThan(String version, String build) {
    final installed = _parseVersion(version);
    if (installed == null) return false;
    for (var i = 0; i < installed.length; i++) {
      if (_version[i] != installed[i]) return _version[i] > installed[i];
    }
    final installedBuild = int.tryParse(build);
    return installedBuild != null && buildNumber > installedBuild;
  }
}
