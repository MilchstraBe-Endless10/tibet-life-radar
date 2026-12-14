part of 'main.dart';

void copyText(BuildContext c, String value) async {
  await Clipboard.setData(ClipboardData(text: '西藏生活雷达 · 演示内容\n$value'));
  if (c.mounted) notice(c, '已复制，可粘贴分享');
}

void feedback(BuildContext c, String title) {
  var reason = '时间不正确', message = '';
  final d = data(c);
  sheet(
    c,
    '快速反馈',
    StatefulBuilder(
      builder: (context, update) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          txt(title, 16, ink, true),
          gap(15),
          chips(
            ['时间不正确', '地点有误', '内容不属实', '已取消 / 已结束', '其他问题'],
            reason,
            (v) => update(() => reason = v),
          ),
          gap(18),
          TextField(
            maxLength: 150,
            maxLines: 3,
            onChanged: (v) => message = v.trim(),
            decoration: const InputDecoration(hintText: '补充说明（选填）'),
          ),
          txt('仅保存到本机，未发送给主办方。', 13, muted),
          gap(12),
          primary('保存反馈', () {
            d.add('feedback', '$title · $reason\n$message');
            back(c);
            notice(c, '已保存至「我的 → 帮助与反馈」');
          }),
        ],
      ),
    ),
  );
}

void gallery(BuildContext c, List<String> pics, int initial) {
  showDialog(
    context: c,
    useSafeArea: false,
    builder: (ctx) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          PageView(
            controller: PageController(initialPage: initial),
            children: [
              for (final id in pics)
                InteractiveViewer(
                  child: Center(child: Image.asset('assets/$id.webp')),
                ),
            ],
          ),
          SafeArea(
            child: CloseButton(color: Colors.white, onPressed: () => back(ctx)),
          ),
        ],
      ),
    ),
  );
}

class Details extends StatelessWidget {
  final Item i;
  final String? date;
  const Details(this.i, {super.key, this.date});
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final day = date ?? i.date;
    final key = '${i.id}@$day';
    final joined = d.has('plan', key);
    final saved = d.has('saved', i.id);
    final pics = [
      i.id,
      if (i.id == 'music') ...['guitar', 'crowd'],
      if (i.id == 'craft') ...['artisan', 'buttertea'],
      if (i.place) ...['buttertea', 'palace'],
      if (i.id != 'market') 'market',
      'night',
      if (i.id != 'palace') 'palace',
      'sunset',
    ].toSet().toList();
    final source = i.place
        ? i.title
        : i.id == 'music'
        ? '八廓街文化协会'
        : i.where + '活动组';
    void share() => copyText(
      c,
      '${i.title} · $day ${i.time}\n${i.where} · ${i.fee} · ${i.book ? '需预约' : '无需预约'}',
    );
    void route() => go(c, Nearby(focus: i));
    void original() => sheet(
      c,
      '原始公告 · 演示',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          txt(source, 19, ink, true),
          gap(12),
          txt(
            '${i.title}\n3月${i.dates.map((e) => 15 + e).join("、")}日  ${i.time}\n${i.where} · ${i.fee}\n${i.book ? '需预约，名额请向主办方确认。' : '无需预约。'}\n\n${i.description}',
            16,
          ),
          gap(16),
          txt('示例公告，非真实发布。无外部原文链接。', 14, muted),
        ],
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              children: [
                tap(
                  pic(
                    i.id,
                    w: double.infinity,
                    h: MediaQuery.sizeOf(c).width.clamp(312, 520) * .715,
                  ),
                  () => gallery(c, pics, 0),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => back(c),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        ),
                        const Spacer(),
                        heart(c, i, overlay: true),
                        space(8),
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: share,
                          icon: const Icon(Icons.ios_share, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 24,
                    decoration: const BoxDecoration(
                      color: paper,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                    ),
                  ),
                ),
                Positioned(bottom: 14, left: 18, child: status(i, day)),
                Positioned(
                  right: 17,
                  bottom: 36,
                  child: pill(
                    '1 / ${pics.length}',
                    bg: Colors.black54,
                    fg: Colors.white,
                  ),
                ),
              ],
            ),
            Padding(
              padding: sides,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  gap(8),
                  Row(
                    children: [
                      Expanded(child: txt(i.title, 25, ink, true)),
                      if (i.place)
                        pill(
                          '★ 4.8',
                          bg: const Color(0xffffefd9),
                          fg: const Color(0xffcd6700),
                          size: 17,
                        ),
                    ],
                  ),
                  gap(6),
                  txt(
                    i.place
                        ? '老城里的慢时光，留给一杯热茶。'
                        : i.id == 'music'
                        ? '在歌声里，遇见更真实的拉萨。'
                        : '${i.category} · ${areas[i.area]}',
                    15,
                    muted,
                  ),
                  gap(14),
                  if (!i.available) ...[
                    Container(
                      width: double.infinity,
                      padding: pad,
                      decoration: box(color: const Color(0xffffecdd)),
                      child: txt(
                        {
                              '已满员': '报名人数已达上限，请查看其他活动。',
                              '活动取消': '主办方已取消本次活动。',
                            }[i.status] ??
                            '信息待核实，请联系主办方确认。',
                        15,
                        ink,
                        true,
                      ),
                    ),
                    gap(12),
                  ],
                  Container(
                    padding: pad,
                    decoration: box(lift: true),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(
                          Icons.calendar_today_outlined,
                          '$day  ${i.time}',
                          size: 16,
                          color: ink,
                        ),
                        gap(8),
                        Row(
                          children: [
                            Expanded(
                              child: line(
                                Icons.location_on_outlined,
                                i.where,
                                size: 15,
                                color: ink,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: route,
                              icon: const Icon(Icons.near_me, size: 17),
                              label: const Text('查看地图'),
                            ),
                          ],
                        ),
                        txt(
                          '距你 ${i.km} km · 步行约 ${(i.km * 14).round()} 分钟（示意）',
                          13,
                          muted,
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(child: badges(i)),
                            pill(i.category, bg: mint, fg: green),
                          ],
                        ),
                      ],
                    ),
                  ),
                  gap(20),
                  txt(i.place ? '为什么推荐' : '活动介绍', 19, ink, true),
                  gap(9),
                  Text(
                    i.description,
                    style: const TextStyle(
                      height: 1.7,
                      fontSize: 15,
                      color: slate,
                    ),
                  ),
                  gap(12),
                  Row(
                    spacing: 6,
                    children: [
                      for (int n = 0; n < 3; n++)
                        Expanded(
                          child: tap(
                            pic(pics[n], h: 86, r: 10),
                            () => gallery(c, pics, n),
                          ),
                        ),
                    ],
                  ),
                  gap(18),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: ListTile(
                      onTap: original,
                      leading: avatar('hike', 40),
                      title: txt(source, 15, ink, true),
                      subtitle: txt('示例来源 · 3月15日 17:30 更新', 12, muted),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                  gap(8),
                  txt(
                    i.available
                        ? '演示数据 · 名额及开放情况请联系主办方确认。'
                        : '演示数据 · ${i.status}',
                    13,
                    muted,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.chat_outlined),
                    title: txt('发现信息有误？', 15, ink, true),
                    subtitle: txt('时间、地点或内容不准确', 13, muted),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => feedback(c, i.title),
                  ),
                  gap(22),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: footer(
          Row(
            children: [
              for (final (icon, label, fn)
                  in <(IconData, String, VoidCallback)>[
                    (
                      saved ? Icons.favorite : Icons.favorite_border,
                      '收藏',
                      () => d.toggle('saved', i.id),
                    ),
                    (Icons.ios_share, '分享', share),
                    (Icons.chat_bubble_outline, '咨询', original),
                  ])
                tap(
                  SizedBox(
                    width: 50,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          color: icon == Icons.favorite ? orange : slate,
                        ),
                        txt(label, 12),
                      ],
                    ),
                  ),
                  fn,
                ),
              space(8),
              Expanded(
                child: primary(
                  !i.available
                      ? '查看相似活动'
                      : joined
                      ? '查看小行程'
                      : '加入小行程',
                  () {
                    if (!i.available) {
                      go(c, Results('相似活动', Filter(category: i.category)));
                      return;
                    }
                    if (!joined) {
                      d.toggle('plan', key);
                      notice(c, '已加入小行程，未向主办方报名');
                    }
                    go(c, Plan(day));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Plan extends StatelessWidget {
  final String? day;
  const Plan([this.day]);
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final selected =
        [
          for (final plan in d.list('plan'))
            for (final i in items)
              if (plan.startsWith('${i.id}@')) (i, plan.split('@').last),
        ]..sort((a, b) {
          final cmp = days.indexOf(a.$2) - days.indexOf(b.$2);
          return cmp == 0 ? a.$1.time.compareTo(b.$1.time) : cmp;
        });
    final route = '路线:' + selected.map((v) => '${v.$1.id}@${v.$2}').join(',');
    return Scaffold(
      appBar: AppBar(
        title: Text(day == '今天' ? '今日小行程' : '我的小行程'),
        actions: [
          if (selected.isNotEmpty)
            IconButton(
              tooltip: '收藏路线',
              icon: Icon(
                d.has('routes', route) ? Icons.bookmark : Icons.bookmark_border,
              ),
              onPressed: () => d.toggle('routes', route),
            ),
        ],
      ),
      body: ListView(
        padding: pad,
        children: [
          txt('行程只保存在本机，加入行程不会自动报名。', 14, muted),
          gap(18),
          if (selected.isEmpty) empty('还没有安排，去看看今晚有什么吧'),
          for (final (i, whichDay) in selected) ...[
            Container(
              decoration: box(lift: true),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  card(c, i, compact: true, date: whichDay),
                  Row(
                    children: [
                      Expanded(
                        child: line(
                          Icons.directions_walk,
                          '步行约 ${(14 * i.km).round()} 分钟 · 示意',
                        ),
                      ),
                      TextButton(
                        onPressed: () => d.toggle('plan', '${i.id}@$whichDay'),
                        child: const Text('移出行程'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            gap(12),
          ],
          if (selected.isNotEmpty) ...[
            tap(
              Stack(
                alignment: Alignment.center,
                children: [
                  pic('map', h: 195, w: double.infinity, r: 18),
                  pill(
                    '在地图中查看',
                    bg: green,
                    fg: Colors.white,
                    size: 15,
                    x: 18,
                    y: 10,
                    radius: 22,
                  ),
                ],
              ),
              () => go(c, Nearby(focus: selected.first.$1)),
            ),
            gap(18),
            txt('行程小贴士', 19, ink, true),
            gap(8),
            txt('出发前确认当日开放时间与预约要求，记得为两站之间的路程留出时间。', 15, slate),
            gap(22),
          ],
          primary('继续添加活动', () => go(c, Results('全部活动', Filter()))),
        ],
      ),
    );
  }
}
