import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Open-source map tiles from OpenStreetMap: free, no API key or account.
///
/// OSM's tile usage policy asks apps to identify themselves (the user agent
/// below), show the "© OpenStreetMap contributors" credit, and keep request
/// volume modest. If the app grows to heavy traffic, point [urlTemplate] at
/// a self-hosted or commercial OSM tile server; nothing else needs to change.
class OpenMapTiles {
  OpenMapTiles._();

  static const urlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgentPackageName = 'com.dsquare.freshcut';
  static const attribution = '© OpenStreetMap contributors';
  static const maxZoom = 19.0;

  /// Tile layer shared by every map. In dark mode the bright OSM tiles are
  /// inverted and dimmed so the map matches the dark theme.
  static TileLayer layer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TileLayer(
      urlTemplate: urlTemplate,
      userAgentPackageName: userAgentPackageName,
      maxZoom: maxZoom,
      tileBuilder: isDark ? darkModeTileBuilder : null,
    );
  }

  /// The credit OSM requires on every map.
  static const attributionWidget = RichAttributionWidget(
    attributions: [TextSourceAttribution(attribution, prependCopyright: false)],
  );
}
