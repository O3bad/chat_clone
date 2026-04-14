import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/chat_theme.dart';

/// Profile screen — view/edit username, change password.
class ProfileScreen extends StatefulWidget {
  final User currentUser;

  const ProfileScreen({super.key, required this.currentUser});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _usernameController = TextEditingController();
  final _userService = UserService();
  bool _editing = false;
  bool _saving = false;
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = widget.currentUser;
    _usernameController.text = _user.username;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _saveUsername() async {
    final name = _usernameController.text.trim();
    if (name.isEmpty || name == _user.username) {
      setState(() => _editing = false);
      return;
    }
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name must be at least 2 characters')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _userService.updateUsername(_user.id, name);
      if (mounted) {
        setState(() {
          _editing = false;
          _saving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Username updated ✓'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    try {
      await fb.FirebaseAuth.instance
          .sendPasswordResetEmail(email: _user.email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Color _avatarColor() {
    const colors = [
      Color(0xFF075E54),
      Color(0xFF128C7E),
      Color(0xFF0079A1),
      Color(0xFF008069),
      Color(0xFF546E7A),
      Color(0xFF455A64),
      Color(0xFF4A148C),
      Color(0xFF880E4F),
    ];
    final name = _user.username;
    return colors[name.isNotEmpty ? name.codeUnitAt(0) % colors.length : 0];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _userService.streamUser(_user.id),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          _user = snapshot.data!;
          if (!_editing) _usernameController.text = _user.username;
        }
        return _buildScaffold();
      },
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        children: [
          // Header banner with avatar
          Container(
            color: ChatAppColors.headerGreen,
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Stack(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: _avatarColor(),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                            width: 3),
                      ),
                      child: Center(
                        child: Text(
                          _user.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: ChatAppColors.accentGreen,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _user.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _user.email,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Account Info
          _SectionCard(
            children: [
              _InfoTile(
                icon: Icons.email_outlined,
                label: 'Email',
                value: _user.email,
              ),
              _InfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'Member since',
                value:
                    '${_user.createdAt.day}/${_user.createdAt.month}/${_user.createdAt.year}',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Username
          _SectionCard(
            children: [
              if (!_editing)
                ListTile(
                  leading: const Icon(Icons.person_outline,
                      color: ChatAppColors.headerGreen),
                  title: const Text('Username',
                      style: TextStyle(
                          fontSize: 13, color: ChatAppColors.subtitleGrey)),
                  subtitle: Text(
                    _user.username,
                    style: const TextStyle(
                        fontSize: 16, color: Color(0xFF111B21)),
                  ),
                  trailing: TextButton(
                    onPressed: () => setState(() => _editing = true),
                    child: const Text('Edit',
                        style:
                            TextStyle(color: ChatAppColors.headerGreenLight)),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _usernameController,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: 'Username',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: ChatAppColors.headerGreenLight,
                                  width: 1.5),
                            ),
                          ),
                          onSubmitted: (_) => _saveUsername(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : TextButton(
                              onPressed: _saveUsername,
                              child: const Text('Save',
                                  style: TextStyle(
                                      color: ChatAppColors.accentGreen,
                                      fontWeight: FontWeight.w600)),
                            ),
                      TextButton(
                        onPressed: () {
                          _usernameController.text =
                              _user.username;
                          setState(() => _editing = false);
                        },
                        child: Text('Cancel',
                            style:
                                TextStyle(color: Colors.grey.shade600)),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Security
          _SectionCard(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline,
                    color: ChatAppColors.headerGreen),
                title: const Text('Change Password'),
                subtitle: const Text('Sends a reset link to your email',
                    style: TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.chevron_right,
                    color: ChatAppColors.subtitleGrey),
                onTap: _sendPasswordReset,
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined,
                    color: ChatAppColors.headerGreen),
                title: const Text('Notifications'),
                subtitle:
                    const Text('Manage notification preferences',
                        style: TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.chevron_right,
                    color: ChatAppColors.subtitleGrey),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notification settings coming soon'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<Widget> children;

  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: ChatAppColors.headerGreen),
      title: Text(label,
          style: const TextStyle(
              fontSize: 13, color: ChatAppColors.subtitleGrey)),
      subtitle: Text(value,
          style: const TextStyle(fontSize: 15, color: Color(0xFF111B21))),
    );
  }
}
