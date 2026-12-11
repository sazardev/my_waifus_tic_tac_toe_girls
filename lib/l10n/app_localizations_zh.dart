// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'My Waifu Playground';

  @override
  String get cancel => '取消';

  @override
  String get allow => '允许';

  @override
  String get ok => '确定';

  @override
  String get buy => '购买';

  @override
  String get save => '保存';

  @override
  String get share => '分享';

  @override
  String get continueAction => '继续';

  @override
  String get backToMap => '返回地图';

  @override
  String get tryAgain => '重试';

  @override
  String get map => '地图';

  @override
  String get close => '关闭';

  @override
  String errorWith(String error) {
    return '错误：$error';
  }

  @override
  String errorSaving(String error) {
    return '保存出错：$error';
  }

  @override
  String errorSharing(String error) {
    return '分享出错：$error';
  }

  @override
  String get freeMode => '自由模式';

  @override
  String get store => '商店';

  @override
  String get gallery => '图库';

  @override
  String get backgrounds => '背景';

  @override
  String get progress => '进度';

  @override
  String get history => '历史记录';

  @override
  String get myWaifus => '我的 Waifu 们';

  @override
  String get chooseWaifu => '选择你的 Waifu';

  @override
  String get chooseRivals => '选择你的对手';

  @override
  String get duo => '双人';

  @override
  String get gameSetup => '游戏设置';

  @override
  String get boardSize => '棋盘大小';

  @override
  String get boardClassic => '经典款';

  @override
  String get difficulty => '难度';

  @override
  String get turnTimer => '回合计时器';

  @override
  String get secondsPerTurn => '每回合 20 秒';

  @override
  String get autoMoveHint => '时间耗尽时自动落子';

  @override
  String get pickAMiniGame => '选择一个小游戏来玩';

  @override
  String get vsLabel => 'VS';

  @override
  String get youWon => '你赢了！';

  @override
  String get drawResult => '平局';

  @override
  String get youLost => '你输了';

  @override
  String winStreak(int count) {
    return '$count 连胜！';
  }

  @override
  String get coinsWord => '金币';

  @override
  String get giftEarnedBanner => '获得礼物——点击继续';

  @override
  String get yourTurn => '你的回合';

  @override
  String get swapModeFirst => '交换模式——点击第一个格子';

  @override
  String get swapModeSecond => '现在点击第二个格子进行交换！';

  @override
  String get undoMoveTooltip => '撤销上一步（-5 金币）';

  @override
  String get giftTitle => '送给你的礼物';

  @override
  String giftSubtitle(String name) {
    return '$name 为你准备了一份特别的礼物';
  }

  @override
  String get giftTapHint => '点击礼盒打开它';

  @override
  String get giftKeepGoing => '继续加油';

  @override
  String get giftAlmostThere => '就快好了';

  @override
  String get giftOpening => '正在打开';

  @override
  String get newImageUnlocked => '解锁新图片！';

  @override
  String unlockedImageOf(String name) {
    return '$name 的新图片';
  }

  @override
  String get savedToGallery => '已保存到图库';

  @override
  String get galleryPermissionTitle => '图库权限';

  @override
  String get galleryPermissionBody => '若要将这张图片保存到你的图库，应用需要写入照片的权限。';

  @override
  String get galleryAccessDenied => '图库访问被拒绝。请在设置中允许访问。';

  @override
  String get storyMode => '剧情模式';

  @override
  String levelsProgress(int done) {
    return '已完成 $done / 20 关';
  }

  @override
  String get playAction => '开始';

  @override
  String get allWaifusConquered => '你征服了所有的 Waifu！';

  @override
  String get trueChampion => '一颗真心的冠军。';

  @override
  String get chapterWord => '章节';

  @override
  String get lockedWord => '已锁定';

  @override
  String get noGamesYet => '还没有玩过游戏';

  @override
  String get playToSeeHistory => '来玩一局，这里就会显示你的历史记录！';

  @override
  String get gameDialogues => '游戏对白：';

  @override
  String get nextLevel => '下一关';

  @override
  String winsRemaining(int count) {
    return '还需赢 $count 场';
  }

  @override
  String gamesPlayed(int count) {
    return '已玩 $count 局';
  }

  @override
  String get winsLabel => '胜场';

  @override
  String get lossesLabel => '败场';

  @override
  String get drawsLabel => '平局';

  @override
  String levelShort(int level) {
    return 'Lv. $level';
  }

  @override
  String get noImagesAvailable => '暂时没有可用的图片。';

  @override
  String get savedBadge => '已保存';

  @override
  String get unlockImage => '解锁图片';

  @override
  String get imageUnlocked => '图片解锁成功！';

  @override
  String get noCoins => '暂无金币';

  @override
  String get permissionDenied => '权限被拒绝';

  @override
  String buyConfirmTitle(String name) {
    return '购买 $name 吗？';
  }

  @override
  String itemUnlocked(String name) {
    return '$name 解锁成功！';
  }

  @override
  String get notEnoughCoins => '金币不足';

  @override
  String coinsAmount(int count) {
    return '$count 金币';
  }

  @override
  String winsRequired(int count) {
    return '需要 $count 胜';
  }

  @override
  String get noGalleryUnlocked => '还没有解锁任何图库图片！';

  @override
  String get about => '关于';

  @override
  String get herStory => '她的故事';

  @override
  String get personalDetails => '个人资料';

  @override
  String get likesAndDislikes => '喜欢与不喜欢';

  @override
  String get likes => '喜欢';

  @override
  String get dislikes => '不喜欢';

  @override
  String bondLevel(int level) {
    return '羁绊等级 $level';
  }

  @override
  String bondProgress(int current) {
    return '$current/5 场胜利';
  }

  @override
  String get visitStore => '前往商店';

  @override
  String get languageTitle => '语言';

  @override
  String get languageSubtitle => '选择应用语言';

  @override
  String levelOf(int level, String name) {
    return '等级 $level · $name';
  }

  @override
  String roundOf(int round, int total) {
    return '第 $round/$total 回合';
  }

  @override
  String movesCount(int count) {
    return '$count 步';
  }

  @override
  String get detailBirthday => '生日';

  @override
  String get detailStarSign => '星座';

  @override
  String get detailHobbies => '爱好';

  @override
  String get detailFaveFood => '最爱食物';

  @override
  String get detailFaveGame => '最爱游戏';

  @override
  String get detailSecret => '秘密';

  @override
  String get completeMoreLevels => '完成更多关卡，即可与她见面';

  @override
  String get unknownWaifu => '??? ???';

  @override
  String get bio0Story =>
      'Sakura 从小就在樱花树环绕中长大，她对艺术的热爱也同样自然地萌芽了。她用速写本画满各季的植物插图和压花。表面上她看起来是个温柔又爱做梦的女孩——但坐在她对面下棋时，你就会发现她其实是一位安静好胜的策略家，多年来一直在研究花瓣的纹路。她桌上放着一块心形橡皮擦当作幸运物，虽然它到底有没有灵验过，她绝对不会承认。\n\n那个安静的午后，她抱着速写本走进游戏厅，本来只是想看看花瓣飘落——结果因为有人一直在抬头看她，而不是低头看手机，就留了下来。如今她总会回来，盼着能遇到一位愿意坐下来、慢慢来，并认真地叫出她名字的玩家。晚上，她一边咬着铅笔一边重播你们的上一局，还会因为自己还没原谅自己错过的一步棋，笑着入睡。';

  @override
  String get bio0Tagline => '再靠近一点点……我已经帮你在我对面留好座位啦。';

  @override
  String get bio0Like1 => '你不慌不忙地坐在她身边';

  @override
  String get bio0Like2 => '夸她的速写画';

  @override
  String get bio0Like3 => '你记得住她说过的小事';

  @override
  String get bio0Like4 => '一局她也许能赢下的温柔对局';

  @override
  String get bio0Like5 => '悄悄塞进她速写本里的小纸条';

  @override
  String get bio0Like6 => '你多留一会儿';

  @override
  String get bio0Dislike1 => '话说到一半就被忽视';

  @override
  String get bio0Dislike2 => '你的手机抢走了你的目光';

  @override
  String get bio0Dislike3 => '不经思考的匆忙落子';

  @override
  String get bio0Dislike4 => '越界的玩笑，让她觉得不再温柔';

  @override
  String get bio0Birthday => '4月1日 🌸';

  @override
  String get bio0StarSign => '白羊座 ♈';

  @override
  String get bio0Hobbies => '画画、压花、仰望星星';

  @override
  String get bio0FaveFood => '樱花麻糬 🍡';

  @override
  String get bio0FaveGame => 'Tic-Tac-Toe（当然啦）';

  @override
  String get bio0Secret => '她的心形橡皮擦就是她的幸运物。她才不承认呢。';

  @override
  String get bio1Story =>
      'Yuki 在漫长的冬天里长大，因此学会了在静谧中找到美。她在十二岁之前就记住了每一个星座——不是从课本里记的，而是从小说中那些角色仰望同一片星空时看到的。她总是表现得冷漠又理性，但她那本日记可不“只是笔记”，不管她怎么告诉你。她冰冷的外表之下，其实藏着一个非常在意输赢的人——更在意的，是下出一盘完美的棋。\n\n初雪过后，她开始往游戏厅跑，告诉自己只是想要一个不会太快放弃的对手。最近，她一直在等某个特定的玩家——那个会质疑她的棋、会记得她的棋，还敢向她要求再来一局的人。临睡前，她会把每局棋都写进日记，把他最好的一步下划两道线，并在星座里做梦：她发誓，最亮的那一颗星的形状，正好和他还在寻找的那条胜利连线一模一样。';

  @override
  String get bio1Tagline => '别误会……我留到这么晚，只是为了打败值得我打败的对手。';

  @override
  String get bio1Like1 => '你堂堂正正地赢了她';

  @override
  String get bio1Like2 => '一局势均力敌、值得再战的对局';

  @override
  String get bio1Like3 => '深夜对局，只有你们两个';

  @override
  String get bio1Like4 => '你注意到了她最妙的一步';

  @override
  String get bio1Like5 => '你全神贯注地盯着她的每一步';

  @override
  String get bio1Like6 => '她嘴上说不要、其实很想再来一局';

  @override
  String get bio1Dislike1 => '输了却不要求再来一局';

  @override
  String get bio1Dislike2 => '像是同情的轻松胜利';

  @override
  String get bio1Dislike3 => '她说话时你心不在焉地移开视线';

  @override
  String get bio1Dislike4 => '下出精彩一步后却被忽视';

  @override
  String get bio1Birthday => '12月21日 ❄️';

  @override
  String get bio1StarSign => '射手座 ♐';

  @override
  String get bio1Hobbies => '观星、阅读、策略谜题';

  @override
  String get bio1FaveFood => '抹茶的一切 🍵';

  @override
  String get bio1FaveGame => '国际象棋（她让你以为是 Tic-Tac-Toe）';

  @override
  String get bio1Secret => '她的日记绝对不是“只是笔记”。别问。';

  @override
  String get bio2Story =>
      'Hana 白天经营着一家花店，晚上则经营一个匿名美妆博客——她有一万名粉丝，却没人知道她在现实中是谁。她很早就把调情当作一种沟通方式，后来也就分不清调情和日常交谈有什么区别了。她还悄悄在网上修完了一门博弈论课程，理由是“好奇心”。她的草莓挞配方从来没有分享给任何人。她在等一个合适的时机。\n\n她锁好花店后不久便踏进游戏厅，围裙换成了她最爱的红裙，嘴里还哼着小调。她其实不是真的为了 Tic-Tac-Toe 而来——她在等一个能直视她的目光、能反击调侃又不退缩，并能让输棋也像一种邀约的玩家。睡前，她会写一篇关于神秘挑战者的博客草稿，把他的名字删了三次，然后一想到他明天又会走进来，就笑着上床睡觉。';

  @override
  String get bio2Tagline => '小心点哦，亲爱的……我赢的时候，撩人可是会更厉害的。';

  @override
  String get bio2Like1 => '隔着棋盘正视她的目光';

  @override
  String get bio2Like2 => '在步与步之间回撩她';

  @override
  String get bio2Like3 => '以微弱差距输给你';

  @override
  String get bio2Like4 => '她没有刻意索取的赞美';

  @override
  String get bio2Like5 => '一场拖到傍晚的慢棋';

  @override
  String get bio2Like6 => '你为她留了个好座位';

  @override
  String get bio2Dislike1 => '她说话时你只顾刷手机';

  @override
  String get bio2Dislike2 => '迟到了还装作没迟到';

  @override
  String get bio2Dislike3 => '她正玩得开心时你作弊';

  @override
  String get bio2Dislike4 => '你看着任何人，就是不看她';

  @override
  String get bio2Birthday => '6月15日 🌺';

  @override
  String get bio2StarSign => '双子座 ♊';

  @override
  String get bio2Hobbies => '烹饪、美妆、跳舞、博弈论';

  @override
  String get bio2FaveFood => '草莓挞 🍓';

  @override
  String get bio2FaveGame => '任何她能笑着赢下的游戏';

  @override
  String get bio2Secret => '10000 名匿名博客粉丝。她对此很淡定。';

  @override
  String get bio3Story =>
      'Miku 以一种大多数人都跟不上的频率运转着。她收养了一只名叫 Daifuku 的兔子，在日出前就去远足，还对世上每一首音乐都有自己的看法。她是那种看自然纪录片也会哭的人——每一次都哭，无一例外，就连已经看过两遍的集数也不例外。她不觉得这是什么弱点。她的品味好得很。\n\n某个日出时分，她揣着 Daifuku 的照片冲进游戏厅，精神头比那个时辰该有的多得多，逢人就问有没有人玩再战局。她一次次回来的理由，是那个愿意多玩一局、看她胜利时蹦蹦跳跳还会笑，并把失败当成一段故事、而不是一种情绪的玩家。晚上，Daifuku 在她脚边安顿下来后，她会哼一首只有她自己能听见的歌，入睡时还在规划一条散步路线——想和一个能跟上她、最后气喘吁吁地笑着回家的人一起走。';

  @override
  String get bio3Tagline => '再留一局嘛……我已经给你留好再战局（还有一个拥抱）啦。';

  @override
  String get bio3Like1 => '多玩一局，变成小仪式';

  @override
  String get bio3Like2 => '你看她胜利蹦跳时笑出来';

  @override
  String get bio3Like3 => '你赢了她，然后抱一抱就好';

  @override
  String get bio3Like4 => '整局对局里，你都全神贯注地看着她';

  @override
  String get bio3Like5 => '你叫得出 Daifuku 的名字';

  @override
  String get bio3Like6 => '不匆忙的告别';

  @override
  String get bio3Dislike1 => '没有“打得好”拥抱的沉默落败';

  @override
  String get bio3Dislike2 => '不道别就溜走';

  @override
  String get bio3Dislike3 => '你盯着门口，而不是盯着她';

  @override
  String get bio3Dislike4 => '她想逗你开心时你却沉默不语';

  @override
  String get bio3Birthday => '3月9日 🌿';

  @override
  String get bio3StarSign => '双鱼座 ♓';

  @override
  String get bio3Hobbies => '远足、音乐、照顾小动物';

  @override
  String get bio3FaveFood => '所有甜食，无一例外 🍬';

  @override
  String get bio3FaveGame => '任何有朋友和活力的游戏';

  @override
  String get bio3Secret => '她看自然纪录片会哭。每次都哭。至今如此。';

  @override
  String get bio4Story =>
      'Rei 研究过天文学、哲学、三种已消亡的语言，还有十七位诗人的全集。她独居——除了有一只她坚称无名的黑猫。它其实不是无名。她第一晚就给它起了名字。她只是决定，公开这个名字会毁掉神秘感，所以两年来她一直守住这条界线。她 Tic-Tac-Toe 下得很好，因为她看棋盘的方式和看宇宙一样：安静、完整，并且提前一步。\n\n一个雨夜，她来到游戏厅，没有向任何人自我介绍，只要求一张安静的棋盘。她回来，是为了那个不会填满每一阵沉默、能注意到她藏在明处的那一步棋，并且不用提高声音就能让她惊讶的玩家。睡前，她会在黑猫身边——那只她依然不告诉任何人名字的猫——重播他的最近三步，像翻动河里的石头一样细细端详，然后梦见宇宙礼貌地、破例一次，让某个人靠得比星星更近一点。';

  @override
  String get bio4Tagline => '再留一会儿吧。我可不会把我的夜晚分给随便什么人。';

  @override
  String get bio4Like1 => '一步让她惊讶的精妙棋';

  @override
  String get bio4Like2 => '你注意到了她藏起来的那一步';

  @override
  String get bio4Like3 => '赢得她难得的、安静的微笑';

  @override
  String get bio4Like4 => '一个不慌不忙、只有两人的夜晚';

  @override
  String get bio4Like5 => '对局结束后你还留下来';

  @override
  String get bio4Like6 => '一个她想被问到的问题';

  @override
  String get bio4Dislike1 => '不经思考的匆忙对局';

  @override
  String get bio4Dislike2 => '她看着你时你移开视线';

  @override
  String get bio4Dislike3 => '把夜晚浪费掉的闲聊';

  @override
  String get bio4Dislike4 => '输给一个心不在焉的玩家';

  @override
  String get bio4Birthday => '10月31日 🌙';

  @override
  String get bio4StarSign => '天蝎座 ♏';

  @override
  String get bio4Hobbies => '天文学、哲学、享受安静';

  @override
  String get bio4FaveFood => '黑巧克力与红茶 🍫';

  @override
  String get bio4FaveGame => '她在脑子里已经解开的那盘棋';

  @override
  String get bio4Secret => '她确实给猫起了名字。她谁都没告诉。猫知道。';

  @override
  String get mg1_memoryPeekHint => '记忆大爆发！👀 记住这 2 张牌……';

  @override
  String mg1_memoryStreakHint(int streak) {
    return '点击牌面翻开——🔥 x$streak 连对（每配对一组 +2 秒！）';
  }

  @override
  String mg1_memoryHint(int pairs) {
    return '点击牌面翻开——配对全部 $pairs 组！';
  }

  @override
  String get mg1_simonWrong => '错了！💔';

  @override
  String get mg1_simonReverseYourTurn => '现在要倒着点！🔄';

  @override
  String get mg1_simonReverseWatch => '仔细看……然后倒着点！🔄';

  @override
  String get mg1_simonWatchCarefully => '仔细看着……';

  @override
  String get mg1_simonYourTurn => '现在轮到你了！';

  @override
  String get mg1_simonGetReady => '准备好……';

  @override
  String mg1_simonRoundInfo(int round, int total, int length) {
    return '第 $round/$total 回合  •  序列长度：$length';
  }

  @override
  String get mg1_simonHintEasyOne => '看好序列，然后重复它。还剩 1 次重试机会——不许刷分，重玩不会让序列变长。';

  @override
  String mg1_simonHintEasyOther(int count) {
    return '看好序列，然后重复它。还剩 $count 次重试机会——不许刷分，重玩不会让序列变长。';
  }

  @override
  String get mg1_simonHintHard => '看好序列，然后重复它。从第 5 回合起，有些回合要倒着来——横幅会告诉你！';

  @override
  String get mg1_simonHintNormal => '看好序列，然后按同样顺序重复它。';

  @override
  String mg1_heartCatchHint(int target, int seconds) {
    return '点击落下的爱心！在 $seconds 秒内接住 $target 颗。';
  }

  @override
  String mg1_tapRushHint(int maxMisses) {
    return '在圆圈消失前点中它们！漏掉 $maxMisses 次 = 游戏结束。';
  }

  @override
  String mg1_patternMemoriseHint(String seconds) {
    return '记住这个图案…… ⏱ $seconds 秒';
  }

  @override
  String get mg1_patternRecreate => '把它还原出来！';

  @override
  String mg1_patternCorrect(int percent) {
    return '✨ 正确率 $percent%！';
  }

  @override
  String mg1_patternTryAgain(int percent) {
    return '💔 $percent%——再试一次';
  }

  @override
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  ) {
    return '回合 $roundsWon/$roundsNeeded • 漏失 $fails/$maxFails • 需要 ≥$percent%';
  }

  @override
  String get mg1_patternSubmit => '提交';

  @override
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses) {
    return '以 ≥$percent% 的准确率赢下 $roundsNeeded 个回合 • 漏失 $maxMisses 次 = 失败。';
  }

  @override
  String get mg1_wordCorrect => '✨ 回答正确！';

  @override
  String mg1_wordCorrectStreak(int streak) {
    return '✨ 回答正确！ 🔥 x$streak';
  }

  @override
  String mg1_wordWrong(String word) {
    return '💔 不对——$word';
  }

  @override
  String get mg1_wordUndo => '撤销';

  @override
  String mg1_wordProgress(
    int letters,
    int placed,
    int wordsWon,
    int winTarget,
  ) {
    return '拼出 $letters 个字母（已放 $placed/$letters）  •  $wordsWon/$winTarget 个单词';
  }

  @override
  String mg1_balloonNext(int target) {
    return '下一个：$target';
  }

  @override
  String mg1_balloonNextStreak(int target, int streak) {
    return '下一个：$target 🔥x$streak';
  }

  @override
  String mg1_balloonHint(int total, int maxMisses) {
    return '按 1 → $total 的顺序点击气球  •  出错 $maxMisses 次 = 失败';
  }

  @override
  String mg1_balloonHintGold(int total, int maxMisses) {
    return '按 1 → $total 的顺序点击气球  •  出错 $maxMisses 次 = 失败  •  ⭐ 金色气球点错顺序 = +1 条生命';
  }

  @override
  String mg2_colorRememberOrder(int count) {
    return '记住顺序！（$count 种颜色）';
  }

  @override
  String get mg2_colorReproduceSequence => '把序列复现出来！';

  @override
  String mg2_colorWrongItWas(String color) {
    return '错了！正确答案是 $color';
  }

  @override
  String get mg2_colorIceBlue => '冰蓝色';

  @override
  String get mg2_colorPink => '粉色';

  @override
  String get mg2_colorGold => '金色';

  @override
  String get mg2_colorMint => '薄荷绿';

  @override
  String get mg2_colorPurple => '紫色';

  @override
  String get mg2_colorOrange => '橙色';

  @override
  String mg2_mathGetCorrectToWin(int need, int total) {
    return '答对 $need/$total 题即可获胜';
  }

  @override
  String get mg2_emojiRemember => '记住这些表情符号！';

  @override
  String get mg2_emojiWasInSequence => '这个在序列里出现过吗？';

  @override
  String get mg2_emojiYes => '是！';

  @override
  String get mg2_emojiNo => '否';

  @override
  String mg2_emojiRoundWin(int correct, int total) {
    return '$correct/$total——本轮胜利！';
  }

  @override
  String mg2_emojiRoundMissed(int correct, int total) {
    return '$correct/$total——没记住！';
  }

  @override
  String mg2_emojiWinHint(int rounds, int need, int total) {
    return '赢下 $rounds 个回合  •  每轮需要答对 $need/$total';
  }

  @override
  String mg2_drawTraced(int done, int total) {
    return '已描绘 $done / $total';
  }

  @override
  String mg2_drawTapDot(int dot) {
    return '点击圆点  $dot  来描绘出爱心！';
  }

  @override
  String get mg2_drawPerfectTrace => '描绘得完美无缺！';

  @override
  String get mg2_puzzleSolved => '解开了！';

  @override
  String get mg2_puzzleSlideHint => '滑动拼块，按 1 → 8 的顺序排列';

  @override
  String mg2_puzzleMoves(int count, int total) {
    return '步数：$count / $total';
  }

  @override
  String get mg2_puzzleUndo => '撤销';

  @override
  String get mg2_puzzleTapHint => '点击缺口旁边的拼块来滑动它';

  @override
  String mg2_spotFound(int found, int total) {
    return '已找到 $found / $total';
  }

  @override
  String get mg2_spotOriginal => '原图';

  @override
  String get mg2_spotFindDiffs => '找出不同之处 →';

  @override
  String get mg2_spotTapHint => '点击右侧看起来不一样的格子！';

  @override
  String get mg3_perfect => '完美！';

  @override
  String get mg3_good => '很好！';

  @override
  String get mg3_miss => '错过！';

  @override
  String get mg3_tooEarly => '太早了！';

  @override
  String get mg3_tooLate => '太晚了！';

  @override
  String get mg3_rhythmTapInstruction => '当圆环碰到白色区域时点击！';

  @override
  String mg3_secondsCount(int count) {
    return '$count 秒';
  }

  @override
  String get mg3_correct => '正确！';

  @override
  String mg3_itWasEmoji(String emoji) {
    return '答案是 $emoji';
  }

  @override
  String get mg3_shadowFinalRound => '最后一轮！哪个表情符号藏在影子里？';

  @override
  String get mg3_shadowWhichEmoji => '哪个表情符号藏在影子里？';

  @override
  String get mg3_notAMatchTryAgain => '配对错误——再试一次！';

  @override
  String get mg3_nowTapMatchingHeart => '现在点击相配的爱心！';

  @override
  String get mg3_tapHeartToStartConnecting => '点击一颗爱心开始连线';

  @override
  String get mg3_colorPink => '粉色';

  @override
  String get mg3_colorBlue => '蓝色';

  @override
  String get mg3_colorYellow => '黄色';

  @override
  String mg3_correctOfTotal(int correct, int total) {
    return '答对 $correct / $total';
  }

  @override
  String get mg3_paintEachZoneInstruction => '给每个区域涂色！1️⃣ 粉色 · 2️⃣ 蓝色 · 3️⃣ 黄色';

  @override
  String get mg3_tapToPaint => '点击涂色';

  @override
  String mg3_tapStarFirst(int n) {
    return '先点击 ⭐ #$n！';
  }

  @override
  String mg3_tapStarNext(int n) {
    return '接下来点击星星 #$n！';
  }

  @override
  String get mg3_complete => '完成！';

  @override
  String get mg3_target => '目标：';

  @override
  String get mg3_nowTapAnotherTileToSwap => '现在点击另一块拼块来交换！';

  @override
  String get mg3_tapTileToSelectIt => '点击一块拼块选中它';

  @override
  String get mg4_you => '你';

  @override
  String get mg4_getReady => '准备好……';

  @override
  String get mg4_waitForIt => '等着…… 👀';

  @override
  String get mg4_tapNow => '现在点击！ ⚡';

  @override
  String get mg4_tooEarlyRound => '太早了！😤 本轮归她了';

  @override
  String get mg4_youWinRound => '你赢了！ 🎉';

  @override
  String mg4_nameWins(String name) {
    return '$name 赢了！ 😏';
  }

  @override
  String mg4_reactionBoth(int playerMs, String name, int waifuMs) {
    return '你 ${playerMs}ms · $name ${waifuMs}ms';
  }

  @override
  String mg4_reactionWaifuNotTapped(String name, int waifuMs) {
    return '$name ${waifuMs}ms · 你还没点';
  }

  @override
  String mg4_reactionWaifuTooEarly(String name, int waifuMs) {
    return '$name ${waifuMs}ms · 太早了！';
  }

  @override
  String get mg4_reactionInstruction => '看到 ⚡「现在点击！」时点击';

  @override
  String mg4_cardScore(int playerValue, int waifuValue) {
    return '（$playerValue 比 $waifuValue）';
  }

  @override
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue) {
    return '$name 赢了！ 😏（$waifuValue 比 $playerValue）';
  }

  @override
  String mg4_cardValue(int value) {
    return '（数值：$value）';
  }

  @override
  String mg4_isChoosing(String name) {
    return '$name 正在挑选…… 🤔';
  }

  @override
  String get mg4_pickYourCard => '选你的牌！';

  @override
  String get mg4_youChose => '你选了：';

  @override
  String mg4_cellsLeftClaimMore(int count, String name) {
    return '还剩 $count 格 · 抢到的要比 $name 更多！';
  }

  @override
  String mg4_numberYouGotIt(int ms) {
    return '你抢到了！ 🎉 ${ms}ms';
  }

  @override
  String mg4_numberWaifuFaster(String name, int ms) {
    return '$name 更快！ 😤 ${ms}ms';
  }

  @override
  String mg4_tapTarget(int target) {
    return '点击：$target';
  }

  @override
  String get mg4_findTapTarget => '先找出并点击目标数字！';

  @override
  String mg4_tapHeartsBeforeName(String name) {
    return '抢在 $name 之前点击爱心！';
  }

  @override
  String mg4_tapTileNext(int n) {
    return '接下来点击拼块 #$n！';
  }

  @override
  String get mg4_done => '🎉 完成！';

  @override
  String mg4_finishBeforeName(String name) {
    return '在 $name 之前完成！';
  }

  @override
  String mg4_tapTileFirst(int n) {
    return '先点击 #$n！';
  }

  @override
  String mg4_nextTile(int n) {
    return '下一个：#$n';
  }

  @override
  String mg4_bubbleInstruction(int count) {
    return '按 1 → $count 的顺序戳破气泡！';
  }

  @override
  String get profile_bondAndStats => '羁绊与战绩';

  @override
  String get profile_winRate => '胜率';

  @override
  String get profile_totalGames => '总对局数';

  @override
  String profile_galleryHint(String name) {
    return '赢下比赛并去商店逛逛，收集 $name 的图片。';
  }

  @override
  String get profile_personalityShy => '害羞又甜美';

  @override
  String get profile_personalityTsundere => '傲娇';

  @override
  String get profile_personalityFlirty => '撩人';

  @override
  String get profile_personalityCheerful => '活泼开朗';

  @override
  String get profile_personalityMysterious => '神秘莫测';

  @override
  String get levelmapFreePlay => '自由游玩';

  @override
  String get selectNext => '下一步 ♡';

  @override
  String get selectNextDuoVs1 => '下一步 ♡  （2 对 1）';

  @override
  String get selectNextPickRival => '下一步 ♡  （选择对手）';

  @override
  String selectLevelWins(int level, int wins) {
    return 'Lv.$level  •  $wins 胜';
  }

  @override
  String get selectPersonalityShy => '🌸 害羞又甜美';

  @override
  String get selectPersonalityTsundere => '❄️ 傲娇';

  @override
  String get selectPersonalityFlirty => '🌺 撩人';

  @override
  String get selectPersonalityCheerful => '🌿 活泼开朗';

  @override
  String get selectPersonalityMysterious => '🌙 神秘莫测';

  @override
  String get configTwoVsOne => '2 对 1 ♡';

  @override
  String get configVsYou => '对阵你 ♡';

  @override
  String get configPlay => '开始！  ♡';

  @override
  String get configDifficultyEasyName => '萌系简单';

  @override
  String get configDifficultyNormalName => '普通';

  @override
  String get configDifficultyHardName => '傲娇困难';

  @override
  String get configDifficultyEasyDesc => '轻松又有趣';

  @override
  String get configDifficultyNormalDesc => '均衡的挑战';

  @override
  String get configDifficultyHardDesc => '毫不留情——敢来挑战吗？';

  @override
  String get freeMemoryMatch => '记忆配对';

  @override
  String get freeSimonSays => 'Simon Says';

  @override
  String get freeHeartCatch => '接爱心';

  @override
  String get freeTapRush => '点击冲刺';

  @override
  String get freePatternMirror => '图案镜像';

  @override
  String get freeWordScramble => '单词拼字';

  @override
  String get freeBalloonPop => '戳气球';

  @override
  String get freeColorChain => '颜色接龙';

  @override
  String get freeMathSprint => '数学冲刺';

  @override
  String get freeEmojiSequence => '表情序列';

  @override
  String get game_youLabel => '你';

  @override
  String get game_powerUsed => '已使用';

  @override
  String get game_powerPeek => '窥看 ✨';

  @override
  String get game_powerFreeze => '冻结 ❄️';

  @override
  String get game_powerSwap => '交换 ♻️';

  @override
  String get game_powerDouble => '双倍 ♡♡';

  @override
  String get game_powerOracle => '神谕 🔮';

  @override
  String get game_powerDefault => '能力 ✨';

  @override
  String get game_secondsSuffix => ' 秒';

  @override
  String result_shareWinText(String name, String emoji) {
    return '我刚在《My Waifu Playground》中击败了 $name $emoji！ ♡';
  }

  @override
  String result_sharePlayText(String name, String emoji) {
    return '正在《My Waifu Playground》中和 $name $emoji 一起玩！ ♡';
  }

  @override
  String result_fallbackWin(String emoji) {
    return '$emoji 你太厉害了！下次我一定赢你…… ♡';
  }

  @override
  String result_fallbackDraw(String emoji) {
    return '$emoji 平局！我们真是天生一对~ ♡';
  }

  @override
  String result_fallbackLose(String emoji) {
    return '$emoji 下次好运！我会等你的 ♡';
  }

  @override
  String gift_shareUnlocked(String name, String emoji) {
    return '我刚在《My Waifu Playground》中解锁了 $name 的图片！$emoji';
  }

  @override
  String get gift_openBoxSemantics => '打开礼盒';

  @override
  String get store_allFilter => '全部';

  @override
  String get store_shareText => '✨ 我的 Waifus 图库';

  @override
  String get store_permissionDeniedBody =>
      '图库访问被拒绝。若要保存图片，请前往：\n\n设置 → 应用 → My Waifus TTT → 权限 → 照片 / 媒体\n\n并允许访问。';

  @override
  String get store_ownedBadge => '♡ 已拥有';

  @override
  String get store_freeLabel => '免费';

  @override
  String get waifus_personalityShy => '害羞';

  @override
  String get waifus_personalityTsundere => '傲娇';

  @override
  String get waifus_personalityFlirty => '撩人';

  @override
  String get waifus_personalityCheerful => '活泼开朗';

  @override
  String get waifus_personalityMysterious => '神秘';

  @override
  String get waifus_profile => '个人资料';

  @override
  String get history_win => '胜';

  @override
  String get history_loss => '败';

  @override
  String history_minutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String history_hoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String history_daysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get history_yesterday => '昨天';

  @override
  String get shell_typeDrawTrace => '描绘轨迹';

  @override
  String get shell_typePuzzleSlide => '拼图滑动';

  @override
  String get shell_typeSpotDiff => '找不同';

  @override
  String get shell_typeRhythmTap => '节奏点击';

  @override
  String get shell_typeShadowMatch => '影子配对';

  @override
  String get shell_typeHeartConnect => '爱心连线';

  @override
  String get shell_typeColorPaint => '涂色';

  @override
  String get shell_typeStarTrace => '星星描绘';

  @override
  String get shell_typeWaifuPuzzle => 'Waifu 拼图';

  @override
  String get shell_typeBubbleFloat => '气泡漂浮';

  @override
  String get shell_typeReactionDuel => '反应力对决';

  @override
  String get shell_typeColorTerritory => '颜色领地';

  @override
  String get shell_typeCardBattle => '卡牌战斗';

  @override
  String get shell_typeNumberDuel => '数字对决';

  @override
  String get shell_typeWhackBattle => '敲击大战';

  @override
  String get shell_typeTileRace => '拼块竞速';

  @override
  String get lvlTitle1 => '画出她的心 ✏️';

  @override
  String get lvlTitle2 => '记忆花瓣 🃏';

  @override
  String get lvlTitle3 => '仰望星星 ⭐';

  @override
  String get lvlTitle4 => '樱花雨 ♥';

  @override
  String get lvlTitle5 => '找找不同 🔍';

  @override
  String get lvlTitle6 => '彩虹花开 🎨';

  @override
  String get lvlTitle7 => '泡泡花园 🫧';

  @override
  String get lvlTitle8 => '花瓣风暴 ⚡';

  @override
  String get lvlTitle9 => 'Waifu 马赛克 🖼️';

  @override
  String get lvlTitle10 => '跟上她的节奏 🎵';

  @override
  String get lvlTitle11 => '比 Sakura 还快 ⚤️';

  @override
  String get lvlTitle12 => '花瓣领地 🗺️';

  @override
  String get lvlTitle13 => '绽放对决 🃏';

  @override
  String get lvlTitle14 => '花瓣计数 🔢';

  @override
  String get lvlTitle15 => '敲打花朵 🐹';

  @override
  String get lvlTitle16 => '花开竞速 🏁';

  @override
  String get lvlTitle17 => '樱桃鼓点 🥁';

  @override
  String get lvlTitle18 => '花瓣镜面 🔮';

  @override
  String get lvlTitle19 => '花语单词 🔤';

  @override
  String get lvlTitle20 => '花开算术 🔢';

  @override
  String get lvlTitle21 => '冰雪拼图 🧩';

  @override
  String get lvlTitle22 => '冻住的单词 🔤';

  @override
  String get lvlTitle23 => '暗影剪影 🌑';

  @override
  String get lvlTitle24 => '冰冷计算 🔢';

  @override
  String get lvlTitle25 => '爱心星座 💕';

  @override
  String get lvlTitle26 => '霜冻网格 🔮';

  @override
  String get lvlTitle27 => '冰雪节奏 🥁';

  @override
  String get lvlTitle28 => '冬日表情符号 😺';

  @override
  String get lvlTitle29 => '冰雪画布 🖌️';

  @override
  String get lvlTitle30 => '雪球爆爆乐 🎈';

  @override
  String get lvlTitle31 => '冰雪反应 ⚤️';

  @override
  String get lvlTitle32 => '冰冻领地 🗺️';

  @override
  String get lvlTitle33 => '雪花决斗 🃏';

  @override
  String get lvlTitle34 => '霜冻数字 🔢';

  @override
  String get lvlTitle35 => '雪球大战 🐹';

  @override
  String get lvlTitle36 => '暴风雪竞速 🏁';

  @override
  String get lvlTitle37 => '水晶爱心 ♥';

  @override
  String get lvlTitle38 => '冬日找不同 🔍';

  @override
  String get lvlTitle39 => '冰雪卡牌 🃏';

  @override
  String get lvlTitle40 => '霜冻序列 🎵';

  @override
  String get lvlTitle41 => '爱心雨 ♥';

  @override
  String get lvlTitle42 => '戳爆这些气球 🎈';

  @override
  String get lvlTitle43 => 'Hana 的涂鸦 ✏️';

  @override
  String get lvlTitle44 => '疯狂点击 ⚡';

  @override
  String get lvlTitle45 => '花卉表情符号 😺';

  @override
  String get lvlTitle46 => 'Hana 的花园 🃏';

  @override
  String get lvlTitle47 => '花瓣色彩 🎨';

  @override
  String get lvlTitle48 => '花园网格 🔮';

  @override
  String get lvlTitle49 => 'Hana 的节奏 🎵';

  @override
  String get lvlTitle50 => '花朵算术 🔢';

  @override
  String get lvlTitle51 => '花瓣反应 ⚤️';

  @override
  String get lvlTitle52 => '花园征服 🗺️';

  @override
  String get lvlTitle53 => '绽放卡牌 🃏';

  @override
  String get lvlTitle54 => '花朵数字 🔢';

  @override
  String get lvlTitle55 => '花园敲打 🐹';

  @override
  String get lvlTitle56 => '鲜花竞速 🏁';

  @override
  String get lvlTitle57 => 'Hana 的拼图 🧩';

  @override
  String get lvlTitle58 => '花束单词 🔤';

  @override
  String get lvlTitle59 => '花园找不同 🔍';

  @override
  String get lvlTitle60 => '星星花园 ⭐';

  @override
  String get lvlTitle61 => '极速圆圈 ⚡';

  @override
  String get lvlTitle62 => '电光画布 🖌️';

  @override
  String get lvlTitle63 => '节奏与序列 🎵';

  @override
  String get lvlTitle64 => '舞台表情符号 😺';

  @override
  String get lvlTitle65 => 'Miku 的卡牌 🃏';

  @override
  String get lvlTitle66 => '气球狂欢 🎈';

  @override
  String get lvlTitle67 => '电路镜面 🔮';

  @override
  String get lvlTitle68 => '粉丝爱心 ♥';

  @override
  String get lvlTitle69 => '舞台算术 🔢';

  @override
  String get lvlTitle70 => '打乱的歌词 🔤';

  @override
  String get lvlTitle71 => '舞台反应 ⚤️';

  @override
  String get lvlTitle72 => '舞台领地 🗺️';

  @override
  String get lvlTitle73 => '粉丝卡牌决斗 🃏';

  @override
  String get lvlTitle74 => '偶像数字 🔢';

  @override
  String get lvlTitle75 => '演唱会敲打 🐹';

  @override
  String get lvlTitle76 => '歌单竞速 🏁';

  @override
  String get lvlTitle77 => '舞台泡泡 🪷';

  @override
  String get lvlTitle78 => '霓虹爱心 💕';

  @override
  String get lvlTitle79 => '后台暗影 🌑';

  @override
  String get lvlTitle80 => 'Miku 的签名 ✏️';

  @override
  String get lvlTitle81 => '月亮鼓点 🥁';

  @override
  String get lvlTitle82 => '月光拼图 🧩';

  @override
  String get lvlTitle83 => '找出影子 🔍';

  @override
  String get lvlTitle84 => '黑暗剪影 🌑';

  @override
  String get lvlTitle85 => '月亮爱心 💕';

  @override
  String get lvlTitle86 => '星座 ⭐';

  @override
  String get lvlTitle87 => 'Rei 的肖像画 🖼️';

  @override
  String get lvlTitle88 => '虚空泡泡 🫧';

  @override
  String get lvlTitle89 => '月光画布 🖌️';

  @override
  String get lvlTitle90 => 'Rei 的插曲 ✏️';

  @override
  String get lvlTitle91 => '月亮反应 ⚤️';

  @override
  String get lvlTitle92 => '月光领地 🗺️';

  @override
  String get lvlTitle93 => '黑暗卡牌 🃏';

  @override
  String get lvlTitle94 => '夜晚数字 🔢';

  @override
  String get lvlTitle95 => '敲月亮 🐹';

  @override
  String get lvlTitle96 => '日蚀竞速 🏁';

  @override
  String get lvlTitle97 => '月落爱心 ♥';

  @override
  String get lvlTitle98 => '黑暗旋律 🎵';

  @override
  String get lvlTitle99 => '夜晚字母 🔤';

  @override
  String get lvlTitle100 => 'Rei 的盛大终章 🎈';

  @override
  String get storeItem_sakura_bg_default_name => 'Sakura 花园';

  @override
  String get storeItem_sakura_bg_default_desc => '柔软的樱花瓣轻轻飘落。开局即可解锁。';

  @override
  String get storeItem_sakura_bg_moon_name => '月下花瓣';

  @override
  String get storeItem_sakura_bg_moon_desc => '柔和月光下的樱花。神秘又迷人。';

  @override
  String get storeItem_sakura_bg_rainy_name => '雨中樱花';

  @override
  String get storeItem_sakura_bg_rainy_desc => '春雨绵绵中飘落的花瓣。苦甜交织的美。';

  @override
  String get storeItem_sakura_bg_bedroom_name => 'Sakura 的房间';

  @override
  String get storeItem_sakura_bg_bedroom_desc => '窥见她温馨芬芳的房间一角。非常私密哦。';

  @override
  String get storeItem_yuki_bg_default_name => '冰封湖面';

  @override
  String get storeItem_yuki_bg_default_desc => '倒映着冬日天空的静谧冰湖，一动不动。';

  @override
  String get storeItem_yuki_bg_snowfall_name => '静寂落雪';

  @override
  String get storeItem_yuki_bg_snowfall_desc => '淡蓝色的暮光中，雪花缓缓飘落。';

  @override
  String get storeItem_yuki_bg_aurora_name => '极光之夜';

  @override
  String get storeItem_yuki_bg_aurora_desc => '北极光在幽暗的冬夜天空中舞动。美得令人屏息。';

  @override
  String get storeItem_yuki_bg_secret_name => 'Yuki 的秘密';

  @override
  String get storeItem_yuki_bg_secret_desc => '温暖又亲密的画面，她绝不会承认自己给你看过。';

  @override
  String get storeItem_hana_bg_default_name => '热带绽放';

  @override
  String get storeItem_hana_bg_default_desc => '暖暖的午后光线下，热带鲜花艳丽绽放。';

  @override
  String get storeItem_hana_bg_sunset_name => '金色落日';

  @override
  String get storeItem_hana_bg_sunset_desc => '温暖的落日余晖，最适合浪漫的夜晚。';

  @override
  String get storeItem_hana_bg_pool_name => '秘密泳池';

  @override
  String get storeItem_hana_bg_pool_desc => '四周被奇花环绕的隐秘泳池。非常诱人。';

  @override
  String get storeItem_hana_bg_boudoir_name => 'Hana 的闺房';

  @override
  String get storeItem_hana_bg_boudoir_desc => '她的专属空间，充满温暖与神秘感。';

  @override
  String get storeItem_miku_bg_default_name => '草地梦境';

  @override
  String get storeItem_miku_bg_default_desc => '明媚欢快的草地，野花簇簇绽放。';

  @override
  String get storeItem_miku_bg_festival_name => '夏日祭典';

  @override
  String get storeItem_miku_bg_festival_desc => '温暖夏夜里的灯笼与烟花。';

  @override
  String get storeItem_miku_bg_rainbows_name => '彩虹世界';

  @override
  String get storeItem_miku_bg_rainbows_desc => '和 Miku 本人一样明亮缤纷。';

  @override
  String get storeItem_miku_bg_cozy_name => '温馨角落';

  @override
  String get storeItem_miku_bg_cozy_desc => '她在世上快乐的小角落，处处洋溢着欢乐。';

  @override
  String get storeItem_rei_bg_default_name => '紫罗兰黄昏';

  @override
  String get storeItem_rei_bg_default_desc => '昼夜交替之际，染上紫罗兰色的天空。';

  @override
  String get storeItem_rei_bg_stars_name => '星空天文台';

  @override
  String get storeItem_rei_bg_stars_desc => '在屋顶仰望宇宙，静谧而引人深思。';

  @override
  String get storeItem_rei_bg_void_name => '界限之间的虚空';

  @override
  String get storeItem_rei_bg_void_desc => '一处暧昧难言的空间。美丽又略带不安。';

  @override
  String get storeItem_rei_bg_sanctum_name => 'Rei 的圣所';

  @override
  String get storeItem_rei_bg_sanctum_desc => '她最私密的空间。她把这份信任给了你。';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsMusic => '音乐';

  @override
  String get settingsSoundEffects => '音效';

  @override
  String get settingsVibration => '振动';

  @override
  String get settingsNotifications => '通知';

  @override
  String get notifPromptTitle => '游戏提醒';

  @override
  String notifPromptBody(String name) {
    return '想让 $name 提醒你来一起玩吗？';
  }

  @override
  String get notifEnable => '开启';

  @override
  String get notifNotNow => '以后再说';

  @override
  String get notifDeniedBody =>
      '通知已关闭。请在系统设置 > 应用 > My Waifu Playground > 通知中允许。';
}
