import 'srs_card.dart';
import 'srs_overview.dart';
import 'srs_review.dart';
import 'srs_target.dart';

abstract interface class SrsRepository {
  Future<void> addWord(String wordId);
  Future<void> addCharacter(String characterId);
  Stream<SrsCard?> watchCard(SrsTarget target);
  Future<SrsOverview> getOverview();
  Future<SrsCard> review(SrsReview review);
}
