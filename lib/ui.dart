part of 'main.dart';

const green = Color(0xff075736),
    ink = Color(0xff191d21),
    muted = Color(0xff716f6c),
    slate = Color(0xff3e4856),
    paper = Color(0xfffffbf4),
    soft = Color(0xfff4f1ea),
    orange = Color(0xffff6945),
    mint = Color(0xffe5f5e1);
const shadow = [
  BoxShadow(color: Color(0x120b1920), blurRadius: 16, offset: Offset(0, 4)),
];
const pad = EdgeInsets.all(16);
const sides = EdgeInsets.symmetric(horizontal: 16);
Widget gap(double h) => SizedBox(height: h);
Widget space(double w) => SizedBox(width: w);
Widget txt(
  String text, [
  double size = 14,
  Color color = ink,
  bool bold = false,
  int? lines,
]) => Text(
  text,
  maxLines: lines,
  overflow: lines == null ? null : TextOverflow.ellipsis,
  style: TextStyle(
    fontSize: size,
    color: color,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    height: 1.4,
  ),
);
Widget brush(String text, double size, [Color color = ink]) => Text(
  text,
  style: TextStyle(
    fontFamily: 'Brush',
    fontSize: size,
    height: 1.03,
    color: color,
  ),
);
Widget pic(
  String id, {
  double? w,
  double? h,
  double r = 0,
  Alignment align = Alignment.center,
}) => ClipRRect(
  borderRadius: BorderRadius.circular(r),
  child: Image.asset(
    'assets/$id.webp',
    width: w,
    height: h,
    fit: BoxFit.cover,
    alignment: align,
    excludeFromSemantics: true,
  ),
);
Widget logo(double size) => ClipRRect(
  borderRadius: BorderRadius.circular(size * .24),
  child: Image.asset('assets/logo.png', width: size, height: size),
);
BoxDecoration box({
  Color color = Colors.white,
  double r = 16,
  bool lift = false,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(r),
  boxShadow: lift ? shadow : null,
);
Widget tap(Widget child, VoidCallback fn, {String? label}) => Semantics(
  button: true,
  label: label,
  child: GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: fn,
    child: child,
  ),
);
Widget pill(
  String label, {
  Color bg = soft,
  Color fg = slate,
  double size = 12,
  bool bold = false,
  double x = 9,
  double y = 4,
  double radius = 8,
}) => Container(
  padding: EdgeInsets.symmetric(horizontal: x, vertical: y),
  decoration: box(color: bg, r: radius),
  child: txt(label, size, fg, bold, 1),
);
Widget line(
  IconData icon,
  String text, {
  Color color = muted,
  double size = 13,
}) => Row(
  children: [
    Icon(icon, size: size + 3, color: color),
    space(5),
    Expanded(child: txt(text, size, color, false, 1)),
  ],
);
Widget primary(String label, VoidCallback? fn, {bool secondary = false}) =>
    SizedBox(
      width: double.infinity,
      height: 49,
      child: FilledButton(
        onPressed: fn,
        style: FilledButton.styleFrom(
          backgroundColor: secondary ? soft : green,
          foregroundColor: secondary ? ink : Colors.white,
          padding: sides,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
Widget footer(Widget child) => Container(
  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
  decoration: const BoxDecoration(color: Colors.white, boxShadow: shadow),
  child: SafeArea(top: false, child: child),
);
void go(BuildContext c, Widget view) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => view));
void back(BuildContext c) => Navigator.pop(c);
void notice(BuildContext c, String message) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

Widget section(String label, {String? action, VoidCallback? fn}) => Row(
  children: [
    Expanded(child: txt(label, 20, ink, true)),
    if (action != null)
      tap(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: txt(action, 13, muted),
        ),
        fn!,
      ),
  ],
);
Widget chips(
  List<String> names,
  String selected,
  ValueChanged<String> choose, {
  bool scroll = false,
}) {
  final children = [
    for (final label in names)
      tap(
        pill(
          label,
          bg: selected == label ? green : soft,
          fg: selected == label ? Colors.white : slate,
          size: 14,
          x: 13,
          y: 8,
          radius: scroll ? 22 : 11,
          bold: selected == label,
        ),
        () => choose(label),
      ),
  ];
  return scroll
      ? SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 7, children: children),
        )
      : Wrap(spacing: 8, runSpacing: 10, children: children);
}

void sheet(BuildContext c, String title, Widget child) => showModalBottomSheet(
  context: c,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: paper,
  builder: (ctx) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        18,
        14,
        18,
        22 + MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: txt(title, 20, ink, true)),
              IconButton(
                onPressed: () => back(ctx),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          gap(12),
          child,
        ],
      ),
    ),
  ),
);
void chooseArea(BuildContext c) {
  final d = data(c);
  sheet(
    c,
    '选择生活区域',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        txt('拉萨试点 · 无需开启定位', 14, muted),
        gap(18),
        chips(areas, areas[d.area], (v) {
          d.save('area', v);
          back(c);
        }),
      ],
    ),
  );
}

Widget avatar(String id, [double size = 52]) => ClipOval(
  child: pic(
    id,
    w: size,
    h: size,
    align: id == 'camera' ? const Alignment(-.65, 0) : Alignment.center,
  ),
);
Widget heart(BuildContext c, Item i, {bool overlay = false}) {
  final d = data(c);
  final saved = d.has('saved', i.id);
  return IconButton(
    tooltip: saved ? '取消收藏' : '收藏活动',
    style: IconButton.styleFrom(
      backgroundColor: overlay ? Colors.black26 : null,
      minimumSize: const Size(36, 36),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.all(6),
    ),
    onPressed: () => d.toggle('saved', i.id),
    icon: Icon(
      saved ? Icons.favorite : Icons.favorite_border,
      color: saved
          ? orange
          : overlay
          ? Colors.white
          : slate,
      size: 22,
    ),
  );
}

Widget status(Item i, [String? date]) => pill(
  i.available && (date ?? i.date) != '今天' ? '即将开始' : i.status,
  bg: i.open
      ? green
      : i.available
      ? const Color(0xffe57d19)
      : muted,
  fg: Colors.white,
  bold: true,
  radius: 18,
);
Widget badges(Item i) => Wrap(
  spacing: 5,
  runSpacing: 4,
  children: [
    pill(
      i.fee,
      bg: i.price == 0 ? mint : const Color(0xffffeee2),
      fg: i.price == 0 ? green : const Color(0xffe84d1d),
      bold: true,
      x: 6,
    ),
    pill(i.book ? '需预约' : '无需预约', x: 6),
    pill(i.solo ? '一人也行' : '亲子', x: 6),
  ],
);
Widget empty(String title, {VoidCallback? reset}) => Center(
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.landscape_outlined,
          color: Color(0xffc2c6be),
          size: 68,
        ),
        gap(10),
        txt(title, 16, muted),
        if (reset != null)
          OutlinedButton(onPressed: reset, child: const Text('重置条件')),
      ],
    ),
  ),
);
Widget card(
  BuildContext c,
  Item i, {
  bool small = false,
  bool compact = false,
  String? date,
}) {
  final thumb = Stack(
    children: [
      pic(
        i.id,
        h: small
            ? 110
            : compact
            ? 99
            : 132,
        w: double.infinity,
        r: small ? 0 : 13,
      ),
      if (!compact) Positioned(top: 8, left: 7, child: status(i, date)),
      if (small)
        Positioned(right: 2, top: 1, child: heart(c, i, overlay: true)),
    ],
  );
  final info = Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (MediaQuery.textScalerOf(c).scale(16) > 18)
        txt(i.title, small ? 15 : 16, ink, true, 2)
      else
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: txt(i.title, small ? 15 : 16, ink, true, 1),
        ),
      gap(5),
      txt('${date ?? i.date}  ${i.time}', 12, muted, false, 1),
      gap(3),
      txt('${i.km} km · ${i.where}', 12, muted, false, 1),
      gap(8),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(children: [badges(i)]),
      ),
    ],
  );
  return tap(
    small
        ? Container(
            clipBehavior: Clip.antiAlias,
            decoration: box(lift: true, r: 13),
            child: Column(
              children: [
                thumb,
                Padding(padding: const EdgeInsets.all(9), child: info),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(flex: compact ? 31 : 41, child: thumb),
                    space(12),
                    Expanded(
                      flex: compact ? 69 : 59,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: info,
                      ),
                    ),
                  ],
                ),
                Positioned(top: 0, right: -5, child: heart(c, i)),
              ],
            ),
          ),
    () => go(c, Details(i, date: date)),
  );
}
