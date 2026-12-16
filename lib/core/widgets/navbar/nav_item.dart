import 'package:flutter/material.dart';

/// Shared navigation destination descriptor used across Mobile, Tablet, and Desktop navbars.
class NavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool showInBottomBar;

  const NavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.showInBottomBar = true,
  });
}
