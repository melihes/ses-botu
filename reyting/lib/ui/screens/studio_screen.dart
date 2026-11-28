import 'package:flutter/material.dart';

import '../../models/models.dart' show kIncome;
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/content.dart';
import '../../engine/game.dart';
import '../widgets/common.dart';
import '../dialogs/shop_dialog.dart';
import '../widgets/item_art.dart';
import '../widgets/scene.dart';

class StudioScreen extends StatelessWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final game = GameScope.of(context);
    final cur = game.studio;
    final hasNext = game.studioLevel < studioLevels.length - 1;
    final next = hasNext ? studioLevels[game.studioLevel + 1] : null;
    final nextSlots = SlotId.values
        .where((s) => slotDefs[s]!.unlockLevel == game.studioLevel + 2)
        .map((s) => slotDefs[s]!.label)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Panel(
          gradient: const LinearGradient(
            colors: [Color(0xFF2E1F45), AppColors.panel],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // dar ekranda resim gizlenir, yazılar sıkışmasın
              if (!narrow) ...[
                StageScene(
                  prop: Prop.studio,
                  color: AppColors.purple,
                  tier: (game.studioLevel / 2).floor().clamp(0, 2),
                  width: 150,
                  height: 110,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(
                      'Seviye ${game.studioLevel + 1}/${studioLevels.length}',
                    ),
                    Tx(
                      cur.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        StatBlock(
                          'Erişim',
                          fmtPct(game.reach * 100, 0),
                          color: AppColors.cyan,
                        ),
                        StatBlock(
                          'Kira/gün',
                          fmtShort(cur.rentPerDay * kIncome),
                          color: AppColors.orange,
                        ),
                        StatBlock('Kadro sınırı', '${cur.maxStaff}'),
                        StatBlock(
                          'Açık kuşak',
                          '${SlotId.values.where(game.slotUnlocked).length}/4',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: narrow ? 200 : 260,
                child: next == null
                    ? const Tx(
                        '🏆 Medya imparatorluğunun zirvesindesin!',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionLabel(
                            'Sonraki seviye',
                            color: AppColors.accent,
                          ),
                          Tx(
                            next.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          Tx(
                            'Erişim ${fmtPct(next.reach * 100, 0)} · '
                            'kadro ${next.maxStaff} · kira ${fmtShort(next.rentPerDay * kIncome)}'
                            '${nextSlots.isEmpty ? '' : ' · ${nextSlots.join(', ')} kuşağı açılır'}',
                            style: const TextStyle(
                              color: AppColors.textDim,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AccentButton(
                            'Yükselt · ${fmtShort(next.upgradeCost)}',
                            expand: true,
                            icon: Icons.upgrade_rounded,
                            onTap: () => report(context, game.upgradeStudio()),
                          ),
                          if (game.adDiscountReady) ...[
                            const SizedBox(height: 6),
                            GhostButton(
                              '📺 Reklamla %15 indirim · ${fmtShort(next.upgradeCost * 0.85)}',
                              compact: true,
                              expand: true,
                              color: AppColors.green,
                              onTap: () async {
                                if (game.cash < next.upgradeCost * 0.85) {
                                  game.showToast('Kasada yeterli para yok.');
                                  return;
                                }
                                if (await watchAd(context)) {
                                  final err = game.upgradeStudio(discount: 0.15);
                                  if (err == null) game.useAdDiscount();
                                  if (context.mounted) report(context, err);
                                }
                              },
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Ekipman, araç ve tesisler'),
        const SizedBox(height: 4),
        const PageHint(
          'Kalıcı yatırımlar. Bir kez alınır, her gün küçük bir bakım gideri vardır. '
          'Bazıları yeni program türlerinin kilidini açar.',
        ),
        AutoGrid(
          minItemWidth: 280,
          spacing: 10,
          children: [for (final e in equipDefs) _EquipCard(e: e)],
        ),
      ],
    );
  }
}

class _EquipCard extends StatelessWidget {
  final EquipDef e;
  const _EquipCard({required this.e});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final owned = game.ownedEquip.contains(e.id);
    final locked = game.studioLevel + 1 < e.reqLevel;
    final unlocksGenre = [
      ...genreDefs.values.where((g) => g.reqEquip == e.id).map((g) => g.label),
      ...filmGenreDefs.values
          .where((g) => g.reqEquip == e.id)
          .map((g) => '${g.label} filmi'),
    ];
    final effects = <String>[
      if (e.qualityBonus > 0)
        '${tr('Kalite +{}').replaceAll('{}', fmtPct(e.qualityBonus * 100, 0))}'
            ' (${e.boosts.isEmpty ? tr('tüm türler') : e.boosts.map((g) => tr(genreDefs[g]!.label)).join(', ')})',
      if (e.prodSpeed < 1)
        'Çekim süresi -${fmtPct((1 - e.prodSpeed) * 100, 0)}',
      if (e.reachBonus > 0) 'Erişim +${fmtPct(e.reachBonus * 100, 0)}',
      if (e.filmBonus > 0) 'Film kalitesi +${fmtPct(e.filmBonus * 100, 0)}',
      if (e.boxOfficeBonus > 0) 'Gişe +${fmtPct(e.boxOfficeBonus * 100, 0)}',
      for (final g in genreDefs.entries)
        for (final f in genreFormats[g.key]!)
          if (f.reqEquip == e.id) '"${f.name}" formatını açar',
      for (final t in tenderDefs)
        if (t.equip.contains(e.id)) '"${t.title}" ihalesine sokar',
      if (unlocksGenre.isNotEmpty) '${unlocksGenre.join(', ')} türünü açar',
    ];
    return Panel(
      padding: const EdgeInsets.all(12),
      borderColor: owned ? AppColors.green.withValues(alpha: 0.6) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ItemArt(
            id: e.id,
            color: owned ? AppColors.green : AppColors.cyan,
            width: 96,
            height: 84,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tx(
                  e.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Tx(
                  e.desc,
                  style: const TextStyle(
                    color: AppColors.textDim,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                for (final f in effects)
                  Tx(
                    '• $f',
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Tx(
                  'Bakım: ${fmtShort(e.upkeepPerDay * kIncome)}/gün',
                  style: const TextStyle(
                    color: AppColors.textFaint,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                if (owned)
                  const Tag('SAHİPSİN ✓', color: AppColors.green)
                else if (locked)
                  Tag(
                    'Stüdyo seviyesi ${e.reqLevel}',
                    color: AppColors.textDim,
                    icon: Icons.lock_rounded,
                  )
                else
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    AccentButton(
                      'Satın al · ${fmtShort(e.price)}',
                      compact: true,
                      onTap: () => report(context, game.buyEquip(e)),
                    ),
                    if (game.adDiscountReady)
                      GhostButton(
                        '📺 %15 indirim',
                        compact: true,
                        color: AppColors.green,
                        onTap: () async {
                          if (game.cash < e.price * 0.85) {
                            game.showToast('Kasada yeterli para yok.');
                            return;
                          }
                          if (await watchAd(context)) {
                            final err = game.buyEquip(e, discount: 0.15);
                            if (err == null) game.useAdDiscount();
                            if (context.mounted) report(context, err);
                          }
                        },
                      ),
                  ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
