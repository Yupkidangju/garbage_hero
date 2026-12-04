# 수레마을 광장 3D 모델링 및 환경 셰이더 풀 업그레이드 계획

**작성일:** 2026-12-05  
**대상:** 수레마을 광장(`game/scripts/world/village.gd`, `scenery_mesh.gd`, `world.gd`, `painted.gdshader`), 신규 Blender 생성 스크립트(`art/blender/village_npcs.py`, `art/blender/village_assets.py`), 런타임 GLB(`game/assets/models/village/*.glb`)  
**상위 기준:** `designs.md` 4절, `tasks/hero_modeling_benchmark.md`

## 1. 목적 및 범위

주인공·숲 몬스터 7종 기준 퀄리티(애니메이션풍 셀 셰이딩 + Cycles AO/ORM 베이크 + 다중 재질 + 스무스 매니폴드 조형)와 수레마을 광장 배경·NPC 간 시각적 괴리를 해소한다.

1. **마을 NPC 4종 GLB화 (`art/blender/village_npcs.py`):**
   - `npc_elder.glb` (촌장, `elder_chief` 프리셋 + 지팡이·수염·모자)
   - `npc_shop.glb` (상설 상인, `cheerful_merchant` 프리셋 + 밀짚모자·앞치마)
   - `npc_traveler.glb` (이동상인, 보라 망토·깃털 베레모·가방)
   - `npc_coach.glb` (마부, `smith_companion` 프리셋 + 마부 모자·가죽 벨트)
   - 전 4종 `anime_face.py` 4존 두상(92% 셀 노멀) + 1024² AO/Albedo/ORM 베이크 + 7재질 + `Idle` 호흡 클립 + `character_ink.gd` 적용.
2. **마을 핵심 건축·오브젝트 GLB화 (`art/blender/village_assets.py`):**
   - 집 4변형(`village_house_red.glb`, `village_house_teal.glb`, `village_house_blue.glb`, `village_house_wheel.glb`)
   - 마차(`village_carriage.glb`) + 짐승(`village_donkey.glb`, `Idle` 클립 포함)
   - 상점 노점 2종(`village_stall_shop.glb`, `village_stall_traveler.glb`)
   - 저장박스(`village_chest.glb`), 활엽수(`village_tree_broadleaf.glb`), 가로등(`village_lantern_post.glb`), 오크통(`village_barrel.glb`), 상자(`village_crate.glb`), 벤치(`village_bench.glb`)
   - 전부 비겹침 UV + Cycles AO/Albedo/ORM 베이크(건물·마차 1024², 소품 512²~1024²) + 5재질(`Fabric`/`Hair`/`Leather`/`Metal`/`Glass`) + 전용 환경 셀 셰이더(`village_prop.gdshader`, 영웅 가림 디더링 지원).
3. **공용 환경 셰이더 보강 (`game/scripts/world/painted.gdshader`):**
   - 기존 무광 `specular_disabled`에서 2단 웜/쿨 셀 명암과 부드러운 림라이트를 추가하되 기존 `occluding` 가림 디더링과 6개 필드 호환성을 100% 유지.
4. **충돌·서비스 계약 100% 보존:**
   - `village.gd`의 모든 `g.solid(...)` 충돌체, `g.shadow(...)` 접지 그림자, `world.gd`의 `TOWN_POINTS` 좌표 및 `traveler_visible` 토글을 그대로 유지.

## 2. 검증 기준

- Blender 생성 스크립트(`village_npcs.py`, `village_assets.py`) 오류 없이 완료 및 전 GLB 정상 임포트
- Godot 헤드리스 테스트 통과: `world_test.gd`, `world_traversal_test.gd`, `quest_book_test.gd`, `session_test.gd`, `player_test.gd`
- 시각 검수: `village_before_*.png` 대비 `village_after_*.png`(광장 전경·NPC 근접·마차/집 근접)에서 노멀 반전·부유·관통 없음 및 주인공-마을 톤 통일 확인

---

## 3. 완료 결과 및 검증 근거 (2026-12-05)

### 생성·변경 파일
- **신규 Blender 빌더 & 19종 GLB (`game/assets/models/village/*.glb`, 원본 `art/blender/village/*.blend`):**
  - [art/blender/village_npcs.py](file:///d:/godot/garbagehero/art/blender/village_npcs.py): `npc_elder`, `npc_shop`, `npc_traveler`, `npc_coach` (4존 `anime_face.py` 두상 + 92% 셀 노멀 + 1K Cycles AO/Albedo/ORM + 6재질 + `Idle` 호흡 클립)
  - [art/blender/village_assets.py](file:///d:/godot/garbagehero/art/blender/village_assets.py): 집 5변형(`village_house_{red,teal,teal_plain,blue,wheel}`), 대형 마차(`village_carriage`), 짐승(`village_donkey`, `Idle` 클립 포함), 상점 노점 2종(`village_stall_{shop,traveler}`), 보물 저장박스(`village_chest`), 활엽수(`village_tree_broadleaf`), 가로등(`village_lantern_post`), 오크통(`village_barrel`), 나무 상자(`village_crate`), 벤치(`village_bench`)
- **환경 셰이더·연동:**
  - [game/scripts/world/village_prop.gdshader](file:///d:/godot/garbagehero/game/scripts/world/village_prop.gdshader), [game/scripts/world/village_ink.gd](file:///d:/godot/garbagehero/game/scripts/world/village_ink.gd): 5재질 셀 셰이더 + ORM AO + 영웅 가림 디더링(`occluding`)
  - [game/scripts/world/painted.gdshader](file:///d:/godot/garbagehero/game/scripts/world/painted.gdshader), [game/scripts/character_ink.gd](file:///d:/godot/garbagehero/game/scripts/character_ink.gd): 2단 셀 명암 보강 및 ORM 텍스처 보유 시 `metallic=1.0` 스칼라에 의한 금속 오분류 버그 수정
  - [game/scripts/world/village.gd](file:///d:/godot/garbagehero/game/scripts/world/village.gd), [game/scripts/world/scenery_mesh.gd](file:///d:/godot/garbagehero/game/scripts/world/scenery_mesh.gd), [game/scripts/world.gd](file:///d:/godot/garbagehero/game/scripts/world.gd): 기존 모든 `g.solid(...)` 충돌체·`TOWN_POINTS`·`traveler_visible` 유지한 채 GLB 인스턴싱 및 가림 셰이더 연결

### 시각 검수 중 발견·수정된 결함
1. **ORM 텍스처 재질 오분류:** glTF ORM 슬롯(`metallicFactor=1.0`)으로 인해 지붕·천막·마차 덮개(`Fabric`)가 금속(`kind=3`)으로 분류되어 태양광에서 하얗게 날아가던 현상 → `village_ink.gd` 및 `character_ink.gd`에서 이름 우선 분류 + `not has_orm_tex` 가드로 해결.
2. **활엽수 수관 실루엣:** 외곽 뾰족 잎 돌출 → 부드러운 다층 유기적 엽군(clustered cloud)으로 교체.
3. **상점 천막 줄무늬 방향 & 지붕 좌측 기와 틈새:** 천막 양면 줄무늬 통일 및 엇갈림 기와 행 경계 보정으로 완전 해소.

### 검증 결과
- `world_test.gd`: `54,475 checks, 0 failures`
- `world_traversal_test.gd`: `48 checks, 0 failures`
- `quest_book_test.gd`: `140 checks, 0 failures`
- `session_test.gd`: `1,176 checks, 0 failures`
- `player_test.gd`: `0 failure(s), 579 rendered frames`
- 전/후 비교 시각 검수: `art/review/village_{before,after}_{plaza,closeup,carriage}.png`
