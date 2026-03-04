// // lib/features/tree_list/screens/tree_list_screen.dart
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:geo_tagging/features/tree_capture/screens/capture_tree_screen.dart';
// import 'package:provider/provider.dart';
// import '../../../core/services/tree_provider.dart';
// import '../../../core/services/sync_service.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../data/models/tree_model.dart';
// import '../../map/screens/map_all_trees_screen.dart';
// import 'edit_tree_screen.dart';
// import 'tree_detail_screen.dart';
//
// class TreeListScreen extends StatefulWidget {
//   const TreeListScreen({super.key});
//
//   @override
//   State<TreeListScreen> createState() => _TreeListScreenState();
// }
//
// class _TreeListScreenState extends State<TreeListScreen>
//     with TickerProviderStateMixin {
//   // UI State
//   String _selectedFilter = 'All';
//   String _sortBy = 'newest';
//   String _searchQuery = '';
//   String _viewMode = 'list';
//   bool _showSearch = false;
//
//   // Controllers
//   final TextEditingController _searchController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   late AnimationController _animationController;
//   late AnimationController _searchAnimationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _searchAnimation;
//
//   @override
//   // void initState() {
//   //   super.initState();
//   //   _initializeAnimations();
//   // }
//   void initState() {
//     super.initState();
//
//     _initializeAnimations();
//
//     // Call syncTreesFromServer after first frame to trigger data load
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<TreeProvider>().syncTreesFromServer();
//     });
//   }
//
//   void _initializeAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//
//     _searchAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//
//     _searchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//           parent: _searchAnimationController, curve: Curves.easeInOut),
//     );
//
//     _animationController.forward();
//
//     _searchController.addListener(() {
//       setState(() {
//         _searchQuery = _searchController.text.toLowerCase();
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _searchAnimationController.dispose();
//     _searchController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   // âœ… Filter and sort functions
//   List<TreeModel> _getFilteredAndSortedTrees(List<TreeModel> trees) {
//     List<TreeModel> filtered = trees;
//
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((tree) {
//         return tree.species.toLowerCase().contains(_searchQuery) ||
//             tree.condition.toLowerCase().contains(_searchQuery) ||
//             tree.notes.toLowerCase().contains(_searchQuery);
//       }).toList();
//     }
//
//     switch (_selectedFilter) {
//       case 'Healthy':
//         filtered =
//             filtered.where((t) => t.condition.toLowerCase() == 'good').toList();
//         break;
//       case 'At Risk':
//         filtered =
//             filtered.where((t) => t.condition.toLowerCase() == 'fair').toList();
//         break;
//       case 'Critical':
//         filtered =
//             filtered.where((t) => t.condition.toLowerCase() == 'poor').toList();
//         break;
//       case 'Synced':
//         filtered =
//             filtered.where((t) => t.status == SyncStatus.synced).toList();
//         break;
//       case 'Pending':
//         filtered =
//             filtered.where((t) => t.status != SyncStatus.synced).toList();
//         break;
//     }
//
//     switch (_sortBy) {
//       case 'newest':
//         filtered.sort((a, b) => (b.createdAt ?? DateTime.now())
//             .compareTo(a.createdAt ?? DateTime.now()));
//         break;
//       case 'oldest':
//         filtered.sort((a, b) => (a.createdAt ?? DateTime.now())
//             .compareTo(b.createdAt ?? DateTime.now()));
//         break;
//       case 'species':
//         filtered.sort((a, b) => a.species.compareTo(b.species));
//         break;
//       case 'condition':
//         filtered.sort((a, b) => a.condition.compareTo(b.condition));
//         break;
//     }
//
//     return filtered;
//   }
//
//   void _toggleSearch() {
//     setState(() {
//       _showSearch = !_showSearch;
//     });
//
//     if (_showSearch) {
//       _searchAnimationController.forward();
//     } else {
//       _searchAnimationController.reverse();
//       _searchController.clear();
//     }
//   }
//
//   // âœ… Show sync history modal
//   void _showSyncHistory(TreeModel tree) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (context) => _buildSyncHistoryModal(tree),
//     );
//   }
//
//   // âœ… Manual sync individual tree
//   Future<void> _syncIndividualTree(TreeModel tree) async {
//     if (tree.status == SyncStatus.synced) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('ðŸŒ³ Tree is already synced!'),
//           backgroundColor: AppColors.success,
//         ),
//       );
//       return;
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             CircularProgressIndicator(color: AppColors.primaryGreen),
//             SizedBox(height: 16),
//             Text('Syncing ${tree.species}...'),
//           ],
//         ),
//       ),
//     );
//
//     try {
//       final treeProvider = context.read<TreeProvider>();
//       final result =
//           await SyncService.instance.syncSingleTree(tree, treeProvider);
//
//       Navigator.pop(context); // Close loading dialog
//
//       if (result['success'] == true) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('âœ… ${tree.species} synced successfully!'),
//             backgroundColor: AppColors.success,
//             behavior: SnackBarBehavior.floating,
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content:
//                 Text('âŒ Failed to sync ${tree.species}:\n${result['error']}'),
//             backgroundColor: AppColors.error,
//             behavior: SnackBarBehavior.floating,
//             duration: Duration(seconds: 4),
//           ),
//         );
//       }
//     } catch (e) {
//       Navigator.pop(context); // Close loading dialog
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('âŒ Sync error: $e'),
//           backgroundColor: AppColors.error,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }
//
//   // @override
//   // Widget build(BuildContext context) {
//   //   final treeProv = context.watch<TreeProvider>();
//   //   final allTrees = treeProv.trees;
//   //   final filteredTrees = _getFilteredAndSortedTrees(allTrees);
//   //
//   //   return Scaffold(
//   //     backgroundColor: AppColors.grey50,
//   //     body: CustomScrollView(
//   //       controller: _scrollController,
//   //       slivers: [
//   //         _buildSliverAppBar(allTrees.length),
//   //         if (_showSearch) _buildSearchBar(),
//   //         _buildFilterSortControls(),
//   //         if (allTrees.isNotEmpty)
//   //           _buildStatisticsCard(allTrees, filteredTrees),
//   //         treeProv.isLoading
//   //             ? _buildLoadingSliver()
//   //             : filteredTrees.isEmpty
//   //                 ? _buildEmptyStateSliver()
//   //                 : _viewMode == 'list'
//   //                     ? _buildTreeListSliver(filteredTrees)
//   //                     : _buildTreeGridSliver(filteredTrees),
//   //       ],
//   //     ),
//   //   );
//   // }
// //old
// //   @override
// //   Widget build(BuildContext context) {
// //     final treeProv = context.watch<TreeProvider>();
// //
// //     // 1) Global loading state
// //     if (treeProv.isLoading) {
// //       return const Scaffold(
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }
// //
// //     // 2) Use provider data
// //     final allTrees = treeProv.trees;
// //     final filteredTrees = _getFilteredAndSortedTrees(allTrees);
// //
// //     // 3) Global empty state (no trees at all)
// //     if (allTrees.isEmpty) {
// //       return Scaffold(
// //         backgroundColor: AppColors.grey50,
// //         body: CustomScrollView(
// //           controller: _scrollController,
// //           slivers: [
// //             _buildSliverAppBar(0),
// //             if (_showSearch) _buildSearchBar(),
// //             _buildFilterSortControls(),
// //             _buildEmptyStateSliver(), // your existing empty-state sliver
// //           ],
// //         ),
// //       );
// //     }
// //
// //     // 4) Normal list / grid UI
// //     return Scaffold(
// //       backgroundColor: AppColors.grey50,
// //       body: CustomScrollView(
// //         controller: _scrollController,
// //         slivers: [
// //           _buildSliverAppBar(allTrees.length),
// //           if (_showSearch) _buildSearchBar(),
// //           _buildFilterSortControls(),
// //           if (allTrees.isNotEmpty)
// //             _buildStatisticsCard(allTrees, filteredTrees),
// //           filteredTrees.isEmpty
// //               ? _buildEmptyStateSliver()
// //               : _viewMode == 'list'
// //               ? _buildTreeListSliver(filteredTrees)
// //               : _buildTreeGridSliver(filteredTrees),
// //         ],
// //       ),
// //     );
//
//   // @override
//   // Widget build(BuildContext context) {
//   //   final treeProv = context.watch<TreeProvider>();
//   //
//   //   // 1) Global loading state
//   //   if (treeProv.isLoading) {
//   //     return const Scaffold(
//   //       body: Center(child: CircularProgressIndicator()),
//   //     );
//   //   }
//   //
//   //   // 2) Use provider data
//   //   final allTrees = treeProv.trees;
//   //   final filteredTrees = _getFilteredAndSortedTrees(allTrees);
//   //
//   //   // 3) Global empty state (no trees at all)
//   //   if (allTrees.isEmpty) {
//   //     return Scaffold(
//   //       backgroundColor: AppColors.grey50,
//   //       body: CustomScrollView(
//   //         controller: _scrollController,
//   //         slivers: [
//   //           _buildSliverAppBar(0),
//   //           if (_showSearch) _buildSearchBar(),
//   //           _buildFilterSortControls(),
//   //           _buildEmptyStateSliver(),
//   //         ],
//   //       ),
//   //     );
//   //   }
//   //
//   //   // 4) Normal list / grid UI
//   //   // return Scaffold(
//   //   //   backgroundColor: AppColors.grey50,
//   //   //   body: CustomScrollView(
//   //   //     controller: _scrollController,
//   //   //     slivers: [
//   //   //       _buildSliverAppBar(allTrees.length),
//   //   //       if (_showSearch) _buildSearchBar(),
//   //   //       _buildFilterSortControls(),
//   //   //       if (allTrees.isNotEmpty)
//   //   //         _buildStatisticsCard(allTrees, filteredTrees),
//   //   //       filteredTrees.isEmpty
//   //   //           ? _buildEmptyStateSliver()
//   //   //           : _viewMode == 'list'
//   //   //           ? _buildTreeListSliver(filteredTrees)
//   //   //           : _buildTreeGridSliver(filteredTrees),
//   //   //     ],
//   //   return Scaffold(
//   //       backgroundColor: AppColors.grey50,
//   //       body: RefreshIndicator(
//   //       onRefresh: () => context.read<TreeProvider>().syncTreesFromServer(),
//   //   color: Colors.green,
//   //   backgroundColor: Colors.white,
//   //   child: CustomScrollView(
//   //   controller: _scrollController,
//   //   physics: const AlwaysScrollableScrollPhysics(), // ✅ REQUIRED
//   //   slivers: [
//   //   _buildSliverAppBar(allTrees.length),
//   //   if (_showSearch) _buildSearchBar(),
//   //   _buildFilterSortControls(),
//   //   if (allTrees.isNotEmpty)
//   //   _buildStatisticsCard(allTrees, filteredTrees),
//   //   filteredTrees.isEmpty
//   //   ? _buildEmptyStateSliver()
//   //       : _viewMode == 'list'
//   //   ? _buildTreeListSliver(filteredTrees)
//   //       : _buildTreeGridSliver(filteredTrees),
//   //   ],
//   //     ),
//   //   ),
//   //   );
//   // }
//   //
//   //
//   // // âœ… Enhanced sync status badge
//   // Widget _buildEnhancedSyncStatusBadge(TreeModel tree) {
//   //   final isSynced = tree.status == SyncStatus.synced;
//   //   return GestureDetector(
//   //     onTap: () => _showSyncHistory(tree),
//   //     child: Container(
//   //       padding: const EdgeInsets.all(8),
//   //       decoration: BoxDecoration(
//   //         color: isSynced ? AppColors.info : AppColors.warning,
//   //         shape: BoxShape.circle,
//   //         boxShadow: [
//   //           BoxShadow(
//   //             color: (isSynced ? AppColors.info : AppColors.warning)
//   //                 .withOpacity(0.3),
//   //             blurRadius: 8,
//   //             offset: const Offset(0, 3),
//   //           ),
//   //         ],
//   //       ),
//   //       child: Icon(
//   //         isSynced ? Icons.cloud_done : Icons.sync_problem,
//   //         color: AppColors.white,
//   //         size: 18,
//   //       ),
//   //     ),
//   //   );
//   // }
//   //
//   // // âœ… Sync history modal
//   // Widget _buildSyncHistoryModal(TreeModel tree) {
//   //   final isSynced = tree.status == SyncStatus.synced;
//   //
//   //   return Container(
//   //     margin: const EdgeInsets.all(16),
//   //     decoration: BoxDecoration(
//   //       color: AppColors.white,
//   //       borderRadius: BorderRadius.circular(24),
//   //     ),
//   //     child: Column(
//   //       mainAxisSize: MainAxisSize.min,
//   //       children: [
//   //         Container(
//   //           margin: const EdgeInsets.only(top: 12),
//   //           width: 40,
//   //           height: 4,
//   //           decoration: BoxDecoration(
//   //             color: AppColors.grey300,
//   //             borderRadius: BorderRadius.circular(2),
//   //           ),
//   //         ),
//   //         Padding(
//   //           padding: const EdgeInsets.all(24),
//   //           child: Column(
//   //             children: [
//   //               Row(
//   //                 children: [
//   //                   Container(
//   //                     padding: const EdgeInsets.all(12),
//   //                     decoration: BoxDecoration(
//   //                       color: (isSynced ? AppColors.info : AppColors.warning)
//   //                           .withOpacity(0.1),
//   //                       borderRadius: BorderRadius.circular(12),
//   //                     ),
//   //                     child: Icon(
//   //                       isSynced ? Icons.cloud_done : Icons.sync_problem,
//   //                       color: isSynced ? AppColors.info : AppColors.warning,
//   //                       size: 24,
//   //                     ),
//   //                   ),
//   //                   const SizedBox(width: 16),
//   //                   Expanded(
//   //                     child: Column(
//   //                       crossAxisAlignment: CrossAxisAlignment.start,
//   //                       children: [
//   //                         Text(
//   //                           tree.species,
//   //                           style: const TextStyle(
//   //                             fontSize: 20,
//   //                             fontWeight: FontWeight.bold,
//   //                             color: AppColors.black,
//   //                           ),
//   //                         ),
//   //                         Text(
//   //                           isSynced ? 'Successfully Synced' : 'Pending Sync',
//   //                           style: TextStyle(
//   //                             fontSize: 14,
//   //                             color:
//   //                                 isSynced ? AppColors.info : AppColors.warning,
//   //                             fontWeight: FontWeight.w600,
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //                   ),
//   //                   Icon(
//   //                     isSynced ? Icons.check_circle : Icons.schedule,
//   //                     color: isSynced ? AppColors.success : AppColors.warning,
//   //                     size: 28,
//   //                   ),
//   //                 ],
//   //               ),
//   //               const SizedBox(height: 24),
//   //               Container(
//   //                 padding: const EdgeInsets.all(20),
//   //                 decoration: BoxDecoration(
//   //                   color: AppColors.grey50,
//   //                   borderRadius: BorderRadius.circular(16),
//   //                 ),
//   //                 child: Column(
//   //                   children: [
//   //                     _buildSyncDetailRow(
//   //                       'Status',
//   //                       isSynced ? 'Synced to Server' : 'Stored Locally',
//   //                       isSynced ? Icons.cloud_done : Icons.phone_android,
//   //                       isSynced ? AppColors.success : AppColors.warning,
//   //                     ),
//   //                     const Divider(height: 24),
//   //                     _buildSyncDetailRow(
//   //                       'Created',
//   //                       _formatDate(tree.createdAt),
//   //                       Icons.schedule,
//   //                       AppColors.info,
//   //                     ),
//   //                     if (tree.updatedAt != tree.createdAt) ...[
//   //                       const Divider(height: 24),
//   //                       _buildSyncDetailRow(
//   //                         'Last Updated',
//   //                         _formatDate(tree.updatedAt),
//   //                         Icons.update,
//   //                         AppColors.info,
//   //                       ),
//   //                     ],
//   //                     if (tree.serverId != null) ...[
//   //                       const Divider(height: 24),
//   //                       _buildSyncDetailRow(
//   //                         'Server ID',
//   //                         tree.serverId!,
//   //                         Icons.cloud,
//   //                         AppColors.success,
//   //                       ),
//   //                     ],
//   //                     const Divider(height: 24),
//   //                     _buildSyncDetailRow(
//   //                       'Location',
//   //                       '${tree.latitude.toStringAsFixed(6)}, ${tree.longitude.toStringAsFixed(6)}',
//   //                       Icons.location_on,
//   //                       AppColors.primaryGreen,
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               const SizedBox(height: 24),
//   //               Row(
//   //                 children: [
//   //                   Expanded(
//   //                     child: OutlinedButton(
//   //                       onPressed: () => Navigator.pop(context),
//   //                       style: OutlinedButton.styleFrom(
//   //                         side: BorderSide(color: AppColors.grey300),
//   //                         padding: const EdgeInsets.symmetric(vertical: 12),
//   //                         shape: RoundedRectangleBorder(
//   //                           borderRadius: BorderRadius.circular(12),
//   //                         ),
//   //                       ),
//   //                       child: const Text('Close'),
//   //                     ),
//   //                   ),
//   //                   if (!isSynced) ...[
//   //                     const SizedBox(width: 12),
//   //                     Expanded(
//   //                       flex: 2,
//   //                       child: ElevatedButton.icon(
//   //                         onPressed: () {
//   //                           Navigator.pop(context);
//   //                           _syncIndividualTree(tree);
//   //                         },
//   //                         icon: const Icon(Icons.sync, color: AppColors.white),
//   //                         label: const Text('Sync Now',
//   //                             style: TextStyle(color: AppColors.white)),
//   //                         style: ElevatedButton.styleFrom(
//   //                           backgroundColor: AppColors.primaryGreen,
//   //                           padding: const EdgeInsets.symmetric(vertical: 12),
//   //                           shape: RoundedRectangleBorder(
//   //                             borderRadius: BorderRadius.circular(12),
//   //                           ),
//   //                         ),
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ],
//   //               ),
//   //             ],
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   //new
//   @override
//   Widget build(BuildContext context) {
//     final treeProv = context.watch<TreeProvider>();
//
//     // 1) Global loading state
//     if (treeProv.isLoading) {
//       return Scaffold(
//         backgroundColor: AppColors.grey50,
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     // 2) Use provider data
//     final allTrees = treeProv.trees;
//     // final filteredTrees = _getFilteredAndSortedTrees(allTrees);
//     final filteredTrees = allTrees;
//
//     // 3) Global empty state (no trees at all) - wrapped with RefreshIndicator
//     if (allTrees.isEmpty) {
//       return Scaffold(
//         backgroundColor: AppColors.grey50,
//         body: RefreshIndicator(
//           onRefresh: () => context.read<TreeProvider>().syncTreesFromServer(),
//           color: Colors.green,
//           backgroundColor: Colors.white,
//           child: CustomScrollView(
//             controller: _scrollController,
//             physics: const AlwaysScrollableScrollPhysics(),
//             slivers: [
//               _buildSliverAppBar(0),
//               if (_showSearch) _buildSearchBar(),
//               _buildFilterSortControls(),
//               _buildEmptyStateSliver(),
//             ],
//           ),
//         ),
//       );
//     }
//
//     // 4) Normal list / grid UI wrapped with RefreshIndicator
//     return Scaffold(
//       backgroundColor: AppColors.grey50,
//       body: RefreshIndicator(
//         onRefresh: () => context.read<TreeProvider>().syncTreesFromServer(),
//         color: Colors.green,
//         backgroundColor: Colors.white,
//         child: CustomScrollView(
//           controller: _scrollController,
//           physics: const AlwaysScrollableScrollPhysics(), // REQUIRED for RefreshIndicator
//           slivers: [
//             _buildSliverAppBar(allTrees.length),
//             if (_showSearch) _buildSearchBar(),
//             _buildFilterSortControls(),
//             if (allTrees.isNotEmpty) _buildStatisticsCard(allTrees, filteredTrees),
//             filteredTrees.isEmpty
//                 ? _buildEmptyStateSliver()
//                 : _viewMode == 'list'
//                 ? _buildTreeListSliver(filteredTrees)
//                 : _buildTreeGridSliver(filteredTrees),
//           ],
//         ),
//       ),
//     );
//   }
//
// // ✓ Enhanced sync status badge
//   Widget _buildEnhancedSyncStatusBadge(TreeModel tree) {
//     final isSynced = tree.status == SyncStatus.synced;
//     return GestureDetector(
//       onTap: () => _showSyncHistory(tree),
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: isSynced ? AppColors.info : AppColors.warning,
//           shape: BoxShape.circle,
//           boxShadow: [
//             BoxShadow(
//               color: (isSynced ? AppColors.info : AppColors.warning).withOpacity(0.3),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Icon(
//           isSynced ? Icons.cloud_done : Icons.sync_problem,
//           color: AppColors.white,
//           size: 18,
//         ),
//       ),
//     );
//   }
//
// // ✓ Sync history modal
//   Widget _buildSyncHistoryModal(TreeModel tree) {
//     final isSynced = tree.status == SyncStatus.synced;
//
//     return Container(
//       margin: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(24),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             margin: const EdgeInsets.only(top: 12),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: AppColors.grey300,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: (isSynced ? AppColors.info : AppColors.warning).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(
//                         isSynced ? Icons.cloud_done : Icons.sync_problem,
//                         color: isSynced ? AppColors.info : AppColors.warning,
//                         size: 24,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             tree.species,
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.black,
//                             ),
//                           ),
//                           Text(
//                             isSynced ? 'Successfully Synced' : 'Pending Sync',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: isSynced ? AppColors.info : AppColors.warning,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(
//                       isSynced ? Icons.check_circle : Icons.schedule,
//                       color: isSynced ? AppColors.success : AppColors.warning,
//                       size: 28,
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: AppColors.grey50,
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Column(
//                     children: [
//                       _buildSyncDetailRow(
//                         'Status',
//                         isSynced ? 'Synced to Server' : 'Stored Locally',
//                         isSynced ? Icons.cloud_done : Icons.phone_android,
//                         isSynced ? AppColors.success : AppColors.warning,
//                       ),
//                       const Divider(height: 24),
//                       _buildSyncDetailRow(
//                         'Created',
//                         _formatDate(tree.createdAt),
//                         Icons.schedule,
//                         AppColors.info,
//                       ),
//                       if (tree.updatedAt != tree.createdAt) ...[
//                         const Divider(height: 24),
//                         _buildSyncDetailRow(
//                           'Last Updated',
//                           _formatDate(tree.updatedAt),
//                           Icons.update,
//                           AppColors.info,
//                         ),
//                       ],
//                       if (tree.serverId != null) ...[
//                         const Divider(height: 24),
//                         _buildSyncDetailRow(
//                           'Server ID',
//                           tree.serverId!,
//                           Icons.cloud,
//                           AppColors.success,
//                         ),
//                       ],
//                       const Divider(height: 24),
//                       _buildSyncDetailRow(
//                         'Location',
//                         '${tree.latitude.toStringAsFixed(6)}, ${tree.longitude.toStringAsFixed(6)}',
//                         Icons.location_on,
//                         AppColors.primaryGreen,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: OutlinedButton.styleFrom(
//                           side: BorderSide(color: AppColors.grey300),
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text('Close'),
//                       ),
//                     ),
//                     if (!isSynced) ...[
//                       const SizedBox(width: 12),
//                       Expanded(
//                         flex: 2,
//                         child: ElevatedButton.icon(
//                           onPressed: () {
//                             Navigator.pop(context);
//                             _syncIndividualTree(tree);
//                           },
//                           icon: const Icon(Icons.sync, color: AppColors.white),
//                           label: const Text('Sync Now',
//                               style: TextStyle(color: AppColors.white)),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: AppColors.primaryGreen,
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   Widget _buildSyncDetailRow(
//       String label, String value, IconData icon, Color color) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, color: color, size: 16),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: AppColors.grey600,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   color: AppColors.black,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // âœ… Enhanced tree card
//   Widget _buildEnhancedTreeCard(TreeModel tree, int index) {
//     return Container(
//       margin: EdgeInsets.fromLTRB(16, index == 0 ? 8 : 4, 16, 8),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 15,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
//             );
//           },
//           borderRadius: BorderRadius.circular(20),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Hero(
//                   tag: 'tree_${tree.species}_${tree.createdAt}',
//                   child: Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color:
//                               _getHealthColor(tree.condition).withOpacity(0.3),
//                           blurRadius: 8,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: tree.photoPath.isNotEmpty
//                           ? Image.file(
//                               File(tree.photoPath),
//                               width: 80,
//                               height: 80,
//                               fit: BoxFit.cover,
//                             )
//                           : Container(
//                               width: 80,
//                               height: 80,
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     _getHealthColor(tree.condition)
//                                         .withOpacity(0.2),
//                                     _getHealthColor(tree.condition)
//                                         .withOpacity(0.1),
//                                   ],
//                                 ),
//                               ),
//                               child: Icon(
//                                 Icons.eco,
//                                 color: _getHealthColor(tree.condition),
//                                 size: 40,
//                               ),
//                             ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               tree.species,
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: AppColors.black,
//                               ),
//                             ),
//                           ),
//                           _buildEnhancedSyncStatusBadge(tree),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: _getHealthColor(tree.condition)
//                                   .withOpacity(0.15),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Icon(
//                                   _getHealthIcon(tree.condition),
//                                   size: 14,
//                                   color: _getHealthColor(tree.condition),
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   tree.condition,
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w600,
//                                     color: _getHealthColor(tree.condition),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           if (tree.age.isNotEmpty)
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 8, vertical: 4),
//                               decoration: BoxDecoration(
//                                 color: AppColors.info.withOpacity(0.15),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Text(
//                                 '${tree.age} years',
//                                 style: const TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                   color: AppColors.info,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.schedule,
//                             size: 14,
//                             color: AppColors.grey600,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             _formatDate(tree.createdAt),
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: AppColors.grey600,
//                             ),
//                           ),
//                           const Spacer(),
//                           _buildEnhancedActionButtons(tree),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // âœ… Enhanced action buttons
//   Widget _buildEnhancedActionButtons(TreeModel tree) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (tree.status != SyncStatus.synced)
//           IconButton(
//             icon: const Icon(Icons.sync, size: 18),
//             color: AppColors.warning,
//             tooltip: "Sync Tree",
//             onPressed: () => _syncIndividualTree(tree),
//           ),
//         IconButton(
//           icon: const Icon(Icons.history, size: 18),
//           color: AppColors.info,
//           tooltip: "Sync History",
//           onPressed: () => _showSyncHistory(tree),
//         ),
//         PopupMenuButton<String>(
//           icon: Icon(Icons.more_vert, size: 18, color: AppColors.grey600),
//           onSelected: (value) {
//             switch (value) {
//               case 'edit':
//                 Navigator.of(context).push(
//                   MaterialPageRoute(builder: (_) => EditTreeScreen(tree: tree)),
//                 );
//                 break;
//               case 'view':
//                 Navigator.of(context).push(
//                   MaterialPageRoute(
//                       builder: (_) => TreeDetailScreen(tree: tree)),
//                 );
//                 break;
//             }
//           },
//           itemBuilder: (context) => [
//             const PopupMenuItem(
//               value: 'view',
//               child: Row(
//                 children: [
//                   Icon(Icons.visibility, size: 16),
//                   SizedBox(width: 8),
//                   Text('View Details'),
//                 ],
//               ),
//             ),
//             const PopupMenuItem(
//               value: 'edit',
//               child: Row(
//                 children: [
//                   Icon(Icons.edit, size: 16),
//                   SizedBox(width: 8),
//                   Text('Edit Tree'),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   // âœ… ADD ALL MISSING SLIVER METHODS
//
//   // Widget _buildSliverAppBar(int totalTrees) {
//   //   return SliverAppBar(
//   //     expandedHeight: 120.0,
//   //     floating: true,
//   //     pinned: true,
//   //     elevation: 0,
//   //     flexibleSpace: Container(
//   //       decoration: const BoxDecoration(
//   //         gradient: AppColors.primaryGradient,
//   //       ),
//   //     ),
//   //     // leading: IconButton(
//   //     //   icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
//   //     //   onPressed: () => Navigator.pop(context),
//   //     // ),
//   //     title: AnimatedSwitcher(
//   //       duration: const Duration(milliseconds: 300),
//   //       child: _showSearch
//   //           ? const SizedBox.shrink()
//   //           : Column(
//   //               mainAxisSize: MainAxisSize.min,
//   //               children: [
//   //                 Row(
//   //                   mainAxisSize: MainAxisSize.min,
//   //                   children: [
//   //                     Container(
//   //                       padding: const EdgeInsets.all(6),
//   //                       decoration: BoxDecoration(
//   //                         color: AppColors.white.withOpacity(0.2),
//   //                         borderRadius: BorderRadius.circular(8),
//   //                       ),
//   //                       child: const Icon(Icons.eco,
//   //                           color: AppColors.white, size: 20),
//   //                     ),
//   //                     const SizedBox(width: 8),
//   //                     const Text(
//   //                       'My Trees',
//   //                       style: TextStyle(
//   //                         color: AppColors.white,
//   //                         fontSize: 22,
//   //                         fontWeight: FontWeight.bold,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //                 Text(
//   //                   '$totalTrees captured',
//   //                   style: TextStyle(
//   //                     color: AppColors.white.withOpacity(0.9),
//   //                     fontSize: 12,
//   //                     fontWeight: FontWeight.w500,
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //     ),
//   //     centerTitle: true,
//   //     actions: [
//   //       AnimatedSwitcher(
//   //         duration: const Duration(milliseconds: 200),
//   //         child: _showSearch
//   //             ? IconButton(
//   //                 key: const ValueKey('close_search'),
//   //                 icon: const Icon(Icons.close, color: AppColors.white),
//   //                 onPressed: _toggleSearch,
//   //               )
//   //             : Row(
//   //                 mainAxisSize: MainAxisSize.min,
//   //                 children: [
//   //                   IconButton(
//   //                     key: const ValueKey('search'),
//   //                     icon: const Icon(Icons.search, color: AppColors.white),
//   //                     onPressed: _toggleSearch,
//   //                   ),
//   //                   IconButton(
//   //                     key: const ValueKey('view_mode'),
//   //                     icon: Icon(
//   //                       _viewMode == 'list' ? Icons.grid_view : Icons.list,
//   //                       color: AppColors.white,
//   //                     ),
//   //                     onPressed: () => setState(() {
//   //                       _viewMode = _viewMode == 'list' ? 'grid' : 'list';
//   //                     }),
//   //                   ),
//   //                   IconButton(
//   //                     key: const ValueKey('map'),
//   //                     icon: const Icon(Icons.map, color: AppColors.white),
//   //                     tooltip: "View All Trees on Map",
//   //                     onPressed: () {
//   //                       Navigator.of(context).push(
//   //                         MaterialPageRoute(
//   //                             builder: (_) => const MapAllTreesScreen()),
//   //                       );
//   //                     },
//   //                   ),
//   //                 ],
//   //               ),
//   //       ),
//   //     ],
//   //   );
//   // }
//   Widget _buildSliverAppBar(int totalTrees) {
//     return SliverAppBar(
//       expandedHeight: 100.0,
//       floating: false, // fixed visible app bar
//       pinned: true,
//       elevation: 0,
//       backgroundColor: Colors.transparent,
//       flexibleSpace: Container(
//         decoration: BoxDecoration(
//           gradient: AppColors.primaryGradient,
//           borderRadius: const BorderRadius.only(
//             bottomLeft: Radius.circular(24),
//             bottomRight: Radius.circular(24),
//           ),
//         ),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         child: Align(
//           alignment: Alignment.bottomCenter,
//           child: AnimatedSwitcher(
//             duration: const Duration(milliseconds: 300),
//             child: _showSearch
//                 ? const SizedBox.shrink()
//                 : Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: AppColors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(24),
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(4),
//                               decoration: BoxDecoration(
//                                 color: AppColors.white.withOpacity(0.4),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: const Icon(
//                                 Icons.eco,
//                                 color: AppColors.white,
//                                 size: 18,
//                               ),
//                             ),
//                             const SizedBox(width: 6),
//                             const Text(
//                               'My Trees',
//                               style: TextStyle(
//                                 color: AppColors.white,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 3),
//                         Text(
//                           '$totalTrees captured',
//                           style: TextStyle(
//                             color: AppColors.white.withOpacity(0.85),
//                             fontSize: 11,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//           ),
//         ),
//       ),
//       centerTitle: true,
//       automaticallyImplyLeading: false,
//       actions: [
//         AnimatedSwitcher(
//           duration: const Duration(milliseconds: 200),
//           child: _showSearch
//               ? IconButton(
//                   key: const ValueKey('close_search'),
//                   icon: const Icon(Icons.close, color: AppColors.white),
//                   onPressed: _toggleSearch,
//                 )
//               : Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     IconButton(
//                       key: const ValueKey('search'),
//                       icon: const Icon(Icons.search, color: AppColors.white),
//                       onPressed: _toggleSearch,
//                     ),
//                     const SizedBox(width: 10),
//                     IconButton(
//                       key: const ValueKey('view_mode'),
//                       icon: Icon(
//                         _viewMode == 'list' ? Icons.grid_view : Icons.list,
//                         color: AppColors.white,
//                       ),
//                       onPressed: () => setState(() {
//                         _viewMode = _viewMode == 'list' ? 'grid' : 'list';
//                       }),
//                     ),
//                     // Removed map icon as per request, uncomment if needed
//                     // const SizedBox(width: 10),
//                     // IconButton(
//                     //   key: const ValueKey('map'),
//                     //   icon: const Icon(Icons.map, color: AppColors.white),
//                     //   tooltip: "View All Trees on Map",
//                     //   onPressed: () {
//                     //     Navigator.of(context).push(
//                     //       MaterialPageRoute(
//                     //         builder: (_) => const MapAllTreesScreen(),
//                     //       ),
//                     //     );
//                     //   },
//                     // ),
//                   ],
//                 ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSearchBar() {
//     return SliverToBoxAdapter(
//       child: FadeTransition(
//         opacity: _searchAnimation,
//         child: Container(
//           margin: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: _searchController,
//             autofocus: true,
//             decoration: InputDecoration(
//               hintText: 'Search by species, condition, or notes...',
//               hintStyle: TextStyle(color: AppColors.grey600),
//               prefixIcon: Container(
//                 margin: const EdgeInsets.all(12),
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryGreen.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(Icons.search,
//                     color: AppColors.primaryGreen, size: 20),
//               ),
//               border: InputBorder.none,
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFilterSortControls() {
//     return SliverToBoxAdapter(
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         child: Row(
//           children: [
//             Expanded(
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: AppColors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: AppColors.grey300),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButton<String>(
//                     value: _selectedFilter,
//                     icon: const Icon(Icons.keyboard_arrow_down,
//                         color: AppColors.primaryGreen),
//                     items: [
//                       'All',
//                       'Healthy',
//                       'At Risk',
//                       'Critical',
//                       'Synced',
//                       'Pending'
//                     ]
//                         .map((filter) => DropdownMenuItem(
//                               value: filter,
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     _getFilterIcon(filter),
//                                     size: 16,
//                                     color: _getFilterColor(filter),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     filter,
//                                     style: const TextStyle(fontSize: 14),
//                                   ),
//                                 ],
//                               ),
//                             ))
//                         .toList(),
//                     onChanged: (value) =>
//                         setState(() => _selectedFilter = value!),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: AppColors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: AppColors.grey300),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButton<String>(
//                     value: _sortBy,
//                     icon: const Icon(Icons.sort, color: AppColors.primaryGreen),
//                     items: const [
//                       DropdownMenuItem(
//                           value: 'newest', child: Text('Newest First')),
//                       DropdownMenuItem(
//                           value: 'oldest', child: Text('Oldest First')),
//                       DropdownMenuItem(
//                           value: 'species', child: Text('By Species')),
//                       DropdownMenuItem(
//                           value: 'condition', child: Text('By Condition')),
//                     ],
//                     onChanged: (value) => setState(() => _sortBy = value!),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatisticsCard(
//       List<TreeModel> allTrees, List<TreeModel> filteredTrees) {
//     final healthyCount =
//         allTrees.where((t) => t.condition.toLowerCase() == 'good').length;
//     final syncedCount =
//         allTrees.where((t) => t.status == SyncStatus.synced).length;
//     final pendingCount = allTrees.length - syncedCount;
//
//     return SliverToBoxAdapter(
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.primaryGreen.withOpacity(0.3),
//               blurRadius: 15,
//               offset: const Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.analytics, color: AppColors.white, size: 24),
//                 SizedBox(width: 12),
//                 Text(
//                   'Quick Stats',
//                   style: TextStyle(
//                     color: AppColors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                     child: _buildStatItem(
//                         'Total', '${allTrees.length}', Icons.eco)),
//                 Expanded(
//                     child: _buildStatItem(
//                         'Healthy', '$healthyCount', Icons.check_circle)),
//                 Expanded(
//                     child: _buildStatItem(
//                         'Synced', '$syncedCount', Icons.cloud_done)),
//                 Expanded(
//                     child: _buildStatItem(
//                         'Pending', '$pendingCount', Icons.sync_problem)),
//               ],
//             ),
//             if (filteredTrees.length != allTrees.length) ...[
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Text(
//                   'Showing ${filteredTrees.length} of ${allTrees.length} trees',
//                   style: const TextStyle(
//                     color: AppColors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatItem(String label, String value, IconData icon) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: AppColors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, color: AppColors.white, size: 20),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: AppColors.white,
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         Text(
//           label,
//           style: TextStyle(
//             color: AppColors.white.withOpacity(0.9),
//             fontSize: 12,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildLoadingSliver() {
//     return const SliverFillRemaining(
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(color: AppColors.primaryGreen),
//             SizedBox(height: 16),
//             Text(
//               'Loading your trees...',
//               style: TextStyle(
//                 color: AppColors.grey600,
//                 fontSize: 16,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyStateSliver() {
//     return SliverFillRemaining(
//       child: Center(
//         child: FadeTransition(
//           opacity: _fadeAnimation,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryGreen.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.eco,
//                   size: 60,
//                   color: AppColors.primaryGreen,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Text(
//                 _searchQuery.isNotEmpty
//                     ? 'No trees match your search'
//                     : _selectedFilter != 'All'
//                         ? 'No trees match this filter'
//                         : 'No trees captured yet',
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.black,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 _searchQuery.isNotEmpty
//                     ? 'Try adjusting your search terms'
//                     : _selectedFilter != 'All'
//                         ? 'Try changing the filter'
//                         : 'Start by capturing your first tree! ðŸŒ±',
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: AppColors.grey600,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24),
//               if (_searchQuery.isEmpty && _selectedFilter == 'All')
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) => const CaptureTreeScreen()),
//                     );
//                   },
//                   icon: const Icon(Icons.add_a_photo, color: AppColors.white),
//                   label: const Text('Capture Tree',
//                       style: TextStyle(color: AppColors.white)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.primaryGreen,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 24, vertical: 12),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTreeListSliver(List<TreeModel> trees) {
//     return SliverList(
//       delegate: SliverChildBuilderDelegate(
//         (context, index) {
//           return FadeTransition(
//             opacity: _fadeAnimation,
//             child: _buildEnhancedTreeCard(trees[index], index),
//           );
//         },
//         childCount: trees.length,
//       ),
//     );
//   }
//
//   Widget _buildTreeGridSliver(List<TreeModel> trees) {
//     return SliverPadding(
//       padding: const EdgeInsets.all(16),
//       sliver: SliverGrid(
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           crossAxisSpacing: 16,
//           mainAxisSpacing: 16,
//           childAspectRatio: 0.8,
//         ),
//         delegate: SliverChildBuilderDelegate(
//           (context, index) {
//             return FadeTransition(
//               opacity: _fadeAnimation,
//               child: _buildGridTreeCard(trees[index]),
//             );
//           },
//           childCount: trees.length,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildGridTreeCard(TreeModel tree) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 15,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
//             );
//           },
//           borderRadius: BorderRadius.circular(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 flex: 3,
//                 child: Container(
//                   width: double.infinity,
//                   decoration: const BoxDecoration(
//                     borderRadius:
//                         BorderRadius.vertical(top: Radius.circular(20)),
//                   ),
//                   child: Stack(
//                     children: [
//                       ClipRRect(
//                         borderRadius: const BorderRadius.vertical(
//                             top: Radius.circular(20)),
//                         child: tree.photoPath.isNotEmpty
//                             ? Image.file(
//                                 File(tree.photoPath),
//                                 width: double.infinity,
//                                 height: double.infinity,
//                                 fit: BoxFit.cover,
//                               )
//                             : Container(
//                                 width: double.infinity,
//                                 height: double.infinity,
//                                 decoration: BoxDecoration(
//                                   gradient: LinearGradient(
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                     colors: [
//                                       _getHealthColor(tree.condition)
//                                           .withOpacity(0.3),
//                                       _getHealthColor(tree.condition)
//                                           .withOpacity(0.1),
//                                     ],
//                                   ),
//                                 ),
//                                 child: Icon(
//                                   Icons.eco,
//                                   color: _getHealthColor(tree.condition),
//                                   size: 48,
//                                 ),
//                               ),
//                       ),
//                       Positioned(
//                         top: 12,
//                         right: 12,
//                         child: _buildEnhancedSyncStatusBadge(tree),
//                       ),
//                       Positioned(
//                         top: 12,
//                         left: 12,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 8, vertical: 4),
//                           decoration: BoxDecoration(
//                             color: _getHealthColor(tree.condition)
//                                 .withOpacity(0.9),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 _getHealthIcon(tree.condition),
//                                 size: 12,
//                                 color: AppColors.white,
//                               ),
//                               const SizedBox(width: 4),
//                               Text(
//                                 tree.condition,
//                                 style: const TextStyle(
//                                   fontSize: 10,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.white,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Expanded(
//                 flex: 2,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         tree.species,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.black,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 4),
//                       if (tree.age.isNotEmpty)
//                         Text(
//                           'Age: ${tree.age} years',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: AppColors.grey600,
//                           ),
//                         ),
//                       const Spacer(),
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.schedule,
//                             size: 12,
//                             color: AppColors.grey600,
//                           ),
//                           const SizedBox(width: 4),
//                           Expanded(
//                             child: Text(
//                               _formatDate(tree.createdAt),
//                               style: TextStyle(
//                                 fontSize: 10,
//                                 color: AppColors.grey600,
//                               ),
//                             ),
//                           ),
//                           _buildCompactActionButtons(tree),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCompactActionButtons(TreeModel tree) {
//     return PopupMenuButton<String>(
//       icon: Icon(Icons.more_vert, size: 16, color: AppColors.grey600),
//       onSelected: (value) {
//         switch (value) {
//           case 'edit':
//             Navigator.of(context).push(
//               MaterialPageRoute(builder: (_) => EditTreeScreen(tree: tree)),
//             );
//             break;
//           case 'view':
//             Navigator.of(context).push(
//               MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
//             );
//             break;
//           case 'sync':
//             if (tree.status != SyncStatus.synced) {
//               _syncIndividualTree(tree);
//             }
//             break;
//           case 'history':
//             _showSyncHistory(tree);
//             break;
//         }
//       },
//       itemBuilder: (context) => [
//         const PopupMenuItem(
//           value: 'view',
//           child: Row(
//             children: [
//               Icon(Icons.visibility, size: 16),
//               SizedBox(width: 8),
//               Text('View Details'),
//             ],
//           ),
//         ),
//         const PopupMenuItem(
//           value: 'edit',
//           child: Row(
//             children: [
//               Icon(Icons.edit, size: 16),
//               SizedBox(width: 8),
//               Text('Edit'),
//             ],
//           ),
//         ),
//         if (tree.status != SyncStatus.synced)
//           const PopupMenuItem(
//             value: 'sync',
//             child: Row(
//               children: [
//                 Icon(Icons.sync, size: 16),
//                 SizedBox(width: 8),
//                 Text('Sync Now'),
//               ],
//             ),
//           ),
//         const PopupMenuItem(
//           value: 'history',
//           child: Row(
//             children: [
//               Icon(Icons.history, size: 16),
//               SizedBox(width: 8),
//               Text('Sync History'),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // âœ… Helper functions
//   Color _getHealthColor(String condition) {
//     switch (condition.toLowerCase()) {
//       case 'good':
//         return AppColors.success;
//       case 'fair':
//         return AppColors.warning;
//       case 'poor':
//         return AppColors.error;
//       default:
//         return AppColors.grey600;
//     }
//   }
//
//   IconData _getHealthIcon(String condition) {
//     switch (condition.toLowerCase()) {
//       case 'good':
//         return Icons.check_circle;
//       case 'fair':
//         return Icons.warning;
//       case 'poor':
//         return Icons.error;
//       default:
//         return Icons.help;
//     }
//   }
//
//   IconData _getFilterIcon(String filter) {
//     switch (filter) {
//       case 'All':
//         return Icons.all_inclusive;
//       case 'Healthy':
//         return Icons.check_circle;
//       case 'At Risk':
//         return Icons.warning;
//       case 'Critical':
//         return Icons.error;
//       case 'Synced':
//         return Icons.cloud_done;
//       case 'Pending':
//         return Icons.sync_problem;
//       default:
//         return Icons.help;
//     }
//   }
//
//   Color _getFilterColor(String filter) {
//     switch (filter) {
//       case 'All':
//         return AppColors.primaryGreen;
//       case 'Healthy':
//         return AppColors.success;
//       case 'At Risk':
//         return AppColors.warning;
//       case 'Critical':
//         return AppColors.error;
//       case 'Synced':
//         return AppColors.info;
//       case 'Pending':
//         return AppColors.warning;
//       default:
//         return AppColors.grey600;
//     }
//   }
//
//   String _formatDate(DateTime? date) {
//     if (date == null) return 'N/A';
//
//     final now = DateTime.now();
//     final difference = now.difference(date);
//
//     if (difference.inDays == 0) {
//       return 'Today';
//     } else if (difference.inDays == 1) {
//       return 'Yesterday';
//     } else if (difference.inDays < 7) {
//       return '${difference.inDays} days ago';
//     } else {
//       return '${date.day}/${date.month}/${date.year}';
//     }
//   }
// }




//new cl

// lib/features/tree_list/screens/tree_list_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/services/api_client.dart';
import 'package:provider/provider.dart';
import 'package:geo_tagging/features/tree_capture/screens/capture_tree_screen.dart';
import '../../../core/services/tree_provider.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/tree_model.dart';
import '../../map/screens/map_all_trees_screen.dart';
import 'edit_tree_screen.dart';
import 'tree_detail_screen.dart';

class TreeListScreen extends StatefulWidget {
  const TreeListScreen({super.key});

  @override
  State<TreeListScreen> createState() => _TreeListScreenState();
}

class _TreeListScreenState extends State<TreeListScreen>
    with TickerProviderStateMixin {
  // UI State
  String _selectedFilter = 'All';
  String _sortBy = 'newest';
  String _searchQuery = '';
  String _viewMode = 'list';
  bool _showSearch = false;

  // Controllers
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  late AnimationController _searchAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _searchAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    // ✅ CRITICAL FIX: Load trees after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //atharwa sync
      // context.read<TreeProvider>().syncTreesFromServer();
      _loadTrees();
    //   final prov = context.read<TreeProvider>();
    // print('🌳 initState: loading pending trees from local DB only');
    // await prov.refresh(); // reads from DBHelper.getAllTrees()
    // if (mounted) setState(() {});
    });
  }

  // ✅ NEW: Comprehensive tree loading method
  // Future<void> _loadTrees() async {
  //   final treeProvider = context.read<TreeProvider>();

  //   print('🖥️ TreeListScreen _loadTrees() START');
  //   print('🖥️ treeProv.trees.length BEFORE = ${treeProvider.trees.length}');

  //   try {
  //     // STEP 1: Load from server first (this should get your 23 trees)
  //     await treeProvider.syncTreesFromServer();
  //     print('🖥️ treeProv.trees.length AFTER sync = ${treeProvider.trees.length}');

  //     // STEP 2: If still empty, try local DB
  //     if (treeProvider.trees.isEmpty) {
  //       await treeProvider.loadTreesFromDB();
  //       print('🖥️ treeProv.trees.length AFTER DB = ${treeProvider.trees.length}');
  //     }

  //     // Force UI rebuild
  //     if (mounted) {
  //       setState(() {});
  //     }
  //   } catch (e) {
  //     print('❌ Error loading trees: $e');
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error loading trees: $e'),
  //           backgroundColor: AppColors.error,
  //         ),
  //       );
  //     }
  //   }
  // }
  //atharwa sync 
//   Future<void> _loadTrees() async {
//   final treeProvider = context.read<TreeProvider>();

//   print('🖥️ TreeListScreen _loadTrees() START');
//   print('🖥️ BEFORE syncTreesFromServer: trees.len=${treeProvider.trees.length}');

//   try {
//     await treeProvider.syncTreesFromServer();
//     print('🖥️ AFTER syncTreesFromServer: trees.len=${treeProvider.trees.length}');
//   } catch (e) {
//     print('❌ syncTreesFromServer threw inside _loadTrees: $e');
//   }

//   print('🖥️ CALLING refresh() to reload from local DB...');
//   await treeProvider.refresh();
//   print('🖥️ AFTER refresh(): trees.len=${treeProvider.trees.length}');
//   for (final t in treeProvider.trees) {
//     print('🌳 UI tree: id=${t.id}, species=${t.species}, status=${t.status}, '
//         'lat=${t.latitude}, lon=${t.longitude}, createdAt=${t.createdAt}');
//   }

//   if (mounted) {
//     setState(() {});
//   }

//   print('🖥️ TreeListScreen _loadTrees() END');
// }
// Future<void> _loadTrees() async {
//   final treeProvider = context.read<TreeProvider>();

//   print('🖥️ _loadTrees() LOCAL ONLY START');
//   await treeProvider.refresh(); // uses DBHelper.getAllTrees()
//   print('🖥️ _loadTrees() AFTER refresh trees.len=${treeProvider.trees.length}');
//   for (final t in treeProvider.trees) {
//     print('🌿 local tree: id=${t.id}, species=${t.species}, status=${t.status}');
//   }
//   if (mounted) setState(() {});
//   print('🖥️ _loadTrees() LOCAL ONLY END');
// }
// Future<void> _loadTrees() async {
//   final treeProvider = context.read<TreeProvider>();

//   print('🖥️ _loadTrees() LOCAL ONLY START');
//   await treeProvider.refresh(); // just reads DBHelper.getAllTrees()
//   print('🖥️ _loadTrees() AFTER refresh trees.len=${treeProvider.trees.length}');
//   for (final t in treeProvider.trees) {
//     print('🌿 local tree: id=${t.id}, species=${t.species}, status=${t.status}');
//   }
//   if (mounted) setState(() {});
//   print('🖥️ _loadTrees() LOCAL ONLY END');
// }
Future<void> _loadTrees() async {
  final treeProvider = context.read<TreeProvider>();

  print('🖥️ TreeListScreen _loadTrees() START');
  try {
    await treeProvider.refresh(); // this already reads DB with LIMIT 50 [file:13]
    print('🖥️ _loadTrees AFTER refresh trees.len=${treeProvider.trees.length}');
    if (mounted) setState(() {});
  } catch (e) {
    print('❌ Error loading trees: $e');
  }
}

Future<void> _onFilterChanged(String value) async {
  setState(() => _selectedFilter = value);

  final prov = context.read<TreeProvider>();

  if (value == 'Pending') {
    await prov.refresh();            // pending only from DB
  } else if (value == 'Synced') {
    await prov.loadSyncedFromDB();   // you add this in TreeProvider
  } else {
    await prov.loadTreesFromDB();    // all trees from DB
  }

  if (mounted) setState(() {});
}




//ta


  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _searchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _searchAnimationController, curve: Curves.easeInOut),
    );

    _animationController.forward();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchAnimationController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<TreeModel> _getFilteredAndSortedTrees(List<TreeModel> trees) {
    List<TreeModel> filtered = List.from(trees);
    for (final t in trees) {
     print('FILTER BASE: id=${t.id}, species=${t.species}, status=${t.status}');
   }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((tree) {
        return tree.species.toLowerCase().contains(_searchQuery) ||
            tree.condition.toLowerCase().contains(_searchQuery) ||
            tree.notes.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    // Status filter
    switch (_selectedFilter) {
      case 'Healthy':
        filtered = filtered.where((t) => t.condition.toLowerCase().contains('good')).toList();
        break;
      case 'At Risk':
        filtered = filtered.where((t) => t.condition.toLowerCase().contains('fair')).toList();
        break;
      case 'Critical':
        filtered = filtered.where((t) => t.condition.toLowerCase().contains('poor')).toList();
        break;
      case 'Synced':
        filtered = filtered.where((t) => t.status == SyncStatus.synced).toList();
        break;
      case 'Pending':
        filtered = filtered.where((t) => t.status != SyncStatus.synced).toList();
        break;
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        break;
      case 'oldest':
        filtered.sort((a, b) => (a.createdAt ?? DateTime.now())
            .compareTo(b.createdAt ?? DateTime.now()));
        break;
      case 'species':
        filtered.sort((a, b) => a.species.compareTo(b.species));
        break;
      case 'condition':
        filtered.sort((a, b) => a.condition.compareTo(b.condition));
        break;
    }

    return filtered;
  }

  void _toggleSearch() {
    setState(() {
      _showSearch = !_showSearch;
    });

    if (_showSearch) {
      _searchAnimationController.forward();
    } else {
      _searchAnimationController.reverse();
      _searchController.clear();
    }
  }

  void _showSyncHistory(TreeModel tree) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildSyncHistoryModal(tree),
    );
  }

  // Future<void> _syncIndividualTree(TreeModel tree) async {
  //   if (tree.status == SyncStatus.synced) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('🌳 Tree is already synced!'),
  //         backgroundColor: AppColors.success,
  //       ),
  //     );
  //     return;
  //   }

  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) => AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const CircularProgressIndicator(color: AppColors.primaryGreen),
  //           const SizedBox(height: 16),
  //           Text('Syncing ${tree.species}...'),
  //         ],
  //       ),
  //     ),
  //   );

  //   try {
  //     final treeProvider = context.read<TreeProvider>();
  //     final result = await SyncService.instance.syncSingleTree(tree, treeProvider);

  //     if (mounted) Navigator.pop(context);

  //     if (result['success'] == true) {
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content: Text('✅ ${tree.species} synced successfully!'),
  //             backgroundColor: AppColors.success,
  //             behavior: SnackBarBehavior.floating,
  //           ),
  //         );
  //       }
  //     } else {
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content: Text('❌ Failed to sync ${tree.species}:\n${result['error']}'),
  //             backgroundColor: AppColors.error,
  //             behavior: SnackBarBehavior.floating,
  //             duration: const Duration(seconds: 4),
  //           ),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       Navigator.pop(context);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('❌ Sync error: $e'),
  //           backgroundColor: AppColors.error,
  //           behavior: SnackBarBehavior.floating,
  //         ),
  //       );
  //     }
  //   }
  // }
  Future<void> _syncIndividualTree(TreeModel tree) async {
  if (tree.id == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ Cannot sync: local ID missing'),
        backgroundColor: AppColors.error,
      ),
    );
    return;
  }

  // Already synced? Show info and return
  if (tree.status == SyncStatus.synced) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🌳 Tree is already synced!'),
        backgroundColor: AppColors.success,
      ),
    );
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.primaryGreen),
          SizedBox(height: 16),
          Text('Syncing tree...'),
        ],
      ),
    ),
  );

  try {
    final api = ApiClient();
    final resp = await api.syncSingleTree(tree);
    final serverId = resp['tree_id']?.toString();

    if (serverId == null) {
      throw Exception('No tree_id returned');
    }

    await context.read<TreeProvider>().markAsSynced(
      tree.id!,
      serverId: serverId,
    );

    if (mounted) {
      Navigator.pop(context); // close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${tree.species} synced successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      Navigator.pop(context); // close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Sync failed: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Consumer<TreeProvider>(
      builder: (context, treeProv, child) {
        print('🖥️ TreeListScreen build: isLoading=${treeProv.isLoading}, '
            'trees.len=${treeProv.trees.length}');

        // 1. Global loading state
        if (treeProv.isLoading) {
          return Scaffold(
            backgroundColor: AppColors.grey50,
            appBar: AppBar(
              title: const Text('Loading Trees...'),
              backgroundColor: AppColors.primaryGreen,
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primaryGreen),
                  SizedBox(height: 16),
                  Text(
                    'Loading your trees...',
                    style: TextStyle(fontSize: 16, color: AppColors.grey600),
                  ),
                ],
              ),
            ),
          );
        }

        // 2. Get filtered trees
        final allTrees = treeProv.trees;
        final filteredTrees = _getFilteredAndSortedTrees(allTrees);

        // 3. Global empty state (no trees at all)
        if (allTrees.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.grey50,
            body: RefreshIndicator(
              onRefresh: _loadTrees,
              color: Colors.green,
              backgroundColor: Colors.white,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildSliverAppBar(0),
                  if (_showSearch) _buildSearchBar(),
                  _buildFilterSortControls(),
                  _buildEmptyStateSliver(),
                ],
              ),
            ),
          );
        }

        // 4. Normal list/grid UI
        return Scaffold(
          backgroundColor: AppColors.grey50,
          body: RefreshIndicator(
            onRefresh: _loadTrees,
            color: Colors.green,
            backgroundColor: Colors.white,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildSliverAppBar(allTrees.length),
                if (_showSearch) _buildSearchBar(),
                _buildFilterSortControls(),
                if (allTrees.isNotEmpty) _buildStatisticsCard(allTrees, filteredTrees),
                filteredTrees.isEmpty
                    ? _buildEmptyStateSliver()
                    : _viewMode == 'list'
                    ? _buildTreeListSliver(filteredTrees)
                    : _buildTreeGridSliver(filteredTrees),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSliverAppBar(int totalTrees) {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _showSearch
                ? const SizedBox.shrink()
                : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.eco, color: AppColors.white, size: 18),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'My Trees',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$totalTrees captured',
                    style: TextStyle(
                      color: AppColors.white.withOpacity(0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      centerTitle: true,
      automaticallyImplyLeading: false,
      actions: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _showSearch
              ? IconButton(
            key: const ValueKey('close_search'),
            icon: const Icon(Icons.close, color: AppColors.white),
            onPressed: _toggleSearch,
          )
              : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const ValueKey('search'),
                icon: const Icon(Icons.search, color: AppColors.white),
                onPressed: _toggleSearch,
              ),
              const SizedBox(width: 10),
              IconButton(
                key: const ValueKey('view_mode'),
                icon: Icon(
                  _viewMode == 'list' ? Icons.grid_view : Icons.list,
                  color: AppColors.white,
                ),
                onPressed: () => setState(() {
                  _viewMode = _viewMode == 'list' ? 'grid' : 'list';
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _searchAnimation,
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search by species, condition, or notes...',
              hintStyle: TextStyle(color: AppColors.grey600),
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.search, color: AppColors.primaryGreen, size: 20),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSortControls() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.grey300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedFilter,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryGreen),
                    items: ['All', 'Healthy', 'At Risk', 'Critical', 'Synced', 'Pending']
                        .map((filter) => DropdownMenuItem(
                      value: filter,
                      child: Row(
                        children: [
                          Icon(_getFilterIcon(filter), size: 16, color: _getFilterColor(filter)),
                          const SizedBox(width: 8),
                          Text(filter, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ))
                        .toList(),
                    // onChanged: (value) => setState(() => _selectedFilter = value!),
                    onChanged: (value) {
  if (value != null) {
    _onFilterChanged(value);
  }
},

                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.grey300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    icon: const Icon(Icons.sort, color: AppColors.primaryGreen),
                    items: const [
                      DropdownMenuItem(value: 'newest', child: Text('Newest First')),
                      DropdownMenuItem(value: 'oldest', child: Text('Oldest First')),
                      DropdownMenuItem(value: 'species', child: Text('By Species')),
                      DropdownMenuItem(value: 'condition', child: Text('By Condition')),
                    ],
                    onChanged: (value) => setState(() => _sortBy = value!),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(List<TreeModel> allTrees, List<TreeModel> filteredTrees) {
    final healthyCount = allTrees.where((t) => t.condition.toLowerCase().contains('good')).length;
    final syncedCount = allTrees.where((t) => t.status == SyncStatus.synced).length;
    final pendingCount = allTrees.length - syncedCount;

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: AppColors.white, size: 24),
                SizedBox(width: 12),
                Text(
                  'Quick Stats',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatItem('Total', '${allTrees.length}', Icons.eco)),
                Expanded(child: _buildStatItem('Healthy', '$healthyCount', Icons.check_circle)),
                Expanded(child: _buildStatItem('Synced', '$syncedCount', Icons.cloud_done)),
                Expanded(child: _buildStatItem('Pending', '$pendingCount', Icons.sync_problem)),
              ],
            ),
            if (filteredTrees.length != allTrees.length) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Showing ${filteredTrees.length} of ${allTrees.length} trees',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.white, size: 20),
        ),
        const SizedBox(height: 4),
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
          style: TextStyle(
            color: AppColors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyStateSliver() {
    return SliverFillRemaining(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.eco, size: 60, color: AppColors.primaryGreen),
              ),
              const SizedBox(height: 24),
              Text(
                _searchQuery.isNotEmpty
                    ? 'No trees match your search'
                    : _selectedFilter != 'All'
                    ? 'No trees match this filter'
                    : 'No trees captured yet',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Try adjusting your search terms'
                    : _selectedFilter != 'All'
                    ? 'Try changing the filter'
                    : 'Start by capturing your first tree! 🌱',
                style: TextStyle(fontSize: 16, color: AppColors.grey600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (_searchQuery.isEmpty && _selectedFilter == 'All')
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CaptureTreeScreen()),
                    );
                  },
                  icon: const Icon(Icons.add_a_photo, color: AppColors.white),
                  label: const Text('Capture Tree', style: TextStyle(color: AppColors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _loadTrees,
                icon: const Icon(Icons.refresh),
                label: const Text('Reload Trees'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTreeListSliver(List<TreeModel> trees) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) => FadeTransition(
          opacity: _fadeAnimation,
          child: _buildEnhancedTreeCard(trees[index], index),
        ),
        childCount: trees.length,
      ),
    );
  }

  Widget _buildTreeGridSliver(List<TreeModel> trees) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) => FadeTransition(
            opacity: _fadeAnimation,
            child: _buildGridTreeCard(trees[index]),
          ),
          childCount: trees.length,
        ),
      ),
    );
  }

  Widget _buildEnhancedTreeCard(TreeModel tree, int index) {
    return Container(
      margin: EdgeInsets.fromLTRB(16, index == 0 ? 8 : 4, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Hero(
                  tag: 'tree_${tree.species}_${tree.createdAt}',
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _getHealthColor(tree.condition).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: tree.photoPath.isNotEmpty
                          ? Image.file(
                        File(tree.photoPath),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getHealthColor(tree.condition).withOpacity(0.2),
                              _getHealthColor(tree.condition).withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: Icon(
                          Icons.eco,
                          color: _getHealthColor(tree.condition),
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tree.species,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          _buildEnhancedSyncStatusBadge(tree),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getHealthColor(tree.condition).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getHealthIcon(tree.condition),
                                  size: 14,
                                  color: _getHealthColor(tree.condition),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  tree.condition,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _getHealthColor(tree.condition),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (tree.age.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.info.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${tree.age} years',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.info,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14, color: AppColors.grey600),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(tree.createdAt),
                            style: TextStyle(fontSize: 12, color: AppColors.grey600),
                          ),
                          const Spacer(),
                          _buildEnhancedActionButtons(tree),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridTreeCard(TreeModel tree) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: tree.photoPath.isNotEmpty
                          ? Image.file(
                        File(tree.photoPath),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _getHealthColor(tree.condition).withOpacity(0.3),
                              _getHealthColor(tree.condition).withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: Icon(
                          Icons.eco,
                          color: _getHealthColor(tree.condition),
                          size: 48,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _buildEnhancedSyncStatusBadge(tree),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getHealthColor(tree.condition).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getHealthIcon(tree.condition),
                              size: 12,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tree.condition,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tree.species,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (tree.age.isNotEmpty)
                        Text(
                          'Age: ${tree.age} years',
                          style: TextStyle(fontSize: 12, color: AppColors.grey600),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 12, color: AppColors.grey600),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _formatDate(tree.createdAt),
                              style: TextStyle(fontSize: 10, color: AppColors.grey600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedSyncStatusBadge(TreeModel tree) {
    final isSynced = tree.status == SyncStatus.synced;
    return GestureDetector(
      onTap: () => _showSyncHistory(tree),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSynced ? AppColors.info : AppColors.warning,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isSynced ? AppColors.info : AppColors.warning).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          isSynced ? Icons.cloud_done : Icons.sync_problem,
          color: AppColors.white,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildEnhancedActionButtons(TreeModel tree) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tree.status != SyncStatus.synced)
          // IconButton(
          //   icon: const Icon(Icons.sync, size: 18),
          //   color: AppColors.warning,
          //   tooltip: "Sync Tree",
          //   onPressed: () => _syncIndividualTree(tree),
          // ),
        IconButton(
          icon: const Icon(Icons.history, size: 18),
          color: AppColors.info,
          tooltip: "Sync History",
          onPressed: () => _showSyncHistory(tree),
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, size: 18, color: AppColors.grey600),
          onSelected: (value) {
            switch (value) {
              case 'edit':
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => EditTreeScreen(tree: tree)),
                );
                break;
              case 'view':
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TreeDetailScreen(tree: tree)),
                );
                break;
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 16),
                  SizedBox(width: 8),
                  Text('View Details'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16),
                  SizedBox(width: 8),
                  Text('Edit Tree'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSyncHistoryModal(TreeModel tree) {
    final isSynced = tree.status == SyncStatus.synced;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (isSynced ? AppColors.info : AppColors.warning).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isSynced ? Icons.cloud_done : Icons.sync_problem,
                        color: isSynced ? AppColors.info : AppColors.warning,
                        size: 24,
                      ),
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
                          Text(
                            isSynced ? 'Successfully Synced' : 'Pending Sync',
                            style: TextStyle(
                              fontSize: 14,
                              color: isSynced ? AppColors.info : AppColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSynced ? Icons.check_circle : Icons.schedule,
                      color: isSynced ? AppColors.success : AppColors.warning,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.grey50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildSyncDetailRow(
                        'Status',
                        isSynced ? 'Synced to Server' : 'Stored Locally',
                        isSynced ? Icons.cloud_done : Icons.phone_android,
                        isSynced ? AppColors.success : AppColors.warning,
                      ),
                      const Divider(height: 24),
                      _buildSyncDetailRow(
                        'Created',
                        _formatDate(tree.createdAt),
                        Icons.schedule,
                        AppColors.info,
                      ),
                      if (tree.updatedAt != tree.createdAt) ...[
                        const Divider(height: 24),
                        _buildSyncDetailRow(
                          'Last Updated',
                          _formatDate(tree.updatedAt),
                          Icons.update,
                          AppColors.info,
                        ),
                      ],
                      if (tree.serverId != null) ...[
                        const Divider(height: 24),
                        _buildSyncDetailRow(
                          'Server ID',
                          tree.serverId!,
                          Icons.cloud,
                          AppColors.success,
                        ),
                      ],
                      const Divider(height: 24),
                      _buildSyncDetailRow(
                        'Location',
                        '${tree.latitude.toStringAsFixed(6)}, ${tree.longitude.toStringAsFixed(6)}',
                        Icons.location_on,
                        AppColors.primaryGreen,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.grey300),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    if (!isSynced) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _syncIndividualTree(tree);
                          },
                          icon: const Icon(Icons.sync, color: AppColors.white),
                          label: const Text('Sync Now', style: TextStyle(color: AppColors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncDetailRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grey600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper functions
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

  IconData _getHealthIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'good':
        return Icons.check_circle;
      case 'fair':
        return Icons.warning;
      case 'poor':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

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
//t
  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}