// // lib/features/admin/screens/admin_review_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../core/services/api_client.dart';
// import '../../../core/services/tree_provider.dart';
// import '../../../data/models/tree_model.dart';
// import '../../tree_list/screens/tree_detail_screen.dart';

// class AdminReviewScreen extends StatefulWidget {
//   const AdminReviewScreen({super.key});
//   @override
//   State<AdminReviewScreen> createState() => _AdminReviewScreenState();
// }

// class _AdminReviewScreenState extends State<AdminReviewScreen> {
//   bool _loading = true;
//   List<TreeModel> _serverTrees = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadServerTrees();
//   }

//   Future<void> _loadServerTrees() async {
//     setState(() => _loading = true);
//     try {
//       final api = ApiClient();
//       final raw = await api.getAllTrees();
//       // Convert raw to TreeModel (serverId -> serverId) but local DB id absent
//       _serverTrees = raw.map((m) {
//         return TreeModel(
//           species: m['species'] ?? '',
//           age: (m['age'] ?? '').toString(),
//           condition: m['condition'] ?? '',
//           notes: m['notes'] ?? '',
//           latitude: (m['latitude'] as num).toDouble(),
//           longitude: (m['longitude'] as num).toDouble(),
//           photoPath: (m['photo_url'] ??
//               ''), // remote photo URL; TreeDetailScreen shows network if no local
//           serverId: m['id'] as int?,
//           status:
//               (m['approved'] ?? false) ? SyncStatus.synced : SyncStatus.pending,
//           createdAt: DateTime.parse(
//               m['created_at'] ?? DateTime.now().toIso8601String()),
//           updatedAt: DateTime.parse(
//               m['updated_at'] ?? DateTime.now().toIso8601String()),
//         );
//       }).toList();
//     } catch (e) {
//       debugPrint('Failed to load server trees: $e');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   Future<void> _approve(TreeModel t, bool approve) async {
//     final api = ApiClient();
//     if (t.serverId == null) return;
//     try {
//       await api.approveTree(t.serverId!, approve: approve);
//       ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(approve ? 'Approved' : 'Rejected')));
//       await _loadServerTrees();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to update approval')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Admin — Review Submissions')),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : ListView.builder(
//               itemCount: _serverTrees.length,
//               itemBuilder: (ctx, i) {
//                 final t = _serverTrees[i];
//                 return ListTile(
//                   leading:
//                       t.photoPath.isNotEmpty && t.photoPath.startsWith('http')
//                           ? Image.network(t.photoPath,
//                               width: 56, height: 56, fit: BoxFit.cover)
//                           : null,
//                   title: Text(
//                       '${t.species}  ${t.serverId != null ? '(#${t.serverId})' : ''}'),
//                   subtitle: Text('Condition: ${t.condition}'),
//                   trailing: Row(mainAxisSize: MainAxisSize.min, children: [
//                     IconButton(
//                         icon: const Icon(Icons.check, color: Colors.green),
//                         onPressed: () => _approve(t, true)),
//                     IconButton(
//                         icon: const Icon(Icons.close, color: Colors.red),
//                         onPressed: () => _approve(t, false)),
//                   ]),
//                   onTap: () {
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (_) => TreeDetailScreen(tree: t)));
//                   },
//                 );
//               },
//             ),
//     );
//   }
// }
// //mayur admin
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../../../core/services/api_client.dart';
// import '../../../data/models/tree_model.dart';
// import '../../tree_list/screens/tree_detail_screen.dart';

// class AdminDashboardScreen extends StatefulWidget {
//   const AdminDashboardScreen({super.key});

//   @override
//   State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
// }

// class _AdminDashboardScreenState extends State<AdminDashboardScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   GoogleMapController? _mapController;

//   // === For Review Trees (from your AdminReviewScreen) ===
//   bool _loading = true;
//   List<TreeModel> _serverTrees = [];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//     _loadServerTrees();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadServerTrees() async {
//     setState(() => _loading = true);
//     try {
//       final api = ApiClient();
//       final raw = await api.getAllTrees();
//       _serverTrees = raw.map<TreeModel>((m) {
//         return TreeModel(
//           species: m['species'] ?? '',
//           age: (m['age'] ?? '').toString(),
//           condition: m['condition'] ?? '',
//           notes: m['notes'] ?? '',
//           latitude: (m['latitude'] as num).toDouble(),
//           longitude: (m['longitude'] as num).toDouble(),
//           photoPath: (m['photo_url'] ?? ''),
//           serverId: m['id'] as int?,
//           status:
//               (m['approved'] ?? false) ? SyncStatus.synced : SyncStatus.pending,
//           createdAt: DateTime.parse(
//               m['created_at'] ?? DateTime.now().toIso8601String()),
//           updatedAt: DateTime.parse(
//               m['updated_at'] ?? DateTime.now().toIso8601String()),
//         );
//       }).toList();
//     } catch (e) {
//       debugPrint('Failed to load server trees: $e');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   Future<void> _approve(TreeModel t, bool approve) async {
//     final api = ApiClient();
//     if (t.serverId == null) return;
//     try {
//       await api.approveTree(t.serverId!, approve: approve);
//       ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(approve ? 'Tree Approved' : 'Tree Rejected')));
//       await _loadServerTrees();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to update approval')));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Admin Dashboard"),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.green, Colors.teal],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         bottom: TabBar(
//           controller: _tabController,
//           tabs: const [
//             Tab(text: "Review Trees"),
//             Tab(text: "Surveyors"),
//             Tab(text: "Analytics"),
//             Tab(text: "Map View"),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           _buildReviewTreesTab(), // From AdminReviewScreen
//           _buildSurveyorManagementTab(),
//           _buildAnalyticsTab(),
//           // _buildMapViewTab(),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // TODO: Add export to CSV/PDF
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Report Exported (Dummy Action)")),
//           );
//         },
//         child: const Icon(Icons.download),
//       ),
//     );
//   }

//   /// === Review Trees Tab (uses live API + TreeModel) ===
//   Widget _buildReviewTreesTab() {
//     if (_loading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//     return ListView.builder(
//       itemCount: _serverTrees.length,
//       itemBuilder: (ctx, i) {
//         final t = _serverTrees[i];
//         return Card(
//           margin: const EdgeInsets.all(8),
//           child: ListTile(
//             leading: t.photoPath.isNotEmpty && t.photoPath.startsWith('http')
//                 ? Image.network(t.photoPath,
//                     width: 56, height: 56, fit: BoxFit.cover)
//                 : null,
//             title: Text(
//                 '${t.species}  ${t.serverId != null ? '(#${t.serverId})' : ''}'),
//             subtitle: Text('Condition: ${t.condition}'),
//             trailing: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                     icon: const Icon(Icons.check, color: Colors.green),
//                     onPressed: () => _approve(t, true)),
//                 IconButton(
//                     icon: const Icon(Icons.close, color: Colors.red),
//                     onPressed: () => _approve(t, false)),
//               ],
//             ),
//             onTap: () {
//               Navigator.of(context).push(
//                   MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: t)));
//             },
//           ),
//         );
//       },
//     );
//   }

//   /// === Surveyor Management Tab (dummy data for now) ===
//   Widget _buildSurveyorManagementTab() {
//     final surveyors = [
//       {
//         "name": "Ravi Kumar",
//         "region": "North Zone",
//         "captured": 20,
//         "approved": 15,
//         "rejected": 5
//       },
//       {
//         "name": "Priya Sharma",
//         "region": "East Zone",
//         "captured": 30,
//         "approved": 25,
//         "rejected": 5
//       },
//     ];
//     return ListView.builder(
//       itemCount: surveyors.length,
//       itemBuilder: (context, index) {
//         final s = surveyors[index];
//         return Card(
//           margin: const EdgeInsets.all(8),
//           child: ListTile(
//             //title: Text(s["name"]),
//             subtitle: Text("Region: ${s["region"]}"),
//             trailing: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text("Captured: ${s["captured"]}"),
//                 Text("Approved: ${s["approved"]}"),
//                 Text("Rejected: ${s["rejected"]}"),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   /// === Analytics Tab (fl_chart ^0.69.0) ===
//   Widget _buildAnalyticsTab() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           const Text("Approval Status", style: TextStyle(fontSize: 18)),
//           SizedBox(
//             height: 250,
//             child: PieChart(
//               PieChartData(
//                 sections: [
//                   PieChartSectionData(
//                     value: 40,
//                     title: "Approved",
//                     color: Colors.green,
//                     radius: 60,
//                     titleStyle: const TextStyle(color: Colors.white),
//                   ),
//                   PieChartSectionData(
//                     value: 30,
//                     title: "Pending",
//                     color: Colors.orange,
//                     radius: 60,
//                     titleStyle: const TextStyle(color: Colors.white),
//                   ),
//                   PieChartSectionData(
//                     value: 20,
//                     title: "Rejected",
//                     color: Colors.red,
//                     radius: 60,
//                     titleStyle: const TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 30),
//           const Text("Region-wise Distribution",
//               style: TextStyle(fontSize: 18)),
//           SizedBox(
//             height: 300,
//             child: BarChart(
//               BarChartData(
//                 alignment: BarChartAlignment.spaceAround,
//                 borderData: FlBorderData(show: false),
//                 titlesData: FlTitlesData(
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: true, reservedSize: 30),
//                   ),
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (double value, TitleMeta meta) {
//                         final regions = ["North", "South", "East", "West"];
//                         if (value.toInt() < regions.length) {
//                           return Text(regions[value.toInt()]);
//                         }
//                         return const Text("");
//                       },
//                     ),
//                   ),
//                 ),
//                 barGroups: [
//                   BarChartGroupData(x: 0, barRods: [
//                     BarChartRodData(toY: 20, color: Colors.blue),
//                   ]),
//                   BarChartGroupData(x: 1, barRods: [
//                     BarChartRodData(toY: 30, color: Colors.green),
//                   ]),
//                   BarChartGroupData(x: 2, barRods: [
//                     BarChartRodData(toY: 25, color: Colors.orange),
//                   ]),
//                   BarChartGroupData(x: 3, barRods: [
//                     BarChartRodData(toY: 15, color: Colors.purple),
//                   ]),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// === Map View Tab ===
//   // Widget _buildMapViewTab() {
//   //   final markers = {
//   //     const Marker(
//   //       markerId: MarkerId("1"),
//   //       position: LatLng(28.6139, 77.2090),
//   //       infoWindow: InfoWindow(title: "Neem Tree", snippet: "Approved"),
//   //       icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//   //     ),
//   //     const Marker(
//   //       markerId: MarkerId("2"),
//   //       position: LatLng(19.0760, 72.8777),
//   //       infoWindow: InfoWindow(title: "Mango Tree", snippet: "Pending"),
//   //       icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
//   //     ),
//   //     const Marker(
//   //       markerId: MarkerId("3"),
//   //       position: LatLng(13.0827, 80.2707),
//   //       infoWindow: InfoWindow(title: "Banyan Tree", snippet: "Rejected"),
//   //       icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
//   //     ),
//   //   };
//   //   return GoogleMap(
//   //     initialCameraPosition: const CameraPosition(
//   //       target: LatLng(20.5937, 78.9629), // India center
//   //       zoom: 4.5,
//   //     ),
//   //     markers: markers,
//   //     onMapCreated: (controller) => _mapController = controller,
//   //   );
//   // }
// }
// //mayur2 admin ui
// // modern_admin_dashboard.dart
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:geo_tagging/features/admin/screens/report_download_screen.dart';
// import '../../../core/services/api_client.dart';
// import '../../../data/models/tree_model.dart';
// import '../../tree_list/screens/tree_detail_screen.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
//
// class AdminDashboardScreen extends StatefulWidget {
//   const AdminDashboardScreen({super.key});
//
//   @override
//   State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
// }
//
// class _AdminDashboardScreenState extends State<AdminDashboardScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   GoogleMapController? _mapController;
//
//   bool _loading = true;
//   List<TreeModel> _serverTrees = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//     _loadServerTrees();
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadServerTrees() async {
//     setState(() => _loading = true);
//     try {
//       final api = ApiClient();
//       final raw = await api.getAllTrees();
//       _serverTrees = raw.map<TreeModel>((m) {
//         return TreeModel(
//           species: m['species'] ?? '',
//           age: (m['age'] ?? '').toString(),
//           condition: m['condition'] ?? '',
//           notes: m['notes'] ?? '',
//           latitude: (m['latitude'] as num).toDouble(),
//           longitude: (m['longitude'] as num).toDouble(),
//           photoPath: (m['photo_url'] ?? ''),
//           serverId: m['id'] as int?,
//           status:
//               (m['approved'] ?? false) ? SyncStatus.synced : SyncStatus.pending,
//           createdAt: DateTime.parse(
//               m['created_at'] ?? DateTime.now().toIso8601String()),
//           updatedAt: DateTime.parse(
//               m['updated_at'] ?? DateTime.now().toIso8601String()),
//         );
//       }).toList();
//     } catch (e) {
//       debugPrint('Failed to load server trees: $e');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }
//
//   Future<void> _approve(TreeModel t, bool approve) async {
//     final api = ApiClient();
//     if (t.serverId == null) return;
//     try {
//       await api.approveTree(t.serverId!, approve: approve);
//       ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(approve ? 'Tree Approved' : 'Tree Rejected')));
//       await _loadServerTrees();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to update approval')));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBodyBehindAppBar: false,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(110),
//         child: Container(
//           padding: const EdgeInsets.only(top: 20),
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF2ecc71), Color(0xFF1abc9c)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
//             boxShadow: [
//               BoxShadow(
//                   color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
//             ],
//           ),
//           child: SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 18.0),
//               child: Row(
//                 children: const [
//                   Expanded(
//                     child: Text(
//                       "🌳 Admin Dashboard",
//                       style: TextStyle(
//                           fontSize: 22,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   Icon(Icons.search, color: Colors.white),
//                   SizedBox(width: 12),
//                   Icon(Icons.notifications, color: Colors.white),
//                   SizedBox(width: 12),
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundImage:
//                         NetworkImage("https://i.pravatar.cc/150?img=8"),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           _buildReviewTreesTab(),
//           _buildSurveyorManagementTab(),
//           _buildAnalyticsTab(),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         margin: const EdgeInsets.all(12),
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(28),
//           boxShadow: [
//             BoxShadow(
//                 color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))
//           ],
//         ),
//         child: TabBar(
//           controller: _tabController,
//           indicator: BoxDecoration(
//             color: const Color(0xFFe6f6ef),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           labelColor: const Color(0xFF2ecc71),
//           unselectedLabelColor: Colors.grey[600],
//           tabs: const [
//             Tab(icon: Icon(Icons.fact_check), text: "Review"),
//             Tab(icon: Icon(Icons.group), text: "Surveyors"),
//             Tab(icon: Icon(Icons.pie_chart), text: "Analytics"),
//             Tab(icon: Icon(Icons.map), text: "Map"),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.of(context).push(
//             MaterialPageRoute(
//               builder: (_) => const ReportDownloadScreen(),
//             ),
//           );
//         },
//         child: const Icon(Icons.download),
//       ),
//     );
//   }
//
//   /// === Review Trees (with modern cards) ===
//   Widget _buildReviewTreesTab() {
//     if (_loading) return const Center(child: CircularProgressIndicator());
//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
//       itemCount: _serverTrees.length,
//       itemBuilder: (ctx, i) {
//         final t = _serverTrees[i];
//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           margin: const EdgeInsets.only(bottom: 12),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(16),
//             gradient: LinearGradient(colors: [
//               Colors.white,
//               Colors.green.shade50,
//             ]),
//             boxShadow: const [
//               BoxShadow(
//                   color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
//             ],
//           ),
//           child: ListTile(
//             leading: ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: t.photoPath.isNotEmpty && t.photoPath.startsWith('http')
//                   ? Image.network(t.photoPath,
//                       width: 60, height: 60, fit: BoxFit.cover)
//                   : Container(
//                       width: 60,
//                       height: 60,
//                       color: Colors.green.shade100,
//                       child: const Icon(Icons.park, color: Colors.green),
//                     ),
//             ),
//             title: Text("${t.species} • #${t.serverId ?? ''}",
//                 style:
//                     const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//             subtitle: Text("Condition: ${t.condition}"),
//             trailing: Wrap(
//               spacing: 6,
//               children: [
//                 IconButton(
//                     icon: const Icon(Icons.check_circle, color: Colors.green),
//                     onPressed: () => _approve(t, true)),
//                 IconButton(
//                     icon: const Icon(Icons.cancel, color: Colors.redAccent),
//                     onPressed: () => _approve(t, false)),
//               ],
//             ),
//             onTap: () => Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: t)),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   /// === Surveyors (with gradient cards) ===
//   Widget _buildSurveyorManagementTab() {
//     final surveyors = [
//       {
//         "name": "Ravi Kumar",
//         "region": "North Zone",
//         "captured": 20,
//         "approved": 15,
//         "rejected": 5
//       },
//       {
//         "name": "Priya Sharma",
//         "region": "East Zone",
//         "captured": 30,
//         "approved": 25,
//         "rejected": 5
//       },
//     ];
//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
//       itemCount: surveyors.length,
//       itemBuilder: (context, index) {
//         final s = surveyors[index];
//         return Container(
//           margin: const EdgeInsets.only(bottom: 12),
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             gradient:
//                 LinearGradient(colors: [Colors.white, Colors.teal.shade50]),
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: const [
//               BoxShadow(
//                   color: Colors.black12, blurRadius: 6, offset: Offset(0, 4))
//             ],
//           ),
//           child: Row(
//             children: [
//               CircleAvatar(
//                 radius: 30,
//                 backgroundImage:
//                     NetworkImage("https://i.pravatar.cc/100?u=${s["name"]}"),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(s["name"] as String,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 16)),
//                       Text("Region: ${s["region"]}",
//                           style: TextStyle(color: Colors.grey[700])),
//                       const SizedBox(height: 8),
//                       Text("Captured: ${s["captured"]}"),
//                       Text("Approved: ${s["approved"]}"),
//                       Text("Rejected: ${s["rejected"]}"),
//                     ]),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   /// === Analytics (cards + charts) ===
//   Widget _buildAnalyticsTab() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text("Approval Status",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 16),
//           SizedBox(
//             height: 220,
//             child: PieChart(
//               PieChartData(
//                 sections: [
//                   PieChartSectionData(
//                       value: 40,
//                       title: "Approved",
//                       color: Colors.green,
//                       radius: 70,
//                       titleStyle: const TextStyle(color: Colors.white)),
//                   PieChartSectionData(
//                       value: 30,
//                       title: "Pending",
//                       color: Colors.orange,
//                       radius: 70,
//                       titleStyle: const TextStyle(color: Colors.white)),
//                   PieChartSectionData(
//                       value: 20,
//                       title: "Rejected",
//                       color: Colors.red,
//                       radius: 70,
//                       titleStyle: const TextStyle(color: Colors.white)),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 30),
//           const Text("Region-wise Distribution",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 16),
//           SizedBox(
//             height: 300,
//             child: BarChart(
//               BarChartData(
//                 alignment: BarChartAlignment.spaceAround,
//                 borderData: FlBorderData(show: false),
//                 titlesData: FlTitlesData(
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (value, meta) {
//                         final regions = ["North", "South", "East", "West"];
//                         if (value.toInt() < regions.length) {
//                           return Text(regions[value.toInt()]);
//                         }
//                         return const Text("");
//                       },
//                     ),
//                   ),
//                 ),
//                 barGroups: [
//                   BarChartGroupData(
//                       x: 0,
//                       barRods: [BarChartRodData(toY: 20, color: Colors.blue)]),
//                   BarChartGroupData(
//                       x: 1,
//                       barRods: [BarChartRodData(toY: 30, color: Colors.green)]),
//                   BarChartGroupData(x: 2, barRods: [
//                     BarChartRodData(toY: 25, color: Colors.orange)
//                   ]),
//                   BarChartGroupData(x: 3, barRods: [
//                     BarChartRodData(toY: 15, color: Colors.purple)
//                   ]),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// === Map View (Google Map with markers) ===
//
//   Widget _buildMapViewTab(BuildContext context) {
//     final markers = <Marker>{
//       Marker(
//         markerId: const MarkerId("1"),
//         position: const LatLng(28.6139, 77.2090), // Delhi
//         infoWindow: const InfoWindow(title: "Neem Tree", snippet: "Approved"),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//       ),
//       Marker(
//         markerId: const MarkerId("2"),
//         position: const LatLng(19.0760, 72.8777), // Mumbai
//         infoWindow: const InfoWindow(title: "Mango Tree", snippet: "Pending"),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
//       ),
//       Marker(
//         markerId: const MarkerId("3"),
//         position: const LatLng(13.0827, 80.2707), // Chennai
//         infoWindow: const InfoWindow(title: "Banyan Tree", snippet: "Rejected"),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
//       ),
//     };
//
//     return Stack(
//       children: [
//         GoogleMap(
//           initialCameraPosition: const CameraPosition(
//             target: LatLng(20.5937, 78.9629), // India center
//             zoom: 4.5,
//           ),
//           markers: markers,
//           onMapCreated: (controller) {
//             _mapController = controller;
//           },
//           myLocationEnabled: true,
//           myLocationButtonEnabled: false,
//         ),
//         Positioned(
//           bottom: 20,
//           right: 20,
//           child: FloatingActionButton(
//             backgroundColor: Colors.teal,
//             child: const Icon(Icons.my_location, color: Colors.white),
//             onPressed: () async {
//               // ✅ Location permissions
//               bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//               if (!serviceEnabled) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Location services disabled.")),
//                 );
//                 return;
//               }
//
//               LocationPermission permission =
//                   await Geolocator.checkPermission();
//               if (permission == LocationPermission.denied) {
//                 permission = await Geolocator.requestPermission();
//                 if (permission == LocationPermission.denied) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                         content: Text("Location permission denied.")),
//                   );
//                   return;
//                 }
//               }
//
//               if (permission == LocationPermission.deniedForever) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                       content: Text("Location permission permanently denied.")),
//                 );
//                 return;
//               }
//
//               // ✅ Get current location
//               final position = await Geolocator.getCurrentPosition();
//               _mapController?.animateCamera(
//                 CameraUpdate.newLatLngZoom(
//                   LatLng(position.latitude, position.longitude),
//                   15,
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
