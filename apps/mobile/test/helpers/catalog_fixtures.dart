import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

CatalogCard card({
  String id = 'a1',
  String name = 'Jabones Sofía',
  String businessName = 'Tienda Natural',
  bool takesOrders = true,
  bool isFavorite = false,
  String? description = 'Jabones artesanales',
  String? avatarVersion,
}) => CatalogCard(
  id: id,
  name: name,
  businessName: businessName,
  takesOrders: takesOrders,
  isFavorite: isFavorite,
  description: description,
  avatarVersion: avatarVersion,
);

CatalogAgent catalogAgent({
  String id = 'a1',
  String name = 'Jabones Sofía',
  bool isFavorite = false,
  bool takesOrders = true,
  List<String> questions = const ['¿Hacen envíos?'],
}) => CatalogAgent(
  id: id,
  name: name,
  businessName: 'Tienda Natural',
  takesOrders: takesOrders,
  isFavorite: isFavorite,
  welcomeMessage: '¡Hola! Soy $name. ¿En qué te puedo ayudar?',
  suggestedQuestions: questions,
  description: 'Jabones artesanales',
);

FavoriteItem favorite({
  String id = 'a1',
  String name = 'Jabones Sofía',
  bool available = true,
}) => FavoriteItem(
  id: id,
  name: name,
  businessName: 'Tienda Natural',
  available: available,
  takesOrders: available,
  description: available ? 'Jabones artesanales' : null,
);

void registerCatalogFallbacks() {
  registerFallbackValue(const CatalogQuery());
}
