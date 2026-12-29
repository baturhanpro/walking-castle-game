# Temporary slice content

> **Historical Unity reference:** current content documentation for the Godot 4.8 prototype lives in [`../../Documentation/PlaceholderContent.md`](../../Documentation/PlaceholderContent.md).

This is original placeholder content for testing integration. Replace it with future story/puzzle content without changing progression code.

## `story.windward-gate` — Rüzgâr Kapısı

- **Unlock:** Initially available.
- **Dialogue:** “Rüzgâr Kapısı'nın taşları karanlıkta hafifçe parladı. Gezgin Ekin, iki yankı taşının aynı ezgiyi taşıdığını fark etti.”
- **Objective:** “İki yankı taşını birleştir ve Ay Anahtarı'nı bul.”
- **Puzzle reference:** `puzzle.resonance-shards`.

## `puzzle.resonance-shards` — Yankı taşları

- **Prerequisite:** `story.windward-gate`.
- **Starting board:** `item.echo-shard`, `item.echo-shard`, empty.
- **Rule:** `item.echo-shard` + `item.echo-shard` → `item.moon-key`.
- **Goal:** `item.moon-key`.
- **Completion event:** `event.puzzle.resonance-shards.completed`.
- **Reward:** 3 × `reward.moon-coins`.

Select the two matching tiles and merge them. The puzzle emits the completion event; progression then grants the reward once and unlocks the next beat.

## `story.lantern-bridge` — Fenerli Köprü and `puzzle.lantern-wick`

- **Unlock prerequisite:** `event.puzzle.resonance-shards.completed`.
- **Dialogue:** “Ay Anahtarı yerine oturunca, vadinin ötesindeki fenerler sırayla yandı. Uzak köprü artık görünüyordu.”
- **Objective:** “Köprüyü aydınlatacak feneri hazırla.”
- **Puzzle:** Merge two `item.wick` pieces into `item.lantern`.
- **Completion event:** `event.puzzle.lantern-wick.completed`.
- **Reward:** 2 × `reward.moon-coins`.

## `story.cloud-observatory` and `puzzle.starglass-signal`

- **Unlock prerequisite:** `event.puzzle.lantern-wick.completed`.
- **Dialogue:** “Fener yanınca ince köprü ortaya çıktı. Ekin, bulutların arasındaki eski gözlemevine ulaştı; kubbesinde yıldız desenli camlar eksikti.”
- **Objective:** “Yıldız camlarını birleştirip gökyüzüne bir işaret gönder.”
- **Puzzle:** Merge two `item.starglass` pieces into `item.star-signal`.
- **Completion event:** `event.puzzle.starglass-signal.completed`.
- **Reward:** 4 × `reward.moon-coins`.

## `story.sky-garden` and `puzzle.seed-vessel`

- **Unlock prerequisite:** `event.puzzle.starglass-signal.completed`.
- **Dialogue:** “Yıldız işareti uzak bir bulut bahçesini uyandırdı. Rüzgâr, iki gümüş tohumu Ekin'in avucuna bıraktı.”
- **Objective:** “Bulut tohumlarını birleştir ve bahçenin ilk çiçeğini uyandır.”
- **Puzzle:** Merge two `item.cloud-seed` pieces into `item.sky-bloom`.
- **Completion event:** `event.puzzle.seed-vessel.completed`.
- **Reward:** 5 × `reward.moon-coins`.

## `story.first-light` — Bölüm sonu

- **Unlock prerequisite:** `event.puzzle.seed-vessel.completed`.
- **Dialogue:** “İlk gök çiçeği açtığında, Yürüyen Kale'nin pencerelerine sabah ışığı doldu. Ekin, uzakta beliren yeni yolları gülümseyerek izledi.”
- **Objective:** “İlk yolculuğu kutla; yeni maceralar için kale hazır.”
