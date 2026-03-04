// lib/features/tree_capture/screens/capture_tree_screen.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/services/api_client.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/tree_provider.dart';
import '../../../core/services/notification_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/tree_model.dart';
import '../../../data/local/db_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';


class CaptureTreeScreen extends StatefulWidget {
  const CaptureTreeScreen({super.key});

  @override
  State<CaptureTreeScreen> createState() => _CaptureTreeScreenState();
}

class _CaptureTreeScreenState extends State<CaptureTreeScreen>
    with TickerProviderStateMixin {
  // Backend logic - unchanged
  final _formKey = GlobalKey<FormState>();
  final _speciesCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // ✅ NEW: Additional required controllers for backend
  final _diameterCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _locationNameCtrl = TextEditingController();
  String _selectedHealth = 'good'; // Default health status

  XFile? _imageFile;
  Position? _position;
  bool _saving = false;

  final MapController _mapController = MapController();
  LatLng? _pickedLatLng;
  double _zoom = 18.0;
  LatLng _mapCenter = const LatLng(20.5937, 78.9629);

  // Animation controllers for enhanced UI
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _determinePosition();

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.elasticOut));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _determinePosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return;
        }
      }

      // 1) Try last known location
      Position? pos = await Geolocator.getLastKnownPosition();

      // 2) If none, get a fresh fix
      pos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (pos == null) return; // extra safety

      final latLng = LatLng(pos.latitude, pos.longitude);

      setState(() {
        _position = pos;
        _pickedLatLng = latLng;
        _mapCenter = latLng;
      });

      _mapController.move(_mapCenter, _zoom);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location: $e')),
      );
    }
  }

  Future<void> _goToDeviceLocation() async {
    try {
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (pos == null) return;

      final loc = LatLng(pos.latitude, pos.longitude);

      setState(() {
        _position = pos;
        _pickedLatLng = loc;
        _mapCenter = loc;
        _zoom = 18.0;
      });

      _mapController.move(loc, _zoom);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to get location: $e")),
      );
    }
  }





  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (img != null) setState(() => _imageFile = img);
  }

  Future<void> _save() async {
    print('🔸 _save() called');
  if (!_formKey.currentState!.validate()) return;
  if (_imageFile == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📷 Please take a photo first')),
    );
    return;
  }
  if (_pickedLatLng == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📍 Location not available')),
    );
    return;
  }

  setState(() => _saving = true);
  final auth = context.read<AuthProvider>();

  if (!await auth.ensureValidToken()) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.timer_off, color: Colors.white),
            SizedBox(width: 8),
            Text('🔐 Session expired. Please login again.'),
          ],
        ),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: 'LOGIN',
          textColor: Colors.white,
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed('/login'),
        ),
      ),
    );
    if (mounted) setState(() => _saving = false);
    return;
  }

  final tree = TreeModel(
    species: _speciesCtrl.text.trim(),
    age: _ageCtrl.text.trim(),
    condition: _conditionCtrl.text.trim(),
    notes: _notesCtrl.text.trim(),
    latitude: _pickedLatLng!.latitude,
    longitude: _pickedLatLng!.longitude,
    photoPath: _imageFile!.path,
    userId: auth.userId,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    status: SyncStatus.pending, // default
  );
  print('🪵 New tree before network check: status=${tree.status}');

  try {
    // 🔌 NEW: offline short‑circuit
    final connectivity = await Connectivity().checkConnectivity();
    print('🌐 Connectivity result: $connectivity');
    final isOffline = connectivity == ConnectivityResult.none;

    if (isOffline) {
      print('📴 OFFLINE BRANCH: saving as pending');
      tree.status = SyncStatus.pending;
      await context.read<TreeProvider>().addTree(tree);
      print('📴 OFFLINE BRANCH: saved, returning');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📱 Offline: tree saved locally as pending'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.of(context).pop();
      }
      return;
    }

    print('🌐 ONLINE BRANCH: calling uploadTreeWithExtras');
    // 🌐 Online path: try to upload
    final apiClient = ApiClient();
    final response = await apiClient.uploadTreeWithExtras(
      tree: tree,
      health: _selectedHealth,
      diameter: _diameterCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_diameterCtrl.text.trim()),
      height: _heightCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_heightCtrl.text.trim()),
      locationName: _locationNameCtrl.text.trim().isEmpty
          ? null
          : _locationNameCtrl.text.trim(),
    );

    String? serverId;
    if (response.containsKey('tree_id')) {
      serverId = response['tree_id']?.toString();
    }

    if (serverId != null) {
      // ✅ SUCCESS: synced
      tree.serverId = serverId;
      tree.status = SyncStatus.synced;
      await DBHelper.instance.insertTree(tree);
      await context.read<TreeProvider>().refresh();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Tree synced successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
        return;
      }
    } else {
      // Server responded without ID → pending
      tree.status = SyncStatus.pending;
      await context.read<TreeProvider>().addTree(tree);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Tree saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  } catch (e) {
    print('💥 Upload failed: $e');

    // ALWAYS save locally as pending on ANY error
    try {
      tree.status = SyncStatus.pending;
      await context.read<TreeProvider>().addTree(tree);

      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('401')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text('🔐 Session expired'),
                Text('Tree saved locally.'),
              ],
            ),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'LOGIN',
              textColor: Colors.white,
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed('/login'),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📱 Saved locally - will sync later'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (dbError) {
      print('💥 Local save failed: $dbError');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Save failed: $dbError')),
      );
    }

    if (mounted) Navigator.of(context).pop();
  } finally {
    if (mounted) setState(() => _saving = false);
  }
}




  @override
  void dispose() {
    _speciesCtrl.dispose();
    _ageCtrl.dispose();
    _conditionCtrl.dispose();
    _notesCtrl.dispose();
    _diameterCtrl.dispose();
    _heightCtrl.dispose();
    _locationNameCtrl.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ✅ Keep all your existing UI methods exactly the same until _buildFormSection
  @override
  Widget build(BuildContext context) {
    final lat = _pickedLatLng?.latitude.toStringAsFixed(6) ?? 'loading...';
    final lng = _pickedLatLng?.longitude.toStringAsFixed(6) ?? 'loading...';

    final markers = <Marker>[
      if (_pickedLatLng != null)
        Marker(
          point: _pickedLatLng!,
          width: 44,
          height: 44,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.4),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.location_on,
              size: 24,
              color: AppColors.white,
            ),
          ),
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: _buildModernAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLocationSection(lat, lng, markers),
                const SizedBox(height: 24),
                _buildCameraSection(),
                const SizedBox(height: 24),
                _buildFormSection(), // ✅ This will be enhanced with new fields
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Keep all your existing UI builder methods exactly the same
  PreferredSizeWidget _buildModernAppBar() {
    // ... your existing _buildModernAppBar code (unchanged)
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                const Icon(Icons.camera_alt, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Capture Tree',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _position != null ? Icons.gps_fixed : Icons.gps_not_fixed,
                color: _position != null
                    ? AppColors.white
                    : AppColors.white.withOpacity(0.7),
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                _position != null ? 'GPS Ready' : 'GPS Finding...',
                style: TextStyle(
                  color: AppColors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection(String lat, String lng, List<Marker> markers) {
    // ... your existing _buildLocationSection code (unchanged)
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tree Location',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap on map to adjust position',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildLocationButton(),
              ],
            ),
          ),
          Container(
            height: 240,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _pickedLatLng ?? _mapCenter,
                  initialZoom: _zoom,
                  onTap: (tapPos, point) {
                    setState(() {
                      _pickedLatLng = LatLng(point.latitude, point.longitude);
                      _mapCenter = _pickedLatLng!;
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: "com.example.geo_tagging",
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.place,
                    color: AppColors.primaryGreen, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coordinates',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '$lat, $lng',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _goToDeviceLocation,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(
              Icons.my_location,
              color: AppColors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCameraSection() {
    // ... your existing _buildCameraSection code (unchanged)
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    color: AppColors.info,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tree Photo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Capture a clear image of the tree',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.grey300,
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child: _imageFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(_imageFile!.path),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.grey300,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_a_photo,
                            size: 32,
                            color: AppColors.grey600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No photo taken yet',
                          style: TextStyle(
                            color: AppColors.grey600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          Container(
            margin: const EdgeInsets.all(20),
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.info, AppColors.info.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.camera_alt,
                  color: AppColors.white, size: 22),
              label: Text(
                _imageFile != null ? 'Retake Photo' : 'Take Photo',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ ENHANCED: Form section with additional fields
  Widget _buildFormSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.description,
                      color: AppColors.primaryGreen,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tree Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Fill in the tree information',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ✅ Required fields
              _buildModernTextField(_speciesCtrl, "Tree Species *", Icons.eco,
                  "e.g., Oak, Pine, Maple"),
              const SizedBox(height: 16),

              _buildModernTextField(
                  _ageCtrl, "Age (approximate)", Icons.timelapse, "e.g., 5",
                  isRequired: false),
              const SizedBox(height: 16),

              _buildModernTextField(_conditionCtrl, "Condition",
                  Icons.health_and_safety, "Good, Fair, or Poor",
                  isRequired: false),
              const SizedBox(height: 16),

              // ✅ NEW: Health status dropdown
              _buildHealthDropdown(),
              const SizedBox(height: 16),

              // ✅ NEW: Optional measurement fields
              Row(
                children: [
                  Expanded(
                    child: _buildModernTextField(_diameterCtrl, "Diameter (cm)",
                        Icons.straighten, "e.g., 25.5",
                        isRequired: false),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildModernTextField(
                        _heightCtrl, "Height (m)", Icons.height, "e.g., 15.0",
                        isRequired: false),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ✅ NEW: Location name field
              _buildModernTextField(_locationNameCtrl, "Location Name",
                  Icons.place, "e.g., Central Park, Main Street",
                  isRequired: false),
              const SizedBox(height: 16),

              _buildModernTextField(_notesCtrl, "Additional Notes", Icons.note,
                  "Optional observations",
                  maxLines: 3, isRequired: false),

              const SizedBox(height: 32),

              // Save button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save,
                          color: AppColors.white, size: 22),
                  label: Text(
                    _saving ? "Saving Tree..." : "Save Tree Data",
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ NEW: Health dropdown widget
  Widget _buildHealthDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Health Status *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedHealth,
            decoration: InputDecoration(
              hintText: 'Select health status',
              hintStyle: TextStyle(color: AppColors.grey600, fontSize: 14),
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.favorite,
                    color: AppColors.primaryGreen, size: 20),
              ),
              filled: true,
              fillColor: AppColors.grey100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primaryGreen, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            items: const [
              DropdownMenuItem(value: 'good', child: Text('Good')),
              DropdownMenuItem(value: 'average', child: Text('Average')),
              DropdownMenuItem(value: 'poor', child: Text('Poor')),
              DropdownMenuItem(value: 'dead', child: Text('Dead')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedHealth = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildModernTextField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    String hint, {
    int maxLines = 1,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: (label.contains('Diameter') || label.contains('Height'))
              ? TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          validator: (v) => (isRequired && (v == null || v.isEmpty))
              ? 'This field is required'
              : null,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.black,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.grey600,
              fontSize: 14,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primaryGreen, size: 20),
            ),
            filled: true,
            fillColor: AppColors.grey100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primaryGreen, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 1),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}
