import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/scrapbook_card.dart';
import '../models/journal_entry.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../utils/week_utils.dart';

class OurLettersPage extends StatefulWidget {
  final bool useSerifFont;

  const OurLettersPage({
    Key? key,
    required this.useSerifFont,
  }) : super(key: key);

  @override
  State<OurLettersPage> createState() => _OurLettersPageState();
}

class _OurLettersPageState extends State<OurLettersPage> {
  final _databaseService = DatabaseService();
  bool _isCreatingProfile = false;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Please log in to view partner entries'),
      );
    }

    if (_isCreatingProfile) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ScrapbookCard(
            rotation: 0,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    'Setting up your profile...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontFamily: widget.useSerifFont ? 'Georgia' : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This may take a moment',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      fontFamily: widget.useSerifFont ? 'Georgia' : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return FutureBuilder<UserModel?>(
      future: _databaseService.getUserProfile(user.uid),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ScrapbookCard(
                rotation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LinearProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        'Loading your profile...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontFamily: widget.useSerifFont ? 'Georgia' : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (userSnapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Error loading user profile'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        UserModel? userProfile = userSnapshot.data;

        // Create user profile if it doesn't exist
        if (userProfile == null) {
          // Schedule profile creation for after build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _createUserProfileIfNeeded(user.uid);
          });
          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ScrapbookCard(
                rotation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LinearProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        'Setting up your profile...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontFamily: widget.useSerifFont ? 'Georgia' : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This may take a moment',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          fontFamily: widget.useSerifFont ? 'Georgia' : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (userProfile.partnerId == null) {
          return _buildNoPartnerView();
        }

        return StreamBuilder<List<JournalEntry>>(
          stream: _databaseService.getPartnerEntries(userProfile.partnerId!),
          builder: (context, entriesSnapshot) {
            if (entriesSnapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: ScrapbookCard(
                    rotation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const LinearProgressIndicator(),
                          const SizedBox(height: 24),
                          Text(
                            'Loading partner entries...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                              fontFamily: widget.useSerifFont ? 'Georgia' : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            if (entriesSnapshot.hasError) {
              return Center(
                child: Text('Error loading partner entries: ${entriesSnapshot.error}'),
              );
            }

            final allEntries = entriesSnapshot.data ?? [];
            final now = DateTime.now();
            final visibleEntries = allEntries
                .where((entry) => WeekUtils.isFromPreviousWeek(entry.timestamp, now))
                .toList();

            if (visibleEntries.isEmpty) {
              return _buildNoEntriesView(now);
            }

            return _buildEntriesList(visibleEntries);
          },
        );
      },
    );
  }

  Future<void> _createUserProfileIfNeeded(String userId) async {
    if (_isCreatingProfile) {
      return; // Prevent multiple calls
    }

    setState(() => _isCreatingProfile = true);

    try {
      // Check again if profile exists (in case it was created elsewhere)
      final existingProfile = await _databaseService.getUserProfile(userId);
      if (existingProfile != null) {
        if (mounted) {
          setState(() => _isCreatingProfile = false);
        }
        return;
      }

      // Generate partner code (this will create the document if needed)
      final partnerCode = await _databaseService.generatePartnerCode(userId);

      if (mounted) {
        setState(() => _isCreatingProfile = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCreatingProfile = false);
      }
    }
  }

  Widget _buildNoPartnerView() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ScrapbookCard(
          rotation: 0,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.people_outline,
                  size: 64,
                  color: Color(0xFFD4A574),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No Partner Yet',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Share your partner code with someone special to start reading their letters.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF6D4C41),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8D5C4).withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Go to the home page to find and share your partner code.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF8D6E63),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoEntriesView(DateTime now) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ScrapbookCard(
          rotation: 0,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.schedule,
                  size: 64,
                  color: Color(0xFFD4A574),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No Letters Yet',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your partner\'s entries will appear here once the new week begins.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF6D4C41),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8D5C4).withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Time until next week:',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8D6E63),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        WeekUtils.formatCountdown(
                          WeekUtils.getTimeUntilNextWeek(now),
                        ),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8B4513),
                          fontFamily: 'Courier',
                        ),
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

  Widget _buildEntriesList(List<JournalEntry> visibleEntries) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: visibleEntries.length,
      itemBuilder: (context, index) {
        final entry = visibleEntries[index];
        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            margin: const EdgeInsets.only(bottom: 16),
            child: ScrapbookCard(
              rotation: (index % 2 == 0) ? -0.5 : 0.5,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.mail,
                          color: Color(0xFFD4A574),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.title,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF5D4037),
                              fontFamily: widget.useSerifFont ? 'Georgia' : 'Courier',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.timestamp.toString().split('.')[0],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8D6E63),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Display customizable content
                    if (entry.elements.isNotEmpty)
                      Container(
                        height: 200, // Smaller height for partner entries
                        decoration: BoxDecoration(
                          color: entry.backgroundColor != null
                              ? Color(int.parse(entry.backgroundColor!))
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: entry.elements.map((element) {
                            // Skip null or invalid elements
                            if (element == null || element.content == null) return const SizedBox.shrink();

                            return Positioned(
                              left: element.position?.dx != null ? element.position!.dx * 0.5 : 0.0,
                              top: element.position?.dy != null ? element.position!.dy * 0.5 : 0.0,
                              child: Container(
                                width: element.size?.width != null ? element.size!.width * 0.5 : 100.0,
                                height: element.size?.height != null ? element.size!.height * 0.5 : 50.0,
                                child: element.type == ElementType.text
                                    ? Text(
                                        element.content ?? '',
                                        style: element.textStyle?.copyWith(
                                          fontSize: (element.textStyle?.fontSize ?? 16) * 0.5,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 3,
                                      )
                                    : (element.content?.isNotEmpty == true
                                        ? Image.network(
                                            element.content!,
                                            fit: element.imageFit ?? BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                          )
                                        : const Icon(Icons.image)),
                              ),
                            );
                          }).toList(),
                        ),
                      )
                    else
                      // Fallback for legacy entries
                      Text(
                        entry.content,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: const Color(0xFF4E342E),
                          fontFamily: widget.useSerifFont ? 'Georgia' : 'Courier',
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (entry.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: entry.tags
                            .map((tag) => Chip(
                                  label: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  backgroundColor: const Color(0xFFE0BFB8),
                                  labelPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 0,
                                  ),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}