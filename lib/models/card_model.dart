class CardModel {
  final int id;
  final String imagePath;
  bool isFaceUp;
  bool isMatched;

  CardModel({
    required this.id,
    required this.imagePath,
    this.isFaceUp = false,
    this.isMatched = false,
  });

  CardModel copy() {
    return CardModel(
      id: id,
      imagePath: imagePath,
      isFaceUp: isFaceUp,
      isMatched: isMatched,
    );
  }
}