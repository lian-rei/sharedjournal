import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/journal_entry.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users collection reference
  CollectionReference get _users => _firestore.collection('users');

  // Journal entries collection reference
  CollectionReference get _entries => _firestore.collection('entries');

  // Create or update user profile
  Future<void> createUserProfile(UserModel user) async {
    try {
      await _users.doc(user.id).set(user.toJson());
    } catch (e) {
      throw e;
    }
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final doc = await _users.doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return UserModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw e;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await _users.doc(userId).update(data);
  }

  // Create journal entry
  Future<void> createJournalEntry(JournalEntry entry) async {
    await _entries.doc(entry.id).set(entry.toJson());
  }

  // Get user's journal entries
  Stream<List<JournalEntry>> getUserEntries(String userId) {
    return _entries
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              try {
                return JournalEntry.fromJson(doc.data() as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing journal entry ${doc.id}: $e');
                // Return a minimal valid entry to prevent crashes
                return JournalEntry(
                  id: doc.id,
                  userId: userId,
                  title: 'Error loading entry',
                  timestamp: DateTime.now(),
                  tags: [],
                  elements: [],
                );
              }
            })
            .toList());
  }

  // Get partner's entries (for "Our Letters" - entries from previous week)
  Stream<List<JournalEntry>> getPartnerEntries(String partnerId) {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));

    return _entries
        .where('userId', isEqualTo: partnerId)
        .where('timestamp', isLessThan: Timestamp.fromDate(weekStart))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              try {
                return JournalEntry.fromJson(doc.data() as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing partner journal entry ${doc.id}: $e');
                // Return a minimal valid entry to prevent crashes
                return JournalEntry(
                  id: doc.id,
                  userId: partnerId,
                  title: 'Error loading entry',
                  timestamp: DateTime.now(),
                  tags: [],
                  elements: [],
                );
              }
            })
            .toList());
  }

  // Update journal entry
  Future<void> updateJournalEntry(String entryId, Map<String, dynamic> data) async {
    await _entries.doc(entryId).update(data);
  }

  // Delete journal entry
  Future<void> deleteJournalEntry(String entryId) async {
    await _entries.doc(entryId).delete();
  }

  // Link partners
  Future<void> linkPartners(String userId, String partnerId) async {
    try {
      // Check if both users exist
      final userDoc = await _users.doc(userId).get();
      final partnerDoc = await _users.doc(partnerId).get();
      
      if (!userDoc.exists) {
        throw Exception('Your user profile does not exist. Please try logging out and back in.');
      }
      
      if (!partnerDoc.exists) {
        throw Exception('Partner user profile does not exist.');
      }
      
      // Check if either user is already linked to someone else
      final userData = userDoc.data() as Map<String, dynamic>?;
      final partnerData = partnerDoc.data() as Map<String, dynamic>?;
      
      final userCurrentPartner = userData?['partnerId'] as String?;
      final partnerCurrentPartner = partnerData?['partnerId'] as String?;
      
      if (userCurrentPartner != null && userCurrentPartner != partnerId) {
        throw Exception('You are already linked to another partner. Please unlink first.');
      }
      
      if (partnerCurrentPartner != null && partnerCurrentPartner != userId) {
        throw Exception('This partner is already linked to someone else.');
      }
      
      // If already linked to each other, no need to update
      if (userCurrentPartner == partnerId && partnerCurrentPartner == userId) {
        return; // Already linked
      }
      
      final batch = _firestore.batch();

      // Update user's partnerId (use set with merge to ensure document exists)
      batch.set(_users.doc(userId), {'partnerId': partnerId}, SetOptions(merge: true));

      // Update partner's partnerId
      batch.set(_users.doc(partnerId), {'partnerId': userId}, SetOptions(merge: true));

      await batch.commit();
    } catch (e) {
      print('Error linking partners: $e');
      rethrow;
    }
  }

  // Generate unique partner code
  Future<String> generatePartnerCode(String userId) async {
    const maxAttempts = 10; // Prevent infinite recursion
    int attempts = 0;

    while (attempts < maxAttempts) {
      final code = _generateCode();
      try {
        // Check if code exists
        final existing = await _users.where('partnerCode', isEqualTo: code).get();
        if (existing.docs.isEmpty) {
          // Code is unique, update user with code

          // First check if user document exists, create it if not
          final userDoc = await _users.doc(userId).get();
          if (!userDoc.exists) {
            await _users.doc(userId).set({
              'id': userId,
              'partnerCode': code,
              'partnerId': null,
            });
          } else {
            // Document exists, just update the partner code
            await _users.doc(userId).update({'partnerCode': code});
          }

          return code;
        }
      } catch (e) {
        // If there's an error, try a different code
      }
      attempts++;
    }

    // If we can't generate a unique code after max attempts, use a fallback
    final fallbackCode = 'FB${userId.substring(0, 4).toUpperCase()}';

    // Ensure document exists for fallback code too
    final userDoc = await _users.doc(userId).get();
    if (!userDoc.exists) {
      await _users.doc(userId).set({
        'id': userId,
        'partnerCode': fallbackCode,
        'partnerId': null,
      });
    } else {
      await _users.doc(userId).update({'partnerCode': fallbackCode});
    }

    return fallbackCode;
  }

  // Find user by partner code
  Future<String?> findUserByPartnerCode(String code) async {
    try {
      // Normalize code to uppercase and trim whitespace
      final normalizedCode = code.trim().toUpperCase();
      if (normalizedCode.isEmpty) {
        return null;
      }
      
      final query = await _users.where('partnerCode', isEqualTo: normalizedCode).get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.id;
      }
      return null;
    } catch (e) {
      print('Error finding user by partner code: $e');
      return null;
    }
  }

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch + DateTime.now().microsecondsSinceEpoch;
    String code = '';
    for (int i = 0; i < 6; i++) {
      // Use different seed for each character with more entropy
      final seed = (random + i * 37 + i * i * 17) % chars.length; // Use multiple primes for better distribution
      code += chars[seed];
    }
    return code;
  }
}