import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';
import 'draft_page.dart';
import 'my_story_page.dart';
import 'our_letters_page.dart';

class JournalHomePage extends StatefulWidget {
  const JournalHomePage({Key? key}) : super(key: key);

  @override
  State<JournalHomePage> createState() => _JournalHomePageState();
}

class _JournalHomePageState extends State<JournalHomePage> {
  int _selectedIndex = 0;
  final _authService = AuthService();
  final _databaseService = DatabaseService();
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _currentUser = await _databaseService.getUserProfile(user.uid);

        // Create user profile if it doesn't exist
        if (_currentUser == null) {
          try {
            // Generate partner code (this will create the document if needed)
            await _databaseService.generatePartnerCode(user.uid);

            // Now fetch the profile we just created
            _currentUser = await _databaseService.getUserProfile(user.uid);
          } catch (e) {
            print('Error creating user profile: $e');
            // Continue without user profile for now
          }
        } else {
          // Generate partner code if it doesn't exist or is empty
          if (_currentUser!.partnerCode.isEmpty) {
            try {
              final code = await _databaseService.generatePartnerCode(user.uid);
              _currentUser = _currentUser!.copyWith(partnerCode: code);
            } catch (e) {
              print('Error generating partner code: $e');
              // Continue without partner code for now
            }
          }
        }

        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading user data: $e')),
        );
      }
    }
  }

  Future<void> _refreshUserData() async {
    await _loadUserData();
  }

  List<BottomNavigationBarItem> _buildBottomNavItems() {
    return [
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
                color: _selectedIndex == 0
                ? Colors.white.withOpacity(0.4)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.edit_note_rounded, size: 24),
        ),
        label: 'Draft',
      ),
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
                color: _selectedIndex == 1
                ? Colors.white.withOpacity(0.4)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.book_rounded, size: 24),
        ),
        label: 'My Story',
      ),
      BottomNavigationBarItem(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
                color: _selectedIndex == 2
                ? Colors.white.withOpacity(0.4)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.mail_outline_rounded, size: 24),
        ),
        label: 'Our Letters',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.accentBeige,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.accentBeige.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.book_outlined,
                color: AppTheme.primaryBrown,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Our Weekly Journal',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: Icon(
                    themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: AppTheme.textDark,
                  ),
                  onPressed: () => themeProvider.toggleTheme(),
                  tooltip: themeProvider.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                ),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.yellow.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.orange.withOpacity(0.6),
                width: 2,
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.link, color: Colors.orange),
              onPressed: () => _showPartnerLinkDialog(context),
              tooltip: 'Partner Code',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8, left: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.textDark),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) => DraftPage(useSerifFont: true),
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) => MyStoryPage(useSerifFont: true),
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) => OurLettersPage(useSerifFont: true),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.accentBeige,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: AppTheme.borderSoft.withOpacity(0.5),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppTheme.primaryBrown,
          unselectedItemColor: AppTheme.secondaryBrown,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 0.3,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 12,
          ),
          type: BottomNavigationBarType.fixed,
          items: _buildBottomNavItems(),
        ),
      ),
    );
  }

  void _showPartnerLinkDialog(BuildContext context) async {
    // Refresh user data to ensure partner code is loaded
    try {
      await _refreshUserData();
    } catch (e) {
      print('Error refreshing user data: $e');
    }

    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFFFFF8E7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 8,
        child: Container(
          padding: const EdgeInsets.all(28),
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentBeige.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AppTheme.primaryBrown,
                        size: 24,
                      ),
                    ),
                  const SizedBox(width: 12),
                  const Text(
                    'Partner Linking',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.accentBeige.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.accentTan,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.code_rounded,
                          size: 18,
                            color: AppTheme.textLight,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Your Partner Code:',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cardCream,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.accentTan.withOpacity(0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              _currentUser?.partnerCode ?? 'Loading...',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 3,
                                color: AppTheme.primaryBrown,
                                fontFamily: 'Courier',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.accentTan.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.copy_rounded),
                            onPressed: () {
                              // Copy to clipboard
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Code copied to clipboard!'),
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: AppTheme.primaryBrown,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                            color: AppTheme.primaryBrown,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Icon(
                    Icons.person_add_rounded,
                    size: 18,
                            color: AppTheme.textLight,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Enter Partner Code:',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'e.g., XYZ789',
                  hintStyle: TextStyle(
                    color: AppTheme.textLight.withOpacity(0.5),
                    fontFamily: 'Courier',
                  ),
                ),
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 20,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
                textCapitalization: TextCapitalization.characters,
                onChanged: (value) {
                  // Auto-uppercase the input
                  final cursorPosition = controller.selection.start;
                  controller.value = TextEditingValue(
                    text: value.toUpperCase(),
                    selection: TextSelection.collapsed(offset: cursorPosition),
                  );
                },
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (controller.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a partner code')),
                        );
                        return;
                      }

                      try {
                        final code = controller.text.trim().toUpperCase();
                        if (code.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a partner code')),
                          );
                          return;
                        }

                        final partnerId = await _databaseService.findUserByPartnerCode(code);
                        if (partnerId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Partner code not found. Please check the code and try again.')),
                          );
                          return;
                        }

                        if (partnerId == _authService.currentUser?.uid) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('You cannot link to yourself')),
                          );
                          return;
                        }

                        await _databaseService.linkPartners(_authService.currentUser!.uid, partnerId);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Partner linked successfully!')),
                        );
                        // Reload user data
                        _loadUserData();
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to link partner: ${e.toString().replaceAll('Exception: ', '')}')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBrown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Link Partner',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _logout() async {
    await _authService.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }
}