import 'package:flutter/material.dart';

class ShelfListTile extends StatelessWidget {
  const ShelfListTile({
    super.key,
    required this.leadingIcon,
    required this.name,
    required this.onTap,
  });

  final IconData leadingIcon;
  final String name;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFCBD2DA),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.black,
                child: Icon(leadingIcon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontSize: 12, color: Colors.black),
                ),
              ),
              const Icon(
                Icons.play_arrow,
                color: Colors.black,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
