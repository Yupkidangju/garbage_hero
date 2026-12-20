# 고물용사 v0.6.0 풀스펙 볼륨업 — 상세기획서 및 6단계 구현 로드맵

작성일: 2026-12-19 KST  
기준 버전: `0.5.0` → 목표 버전: `0.6.0`  
상위 기준: [spec.md](../spec.md) · [designs.md](../designs.md) · [AGENTS.md](../AGENTS.md)

## 1. 확정 요구사항 요약

| 영역 | 확정 사양 (B · 풀스펙 확장) |
| --- | --- |
| 진행 방식 | Phase 1~6 단계별 완료·검증·시각 검수 보고 후 다음 단계 진행 승인 |
| 마을 (#1) | 야외 `96×80m`(광장·상업·여관·주거·마차 정거장·개울/다리) + 독립 실내 8곳(상점·여관·촌장 회관·창고 작업실·가정집 4채) + **여관 소액 코인 숙박(HP/MP 전회복 + 선택 원정 버프)** |
| 필드 (#2) | 6지역 각 `512×448m`(면적 4배) + 7소지역·7랜드마크·5보물함·3웨이포인트 + **곡선 수계(사행 강·호수·늪) + 다층 지형** + 신규 테마 3D 프롭 GLB 31종 & 세트피스 |
| 출현 패턴 (#3) | 다종 혼합 무리, 연속 웨이브/매복, **네임드 필드 중급보스 18종**(지역당 3종+호위 무리), 하드코어 보스 호위(1~2체) + 난이도별 출현률·전역 쿨다운·액터 캡 제어 |
| 아이템·스킬·적 (#4) | 장비 고유 효과 12종·세트 효과·신규 도안 45종(90→135), 소모품 6종(`1~3` 단축키), **스킬 21종(공용 12 + 직업별 3×3) · 4슬롯(`Q/E/R/T`)**, 상태이상/버프, 정예 특성 6종, 필드보스 6종 2페이즈 |
| 지도 (#5) | `1024px+` 오프스크린 카르토그래피(힐셰이드·등고선·수관 군락·암석 해칭·나침반·축척), 줌(1~3x)/패닝/필터, **실시간 코너 미니맵(토글)**, **탐험 안개(FoW 저장)**, 웨이포인트 클릭 빠른 이동, 마을 실내 평면도 |

## 2. 6단계 구현 로드맵

### Phase 1 — 필드 `512×448m` 확장 · 곡선 수계 & O(1) LUT · 테마 프롭 31종 · 웨이포인트
- **목표**: 지형·수계·도로·프롭·웨이포인트 좌표 계약을 먼저 확정하여 후속 지도/출현/전투 단계가 동일 월드 데이터를 공유하도록 구축.
- **주요 변경 파일**:
  - 신규 `art/blender/field_props_v060.py` → `game/assets/models/field/` 신규 GLB 31종(공용 12 + 바이옴 특화 18 + `field_waypoint` 1)
  - `game/scripts/world/field_layout.gd` (`512×448m`, 7소지역, 7랜드마크, 5보물함, 3웨이포인트, 2계층 도로망 `route_tiers`, 이중 사인 해석 사행 강 + Catmull-Rom 조밀 리샘플링 개울 + 유기적 호수/늪 폴리곤, 1m 정적 공간 LUT `_near_water` / `_deep_prefix`)
  - `game/scripts/world/height.gd` (`CELL_SIZE = 2.0`, `261×229` 정점 격자, 다층 능선/고원, 입구·아레나·웨이포인트 18곳·교량/여울 24곳 외곽·수변 평탄화, 교량(`bridge`) 램프 + 여울(`ford`) 평탄 수변)
  - `game/scripts/world/collision_surface.gd` (`CELL_SIZE` 반영)
  - `game/scripts/world/terrain.gd` (`1024×1024` 도로 마스크, `32m` 청크, 36 원경 산, 곡선 수면 메시, 다중 교량/여울, 곡선 강 세그먼트 충돌 벽)
  - `game/scripts/world/fields.gd` (31종 GLB 배치, 16슬롯 MultiMesh 프로토타입, `_theme_setpieces()` 18~24 클러스터/지역, 웨이포인트 표석·링)
  - `game/scripts/world.gd`, `game/scripts/main.gd`, `game/scripts/hud.gd`, `game/scripts/area_map.gd` (최소 곡선/웨이포인트 호환 패치)
  - `game/data/region_contracts.gd`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/hud_ko.tres`
- **에셋 예산**: 신규 GLB 31종 (소/중형 512² AO/ORM, 대형 폐허·마차·웨이포인트 1024² AO/ORM).
- **완료·검증 기준**:
  - Save Schema v4 유지(기존 소지역 0~4, 랜드마크/보물함 ID 보존).
  - **감사 #5 확정 정책**:
    - `IMP-F023`: 원 사양대로 6지역 × 3웨이포인트(18곳) 전원을 `smoothstep(5.5, 16.5, dist)`로 `h = 0.0` 평탄화한다(표석 및 링 `±1.24m` 고도차 `< 0.02m`).
    - `IMP-F029`: **선택지 A(주도로 비침수 유지)** 채택. 전 지역 tier 0 주도로는 비-강 수면과 겹치지 않으며 `1.0x` 통행과 시각 연속성을 유지한다. Region 3 `3:temple_marsh` 중심을 `Vector2(164, -142)` → `Vector2(172, -184)`로 이동한다.
    - `IMP-F027`: Phase 4(신규 45도안 추가) 이전까지 외곽 소지역 `district_5`/`district_6`은 `index % 5`(`district_0`/`district_1`) 도안 풀에 임시 집중 매핑한다.
  - 공식 QA 게이트(`scripts/build.py --test` 등록 38종 + `tests/benchmark_cancel.gd` = **39종 전원 PASS**, `0 failures`, `ERROR` 0건).
  - 시각 캡처 `art/review/v060_phase1_*.png` 육안 검수 완료.

### Phase 2 — 고해상도 카르토그래피 지도 · 줌/패닝 · 실시간 미니맵 · 탐험 안개(FoW)
- **목표**: 간이지도 인상을 완전히 제거하고 실제 탐험감이 있는 전술/모험 지도 UX 완성.
- **주요 변경 파일**:
  - `game/scripts/area_map.gd` (`1024px+` 오프스크린 베이킹: 법선 힐셰이드, 주/계곡선 등고선, 수관 군락, 암석 해칭, 곡선 수면·물결, 폐허/다리 실루엣, 나침반 장미, 축척, 마우스 휠 줌 1~3x, 드래그 패닝, 마커 필터, 웨이포인트 클릭 빠른 이동)
  - 신규 `game/scripts/minimap.gd` (우상단 위치 패널 하단 실시간 코너 미니맵, 토글 단축키)
  - `game/scripts/hud.gd`, `game/scripts/main.gd` (FoW 탐험 셀 추적, 옵션 연동)
- **완료·검증 기준**: 800×600·1280×720·1920×1080 및 글자 100·125·150%에서 클리핑 없음, 줌/패닝/필터/웨이포인트 이동/미니맵 토글 실제 입력 검증, 캡처 검수.

### Phase 3 — 마을 `96×80m` 확장 · 독립 실내 8곳 · 여관 소액 코인 숙박 & 버프
- **목표**: 야외 광장 중심 마을을 생활감 있는 거점 도시로 확장하고 상점·여관·회관·작업실·가정집을 실내로 분리.
- **주요 변경 파일**:
  - Blender `art/blender/village_assets.py`, `art/blender/village_npcs.py` (여관·회관 외관, 실내 모듈러 가구/소품 12~15종, 여관주인·주민 NPC 2~3종)
  - 신규 `game/scripts/world/village_interior.gd`, `game/scripts/world/village.gd`, `game/scripts/world.gd`, `game/scripts/main.gd` (문 앞 `F` 페이드 전환, 복귀 출구 좌표 보존, 실내 카메라·조명·오클루전 분리)
  - 여관 서비스: 소액 코인 숙박(HP/MP 전회복) + 선택 원정 버프 3종(강인함: 최대 HP+, 예리함: 공격/주문+, 바람걸음: 이속/경험치+, 귀환·사망 시 해제)
  - 마을·실내 지도 평면도 통합(`area_map.gd`).
- **완료·검증 기준**: 8개 실내 입퇴장·NPC 상호작용·여관 숙박/버프 적용/해제 실제 입력 검증, 기존 마을 서비스 테스트(`title_flow`, `world_test`, `ui_workshop`) 갱신 통과.

### Phase 4 — 상태이상/버프 · 아이템 135도안 & 소모품 6종 · 스킬 21종(`Q/E/R/T`) · Save Schema v5
- **목표**: 전투 빌드 다양성을 대폭 확장하고 저장 스키마를 v4→v5로 단일 마이그레이션.
- **주요 변경 파일**:
  - 신규 `game/data/status_effects.gd` (화상·빙결둔화·중독·기절·보호막·광폭화 공용 프레임워크)
  - `game/data/loot_rules.gd`, `game/data/item_catalog.json`, `game/scripts/equipment.gd` (고유효과 3종→12종, 세트효과, 신규 도안 45종 → 총 135도안, UI 아이콘 자동 렌더링)
  - `game/data/potions.gd`, `game/scripts/hud_potion.gd`, `game/scripts/hud_art.gd` (소모품 6종: 회복 물약·마나 물약·공격 영약·신속 영약·방어 비약·귀환 두루마리, 단축키 `1~3`)
  - `game/data/progression.gd`, `game/data/combat_moves.gd`, `game/scripts/player.gd`, `game/scripts/combat_fx.gd`, `game/scripts/hud_skill_graph.gd` (공용 12 + 직업별 3×3 = 21종, 직업 스킬 1~5랭크 성장, 4슬롯 `Q/E/R/T`, 공용/직업 탭 UI, 신규 스킬 일러스트/VFX)
  - `game/scripts/slot_store.gd`, `game/scripts/session.gd` (Schema v5 및 v1~v4 무손실 계승)
- **완료·검증 기준**: v1~v4 저장 이관 회귀, 12효과·세트효과·소모품 `1~3`·스킬 21종 4슬롯 실제 전투/입력 검증.

### Phase 5 — 적 패턴 확장 · 다종 무리 · 연속 웨이브 · 네임드 18종 · 하드코어 보스 호위
- **목표**: 필드 사냥과 보스전에 예측 불가능한 긴장과 보상을 부여하되 난이도별 출현률·전역 쿨다운으로 공정성 유지.
- **주요 변경 파일**:
  - `game/data/monsters.gd`, `game/data/monsters_ko.tres`, `game/scripts/enemy.gd`, `game/scripts/monster_attack.gd` (정예 특성 6종, 일반 보조패턴, 필드보스 6종 2페이즈, 회전 스윕/연쇄 추적 장판/도넛 링/소환 예고)
  - `game/scripts/field_director.gd`, `game/scripts/session.gd` (다종 혼합 무리 공유 어그로, 연속 웨이브 2~3파 예고+추가 보상, 네임드 18종+호위 3~5체+전용 칭호/오라/확정 보상, 보스 호위 1~2체, 전역 쿨다운·액터 캡·안전지대 배제)
  - 예시 출현률(노말→불지옥): 다종 무리 `12%→30%`, 연속 웨이브 `4%→14%`, 네임드 무리 `3%→10%`, 보스 호위 `8%→30%`.
- **완료·검증 기준**: 중복 처치 영수증 차단 유지, 출현률 통계 검증, 안전지대/치유사 배제 검증, 보스 2페이즈·네임드 실전 입력 검증.

### Phase 6 — 성능 최적화 · 전체 QA/패키지 검증 · 문서 동기화
- **목표**: 41액터 기준 Windows 릴리스 프레임 간격 p95 `≤ 16.7ms` 목표 달성, 전체 회귀/입력/패키징 검증, 최종 문서 동기화.
- **완료·검증 기준**: `scripts/build.py` 등록 QA 전체 통과, 벤치마크 재측정, 패키징 스모크 테스트, `spec.md`/`designs.md`/`IMPLEMENTATION_SUMMARY.md`/`CHANGELOG.md` 갱신.

## 3. Save Schema v4 → v5 확정 계약 (Phase 4 적용 완료)

> Phase 1~3에서는 기존 `slot-v4` 형식을 보존했고, Phase 4에서 단일 스키마 승격(`slot-v5-0.sav`, `slot-v5-1.sav`)으로 통합했다.

| 필드 | v4 (이전) | v5 (Phase 4 확정) | v1~v4 → v5 이관 규칙 |
| --- | --- | --- | --- |
| `schema` | `4` | `5` (엄격 `int`) | 구 세대 뱅크 파일 보존, 새 `slot-v5-*.sav` 기록(`"legacy"`=`schema < 4`) |
| `progression.loadout` | 3칸 (`Q/E/R`) | 4칸 (`Q/E/R/T`) | 4번째 칸 `""` 추가 |
| `progression.ranks` | 공용 6 + 직업 1(고정 1) | 공용 12 + 직업 3(1~5랭크) | 미보유 신규 스킬 `0` 초기화 |
| `consumables` | `potions` 1종 | `{"counts": {5종 수량}, "slots": [3칸]}` + 기존 `potions`(`hp_potion` 수량·`assigned`·`rng`) 이중 호환 동기화 | 기존 `potions.count`→회복 물약, 슬롯 1 유지 |
| `inn_buff` | 없음 | 엄격 `String` (`""` 또는 `"stamina"`/`"focus"`/`"breeze"`) | `""` 초기화 (필드 귀환·사망·슬롯 교체 시 해제) |
| `waypoints` | 없음 | 지역별 활성 웨이포인트 ID 배열(`String` 키) | 기본 입구 웨이포인트 자동 포함 |
| `fog_of_war` | 없음 | 지역별 탐험 비트셋(`String` 키, `0` 또는 `448B` `PackedByteArray`) | 빈 배열(미탐험) 초기화 |
| `design` 범위 | `0..89` (90종) | `0..134` (135종) | 기존 도안 ID·능력치·난수 완전 보존 |

## 4. Phase 1 작업 체크리스트

- [x] Phase 0 상세기획서 및 로드맵 작성 (`tasks/volume_up_060.md`, `spec.md`, `designs.md`)
- [x] Blender 5.2 신규 테마 필드 3D 프롭 GLB 31종 생성 (`art/blender/field_props_v060.py`, 31/31 Godot 임포트 완료)
- [x] `field_layout.gd` `512×448m` 확장, 7소지역/7랜드마크/5보물함/3웨이포인트, 2계층 도로망, 곡선 수계(교량 2 + 여울 2) & O(1) LUT
- [x] `height.gd` 2.0m 격자 다층 지형, `collision_surface.gd` / `terrain.gd` 곡선 수면·다중 교량·`DeepRiverWalls` 프리즘·1024² 도로 마스크
- [x] `fields.gd` 31종 GLB 배치, 16슬롯 MultiMesh 프로토타입, 테마 세트피스(22 클러스터/지역), 웨이포인트 표석·링
- [x] `world.gd`, `main.gd`, `hud.gd`, `hud_shell.gd`, `session.gd`(1줄 `waypoint` 허용, Schema v4 유지), `area_map.gd` 최소 호환 패치 및 `data/*` 동기화
- [x] Godot 임포트 + 테스트 갱신 및 전체 검증 통과 (`0 failures`)
- [x] `art/review/v060_phase1_*.png` 시각 캡처 및 육안 검수

## 5. Phase 1 검증 기록 · 감사 #5 시정 완료 (2026-12-19 KST)

### 공식 QA 스위트 및 Windows 패키징 스모크 (`scripts/build.py --target windows --test --smoke`)
- 실행 출력: 스크래치 디렉터리(`scratch/v060_p1_dist`, 검증 후 삭제) — 기존 `dist/` 아카이브 보존.
- 결과: **39/39 PASS** (등록 QA 38종 + `tests/benchmark_cancel.gd`), `EXIT=0`, **`ERROR:` / `SCRIPT ERROR:` 0건**.
- Windows 패키지 스모크: `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root`, 신규 마법사 생성·이어하기 통과.
- 후속 UI·지도 문구 수정(`hud_ko.tres:55`, `hud.gd:474`) 후 부분 회귀 재실행(`EXIT=0`, `errors=0`): `tests/ui_030.gd`(25 checks, 24 clicks), `tests/ui_hint_stability.gd`(5 checks, 8 clicks), `tests/expedition_layout.gd`(1,169 checks), `tests/field_services_input.gd`(29 checks, 10 clicks), `tests/area_map.gd --capture`(0 failures, Vulkan).

### 주요 테스트 및 Section 10 재감사 정량 지표
| 테스트 / 지표 | 결과 | 비고 |
| --- | --- | --- |
| `world_test.gd` | **211,255 checks, 0 failures** | 512×448m, 1024² 마스크, 18곳 웨이포인트 평탄화(`< 0.02m`, `IMP-F023`), 4횡단·교량 양단 높이·`BridgeRail` 24/24(`DBG-F051`), 개울 중심선 일치(`DBG-F043`), `3:temple_marsh` 주도로 비침수(`IMP-F029`), 스폰↔웨이포인트 최소 `12.0m`(`DBG-F050`), 육상 프롭/세트피스 비-지면·여울 0건(`DBG-F046`), `BIOME_COLLIDERS`·슬롯 9·10 충돌체(`DBG-F047`) |
| `terrain_query_test.gd` | **94,154 checks, 0 failures** | LUT↔해석 동치성(`analytic_us=94168` → `lut_us=1428`, **약 66배 가속**), 24개 횡단 전폭 불일치 0건(`DBG-F041`), bit 2 마진(`DBG-F049`), 연못 AABB `.grow(0.35)`(`DBG-F052`) |
| `audit_regression_test.gd` | **85 checks, 0 failures** | `DBG-F048` 실강 좌표 + `kind == "deep"` 단언, `DBG-F042` 6지역 12여울×3오프셋 **36/36** 60Hz 탈출 스텝 `> 0.04m`, `DBG-F051` 난간 4/4 고유 인덱싱, `IMP-F024` 정적 SVG 검증 |
| `tests/mixed_groups.gd` | **12/12 pairs, 0 failures** | `DBG-F040` 전 6지역 첫 포켓 고립 해소(`<= 5.0m`) |
| `tests/field_services_input.gd` | **29 checks, 0 failures, 10 clicks** | `SEC-F006` / `DBG-F044` 웨이포인트 원격·사망·전투·비문자열·자기표석 차단, 액션 중단, 즉시 활성화·토스트, `pin.svg` 아이콘 확인 |
| `tests/area_map.gd` | **0 failures** | `IMP-F025` / `IMP-F028` 전 6지역 마커/라벨 비중첩, `중계 표석` 범례, `800×600·150%` 폭 내 수용, 강 볼록 띠 쿼드 렌더(삼각분할 오류 0건) |
| `content_030_test.gd` | **324 checks, 0 failures** | `IMP-F022` 512×448m·7소지역·5보물함 갱신 |
| `combat_expansion_test.gd` | **75 checks, 0 failures** | `IMP-F022` 동적 곡선 수계 좌표 갱신 |
| `tests/ui_030.gd` | **25 checks, 0 failures, 24 clicks** | `IMP-F022` + `map_surface_hint` 수정 후 재검증 |
| `world_traversal_test.gd` | **102 checks, 0 failures** | 6지역 실제 WASD 교량/여울 횡단, 능선·보물함·웨이포인트 접근 |
| `item_expansion_test.gd` | **1,189 checks, 0 failures** | `district in 7` 임시 브릿지 호환(`IMP-F027`) |
| `expansion_030_test.gd` | **57 checks, 0 failures** | `lumber_camp`/`outpost`/`shrine` 및 v0.5.0 v4 보존(`DBG-F053`) |
| `quest_book_test.gd` | **221 checks, 0 failures** | 7소지역·5종 보물함 의뢰 문구 동기화(`IMP-F027`) |
| `ecology_test.gd` / `session_test.gd` / `mark_geometry_test.gd` / `forest_paths.gd` / `benchmark_cancel.gd` | **전원 PASS (0 failures)** | `ecology` 2,124 · `session` 1,536 · `mark_geometry` 28 · `forest_paths` 566 waypoints · `benchmark_cancel` 일시정지 취소 확인 |

- 6지역 세트피스·그로브 실측(`capture_v060_p1.gd` Forward+ Vulkan): 전 지역 `setpieces=72`(`>= 18`), `grove_instances` = R0 `11,036` / R1 `10,914` / R2 `10,906` / R3 `9,220` / R4 `10,889` / R5 `10,902`, `min_sp_grove` = `5.54` / `5.54` / `5.50` / `5.52` / `5.52` / `5.51m`(전원 `>= 4.5m`, `DBG-F045`).

### 에셋 및 시각 검수 (감사 #5 재캡처 완료)
- Blender 5.2로 `art/blender/field_props_v060.py` 재실행 → `prop_volcano_minecart.glb`·텍스처 대비 보강 및 `pin.svg` 추가(총 **54종 SVG**), Godot 에디터 헤드리스 임포트 완료.
- Forward+ Vulkan 시각 캡처 3종 재검수 완료(전원 통과):
  - `art/review/v060_phase1_forest.png`: 입구 단일 표지판(`IMP-F030`), 평탄한 `wp_entry` 청록 링 및 외곽 `wp_west` 회색 링(`IMP-F023`), 수변·교량 무관통·무버섯(`DBG-F046`), 벌목 마차 세트피스 나무 비관통(`DBG-F045`).
  - `art/review/v060_phase1_biomes.png`: 전 6바이옴 세트피스 비차폐·비관통·물 위 모닥불 0건, 우하단 화산 광차 따뜻한 금속/황동/잉걸불 대비 개선 확인(`IMP-F030`).
  - `art/review/v060_phase1_map_forest.png`: 512×448m 곡선 강 볼록 띠·개울·4횡단·7소지역 라벨·7랜드마크·5보물함·3웨이포인트 핀(`중계 표석` 범례 포함) 비중첩 확인, `150%` 글자 배율 하단 `map_surface_hint` 1줄 무절단 확인.
- 후속 폴리시 및 이월 추적 메모:
  - (`IMP-F031`, Phase 2~3): 사막·묘지·설산·화산 등 비산림 바이옴의 산포 프로토타입 슬롯 5(`prop_tree_stump`, 도끼 그루터기)와 **슬롯 7(`prop_boulder_moss`, 녹색 이끼 바위)**을 바이옴별 소형 암석/파편 및 `field_rock`(바이옴 `ROCK_TINTS`)으로 분기.
  - (`IMP-F032`/`SEC-F008`, Phase 4): `world.set_active_waypoints()`를 Save Schema v5 `waypoints` 영구 저장 복원과 연결하고 허용 목록 필터·`default_active` 보존 강제(`world.gd` 허용 목록 방어 로직 선반영 완료).
  - (`DBG-F054`/`DBG-F036`/`SEC-F007`, Phase 6): 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤 최적화·Windows 릴리스 120초 GPU 벤치마크 `p95 ≤ 16.7ms`·`export_presets.cfg` `*.blend` 방어 배제 및 패키징 스모크 확장.

### Re-audit #1 종결 (`docs/audit/audit_report_6.md`)
- **최종 판정: `PASS`** (Critical 0, Major 0, `Needs Spec Clarification` 0, `XPF-F006`~`008` 3/3 해소, 공식 `scripts/build.py --target windows --test --smoke` **39/39 PASS**, `PACKED_GLYPHS windows 54 loaded, 0 failures`).
- **Phase 2 착수 초반 보강 대상 Known Issues (비차단 Minor 2건)**:
  - `DBG-F055` (`DBG-F053` 잔여 마감, `TEST-001`): `fields.gd:_groves()`의 `(pos, variation)` 샘플을 `grove_samples` 메타로 노출하고 `world_test.gd`가 헤드리스 원점 반환 `MultiMesh.get_instance_transform()` 대신 해당 메타 배열(+좌표 분산 `> 200m` 및 결함 주입 자기검사)을 검증.
  - `DBG-F056` (`DBG-001`): `fields.gd:808` `_theme_setpieces()` 슬롯 2 보조 프롭 `biome_prop(2, base + off1, yaw + 0.8, 1.05, false)`를 `true`로 정렬해 `_groves()`(`fields.gd:876-886`)와 충돌 일관성 확보.

## 6. Phase 2 상세 아키텍처 및 검증 기준

### 범위 및 설계 계약
1. **고해상도 CPU 베이크 카르토그래피 (`game/scripts/area_map.gd`)**:
   - `AreaMap.chart_texture(data)` 캐시 텍스처(필드 `1024×896`, 마을 `768×604`)를 `CornerMinimap`과 공유한다.
   - 필드 베이크: `256×224`(높이 격자 `261×229` 동등 해상도)에 북서(NW) 법선 힐셰이드·고도 색조·섬유 노이즈·주(`1.0m`)/계(`0.5m`) 등고선·급경사(`slope > 0.13`) 암석 해칭·2계층 도로망을 일괄 베이크한 뒤 `1024×896`으로 큐빅 업스케일하고, 곡선 수면(강 볼록 띠·연못·개울)·물가 테두리·파문·교량/여울 실루엣·실제 `grove_samples` 기반 수관 군락·세트피스 실루엣·외곽 34px 양피지 비네팅을 합성한다.
   - 지도 오버레이: 8방위 나침반 장미(우상단 예약 영역), 줌 연동 동적 축척 막대(좌하단), 탐험률(`"탐험 %d%%"`).
2. **줌 · 패닝 · 필터 · 지도 클릭 빠른 이동 (`area_map.gd`, `hud.gd`, `main.gd`, `session.gd`)**:
   - 커서 기준 마우스 휠 줌(`1.0x~3.0x`) 및 툴바(`−`/`100%`/`+`), 좌드래그 패닝(경계 클램프), 더블클릭 초기화, 4종 마커 필터(`waypoints`, `caches`, `landmarks`, `services`).
   - 기존 `"waypoint_travel"`(`SEC-F006` 표석 근접 계약)을 100% 유지하면서 지도 클릭 이동은 별도 **`"map_waypoint_travel"`** 명령으로 분리한다(`region >= 0`, `player.hp > 0`, `hud.active == "map"`, `session.can_map_travel()` = 활성 노선 일치·비전투·`combat_lock <= 0.0`, 활성 허용 목록, 비-자기표석, `player.interrupt_action()`, 도착 FoW 개방, `_update_service()`).
3. **탐험 안개(FoW, `game/scripts/world/fog_of_war.gd`)**:
   - `64×56` 1비트 `PackedByteArray`(지역당 `448`바이트, 셀 `8.0m`, 시야 반경 `34.0m`, 입구 `36.0m`·활성 웨이포인트 `24.0m` 초기 개방).
   - Phase 2~3에서는 동일 슬롯 실행 세션 내 지역별 메모리(`_session_fog`: 귀환·사망·난이도 변경 시 보존, 타이틀 복귀·슬롯 전환·재시작 시 초기화; 원정 단위 초기화되는 활성 웨이포인트와 구분)에만 유지해 Save Schema v4를 보존하며, Phase 4 Save Schema v5 승격 시 `world.fog_bytes()` / `world.set_fog_bytes()`를 연결한다. 미탐험 미개봉 보물함은 지도에서 숨긴다.
4. **실시간 코너 미니맵 (`game/scripts/minimap.gd`)**:
   - `MOUSE_FILTER_IGNORE` 비차단 오버레이, 우상단 위치 패널 하단 도킹, 필드 `112m` 정사각 추적(마을 전체), `world.fog_version()` 변경 시에만 FoW 텍스처 갱신, 북쪽 표식·키 배지·탐험 `%`, 수호자 림 클램프.
   - `minimap` 입력 액션(`KEY_N`, `interface.cfg` 재지정 가능) 및 설정 `show_minimap` 토글 지원.

### Phase 2 작업 및 검증 기준
- [x] Part A `DBG-F055` / `DBG-F056` 보강 및 `world_test.gd`(211,280 checks, 결함 주입 자기검사 + 별도 프로브)·`world_traversal_test.gd`(102 checks)·`tests/forest_paths.gd`(566 wp) 통과 (2026-12-19, `grove_samples` 7,084~7,153개·분산 `511.8×447.9m`)
- [x] `fog_of_war.gd`·`world.gd`·`session.gd`·`main.gd` 연동 및 `game/tests/fog_of_war_test.gd` 단위 검증 (`15 checks, 0 failures`, `1.0s`)
- [x] `area_map.gd` `1024×896` 카르토그래피(베이크 `922ms`, 마을 `768×604` `329ms`)·줌/패닝/필터/FoW/나침반/축척/지도 클릭 이동 및 `hud.gd` 툴바·설정 토글
- [x] `minimap.gd` 실시간 코너 미니맵 및 `tests/minimap_fow.gd`(`23 checks, 0 failures`)·확장 `tests/area_map.gd`(실제 M/Esc/휠/드래그/클릭·보안·54조합 `0 failures`) 검증
- [x] `scripts/build.py --target windows --test --smoke` **41/41 PASS** (등록 QA 40종 + `benchmark_cancel.gd`, `10m53s`, `ERROR`/`SCRIPT ERROR`/`WARNING` **0건**, `PACKED_GLYPHS windows 54 loaded, 0 failures`)
- [x] Forward+ Vulkan 캡처 5종(`v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`, `map_forest.png`, `map_town.png`) 육안 검수 완료

### Phase 2 검증 기록 (2026-12-19 KST)
- **Part A Known Issues 종결 (`audit_report_6.md`)**:
  - `DBG-F055` (`DBG-F053` 잔여 마감): `fields.gd:_groves()` `grove_samples` 메타 노출 및 `world_test.gd:audit_grove_samples()` 전환(`> 6000` 샘플, 분산 `511.8×447.9m > 200m`), 깊은물·세트피스 결함 주입 자기검사 + 별도 프로브(`dirty_bad_water=1`) 검증 완료.
  - `DBG-F056`: `fields.gd:808` `biome_prop(2, base + off1, yaw + 0.8, 1.05, true)` 정렬 및 전 6지역 `BIOME_PROPS[r][2]` 3D 박스 충돌 검출(`world_test.gd` 211,280 checks, `world_traversal_test.gd` 102 checks, `forest_paths.gd` 566 wp 0 failures).
- **Phase 2 성능·QA·패키지**:
  - `AreaMap.chart_texture()` CPU 베이크: 필드 `1024×896` **`922ms`** (256×224 힐셰이드 + `mask.get_data()` + 큐빅 업스케일 + 스캔라인 폴리곤 + 외곽 34px 비네팅), 마을 `768×604` **`329ms`**.
  - `python scripts/build.py --target windows --test --smoke --output <scratch>` (검증 후 삭제, 기존 `dist/` 보존): **41/41 PASS**, `ERROR/SCRIPT ERROR/WARNING: 0`, `terrain_query_test` `94,154 checks`(`analytic_us=101713` → `lut_us=1509`, 약 67배), `area_map` 54조합(6지역×3해상도×3배율) 비중첩·무클리핑 + 휠/드래그/필터/`map_waypoint_travel` E2E·보안 통과, `minimap_fow` 23 checks 통과, `PACKED_GLYPHS windows 54 loaded, 0 failures`, Windows 패키지 실행·마법사 생성·이어하기 통과.
- **시각 검수(Forward+ Vulkan 5종)**:
  - `art/review/v060_phase2_map_forest.png`: 탐색 경로(`탐험 14%`) 양피지 FoW 개방·힐셰이드·등고선·수관·나침반·`80 m` 축척·툴바·범례 정상.
  - `art/review/v060_phase2_map_zoomed.png`: `220%` 확대 시 `1024×896` 교량 판자·수변/파문·개울·수관·`40 m` 동적 축척 선명(화면 밖 마커는 테두리 방향 핀으로 클램프).
  - `art/review/v060_phase2_minimap_hud.png`: `1280×720·100%` 및 `800×600·150%` 모두 우상단 위치 패널 하단 도킹, 단축키/스킬바 비중첩, `"북"`·`14% [N]` 표기 정상.
  - `art/review/map_forest.png`(`150%`)·`art/review/map_town.png`: 클리핑·중첩 없음 확인.
  - 감사 #7(`docs/audit/audit_report_7.md`, `HOLD`, Part A 3/3 `Resolved`) 시정 기준: P0 Major 4건(`DBG-F057`~`060`, `XPF-F009`/`010`) + P1 Minor 9건(`SEC-F009`~`010`, `DBG-F061`~`063`, `IMP-F033`~`036`) 일괄 시정.
  - (`Deferred to Later Phase`) `IMP-F037`(Phase 4: `world.set_active_waypoints()` 활성 표석 FoW 24m 개방·`minimap.gd` `World` 인스턴스 ID 캐시 키·`max_alpha` 정규화) 및 `DBG-F064`(Phase 3/6: `AreaMap.chart_texture()` cold 베이크 최적화·`_charts` `chart_id` 캐시 키·`FORMAT_L8` 가드)는 해당 Phase에서 통합 검증.

### 감사 #7 시정 체크리스트 및 검증 결과 (Phase 2 Re-audit #1 대비, 2026-12-19 KST)
- [x] `IMP-F035` / `IMP-F036`: 5개 문서(`tasks/volume_up_060.md`, `spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`) 베이크 순서·Phase 2 계약·실내 평면도 `(Phase 3 통합)`·`_session_fog` 수명·`N` 입력 행 동기화
- [x] `DBG-F057`: `hud.refresh()` 지역 변경 `_layout()` 즉시 호출, `hud_art.gd:location_rect()` 단일 원천 도킹, `sync_minimap()` 숨김 선행 게이팅 및 토글 ON/모달 닫힘 즉시 1회 동기화 (`tests/minimap_fow.gd` 63 checks, 0 failures — 실전환 4조합+귀환+숨김 미베이크)
- [x] `DBG-F058`: 확대 마을 `_draw_footprints()` `Geometry2D.intersect_polygons()` 클리핑(`Town 2.0x/2.5x/3.0x` 외곽 돌출 0건), 확대 필드 화면 밖 마커 컬링 및 `waypoint_at()` 화면 밖 차단 (`tests/area_map.gd` `reserved_overlaps == 0`, 0 failures)
- [x] `DBG-F059` / `SEC-F009`: `FogOfWar` 정적 tone/정수 alpha LUT·RGBA8 `PackedByteArray` 직접 기록·dirty 사각형 증분 갱신(`FOG_BENCH inc_median_ms=0.030 inc_p95_ms=0.058 full_median_ms=1.021 full_p95_ms=1.163`, `diff_fresh=0`/`diff_ref=0` 100% 동치)·`minimap.gd` `world.fog_image()` 직접 재사용·`is_finite()` 가드 (`game/tests/fog_of_war_test.gd` 30 checks, 0 failures)
- [x] `DBG-F060` / `SEC-F010`: `hud_settings.gd` `_keep_shortcut_free("minimap", ...)` 및 `static var _boot_defaults`, `main.gd:_service_context()` `error_layer` 차단 (`game/tests/audit_regression_test.gd` 98 checks, 0 failures — `Preferences.UI_ACTIONS` 6종·`KEY_N` 마이그레이션·타이틀 복귀 후 15종 `reset()`)
- [x] `DBG-F061` / `DBG-F062` / `DBG-F063`: 마을 동적 축척 `[1,2,5,10]`(오차 `< 1%`)·범례 `탐방로` 단축(`road_end_x + 2.0 <= text_x` 54조합)·8방위 대각 침, 미니맵 `112×112m`/마을 비율 유지·`text_scale` 라벨(`150% >= 12px`)·축하 배너/`GuardianPoi` 회피(9조합), `fields.gd:biome_prop` `prop_slug` 메타·`world_test.gd` 엄격 검증(211,280 checks, 0 failures · 별도 비활성화 주입 프로브 **`30/30` 탐지**)
- [x] `IMP-F033` / `IMP-F034`: 지도 툴바 한국어 7건 `map_ko.tres` 외부화(UI 스크립트 하드코딩 0건)·`map_surface_hint` `%s` 동적 바인딩(`KEY_B` 재지정 시 `"B:"` 반영 확인), 툴바 `44px` 유지·OFF `font_color`·`view_states["map"].filters` 보존·범례 감광 및 `보물 상자` 범례 추가(54조합 통과)
- [x] 공식 `scripts/build.py --target windows --output <scratch> --test --smoke` **`rc=0`**, **41/41 PASS (`0 failures`)**, `ERROR/SCRIPT ERROR/WARNING: 0`, `WORKSHOP_UI 1169 checks`, `PACKED_GLYPHS windows 54 loaded, 0 failures`, Windows 패키지 스모크 PASS (임시 빌드 폴더 삭제 완료, 기존 `dist/` 보존)
- [x] Forward+ Vulkan 캡처 5종(`v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`, `map_forest.png`, `map_town.png`) 재촬영 및 육안 검수 완료(실전환 비중첩·`220%` 나침반 비중첩·8방위 대각 침·`보물 상자` 범례·`탐방로` 간격·`44px` 툴바·`150%` 미니맵 배지 확인)

### Re-audit #1 종결 (`docs/audit/audit_report_8.md`)
- **최종 판정: `PASS`** (7차 `Needs Fix` **13/13** 전원 `Resolved`, `XPF-F009`/`XPF-F010` **2/2** `Resolved`, 공식 `scripts/build.py --target windows --test --smoke` **41/41 PASS**, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건, `PACKED_GLYPHS windows 54 loaded, 0 failures`, **Phase 3 진입 승인 권고**).
- **비차단 Known Issue / Phase 3 선행 반영**: `DBG-F065`(`fog_of_war.gd` `reveal_circle()` `_reset_clean = false` + Case 1A/1B/1C) 및 `DBG-F064` Phase 3 부분(`area_map.gd` `chart_id` 캐시 키 + `FORMAT_L8` 방어 가드).

## 7. Phase 3 상세 아키텍처 및 검증 기준

### Phase 3 선행 정리 (감사 #8 권고)
1. **`DBG-F065` (`game/scripts/world/fog_of_war.gd`, `game/tests/fog_of_war_test.gd`)**:
   - `reveal_circle()` `if added > 0:` 내부에 `_reset_clean = false` 추가 및 미사용 `_inv_weight_table` 정리.
   - Case 1A(`update→reset→reveal→update`), Case 1B(`reveal→update(c1)→build(c2)`), Case 1C(`update→load_bytes(zeros)→reveal→update`) `diffs == 0` 회귀 단언 추가.
2. **`DBG-F064` Phase 3 부분 (`game/scripts/area_map.gd`)**:
   - `_charts` 캐시 키를 `str(data.get("chart_id", region))`로 확장해 야외 마을(`"town"`)과 실내 8곳(`"interior:<id>"`) 간 캐시 충돌 방지.
   - `mask.get_format() != Image.FORMAT_L8` 시 복제 후 `FORMAT_L8` 변환 방어 가드 추가.
3. **`IMP-F031` (`game/scripts/world/fields.gd`)**:
   - 비산림 바이옴 프로토타입 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`)을 바이옴별 암석/고사목(`dead_tree`, `rocks(ROCKS[area])`)으로 분기.

### Phase 3 본 구현 범위 및 계약
1. **야외 수레마을 `96×80m` 확장 (`village_layout.gd`, `terrain.gd`, `village.gd`, `world.gd`)**:
   - `BOUNDS = Rect2(-48, -40, 96, 80)`, `TEXTURE_BOUNDS = Rect2(-56, -48, 112, 96)`, `1024×1024` 도로 마스크.
   - 6개 구역(`중앙 광장`, `상업 지구`, `촌장 회관`, `여관 지구`, `마차 정거장`, `주거 지구`), 중앙 분수대`(0, -1.5)`, 동쪽 개울(`x = 28.5 + 2.8*sin(z*0.085)`, 반폭 `2.1m`, `shallow 0.7x`) 및 목조 아치 교량 2개(`bridge_main`/`bridge_north`, `1.0x`), 야외 `coach`/`traveler` 및 건물 출입구 8곳(`door_shop`, `door_inn`, `door_elder`, `door_chest`, `door_house_1..4`).
2. **독립 실내 8곳 (`village_interior.gd`, `main.gd`, `player.gd`)**:
   - `shop`, `inn`, `elder`, `chest`, `house_1`..`house_4` 각기 고유 레이아웃·가구 GLB·NPC·`256×256` `FORMAT_L8` 평면도 마스크 보유.
   - 문 앞 `F` 페이드 전환(`0.12s`, `reduced_flash`/헤드리스 즉시), 야외 복귀 좌표(`_town_return_pos`) 보존, 앞벽(`+Z`) 컷어웨이(`0.32m`, `occluding=false`), 실내 카메라 줌인(`15.0 ↔ 11.2`), 실내 따뜻한 난로/벽 조명 분리.
3. **여관 서비스 (`game/data/inn_rules.gd`, `session.gd`, `hud.gd`)**:
   - Save Schema v4(`slot_store.gd` 0줄 변경) 보존을 위해 Phase 3에서 활성 여관 버프는 세션 런타임 메모리(`_inn_buff`)로 관리하고 Phase 4 Save Schema v5에서 영속화한다.
   - 소액 코인 숙박(`5`코인 → HP/MP 100% 회복, 양쪽 가득 참 시 비활성).
   - 선택 원정 버프 3종(상호 배타, 필드 귀환·사망·슬롯 전환·타이틀 복귀 시 해제): `stamina`(12코인, 최대 HP +20% 최소 +25), `focus`(15코인, 공격·주문력 +15% 최소 +2), `breeze`(15코인, 이동속도 +12% · 처치 경험치 +20%).
4. **마을·실내 지도 평면도 통합 (`area_map.gd`, `minimap.gd`, `map_ko.tres`, `hud_ko.tres`)**:
   - 야외 마을 `96×80m` 지도(개울·2교량·6구역·8출입구·`coach`/`traveler`)와 실내 8곳 목조 평면도(`chart_id = "interior:<id>"`) 통합 렌더링, `CornerMinimap` 야외 마을 `44×44m` 추적 / 실내 전체 비율 유지.
5. **에셋 확장**:
   - Blender 5.2 신규 `village_assets_v060.py` 18종 GLB + `village_npcs.py` 신규 NPC 3종(`npc_innkeeper`, `npc_villager_a`, `npc_villager_b`) = 총 21종 GLB.
   - UI 황동 SVG 문양 2종 추가(`inn.svg`, `door.svg`, 총 **56종 SVG**).

### Phase 3 작업 체크리스트
- [x] `DBG-F065` (`fog_of_war.gd`, `fog_of_war_test.gd`) + `DBG-F064` Phase 3(`area_map.gd`) + `IMP-F031`(`fields.gd`) 선행 보강
- [x] Blender 5.2 신규 마을·실내·NPC 21종 GLB + SVG 2종(`inn.svg`, `door.svg`) 생성 및 Godot 임포트
- [x] `village_layout.gd`·`terrain.gd`·`village.gd` `96×80m` 야외 수레마을 확장
- [x] `village_interior.gd`·`world.gd`·`main.gd`·`player.gd` 독립 실내 8곳 및 페이드 전환/카메라/조명 분리
- [x] `inn_rules.gd`·`session.gd`·`hud.gd`·`hud_art.gd`·`hud_shell.gd`·`hud_style.gd` 여관 숙박/버프 UI 및 i18n
- [x] `area_map.gd`·`minimap.gd` 마을 `96×80m` 및 실내 8곳 평면도 통합
- [x] 기존 테스트 갱신 + 신규 `tests/village_interiors.gd` 등록(`scripts/build.py` **42종 QA**)
- [x] 공식 `scripts/build.py --target windows --output <scratch> --test --smoke` **42/42 PASS** (`56종 SVG`) 및 Forward+ Vulkan 시각 캡처 검수

### Phase 3 검증 기록 (2026-12-19 KST)
- **Part A 선행 정리 (감사 #8 권고 종결)**:
  - `DBG-F065`: `fog_of_war.gd` `reveal_circle()`에 `_reset_clean = false` 추가 및 미참조 `_inv_weight_table` 정리, 바이트 단위 전-비개방 스킵 최적화. `game/tests/fog_of_war_test.gd` Case 1A/1B/1C 추가 및 **`33 checks, 0 failures`** (`FOG_BENCH inc_median_ms=0.037 inc_p95_ms=0.059 full_median_ms=0.764 full_p95_ms=0.960`, 단독 실행 `inc_median_ms=0.028`, `full_median_ms=0.651`).
  - `DBG-F064` Phase 3 부분: `area_map.gd` `_charts` 캐시 키를 `str(data.get("chart_id", region))`로 확장하고 `mask.get_format() != Image.FORMAT_L8` 변환 방어 가드 추가 (`tests/area_map.gd`·`game/tests/world_test.gd`에서 마을+실내 8곳 고유 차트 **9종** 및 `RGB8→L8` 변환 확인).
  - `IMP-F031`: `fields.gd` 비산림 바이옴 슬롯 5·7 분기 (`area in [0,3]` 그루터기/이끼 유지, `area==2` 슬롯 5 → `dead_tree`, 그 외 암석). `art/review/v060_phase1_biomes.png` 육안 확인 완료.
- **Phase 3 구현·통합·보안 수정**:
  - **에셋**: `art/blender/village_assets_v060.py` 18종 GLB + `art/blender/village_npcs.py` 3종 GLB(`npc_innkeeper`, `npc_villager_a`, `npc_villager_b`) = 총 21종 GLB, `art/ui_workshop/build_glyphs.py` `inn.svg`/`door.svg` 추가(총 **56종 SVG**). Godot `--import` `IMPORT_RC=0` (오류/경고 0건).
  - **월드·실내·여관**: `village_layout.gd`·`village_interior.gd`·`inn_rules.gd` 신설, `terrain.gd`·`village.gd`·`world.gd`·`player.gd`·`session.gd`·`main.gd`·`hud*.gd`·`area_map.gd`·`minimap.gd`·`hud_ko.tres`·`map_ko.tres` 연동. Save Schema v4 무변경 보존(`game/scripts/slot_store.gd` **0줄 diff**).
  - **검증 중 수정 4건**: ① `area_map.gd` 엄격 GDScript 타입(`parent_body: Node`, `data.get("region", -1)`), ② `village.gd` 이동상인 가판대 오프셋(`trav_p.x - 2.2, trav_p.y + 1.2`)으로 캡슐 충돌 해소, ③ `arsenal_test.gd`가 검출한 장비 교체 회복 불변 조건 위반을 방지하기 위해 `player.gd:configure_build()` 원복 후 `stamina` 버프 최대 체력 증가분 회복을 `session.gd:_buy_inn_buff()` 내부로 이동, ④ `terrain.gd` `VillageBrook` 정점 `ARRAY_COLOR`(`#6db3b8`)·`ARRAY_NORMAL`(`UP`)·연장(`z=-46..58`) 보정으로 `water.gdshader` 수면 색상 복원.
- **테스트·패키지**:
  - 공식 `python scripts/build.py --godot <GODOT_PATH> --target windows --output <scratch> --test --smoke`: **`BUILD_RC=0`**, **42/42 PASS** (등록 QA 41종 + `benchmark_cancel.gd`), `ERROR`/`SCRIPT ERROR`/`WARNING` **0건**, **`PACKED_GLYPHS windows 56 loaded, 0 failures`**, Windows 패키지 실행·마법사 생성·이어하기 스모크 PASS (임시 폴더 삭제 완료).
  - 주요 수치: `world_test.gd` **`210,219 checks, 0 failures`**, `tests/village_interiors.gd` **`306 checks, 0 failures`**, `tests/area_map.gd` **`0 failures`**(마을 `3해상도 × 100%/150%` 겹침·범례 클린 및 `DBG-F064` 9종 고유 차트 포함), `tests/minimap_fow.gd` **`63 checks, 0 failures`**, `tests/title_flow.gd` **`0 failures`**, `tests/ui_workshop.gd` **`73 checks, 0 failures`**, `tests/progression_input.gd` **`PASS` (67 clicks)**. `terrain.gd` `VillageBrook` 정점 색상 보정 후 `world_test.gd`(`210,219 checks, 0 failures`) 및 `tests/village_interiors.gd`(`306 checks, 0 failures`) 재검증 완료.
- **시각 검수(Forward+ Vulkan 5종)**:
  - `art/review/v060_phase3_village_overview.png`: `96×80m` 수레마을 전경(분수 광장·회관·상점·2층 여관·가정집·마차·우물·울타리·시안색 `VillageBrook` 개울과 목조 아치 교량 2개) 정상.
  - `art/review/v060_phase3_interiors.png`: `shop`·`inn`·`elder`·`chest` 컷어웨이 실내 4종 2×2 콜라주(따뜻한 조명·가구 GLB·NPC·전면 개방 문턱) 정상.
  - `art/review/v060_phase3_inn_ui.png`: `수레 쉼터 여관` 패널(`inn` 문양·숙박 버튼·버프 3종 카드·지갑·초상) 클리핑·중첩 없음.
  - `art/review/map_town.png`: `96×80m` 마을 지도(`수레 개울`·교량 2개·6구역 라벨·출입구 8곳·`10 m` 축척·범례 거리) 겹침 0건 확인.
  - `art/review/v060_phase1_biomes.png`: `IMP-F031` 적용 후 비산림 바이옴(사막·묘지·설산·화산)의 이끼 그루터기/바위 제거 확인.
  - (비차단 참고) 실내 진입 직후(`entry` 좌표) 카메라 `size=11.2`에서 뒷벽 최상단 창문/책장 가장자리 약 10%가 화면 상단에 걸쳐 보이나(NPC·가구·동선 가림 없음), 내부로 이동하면 전체 벽면이 노출됨.

### Phase 3 감사 #9 시정 계획 및 기준 (2026-12-20 KST)
- **대상**: `docs/audit/audit_report_9.md` (`HOLD`, `Repeated Failure Diagnosis: Continue`)
  - **P0 차단 Major 3건 (+ `XPF-F011`, `XPF-F012`)**: `DBG-F066`(야외 개울 아치 교량 보행 고도·`ConcavePolygonShape3D` 상판·난간 충돌체), `IMP-F038`(6개 도로망 건물·프롭·우물 회피 재설계 및 `WELL_POS` `>=2.5m` 이격), `DBG-F067`(`0.12s` 페이드 전환 `MOUSE_FILTER_STOP`·`player` 동결·`TWEEN_PAUSE_PROCESS`·`hud.transitioning`·공통 정리 헬퍼).
  - **P1 권장 Minor 10건**: `SEC-F011`(`store`/`withdraw` 창고 실내 격리), `DBG-F068`(필드 `map_filters` 마을/실내 격리), `DBG-F069`(개울 수면 침엽수 배제 + 침엽수·울타리·가로등 충돌체), `DBG-F070`(`inn_buff` 엄격 `String` 검증 + 단일 원자적 `changed.emit()`), `DBG-F071`(`fields.gd` 슬롯 5·7 충돌 조건 통일 및 `_theme_setpieces()` 바이옴 분기), `DBG-F072`(여관 포커스 체인 6/6 실실행), `IMP-F039`(여관 모달 `inn.svg` 배지 및 `inn_greeting` 툴팁), `IMP-F040`(마을 축척 `[2,5,10,20]` 및 실내 탐방로 범례 제외), `IMP-F041`(핵심 시설 문 아이콘 구분·실내 카메라 헤드룸 오프셋·`VillageBrook` 남/북단 연장), `IMP-F042`(`spec.md`·`designs.md` 백필).
  - **선택 Observation**: `SEC-F012`(`tests/packaged_glyphs.gd` `checked_refs`에 `"inn"`, `"door"` 추가).
- **검증 게이트**: 공식 `scripts/build.py --target windows --output <scratch> --test --smoke` **42/42+ PASS** (`PACKED_GLYPHS windows 56 loaded, 0 failures`, `<scratch>` 삭제·`dist/` 보존), 유휴 단독 `fog_of_war_test.gd` (`inc_p95 < 0.5ms`, `full_p95 < 2.0ms`), `git diff HEAD -- game/scripts/slot_store.gd` **0줄**, Forward+ Vulkan 시각 재캡처 4종(`v060_phase3_village_overview.png`, `v060_phase3_interiors.png`, `v060_phase3_inn_ui.png`, `map_town.png`) 육안 검수.

### Phase 3 감사 #9 시정 결과 (2026-12-20 KST)
- **P0 차단 Major 3건 (+ `XPF-F011`, `XPF-F012`) 시정 완료**:
  - `DBG-F066`: `village_layout.gd:bridge_height_at()` 단일 원천(`0.17 + 0.42*(1-(dx/3.2)^2)`, 외곽 `0.65m` 선형 램프), `height.gd:walking_surface(p, region, indoor)`·`world.gd` 실내 `0.0` 분리, `village.gd:village_bridge()` `ConcavePolygonShape3D` 상판(24세그먼트, `boundary_wall` 메타) + 좌/우 난간(`village_prop="bridge_rail"`). `world_test.gd` 상판 레이/난간/실내 `0.0` 통과.
  - `IMP-F038`: `WELL_POS` `(-14.5, 12.2)` 이동(`R3`와 `>= 2.5m` 이격), `VillageLayout.roads()` R0~R5 재설계(건물·게시판·마차·우물 회피, R0 남단 `z=39.0`, R2 동쪽 연결로로 `bridge_north`→`house_4` 루프 연결), `village.gd` 동쪽 장식 통/상자 `(19.5,-5.2)/(20.1,-4.8)` 이동. 6개 도로 0.5m 3D 캡슐 스윕 비중첩 `0건`.
  - `DBG-F067`: `hud.gd` `transitioning` 방어 가드, `main.gd` `_fade_override`/`_force_interior_build_fail` 훅·`_begin_interior_transition()`/`_finish_interior_transition()` 공통 정리 헬퍼·양 트윈 `Tween.TWEEN_PAUSE_PROCESS`·`tw_in` 후 `player.interrupt_action()` 재호출·`_enter()`/`_leave_for_title()` 복원. `tests/village_interiors.gd` `dur=0.12` 상태머신 회귀(Quickpause 차단·플레이어 동결·`paused=true` 비동결·조기 실패 `alpha=0`/`IGNORE` 복원) 통과.
- **P1 권장 Minor 10건 + `SEC-F012` 시정 완료**:
  - `SEC-F011`: `session.gd:act()` `store`/`withdraw`에 `service_query.is_valid() and not service_at("chest")` 가드 추가; 기존 `game/tests/session_test.gd:214` 및 `game/tests/appraisal_test.gd:96`의 구형 `service_query` 스텁을 `"chest"`로 정렬.
  - `DBG-F068`: `hud.gd`·`area_map.gd:_filter_on()`으로 야외 마을·실내 8곳에서 필드 `map_filters` 완전 격리 및 복귀 시 필터 상태 보존 검증.
  - `DBG-F069`: `village.gd` 북측 침엽수 개울 수면(`BROOK_HALF_W + 1.8m`) 배제(16회 재시도, `village_conifers` 메타) + 침엽수(`>=36`)·울타리(`4`)·가로등(`8`) `g.solid` 충돌체 추가.
  - `DBG-F070`: `session.gd:act()` `inn_buff` 엄격 `is String` 검증, `_buy_inn_buff()`에서 `_inn_buff`/알림 선설정 후 `_commit(next)`·실패 시 롤백으로 단일 원자적 `changed.emit()` 보장(`FailingSlot` 롤백 및 스냅샷 정합 검증 통과).
  - `DBG-F071`: `fields.gd` 비산림 슬롯 7 `rocks` `1.10`, line 1007 `not shapes[variation].solids.is_empty()` 통일(R2 슬롯 5 고사목 충돌체 복구), `_theme_setpieces()` 바이옴 분기 적용.
  - `DBG-F072`: `tests/village_interiors.gd` 3해상도 × 100%/150% 포커스 체인을 `InnBuff_breeze` 구매 전에 실행해 **6/6** 실제 단언(`focus_chain_tested == 6`).
  - `IMP-F039`: `hud_ko.tres` `inn_greeting` 추가, `hud_shell.gd` 여관 모달 좌하단을 `elder.png`에서 황동 프레임 `inn.svg` 배지(`Portraitinn`)와 `inn_greeting` 툴팁으로 교체.
  - `IMP-F040`: `area_map.gd` 마을 축척 후보 `[2.0, 5.0, 10.0, 20.0]`(`20 m`, `>=42px`), 실내 `legend_metrics().has_way == false`로 탐방로 범례 행 제외.
  - `IMP-F041`: `area_map.gd:DOOR_ICONS` 핵심 시설 문 4종(`shop`/`inn`/`elder`/`chest`) 아이콘·색상 구분, `player.gd:set_camera_mode()` 실내 헤드룸 오프셋(`size=11.2` 유지), `terrain.gd:VillageBrook` `z=-78..78` 연장(64세그먼트).
  - `IMP-F042`: `spec.md:7`, `designs.md:10`, 본 문서 Section 7 선행 백필.
  - `SEC-F012`: `tests/packaged_glyphs.gd:23` `checked_refs`에 `"inn"`, `"door"` 추가.
- **최종 검증 결과**:
  - 공식 `python scripts/build.py --godot <GODOT_PATH> --target windows --output <scratch> --test --smoke`: **`BUILD_RC=0`**, **42/42 PASS**, `ERROR`/`SCRIPT ERROR`/`WARNING` **0건**, **`PACKED_GLYPHS windows 56 loaded, 0 failures`**, Windows 실행/마법사 생성/이어하기 스모크 PASS (`<scratch>` 삭제, `dist/` 보존).
  - 주요 수치: `world_test.gd` **`210,770 checks, 0 failures`**, `tests/village_interiors.gd` **`343 checks, 0 failures`**, `tests/area_map.gd` **`0 failures`**, `session_test.gd` **`1,536 checks, 0 failures`**, `appraisal_test.gd` **`37 checks, 0 failures`**, `WORKSHOP_UI` **`1,169/0`**, `MINIMAP_FOW` **`63/0`**.
  - 단독 유휴 `fog_of_war_test.gd`: **`FOG_BENCH inc_median_ms=0.022 inc_p95_ms=0.026 full_median_ms=0.545 full_p95_ms=0.613`**, **`33 checks, 0 failures`**.
  - Save Schema v4 무변경: `git diff HEAD -- game/scripts/slot_store.gd` = **0줄**.
  - Forward+ Vulkan 시각 재캡처 4종(`v060_phase3_village_overview.png`, `v060_phase3_interiors.png`, `v060_phase3_inn_ui.png`, `map_town.png`) 육안 검수 완료(도로 비중첩·우물 이격·`R2` 동쪽 루프 연결·개울 침엽수 0·남/북단 직선 절단 제거·실내 헤드룸·`Portraitinn` 황동 배지·`20 m` 축척·시설 문 4종 아이콘 구분 정상).

## 8. Phase 4 상세 아키텍처 및 검증 기준 (2026-12-20 KST)

### Phase 3 감사 #10 연계 및 선택 정리
- `IMP-F037` 잔여 1건: `game/scripts/world.gd:set_active_waypoints()`에서 복원된 활성 표석 각각에 `fog.reveal_circle(wp.pos, 24.0)` 연동 및 회귀 단언 고정.
- `IMP-F032`: Save Schema v4 → v5 단일 승격 (`slot-v5-0/1.sav`, 구 `slot-*.sav`·`slot-v2..4-*.sav` 원본 보존, `summary()` `"legacy"`는 `schema < 4` 전용, `waypoints`·`fog_of_war`·`inn_buff`·`consumables`·`progression` 4슬롯/15랭크·`design 0..134`).
- Phase 3 불변식 유지: `SEC-F011` 서비스 격리, `DBG-F070` 엄격 `is String`/`is int` 검증 + 단일 원자적 `changed.emit()` + `SAVE_FAILED` 롤백, `DBG-F067` 실내 전환 상태머신 비회귀.
- `DBG-F073` (선택 정리): `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화.

### Phase 4 체크리스트
- [x] 기준 문서 선갱신 (`spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`)
- [x] `status_effects.gd` (공용 6종 + 영약 3종)
- [x] `progression.gd` / `progression_ko.tres` (21스킬: 공용 12 + 직업 3×3, 1~5랭크, 4슬롯 `Q/E/R/T`)
- [x] `potions.gd` / `potion_ko.tres` (소모품 6종, 3단축슬롯 `1~3`, 기존 `potions` 동기화)
- [x] `loot_rules.gd` / `item_catalog.json` / `session_ko.tres` / `equipment.gd` (135도안 `90..134`, 고유효과 12종, 지역 세트 6종 2/4세트, `IMP-F027` `% 5` 제거)
- [x] `slot_store.gd` v5 승격 + `session.gd` 무손실 이관·이벤트형 FoW 저장·소모품 액션 + `world.gd` `IMP-F037` + `DBG-F073`
- [x] `combat_moves.gd` / `player.gd` / `enemy.gd` / `hero_projectile.gd` / `monster_attack.gd` / `main.gd` / `project.godot` / `hud_settings.gd` 전투 통합
- [x] Blender 5.2 `item_090..134.glb`/`.png` 45종 + `build_glyphs.py` 황동 SVG 23종(총 **79종**) + Godot `--import`
- [x] `hud_style.gd` / `hud_shell.gd` / `hud_art.gd` / `hud_growth.gd` / `hud_skill_graph.gd` / `hud_potion.gd` / `hud.gd` / `hud_ko.tres`
- [x] 기존 테스트 갱신 + 신규 `phase4_combat_test.gd` / `phase4_ui_input.gd` 등록 + 공식 빌드/QA/Windows 스모크 + `fog_of_war_test.gd` 벤치마크
- [x] Forward+ Vulkan 시각 캡처 4종 검수 및 문서·위생 확인

### Phase 4 검증 결과 (2026-12-20 KST)
- **연계·선택 정리 종결**: `IMP-F032`(Save Schema v5 단일 승격, 구 v1~v4 원본 바이트 보존, `"legacy"`=`schema < 4` 전용), `IMP-F037`(`world.gd:set_active_waypoints()` 활성 표석 복원 시 `fog.reveal_circle(wp.pos, 24.0)`), `DBG-F073`(`VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화) 완료.
- **시각 검수 중 발견·시정**:
  - `hud.gd:refresh()`: 상태이상/영약 배지 유무 변화(`previous_statuses != next_statuses`) 시 `_layout()`을 재호출해 좌상단 `I/K/M/Esc` 단축 버튼이 배지를 가리던 결함 수정.
  - `hud_art.gd:_skills()`: 비일러스트 스킬 아이콘(`attack`/`dodge`/빈 칸)을 키 캡(`cap_h + 6.0`) 아래 `22px`로 배치해 `Space` 키 캡과 회피 아이콘 간 겹침 해소.
  - `tests/ui_030.gd:59`: 모달이 닫힌 캡처(`v060_phase4_hud_combat`)에서 해제된 `game.hud.body`를 참조하지 않도록 `panel_open()` 가드 추가.
  - `tests/phase4_ui_input.gd`: 상태 배지 노출 시 단축 버튼 비중첩 단언 추가 및 캡처 모드 워치독 `420s` 여유 확보.
- **공식 빌드·QA·패키지 스모크**:
  - `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`**, 등록 QA **43종** + `tests/benchmark_cancel.gd` = **총 44종 PASS**, `STRICT_HIT_COUNT=0`(`SCRIPT ERROR`/`ERROR:`/`WARNING:`/`FAIL` **0건**), **`PACKED_GLYPHS windows 79 loaded, 0 failures`**, Windows 실행·마법사 생성·이어하기 스모크 PASS (`<TEMP>` 삭제, `dist/` 보존).
  - 주요 수치: `phase4_combat_test.gd` **`110/0`**, `tests/phase4_ui_input.gd` 헤드리스 **`47/0` (23 clicks)** / Forward+ Vulkan **`54/0` (23 clicks, `CAPTURE_RC=0`)**, `world_test.gd` **`210,770/0`**, `village_interiors.gd` **`343/0`**, `session_test.gd` **`1,536/0`**, `item_expansion_test.gd` **`1,694/0`**, `equipment_test.gd` **`1,087/0`**, `audit_regression_test.gd` **`103/0`**, `content_030_test.gd` **`459/0`**, `progression_test.gd` **`81/0`**, `potions_test.gd` **`67/0`**, `expansion_session_test.gd` **`115/0`**, `expansion_030_test.gd` **`61/0`**, `minimap_fow.gd` **`63/0`**, `area_map.gd` **`0 failures`**, `ui_030.gd` **`25/0`**, `WORKSHOP_UI` **`73/13/5/43/1,574 (0 failures)`**.
  - `FOG_BENCH`: 빌드 게이트 **`inc_median_ms=0.020 / inc_p95_ms=0.024 / full_median_ms=0.550 / full_p95_ms=0.578`**, 단독 유휴 **`inc_median_ms=0.024 / inc_p95_ms=0.033 / full_median_ms=0.692 / full_p95_ms=0.860`** (`33/0`).
- **Forward+ Vulkan 시각 캡처 4종 검수**:
  - `art/review/v060_phase4_skills_ui.png`: 3탭(`공용 기술`/`직업 기술`/`능력치 배분`), 직업 기술 3노드, `Q/E/R/T` 배치 슬롯 정상(하단 설명문은 `ScrollContainer` 수직 스크롤 정상 범위).
  - `art/review/v060_phase4_items_sets.png`: 4피스 `솔방울 순찰 세트` 3D 착용 외형 및 `ItemSetInfo`(`(2)`/`(4)`) 정상 표시.
  - `art/review/v060_phase4_consumables_ui.png`: `마나 물약`/`공격 영약`/`신속 영약`/`방어 비약`/`귀환 두루마리` 황동 SVG 아이콘 및 상점 구매 정상.
  - `art/review/v060_phase4_hud_combat.png`: 재캡처 후 `[29]`/`[30s]` 상태 배지와 `I/K/M/Esc` 8px 이격, `161 (+29) / 161` 보호막 게이지, 9칸 전투바(`Space` 아이콘 분리, `버티기 9.8`, `2`번 영약 `35.0`) 비중첩 확인.
- **위생**: `STRAY_KO_IN_UI=0` (15개 UI 스크립트), `dist/`·`docs/audit/` 무변경, 저장소 루트 임시 파일 없음, git commit/push/tag 미실행.

### 8.1 Phase 4 감사 #11 시정 계획 및 기준 (2026-12-20 KST)
- **대상**: `docs/audit/audit_report_11.md` (`HOLD`, `Repeated Failure Diagnosis: Continue`; 연계 이월 `IMP-F037`·`DBG-F073` `Resolved`, `IMP-F032` `Partially Resolved`).
- **P0 차단 Major 15건 + Cross-Pass Conflicts 4건 (`XPF-F013`~`F016`)**:
  1. 보안·귀환 경계 (`XPF-F013`): `SEC-F013`, `DBG-F076`
  2. 벤치마크·아이템/세트·기절 면역 (`XPF-F014`): `DBG-F077`, `IMP-F044`, `IMP-F045`, `IMP-F046`
  3. 공용 상태이상 실전투 통합 (`XPF-F016`): `DBG-F078`, `DBG-F079`, `DBG-F080`, `IMP-F047`
  4. 소모품·HUD·모달·9칸 전투바 UX/시각 (`XPF-F015`): `DBG-F074`, `DBG-F075`, `IMP-F048`, `DBG-F081`, `DBG-F082`
- **P1 권장 Minor 11건 (`IMP-F032` 완전 종결 포함)**: `SEC-F014`, `IMP-F052`, `DBG-F083`, `DBG-F084`, `DBG-F085`(영약 필드 전용 확정), `DBG-F086`, `IMP-F049`, `IMP-F050`, `IMP-F051`, `IMP-F053`, `IMP-F054`.
- **검증 게이트**: 공식 `scripts/build.py --target windows --output <TEMP> --test --smoke` (`BUILD_RC=0`, `44/44+` QA PASS, `PACKED_GLYPHS windows 79 loaded, 0 failures`, `<TEMP>` 삭제·`dist/` 보존), `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` (`assets_valid == true`, `exit 0`), 단독 유휴 `fog_of_war_test.gd` (`inc_p95 < 0.5ms`, `full_p95 < 2.0ms`), Forward+ Vulkan 시각 캡처 4종 재촬영 육안 검수.
- **시정 완료 및 최종 검증 (2026-12-20 KST)**:
  - **26/26 전 항목 시정 완료** (`P0 Major 15` + `XPF-F013~F016` + `P1 Minor 11` + `IMP-F032` 완전 종결):
    - `XPF-F013` (`SEC-F013`, `DBG-F076`): `main.gd:_service_context()` 전투 중 `id=""` + `"route"` + `"in_combat"` 반환, `session.gd` Fail-Closed(`in_combat` 기본값 `true`), `return_scroll`의 `fog_bytes`/`rest_ticks`/`_prune_receipts` 단일 `_commit(next)`·`SAVE_FAILED` 원자적 롤백·`director.halted`/`interrupt_action()`/`transitioning` 동기화, 가방 UI 비활성 사유 표시.
    - `XPF-F014` (`DBG-F077`, `IMP-F044`, `IMP-F045`, `IMP-F046`): `runtime_benchmark.gd` `135`도안 갱신, `set_swamp` 방패 `116`→투구 `119` 교체 및 6세트 **2W/2M/2A** 균형·12종 `EFFECT_CAPS` 도달성 정렬, 신발 `113/123/134` `defense` `0.10/0.12/0.13` 조정, `StatusEffects.apply()` `is_elite` 연동 및 활성 `stun` 재갱신 거부(무한 스턴락 차단).
    - `XPF-F016` (`DBG-F078`, `DBG-F079`, `DBG-F080`, `IMP-F047`): `monster_attack.gd` `attack_cadence_mult()` 시계 동기화(지속 풀 제외), `enemy.take_hit(..., bypass_guard)` DoT/반사 가드 우회, `player.gd` DoT 사망/기절 `interrupt_action()`·보호막 전량 흡수 `health_changed.emit()`·`_advance_action_frame()` 가드, 적 치유사 `heal_mult(0.65×)` 연동.
    - `XPF-F015` (`DBG-F074`, `DBG-F075`, `IMP-F048`, `DBG-F081`, `DBG-F082`): `main.gd:_refresh()` `consumables` 실시간 병합, `hud.gd` `_wallet_stamp()` 확장·`_section_change()` 갱신·`close_panel()` `_layout()`, `DELTA_CDR` 부호 통일 및 `hp_potion` 실제 슬롯 키 표기/`AssignItem_hp_potion_0..2`, `hud_art.gd` 반투명 쿨다운 스크림(키캡 하단 분리 `cd∩keycap==false 9/9`)·동적 폰트 피팅, 상태 배지 2행 래핑/`+N` 오버플로 칩·`hero_height()`·축하 배너 모달 숨김·`GuardianPoi` 회피 사각형.
    - `P1 Minor 11` (`SEC-F014`, `IMP-F052`, `DBG-F083~086`, `IMP-F049~051`, `IMP-F053~054` 및 `IMP-F032` 종결): v5 신뢰 경계 6종(`schema is int`, 30노선/2키/`String` 키/직업 엄격 검증) 및 레거시 액션 3종 `is String`, 기준 문서 백필(`spec.md`/`tasks/volume_up_060.md`/`IMPLEMENTATION_SUMMARY.md`/`inn_rules.gd`), `status_effects.gd` `is_finite`/`eff_dt`/0 이하 보호막 거부, `arcane_tempest` 투사체 `chill` 누출 차단, 영약 필드 전용(`ELIXIR_TOWN`)·중독 `hp_potion` `heal_mult` 선반영, `hud_settings.gd` 구 설정 마이그레이션 및 `physical_keycode` `KEY_SPACE` 가드, 16종 신규 무기 이중 승산 제거·`GEAR_PROFILES`·`piercing_arrow`/`glacial_lance`/`ember` 연동, 적 `shield`/`berserk`·누락 스킬 효과음 매핑, 12공용 스킬 평면 4×3 트리·비물약 `"개"` 단위·상점 구매 불가 사유·`StatSet` 2+4 병기, `packaged_glyphs.gd` 12스킬 참조·`control_glyph()` 실존 SVG 매핑·`Assign0..3` 말줄임·192px 황동 SVG(`bow`/`shield`/`staff`/`skill_*`) 선명화 및 `ItemFilter` `OptionButton` `fit_to_longest_item = false`/`clip_text`/`popup.set_item_icon_max_width(..., 24)` 폭 제한.
  - **추가 발견 테스트/레이아웃 보정**:
    - `game/tests/phase4_combat_test.gd`: `_test_consumables_and_security()` `await` 누락 보완, `reveal_circle(Vector2(40, 40), 20.0)` 수정, `DBG-F084` 후 `hero._move = ""` 정리, `IMP-F050` 테스트용 생존 `lance_hero` 분리, `main_node.prepare_shutdown()` 후 `self.paused = false` 복원.
    - `game/scripts/hud.gd`: 192px SVG 확대(`IMP-F054`)에 따라 `ItemFilter` `OptionButton`이 `800×600` 100%/125%에서 폭 `853/878px`로 팽창하던 문제를 `fit_to_longest_item = false` + `popup.set_item_icon_max_width(..., 24)`로 수정(`WORKSHOP_UI 1,574/0`).
  - **공식 빌드·QA·패키지 스모크**: `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` → **`BUILD_RC=0`**, 로그 4,201줄 **`STRICT_HIT_COUNT=0`**(`ERROR:`/`SCRIPT ERROR`/`WARNING:`/`FAIL` 0건), 등록 QA **43종** + `benchmark_cancel.gd` = **44/44 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures`**, Windows 패키지 스모크 PASS (`<TEMP>` 삭제, `dist/` 보존).
  - **핵심 수치**: `PHASE4_COMBAT 196/0`, `PHASE4_UI_INPUT` 헤드리스 **`116/0 (27 clicks)`** / Forward+ Vulkan `--capture` **`123/0 (27 clicks)`**, `WORKSHOP_UI 1,574/0` + `73/13/5/43/0`, `Item expansion 2,005/0`, `Audit regression 134/0`, `Quest book 216/0`, `Session 1,536/0`, `Equipment 1,087/0`, `world 210,770/0`, `terrain queries 94,154/0`, `ECOLOGY_TEST 2,124/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`, `FOG_OF_WAR 33/0`.
  - **벤치마크·FoW**: 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` → **`RC=0`**, **`assets_valid=True`**, `min/max_actors=41`, `frames=106`, `p95_ms=15.901`, `p99_ms=16.172`(헤드리스). `FOG_BENCH`: 빌드 게이트 **`inc_median=0.021ms / inc_p95=0.025ms / full_median=0.551ms / full_p95=0.587ms`**, 단독 유휴 **`inc_median=0.031ms / inc_p95=0.051ms / full_median=0.832ms / full_p95=0.993ms`**.
  - **Forward+ Vulkan 시각 캡처 4종 (`CAPTURE_RC=0`, `123/0`, AMD Radeon 780M Graphics)**: `v060_phase4_skills_ui.png`(헤더 무간섭·선명한 192px 방패 SVG·4×3 스킬 트리 정렬), `v060_phase4_items_sets.png`(탭 무간섭·전사 `잿불 용광로 세트` 4/4·`ItemSetInfo` 2+4 병기), `v060_phase4_consumables_ui.png`(`귀환 두루마리` `보유 1 / 20개`·`"1개를 구입했습니다."` 토스트), `v060_phase4_hud_combat.png`(반투명 쿨다운 스크림 키캡 하단 분리·`129 (+23) / 129`·배지/`I K M Esc` 이격·미니맵 비중첩) 육안 검수 통과.
  - **비차단 참고**: `v060_phase4_skills_ui.png` 하단 설명문은 기존 `ScrollContainer` 수직 스크롤 영역으로 정상. Phase 4 Re-audit #1 준비 완료.

## 9. Phase 5 상세 아키텍처, 감사 #12 선행 정리 및 검증 기준 (2026-12-20 KST)

### Part A — 감사 #12(`audit_report_12.md`) 비차단 선행 정리 (Known Issues 4건 + Observations 2건)
- [x] `IMP-F055`: `item_catalog.json` `id=106` `"artifact": true`, `id=112` `"artifact": false` 교정 + `item_expansion_test.gd` 전수 일치·가격/드롭 가중치 회귀 단언
- [x] `IMP-F056`: `item_catalog.json` `111` `"stun_chance"`, `115` `"poison_chance"`, `131` `"burn_chance"` 교정 + `item_expansion_test.gd:62` `view.effects.has(view.effect_id)` 135도안 전수 단언
- [x] `DBG-F087`: `phase4_combat_test.gd` 실 `scarab`(`setup(0,0,"normal",3)`)·`GUARDS`·`bypass_guard=false` `10→4` 대조군, 적 `berserk` `Mark` `1.25×`, `depart` 이후 필드 `atk_elixir` `SAVE_FAILED` 롤백 이동
- [x] `DBG-F088`: `hud_art.gd:boss_rect(frame)` 신설, `hud.gd:poi_avoid_rects()`/`_position_celebration()` 반영, `guardian_poi.gd` 수평 회피 후 `box` 재계산 (`800×600` `cel∩boss == 0`, `poi∩boss == 0`)
- [x] `IMP-F057`: 갑옷 `99`/`122` 명칭·설명·방어 계수(`1.04`/`0.88`) ↔ `armor_class`(`heavy`/`cloth`) 정합 및 `enemy.gd` 보호막 전량 흡수 시 `cue.emit("impact")` 발행 + `spec.md` 정책 명시
- [x] `DBG-F089`: `session.gd:992` `hero.heal(hero.max_hp, false)`, `main.gd:536`↔`session.gd:827` `use_consumable` 인자 우선순위 통일(`slot`→`item`), 본 문서 `355`행 건수 정정

### Part B — Phase 5 본 구현 범위
- [x] `game/data/encounters.gd` (출현률 5난이도, 전역 쿨다운 `45s`/`60s`, 안전 거리, 정예 특성 6종, 네임드 18종) + `monsters_ko.tres`/`expedition_ko.tres`/`hud_ko.tres` 외부화
- [x] `monster_model.gd` (`mark_elite(tint_hex)`, `mark_named(aura_hex)`, `mark_phase2()`)
- [x] `monster_attack.gd` (`status_kind`/`spin_speed`/`track_hero`/`summon`, 빙결 시계 동기화 유지, 회전 빔 `absf(spin_speed) <= 0.001` 투사체 분리 가드)
- [x] `enemy.gd` (6특성 행동, 공유 `pack_id` 어그로, 네임드 18종 `setup_named()`/`0.50s` 기절+`3.0s` 면역, 일반 보조 패턴, 6보스 2페이즈 `<=50% HP` 전환 보호막·광폭화·시그니처 시퀀스, 신규 예고 4종, `_safe_summon_pos()` 클램프)
- [x] `session.gd` (`named`/`boss_escort` `record_kill()`, `record_wave_clear()` 단일 커밋·영수증 중복 차단)
- [x] `field_director.gd` (혼합 무리, 2~3파 웨이브, 네임드 18종+호위 `3~5`체, 보스 호위 `1~2`체, `benchmark_mode` 41액터 보존, `guardian_info()`/`active_wave_info()`)
- [x] `runtime_benchmark.gd` (`benchmark_mode = true`) + `hud_art.gd`/`hud.gd`/`main.gd`/`guardian_poi.gd`/`area_map.gd`/`minimap.gd` (보스 2페이즈/보호막, 네임드 바/마커, 웨이브 배지, 라이브 보스 출현 시 `celebration` 배너 재배치)
- [x] `game/tests/phase5_encounters_test.gd` + `tests/phase5_combat_ui.gd` 신설 및 `scripts/build.py:QA` 등록 (43 → **45종** + `benchmark_cancel.gd` = **46종**)
- [x] 공식 빌드/QA/스모크 (`BUILD_RC=0`, `46/46 PASS`, `79 SVG`), 단독 `--benchmark` (`exit 0`, `41`액터), 유휴 `FOG_BENCH`, Forward+ Vulkan 시각 캡처 3종 검수, 위생 확인

### Phase 5 검증 결과 (2026-12-20 KST)
- **추가 결함 시정 (검수 및 실행 중 발견)**:
  - `monster_attack.gd:90`: `sweep`/`furnace_p2_meltdown` 등 `spin_speed != 0` 회전 빔이 투사체 `item`을 생성해 `carpet`이 `t>=0.16`에 숨겨지던 결함을 `absf(spin_speed) <= 0.001` 가드로 차단.
  - `enemy.gd:390,816,844`: `sig: String` 명시 및 `_safe_summon_pos()` 추가로 수변/벽 인접 소환 예고 클램프 보강.
  - `field_director.gd:444`: Godot 4.7.2 strict typing `var idx: int` 명시.
  - `hud.gd:206-240`: `refresh()`에서 `info = data` / `art.info = info`를 `_celebrate()` 이전으로 이동하고 `previous_has_boss != next_has_boss` 변화 시 `_position_celebration()`을 즉시 호출해 `1280×720`에서도 레벨 업 배너가 네임드/보스 체력 바를 가리지 않도록(`0px²`) 수정.
  - `tests/phase5_combat_ui.gd`: `1280×720 cel∩named_boss==0` 회귀 단언 추가 및 `v060_phase5_wave_ambush.png` 캡처 전 이전 네임드 시체/배너 정리.
- **공식 빌드·QA·패키지 스모크 (최종 코드 재실행)**:
  - `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`**, **`STRICT_HIT_COUNT=0`**(`SCRIPT ERROR`/`ERROR:`/`FAIL` 0건), 등록 QA **45종** + `benchmark_cancel.gd` = **46/46 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, Windows 패키지 스모크 PASS (`<TEMP>` 삭제, `dist/` 보존).
  - 주요 수치: `PHASE5_ENCOUNTERS 442/0`, `PHASE5_COMBAT_UI` 헤드리스 **`18/0`** / Forward+ Vulkan **`21/0`**, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0 (27 clicks)`, `Item expansion 2,188/0`, `ECOLOGY_TEST 2,124/0`, `MIXED_GROUPS 12/0`, `MONSTER_TEST failures=0`, `world 210,770/0`, `terrain queries 94,154/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`, `Session 1,536/0`, `Progression 81/0`, `POTIONS_TEST 67/0`, `Equipment 1,087/0`, `Quest book 227/0`, `Appraisal 37/0`, `Expansion session 115/0`, `Audit regression 134/0`, `BENCHMARK_CANCEL paused=true actors=41 prior_samples=10`.
- **벤치마크·FoW**:
  - 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1`: **`RC=0`**, **`assets_valid=True`**, `min_actors=41`, `max_actors=41`, `frames=284`, `median_ms=3.363`, `p95_ms=5.07`, `p99_ms=5.935`(헤드리스).
  - `FOG_BENCH`: 최종 빌드 게이트 **`inc_median_ms=0.021 / inc_p95_ms=0.025 / full_median_ms=0.551 / full_p95_ms=0.575`** (`33/0`), 단독 유휴 **`inc_median_ms=0.020 / inc_p95_ms=0.023 / full_median_ms=0.543 / full_p95_ms=0.565`** (`33/0`).
- **Forward+ Vulkan 시각 캡처 3종 검수 (`CAPTURE_RC=0`, `21/0`, AMD Radeon 780M Graphics)**:
  - `art/review/v060_phase5_named_pack.png`: `[네임드 · 광란의] 철송곳 이끼엄니` 보라색 HP 바 상단 완전 노출, 레벨 업 배너 하단 비중첩(`cel∩named_boss==0`), 분홍 오라·왕관 네임드 멧돼지와 호위 무리·하단 토스트 정상.
  - `art/review/v060_phase5_wave_ambush.png`: 이전 시체 없이 우측 상단 `습격 1/3파`, 가시 예고·다종 습격 무리·바닥 전리품 드롭·하단 토스트 정상.
  - `art/review/v060_phase5_boss_phase2.png`: `수레등 고목왕 · 2단계` 보호막 오버레이 게이지, 붉은 2페이즈 오라 링, 도넛 안전 코어+회전 빔 예고, 호위 2체, 미니맵 보스 표시 정상.
- **위생**: `STRAY_KO_IN_UI=0`, `game/scripts/slot_store.gd` Phase 5 무변경(Save Schema v5 유지; `git status`의 `M`은 이전 Phase 4 미커밋 변경분), `dist/`·`docs/audit/` 무변경, 루트 임시 파일 없음, git commit/push/tag 미실행.

### 9.1 Phase 5 감사 #13 시정 계획 및 기준 (2026-12-20 KST)
- **대상**: `docs/audit/audit_report_13.md` (`HOLD`, `Repeated Failure Diagnosis: Continue`; Part A 6건 + `IMP-F049` 7/7 `Resolved`; 신규 15건 [`Major 6`, `Minor 8`, `Info 1(Obs)`] + 활성 `XPF-F017~F019` 3건, `Needs Spec Clarification 0건`).
- **P0 차단 Major 6건 + Cross-Pass Conflicts 3건**:
  1. `XPF-F017`: `SEC-F015`(소환수 무보상·`normal_runs` 비오염, 보스 호위 `boss_key` 결정적 영수증 `"%s-esc-%d"`), `DBG-F090`(소환수 `is_summon`/`is_escort` 분리, 본체 사망 시 소환수 즉시 정리 및 고아 호위 `56m` 회수·`boss_escorts` 정리), `IMP-F059`(`_live_event_count()` `named_boss` 포함, `headroom` 엄격 준수, `trigger_named()` 앵커 `>= 28.0m`).
  2. `XPF-F018`: `IMP-F058`(`build_sequence()` `behavior` 확장 헬퍼 공용화·`snow_charger` 0-Mark 해소, `setup_named()` 무조건 `maxf(..., 3.6)` 제거로 근접 5종 헛스윙 해소), `DBG-F091`(`aegis` 개시 보호막 `affix_timer = 14.0`, 기절 중 `aegis`/`vanguard` 차단).
  3. `XPF-F019`: `DBG-F092`(회전 빔 `shoreline` 1방향 절단 비활성화·`layer 1` 벽 레이캐스트 차단, `track_hero` `_clamp_zone_los` 적용).
- **P1 권장 Minor 8건**: `DBG-F093`, `IMP-F060`, `IMP-F061`, `DBG-F094`, `DBG-F095`, `IMP-F062`, `IMP-F063`, `IMP-F064`.
- **검증 게이트**: `game/tests/phase5_encounters_test.gd`·`tests/phase5_combat_ui.gd` 회귀 단언 보강, `python scripts/build.py --target windows --output <TEMP> --test --smoke` (`BUILD_RC=0`, `STRICT_HIT_COUNT=0`, `46/46+ PASS`, `79 SVG`, `<TEMP>` 삭제·`dist/` 보존), 단독 `--benchmark` (`41`액터, `assets_valid=true`), 유휴 `FOG_BENCH` (`inc_p95 < 0.5ms`, `full_p95 < 2.0ms`), Forward+ Vulkan 재캡처 2종(`v060_phase5_named_pack.png`, `v060_phase5_boss_phase2.png`) 육안 검수.
- **시정 완료 및 최종 검증 (2026-12-20 KST)**:
  - **14/14 전 항목 시정 완료** (`P0 Major 6` + `XPF-F017~F019` + `P1 Minor 8`):
    - `XPF-F017` (`SEC-F015`, `DBG-F090`, `IMP-F059`, `DBG-F093`): `enemy.gd` `is_summon` 분리, `field_director.gd` 소환수 사망 시 `record_kill()` 생략(무보상·`normal_runs` 비오염), 보스 호위 `boss_key` 결정적 영수증(`"%s-esc-%d"`), 본체 사망 시 소속 `pack_id` 소환수 즉시 정리 및 잔존 호위 `is_boss_escort=false` 해제/`boss_escorts` 초기화·`56m` 회수, `_prune_events()` 생존 보스·네임드 `pack_id` 결속, `_live_event_count()` `named_boss` 포함·`is_queued_for_deletion()` 반영, `trigger_named()`/`spawn_boss_escorts()` `headroom` 엄격 준수 및 `NAMED_MIN_ENTRY_DIST = 28.0m` 강제, 웨이브 `headroom<=0` 예고 링 유지/`trigger_wave()` 진입 차단, 네임드 `56m` 회수 `next_named_at = elapsed + NAMED_COOLDOWN * 0.5`, 소환 안전지대 검사, `_drain_kills()` 비-`SAVE_FAILED` 단건 `pop_front(); continue`, `session.gd:399,477` `_slot == null or _slot.unreadable` 가드.
    - `XPF-F018` (`IMP-F058`, `DBG-F091`, `IMP-F060`, `IMP-F061`, `DBG-F094`): `enemy.gd` `_expand_behavior()` 공용화(`snow_charger` `"double_charge"` 해소 + `begin()` 폴백)·`setup_named()` `reach = float(row[5])`, `aegis` 개시 보호막 `affix_timer = 14.0`·기절 중 `aegis`/`vanguard` 차단, `monster_model.gd:mark_elite(tint_hex = "")` 및 `vanguard` `AffixAura` 복구, `player.gd:1045` `enemy.get("is_named") == true` (`null` 안전) `boss_damage` +30%, 네임드 `hook`/경직 면역, `_safe_summon_pos()` `is_safe` 차단, 보호막 비우회 흡수/피격 시 `pack_alert_timer`+`alert_pack(6.0)` 및 생존 적 보호막 흡수 `mark_combat()`(`spec.md:10` 차단 유지).
    - `XPF-F019` (`DBG-F092`): `monster_attack.gd` `absf(spin_speed) > 0.001` 시 1방향 `shoreline` 절단 비활성화·적중 직전 `_has_wall_between()` `layer 1` 레이캐스트 차단·`track_hero` `_clamp_zone_los()` 적용.
    - `P1 UI/문서` (`DBG-F095`, `IMP-F062`, `IMP-F063`, `IMP-F064`): `hud_art.gd` `_location_height()` 분리 및 `_boss_box()` `margin + maxf(hero_height(), _location_height()) + 8.0`, `_fit_title_px()`/`boss_title_fit_px()` 동적 폰트 피팅(`18종 × 9조합 0절단`), 보스 바 `6px` + 상단 `2.5px` 청록 보호막 띠 분리, `minimap.gd` `_guardian_is_named` 보라색 `#e2a8ff` 마커 분기, `BUILD_GUIDE.md:62` `45종/총 46종`·`spec.md:5,9`·`IMPLEMENTATION_SUMMARY.md:49` 동기화.
  - **추가 발견 보정**: `player.gd:1045` `bool(enemy.get("is_named"))`가 모크 노드 `null`에서 `arsenal_test.gd` 오류를 내던 것을 `enemy.get("is_named") == true`로 수정(`ARSENAL_RC=0`), `field_director.gd:_prune_events()`에 생존 보스 소환수 `bound_to_boss` 결속 보강.
  - **공식 빌드·QA·스모크 (최종 코드)**: `BUILD_RC=0`, `STRICT_HIT_COUNT=0`, 등록 QA **45종** + `benchmark_cancel.gd` = **46/46 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `<TEMP>` 삭제·`dist/` 보존.
  - **핵심 수치**: `PHASE5_ENCOUNTERS 619/0`, `PHASE5_COMBAT_UI` 헤드리스 **`27/0`** / Forward+ Vulkan **`30/0`**, `Arsenal 0 failures`, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0 (27 clicks)`, `Item expansion 2,188/0`, `ECOLOGY_TEST 2,124/0`, `MIXED_GROUPS 12/0`, `MONSTER_TEST failures=0`, `world 210,770/0`, `terrain queries 94,154/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`, `Session 1,536/0`, `Quest book 216/0`, `Audit regression 134/0`, `BENCHMARK_CANCEL paused=true actors=41`.
  - **벤치마크·FoW (최종 코드)**: 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` → **`RC=0`**, **`assets_valid=True`**, `min_actors=41`, `max_actors=41`, `frames=146`, `median_ms=7.055`, `p95_ms=12.629`, `p99_ms=13.994`. `FOG_BENCH`: 빌드 게이트 **`inc_median=0.022 / inc_p95=0.028 / full_median=0.569 / full_p95=0.608`** (`33/0`), 단독 유휴 **`inc_median=0.021 / inc_p95=0.025 / full_median=0.552 / full_p95=0.670`** (`33/0`).
  - **Forward+ Vulkan 시각 재캡처 2종 (`CAPTURE_RC=0`, `30/0`)**: `art/review/v060_phase5_named_pack.png`(우측 미니맵 네임드 보라색 `#e2a8ff` 마커·비중첩 체력 바), `art/review/v060_phase5_boss_phase2.png`(보스 바 `2.5px` 청록 보호막 띠 분리·저체력 적색 HP 동시 가시) 육안 검수 통과. Phase 5 Re-audit #1 준비 완료.

## 10. Phase 6 성능 최적화 · 패키징 강화 · 최종 릴리스 기준 (2026-12-20 KST)

### 기준선 실측 (Phase 6 착수 전, AMD Radeon 780M Graphics · Vulkan Forward+ 1.3.262)
- **이전 릴리스 (`v0.5.0`, `docs/audit/audit_4_remediation.md`)**: 공식 1080p 지옥 3 · 화산 41액터 · 30s 예열 + 120s 수집 `frames=10,659`, `median=11.952ms`, **`p95=18.410ms` (`HOLD`)**, `p99=27.882ms`.
- **Phase 6 착수 에디터 디버그 실측 (1920×1080, Forward+, VSync OFF, 5s 예열 + 15s 수집)**: `frames=1,388`, `median=11.153ms`, **`p95=16.837ms`**, `p99=19.798ms` (진단 `LIVE_DIAG`: `draws_med=955`, `prims_med=356,236`, `objs_med=1,283`, `near_mm=397 (sh=237)`, `near_mi=113 (sh=90)`, `41_ACTORS_PER_TICK_MS total=1.937ms` 중 `move_and_slide=1.535ms`).
- **초기 월드 빌드 · 지도 콜드 베이크 (헤드리스)**: `R-1` `897.1ms` (`chart=311.3ms`), `R0..R5` `4,644.6~5,336.0ms` (`R5`: `terrain=2,003.7ms`, `fields=872.9ms`, `world_rest≈1,187ms`, `chart=828.4~970.0ms`, `MM=3,963~5,104`, `MI=1,553~1,602`), 실내 8곳 차트 합계 `1,358.5ms`.

### Part A — 감사 #14(`audit_report_14.md`) 비차단 Known Issue 선행 정리
- [x] **`DBG-F096`**: `game/scripts/field_director.gd` `_spawn()` `if slot < 0:` 및 `_on_summon_requested()`에 빈 `pack_id` 고유 초기화(`"%s-boss-%d" % [field_id, spawn_counter + 1]`) 추가 + `game/tests/phase5_encounters_test.gd` 단독 보스(`spawn_boss_escorts()` 미호출) + 2페이즈 소환수 3체 처치 직후 `_live_event_count() == 0` 회귀 단언 (**`622 checks, 0 failures`**).

### Part B — 장기 이월 4건 및 비차단 관찰 처리 완료
- [x] **`DBG-F054` (에셋 · 씬 · 월드 빌드 최적화)**:
  - `art/blender/village_assets.py` `add_wagon_wheel(..., detail='high')` / `art/blender/field_props_v060.py` `detail='field'`로 바퀴형 필드 프롭 6종 재생성: 총 **`42,100 → 22,884 tris` (-45.6%)** (`wrecked_wagon` `4,608`, `broken_cart` `2,016`, `forest_log_wagon` `4,288`, `desert_caravan_wreck` `3,540`, `grave_hearse_wreck` `4,176`, `volcano_minecart` `4,256`), `BIOME_COLLIDERS` AABB 정합 유지.
  - `fields.gd`: `_place_glb_mesh()` `visibility_range_end=68.0` (`margin=8.0`), `_groves()` `banks` 8m 공간 해시, MultiMesh 셀 `32m→64m`, 지표 소품(`5,6,7,11..15`) 그림자 OFF, `grove_samples`/충돌체 불변.
  - `scenery_mesh.gd`: 필드 `Painter` 셀 `9m→32m`(강 수면 `area=-1` `Paint_0_0_0` 유지).
  - `terrain.gd`: `stamp()` `PackedByteArray` 직접 기록, `field_surface()` 사전 계산 높이 차분 법선·인덱스 사전 할당 및 `WalkableRidge` 거리 컬링(`76.0m`, `margin=8.0`).
  - `world.gd`: `clustered_sites` 5m 공간 해시 O(N) 최적화.
  - **전후 실측**: `R0..R5 world.build()` **`4,644.6~5,336.0ms → 1,376.4~1,825.7ms` (2.7~3.4× 단축)**, `MultiMeshInstance3D` **`3,963~5,104 → 1,342~1,722` (-66.1%)**, `MeshInstance3D` **`1,553~1,602 → 709~742` (-53.7%)**, `StaticBody3D` **`324~351 → 164~191` (-47.5%)**. *(참고: `stamp()` `round(amount * 255.0)` 전환으로 도로 경계 `1/255` 픽셀에서 `R0` 인스턴스 `+4`/`R1` 스폰 후보 `+9` 미세 변동, `world_test.gd` **`210,869 checks, 0 failures`** 전수 통과.)*
- [x] **`DBG-F064` (사전 구움 `AreaMap` 차트 15종)**: `area_map.gd`에 `bake_chart_image()` 분리, `use_prebaked`, `prebaked_path_for()`, `_matches_prebaked_bounds()` 추가, `art/maps/bake_charts.gd`로 `game/assets/maps/` 15종 PNG(`compress/mode=0` 무손실 임포트) 생성 및 CPU 베이크 폴백·`FORMAT_L8` 방어 유지. **전후 실측**: 마을 `311.3→3.14ms` (99×), 필드 `828.4~970.0→19.21~28.10ms` (~40×), 실내 8곳 합계 `1,358.5→12.80ms` (106×).
- [x] **`DBG-F036` (41액터 런타임 프레임 최적화, `p95 ≤ 16.7ms` 달성)**:
  - `world.gd`: `SHADOW_ORTHOGONAL` 단일 캐스케이드(야외 `40m` / 실내 `28m`), `_inv_transform`/`_inv_basis`/`waypoint_points()` 캐시, `movement_speed_at()` 무할당 질의(`field_layout.gd:speed_at()`), `hero` 셰이더 유니폼 이동 시 갱신.
  - Early-Z 분리: 비오클루딩 전용 `village_prop_solid.gdshader` · `painted_solid.gdshader` (`discard` 제거).
  - `monster_model.gd`: `Phase2Aura`/`NamedAura` 참조 캐시.
  - `enemy.gd`: `max_slides = 3`, `movement_speed_at()`, 정지·착지 시 `bound_motion()`/`move_and_slide()` 스킵.
  - `monster_attack.gd`: `triangle()` 직접 `append()` (임시 배열 할당 제거).
  - `main.gd` / `minimap.gd`: `health_changed`에서 미니맵 강제 재그리기 분리, `minimap.gd` `_draw_sig` 변경 시에만 `queue_redraw()`.
- [x] **`SEC-F007` (패키징 배제 강화 · `.pck` 확장 스모크)**: `game/export_presets.cfg` Windows/Linux `exclude_filter="tests/*,.mcp/*,*.blend,*.blend1"`, `tests/packaged_glyphs.gd`·`scripts/build.py:smoke()`에서 `.mcp/`·`tests/`·`*.blend*` 미혼입, 사전 구움 지도 15종 크기·로드, 핵심 GLB 4종(`hero.glb`, `field_waypoint.glb`, `village_inn.glb`, `item_134.glb`) 존재 확인.
- **비차단 Observations 처리**: `IMP-F065`(`boss > named_boss` HUD 우선순위 및 `route.trace` 합산 관찰 유지 — 현 설계 보존), `IMP-F043`(실배치 NPC 12/12 `village.gd:58-60` 런타임 `LOOP_LINEAR` 유지 — 리임포트 미수행).

### Phase 6 최종 검증 결과 (2026-12-20 KST)
- **공식 `v0.6.0` 빌드 · 46/46 QA · 확장 `.pck` 스모크 (`game/project.godot` `config/version="0.6.0"`)**:
  - `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`**, **`wall=390.5s`** (이전 `821.9s` 대비 2.1× 단축), 로그 `4,282`줄, **`STRICT_HITS=0`**, 등록 QA **45종** + `benchmark_cancel.gd` = **46/46 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, 마법사 생성·이어하기 스모크 PASS (`<TEMP>` 삭제 `CLEANED_EXISTS=False`, `dist/` 보존).
  - ZIP: `GarbageHero-v0.6.0-windows-x86_64.zip` (`254,416,224` B, SHA-256 `97e72fec583473bd738693fa6846296b1a99df2f09c336cdb26144b70d851008`), EXE SHA-256 `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`, PCK SHA-256 `df137c4783f4ee3355da6ef900b3f733b8530652c9a502d6dfcfacc1e9bf6976`.
  - 주요 수치: `PHASE5_ENCOUNTERS 622/0`, `PHASE5_COMBAT_UI 27/0`, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0 (27 clicks)`, `world 210,869/0`, `terrain queries 94,154/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`, `Area map 0 failures`, `Item expansion 2,188/0`, `ECOLOGY_TEST 2,124/0`, `MIXED_GROUPS 12/0`, `Session 1,536/0`, `Audit regression 134/0`, `WORKSHOP_UI 73/13/5/43/1,574 (0 failures)`, `BENCHMARK_CANCEL paused=true actors=41`.
- **공식 Windows 릴리스 120초 GPU 벤치마크 (`tasks/evidence/performance060-release.json`, `DBG-F036` 해소)**:
  - 조건: `GarbageHero.exe` (`debug_build=false`, `editor_binary=false`), `AMD Radeon 780M Graphics`, `1920×1080`, `forward_plus`, VSync OFF, 지옥 3 · 화산 41액터(`min/max_actors=41`), `warmup_s=30.0`, `sample_s=120.0`, `assets_valid=true`.
  - 결과: **`frames=12,542`** (v0.5.0 대비 +17.7%), **`median_ms=9.518`** (-20.4%), **`p95_ms=14.608`** (`≤ 16.7ms` 통과, v0.5.0 `18.410ms` 대비 -3.802ms / -20.7%), **`p99_ms=16.650`** (`p99`도 `≤ 16.7ms` 통과, v0.5.0 `27.882ms` 대비 -40.3%). `action_signals`: `hit=930, swing1=167, swing2=36, hook=10, spin=6, slam=6, hurt=203`.
- **단독 헤드리스 벤치마크 · 유휴 `FOG_BENCH`**:
  - `--benchmark --benchmark-warmup=1 --benchmark-seconds=1`: `RC=0`, `assets_valid=true`, `min/max_actors=41`, `frames=137`, `median_ms=4.713` (`version=0.6.0`).
  - 유휴 `fog_of_war_test.gd`: `RC=0`, `33/0`, **`inc_median_ms=0.025 / inc_p95_ms=0.038 (< 0.5ms)`**, **`full_median_ms=0.630 / full_p95_ms=0.776 (< 2.0ms)`** (빌드 중 `inc_p95=0.038 / full_p95=0.738`).
- **Forward+ Vulkan 시각 회귀 검수**: `v060_phase6_field_opt.png`(최적화 통나무 마차 바퀴·`SHADOW_ORTHOGONAL` 선명 그림자·지표 소품 조화), `map_town.png`, `map_forest.png`, `v060_phase5_boss_phase2.png` 육안 검수 통과.
- **위생**: `game/scripts/slot_store.gd` 390줄(`SHA-256: CD889E66F4CE20AF9A2A3D629E850D16D4BF9684B242D26EAC2B55AF4B901A6F`) 무변경, UI 17개 스크립트 `STRAY_KO_IN_UI=0`, `game/` `.blend*` `0`건, `dist/`·`docs/audit/audit_report_1..14.md` 무변경, 루트 임시 파일 없음, git commit/push/tag 미실행.

### Section 10.1 — 감사 #15 프리-릴리스 폴리시 (v0.6.0 공개 태그 직전 정비)

- **기준 문서**: `docs/audit/audit_report_15.md` (`PASS`, 비차단 Minor Known Issues 5건 + Info Observations 2건).
- **범위 및 완료 기준**:
  - `IMP-F067`: `CHANGELOG.md:15` 상대 링크를 `v0.6.0` 절대 태그 URL로 전환하고 `BUILD_GUIDE.md:25` Windows 체크섬 예시 파일명을 `GarbageHero-v0.6.0-windows-x86_64.zip`으로 갱신.
  - `IMP-F066`: `README.md:7,50,68` 여관 버프 정식 명칭(`튼튼한 식사`/`맑은 집중`/`가벼운 발걸음`), 21스킬 1~5랭크·`Q/E/R/T` 4슬롯, 단축키(`Q/E/R/T`·`1/2/3`·`N`) 및 마차 정거장 방향(오른쪽) 동기화.
  - `DBG-F098`: `game/scripts/world/fields.gd:1060` `grove.visibility_range_end`를 `76.0 → 100.0`(`margin = 8.0` 유지)으로 상향하고 `R4` Forward+ Vulkan 팝인 `diff_px == 0` 및 공식 120초 GPU 벤치마크 `p95_ms <= 16.7` 확인.
  - `DBG-F097`: `game/scripts/minimap.gd`에 `wp_active_mask`/`cache_open_mask` 비트마스크 및 `text_scale`·`S.binding("minimap")`을 `_draw_sig`에 포함하고, `tests/minimap_fow.gd`에 정지 상태 상자 개봉·표석 활성 직후 `_draw_sig` 변경/재그리기 단언 추가.
  - `SEC-F016`: `game/export_presets.cfg:8,24` 배제 패턴 `*.blend*` 확장, `scripts/build.py:smoke()`에 Python `GDPC` 바이너리 엔트리 전수 파싱(`GDPC_AUDIT`, 금지 패턴 0건) 및 `hud_shell_source` 매니페스트 전달 추가, `tests/packaged_glyphs.gd` 비공백 원본 정규식 매치 단언 및 `.godot/imported` 스캔 추가.
  - `SEC-F017`: 본 문서 내 개발자 로컬 엔진 절대경로 6건을 `<GODOT_PATH>`로 치환(로컬 절대경로 0건).
  - `DBG-F099`: `tests/area_map.gd`에 `town`/`field_0`/`interior_inn` 3종 `CompressedTexture2D` 반환 및 `bake_chart_image()` 픽셀 동치성 단언 추가.
- **불변식**: Save Schema v5(`game/scripts/slot_store.gd` 390줄) 무변경, 309 GLB · 135 PNG · 79 SVG · 15 사전 구움 지도, `STRAY_KO_IN_UI=0`, `dist/` 및 `docs/audit/audit_report_1..15.md` 보존, 커밋/푸시/태그는 사용자 승인 후 수행.
- **검증 게이트**: `tests/minimap_fow.gd`, `tests/area_map.gd`, `game/tests/world_test.gd`, Forward+ Vulkan `R4` 팝인 검사, `CHANGELOG.md` `## [0.6.0]` 추출 링크 검사, `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke`, 공식 Windows 릴리스 120초 GPU 벤치마크(`p95_ms <= 16.7`), 단독 유휴 `fog_of_war_test.gd`.
- **검증 결과 (2026-12-20 KST)**:
  - **문서·위생**: `CHANGELOG.md:15` `## [0.6.0]` 상대 링크 `0건`(절대 태그 URL 확인), `BUILD_GUIDE.md:25` `v0.6.0` 예시 갱신, `README.md:7,50,68` 동기화, 본 문서 로컬 엔진 절대경로 `0건`.
  - **단위·시각 검증**: `MINIMAP_FOW checks=67 failures=0`(`DBG-F097` 정지 상자 개봉·표석 활성 `_draw_sig` 변경 및 재그리기 통과), `area_map.gd 0 failure(s)`(`DBG-F099` `town`/`field_0`/`interior_inn` `CompressedTexture2D` 반환 및 픽셀 바이트 동치), `world_test.gd 210869 checks, 0 failures`, Forward+ Vulkan `1920×1080` `R4` 팝인 검사(`76_in_vs_120`: `(74,10)=17,963px`, `(75,13)=9,870px`, `(65,2)=13,949px` → **`100_in_vs_120=0px`**, `10_vs_120=108k~344k px` 양성 대조군 통과).
  - **공식 빌드·46/46 QA·확장 `.pck` 스모크**: `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` → **`BUILD_RC=0`**, `WALL_S=336.98s`, 로그 `4,289`줄, `ERROR`/`SCRIPT ERROR`/`WARNING` **0건**, **46/46 QA PASS**, **`GDPC_AUDIT windows fmt=4 entries=1985 forbidden=0`**, **`PACKED_SHELL windows shell_len=10327 rx_hits=3 checked=28`**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, Windows 마법사 생성·이어하기 스모크 PASS (`<TEMP>` 삭제 `CLEANED_EXISTS=False`, `dist/` 보존).
  - **산출물 SHA-256 (임시 검증본)**: ZIP `a1e66e4b8452141a35a126ebc0e8e3699b1b57beba48658d0cbcd4131f52f717` (`254,417,134` B), EXE `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`, PCK `0a3d52572160db9ed81aac95f5aa86f84d4a7b29f80a95ceac4451057987cc6d`.
  - **공식 Windows 릴리스 120초 GPU 벤치마크 (`tasks/evidence/performance060-release.json`)**: `AMD Radeon 780M Graphics`, `1920×1080`, `forward_plus`, VSync OFF, `debug_build=false`, `editor_binary=false`, 지옥 3 · 화산 41액터(`min/max_actors=41`), `warmup_s=30`, `sample_s=120`, `assets_valid=true`, **`frames=12,933`**, **`median_ms=8.984`**, **`p95_ms=15.452` (`≤ 16.7ms` 통과)**, `p99_ms=19.095`, `action_signals`: `hit=930, hook=10, hurt=203, slam=6, spin=6, swing1=167, swing2=36` (`BENCH_RC=0`).
  - **단독 유휴 `FOG_BENCH`**: `FOG_OF_WAR checks=33 failures=0`, **`inc_median_ms=0.026 / inc_p95_ms=0.032 (< 0.5ms)`**, **`full_median_ms=0.683 / full_p95_ms=0.787 (< 2.0ms)`** (빌드 중 `inc_p95=0.048 / full_p95=1.262`).
