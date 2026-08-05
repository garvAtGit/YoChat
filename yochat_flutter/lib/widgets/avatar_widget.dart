import 'package:flutter/material.dart';
import 'deterministic_avatar.dart';

class AvatarWidget extends StatelessWidget {
  final String? name;
  final String handle;
  final double size;
  final bool isOnline;
  final String? photoUrl;

  const AvatarWidget({
    super.key,
    this.name,
    required this.handle,
    this.size = 48,
    this.isOnline = false,
    this.photoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return DeterministicAvatar(
      name: name,
      handle: handle,
      size: size,
      isOnline: isOnline,
      photoUrl: photoUrl,
    );
  }
}
