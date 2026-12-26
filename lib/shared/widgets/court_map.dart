import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/court.dart';
import '../../core/theme/app_colors.dart';

/// OpenStreetMap with one pin per court. The only widget that knows which
/// map provider is used.
class CourtMap extends StatelessWidget {
  const CourtMap({
    super.key,
    required this.courts,
    required this.onSelect,
    this.selected,
  });

  final List<Court> courts;
  final Court? selected;
  final ValueChanged<Court> onSelect;

  static const _thammasatRangsit = LatLng(14.0705, 100.6030);

  @override
  Widget build(BuildContext context) {
    final points = [for (final c in courts) LatLng(c.lat, c.lng)];
    return FlutterMap(
      options: MapOptions(
        initialCenter: _thammasatRangsit,
        initialZoom: 15,
        initialCameraFit: points.isEmpty
            ? null
            : CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.all(56),
                maxZoom: 16,
              ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.synkronix.fit_buddy',
        ),
        MarkerLayer(
          markers: [
            for (final c in courts)
              Marker(
                point: LatLng(c.lat, c.lng),
                width: 48,
                height: 48,
                child: Semantics(
                  button: true,
                  label: c.name,
                  child: GestureDetector(
                    key: ValueKey('court-pin-${c.id}'),
                    onTap: () => onSelect(c),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.id == selected?.id
                            ? AppColors.lime
                            : AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(width: 2),
                      ),
                      child: Icon(c.sport.icon, color: AppColors.black),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // Required by the OpenStreetMap licence
        SimpleAttributionLayer(
          builder: (_) => const Text(
            '© OpenStreetMap contributors',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
