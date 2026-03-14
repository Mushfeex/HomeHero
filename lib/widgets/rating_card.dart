import 'package:flutter/material.dart';
import '../models/rating.dart';

class RatingCard extends StatelessWidget {
  final Rating rating;

  const RatingCard({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(rating.userName),
        subtitle: Text(rating.comment ?? ''),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            rating.rating.round(),
            (index) => const Icon(Icons.star, color: Colors.amber, size: 16),
          ),
        ),
      ),
    );
  }
}
