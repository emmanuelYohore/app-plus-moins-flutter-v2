import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_state.dart';
import '../models/product.dart';
import '../services/local_product_source.dart';
import '../services/preferences_service.dart';
import '../services/product_source.dart';

// Provider pour la source de données (Local ou API)
final productSourceProvider = Provider<ProductSource>((ref) {
  return LocalProductSource(); // On utilise LOCAL par défaut
  // Pour tester avec l'API, décommenter :
  // return ApiProductSource();
});

// Provider pour le service de préférences
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});

// Provider pour le meilleur score
final bestScoreProvider = StateNotifierProvider<BestScoreNotifier, int>((ref) {
  final preferencesService = ref.read(preferencesServiceProvider);
  return BestScoreNotifier(preferencesService);
});

final gameProvider =
    StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier(
    ref.read(productSourceProvider),
    ref.read(bestScoreProvider.notifier),
  );
});

class BestScoreNotifier extends StateNotifier<int> {
  BestScoreNotifier(this._preferencesService) : super(0) {
    _init();
  }

  final PreferencesService _preferencesService;

  Future<void> _init() async {
    await _preferencesService.init();
    state = _preferencesService.getBestScore();
  }

  Future<bool> updateIfNeeded(int currentScore) async {
    final isNewRecord =
        await _preferencesService.updateBestScoreIfNeeded(currentScore);
    if (isNewRecord) {
      state = currentScore;
    }
    return isNewRecord;
  }
}

class GameNotifier extends StateNotifier<GameState> {
  GameNotifier(
    this._productSource,
    this._bestScoreNotifier,
  ) : super(const GameState.loading()) {
    startGame();
  }

  final ProductSource _productSource;
  final BestScoreNotifier _bestScoreNotifier;

  Future<void> startGame() async {
    state = const GameState.loading();

    try {
      final products = await _productSource.loadProducts();

      if (products.length < 2) {
        throw Exception("Pas assez de produits.");
      }

      products.shuffle(Random());

      final current = products.removeAt(0);
      final next = products.removeAt(0);

      state = GameState.playing(
        current: current,
        next: next,
        remaining: products,
        score: 0,
      );
    } catch (e) {
      state = GameState.error(e.toString());
    }
  }

  void guessHigher() => _checkAnswer(true);
  void guessLower() => _checkAnswer(false);

  void _checkAnswer(bool higher) {
    state.when(
      loading: () {},
      error: (_) {},
      gameOver: (score, isNewRecord) {},

      playing: (current, next, remaining, score) {
        final isCorrect = higher
            ? next.price >= current.price
            : next.price <= current.price;

        state = GameState.reveal(
          current: current,
          next: next,
          remaining: remaining,
          score: score,
          isCorrect: isCorrect,
        );

        Future.delayed(const Duration(seconds: 2), () {
          if (!isCorrect) {
            _handleGameOver(score);
            return;
          }

          if (remaining.isEmpty) {
            _handleGameOver(score + 1);
            return;
          }

          final newRemaining = List<Product>.from(remaining);

          final newCurrent = next;
          final newNext = newRemaining.removeAt(0);

          state = GameState.playing(
            current: newCurrent,
            next: newNext,
            remaining: newRemaining,
            score: score + 1,
          );
        });
      },
      reveal: (current, next, remaining, score, isCorrect) {},
    );
  }

  Future<void> _handleGameOver(int score) async {
    final isNewRecord = await _bestScoreNotifier.updateIfNeeded(score);

    state = GameState.gameOver(
      score: score,
      isNewRecord: isNewRecord,
    );
  }

  Future<void> restart() async {
    await startGame();
  }
}