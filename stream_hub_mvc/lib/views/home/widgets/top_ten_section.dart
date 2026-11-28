import 'package:flutter/material.dart';
import '../../../models/media_item_model.dart';
import 'hover_media_card.dart';

class TopTenSection extends StatelessWidget {
  final List<MediaItemModel> items;
  const TopTenSection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          child: Text(
            'Top 10 Películas y Series del Momento',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 32),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return HoverMediaCard(
                item: items[index],
                rankNumber: index + 1,
              );
            },
          ),
        ),
      ],
    );
  }
}