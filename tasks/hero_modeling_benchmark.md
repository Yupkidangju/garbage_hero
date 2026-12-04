# 주인공 3D 모델링 기준 퀄리티 업그레이드 계획

**작성일:** 2026-12-04  
**대상:** `hero.blend` / `game/assets/models/hero.glb`, 공용 모델링 파이프라인(`art/blender/model_tools.py`), 공용 캐릭터 셰이더(`game/assets/models/character_paint.gdshader`, `character_outline.gdshader`, `game/scripts/character_ink.gd`)  
**상위 기준:** `designs.md` 4절, `art/blender/README.md`

## 1. 목적과 범위

- **목표:** 주인공(수리공)의 3D 모델·재질·셰이더·리깅·애니메이션을 애니메이션풍 셀 셰이딩 스타일(4.8~5.0등신, 깔끔한 실루엣과 재질 대비)로 전면 고도화하여, 향후 나머지 몬스터 7종 및 무기·장비 모델의 **표준 기준 퀄리티(Benchmark)**를 확립한다.
- **작업 방식:** **하이브리드 파이프라인** — 고도화된 Python 조형/해부학 스크립트 + Blender 모디파이어(Subdivision/Bevel/Weighted Normal/Smooth) + 정규화 UV 언랩 및 2048² Cycles AO·Curvature·핸드페인팅 알베도·재질 마스크 텍스처 베이크.
- **1차 범위 (현재 작업 단위):**
  1. 공용 모델링/베이크 도구(`art/blender/model_tools.py`) 확장 (기존 7종 몬스터 스크립트 하위 호환 유지)
  2. 주인공 본체(`RepairerMesh`) + 기본 간판검(`WeaponBase`, `Grade1`~`Grade6`) 전면 리빌드 (`art/blender/hero.py`, `art/blender/hero.blend`, `game/assets/models/hero.glb`)
  3. Godot 셀 셰이더·외곽선 셰이더·재질 매퍼 업그레이드 (`character_paint.gdshader`, `character_outline.gdshader`, `character_ink.gd`)
  4. 주인공 스키닝·보조본(`Neck`, `Toe`, `Scarf` 체인, `ApronTip`, `Hair` 보조본, `Fingers`) 및 핵심 애니메이션(하체 스탠스·어깨 연동·2차 모션) 보강
  5. Blender 근접/8방향 렌더 + Godot 인게임·작업실 프리뷰 캡처 및 계약 검증 후 기준 문서화
- **후속 범위 (사용자 승인 후 순차 진행):** `hero_arsenal.py` 무기 5종 고도화, 몬스터 7종(`acorn_mouse`, `pine_wasp`, `moss_boar`, `husk_shield`, `drum_shroom`, `trap_antler`, `wheelback`) 동일 기준 적용.

## 2. 핵심 설계 결정

| 축 | 기존 한계 | 기준 업그레이드 설계 |
| :--- | :--- | :--- |
| **비례·토폴로지** | 168개 분리 원시 도형, ~4.2등신, 플랫/스무스 혼재, 허벅지 뚜껑 노출 | ~4.85등신(전체 높이 ~1.76m 유지), 연속 쿼드 바디·관절 루프, 해부학적 곡선, 5지 장갑 손, 입체 의상·부츠·고글, 목표 **35,000–55,000 tris** |
| **얼굴·머리카락** | 타원 두상 + 2.8cm 뜬 7겹 평면 눈 + 플랫 마름모 리본 머리 | 턱선·코·안와·입술·귀 조형 헤드 + 얼굴 곡면 밀착 눈 + 고해상도 2K 눈/얼굴 페인팅 + 스무스 멀티레이어 스플라인 헤어 + 얼굴 노멀 보정 |
| **UV·텍스처** | 겹친 박스 투영 UV + 2048² 더미 코사인 노이즈 1장 | 비겹침 정규화 UV(얼굴/눈 고밀도) + 2048² 베이크 Albedo(그라데이션·눈·디테일·AO) + 2048² Mask(R=AO, G=Roughness, B=Metallic) |
| **재질·셰이더** | 전체 단일 무광 재질(`specular_disabled`) | 재질별 구분(피부·머리카락·천·가죽·황동/강철·유리), 그림자 색조 이동(Warm/Cool Hue Shift), 프레넬 림 라이트, 금속/유리 스페큘러, 헤어 엔젤링, 버텍스 알파 기반 외곽선 두께 제어(눈/입 외곽선 억제) |
| **리깅·스키닝** | 97.9% 1-bone 강체, `Collar` 미사용, `Neck`/`Toe` 부재 | 전 관절 2~4본 부드러운 가중치 블렌딩, `Collar` 연동, `Neck`/`Toe.L/R`/`ScarfMid`/`ScarfTip`/`ApronTip`/`Hair*`/`Fingers.L/R` 추가 |
| **애니메이션** | 하체 고정 공격, 2차 모션 부재 | 기존 18개 클립 이름 및 60Hz 길이 유지 + 하체 스탠스 전환, `Collar` 상체 연동, 스카프·앞치마·머리 시차 흔들림 |

## 3. 유지해야 할 런타임 계약

- 지면 원점 `y = 0`, Godot 전방 `-Z`, 1 unit = 1m
- 필수 메시: `WeaponBase`, `Grade1`~`Grade6`, `LoadoutStaff`, `LoadoutBow`, `LoadoutMace`, `LoadoutSpear`, `LoadoutShield`
- 필수 본: 기존 27개 본 이름 및 `WeaponGrip`, `BowNock`, `SwordBase`, `SwordTip` 소켓 정합 (`hero_equipment.gd` 7부위 오프셋 확인)
- 검증 스크립트:
  - `python art/blender/verify_glb.py` 통과 (`skins == 1`, `max_influences <= 4`, `max_error < 0.0001`, 18개 클립 정확한 프레임 길이, `2048×2048` PNG 텍스처)
  - `verify_hero_pose.py` 통과 (손잡이 이탈 `< 2cm`, 달리기 발 미끄러짐 `<= 5cm`)
  - Godot 헤드리스 테스트(`arsenal_test.gd`, `player_test.gd`, `equipment_test.gd`) 통과

## 4. 구현 및 검증 순서

1. `art/blender/model_tools.py` 공용 하이브리드 빌더·스무딩·UV 언랩·2K 텍스처 합성/Cycles AO 베이크·자동 관절 스키닝 유틸리티 구현
2. `art/blender/hero.py` 주인공 바디·얼굴·헤어·의상·고글·간판검·리깅·애니메이션 전면 업그레이드 및 Blender 생성
3. `game/assets/models/character_paint.gdshader`, `character_outline.gdshader`, `game/scripts/character_ink.gd` 업그레이드
4. `verify_glb.py`, `verify_hero_pose.py` 실행 및 Blender 근접/8방향/액션 렌더(`hero_review.png`, `hero_poses.webp`) 확인
5. Godot 재임포트 + `hero_capture.gd` / `arsenal_actions.gd` / 작업실 프리뷰 근접 캡처 + 헤드리스 테스트 검증
6. 시각 결함 발견 시 반복 수정(Lookdev 루프) 후, `designs.md` / `art/blender/README.md`에 기준 퀄리티 규격 문서화 및 사용자 검토 요청

---

## 5. 1차 기준 퀄리티 달성 결과 및 검증 근거 (2026-12-04)

### 변경·생성 파일
- [art/blender/model_tools.py](file:///d:/godot/garbagehero/art/blender/model_tools.py): 공용 하이브리드 스무스 빌더(`sweep_tube`, `hair_lock`, `cloth_sheet`, `beveled_plate`), `apply_face_normal_smoothing`, `smart_unwrap_with_reserved_face`, `bake_ao_and_albedo_atlas`, `clear_paint_rgb_keep_alpha`, `stylized_material` 추가 (기존 몬스터 7종 하위 호환 유지)
- [art/blender/anime_face.py](file:///d:/godot/garbagehero/art/blender/anime_face.py): 던만추(키모토 시게키) 소년만화 비례 기반 3D 두상 + 순수 NumPy SDF 2K 페이스 페인터 + 공용 NPC 프리셋 4종(`shonen_hero`, `smith_companion`, `cheerful_merchant`, `elder_chief`)
- [art/blender/hero.py](file:///d:/godot/garbagehero/art/blender/hero.py), `art/blender/hero.blend`, `game/assets/models/hero.glb`: 4.85등신 소년 주인공 본체·스파이키 헤어·베벨 황동 고글·곡면 앞치마/스카프·5지 장갑·조형 부츠·베벨 간판검·39본 스키닝·하체 스탠스/2차 모션 애니메이션 18종
- [game/assets/models/character_paint.gdshader](file:///d:/godot/garbagehero/game/assets/models/character_paint.gdshader), [game/assets/models/character_outline.gdshader](file:///d:/godot/garbagehero/game/assets/models/character_outline.gdshader), [game/scripts/character_ink.gd](file:///d:/godot/garbagehero/game/scripts/character_ink.gd): 7재질 분류 셀 셰이더(웜/쿨 그림자 색조 이동, 헤어 엔젤링, 금속/유리 스페큘러, 프레넬 림라이트, 피부 환경광 보정) 및 `COLOR.a` 외곽선 두께 마스크

### 정량·자동 검증 결과 (모두 통과 — 참고 설정화 정렬 최종판)
- `verify_glb.py`: `hero: 34,508 tris / 39 joints / 3 weights / max sum error 0.0000001 / y [0.000, 1.688] / 18 clips / 2048px` (기존 몬스터 7종 모두 정상 통과)
- `verify_hero_pose.py`: 손잡이 이탈 `0.000000 m`, 달리기 발 접촉 미끄러짐 `1.10–2.18 cm` (허용 `<= 5.0 cm`), 최소 지면 침투 `0.0 mm`
- Godot 헤드리스 테스트:
  - `player_test.gd`: `0 failure(s), 579 rendered frames`
  - `arsenal_test.gd`: `0 failure(s)`
  - `equipment_test.gd`: `736 checks, 0 failures`

### 시각 검수 산출물 (승인 검토 대상)
- 5뷰 일본 피규어 두상 턴테이블(정면·3/4·측면 + 무채색 그레이 클레이 3/4·측면): [art/review/hero_head_figure_audit.png](file:///d:/godot/garbagehero/art/review/hero_head_figure_audit.png)
- Blender Cycles 근접: [art/blender/hero_review.png](file:///d:/godot/garbagehero/art/blender/hero_review.png)
- Blender 8방향 + 공격 4박자: [art/blender/hero_poses.webp](file:///d:/godot/garbagehero/art/blender/hero_poses.webp)
- Godot 작업실 근접 턴어라운드(정면/얼굴/사선/뒷면): [art/review/hero_godot_closeup.png](file:///d:/godot/garbagehero/art/review/hero_godot_closeup.png)
- Godot 필드 8방향·전투·무기 시트: [art/review/hero_directions.png](file:///d:/godot/garbagehero/art/review/hero_directions.png), [art/review/hero_combat.png](file:///d:/godot/garbagehero/art/review/hero_combat.png), [art/review/arsenal_actions.webp](file:///d:/godot/garbagehero/art/review/arsenal_actions.webp)

### 승인 후 일괄 적용 완료 기록 (2026-12-04, 2차 작업 단위)
1. **무기 5종 + 방패 (`art/blender/hero_arsenal.py`):** 완료 — `LoadoutMace`, `LoadoutSpear`, `LoadoutStaff`, `LoadoutBow`, `LoadoutShield` 전부 `sweep_tube`/`beveled_plate`/`cloth_sheet`/`hair_lock` 곡면·베벨 조형 및 다중 재질(`Metal`/`Leather`/`Fabric`/`Glass`) 적용 (`hero.glb`: `40,756 tris / 39 joints / 3 weights / 18 clips / 2048px`).
2. **숲 보스 2종 (`art/blender/forest_bosses.py`):** 완료 — `trap_antler`(`19,376 tris / 17 joints / 2 weights / 2048px`), `wheelback`(`34,032 tris / 14 joints / 2 weights / 2048px`) 공용 5재질·연속 2본 관절 블렌딩·베벨 수레바퀴/덫뿔·2K Cycles AO+ORM 베이크 적용.
3. **숲 일반 몬스터 5종 (`art/blender/forest_scouts.py`, `art/blender/forest_band.py`):** 완료 — `acorn_mouse`(`17,200 tris`), `pine_wasp`(`10,408 tris`), `moss_boar`(`15,456 tris`), `husk_shield`(`10,340 tris`), `drum_shroom`(`17,096 tris`) 전부 공용 `finalize_stylized_mesh()` 1K Cycles AO+ORM 베이크, 다중 재질(`Fabric`/`Hair`/`Leather`/`Metal`/`Glass`), 2본 관절 블렌딩, 연속 곡면 갑각/날개/중공 금테 북 적용.
4. **시각 검수 중 발견·수정된 결함 3건:**
   - `drum_shroom`: 금테 상단 캡이 북면(`z=0.338`)과 겹쳐 AO 검정 음영이 생기던 문제 → 중공 베벨 링으로 교체해 크림 북면·황금 문양 복원.
   - `pine_wasp`: 우측 날개 엣지 뷰에서 외곽선 셰이더가 얇은 날개면을 관통하던 문제 → 미러 그리드 와인딩 정합 및 날개 두께(`11mm`)·`outline=0.20` 조정.
   - `wheelback`: 골반 대비 허벅지 상단 캡이 각져 보이던 문제 → 둥근 고관절 소켓 및 상단 테이퍼 적용.
5. **시각 검수 산출물 (일괄 적용 후):**
   - Godot 전 7종 몬스터 셰이더 시트: [art/review/forest_monsters_godot_audit.png](file:///d:/godot/garbagehero/art/review/forest_monsters_godot_audit.png)
   - Godot 무기 5종·방패 액션 시트: [art/review/arsenal_actions.webp](file:///d:/godot/garbagehero/art/review/arsenal_actions.webp)
   - Blender 보스 근접 렌더: [art/blender/trap_antler_review.png](file:///d:/godot/garbagehero/art/blender/trap_antler_review.png), [art/blender/wheelback_review.png](file:///d:/godot/garbagehero/art/blender/wheelback_review.png)
   - Blender 몬스터 7종 8방향+공격 시트: `art/blender/{acorn_mouse,pine_wasp,moss_boar,husk_shield,drum_shroom,trap_antler,wheelback}_poses.webp`
6. **후속 여지(현재 범위 외):** 마을 NPC는 현재 별도 GLB가 아닌 `village.gd` 절차적 배치 상태이며, 향후 NPC GLB 추가 시 `anime_face.py`의 `smith_companion` / `cheerful_merchant` / `elder_chief` 프리셋을 그대로 활용할 수 있다.
