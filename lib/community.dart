part of 'main.dart';

const authors = ['扎西的镜头', '高原小阿曲', 'Lobsang', '山南小鹿'];
const faces = ['tashi', 'qumei', 'lobsang', 'deer'];
const stories = ['在拉萨的慢生活清单', '八廓街的日与夜', '适合新手的高原徒步路线', '藏地手艺人的一天'];
const covers = ['tenzin', 'girl', 'hike', 'artisan'];
const bodies = [
  '一早走到老城，先喝一杯甜茶。趁阳光还没照满街道，带上相机去找一扇漂亮的窗。等到傍晚，就去听听街角的吉他。',
  '白天是转经的街巷，晚上是热闹的市集。在这里，你可以看到拉萨人寻常的生活，也能和来自各地的朋友聊上几句。今天最喜欢的是巷子里那盏刚点亮的灯。',
  '周末和朋友沿着河边走了一段。我们一边拍照一边休息，最后在公园的长椅上等到了日落。分享几张路上的照片。',
  '老师把不同的香料分成一小碟一小碟摆在桌上。我们从闻香开始，学着和泥、搓条，才明白一支手工藏香要花多少耐心。',
];
Widget follow(Radar d, int j) {
  final on = d.has('follow', authors[j]);
  return tap(
    pill(
      on ? '已关注' : '关注',
      bg: on ? soft : green,
      fg: on ? slate : Colors.white,
      size: 13,
      x: 16,
      y: 6,
      radius: 20,
    ),
    () => d.toggle('follow', authors[j]),
  );
}

class Community extends StatefulWidget {
  const Community({super.key});
  @override
  State<Community> createState() => _CommunityState();
}

class _CommunityState extends State<Community> {
  String category = '全部';
  int start = 0;
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    const cats = ['全部', '旅行', '美食', '文化', '户外', '生活'];
    final ids = [for (int n = 0; n < 4; n++) (n + start) % 4]
        .where(
          (n) =>
              category == '全部' ||
              ['旅行 生活 美食', '文化 生活', '户外 旅行', '文化 美食'][n].contains(category),
        )
        .toList();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: pad,
        children: [
          Row(
            children: [
              brush('在地创作者', 31),
              const Spacer(),
              IconButton(
                tooltip: '搜索活动',
                onPressed: () => go(c, const Search()),
                icon: const Icon(Icons.search),
              ),
            ],
          ),
          txt('认识真实的西藏生活方式创作者', 14, muted),
          gap(19),
          chips(
            cats,
            category,
            (v) => setState(() => category = v),
            scroll: true,
          ),
          gap(22),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final j in ids)
                  SizedBox(
                    width: (MediaQuery.sizeOf(c).width - 32) / 4 < 82
                        ? 82
                        : (MediaQuery.sizeOf(c).width - 32) / 4,
                    child: Column(
                      children: [
                        tap(avatar(faces[j], 64), () => go(c, Story(j))),
                        gap(10),
                        txt(authors[j], 14, ink, true),
                        txt(
                          '${['10.2', '8.6', '6.3', '4.1'][j]}万粉丝',
                          12,
                          muted,
                        ),
                        gap(10),
                        follow(d, j),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          gap(22),
          section(
            '推荐内容',
            action: ids.length > 1 ? '换一批' : null,
            fn: () => setState(() => start = (start + 1) % 4),
          ),
          gap(8),
          Wrap(
            spacing: 9,
            runSpacing: 16,
            children: [
              for (final j in ids)
                SizedBox(
                  width: (MediaQuery.sizeOf(c).width - 42) / 2,
                  child: Column(
                    children: [
                      tap(
                        Stack(
                          alignment: Alignment.bottomLeft,
                          children: [
                            pic(
                              covers[j],
                              w: double.infinity,
                              h: (MediaQuery.sizeOf(c).width * .40).clamp(
                                130,
                                190,
                              ),
                              r: 13,
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(9, 28, 9, 12),
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(13),
                                ),
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black87],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                              child: txt(stories[j], 15, Colors.white, true, 2),
                            ),
                          ],
                        ),
                        () => go(c, Story(j)),
                      ),
                      gap(9),
                      Row(
                        children: [
                          avatar(faces[j], 26),
                          space(5),
                          Expanded(child: txt(authors[j], 12, ink, false, 1)),
                          like(d, j),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
          gap(30),
        ],
      ),
    );
  }
}

Widget like(Radar d, int j) {
  final on = d.has('like', stories[j]);
  return tap(
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          on ? Icons.favorite : Icons.favorite_border,
          color: on ? orange : slate,
          size: 19,
        ),
        space(3),
        txt('${[326, 518, 421, 289][j] + (on ? 1 : 0)}', 12, slate),
      ],
    ),
    () => d.toggle('like', stories[j]),
  );
}

class Story extends StatelessWidget {
  final int j;
  const Story(this.j, {super.key});
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final key = 'reply$j';
    final replies = d.list(key);
    void reply() {
      String message = '';
      sheet(
        c,
        '写下评论',
        Column(
          children: [
            TextField(
              maxLength: 160,
              autofocus: true,
              onChanged: (v) => message = v.trim(),
              decoration: const InputDecoration(hintText: '说点什么吧…'),
            ),
            gap(12),
            primary('保存到本机', () {
              if (message.isEmpty) return;
              d.add(key, message);
              back(c);
            }),
          ],
        ),
      );
    }

    final images = [covers[j], 'market', 'night'];
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              tap(
                pic(covers[j], w: double.infinity, h: 300),
                () => gallery(c, images, 0),
              ),
              SafeArea(
                child: Row(
                  children: [
                    const BackButton(color: Colors.white),
                    const Spacer(),
                    IconButton(
                      onPressed: () => copyText(c, stories[j]),
                      icon: const Icon(Icons.ios_share, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: pad,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    avatar(faces[j]),
                    space(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          txt(authors[j], 16, ink, true),
                          txt('在拉萨，记录身边的人与事', 12, muted),
                        ],
                      ),
                    ),
                    follow(d, j),
                  ],
                ),
                gap(20),
                txt(stories[j], 21, ink, true),
                gap(10),
                Text(
                  bodies[j],
                  style: const TextStyle(fontSize: 16, height: 1.68),
                ),
                gap(18),
                line(
                  Icons.location_on,
                  '拉萨 · ${j == 2 ? '拉萨河畔' : '八廓街'}    3月16日 18:30',
                ),
                gap(12),
                Row(
                  spacing: 6,
                  children: [
                    for (int k = 0; k < 3; k++)
                      Expanded(
                        child: tap(
                          pic(images[k], h: 86, r: 10),
                          () => gallery(c, images, k),
                        ),
                      ),
                  ],
                ),
                gap(14),
                Wrap(
                  spacing: 8,
                  children: [pill('# 拉萨生活'), pill('# 摄影'), pill('# 老城')],
                ),
                gap(20),
                txt('共 ${replies.length + 2} 条评论', 17, ink, true),
                gap(10),
                for (final (user, msg, photo) in [
                  for (var v in replies)
                    (d.read('name', 'Tenzin'), v, 'tenzin'),
                  ('丹增', '很喜欢这组照片！每次来都有不同的感受。', 'lobsang'),
                  ('小鹿在路上', '傍晚的光线太好看了。', 'deer'),
                ])
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: avatar(photo, 34),
                    title: txt(user, 13, muted),
                    subtitle: txt(msg, 15),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: footer(
        Row(
          children: [
            Expanded(
              child: tap(
                pill('说点什么吧…', size: 14, x: 16, y: 12, radius: 30),
                reply,
              ),
            ),
            space(12),
            like(d, j),
            IconButton(
              tooltip: '收藏内容',
              icon: Icon(
                d.has('posts', stories[j])
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
              onPressed: () => d.toggle('posts', stories[j]),
            ),
            IconButton(
              tooltip: '分享',
              onPressed: () => copyText(c, stories[j]),
              icon: const Icon(Icons.ios_share),
            ),
          ],
        ),
      ),
    );
  }
}

class Saved extends StatefulWidget {
  const Saved({super.key});
  @override
  State<Saved> createState() => _SavedState();
}

class _SavedState extends State<Saved> {
  String type = '活动';
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final saved = items.where(
      (i) => d.has('saved', i.id) && i.place == (type == '地点'),
    );
    final children = <Widget>[
      if (type == '内容')
        for (final title in d.list('posts'))
          ListTile(
            leading: avatar(covers[stories.indexOf(title)]),
            title: txt(title, 16, ink, true),
            onTap: () => go(c, Story(stories.indexOf(title))),
          )
      else if (type == '路线')
        for (final route in d.list('routes'))
          Container(
            padding: pad,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: box(lift: true),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: txt('拉萨小行程', 17, ink, true)),
                    IconButton(
                      tooltip: '移除路线',
                      onPressed: () => d.toggle('routes', route),
                      icon: const Icon(Icons.bookmark, color: green),
                    ),
                  ],
                ),
                for (final key in route.substring(3).split(','))
                  card(
                    c,
                    items.firstWhere((i) => i.id == key.split('@').first),
                    compact: true,
                    date: key.split('@').last,
                  ),
              ],
            ),
          )
      else
        for (final i in saved) card(c, i, compact: true),
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: pad,
        children: [
          section('我的收藏', action: '小行程', fn: () => go(c, const Plan())),
          gap(18),
          chips(
            ['活动', '地点', '路线', '内容'],
            type,
            (v) => setState(() => type = v),
          ),
          gap(22),
          if (children.isEmpty) ...[
            empty('还没有收藏$type'),
            primary(
              type == '路线'
                  ? '查看小行程'
                  : type == '内容'
                  ? '浏览创作者'
                  : '去发现$type',
              () => go(
                c,
                type == '路线'
                    ? const Plan()
                    : type == '内容'
                    ? const Community()
                    : Results('全部$type', Filter()..places = type == '地点'),
              ),
            ),
          ] else
            ...children,
        ],
      ),
    );
  }
}
