import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/safety/repository/safety_repo.dart';
import 'package:zeina/routes/routes.dart';

/// The "..." menu with Report and Block, on a review, a store and a store chat.
class SafetyMenu extends ConsumerWidget {
  const SafetyMenu({
    super.key,
    required this.target,
    required this.id,
    this.isBlocked = false,
    this.onChanged,
  });

  final SafetyTarget target;
  final int id;
  final bool isBlocked;

  /// Called after a report, block or unblock went through.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final isReview = target == SafetyTarget.review;

    void guarded(void Function() action) {
      if (!ref.read(authCtrlProvider)) {
        RouteNames.login.pushNamed(context);
        return;
      }
      action();
    }

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (value) => guarded(() => switch (value) {
            'report' => _report(context, ref),
            'unblock' => _unblock(ref),
            _ => _block(context, ref),
          }),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          child: _MenuRow(Icons.flag_outlined, isReview ? tr.report_review : tr.report_store),
        ),
        if (isBlocked)
          PopupMenuItem(value: 'unblock', child: _MenuRow(Icons.lock_open_rounded, tr.unblock))
        else
          PopupMenuItem(
            value: 'block',
            child: _MenuRow(Icons.block_rounded, isReview ? tr.block_user : tr.block_store),
          ),
      ],
    );
  }

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _ReportDialog(isReview: target == SafetyTarget.review),
    );
    if (result == null) return;
    final res = await ref.read(safetyRepoProvider).report(target, id, result.$1, result.$2);
    res.fold((l) => Toaster.showError(l), (r) {
      Toaster.showSuccess(r.data.message);
      onChanged?.call();
    });
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final tr = context.tr;
    final isReview = target == SafetyTarget.review;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isReview ? tr.block_user : tr.block_store),
        content: Text(isReview ? tr.block_user_body : tr.block_store_body),
        actions: [
          TextButton(onPressed: () => ctx.pop(false), child: Text(tr.cancel)),
          TextButton(
            onPressed: () => ctx.pop(true),
            style: TextButton.styleFrom(foregroundColor: ctx.colors.error),
            child: Text(tr.block),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await ref.read(safetyRepoProvider).block(target, id);
    res.fold((l) => Toaster.showError(l), (r) {
      Toaster.showSuccess(r.data.message);
      onChanged?.call();
    });
  }

  Future<void> _unblock(WidgetRef ref) async {
    final res = await ref.read(safetyRepoProvider).unblockSeller(id);
    res.fold((l) => Toaster.showError(l), (r) {
      Toaster.showSuccess(r.data.message);
      onChanged?.call();
    });
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 20), const SizedBox(width: 10), Text(label)],
      );
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.isReview});

  final bool isReview;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _details = TextEditingController();
  String _reason = 'offensive';

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    // Keys match ContentReport::REASONS on the server.
    final reasons = {
      'offensive': tr.reason_offensive,
      'harassment': tr.reason_harassment,
      'spam': tr.reason_spam,
      'fraud': tr.reason_fraud,
      'other': tr.reason_other,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(widget.isReview ? tr.report_review : tr.report_store),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final MapEntry(:key, :value) in reasons.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              onTap: () => setState(() => _reason = key),
              leading: Icon(
                _reason == key ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: _reason == key ? context.colors.primary : null,
              ),
              title: Text(value, style: context.textTheme.bodyLarge),
            ),
          const SizedBox(height: 10),
          TextField(
            controller: _details,
            maxLength: 500,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(hintText: tr.report_details_hint),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => context.pop(), child: Text(tr.cancel)),
        FilledButton(
          onPressed: () => context.pop((_reason, _details.text.trim())),
          child: Text(tr.send_report),
        ),
      ],
    );
  }
}
