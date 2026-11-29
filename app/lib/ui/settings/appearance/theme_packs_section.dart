// The theme pack list in appearance settings: pick, import and export packs, and the way into the Theme Studio
// (theme_studio_sheet.dart) and the Workshop.

import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../l10n/l10n.dart';
import '../../../state/appearance_state.dart';
import '../../../state/artifacts.dart' show filesChannelProvider;
import '../../../state/workshop_catalog_state.dart';
import '../../../themes/theme_library.dart';
import '../../common/app_sheet.dart';
import '../../common/brief_notice.dart';
import '../../common/list_page_row.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../workshop/workshop_screen.dart';
import 'theme_studio_sheet.dart';

export 'theme_studio_sheet.dart' show ThemeStudioSheet;

final themePackPickerProvider = Provider<Future<File?> Function()>(
  (ref) => () async {
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['zip']);
    if (picked == null) return null;
    final temp = File(
      '${(await getTemporaryDirectory()).path}/theme-import-${DateTime.now().microsecondsSinceEpoch}.zip',
    );
    final sink = temp.openWrite();
    try {
      await sink.addStream(picked.readAsByteStream());
    } finally {
      await sink.close();
    }
    return temp;
  },
);

String themeImportProblemText(ThemeImportException error, {required bool english}) => switch (error.problem) {
  ThemeImportProblem.notAZip => english ? 'Selected file is not a valid ZIP archive.' : '所选文件不是有效的 ZIP 压缩包。',
  ThemeImportProblem.noPack => english ? 'No theme.json found in the archive.' : '压缩包中未找到 theme.json 清单。',
  ThemeImportProblem.badPack =>
    english ? 'Invalid theme.json (${error.detail ?? 'schema'}).' : '主题配置格式有误（${error.detail ?? 'schema'}）。',
  ThemeImportProblem.missingAsset =>
    english ? 'Missing referenced asset: ${error.detail ?? ''}.' : '缺少主题引用的素材文件：${error.detail ?? ''}。',
  ThemeImportProblem.badAsset =>
    english ? 'Invalid image or font asset: ${error.detail ?? ''}.' : '主题图片或字体素材无效：${error.detail ?? ''}。',
  ThemeImportProblem.tooLarge => english ? 'Theme pack or asset exceeds size limits.' : '主题包或素材体积超出上限。',
  ThemeImportProblem.storage => english ? 'Could not write theme pack to local storage.' : '无法写入本地存储。',
};

class ThemePacksSection extends ConsumerStatefulWidget {
  const ThemePacksSection({super.key});

  @override
  ConsumerState<ThemePacksSection> createState() => _ThemePacksSectionState();
}

class _ThemePacksSectionState extends ConsumerState<ThemePacksSection> {
  bool _busy = false;

  Future<void> _selectPack(String? id) async {
    await ThemeRevealHost.run(context, () => ref.read(appearanceProvider.notifier).selectThemePack(id));
  }

  Future<void> _importZip() async {
    if (_busy) return;
    final english = AppLocale.isEnglish;
    File? zip;
    setState(() => _busy = true);
    try {
      zip = await ref.read(themePackPickerProvider)();
      if (zip == null || !mounted) return;
      final (:id, :replaced) = await ref.read(themeLibraryProvider).install(zip, replaceExisting: true);
      ref.invalidate(userThemesProvider);
      ref.invalidate(themePackByIdProvider(id));
      ref.invalidate(themeLoadedFontsProvider(id));
      if (!mounted) return;
      await _selectPack(id);
      if (!mounted) return;
      showBriefNotice(
        context,
        replaced
            ? (english ? 'Theme pack updated and applied.' : '主题包已更新并启用。')
            : (english ? 'Theme pack imported and applied.' : '主题包已导入并启用。'),
      );
    } on ThemeImportException catch (error) {
      if (mounted) {
        showBriefNotice(context, themeImportProblemText(error, english: english));
      }
    } on Object {
      if (mounted) {
        showBriefNotice(context, english ? 'Failed to import theme pack.' : '导入主题包失败。');
      }
    } finally {
      if (zip != null) {
        unawaited(zip.delete().then((_) {}, onError: (_) {}));
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportZip(ThemePack pack) async {
    if (_busy) return;
    final english = AppLocale.isEnglish;
    setState(() => _busy = true);
    Directory? tempDir;
    try {
      final root = await getTemporaryDirectory();
      tempDir = await root.createTemp('dsh-theme-export-');
      final fileName = '${pack.publicId}.zip';
      final dest = File('${tempDir.path}/$fileName');
      await ref.read(themeLibraryProvider).exportZip(pack.id, dest, publicId: pack.publicId);
      final where = await ref
          .read(filesChannelProvider)
          .saveToDownloads(dest.path, name: fileName, mime: 'application/zip');
      if (!mounted) return;
      showBriefNotice(context, english ? 'Exported $fileName ($where)' : '已导出 $fileName（$where）');
    } on ThemeImportException catch (error) {
      if (mounted) {
        showBriefNotice(context, themeImportProblemText(error, english: english));
      }
    } on Object {
      if (mounted) {
        showBriefNotice(context, english ? 'Failed to export theme pack.' : '导出主题包失败。');
      }
    } finally {
      if (tempDir != null) {
        unawaited(tempDir.delete(recursive: true).then((_) {}, onError: (_) {}));
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removePack(ThemePack pack) async {
    final english = AppLocale.isEnglish;
    final activeId = ref.read(appearanceProvider).themePackId;
    await ref.read(themeLibraryProvider).remove(pack.id);
    ref.invalidate(userThemesProvider);
    ref.invalidate(themePackByIdProvider(pack.id));
    ref.invalidate(themeLoadedFontsProvider(pack.id));
    if (activeId == pack.id) {
      await ref.read(appearanceProvider.notifier).selectThemePack(null);
    }
    if (!mounted) return;
    showBriefNotice(context, english ? 'Removed "${pack.displayName('en')}".' : '已移除「${pack.displayName('zh')}」。');
  }

  Future<void> _openStudio([ThemePack? initial, bool editing = false]) async {
    final existing = ref.read(userThemesProvider).value ?? const <ThemePack>[];
    final existingIds = {for (final t in existing) t.publicId};
    final saved = await showAppSheet<ThemePack>(
      context,
      isScrollControlled: true,
      builder: (_) => ThemeStudioSheet(initial: initial, editing: editing, existingIds: existingIds),
    );
    if (saved == null || !mounted) return;
    ref.invalidate(userThemesProvider);
    ref.invalidate(themePackByIdProvider(saved.id));
    ref.invalidate(themeLoadedFontsProvider(saved.id));
    await _selectPack(saved.id);
    if (!mounted) return;
    showBriefNotice(
      context,
      AppLocale.isEnglish ? 'Saved and applied "${saved.displayName('en')}".' : '已保存并启用「${saved.displayName('zh')}」。',
    );
  }

  @override
  Widget build(BuildContext context) {
    final english = AppLocale.isEnglish;
    final arabic = AppLocale.current.languageCode == 'ar';
    final lang = english ? 'en' : (arabic ? 'ar' : 'zh');
    final activeId = ref.watch(appearanceProvider.select((s) => s.themePackId));
    final userThemes = ref.watch(userThemesProvider).value ?? const <ThemePack>[];
    final workshopAvailable = ref.watch(workshopAvailableProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListPageRow(
          key: const ValueKey('theme-pack-default'),
          icon: AppIcons.theme,
          title: english ? 'Morning Mist Glass (Default)' : (arabic ? 'زجاج الضباب الصباحي (افتراضي)' : '晨雾玻璃（默认）'),
          subtitle: english ? 'Translucent frosted glass with a soft ambient glow' : (arabic ? 'زجاج مصنفر شبه شفاف مع توهج محيطي ناعم' : '半透明磨砂玻璃与柔和环境光晕'),
          trailing: activeId == null
              ? Icon(AppIcons.selected, size: 18, color: Theme.of(context).colorScheme.primary)
              : null,
          onTap: () => unawaited(_selectPack(null)),
        ),
        for (final pack in ThemePack.builtIns) ...[
          const SizedBox(height: 2),
          _ThemePackRow(
            key: ValueKey('theme-pack-${pack.id}'),
            pack: pack,
            languageCode: lang,
            selected: activeId == pack.id,
            onTap: () => unawaited(_selectPack(pack.id)),
            onCustomize: () => unawaited(_openStudio(pack)),
            onExport: () => unawaited(_exportZip(pack)),
          ),
        ],
        for (final pack in userThemes) ...[
          const SizedBox(height: 2),
          _ThemePackRow(
            key: ValueKey('theme-pack-${pack.id}'),
            pack: pack,
            languageCode: lang,
            selected: activeId == pack.id,
            onTap: () => unawaited(_selectPack(pack.id)),
            onCustomize: () => unawaited(_openStudio(pack, true)),
            onExport: () => unawaited(_exportZip(pack)),
            onDelete: () => unawaited(_removePack(pack)),
          ),
        ],
        const SizedBox(height: 2),
        ListPageRow(
          key: const ValueKey('theme-pack-studio'),
          icon: AppIcons.color,
          title: english ? 'Customize & Create Theme Pack' : (arabic ? 'تخصيص وإنشاء حزمة سمات' : '自定义并创建主题包'),
          subtitle: english
              ? 'Live preview · freely combine any color, material, local fonts, backgrounds, and illustrations'
              : (arabic ? 'معاينة مباشرة · اجمع بحرية بين أي لون أو مادة أو خطوط محلية أو خلفيات ورسومات' : '实时预览 · 任意色号、材质、本地字体与背景/插画自由组合'),
          chevron: true,
          onTap: () => unawaited(_openStudio(ref.read(activeThemePackProvider))),
        ),
        const SizedBox(height: 2),
        ListPageRow(
          key: const ValueKey('theme-pack-import'),
          icon: AppIcons.download,
          title: english ? 'Import Theme Pack (.zip)' : (arabic ? 'استيراد حزمة سمات (.zip)' : '导入主题包 (.zip)'),
          subtitle: english
              ? 'Import a theme archive containing theme.json, custom fonts, or illustrations'
              : (arabic ? 'استيراد ملف سمات مضغوط يحتوي على theme.json أو خطوط مخصصة أو رسومات' : '导入含 theme.json、自定义字体或插画的主题压缩包'),
          onTap: _busy ? null : () => unawaited(_importZip()),
        ),
        if (workshopAvailable) ...[
          const SizedBox(height: 2),
          ListPageRow(
            key: const ValueKey('theme-pack-workshop'),
            icon: AppIcons.workshop,
            title: english ? 'Theme Creative Workshop' : (arabic ? 'الورشة الإبداعية للسمات' : '主题创意工坊'),
            subtitle: english ? 'Browse and install themes by community creators, or submit your own for publication' : (arabic ? 'تصفح سمات مبدعي المجتمع وثبّتها، أو أرسل تصميمك لنشره' : '浏览安装社区创作者的主题，或将你的作品投稿上架'),
            chevron: true,
            onTap: () {
              ref.read(workshopCatalogProvider.notifier).setKind(WorkshopKindFilter.theme);
              unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WorkshopScreen())));
            },
          ),
        ],
      ],
    );
  }
}

enum _PackMenuAction { customize, exportZip, delete }

String _localizedBuiltInThemeTitle(ThemePack pack, String languageCode) {
  final arabic = languageCode == 'ar';
  final english = languageCode == 'en';
  return switch (pack.id) {
    'paper' => arabic ? 'مخطوطة الورق والحبر' : (english ? 'Paper & Ink Scroll' : pack.displayName('zh')),
    'bamboo-celadon' => arabic ? 'سيلادون إيقاع الخيزران' : (english ? 'Bamboo Rhyme Celadon' : pack.displayName('zh')),
    'terminal-noir' => arabic ? 'طرفية الليل القطبي' : (english ? 'Polar Night Terminal' : pack.displayName('zh')),
    'sakura-card' => arabic ? 'دفتر ساكورا المتساقطة' : (english ? 'Falling Sakura Journal' : pack.displayName('zh')),
    'amber-cafe' => arabic ? 'مقهى العنبر' : (english ? 'Amber Coffee Shop' : pack.displayName('zh')),
    _ => pack.displayName(languageCode),
  };
}

String _localizedBuiltInThemeDescription(ThemePack pack, String languageCode) {
  final arabic = languageCode == 'ar';
  final english = languageCode == 'en';
  return switch (pack.id) {
    'paper' => arabic
        ? 'حبيبات ورق شوان الدقيقة، وختم الزنجفر، ونصوص طويلة بخط سونغ، وفواصل ثلاثية النقاط بين الصفحات.'
        : (english
            ? 'Fine Xuan paper grain, a cinnabar seal, long Song-typeface text, and three-dot separators between pages.'
            : pack.description),
    'bamboo-celadon' => arabic
        ? 'ينساب لون الطلاء من أعلى الصفحة، مع فقاعات على شكل أوراق الخيزران وردود تتدفق على امتداد ساق خيزران بلون اليشم.'
        : (english
            ? 'A wash of glaze flows from the top of the page, with bamboo-leaf bubbles and replies flowing down a jade-green bamboo stem.'
            : pack.description),
    'terminal-noir' => arabic
        ? 'إطارات سلكية مشطوفة، وشبكة إحداثيات خافتة، وتنسيق أحادي المسافة، مع رمز طرفية يسبق كل جملة.'
        : (english
            ? 'Chamfered wireframes, a faint coordinate grid, monospace layout, and a prompt before every sentence.'
            : pack.description),
    'sakura-card' => arabic
        ? 'ورق دفتر بنمط نقاط، وفقاعات ذات ذيول صغيرة، وكل رد عبارة عن ملاحظة لاصقة موضوعة على الصفحة.'
        : (english
            ? 'Journal-style dot-grid paper, bubbles with little tails, and every reply as a sticky note placed on the page.'
            : pack.description),
    'amber-cafe' => arabic
        ? 'مصباح دافئ يضيء من الأعلى، وأسطح بلون الشوفان، وردود تبدو كأنها كلمات مكتوبة على قاعدة كوب.'
        : (english
            ? 'A warm lamp overhead, solid oat-colored surfaces, and replies that look like words written on a coaster.'
            : pack.description),
    _ => pack.description,
  };
}

class _ThemePackRow extends StatelessWidget {
  const _ThemePackRow({
    super.key,
    required this.pack,
    required this.languageCode,
    required this.selected,
    required this.onTap,
    required this.onCustomize,
    required this.onExport,
    this.onDelete,
  });

  final ThemePack pack;
  final String languageCode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onCustomize;
  final VoidCallback onExport;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppAccent.fromThemePack(pack);
    final seed = accent.seedFor(Theme.of(context).brightness);
    final bgOverride = dark ? pack.palette.dark.backdropTop : pack.palette.light.backdropTop;
    final bgDot = bgOverride != null
        ? Color(bgOverride)
        : (dark ? NeutralTones.forAccent(accent).night : NeutralTones.forAccent(accent).mist);
    final localizedDescription = _localizedBuiltInThemeDescription(pack, languageCode);
    final subtitle = localizedDescription.isNotEmpty
        ? localizedDescription
        : [
            pack.surfaces.preset.name,
            if (pack.typography.readingFont != 'system') pack.typography.readingFont,
            ...pack.tags,
          ].join(' · ');
    final english = languageCode == 'en';
    final arabic = languageCode == 'ar';

    return ListPageRow(
      leading: SizedBox(
        width: 24,
        height: 24,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bgDot,
            shape: BoxShape.circle,
            border: Border.all(color: seed, width: 2.5),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: seed, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
      title: _localizedBuiltInThemeTitle(pack, languageCode),
      subtitle: subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(AppIcons.selected, size: 18, color: scheme.primary),
            ),
          PopupMenuButton<_PackMenuAction>(
            icon: Icon(AppIcons.more, size: 18, color: scheme.onSurfaceVariant),
            tooltip: english ? 'More actions' : (arabic ? 'إجراءات إضافية' : '更多操作'),
            onSelected: (action) => switch (action) {
              _PackMenuAction.customize => onCustomize(),
              _PackMenuAction.exportZip => onExport(),
              _PackMenuAction.delete => onDelete?.call(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: _PackMenuAction.customize, child: Text(english ? 'Edit / Remix' : (arabic ? 'تعديل كقالب' : '以此为模板编辑'))),
              PopupMenuItem(value: _PackMenuAction.exportZip, child: Text(english ? 'Export theme pack (.zip)' : (arabic ? 'تصدير حزمة السمات (.zip)' : '导出主题包 (.zip)'))),
              if (onDelete != null)
                PopupMenuItem(
                  value: _PackMenuAction.delete,
                  child: Text(english ? 'Remove' : (arabic ? 'إزالة حزمة السمات' : '移除主题包'), style: TextStyle(color: scheme.error)),
                ),
            ],
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
