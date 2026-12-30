import 'dart:async';

import 'package:zeina/main.export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class AddressMapView extends StatefulWidget {
  const AddressMapView({super.key, required this.onLocationSelect});

  final Function(LatLng? latLng, String? address, String? cc) onLocationSelect;

  @override
  State<AddressMapView> createState() => AddressMapViewState();
}

class AddressMapViewState extends State<AddressMapView> {
  bool btLoad = false;
  // String address = '';
  String? country;

  /// Where the map opens before a place is chosen: Zagazig, the delivery area.
  static const _start = LatLng(30.5877, 31.5020);

  LatLng? current;
  final markerId = const MarkerId('self');
  final txCtrl = TextEditingController();

  final _controller = Completer<GoogleMapController>();

  @override
  void dispose() {
    txCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  /// Moves the pin to where the phone is. The map works without this: people
  /// who refuse the location permission tap the map or search instead.
  Future<void> getLocation() async {
    final location = Location();
    try {
      if (!await location.serviceEnabled() && !await location.requestService()) {
        Toaster.showError(TR.current.enableLocSer);
        return;
      }

      var permission = await location.hasPermission();
      if (permission == PermissionStatus.denied) permission = await location.requestPermission();
      if (permission != PermissionStatus.granted && permission != PermissionStatus.grantedLimited) {
        Toaster.showInfo(TR.current.msgSelectOnMap);
        return;
      }

      final loc = await location.getLocation().timeout(const Duration(seconds: 15));
      if (!mounted) return;
      await select(LatLng(loc.latitude, loc.longitude));
    } on Exception catch (_) {
      Toaster.showInfo(TR.current.msgSelectOnMap);
    }
  }

  /// Puts the pin on [latLng] and fills in its address when there is one.
  Future<void> select(LatLng latLng) async {
    setState(() => current = latLng);
    await animateToCurrent();
    await getAddressString(latLng);
  }

  Future<void> getAddressString(LatLng latlng) async {
    final LatLng(:latitude, :longitude) = latlng;
    // Addresses follow the app's language, not the phone's.
    final lang = Localizations.localeOf(context).languageCode;
    final geocoder = geo.Geocoding(locale: lang == 'ar' ? const Locale('ar', 'EG') : const Locale('en', 'US'));
    try {
      final loc = (await geocoder.placemarkFromCoordinates(latitude, longitude)).firstOrNull;
      // The page may be closed, or the pin moved again, while waiting.
      if (loc == null || !mounted || current != latlng) return;

      // Google often repeats the area and starts with a map code (HGQ2+VWG),
      // which means nothing to a courier.
      final mapCode = RegExp(r'^[A-Z0-9]{4,}\+[A-Z0-9]{2,}$');
      txCtrl.text = [loc.street, loc.subLocality, loc.locality, loc.country]
          .expand((e) => (e ?? '').split(RegExp('[,،]')))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty && !mapCode.hasMatch(e))
          .toSet()
          .join('، ');
      country = loc.isoCountryCode;
    } on Exception catch (_) {
      // No address for this point: the pin alone is enough.
    }
  }

  Future<void> searchAddress() async {
    final text = txCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      final loc = (await geo.Geocoding().locationFromAddress(text)).firstOrNull;
      if (!mounted) return;
      if (loc != null) {
        setState(() => current = LatLng(loc.latitude, loc.longitude));
        await animateToCurrent();
        return;
      }
    } on Exception catch (_) {
      // Shown below.
    }
    Toaster.showError(TR.current.address_not_found);
  }

  Future<void> animateToCurrent() async {
    if (current == null) return;
    final ctrl = await _controller.future;
    await ctrl.animateCamera(CameraUpdate.newLatLngZoom(current!, 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr.selectLocation),
        leading: IconButton(
          onPressed: () {
            if (current == null) {
              Toaster.showInfo(context.tr.msgSelectOnMap);
              return;
            }
            widget.onLocationSelect(current, txCtrl.text, country);
            context.nPop();
          },
          icon: const Icon(Icons.done_rounded),
        ),
        actions: [
          IconButton(
            onPressed: () => context.nPop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(target: current ?? _start, zoom: 13),
              onMapCreated: (controller) {
                _controller.complete(controller);
              },
              onTap: select,
              markers: {
                if (current != null)
                  Marker(
                    markerId: markerId,
                    position: current!,
                    flat: true,
                    draggable: true,
                    onDragEnd: select,
                  ),
              },
            ),
          ),
          Container(
            color: context.colors.surface,
            padding: defaultPaddingAll,
            width: context.width,
            child: Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: txCtrl,
                    decoration: InputDecoration(
                      alignLabelWithHint: true,
                      suffixIcon: IconButton(
                        onPressed: () => searchAddress(),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                ),
                const Gap(Insets.med),
                IconButton.filled(
                  onPressed: () async {
                    setState(() => btLoad = true);
                    await getLocation();
                    if (mounted) setState(() => btLoad = false);
                  },
                  icon: btLoad
                      ? SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(
                            color: context.colors.onPrimary,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.location_on),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
