import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: String.fromEnvironment(
          'FIREBASE_API_KEY',
          defaultValue: 'AIzaSyDdRKRRGEJzh4pv0QA4DriD3pxagIlmlAY',
        ),
        authDomain: 'udu-s-chat.firebaseapp.com',
        projectId: 'udu-s-chat',
        storageBucket: 'udu-s-chat.firebasestorage.app',
        messagingSenderId: '485700189796',
        appId: '1:485700189796:android:b9cf7092f538a492eea971',
      ),
    );
  } else {
    await Firebase.initializeApp();
    await GoogleSignIn.instance.initialize(
      serverClientId: '485700189796-4rvlfc3br155uicdgmv068qk70t0o3e0.apps.googleusercontent.com',
    );
  }
  runApp(const UdusChatApp());
}

String _initialOf(String? text) {
  final t = (text ?? '').trim();
  return t.isEmpty ? '?' : t[0].toUpperCase();
}

String _friendlyError(Object e) {
  final s = e.toString();
  if (s.contains('canceled') || s.contains('cancelled') || s.contains('popup-closed-by-user')) {
    return 'Sign-in was cancelled. Tap Continue with Google to try again.';
  }
  if (s.contains('network-request-failed') || s.contains('network_error')) {
    return 'No internet connection. Please check your network and try again.';
  }
  return s.replaceAll(RegExp(r'^\[[^\]]+\]\s*'), '').replaceFirst('Exception: ', '');
}

class UdusChatApp extends StatefulWidget {
  const UdusChatApp({super.key});

  @override
  State<UdusChatApp> createState() => _UdusChatAppState();
}

class _UdusChatAppState extends State<UdusChatApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme(bool isDark) {
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF3F4F6),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        brightness: Brightness.light,
      ),
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF111317),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        brightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      title: "udu's chat",
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: AuthGate(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onToggleTheme;
  const AuthGate({super.key, required this.isDark, required this.onToggleTheme});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  Map<String, dynamic>? _profile;
  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_handleAuth);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _handleAuth(User? user) async {
    if (user == null) {
      if (mounted) {
        setState(() {
          _profile = null;
          _checking = false;
        });
      }
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (snap.exists && (snap.data()?['displayName'] as String?)?.isNotEmpty == true) {
        final data = {'uid': user.uid, ...snap.data()!};
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'isOnline': true,
          'lastSeenAt': DateTime.now().millisecondsSinceEpoch,
        }, SetOptions(merge: true));
        if (mounted) {
          setState(() {
            _profile = data;
            _checking = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _profile = null;
            _checking = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _profile = null;
          _checking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const SplashScreen();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SignInScreen();
    if (_profile == null) {
      return ProfileSetupScreen(
        user: user,
        onDone: (profile) => setState(() => _profile = profile),
      );
    }
    return HomeScreen(
      currentUser: _profile!,
      isDark: widget.isDark,
      onToggleTheme: widget.onToggleTheme,
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 20),
            const Text(
              "udu's chat",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 6),
            Text(
              'Connect & chat globally',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF2563EB)),
            ),
          ],
        ),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) throw Exception('Missing Google ID token.');
        final cred = GoogleAuthProvider.credential(idToken: idToken);
        await FirebaseAuth.instance.signInWithCredential(cred);
      }
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleText = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF161C2E), const Color(0xFF111317)]
                : [const Color(0xFFEFF6FF), const Color(0xFFF8FAFC)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.22),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset('assets/logo.jpg', fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Welcome to udu's chat",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fast, private & friendly messaging with your friends worldwide.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, height: 1.4, color: subtleText),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: isDark ? const Color(0xFF2A2F3A) : const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _FeatureRow(
                            icon: Icons.verified_user_rounded,
                            color: const Color(0xFF2563EB),
                            title: 'Verified Google Sign-In',
                            subtitle: 'Real accounts only — zero spam or fake IDs',
                            subtleColor: subtleText,
                          ),
                          const SizedBox(height: 14),
                          _FeatureRow(
                            icon: Icons.alternate_email_rounded,
                            color: const Color(0xFF10B981),
                            title: 'Unique User ID',
                            subtitle: 'Find friends quickly & send friend requests',
                            subtleColor: subtleText,
                          ),
                          const SizedBox(height: 14),
                          _FeatureRow(
                            icon: Icons.group_rounded,
                            color: const Color(0xFFF59E0B),
                            title: 'Friends-Only Groups',
                            subtitle: 'Real-time chat with Sent, Delivered & Seen',
                            subtleColor: subtleText,
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _signInWithGoogle,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _loading
                                  ? const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                        ),
                                        SizedBox(width: 10),
                                        Text('Signing in...', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 26,
                                          height: 26,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: const Text(
                                            'G',
                                            style: TextStyle(
                                              color: Color(0xFF2563EB),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          'Continue with Google',
                                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No password needed • Instant cloud sync',
                      style: TextStyle(fontSize: 12, color: subtleText),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Color subtleColor;

  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.subtleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              Text(subtitle, style: TextStyle(fontSize: 12, color: subtleColor)),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileSetupScreen extends StatefulWidget {
  final User user;
  final ValueChanged<Map<String, dynamic>> onDone;
  const ProfileSetupScreen({super.key, required this.user, required this.onDone});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameCtrl;
  final _aboutCtrl = TextEditingController(text: "Hey there! I am using udu's chat.");
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.displayName ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 3) {
      setState(() => _error = 'Please enter a unique User ID (min 3 characters).');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final lower = name.toLowerCase();
      final all = await FirebaseFirestore.instance.collection('users').get();
      final taken = all.docs.any((d) =>
          d.id != widget.user.uid &&
          ((d.data()['displayName'] as String?)?.trim().toLowerCase() == lower));
      if (taken) {
        setState(() {
          _error = '"$name" is already taken. Choose another.';
          _saving = false;
        });
        return;
      }
      final profile = {
        'uid': widget.user.uid,
        'email': widget.user.email ?? '',
        'phoneNumber': widget.user.email ?? '',
        'displayName': name,
        'displayNameLower': lower,
        'about': _aboutCtrl.text.trim().isEmpty ? "Hey there! I am using udu's chat." : _aboutCtrl.text.trim(),
        'isOnline': true,
        'lastSeenAt': DateTime.now().millisecondsSinceEpoch,
      };
      await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set(profile, SetOptions(merge: true));
      widget.onDone(profile);
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Choose Unique User ID', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text('Friends can search and send you friend requests with this ID.', style: TextStyle(fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Unique User ID',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _aboutCtrl,
                  decoration: InputDecoration(
                    labelText: 'About',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        if (!kIsWeb) await GoogleSignIn.instance.signOut();
                        await FirebaseAuth.instance.signOut();
                      },
                      child: const Text('Back'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? 'Saving...' : 'Start Chatting'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  final bool isDark;
  final ValueChanged<bool> onToggleTheme;
  const HomeScreen({super.key, required this.currentUser, required this.isDark, required this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;
  String _search = '';

  Color _avatarColor(int index) {
    const colors = [Color(0xFF3B82F6), Color(0xFF10B981), Color(0xFFF59E0B)];
    return colors[index % colors.length];
  }

  Future<void> _openDirectChat(Map<String, dynamic> other, Set<String> existingChatIds) async {
    final myUid = widget.currentUser['uid'] as String;
    final otherUid = other['uid'] as String;
    final ids = [myUid, otherUid]..sort();
    final chatId = ids.join('_');

    if (!existingChatIds.contains(chatId)) {
      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
        'type': 'DIRECT',
        'participantIds': [myUid, otherUid],
        'adminIds': <String>[],
        'participantNames': {
          myUid: widget.currentUser['displayName'] ?? 'User',
          otherUid: other['displayName'] ?? 'User',
        },
        'participantPhones': {
          myUid: widget.currentUser['email'] ?? '',
          otherUid: other['email'] ?? '',
        },
        'lastMessagePreview': '',
        'lastMessageSenderId': '',
        'lastMessageType': 'TEXT',
        'lastMessageStatus': 'SENT',
        'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId,
          chatTitle: (other['displayName'] as String?) ?? 'Chat',
          isGroup: false,
          currentUser: widget.currentUser,
          existingChatIds: existingChatIds,
        ),
      ),
    );
  }

  Future<void> _sendFriendRequest(Map<String, dynamic> other) async {
    final myUid = widget.currentUser['uid'] as String;
    final otherUid = other['uid'] as String;
    final ids = [myUid, otherUid]..sort();
    final reqId = ids.join('_');
    await FirebaseFirestore.instance.collection('friend_requests').doc(reqId).set({
      'id': reqId,
      'fromUid': myUid,
      'fromName': widget.currentUser['displayName'] ?? 'User',
      'toUid': otherUid,
      'toName': other['displayName'] ?? 'User',
      'participants': [myUid, otherUid],
      'status': 'PENDING',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Friend request sent to ${other['displayName']}')),
      );
    }
  }

  void _showCreateGroupDialog(List<Map<String, dynamic>> friends, Set<String> existingChatIds) {
    final titleCtrl = TextEditingController();
    final selected = <String>{};
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Create Group (Friends Only)'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 340,
              child: friends.isEmpty
                  ? const Text('You have no friends yet. Send & accept friend requests first to add friends to a group!')
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(hintText: 'Group Name'),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            itemCount: friends.length,
                            itemBuilder: (_, i) {
                              final u = friends[i];
                              final uid = u['uid'] as String;
                              return CheckboxListTile(
                                value: selected.contains(uid),
                                title: Text((u['displayName'] as String?) ?? 'Friend'),
                                onChanged: (v) => setS(() {
                                  if (v == true) {
                                    selected.add(uid);
                                  } else {
                                    selected.remove(uid);
                                  }
                                }),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            if (friends.isNotEmpty)
              FilledButton(
                onPressed: () async {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;
                  final myUid = widget.currentUser['uid'] as String;
                  final chatId = 'grp_${DateTime.now().millisecondsSinceEpoch}';
                  await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
                    'type': 'GROUP',
                    'title': title,
                    'participantIds': [myUid, ...selected],
                    'adminIds': [myUid],
                    'lastMessagePreview': '${widget.currentUser['displayName']} created group "$title"',
                    'lastMessageSenderId': myUid,
                    'lastMessageType': 'SYSTEM',
                    'lastMessageStatus': 'SENT',
                    'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chatId,
                        chatTitle: title,
                        isGroup: true,
                        currentUser: widget.currentUser,
                        existingChatIds: existingChatIds,
                      ),
                    ),
                  );
                },
                child: const Text('Create'),
              ),
          ],
        ),
      ),
    ).then((_) => titleCtrl.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final myUid = widget.currentUser['uid'] as String;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1D23) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2A2F3A) : const Color(0xFFE5E7EB);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('friend_requests')
          .where('participants', arrayContains: myUid)
          .snapshots(),
      builder: (_, freqSnap) {
        final reqDocs = (freqSnap.data?.docs ?? [])
            .map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>})
            .toList();
        final friendUids = reqDocs
            .where((r) => r['status'] == 'ACCEPTED')
            .map((r) => r['fromUid'] == myUid ? r['toUid'] as String : r['fromUid'] as String)
            .toSet();
        final pendingSentUids = reqDocs
            .where((r) => r['status'] == 'PENDING' && r['fromUid'] == myUid)
            .map((r) => r['toUid'] as String)
            .toSet();
        final incomingPending = reqDocs.where((r) => r['status'] == 'PENDING' && r['toUid'] == myUid).toList();
        final incomingSenderUids = incomingPending.map((r) => r['fromUid'] as String).toSet();

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chats')
              .where('participantIds', arrayContains: myUid)
              .snapshots(),
          builder: (_, chatSnap) {
            final chats = (chatSnap.data?.docs ?? [])
                .map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>})
                .toList()
              ..sort((a, b) => ((b['lastMessageTime'] ?? 0) as int)
                  .compareTo((a['lastMessageTime'] ?? 0) as int));
            final existingChatIds = chats.map((c) => c['id'] as String).toSet();

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  _tabIndex == 0 ? "udu's chat" : (_tabIndex == 1 ? 'Friends' : 'Settings'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                actions: _tabIndex == 0
                    ? [
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance.collection('users').snapshots(),
                          builder: (_, snap) {
                            final friends = (snap.data?.docs ?? [])
                                .map((d) => {'uid': d.id, ...d.data() as Map<String, dynamic>})
                                .where((u) => friendUids.contains(u['uid']))
                                .toList();
                            return IconButton(
                              icon: const Icon(Icons.group_add_rounded),
                              tooltip: 'New Group (Friends)',
                              onPressed: () => _showCreateGroupDialog(friends, existingChatIds),
                            );
                          },
                        ),
                      ]
                    : null,
              ),
              body: _tabIndex == 0
                  ? Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
                            decoration: InputDecoration(
                              hintText: 'Search chats or User ID...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              filled: true,
                              fillColor: cardColor,
                              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: borderColor),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance.collection('users').snapshots(),
                            builder: (_, userSnap) {
                              final filteredChats = chats.where((c) {
                                final title = _chatTitle(c, myUid).toLowerCase();
                                return _search.isEmpty || title.contains(_search);
                              }).toList();

                              final matchingUsers = _search.isEmpty
                                  ? <Map<String, dynamic>>[]
                                  : (userSnap.data?.docs ?? [])
                                      .map((d) => {'uid': d.id, ...d.data() as Map<String, dynamic>})
                                      .where((u) =>
                                          u['uid'] != myUid &&
                                          ((u['displayName'] as String?) ?? '').toLowerCase().contains(_search))
                                      .toList();

                              if (filteredChats.isEmpty && matchingUsers.isEmpty) {
                                return const Center(child: Text('No chats found. Search a User ID to start!'));
                              }

                              return ListView(
                                padding: const EdgeInsets.only(bottom: 24),
                                children: [
                                  ...filteredChats.asMap().entries.map((entry) {
                                    final i = entry.key;
                                    final c = entry.value;
                                    final title = _chatTitle(c, myUid);
                                    final isGroup = c['type'] == 'GROUP';
                                    final timeMs = c['lastMessageTime'] as int?;
                                    final timeStr = timeMs != null
                                        ? DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(timeMs))
                                        : '';
                                    return Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: cardColor,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: borderColor),
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: _avatarColor(i),
                                          child: isGroup
                                              ? const Icon(Icons.group_rounded, color: Colors.white)
                                              : Text(_initialOf(title),
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        ),
                                        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                        subtitle: Text((c['lastMessagePreview'] as String?) ?? '',
                                            maxLines: 1, overflow: TextOverflow.ellipsis),
                                        trailing: Text(timeStr, style: const TextStyle(fontSize: 11)),
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ChatScreen(
                                              chatId: c['id'] as String,
                                              chatTitle: title,
                                              isGroup: isGroup,
                                              currentUser: widget.currentUser,
                                              existingChatIds: existingChatIds,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                  if (matchingUsers.isNotEmpty) ...[
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(18, 12, 18, 4),
                                      child: Text("Users on udu's chat",
                                          style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700, fontSize: 12)),
                                    ),
                                    ...matchingUsers.map((u) {
                                      final uid = u['uid'] as String;
                                      final name = (u['displayName'] as String?) ?? 'User';
                                      final isFriend = friendUids.contains(uid);
                                      final isPendingSent = pendingSentUids.contains(uid);
                                      final isIncoming = incomingSenderUids.contains(uid);

                                      Widget trailing;
                                      if (isFriend) {
                                        trailing = const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981));
                                      } else if (isPendingSent) {
                                        trailing = const Chip(label: Text('Sent', style: TextStyle(fontSize: 11)));
                                      } else if (isIncoming) {
                                        trailing = TextButton(
                                          onPressed: () {
                                            final ids = [myUid, uid]..sort();
                                            FirebaseFirestore.instance
                                                .collection('friend_requests')
                                                .doc(ids.join('_'))
                                                .update({'status': 'ACCEPTED'});
                                          },
                                          child: const Text('Accept'),
                                        );
                                      } else {
                                        trailing = IconButton(
                                          icon: const Icon(Icons.person_add_rounded, color: Color(0xFF2563EB)),
                                          tooltip: 'Send Friend Request',
                                          onPressed: () => _sendFriendRequest(u),
                                        );
                                      }

                                      return Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: cardColor,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: borderColor),
                                        ),
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor: const Color(0xFF2563EB),
                                            child: Text(_initialOf(name), style: const TextStyle(color: Colors.white)),
                                          ),
                                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                          subtitle: Text(isFriend ? 'Friend' : 'Tap to message'),
                                          trailing: trailing,
                                          onTap: () => _openDirectChat(u, existingChatIds),
                                        ),
                                      );
                                    }),
                                  ],
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : _tabIndex == 1
                      ? ListView(
                          padding: const EdgeInsets.all(14),
                          children: [
                            if (incomingPending.isNotEmpty) ...[
                              const Text('Friend Requests', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 8),
                              ...incomingPending.map((r) => Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: borderColor),
                                    ),
                                    child: ListTile(
                                      title: Text((r['fromName'] as String?) ?? 'User',
                                          style: const TextStyle(fontWeight: FontWeight.w700)),
                                      subtitle: const Text('Wants to be your friend'),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.close_rounded, color: Colors.red),
                                            onPressed: () => FirebaseFirestore.instance
                                                .collection('friend_requests')
                                                .doc(r['id'] as String)
                                                .delete(),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.check_rounded, color: Color(0xFF10B981)),
                                            onPressed: () => FirebaseFirestore.instance
                                                .collection('friend_requests')
                                                .doc(r['id'] as String)
                                                .update({'status': 'ACCEPTED'}),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )),
                              const SizedBox(height: 16),
                            ],
                            const Text('My Friends', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            const SizedBox(height: 8),
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance.collection('users').snapshots(),
                              builder: (_, snap) {
                                final friends = (snap.data?.docs ?? [])
                                    .map((d) => {'uid': d.id, ...d.data() as Map<String, dynamic>})
                                    .where((u) => friendUids.contains(u['uid']))
                                    .toList();
                                if (friends.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Text('No friends yet. Search a User ID on Chats tab to send a friend request!'),
                                  );
                                }
                                return Column(
                                  children: friends.map((u) {
                                    final name = (u['displayName'] as String?) ?? 'Friend';
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color: cardColor,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(color: borderColor),
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: const Color(0xFF10B981),
                                          child: Text(_initialOf(name), style: const TextStyle(color: Colors.white)),
                                        ),
                                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                        subtitle: Text((u['about'] as String?) ?? ''),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.person_remove_rounded, color: Color(0xFFDC2626)),
                                          tooltip: 'Unfriend',
                                          onPressed: () async {
                                            final ok = await showDialog<bool>(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text('Unfriend?'),
                                                content: Text('Remove $name from your friends?'),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
                                                  FilledButton(
                                                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                                                    onPressed: () => Navigator.pop(ctx, true),
                                                    child: const Text('Unfriend'),
                                                  ),
                                                ],
                                              ),
                                            );
                                            if (ok == true) {
                                              final ids = [myUid, u['uid'] as String]..sort();
                                              await FirebaseFirestore.instance
                                                  .collection('friend_requests')
                                                  .doc(ids.join('_'))
                                                  .delete();
                                            }
                                          },
                                        ),
                                        onTap: () => _openDirectChat(u, existingChatIds),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: const Color(0xFF2563EB),
                                    child: Text(
                                      _initialOf(widget.currentUser['displayName'] as String?),
                                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text((widget.currentUser['displayName'] as String?) ?? '',
                                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                                        Text((widget.currentUser['email'] as String?) ?? '', style: const TextStyle(fontSize: 12)),
                                        Text((widget.currentUser['about'] as String?) ?? '', style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile(
                              title: const Text('Dark Mode'),
                              value: widget.isDark,
                              onChanged: widget.onToggleTheme,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.tonal(
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(myUid)
                                    .set({'isOnline': false, 'lastSeenAt': DateTime.now().millisecondsSinceEpoch}, SetOptions(merge: true))
                                    .catchError((_) {});
                                if (!kIsWeb) await GoogleSignIn.instance.signOut();
                                await FirebaseAuth.instance.signOut();
                              },
                              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFEE2E2)),
                              child: const Text('Sign Out', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) => setState(() => _tabIndex = i),
                destinations: [
                  const NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: incomingPending.isNotEmpty,
                      label: Text('${incomingPending.length}'),
                      child: const Icon(Icons.people_outline_rounded),
                    ),
                    selectedIcon: const Icon(Icons.people_rounded),
                    label: 'Friends',
                  ),
                  const NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _chatTitle(Map<String, dynamic> chat, String myUid) {
    if (chat['type'] == 'GROUP') return (chat['title'] as String?) ?? 'Group';
    final names = (chat['participantNames'] as Map<String, dynamic>?) ?? {};
    final ids = List<String>.from(chat['participantIds'] ?? []);
    final other = ids.firstWhere((id) => id != myUid, orElse: () => '');
    return (names[other] as String?) ?? 'Chat';
  }
}

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String chatTitle;
  final bool isGroup;
  final Map<String, dynamic> currentUser;
  final Set<String> existingChatIds;
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.chatTitle,
    required this.isGroup,
    required this.currentUser,
    required this.existingChatIds,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Map<String, dynamic>? _replyTo;
  bool _showEmoji = false;

  static const _emojis = [
    '😀','😃','😄','😁','😆','😅','😂','🤣','😊','😇','😉','😌','😍','🥰','😘','😋',
    '😎','🤩','🥳','🥺','😢','😭','😤','😠','🤯','😳','🤔','🤭','😴','🤮','🤒','🤕',
    '❤️','🧡','💛','💚','💙','💜','🖤','🤍','💔','🔥','✨','🎉','💯','👍','👎','👏',
    '🙌','🤝','🙏','✌️','🤞','👌','👋','💪','🫶','💐','🌹','☕','🍕','🎂','🚀','🌟',
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    final reply = _replyTo;
    setState(() {
      _replyTo = null;
      _showEmoji = false;
    });

    final msgId = DateTime.now().microsecondsSinceEpoch.toString();
    final now = DateTime.now().millisecondsSinceEpoch;
    final myUid = widget.currentUser['uid'] as String;

    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .doc(msgId)
          .set({
        'id': msgId,
        'chatId': widget.chatId,
        'senderId': myUid,
        'senderName': widget.currentUser['displayName'] ?? 'User',
        'senderPhone': widget.currentUser['email'] ?? '',
        'type': 'TEXT',
        'text': text,
        'replyToMessageId': reply?['id'],
        'replyToSenderName': reply?['senderName'],
        'replyToPreview': reply?['text'],
        'deletedFor': <String>[],
        'status': 'SENT',
        'createdAt': now,
      });

      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).update({
        'lastMessagePreview': text,
        'lastMessageSenderId': myUid,
        'lastMessageType': 'TEXT',
        'lastMessageStatus': 'SENT',
        'lastMessageTime': now,
      });

      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: ${_friendlyError(e)}')),
        );
      }
    }
  }

  Future<void> _showChatInfoModal() async {
    final myUid = widget.currentUser['uid'] as String;
    final chatDoc = await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).get();
    final chat = chatDoc.data() ?? {};
    final memberIds = List<String>.from(chat['participantIds'] ?? []);
    final admins = List<String>.from(chat['adminIds'] ?? []);
    final usersSnap = await FirebaseFirestore.instance.collection('users').get();
    final userMap = {for (final d in usersSnap.docs) d.id: {'uid': d.id, ...d.data()}};

    if (!mounted) return;
    if (widget.isGroup) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${widget.chatTitle} (${memberIds.length} members)'),
          content: SizedBox(
            width: 340,
            height: 280,
            child: ListView.builder(
              itemCount: memberIds.length,
              itemBuilder: (_, i) {
                final uid = memberIds[i];
                final u = userMap[uid];
                final name = (u?['displayName'] as String?) ?? 'Member';
                final isAdmin = admins.contains(uid);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF2563EB),
                    child: Text(_initialOf(name), style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(uid == myUid ? '$name (You)' : name),
                  subtitle: Text((u?['about'] as String?) ?? ''),
                  trailing: isAdmin ? const Text('Admin', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700)) : null,
                  onTap: uid == myUid || u == null
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          final ids = [myUid, uid]..sort();
                          final directId = ids.join('_');
                          if (!widget.existingChatIds.contains(directId)) {
                            await FirebaseFirestore.instance.collection('chats').doc(directId).set({
                              'type': 'DIRECT',
                              'participantIds': [myUid, uid],
                              'adminIds': <String>[],
                              'participantNames': {
                                myUid: widget.currentUser['displayName'] ?? 'User',
                                uid: name,
                              },
                              'lastMessagePreview': '',
                              'lastMessageSenderId': '',
                              'lastMessageType': 'TEXT',
                              'lastMessageStatus': 'SENT',
                              'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
                            }, SetOptions(merge: true));
                          }
                          if (!mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                chatId: directId,
                                chatTitle: name,
                                isGroup: false,
                                currentUser: widget.currentUser,
                                existingChatIds: widget.existingChatIds,
                              ),
                            ),
                          );
                        },
                );
              },
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
        ),
      );
    } else {
      final otherUid = memberIds.firstWhere((id) => id != myUid, orElse: () => '');
      final other = userMap[otherUid];
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text((other?['displayName'] as String?) ?? widget.chatTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: ${(other?['email'] as String?) ?? 'Hidden'}', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              Text('About: ${(other?['about'] as String?) ?? "Hey there! I am using udu's chat."}'),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
        ),
      );
    }
  }

  Future<void> _showMessageOptions(DocumentReference ref, Map<String, dynamic> m, bool isOut) async {
    final isDeletedAll = m['deletedForEveryone'] == true;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOut && !isDeletedAll)
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(ctx);
                  _editMessage(ref, (m['text'] as String?) ?? '');
                },
              ),
            if (isOut && !isDeletedAll)
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: Color(0xFFDC2626)),
                title: const Text('Delete for Everyone', style: TextStyle(color: Color(0xFFDC2626))),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ref.update({'deletedForEveryone': true, 'text': 'This message was deleted'});
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete for Me'),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.update({'deletedFor': FieldValue.arrayUnion([widget.currentUser['uid']])});
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editMessage(DocumentReference ref, String currentText) async {
    final ctrl = TextEditingController(text: currentText);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (updated != null && updated.isNotEmpty) {
      await ref.update({'text': updated, 'edited': true});
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = widget.currentUser['uid'] as String;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _showChatInfoModal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.chatTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              Text(
                widget.isGroup ? 'Tap for group members' : 'Tap for profile',
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(includeMetadataChanges: true),
              builder: (_, snap) {
                final docs = (snap.data?.docs ?? []).where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return !(List<String>.from(data['deletedFor'] ?? [])).contains(myUid);
                }).toList();

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final doc = docs[i];
                    final m = {'id': doc.id, ...doc.data() as Map<String, dynamic>};
                    final isOut = m['senderId'] == myUid;
                    if (!isOut && m['status'] != 'READ') {
                      doc.reference.update({'status': 'READ'}).catchError((_) {});
                    }
                    final timeMs = m['createdAt'] as int?;
                    final timeStr = timeMs != null
                        ? DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(timeMs))
                        : '';
                    final statusLabel = !isOut
                        ? ''
                        : (doc.metadata.hasPendingWrites
                            ? ' • Sending'
                            : (m['status'] == 'READ'
                                ? ' • Seen'
                                : (m['status'] == 'DELIVERED' ? ' • Delivered' : ' • Sent')));
                    final isDeletedAll = m['deletedForEveryone'] == true;

                    return Dismissible(
                      key: ValueKey('swipe_${m['id']}'),
                      direction: DismissDirection.startToEnd,
                      confirmDismiss: (_) async {
                        setState(() => _replyTo = m);
                        return false;
                      },
                      child: GestureDetector(
                        onLongPress: () => _showMessageOptions(doc.reference, m, isOut),
                        child: Align(
                          alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: isOut
                                  ? const Color(0xFF2563EB)
                                  : (isDark ? const Color(0xFF1F232B) : Colors.white),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (m['replyToPreview'] != null && !isDeletedAll)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${m['replyToSenderName'] ?? ''}: ${m['replyToPreview']}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isOut ? Colors.white70 : null,
                                      ),
                                    ),
                                  ),
                                Text(
                                  (m['text'] as String?) ?? '',
                                  style: TextStyle(
                                    color: isOut ? (isDeletedAll ? Colors.white70 : Colors.white) : (isDeletedAll ? Colors.grey : null),
                                    fontSize: 15,
                                    fontStyle: isDeletedAll ? FontStyle.italic : FontStyle.normal,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${m['senderName'] ?? ''} • $timeStr${m['edited'] == true ? ' (edited)' : ''}$statusLabel',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isOut ? Colors.white70 : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_replyTo != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: Theme.of(context).cardColor,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Replying to ${_replyTo!['senderName']}: ${_replyTo!['text']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _replyTo = null),
                  ),
                ],
              ),
            ),
          if (_showEmoji)
            Container(
              height: 200,
              color: Theme.of(context).cardColor,
              child: GridView.builder(
                padding: const EdgeInsets.all(10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8),
                itemCount: _emojis.length,
                itemBuilder: (_, i) => InkWell(
                  onTap: () {
                    _msgCtrl.text += _emojis[i];
                    _msgCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _msgCtrl.text.length));
                  },
                  child: Center(child: Text(_emojis[i], style: const TextStyle(fontSize: 24))),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined),
                    onPressed: () => setState(() => _showEmoji = !_showEmoji),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        fillColor: isDark ? const Color(0xFF1A1D23) : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF2563EB),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
