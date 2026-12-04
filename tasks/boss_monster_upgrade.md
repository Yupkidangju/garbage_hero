# 2~6지역 필드보스 5종 및 중간보스 11종 GLB 승격 계획

**작성일:** 2026-12-05  
**대상:** 신규 Blender 빌더 3종(`art/blender/region_bosses.py`, `art/blender/region_minis_a.py`, `art/blender/region_minis_b.py`) → `game/assets/models/bosses/*.glb`, `game/scripts/monster_model.gd`  
**상위 기준:** `designs.md` 4절, `tasks/hero_modeling_benchmark.md`

## 1. 목적 및 범위

1지역(솔방울 숲) 7종 외에 절차적 도형(`monster_model.gd`)으로 렌더링되던 **나머지 전 필드보스 5종과 중간보스 11종(총 16종)**을 주인공·숲 보스 기준 표준(연속 스무스 쿼드 조형 + 2본 관절 블렌딩 스키닝 + 5재질 `Fabric`/`Hair`/`Leather`/`Metal`/`Glass` + Cycles AO/Albedo/ORM 베이크 + 7개 전용 액션 클립 `Idle`/`Run`/`Windup`/`Attack`/`Recover`/`Hit`/`Death`)으로 일괄 승격한다.

- **필드보스 5종 (`region_bosses.py`, 2048² AO+ORM):**
  1. `camel` (사막 수정낙타왕)
  2. `coachman` (묘지 유령마차 마부)
  3. `gatekeeper` (늪 수문지기 골렘)
  4. `seamstress` (설산 얼음실 재봉사)
  5. `furnace` (화산 풀무 용광로 거신)
- **1차 중간보스 5종 (`region_minis_a.py`, 1024² AO+ORM):**
  6. `worm` (사막 모래지렁이), 7. `bellman` (묘지 종지기), 8. `catfish` (늪 대왕메기), 9. `ram` (설산 빙하산양), 10. `smith` (화산 불꽃대장장이)
- **2차 중간보스 6종 (`region_minis_b.py`, 1024² AO+ORM):**
  11. `badger_captain` (숲 오소리대장), 12. `sand_tortoise` (사막 신기루거북), 13. `bone_conductor` (묘지 해골지휘자), 14. `mire_hydra` (늪 삼두히드라), 15. `frost_mammoth` (설산 서리매머드), 16. `basalt_drake` (화산 현무암비룡)

## 2. 검증 기준

- 전 16종 Blender 빌드·GLB 내보내기 오류 0건, 지면 접지(`y=0`), 7개 클립 정상 재생
- Godot 재임포트 + `enemy_test.gd`, `combat_expansion_test.gd`, `ecology_test.gd`, `session_test.gd` 전항목 통과
- 16종 전/후 비교 시트(`art/review/bosses_before_showcase.png` → `art/review/bosses_after_showcase.png`) 시각 검수

## 3. 완료 결과 (2026-12-05)

### 생성·연동 자산
- **Blender 빌더 3종:**
  - `art/blender/region_bosses.py`: 필드보스 5종(`camel`, `coachman`, `gatekeeper`, `seamstress`, `furnace`) — 2048² AO/Albedo/ORM 베이크, 7액션 클립, 수평 링 헬퍼 `hoop_z` 포함
  - `art/blender/region_minis_a.py`: 1차 중간보스 5종(`worm`, `bellman`, `catfish`, `ram`, `smith`) — 1024² AO/Albedo/ORM 베이크, 7액션 클립
  - `art/blender/region_minis_b.py`: 2차 중간보스 6종(`badger_captain`, `sand_tortoise`, `bone_conductor`, `mire_hydra`, `frost_mammoth`, `basalt_drake`) — 1024² AO/Albedo/ORM 베이크, 7액션 클립
- **출력 GLB 16종 (`game/assets/models/bosses/*.glb`, 3,604~8,212 tris · 4~11 joints · 3~5재질 · Albedo+ORM 2장 · 7클립 누락 0건):**
  - 필드보스(5): `camel` (5,100 tris), `coachman` (7,724 tris), `gatekeeper` (3,604 tris), `seamstress` (6,456 tris), `furnace` (8,212 tris)
  - 1차 중간보스(5): `worm` (7,312 tris), `bellman` (7,048 tris), `catfish` (5,552 tris), `ram` (8,108 tris), `smith` (5,496 tris)
  - 2차 중간보스(6): `badger_captain` (6,260 tris), `sand_tortoise` (4,136 tris), `bone_conductor` (5,620 tris), `mire_hydra` (4,756 tris), `frost_mammoth` (5,320 tris), `basalt_drake` (4,824 tris)
- **런타임 연결:** `game/scripts/monster_model.gd`의 `FOREST_MODELS`에 전 16종 경로 추가(기존 숲 7종 포함 총 23종 몬스터 GLB + `character_ink.gd` 셀/외곽선 자동 적용)

### 시각 검수 및 결함 수정
- 1차 렌더링(`art/review/bosses_after_showcase.png`) 16면 전수 검수에서 `sand_tortoise` 등껍질 테두리·`bone_conductor` 갈비뼈 및 모자 띠·`bellman` 칼라/모자 띠가 Y축 수직 링(`hoop`)으로 배치된 오류와 `mire_hydra` 3두 간격 협소 문제를 식별했다.
- `region_bosses.py`에 Z축 수평 링 `hoop_z(..., aspect_y=...)`를 추가하고 해당 4종(`bellman`, `sand_tortoise`, `bone_conductor`, `mire_hydra`)을 재빌드·재임포트·재렌더링하여 전 16종의 실루엣·접지·노멀·셀 셰이딩을 최종 확인했다.

### 검증 실행 결과
- **GLB 구조 검증:** 신규 16종 전원 7개 필수 클립(`Idle`/`Run`/`Windup`/`Attack`/`Recover`/`Hit`/`Death`)·2장 텍스처(Albedo/ORM)·리깅 본 정상, 기존 핵심 8종 `art/blender/verify_glb.py` 통과(rc=0)
- **Godot 임포트:** `godot --headless --path game --import` 통과(rc=0)
- **Godot 헤드리스 테스트:**
  - `enemy_test.gd`: `species=78 attacks=100`, `MONSTER_TEST failures=0`
  - `combat_expansion_test.gd`: `75 checks, 0 failure(s)`
  - `ecology_test.gd`: `ECOLOGY_TEST checks=1402 failures=0`
  - `session_test.gd`: `1176 checks, 0 failures.`
- **시각 비교 증거:** `art/review/bosses_before_showcase.png` ↔ `art/review/bosses_after_showcase.png`
- **미포함 후속 범위:** 2~6지역 일반 필드 몬스터(55종)는 기존 절차적 `monster_model.gd` 유지(필요 시 4순위 확장 가능)
