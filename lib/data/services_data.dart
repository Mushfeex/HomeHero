import 'package:flutter/material.dart';
import '../models/service.dart';

final List<Service> servicesList = [
  Service(
    id: '1',
    name: 'Plumbing',
    description: 'Fix leaks, pipes, taps, and bathroom fittings.',
    category: 'Plumbing',
    price: 250.0,
    icon: Icons.plumbing,
    createdAt: DateTime.now(),
  ),
  Service(
    id: '2',
    name: 'Electrical',
    description: 'Wiring, switches, fans, lights, and repairs.',
    category: 'Electrical',
    price: 300.0,
    icon: Icons.electrical_services,
    createdAt: DateTime.now(),
  ),
  Service(
    id: '3',
    name: 'House Cleaning',
    description: 'Home, kitchen, bathroom, and deep cleaning.',
    category: 'Cleaning',
    price: 150.0,
    icon: Icons.cleaning_services,
    createdAt: DateTime.now(),
  ),
  Service(
    id: '4',
    name: 'Carpentry',
    description: 'Furniture repair, doors, shelves, and fittings.',
    category: 'Carpentry',
    price: 400.0,
    icon: Icons.carpenter,
    createdAt: DateTime.now(),
  ),
];
