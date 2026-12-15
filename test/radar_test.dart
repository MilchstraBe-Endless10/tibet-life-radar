import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tibet_life_radar/main.dart';
import 'package:tibet_life_radar/catalog.dart';

const capture = bool.fromEnvironment('CAPTURE');
Future<void> loadFonts() async {
  Future<ByteData> bytes(String filename) async =>
      ByteData.sublistView(File(filename).readAsBytesSync());
  for (final name in [
    'Roboto',
    'Ahem',
    'sans-serif',
    'Roboto_400',
    'Roboto_700',
  ]) {
    await (FontLoader(name)
          ..addFont(bytes('../toolchain/Regular.otf'))
          ..addFont(bytes('../toolchain/Bold.otf')))
        .load();
  }
  await (FontLoader('Brush')..addFont(bytes('assets/MaShanZheng.ttf'))).load();
  await (FontLoader('MaterialIcons')..addFont(
        bytes(
          '../toolchain/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      ))
      .load();
}

void main() {
  test('可参与列表排除异常，按日期、价格和区域组合筛选', () {
    expect(Filter().results.every((i) => i.available), true);
    expect(Filter(time: '现在').results.every((i) => i.open), true);
    expect(Filter(query: '今晚免费').results.map((i) => i.id), contains('music'));
    expect(
      Filter(
        time: '本周末',
        area: 2,
        price: 1,
        solo: true,
      ).results.map((i) => i.id),
      isNot(contains('hike')),
    );
    expect(Filter(query: '已满员').results.single.available, false);
  });
  // Logical pixels. The last three match the compact, unfolded and tablet AVDs.
  for (final (width, height) in [
    (390, 844),
    (320, 700),
    (360, 640),
    (841, 701),
    (1280, 800),
  ]) {
    testWidgets('探索、筛选、行程、收藏和社区 $width', (t) async {
      t.view.physicalSize = Size(width.toDouble(), height.toDouble());
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      if (capture) await t.runAsync(loadFonts);
      SharedPreferences.setMockInitialValues({});
      final store = Radar(await SharedPreferences.getInstance());
      final root = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: root, child: RadarApp(store)));
      Future<void> check(String name) async {
        await t.pumpAndSettle();
        if (capture && width == 390) {
          await t.runAsync(() async {
            await Future.delayed(const Duration(milliseconds: 220));
          });
          await t.pumpAndSettle();
          await t.runAsync(() async {
            final boundary =
                root.currentContext!.findRenderObject()
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            final b = await image.toByteData(format: ui.ImageByteFormat.png);
            await File('../预览/$name.png').writeAsBytes(b!.buffer.asUint8List());
            image.dispose();
          });
        }
        expect(t.takeException(), isNull, reason: name);
      }

      Future<void> click(String text) async {
        final f = find.text(text).first;
        if (f.hitTestable().evaluate().isEmpty) {
          await Scrollable.ensureVisible(t.element(f), alignment: .5);
          await t.pumpAndSettle();
        }
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> pop() async {
        Navigator.of(t.element(find.byType(Scaffold).last)).pop();
        await t.pumpAndSettle();
      }

      await check('01-splash');
      await t.pump(const Duration(seconds: 2));
      await check('02-preferences');
      await click('开始探索西藏');
      await check('03-home');
      await t.tap(find.byTooltip('按时间浏览'));
      await check('16-agenda');
      await t.tap(find.byTooltip('切换推荐视图'));
      await t.pumpAndSettle();
      await click('今晚有什么');
      await check('04-tonight');
      await t.tap(find.byTooltip('筛选条件'));
      await check('05-filter');
      await t.tap(find.text('免费').hitTestable().last);
      await t.pumpAndSettle();
      await t.tap(find.textContaining('个结果'));
      await t.pumpAndSettle();
      expect(find.text('藏香手作体验'), findsNothing);
      await pop();
      await click('八廓街 · 街头音乐会');
      await check('06-music');
      await t.tap(find.byTooltip('收藏活动').first);
      await t.pumpAndSettle();
      expect(store.has('saved', 'music'), true);
      await click('加入小行程');
      await check('07-plan');
      expect(store.has('plan', 'music@今天'), true);
      await pop();
      await pop();
      await click('附近的小店');
      await check('08-nearby');
      await t.tap(find.text('雪域茶馆').last);
      await t.pumpAndSettle();
      await check('09-tea');
      await pop();
      await pop();
      await click('社区');
      await check('10-community');
      await click('八廓街的日与夜');
      await check('11-story');
      await pop();
      await click('收藏');
      await check('12-saved');
      expect(find.text('八廓街 · 街头音乐会'), findsOneWidget);
      await click('我的');
      await check('13-profile');
      await t.tap(find.byIcon(Icons.add));
      await t.pumpAndSettle();
      expect(find.text('发布活动'), findsOneWidget);
      await check('14-publish');
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(7));
      for (var j = 0; j < 7; j++) {
        await t.enterText(fields.at(j), '演示资料$j');
      }
      await click('我有权分享以上信息，内容不含他人隐私。');
      await click('提交审核（本机）');
      expect(store.list('drafts').single, contains('演示资料0'));
      await click('撤下活动');
      expect(store.list('drafts'), isEmpty);
      await pop();
      await click('首页');
      await t.drag(find.byType(Home), const Offset(0, 650));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('搜索').first);
      await check('15-search');
      await click('日落');
      await t.pumpAndSettle();
      expect(find.text('拉萨河日落散步局'), findsOneWidget);
      await click('拉萨河日落散步局');
      await t.drag(find.byType(ListView).last, const Offset(0, -580));
      await t.pumpAndSettle();
      await click('发现信息有误？');
      await click('地点有误');
      await click('保存反馈');
      expect(store.list('feedback').single, contains('地点有误'));
    });
  }
}
