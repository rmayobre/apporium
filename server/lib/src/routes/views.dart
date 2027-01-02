import 'package:apporium_shared/apporium_shared.dart';

import '../accounts.dart';
import '../catalog/catalog.dart';
import '../catalog/community.dart';
import '../database.dart';
import 'common.dart';

const noSuchApp = Refused(404, 'not-found', 'No such app.');

/// Turns listings into what clients see, and hides private apps from those
/// who were not given them.
class Views {
  Views(this.catalog, this.community, this.publicUrl);

  final Catalog catalog;
  final Community community;

  /// The address people reach the server at.
  final Uri publicUrl;

  /// Whether the account may see a listing. The admin sees everything.
  Future<bool> maySee(Account? account, String listingId, bool private) async {
    if (!private) return true;
    if (account == null) return false;
    if (account.role == Role.admin.name) return true;
    return (await community.grantsOf(account.id)).contains(listingId);
  }

  /// The listing, if the account may see it. A hidden one answers like a
  /// missing one.
  Future<(Listing, Repository)> visible(Account? account, String id) async {
    final Listing listing;
    try {
      listing = await catalog.listing(id);
    } on Refused {
      throw noSuchApp;
    }
    final repository = await catalog.repositoryOf(listing);
    if (!await maySee(account, id, repository.private)) throw noSuchApp;
    return (listing, repository);
  }

  Future<List<(Listing, Repository)>> allVisible(Account? account) async {
    final repositories = <String, Repository>{};
    final result = <(Listing, Repository)>[];
    for (final listing in await catalog.listings()) {
      final repository = repositories[listing.repositoryId] ??= await catalog
          .repositoryOf(listing);
      if (await maySee(account, listing.id, repository.private)) {
        result.add((listing, repository));
      }
    }
    return result;
  }

  /// With [newestOnly], just the newest stable release and any pre-release
  /// after it, which is what an update check needs.
  Future<CatalogApp> app(
    Listing listing,
    Repository repository, {
    required bool newestOnly,
  }) async {
    final provider = (await catalog.providers()).firstWhere(
      (p) => p.id == repository.providerId,
    );
    var releases = [
      for (final r in await catalog.releasesOf(listing.id))
        if (r.heldFor.isEmpty) r,
    ];
    if (newestOnly) {
      final stable = releases.indexWhere((r) => !r.prerelease);
      if (stable >= 0) releases = releases.sublist(0, stable + 1);
    }
    final reason = listing.unsafeReason;

    String? address(Release release, ReleaseFile file) {
      // An unsafe app cannot be installed or updated.
      if (reason != null) return null;
      if (!repository.private) {
        return file.publicUrl.isEmpty ? file.url : file.publicUrl;
      }
      final base = '$publicUrl'.replaceFirst(RegExp(r'/$'), '');
      final query = Uri(
        queryParameters: {'tag': release.tag, 'file': file.name},
      ).query;
      return '$base$apiPrefix/apps/${listing.id}/download?$query';
    }

    return CatalogApp(
      id: listing.id,
      appId: listing.appId,
      name: listing.name,
      summary: listing.summary,
      description: listing.description,
      category: listing.category,
      iconUrl: listing.iconUrl,
      screenshots: listing.screenshots,
      webUrl: listing.liveUrl,
      repositoryUrl: '${provider.url}/${repository.path}',
      private: repository.private,
      unsafe: reason == null
          ? null
          : UnsafeMark(
              reason: reason,
              since: DateTime.parse(time(listing.unsafeSince!)),
            ),
      releases: [
        for (final release in releases)
          AppRelease(
            tag: release.tag,
            name: release.name,
            notes: release.notes,
            prerelease: release.prerelease,
            publishedAt: DateTime.parse(time(release.publishedAt)),
            files: [
              for (final file in await catalog.filesOf(listing.id, release.tag))
                AppFileInfo(
                  name: file.name,
                  url: address(release, file),
                  sha256: file.sha256,
                  size: file.size,
                  versionCode: file.versionCode,
                  versionName: file.versionName,
                  minSdk: file.minSdk,
                  targetSdk: file.targetSdk,
                  abis: file.abis,
                  permissions: file.permissions,
                  certificates: file.certificates,
                ),
            ],
          ),
      ],
    );
  }
}
