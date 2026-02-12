import 'package:flutter/material.dart';

class NavItem {
  final String id;
  final String label;
  final IconData icon;
  final String route;

  const NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
  });
}

// Navigation items configuration
final List<NavItem> navItems = [
  const NavItem(
    id: 'recipes',
    label: 'Recipes',
    icon: Icons.restaurant_menu,
    route: '/',
  ),
  const NavItem(
    id: 'shopping',
    label: 'Shopping List',
    icon: Icons.shopping_cart_outlined,
    route: '/shopping',
  ),
  const NavItem(
    id: 'ingredients',
    label: 'Ingredients',
    icon: Icons.eco_outlined,
    route: '/ingredients',
  ),
  const NavItem(
    id: 'forms',
    label: 'Forms',
    icon: Icons.layers_outlined,
    route: '/forms',
  ),
  const NavItem(
    id: 'units',
    label: 'Units',
    icon: Icons.straighten_outlined,
    route: '/units',
  ),
  const NavItem(
    id: 'taxonomy',
    label: 'Categories',
    icon: Icons.account_tree_outlined,
    route: '/taxonomy',
  ),
];
