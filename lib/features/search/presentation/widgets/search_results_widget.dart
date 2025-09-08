import 'package:flutter/material.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../../bnb/data/models/simple_bnb.dart';
import '../../../bnb/presentation/widgets/bnb_card.dart';

class SearchResultsWidget extends StatelessWidget {
  final List<Bnb> results;
  final VoidCallback? onLoadMore;

  const SearchResultsWidget({
    super.key,
    required this.results,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No properties found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Try adjusting your search criteria',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length + (onLoadMore != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == results.length) {
          // Load more button
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: ElevatedButton(
                onPressed: onLoadMore,
                child: const Text('Load More'),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: BnbCard(
            bnb: _bnbToSimpleBnb(results[index]),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/bnb-details',
                arguments: results[index],
              );
            },
          ),
        );
      },
    );
  }

  /// Convert a Bnb to SimpleBnb for the BnbCard widget
  SimpleBnb _bnbToSimpleBnb(Bnb bnb) {
    return SimpleBnb(
      id: bnb.id ?? 0,
      name: bnb.name,
      description: bnb.description,
      location: '${bnb.city}, ${bnb.state}',
      pricePerNight: bnb.pricePerNight,
      bedrooms: bnb.bedrooms,
      bathrooms: bnb.bathrooms,
      maxGuests: bnb.maxGuests,
      availability: bnb.isActive,
      imageUrl: bnb.images.isNotEmpty ? bnb.images.first.url : null,
      createdAt: bnb.createdAt ?? DateTime.now(),
      updatedAt: bnb.updatedAt ?? DateTime.now(),
    );
  }
}