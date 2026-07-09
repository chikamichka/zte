import 'package:flutter/material.dart';

/// A service the PDV can access after logging in.
/// For now only "zte" is wired up — others are shown as "coming soon"
/// placeholders so the list reads correctly once new services exist.
class AppService {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final bool available;

  const AppService({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.available = true,
  });
}

const List<AppService> kAvailableServices = [
  AppService(
    id: 'zte',
    name: 'Service ZTE',
    description: 'IMEI, bonus et points de vente ZTE',
    icon: Icons.phone_android_rounded,
    available: true,
  ),
  AppService(
    id: 'store',
    name: 'Store',
    description: 'Boutique en ligne ZTE',
    icon: Icons.storefront_rounded,
    available: false,
  ),
];