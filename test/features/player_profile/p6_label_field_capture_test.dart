import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_input_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_form_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_bio_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Base Label Text Field capture (row 44b, D-417).
// Rows: display name, username (Available), bio, address, postal code,
// first name, document number (error).
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 1180);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      TextEditingController c(String text) => TextEditingController(text: text);
      final rows = <Widget>[
        ProfileDisplayNameField(
          controller: c('Ardeshir Rashidi'),
          label: 'Display name',
          hint: 'Your name',
          help: 'Shown on your profile and leaderboards',
          readOnly: false,
          limit: 80,
        ),
        const ProfileUsernameField(
          label: 'Username',
          value: 'ardeshir_r',
          help: '3–20 characters: letters, numbers and _',
          status: 'Available',
        ),
        ProfileBioField(
          elementId: 'capture.bio',
          controller: c(''),
          label: 'Bio',
          optionalLabel: '(Optional)',
          hint: 'A few words about how you play…',
          counter: '0 / 120',
          limit: 120,
        ),
        AddressInputField(
          kind: AddressInputKind.address,
          label: 'Address',
          requiredLabel: '(Required)',
          hint: 'Street, building',
          controller: c('Tehran, Vanak, Mollasadra St., No. 24'),
        ),
        AddressInputField(
          kind: AddressInputKind.postalCode,
          label: 'Postal code',
          requiredLabel: '(Required)',
          hint: '10 digits',
          controller: c(''),
        ),
        IdentityFormField(
          kind: IdentityFormFieldKind.firstName,
          controller: c('Ardeshir'),
          label: 'First name',
          requiredLabel: '(Required)',
          limit: 40,
        ),
        IdentityFormField(
          kind: IdentityFormFieldKind.documentNumber,
          controller: c('12345'),
          label: 'National ID',
          requiredLabel: '(Required)',
          limit: 10,
          error: 'Enter 10 digits',
        ),
      ];
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            locale: Locale(locale),
            supportedLocales: const [Locale('en'), Locale('fa')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Scaffold(
              body: UiIdentityScope(
                routeName: 'capture',
                child: RepaintBoundary(
                  key: const ValueKey('capture'),
                  child: ColoredBox(
                    color: roles.color('Surface/Base'),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 24,
                        children: rows,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-label-field-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
