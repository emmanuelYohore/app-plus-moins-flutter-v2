# app-plus-moins-flutter-local

# Mini-jeu "Plus ou Moins" — Version Locale & Stockage


### 2. Chargement Local 

**Fichier asset** : [assets/products.json](assets/products.json)


**Déclaration dans pubspec.yaml** :
```yaml
flutter:
  assets:
    - assets/products.json
```


**Implémentation** ([local_product_source.dart](lib/services/local_product_source.dart)) :
```dart
@override
Future<List<Product>> loadProducts() async {
  final jsonString = await rootBundle.loadString('assets/products.json');
  final json = jsonDecode(jsonString);
  final List productList = json is Map ? json['products'] : json;
  
  return productList
      .map((e) => Product.fromJson(e as Map<String, dynamic>))
      .toList();
}
```

### 3. Persistance du Meilleur Score

**Service** : [lib/services/preferences_service.dart](lib/services/preferences_service.dart)

```dart
class PreferencesService {
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  int getBestScore() => _prefs.getInt('best_score') ?? 0;
  
  Future<bool> updateBestScoreIfNeeded(int currentScore) async {
    final currentBest = getBestScore();
    if (currentScore > currentBest) {
      await _prefs.setInt('best_score', currentScore);
      return true; 
    }
    return false;
  }
}
```

**Provider Riverpod** : [lib/controllers/game_provider.dart](lib/controllers/game_provider.dart)

```dart
final bestScoreProvider = StateNotifierProvider<BestScoreNotifier, int>((ref) {
  final preferencesService = ref.read(preferencesServiceProvider);
  return BestScoreNotifier(preferencesService);
});
```

#### Séparation des Responsabilités

Le meilleur score est gérés dans un provider **séparé** de `gameProvider` :
- `gameProvider` : logique du jeu (courant et états)
- `bestScoreProvider` : persistance du meilleur score


## Questions de Compréhension

### Q1 : Qu'est-ce qui change et qu'est-ce qui survit à la fermeture ?

**Ce qui NE persiste PAS** :
- Score courant du jeu
- Liste des produits affichés
- État de révélation (right/wrong)

**Ce qui PERSISTE** :
- Meilleur score (sauvegardé via `SharedPreferences`)

### Q2 : Pourquoi `SharedPreferences` ne convient pas pour la liste des produits ?

`SharedPreferences` est conçu pour des données **simples et petites** (key-value pairs) :
- Limitation : clés/valeurs, pas de structures complexes
- Sérialisation : tout passe par JSON en string
- Performance : lent pour gros volumes

**Pour la liste des produits**, on aurait plutôt :
- **SQLite** : si besoin de requêtes complexes ou gros volume

### Q3 : Le jeu fonctionne-t-il en mode avion ?

Oui toutes les données sont locales.


## Comportement Observable 

### Boucle complète du jeu
1. App lance → chargement des produits locaux
2. Affichage du premier couple (current vs next)
3. Joueur clique "Plus cher" ou "Moins cher"
4. Révélation du prix + correction
5. Passage au produit suivant ou Game Over
6. Affichage du score final + comparaison avec record


## Fichiers Modifiés / Créés

### Créés
- [lib/services/product_source.dart](lib/services/product_source.dart) — Interface commune
- [lib/services/local_product_source.dart](lib/services/local_product_source.dart) — Impl. locale
- [lib/services/api_product_source.dart](lib/services/api_product_source.dart) — Impl. API (gardée)
- [lib/services/preferences_service.dart](lib/services/preferences_service.dart) — Service persistance
- [assets/products.json](assets/products.json) — Données locales

### Modifiés
- [pubspec.yaml](pubspec.yaml) — Ajout `shared_preferences`, déclaration asset
- [lib/models/game_state.dart](lib/models/game_state.dart) — Ajout `isNewRecord` à `GameOver`
- [lib/controllers/game_provider.dart](lib/controllers/game_provider.dart) — Refactor pour utiliser `ProductSource` + `BestScoreProvider`
- [lib/widgets/game_screen.dart](lib/widgets/game_screen.dart) — Affichage record + "Nouveau Record"

## Lancer le Projet

```bash
cd plus_ou_moins

flutter pub get

flutter pub run build_runner build --delete-conflicting-outputs

flutter run
```

## comparaison

## captures d'écran :

Pour ce jeu, l’utilisation exclusive d’une API distante est trop dépendante du réseau et introduit de la latence, tandis que le stockage local garantit une disponibilité totale et des performances optimales. Cependant, l’API apporte la fraîcheur, la persistance et la synchronisation .
 
### jeu en cours :

![Start](./images/start.png)

![Score](./images/score.png)

![Persistance](./images/persistence.png)

