import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/scrapbook_card.dart';
import '../widgets/customizable_journal_editor.dart';
import '../theme.dart';

class DraftPage extends StatefulWidget {
  final bool useSerifFont;

  const DraftPage({Key? key, required this.useSerifFont}) : super(key: key);

  @override
  State<DraftPage> createState() => _DraftPageState();
}

class _DraftPageState extends State<DraftPage> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Please log in to create entries'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ScrapbookCard(
            rotation: 0.5,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPeach.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.edit_note_rounded,
                      size: 64,
                      color: AppTheme.primaryWarm,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Create Your Story',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                      fontFamily: widget.useSerifFont ? 'Georgia' : null,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Design your journal entry with text, images, and creative layouts. Mix photos from your week with your thoughts and memories.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                      height: 1.7,
                      fontFamily: widget.useSerifFont ? 'Georgia' : null,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CustomizableJournalEditor(
                            userId: user.uid,
                            useSerifFont: widget.useSerifFont,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 22),
                    label: const Text(
                      'Create New Entry',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryWarm,
                      foregroundColor: AppTheme.cardCream,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPeach.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primaryWarm.withOpacity(0.25),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppTheme.primaryWarm,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'What you can do:',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDark,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureItem('Add photos from your camera roll'),
                        _buildFeatureItem('Position text anywhere on the page'),
                        _buildFeatureItem('Customize fonts, colors, and sizes'),
                        _buildFeatureItem('Choose background colors'),
                        _buildFeatureItem('Create scrapbook-style layouts'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.primaryWarm.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppTheme.primaryWarm,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.textMedium,
                fontFamily: widget.useSerifFont ? 'Georgia' : null,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}