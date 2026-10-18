import 'package:bluty/core/di/injection.dart';
import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/widgets/info_banner.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/features/home/presentation/member_role_label.dart';
import 'package:bluty/features/home/presentation/profile_cubit.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "My contracts": every contract the person belongs to (suspended ones
/// included, marked), to choose which one Inicio shows.
class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProfileCubit>()..watch(),
    child: const _ContractsView(),
  );
}

class _ContractsView extends StatelessWidget {
  const _ContractsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: l10n.back,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.myContracts, style: text.titleLarge),
                        Text(l10n.myContractsSubtitle, style: text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (state case ProfileLoaded(:final profile)) ...[
                for (final membership in profile.memberships) ...[
                  _ContractOption(
                    membership: membership,
                    active: membership == profile.activeMembership,
                    onTap: () async {
                      final kept = await context.read<ProfileCubit>().choose(
                        membership.id,
                      );
                      if (!context.mounted) return;
                      if (kept) {
                        context.pop();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.contractChangeError)),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ] else
                const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 10),
              InfoBanner(
                tone: BannerTone.info,
                message: l10n.contractsBluetoothHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContractOption extends StatelessWidget {
  const _ContractOption({
    required this.membership,
    required this.active,
    required this.onTap,
  });

  final Membership membership;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);
    final text = Theme.of(context).textTheme;
    final role = memberRoleLabel(l10n, membership.role);
    final (boxColor, iconColor) = membership.suspended
        ? (c.warningSoft, c.warning)
        : active
        ? (c.primarySoft, c.primaryText)
        : (c.surfaceAlt, c.inkSoft);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: active
            ? BorderSide(color: c.primary, width: 2)
            : BorderSide(color: c.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.apartment_rounded,
                  size: 22,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(membership.contractName, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(membership.unitLabel, style: text.bodySmall),
                        if (membership.suspended)
                          StatusChip(
                            label: l10n.suspended,
                            tone: ChipTone.warning,
                          )
                        else if (role.isNotEmpty)
                          StatusChip(
                            label: role,
                            tone: membership.role == MemberRole.primary
                                ? ChipTone.primary
                                : ChipTone.neutral,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? c.primary : null,
                  border: active ? null : Border.all(color: c.line, width: 2),
                ),
                child: active
                    ? Icon(Icons.check_rounded, size: 16, color: c.onPrimary)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
