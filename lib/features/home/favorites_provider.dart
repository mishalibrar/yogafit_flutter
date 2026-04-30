import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import '../../core/services/notification_service.dart';

final favoritesProvider = Provider((ref) => FavoritesService(ref));

final isFavoriteProvider = StreamProvider.family<bool, int>((ref, poseId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(false);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('favorites')
      .doc(poseId.toString())
      .snapshots()
      .map((doc) => doc.exists);
});

final favoritePosesProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('favorites')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
});

class FavoritesService {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FavoritesService(this._ref);

  Future<void> toggleFavorite(Map<String, dynamic> pose) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final poseId = pose['id'].toString();
    final docRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(poseId);

    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
      NotificationService.sendInternalNotification(
        title: 'Removed from Favorites 💔',
        body: '${pose['english_name']} has been removed from your favorites.',
      );
    } else {
      await docRef.set({
        ...pose,
        'favoritedAt': FieldValue.serverTimestamp(),
      });
      NotificationService.sendInternalNotification(
        title: 'Added to Favorites ❤️',
        body: '${pose['english_name']} has been added to your favorites!',
      );
    }
  }
}
