// 固定的周五 18:45 演示快照。所有时间与状态均来自样例，不对外承诺。
const areas = ['拉萨', '八廓老城', '柳梧新区', '城关区'];
const interests = [
  '藏式美食',
  '街头音乐',
  '自然风光',
  '艺术展览',
  '户外徒步',
  '摄影打卡',
  '市集集市',
  '夜生活',
  '亲子活动',
];
const days = ['今天', '明天', '周日', '周一'];

class Item {
  final String id, title, time, where, category, description, status;
  final int price, area;
  final double km;
  final bool book, solo, place;
  final List<int> dates;
  const Item(
    this.id,
    this.title,
    this.time,
    this.where,
    this.km,
    this.price,
    this.category,
    this.description, {
    this.status = '正在进行',
    this.area = 1,
    this.book = false,
    this.solo = true,
    this.place = false,
    this.dates = const [0, 1, 2],
  });
  bool get open => status == '正在进行' || status == '营业中';
  bool get available => !['已满员', '活动取消', '待核实'].contains(status);
  String get fee => price == 0 ? '免费' : '¥$price';
  String get date => dates.contains(0) ? '今天' : days[dates.first];
}

const items = [
  Item(
    'music',
    '八廓街 · 街头音乐会',
    '18:30 - 20:30',
    '八廓街东南角',
    0.68,
    0,
    '音乐',
    '傍晚的八廓街，几位本地乐手带着吉他围坐在街角。从藏族民谣到即兴合奏，你可以坐下来听一会儿，也可以跟着旋律轻轻哼唱。',
  ),
  Item(
    'craft',
    '藏香手作体验',
    '19:00 - 21:00',
    '藏香文化馆',
    2.4,
    38,
    '手作',
    '从辨认香料、调配香粉到亲手搓成一支藏香，老师会带你走完每一道工序。费用含材料，成品可以带走。',
    status: '快截止了',
    area: 3,
    book: true,
  ),
  Item(
    'camera',
    '拉萨青年夜校 · 摄影入门',
    '19:00 - 21:00',
    '柳梧文化站',
    3.1,
    0,
    '摄影',
    '带上手机或相机，到街上练习构图和夜景拍摄。集合后先交流作品，再分组练习。',
    status: '快截止了',
    area: 2,
    book: true,
    dates: [0, 1],
  ),
  Item(
    'sunset',
    '拉萨河日落散步局',
    '18:00 - 19:30',
    '拉萨河畔',
    1.5,
    0,
    '户外',
    '在河边集合，慢慢走一段，看夕阳落到山后。没有固定配速，沿途可以随时停下拍照。',
    area: 2,
  ),
  Item(
    'cinema',
    '独立电影放映 · 高原故事',
    '20:00 - 22:00',
    '老城放映室',
    2.8,
    25,
    '电影',
    '从三部本地短片走进高原上的日常。放映后有一段自由交流时间。',
    status: '今晚开场',
    book: true,
    dates: [0, 2, 3],
  ),
  Item(
    'tea',
    '雪域茶馆',
    '08:30 - 22:00',
    '八廓街东侧 42 号',
    0.32,
    15,
    '美食',
    '靠窗的桌子能望见远山。点一壶甜茶和一份藏面，听邻桌用家乡话闲聊，等阳光慢慢移过木窗。',
    place: true,
    status: '营业中',
    dates: [0, 1, 2, 3],
  ),
  Item(
    'market',
    '老城周末手作市集',
    '14:00 - 20:00',
    '八廓街南巷',
    0.45,
    0,
    '市集',
    '逛逛本地摊主的版画、编织和陶器，傍晚还有小型音乐分享。',
    status: '周末开放',
    dates: [1, 2],
  ),
  Item(
    'hike',
    '亲子自然观察课',
    '10:00 - 12:00',
    '柳梧公园',
    4.2,
    28,
    '亲子',
    '适合 6 岁以上儿童，由监护人全程陪同，沿公园步道记录叶片与鸟类。场地条件请提前向主办方确认。',
    status: '周末开放',
    solo: false,
    book: true,
    area: 2,
    dates: [1, 2],
  ),
  Item(
    'palace',
    '雪城咖啡 · 观景露台',
    '10:00 - 21:30',
    '北京中路',
    0.95,
    22,
    '咖啡',
    '小店的二楼有一排面向布宫的座位。下午适合看书，日落时可以到露台拍照。',
    area: 3,
    place: true,
    status: '营业中',
    dates: [0, 1, 2, 3],
  ),
  Item(
    'girl',
    '老城人像摄影展',
    '10:00 - 19:00',
    '社区展厅',
    1.4,
    0,
    '展览',
    '一间小展厅，三十张街坊的面孔。开放时间待主办方确认。',
    status: '待核实',
    dates: [1],
  ),
  Item(
    'night',
    '夜色里的布宫',
    '20:00 - 21:30',
    '布宫广场',
    1.8,
    0,
    '摄影',
    '拍摄城市夜景的线下分享。',
    status: '已满员',
    dates: [0],
  ),
  Item(
    'hero',
    '山谷写生会',
    '09:00 - 12:00',
    '柳梧公园',
    3.6,
    58,
    '手作',
    '主办方已取消本次写生会。',
    status: '活动取消',
    area: 2,
    dates: [1],
  ),
];
const tags = ['全部', '美食', '音乐', '市集', '展览', '户外', '手作', '摄影', '电影', '亲子', '咖啡'];
const budgets = ['不限', '免费', '50元以内', '51–200元', '200元以上'];
const distances = ['不限', '500m内', '1km内', '3km内', '5km内'];
const times = ['不限', '今天', '明天', '本周末', '现在', '今晚', '快截止了'];

class Filter {
  int day = -1, area = 0, price = 0, distance = 0;
  bool direct = false, solo = false, places = false;
  String category = '全部', query = '', time = '不限';
  Filter({
    this.day = -1,
    this.area = 0,
    this.price = 0,
    this.solo = false,
    this.category = '全部',
    this.query = '',
    this.time = '不限',
  });
  Filter copy() =>
      Filter(
          day: day,
          area: area,
          price: price,
          solo: solo,
          category: category,
          query: query,
          time: time,
        )
        ..distance = distance
        ..direct = direct
        ..places = places;
  bool accepts(Item i) {
    if (area > 0 && area != i.area ||
        places && !i.place ||
        direct && i.book ||
        solo && !i.solo ||
        category != '全部' && category != i.category)
      return false;
    if (day >= 0 && !i.dates.contains(day)) return false;
    if (![
          true,
          i.price == 0,
          i.price <= 50,
          i.price > 50 && i.price <= 200,
          i.price > 200,
        ][price] ||
        i.km > [999.0, 0.5, 1.0, 3.0, 5.0][distance])
      return false;
    if (!i.available && query.isEmpty) return false;
    if (!switch (time) {
      '今天' => i.dates.contains(0),
      '明天' => i.dates.contains(1),
      '本周末' => i.dates.any((d) => d == 1 || d == 2),
      '现在' => i.open && i.dates.contains(0) && i.available,
      '今晚' =>
        i.dates.contains(day < 0 ? 0 : day) &&
            int.parse(i.time.substring(8, 10)) >= 19 &&
            i.available,
      '快截止了' => i.status == time,
      _ => true,
    })
      return false;
    var q = query.trim();
    if (q.contains('今天') && !i.dates.contains(0) ||
        q.contains('明天') && !i.dates.contains(1) ||
        q.contains('周末') && !i.dates.any((d) => d == 1 || d == 2))
      return false;
    if (q.contains('免费') && i.price != 0 ||
        q.contains('今晚') &&
            (!i.dates.contains(0) || int.parse(i.time.substring(8, 10)) < 19) ||
        q.contains('一个人') && !i.solo ||
        q.contains('无需预约') && i.book)
      return false;
    final limit = RegExp(r'(\d+)元以内').firstMatch(q);
    if (limit != null && i.price > int.parse(limit[1]!)) return false;
    q = q
        .replaceAll(RegExp(r'今晚|今天|明天|本?周末|免费|一个人|无需预约|\d+元以内|的|\s+'), '')
        .replaceAll('布达拉宫', '布宫')
        .replaceAll('徒步', '户外')
        .replaceAll('胶片', '电影')
        .replaceAll('八廓街音乐会', '街头音乐会');
    return '${i.title}${i.where}${i.category}${i.description}${i.status}'
        .contains(q);
  }

  List<Item> get results => items.where(accepts).toList();
}
