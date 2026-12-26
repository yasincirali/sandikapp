import 'dart:async';
import '../widgets/sandik_yenile.dart';
import '../widgets/sandik_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../services/crash_reporter.dart';
import '../services/analytics_service.dart';
import '../widgets/sinir_uyarisi.dart' show ortakEklenebilirMi;
import '../theme/sandik.dart';
import '../widgets/sandik_app_bar.dart';
import '../widgets/sandik_async_button.dart';
import '../widgets/sandik_error_view.dart';
import '../utils/polling.dart';
import '../utils/sandik_snack.dart';
import '../l10n/l10n.dart';

class PartnershipRequestsScreen extends ConsumerStatefulWidget {
  final String? highlightInviteId;

  const PartnershipRequestsScreen({
    super.key,
    this.highlightInviteId,
  });

  @override
  ConsumerState<PartnershipRequestsScreen> createState() =>
      _PartnershipRequestsScreenState();
}

class _PartnershipRequestsScreenState
    extends ConsumerState<PartnershipRequestsScreen> {
  // Liste `pendingInvitesProvider`'da — bu ekranın KENDİ kopyası YOK.
  // Gerekçe provider'ın başında (iki ekran ayrı liste tutunca onaylanmış
  // davet ötekinde kalıyordu).
  late final ForegroundPoller _poller =
      ForegroundPoller(interval: const Duration(seconds: 20), onTick: _load);

  @override
  void initState() {
    super.initState();
    _poller.start();
  }

  @override
  void dispose() {
    _poller.dispose();
    super.dispose();
  }

  Future<void> _load() => ref.read(pendingInvitesProvider.notifier).refresh();

  /// Bildirimden gelinen davet en üste.
  List<Map<String, dynamic>> _sirali(List<Map<String, dynamic>> invites) {
    final sorted = [...invites];
    sorted.sort((a, b) {
      final aHighlighted = a['id'] == widget.highlightInviteId;
      final bHighlighted = b['id'] == widget.highlightInviteId;
      if (aHighlighted == bHighlighted) return 0;
      return aHighlighted ? -1 : 1;
    });
    return sorted;
  }

  Future<void> _accept(String inviteId) async {
    if (!await ortakEklenebilirMi(context, ref)) return;
    if (!mounted) return;
    try {
      await ref.read(partnersProvider.notifier).acceptInvite(inviteId);
      // Sunucu turunu BEKLEMEDEN düşür: `refresh()` bir ağ turu sürüyor ve
      // o arada kart ekranda kalıp ikinci kez basılabiliyordu.
      ref.read(pendingInvitesProvider.notifier).kaldir(inviteId);
      unawaited(AnalyticsService.instance.logPartnerInviteAccepted());
      CrashReporter.arkaPlan(
          ref.read(allPartnerAssetsProvider.notifier).reload(),
          reason: 'PartnershipRequests.reloadPartnerAssets');
      await _load();
      if (!mounted) return;
      sandikSnack(context, context.l10n.partnershipAcceptedShort,
          kind: SandikSnackKind.success);
    } catch (e) {
      if (!mounted) return;
      sandikSnackError(context, e, prefix: 'Kabul edilemedi');
    }
  }

  Future<void> _reject(String inviteId) async {
    try {
      await ref.read(partnersProvider.notifier).rejectInvite(inviteId);
      ref.read(pendingInvitesProvider.notifier).kaldir(inviteId);
      await _load();
      if (!mounted) return;
      // Reddetmek başarılı bir işlem; kırmızı zemin "hata" okunuyordu.
      sandikSnack(context, context.l10n.partnershipRejectedShort);
    } catch (e) {
      if (!mounted) return;
      sandikSnackError(context, e, prefix: 'Reddedilemedi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final invitesAsync = ref.watch(pendingInvitesProvider);
    final loading = invitesAsync.isLoading && !invitesAsync.hasValue;
    final pendingInvites = _sirali(invitesAsync.valueOrNull ?? const []);

    return Scaffold(
      backgroundColor: context.c.background,
      appBar: SandikAppBar(
        title: context.l10n.partnershipApprovalTitle,
        transparent: true,
      ),
      body: SandikYenile(
        color: context.c.amberText,
        onRefresh: _load,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: SandikSpace.screenH(context), vertical: SandikSpace.md),
          children: [
            Text(
              context.l10n.partnershipApprovalBody,
              style: context.t.titleMedium?.copyWith(
                color: context.c.text36,
              ),
            ),
            const SizedBox(height: SandikSpace.md),
            if (loading)
              // Kaydırılan sütunda: iskelet sabit yükseklikte (liste
              // iskeleti kendi kaydırmasını yönetir, sınırsız yükseklik almaz).
              const SizedBox(
                height: 140,
                child:
                    SandikSkeletonList(rows: 2, padding: EdgeInsets.zero),
              )
            // Hata BOŞ değildir (TASARIM_DILI §4 "Durumlar"; arayüz denetimi
            // 2026-11-10): istek listesi alınamadığında eskiden "bekleyen
            // istek yok" kartı çıkıyordu. Elde önceki liste varsa o kalır.
            else if (invitesAsync.hasError && !invitesAsync.hasValue)
              SandikErrorView(error: invitesAsync.error!, onRetry: _load)
            else if (pendingInvites.isEmpty)
              SandikCard(
                padding: const EdgeInsets.all(24),
                radius: SandikRadius.lg,
                bordered: false,
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: context.c.text36.withValues(alpha: 0.5),
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.noPendingRequests,
                      style: context.t.titleMedium?.copyWith(
                        color: context.c.text36,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...pendingInvites.map(
                (invite) => _ApprovalInviteCard(
                  invite: invite,
                  highlighted: invite['id'] == widget.highlightInviteId,
                  onAccept: () => _accept(invite['id'] as String),
                  onReject: () => _reject(invite['id'] as String),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ApprovalInviteCard extends StatelessWidget {
  final Map<String, dynamic> invite;
  final bool highlighted;
  final Future<void> Function() onAccept;
  final Future<void> Function() onReject;

  const _ApprovalInviteCard({
    required this.invite,
    required this.highlighted,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final rawRequesterName =
        ((invite['requester_name'] as String?) ?? '').trim();
    final requesterName =
        rawRequesterName.isEmpty ? context.l10n.userWord : rawRequesterName;

    return Container(
      margin: const EdgeInsets.only(bottom: SandikSpace.smd),
      padding: const EdgeInsets.all(SandikSpace.md),
      decoration: BoxDecoration(
        color: highlighted
            ? context.c.amberFill.withValues(alpha: 0.1)
            : context.c.surface1,
        borderRadius: BorderRadius.circular(SandikRadius.md),
        border: Border.all(
          color: highlighted
              ? context.c.amberFill.withValues(alpha: 0.45)
              : context.c.overlay,
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (highlighted) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: SandikSpace.smd, vertical: SandikSpace.sm),
              decoration: BoxDecoration(
                color: context.c.amberFill.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Yeni gelen istek',
                style: context.t.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.c.amberText,
                ),
              ),
            ),
            const SizedBox(height: SandikSpace.smd),
          ],
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: context.c.amberFill.withValues(alpha: 0.12),
                child: Text(
                  requesterName.isNotEmpty
                      ? requesterName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: context.c.amberText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: SandikSpace.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      requesterName,
                      style: context.t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.c.text90,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.enteredYourCode,
                      style: context.t.bodyMedium?.copyWith(
                        color: context.c.text36,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Tek yükleniyor davranışı (2026-10-08): kabul/ret istek atar;
          // gösterge düğmenin içinde döner, ikinci dokunuş yutulur. Görünüş
          // eski `OutlinedButton`/`FilledButton` ile aynı (`style` taşındı).
          Row(
            children: [
              Expanded(
                child: SandikAsyncButton.kompakt(
                  tur: SandikAsyncTur.cerceve,
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.c.loss,
                    side: BorderSide(color: context.c.loss, width: 1.2),
                  ),
                  child: const Text('Reddet'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SandikAsyncButton.kompakt(
                  onPressed: onAccept,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.c.gain,
                    disabledBackgroundColor:
                        context.c.gain.withValues(alpha: 0.5),
                    // `onAmber` amber içindir ve iki temada da koyudur;
                    // light'ta koyu yeşil dolgu üstünde 3.02:1 veriyordu.
                    foregroundColor: context.c.onStatus,
                  ),
                  child: const Text('Onayla'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
