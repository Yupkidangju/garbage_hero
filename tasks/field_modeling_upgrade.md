# 6개 필드 공용 프롭·핵심 랜드마크 GLB 업그레이드 계획

**작성일:** 2026-12-05  
**대상:** `art/blender/field_assets.py` → `game/assets/models/field/*.glb`, `game/scripts/world/fields.gd`, `game/scripts/world/village_ink.gd`, `game/scripts/world/village.gd` (배경 침엽수 공용 승격)  
**상위 기준:** `designs.md` 4절, `tasks/hero_modeling_benchmark.md`, `tasks/village_modeling_upgrade.md`

## 1. 목적 및 범위

수레마을 광장에 이어 6개 전투 필드(0: 솔방울 숲, 1: 사막, 2: 묘지, 3: 늪, 4: 설산, 5: 화산)의 핵심 랜드마크와 `MultiMeshInstance3D` 대량 식생·자연물을 Blender 하이브리드 조형 + Cycles AO/ORM 베이크 + `village_prop.gdshader` 셀 셰이딩으로 승격한다.

1. **핵심 건축·랜드마크 GLB (10종):**
   - `field_return_shrine.glb` (전 6개 지역 귀환 표석 + 발광 수정 첨탑)
   - `field_mill.glb` (숲 물레방앗간 + 대형 베벨 수차)
   - `field_belfry.glb` (묘지 목조 종루 + 청동 종)
   - `field_ruin_sand.glb`, `field_ruin_snow.glb` (사막·묘지·설산·외곽 폐허 석조 아치)
   - `field_water_gate.glb` (늪 석조 수문 + 수레바퀴 개폐기)
   - `field_furnace.glb` (화산 용광로 + 발광 화구 창살)
   - `field_beacon_flag.glb` (길표식·아레나 곡면 깃발)
   - `field_cache_base.glb`, `field_cache_lid.glb` (열림 회전 유지하는 2파츠 보물 캐시)
   - `field_fallen_log.glb` (이끼 덮인 쓰러진 고목)
2. **6개 지역 공용 식생·자연물 프로토타입 GLB (11종 — `MultiMeshInstance3D` GPU 인스턴싱):**
   - `field_conifer.glb`, `field_conifer_snow.glb` (일반·설산 침엽수, 수레마을 배경에도 공용 적용)
   - `field_broadleaf_forest.glb`, `field_broadleaf_autumn.glb`, `field_broadleaf_swamp.glb` (숲·가을·늪 활엽수)
   - `field_cactus.glb` (사막 선인장), `field_headstone.glb` (묘지 묘비), `field_basalt.glb` (화산 육각 주상절리), `field_fungus.glb` (거대 버섯 무리)
   - `field_crystal_teal.glb`, `field_crystal_ice.glb`, `field_crystal_ember.glb` (발광 수정군 3색)
   - `field_rock.glb` (조각 바위 군집)
3. **기존 계약 100% 보존:**
   - 모든 충돌체(`g.solid`, `bridge`, `grotto`, `cache`, `return_shrine`, `_groves` `StaticBody3D`), 수면(`Water_*_river`), `cache_lids` 뚜껑 회전, `world_test.gd` 54,365 checks 및 `world_traversal_test.gd` 유지.

---

## 2. 완료 결과 및 검증 근거 (2026-12-05)

### 생성·변경 파일
- **신규 Blender 빌더 & 23종 GLB (`game/assets/models/field/*.glb`, 원본 `art/blender/field/*.blend`):**
  - [art/blender/field_assets.py](file:///d:/godot/garbagehero/art/blender/field_assets.py):
    - 랜드마크·캐시 11종: `field_return_shrine`, `field_mill`, `field_belfry`, `field_ruin_sand`, `field_ruin_snow`, `field_water_gate`, `field_furnace`, `field_beacon_flag`, `field_cache_base`, `field_cache_lid`, `field_fallen_log`
    - 6개 지역 `MultiMeshInstance3D` 식생·자연물 12종: `field_conifer`, `field_conifer_snow`, `field_broadleaf_{forest,autumn,swamp}`, `field_cactus`, `field_crystal_{teal,ice,ember}`, `field_headstone`, `field_basalt`, `field_fungus`, `field_rock`
- **런타임 연동:**
  - [game/scripts/world/village_ink.gd](file:///d:/godot/garbagehero/game/scripts/world/village_ink.gd): `MultiMeshInstance3D`에서 GLB 서페이스별 `village_prop.gdshader` 및 바이옴 틴트·영웅 가림 디더링을 그대로 유지하는 `get_instanced_mesh()` 추가
  - [game/scripts/world/fields.gd](file:///d:/godot/garbagehero/game/scripts/world/fields.gd), [game/scripts/world/village.gd](file:///d:/godot/garbagehero/game/scripts/world/village.gd): 모든 충돌체·수면·보물함 뚜껑 회전(`cache_lids`) 계약을 유지한 채 6개 지역 랜드마크·식생·마을 배경 침엽수 일괄 교체

### 자동 검증 및 시각 검수 결과
- `world_test.gd`: **54,365 checks, 0 failures**
- `world_traversal_test.gd`: **48 checks, 0 failures**
- `terrain_query_test.gd`: **31,392 checks, 0 failures**
- `session_test.gd`: **1,176 checks, 0 failures**
- 전/후 6개 지역 비교 시트: [art/review/fields_before_showcase.png](file:///d:/godot/garbagehero/art/review/fields_before_showcase.png) → [art/review/fields_after_showcase.png](file:///d:/godot/garbagehero/art/review/fields_after_showcase.png)
