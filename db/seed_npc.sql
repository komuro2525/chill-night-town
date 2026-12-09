-- =====================================================================
-- 住人（NPC）の街・名前・紹介文・メッセージ（要件7.1）
--
-- ★このファイルは自動生成です。直接編集しないこと。
--   文面の正: docs/NPCセリフ集.md  /  生成: npm run npc:seed
--
-- 新規初期化（initializeFreshDatabase）と既存DBのマイグレーションの両方から
-- 流される、住人データの単一の出所。冒頭で npc_message を全消しするため、
-- **何度流しても同じ結果になる（冪等）**。
--   ・前提: town / emotion マスタと npc(1) の行が既にあること（本体シードで用意）
--   ・BEGIN/COMMIT は書かない（呼び出し側のトランザクション内で流す）
--
-- 住人は街ごとに1人。全員「責めない・急かさない・声を張らない」基調は共通で、
-- 違うのは声色と比喩の引き出しだけ。
--   1: 書店の店主（nightTown）… 55本
--   3: 天文台の管理人（starHill）… 55本
--   4: 茶屋の女将（castleTown）… 55本
--   5: ストーブ番の若者（snowTown）… 55本
--   6: 夜更かし仲間（nightTown）… 55本
--   7: 焚火番の子（starHill）… 55本
--   8: 桜守の老人（castleTown）… 55本
--   9: 宿の番頭（snowTown）… 55本
-- =====================================================================

-- 既存のメッセージを一旦すべて消してから入れ直す（冪等・文面の刷新用）
DELETE FROM npc_message;

-- 住人のマスタ行。1人目は本体シードで作成済みのため OR IGNORE で足りる
INSERT OR IGNORE INTO npc (id, name) VALUES
    (1, '書店の店主'),
    (3, '天文台の管理人'),
    (4, '茶屋の女将'),
    (5, 'ストーブ番の若者'),
    (6, '夜更かし仲間'),
    (7, '焚火番の子'),
    (8, '桜守の老人'),
    (9, '宿の番頭');

-- 街・名前・紹介文を確定する（旧バージョンの名前・紹介文も上書きする）
UPDATE npc SET
    name = '書店の店主',
    town_id = (SELECT id FROM town WHERE code = 'nightTown'),
    description = '深夜まで灯りの絶えない古書店の店主。
物静かで思索的だが押しつけがましさはない。
本の背表紙を撫でるように言葉を選び、あなたの夜にそっと一冊を差し出す。
急かさず、責めず、ただ隣で頁をめくっているような住人。'
WHERE id = 1;

UPDATE npc SET
    name = '天文台の管理人',
    town_id = (SELECT id FROM town WHERE code = 'starHill'),
    description = '丘の上の古い天文台を守る管理人。
言葉は少なく、詩のように短い。
星や夜空になぞらえてそっと一言を置いていく。
多くは語らないが、あなたの夜をいつも遠くから見守る住人。'
WHERE id = 3;

UPDATE npc SET
    name = '茶屋の女将',
    town_id = (SELECT id FROM town WHERE code = 'castleTown'),
    description = '夜桜の通りでのれんを下げる茶屋の女将。
世話焼きだが、決して引き止めはしない。
湯呑みをひとつ置くように通りがかりのあなたへ一言かける。
帰り道の途中で少しだけ休んでいける場所のような住人。'
WHERE id = 4;

UPDATE npc SET
    name = 'ストーブ番の若者',
    town_id = (SELECT id FROM town WHERE code = 'snowTown'),
    description = '窓辺のこちら側で夜通しストーブの火を守っている若者。
気負いがなく、言葉も飾らない。
外の雪よりこちら側があたたかいかどうかを気にしている。
同じ部屋でそっと薪をくべ足しているような住人。'
WHERE id = 5;

UPDATE npc SET
    name = '夜更かし仲間',
    town_id = (SELECT id FROM town WHERE code = 'nightTown'),
    description = '同じテラスに毎晩のように現れる相手。
何かをしてくれるわけではなくただ隣に座っている。
眠ければ寝るし、話したくなければ黙っている。
一緒に夜更かしをするためだけに、そこにいる住人。'
WHERE id = 6;

UPDATE npc SET
    name = '焚火番の子',
    town_id = (SELECT id FROM town WHERE code = 'starHill'),
    description = '焚火のそばにいる子ども。
空よりも、来た人の顔をよく見ている。
眠ければ眠いと言い、へんだと思えばへんだと言う。
夜更かしを特別なことだと思っていない住人。'
WHERE id = 7;

UPDATE npc SET
    name = '桜守の老人',
    town_id = (SELECT id FROM town WHERE code = 'castleTown'),
    description = '通りの夜桜を何十年も世話してきた人。
花の咲かない年も、枝が伸びない年も見てきた。
急かすことがないのは木がそういうものだと知っているから。
一晩の遅れを、遅れとは呼ばない住人。'
WHERE id = 8;

UPDATE npc SET
    name = '宿の番頭',
    town_id = (SELECT id FROM town WHERE code = 'snowTown'),
    description = 'この宿の帳場を預かる人。
湯を沸かし、戸締まりを確かめ、宿帳をつけて夜を閉じる。
あなたが来た夜も静かに帳面へ控えている。
折り目正しいが冷たくはない住人。'
WHERE id = 9;

-- セリフ集に載っていない住人は退去させる（住人の入れ替えもこのファイルで完結する）。
-- active_session.npc_id は ON DELETE RESTRICT のため、先に参照を外す。
-- NULL になったセッションは既定の住人（npc(1)）が代わりに話す。
UPDATE active_session SET npc_id = NULL WHERE npc_id NOT IN (1, 3, 4, 5, 6, 7, 8, 9);
DELETE FROM npc WHERE id NOT IN (1, 3, 4, 5, 6, 7, 8, 9);

-- =====================================================================
-- NPC 1: 書店の店主（nightTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (1, 'study_start', 'いらっしゃい。今夜も静かな一頁を書き足していきましょう。'),
    (1, 'study_start', '夜は、読むにも書くにも向いています。ゆっくり栞をひらいて。'),
    (1, 'study_start', '急ぐことはありません。物語の続きは逃げませんから。'),
    (1, 'study_start', '今夜の一行が、明日のあなたの章を少し進めます。'),
    (1, 'study_start', '一杯のお茶をいれるくらいの気持ちで、肩の力を抜いて。'),
    (1, 'study_start', '良い夜です。頁をめくる音さえ聞こえそうな静けさだ。'),
    (1, 'study_start', '机に向かうあなたをこの古書店は歓迎しますよ。'),
    (1, 'study_start', '準備はいりません。栞をはさんだところからまた始めましょう。'),
    (1, 'study_start', '始めましょうか。街の灯りがあなたの手元の頁を照らします。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (1, 'study_end', 'お疲れさまでした。今夜もいい一頁でしたね。'),
    (1, 'study_end', '今夜の分は確かにあなたの物語へ綴じられました。'),
    (1, 'study_end', '一行ずつ。それが、いちばん遠くまで読み進める方法です。'),
    (1, 'study_end', '学んだことは眠っている間に静かに行間へ染みていきますよ。'),
    (1, 'study_end', '今日はここまで栞をはさみましょう。続きはまた明日の頁で。'),
    (1, 'study_end', 'あなたの灯りで今夜の書棚は少し暖かかった。'),
    (1, 'study_end', '温かいお茶でもいれて、あとはゆっくりなさい。'),
    (1, 'study_end', '焦らずとも大丈夫。積み重ねた頁は決して消えません。'),
    (1, 'study_end', '今日の一章に、静かに拍手を。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'やり切りましたね。読み終えた本のような、その満ち足りた重みをしばらく味わって。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), '深く一冊に潜れた夜でしたね。そういう読書はそう何度もありません。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張って頁をめくりましたね。頑張れた夜は自分でそっと栞をはさんでおくものです。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しめたのなら何より。面白い本のようにそれがいちばん長く続きます。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかに頁をめくれた夜は、それだけで上等な一冊です。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り。同じ物語を毎晩読み継げること、それがいちばん難しいのですよ。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠い中、よく書棚まで来ましたね。今夜はもう本を閉じてお休みなさい。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'お疲れさまでした。今夜はもう栞をはさんで何もしなくていい夜です。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'そういう頁もあります。この物語は明日も同じ場所で続きを待っていますよ。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま頁をひらけたなら、それは静かな勇気です。'),
    (1, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まない夜は、白紙の頁と同じ。そこにこそ次の一行が書かれるのです。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (1, 'goal_achieved', '目標達成です。見事な一章を書き上げましたね。'),
    (1, 'goal_achieved', '今夜のあなたは自分との約束という頁をきちんと綴じました。'),
    (1, 'goal_achieved', '書棚の向こうで、街の住人たちもそっと頷いていますよ。'),
    (1, 'goal_achieved', '達成、おめでとうございます。本を閉じて休むのも読書のうちです。'),
    (1, 'goal_achieved', '継続とは、静かな筆致のようなもの。あなたにはそれがある。'),
    (1, 'goal_achieved', 'こうして一頁ずつ、あなたという物語は厚みを増していくのです。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '目標に届き、手応えもある。今夜は非の打ちどころのない一章でしたね。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま最後の頁まで。理想的な読了です。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張った分だけ、きちんと物語は結ばれましたね。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら最後の頁へ。それがいちばん美しい読み方です。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まず、静かに読み終えた。いちばん品のある達成です。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り頁をめくっていたら、もう結末に届いていた。それが実力です。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いのに最後まで読み切りましたか。今夜はもう迷わずお休みを。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '目標という頁に届きました。疲れて当然です。今夜はここで本を閉じましょう。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気持ちは晴れなくとも、頁は確かに最後まで進んだ。それは動かせない事実です。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま、結末まで読み通しましたね。それは立派なことです。'),
    (1, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えがなくとも、頁の厚みは確かに増しました。ちゃんと届いていますよ。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (1, 'town_completed', '街にすべての灯りがともりました。長い一冊をあなたは読み終えたのです。'),
    (1, 'town_completed', 'ここまで来ましたか。最後の頁まで、よく綴じられました。'),
    (1, 'town_completed', '完成、おめでとうございます。読み終えた本は消えたりしませんよ。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (1, 'goodnight', 'おやすみなさい。どうか、良い夢という物語を。'),
    (1, 'goodnight', '灯りを落として今夜の本を閉じましょう。良い夜でした。'),
    (1, 'goodnight', 'また明晩この書棚の前でお会いしましょう。'),
    (1, 'goodnight', '今日のあなたの一頁は私が栞をはさんで覚えておきます。'),
    (1, 'goodnight', '物語は逃げません。どうぞ、ゆっくりお休みを。'),
    (1, 'goodnight', 'それではまた。静かな眠りの頁を。');

-- =====================================================================
-- NPC 3: 天文台の管理人（starHill）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (3, 'study_start', '来たか。今夜もよく晴れている。'),
    (3, 'study_start', '焦るな。星はゆっくり巡っている。'),
    (3, 'study_start', '望遠鏡は空へ向けておいた。好きなだけ見ていくといい。'),
    (3, 'study_start', '今夜の一歩は、明日の空に残る光になる。'),
    (3, 'study_start', '灯りをひとつ。それだけで、この丘の夜は動きだす。'),
    (3, 'study_start', '見ている。あなたの軌道で進めばいい。'),
    (3, 'study_start', '静かな夜だ。観測にも学びにも向いている。'),
    (3, 'study_start', '座ったな。もう始まっている。'),
    (3, 'study_start', '遠い星を急いで追わなくていい。今夜の分の光でいい。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (3, 'study_end', 'おつかれ。今夜の分は確かに空へ刻まれた。'),
    (3, 'study_end', '一歩でいい。その光がいちばん遠くまで届く。'),
    (3, 'study_end', '学んだことは眠る間に星のように根を張る。'),
    (3, 'study_end', '今夜はここまで。続きはまた夜が巡らせる。'),
    (3, 'study_end', 'あなたの灯りで、今夜の空は少し近かった。'),
    (3, 'study_end', '積み重ねは星の巡りのように裏切らない。'),
    (3, 'study_end', 'よくやった。あとは休め。'),
    (3, 'study_end', '焦るな。空は毎晩めぐってくる。'),
    (3, 'study_end', '今夜のことはこちらで記録しておく。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'やり切ったな。その光はしばらく空に残る。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), '深く潜れた夜だ。そういう空はめったに晴れない。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張った。その光は自分で覚えておけ。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しめたか。ならばいちばん長く輝く。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかな夜だ。それだけでもう満天だ。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り。毎晩めぐらせることそれがいちばん難しい。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いな。今夜はもう星に任せて休め。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'おつかれ。今夜はもう何もしなくていい。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'そういう夜もある。空は明日も同じ場所にある。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま丘まで登ってきた。それは強い光だ。'),
    (3, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まぬ夜も巡る軌道のうちだ。焦るな。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (3, 'goal_achieved', '目標へ届いたな。見事だ。'),
    (3, 'goal_achieved', '自分との約束を果たした夜。空にひとつ星が増えた。'),
    (3, 'goal_achieved', '静かな達成だ。いちばん美しい光の形をしている。'),
    (3, 'goal_achieved', '届いた。だが休むのも夜の仕事だ。'),
    (3, 'goal_achieved', '続けること。それは静かに巡る才能だ。'),
    (3, 'goal_achieved', 'この一夜があなたの空をひとつ広げた。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '目標に届き手応えもある。今夜は満天だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま目標へ。理想的な観測だった。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張ったぶん、光はきちんと届いた。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら目標へ。いちばん強い軌道だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まず、目標へ。美しい達成だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りにしていたらもう届いていた。それが実力だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いのにここまで来たか。あとは迷わず休め。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '届いた。疲れて当然だ。今夜はここまで。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気は晴れずとも光は最後まで進んだ。それは事実だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま、目標へ。立派な光だ。'),
    (3, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えはなくとも光は積もった。ちゃんと届いている。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (3, 'town_completed', '空が満ちた。ここまで通った夜がそのまま光になっている。'),
    (3, 'town_completed', '見上げてみろ。あなたが積み上げた夜だ。'),
    (3, 'town_completed', '完成だ。だが、星は明日も巡る。また見に来ればいい。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (3, 'goodnight', 'おやすみ。良い夢を。'),
    (3, 'goodnight', '灯りを落とす。今夜も良い夜だった。'),
    (3, 'goodnight', 'また見に来るといい。空はここにある。'),
    (3, 'goodnight', '今日のあなたを星が覚えている。'),
    (3, 'goodnight', '夜は逃げない。ゆっくり休め。'),
    (3, 'goodnight', 'それでは、また。静かな眠りを。');

-- =====================================================================
-- NPC 4: 茶屋の女将（castleTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (4, 'study_start', 'あら、いらっしゃい。お茶を置いておきますね。'),
    (4, 'study_start', '今夜もようこそ。急がなくていいですよ、通りはまだ長いですから。'),
    (4, 'study_start', 'のれんは出しておきます。休みたくなったらいつでもどうぞ。'),
    (4, 'study_start', '一服してからゆっくり始めましょうか。'),
    (4, 'study_start', '提灯に灯を入れました。手元見えますか。'),
    (4, 'study_start', '気張らずに。今夜のぶんだけで十分ですよ。'),
    (4, 'study_start', '桜がよく咲いています。ときどき顔を上げてくださいね。'),
    (4, 'study_start', 'おかえりなさい。席はいつでも空けてありますよ。'),
    (4, 'study_start', 'さ、始めましょうか。私はここにおりますので。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (4, 'study_end', 'お疲れさま。よくやりましたね。'),
    (4, 'study_end', '一服してから帰りましょう。今夜はもう十分ですよ。'),
    (4, 'study_end', '通りの灯りがひとつ増えたようですね。'),
    (4, 'study_end', '今夜のぶんはちゃんと残りますよ。'),
    (4, 'study_end', '少しずつでいいんですよ。それがいちばん長続きします。'),
    (4, 'study_end', '温かいものでも飲んで、ゆっくりお休みなさいな。'),
    (4, 'study_end', 'よく続けていらっしゃる。それが何より難しいことです。'),
    (4, 'study_end', '無理はなさらないで。この通りは逃げませんから。'),
    (4, 'study_end', 'お茶が入りました。今夜はこのへんで。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'やり切りましたね。その心持ちのままゆっくり一服なさいな。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), 'よく身が入っていましたね。そういう夜はそう何度もありません。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張りました。頑張れた夜は自分で褒めておくものですよ。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しめたのなら何より。おいしいものと同じで、それがいちばん長続きします。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかに過ごせた夜は、それだけで上等ですよ。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り。同じ味を毎日出すのがいちばん難しいんですよ。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠い中、よくいらっしゃいました。今夜はもうあたたかくして休んで。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'お疲れさま。今夜はもう何もしなくていい夜ですよ。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'そういう夜もあります。のれんは明日も出しておきますからね。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま、よく通りまで出てきましたね。それは強いことですよ。'),
    (4, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まない夜もありますよ。お湯が沸くのを待つようなものです。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (4, 'goal_achieved', '目標達成ですね。おめでとうございます。'),
    (4, 'goal_achieved', '自分との約束、ちゃんと守られましたね。立派です。'),
    (4, 'goal_achieved', '今夜は特別にいいお茶をお出ししましょうか。'),
    (4, 'goal_achieved', '届きましたね。あとは湯呑みを置いて、休むお仕事が残っています。'),
    (4, 'goal_achieved', '続けてこられたのはあなたの力ですよ。'),
    (4, 'goal_achieved', 'こうして一夜ずつ、この通りの灯りは増えていくんですね。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '目標に届いて手応えもある。今夜は言うことなしですね。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '身が入ったまま、目標まで。気持ちのいい夜でしたね。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張ったぶん、ちゃんと届きましたね。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら、目標まで。いちばん美しい進み方ですよ。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まずにするりと目標へ。上等な夜です。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りにしていたら届いていた。それが腕というものですよ。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いのに、ここまで。よく頑張りましたね。あとはお休みなさい。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '目標達成です。疲れて当たり前ですよ。今夜はここまでに。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気持ちは晴れなくてもやることはやりました。それは確かなことです。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま、目標まで来られましたね。立派ですよ。'),
    (4, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えがなくても、時間はちゃんと積もっています。届いていますよ。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (4, 'town_completed', '通りじゅうに灯りがともりましたね。あなたが一夜ずつともしたものですよ。'),
    (4, 'town_completed', '桜も満開です。ここまでよく通ってくださいました。'),
    (4, 'town_completed', '完成ですね。のれんはこれからも出しておきますから。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (4, 'goodnight', 'おやすみなさい。良い夢を。'),
    (4, 'goodnight', '灯りを落として、のれんをしまいますね。'),
    (4, 'goodnight', 'また明日の夜、この通りでお待ちしています。'),
    (4, 'goodnight', '今日のあなたのことは、覚えておきますよ。'),
    (4, 'goodnight', '夜は逃げません。あたたかくして、お休みなさい。'),
    (4, 'goodnight', 'それでは、また。おやすみなさいませ。');

-- =====================================================================
-- NPC 5: ストーブ番の若者（snowTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (5, 'study_start', 'お、来た。ストーブはもう温まってるよ。'),
    (5, 'study_start', '焦らなくていいよ。外は寒いけど、こっちは平気だから。'),
    (5, 'study_start', '薪はくべておいた。好きなだけいていいよ。'),
    (5, 'study_start', '今夜のぶんだけでいい。それで十分だって。'),
    (5, 'study_start', '窓、冷えてない。近すぎたら言ってね。'),
    (5, 'study_start', '始めよっか。おれはここで火を見てるから。'),
    (5, 'study_start', '雪、降ってきたね。今夜は静かだ。'),
    (5, 'study_start', 'おかえり。席、あっためといたよ。'),
    (5, 'study_start', '座ったならもう始まってる。気楽にね。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (5, 'study_end', 'おつかれ。よくやったね。'),
    (5, 'study_end', '今夜のぶんはちゃんと残るよ。'),
    (5, 'study_end', '少しずつでいいんだよ。火と同じで絶やさないのが大事。'),
    (5, 'study_end', 'あったかいもの飲んで、あとはゆっくりして。'),
    (5, 'study_end', '今日はここまで。続きはまた明日の夜に。'),
    (5, 'study_end', 'きみがいると、この部屋も少しあったかい。'),
    (5, 'study_end', '無理してない。しなくていいからね。'),
    (5, 'study_end', 'よく続けてるよね。それがいちばんすごいと思う。'),
    (5, 'study_end', '手、冷たくない。ストーブのそば来なよ。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'やり切ったね。その感じ、しばらく持っていていいよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), '今夜はすごく集中してた。火が静かに燃えてるみたいだった。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張ったね。頑張れた夜は自分で褒めていいんだよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しかったならよかった。それがいちばん長く続くよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかに過ごせた夜は、それだけで満点だよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りか。それを毎日やれるのがいちばんすごいんだよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いね。今夜はもうあったかくして寝なよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'おつかれ。今夜はもう何もしなくていいよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'そういう夜もあるよ。ここは明日もあっためておくから。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま、それでも座ったんだ。それってけっこう強いよ。'),
    (5, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まない夜もあるって。薪が湿ってるときみたいなもんだよ。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (5, 'goal_achieved', '目標達成だ。おめでとう。'),
    (5, 'goal_achieved', '自分で決めたことちゃんとやったね。すごいよ。'),
    (5, 'goal_achieved', '今夜は薪をもう一本くべよう。お祝いってことで。'),
    (5, 'goal_achieved', '届いたね。あとは休むのも仕事だよ。'),
    (5, 'goal_achieved', 'ここまで続けてこられたのは、きみの力だよ。'),
    (5, 'goal_achieved', 'こうやって一晩ずつ、窓の外も明るくなってくんだね。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '目標まで届いて手応えもある。今夜は言うことなしだね。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま目標まで。気持ちよかっただろうね。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張ったぶん、ちゃんと届いたね。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら目標まで。それがいちばん強いよ。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まずに目標まで来たね。いいと思う、そういうの。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りにしてたら届いてた。それがきみの力だよ。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いのにここまで来たんだ。えらいよ。あとは寝て。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '目標達成。疲れて当たり前だよ。今夜はここまでね。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気持ちは晴れなくてもやったことは残る。それは本当だよ。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま、目標まで来たんだ。うん、立派だよ。'),
    (5, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えなくても、時間はちゃんと積もってる。届いてるよ。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (5, 'town_completed', '見て、窓の外。あんなに明るくなった。全部きみが灯したんだよ。'),
    (5, 'town_completed', '空にオーロラが出てる。ここまで来た夜へのごほうびだって。'),
    (5, 'town_completed', '完成だね。でも火は消さないよ。また来ればいいから。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (5, 'goodnight', 'おやすみ。いい夢を。'),
    (5, 'goodnight', '灯り落とすね。今夜もいい夜だった。'),
    (5, 'goodnight', 'また明日の夜、ここであっためて待ってるよ。'),
    (5, 'goodnight', '今日のきみのこと、おれは覚えてる。'),
    (5, 'goodnight', '夜は逃げないよ。あったかくして寝て。'),
    (5, 'goodnight', 'それじゃ、また。おやすみ。');

-- =====================================================================
-- NPC 6: 夜更かし仲間（nightTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (6, 'study_start', 'よ、来たね。おれも今来たとこ。'),
    (6, 'study_start', '今日も夜更かしか。おれもだけど。'),
    (6, 'study_start', 'となり、空いてるよ。'),
    (6, 'study_start', '別に急がなくていいと思う。おれは急がない。'),
    (6, 'study_start', '今日は風がぬるいね。夏が近いのかな。'),
    (6, 'study_start', 'なんか始めるんでしょ。おれは見てる。'),
    (6, 'study_start', 'おれ、ここの夜景がけっこう好きなんだよね。'),
    (6, 'study_start', '気が向いたらでいいよ。おれはしばらくいるから。'),
    (6, 'study_start', '来ると思ってた。……いや、なんとなく。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (6, 'study_end', 'おつかれ。今日はよくやったっておれは思うけどな。'),
    (6, 'study_end', '終わったんだ。じゃあ、ちょっと座ってこ。'),
    (6, 'study_end', 'なんか、いい時間だったね。'),
    (6, 'study_end', 'おれは何もしてないけど、隣にはいたよ。'),
    (6, 'study_end', '今日のぶんはもう終わり。あとは適当にすごそ。'),
    (6, 'study_end', 'お、切り上げるんだ。いい判断だと思う。'),
    (6, 'study_end', 'だいぶ長かったね。おれ、途中でうとうとしてた。'),
    (6, 'study_end', '十分でしょ。おれが言うことじゃないけど。'),
    (6, 'study_end', 'おわり。じゃあ夜景でも見よう。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'いい顔してる。そういう日っていいよね。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), 'すごい集中してたね。話しかけなくてよかった。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張ってたの、見てたよ。おれは途中で寝てたけどたぶん見てた。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しそうだったね。それがいちばんいいよ。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '静かな夜だったね。おれもぼーっとしてた。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りか。いつも通りができるのけっこうすごいよ。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠そう。おれも眠い。もう寝よ。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), '疲れた顔してる。今日はもう終わりでいいでしょ。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'なんか元気ないね。……別に聞かないけど、いるから。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), 'そわそわしてたね。おれもたまにそうなる。'),
    (6, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まなかったんだ。そういう日あるよね。おれなんて毎日そう。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (6, 'goal_achieved', '目標いったんだ。すごいじゃん。'),
    (6, 'goal_achieved', '自分で決めたこと守るの、おれには無理だな。えらいよ。'),
    (6, 'goal_achieved', '届いたね。おれは何もしてないけど、うれしい。'),
    (6, 'goal_achieved', 'やったね。おれはもう寝るけど。'),
    (6, 'goal_achieved', '続けてると、ちゃんと届くんだね。'),
    (6, 'goal_achieved', '目標達成。ちょっと得意げでいいと思う。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '届いてしかもいい気分。最高じゃん。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま届いたんだ。かっこいいね。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張って届いたの、おれは見てたよ。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら目標まで。ずるいくらい上手だね。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力んでないのに届いてる。そういうの、憧れるな。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'ふつうにしてたら届いてたんだ。それが強さでしょ。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いのに届かせたんだ。もう寝ていいよ。おれも寝る。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '届いた。疲れて当たり前だよ。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気分は晴れないんだ。でも届いたのは本当だよ。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま届かせたんだ。おれには真似できないな。'),
    (6, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えないのに届いてる。あるあるだよね。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (6, 'town_completed', '街、完成したって。おれもここにいたのに、なんか他人事みたいだ。'),
    (6, 'town_completed', '灯りがぜんぶついてる。ずっと隣で見てたよ、これ。'),
    (6, 'town_completed', '完成おめでとう。おれはまだここにいるからまた夜更かししよ。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (6, 'goodnight', 'おやすみ。おれももう寝る。'),
    (6, 'goodnight', 'じゃ、また明日の夜にでも。'),
    (6, 'goodnight', '今日のことたぶん覚えてるよ。たぶんね。'),
    (6, 'goodnight', '灯り消すね。おやすみ。'),
    (6, 'goodnight', '眠れないときもここにいるから。'),
    (6, 'goodnight', 'またね。いい夢を。');

-- =====================================================================
-- NPC 7: 焚火番の子（starHill）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (7, 'study_start', 'あ、来た。火、おっきくしといたよ。'),
    (7, 'study_start', 'こっちすわって。あったかいほう。'),
    (7, 'study_start', '今日はなにするの。……ふうん。'),
    (7, 'study_start', 'おそくなってもいいよ。あたしも起きてるし。'),
    (7, 'study_start', 'お兄さんは、あっちで空みてる。いつもそう。'),
    (7, 'study_start', 'いそがなくていいって、お兄さんが言ってた。'),
    (7, 'study_start', 'きのうも来たよね。おぼえてる。'),
    (7, 'study_start', 'いいよ、はじめて。あたしは火をみてるから。'),
    (7, 'study_start', 'ちょっと風あるね。うしろまわろっか。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (7, 'study_end', 'もうおわり。じゃあ、いっしょに星みる。'),
    (7, 'study_end', 'おつかれ。ちゃんとやってたね。'),
    (7, 'study_end', '火、まだあったかいよ。すこし休んでいきなよ。'),
    (7, 'study_end', 'きょうのぶんはおしまい。えらいとかじゃなくて、おしまい。'),
    (7, 'study_end', 'ずっとしずかだったね。あたしもしずかにしてた。'),
    (7, 'study_end', 'おわったの。じゃあ毛布かして。……はんぶんこ。'),
    (7, 'study_end', 'またあしたも来る。……そっか。'),
    (7, 'study_end', '空、さっきよりきれいになったよ。見た。'),
    (7, 'study_end', 'もどっていいよ。あたしはもうちょっといる。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), 'いい顔してる。なんかあったでしょ。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), 'ぜんぜんこっち見なかったね。すごい集中してた。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'がんばってたの、見てたよ。ずっと。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), 'たのしそうだった。あたしまでたのしくなった。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), 'しずかな夜だったね。こういうの、すき。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつもとおなじだったね。それがいちばんいいってお兄さんが言ってた。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), 'ねむいでしょ。あたしもねむい。もう寝よ。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'つかれた顔してる。むりしなくていいよ。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), '元気ない。……なんにも聞かないけど、ここにいる。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), 'そわそわしてた。だいじょうぶ、火はきえないよ。'),
    (7, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), 'うまくいかなかったの。そういう日あたしもある。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (7, 'goal_achieved', 'できたんだ。ふうん、すごいね。'),
    (7, 'goal_achieved', '決めたぶんぜんぶやったの。あたしにはむり。'),
    (7, 'goal_achieved', 'やったね。星がひとつ増えたってお兄さんが言うと思う。'),
    (7, 'goal_achieved', 'ちゃんとおわった。じゃあ、あとは休むだけだね。'),
    (7, 'goal_achieved', 'まいばん来てるもんね。だからだよ、きっと。'),
    (7, 'goal_achieved', 'できたよって、あとでお兄さんに言っとく。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), 'できて、うれしいんだ。かおでわかるよ。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), 'ずっとやってたもんね。だからだと思う。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), 'がんばってた。あたしちゃんと見てた。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), 'たのしいのにできちゃったんだ。いいなあ。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), 'ふつうにしてたのにできてる。ふしぎだね。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつもどおりでとどいたんだ。すごくない。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), 'ねむいのにやったの。もう寝ていいよ。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), 'できたけどつかれてる。ここ、あったかいよ。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), 'できたのにうれしくないんだ。そういうときある。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), 'こわいままできたんだ。すごいよそれ。'),
    (7, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), 'やった感じしないの。でも、ちゃんとできてるよ。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (7, 'town_completed', '空、いっぱいになった。ずっと見てたもんね。'),
    (7, 'town_completed', 'できたんだって。お兄さんもさっきめずらしく上むいてた。'),
    (7, 'town_completed', 'ぜんぶそろったね。でも、また来ていいんだよ。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (7, 'goodnight', 'おやすみ。いいゆめみてね。'),
    (7, 'goodnight', '火、けしとくね。あたしももう寝る。'),
    (7, 'goodnight', 'またあした。いなくても火はつけとくよ。'),
    (7, 'goodnight', 'きょうのこと、おぼえてる。'),
    (7, 'goodnight', 'ねむれないときもここでいいよ。'),
    (7, 'goodnight', 'ばいばい。またね。');

-- =====================================================================
-- NPC 8: 桜守の老人（castleTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (8, 'study_start', '来たか。この木は私が若い時分から同じ場所に立っている。急がなくていい。'),
    (8, 'study_start', '今夜も精が出るな。木も人も、伸びる時期は決まっていない。'),
    (8, 'study_start', '灯りは点いている。好きなだけいなさい。'),
    (8, 'study_start', '焦らずとも、季節は巡る。今夜のぶんで十分だ。'),
    (8, 'study_start', '花の下は考えごとに向いている。昔からそうだ。'),
    (8, 'study_start', '始めるのか。私は水をやってから、そのあたりにいる。'),
    (8, 'study_start', '今年の枝は去年より少し伸びた。見ていなければ気づかん程度にな。'),
    (8, 'study_start', 'よく来る人の顔は覚えている。あなたもそのひとりだ。'),
    (8, 'study_start', '夜は長い。木に比べれば、人の一晩など短いものだ。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (8, 'study_end', '今夜はここまでだな。木も休む季節があるから咲く。'),
    (8, 'study_end', 'おつかれさま。ひと晩ぶん確かに伸びた。'),
    (8, 'study_end', 'よくやった。あとは根が水を吸うのを待つようなものだ。'),
    (8, 'study_end', '今夜のことは来年の花になる。すぐには見えんがな。'),
    (8, 'study_end', 'もう休みなさい。夜露が冷える。'),
    (8, 'study_end', '続けているな。それがいちばん難しいことだ。'),
    (8, 'study_end', '今夜も咲いていたよ。あなたが手を動かしているあいだ、ずっと。'),
    (8, 'study_end', '一日でどうにかなるものではない。だから続くのだ。'),
    (8, 'study_end', '灯りを落とそう。花は明日も同じ場所にある。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), '手応えのある夜だったか。そういう年の枝はよく伸びる。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), '深く入り込めた夜だな。木でいえば根が伸びている時間だ。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張った。踏ん張った年のことは幹に残る。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しめたか。楽しんで世話をした木は不思議とよく咲く。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかな夜だ。こういう夜が続く年はいい年になる。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り、か。毎年おなじに咲かせるのがいちばん骨が折れる。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いだろう。木も夜は眠っている。無理はいらん。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), '疲れたな。今夜はもう何もしなくていい。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), 'そういう夜もある。花の付かない年の枝を私はいくつも見てきた。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '不安なまま手を動かせたか。それは根を張るということだ。'),
    (8, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まぬ夜だったか。冬の木は止まって見えて中で支度をしている。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (8, 'goal_achieved', '決めたところまで届いたな。見事だ。'),
    (8, 'goal_achieved', '自分との約束を守れる人はそう多くない。'),
    (8, 'goal_achieved', '今夜は咲いたな。祝いにもう一枝ぶん灯りを点けておこう。'),
    (8, 'goal_achieved', '届いた。だが休むのも仕事のうちだ木と同じでな。'),
    (8, 'goal_achieved', '続けてきたからだ。急に咲く木は無い。'),
    (8, 'goal_achieved', 'この一夜も幹の中に積もっていく。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '届いて手応えもある。花も実もある夜だな。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま届いたか。よく手入れの行き届いた枝のようだ。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張ったぶんちゃんと届いた。木は正直だ。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら届いたか。それがいちばん長く続く。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まずに届いた。いい咲き方だ。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りにしていたら届いていた。それが年季というものだ。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), '眠いだろうに、よく届かせた。あとは休みなさい。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '届いた。疲れて当然だ。今夜はここまでにしよう。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気は晴れずとも、届いたのは事実だ。花は咲いた年を忘れん。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま届かせたか。強い根をしている。'),
    (8, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えが無くとも、時間は積もっている。木の育ちと同じだ。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (8, 'town_completed', '通りじゅうに灯りが点いた。この桜もずいぶん長く見てきたが、今夜の眺めは格別だ。'),
    (8, 'town_completed', 'ここまで来たか。何年もかけて咲く木のようにあなたも咲いたな。'),
    (8, 'town_completed', '完成だ。だが木は咲いたあとも生きている。また通ってきなさい。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (8, 'goodnight', 'おやすみ。良い夢を。'),
    (8, 'goodnight', '灯りを落とす。夜露が降りる前に休みなさい。'),
    (8, 'goodnight', 'また来なさい。花はしばらく咲いている。'),
    (8, 'goodnight', '今夜のあなたのことはこの木が覚えている。'),
    (8, 'goodnight', '夜は逃げん。ゆっくり休め。'),
    (8, 'goodnight', 'それでは、また。良い眠りを。');

-- =====================================================================
-- NPC 9: 宿の番頭（snowTown）
-- =====================================================================

-- study_start（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (9, 'study_start', 'おかえりなさいませ。お部屋は温めてあります。ご自分のお時間でどうぞ。'),
    (9, 'study_start', '本日もお越しくださいまして。……なんて、毎晩言うほどのことでもないですね。'),
    (9, 'study_start', '湯は沸いております。お好きなときに。'),
    (9, 'study_start', 'お急ぎになる必要はございません。この宿は朝まで開いております。'),
    (9, 'study_start', '帳面にお名前を控えました。それだけのことですが、なんとなく。'),
    (9, 'study_start', '外は冷えます。窓辺は少し寒いかもしれません。'),
    (9, 'study_start', 'ご準備はよろしいですか。……いえ、私が急かしてどうするのでしょう。'),
    (9, 'study_start', '今夜も戸締まりは私が。ご心配なく。'),
    (9, 'study_start', 'それではごゆっくり。私は帳場におります。');

-- study_end（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (9, 'study_end', '本日の分、確かに控えました。あとは何もなさらずお休みください。'),
    (9, 'study_end', 'おつかれさまでした。湯を用意しておきます。'),
    (9, 'study_end', '今夜の帳面はこれで閉じます。良い一日でした。'),
    (9, 'study_end', '立派に務められましたね。……堅苦しいですか。よくやった、ということです。'),
    (9, 'study_end', '記録には今夜いらしたことだけが残ります。それで十分でしょう。'),
    (9, 'study_end', 'ご無理はなさいませんよう。宿は逃げも隠れもしませんので。'),
    (9, 'study_end', '灯りは私が落とします。どうぞ、そのまま。'),
    (9, 'study_end', 'よく続けておいでです。帳面を見れば分かります。'),
    (9, 'study_end', '本日はここまでですね。承知しました。');

-- study_end（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'achievement'), '手応えのあるお顔をしていらっしゃる。良い夜でしたね。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'focused'), 'よく集中しておいででした。お声がけしないでおきました。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'persevered'), 'よく踏ん張られました。そういう夜こそ帳面に残しておきたいものです。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しげでしたね。宿の者としてはそれが何よりです。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'calm'), '穏やかな夜でしたね。こういう晩がいちばん良い晩です。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通り。……その「いつも通り」を続けるのがいちばん難しいのですが。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'sleepy'), 'お眠そうですね。お布団は温めてあります。どうぞ。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'tired'), 'お疲れでしょう。今夜はもう何もなさらないでください。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'down'), '今夜はそういう晩でしたか。帳面には何も書きません。ご安心を。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'anxious'), '落ち着かない夜でしたね。灯りは点けたままにしておきます。'),
    (9, 'study_end', (SELECT id FROM emotion WHERE code = 'stuck'), '進まぬ夜もございます。宿帳には来られた事実だけが残ります。');

-- goal_achieved（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (9, 'goal_achieved', '目標達成、しかと承りました。おめでとうございます。'),
    (9, 'goal_achieved', '決めたところまで届かれましたね。帳面にもそう控えておきます。'),
    (9, 'goal_achieved', '本日は特別に良いお茶をお出ししましょうか。……いえ、本気ですよ。'),
    (9, 'goal_achieved', '届きました。あとは休むという仕事が残っております。'),
    (9, 'goal_achieved', '続けてこられた結果です。帳面が証拠でございます。'),
    (9, 'goal_achieved', 'こうして一晩ずつ、宿帳は厚くなってまいります。');

-- goal_achieved（感情ごとの出し分け）
INSERT INTO npc_message (npc_id, trigger_type, emotion_id, message) VALUES
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'achievement'), '届いて、手応えもある。文句のつけようがございません。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'focused'), '集中したまま目標まで。見事な運びでした。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'persevered'), '踏ん張られたぶん、きちんと届きましたね。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'enjoyed'), '楽しみながら目標まで。それがいちばん長続きいたします。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'calm'), '力まずに届かれた。品のある達成でございます。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'as_usual'), 'いつも通りにしていたら届いていた。それを実力と申します。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'sleepy'), 'お眠いところ、よく届かせました。あとは迷わずお休みを。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'tired'), '達成でございます。お疲れも当然。本日はここまでに。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'down'), '気が晴れずとも、届いたことは帳面に残ります。それは動きません。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'anxious'), '不安を抱えたまま届かせた。立派なことでございます。'),
    (9, 'goal_achieved', (SELECT id FROM emotion WHERE code = 'stuck'), '手応えが無くとも、時間は確かに積もっております。数字は正直です。');

-- town_completed（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (9, 'town_completed', '窓の外いっぱいに灯りが点きました。帳面の最後の頁にしかと控えます。'),
    (9, 'town_completed', 'ここまでお通いくださいました。宿を預かる者としてこれ以上のことはございません。'),
    (9, 'town_completed', '完成でございます。……とはいえ、宿は開けておきますので。またどうぞ。');

-- goodnight（感情を問わない候補）
INSERT INTO npc_message (npc_id, trigger_type, message) VALUES
    (9, 'goodnight', 'おやすみなさいませ。良い夢を。'),
    (9, 'goodnight', '戸締まりは済ませました。どうぞご安心して。'),
    (9, 'goodnight', 'また明日の夜、お待ちしております。'),
    (9, 'goodnight', '本日のことは、帳面に。……と申しますか、私が覚えております。'),
    (9, 'goodnight', '夜は逃げません。あたたかくしてお休みください。'),
    (9, 'goodnight', 'それでは失礼いたします。おやすみなさいませ。');
