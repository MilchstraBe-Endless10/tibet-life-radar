part of 'main.dart';

class Publish extends StatefulWidget {
  const Publish({super.key});
  @override
  State<Publish> createState() => _PublishState();
}

class _PublishState extends State<Publish> {
  final form = GlobalKey<FormState>();
  final fields = ['活动名称', '主办方', '日期与时间', '地点', '费用与预约要求', '信息来源', '活动介绍'];
  final values = <String, String>{};
  bool agreed = false;
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    return Scaffold(
      appBar: AppBar(
        title: const Text('发布活动'),
        actions: [
          TextButton(
            onPressed: () => go(c, const Records()),
            child: const Text('我的发布'),
          ),
        ],
      ),
      body: Form(
        key: form,
        child: SingleChildScrollView(
          padding: pad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              txt('分享身边的好去处', 23, ink, true),
              gap(8),
              txt('演示模式 · 提交后仅在本机模拟待审核状态，不对外公开。', 14, muted),
              gap(16),
              for (final name in fields) ...[
                TextFormField(
                  decoration: InputDecoration(labelText: name),
                  maxLines: name == '活动介绍' ? 3 : 1,
                  maxLength: name == '活动介绍' ? 500 : 80,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? '请填写$name' : null,
                  onSaved: (v) => values[name] = v!.trim(),
                ),
                gap(8),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: agreed,
                title: txt('我有权分享以上信息，内容不含他人隐私。'),
                onChanged: (v) => setState(() => agreed = v!),
              ),
              gap(12),
              primary('提交审核（本机）', () {
                if (!form.currentState!.validate()) return;
                if (!agreed) {
                  notice(c, '请先确认内容授权');
                  return;
                }
                form.currentState!.save();
                d.add('drafts', jsonEncode(values));
                Navigator.pushReplacement(
                  c,
                  MaterialPageRoute(builder: (_) => const Records()),
                );
              }),
              gap(28),
            ],
          ),
        ),
      ),
    );
  }
}

class Records extends StatelessWidget {
  final bool reports;
  const Records({super.key, this.reports = false});
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final values = d.list(reports ? 'feedback' : 'drafts');
    return Scaffold(
      appBar: AppBar(title: Text(reports ? '帮助与反馈' : '我的发布')),
      body: ListView(
        padding: pad,
        children: [
          txt('记录仅保存在这台设备上，未向外部发送。', 14, muted),
          gap(20),
          if (values.isEmpty) empty('暂无记录'),
          for (final entry in values)
            Container(
              padding: pad,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: box(lift: true),
              child: reports
                  ? txt(entry, 15)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        pill('待审核 · 演示', bg: mint, fg: green),
                        gap(10),
                        for (final v in (jsonDecode(entry) as Map).entries)
                          txt('${v.key} · ${v.value}', 15),
                        TextButton(
                          onPressed: () => d.toggle('drafts', entry),
                          child: const Text('撤下活动'),
                        ),
                      ],
                    ),
            ),
          if (reports) primary('新增反馈', () => feedback(c, '使用体验')),
        ],
      ),
    );
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext c) {
    final d = data(c);
    final name = d.read('name', 'Tenzin');
    final about = d.read('bio', '在拉萨的生活探索者');
    final picks = d.list('picks');
    void edit() {
      var n = name, b = about;
      sheet(
        c,
        '编辑资料',
        Column(
          children: [
            TextFormField(
              initialValue: n,
              maxLength: 16,
              decoration: const InputDecoration(labelText: '昵称'),
              onChanged: (v) => n = v.trim(),
            ),
            TextFormField(
              initialValue: b,
              maxLength: 40,
              decoration: const InputDecoration(labelText: '个人简介'),
              onChanged: (v) => b = v.trim(),
            ),
            gap(12),
            primary('保存', () {
              if (n.isEmpty) {
                notice(c, '请填写昵称');
                return;
              }
              d.save('name', n);
              d.save('bio', b);
              back(c);
            }),
          ],
        ),
      );
    }

    void subscriptions() => sheet(
      c,
      '通知设置',
      StatefulBuilder(
        builder: (ctx, update) => Column(
          children: [
            for (final item in ['免费活动', '亲子活动', '夜校 / 兴趣课程', '市集 / 文创活动'])
              SwitchListTile(
                title: Text(item),
                value: d.has('reminders', item),
                onChanged: (_) => update(() => d.toggle('reminders', item)),
              ),
            txt('只保存订阅偏好，演示版不会发送系统通知。', 13, muted),
          ],
        ),
      ),
    );
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            pic('hike', w: double.infinity, h: 232),
            Container(height: 232, color: Colors.black38),
            Positioned(
              left: 16,
              right: 16,
              bottom: 44,
              child: Row(
                children: [
                  avatar('camera', 75),
                  space(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        txt(name, 24, Colors.white, true, 1),
                        gap(5),
                        txt(about, 13, Colors.white, false, 2),
                      ],
                    ),
                  ),
                  tap(
                    pill(
                      '编辑资料',
                      bg: Colors.black38,
                      fg: Colors.white,
                      y: 8,
                      radius: 18,
                    ),
                    edit,
                  ),
                ],
              ),
            ),
          ],
        ),
        Container(
          padding: pad,
          decoration: box(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (k, label) in [
                ('drafts', '发布'),
                ('saved', '收藏'),
                ('like', '获赞动态'),
                ('follow', '关注'),
              ])
                tap(
                  Column(
                    children: [
                      txt(
                        '${d.list(k).length + (k == 'saved' ? d.list("routes").length + d.list("posts").length : 0)}',
                        19,
                        ink,
                        true,
                      ),
                      txt(k == 'like' ? '点赞' : label, 13, muted),
                    ],
                  ),
                  () {
                    if (k == 'drafts') {
                      go(c, const Records());
                      return;
                    }
                    if (k == 'saved') {
                      go(c, const Scaffold(body: Saved()));
                      return;
                    }
                    sheet(
                      c,
                      k == 'like' ? '我的点赞' : '我的关注',
                      Column(
                        children: [
                          if (d.list(k).isEmpty) txt('还没有记录'),
                          for (final s in d.list(k))
                            ListTile(
                              title: Text(s),
                              onTap: () => go(
                                c,
                                Story(
                                  (k == 'like' ? stories : authors).indexOf(s),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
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
                '我的兴趣偏好',
                action: '编辑',
                fn: () => go(c, const Preferences()),
              ),
              gap(9),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (int j = 0; j < picks.length; j++)
                    pill(
                      picks[j],
                      bg: Color(pastel[(j + 3) % 8]),
                      size: 14,
                      x: 15,
                      y: 8,
                      radius: 22,
                    ),
                  tap(
                    pill('＋ 添加', size: 14, x: 14, y: 8, radius: 22),
                    () => go(c, const Preferences()),
                  ),
                ],
              ),
              gap(19),
              Container(
                padding: pad,
                decoration: box(color: const Color(0xfffaf6eb)),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      txt('别让我错过', 20, ink, true),
                      gap(4),
                      txt('订阅你感兴趣的内容，仅保存本机偏好。', 13, muted),
                      gap(9),
                      for (final (key, icon, color, sub) in [
                        (
                          '免费活动',
                          Icons.local_activity_outlined,
                          Colors.amber,
                          '免费展览、放映和公益活动',
                        ),
                        ('亲子活动', Icons.family_restroom, orange, '亲子课堂、家庭友好活动'),
                        (
                          '夜校 / 兴趣课程',
                          Icons.palette_outlined,
                          Colors.purple,
                          '摄影、手作、音乐和运动',
                        ),
                        (
                          '市集 / 文创活动',
                          Icons.storefront,
                          Colors.deepOrange,
                          '创意手作、周末集市',
                        ),
                      ])
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(icon, color: color),
                          title: txt(key, 16, ink, true),
                          subtitle: txt(sub, 12, muted),
                          value: d.has('reminders', key),
                          onChanged: (_) => d.toggle('reminders', key),
                        ),
                    ],
                  ),
                ),
              ),
              gap(10),
              for (final (label, icon, fn) in <(String, IconData, VoidCallback)>[
                ('我的小行程', Icons.route_outlined, () => go(c, const Plan())),
                ('通知设置', Icons.notifications_none, subscriptions),
                (
                  '帮助与反馈',
                  Icons.help_outline,
                  () => go(c, const Records(reports: true)),
                ),
                (
                  '关于西藏生活雷达',
                  Icons.info_outline,
                  () => sheet(
                    c,
                    '关于西藏生活雷达',
                    Column(
                      children: [
                        logo(78),
                        gap(13),
                        txt('西藏生活雷达  0.1.0', 19, ink, true),
                        gap(14),
                        txt(
                          '拉萨试点演示版。活动、商户、天气、地图、人物和评论均为样例，图片为生成素材。所有偏好、收藏和填写内容仅存本机，不会自动定位或上传。分享功能将摘要复制到系统剪贴板。',
                          15,
                          slate,
                        ),
                        gap(18),
                        TextButton(
                          onPressed: () => showLicensePage(
                            context: c,
                            applicationName: '西藏生活雷达',
                          ),
                          child: const Text('开源许可'),
                        ),
                      ],
                    ),
                  ),
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon),
                  title: Text(label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: fn,
                ),
              gap(18),
            ],
          ),
        ),
      ],
    );
  }
}
