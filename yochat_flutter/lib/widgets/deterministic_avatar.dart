import 'package:flutter/material.dart';

class DeterministicAvatar extends StatefulWidget {
  final String? name;
  final String handle;
  final double size;
  final bool isOnline;
  final String? photoUrl;

  const DeterministicAvatar({
    super.key,
    this.name,
    required this.handle,
    this.size = 48,
    this.isOnline = false,
    this.photoUrl,
  });

  @override
  State<DeterministicAvatar> createState() => _DeterministicAvatarState();
}

class _DeterministicAvatarState extends State<DeterministicAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _opacityAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.initState();
  }

  int _djb2Hash(String str) {
    int hash = 5381;
    for (int i = 0; i < str.length; i++) {
      hash = ((hash << 5) + hash) + str.codeUnitAt(i);
    }
    return hash;
  }

  LinearGradient _getGradient(String seed) {
    final gradients = [
      [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)],
      [const Color(0xFF4FACFE), const Color(0xFF00F2FE)],
      [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
      [const Color(0xFFFA709A), const Color(0xFFFEE140)],
      [const Color(0xFFA18CD1), const Color(0xFFFBC2EB)],
      [const Color(0xFFFDB99B), const Color(0xFFF48FB1)],
      [const Color(0xFF84FAB0), const Color(0xFF8FD3F4)],
      [const Color(0xFFD4FC79), const Color(0xFF96E6A1)],
      [const Color(0xFFF093FB), const Color(0xFFF5576C)],
      [const Color(0xFF4481EB), const Color(0xFF04BEFE)],
      [const Color(0xFFFFD200), const Color(0xFFF7971E)],
      [const Color(0xFF30CFD0), const Color(0xFF667EEA)],
    ];
    
    final index = _djb2Hash(seed).abs() % gradients.length;
    final pair = gradients[index];
    
    return LinearGradient(
      colors: pair,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  String _getInitials(String? name, String handle) {
    final text = (name != null && name.isNotEmpty) ? name : handle;
    final parts = text.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: widget.photoUrl == null ? _getGradient(widget.handle) : null,
              image: widget.photoUrl != null 
                ? DecorationImage(image: NetworkImage(widget.photoUrl!), fit: BoxFit.cover) 
                : null,
            ),
            child: widget.photoUrl == null 
              ? Center(
                  child: Text(
                    _getInitials(widget.name, widget.handle),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.size * 0.4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          ),
          if (widget.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: FadeTransition(
                opacity: _opacityAnimation,
                child: Container(
                  width: widget.size * 0.25,
                  height: widget.size * 0.25,
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
