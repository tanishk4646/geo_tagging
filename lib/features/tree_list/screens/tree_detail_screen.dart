import 'dart:io';
import 'dart:convert'; // for base64Decode
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_tagging/features/tree_list/screens/edit_tree_screen.dart';
import 'package:provider/provider.dart';
import '../../../core/services/tree_provider.dart';
import '../../../core/services/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/tree_model.dart';
// import '../../../core/services/api_client.dart';
import '../../../core/services/auth_provider.dart';

class TreeDetailScreen extends StatefulWidget {
  final TreeModel tree;
  const TreeDetailScreen({super.key, required this.tree});

  @override
  State<TreeDetailScreen> createState() => _TreeDetailScreenState();
}

class _TreeDetailScreenState extends State<TreeDetailScreen>
    with TickerProviderStateMixin {
  // Backend logic - unchanged
  bool _syncing = false;
  bool _approving = false;

  // Enhanced UI controllers
  late AnimationController _animationController;
  late AnimationController _fabController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _fabAnimation;

  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    // Add scroll listener
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 100 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });

    // Start animations
    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Backend functions - completely unchanged
  Future<void> _delete() async {
    // Show confirmation dialog first
    final confirmed = await _showDeleteConfirmation();
    if (!confirmed) return;

    final prov = context.read<TreeProvider>();
    if (widget.tree.id != null) {
      await prov.deleteTree(widget.tree.id!);
      if (mounted) Navigator.of(context).pop();
    }
  }

  // Future<void> _forceSync() async {
  //   setState(() => _syncing = true);
  //   try {
  //     final api = ApiClient();
  //     final resp = await api.uploadTree(widget.tree);
  //     final serverId = resp['id'] as int?;
  //     await context
  //         .read<TreeProvider>()
  //         .markAsSynced(widget.tree.id!, serverId: serverId);
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         _buildSnackBar('✅ Synced successfully', AppColors.success),
  //       );
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         _buildSnackBar('❌ Sync failed', AppColors.error),
  //       );
  //     }
  //   } finally {
  //     if (mounted) setState(() => _syncing = false);
  //   }
  // }

  // Future<void> _forceSync() async {
  //   setState(() => _syncing = true);
  //   try {
  //     final api = ApiClient();
  //     final resp = await api.uploadTree(widget.tree);
  //     final serverId = resp['tree_id'] as String?;
  //     if (serverId != null) {
  //       await context
  //           .read<TreeProvider>()
  //           .markAsSynced(widget.tree.id!, serverId: int.tryParse(serverId));
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         _buildSnackBar('✅ Synced successfully', AppColors.success),
  //       );
  //     } else {
  //       throw Exception('No tree_id returned');
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       _buildSnackBar('❌ Sync failed: ${e.toString()}', AppColors.error),
  //     );
  //   } finally {
  //     setState(() => _syncing = false);
  //   }
  // }
  Future<void> _forceSync() async {
  if (widget.tree.id == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      _buildSnackBar('❌ Cannot sync: local ID missing', AppColors.error),
    );
    return;
  }

  setState(() => _syncing = true);
  try {
    final api = ApiClient();
    final resp = await api.syncSingleTree(widget.tree);

    final serverId = resp['tree_id']?.toString();
    if (serverId == null) {
      throw Exception('No tree_id returned');
    }

    await context.read<TreeProvider>().markAsSynced(
      widget.tree.id!,
      serverId: serverId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      _buildSnackBar('✅ Synced successfully', AppColors.success),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      _buildSnackBar('❌ Sync failed: $e', AppColors.error),
    );
  } finally {
    if (mounted) setState(() => _syncing = false);
  }
}


  // Future<void> _approveTree() async {
  //   if (widget.tree.serverId == null) return;
  //   setState(() => _approving = true);
  //   try {
  //     final api = ApiClient();
  //     final serverId = int.tryParse(widget.tree.serverId!);
  //     if (serverId != null) {
  //       await api.approveTree(serverId, approve: true);
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           _buildSnackBar('🌳 Tree approved', AppColors.success),
  //         );
  //       }
  //     } else {
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           _buildSnackBar('❌ Invalid serverId', AppColors.error),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         _buildSnackBar('❌ Approval failed', AppColors.error),
  //       );
  //     }
  //   } finally {
  //     if (mounted) setState(() => _approving = false);
  //   }
  // }

// Then in your approval method, update the error handling:
  Future<void> _approveTree() async {
    if (widget.tree.serverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Cannot approve: Tree not synced with server'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      setState(() => _approving = true);

      final api = ApiClient();
      await api.approveTree(widget.tree.serverId!, approve: true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Tree approved successfully'),
          backgroundColor: AppColors.success,
        ),
      );

      // Refresh the tree data or update UI as needed
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      print('❌ Approval failed: $e');

      String errorMessage;
      if (e.toString().contains('Permission denied')) {
        errorMessage = '🔒 Admin access required to approve trees';
      } else if (e.toString().contains('Authentication failed')) {
        errorMessage = '🔐 Please login again';
      } else if (e.toString().contains('Tree not found')) {
        errorMessage = '🔍 Tree not found on server';
      } else {
        errorMessage = '❌ Approval failed: ${e.toString()}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) setState(() => _approving = false);
    }
  }

  Future<bool> _showDeleteConfirmation() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.warning, color: AppColors.error),
                SizedBox(width: 8),
                Text('Delete Tree'),
              ],
            ),
            content: Text(
                'Are you sure you want to delete "${widget.tree.species}"? This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                child: const Text('Delete',
                    style: TextStyle(color: AppColors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  //atharwa
  Widget _buildTreeImage(TreeModel tree) {
  final raw = tree.photoUrl ?? tree.photoPath;

  // 1) Handle data:image/...;base64,...
  if (raw.isNotEmpty && raw.startsWith('data:') && raw.contains('base64,')) {
    try {
      final base64Part = raw.split('base64,').last;
      final bytes = base64Decode(base64Part);
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
      );
    } catch (_) {
      // fall through to other options
    }
  }

  // 2) Local file path or HTTP URL stored in photoPath
  if (tree.photoPath.isNotEmpty) {
    if (tree.photoPath.startsWith('http')) {
      return Image.network(
        tree.photoPath,
        fit: BoxFit.cover,
      );
    } else {
      return Image.file(
        File(tree.photoPath),
        fit: BoxFit.cover,
      );
    }
  }

  // 3) Fallback gradient + icon
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _getHealthColor(tree.condition).withOpacity(0.8),
          _getHealthColor(tree.condition).withOpacity(0.4),
        ],
      ),
    ),
    child: const Icon(
      Icons.eco,
      size: 100,
      color: AppColors.white,
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    final t = widget.tree;
    final auth = context.read<AuthProvider>();
    final isAdmin = auth.user?.role == 'admin';

    return Scaffold(
      backgroundColor: AppColors.grey50,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Enhanced App Bar with Hero Image
          _buildSliverAppBar(t),

          // Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _slideAnimation,
                child: Column(
                  children: [
                    // Tree Information Card
                    _buildTreeInfoCard(t),

                    // Location Card
                    _buildLocationCard(t),

                    // Status Card
                    _buildStatusCard(t),

                    // Notes Card (if has notes)
                    if (t.notes.isNotEmpty) _buildNotesCard(t),

                    // Actions Section
                    _buildActionsSection(t, isAdmin),

                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildSliverAppBar(TreeModel tree) {
    return SliverAppBar(
      expandedHeight: 300.0,
      floating: false,
      pinned: true,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: AppColors.black),
            onPressed: () => _shareTree(tree),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            // Hero(
            //   tag: 'tree_${tree.species}_${tree.createdAt}',
            //   child: tree.photoPath.isNotEmpty
            //       ? tree.photoPath.startsWith('http')
            //           ? Image.network(
            //               tree.photoPath,
            //               fit: BoxFit.cover,
            //             )
            //           : Image.file(
            //               File(tree.photoPath),
            //               fit: BoxFit.cover,
            //             )
            //       : Container(
            //           decoration: BoxDecoration(
            //             gradient: LinearGradient(
            //               begin: Alignment.topLeft,
            //               end: Alignment.bottomRight,
            //               colors: [
            //                 _getHealthColor(tree.condition).withOpacity(0.8),
            //                 _getHealthColor(tree.condition).withOpacity(0.4),
            //               ],
            //             ),
            //           ),
            //           child: const Icon(
            //             Icons.eco,
            //             size: 100,
            //             color: AppColors.white,
            //           ),
            //         ),
            // ),
            Hero(
  tag: 'tree_${tree.species}_${tree.createdAt}',
  child: _buildTreeImage(tree),
),


            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            // Tree Title
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getHealthColor(tree.condition),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getHealthIcon(tree.condition),
                          size: 16,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tree.condition.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tree.species,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (tree.age.isNotEmpty)
                    Text(
                      'Age: ${tree.age} years',
                      style: TextStyle(
                        color: AppColors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreeInfoCard(TreeModel tree) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                    Icons.info_outline,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Tree Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildEnhancedDetailRow(
              Icons.eco,
              'Species',
              tree.species,
              AppColors.primaryGreen,
            ),
            if (tree.age.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildEnhancedDetailRow(
                Icons.calendar_today,
                'Age',
                '${tree.age} years',
                AppColors.info,
              ),
            ],
            const SizedBox(height: 16),
            _buildEnhancedDetailRow(
              Icons.schedule,
              'Captured',
              _formatDate(tree.createdAt),
              AppColors.warning,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(TreeModel tree) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: AppColors.info,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Location',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.my_location,
                          color: AppColors.info, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${tree.latitude.toStringAsFixed(6)}, ${tree.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openInMaps(tree),
                      icon: const Icon(Icons.map, color: AppColors.white),
                      label: const Text('Open in Maps',
                          style: TextStyle(color: AppColors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.info,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(TreeModel tree) {
    final isSynced = tree.status == SyncStatus.synced;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isSynced ? AppColors.success : AppColors.warning)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isSynced ? Icons.cloud_done : Icons.sync_problem,
                    color: isSynced ? AppColors.success : AppColors.warning,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Sync Status',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isSynced ? AppColors.success : AppColors.warning)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (isSynced ? AppColors.success : AppColors.warning)
                      .withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        isSynced ? Icons.check_circle : Icons.schedule,
                        color: isSynced ? AppColors.success : AppColors.warning,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isSynced ? 'Synced with Server' : 'Pending Sync',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color:
                              isSynced ? AppColors.success : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSynced
                        ? 'Your tree data has been successfully uploaded to the server.'
                        : 'This tree is waiting to be synchronized with the server.',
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
    );
  }

  Widget _buildNotesCard(TreeModel tree) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notes,
                    color: AppColors.warning,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                tree.notes,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.black,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(TreeModel tree, bool isAdmin) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.settings, color: AppColors.primaryGreen, size: 24),
                SizedBox(width: 12),
                Text(
                  'Actions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Sync Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _syncing ? null : _forceSync,
                icon: _syncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.cloud_upload, color: AppColors.white),
                label: Text(
                  _syncing ? 'Syncing...' : 'Force Sync',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.info,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Admin Approve Button
            if (isAdmin && tree.serverId != null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _approving ? null : _approveTree,
                  icon: _approving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check_circle, color: AppColors.white),
                  label: Text(
                    _approving ? 'Approving...' : 'Approve Tree',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Delete Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                label: const Text(
                  'Delete Tree',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildFloatingActionButton() {
  //   return AnimatedBuilder(
  //     animation: _fabAnimation,
  //     builder: (context, child) {
  //       return Transform.scale(
  //         scale: _fabAnimation.value,
  //         child: FloatingActionButton.extended(
  //           onPressed: () => Navigator.pop(context),
  //           backgroundColor: AppColors.primaryGreen,
  //           elevation: 8,
  //           icon: const Icon(Icons.edit, color: AppColors.white),
  //           label: const Text(
  //             'Edit Tree',
  //             style: TextStyle(
  //               color: AppColors.white,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  //tanishk
  Widget _buildFloatingActionButton() {
    return AnimatedBuilder(
      animation: _fabAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabAnimation.value,
          child: FloatingActionButton.extended(
            onPressed: () async {
              // open edit screen and wait for result (true = saved)
              final result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (context) => EditTreeScreen(tree: widget.tree),
                ),
              );

              // optional: if edit saved, show feedback / refresh
              if (result == true && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  _buildSnackBar('Tree updated', AppColors.success),
                );

                // If you have a provider method to refresh, call it here:
                // await context.read<TreeProvider>().reloadTrees();
              }
            },
            backgroundColor: AppColors.primaryGreen,
            elevation: 8,
            icon: const Icon(Icons.edit, color: AppColors.white),
            label: const Text(
              'Edit Tree',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedDetailRow(
      IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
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
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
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

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  SnackBar _buildSnackBar(String message, Color backgroundColor) {
    return SnackBar(
      content: Text(
        message,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(16),
    );
  }

  void _shareTree(TreeModel tree) {
    // Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      _buildSnackBar('Share functionality coming soon!', AppColors.info),
    );
  }

  void _openInMaps(TreeModel tree) {
    // Implement open in maps functionality
    ScaffoldMessenger.of(context).showSnackBar(
      _buildSnackBar('Opening in maps...', AppColors.info),
    );
  }
}
