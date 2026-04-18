import 'package:flutter_riverpod/flutter_riverpod.dart';

// True when the user is browsing without logging in ("Preview" mode).
// Set to false on sign-out so the router can redirect to /login automatically.
final previewModeProvider = StateProvider<bool>((ref) => false);

// Drives the unread dot on the bell icon. Set to false when user marks all read.
final hasUnreadNotificationsProvider = StateProvider<bool>((ref) => true);
