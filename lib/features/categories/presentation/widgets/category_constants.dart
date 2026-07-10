import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Icon catalogue used across the Categories feature
// ─────────────────────────────────────────────────────────────────────────────

const List<Map<String, dynamic>> kCategoryIcons = [
  {'name': 'restaurant', 'label': 'Food'},
  {'name': 'directions_car', 'label': 'Transport'},
  {'name': 'shopping_bag', 'label': 'Shopping'},
  {'name': 'receipt', 'label': 'Bills'},
  {'name': 'movie', 'label': 'Entertainment'},
  {'name': 'medical_services', 'label': 'Health'},
  {'name': 'school', 'label': 'Education'},
  {'name': 'work', 'label': 'Work'},
  {'name': 'laptop', 'label': 'Tech'},
  {'name': 'card_giftcard', 'label': 'Gifts'},
  {'name': 'monetization_on', 'label': 'Salary'},
  {'name': 'home', 'label': 'Home'},
  {'name': 'fitness_center', 'label': 'Fitness'},
  {'name': 'flight', 'label': 'Travel'},
  {'name': 'pets', 'label': 'Pets'},
  {'name': 'child_care', 'label': 'Kids'},
  {'name': 'coffee', 'label': 'Coffee'},
  {'name': 'book', 'label': 'Books'},
  {'name': 'sports_soccer', 'label': 'Sports'},
  {'name': 'spa', 'label': 'Wellness'},
  {'name': 'savings', 'label': 'Savings'},
  {'name': 'trending_up', 'label': 'Invest'},
  {'name': 'more_horiz', 'label': 'Other'},
];

// ─────────────────────────────────────────────────────────────────────────────
// Colour palette for category colour picker
// ─────────────────────────────────────────────────────────────────────────────

const List<Map<String, dynamic>> kCategoryColors = [
  {'hex': '0xFF0CA678', 'label': 'Emerald'},
  {'hex': '0xFF1C7ED6', 'label': 'Blue'},
  {'hex': '0xFF7048E8', 'label': 'Violet'},
  {'hex': '0xFFE03131', 'label': 'Red'},
  {'hex': '0xFFF08C00', 'label': 'Orange'},
  {'hex': '0xFFF59F00', 'label': 'Amber'},
  {'hex': '0xFF37B24D', 'label': 'Green'},
  {'hex': '0xFF099268', 'label': 'Teal'},
  {'hex': '0xFF1098AD', 'label': 'Cyan'},
  {'hex': '0xFF1390D8', 'label': 'Sky'},
  {'hex': '0xFFD6336C', 'label': 'Pink'},
  {'hex': '0xFF495057', 'label': 'Grey'},
  {'hex': '0xFF212529', 'label': 'Dark'},
  {'hex': '0xFFA61E4D', 'label': 'Crimson'},
  {'hex': '0xFF2F9E44', 'label': 'Forest'},
  {'hex': '0xFF6741D9', 'label': 'Indigo'},
];

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

IconData categoryIconData(String name) {
  switch (name) {
    case 'restaurant':
      return Icons.restaurant;
    case 'directions_car':
      return Icons.directions_car;
    case 'shopping_bag':
      return Icons.shopping_bag;
    case 'receipt':
      return Icons.receipt;
    case 'movie':
      return Icons.movie;
    case 'medical_services':
      return Icons.medical_services;
    case 'school':
      return Icons.school;
    case 'work':
      return Icons.work;
    case 'laptop':
      return Icons.laptop;
    case 'card_giftcard':
      return Icons.card_giftcard;
    case 'monetization_on':
      return Icons.monetization_on;
    case 'home':
      return Icons.home;
    case 'fitness_center':
      return Icons.fitness_center;
    case 'flight':
      return Icons.flight;
    case 'pets':
      return Icons.pets;
    case 'child_care':
      return Icons.child_care;
    case 'coffee':
      return Icons.coffee;
    case 'book':
      return Icons.book;
    case 'sports_soccer':
      return Icons.sports_soccer;
    case 'spa':
      return Icons.spa;
    case 'savings':
      return Icons.savings;
    case 'trending_up':
      return Icons.trending_up;
    default:
      return Icons.more_horiz;
  }
}

Color categoryColor(String hex) {
  try {
    return Color(int.parse(hex));
  } catch (_) {
    return Colors.grey;
  }
}
