# 전 지역 일반 몬스터 55종 GLB 일괄 승격 계획 (78/78종 완결)

**작성일:** 2026-12-05  
**대상:** 공용 모듈 `art/blender/normal_common.py` + 지역별 빌더 6종(`art/blender/normal_r0_forest.py` ~ `art/blender/normal_r5_volcano.py`) → `game/assets/models/normal/*.glb` (55종), `game/scripts/monster_model.gd`  
**상위 기준:** `designs.md` 4절, `tasks/hero_modeling_benchmark.md`, `tasks/boss_monster_upgrade.md`

## 1. 목적 및 범위

이미 GLB 승격을 마친 23종(숲 일반 5종 + 전 중간보스 12종 + 전 필드보스 6종)을 제외하고 절차적 도형으로 남아 있던 **나머지 전 55종 일반 몬스터**를 동일 애니메이션 셀 셰이딩 표준(닫힌 스무스 쿼드 조형 + 5재질 `Fabric`/`Hair`/`Leather`/`Metal`/`Glass` + 512² Cycles AO/Albedo/ORM 베이크 + 7액션 클립 `Idle`/`Run`/`Windup`/`Attack`/`Recover`/`Hit`/`Death`)으로 승격해 **게임 내 몬스터 78/78종(100%) GLB화**를 완료한다.

- **0지역 솔방울 숲 (잔여 5종, `normal_r0_forest.py`):** `cone_urchin`, `branch_mantis`, `nectar_sprite`, `logsnail`, `lantern_owl`
- **1지역 사막 (10종, `normal_r1_desert.py`):** `jerboa`, `scorpion`, `lizard`, `dungbeetle`, `wraith`, `cactus`, `dune_vulture`, `oasis_sage`, `sandshield`, `hourglass`
- **2지역 묘지 (10종, `normal_r2_graveyard.py`):** `candle`, `crow`, `graveguard`, `lamplighter`, `armor`, `bonehound`, `gravearcher`, `coffin`, `bellwisp`, `shroudweaver`
- **3지역 늪 (10종, `normal_r3_swamp.py`):** `spearman`, `toad`, `leech`, `moth`, `sluicecrab`, `mudling`, `reedarcher`, `mossheron`, `bogclam`, `dragonfly`
- **4지역 설산 (10종, `normal_r4_snow.py`):** `fox`, `icebat`, `mitten`, `bellgoat`, `frostlamp`, `snowhare`, `crystalurchin`, `snowmender`, `pineshield`, `owlfrost`
- **5지역 화산 (10종, `normal_r5_volcano.py`):** `salamander`, `bellowsbat`, `turtle`, `spark`, `forgecrab`, `slaggolem`, `slaglobster`, `ashpriest`, `cinderscorpion`, `obsidianspire`

## 2. 스케일·접지·품질 기준

- 일반 지상 몬스터: 높이 `0.75~1.35m` 기준(실제 필드 충돌 반경 `0.34~0.67m`에 맞춰 체급 차등), 발바닥 `z=0.0` 접지, Blender `-Y` 정면(=Godot `-Z`).
- 비행·부유 몬스터(`nectar_sprite`, `lantern_owl`, `dune_vulture`, `wraith`, `candle`, `crow`, `bellwisp`, `moth`, `dragonfly`, `icebat`, `frostlamp`, `owlfrost`, `bellowsbat`, `spark`): `z=0.45~0.85m` 공중 부유 호버링(`pine_wasp.glb` 기준 동일).
- 링·날개·방패 등 모든 박판/환형 파츠는 수밀 `beveled_plate`와 명시적 축(`hoop`/`hoop_x`/`hoop_z`)을 사용해 역노멀·`cull_front` 외곽선 흑화 결함을 원천 차단한다.

## 3. 검증 기준

- 신규 55종 GLB 전원 구조 검증 통과(7액션 클립 누락 0건, Albedo+ORM 2장 내장, 리깅 본·삼각형 수 정상)
- Godot `--headless --import` 오류 0건 + 지역별 전/후 비교 시트 6장(`art/review/normals_r0..r5_{before,after}.png`) 55종 전수 시각 검수
- `verify_glb.py`, `enemy_test.gd`, `combat_expansion_test.gd`, `ecology_test.gd`, `session_test.gd` 전항목 오류 0건

## 4. 완료 결과 (2026-12-05)

### 생성·연동 자산
- **공용 모듈:** `art/blender/normal_common.py` (6개 지역 팔레트, 수밀 날개/집게/활/4족 헬퍼, 5종 아키타입별 7액션 모션 프리셋 `quad`/`biped`/`flyer`/`spirit`/`crawler`)
- **지역별 빌더 6종 (`game/assets/models/normal/*.glb` 55종 + `art/blender/normal/*.blend` 55종 출력):**
  - `art/blender/normal_r0_forest.py` (5종): `cone_urchin`, `branch_mantis`, `nectar_sprite`, `logsnail`, `lantern_owl`
  - `art/blender/normal_r1_desert.py` (10종): `jerboa`, `scorpion`, `lizard`, `dungbeetle`, `wraith`, `cactus`, `dune_vulture`, `oasis_sage`, `sandshield`, `hourglass`
  - `art/blender/normal_r2_graveyard.py` (10종): `candle`, `crow`, `graveguard`, `lamplighter`, `armor`, `bonehound`, `gravearcher`, `coffin`, `bellwisp`, `shroudweaver`
  - `art/blender/normal_r3_swamp.py` (10종): `spearman`, `toad`, `leech`, `moth`, `sluicecrab`, `mudling`, `reedarcher`, `mossheron`, `bogclam`, `dragonfly`
  - `art/blender/normal_r4_snow.py` (10종): `fox`, `icebat`, `mitten`, `bellgoat`, `frostlamp`, `snowhare`, `crystalurchin`, `snowmender`, `pineshield`, `owlfrost`
  - `art/blender/normal_r5_volcano.py` (10종): `salamander`, `bellowsbat`, `turtle`, `spark`, `forgecrab`, `slaggolem`, `slaglobster`, `ashpriest`, `cinderscorpion`, `obsidianspire`
- **런타임 연결:** `game/scripts/monster_model.gd`의 `FOREST_MODELS`에 전 55종 추가 → **게임 내 전 몬스터 78/78종(100%) 리깅 GLB 전환 완료**

### 시각 검수 및 결함 수정
- 지역별 After 시트 6장(`art/review/normals_r0..r5_after.png`) 55종 전수 검수에서 3건의 미세 보정 대상을 식별해 수정했다:
  - `turtle`: 등껍질 허리 수평 링(`hoop_z`) 반경 확장(`0.50 → 0.535`)으로 하부 껍질과의 겹침 줄무늬 제거
  - `obsidianspire`: 5개 외곽 첨탑 위상 회전으로 정면 금빛 바이저·눈 앞 시야 확보
  - `bogclam` / `dragonfly`: 상단 조개껍질 7개 늑골을 표면 밖으로 돌출시키고 잠자리 이중 날개 폭 보강
- 4종 재빌드·Godot 재임포트·재렌더링 후 R3·R5 시트에서 결함 0건 최종 확인

### 검증 실행 결과
- **55종 GLB 구조 검증:** 총 31.5MB, `tris=[1,216, 5,540]`, 전원 Albedo+ORM 2장 및 7액션 클립(`Idle`/`Run`/`Windup`/`Attack`/`Recover`/`Hit`/`Death`) 누락 0건
- **핵심 8종 GLB 회귀 검증 (`art/blender/verify_glb.py`):** 통과(rc=0)
- **Godot 임포트:** `godot --headless --path game --import` 통과(rc=0)
- **Godot 헤드리스 테스트 (보정 후 최종 실행 전항목 통과):**
  - `enemy_test.gd`: `species=78 attacks=100`, `MONSTER_TEST failures=0`
  - `combat_expansion_test.gd`: `75 checks, 0 failure(s)`
  - `ecology_test.gd`: `ECOLOGY_TEST checks=1402 failures=0`
  - `session_test.gd`: `1176 checks, 0 failures.`
- **시각 비교 증거:** `art/review/normals_r0..r5_before.png` ↔ `art/review/normals_r0..r5_after.png`

