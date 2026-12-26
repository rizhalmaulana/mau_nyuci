import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../constants/geo_constants.dart';
import '../data/address_repository.dart';
import 'app_colors.dart';
import 'app_fonts.dart';
import 'custom_snackbar.dart';
import 'map_picker_view.dart';

class CustomLocationPicker extends StatefulWidget {
  const CustomLocationPicker({super.key});

  @override
  State<CustomLocationPicker> createState() => _CustomLocationPickerState();
}

class _CustomLocationPickerState extends State<CustomLocationPicker> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _recentAddresses = [];
  bool _isLoading = false;
  bool _isSearching = false;
  Timer? _debounce;

  AddressRepository get _addressRepository {
    if (!Get.isRegistered<AddressRepository>()) {
      Get.put(AddressRepository());
    }
    return Get.find<AddressRepository>();
  }

  @override
  void initState() {
    super.initState();
    _loadRecentAddresses();
  }

  Future<void> _loadRecentAddresses() async {
    final list = await _addressRepository.getRecentAddresses();
    if (!mounted) return;
    setState(() {
      _recentAddresses = list;
    });
  }

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final dio = Dio();
      final response = await dio.get(
        '${GeoConstants.locationIqBaseUrl}/search.php',
        queryParameters: {
          'key': GeoConstants.locationIqApiKey,
          'q': query,
          'format': 'json',
          'limit': 5,
          'addressdetails': 1,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as List;
        if (!mounted) return;
        setState(() {
          _searchResults = data.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
      if (e is DioException && e.response?.statusCode == 429) {
        CustomSnackbar.showError('Mohon Maaf', 'Terlalu banyak pencarian, tunggu sebentar...');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Pastikan GPS aktif.
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        throw 'Layanan lokasi (GPS) belum aktif. Silakan aktifkan terlebih dahulu.';
      }

      // Pastikan izin lokasi tersedia.
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Izin akses lokasi ditolak.';
        }
      }
      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        throw 'Izin lokasi ditolak permanen. Silakan izinkan melalui pengaturan aplikasi perangkat Anda.';
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final address = await _reverseGeocode(position.latitude, position.longitude);

      await _addressRepository.saveAddress(
        address,
        position.latitude,
        position.longitude,
      );

      Get.back(result: {
        'address': address,
        'lat': position.latitude,
        'lng': position.longitude,
      });
    } catch (e) {
      String errMsg = 'Tidak dapat mendapatkan lokasi';
      if (e is String) errMsg = e;
      CustomSnackbar.showError(
        'Gagal Memuat Lokasi',
        errMsg,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _reverseGeocode(double lat, double lon) async {
    try {
      final dio = Dio();
      final response = await dio.get(
        '${GeoConstants.locationIqBaseUrl}/reverse.php',
        queryParameters: {
          'key': GeoConstants.locationIqApiKey,
          'lat': lat,
          'lon': lon,
          'format': 'json',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return data['display_name'] ?? 'Unknown location';
      }
    } on DioException catch (e) {
      debugPrint('Reverse geocode error: $e');
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown) {
        throw 'Koneksi internet diperlukan untuk memuat detail alamat terkini.';
      }
      if (e.response?.statusCode == 429) {
        throw 'Terlalu banyak permintaan (Tunggu Sebentar)';
      }
    } catch (e) {
      debugPrint('Reverse geocode unknown error: $e');
    }
    throw 'Gagal mendapatkan alamat dari koordinat';
  }

  void _selectAddress(Map<String, dynamic> address) async {
    final lat = double.tryParse(address['lat'].toString()) ?? 0.0;
    final lonStr = address['lon'] ?? address['lng'];
    final lon = double.tryParse(lonStr.toString()) ?? 0.0;
    final displayName = address['display_name'] ?? address['address'] ?? '';

    await _addressRepository.saveAddress(displayName, lat, lon);

    Get.back(result: {
      'address': displayName,
      'lat': lat,
      'lng': lon,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Pilih Lokasi',
                  style: AppFonts.fInterSubheadingSemibold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              decoration: InputDecoration(
                hintText: 'Cari alamat...',
                hintStyle: AppFonts.fInterBodySmallRegular.copyWith(
                  color: AppColors.textSecondary,
                ),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _searchResults = [];
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 1000), () {
                  _searchAddress(value);
                });
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _getCurrentLocation,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Berdasarkan Lokasi Saat Ini',
                      style: AppFonts.fInterBodySmallMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              final result = await Get.to(() => const MapPickerView());
              if (result != null) {
                _selectAddress(result);
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.map_outlined, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pilih Lewat Peta',
                      style: AppFonts.fInterBodySmallMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_searchResults.isNotEmpty)
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                ),
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final item = _searchResults[index];
                  return _buildAddressTile(
                    item['display_name'] ?? '',
                    item['lat']?.toString(),
                    item['lon']?.toString(),
                  );
                },
              ),
            )
          else if (_recentAddresses.isNotEmpty)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Riwayat Alamat',
                      style: AppFonts.fInterBodySmallMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: MediaQuery.of(context).padding.bottom + 16,
                      ),
                      itemCount: _recentAddresses.length,
                      itemBuilder: (context, index) {
                        final item = _recentAddresses[index];
                        return _buildAddressTile(
                          item['address'],
                          item['lat']?.toString(),
                          item['lng']?.toString(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: Center(
                child: Text(
                  'Cari alamat atau gunakan lokasi saat ini',
                  style: AppFonts.fInterBodySmallRegular.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddressTile(String displayName, String? lat, String? lon) {
    return GestureDetector(
      onTap: () {
        _selectAddress({
          'display_name': displayName,
          'lat': lat,
          'lon': lon,
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayName,
                style: AppFonts.fInterBodySmallRegular.copyWith(
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }
}
