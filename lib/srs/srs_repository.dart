import 'srs_card.dart';
import 'srs_overview.dart';
import 'srs_review.dart';

abstract interface class SrsRepository {
  Future<void> addWord(String wordId);
  Stream<SrsCard?> watchCard(String wordId);
  Future<SrsOverview> getOverview();
  Future<SrsCard> review(SrsReview review);
}
