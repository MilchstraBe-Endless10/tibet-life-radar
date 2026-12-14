part of 'main.dart';

class Search extends StatefulWidget {
  const Search({super.key});
  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  int batch = 0;
  void submit(String word) {
    final q = word.trim();
    if (q.isEmpty) return;
    final d = data(context);
    d.add('recent', q);
    go(context, Results(q, Filter(query: q, area: d.area)));
  }

  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final recent = d.list('recent');
    final words = [
      [
        '八廓街',
        '藏香',
        '日落',
        '音乐会',
        '布达拉宫',
        '摄影',
        '徒步',
        '咖啡',
        '市集',
        '夜校',
        '放映',
        '亲子',
      ],
      [
        '今晚免费',
        '无需预约',
        '一个人',
        '50元以内',
        '老城',
        '露台',
        '藏面',
        '公园',
        '胶片',
        '已满员',
        '待核实',
        '活动取消',
      ],
    ][batch];
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(c).top + 12,
              16,
              22,
            ),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/hero.webp'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [const BackButton(), txt('搜索', 26, ink, true)]),
                txt('发现西藏的更多可能', 15, slate),
                gap(20),
                Container(
                  decoration: box(r: 30, lift: true),
                  child: TextField(
                    onSubmitted: submit,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      filled: false,
                      prefixIcon: Icon(Icons.search),
                      hintText: '搜索活动 / 小店 / 地点 / 体验…',
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: pad,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                section(
                  '最近搜索',
                  action: recent.isEmpty ? null : '清空',
                  fn: () => d.setList('recent', []),
                ),
                gap(12),
                if (recent.isEmpty)
                  txt('还没有搜索记录', 14, muted)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final q in recent.take(8))
                        InputChip(
                          avatar: const Icon(Icons.history, size: 17),
                          label: txt(q, 13, slate, false, 1),
                          onPressed: () => submit(q),
                          onDeleted: () => d.toggle('recent', q),
                        ),
                    ],
                  ),
                gap(30),
                section(
                  '大家都在搜',
                  action: '换一批',
                  fn: () => setState(() => batch = 1 - batch),
                ),
                gap(10),
                Wrap(
                  spacing: 9,
                  runSpacing: 11,
                  children: [
                    for (int i = 0; i < words.length; i++)
                      tap(
                        pill(
                          words[i],
                          bg: Color(pastel[(i + 1) % 8]).withValues(alpha: .68),
                          size: 15,
                          x: 16,
                          y: 10,
                          radius: 24,
                        ),
                        () => submit(words[i]),
                      ),
                  ],
                ),
                gap(26),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              pic('hike', w: double.infinity, h: 252),
              Container(height: 252, color: Colors.black26),
              Transform.rotate(
                angle: -.1,
                child: brush('西藏的精彩\n    从搜索开始', 34, Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Results extends StatefulWidget {
  final String title;
  final Filter filter;
  final bool showFilters;
  const Results(this.title, this.filter, {super.key, this.showFilters = false});
  @override
  State<Results> createState() => _ResultsState();
}

class _ResultsState extends State<Results> {
  late Filter f = widget.filter;
  @override
  void initState() {
    super.initState();
    if (widget.showFilters)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) filters();
      });
  }

  void filters() async {
    var draft = f.copy();
    final result = await showModalBottomSheet<Filter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: paper,
      builder: (c) => StatefulBuilder(
        builder: (c, update) {
          Widget option(
            String title,
            List<String> names,
            String selected,
            ValueChanged<String> onSelect,
          ) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              gap(21),
              txt(title, 16, ink, true),
              gap(10),
              chips(names, selected, (s) => update(() => onSelect(s))),
            ],
          );
          return FractionallySizedBox(
            heightFactor: .94,
            child: Column(
              children: [
                Padding(
                  padding: sides,
                  child: Row(
                    children: [
                      Expanded(child: txt('筛选条件', 21, ink, true)),
                      IconButton(
                        onPressed: () => back(c),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: sides,
                    children: [
                      option('活动时间', times, draft.time, (v) {
                        draft.day = -1;
                        draft.time = v;
                      }),
                      option(
                        '价格区间',
                        budgets,
                        budgets[draft.price],
                        (v) => draft.price = budgets.indexOf(v),
                      ),
                      option(
                        '活动标签',
                        tags,
                        draft.category,
                        (v) => draft.category = v,
                      ),
                      option(
                        '距离范围',
                        distances,
                        distances[draft.distance],
                        (v) => draft.distance = distances.indexOf(v),
                      ),
                      option(
                        '生活区域',
                        areas,
                        areas[draft.area],
                        (v) => draft.area = areas.indexOf(v),
                      ),
                      gap(18),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: txt('无需预约 · 说走就走', 16, ink, true),
                        subtitle: txt('只看不需要提前预约的活动和地点', 13, muted),
                        value: draft.direct,
                        onChanged: (v) => update(() => draft.direct = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: txt('一个人也行', 16, ink, true),
                        value: draft.solo,
                        onChanged: (v) => update(() => draft.solo = v),
                      ),
                      gap(16),
                    ],
                  ),
                ),
                footer(
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: primary(
                          '重置',
                          () => update(() => draft = Filter(query: f.query)),
                          secondary: true,
                        ),
                      ),
                      space(12),
                      Expanded(
                        flex: 3,
                        child: primary(
                          '查看 ${draft.results.length} 个结果',
                          () => Navigator.pop(c, draft),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (result != null && mounted) setState(() => f = result);
  }

  @override
  Widget build(BuildContext c) {
    final night = f.time == '今晚';
    final all = f.results;
    if (night) {
      const ids = ['camera', 'sunset', 'cinema', 'craft'];
      int rank(Item i) => ids.contains(i.id) ? ids.indexOf(i.id) : 9;
      all.sort((a, b) => rank(a) - rank(b));
    }
    final title = f.query.isNotEmpty
        ? f.query
        : f.time == '不限'
        ? (f.day < 0
              ? (f.price == 2
                    ? '50元以内'
                    : f.solo
                    ? '一个人也行'
                    : f.category == '亲子'
                    ? '带孩子去'
                    : f.places
                    ? '附近的小店'
                    : '全部活动')
              : '${days[f.day]}的活动')
        : night
        ? (f.day > 0 ? '${days[f.day]}晚上' : '今晚有什么')
        : f.time == '本周末'
        ? '这个周末'
        : f.time == '现在'
        ? '现在就能去'
        : f.time;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              children: [
                pic(
                  night ? 'night' : 'hero',
                  h: MediaQuery.paddingOf(c).top + 161,
                  w: double.infinity,
                  align: const Alignment(0, -1),
                ),
                if (night)
                  Container(
                    height: MediaQuery.paddingOf(c).top + 161,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0x9907142b), Colors.transparent],
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.paddingOf(c).top + 2,
                    16,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          BackButton(color: night ? Colors.white : ink),
                          const Spacer(),
                          IconButton(
                            tooltip: '搜索',
                            onPressed: () => go(c, const Search()),
                            icon: Icon(
                              Icons.search,
                              color: night ? Colors.white : ink,
                            ),
                          ),
                          IconButton(
                            tooltip: '筛选条件',
                            onPressed: filters,
                            icon: Icon(
                              Icons.tune,
                              color: night ? Colors.white : ink,
                            ),
                          ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: brush(title, 37, night ? Colors.white : ink),
                      ),
                      gap(5),
                      txt(
                        night ? '不加班的晚上，也可以很有意思。' : '拉萨 · 找到适合你的好去处',
                        13,
                        night ? Colors.white : slate,
                      ),
                      gap(15),
                      Container(
                        decoration: box(color: paper, r: 14, lift: true),
                        child: Row(
                          children: [
                            for (int j = 0; j < 4; j++)
                              Expanded(
                                child: tap(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: box(
                                      color: f.day == j ? Colors.white : paper,
                                      lift: f.day == j,
                                      r: 12,
                                    ),
                                    child: Column(
                                      children: [
                                        txt(
                                          days[j],
                                          15,
                                          f.day == j ? green : ink,
                                          true,
                                        ),
                                        gap(3),
                                        txt(
                                          '3月${15 + j}日',
                                          12,
                                          f.day == j ? green : muted,
                                        ),
                                      ],
                                    ),
                                  ),
                                  () => setState(() {
                                    f.day = f.day == j ? -1 : j;
                                    if (!night) f.time = '不限';
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: pad,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: chips(
                          tags,
                          f.category,
                          (s) => setState(() => f.category = s),
                          scroll: true,
                        ),
                      ),
                      IconButton(
                        tooltip: '更多筛选',
                        onPressed: filters,
                        icon: const Icon(Icons.tune),
                      ),
                    ],
                  ),
                  gap(13),
                  if (all.isEmpty)
                    empty(
                      '没有找到相关结果',
                      reset: () => setState(() => f = Filter()),
                    ),
                  for (final i in all)
                    card(
                      c,
                      i,
                      date: f.day >= 0
                          ? days[f.day]
                          : f.time == '本周末' || f.time == '明天'
                          ? i.dates.contains(1)
                                ? '明天'
                                : '周日'
                          : null,
                    ),
                  txt('演示日历 · 3月15日 周五 18:45', 12, muted),
                  gap(30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Nearby extends StatefulWidget {
  final Item? focus;
  const Nearby({super.key, this.focus});
  @override
  State<Nearby> createState() => _NearbyState();
}

class _NearbyState extends State<Nearby> {
  late int radius = widget.focus == null ? 2 : 4;
  late Item? selected = widget.focus;
  bool map = true;
  @override
  Widget build(BuildContext c) {
    final list = (Filter()..distance = radius).results
      ..sort((a, b) => a.km.compareTo(b.km));
    if (selected != null && list.remove(selected)) list.insert(0, selected!);
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              flex: map ? 53 : 14,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  pic('map'),
                  if (map)
                    for (final (i, x, y) in [
                      (items[8], -.72, -.38),
                      (items[0], .64, .14),
                      (items[5], -.58, .48),
                      (
                        selected != null &&
                                ![
                                  items[8],
                                  items[0],
                                  items[5],
                                ].contains(selected)
                            ? selected!
                            : items[6],
                        .42,
                        .81,
                      ),
                    ])
                      Align(
                        alignment: Alignment(x, y),
                        child: tap(
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: box(
                              color: selected == i ? mint : Colors.white,
                              lift: true,
                              r: 25,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                avatar(i.id, 38),
                                space(6),
                                txt(
                                  i.title.split(' · ').first,
                                  12,
                                  green,
                                  true,
                                ),
                                space(6),
                              ],
                            ),
                          ),
                          () => setState(() {
                            selected = i;
                            radius = 4;
                          }),
                        ),
                      ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const BackButton(),
                          chips(
                            ['地图', '附近'],
                            map ? '地图' : '附近',
                            (v) => setState(() => map = v == '地图'),
                          ),
                          IconButton(
                            onPressed: () => go(c, const Search()),
                            icon: const Icon(Icons.search),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (map)
                    Positioned(
                      left: 12,
                      bottom: 7,
                      child: pill('示意地图 · 非实时定位', size: 11),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 47,
              child: Padding(
                padding: sides,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    gap(14),
                    txt('附近的好去处', 21, ink, true),
                    gap(12),
                    chips(
                      distances.sublist(1),
                      distances[radius],
                      (v) => setState(() {
                        radius = distances.indexOf(v);
                        selected = null;
                      }),
                      scroll: true,
                    ),
                    gap(15),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final i in list) card(c, i, compact: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
