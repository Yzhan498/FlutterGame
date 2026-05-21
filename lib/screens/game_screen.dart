import 'package:flutter/material.dart';
import '../models/card_model.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<CardModel> _cards = [];
  int _previousIndex = -1;
  bool _isProcessing = false;
  int _score = 0;
  int _pairsFound = 0;

  // List of 8 unique image names stored in assets/images/
  final List<String> _cardImages = [
    'assets/images/img1.png',
    'assets/images/img2.png',
    'assets/images/img3.png',
    'assets/images/img4.png',
    'assets/images/img5.png',
    'assets/images/img6.png',
    'assets/images/img7.png',
    'assets/images/img8.png',
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _cards.clear();
    _score = 0;
    _pairsFound = 0;
    _previousIndex = -1;
    _isProcessing = false;

    // Create pairs (16 cards total from 8 images)
    List<CardModel> ShuffledPairs = [];
    for (int i = 0; i < _cardImages.length; i++) {
      ShuffledPairs.add(CardModel(id: i, imagePath: _cardImages[i]));
      ShuffledPairs.add(CardModel(id: i, imagePath: _cardImages[i]));
    }

    // Shuffle the cards randomly
    ShuffledPairs.shuffle();
    setState(() {
      _cards = ShuffledPairs;
    });
  }

  void _onCardTap(int index) {
    // Prevent interaction if system is evaluating a match or card is already face-up
    if (_isProcessing || _cards[index].isFaceUp || _cards[index].isMatched) {
      return;
    }

    setState(() {
      _cards[index].isFaceUp = true;
    });

    if (_previousIndex == -1) {
      // This is the first card of the pair flipped
      _previousIndex = index;
    } else {
      // This is the second card flipped
      _isProcessing = true;

      if (_cards[_previousIndex].id == _cards[index].id) {
        // MATCH FOUND
        setState(() {
          _cards[_previousIndex].isMatched = true;
          _cards[index].isMatched = true;
          _score += 10;
          _pairsFound++;
          _previousIndex = -1;
          _isProcessing = false;
        });

        // Check Win Condition
        if (_pairsFound == _cardImages.length) {
          _showWinDialog();
        }
      } else {
        // NO MATCH
        setState(() {
          _score = (_score - 2 < 0) ? 0 : _score - 2; // Deduct penalty gently
        });

        // Wait 1 second so player can memorize the mismatch before flipping back
        Future.delayed(const Duration(milliseconds: 1000), () {
          setState(() {
            _cards[_previousIndex].isFaceUp = false;
            _cards[index].isFaceUp = false;
            _previousIndex = -1;
            _isProcessing = false;
          });
        });
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🎉 Congratulations! 🎉'),
          content: Text('You matched all pairs!\nYour Final Score: $_score points.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initializeGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[600],
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepOrange,
                Colors.orange,
                Colors.amber,
              ],
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'Memory Match Master',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Find all matching pairs!',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blueGrey[500],
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeGame,
            tooltip: 'Restart Game',
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Score tracking bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.blueGrey[800],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Score: $_score',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          // 4x4 Interactive Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, // 4 columns
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final card = _cards[index];
                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: card.isFaceUp || card.isMatched
                            ? Colors.white
                            : Colors.blue[400],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
                        ],
                      ),
                      child: card.isFaceUp || card.isMatched
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(card.imagePath, fit: BoxFit.cover),
                      )
                          : Center(
                        child: Image.asset(
                          'assets/images/card_back.png',
                          color: Colors.white.withValues().withRed(255),
                          width: 40,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}