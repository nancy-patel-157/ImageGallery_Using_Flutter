import 'package:flutter/material.dart';

void main() {
  runApp(const ImageGalleryApp());
}

class ImageGalleryApp extends StatelessWidget {
  const ImageGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Gallery App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const GalleryHomeScreen(),
    );
  }
}

// --- Home Screen ---
class GalleryHomeScreen extends StatefulWidget {
  const GalleryHomeScreen({super.key});

  @override
  State<GalleryHomeScreen> createState() => _GalleryHomeScreenState();
}

class _GalleryHomeScreenState extends State<GalleryHomeScreen> {
  List<Map<String, dynamic>> imageData = [
    {'url': 'assets/images/fur.jpg', 'caption': 'Fur Texture', 'isFavorite': false},
     {'url': 'assets/images/wall2.png', 'caption': 'Wall Art', 'isFavorite': false},
    {'url': 'assets/images/mountain.jpg', 'caption': 'Mountain', 'isFavorite': false},
    {'url': 'assets/images/yoga.jpeg', 'caption': 'YOGA', 'isFavorite': false},
    {'url': 'assets/images/tech.webp', 'caption': 'Technology', 'isFavorite': false},
    {'url': 'assets/images/bird.webp', 'caption': 'Bird', 'isFavorite': false},
    {'url': 'assets/images/fur.jpg', 'caption': 'Fur Texture', 'isFavorite': false},
     {'url': 'assets/images/wall2.png', 'caption': 'Wall Art', 'isFavorite': false},
    {'url': 'assets/images/mountain.jpg', 'caption': 'Mountain', 'isFavorite': false},
    {'url': 'assets/images/yoga.jpeg', 'caption': 'YOGA', 'isFavorite': false},
    {'url': 'assets/images/tech.webp', 'caption': 'Technology', 'isFavorite': false},
    {'url': 'assets/images/bird.webp', 'caption': 'Bird', 'isFavorite': false},
    
    
  ];

  final TextEditingController _searchController = TextEditingController();
  String _filterQuery = '';
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _filterQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredImages {
    return imageData.where((image) {
      final matchesQuery = _filterQuery.isEmpty ||
          image['caption'].toLowerCase().contains(_filterQuery.toLowerCase());
      final matchesFavorite = !_favoritesOnly || image['isFavorite'] as bool;
      return matchesQuery && matchesFavorite;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Gallery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
          Switch(
            value: _favoritesOnly,
            onChanged: (value) => setState(() => _favoritesOnly = value),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by caption...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: filteredImages.length,
              itemBuilder: (context, index) {
                final image = filteredImages[index];
                final originalIndex = imageData.indexOf(image);

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FullScreenImage(
                          imageData: imageData,
                          initialIndex: originalIndex,
                        ),
                      ),
                    ).then((_) => setState(() {}));
                  },
                  child: Stack(
                    children: [
                      Hero(
                        tag: image['url'],
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            image['url'],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ),

                      if (image['isFavorite'])
                        const Positioned(
                          top: 8,
                          right: 8,
                          child: Icon(Icons.favorite, color: Colors.red),
                        ),

                      Positioned(
                        bottom: 4,
                        left: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          color: Colors.black54,
                          child: Text(
                            image['caption'],
                            style: const TextStyle(color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Full Screen ---
class FullScreenImage extends StatefulWidget {
  final List<Map<String, dynamic>> imageData;
  final int initialIndex;

  const FullScreenImage({
    super.key,
    required this.imageData,
    required this.initialIndex,
  });

  @override
  State<FullScreenImage> createState() => _FullScreenImageState();
}

class _FullScreenImageState extends State<FullScreenImage> {
  late PageController _pageController;
  int currentIndex = 0;
  double rotation = 0;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
  }

  void toggleFavorite() {
    setState(() {
      widget.imageData[currentIndex]['isFavorite'] =
          !(widget.imageData[currentIndex]['isFavorite']);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentImage = widget.imageData[currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(currentImage['caption']),
        actions: [
          IconButton(
            icon: Icon(
              currentImage['isFavorite']
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: toggleFavorite,
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imageData.length,
            onPageChanged: (index) {
              setState(() => currentIndex = index);
            },
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Center(
                  child: Hero(
                    tag: widget.imageData[index]['url'],
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Image.asset(
                          widget.imageData[index]['url'],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Caption
          Positioned(
            bottom: 80,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              color: Colors.black54,
              child: Text(
                currentImage['caption'],
                style: const TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Rotate Controls
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.rotate_left,
                      color: Colors.white, size: 30),
                  onPressed: () => setState(() => rotation -= 1.57),
                ),
                const SizedBox(width: 20),
                const Text("Zoom & Rotate",
                    style: TextStyle(color: Colors.white)),
                const SizedBox(width: 20),
                IconButton(
                  icon: const Icon(Icons.rotate_right,
                      color: Colors.white, size: 30),
                  onPressed: () => setState(() => rotation += 1.57),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}