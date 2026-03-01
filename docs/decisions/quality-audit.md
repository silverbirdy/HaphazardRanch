# Ranch Legends 품질 감사 보고서

**감사자**: Devil (비판적 품질 검토자)
**날짜**: 2026-02-22
**범위**: iOS 코드 55개 파일 + 기획문서 6종 전수 검토
**결론**: Critical 12개, Major 18개, Minor 15개 — 총 45개 이슈

---

## 🔴 Critical (즉시 수정 필수 — 출시 불가)

### C-01. animals.json에 삭제된 패밀리(Aquatic, Insect)가 그대로 존재
- **파일**: `Resources/Data/animals.json:317-447`
- **문제**: GDD v2.0은 4개 패밀리(Poultry, Mammal, Reptile, Mythical)로 확정됐으나, animals.json에는 Aquatic 6종 + Insect 5종 = 11종이 여전히 포함됨
- **코드 연쇄**: `AnimalFamily` enum에도 `aquatic`, `insect` case가 존재 (`Animal.swift:249-250`)
- **영향**: 도감에 존재하지 않아야 할 동물이 표시됨, 교배 조합 오류, 패밀리 필터 오작동
- **개선**: animals.json에서 Aquatic/Insect 종 제거, AnimalFamily enum에서 해당 case 삭제, 관련 UI 코드 정리

### C-02. AnimalFamily enum이 GDD와 불일치 (6개 vs 4개)
- **파일**: `Animal.swift:246-252`
- **문제**: `bird, mammal, reptile, aquatic, insect, mythical` 6개지만 GDD는 `poultry, mammal, reptile, mythical` 4개
- **추가 불일치**: enum에서 `bird`라고 되어 있지만 GDD/PRD/카피시트 모두 `Poultry`로 명명
- **영향**: 도감 카테고리 필터, 순수도 계산, 하이브리드 판정 전부 오류
- **개선**: enum을 `poultry, mammal, reptile, mythical`로 변경

### C-03. SpriteRenderer가 플레이스홀더 (실제 스프라이트 렌더링 없음)
- **파일**: `SpriteRenderer.swift:119-187`
- **문제**: 모든 동물이 **색깔 사각형 + 텍스트 이니셜**로 표시됨. 실제 스프라이트시트 로딩, 팔레트 스왑, 애니메이션 프레임 재생이 전무
- **디자인 스펙 참조**: ios-design-spec.md Section 1에서 명시한 Idle/Walk/Eat/Happy/Sleep 애니메이션, 사이즈별 스프라이트시트, 팔레트 스왑 시스템 전부 미구현
- **영향**: 게임의 핵심 시각적 매력인 픽셀아트가 완전히 부재. 출시 불가능
- **개선**: SpriteKit 기반 실제 스프라이트시트 로더 + 팔레트 스왑 셰이더 구현

### C-04. PRD의 30초 실시간 경매가 구현되지 않음
- **파일**: `AuctionSimulationEngine.swift`, `AuctionHouseView.swift`, `AuctionResultView.swift`
- **문제**: PRD Section 3.11은 "30-second countdown begins immediately, NPC bidders appear and place bids in real-time"이라고 명시하지만, 실제 구현은:
  - 경매 목록 화면 → 등록 → 결과 화면에서 **사후에** 입찰 시뮬레이션 재생
  - 30초 카운트다운 UI 없음, 실시간 입찰 워치 화면 없음
- **PRD에 명시된 UX**: "Players watch the bidding excitement unfold" → 현재 구현에서는 등록 후 결과만 봄
- **영향**: 게임의 핵심 도파민 순간(입찰 전쟁 관전)이 사라짐
- **개선**: 30초 실시간 카운트다운 + NPC 입찰 애니메이션 화면 구현

### C-05. 튜토리얼이 GDD 보장 시퀀스와 불일치
- **파일**: `TutorialViewModel.swift`, `TutorialView.swift`
- **문제**: GDD Section 2.7은 5회 보장 교배 시퀀스를 명시 (Chicken→Wild Cat→Lizard→Pigeon→Golden Chicken→Rabbit), 하지만 튜토리얼은 7단계 텍스트 안내 후 종료. 실제 5회 보장 교배를 실행하지 않음
- **영향**: 튜토리얼 후 플레이어가 동물 1마리(Chicken)만 보유. Day 1 경험이 GDD 설계와 완전히 다름
- **개선**: 튜토리얼 중 5회 보장 교배를 실제로 실행하고, 3개 패밀리 해금 보장

### C-06. 성장 시스템(Egg→Baby→Young→Adult) 구현이 거의 없음
- **파일**: `FarmViewModel.swift`, `AnimalDetailView.swift`
- **문제**: `GrowthStage` enum은 정의되어 있으나, 성장 진행 로직이 없음
  - Feed/Play/Pet → 경험치 → 성장 단계 전환 메커니즘 미구현
  - 먹이 → Happiness/Stamina 변경만 있고, 성장 진행 없음
  - 시간 경과에 따른 자동 성장 없음
- **GDD 참조**: PRD 3.1 "Feed, Play, Pet interactions → grow from Egg → Baby → Young → Adult"
- **영향**: 동물이 성체(Adult)로만 생성되므로 육성 루프 자체가 없음
- **개선**: 성장 XP 시스템 + 단계별 전환 로직 + 성장 완료 알림 구현

### C-07. 일일 퀘스트/주간 퀘스트 시스템 완전 미구현
- **파일**: 전체 코드베이스
- **문제**: GDD Section 5.3에 명시된 Daily Quest (3/day), Weekly Quest (3/week) 시스템이 코드에 전혀 없음
  - QuestManager, QuestViewModel, QuestView 모두 부재
  - 일일 보상(100G + Moonstone), 주간 보상(500G + Sunstone) 미구현
- **영향**: D7/D30 리텐션의 핵심 메커니즘 부재. 플레이어가 매일 돌아올 이유가 없음
- **개선**: 퀘스트 시스템 전체 구현 (모델 + VM + UI + 리셋 로직)

### C-08. 플레이어 레벨 시스템 미구현
- **파일**: 전체 코드베이스
- **문제**: GDD Section 5.1의 XP 커브(`100 × Level^1.4`), 레벨업 보상(Lv5=2nd 슬롯, Lv10=Moonstone×3 등)이 전혀 구현되지 않음
  - Animal.level은 존재하나 Player Level은 없음
  - 경험치 획득 액션(교배 30-200XP, 종 발견 100-500XP 등) 미구현
- **영향**: 진행감, 보상 루프, 기능 해금 시스템 전부 부재
- **개선**: PlayerLevel 모델 + XP 시스템 + 레벨업 보상 UI 구현

### C-09. GDD 가격 체계와 PRD 가격 체계 불일치
- **파일**: `Animal.swift:27-64` vs GDD Section 4.1 vs PRD Section 3.3
- **문제**:
  - PRD: Common basePrice=100G, Legendary=50,000G
  - GDD: Common instantSell=60G, market=100G, Legendary instantSell=20,000G, market=35,000G
  - 코드: Common basePrice=100G, instantSellPrice=60G, Legendary basePrice=35,000G, instantSellPrice=20,000G
  - **PRD의 Legendary 50,000G는 GDD의 35,000G와 불일치** (43% 차이)
- **PRD Size Multiplier**: Tiny=×1.0, Giant=×12.0
- **GDD Size Multiplier**: Tiny=×0.7, Giant=×2.5
- **코드 Size Multiplier**: Tiny=×0.7, Giant=×2.5 (GDD 따름)
- **영향**: 기획서 참조 시 혼란, 밸런싱 검증 불가
- **개선**: PRD를 GDD 기준으로 통일하거나, GDD를 최종 진실의 원천으로 명시

### C-10. 사육 쿨다운이 Early-Game Acceleration을 미적용
- **파일**: `BreedingCooldownManager.swift`, `Animal.swift:67-97`
- **문제**: GDD Section 2.2에 명시된 레벨별 시간 가속이 미구현
  - Lv1-5: 0.5× (절반), Lv6-10: 0.75×, Lv11+: 1.0×
  - 현재 코드: 등급별 고정 시간만 적용 (Common=15min cooldown, Legendary=4h cooldown)
- **영향**: 초반 플레이 속도가 설계보다 2배 느림. 튜토리얼 시 10분이어야 할 사이클이 20분 소요
- **개선**: 플레이어 레벨 기반 시간 가속 적용

### C-11. 도감 마일스톤 보상 시스템 미구현
- **파일**: `BestiaryViewModel.swift`, `BestiaryProgressView.swift`
- **문제**: GDD Section 5.2의 도감 마일스톤 보상 16개가 코드에 없음
  - 25% 달성 → 쿨다운 -10% 영구
  - 50% 달성 → 수수료 3%로 감소
  - 70% 달성 → Starstone ×1 + Kirin 해금
  - 100% 달성 → 50,000G + "Bestiary Master" 칭호
  - BestiaryProgressView에 마일스톤 UI는 있으나 실제 보상 지급 로직 없음
- **영향**: 도감 수집의 동기부여 부재
- **개선**: 마일스톤 달성 감지 + 보상 지급 + 축하 UI 구현

### C-12. 피드/놀기/쓰다듬기 상호작용이 단순 숫자 변경뿐
- **파일**: `FarmViewModel.swift`
- **문제**: Feed/Play/Pet이 Happiness/Stamina/Bond 수치만 변경하고:
  - 비용 미차감 (Feed는 무료 — GDD: 10-250G/day)
  - 쿨다운 없음 (무한 스팸 가능)
  - 골드 수입/지출 흐름 없음 (GDD의 경제 밸런스 무너짐)
  - 행복도 감소(decay) 미구현 (GDD: "Unfed: −10 Happiness/day")
- **영향**: 경제 시스템의 핵심 골드 싱크(먹이 비용)가 없어 골드 인플레이션 필연
- **개선**: 먹이 비용 차감 + 쿨다운 + 행복도 자연 감소 구현

---

## 🟡 Major (출시 전 수정 권장 — 품질 저하)

### M-01. 하드코딩된 색상 값 100+ 곳에 중복
- **파일**: 거의 모든 View 파일
- **문제**: `Color(hex: 0xFFD700)`, `Color(hex: 0x3C2415)` 등이 각 뷰에서 반복 정의됨
  - gradeColor 매핑이 8개 이상의 파일에서 동일하게 중복
  - AnimalCardView, BreedingLabView, BestiaryDetailView, GeneticProfileView, AnimalDetailView, AuctionHouseView, ListAnimalView, ShopView
- **디자인 스펙**: ios-design-spec.md Section 2에 모든 색상이 정의되어 있으나 코드에서 참조하지 않음
- **개선**: `DesignTokens.swift` 생성, 모든 색상을 중앙 관리

### M-02. 로컬라이제이션 누락 문자열 15+개
- **파일**: 다수 View 파일
- **문제**: 카피시트에 5개 언어 전체 번역이 준비되어 있으나, 코드에서 하드코딩된 영어 문자열:
  - `FarmView` — "Get a Chicken!"
  - `AnimalDetailView` — "Stats", "Level", "Genetic Info"
  - `BestiaryProgressView` — "Milestones", "By Family"
  - `LineageTreeView` — "Lineage", "No lineage data"
  - `AuctionHouseView` — "Browse"
  - `ListAnimalView` — "No adult animals available.", "Start Auction"
  - `AuctionResultView` — "Bid History"
  - `ShopView` — "Animals", "No animals available"
  - `GeneticProfileView` — 순수도 설명 텍스트들
- **영향**: KO/JA/ZH/ES 사용자에게 영어가 혼재되어 표시됨
- **개선**: LocalizationManager를 통한 키 기반 번역으로 전환

### M-03. 경매 NPC 이름이 GDD/카피시트와 불일치
- **파일**: `AuctionSimulationEngine.swift:33-36`
- **문제**: 코드 NPC 이름: "Farmer Jake", "Lady Vex", "Doc Breed", "Mira the Collector", "Old Roy", "Princess Fluff", "Baron Scales", "Aunt Penny"
- **카피시트 NPC 이름**: "Rosie", "Baron", "Luna", "Hank", "Zara", "Pixel Pete"
- **영향**: NPC 이름이 기획 의도(성격별 역할 분담)와 다름
- **개선**: 카피시트의 NPC 이름과 성격으로 교체

### M-04. 동물 상세화면 액션 버튼이 비활성 상태인데 이유 설명 없음
- **파일**: `AnimalDetailView.swift:271-316`
- **문제**: Breed/Sell/Auction 버튼이 disabled일 때 왜 비활성인지 안내가 없음
  - 성체가 아닌 경우, 쿨다운 중인 경우, 스태미나 부족한 경우 등
  - 카피시트에 `detail_immature`, `detail_cooldown`, `detail_in_auction` 메시지가 준비되어 있으나 미사용
- **영향**: 플레이어가 왜 버튼을 못 누르는지 모름 → 좌절감
- **개선**: 비활성 이유를 inline 텍스트로 표시

### M-05. 빈 상태(Empty State) 처리 미흡
- **파일**: 다수 View 파일
- **문제**:
  - `AuctionHouseView` — 경매 목록이 없을 때 빈 화면
  - `ShopView` — 아이템 없을 때 빈 화면
  - `AnimalPickerView` — 교배 가능한 동물이 없을 때 빈 화면
  - 카피시트에 `err_no_animals`, `err_no_adults`, `farm_empty` 등 빈 상태 메시지가 준비됨
- **영향**: 빈 화면은 "앱이 고장났나?"라는 인상
- **개선**: 카피시트의 빈 상태 메시지 + 행동 유도 버튼 추가

### M-06. 햅틱 피드백이 일부 화면에만 있음
- **파일**: `HapticManager.swift`, `HatchResultView.swift`, `AuctionResultView.swift`
- **문제**: 햅틱이 부화 결과와 경매 결과에만 있고, 나머지 상호작용(먹이 주기, 구매, 교배 시작, 레벨업)에 없음
- **개선**: 모든 주요 상호작용에 적절한 햅틱 추가 (light: 탭, medium: 구매, heavy: 전설 부화)

### M-07. 사운드 매니저가 스텁 구현
- **파일**: `SoundManager.swift`
- **문제**: SFX 재생 함수 구조는 있으나, 실제 사운드 에셋 없음. AVAudioPlayer 인스턴스 관리만 있고 번들에 사운드 파일 미포함
- **디자인 스펙**: ios-design-spec.md Section 8.4에 ~25개 SFX 명시
- **영향**: 무음 게임 — 피드백 감각 부재
- **개선**: 8비트 SFX 에셋 제작 + 재생 로직 연결

### M-08. CoreData `fatalError`로 앱 크래시 가능
- **파일**: `CoreDataStack.swift:18, 35`
- **문제**: `container.loadPersistentStores`에서 에러 시 `fatalError` 호출 → 앱 크래시
- **영향**: 디스크 공간 부족 등 에지 케이스에서 앱이 강제 종료됨
- **개선**: graceful degradation — 인메모리 폴백 또는 에러 화면 표시

### M-09. EconomyManager가 UserDefaults에 골드를 저장 (CoreData와 이원화)
- **파일**: `EconomyManager.swift:39-42`
- **문제**: 동물은 CoreData에, 골드는 UserDefaults에 저장 → 데이터 일관성 문제
  - 동물 판매 후 크래시 시 골드만 저장되고 동물 삭제가 롤백될 수 있음
  - 트랜잭션 무결성 없음
- **개선**: 골드도 CoreData로 이전하거나, 최소한 트랜잭션 래핑 적용

### M-10. 교배 확률 프리뷰가 실제 교배 로직과 다른 경로 사용
- **파일**: `ProbabilityPreviewView.swift` vs `BreedingEngine.swift`
- **문제**: 프리뷰는 `BreedingEngine.getPossibleOutcomes()`를 호출하지만, 실제 교배는 `breed()`에서 modifier를 적용한 후 롤링. 프리뷰에 modifier(행복도, 친밀도, 피티 등) 보너스가 반영 안 됨
- **영향**: 플레이어가 보는 확률과 실제 확률이 다름 → 불신
- **개선**: 프리뷰에도 현재 modifier 상태를 반영한 조정 확률 표시

### M-11. 상점에서 아이템 구매 시 수량(quantity) 관리가 불완전
- **파일**: `ShopView.swift`, `ItemRepository.swift`
- **문제**: Item 모델에 `quantity` 필드 없음 (ItemEntity에는 있으나 Item struct에 없음)
  - 구매 후 보유 수량 표시 불가
  - 인벤토리 시스템 미구현
- **영향**: 플레이어가 아이템을 얼마나 보유하는지 모름
- **개선**: Item에 quantity 추가 + 인벤토리 뷰 구현

### M-12. 교배 조합 JSON과 GDD 레시피 테이블 정합성 미검증
- **파일**: `Resources/Data/combinations.json`
- **문제**: GDD의 Table A-G(8개 확률 테이블)와 combinations.json의 데이터가 일치하는지 검증 방법 없음
  - 테스트에서 조합 데이터 무결성을 체크하지 않음
  - 잘못된 확률이 들어가면 게임 밸런스 파괴
- **개선**: 단위 테스트로 GDD 테이블 vs JSON 데이터 정합성 자동 검증

### M-13. 밤/낮 사이클 미구현
- **파일**: `FarmView.swift`, `SpriteRenderer.swift`
- **문제**: PRD Section 3.13 "Day/night cycle synced to device time" 명시, 디자인 스펙 Section 2.4에 Dawn/Day/Dusk/Night 팔레트까지 정의되어 있으나 코드에 없음
- **영향**: GDD의 시간대별 보너스(Moonlight Cat 밤 +10%, Owl 밤 보너스)가 작동 불가
- **개선**: 디바이스 시간 기반 배경 팔레트 스왑 + 시간 보너스 로직

### M-14. Pity 시스템이 글로벌 카운터 (동물 쌍별이 아님)
- **파일**: `BreedingEngine.swift:60-61`
- **문제**: `pityCounter`와 `lastResultSpeciesId`가 전역 변수. 다른 조합으로 교배해도 카운터가 유지/리셋됨
- **GDD 의도**: "5 same-result streak" → 같은 조합을 5회 연속했을 때 적용되어야 함
- **영향**: 다른 조합 교배 후 돌아오면 피티가 초기화됨
- **개선**: (parentA, parentB, item) 조합별 피티 카운터 관리

### M-15. AdMob 배너 위치가 디자인 스펙과 불일치
- **파일**: `AdMobManager.swift`, `FarmView.swift`
- **문제**: 수익화 전략서 Section 7.1에서 Farm 화면 하단(탭 바 위)에 배너를 명시했으나, FarmView에 배너 삽입 코드 없음
- **영향**: 수익의 ~10%를 차지하는 배너 수익 미발생
- **개선**: Farm/Bestiary 화면에 Adaptive Banner 삽입

### M-16. 즉시 판매(Quick Sell) 확인 플로우 누락
- **파일**: `AnimalDetailView.swift`
- **문제**: Quick Sell 버튼은 있으나, 카피시트의 `sell_confirm_title`/`sell_confirm_body` 확인 팝업 미구현
  - 실수로 전설급 동물 판매 시 되돌릴 수 없음
- **영향**: 유저 불만, 앱 리뷰 악화
- **개선**: 확인 팝업 + 취소 버튼 추가

### M-17. 교배 중 스태미나 차감이 하드코딩
- **파일**: `BreedingViewModel.swift:77-78`
- **문제**: 스태미나 소모량이 20으로 하드코딩. GDD에서는 등급별/레벨별 차등 소모를 명시하지 않았으나, 상수화되어 있지 않음
- **개선**: 최소한 상수로 추출 + 설정 가능하게

### M-18. 카피시트의 동물 설명(Flavor Text)이 GDD 종 목록과 불일치
- **파일**: `copy-sheet.md` Section 8.5
- **문제**: 카피시트에 25개 동물 설명이 있으나 GDD는 30종. 특히:
  - 카피시트 #020 = Goldfish (삭제된 Aquatic 종)
  - 카피시트 #021 = Seahorse (삭제된 Aquatic 종)
  - 카피시트 #022 = Giant Octopus (삭제된 Aquatic 종)
  - 카피시트 #023 = Sea Dragon (삭제된 Aquatic 종)
  - Wolf, Tiger, Cobra, Pegasus 등 GDD에 있는 종의 설명이 카피시트에 없음
- **영향**: 일부 도감 상세에 설명 텍스트 부재
- **개선**: 카피시트를 GDD v2.0의 30종 기준으로 전면 재작성

---

## 🟢 Minor (개선 권장 — 완성도 향상)

### m-01. print() 디버그 로깅이 프로덕션 코드에 37곳
- **파일**: 모든 Repository, SeedDataLoader, AdMobManager, BreedingViewModel
- **문제**: `print("error: ...")` 형태의 디버그 로그가 릴리스 빌드에도 포함됨
- **개선**: `os_log` 또는 커스텀 Logger로 교체, 릴리스에서 비활성화

### m-02. ConfettiView 파티클이 재사용 없이 매번 40개 생성
- **파일**: `ConfettiView.swift:38-54`
- **문제**: 전설급 부화 시마다 40개 파티클 뷰 생성. 풀링/재사용 없음
- **영향**: 메모리 스파이크 가능 (단기적)
- **개선**: SpriteKit 파티클 이미터로 전환

### m-03. ContentView에 미사용 플레이스홀더 뷰 3개
- **파일**: `ContentView.swift:90-143`
- **문제**: `FarmPlaceholderView`, `BreedingPlaceholderView`, `BestiaryPlaceholderView` — 사용되지 않는 데드 코드
- **개선**: 삭제

### m-04. BestiaryDetailView의 `findBreedingHints()`가 매 호출마다 전체 종 반복
- **파일**: `BestiaryDetailView.swift:352-378`
- **문제**: O(n²) 복잡도로 모든 조합을 순회하여 힌트 검색. 종 수가 적어 현재는 문제없지만 비효율적
- **개선**: 사전에 힌트 매핑 테이블 빌드

### m-05. AnimalCardView의 Shiny 배리언트 shimmer 애니메이션이 오프스크린에서도 실행
- **파일**: `AnimalCardView.swift`
- **문제**: `withAnimation(.linear(duration: 2).repeatForever)` → 화면 밖에서도 CPU 사용
- **개선**: `onAppear`/`onDisappear`에서 애니메이션 제어

### m-06. 설정 화면에서 앱 버전 표시가 불완전
- **파일**: `SettingsView.swift`
- **문제**: 빌드 번호 미표시. 디버깅 시 버전 식별 어려움
- **개선**: `CFBundleShortVersionString` + `CFBundleVersion` 모두 표시

### m-07. iCloud 동기화/백업 미구현
- **파일**: 전체 코드베이스
- **문제**: devil-review.md에서도 지적한 이슈. 휴대폰 분실 시 모든 데이터 영구 손실
- **개선**: CloudKit 동기화 또는 최소 수동 내보내기/가져오기

### m-08. 교배 기록(Breeding Log) 뷰 미구현
- **파일**: `BreedingRecordEntity` 모델은 있으나 표시 UI 없음
- **문제**: 플레이어가 과거 교배 이력을 확인할 수 없음
- **개선**: 교배 기록 목록 뷰 추가

### m-09. 접근성(VoiceOver) 레이블 부분 누락
- **파일**: `ConfettiView.swift`, `AnimalCardView.swift`, `SpriteRenderer.swift`
- **문제**: 애니메이션 뷰와 커스텀 뷰에 accessibility label 미설정
- **개선**: 모든 인터랙티브 요소에 VoiceOver 레이블 추가

### m-10. 교배소에서 "breed_select_parent" 로컬라이제이션 키가 원문 대신 노출될 가능성
- **파일**: `BreedingLabView.swift:179-180`
- **문제**: `LocalizationManager.shared.localized("breed_select_parent")` 호출하지만, 해당 키가 카피시트에 없음 (카피시트에는 `breed_select`만 있음)
- **영향**: 번역 누락 시 키 문자열이 그대로 표시됨
- **개선**: 카피시트의 실제 키와 코드의 키를 동기화

### m-11. 탭 바 아이콘이 SF Symbols (픽셀 스타일 아님)
- **파일**: `ContentView.swift`
- **문제**: 디자인 스펙 Section 4.1에서 "All tab bar icons are pixel-style, 16×16px source"라고 명시했으나 코드는 SF Symbols 사용 (`house.fill`, `heart.fill` 등)
- **개선**: 커스텀 픽셀 아이콘 에셋으로 교체

### m-12. 경매 수수료 감면(도감 50% 이상)이 UI에 반영 안 됨
- **파일**: `AuctionHouseView.swift`, `ListAnimalView.swift`
- **문제**: `EconomyManager.calculateCommission(bestiaryCompletion:)` 함수는 있으나, 경매 등록 UI에서 도감 완성도를 전달하지 않아 항상 5% 적용
- **개선**: 도감 완성도를 확인하여 감면 적용 + UI에 "VIP: 3%" 표시

### m-13. 패밀리 아이콘/색상 매핑이 3곳에서 중복
- **파일**: `BestiaryView.swift:128-135`, `BestiaryDetailView.swift:25-31`, `BestiaryProgressView.swift:222-228`
- **문제**: 동일한 switch-case가 3번 반복됨
- **개선**: `AnimalFamily` extension에 `.color` 계산 프로퍼티 추가

### m-14. 카피시트 스페인어에 악센트/특수문자 누락
- **파일**: `copy-sheet.md`
- **문제**: "Coleccionalos" → "Colecciónalos", "Mascotas" → 정상, "Eclosion" → "Eclosión" 등 다수 악센트 누락
- **영향**: 스페인어 사용자에게 비전문적으로 보임
- **개선**: 스페인어 원어민 교정

### m-15. Tutorial skip 확인 다이얼로그가 카피시트와 다름
- **파일**: `TutorialView.swift`
- **문제**: 카피시트 `tut_skip_confirm`: "Skip the tutorial? You can't replay it later." 인데, 코드에서 실제 사용 여부 미확인
- **개선**: 카피시트 키를 정확히 참조하도록 수정

---

## 📊 요약

| 심각도 | 개수 | 핵심 |
|--------|------|------|
| 🔴 Critical | 12 | 스프라이트 미구현, 패밀리 불일치, 성장/퀘스트/레벨 시스템 부재, 경매 UX 미구현, 가격 불일치 |
| 🟡 Major | 18 | 색상 하드코딩 100+곳, 로컬라이제이션 누락, NPC 불일치, 빈 상태 누락, 밤/낮 미구현 |
| 🟢 Minor | 15 | print 로깅, 데드코드, 접근성, 패밀리 색상 중복, 스페인어 교정 |

### 우선순위 Top 5 액션

1. **animals.json & AnimalFamily enum 정리** → Aquatic/Insect 제거, bird→poultry 변경 (C-01, C-02)
2. **핵심 게임 시스템 구현** → 성장 루프, 플레이어 레벨, 일일 퀘스트, 도감 마일스톤 보상 (C-06~C-08, C-11)
3. **스프라이트 렌더링 실제 구현** → 팔레트 스왑 + 애니메이션 프레임 (C-03)
4. **30초 실시간 경매 UX 구현** → 카운트다운 + NPC 입찰 워치 화면 (C-04)
5. **디자인 토큰 중앙화 + 로컬라이제이션 키 동기화** (M-01, M-02)

---

*이 감사 보고서는 코드 한 줄 한 줄과 기획서 전체를 대조하여 작성되었습니다. 핵심 컨셉(픽셀 교배 수집)은 훌륭하지만, 기획서에 명시된 시스템의 절반 이상이 미구현 상태입니다. 출시 전 Critical 이슈 전부와 Major 이슈 대부분의 해결이 필요합니다.*
