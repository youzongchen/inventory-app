// 商品型錄：新條碼對話框的「品牌 → 系列 → 款式 → 尺寸」下拉選單資料來源。
//
// 這只是「建議選項」，不是限制：選單裡沒有的品牌/系列/款式/尺寸，對話框一樣可以直接打字輸入。
// 品名自動組成「系列＋款式＋尺寸＋片數」（品牌另有欄位，跟資料庫既有品名一樣不重複寫），例：小森林黏貼S 52片。
//
// 系列只寫純系列名（小森林、極上呵護、柔觸肌…），黏貼/褲型另外放在「款式」。
// 品牌名稱以資料庫裡已經在用的寫法為準：aliases 列出同一品牌的其他叫法，資料庫已有
// 其中任何一個寫法時，選單只顯示資料庫那一個，不會重複出現。
//
// 系列資料：2026-12 由 agy 收集、Claude 抽查（柔觸肌=大王、幫寶適/滿意主要系列已核對），
// 再加上資料庫既有品名裡出現過的系列。要新增直接在清單加一行即可。

class DiaperBrand {
  final String name;
  final List<String> aliases;
  final List<String> series;

  const DiaperBrand(
    this.name, {
    this.aliases = const [],
    this.series = const [],
  });

  bool matches(String text) {
    final t = _norm(text);
    if (t.isEmpty) return false;
    // 資料庫的品牌常是中英合併寫法（Pampers幫寶適、HUSSIGE好奇、MamyPoko滿意寶寶），
    // 所以「含有」型錄名稱或別名就算同一品牌。
    return [name, ...aliases].map(_norm).any((k) => t == k || (k.length >= 2 && t.contains(k)));
  }
}

String _norm(String s) => s.replaceAll(RegExp(r'[\s\-\.]'), '').toLowerCase();

const List<DiaperBrand> kDiaperBrands = [
  DiaperBrand('幫寶適',
      aliases: ['Pampers'],
      series: ['一級幫', '極上守護', '奢寵幫', '奢寵舒適', '清新幫', '日本境內肌へのいちばん', '日本境內さらさらケア']),
  DiaperBrand('好奇',
      aliases: ['Huggies', 'HUSSIGE'],
      series: ['小森林', '裸感', '白金級', 'Natural', '韓國境內Naturemade', 'Magic Comfort', 'Skin Essentials']),
  // 資料庫把 MamyPoko 和滿意寶寶（含活潑寶寶、MOONY 寶可夢晚安褲）記在同一個品牌
  DiaperBrand('滿意寶寶',
      aliases: ['滿意', 'MamyPoko', 'Mamy Poko'],
      series: ['極上呵護', '瞬潔乾爽', '多啦A夢', '活潑寶寶', '吸汗抑菌', '晚安褲', '寶可夢晚安褲']),
  DiaperBrand('大王',
      aliases: ['GOO.N', 'Goon'],
      series: ['柔觸肌', '極致防漏', '敏感肌', '迪士尼', '舒適安心', '境內版肌快適', '境內版']),
  DiaperBrand('Moony',
      series: ['一般款', 'Natural Moony', '日本境內頂級', '男寶', '女寶', '寶可夢']),
  DiaperBrand('妙兒舒',
      aliases: ['Merries', '妙而舒'],
      series: ['極透舒膚', '頂柔舒護', '瞬吸舒爽', '妙兒褲', '日本版', 'First Premium']),
  DiaperBrand('Nepia',
      aliases: ['王子', '王子Nepia'],
      series: ['Whito-12', 'Whito-3', 'Whito', 'Genki']),
  DiaperBrand('巧虎',
      series: ['日本境內']),
  DiaperBrand('Mirafeel',
      aliases: ['米菲樂', '米樂菲'],
      series: ['巧貼']),
  DiaperBrand('aiwibi',
      aliases: ['愛薇彼'],
      series: ['日用', '夜用', '清新乾爽', '夜用甄柔瞬吸', '零觸感瞬吸']),
  DiaperBrand('KMOM',
      aliases: ['K-MOM', 'MOTHER-K'],
      series: ['頂級超薄瞬吸', '雲柔鎖水']),
  DiaperBrand('UniDry',
      aliases: ['優力寶', '優力乾'],
      series: ['奢柔優選', '超薄優力褲', '柔緻寶貝', '初生優選']),
  DiaperBrand('Libero',
      aliases: ['麗貝樂'],
      series: ['Touch', 'Comfort', 'Up&Go']),
  DiaperBrand('MOLTEX',
      aliases: ['舒比'],
      series: ['Pure & Nature 無慮']),
  DiaperBrand('Noopi',
      aliases: ['Noopii', '美好'],
      series: ['麥蘆卡']),
  DiaperBrand('小淘氣',
      aliases: ['Prokids'],
      series: ['快樂天使透氣乾爽']),
  DiaperBrand('Bambo Nature',
      aliases: ['伴寶樂', 'Bambo'],
      series: ['自然風', 'Dream']),
  DiaperBrand('Naty',
      aliases: ['Eco by Naty'],
      series: ['Eco']),
  DiaperBrand('Kirkland', aliases: ['科克蘭']),
  DiaperBrand('雀氏',
      aliases: ['Chiaus'],
      series: ['柔潤金棉', '小微風', '天才冠軍', '樂動芯', '薄C小蠻腰']),
  DiaperBrand('Nabizam',
      aliases: ['那比贊'],
      series: ['Magic Soft', 'Ultra-Thin', 'Signature', 'Cozy']),
  DiaperBrand('Bosomi',
      aliases: ['寶舒美'],
      series: ['Mega Dry', 'Real Cotton', 'Wonder']),
  DiaperBrand('Super Daddy',
      aliases: ['超級老爹'],
      series: ['Real Soft', 'Magic Slim']),
  DiaperBrand('Penelope',
      aliases: ['潘妮露'],
      series: ['Miracle', 'First Class']),
  DiaperBrand('Rascals', series: ['棉柔舒適']),
  DiaperBrand('Applecrumby', series: ['Original', 'AirPlus', 'Pure Basics']),
  DiaperBrand('Mamaway',
      aliases: ['媽媽餵'],
      series: ['高透氣水凝']),
  DiaperBrand('寶貝天使', aliases: ['康乃馨'], series: ['奈米銀']),
];

/// 依品牌欄位文字（資料庫寫法或任何別名）找型錄品牌。
DiaperBrand? findDiaperBrand(String text) {
  for (final b in kDiaperBrands) {
    if (b.matches(text)) return b;
  }
  return null;
}

/// 品牌選單：資料庫既有品牌全部保留原寫法；型錄品牌只有在資料庫沒有同一品牌
/// （名稱或別名都比對）時才補上。
List<String> brandOptions(List<String> existingBrands, {required bool includeDiaperCatalog}) {
  final result = [...existingBrands];
  if (!includeDiaperCatalog) return result;
  for (final b in kDiaperBrands) {
    final alreadyThere = existingBrands.any(b.matches);
    if (!alreadyThere) result.add(b.name);
  }
  return result;
}

/// 款式選單：只有黏貼、褲型兩種。
const List<String> kDiaperStyles = ['黏貼', '褲型'];

/// 尿布尺寸：字母（日系/台系）+ 數字（歐系 Libero / MOLTEX / Noopi 等）。
const List<String> kDiaperSizes = [
  'NB', 'S', 'M', 'L', 'XL', 'XXL', 'XXXL', 'BIG',
  '1', '2', '3', '4', '5', '6', '7',
];

/// 衣服尺寸：嬰幼童身高（cm）+ 一般字母尺寸。
const List<String> kClothingSizes = [
  '50', '60', '66', '70', '73', '80', '90', '100', '110', '120', '130', '140',
  'S', 'M', 'L', 'XL', 'XXL', 'F',
];

/// 這些類別新增/編輯時「尺寸」必填。
const Set<String> kSizeRequiredCategories = {'尿布', '衣服'};

bool isSizeRequired(String category) =>
    kSizeRequiredCategories.contains(category.trim());

/// 依類別給尺寸建議清單（沒有對應就空清單，照樣可以自由輸入）。
List<String> sizeOptionsFor(String category) {
  switch (category.trim()) {
    case '尿布':
      return kDiaperSizes;
    case '衣服':
      return kClothingSizes;
    default:
      return const [];
  }
}
