part of 'main.dart';

class Splash extends StatelessWidget {
  const Splash({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        pic('splash', align: const Alignment(.1, 0)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.transparent, Colors.black45],
              stops: [0, .7, 1],
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, -.43),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              logo(96),
              gap(14),
              txt('西 藏 生 活 雷 达', 26, ink, true),
              gap(6),
              txt('现在，身边，真正能去的好去处', 15, ink),
            ],
          ),
        ),
        Align(
          alignment: const Alignment(0, .78),
          child: Transform.rotate(
            angle: -.08,
            child: brush('不是远方的游客，\n  而是今天生活的西藏。', 30, Colors.white),
          ),
        ),
      ],
    ),
  );
}

class Preferences extends StatefulWidget {
  final bool first;
  const Preferences({super.key, this.first = false});
  @override
  State<Preferences> createState() => _PreferencesState();
}

class _PreferencesState extends State<Preferences> {
  late String location, budget, role;
  late Set<String> picks;
  bool loaded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    final d = data(context);
    location = areas[d.area];
    budget = d.read('budget', '不限');
    role = d.read('role', '本地人');
    picks = d.list('picks').toSet();
    loaded = true;
  }

  void finish({bool skip = false}) {
    final d = data(context);
    if (!skip) {
      d.save('area', location);
      d.save('budget', budget);
      d.save('role', role);
      d.setList('picks', picks.toList());
    }
    d.save('ready', 'yes');
    if (!widget.first) back(context);
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: widget.first ? null : const Text('我的兴趣偏好'),
      actions: [
        if (widget.first)
          TextButton(
            onPressed: () => finish(skip: true),
            child: const Text('跳过'),
          ),
      ],
    ),
    body: ListView(
      padding: sides,
      children: [
        txt('让我们为你推荐\n更合适的西藏生活体验', 25, ink, true),
        gap(6),
        txt('拉萨试点 · 所有活动均为本机演示数据', 14, muted),
        gap(23),
        txt('你常在哪个区域？', 16, ink, true),
        gap(12),
        chips(areas, location, (v) => setState(() => location = v)),
        gap(22),
        txt('你感兴趣的内容？（可多选）', 16, ink, true),
        gap(12),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (var i = 0; i < interests.length; i++)
              tap(
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 11,
                  ),
                  decoration: box(
                    color: picks.contains(interests[i]) ? mint : soft,
                    r: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        const [
                          Icons.ramen_dining,
                          Icons.music_note,
                          Icons.landscape,
                          Icons.palette,
                          Icons.hiking,
                          Icons.camera_alt,
                          Icons.storefront,
                          Icons.dark_mode,
                          Icons.family_restroom,
                        ][i],
                        size: 21,
                        color: [orange, green, slate][i % 3],
                      ),
                      space(5),
                      txt(
                        interests[i],
                        13,
                        picks.contains(interests[i]) ? green : ink,
                      ),
                    ],
                  ),
                ),
                () => setState(() {
                  if (!picks.add(interests[i])) picks.remove(interests[i]);
                }),
              ),
          ],
        ),
        gap(22),
        txt('你的预算范围？', 16, ink, true),
        gap(12),
        chips(budgets, budget, (v) => setState(() => budget = v)),
        gap(22),
        txt('你是本地人还是游客？', 16, ink, true),
        gap(12),
        chips(['本地人', '游客'], role, (v) => setState(() => role = v)),
        gap(24),
      ],
    ),
    bottomNavigationBar: footer(
      primary(widget.first ? '开始探索西藏' : '保存偏好', finish),
    ),
  );
}

const quick = [
  '现在就能去',
  '今晚有什么',
  '这个周末',
  '一个人也行',
  '带孩子去',
  '50元以内',
  '附近的小店',
  '全部分类',
];
const quickIcons = [
  Icons.near_me_outlined,
  Icons.dark_mode_outlined,
  Icons.calendar_month_outlined,
  Icons.person_outline,
  Icons.child_care,
  Icons.account_balance_wallet_outlined,
  Icons.local_cafe_outlined,
  Icons.grid_view_rounded,
];
const pastel = [
  0xffffedbc,
  0xffe1e6fa,
  0xffffe3c3,
  0xffdcf3ea,
  0xffe4f0d7,
  0xffffdfd3,
  0xffd6f3e9,
  0xfff6f0df,
];

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int offset = 0;
  String group = '为你推荐';
  void open(int n) {
    final f = Filter(area: data(context).area);
    switch (n) {
      case 0:
        f.time = '现在';
      case 1:
        f.time = '今晚';
        f.day = 0;
      case 2:
        f.time = '本周末';
      case 3:
        f.solo = true;
      case 4:
        f.category = '亲子';
      case 5:
        f.price = 2;
      case 6:
        go(context, const Nearby());
        return;
    }
    go(context, Results(quick[n], f, showFilters: n == 7));
  }

  @override
  Widget build(BuildContext c) {
    final d = data(c);
    if (d.read('layout') == 'agenda') return const Agenda();
    final list = items
        .where((i) => i.available && (d.area == 0 || d.area == i.area))
        .where(
          (i) => switch (group) {
            '正在进行' => i.open,
            '快截止了' => i.status == group,
            '周末推荐' => i.dates.contains(1) || i.dates.contains(2),
            '本地人爱去' => i.area == 1,
            _ => true,
          },
        )
        .toList();
    final prefs = d.list('picks');
    int score(Item i) =>
        (prefs.any((p) => p.contains(i.category)) ? 4 : 0) +
        (Filter(price: budgets.indexOf(d.read('budget', '不限'))).accepts(i)
            ? 2
            : 0);
    list.sort((a, b) {
      final diff = score(b) - score(a);
      return diff == 0 ? items.indexOf(a) - items.indexOf(b) : diff;
    });
    final order = list.isEmpty
        ? list
        : [
            ...list.skip(offset % list.length),
            ...list.take(offset % list.length),
          ];
    final top = MediaQuery.paddingOf(c).top;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            SizedBox(
              height: top + 240,
              width: double.infinity,
              child: ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, .76, 1],
                ).createShader(r),
                blendMode: BlendMode.dstIn,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    pic('hero', align: const Alignment(0, .35)),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0x90fff9ec),
                            Color(0x77fff8ed),
                            Colors.transparent,
                          ],
                          stops: [0, .48, .8],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, top + 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      tap(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                txt(areas[d.area], 20, ink, true),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                            gap(2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.wb_sunny_rounded,
                                  color: Color(0xffed9a0c),
                                  size: 15,
                                ),
                                space(5),
                                txt('晴  12°C  ·  演示', 12, slate),
                              ],
                            ),
                          ],
                        ),
                        () => chooseArea(c),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: '搜索',
                        onPressed: () => go(c, const Search()),
                        icon: const Icon(Icons.search, size: 29),
                      ),
                    ],
                  ),
                  gap(15),
                  Transform.rotate(
                    angle: -.045,
                    alignment: Alignment.centerLeft,
                    child: brush('今天，\n去做点什么？', 40),
                  ),
                  gap(6),
                  txt('现在，身边，真正能去的好去处。', 14, slate),
                  gap(15),
                  tap(
                    Container(
                      height: 49,
                      padding: sides,
                      decoration: box(r: 28, lift: true),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: slate),
                          space(9),
                          Expanded(
                            child: txt(
                              '搜索 活动 / 小店 / 展览 / 路线…',
                              14,
                              muted,
                              false,
                              1,
                            ),
                          ),
                          IconButton(
                            tooltip: '地图附近',
                            onPressed: () => go(c, const Nearby()),
                            icon: const Icon(
                              Icons.map_outlined,
                              color: slate,
                              size: 23,
                            ),
                          ),
                        ],
                      ),
                    ),
                    () => go(c, const Search()),
                  ),
                ],
              ),
            ),
          ],
        ),
        gap(18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            spacing: 15,
            children: [
              for (var row = 0; row < 2; row++)
                Row(
                  children: [
                    for (int i = row * 4; i < row * 4 + 4; i++)
                      Expanded(
                        child: tap(
                          Column(
                            children: [
                              CircleAvatar(
                                radius: 23,
                                backgroundColor: Color(pastel[i]),
                                child: Icon(
                                  quickIcons[i],
                                  size: 27,
                                  color: ink,
                                ),
                              ),
                              gap(7),
                              FittedBox(child: txt(quick[i], 13, ink, true)),
                            ],
                          ),
                          () => open(i),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        gap(18),
        Padding(
          padding: sides,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  txt('为你推荐', 22, ink, true),
                  space(6),
                  const Icon(
                    Icons.auto_awesome_outlined,
                    size: 20,
                    color: orange,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => d.save('layout', 'agenda'),
                    tooltip: '按时间浏览',
                    icon: const Icon(
                      Icons.view_agenda_outlined,
                      size: 20,
                      color: muted,
                    ),
                  ),
                  tap(
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const Icon(Icons.refresh, size: 18, color: muted),
                          txt(' 换一换', 13, muted),
                        ],
                      ),
                    ),
                    () => setState(() => offset += list.length > 2 ? 2 : 1),
                  ),
                ],
              ),
              gap(10),
              if (order.isEmpty)
                empty(
                  '这个区域暂无匹配内容',
                  reset: () {
                    d.save('area', '拉萨');
                    setState(() => group = '为你推荐');
                  },
                ),
              for (int i = 0; i < order.length; i += 2) ...[
                if (i == 2) ...[
                  chips(
                    ['为你推荐', '正在进行', '周末推荐', '快截止了', '本地人爱去'],
                    group,
                    (s) => setState(() {
                      group = s;
                      offset = 0;
                    }),
                    scroll: true,
                  ),
                  gap(14),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: card(c, order[i], small: true)),
                    space(10),
                    Expanded(
                      child: i + 1 < order.length
                          ? card(c, order[i + 1], small: true)
                          : const SizedBox(),
                    ),
                  ],
                ),
                gap(15),
              ],
              if (order.length <= 2)
                chips(
                  ['为你推荐', '正在进行', '周末推荐', '快截止了', '本地人爱去'],
                  group,
                  (s) => setState(() => group = s),
                  scroll: true,
                ),
              gap(12),
              primary(
                '查看全部活动',
                () => go(c, Results('全部活动', Filter(area: d.area))),
                secondary: true,
              ),
              gap(26),
            ],
          ),
        ),
      ],
    );
  }
}

/// Alternate time-first layout from the second board.
class Agenda extends StatefulWidget {
  const Agenda({super.key});
  @override
  State<Agenda> createState() => _AgendaState();
}

class _AgendaState extends State<Agenda> {
  String choice = '今天';
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    const labels = {'现在': '正在进行', '今晚': '值得去', '本周末': '热门推荐', '快截止了': '别错过'};
    final rows = {
      for (final key in labels.keys) key: Filter(area: d.area, time: key),
    };
    final shown = choice == '今天' ? rows : {choice: rows[choice]!};
    // Give each time section its own lead story when several dates overlap.
    final featured = <Item>{};
    List<Item> selection(String key, Filter filter) {
      final matches = filter.results;
      if (choice != '今天' || matches.isEmpty) return matches;
      const leads = {
        '现在': 'music',
        '今晚': 'sunset',
        '本周末': 'cinema',
        '快截止了': 'craft',
      };
      final first = matches.where((v) => !featured.contains(v)).firstOrNull;
      final pick =
          matches
              .where((v) => v.id == leads[key] && !featured.contains(v))
              .firstOrNull ??
          first ??
          matches.first;
      featured.add(pick);
      return [pick];
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: pad,
        children: [
          Row(
            children: [
              tap(
                Row(
                  children: [
                    txt(areas[d.area], 20, ink, true),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
                () => chooseArea(c),
              ),
              const Spacer(),
              IconButton(
                tooltip: '切换推荐视图',
                icon: const Icon(Icons.grid_view_outlined),
                onPressed: () => d.save('layout', 'grid'),
              ),
              IconButton(
                tooltip: '搜索',
                icon: const Icon(Icons.search),
                onPressed: () => go(c, const Search()),
              ),
            ],
          ),
          gap(10),
          Row(
            spacing: 5,
            children: [
              for (final name in ['今天', '现在', '今晚', '本周末'])
                Expanded(
                  child: tap(
                    Container(
                      decoration: box(
                        color: name == choice ? green : soft,
                        r: 12,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Column(
                        children: [
                          txt(
                            name,
                            15,
                            name == choice ? Colors.white : ink,
                            true,
                          ),
                          gap(3),
                          txt(
                            name == '今天'
                                ? '3月15日'
                                : '${rows[name]!.results.length} 个去处',
                            11,
                            name == choice ? Colors.white : slate,
                          ),
                        ],
                      ),
                    ),
                    () => setState(() => choice = name),
                  ),
                ),
            ],
          ),
          gap(14),
          for (final entry in shown.entries) ...[
            Row(
              children: [
                pill(
                  entry.key,
                  bg: ['今晚', '快截止了'].contains(entry.key) ? orange : green,
                  fg: Colors.white,
                  bold: true,
                  size: 14,
                ),
                space(8),
                txt('· ${labels[entry.key]}', 16, ink, true),
                const Spacer(),
                TextButton(
                  onPressed: () => go(c, Results(entry.key, entry.value)),
                  child: const Text('查看更多'),
                ),
              ],
            ),
            gap(6),
            if (entry.value.results.isEmpty)
              Padding(padding: pad, child: txt('本区域暂无合适的活动', 14, muted)),
            for (final item in selection(entry.key, entry.value))
              card(
                c,
                item,
                compact: true,
                date: entry.key == '本周末'
                    ? item.dates.contains(1)
                          ? '明天'
                          : '周日'
                    : null,
              ),
            const Divider(height: 10, color: soft),
          ],
        ],
      ),
    );
  }
}
