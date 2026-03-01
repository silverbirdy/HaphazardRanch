# 픽셀아트 파츠 조합 시스템 설계

**핵심 원칙**: 하이브리드 스프라이트는 JSON에 저장하지 않는다. 부모의 파츠를 런타임에 합성해 자동 생성한다.

---

## 1. 6개 파츠 슬롯

모든 동물(조류·포유류·파충류)에 통일된 **기능적** 슬롯 6개를 사용한다.

| 순서(Z) | 슬롯명 | 역할 | 조류 | 포유류 | 파충류 |
|---------|--------|------|------|--------|--------|
| 1 (아래) | `body` | 몸통·주 실루엣 | 몸통 깃털 | 체간 | 등·배 비늘 |
| 2 | `limbs` | 다리·이동 기관 | 발·다리 | 앞뒷다리 | 네 발 |
| 3 | `tail` | 꼬리·날개 후방 | 꼬리깃 | 꼬리 | 꼬리 |
| 4 | `head` | 머리 형태 | 머리 | 머리 | 머리 |
| 5 | `face` | 눈·코·입·부리 | 눈+부리 | 눈+코+입 | 눈+혀 |
| 6 (위) | `crest` | 장식 기관 | 볏·깃장식 | 갈기·뿔 | 등 볏·핀 |

- 해당 슬롯이 없는 종(예: 뱀의 `limbs`)은 픽셀 전부 0(투명)
- 합성 시 상위 Z 슬롯이 하위를 덮어씀

---

## 2. 새 Sprite JSON 스키마

기존 포맷과 **완전 하위 호환**. `parts`/`partAnimations` 없으면 기존 렌더러 그대로 동작.

```json
{
  "speciesId": "B01",
  "name": "Chicken",
  "width": 16, "height": 16,

  "parts": {
    "body":  { "pixels": [0,0,2,1,1, ...] },
    "limbs": { "pixels": [0,0,0,5,5, ...] },
    "tail":  { "pixels": [0,3,3,0,0, ...] },
    "head":  { "pixels": [0,2,1,1,2, ...] },
    "face":  { "pixels": [0,0,3,0,0, ...] },
    "crest": { "pixels": [3,3,0,0,0, ...] }
  },

  "partAnimations": {
    "idle": {
      "fps": 4,
      "partFrames": {
        "body":  [ [0,2,1,...], [0,2,1,...] ],
        "limbs": [ [0,5,5,...], [0,5,0,...] ],
        "tail":  [ [3,3,0,...], [0,3,3,...] ],
        "head":  [ [2,1,1,...], [2,1,1,...] ],
        "face":  [ [0,3,0,...], [0,3,0,...] ],
        "crest": [ [3,3,0,...], [0,3,3,...] ]
      }
    },
    "sleep": { "fps": 2, "partFrames": { ... } }
  },

  "palettes": {
    "normal":     { "colors": [[R,G,B,A], ...] },
    "golden":     { "colors": [[R,G,B,A], ...] },
    "melanistic": { "colors": [[R,G,B,A], ...] },
    "albino":     { "colors": [[R,G,B,A], ...] },
    "shiny":      { "colors": [[R,G,B,A], ...] }
  },

  "animations": { ... }
}
```

### 슬롯 우선순위

```
partAnimations[state][slot] → parts[slot] → extractSlotMask (구형 폴백)
```

---

## 3. 하이브리드 합성 모델

하이브리드는 JSON 파일 없음. 브리딩 시 런타임 생성 후 CoreData에 직렬화.

```
HybridSpriteDef {
  hybridId:          "H_B01_B09_3a7f"
  parentASpeciesId:  "B01"  (Chicken)
  parentBSpeciesId:  "B09"  (Cat)
  partAssignment:    { body→A, limbs→B, tail→B, head→A, face→A, crest→A }
  paletteAssignment: { body→paletteA, limbs→paletteB, ... }
  colorVariant:      .normal
}
```

---

## 4. 슬롯 상속 알고리즘 (PartInheritanceEngine)

각 슬롯마다 부모 A/B 중 누구의 파츠를 쓸지 결정론적 시드로 계산.

```
for each slot:
  1. domWeightA = slotBaseDominance(slot)          // 슬롯별 기본 가중치
  2. if slot in [body, head] && gradeA > gradeB:   domWeightA += 0.20
  3. if slot == crest && parentA.grade >= epic:     domWeightA += 0.15
  4. normalize → probability pA
  5. seed = hash(animal.id + slot)
  6. result = seededRandom(seed) < pA ? .parentA : .parentB
```

### 슬롯별 기본 우성 가중치

| 슬롯 | domWeightA 기본값 | 비고 |
|------|------------------|------|
| `body` | grade 기준 | 등급 높은 부모 우세 |
| `limbs` | family 유사도 기준 | 같은 패밀리일수록 grade 우선 |
| `tail` | 0.5 | 50/50 |
| `head` | grade 기준 | 등급 높은 부모 우세 |
| `face` | 0.5 | 50/50 |
| `crest` | rarity 기준 | 희귀한 쪽 우세 |

---

## 5. 팔레트 상속

| 모드 | 조건 | 방법 |
|------|------|------|
| **Dominant** | purityScore ≥ 0.8 또는 같은 variant | 슬롯 소스 부모 팔레트 그대로 |
| **Split** | 다른 variant, 소스 부모가 특수 variant | 소스 부모 팔레트 |
| **Blend** | 소스 부모 normal + 상대 부모 특수 | 채널 보간: `ratio = 0.35 × (1 - purity)` |

```
blendedColor[i] = baseColor[i] × (1-ratio) + tintColor[i] × ratio
```

---

## 6. 렌더링 파이프라인

```
HybridRenderer.render(hybridDef, animState, frameIndex)

1. 슬롯별 픽셀 수집
   pixels[slot] = resolvePartFrame(parentSprite, slot, animState, frameIndex)

2. Z-order 순 합성
   buffer[256], slotOwner[256]
   for slot in [body→limbs→tail→head→face→crest]:
     if pixels[slot][i] != 0: buffer[i] = pixels[slot][i]; slotOwner[i] = slot

3. 슬롯별 팔레트로 RGBA 변환
   for i in 0..<256:
     palette = paletteAssignment[slotOwner[i]]
     rgbaBuffer[i] = palette.colors[buffer[i] - 1]

4. Spotted 오버레이 (기존 SpotPattern 로직 재사용)

5. CGImage 생성 (기존 makeCGImage 재사용)
```

### 캐시 키

```
"hybrid|{hybridId}|{animState}|{frameIndex}|{spotPatternIndex}"
```

---

## 7. Swift 신규 타입

| 파일 | 내용 |
|------|------|
| `Core/Rendering/PixelArtTypes.swift` | `PartSlot` enum, `PartData`, `PartAnimation` 구조체 추가; `SpeciesSpriteDef`에 `parts?`, `partAnimations?` 추가 |
| `Core/Rendering/HybridSpriteDef.swift` | `HybridSpriteDef`, `ParentSource`, `PaletteSpec` |
| `Core/Rendering/HybridRenderer.swift` | 합성 파이프라인 (PixelArtRenderer 패턴 참고) |
| `Core/Engine/PartInheritanceEngine.swift` | 슬롯 상속 + 팔레트 상속 결정 |

### 기존 파일 수정 범위

| 파일 | 수정 범위 |
|------|----------|
| `SpeciesSpriteDef` | parts/partAnimations 선택적 필드 추가만 (기존 코드 무변경) |
| `PixelSpriteView.swift` | hybridSpriteDef != nil이면 HybridRenderer 분기 |
| `BreedingEngine.swift` | 브리딩 후 PartInheritanceEngine 호출 추가 |
| `Animal.swift` | `hybridSpriteDef: HybridSpriteDef?` 추가 |
| `CoreDataStack.swift` | `AnimalEntity`에 `hybridSpriteDefData: Data?` 컬럼 추가 |

---

## 8. 구현 단계

| Phase | 작업 | 목표 |
|-------|------|------|
| 1 | JSON 스키마 확장 + chicken.json parts 추가 | 스키마 검증 |
| 2 | HybridSpriteDef + HybridRenderer | 더미 데이터로 렌더링 확인 |
| 3 | PartInheritanceEngine | 실제 브리딩 연동 |
| 4 | PixelSpriteView 분기 + CoreData | 전체 파이프라인 완성 |
| 5 | 66종 JSON 마이그레이션 (점진적) | 폴백 없이 고품질 합성 |

> Phase 5 마이그레이션 우선순위: 브리딩 부모로 자주 쓰이는 종부터
> (Chicken → Cat → Dog → Duck → Fox → Wolf ...)
