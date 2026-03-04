// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import '../../../core/services/tree_provider.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../data/models/tree_model.dart';

// class EditTreeScreen extends StatefulWidget {
//   final TreeModel tree;
//   const EditTreeScreen({super.key, required this.tree});

//   @override
//   State<EditTreeScreen> createState() => _EditTreeScreenState();
// }

// class _EditTreeScreenState extends State<EditTreeScreen>
//     with TickerProviderStateMixin {
//   // Backend logic - completely unchanged
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _speciesCtrl;
//   late TextEditingController _ageCtrl;
//   late TextEditingController _conditionCtrl;
//   late TextEditingController _notesCtrl;
//   bool _saving = false;

//   // Enhanced UI controllers
//   late AnimationController _animationController;
//   late AnimationController _fabController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   late Animation<double> _fabAnimation;

//   final ScrollController _scrollController = ScrollController();
//   final FocusNode _speciesFocus = FocusNode();
//   final FocusNode _ageFocus = FocusNode();
//   final FocusNode _conditionFocus = FocusNode();
//   final FocusNode _notesFocus = FocusNode();

//   String _selectedCondition = '';

//   @override
//   void initState() {
//     super.initState();

//     // Backend initialization - unchanged
//     _speciesCtrl = TextEditingController(text: widget.tree.species);
//     _ageCtrl = TextEditingController(text: widget.tree.age);
//     _conditionCtrl = TextEditingController(text: widget.tree.condition);
//     _notesCtrl = TextEditingController(text: widget.tree.notes);
//     _selectedCondition = widget.tree.condition;

//     // Enhanced UI animations
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1200),
//       vsync: this,
//     );

//     _fabController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
//       ),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
//       ),
//     );

//     _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
//     );

//     // Start animations
//     _animationController.forward();
//     Future.delayed(const Duration(milliseconds: 600), () {
//       _fabController.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _fabController.dispose();
//     _scrollController.dispose();
//     _speciesFocus.dispose();
//     _ageFocus.dispose();
//     _conditionFocus.dispose();
//     _notesFocus.dispose();
//     super.dispose();
//   }

//   // Backend function - completely unchanged
//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _saving = true);

//     // Add haptic feedback
//     HapticFeedback.mediumImpact();

//     widget.tree.species = _speciesCtrl.text.trim();
//     widget.tree.age = _ageCtrl.text.trim();
//     widget.tree.condition = _conditionCtrl.text.trim();
//     widget.tree.notes = _notesCtrl.text.trim();
//     widget.tree.updatedAt = DateTime.now();
//     widget.tree.status = SyncStatus.pending;

//     await context.read<TreeProvider>().updateTree(widget.tree);

//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         _buildEnhancedSnackBar(
//             '✅ Saved locally. Will sync when online.', AppColors.success),
//       );
//       Navigator.of(context).pop();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.grey50,
//       body: CustomScrollView(
//         controller: _scrollController,
//         slivers: [
//           // Enhanced App Bar
//           _buildSliverAppBar(),

//           // Form Content
//           SliverToBoxAdapter(
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: SlideTransition(
//                 position: _slideAnimation,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       children: [
//                         // Tree Preview Card
//                         _buildTreePreviewCard(),

//                         const SizedBox(height: 24),

//                         // Form Fields
//                         _buildEnhancedTextField(
//                           label: "Species Name",
//                           controller: _speciesCtrl,
//                           focusNode: _speciesFocus,
//                           nextFocusNode: _ageFocus,
//                           validator: (v) => v == null || v.isEmpty
//                               ? "Species name is required"
//                               : null,
//                           icon: Icons.eco,
//                           iconColor: AppColors.primaryGreen,
//                           hint: "e.g., Oak, Pine, Maple",
//                         ),

//                         const SizedBox(height: 20),

//                         _buildEnhancedTextField(
//                           label: "Tree Age",
//                           controller: _ageCtrl,
//                           focusNode: _ageFocus,
//                           nextFocusNode: _conditionFocus,
//                           validator: (v) =>
//                               v == null || v.isEmpty ? "Age is required" : null,
//                           icon: Icons.calendar_today,
//                           iconColor: AppColors.info,
//                           hint: "Age in years",
//                           keyboardType: TextInputType.number,
//                         ),

//                         const SizedBox(height: 20),

//                         // Enhanced Condition Selector
//                         _buildConditionSelector(),

//                         const SizedBox(height: 20),

//                         _buildEnhancedTextField(
//                           label: "Additional Notes",
//                           controller: _notesCtrl,
//                           focusNode: _notesFocus,
//                           validator: null,
//                           icon: Icons.notes,
//                           iconColor: AppColors.warning,
//                           hint: "Any additional observations or notes...",
//                           maxLines: 4,
//                           isOptional: true,
//                         ),

//                         const SizedBox(height: 100), // Space for FAB
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: _buildEnhancedFAB(),
//     );
//   }

//   Widget _buildSliverAppBar() {
//     return SliverAppBar(
//       expandedHeight: 120.0,
//       floating: true,
//       pinned: true,
//       elevation: 0,
//       flexibleSpace: Container(
//         decoration: const BoxDecoration(
//           gradient: AppColors.primaryGradient,
//         ),
//       ),
//       leading: Container(
//         margin: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: AppColors.white.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       title: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: AppColors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(Icons.edit, color: AppColors.white, size: 20),
//               ),
//               const SizedBox(width: 8),
//               const Text(
//                 'Edit Tree',
//                 style: TextStyle(
//                   color: AppColors.white,
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//           Text(
//             'Modify tree information',
//             style: TextStyle(
//               color: AppColors.white.withOpacity(0.9),
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//       centerTitle: true,
//       actions: [
//         Container(
//           margin: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: AppColors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: IconButton(
//             icon: const Icon(Icons.help_outline, color: AppColors.white),
//             onPressed: () => _showHelpDialog(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTreePreviewCard() {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             _getConditionColor(_selectedCondition).withOpacity(0.1),
//             _getConditionColor(_selectedCondition).withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: _getConditionColor(_selectedCondition).withOpacity(0.3),
//           width: 1,
//         ),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             // Tree Image
//             Container(
//               width: 100,
//               height: 100,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color:
//                         _getConditionColor(_selectedCondition).withOpacity(0.3),
//                     blurRadius: 15,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(16),
//                 child: widget.tree.photoPath.isNotEmpty
//                     ? Image.file(
//                         File(widget.tree.photoPath),
//                         width: 100,
//                         height: 100,
//                         fit: BoxFit.cover,
//                       )
//                     : Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               _getConditionColor(_selectedCondition),
//                               _getConditionColor(_selectedCondition)
//                                   .withOpacity(0.7),
//                             ],
//                           ),
//                         ),
//                         child: const Icon(
//                           Icons.eco,
//                           color: AppColors.white,
//                           size: 50,
//                         ),
//                       ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               widget.tree.species.isEmpty
//                   ? 'Tree Species'
//                   : widget.tree.species,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.black,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 color: _getConditionColor(_selectedCondition).withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(
//                 _selectedCondition.isEmpty
//                     ? 'Condition'
//                     : _selectedCondition.toUpperCase(),
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.bold,
//                   color: _getConditionColor(_selectedCondition),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEnhancedTextField({
//     required String label,
//     required TextEditingController controller,
//     required FocusNode focusNode,
//     FocusNode? nextFocusNode,
//     String? Function(String?)? validator,
//     required IconData icon,
//     required Color iconColor,
//     String? hint,
//     int maxLines = 1,
//     bool isOptional = false,
//     TextInputType? keyboardType,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(4),
//         child: TextFormField(
//           controller: controller,
//           focusNode: focusNode,
//           validator: validator,
//           maxLines: maxLines,
//           keyboardType: keyboardType,
//           textInputAction: nextFocusNode != null
//               ? TextInputAction.next
//               : TextInputAction.done,
//           onFieldSubmitted: (_) {
//             if (nextFocusNode != null) {
//               FocusScope.of(context).requestFocus(nextFocusNode);
//             }
//           },
//           onChanged: (value) {
//             if (controller == _conditionCtrl) {
//               setState(() => _selectedCondition = value);
//             }
//           },
//           decoration: InputDecoration(
//             prefixIcon: Container(
//               margin: const EdgeInsets.all(12),
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: iconColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(icon, color: iconColor, size: 20),
//             ),
//             labelText: label,
//             hintText: hint,
//             labelStyle: const TextStyle(
//               color: AppColors.grey100,
//               fontWeight: FontWeight.w600,
//             ),
//             hintStyle: TextStyle(
//               color: AppColors.grey100,
//               fontSize: 14,
//             ),
//             suffixIcon: isOptional
//                 ? Container(
//                     margin: const EdgeInsets.only(right: 12),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: AppColors.grey300,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       'Optional',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: AppColors.grey600,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   )
//                 : null,
//             border: InputBorder.none,
//             contentPadding:
//                 const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//             floatingLabelBehavior: FloatingLabelBehavior.always,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildConditionSelector() {
//     final conditions = ['Good', 'Fair', 'Poor'];

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: AppColors.success.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(Icons.health_and_safety,
//                       color: AppColors.success, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Tree Condition',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.black,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: conditions.map((condition) {
//                 final isSelected =
//                     _selectedCondition.toLowerCase() == condition.toLowerCase();
//                 final color = _getConditionColor(condition);

//                 return Expanded(
//                   child: GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         _selectedCondition = condition;
//                         _conditionCtrl.text = condition;
//                       });
//                       HapticFeedback.selectionClick();
//                     },
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       decoration: BoxDecoration(
//                         color: isSelected ? color : color.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: color.withOpacity(0.5),
//                           width: isSelected ? 2 : 1,
//                         ),
//                       ),
//                       child: Column(
//                         children: [
//                           Icon(
//                             _getConditionIcon(condition),
//                             color: isSelected ? AppColors.white : color,
//                             size: 24,
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             condition,
//                             style: TextStyle(
//                               color: isSelected ? AppColors.white : color,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEnhancedFAB() {
//     return AnimatedBuilder(
//       animation: _fabAnimation,
//       builder: (context, child) {
//         return Transform.scale(
//           scale: _fabAnimation.value,
//           child: Container(
//             width: 200,
//             height: 56,
//             decoration: BoxDecoration(
//               gradient: AppColors.primaryGradient,
//               borderRadius: BorderRadius.circular(28),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primaryGreen.withOpacity(0.4),
//                   blurRadius: 15,
//                   offset: const Offset(0, 8),
//                 ),
//               ],
//             ),
//             child: Material(
//               color: Colors.transparent,
//               child: InkWell(
//                 onTap: _saving ? null : _save,
//                 borderRadius: BorderRadius.circular(28),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       _saving
//                           ? const SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 color: AppColors.white,
//                                 strokeWidth: 2,
//                               ),
//                             )
//                           : const Icon(Icons.save,
//                               color: AppColors.white, size: 24),
//                       const SizedBox(width: 12),
//                       Text(
//                         _saving ? 'Saving...' : 'Save Changes',
//                         style: const TextStyle(
//                           color: AppColors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // Helper functions
//   Color _getConditionColor(String condition) {
//     switch (condition.toLowerCase()) {
//       case 'good':
//         return AppColors.success;
//       case 'fair':
//         return AppColors.warning;
//       case 'poor':
//         return AppColors.error;
//       default:
//         return AppColors.primaryGreen;
//     }
//   }

//   IconData _getConditionIcon(String condition) {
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

//   SnackBar _buildEnhancedSnackBar(String message, Color backgroundColor) {
//     return SnackBar(
//       content: Row(
//         children: [
//           Icon(
//             backgroundColor == AppColors.success
//                 ? Icons.check_circle
//                 : Icons.info,
//             color: AppColors.white,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               message,
//               style: const TextStyle(
//                 color: AppColors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//       backgroundColor: backgroundColor,
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       margin: const EdgeInsets.all(16),
//       duration: const Duration(seconds: 3),
//     );
//   }

//   void _showHelpDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Row(
//           children: [
//             Icon(Icons.help, color: AppColors.info),
//             SizedBox(width: 8),
//             Text('Editing Tips'),
//           ],
//         ),
//         content: const Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('• Species: Enter the scientific or common name'),
//             SizedBox(height: 8),
//             Text('• Age: Estimated age in years'),
//             SizedBox(height: 8),
//             Text('• Condition: Select based on tree health'),
//             SizedBox(height: 8),
//             Text('• Notes: Add any additional observations'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Got it!'),
//           ),
//         ],
//       ),
//     );
//   }
// }
// // //after integrate backend
// import 'dart:io';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import '../../../core/services/tree_provider.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../data/models/tree_model.dart';

// class EditTreeScreen extends StatefulWidget {
//   final TreeModel tree;
//   const EditTreeScreen({super.key, required this.tree});

//   @override
//   State<EditTreeScreen> createState() => _EditTreeScreenState();
// }

// class _EditTreeScreenState extends State<EditTreeScreen>
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _speciesCtrl;
//   late TextEditingController _ageCtrl;
//   late TextEditingController _conditionCtrl;
//   late TextEditingController _notesCtrl;
//   bool _saving = false;

//   late AnimationController _animationController;
//   late AnimationController _fabController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   late Animation<double> _fabAnimation;

//   final ScrollController _scrollController = ScrollController();
//   final FocusNode _speciesFocus = FocusNode();
//   final FocusNode _ageFocus = FocusNode();
//   final FocusNode _conditionFocus = FocusNode();
//   final FocusNode _notesFocus = FocusNode();

//   String _selectedCondition = '';

//   @override
//   void initState() {
//     super.initState();

//     _speciesCtrl = TextEditingController(text: widget.tree.species);
//     _ageCtrl = TextEditingController(text: widget.tree.age);
//     _conditionCtrl = TextEditingController(text: widget.tree.condition);
//     _notesCtrl = TextEditingController(text: widget.tree.notes);
//     _selectedCondition = widget.tree.condition;

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1200),
//       vsync: this,
//     );

//     _fabController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
//       ),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
//       ),
//     );

//     _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
//     );

//     _animationController.forward();
//     Future.delayed(const Duration(milliseconds: 600), () {
//       _fabController.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _fabController.dispose();
//     _scrollController.dispose();
//     _speciesFocus.dispose();
//     _ageFocus.dispose();
//     _conditionFocus.dispose();
//     _notesFocus.dispose();
//     _speciesCtrl.dispose();
//     _ageCtrl.dispose();
//     _conditionCtrl.dispose();
//     _notesCtrl.dispose();
//     super.dispose();
//   }

//   /// Backend integration: patch update to existing tree via TreeProvider
//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _saving = true);

//     HapticFeedback.mediumImpact();

//     widget.tree.species = _speciesCtrl.text.trim();
//     widget.tree.age = _ageCtrl.text.trim();
//     widget.tree.condition = _conditionCtrl.text.trim();
//     widget.tree.notes = _notesCtrl.text.trim();
//     widget.tree.updatedAt = DateTime.now();
//     widget.tree.status = SyncStatus.pending;

//     // FIXED: TreeProvider.updateTree returns void, so we handle success differently
//     try {
//       await context.read<TreeProvider>().updateTree(widget.tree);

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           _buildEnhancedSnackBar('✅ Saved successfully. Will sync when online.',
//               AppColors.success),
//         );
//         Navigator.of(context).pop();
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           _buildEnhancedSnackBar(
//               '❌ Failed to save. Please try again.', AppColors.error),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _saving = false);
//       }
//     }
//   }

//   /// FIXED: Missing _showHelpDialog method
//   void _showHelpDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Row(
//           children: [
//             Icon(Icons.help_outline, color: AppColors.primaryGreen),
//             SizedBox(width: 12),
//             Text('Help & Tips'),
//           ],
//         ),
//         content: const Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('• Enter tree species name (e.g., Neem, Mango)'),
//             SizedBox(height: 8),
//             Text('• Age in years (optional)'),
//             SizedBox(height: 8),
//             Text('• Select condition: Good, Fair, or Poor'),
//             SizedBox(height: 8),
//             Text('• Add any notes or observations'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Got it!'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSliverAppBar() {
//     return SliverAppBar(
//       expandedHeight: 120.0,
//       floating: true,
//       pinned: true,
//       elevation: 0,
//       flexibleSpace: Container(
//         decoration: const BoxDecoration(
//           gradient: AppColors.primaryGradient,
//         ),
//       ),
//       leading: Container(
//         margin: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: AppColors.white.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       title: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: AppColors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(Icons.edit, color: AppColors.white, size: 20),
//               ),
//               const SizedBox(width: 8),
//               const Text(
//                 'Edit Tree',
//                 style: TextStyle(
//                   color: AppColors.white,
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//           Text(
//             'Modify tree information',
//             style: TextStyle(
//               color: AppColors.white.withOpacity(0.9),
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//       centerTitle: true,
//       actions: [
//         Container(
//           margin: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: AppColors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: IconButton(
//             icon: const Icon(Icons.help_outline, color: AppColors.white),
//             onPressed: () => _showHelpDialog(),
//           ),
//         ),
//       ],
//     );
//   }

//   /// FIXED: COMPLETE build() method - This was MISSING!
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: CustomScrollView(
//         controller: _scrollController,
//         slivers: [
//           _buildSliverAppBar(),
//           SliverToBoxAdapter(
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: SlideTransition(
//                 position: _slideAnimation,
//                 child: Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Tree Preview Card
//                         _buildTreePreviewCard(),
//                         const SizedBox(height: 24),

//                         // // Species Field
//                         // _buildEnhancedTextField(
//                         //   label: 'Species',
//                         //   controller: _speciesCtrl,
//                         //   focusNode: _speciesFocus,
//                         //   nextFocusNode: _ageFocus,
//                         //   validator: (value) {
//                         //     if (value == null || value.trim().isEmpty) {
//                         //       return 'Please enter tree species';
//                         //     }
//                         //     return null;
//                         //   },
//                         //   icon: Icons.eco,
//                         //   iconColor: AppColors.primaryGreen,
//                         //   hint: 'e.g., Neem, Mango, Banyan',
//                         //   keyboardType: TextInputType.text,
//                         // ),
//                         // const SizedBox(height: 16),

//                         // // Age Field
//                         // _buildEnhancedTextField(
//                         //   label: 'Age (Years)',
//                         //   controller: _ageCtrl,
//                         //   focusNode: _ageFocus,
//                         //   nextFocusNode: _conditionFocus,
//                         //   validator: (value) {
//                         //     if (value != null && value.isNotEmpty) {
//                         //       final age = int.tryParse(value);
//                         //       if (age == null || age < 0) {
//                         //         return 'Enter valid age';
//                         //       }
//                         //     }
//                         //     return null;
//                         //   },
//                         //   icon: Icons.cake,
//                         //   iconColor: AppColors.warning,
//                         //   hint: 'e.g., 5, 10, 25',
//                         //   keyboardType: TextInputType.number,
//                         // ),
//                         // const SizedBox(height: 16),
// // -------------------------
// // Species Field (updated)
// // -------------------------
// Container(
//   decoration: BoxDecoration(
//     color: AppColors.white,
//     borderRadius: BorderRadius.circular(12),
//     boxShadow: [
//       BoxShadow(
//         color: Colors.black.withOpacity(0.04),
//         blurRadius: 8,
//         offset: const Offset(0, 4),
//       ),
//     ],
//   ),
//   child: TextFormField(
//     controller: _speciesCtrl,
//     focusNode: _speciesFocus,
//     validator: (value) {
//       if (value == null || value.trim().isEmpty) {
//         return 'Please enter tree species';
//       }
//       return null;
//     },
//     keyboardType: TextInputType.text,
//     textInputAction: TextInputAction.next,
//     onFieldSubmitted: (_) =>
//         FocusScope.of(context).requestFocus(_ageFocus),

//     // 🔥 TEXT NOW DARK + BOLD
//     style: const TextStyle(
//       color: AppColors.black,
//       fontSize: 16,
//       fontWeight: FontWeight.bold,
//     ),

//     decoration: InputDecoration(
//       isDense: true,
//       filled: true,
//       fillColor: AppColors.grey50,

//       prefixIcon: Container(
//         margin: const EdgeInsets.all(12),
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: AppColors.primaryGreen.withOpacity(0.12),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: const Icon(
//           Icons.eco,
//           color: AppColors.primaryGreen,
//           size: 20,
//         ),
//       ),

//       labelText: 'Species',

//       // 🔥 LABEL NOW DARK + BOLD
//       labelStyle: const TextStyle(
//         color: AppColors.black,
//         fontWeight: FontWeight.w700,
//       ),

//       hintText: 'e.g., Neem, Mango, Banyan',
//       hintStyle: const TextStyle(color: AppColors.grey400),

//       contentPadding:
//           const EdgeInsets.symmetric(vertical: 16, horizontal: 16),

//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(
//           color: AppColors.primaryGreen,
//           width: 1.5,
//         ),
//       ),
//     ),
//   ),
// ),

// const SizedBox(height: 16),

// // -------------------------
// // Age Field (updated)
// // -------------------------
// Container(
//   decoration: BoxDecoration(
//     color: AppColors.white,
//     borderRadius: BorderRadius.circular(12),
//     boxShadow: [
//       BoxShadow(
//         color: Colors.black.withOpacity(0.04),
//         blurRadius: 8,
//         offset: const Offset(0, 4),
//       ),
//     ],
//   ),
//   child: TextFormField(
//     controller: _ageCtrl,
//     focusNode: _ageFocus,
//     validator: (value) {
//       if (value != null && value.isNotEmpty) {
//         final age = int.tryParse(value);
//         if (age == null || age < 0) return 'Enter valid age';
//       }
//       return null;
//     },
//     keyboardType: TextInputType.number,
//     textInputAction: TextInputAction.next,
//     onFieldSubmitted: (_) =>
//         FocusScope.of(context).requestFocus(_conditionFocus),

//     // 🔥 TEXT NOW DARK + BOLD
//     style: const TextStyle(
//       color: AppColors.black,
//       fontSize: 16,
//       fontWeight: FontWeight.bold,
//     ),

//     decoration: InputDecoration(
//       isDense: true,
//       filled: true,
//       fillColor: AppColors.grey50,

//       prefixIcon: Container(
//         margin: const EdgeInsets.all(12),
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: AppColors.warning.withOpacity(0.12),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: const Icon(
//           Icons.cake,
//           color: AppColors.warning,
//           size: 20,
//         ),
//       ),

//       labelText: 'Age (Years)',

//       // 🔥 LABEL NOW DARK + BOLD
//       labelStyle: const TextStyle(
//         color: AppColors.black,
//         fontWeight: FontWeight.w700,
//       ),

//       hintText: 'e.g., 5, 10, 25',
//       hintStyle: const TextStyle(color: AppColors.grey400),

//       contentPadding:
//           const EdgeInsets.symmetric(vertical: 16, horizontal: 16),

//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(
//           color: AppColors.warning,
//           width: 1.5,
//         ),
//       ),
//     ),
//   ),
// ),

// const SizedBox(height: 16),

//                         // Condition Selector
//                         _buildConditionSelector(),
//                         const SizedBox(height: 16),

//                         // Notes Field
//                         _buildEnhancedTextField(
//                           label: 'Notes',
//                           controller: _notesCtrl,
//                           focusNode: _notesFocus,
//                           validator: null,
//                           icon: Icons.notes,
//                           iconColor: AppColors.grey600,
//                           hint: 'Additional observations...',
//                           maxLines: 3,
//                           isOptional: true,
//                           keyboardType: TextInputType.multiline,
//                         ),
//                         const SizedBox(height: 40),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: _buildEnhancedFAB(),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//     );
//   }

//   Widget _buildTreePreviewCard() {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             _getConditionColor(_selectedCondition).withOpacity(0.1),
//             _getConditionColor(_selectedCondition).withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: _getConditionColor(_selectedCondition).withOpacity(0.3),
//           width: 1,
//         ),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             // Tree Image
//             Container(
//               width: 100,
//               height: 100,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color:
//                         _getConditionColor(_selectedCondition).withOpacity(0.3),
//                     blurRadius: 15,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(16),
//                 child: widget.tree.photoPath.isNotEmpty
//                     ? Image.file(
//                         File(widget.tree.photoPath),
//                         width: 100,
//                         height: 100,
//                         fit: BoxFit.cover,
//                       )
//                     : Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               _getConditionColor(_selectedCondition),
//                               _getConditionColor(_selectedCondition)
//                                   .withOpacity(0.7),
//                             ],
//                           ),
//                         ),
//                         child: const Icon(
//                           Icons.eco,
//                           color: AppColors.white,
//                           size: 50,
//                         ),
//                       ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               widget.tree.species.isEmpty
//                   ? 'Tree Species'
//                   : widget.tree.species,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.black,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 color: _getConditionColor(_selectedCondition).withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(
//                 _selectedCondition.isEmpty
//                     ? 'Condition'
//                     : _selectedCondition.toUpperCase(),
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.bold,
//                   color: _getConditionColor(_selectedCondition),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEnhancedTextField({
//     required String label,
//     required TextEditingController controller,
//     required FocusNode focusNode,
//     FocusNode? nextFocusNode,
//     String? Function(String?)? validator,
//     required IconData icon,
//     required Color iconColor,
//     String? hint,
//     int maxLines = 1,
//     bool isOptional = false,
//     TextInputType? keyboardType,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(4),
//         child: TextFormField(
//           controller: controller,
//           focusNode: focusNode,
//           validator: validator,
//           maxLines: maxLines,
//           keyboardType: keyboardType,
//           textInputAction: nextFocusNode != null
//               ? TextInputAction.next
//               : TextInputAction.done,
//           onFieldSubmitted: (_) {
//             if (nextFocusNode != null) {
//               FocusScope.of(context).requestFocus(nextFocusNode);
//             }
//           },
//           onChanged: (value) {
//             if (controller == _conditionCtrl) {
//               setState(() => _selectedCondition = value);
//             }
//           },
//           decoration: InputDecoration(
//             prefixIcon: Container(
//               margin: const EdgeInsets.all(12),
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: iconColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(icon, color: iconColor, size: 20),
//             ),
//             labelText: label,
//             hintText: hint,
//             labelStyle: const TextStyle(
//               color: AppColors.grey100,
//               fontWeight: FontWeight.w600,
//             ),
//             hintStyle: TextStyle(
//               color: AppColors.grey100,
//               fontSize: 14,
//             ),
//             suffixIcon: isOptional
//                 ? Container(
//                     margin: const EdgeInsets.only(right: 12),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: AppColors.grey300,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       'Optional',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: AppColors.grey600,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   )
//                 : null,
//             border: InputBorder.none,
//             contentPadding:
//                 const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//             floatingLabelBehavior: FloatingLabelBehavior.always,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildConditionSelector() {
//     final conditions = ['Good', 'Fair', 'Poor'];

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: AppColors.success.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(Icons.health_and_safety,
//                       color: AppColors.success, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Tree Condition',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.black,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: conditions.map((condition) {
//                 final isSelected =
//                     _selectedCondition.toLowerCase() == condition.toLowerCase();
//                 final color = _getConditionColor(condition);

//                 return Expanded(
//                   child: GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         _selectedCondition = condition;
//                         _conditionCtrl.text = condition;
//                       });
//                       HapticFeedback.selectionClick();
//                     },
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       margin: const EdgeInsets.symmetric(horizontal: 4),
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       decoration: BoxDecoration(
//                         color: isSelected ? color : color.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: color.withOpacity(0.5),
//                           width: isSelected ? 2 : 1,
//                         ),
//                       ),
//                       child: Column(
//                         children: [
//                           Icon(
//                             _getConditionIcon(condition),
//                             color: isSelected ? AppColors.white : color,
//                             size: 24,
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             condition,
//                             style: TextStyle(
//                               color: isSelected ? AppColors.white : color,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEnhancedFAB() {
//     return AnimatedBuilder(
//       animation: _fabAnimation,
//       builder: (context, child) {
//         return Transform.scale(
//           scale: _fabAnimation.value,
//           child: Container(
//             width: 200,
//             height: 56,
//             decoration: BoxDecoration(
//               gradient: AppColors.primaryGradient,
//               borderRadius: BorderRadius.circular(28),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primaryGreen.withOpacity(0.4),
//                   blurRadius: 15,
//                   offset: const Offset(0, 8),
//                 ),
//               ],
//             ),
//             child: Material(
//               color: Colors.transparent,
//               child: InkWell(
//                 onTap: _saving ? null : _save,
//                 borderRadius: BorderRadius.circular(28),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       _saving
//                           ? const SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 color: AppColors.white,
//                                 strokeWidth: 2,
//                               ),
//                             )
//                           : const Icon(Icons.save,
//                               color: AppColors.white, size: 24),
//                       const SizedBox(width: 12),
//                       Text(
//                         _saving ? 'Saving...' : 'Save Changes',
//                         style: const TextStyle(
//                           color: AppColors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // Helper functions
//   Color _getConditionColor(String condition) {
//     switch (condition.toLowerCase()) {
//       case 'good':
//         return AppColors.success;
//       case 'fair':
//         return AppColors.warning;
//       case 'poor':
//         return AppColors.error;
//       default:
//         return AppColors.primaryGreen;
//     }
//   }

//   IconData _getConditionIcon(String condition) {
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

//   SnackBar _buildEnhancedSnackBar(String message, Color backgroundColor) {
//     return SnackBar(
//       content: Row(
//         children: [
//           Icon(
//             backgroundColor == AppColors.success
//                 ? Icons.check_circle
//                 : Icons.info,
//             color: AppColors.white,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               message,
//               style: const TextStyle(
//                 color: AppColors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//       backgroundColor: backgroundColor,
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       margin: const EdgeInsets.all(16),
//       duration: const Duration(seconds: 3),
//     );
//   }
// }
//after proper instruction
//after integrate backend
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/services/tree_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/tree_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class EditTreeScreen extends StatefulWidget {
  final TreeModel tree;
  const EditTreeScreen({super.key, required this.tree});

  @override
  State<EditTreeScreen> createState() => _EditTreeScreenState();
}

class _EditTreeScreenState extends State<EditTreeScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _speciesCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _conditionCtrl;
  late TextEditingController _notesCtrl;
  bool _saving = false;

  late AnimationController _animationController;
  late AnimationController _fabController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fabAnimation;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _speciesFocus = FocusNode();
  final FocusNode _ageFocus = FocusNode();
  final FocusNode _conditionFocus = FocusNode();
  final FocusNode _notesFocus = FocusNode();

  String _selectedCondition = '';

  @override
  void initState() {
    super.initState();

    _speciesCtrl = TextEditingController(text: widget.tree.species);
    _ageCtrl = TextEditingController(text: widget.tree.age);
    _conditionCtrl = TextEditingController(text: widget.tree.condition);
    _notesCtrl = TextEditingController(text: widget.tree.notes);
    _selectedCondition = widget.tree.condition;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );

    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabController.dispose();
    _scrollController.dispose();
    _speciesFocus.dispose();
    _ageFocus.dispose();
    _conditionFocus.dispose();
    _notesFocus.dispose();
    _speciesCtrl.dispose();
    _ageCtrl.dispose();
    _conditionCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  /// Check internet connectivity
  Future<bool> _hasInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }
      // Additional check: try to reach a reliable server
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Backend integration: save with internet check
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    // Update tree object with form values
    widget.tree.species = _speciesCtrl.text.trim();
    widget.tree.age = _ageCtrl.text.trim();
    widget.tree.condition = _conditionCtrl.text.trim();
    widget.tree.notes = _notesCtrl.text.trim();
    widget.tree.updatedAt = DateTime.now();

    try {
      // Check internet connection
      final hasInternet = await _hasInternetConnection();

      if (hasInternet) {
        // Internet available - try to update on server first
        try {
          await context.read<TreeProvider>().updateTreeOnServer(widget.tree);

          // Server update successful - mark as synced
          widget.tree.status = SyncStatus.synced;
          await context.read<TreeProvider>().updateTreeLocally(widget.tree);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              _buildEnhancedSnackBar(
                '✅ Saved and synced with server',
                AppColors.success,
              ),
            );
            Navigator.of(context).pop(true);
          }
        } catch (serverError) {
          // Server update failed - save locally as pending
          widget.tree.status = SyncStatus.pending;
          await context.read<TreeProvider>().updateTreeLocally(widget.tree);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              _buildEnhancedSnackBar(
                '⚠️ Saved locally. Server error. Will sync later',
                AppColors.warning,
              ),
            );
            Navigator.of(context).pop(true);
          }
        }
      } else {
        // No internet - save locally as pending
        widget.tree.status = SyncStatus.pending;
        await context.read<TreeProvider>().updateTreeLocally(widget.tree);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            _buildEnhancedSnackBar(
              '📱 Saved locally. No internet. Will sync later',
              AppColors.warning,
            ),
          );
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      // General error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          _buildEnhancedSnackBar(
            '❌ Failed to save. Please try again',
            AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// FIXED: Missing _showHelpDialog method
  // void _showHelpDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       title: const Row(
  //         children: [
  //           Icon(Icons.help_outline, color: AppColors.primaryGreen),
  //           SizedBox(width: 12),
  //           Text('Help & Tips'),
  //         ],
  //       ),
  //       content: const Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text('• Enter tree species name (e.g., Neem, Mango)'),
  //           SizedBox(height: 8),
  //           Text('• Age in years (optional)'),
  //           SizedBox(height: 8),
  //           Text('• Select condition: Good, Fair, or Poor'),
  //           SizedBox(height: 8),
  //           Text('• Add any notes or observations'),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Got it!'),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.primaryGreen),
            SizedBox(width: 12),
            Text('Help & Tips'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Enter tree species name (e.g., Neem, Mango)'),
            SizedBox(height: 8),
            Text('• Age in years (optional)'),
            SizedBox(height: 8),
            Text('• Select condition: Good, Fair, or Poor'),
            SizedBox(height: 8),
            Text('• Add any notes or observations'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: true,
      pinned: true,
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.edit, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 8),
              const Text(
                'Edit Tree',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            'Modify tree information',
            style: TextStyle(
              color: AppColors.white.withOpacity(0.9),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.white),
            onPressed: () => _showHelpDialog(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tree Preview Card
                        _buildTreePreviewCard(),
                        const SizedBox(height: 24),

                        // Species Field (updated)
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: _speciesCtrl,
                            focusNode: _speciesFocus,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter tree species';
                              }
                              return null;
                            },
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) =>
                                FocusScope.of(context).requestFocus(_ageFocus),
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: AppColors.grey50,
                              prefixIcon: Container(
                                margin: const EdgeInsets.all(12),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primaryGreen.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.eco,
                                  color: AppColors.primaryGreen,
                                  size: 20,
                                ),
                              ),
                              labelText: 'Species',
                              labelStyle: const TextStyle(
                                color: AppColors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              hintText: 'e.g., Neem, Mango, Banyan',
                              hintStyle:
                                  const TextStyle(color: AppColors.grey400),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryGreen,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Age Field (updated)
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: _ageCtrl,
                            focusNode: _ageFocus,
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final age = int.tryParse(value);
                                if (age == null || age < 0)
                                  return 'Enter valid age';
                              }
                              return null;
                            },
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) => FocusScope.of(context)
                                .requestFocus(_conditionFocus),
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              fillColor: AppColors.grey50,
                              prefixIcon: Container(
                                margin: const EdgeInsets.all(12),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.cake,
                                  color: AppColors.warning,
                                  size: 20,
                                ),
                              ),
                              labelText: 'Age (Years)',
                              labelStyle: const TextStyle(
                                color: AppColors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              hintText: 'e.g., 5, 10, 25',
                              hintStyle:
                                  const TextStyle(color: AppColors.grey400),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.warning,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Condition Selector
                        _buildConditionSelector(),
                        const SizedBox(height: 16),

                        // Notes Field
                        _buildEnhancedTextField(
                          label: 'Notes',
                          controller: _notesCtrl,
                          focusNode: _notesFocus,
                          validator: null,
                          icon: Icons.notes,
                          iconColor: AppColors.grey600,
                          hint: 'Additional observations...',
                          maxLines: 3,
                          isOptional: true,
                          keyboardType: TextInputType.multiline,
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildEnhancedFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildTreePreviewCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getConditionColor(_selectedCondition).withOpacity(0.1),
            _getConditionColor(_selectedCondition).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getConditionColor(_selectedCondition).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Tree Image
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color:
                        _getConditionColor(_selectedCondition).withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: widget.tree.photoPath.isNotEmpty
                    ? Image.file(
                        File(widget.tree.photoPath),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getConditionColor(_selectedCondition),
                              _getConditionColor(_selectedCondition)
                                  .withOpacity(0.7),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.eco,
                          color: AppColors.white,
                          size: 50,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.tree.species.isEmpty
                  ? 'Tree Species'
                  : widget.tree.species,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getConditionColor(_selectedCondition).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _selectedCondition.isEmpty
                    ? 'Condition'
                    : _selectedCondition.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getConditionColor(_selectedCondition),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedTextField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    String? Function(String?)? validator,
    required IconData icon,
    required Color iconColor,
    String? hint,
    int maxLines = 1,
    bool isOptional = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textInputAction: nextFocusNode != null
              ? TextInputAction.next
              : TextInputAction.done,
          onFieldSubmitted: (_) {
            if (nextFocusNode != null) {
              FocusScope.of(context).requestFocus(nextFocusNode);
            }
          },
          onChanged: (value) {
            if (controller == _conditionCtrl) {
              setState(() => _selectedCondition = value);
            }
          },
          decoration: InputDecoration(
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            labelText: label,
            hintText: hint,
            labelStyle: const TextStyle(
              color: AppColors.grey100,
              fontWeight: FontWeight.w600,
            ),
            hintStyle: const TextStyle(
              color: AppColors.grey100,
              fontSize: 14,
            ),
            suffixIcon: isOptional
                ? Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.grey300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Optional',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.grey600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
      ),
    );
  }

  Widget _buildConditionSelector() {
    final conditions = ['Good', 'Fair', 'Poor'];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.health_and_safety,
                      color: AppColors.success, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Tree Condition',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: conditions.map((condition) {
                final isSelected =
                    _selectedCondition.toLowerCase() == condition.toLowerCase();
                final color = _getConditionColor(condition);

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCondition = condition;
                        _conditionCtrl.text = condition;
                      });
                      HapticFeedback.selectionClick();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? color : color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: color.withOpacity(0.5),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _getConditionIcon(condition),
                            color: isSelected ? AppColors.white : color,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            condition,
                            style: TextStyle(
                              color: isSelected ? AppColors.white : color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedFAB() {
    return AnimatedBuilder(
      animation: _fabAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabAnimation.value,
          child: Container(
            width: 200,
            height: 56,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _saving ? null : _save,
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save,
                              color: AppColors.white, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        _saving ? 'Saving...' : 'Save Changes',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper functions
  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'good':
        return AppColors.success;
      case 'fair':
        return AppColors.warning;
      case 'poor':
        return AppColors.error;
      default:
        return AppColors.primaryGreen;
    }
  }

  IconData _getConditionIcon(String condition) {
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

  SnackBar _buildEnhancedSnackBar(String message, Color backgroundColor) {
    return SnackBar(
      content: Row(
        children: [
          Icon(
            backgroundColor == AppColors.success
                ? Icons.check_circle
                : (backgroundColor == AppColors.warning
                    ? Icons.cloud_off
                    : Icons.error),
            color: AppColors.white,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }
}
