import 'package:flutter/material.dart';

class Player {
  final int id;
  final String name;
  final Color color;
  int balance;

  Player({
    required this.id,
    required this.name,
    required this.color,
    this.balance = 200000,
  });

  static const List<Color> playerColors = [
    Color(0xFFE53935), // Red
    Color(0xFF1E88E5), // Blue
    Color(0xFF43A047), // Green
    Color(0xFFFF8F00), // Amber
  ];

  static const List<String> defaultNames = [
    'Người chơi 1',
    'Người chơi 2',
    'Người chơi 3',
    'Người chơi 4',
  ];

  static const List<String> playerEmojis = ['🐎', '🐉', '🦁', '🐲'];
}
