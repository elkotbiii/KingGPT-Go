// Controls the Theme Studio's groups share: a group that folds its advanced half away, captioned chip choices,
// sliders that can fall back to a default, and text fields that stay in step with the draft.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/l10n.dart';
import '../../common/capsule_chip.dart';
import '../../common/expand_reveal.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';

String studioText(String zh, String en) {
  if (en == 'Chinese') return AppLocale.isEnglish ? 'Arabic' : 'العربية';
  if (AppLocale.isEnglish) return en;
  if (AppLocale.current.languageCode != 'ar') return zh;

  // Theme Studio's source strings are kept as stable lookup keys; Arabic is presentation-only.
  const ar = <String, String>{
    '主题工坊创作器': 'منشئ ورشة السمات',
    '主题预览': 'معاينة',
    '实时预览': 'معاينة مباشرة',
    '对话': 'محادثة',
    '坐一会儿，慢慢聊': 'اجلس قليلاً، لنتحدث بهدوء',
    '基本信息': 'المعلومات الأساسية',
    '颜色': 'الألوان',
    '材质与背景': 'المواد والخلفية',
    '字体': 'الخطوط',
    '形状与间距': 'الأشكال والمسافات',
    '界面组件': 'مكونات الواجهة',
    '新对话页': 'صفحة محادثة جديدة',
    '主题名称': 'اسم السمة',
    '主题 ID（小写字母、数字、连字符）': 'معرّف السمة (أحرف صغيرة، أرقام، وشرطات)',
    '一句话简介（可选）': 'وصف من سطر واحد (اختياري)',
    '中文名称': 'الاسم العربي',
    '英文名称': 'الاسم الإنجليزي',
    '不填就用主题名称': 'اتركه فارغاً لاستخدام اسم السمة',
    '例如：松烟纸墨': 'مثال: ورق وحبر دافئ',
    '、': '، ',
    '标签（用逗号隔开，最多 8 个）': 'الوسوم (افصل بينها بفواصل، 8 كحد أقصى)',
    '作者': 'المؤلف',
    '许可协议': 'الترخيص',
    '来源链接': 'رابط المصدر',
    '赤陶': 'تيراكوتا',
    '青瓷': 'سيلادون',
    '雾蓝': 'أزرق ضبابي',
    '矩阵青': 'أزرق مصفوفة',
    '琥珀': 'عنبري',
    '苔绿': 'أخضر طحلبي',
    '暮紫': 'بنفسجي الغسق',
    '落樱': 'ساكورا المتساقطة',
    '石墨': 'جرافيت',
    '自定义主色': 'لون أساسي مخصص',
    '我的气泡（可选）': 'فقاعتي (اختياري)',
    '浅色背景（可选）': 'خلفية فاتحة (اختياري)',
    '深色背景（可选）': 'خلفية داكنة (اختياري)',
    '背景光晕': 'توهج الخلفية',
    '没有': 'بدون',
    '柔和': 'ناعم',
    '明显': 'واضح',
    '预览哪一页': 'معاينة الصفحة',
    '预览': 'معاينة',
    '明暗': 'السطوع',
    '浅色': 'فاتح',
    '深色': 'داكن',
    '选颜色': 'اختيار لون',
    '鲜艳程度': 'درجة التشبع',
    '不透明度': 'العتامة',
    '用这个颜色': 'استخدام هذا اللون',
    '恢复默认': 'استعادة الافتراضي',
    'Follow the default': 'اتباع الافتراضي',
    'Pick a Color': 'اختيار لون',
    'Lightness': 'الإضاءة',
    'Vividness': 'درجة التشبع',
    'Opacity': 'العتامة',
    'Use This Color': 'استخدام هذا اللون',
    '全部颜色': 'كل الألوان',
    '深色模式的主色（不填自动算）': 'اللون الأساسي للوضع الداكن (يُحسب تلقائياً إذا تُرك فارغاً)',
    '背景和文字偏向的色调': 'درجة لون الخلفيات والنصوص',
    '跟随主色': 'اتباع اللون الأساسي',
    '色调的浓淡': 'شدة تدرج اللون',
    '光晕强度': 'شدة التوهج',
    '跟随材质': 'اتباع المادة',
    '材质': 'المادة',
    '磨砂玻璃': 'زجاج مصنفر',
    '实心纸面': 'ورق صلب',
    '纯平': 'مسطح تماماً',
    '线框': 'إطار سلكي',
    '背景图': 'صورة الخلفية',
    '选择背景图（PNG / WebP / GIF）': 'اختيار صورة الخلفية (PNG / WebP / GIF)',
    '背景图不透明度': 'شفافية صورة الخلفية',
    '小图平铺': 'تكرار الصورة',
    '背景图模糊': 'تمويه صورة الخلفية',
    '背景图对齐': 'محاذاة صورة الخلفية',
    '居中': 'في المنتصف',
    '靠上': 'في الأعلى',
    '靠下': 'في الأسفل',
    '动图保持播放': 'إبقاء الصور المتحركة قيد التشغيل',
    '背景纹理': 'نسيج الخلفية',
    '圆点': 'نقاط',
    '网格': 'شبكة',
    '横线': 'خطوط أفقية',
    '斜线': 'خطوط مائلة',
    '颗粒': 'حبيبات',
    '纹理深浅': 'حدة النسيج',
    '纹理疏密': 'كثافة النسيج',
    '疏密': 'التباعد',
    '光晕位置': 'موضع التوهج',
    '两角': 'الزاويتان',
    '顶部': 'الأعلى',
    '底部': 'الأسفل',
    '中间': 'الوسط',
    '材质微调（没动过的跟着材质走）': 'ضبط دقيق للمادة (القيم غير المعدلة تتبع المادة)',
    '顶栏模糊': 'تمويه الشريط العلوي',
    '面板模糊': 'تمويه اللوحة',
    '卡片不透明度': 'شفافية البطاقة',
    '胶囊不透明度': 'شفافية الأزرار البيضاوية',
    '描边粗细': 'سماكة الحدود',
    '边缘高光': 'إبراز الحواف',
    '阴影': 'الظل',
    '系统': 'النظام',
    '系统等宽': 'خط النظام أحادي المسافة',
    '衬线': 'Serif',
    '等宽': 'Monospace',
    '选字体文件': 'اختيار ملف الخط',
    '回复字体（.ttf / .otf 也可以）': 'خط الردود (.ttf / .otf مقبول أيضاً)',
    '回复行距': 'تباعد أسطر الردود',
    '紧凑': 'مضغوط',
    '标准': 'قياسي',
    '舒展': 'واسع',
    '界面字体': 'خط الواجهة',
    '标题字体': 'خط العناوين',
    '代码字体': 'خط الكود',
    '回复正文用回复字体': 'استخدام خط الردود لنصوص الرد',
    '回复字号': 'حجم خط الردود',
    '回复行距（精确）': 'تباعد أسطر الردود (دقيق)',
    '回复字距': 'تباعد أحرف الردود',
    '标题字号': 'حجم خط العنوان',
    '标题字距': 'تباعد أحرف العنوان',
    '标题粗细': 'سماكة خط العنوان',
    '默认': 'افتراضي',
    '代码字号': 'حجم خط الكود',
    '跟随整体': 'اتباع الإعداد العام',
    '圆角': 'استدارة الزوايا',
    '硬朗': 'حاد',
    '微圆': 'دائري قليلاً',
    '宽松': 'واسع',
    '角型': 'نوع الزاوية',
    '圆润': 'دائري',
    '正圆角': 'زاوية دائرية قياسية',
    '切角': 'زاوية مشطوفة',
    '气泡四角': 'زوايا الفقاعة الأربع',
    '四角一样': 'الزوايا الأربع متساوية',
    '带小尾巴': 'مع ذيل صغير',
    '叶片': 'ورقة',
    '整体圆角': 'الزوايا الدائرية الشاملة',
    '气泡圆角': 'استدارة الفقاعة',
    '卡片圆角': 'استدارة البطاقة',
    '代码块圆角': 'استدارة كتلة الكود',
    '输入框圆角': 'استدارة حقل الإدخال',
    '气泡左右留白': 'المساحة الجانبية للفقاعة',
    '气泡上下留白': 'المساحة العلوية والسفلية للفقاعة',
    '两轮对话之间': 'بين جولات المحادثة',
    '同一轮里的消息之间': 'بين رسائل الجولة نفسها',
    '左右页边距': 'هوامش الصفحة اليمنى واليسرى',
    '顶栏': 'الشريط العلوي',
    '玻璃': 'زجاج',
    '透明无框': 'شفاف بلا إطار',
    '细线框': 'إطار رفيع',
    '柔和实底': 'خلفية صلبة ناعمة',
    '输入框': 'حقل الإدخال',
    '发送键': 'زر الإرسال',
    '主色': 'اللون الأساسي',
    '深墨反白': 'حبر داكن معكوس',
    '柔和浅底': 'خلفية فاتحة ناعمة',
    '我的消息': 'رسائلي',
    '软气泡': 'فقاعة ناعمة',
    '细框': 'إطار رفيع',
    '主色浅底': 'خلفية فاتحة باللون الأساسي',
    '右侧竖线': 'خط عمودي أيمن',
    '助手回复': 'ردود المساعد',
    '直接排版': 'تنسيق مباشر',
    '卡片': 'بطاقة',
    '左侧引线': 'خط جانبي أيسر',
    '引用块': 'كتلة اقتباس',
    '代码块': 'كتلة الكود',
    '深底': 'خلفية داكنة',
    '发送键形状': 'شكل زر الإرسال',
    '圆形': 'دائري',
    '圆角方': 'مربع بزوايا دائرية',
    '方形': 'مربع',
    '代码块标题条': 'شريط عنوان كتلة الكود',
    '填色': 'ممتلئ اللون',
    '只留文字': 'النص فقط',
    '两轮对话之间的分隔': 'الفاصل بين جولات المحادثة',
    '细线': 'خط رفيع',
    '虚线': 'خط متقطع',
    '回复里的标题': 'العناوين داخل الردود',
    '普通': 'عادي',
    '上色': 'ملوّن',
    '下划线': 'تحته خط',
    '小竖条': 'شرطة عمودية صغيرة',
    '列表符号': 'رموز القوائم',
    '圆点 •': 'نقطة •',
    '短横 –': 'شرطة –',
    '菱形 ◆': 'معيّن ◆',
    '箭头 ›': 'سهم ›',
    '方块 ▪': 'مربع ▪',
    '顶栏标题用哪种字体': 'خط عنوان الشريط العلوي',
    '我的小标签': 'علامتي الصغيرة',
    '助手小标签': 'علامة المساعد الصغيرة',
    '输入框提示语': 'نص حقل الإدخال التوضيحي',
    '助手头像': 'صورة المساعد',
    '选择助手头像': 'اختيار صورة المساعد',
    '我的头像': 'صورتي الشخصية',
    '选择我的头像': 'اختيار صورتي الشخصية',
    '版式': 'التصميم',
    '靠左': 'محاذاة لليسار',
    '主视觉': 'العنصر المرئي الرئيسي',
    '鲸尾': 'ذيل الحوت',
    '徽章': 'شارة',
    '文字': 'نص',
    '印章': 'ختم',
    '自选图片': 'صورة مخصصة',
    '不显示': 'إخفاء',
    '建议卡': 'بطاقات الاقتراحات',
    '展开': 'توسيع',
    '双列': 'عمودان',
    '折叠': 'طي',
    '主视觉大小': 'حجم العنصر المرئي الرئيسي',
    '主视觉上的字（1–4 个）': 'النص على العنصر المرئي الرئيسي (1–4 أحرف)',
    '这里要填': 'هذا الحقل مطلوب',
    '主视觉图': 'صورة العنصر المرئي الرئيسي',
    '选择主视觉图（PNG / WebP / GIF）': 'اختيار صورة العنصر المرئي الرئيسي (PNG / WebP / GIF)',
    '问候语': 'التحية',
    '副标题': 'عنوان فرعي',
    '问候语用回复字体': 'استخدام خط الردود للتحية',
    '连上后显示副标题': 'إظهار العنوان الفرعي بعد الاتصال',
    '建议卡样式': 'نمط بطاقة الاقتراحات',
    '纸面': 'ورق',
    '极简': 'مبسط',
    '收起': 'طي',
    '更多选项': 'خيارات إضافية',
    'Show less': 'عرض أقل',
    'More options': 'خيارات إضافية',
    '写成 #RRGGBB': 'اكتب اللون بصيغة #RRGGBB',
    'Pick a color': 'اختيار لون',
    '清除': 'مسح',
    'Clear': 'مسح',
    '中文': 'العربية',
    'Chinese': 'العربية',
    '英文': 'الإنجليزية',
    'English': 'الإنجليزية',
  };

  // Dynamic values (counts and current slider values) keep their runtime data.
  if (zh.startsWith('全部颜色 · 已改 ') && zh.endsWith(' 项')) {
    final count = zh.substring('全部颜色 · 已改 '.length, zh.length - ' 项'.length);
    return 'كل الألوان · تم تغيير $count عنصراً';
  }
  if (zh.startsWith('默认 · 当前 ')) return zh.replaceFirst('默认 · 当前 ', 'افتراضي · الحالي ');
  if (zh.startsWith('跟随材质 · 当前 ')) return zh.replaceFirst('跟随材质 · 当前 ', 'اتباع المادة · الحالي ');
  if (zh.startsWith('跟随整体 · 当前 ')) return zh.replaceFirst('跟随整体 · 当前 ', 'اتباع الإعداد العام · الحالي ');
  return ar[zh] ?? en;
}

/// One titled group: [basics] always show, [more] sits behind a fold at the bottom.
class StudioGroup extends StatelessWidget {
  const StudioGroup({
    super.key,
    required this.id,
    required this.title,
    required this.basics,
    this.more = const [],
    this.open = false,
    this.onToggle,
  });

  final String id;
  final String title;
  final List<Widget> basics;
  final List<Widget> more;
  final bool open;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: basics,
        ),
        if (more.isNotEmpty) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('theme-studio-more-$id'),
              onPressed: onToggle,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                foregroundColor: theme.colorScheme.onSurfaceVariant,
              ),
              icon: Icon(open ? AppIcons.collapse : AppIcons.expand, size: 14),
              label: Text(open ? studioText('收起', 'Show less') : studioText('更多选项', 'More options')),
            ),
          ),
          ExpandReveal(
            open: open,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: more,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The small label over a control.
class StudioCaption extends StatelessWidget {
  const StudioCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant));
  }
}

/// A captioned row of capsules, one of which is picked.
class StudioChoice<T> extends StatelessWidget {
  const StudioChoice({super.key, this.label, required this.items, required this.value, required this.onChanged});

  final String? label;
  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label case final label?) ...[StudioCaption(label), const SizedBox(height: 6)],
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (item, name) in items)
            CapsuleChoiceChip(label: name, selected: item == value, onSelected: () => onChanged(item)),
        ],
      ),
    ],
  );
}

/// A slider over one number of the draft. A null [value] means the field follows something else ([follows] says
/// what): the slider is drawn faint with its thumb at [effective], the value in use now, and the first drag is
/// what writes a number into the draft.
class StudioSlider extends StatelessWidget {
  const StudioSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.fallback,
    this.effective,
    this.step = 0.05,
    this.format,
    this.follows,
  });

  final String label;
  final double? value;
  final double min;
  final double max;

  /// What the reset key writes; null clears a field that can follow its default.
  final double? fallback;

  /// What an unset field comes to in the theme as it is now; null when that cannot be told.
  final double? effective;
  final double step;
  final String Function(double value)? format;

  /// What an unset field follows (「跟随材质」), also the key that unsets it.
  final String? follows;
  final ValueChanged<double?> onChanged;

  static String percent(double v) => '${(v * 100).round()}%';

  static String times(double v) => '${v.toStringAsFixed(2)}×';

  int get _decimals => step >= 1 ? 0 : (step >= 0.1 ? 1 : 2);

  // Snapped through text so a step of 0.1 never lands on 0.30000000000000004 in theme.json.
  double _snap(double raw) => double.parse(((raw / step).round() * step).clamp(min, max).toStringAsFixed(_decimals));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = this.value;
    String number(double v) => format?.call(v) ?? v.toStringAsFixed(_decimals);
    final following = follows ?? studioText('默认', 'Default');
    final shown = value != null
        ? number(value)
        : (effective == null
              ? following
              : studioText('$following · 当前 ${number(effective!)}', '$following · now ${number(effective!)}'));
    // Faint but solid: a see-through thumb would show the track through it.
    final resting = Color.alphaBlend(scheme.onSurfaceVariant.withValues(alpha: 0.32), scheme.surface);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 30,
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
              Text(shown, style: AppType.tabular(theme.textTheme.bodySmall!.copyWith(color: scheme.onSurfaceVariant))),
              if (value != fallback)
                TextButton(
                  onPressed: () => onChanged(fallback),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(fallback == null && follows != null ? follows! : studioText('恢复默认', 'Reset')),
                ),
            ],
          ),
        ),
        Semantics(
          label: label,
          child: Slider(
            value: (value ?? effective ?? fallback ?? min).clamp(min, max).toDouble(),
            min: min,
            max: max,
            // The thumb's half stays inside the row: a fold clips what leaves it.
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            // Neutral and without tick marks, like every slider in settings; steps come from [_snap].
            activeColor: value == null ? resting : scheme.onSurfaceVariant,
            inactiveColor: scheme.onSurface.withValues(alpha: 0.1),
            onChanged: (raw) {
              final next = _snap(raw);
              if (next != value) onChanged(next);
            },
          ),
        ),
      ],
    );
  }
}

/// A title with a switch at its end.
class StudioSwitch extends StatelessWidget {
  const StudioSwitch({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Switch.adaptive(value: value, onChanged: onChanged, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
        ],
      ),
    ),
  );
}

String _same(String text) => text;

/// Keeps a field within [max] code points, the unit the pack's own check counts in; whole characters only, so
/// an emoji made of several is never cut in half.
class StudioRuneLimit extends TextInputFormatter {
  const StudioRuneLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.runes.length <= max) return newValue;
    final kept = StringBuffer();
    var runes = 0;
    for (final character in newValue.text.characters) {
      runes += character.runes.length;
      if (runes > max) break;
      kept.write(character);
    }
    final text = kept.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: math.max(0, math.min(newValue.selection.end, text.length))),
    );
  }
}

/// A text field over one value of the draft. Typing writes through [read]; the text is only rewritten when the
/// value changes from outside (a swatch, a reset, a pasted JSON), never while the user is mid-word.
class StudioField<T> extends StatefulWidget {
  const StudioField({
    super.key,
    required this.value,
    required this.read,
    required this.show,
    required this.onChanged,
    this.same,
    this.label,
    this.hint,
    this.maxLength,
    this.invalidText,
    this.errorText,
    this.prefix,
    this.mono = false,
    this.dense = false,
  });

  static StudioField<String> text({
    Key? key,
    required String value,
    required ValueChanged<String> onChanged,
    String? label,
    String? hint,
    int? maxLength,
    String? errorText,
  }) => StudioField<String>(
    key: key,
    value: value,
    read: _same,
    show: _same,
    onChanged: onChanged,
    label: label,
    hint: hint,
    maxLength: maxLength,
    errorText: errorText,
  );

  final T value;

  /// What a text stands for; throws [FormatException] while it is not a value yet.
  final T Function(String text) read;
  final String Function(T value) show;
  final ValueChanged<T> onChanged;
  final bool Function(T a, T b)? same;
  final String? label;
  final String? hint;

  /// The most code points the field takes.
  final int? maxLength;

  /// Shown while the text cannot be read.
  final String? invalidText;

  /// A problem with the value itself (a required field left empty).
  final String? errorText;
  final Widget? prefix;
  final bool mono;
  final bool dense;

  @override
  State<StudioField<T>> createState() => _StudioFieldState<T>();
}

class _StudioFieldState<T> extends State<StudioField<T>> {
  late final _controller = TextEditingController(text: widget.show(widget.value));
  bool _invalid = false;

  bool _equal(T a, T b) => widget.same?.call(a, b) ?? a == b;

  bool _textStandsFor(T value) {
    try {
      return _equal(widget.read(_controller.text), value);
    } on FormatException {
      return false;
    }
  }

  @override
  void didUpdateWidget(StudioField<T> old) {
    super.didUpdateWidget(old);
    if (!_equal(old.value, widget.value) && !_textStandsFor(widget.value)) {
      _controller.text = widget.show(widget.value);
      _invalid = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final T next;
    try {
      next = widget.read(text);
    } on FormatException {
      setState(() => _invalid = true);
      return;
    }
    // The counter follows the text even when the value it stands for is unchanged.
    if (_invalid || widget.maxLength != null) setState(() => _invalid = false);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: _typed,
    inputFormatters: widget.maxLength == null ? null : [StudioRuneLimit(widget.maxLength!)],
    autocorrect: !widget.mono,
    enableSuggestions: !widget.mono,
    style: widget.mono ? AppType.mono(size: 13) : null,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      // Clearly fainter than a typed value: a hint may be the default colour's own code.
      hintStyle: (widget.mono ? AppType.mono(size: 13) : const TextStyle()).copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.32),
      ),
      isDense: widget.dense,
      prefixIcon: widget.prefix,
      counterText: widget.maxLength == null ? null : '${_controller.text.runes.length}/${widget.maxLength}',
      errorText: _invalid ? widget.invalidText : widget.errorText,
    ),
  );
}

/// A colour typed as #RRGGBB or #AARRGGBB; an empty field is "no colour".
class StudioHexField extends StatelessWidget {
  const StudioHexField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.dense = false,
    this.onPick,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final String? label;
  final String? hint;
  final bool dense;

  /// Puts a dot of the colour before the text, which opens a picker; an empty ring while there is no colour.
  final VoidCallback? onPick;

  static int? _read(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final parsed = parseThemeHexColor(trimmed.startsWith('#') ? trimmed : '#$trimmed');
    if (parsed == null) throw const FormatException('hex');
    return parsed;
  }

  static String _show(int? value) => value == null ? '' : formatThemeHexColor(value);

  @override
  Widget build(BuildContext context) => StudioField<int?>(
    value: value,
    read: _read,
    show: _show,
    onChanged: onChanged,
    label: label,
    hint: hint,
    dense: dense,
    mono: true,
    invalidText: studioText('写成 #RRGGBB', 'Use #RRGGBB'),
    prefix: onPick == null
        ? null
        : Semantics(
            button: true,
            label: studioText('选颜色', 'Pick a color'),
            child: InkResponse(
              radius: 20,
              onTap: onPick,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: value == null ? null : Color(value!),
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                  ),
                  child: const SizedBox.square(dimension: 16),
                ),
              ),
            ),
          ),
  );
}

/// A short text the pack supplies itself, in Chinese and English side by side.
class StudioLocalizedText extends StatelessWidget {
  const StudioLocalizedText({
    super.key,
    required this.label,
    required this.value,
    required this.maxLength,
    required this.onChanged,
  });

  final String label;
  final ThemeLocalizedText? value;
  final int maxLength;
  final ValueChanged<ThemeLocalizedText?> onChanged;

  void _write({String? zh, String? en}) {
    String? kept(String? text) => text == null || text.trim().isEmpty ? null : text;
    final next = ThemeLocalizedText(zh: kept(zh), en: kept(en));
    onChanged(next.zh == null && next.en == null ? null : next);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // The caption carries the name: half-width field labels have no room for it.
      StudioCaption(label),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StudioField.text(
              value: value?.zh ?? '',
              onChanged: (text) => _write(zh: text, en: value?.en),
              label: studioText('العربية', 'Arabic'),
              maxLength: maxLength,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StudioField.text(
              value: value?.en ?? '',
              onChanged: (text) => _write(zh: value?.zh, en: text),
              label: studioText('英文', 'English'),
              maxLength: maxLength,
            ),
          ),
        ],
      ),
    ],
  );
}

/// The picker for one bundled file: pick, clear, and a note when the draft names a file that is not there.
class StudioAssetRow extends StatelessWidget {
  const StudioAssetRow({
    super.key,
    required this.title,
    required this.pickLabel,
    required this.fileName,
    required this.missing,
    required this.onPick,
    required this.onClear,
    this.icon = AppIcons.image,
  });

  /// What the file is, once picked (「背景图」).
  final String title;

  /// The button while nothing is picked (「选择背景图」).
  final String pickLabel;
  final String? fileName;
  final bool missing;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              icon: Icon(icon, size: 16),
              label: Text(fileName == null ? pickLabel : '$title · $fileName'),
              onPressed: onPick,
            ),
            if (fileName != null) TextButton(onPressed: onClear, child: Text(studioText('清除', 'Clear'))),
          ],
        ),
        if (missing) StudioMissingNote(fileName!),
      ],
    );
  }
}

class StudioMissingNote extends StatelessWidget {
  const StudioMissingNote(this.fileName, {super.key});

  final String fileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        AppLocale.isEnglish
            ? 'The file $fileName is missing. Pick one again before saving.'
            : (AppLocale.current.languageCode == 'ar'
                ? 'الملف $fileName مفقود. اختره مجدداً قبل الحفظ.'
                : '还缺文件 $fileName，重新选一个才能保存。'),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
      ),
    );
  }
}
