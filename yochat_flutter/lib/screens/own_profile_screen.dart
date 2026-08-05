import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';

class OwnProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const OwnProfileScreen({super.key, required this.userData});

  @override
  State<OwnProfileScreen> createState() => _OwnProfileScreenState();
}

class _OwnProfileScreenState extends State<OwnProfileScreen> {
  final _dataService = DataService();
  late TextEditingController _displayCtrl;
  late TextEditingController _bioCtrl;
  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _displayCtrl = TextEditingController(text: widget.userData['displayName']);
    _bioCtrl = TextEditingController(text: widget.userData['bio']);
  }

  @override
  void dispose() {
    _displayCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await _dataService.updateProfile(
        widget.userData['uid'],
        _displayCtrl.text,
        _bioCtrl.text,
      );
      if (context.mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out of YoChat?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CustomColors>()!;
    final username = widget.userData['username'] ?? 'User';
    final displayName = widget.userData['displayName']?.isNotEmpty == true ? widget.userData['displayName'] : username;

    return Scaffold(
      backgroundColor: colors.bgPrimary,
      appBar: AppBar(
        backgroundColor: colors.bgSecondary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Profile' : 'My Profile',
          style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: Icon(_isEditing ? Icons.close : Icons.close, color: colors.accentBlue, size: 22),
          onPressed: () => _isEditing ? setState(() => _isEditing = false) : null, // Handle pop if used as a separate screen
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: colors.accentBlue, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.edit, color: Colors.white, size: 16),
              ),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            TextButton(
              onPressed: _isSaving ? null : _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: colors.accentPrimary, borderRadius: BorderRadius.circular(10)),
                child: Text('Save', style: TextStyle(color: colors.bgPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  AvatarWidget(handle: username, name: displayName, size: 96),
                  if (_isEditing)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!_isEditing) ...[
              Text(displayName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: colors.textPrimary)),
              const SizedBox(height: 4),
              Text('@$username', style: TextStyle(fontSize: 14, color: colors.textSecondary)),
              const SizedBox(height: 24),
            ],
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.divider),
              ),
              child: Column(
                children: [
                  _buildProfileField('Display Name', _displayCtrl, colors, enabled: _isEditing),
                  const Divider(height: 32),
                  _buildProfileField('Bio', _bioCtrl, colors, enabled: _isEditing, maxLines: 4),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            if (!_isEditing) ...[
              Container(
                decoration: BoxDecoration(
                  color: colors.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.divider),
                ),
                child: Row(
                  children: [
                    _buildStatItem('5', 'Chats', colors),
                    _buildStatItem('128', 'Messages', colors, isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _confirmLogout,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.accentDanger, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Log Out',
                    style: TextStyle(color: colors.accentDanger, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfileField(String label, TextEditingController controller, CustomColors colors, {bool enabled = false, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary, letterSpacing: 0.8),
        ),
        const SizedBox(height: 8),
        enabled ? TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(color: colors.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: TextStyle(color: colors.textSecondary.withOpacity(0.5)),
            filled: true,
            fillColor: colors.bgInput,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
        ) : Text(
          controller.text.isEmpty ? (label == 'Bio' ? 'No bio yet' : 'Not set') : controller.text,
          style: TextStyle(color: colors.textPrimary, fontSize: 15, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildStatItem(String value, String label, CustomColors colors, {bool isLast = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: colors.divider)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: colors.accentPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
