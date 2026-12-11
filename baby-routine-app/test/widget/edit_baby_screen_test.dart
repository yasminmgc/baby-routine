import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:baby_routine_app/features/babies/presentation/edit_baby_screen.dart';
import 'package:baby_routine_app/features/babies/models/baby.dart';
import 'package:baby_routine_app/features/babies/repositories/baby_repository.dart';
import 'package:baby_routine_app/features/babies/controllers/baby_controller.dart';
import 'package:baby_routine_app/shared/providers/selected_baby_provider.dart';

class _FakeRepo implements BabyRepository {
  @override
  Future<Baby> create({
    required String name,
    required DateTime birthDate,
    String? gender,
    double? initialWeightKg,
    double? initialHeightCm,
    String? allergies,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<Baby>> list() async => [];

  @override
  Future<Baby> getById(String id) async => throw UnimplementedError();

  @override
  Future<Baby> update(String id,
      {String? name,
      DateTime? birthDate,
      String? gender,
      double? initialWeightKg,
      double? initialHeightCm,
      String? allergies}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> delete(String id) async => throw UnimplementedError();

  @override
  Future<void> addCaregiver(String babyId, String email) async =>
      throw UnimplementedError();

  @override
  Future<void> removeCaregiver(String babyId, String userId) async =>
      throw UnimplementedError();

  @override
  Future<List<Caregiver>> listCaregivers(String babyId) async =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  Widget wrapWithProviders(Widget child, {Baby? selectedBaby}) {
    return ProviderScope(
      overrides: [
        babyRepositoryProvider.overrideWithValue(_FakeRepo()),
        if (selectedBaby != null)
          selectedBabyProvider.overrideWith((ref) => selectedBaby),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  final testBaby = Baby(
    id: 'baby-1',
    name: 'Lucas',
    birthDate: DateTime.parse('2025-01-15'),
    gender: 'male',
    initialWeightKg: 3.5,
    initialHeightCm: 50.0,
    allergies: 'lactose',
    currentUserRole: 'owner',
  );

  group('EditBabyScreen', () {
    testWidgets('renders pre-filled form fields', (tester) async {
      await tester.pumpWidget(
          wrapWithProviders(const EditBabyScreen(), selectedBaby: testBaby));
      await tester.pumpAndSettle();

      // Check form field labels are present
      expect(find.text('Nome'), findsOneWidget);
      expect(find.text('Alergias'), findsOneWidget);
      expect(find.text('Peso (kg)'), findsOneWidget);
      expect(find.text('Altura (cm)'), findsOneWidget);

      // Buttons
      expect(find.text('Salvar alterações'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('shows delete button for owner role', (tester) async {
      await tester.pumpWidget(
          wrapWithProviders(const EditBabyScreen(), selectedBaby: testBaby));
      await tester.pumpAndSettle();

      expect(find.text('Excluir bebê'), findsOneWidget);
    });

    testWidgets('hides delete button for caregiver role', (tester) async {
      final caregiverBaby = testBaby.copyWith(currentUserRole: 'caregiver');

      await tester.pumpWidget(wrapWithProviders(const EditBabyScreen(),
          selectedBaby: caregiverBaby));
      await tester.pumpAndSettle();

      expect(find.text('Excluir bebê'), findsNothing);
    });

    testWidgets('shows app bar title in pt-BR', (tester) async {
      await tester.pumpWidget(
          wrapWithProviders(const EditBabyScreen(), selectedBaby: testBaby));
      await tester.pumpAndSettle();

      expect(find.text('Editar bebê'), findsOneWidget);
    });

    testWidgets('shows delete confirmation dialog', (tester) async {
      await tester.pumpWidget(
          wrapWithProviders(const EditBabyScreen(), selectedBaby: testBaby));
      await tester.pumpAndSettle();

      // Tap delete button
      await tester.tap(find.text('Excluir bebê'));
      await tester.pumpAndSettle();

      // Dialog appears
      expect(find.text('Excluir bebê'), findsWidgets);
      expect(find.text('Cancelar'), findsWidgets);
      expect(
        find.text(
            'Tem certeza que deseja excluir este bebê? Esta ação não pode ser desfeita.'),
        findsOneWidget,
      );
    });
  });
}
