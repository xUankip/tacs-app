class Place {
  final int id;
  final String name;
  final String imageUrl;
  final double rating;
  final String description;

  Place({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.description,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    // For Strapi v4, data is at the root level, not in attributes
    final id = json['id'] ?? 0;
    final name = json['name'] as String? ?? 'Unknown Place';
    final rating = (json['rating'] as num?)?.toDouble() ?? 0.0;
    
    // Handle description (could be rich text format)
    String description = 'No description available';
    if (json['description'] != null) {
      if (json['description'] is String) {
        description = json['description'];
      } else if (json['description'] is List) {
        // Rich text format - extract text from the first paragraph
        final descList = json['description'] as List;
        if (descList.isNotEmpty && descList[0]['children'] != null) {
          final children = descList[0]['children'] as List;
          if (children.isNotEmpty && children[0]['text'] != null) {
            description = children[0]['text'];
          }
        }
      }
    }
    
    // Handle image array format from Strapi
    String imageUrl = '';
    if (json['image'] != null && json['image'] is List) {
      final imageList = json['image'] as List;
      if (imageList.isNotEmpty) {
        final firstImage = imageList[0];
        imageUrl = firstImage['url'] ?? '';
      }
    }
    
    // Add base URL if needed (Strapi often returns relative URLs)
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = 'http://10.24.47.5:1337$imageUrl';
    }
    
    return Place(
      id: id,
      name: name,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : 'https://sakos.vn/wp-content/uploads/2023/04/song-hoai-5f928a50141ac-1.jpeg',
      rating: rating,
      description: description,
    );
  }
}
