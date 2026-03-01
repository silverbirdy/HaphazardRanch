# Ranch Legends — 목장 슬롯 제한 & 확장 시스템

## 1. 개요

### 기능 목적
플레이어가 보유할 수 있는 동물 수에 제한(슬롯)을 두고, 골드로 확장 아이템을 구매해 단계적으로 목장을 키워나가는 시스템.

### 사용자 가치
- **자원 관리 긴장감**: 슬롯이 한정되므로 어떤 동물을 키울지 전략적 선택 필요
- **진행 보상감**: 확장할 때마다 "목장이 커지고 있다"는 성취감
- **경제 순환**: 골드 소비처를 추가해 옥션/브리딩과 함께 건강한 경제 루프 형성
- **판매 동기**: 슬롯이 꽉 찼을 때 저등급 동물 판매 → 옥션/즉시판매 유도

---

## 2. 확장 단계

| 단계 | 슬롯 | 아이템 ID | 아이템 이름 (EN) | 골드 가격 | 비고 |
|------|-------|-----------|-----------------|-----------|------|
| 초기 | 6 | — | — | — | 게임 시작 시 기본값 |
| 1차 확장 | 6 → 8 | RE01 | Ranch Permit I | 3,000G | 초반 자연 도달 가능 |
| 2차 확장 | 8 → 10 | RE02 | Ranch Permit II | 8,000G | 중반 진입 시점 |
| 3차 확장 | 10 → 12 | RE03 | Ranch Permit III | 20,000G | 중후반, 옥션 수익 활용 |

### ID 설계 근거
- 기존 아이템 ID: ES01–ES09, FC01–FC20, PC01–PC03, CV01–CV06, SI01–SI04, UT01–UT13, PR01–PR05
- 새 카테고리 접두사 `RE` (Ranch Expansion) 사용 → 기존 체계와 충돌 없음
- 기존 `UT13` (Farm Expansion Deed, +1 slot/max 20)은 **deprecated** 처리 → Shop에서 제거하고 RE01–RE03로 대체

### 가격 밸런싱 근거
| 시점 | 플레이어 일반 골드 보유량 | 근거 |
|------|-------------------------|------|
| 초반 (1~3일) | 1,000~5,000G | 시작 1,000G + 옥션/판매 수익. RE01(3,000G)은 2~3일 내 구매 가능 |
| 중반 (4~7일) | 5,000~15,000G | 브리딩+옥션 활성. RE02(8,000G) 적정 |
| 중후반 (8일+) | 15,000~50,000G | Rare/Epic 옥션 수익. RE03(20,000G) 달성 동기 부여 |

### 아이템 JSON 스펙 (items.json에 추가)

```json
{
  "id": "RE01",
  "name": "Ranch Permit I",
  "itemType": "ranchExpansion",
  "element": null,
  "shopPriceGold": 3000,
  "gemPrice": 10,
  "isAdDrop": false,
  "description": "Official permit to expand your ranch by 2 slots.",
  "effect": "Ranch capacity: 6 → 8"
}
```

```json
{
  "id": "RE02",
  "name": "Ranch Permit II",
  "itemType": "ranchExpansion",
  "element": null,
  "shopPriceGold": 8000,
  "gemPrice": 25,
  "isAdDrop": false,
  "description": "An advanced permit for further ranch expansion.",
  "effect": "Ranch capacity: 8 → 10"
}
```

```json
{
  "id": "RE03",
  "name": "Ranch Permit III",
  "itemType": "ranchExpansion",
  "element": null,
  "shopPriceGold": 20000,
  "gemPrice": 50,
  "isAdDrop": false,
  "description": "The ultimate ranch expansion permit.",
  "effect": "Ranch capacity: 10 → 12"
}
```

---

## 3. 데이터 저장

### UserDefaults 키

| 키 | 타입 | 기본값 | 설명 |
|----|------|--------|------|
| `com.ranchlegends.ranchCapacity` | `Int` | `6` | 현재 목장 최대 슬롯 수 |

### 읽기/쓰기 로직

```swift
// RanchCapacityManager.swift (신규)
@MainActor
final class RanchCapacityManager: ObservableObject {
    static let shared = RanchCapacityManager()

    private let key = "com.ranchlegends.ranchCapacity"
    static let defaultCapacity = 6
    static let maxCapacity = 12

    @Published var capacity: Int {
        didSet { UserDefaults.standard.set(capacity, forKey: key) }
    }

    private init() {
        let saved = UserDefaults.standard.integer(forKey: key)
        self.capacity = saved > 0 ? saved : Self.defaultCapacity
    }

    /// 현재 단계에서 구매 가능한 다음 확장 아이템 ID. nil이면 최대.
    var nextExpansionItemId: String? {
        switch capacity {
        case ..<8:  return "RE01"
        case ..<10: return "RE02"
        case ..<12: return "RE03"
        default:    return nil
        }
    }

    /// 확장 적용. 성공 시 true.
    func applyExpansion(itemId: String) -> Bool {
        switch itemId {
        case "RE01" where capacity < 8:  capacity = 8;  return true
        case "RE02" where capacity < 10: capacity = 10; return true
        case "RE03" where capacity < 12: capacity = 12; return true
        default: return false
        }
    }

    var isFull: Bool { false }  // 이건 동물 수와 비교해야 함 — 편의 메서드

    func isRanchFull(currentCount: Int) -> Bool {
        currentCount >= capacity
    }
}
```

---

## 4. 동물 추가 차단 로직

### 체크 포인트

동물이 새로 추가되는 **모든 진입점**에서 슬롯 체크를 수행한다:

| 진입점 | 파일 | 체크 방법 |
|--------|------|-----------|
| 브리딩 결과 저장 | `BreedingViewModel` (부화 시) | `AnimalRepository().count() < RanchCapacityManager.shared.capacity` |
| Shop 동물 구매 | `ShopView` (구매 버튼) | 동일 |
| Mystery Box 오픈 | `ShopViewModel.openBox()` | 동일 |
| 튜토리얼 첫 동물 지급 | `TutorialViewModel` | 초기값 6이므로 항상 통과, 안전 체크만 |

### 차단 시 동작
- 브리딩: **브리딩 시작 전** 체크. 슬롯 부족 시 `HatchResultView` 대신 "목장이 가득 찼습니다" 알림 → Shop 유도
- Shop 구매: 구매 버튼 비활성화 + "목장이 가득 찼습니다" 배지
- Mystery Box: 동물이 당첨됐으나 슬롯 부족 시 → 골드 보상(동물 기본가의 50%)으로 자동 전환

### 코드 예시 (AnimalRepository 확장)

```swift
// AnimalRepository.swift — 기존 save() 수정 불필요
// 대신 ViewModel 레벨에서 사전 체크

// BreedingViewModel 예시:
func startBreeding() {
    let currentCount = AnimalRepository().count()
    guard !RanchCapacityManager.shared.isRanchFull(currentCount: currentCount) else {
        showRanchFullAlert = true
        return
    }
    // ... 기존 브리딩 로직
}
```

---

## 5. UX 흐름

### 5.1 Farm 화면 — 슬롯 인디케이터

현재 `headerBar`의 동물 카운트(`🐾 N`)를 **`🐾 N/M`** 형식으로 변경.

```
변경 전: 🐾 4
변경 후: 🐾 4/6
```

- `N` = 현재 동물 수 (`viewModel.animalCount`)
- `M` = 목장 최대 슬롯 (`RanchCapacityManager.shared.capacity`)
- 80% 이상 차면 텍스트 색상을 **주황색**으로 변경
- 100% 차면 **빨간색**으로 변경

### 5.2 꽉 찼을 때 — 배너 + Shop 유도

Farm 화면에 새 조건부 배너 추가 (`FarmView.swift`):

```
┌─────────────────────────────────────────────┐
│  🏠 목장이 가득 찼습니다! (6/6)              │
│  목장을 확장하거나 동물을 판매하세요          │
│            [ 목장 확장하기 ]                  │
└─────────────────────────────────────────────┘
```

- 배너는 `animalCount >= capacity`일 때만 표시
- "목장 확장하기" 버튼 → `selectedTab = 2` (Shop) + `openShopExpansionTab` 노티피케이션
- 이미 최대 확장(12)이면 "동물을 판매하세요" 문구만 표시 + 옥션 탭 유도

### 5.3 Shop — "목장 확장" 섹션

Shop 화면에 새 섹션 추가:

```
┌─── 🏠 목장 확장 ──────────────────────────┐
│                                             │
│  ┌─────────────┐  현재: 6/12 슬롯           │
│  │  Ranch      │  Ranch Permit I            │
│  │  Permit I   │  목장을 2칸 확장합니다      │
│  │  🏠 → 🏘️   │  (6 → 8)                   │
│  └─────────────┘                            │
│         [ 3,000G 구매 ]                     │
│                                             │
│  ✅ Ranch Permit II (구매 완료)             │
│  🔒 Ranch Permit III (Permit II 필요)       │
└─────────────────────────────────────────────┘
```

- 순차적 잠금: RE01 → RE02 → RE03 순서로만 구매 가능
- 구매 완료된 아이템: ✅ 체크 표시 + 비활성화
- 아직 잠긴 아이템: 🔒 + 이전 단계 구매 필요 안내
- 최대 확장 완료 시: "목장이 최대 크기입니다!" 메시지

### 5.4 구매 플로우

```
[구매 버튼 탭]
  → 골드 충분? → No → "골드가 부족합니다" 토스트
  → Yes → EconomyManager.deductGold()
  → RanchCapacityManager.applyExpansion()
  → 성공 연출 (HapticManager + 확장 축하 애니메이션)
  → Shop 섹션 UI 업데이트 (다음 단계 잠금 해제)
```

---

## 6. 로컬라이제이션 키

### 키 목록 (14개)

| Key | EN | KO | JA | ZH-Hans | ES |
|-----|----|----|----|---------|----|
| `ranch_slot_indicator` | `%d/%d` | `%d/%d` | `%d/%d` | `%d/%d` | `%d/%d` |
| `ranch_full_title` | `Ranch is Full!` | `목장이 가득 찼습니다!` | `牧場がいっぱいです！` | `牧场已满！` | `¡El rancho está lleno!` |
| `ranch_full_message` | `Expand your ranch or sell animals to make room.` | `목장을 확장하거나 동물을 판매하세요.` | `牧場を拡張するか、動物を売却してください。` | `扩建牧场或出售动物来腾出空间。` | `Amplía tu rancho o vende animales para hacer espacio.` |
| `ranch_expand_button` | `Expand Ranch` | `목장 확장하기` | `牧場を拡張` | `扩建牧场` | `Ampliar rancho` |
| `ranch_sell_suggest` | `Sell animals to free up space.` | `동물을 판매해 공간을 확보하세요.` | `動物を売却してスペースを確保しましょう。` | `出售动物以腾出空间。` | `Vende animales para liberar espacio.` |
| `shop_ranch_expansion` | `Ranch Expansion` | `목장 확장` | `牧場拡張` | `牧场扩建` | `Expansión del rancho` |
| `shop_ranch_current` | `Current: %d/%d slots` | `현재: %d/%d 슬롯` | `現在: %d/%d スロット` | `当前: %d/%d 槽位` | `Actual: %d/%d espacios` |
| `shop_ranch_expand_desc` | `Expand your ranch by 2 slots.` | `목장을 2칸 확장합니다.` | `牧場を2スロット拡張します。` | `将牧场扩建2个槽位。` | `Amplía tu rancho en 2 espacios.` |
| `shop_ranch_purchased` | `Purchased` | `구매 완료` | `購入済み` | `已购买` | `Comprado` |
| `shop_ranch_locked` | `Requires previous expansion` | `이전 확장이 필요합니다` | `前の拡張が必要です` | `需要先完成前一阶段扩建` | `Requiere expansión anterior` |
| `shop_ranch_max` | `Ranch is at maximum size!` | `목장이 최대 크기입니다!` | `牧場は最大サイズです！` | `牧场已达最大规模！` | `¡El rancho está al máximo!` |
| `ranch_expanded_title` | `Ranch Expanded!` | `목장이 확장되었습니다!` | `牧場が拡張されました！` | `牧场已扩建！` | `¡Rancho ampliado!` |
| `ranch_expanded_message` | `You can now keep up to %d animals.` | `이제 최대 %d마리를 키울 수 있습니다.` | `最大%d匹まで飼育できるようになりました。` | `现在最多可以饲养%d只动物。` | `Ahora puedes tener hasta %d animales.` |
| `ranch_full_box_gold` | `Ranch full! Received %dG instead.` | `목장이 가득 차서 %dG를 받았습니다.` | `牧場が満員のため%dGを受け取りました。` | `牧场已满，获得%d金币。` | `¡Rancho lleno! Recibiste %dG.` |

---

## 7. 구현 체크리스트

### 신규 파일

| # | 파일 | 설명 |
|---|------|------|
| 1 | `Core/Managers/RanchCapacityManager.swift` | 슬롯 용량 관리 싱글톤 |

### 변경 파일

| # | 파일 | 변경 내용 |
|---|------|-----------|
| 2 | `Resources/Data/items.json` | RE01–RE03 아이템 3개 추가 |
| 3 | `Core/Models/Item.swift` | `ItemType` enum에 `.ranchExpansion` case 추가 |
| 4 | `Features/Farm/FarmView.swift` | 슬롯 인디케이터 `N/M` + 꽉찼을 때 배너 |
| 5 | `Core/ViewModels/FarmViewModel.swift` | `ranchCapacity`, `isRanchFull` 프로퍼티 추가 |
| 6 | `Features/Shop/ShopView.swift` | "목장 확장" 섹션 UI 추가 |
| 7 | `Features/Shop/ShopViewModel.swift` | 확장 구매 로직 + Mystery Box 슬롯 체크 |
| 8 | `Features/Breeding/BreedingLabView.swift` 또는 관련 VM | 브리딩 시작 전 슬롯 체크 |
| 9 | `Resources/Localizable/en.lproj/Localizable.strings` | 14개 키 추가 |
| 10 | `Resources/Localizable/ko.lproj/Localizable.strings` | 14개 키 추가 |
| 11 | `Resources/Localizable/ja.lproj/Localizable.strings` | 14개 키 추가 |
| 12 | `Resources/Localizable/zh-Hans.lproj/Localizable.strings` | 14개 키 추가 |
| 13 | `Resources/Localizable/es.lproj/Localizable.strings` | 14개 키 추가 |
| 14 | `docs/planning/item-catalog.md` | RE01–RE03 섹션 추가, UT13 deprecated 표기 |

### 구현 순서 (권장)

```
1. RanchCapacityManager.swift 신규 생성
2. Item.swift — ItemType에 .ranchExpansion 추가
3. items.json — RE01~RE03 추가
4. FarmViewModel — capacity 프로퍼티 연동
5. FarmView — 슬롯 인디케이터 + 꽉찼을 때 배너
6. ShopView + ShopViewModel — 확장 섹션 + 구매 로직
7. BreedingLabView/VM — 브리딩 전 슬롯 체크
8. ShopViewModel.openBox() — Mystery Box 슬롯 체크
9. Localizable.strings × 5개 언어 — 14개 키 추가
10. item-catalog.md 문서 업데이트
```

### UT13 마이그레이션
- `UT13` (Farm Expansion Deed)는 items.json에서 **제거하지 않는다** (기존 유저 데이터 호환)
- Shop UI에서만 숨김 처리 (표시 안 함)
- 기존에 UT13을 보유한 유저: 인벤토리에서 사용 불가 상태로 전환 (레거시 아이템)

---

## 8. 엣지 케이스

| 상황 | 처리 |
|------|------|
| Double Egg Charm으로 2마리 생성 시 슬롯 1칸만 남음 | 1마리만 저장 + 나머지 골드 보상 |
| 브리딩 시작 시 슬롯 여유 있었으나 완료 시 꽉 참 | 브리딩 **시작 시점**에 체크 → 시작 후에는 보장 |
| 앱 삭제 후 재설치 | UserDefaults 초기화 → capacity = 6 (CoreData도 초기화되므로 정합) |
| 확장 구매 직후 앱 크래시 | `deductGold` → `applyExpansion` 순서. 골드 차감 후 capacity 미반영 시 → 앱 재시작 시 골드는 차감됐으나 capacity 미반영 가능 → **atomic 처리 필요**: 둘 다 UserDefaults이므로 동일 `synchronize` 사이클에서 처리 |
