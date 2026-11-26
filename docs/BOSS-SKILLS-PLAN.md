# Kế hoạch thiết kế lại đòn đánh của boss (chủ game duyệt 2026-11-26: "Duyệt, làm bước 1")

Số giây và độ rộng là số đầu tiên, chủ game chỉnh khi chơi. Bước 1 (động cơ máy chủ), bước 2 (client vẽ 3 giai đoạn)
và bước 3 (Bramblehorn làm mẫu, chờ chủ game xem) đã làm: `docs/WEAPONS.md` §5e.

## 1. Hôm nay đang có gì

**Boss trong game (8 con, 19 chiêu):**

| Vùng | Mini Boss | Boss vùng |
|---|---|---|
| Sunny Meadow | Rotbloom (hoa xác thối trên lưng): Pollen Shockwave, Root Snare | Bramblehorn (nêm thấp, 2 sừng gỗ gai): Thorn Charge, Bramble Burst, Horn Toss |
| Mushroom Grove | Sporegorge (túi bào tử, miệng há): Spore Burst, Gorge Bite | Hollowheart (vương miện cành chết, tim rune): Den Slam, Root Grasp, Heart Pulse |
| Ember Lava | Magmaw (miệng nóng chảy nửa thân): Magma Stomp, Molten Chomp | Calderos (mặt nạ đá đen, bờm lửa): Eruption, Mane Lash, Meteor Rain |
| Frozen Ice | Rimetusk (bướu lông, 2 ngà băng): Tusk Charge, Frost Breath | Frostmaw (thân xanh thẫm, lốc tuyết bên trong): Blizzard, Glacier Gore, Frost Gale |

**Boss mới chủ game thiết kế (đã có hình, mô hình 3D và động tác, CHƯA có trong trận):** Mossgorge, Thornmaw,
Duskglob, Veilgullet, Emberclot, Cruciblob, Glazeglut, Glaciergut; World Boss King Goo, Queen Nyx và đoàn tùy tùng
(Royal Lancer, Gemstone Golem, Ring Keeper). Ba vùng sau (Drowned Reef, Storm Peaks, Crystal Hollows: 12 boss + 3
World Boss) mới có hình và mô hình, chưa thiết kế luật: để vòng sau, khi thiết kế vùng.

**3 giai đoạn hôm nay:**

| Giai đoạn | Có | Thiếu |
|---|---|---|
| Tụ lực | 1.2 s cho mọi chiêu; thân phát sáng màu vùng, hiệu ứng tụ lực, một vòng tròn đỏ trên đất | mọi chiêu dài như nhau; chỉ có hình tròn |
| Phóng skill | một hiệu ứng nổ tại chỗ | phóng và va chạm xảy ra CÙNG một lúc: không có gì bay, lao, lan ra; không tia, không đạn, không nổ trễ |
| Va chạm | đòn đánh thường của boss + khựng 0.18 s + chớp trắng | slime nào cũng trúng một kiểu; không bị hất tung, đóng băng, quấn rễ, kéo lại... |

Thêm hai chỗ chưa công bằng: vòng đánh dấu đi theo mục tiêu, nên con bị nhắm không bao giờ tránh được; và boss dùng
chiêu theo lượt (cứ mỗi 4 đòn), không theo tình huống (slime đứng trước mặt, đứng túm lại, đứng xa).

## 2. Việc làm chung một lần cho mọi boss (động cơ)

1. **Mỗi chiêu có 3 giai đoạn ghi bằng số:** tụ lực (0.8-2 s, chiêu càng nặng càng lâu), phóng (0-0.8 s: thời gian
   bay, lao, lan), va chạm (máu mất đúng lúc đòn chạm tới, rồi phản ứng trên slime).
2. **Hình vùng đánh:** tròn, nón phía trước, đường thẳng/làn, vành khuyên (giữa an toàn), nhiều vòng nhỏ, vũng ở lại.
   Vùng **khóa chỗ** lúc bắt đầu tụ lực: ai bước ra kịp là tránh được, kể cả con bị nhắm. Chiêu cắn/húc một con thì
   vẫn bám con đó (không né được, chỉ chịu được: hợp Guardian).
3. **Chọn chiêu theo tình huống:** mỗi chiêu có thời gian hồi và một điều kiện (nón khi có slime trước mặt, vòng khi
   slime túm lại, ném xa khi có slime bắn tầm xa), giữ khoảng cách chung 3 s để hai chiêu không chồng nhau.
4. **Slime biết né mọi hình** (nối vào bộ não lớp vừa làm: hôm nay chỉ né hình tròn).
5. **Pha theo máu:** Mini Boss 50%, Boss vùng 60% và 30% (+ gọi quái phụ, nổi điên sau 120 s), World Boss 70/40/15%.
6. **Phía người xem:** đọc 3 giai đoạn từ dữ liệu: thân boss làm động tác tụ lực, hình đánh dấu đầy dần; hiệu ứng phóng
   bay/lan đúng thời gian; mỗi chiêu một hiệu ứng va chạm riêng trên từng slime và một phản ứng (hất lùi, tung lên,
   quấn, đóng băng, kéo lại, cháy sém).
7. **Không rung camera** (luật chủ game); khựng hình chỉ ở máy người chơi như hôm nay.

Phần riêng từng boss chỉ là dữ liệu: hình vùng, số giây, sức đánh, tên hiệu ứng.

## 3. Bộ chiêu từng boss

Mỗi dòng: **Tên** (hình vùng) — Tụ lực · Phóng · Va chạm.

### Sunny Meadow

**Rotbloom** (Mini Boss)
- **Pollen Shockwave** (tròn quanh nó) — 1.2 s: bông hoa khép lại, phồng to, hút phấn vàng · 0.4 s: hoa bung, sóng phấn lan ra · slime dính phấn, hắt xì lảo đảo (choáng 0.6 s).
- **Root Snare** (vòng nhỏ dưới 1 slime) — 1.0 s: vết nứt đất chạy từ nó tới chỗ slime · 0.3 s: rễ trồi lên · dây leo quấn, đứng yên 1 s.
- 50%: sóng phấn rộng hơn.

**Mossgorge** (Mini Boss mới)
- **Root Lash** (nón trước mặt) — 1.2 s: hai móc rễ giơ ngược ra sau, rêu dựng · 0.3 s: quất quét nón · hất lùi, rêu bám chậm 2 s.
- **Pollen Volley** (2 vòng ở hàng sau) — 1.2 s: bướu rêu phồng · 0.7 s: 2 bọc phấn bay vòng cung · bọc vỡ thành mây phấn xanh.
- 50%: Root Lash rộng hơn 15%.

**Bramblehorn** (Boss vùng)
- **Thorn Charge** (làn thẳng tới mục tiêu) — 1.4 s: cào đất, cúi sừng, làn hiện trên đất · 0.5 s: lao theo làn · slime trên làn bị hất văng sang bên, con cuối làn trúng nặng.
- **Bramble Burst** (tròn quanh nó) — 1.2 s: bụi gai trên lưng dựng đứng, rung · 0.3 s: gai bắn tỏa ra · gai cắm, choáng 0.4 s.
- **Horn Toss** (1 slime trước mặt) — 1.0 s: hạ sừng sát đất · hất · slime bị tung lên cao, rơi xuống phía sau.
- 60%: lao nhanh hơn; 30%: đánh mạnh hơn.

**Thornmaw** (Boss vùng mới)
- **Briar Arc** (nón rộng trước mặt) — 1.4 s: ba sừng gai ngả về sau, miệng răng cưa há · 0.3 s: vung thành cung gai · vết cào xanh độc, hất lùi.
- **Buried Seed** (2 vòng sau lưng đội, nổ trễ) — 1.0 s: nhổ 2 hạt xuống đất · hạt nằm 0.8 s, mầm lớn dần · nổ thành bụi gai.
- **Spine Ring** (vành khuyên: sát nó hoặc xa nó là an toàn) — 1.5 s: thân co lại · 0.4 s: gai mọc thành vòng · slime trong vành bị đâm tung lên.
- 60%: gọi 1 Vineclot, Briar Arc rộng hơn; 30%: gọi 1 Bristlegoop, đánh mạnh hơn.

### Mushroom Grove

**Sporegorge** (Mini Boss)
- **Spore Burst** (tròn quanh nó) — 1.2 s: các túi bào tử phồng, rỉ khói xanh · 0.5 s: túi nổ, mây lan · slime phủ bụi xanh, ho, choáng 0.5 s.
- **Gorge Bite** (1 slime trước mặt) — 0.9 s: há rộng, rướn người · đớp · bị ngoạm rồi nhổ văng ra sau.

**Duskglob** (Mini Boss mới)
- **Murk Ring** (vành khuyên) — 1.3 s: con mắt đen nhắm lại, bóng tối loang thành vành · 0.4 s: vành bùng lửa tím · slime bị nhuộm tối, chậm.
- **Gloom Flare** (vòng dưới 1 slime tầm xa) — 1.0 s: bóng đèn bào tử sáng dần · 0.6 s: tia tím bay tới · nổ chớp tím.
- 50%: vành rộng hơn.

**Hollowheart** (Boss vùng)
- **Den Slam** (vòng tại chỗ mục tiêu đứng, khóa chỗ) — 1.4 s: ngồi thụp, gầm · 0.6 s: nhảy lên, đáp xuống · đất nứt, slime văng ra ngoài.
- **Root Grasp** (3 vòng nhỏ dưới 3 slime) — 1.2 s: cành chết trên vương miện nhúc nhích · 0.3 s: tay rễ trồi lên · rễ giữ, chậm 50% 3 s.
- **Heart Pulse** (tròn quanh nó) — 1.5 s: trái tim rune đập nhanh dần, sáng xuyên thân · 0.5 s: sóng rune lan ra · bị đẩy lùi, choáng 0.5 s.

**Veilgullet** (Boss vùng mới)
- **Veil Spill** (2 vũng ở lại 3 s) — 1.2 s: màn nấm nhỏ giọt · 0.6 s: 2 bãi nhầy bay tới · ai đứng trong vũng mất máu dần.
- **Spore Lance** (đường thẳng mảnh tới hàng sau) — 1.4 s: miệng gom ánh xanh độc · 0.3 s: tia bắn · slime trúng cháy xanh.
- **Mold Drain** (1 slime trước mặt) — 1.0 s: màn nấm vươn ra · chụp · sợi nấm hút sức slime về nó (nó hồi máu).
- 60%: gọi 1 Mucogrip; 30%: gọi 1 Sporepop.

### Ember Lava

**Magmaw** (Mini Boss)
- **Magma Stomp** (tròn quanh nó) — 1.2 s: nhấc thân, dung nham sôi trong miệng, đất đỏ dần · 0.3 s: dậm xuống · dung nham tóe, slime tung lên, cháy sém.
- **Molten Chomp** (1 slime trước mặt) — 0.9 s: há miệng nhỏ giọt dung nham · 2 cú đớp · vết cháy cam.

**Emberclot** (Mini Boss mới)
- **Heat Ring** (vành khuyên quanh nó) — 1.3 s: lớp vỏ nứt, lõi đỏ rực · 0.4 s: vòng nhiệt bùng · cháy sém, hất lùi.
- **Spark Lob** (2 vòng hàng sau) — 1.0 s: hàm nóng chảy gom tia lửa · 0.7 s: 2 cục lửa bay cung · nổ tàn lửa.

**Calderos** (Boss vùng)
- **Eruption** (vòng nhỏ dưới mỗi slime) — 1.6 s: khe mắt trắng rực, bờm lửa cao dần · 0.8 s: cột lửa phun lên trời, cục lửa rơi xuống · mỗi vòng nổ, choáng 0.6 s.
- **Mane Lash** (nón ngắn trước mặt) — 1.0 s: bờm lửa ngả về sau · 0.3 s: quất thành quạt lửa · hất lùi, cháy.
- **Meteor Rain** (3 vòng quanh 1 slime, rơi lần lượt) — 1.2 s: magma tràn dưới mặt nạ · 3 tảng đá bay cung, cách nhau 0.3 s · mỗi tảng nổ đá vụn.

**Cruciblob** (Boss vùng mới)
- **Molten Fan** (nón dài, hẹp) — 1.4 s: vương miện dung nham sôi trào · 0.4 s: phun lửa · cháy, chậm.
- **Vent Core** (2 chỗ phun trễ) — 1.0 s: 2 vết nứt sáng trên đất · nằm 0.8 s · cột dung nham phun lên rồi tắt (không để lửa lại).
- **Backflash** (cung phía sau lưng) — 1.2 s: vai đen nứt sáng · 0.3 s: lóe ngược ra sau · hất văng kẻ đứng sau.
- 60%: gọi 1 Cindergob; 30%: gọi 1 Slagspawn.

### Frozen Ice

**Rimetusk** (Mini Boss) — đổi Frost Breath, vì Glazeglut đã có hơi thở hình nón
- **Tusk Charge** (làn thẳng, húc 2 lần) — 1.2 s: hạ ngà, hơi lạnh phì ra · 0.4 s: lao theo làn · húc 2 cú, slime trượt lùi trên băng.
- **Rime Stomp** (mới, tròn quanh nó) — 1.2 s: nhấc chân trước, lông tuyết dựng · 0.3 s: dậm, gai băng mọc thành vòng · đóng băng chân, chậm 40% 2 s.

**Glazeglut** (Mini Boss mới)
- **Frost Gasp** (nón trước mặt) — 1.2 s: hít vào, thân trong suốt mờ đi · 0.4 s: thở luồng băng · phủ sương, chậm 30% 2 s.
- **Ice Bite** (1 slime gần nhất) — 1.0 s: hàm răng băng mở rộng, 2 sừng ngả · cắn · nứt băng, đòn nặng.
- 50%: Frost Gasp dài hơn.

**Frostmaw** (Boss vùng)
- **Blizzard** (tròn lớn quanh nó) — 1.6 s: lốc tuyết trong thân quay nhanh dần · 0.6 s: bão tuyết tỏa ra · choáng 0.7 s, phủ tuyết.
- **Glacier Gore** (1 slime trước mặt) — 1.2 s: cúi 2 sừng băng · húc · slime văng, mảnh băng vỡ.
- **Frost Gale** (làn rộng thẳng phía trước) — 1.4 s: há hàm gầm, gió lạnh gom vào · 0.6 s: luồng gió quét · đẩy lùi, chậm 50% 2.5 s.

**Glaciergut** (Boss vùng mới)
- **Hail Rails** (3 làn song song) — 1.5 s: hai gờ băng trên lưng sáng · 0.5 s: mưa đá chạy dọc 3 làn · nứt băng.
- **Frozen Shell** (khiên 15% máu) — 1.0 s: lõi ngực nứt sáng · vỏ băng bọc thân · phải đánh vỡ vỏ.
- **Sleet Crash** (vòng vào chỗ đội hồi máu/bắn xa) — 1.2 s: nâng thân · 0.6 s: nhảy đập · sóng băng, chậm.
- 60%: gọi 1 Sleetgrip; 30%: gọi 1 Hailburst.

### World Boss (làm cùng Heart Raid, sau cùng)

**King Goo** — kẻ đứng yên, xanh hoàng gia, vàng, pha lê
- **Royal Slam** (nón trước) — 1.5 s: vương miện sáng, thân nhún cao · 0.5 s: đập xuống · sóng thạch, hất, chậm.
- **Prism Ray** (tia thẳng qua slime nhiều máu nhất) — 1.5 s: viên pha lê gom 7 màu · 0.4 s: tia lăng kính · lóa sáng cầu vồng.
- **Goo Tide** (pha 2, vòng rộng) — 1.5 s: hít vào phình to · 0.8 s: sóng thạch tràn ra · bị cuốn, chậm 45%.
- **Crown Nova** (pha 2, cả sân; sát nó chỉ mất nửa) — 2.0 s: vương miện bay lên trên đầu · 0.6 s: nổ sóng sáng · trúng hết, đứng gần nhẹ hơn.
- **Crown Barrage** (pha 3, vòng nhỏ dưới các slime xa nhất) — 1.2 s: mảnh pha lê bay quanh vương miện · rơi lần lượt · vỡ pha lê.
- **Prismatic Ward** (pha 3, khiên 6 s) — vỏ pha lê bọc thân; vỡ ngay khi Ring Keeper chết.
- Tùy tùng: Royal Lancer (lao thương theo đường thẳng), Gemstone Golem (dậm vòng tròn), Ring Keeper (vòng mảnh bắn 3 con gần nhất).

**Queen Nyx** — kẻ săn gương, tím đen, bạc, mảnh gương (ngược với vua)
- **Umbral Rift** (dịch chuyển) — chỗ đi và chỗ đến đều hiện dấu 1.2 s · biến vào khe tối · hiện ra, nổ bóng tối tại chỗ đáp.
- **Rift Lash** (nón trước) — 1.0 s: móng bóng tối dài ra · quất · bị trói bóng, đánh yếu đi.
- **Mirror Echo** (pha 2-3) — bản sao gương của slime mạnh nhất người chơi, 18 s.
- **Night Spiral** (pha 3, chuỗi vòng xoắn ốc từ nó ra) — 1.5 s: mảnh gương xoay quanh · nổ lần lượt từ trong ra ngoài.
- **Umbral Cage** (pha 3, vành khép dần vào) — 1.5 s: vòng gương dựng quanh đội · khép lại · ai còn trong vòng bị nhốt và mất máu.
- **Void Nova** (pha 4, cả sân; đứng XA nhẹ hơn, ngược với vua) — 2.0 s: thân hút ánh sáng · nổ hư không.

## 4. Hiệu ứng lấy từ đâu

1. Thư viện VfxLib trước: giữ những cái đang hợp (bramble_rage, umbral_growl, meteor_crash, frost_howl, blizzard...);
   811 hình trong thư viện phần lớn chưa ai dùng. Hiệu ứng mới thêm vào thư viện (một phiên làm việc mở trong
   thư viện), rồi đưa vào game.
2. Gói hiệu ứng của chủ game, rồi hình ChatGPT cho phần thiếu (hình đánh dấu nón, làn, vành khuyên theo từng vùng).
3. Không vẽ hình bằng code; không lấy hiệu ứng con này đổi màu thành con khác: mỗi boss một bộ riêng.

## 5. Điện thoại yếu

Một chiêu boss tối đa ~120 hạt (máy yếu một nửa); chỉ một chiêu boss một lúc (cách 3 s); hình đánh dấu là một tấm
hình phẳng; máy yếu không có đèn từ hiệu ứng; World Boss giữ trong ngân sách 180 hạt cả màn hình ở máy yếu.

## 6. Thứ tự làm và cách chứng minh

| Bước | Làm gì | Chứng minh |
|---|---|---|
| 1 | Động cơ phía máy chủ: 3 giai đoạn, các hình vùng khóa chỗ, chọn chiêu theo tình huống, slime né mọi hình | test Lune (trong vùng trúng, ngoài vùng trượt, bước ra kịp thì né, máu mất đúng lúc va chạm); class_sim trước/sau (trận vẫn ~40 s, tỉ lệ thắng) |
| 2 | Phía người xem: vẽ 3 giai đoạn từ dữ liệu, các hình đánh dấu, phản ứng trên slime | chạy thử trong Studio, chụp từng giai đoạn |
| 3 | Làm mẫu trọn Bramblehorn (3 chiêu, hiệu ứng riêng) | chủ game xem trong Studio (tôi mở sẵn trận và đưa nhân vật tới), duyệt kiểu dáng |
| 4 | Từng vùng: Meadow → Grove → Lava → Ice (boss cũ làm lại + boss mới vào trận) | mỗi vùng: test, class_sim `bosses` (Mini Boss thắng 80-90%, Boss vùng chừng 50%: chủ game 2026-11-26 "boss khó đánh là đương nhiên ... tỷ lệ thắng chừng 50% là được rồi"), xem trong Studio, chủ game xem |
| 5 | Pha theo máu, gọi quái phụ, nổi điên 120 s | test + class_sim |
| 6 | King Goo, Queen Nyx cùng Heart Raid | sau khi bước 4-5 xong |

Ba vùng sau (Reef, Storm, Crystal): thiết kế chiêu khi thiết kế vùng.

## 7. Bước 6 chia nhỏ: World Boss ở trung tâm (chủ game 2026-11-27: "chuẩn bị cho world boss ở trung tâm bản đồ")

**Đã sẵn (đọc 2026-11-27):** khu Heart ở giữa bản đồ (đảo, sân đấu lát đá, đền Crown Shrine, 3 cổng mở sau 3 boss
vùng); mô hình King Goo, Queen Nyx, Royal Lancer, Gemstone Golem, Ring Keeper đã tải lên Roblox, có xương và 14 động
tác mỗi con (`art/models/monster_slimes/ids.json`, `src/shared/MonsterClips`). **Chưa có:** luật trận, bộ chiêu, hiệu
ứng riêng, sự kiện đánh chung cả máy chủ. Hôm nay trận ở Heart do 4 boss vùng đứng thay.

| Bước | Làm gì | Chứng minh |
|---|---|---|
| 6a | **King Goo giữ Heart** (phía máy chủ): King Goo và 3 tùy tùng thành quái thật, 6 chiêu, 4 pha (70/40/15%), gọi tùy tùng, đứng yên một chỗ, cuồng nộ sau 150 s; trận ở Heart đổi từ 4 boss đứng thay sang King Goo | test Lune từng chiêu, từng pha; class_sim / zone_sim: đội đúng cấp thắng chừng 50%, trận 90-180 s |
| 6b | (xong 2026-11-27) **King Goo nhìn cho ra World Boss**: hiệu ứng riêng cho 6 chiêu + 3 chiêu tùy tùng (làm trong thư viện VFX rồi đưa vào game), bảng tên đen-vàng có vương miện bay, thanh máu ngang màn hình chia 4 pha, màn ra mắt 2 s, nhạc riêng | chạy thử ở Heart trong Studio, xem ở khoảng cách camera của game và khung điện thoại; chủ game xem |
| 6c | **Heart Raid, đánh chung**: đồng hồ sự kiện 30 phút một lần, băng báo trước 90 s có nút GO, mỗi người mang 4 slime (tối đa 8 người), máu boss theo số người, tính công, phần thưởng theo người, không nhận hai lần khi rớt mạng | test Lune (máu theo số người, công, thưởng một lần); 2 máy khách trong Studio cùng đánh |
| 6d | **Queen Nyx**: dịch chuyển, bản sao gương, vòng xoắn, lồng gương, Void Nova; mở sau khi thắng King Goo một lần | như 6a + 6b |
| 6e | Bảng xếp hạng tuần ở Market (danh hiệu, khung tên; không bao giờ là sức mạnh) | xem bảng trong Studio |

Số giây, độ rộng, máu là số đầu tiên; chủ game chỉnh khi chơi.
