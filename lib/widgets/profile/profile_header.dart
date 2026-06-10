import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class ProfileHeader extends StatefulWidget {
  const ProfileHeader({super.key});

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  final AuthService _authService = AuthService();
  String _name = 'Guest User';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getUser();
    if (!mounted || user == null) return;
    setState(() {
      _name = user['name']?.toString() ??
          '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();
      _email = user['email']?.toString() ?? user['contact']?.toString() ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
            child: Text(
              _name.isNotEmpty ? _name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2E7D32),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (_email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(_email),
          ],
        ],
      ),
    );
  }
}
