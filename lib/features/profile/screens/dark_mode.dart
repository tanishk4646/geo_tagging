// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';

// import '../services/theme_provider.dart'; // Adjust path as needed

// class DarkModeScreen extends StatelessWidget {
//   const DarkModeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final themeProvider = context.watch<ThemeProvider>();

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Appearance',
//           style: GoogleFonts.poppins(
//             color: themeProvider.isDarkMode ? Colors.white : Colors.green[900],
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor:
//             themeProvider.isDarkMode ? Colors.grey[900] : Colors.white,
//         iconTheme: IconThemeData(
//           color: themeProvider.isDarkMode ? Colors.white : Colors.green[900],
//         ),
//         elevation: 2,
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//                   colors: [Colors.grey[900]!, Colors.black87],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 )
//               : LinearGradient(
//                   colors: const [
//                     Color(0xFFE8F5E9),
//                     Color(0xFFC8E9C9),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//         ),
//         child: ListView(
//           padding: const EdgeInsets.all(24),
//           children: [
//             ListTile(
//               leading: Icon(
//                 Icons.brightness_6,
//                 color:
//                     themeProvider.isDarkMode ? Colors.white : Colors.green[700],
//               ),
//               title: Text(
//                 "Dark Mode",
//                 style: GoogleFonts.poppins(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 18,
//                   color: themeProvider.isDarkMode
//                       ? Colors.white
//                       : Colors.green[700],
//                 ),
//               ),
//               trailing: Switch.adaptive(
//                 value: themeProvider.isDarkMode,
//                 onChanged: (value) => themeProvider.toggleTheme(value),
//                 activeColor: Colors.green[600],
//               ),
//               onTap: () => themeProvider.toggleTheme(!themeProvider.isDarkMode),
//             ),
//             // Additional appearance settings can go here
//           ],
//         ),
//       ),
//     );
//   }
// }
