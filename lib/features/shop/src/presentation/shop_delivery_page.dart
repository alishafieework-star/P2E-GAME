import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/address.dart';
import '../../../../shared/widgets/settings_address_card.dart';
import '../../../../shared/widgets/settings_back_bar.dart';
import '../../../../shared/widgets/settings_page_heading.dart';
import '../../../../shared/widgets/settings_source_artwork.dart';
import '../domain/shop_physical.dart';
import 'widgets/shop_delivery_recipient.dart';

class ShopDeliveryPage extends StatelessWidget {
  const ShopDeliveryPage({
    super.key,
    required this.book,
    required this.recipient,
    required this.phone,
    required this.selectedId,
    required this.busy,
    required this.onSelect,
    required this.onContinue,
    required this.onRetry,
    this.error,
    this.onAdd,
  });
  final ShopDeliveryBook? book;
  final String recipient, phone;
  final String? selectedId, error;
  final bool busy;
  final ValueChanged<String> onSelect;
  final VoidCallback? onContinue, onAdd;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context),
        roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    Text label(String text) => Text(
      text,
      style: SettingsProfileInstanceText.mapCalloutTitle(persian: persian)
          .copyWith(color: roles.onSurfaceEmphasis),
    );
    return PageScaffold(
      elementId: 'shop.delivery.page',
      layout: PageScaffoldLayout.viewport,
      appBar: ProfileBackBar(
        elementId: 'shop.delivery.app-bar',
        sourceNode: '23168:218192',
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        onBack: busy
            ? null
            : () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/shop');
                }
              },
        onNotifications: null,
        hasUnread: book?.hasUnread ?? false,
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: SizeClass.of(context) == SizeClass.compact
                  ? double.infinity
                  : AdaptiveTokens.contentMaxWidth,
            ),
            child: Column(
              children: [
                const SizedBox(
                  height: SettingsProfileInstanceMetrics.sectionPadding,
                  child: OverflowBox(
                    minHeight: 0,
                    maxHeight: double.infinity,
                    alignment: AlignmentDirectional.topCenter,
                    child: SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        alignment: AlignmentDirectional.topCenter,
                        child: AccountSourceArtwork(
                          SettingsAccountArtwork.deliverySteps,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfilePageHeading(
                          elementId: 'shop.delivery.heading',
                          kind: ProfilePageHeadingKind.delivery,
                          title: s.shopDeliveryTitle,
                          subtitle: s.shopDeliverySubtitle,
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.all(
                            SettingsProfileInstanceMetrics.sectionPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: SettingsProfileInstanceMetrics.bioGap,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: SettingsProfileInstanceMetrics
                                    .volumeThumbRadius,
                                children: [
                                  label(s.shopDeliveryWho),
                                  ShopDeliveryRecipient(
                                    self: true,
                                    title: s.shopDeliveryMe,
                                    detail: '$recipient · $phone',
                                    verifiedLabel: s.shopPhysicalVerified,
                                    onPressed: busy ? null : () {},
                                  ),
                                  ShopDeliveryRecipient(
                                    self: false,
                                    title: s.shopDeliveryOther,
                                    detail: s.shopDeliveryOtherNote,
                                    verifiedLabel: s.shopPhysicalVerified,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: SettingsProfileInstanceMetrics
                                    .volumeThumbRadius,
                                children: [
                                  label(s.shopDeliveryTo),
                                  if (book == null && error == null)
                                    const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  if (book != null && book!.addresses.isEmpty)
                                    Text(
                                      s.accountAddressEmpty,
                                      style:
                                          SettingsProfileInstanceText.mapBody(
                                            persian: persian,
                                          ).copyWith(
                                            color: roles.onSurfaceBase,
                                          ),
                                    ),
                                  if (book != null)
                                    for (final row in book!.addresses)
                                      AddressSavedCard(
                                        elementId:
                                            'shop.delivery.address-${row.id}',
                                        usage: row.id == selectedId
                                            ? AddressCardUsage.selected
                                            : AddressCardUsage.unselected,
                                        title: switch (row.kind) {
                                          'home' => s.accountAddressHome,
                                          'work' => s.accountAddressWork,
                                          _ => s.accountAddressOther,
                                        },
                                        address: row.address,
                                        detail: s.accountAddressDetailsLine(
                                          row.plaque,
                                          row.unit,
                                          formatIranianPostalCode(
                                            row.postalCode,
                                            languageCode:
                                                Localizations.localeOf(context)
                                                    .languageCode,
                                          ),
                                        ),
                                        editLabel: s.accountAddressEdit,
                                        defaultLabel: row.isDefault
                                            ? s.accountAddressDefault
                                            : null,
                                        icon: switch (row.kind) {
                                          'home' =>
                                            SettingsAccountArtwork.addressHome,
                                          'work' =>
                                            SettingsAccountArtwork.addressWork,
                                          _ =>
                                            SettingsAccountArtwork
                                                .addressLocation,
                                        },
                                        onSelect: busy
                                            ? null
                                            : () => onSelect(row.id),
                                      ),
                                  AppButton(
                                    elementId: 'shop.delivery.add',
                                    label: s.accountAddressAdd,
                                    onPressed: busy ? null : onAdd,
                                    family: AppButtonFamily.fill,
                                    type: AppButtonType.tonal,
                                    backgroundColor: roles.surfaceContainerHigh,
                                    icon: const AccountSourceArtwork(
                                      SettingsAccountArtwork.deliveryAdd,
                                    ),
                                    iconMode: ButtonIconMode.fill,
                                  ),
                                ],
                              ),
                              if (error != null) ...[
                                Text(
                                  error!,
                                  style: SettingsProfileInstanceText.mapBody(
                                    persian: persian,
                                  ).copyWith(color: roles.onSurfaceBase),
                                ),
                                AppButton(
                                  elementId: 'shop.delivery.retry',
                                  label: s.accountDetailRetry,
                                  onPressed: busy ? null : onRetry,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(
                    SettingsProfileInstanceMetrics.sectionPadding,
                  ),
                  child: AppButton(
                    elementId: 'shop.delivery.continue',
                    label: s.shopPhysicalContinue,
                    onPressed: busy ? null : onContinue,
                    family: AppButtonFamily.fill,
                    backgroundColor: SettingsAccountInstanceColors.primary,
                    foregroundColor: SettingsAccountInstanceColors.onPrimary,
                    loading: busy,
                    loadingSemanticsLabel: s.shopLoading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
