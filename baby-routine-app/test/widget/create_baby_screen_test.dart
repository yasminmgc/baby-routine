import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:baby_routine_app/features/babies/presentation/create_baby_screen.dart';
import 'package:baby_routine_app/features/babies/repositories/baby_repository.dart';
import 'package:baby_routine_app/features/babies/controllers/baby_controller.dart';
import 'package:baby_routine_app/features/babies/models/baby.dart';

/// Minimal mock that returns sensible defaults for all methods.
class _FakeRepo implements BabyRepository {
  @override
  Future<Baby> create({
    required String name,
    required DateTime birthDate,
    String? gender,
    double? initialWeightKg,
    double? initialHeightCm,
    String? allergies,
  }) async {
    return Baby(
      id: 'new-baby',
      name: name,
      birthDate: birthDate,
      gender: gender,
      currentUserRole: 'owner',
    );
  }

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

  Widget wrapWithProviders(Widget child) {
    return ProviderScope(
      overrides: [
        babyRepositoryProvider.overrideWithValue(_FakeRepo()),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('CreateBabyScreen', () {
    testWidgets('renders all form fields', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const CreateBabyScreen()));
      await tester.pumpAndSettle();

      // Name field
      expect(find.text('Nome'), findsOneWidget);
      expect(find.text('Nome do bebê'), findsOneWidget);

      // Birth date
      expect(find.text('Data de nascimento'), findsOneWidget);

      // Gender
      expect(find.text('Sexo'), findsOneWidget);

      // Weight
      expect(find.text('Peso (kg)'), findsOneWidget);

      // Height
      expect(find.text('Altura (cm)'), findsOneWidget);

      // Allergies
      expect(find.text('Alergias'), findsOneWidget);

      // Buttons
      expect(find.text('Cadastrar'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('shows app bar title in pt-BR', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const CreateBabyScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Cadastrar bebê'), findsOneWidget);
    });

    testWidgets('shows date picker icon on birth date field', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const CreateBabyScreen()));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('shows validation error when name is empty', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const CreateBabyScreen()));
      await tester.pumpAndSettle();

      // Tap cadastrar with empty name
      await tester.tap(find.text('Cadastrar'));
      await tester.pumpAndSettle();

      expect(find.text('Este campo é obrigatório'), findsOneWidget);
    });

    testWidgets('gender dropdown shows pt-BR options', (tester) async {
      await tester.pumpWidget(wrapWithProviders(const CreateBabyScreen()));
      await tester.pumpAndSettle();

      // Tap the dropdown
      await tester.tap(find.text('Selecione o sexo'));
      await tester.pumpAndSettle();

      expect(find.text('Masculino'), findsOneWidget);
      expect(find.text('Feminino'), findsOneWidget);
    });
  });
}
