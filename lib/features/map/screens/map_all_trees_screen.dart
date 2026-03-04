//tanishk:map backend integrated
// lib/features/map/screens/map_all_trees_screen.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/services/tree_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/tree_model.dart';
import '../../tree_list/screens/tree_detail_screen.dart';
import '../../tree_capture/screens/capture_tree_screen.dart';

class MapAllTreesScreen extends StatefulWidget {
  const MapAllTreesScreen({super.key});

  @override
  State<MapAllTreesScreen> createState() => _MapAllTreesScreenState();
}

class _MapAllTreesScreenState extends State<MapAllTreesScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  double _zoom = 13.0;
  LatLng _currentCenter = const LatLng(20.5937, 78.9629);

  // Backend logic - unchanged
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  List<TreeModel> _treeResults = [];
  List<Map<String, dynamic>> _placeResults = [];
  Timer? _debounce;

  TreeModel? _selectedTree;
  AnimationController? _animCtr;
  Animation<Offset>? _slideAnim;
  Animation<double>? _fadeAnim;

  LatLng? _deviceLocation;
  StreamSubscription<Position>? _positionStreamSub;

  // Enhanced UI features - All nullable with proper initialization
  AnimationController? _fabController;
  AnimationController? _panelController;
  Animation<double>? _fabAnimation;
  Animation<double>? _panelAnimation;

  // UI State - Organized
  String _activePanel =
      'none'; // 'filters', 'stats', 'tools', 'weather', 'measure', 'route', 'analytics'
  String _selectedFilter = 'All';
  String _mapStyle = 'Standard';

  // Advanced Features
  bool _showHeatmap = false;
  bool _showRouteOptimization = false;
  bool _showWeatherOverlay = false;
  bool _showCarbonFootprint = false;
  bool _measurementMode = false;

  // Analytics & Data
  String _selectedAnalysis = 'None';
  List<LatLng> _surveyRoute = [];
  Map<String, dynamic>? _weatherData;

  // Measurement Tools
  String _measurementType = 'distance';
  List<LatLng> _measurementPoints = [];
  double _totalArea = 0.0;
  double _totalDistance = 0.0;

  // Initialization flag
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAnimations();
      _initializeBackendLogic();
    });
  }

  void _initializeAnimations() {
    try {
      // Tree selection animations
      _animCtr = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
      );

      if (_animCtr != null) {
        _slideAnim = Tween<Offset>(
                begin: const Offset(0, 0.12), end: Offset.zero)
            .animate(CurvedAnimation(parent: _animCtr!, curve: Curves.easeOut));
        _fadeAnim = CurvedAnimation(parent: _animCtr!, curve: Curves.easeOut);
      }

      // Panel animations
      _fabController = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );

      _panelController = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );

      if (_fabController != null) {
        _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _fabController!, curve: Curves.elasticOut),
        );
      }

      if (_panelController != null) {
        _panelAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _panelController!, curve: Curves.easeInOut),
        );
      }

      // Start animations safely
      _fabController?.forward();

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Animation initialization error: $e');
      // Fallback - set initialized to true even if animations fail
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _initializeBackendLogic() {
    _searchCtrl.addListener(() {
      if (context.mounted) {
        _onSearchChanged(_searchCtrl.text, context.read<TreeProvider>().trees);
      }
    });

    context.read<TreeProvider>().fetchMyTrees(); //Atharwa,tanishk

    _positionStreamSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((pos) {
      if (pos != null && mounted) {
        setState(() => _deviceLocation = LatLng(pos.latitude, pos.longitude));
      }
    });

    // Initialize data
    _fetchWeatherData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _animCtr?.dispose();
    _searchCtrl.dispose();
    _positionStreamSub?.cancel();
    _fabController?.dispose();
    _panelController?.dispose();
    super.dispose();
  }

  // Backend functions - unchanged
  Future<List<Map<String, dynamic>>> _fetchPlaceSuggestions(String q) async {
    if (q.trim().isEmpty) return [];
    try {
      final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeQueryComponent(q)}&format=json&addressdetails=1&limit=6');
      final resp =
          await http.get(uri, headers: {'User-Agent': 'geo_tagging_app/1.0'});
      if (resp.statusCode == 200) {
        final List data = jsonDecode(resp.body) as List;
        return data.map((item) {
          return {
            'display_name': item['display_name'],
            'lat': double.tryParse(item['lat']?.toString() ?? '') ?? 0.0,
            'lon': double.tryParse(item['lon']?.toString() ?? '') ?? 0.0,
          };
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  void _onSearchChanged(String v, List<TreeModel> allTrees) {
    _debounce?.cancel();
    if (mounted) {
      setState(() {
        _query = v;
        if (v.trim().isEmpty) {
          _treeResults = [];
        } else {
          final q = v.toLowerCase();
          _treeResults = allTrees.where((t) {
            return (t.species.toLowerCase().contains(q) ||
                t.condition.toLowerCase().contains(q) ||
                t.notes.toLowerCase().contains(q));
          }).toList();
        }
      });

      if (v.trim().length > 1) {
        _debounce = Timer(const Duration(milliseconds: 400), () async {
          final places = await _fetchPlaceSuggestions(v.trim());
          if (mounted) setState(() => _placeResults = places);
        });
      } else {
        setState(() => _placeResults = []);
      }
    }
  }

  void _openTree(TreeModel t) {
    if (mounted) {
      setState(() => _selectedTree = t);
      _animCtr?.forward();
    }
  }

  void _closeSelected() {
    _animCtr?.reverse().then((_) {
      if (mounted) setState(() => _selectedTree = null);
    });
  }

  List<TreeModel> _getFilteredTrees(List<TreeModel> trees) {
    switch (_selectedFilter) {
      case 'Healthy':
        return trees.where((t) => t.condition.toLowerCase() == 'good').toList();
      case 'At Risk':
        return trees.where((t) => t.condition.toLowerCase() == 'fair').toList();
      case 'Critical':
        return trees.where((t) => t.condition.toLowerCase() == 'poor').toList();
      case 'Synced':
        return trees.where((t) => t.status == SyncStatus.synced).toList();
      case 'Pending':
        return trees.where((t) => t.status == SyncStatus.pending).toList();
      default:
        return trees;
    }
  }

  void _togglePanel(String panelType) {
    if (mounted) {
      setState(() {
        if (_activePanel == panelType) {
          _activePanel = 'none';
          _panelController?.reverse();
        } else {
          _activePanel = panelType;
          _panelController?.forward();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Return loading indicator if not initialized
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: AppColors.grey50,
        body: const Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryGreen,
          ),
        ),
      );
    }

    final treeProv = context.watch<TreeProvider>();
    final allTrees = treeProv.trees;
    final filteredTrees = _getFilteredTrees(allTrees);

    final initialCenter = allTrees.isNotEmpty
        ? LatLng(allTrees.first.latitude, allTrees.first.longitude)
        : _currentCenter;

    return Scaffold(
      backgroundColor: AppColors.grey50,
      body: Stack(
        children: [
          // ✅ ENHANCED MAP with Sync Status
          _buildEnhancedMap(initialCenter, filteredTrees),

          // Search Bar
          _buildEnhancedSearchBar(),

          // Control Panel (Top Right)
          _buildControlPanel(),

          // Dynamic Side Panel (Left)
          if (_activePanel != 'none') _buildDynamicPanel(allTrees),

          // Bottom Analytics Panel
          if (_activePanel == 'analytics') _buildBottomAnalyticsPanel(allTrees),

          // Route Panel (Bottom)
          if (_showRouteOptimization) _buildRoutePanel(),

          // Tree Info Card
          if (_selectedTree != null) _buildEnhancedTreeCard(_selectedTree!),

          // Floating Action Buttons
          _buildFloatingActionButtons(),
        ],
      ),
    );
  }

  // ✅ UPDATED: Enhanced map with sync status indicators
  Widget _buildEnhancedMap(
      LatLng initialCenter, List<TreeModel> filteredTrees) {
    final markerList = <Marker>[];
    final polylines = <Polyline>[];

    // ✅ ENHANCED Tree markers with sync status
    for (final t in filteredTrees) {
      final isSynced = t.status == SyncStatus.synced;
      final healthColor = _getHealthColor(t.condition);

      markerList.add(
        Marker(
          point: LatLng(t.latitude, t.longitude),
          width: _showHeatmap ? 20 : 40,
          height: _showHeatmap ? 20 : 40,
          child: GestureDetector(
            onTap: () {
              _mapController.move(LatLng(t.latitude, t.longitude), 16.0);
              _openTree(t);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Main marker with health color
                Container(
                  width: _showHeatmap ? 18 : 36,
                  height: _showHeatmap ? 18 : 36,
                  decoration: BoxDecoration(
                    color: healthColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            healthColor.withOpacity(_showHeatmap ? 0.8 : 0.4),
                        blurRadius: _showHeatmap ? 15 : 8,
                        spreadRadius: _showHeatmap ? 5 : 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.eco,
                    color: AppColors.white,
                    size: _showHeatmap ? 10 : 18,
                  ),
                ),

                // ✅ SYNC STATUS INDICATOR - Small overlay
                if (!_showHeatmap)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isSynced ? AppColors.success : AppColors.warning,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isSynced
                                    ? AppColors.success
                                    : AppColors.warning)
                                .withOpacity(0.6),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Icon(
                        isSynced ? Icons.cloud_done : Icons.sync_problem,
                        color: AppColors.white,
                        size: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // Device location marker
    if (_deviceLocation != null) {
      markerList.add(
        Marker(
          point: _deviceLocation!,
          width: 30,
          height: 30,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.info,
              border: Border.all(color: AppColors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: const Icon(Icons.person, color: AppColors.white, size: 16),
          ),
        ),
      );
    }

    // Route polyline
    if (_showRouteOptimization && _surveyRoute.length > 1) {
      polylines.add(
        Polyline(
          points: _surveyRoute,
          strokeWidth: 3,
          color: AppColors.warning,
        ),
      );
    }

    // Measurement polylines
    if (_measurementMode && _measurementPoints.length > 1) {
      polylines.add(
        Polyline(
          points: _measurementPoints,
          strokeWidth: 3,
          color: AppColors.error,
        ),
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: _zoom,
        onTap: _handleMapTap,
        onPositionChanged: (pos, _) {
          if (pos.center != null) _currentCenter = pos.center!;
          if (pos.zoom != null) _zoom = pos.zoom!;
        },
      ),
      children: [
        TileLayer(
          urlTemplate: _getTileUrl(),
          userAgentPackageName: "com.example.geo_tagging",
        ),
        if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
        MarkerLayer(markers: markerList),
      ],
    );
  }

  Widget _buildEnhancedSearchBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 80,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Search trees, places, or species...',
                hintStyle: TextStyle(color: AppColors.grey600),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.search,
                      color: AppColors.primaryGreen, size: 20),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.grey600),
                        onPressed: () {
                          _searchCtrl.clear();
                          if (mounted) {
                            setState(() {
                              _query = '';
                              _treeResults = [];
                              _placeResults = [];
                            });
                          }
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              ),
            ),
          ),
          if (_query.trim().isNotEmpty) _buildSearchResults(),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(top: 12),
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(8),
        itemCount: _treeResults.length + _placeResults.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, idx) {
          if (idx < _treeResults.length) {
            return _buildTreeSearchResult(_treeResults[idx]);
          } else {
            return _buildPlaceSearchResult(
                _placeResults[idx - _treeResults.length]);
          }
        },
      ),
    );
  }

  // ✅ ENHANCED Tree search result with sync status
  Widget _buildTreeSearchResult(TreeModel tree) {
    final isSynced = tree.status == SyncStatus.synced;
    return ListTile(
      leading: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getHealthColor(tree.condition).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.eco,
                color: _getHealthColor(tree.condition), size: 20),
          ),
          // ✅ Small sync status indicator
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isSynced ? AppColors.success : AppColors.warning,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1),
              ),
              child: Icon(
                isSynced ? Icons.check : Icons.sync_problem,
                color: AppColors.white,
                size: 8,
              ),
            ),
          ),
        ],
      ),
      title: Text(
        tree.species,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Row(
        children: [
          Text('${tree.condition} • Age: ${tree.age}'),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: (isSynced ? AppColors.success : AppColors.warning)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isSynced ? 'Synced' : 'Pending',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSynced ? AppColors.success : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _selectTreeFromSearch(tree),
    );
  }

  Widget _buildPlaceSearchResult(Map<String, dynamic> place) {
    final name = place['display_name'] ?? 'Place';
    final lat = place['lat'] as double;
    final lon = place['lon'] as double;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.info.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.place, color: AppColors.info, size: 20),
      ),
      title: Text(
        name.split(',').first,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(name.length > 50 ? '${name.substring(0, 50)}...' : name),
      trailing: const Icon(Icons.navigation, size: 16),
      onTap: () => _selectPlaceFromSearch(lat, lon),
    );
  }

  Widget _buildControlPanel() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      right: 16,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildControlButton(
              icon: Icons.layers,
              onTap: _showMapStyleDialog,
              tooltip: 'Map Style',
            ),
            _buildDivider(),
            _buildControlButton(
              icon: Icons.filter_list,
              onTap: () => _togglePanel('filters'),
              tooltip: 'Filters',
              isActive: _activePanel == 'filters',
            ),
            _buildDivider(),
            _buildControlButton(
              icon: Icons.analytics,
              onTap: () => _togglePanel('stats'),
              tooltip: 'Statistics',
              isActive: _activePanel == 'stats',
            ),
            _buildDivider(),
            _buildControlButton(
              icon: Icons.build,
              onTap: () => _togglePanel('tools'),
              tooltip: 'Tools',
              isActive: _activePanel == 'tools',
            ),
            _buildDivider(),
            _buildControlButton(
              icon: Icons.wb_sunny,
              onTap: () => _togglePanel('weather'),
              tooltip: 'Weather',
              isActive: _activePanel == 'weather',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 32,
      height: 1,
      color: AppColors.grey300,
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildDynamicPanel(List<TreeModel> allTrees) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 80,
      left: 16,
      child: _panelAnimation != null
          ? AnimatedBuilder(
              animation: _panelAnimation!,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(-300 * (1 - _panelAnimation!.value), 0),
                  child: Container(
                    width: 280,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height - 200,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 25,
                          offset: const Offset(5, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPanelHeader(),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: _buildPanelContent(allTrees),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildPanelHeader() {
    String title = '';
    IconData icon = Icons.info;

    switch (_activePanel) {
      case 'filters':
        title = 'Filter Trees';
        icon = Icons.filter_list;
        break;
      case 'stats':
        title = 'Live Statistics';
        icon = Icons.analytics;
        break;
      case 'tools':
        title = 'Professional Tools';
        icon = Icons.build;
        break;
      case 'weather':
        title = 'Environmental Data';
        icon = Icons.wb_sunny;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.white),
            onPressed: () => _togglePanel('none'),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelContent(List<TreeModel> allTrees) {
    switch (_activePanel) {
      case 'filters':
        return _buildFiltersContent();
      case 'stats':
        return _buildStatsContent(allTrees);
      case 'tools':
        return _buildToolsContent();
      case 'weather':
        return _buildWeatherContent();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFiltersContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tree Health',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 12),
        ...['All', 'Healthy', 'At Risk', 'Critical'].map((filter) {
          return _buildFilterOption(
              filter, _getFilterIcon(filter), _getFilterColor(filter));
        }).toList(),
        const SizedBox(height: 20),
        const Text(
          'Sync Status',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 12),
        ...['Synced', 'Pending'].map((filter) {
          return _buildFilterOption(
              filter, _getFilterIcon(filter), _getFilterColor(filter));
        }).toList(),
      ],
    );
  }

  Widget _buildStatsContent(List<TreeModel> allTrees) {
    return Column(
      children: [
        _buildStatCard('Total Trees', '${allTrees.length}', Icons.eco,
            AppColors.primaryGreen),
        const SizedBox(height: 12),
        _buildStatCard('Healthy Trees', '${_getHealthyCount(allTrees)}',
            Icons.check_circle, AppColors.success),
        const SizedBox(height: 12),
        _buildStatCard('At Risk Trees', '${_getAtRiskCount(allTrees)}',
            Icons.warning, AppColors.warning),
        const SizedBox(height: 12),
        _buildStatCard('Synced Data', '${_getSyncedCount(allTrees)}',
            Icons.cloud_done, AppColors.info),
        const SizedBox(height: 12),
        _buildStatCard('Coverage Area', '${_calculateCoverage(allTrees)} km²',
            Icons.map, AppColors.primaryGreen),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            _togglePanel('none');
            _togglePanel('analytics');
          },
          icon: const Icon(Icons.analytics, color: AppColors.white),
          label: const Text('View Analytics',
              style: TextStyle(color: AppColors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            minimumSize: const Size(double.infinity, 44),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildToolsContent() {
    return Column(
      children: [
        _buildToolButton(
          'Heatmap View',
          Icons.thermostat,
          'Visualize tree density',
          _showHeatmap,
          () => _toggleHeatmap(),
        ),
        const SizedBox(height: 12),
        _buildToolButton(
          'Route Planning',
          Icons.route,
          'Optimize survey routes',
          _showRouteOptimization,
          () => _toggleRouteOptimization(),
        ),
        const SizedBox(height: 12),
        _buildToolButton(
          'Measurement',
          Icons.straighten,
          'Measure distance & area',
          _measurementMode,
          () => _toggleMeasurementMode(),
        ),
        if (_measurementMode) ...[
          const SizedBox(height: 20),
          _buildMeasurementControls(),
        ],
      ],
    );
  }

  Widget _buildWeatherContent() {
    return Column(
      children: [
        if (_weatherData != null) ...[
          _buildWeatherRow('Temperature', '28°C', Icons.thermostat),
          _buildWeatherRow('Humidity', '65%', Icons.water_drop),
          _buildWeatherRow('Wind Speed', '12 km/h', Icons.air),
          _buildWeatherRow('UV Index', '6 (High)', Icons.wb_sunny),
          _buildWeatherRow('Air Quality', 'Good (45)', Icons.eco),
        ] else
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildBottomAnalyticsPanel(List<TreeModel> allTrees) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 250,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.white, AppColors.grey50],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Advanced Analytics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => _togglePanel('none'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildAnalyticsCards(allTrees),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutePanel() {
    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.warning.withOpacity(0.9), AppColors.warning],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.warning.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.route, color: AppColors.white, size: 24),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Smart Survey Route',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.white),
                  onPressed: () =>
                      setState(() => _showRouteOptimization = false),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildRouteInfoCard(
                        'Distance', '${_calculateRouteDistance()} km')),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildRouteInfoCard(
                        'Duration', '${_calculateRouteDuration()} min')),
                const SizedBox(width: 12),
                Expanded(
                    child:
                        _buildRouteInfoCard('Trees', '${_surveyRoute.length}')),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _generateOptimalRoute,
                    icon: const Icon(Icons.auto_fix_high,
                        color: AppColors.warning),
                    label: const Text('Generate',
                        style: TextStyle(color: AppColors.warning)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startNavigation,
                    icon: const Icon(Icons.navigation, color: AppColors.white),
                    label: const Text('Navigate',
                        style: TextStyle(color: AppColors.white)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper widgets for the new organized structure
  Widget _buildFilterOption(String filter, IconData icon, Color color) {
    final isSelected = _selectedFilter == filter;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (mounted) {
              setState(() => _selectedFilter = filter);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : AppColors.grey300,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon,
                    color: isSelected ? color : AppColors.grey600, size: 20),
                const SizedBox(width: 12),
                Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? color : AppColors.grey600,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const Spacer(),
                if (isSelected) Icon(Icons.check, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(String title, IconData icon, String subtitle,
      bool isActive, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primaryGreen.withOpacity(0.1)
            : AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.primaryGreen : AppColors.grey300,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive ? AppColors.primaryGreen : AppColors.grey600,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? AppColors.primaryGreen
                              : AppColors.black,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isActive,
                  onChanged: (_) => onTap(),
                  activeColor: AppColors.primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMeasurementControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Measurement Type',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildMeasurementTypeChip('Distance', Icons.straighten),
            const SizedBox(width: 8),
            _buildMeasurementTypeChip('Area', Icons.crop_square),
          ],
        ),
        if (_measurementPoints.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _measurementType == 'distance'
                      ? 'Total Distance'
                      : 'Total Area',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  _measurementType == 'distance'
                      ? '${_totalDistance.toStringAsFixed(2)} km'
                      : '${_totalArea.toStringAsFixed(2)} km²',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _clearMeasurements,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error),
                  child: const Text('Clear',
                      style: TextStyle(color: AppColors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saveMeasurement,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success),
                  child: const Text('Save',
                      style: TextStyle(color: AppColors.white)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildMeasurementTypeChip(String type, IconData icon) {
    final isSelected = _measurementType == type.toLowerCase();
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (mounted) {
            setState(() => _measurementType = type.toLowerCase());
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreen : AppColors.grey200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.white : AppColors.grey600,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                type,
                style: TextStyle(
                  color: isSelected ? AppColors.white : AppColors.grey600,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.info, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCards(List<TreeModel> allTrees) {
    final carbonAbsorbed = allTrees.length * 22.0; // kg CO2 per tree per year
    final oxygenProduced = allTrees.length * 118.0; // kg O2 per tree per year
    final coverage = double.tryParse(_calculateCoverage(allTrees)) ?? 0.0;
    final density = coverage > 0 ? allTrees.length / coverage : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildAnalysisCard(
                'CO₂ Absorbed',
                '${(carbonAbsorbed / 1000).toStringAsFixed(1)} tons/year',
                Icons.co2,
                AppColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAnalysisCard(
                'O₂ Produced',
                '${(oxygenProduced / 1000).toStringAsFixed(1)} tons/year',
                Icons.air,
                AppColors.primaryGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildAnalysisCard(
                'Tree Density',
                '${density.toStringAsFixed(1)}/km²',
                Icons.forest,
                AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAnalysisCard(
                'Health Score',
                '${_calculateHealthScore(allTrees)}%',
                Icons.health_and_safety,
                AppColors.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalysisCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ ENHANCED Tree card with sync status
  Widget _buildEnhancedTreeCard(TreeModel tree) {
    return Positioned(
      bottom: _showRouteOptimization ? 180 : 20,
      left: 20,
      right: 20,
      child: _slideAnim != null && _fadeAnim != null
          ? SlideTransition(
              position: _slideAnim!,
              child: FadeTransition(
                opacity: _fadeAnim!,
                child: _buildTreeCardContent(tree),
              ),
            )
          : _buildTreeCardContent(tree),
    );
  }

 Widget _buildTreeCardContent(TreeModel tree) {
  final isSynced = tree.status == SyncStatus.synced;

  Widget _buildTreeImage() {
    // 1) Handle data:image/...;base64,...
    final raw = tree.photoUrl ?? tree.photoPath;
    if (raw.isNotEmpty && raw.startsWith('data:') && raw.contains('base64,')) {
      try {
        final base64Part = raw.split('base64,').last;
        final bytes = base64Decode(base64Part);
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
          ),
        );
      } catch (_) {
        // fall through to other options
      }
    }

    // 2) Local file path (offline / unsynced trees)
    if (tree.photoPath.isNotEmpty && !tree.photoPath.startsWith('data:')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(tree.photoPath),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.eco,
            color: _getHealthColor(tree.condition),
            size: 30,
          ),
        ),
      );
    }

    // 3) Fallback icon
    return Icon(
      Icons.eco,
      color: _getHealthColor(tree.condition),
      size: 30,
    );
  }

  return Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.white, AppColors.grey50],
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
        ),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getHealthColor(tree.condition).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _buildTreeImage(),          // ⬅️ only this line changed
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tree.species,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getHealthColor(tree.condition)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tree.condition.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _getHealthColor(tree.condition),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isSynced
                                        ? AppColors.success
                                        : AppColors.warning)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isSynced
                                        ? Icons.cloud_done
                                        : Icons.sync_problem,
                                    size: 12,
                                    color: isSynced
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isSynced ? 'SYNCED' : 'PENDING',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isSynced
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Age: ${tree.age} years',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.grey600),
                    onPressed: _closeSelected,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.place,
                        color: AppColors.primaryGreen, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '${tree.latitude.toStringAsFixed(5)}, '
                      '${tree.longitude.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              if (tree.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  tree.notes,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}



  Widget _buildFloatingActionButtons() {
    return Positioned(
      right: 16,
      bottom: _selectedTree != null
          ? (_showRouteOptimization ? 340 : 180)
          : (_showRouteOptimization ? 180 : 100),
      child: _fabAnimation != null
          ? AnimatedBuilder(
              animation: _fabAnimation!,
              builder: (context, child) {
                return Transform.scale(
                  scale: _fabAnimation!.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      _buildFAB(
                        heroTag: 'myLocation',
                        icon: Icons.my_location,
                        color: AppColors.info,
                        onPressed: () => _mapController.move(
                            _deviceLocation ?? _currentCenter, 16.0),
                        tooltip: 'My Location',
                      ),
                      const SizedBox(height: 12),
                      // _buildFAB(
                      //   heroTag: 'zoomIn',
                      //   icon: Icons.add,
                      //   color: AppColors.success,
                      //   onPressed: () {
                      //     final newZoom = (_zoom + 1).clamp(1.0, 18.0);
                      //     _mapController.move(_currentCenter, newZoom);
                      //     if (mounted) setState(() => _zoom = newZoom);
                      //   },
                      //   tooltip: 'Zoom In',
                      //   mini: true,
                      // ),
                      // const SizedBox(height: 8),
                      // _buildFAB(
                      //   heroTag: 'zoomOut',
                      //   icon: Icons.remove,
                      //   color: AppColors.error,
                      //   onPressed: () {
                      //     final newZoom = (_zoom - 1).clamp(1.0, 18.0);
                      //     _mapController.move(_currentCenter, newZoom);
                      //     if (mounted) setState(() => _zoom = newZoom);
                      //   },
                      //   tooltip: 'Zoom Out',
                      //   mini: true,
                      // ),
                    ],
                  ),
                );
              },
            )
          : const SizedBox.shrink(),
    );
  }

  // Helper widgets
  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
    bool isActive = false,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: isActive
            ? AppColors.primaryGradient
            : LinearGradient(colors: [AppColors.white, AppColors.white]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Icon(
            icon,
            color: isActive ? AppColors.white : AppColors.grey600,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildRouteInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB({
    required String heroTag,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String tooltip,
    bool mini = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: heroTag,
        mini: mini,
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: onPressed,
        tooltip: tooltip,
        child: Icon(icon, color: AppColors.white, size: mini ? 18 : 24),
      ),
    );
  }

  // Helper functions for filter options
  IconData _getFilterIcon(String filter) {
    switch (filter) {
      case 'All':
        return Icons.all_inclusive;
      case 'Healthy':
        return Icons.check_circle;
      case 'At Risk':
        return Icons.warning;
      case 'Critical':
        return Icons.error;
      case 'Synced':
        return Icons.cloud_done;
      case 'Pending':
        return Icons.sync_problem;
      default:
        return Icons.help;
    }
  }

  Color _getFilterColor(String filter) {
    switch (filter) {
      case 'All':
        return AppColors.primaryGreen;
      case 'Healthy':
        return AppColors.success;
      case 'At Risk':
        return AppColors.warning;
      case 'Critical':
        return AppColors.error;
      case 'Synced':
        return AppColors.info;
      case 'Pending':
        return AppColors.warning;
      default:
        return AppColors.grey600;
    }
  }

  // Event handlers
  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    if (_measurementMode && mounted) {
      setState(() {
        _measurementPoints.add(point);
        _updateMeasurements();
      });
    }
  }

  void _selectTreeFromSearch(TreeModel tree) {
    final pt = LatLng(tree.latitude, tree.longitude);
    _mapController.move(pt, 16.0);
    if (mounted) {
      setState(() {
        _selectedTree = tree;
        _query = '';
        _treeResults = [];
        _placeResults = [];
        _searchCtrl.clear();
      });
      FocusScope.of(context).unfocus();
      _animCtr?.forward();
    }
  }

  void _selectPlaceFromSearch(double lat, double lon) {
    final pt = LatLng(lat, lon);
    _mapController.move(pt, 13.0);
    if (mounted) {
      setState(() {
        _selectedTree = null;
        _query = '';
        _treeResults = [];
        _placeResults = [];
        _searchCtrl.clear();
      });
      FocusScope.of(context).unfocus();
    }
  }

  // Advanced feature functions
  void _toggleHeatmap() {
    if (mounted) {
      setState(() => _showHeatmap = !_showHeatmap);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_showHeatmap ? 'Heatmap enabled' : 'Heatmap disabled'),
          backgroundColor: AppColors.info,
        ),
      );
    }
  }

  void _toggleRouteOptimization() {
    if (mounted) {
      setState(() => _showRouteOptimization = !_showRouteOptimization);
      if (_showRouteOptimization) {
        _generateOptimalRoute();
      }
    }
  }

  void _toggleMeasurementMode() {
    if (mounted) {
      setState(() {
        _measurementMode = !_measurementMode;
        if (!_measurementMode) {
          _measurementPoints.clear();
          _totalArea = 0.0;
          _totalDistance = 0.0;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_measurementMode
              ? 'Measurement mode enabled'
              : 'Measurement mode disabled'),
          backgroundColor: AppColors.info,
        ),
      );
    }
  }

  Future<void> _fetchWeatherData() async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _weatherData = {
            'temperature': '28°C',
            'humidity': '65%',
            'windSpeed': '12 km/h',
            'uvIndex': '6 (High)',
          };
        });
      }
    } catch (e) {
      print('Weather data fetch error: $e');
    }
  }

  void _generateOptimalRoute() {
    try {
      final treeProv = context.read<TreeProvider>();
      final trees = treeProv.trees;

      if (trees.isEmpty) return;

      List<LatLng> unvisited =
          trees.map((t) => LatLng(t.latitude, t.longitude)).toList();
      List<LatLng> route = [];

      if (_deviceLocation != null) {
        LatLng current = _deviceLocation!;
        route.add(current);

        while (unvisited.isNotEmpty) {
          LatLng nearest = unvisited.reduce((a, b) =>
              _calculateDistance(current, a) < _calculateDistance(current, b)
                  ? a
                  : b);

          route.add(nearest);
          unvisited.remove(nearest);
          current = nearest;
        }

        if (mounted) {
          setState(() => _surveyRoute = route);
        }
      }
    } catch (e) {
      print('Route generation error: $e');
    }
  }

  void _startNavigation() {
    if (_surveyRoute.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🧭 Navigation started! Follow the optimized route.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _updateMeasurements() {
    if (_measurementPoints.length < 2) return;

    if (_measurementType == 'distance') {
      double total = 0.0;
      for (int i = 0; i < _measurementPoints.length - 1; i++) {
        total += _calculateDistance(
            _measurementPoints[i], _measurementPoints[i + 1]);
      }
      _totalDistance = total;
    } else {
      if (_measurementPoints.length >= 3) {
        _totalArea = _calculatePolygonArea(_measurementPoints);
      }
    }
  }

  void _clearMeasurements() {
    if (mounted) {
      setState(() {
        _measurementPoints.clear();
        _totalArea = 0.0;
        _totalDistance = 0.0;
      });
    }
  }

  void _saveMeasurement() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _measurementType == 'distance'
              ? '📏 Distance measurement saved: ${_totalDistance.toStringAsFixed(2)} km'
              : '📐 Area measurement saved: ${_totalArea.toStringAsFixed(2)} km²',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  // Utility functions
  Color _getHealthColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'good':
        return AppColors.success;
      case 'fair':
        return AppColors.warning;
      case 'poor':
        return AppColors.error;
      default:
        return AppColors.grey600;
    }
  }

  int _getHealthyCount(List<TreeModel> trees) {
    return trees.where((t) => t.condition.toLowerCase() == 'good').length;
  }

  int _getAtRiskCount(List<TreeModel> trees) {
    return trees
        .where((t) => ['fair', 'poor'].contains(t.condition.toLowerCase()))
        .length;
  }

  int _getSyncedCount(List<TreeModel> trees) {
    return trees.where((t) => t.status == SyncStatus.synced).length;
  }

  String _calculateCoverage(List<TreeModel> trees) {
    if (trees.isEmpty) return '0.0';

    double minLat = trees.first.latitude;
    double maxLat = trees.first.latitude;
    double minLng = trees.first.longitude;
    double maxLng = trees.first.longitude;

    for (final tree in trees) {
      minLat = math.min(minLat, tree.latitude);
      maxLat = math.max(maxLat, tree.latitude);
      minLng = math.min(minLng, tree.longitude);
      maxLng = math.max(maxLng, tree.longitude);
    }

    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final area = latDiff * lngDiff * 111.0 * 111.0;

    return area.toStringAsFixed(2);
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
          point1.latitude,
          point1.longitude,
          point2.latitude,
          point2.longitude,
        ) /
        1000;
  }

  String _calculateRouteDistance() {
    if (_surveyRoute.length < 2) return '0.0';

    double totalDistance = 0.0;
    for (int i = 0; i < _surveyRoute.length - 1; i++) {
      totalDistance += _calculateDistance(_surveyRoute[i], _surveyRoute[i + 1]);
    }

    return totalDistance.toStringAsFixed(2);
  }

  String _calculateRouteDuration() {
    double distance = double.tryParse(_calculateRouteDistance()) ?? 0.0;
    double walkingTime = (distance / 5.0) * 60;
    double surveyTime = (_surveyRoute.length - 1) * 5.0;

    return (walkingTime + surveyTime).toStringAsFixed(0);
  }

  double _calculatePolygonArea(List<LatLng> points) {
    if (points.length < 3) return 0.0;

    double area = 0.0;
    int n = points.length;

    for (int i = 0; i < n; i++) {
      int j = (i + 1) % n;
      area += points[i].latitude * points[j].longitude;
      area -= points[j].latitude * points[i].longitude;
    }

    area = area.abs() / 2.0;
    return area * 111.0 * 111.0;
  }

  int _calculateHealthScore(List<TreeModel> trees) {
    if (trees.isEmpty) return 0;

    int healthyCount = _getHealthyCount(trees);
    return ((healthyCount / trees.length) * 100).round();
  }

  String _getTileUrl() {
    switch (_mapStyle) {
      case 'Satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'Terrain':
        return 'https://stamen-tiles-{s}.a.ssl.fastly.net/terrain/{z}/{x}/{y}.png';
      default:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  void _showMapStyleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Map Style'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Standard', 'Satellite', 'Terrain'].map((style) {
            return RadioListTile<String>(
              title: Text(style),
              value: style,
              groupValue: _mapStyle,
              onChanged: (value) {
                if (mounted) {
                  setState(() => _mapStyle = value!);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
