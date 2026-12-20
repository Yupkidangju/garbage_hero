# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 1 보강(Re-audit #2) 및 Phase 2 정밀 감사

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **Phase 1 보강(Part A Re-audit #2) + Phase 2 정밀 감사** (7차 보고서, 직전 `docs/audit/audit_report_6.md` Known Issues 재감사 및 Phase 2 신규 감사) · 2026-12-19 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (`v0.6.0` Phase 1 보강 + Phase 2 구현본: 수정 **46개** · 미추적 **236개** = 총 **282건**) |
| **기준 문서** | `docs/audit/audit_report_6.md`, `tasks/volume_up_060.md`, `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 및 Forward+ Vulkan 시각 캡처 5종 직접 육안 검수) |
| **최종 판정 (Final Decision)** | **`HOLD`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 · `Repeated Failure Diagnosis`: **`Continue`** — Part A Known Issues 3건 전원 `Resolved`로 종결되었으나, Phase 2 신규 차단 **`Major` 4건**(`DBG-F057`~`060`) 및 활성 Cross-Pass Conflicts **2건**(`XPF-F009`~`010`) 시정·재감사 후 Phase 3 진입 필요) |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`1200.635s`** (병렬 감사 동시 부하 환경), 공식 QA **41/41 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지(`GarbageHero-v0.5.0-windows-x86_64.zip`) 기동·마법사 생성·이어하기 PASS, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` |
| **Part A Re-audit #2 종결** | 직전 `audit_report_6.md` Known Issues **3/3 `Resolved`**: `DBG-F055` (`Resolved`), `DBG-F053` (`Resolved`, 9/9 공백 완결), `DBG-F056` (`Resolved`, 제품 수정 30/30 실물 충돌체 확인 · 신규 테스트 False-Green은 `DBG-F063`으로 분리) |
| **Phase 2 신규 발견 집계** | Individual Findings **15건** (`Critical` **0** / `Major` **4** / `Minor` **9** / `Info` **2**; `Needs Fix` **13** / `Deferred to Later Phase` **2** / `Needs Spec Clarification` **0** / `Accepted Risk` **0**) + Cross-Pass Conflicts **2건** (별도 집계, 모두 활성 `HOLD`) |

### Part A Re-audit #2 요약표 (`docs/audit/audit_report_6.md` Known Issues 종결)

| Original Finding ID (Re-audit #2) | 직전 상태 (`audit_report_6`) | Re-audit #2 상태 | 수정 파일 · 줄번호 | 종결 요약 및 분리 추적 |
| --- | :---: | :---: | --- | --- |
| **`DBG-F055` (Re-audit #2)** | `Needs Fix` (`Minor`) | **`Resolved`** | `game/scripts/world/fields.gd:47,995,1027`, `game/scripts/world.gd:207`, `game/tests/world_test.gd:300-379` | `grove_samples` 메타(지역당 7,084~7,153건, 분산 `511.7~511.9×447.8~448.0m`) 전환 및 결함 주입 자기검사(`bad_water=1, bad_sp=1`) 독립 실측 통과 |
| **`DBG-F053` (Re-audit #2)** | `Partially Resolved` (`Minor`) | **`Resolved`** | 상기 동일 | 5차 회귀 공백 9개 중 유일 잔여 사유(`DBG-F055`)가 완전 해소되어 **9/9 전수 종결** |
| **`DBG-F056` (Re-audit #2)** | `Needs Fix` (`Minor`) | **`Resolved`** *(테스트 결함 `DBG-F063` 분리)* | `game/scripts/world/fields.gd:809` *(구 808)*, `game/tests/world_test.gd:380-396` | 제품 수정(`biome_prop(2, ..., true)`) 전 6지역 **30/30 실물 충돌체·보행/도로/스폰 무회귀** 확인; 단, 신규 회귀 단언(`world_test.gd:380-396`) 30/30 False-Green은 Phase 2 신규 Minor **`DBG-F063`**으로 분리 |

### Phase 2 Pass별 · 심각도별 신규 발견 집계

| Audit Pass | Critical | Major | Minor | Info | 합계 | 주요 Status 분포 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Compliance | 0 | 0 | **4** | **1** | **5** | `Needs Fix` 4, `Deferred to Later Phase` 1 (`IMP-F037`) | `IMP-F033` ~ `IMP-F037` |
| Pass 2: Debug / Engineering Quality | 0 | **4** | **3** | **1** | **8** | `Needs Fix` 7, `Deferred to Later Phase` 1 (`DBG-F064`) | `DBG-F057` ~ `DBG-F064` |
| Pass 3: Security | 0 | 0 | **2** | 0 | **2** | `Needs Fix` 2 | `SEC-F009` ~ `SEC-F010` |
| **Phase 2 Individual Findings 합계** | **0** | **4** | **9** | **2** | **15** | **`Needs Fix` 13 / `Deferred to Later Phase` 2** | `IMP-F033`~`037`, `DBG-F057`~`064`, `SEC-F009`~`010` |
| Cross-Pass Conflicts (별도 집계) | — | — | — | — | **2** | **활성 `HOLD` 2건** (시정 후 재감사 필수) | `XPF-F009`, `XPF-F010` |

### Phase 2 Status별 신규 발견 집계 (Individual Findings 15건 기준)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Needs Fix` | **13** | **Major 4**, **Minor 9** | **Major**: `DBG-F057`, `DBG-F058`, `DBG-F059`, `DBG-F060` / **Minor**: `IMP-F033`, `IMP-F034`, `IMP-F035`, `IMP-F036`, `DBG-F061`, `DBG-F062`, `DBG-F063`, `SEC-F009`, `SEC-F010` |
| `Deferred to Later Phase` | **2** | **Info 2** | `IMP-F037` *(Phase 4)*, `DBG-F064` *(Phase 3/6)* |
| `Needs Documentation Recovery` | **0** | — | 없음 *(문서 동기화 모순·누락은 `IMP-F035`, `IMP-F036` `Needs Fix`로 처리)* |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 (신규 승인 0건) |
| `Rejected as False Positive` | **0** | — | 없음 (오탐 0건) |
| `Verified` *(신규 Finding)* | **0** | — | 없음 *(검증된 정상 불변식은 Section 1.4 · Section 5.1에 기록)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(게이트 판정 `HOLD`는 Major 4건 + 활성 Cross-Pass Conflicts `XPF-F009`~`010` 2건에 근거)* |
| **Phase 2 신규 Individual Findings 합계** | **15** | **Critical 0 / Major 4 / Minor 9 / Info 2** | **전수 일치 (13 + 2 = 15)** |
| *(참고)* Part A Re-audit #2 `Resolved` | **3** | Minor 3 *(전수 해소)* | `DBG-F055`, `DBG-F053`, `DBG-F056` |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/landscape.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/water.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/contact.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 5종 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황**: `game/assets/models/field/` 총 **55종 GLB** (전체 152종 GLB), `game/assets/ui/glyphs/` 총 **54종 SVG** (`pin.svg` 포함).

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | 감사 활용 및 상태 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_6.md` | Part A Known Issues 3건(`DBG-F055`, `DBG-F053`, `DBG-F056`) 원제·재감사 기준, 기존 ID 연속성(`IMP-F032`, `DBG-F056`, `SEC-F008`, `XPF-F008`), 기존 이월 항목 연속성 확인 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Phase 2 요구사항·검증 기록(`154-186`행), Part A 종결 기록(`177-179`행), Phase 2~6 이월 추적(`141-143`행) 대조 — `156`행 vs `181`행 베이크 해상도 모순(`IMP-F035`) 및 `_session_fog` 용어 정밀화 필요(`IMP-F036`) 검출 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:11` Phase 2 계약 미동기화·실내 평면도 Phase 혼재 및 `designs.md:8-9, 21, 34, 62-71, 112` 44px 조작 높이·필터 기억·`KEY_N` 입력표·보조 라벨 최소 12px 기준 대조 (`IMP-F034`, `IMP-F036`, `DBG-F062`) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | Phase 2 추가 파일 책임·`41종` QA·`_session_fog` 메모리 수명 문구 대조 (`IMP-F036`) |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:60, 62` SVG `54종` 및 공식 QA `40종 + benchmark_cancel.gd = 41종`과 `scripts/build.py:24-37, 101-106` 100% 일치 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`), 3-Pass 감사 규격(Section 3, 6, 7, 9, 12, 13, 16, 17) 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 별도 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~6.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 46개 · 미추적 236개 = 총 282건)

- **수정 파일 (46개, 직전 6차 42개 대비 Phase 2에서 4개 추가 수정: `game/project.godot`, `game/scripts/hud_settings.gd`, `game/scripts/hud_style.gd`, `scripts/build.py`)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot` (`minimap` `KEY_N` 입력 액션 추가), `scripts/build.py` (공식 `QA` 38→40종, `+benchmark_cancel = 41종`)
  - **데이터 · 번역 (5)**: `game/data/hud_ko.tres`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`
  - **게임 런타임 소스 (16)**: `game/scripts/area_map.gd`, `game/scripts/hud.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_settings.gd`, `game/scripts/hud_shell.gd`, `game/scripts/hud_style.gd`, `game/scripts/main.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`
  - **테스트 (15)**:
    - `game/tests/` (11): `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `expansion_030_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `quest_book_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (4): `area_map.gd`, `field_services_input.gd`, `packaged_glyphs.gd`, `ui_030.gd`
  - **자산 도구 · 시각 캡처 리뷰 (3)**: `art/ui_workshop/build_glyphs.py`, `art/review/map_forest.png`, `art/review/map_town.png`
- **신규 미추적 파일 (236개, 직전 6차 225개 대비 Phase 2에서 11개 추가)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (2)**: `docs/audit/audit_report_5.md`, `docs/audit/audit_report_6.md`
  - **Phase 2 신규 런타임 소스 · 테스트 (7)**: `game/scripts/minimap.gd`, `game/scripts/minimap.gd.uid`, `game/scripts/world/fog_of_war.gd`, `game/scripts/world/fog_of_war.gd.uid`, `game/tests/fog_of_war_test.gd`, `game/tests/fog_of_war_test.gd.uid`, `tests/minimap_fow.gd`
  - **시각 캡처 리뷰 (6)**: Phase 1 3종 (`art/review/v060_phase1_biomes.png`, `v060_phase1_forest.png`, `v060_phase1_map_forest.png`) + Phase 2 3종 (`art/review/v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`)
  - **Blender 생성 스크립트 · 원본 (32)**: `art/blender/field_props_v060.py`, `art/blender/field/*.blend` 31종
  - **게임 3D 에셋 (186)**: `game/assets/models/field/` 내 신규 31종 GLB + 62종 Albedo/ORM PNG + 93종 `.import`
  - **UI SVG 글리프 (2)**: `game/assets/ui/glyphs/pin.svg`, `game/assets/ui/glyphs/pin.svg.import`
- **교차 점검한 무변경 핵심 파일 (설정 · CI/CD · 연동 소스)**:
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`
  - `game/scripts/slot_store.gd` (`SCHEMA = 4`, `git diff HEAD` 0줄), `game/scripts/guardian_poi.gd`, `game/scripts/enemy.gd`, `game/data/combat_moves.gd`, `game/scripts/field_director.gd`

### 1.4 Cases Checked (Part A Re-audit #2 + Phase 2 점검 케이스)

1. **Part A Re-audit #2 · FoW · 월드 통합 (`world-terrain`)**:
   - `DBG-F055`/`DBG-F053`: 전 6지역 `grove_samples` 건수(`7,084~7,153건`), `world`↔`axes` 메타 일치, 좌표 분산(`511.7~511.9×447.8~448.0m`), 16슬롯 MultiMesh 정수배 일치, `world_test.gd:374-379` 결함 주입 자기검사 및 R3 독립 결함 주입 검증.
   - `DBG-F056`: `fields.gd:809` 전 6지역 × 5클러스터 = 30/30 슬롯 2 세트피스 실물 `BoxShape3D`(`BIOME_COLLIDERS * 1.05`, 35개) 및 3D 물리 충돌 검증, 도로 최단 이격(`8.53m`)·횡단/스폰 무회귀 확인, 30개 슬롯 2 충돌체 비활성화 결함 주입을 통한 `world_test.gd:380-396` False-Green 실증(`DBG-F063`).
   - FoW(`fog_of_war.gd`) 3,584셀 전수 개방·방향성·`to_bytes()`/`load_bytes()` 양방향 격리·비정상 길이 거절·마을 폴백·30개 보물함 좌표 정합·`grove_samples`↔`canopies` 1:1 일치·`NAN`/`INF` 입력 오염(`SEC-F009`)·`build_image()` 동기 프레임 스파이크 벤치마크(`DBG-F059`)·`set_active_waypoints()` 24m FoW 미개방(`IMP-F037`).
2. **카르토그래피 지도 · 미니맵 · HUD · i18n · 시각 (`props-map-ui`)**:
   - `AreaMap.chart_texture()` 공유 캐시 적중(`0.018~0.026ms`, `same_ref=true`, cold `575.5~1,204.0ms`), 커서 기준 휠 줌 불변성(`err=0.000000`), 드래그 패닝 경계 클램프·5px 임계·더블클릭 초기화, 필드 축척(`0.0%` 오차) vs 마을 확대 축척 오차(`20.4%~46.9%`, `DBG-F061`).
   - 확대 시 마을 건물 `_draw_footprints()` 미클리핑(`Town 2.0x` `+193.5px` / `3.0x` `+386.9px` 범례 침범) 및 필드 `2.2x` 화면 밖 마커 나침반 충돌·오클릭 텔레포트(`DBG-F058`).
   - 마을→필드 전환 직후(`_apply_settings` 미호출) 미니맵↔위치 패널 4조합 `41.3~76.0px` 겹침 및 `show_minimap=false` 시 10Hz 갱신/베이크 누수(`DBG-F057`), 종횡비 왜곡(`14.3%`/`27.3%`)·`10px` 고정·`800×600·150%` 축하 배너 겹침(`DBG-F062`).
   - 54조합 최악 17행 범례 클리핑(0건) vs `탐방로` 선/글자 54/54 겹침(`DBG-F061`), 툴바 한국어 7건+정적 `N:` 하드코딩(`IMP-F033`), 툴바 높이 `38px`·필터 OFF 글자색·재오픈 유실·범례 미연동(`IMP-F034`), 시각 캡처 5종 직접 육안 검수.
3. **세션 · 보안 · 입력 경계 · Save v4 · 문서 (`session-spec`)**:
   - `map_waypoint_travel` & `waypoint_travel` 거부 매트릭스 전수(`AUDIT_PROBE2 checks=43 failures=0`), 플레이어 투사체(`furnace_blower` `1.10s`) 및 적 시전/장판 전투 우회 불가 확인, `player.interrupt_action()` 복원(`_move==""`, `collision_mask==5`).
   - Save Schema v4(`slot_store.gd` 0줄 변경, `slot-v4-*.sav` `schema==4`, `routes==30`, FoW/웨이포인트 키 0건) 및 `_session_fog` 슬롯 전환/타이틀 복귀 격리 확인.
   - `KEY_N` 모달/LineEdit/사망/`error_layer`/손상 `interface.cfg`/LMB·Space 차단 확인 + 구 `interface.cfg` `KEY_N` 충돌 미해소 및 타이틀 복귀 후 `prefs.reset()` 기본값 오염 실증(`DBG-F060`), `_service_context()` `error_layer` 누락 및 `audit_regression_test.gd:103` `UI_ACTIONS` 누락(`SEC-F010`), 기준 문서 5종↔코드 정합성(`IMP-F035`, `IMP-F036`).
4. **공식 빌드 · 전체 QA 41종 · Windows 패키지 스모크 · 독립 교차 검증 (`p1-verifier`)**:
   - `scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 공식 파이프라인 전수 실행, 주요 차단 4건(`DBG-F057`~`060`)·유휴 CPU `FogOfWar.build_image()` 20회 실측·`SEC-F009`·시각 캡처 5종 독립 교차 검증, 워킹트리 비오염 확인.

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 41종 · Windows 패키지 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `1200.635s`, 41/41 QA PASS, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures`, `<TEMP>` 삭제 완료(`cleaned_exists=False`) |
| Part A Re-audit #2 · FoW · 월드 통합 프로브 + 핵심 QA 4종 | Godot `4.7.2 --headless` 격리 프로브 + `fog_of_war_test.gd`(15) / `world_test.gd`(211,280) / `world_traversal_test.gd`(102) / `tests/minimap_fow.gd`(23) | **PASS (`rc=0`)** | Part A 3건 해소 확인; 신규 Major 1(`DBG-F059`)·Minor 2(`DBG-F063`, `SEC-F009`)·Info 1(`IMP-F037`) 발굴 |
| 카르토그래피 지도 · 미니맵 · HUD · i18n · 시각 검수 | Godot `4.7.2 --headless` 종합 프로브 + Python 정적 i18n 검사 + `art/review/*.png` 5종 육안 검수 | **PASS (`rc=0`)** | 신규 Major 2(`DBG-F057`, `DBG-F058`)·Minor 4(`IMP-F033`, `IMP-F034`, `DBG-F061`, `DBG-F062`)·Info 1(`DBG-F064`) 발굴 |
| 세션 · 보안 · 설정 · Save v4 · 문서 교차 프로브 | Godot `4.7.2 --headless` 독립 프로브(`AUDIT_PROBE2 checks=43 failures=0` + 설정/타이틀/레이아웃 프로브) | **PASS (`rc=0`)** | 신규 Major 1(`DBG-F060`)·Minor 3(`SEC-F010`, `IMP-F035`, `IMP-F036`) 발굴 + `DBG-F057` 독립 교차 재현 |
| 독립 교차 검증 및 유휴 CPU 프로파일링 | Godot `4.7.2 --headless` `p1-verifier` 단독 교차 프로브 + 시각 캡처 5종 직접 열람 | **PASS (`rc=0`)** | `DBG-F057`~`060` 4건·`SEC-F009`·유휴 CPU `build_image()`(`7.96ms`/p95 `8.47ms`) 독립 확정 |
| 변경 인벤토리 · 경로/줄번호 무결성 검증 | `git status --short`, `git rev-parse --short HEAD`, Python 읽기 전용 파일·줄번호 대조 | **PASS (`rc=0`)** | 수정 46 / 미추적 236 (`282`줄), 인용 경로·줄번호 100% 실존 확인; 실패 명령 **0건** |

### 1.6 41종 공식 QA 스위트 및 Windows 패키지 스모크 전수 결과표 (6차 39종 vs 7차 41종 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`1200.635s`** (병렬 감사 동시 부하 환경) · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 6차 결과 (`audit_report_6`) | 7차 결과 (`audit_report_7`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks) | **PASS (1,536 checks / 0 fail)** | Save Schema v4 무결성 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks) | **PASS (71 checks / 0 fail)** | 성장·스킬 도메인 유지 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks) | **PASS (67 checks / 0 fail)** | 물약 검증·복구 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks) | **PASS (772 checks / 0 fail)** | 장비·거래 도메인 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (216 checks) | **PASS (216 checks / 0 fail)** | 외곽 소지역·랜드마크 호환 유지 |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks) | **PASS (37 checks / 0 fail)** | 감정 도메인 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 타이틀·계승·진입 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks) | **PASS (115 checks / 0 fail)** | 구버전 캠페인 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·직업 무기 유지 |
| 10 | `game/tests/world_test.gd` | PASS (211,255 checks) | **PASS (211,280 checks / 0 fail)** | `+25 checks`: `DBG-F055` `audit_grove_samples()` 실효 전환 및 결함 주입 자기검사 통과 *(단, `380-396`행 `DBG-F056` 회귀 단언은 `DBG-F063` False-Green 참고)* |
| 11 | `game/tests/fog_of_war_test.gd` *(신규)* | — *(Phase 2 신규)* | **PASS (15 checks / 0 fail)** | Phase 2 FoW 비트셋·원형 개방·직렬화·이미지 생성 단위 테스트 *(단, `NAN`/`INF` 테스트 공백은 `SEC-F009` 참고)* |
| 12 | `game/tests/expansion_030_test.gd` | PASS (57 checks) | **PASS (57 checks / 0 fail)** | v0.5.0 30노선 Schema v4 보존 유지 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,189 checks) | **PASS (1,189 checks / 0 fail)** | 7소지역 드롭 매핑 유지 |
| 14 | `game/tests/content_030_test.gd` | PASS (324 checks) | **PASS (324 checks / 0 fail)** | `512×448m`·7소지역·5보물함·3웨이포인트 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 checks) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 checks) | **PASS (75 checks / 0 fail)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 checks) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 checks) | **PASS (102 checks / 0 fail)** | `DBG-F056` 슬롯 2 충돌체 활성화 후 6지역 WASD 횡단 무회귀 확인 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 checks) | **PASS (94,154 checks / 0 fail)** | `analytic_us=290204` → `lut_us=4766` (**~60.9배 가속**, 동치 유지) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 checks) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()` 회귀 없음 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 적 수변 속도·비관통 유지 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (85 checks) | **PASS (85 checks / 0 fail)** | 기존 회귀 유지 *(단, `103`행 `UI_ACTIONS` `minimap`/`use_potion` 누락은 `SEC-F010` 참고)* |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs) | **PASS (12 pairs / 0 fail)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp) | **PASS (566 wp / 0 fail)** | `DBG-F056` 충돌체 활성화 후 숲 양방향 왕복 주행 무회귀 확인 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks) | **PASS (67 clicks / 0 fail)** | 성장 UI 실제 클릭 유지 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | Phase 2 확장: M/Esc/휠/드래그/클릭/필터/보안/54조합 통과 *(단, 확대 클리핑·화면 밖 클램프 미검증은 `DBG-F058` 참고)* |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 |
| 31 | `tests/ui_030.gd` | PASS (25 checks · 24 clicks) | **PASS (25 checks · 24 clicks / 0 fail)** | HUD·지도 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 checks) | **PASS (73 checks · 36 clicks / 0 fail)** | 공방 UI 기본 유지 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 checks) | **PASS (13 checks · 5 clicks / 0 fail)** | 공방 UI 와이드 유지 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 checks) | **PASS (5 checks · 8 clicks / 0 fail)** | HUD 힌트 안정성 유지 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 checks) | **PASS (43 checks · 31 clicks / 0 fail)** | 공방 UI 검수 유지 |
| 36 | `tests/field_services_input.gd` | PASS (29 checks · 10 clicks) | **PASS (29 checks · 10 clicks / 0 fail)** | 현장 웨이포인트(`SEC-F006`) E2E·보안 경계 유지 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 유지 |
| 38 | `tests/potion_input.gd` | PASS (20 checks) | **PASS (20 checks · 15 clicks / 0 fail)** | 물약 입력·소비 유지 |
| 39 | `tests/expedition_layout.gd` | PASS (1,169 checks) | **PASS (1,169 checks / 0 fail)** | 원정 HUD 레이아웃 유지 |
| 40 | `tests/minimap_fow.gd` *(신규)* | — *(Phase 2 신규)* | **PASS (23 checks / 0 fail)** | 미니맵·FoW·`KEY_N` 토글 E2E *(단, `78`행 수동 `_apply_settings()` 선행으로 마을→필드 전환 겹침 미탐지는 `DBG-F057` 참고)* |
| 41 | `tests/benchmark_cancel.gd` | PASS (`rc=6`) | **PASS (`rc=6`)** | 벤치마크 일시정지 취소 종료코드 정상 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`) | **PASS (`rc=0`)** | `GarbageHero-v0.5.0-windows-x86_64.zip` 생성, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`pin.svg` 포함, `.mcp/` 미포함), 패키지 실행·마법사 생성·이어하기 PASS |

### 1.7 시각 캡처 5종 직접 육안 검수 요약 (Forward+ Vulkan)

| 캡처 경로 | 검수 대상 | 육안 검수 소견 및 연계 Finding |
| --- | --- | --- |
| `art/review/v060_phase2_map_forest.png` | 숲 필드 `1.0x` 카르토그래피 지도 + 양피지 FoW | 힐셰이드·등고선·수관·곡선 강·양피지 FoW(`탐험 14%`)·나침반·`80 m` 축척·툴바 품질 우수. **단, 범례 최하단 `탐방로` 선이 첫 글자 `탐`과 겹침(`DBG-F061`)**. |
| `art/review/v060_phase2_map_zoomed.png` | 숲 필드 `220%` 확대 뷰포트 | 교량 판자·수변/파문·수관·`40 m` 동적 축척 선명. **단, 화면 밖 `wp_north`(회색 핀)가 우상단 나침반 장미 위에 직접 겹치고**, 화면 밖 `치유사·귀환표석·wp_entry`가 우하단 모서리에 몰려 겹치며, 화면 밖 `②④⑤⑦`이 지시선 없이 테두리에 고정됨(**`DBG-F058`**). |
| `art/review/v060_phase2_minimap_hud.png` | 원정 HUD + 코너 미니맵 (`1280×720·100%`, `800×600·150%`) | `_layout()` 실행 후 스냅샷은 위치 패널 하단 정위치·단축키/스킬바 비중첩이나, `150%`에서도 미니맵 `"북"`·`"14% [N]"`이 `10px` 고정(**`DBG-F062`**). *(실플레이 마을→필드 직후 `_layout()` 미호출 겹침은 **`DBG-F057`**.)* |
| `art/review/map_forest.png` | 숲 필드 `150%` 배율 지도 | `1.0x` 클리핑/중첩 없음. 단, 푸터 포커스 힌트에 `hud.gd:531` 하드코딩 `"시설 표시 전환"` 노출(**`IMP-F033`**) 및 범례 최하단 `탐방로` 선 겹침(**`DBG-F061`**). |
| `art/review/map_town.png` | 마을 `1.0x` 평면도 | `1.0x` 평면도·범례 깔끔(`탐방로` 선 미세 접촉 외 이상 없음). *(단, `2.0x~3.0x` 확대 시 건물 실루엣 범례 최대 `+386.9px` 침범 및 축척 최대 `46.9%` 오차 발생 — **`DBG-F058`**, **`DBG-F061`**.)* |

### 1.8 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, 신규 `.uid`·54종 SVG·31종 GLB 로드 여부는 Godot 런타임 및 패키지 스모크로 확인) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 즉시 삭제 |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 2 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 2 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 3~6 미구현 기능**: 마을 `96×80m` 확장·실내 8곳·실내 평면도·여관 숙박/버프(Phase 3), 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5 및 `waypoints`/`fog_of_war` 영구 저장(Phase 4), 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·문서 일괄 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, 4차 `DBG-F036`)와 연계 추적.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 중 프로젝트 소스·테스트·문서·설정·에셋을 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `HOLD`** (`Repeated Failure Diagnosis: Continue`) — 직전 6차 감사(`docs/audit/audit_report_6.md`)에서 Phase 2 초반 보강 권고로 남겼던 **Part A Known Issues 3건(`DBG-F055`, `DBG-F053`, `DBG-F056`)은 전원 `Resolved`로 종결**되었고, 공식 빌드·QA **41/41 PASS** 및 Windows 배포 패키지 스모크(54종 SVG)까지 오류·경고 0건으로 통과했습니다. 그러나 독립 런타임 교차 프로브 및 시각 캡처 검수에서 **Phase 2 실플레이 품질·성능·입력 계약을 직접 차단하는 `Major` 4건(`DBG-F057`~`060`)**과 **활성 Cross-Pass Conflicts 2건(`XPF-F009`~`010`)**이 확인되어 Phase 2 게이트 통과를 보류(`HOLD`)합니다.
- **Part A Re-audit #2 종결 성과**:
  - `DBG-F055` 및 `DBG-F053`: `fields.gd:47,995,1027` + `world.gd:207` `grove_samples` 메타(지역당 `7,084~7,153건`, 분산 `511.7~511.9×447.8~448.0m`)와 `world_test.gd:300-379` `audit_grove_samples()` 전환·결함 주입 자기검사가 실효 검증되어 5차 회귀 공백 9/9를 완전히 마감했습니다.
  - `DBG-F056`: `fields.gd:809` `biome_prop(2, ..., true)` 반영 후 전 6지역 30/30 세트피스 슬롯 2 실물 충돌체(35개 `BoxShape3D`)와 보행·도로·스폰 무회귀를 확인해 제품 수정은 종결했습니다(단, 신규 회귀 단언 `world_test.gd:380-396`의 인접 슬롯 1 간섭 False-Green은 신규 Minor **`DBG-F063`**으로 분리).
- **Phase 2 정상 구현 성과**:
  - **카르토그래피 공유 캐시 · 조작 · 보안**: `AreaMap.chart_texture()` 공유 캐시 적중(`0.018~0.026ms`, `same_ref=true`), 커서 기준 휠 줌 불변성(`err=0.000000`), 드래그 패닝 경계 클램프·5px 임계·더블클릭 초기화, 필드 축척 막대(`0.0%` 오차), 17행 최악 범례 54조합 가로/세로 클리핑 0건.
  - **FoW · Save Schema v4 · 보안 경계**: `64×56` 448B 비트셋 3,584셀 전수 매핑·양방향 복사 격리·비정상 길이 거절, 30개 보물함 미탐험 숨김 정합, `grove_samples`↔`canopies` 1:1 일치, `map_waypoint_travel` 및 `waypoint_travel` 거부 매트릭스 전수 차단, `slot_store.gd` 무변경 Schema v4 무손실 및 `_session_fog` 슬롯/타이틀 격리, `KEY_N` 모달/LineEdit/사망/`error_layer` 방어 및 54종 SVG 패키지 로드 통과.
- **차단 `Major` 4건 핵심 요약 (Phase 2 Re-audit #1 필수 시정)**:
  1. **`DBG-F057` (`Major`)**: 마을→필드 전환 시 `hud.refresh()`/`sync_minimap()`/`close_panel()`이 `_layout()`을 호출하지 않아, 매 출격마다 코너 미니맵이 우상단 위치 패널을 **`41.3~76.0px` 가림**; 또한 `show_minimap=false` 또는 모달 열림 중에도 10Hz `update_state()`와 1초대 `AreaMap._charts` 베이크가 누수됨.
  2. **`DBG-F058` (`Major`)**: 지도 확대(`> 1.0x`) 시 마을 건물 `_draw_footprints()`가 `chart` 클리핑 없이 우측 범례 위로 최대 **`+386.9px`** 침범하고, 필드 `2.2x`에서는 화면 밖 마커·웨이포인트 3/3이 테두리에 강제 클램프되어 **우상단 나침반 장미와 직접 겹치며 화면 밖 웨이포인트 오클릭 순간이동**이 발생함.
  3. **`DBG-F059` (`Major`)**: 미탐험 필드 이동 시 초당 약 `1.85회` 호출되는 `FogOfWar.build_image()` 동기 전체 재빌드가 **유휴 CPU에서 중앙값 `7.96ms` / p95 `8.47ms` (60fps 예산 `16.7ms`의 ~48% 단독 점유)**, **병렬 부하 환경에서 중앙값 `18.04ms` / p95 `24.00ms` (최대 `46.50ms`)**의 메인 스레드 프레임 스파이크를 유발함.
  4. **`DBG-F060` (`Major`)**: `hud_settings.gd:43-46`에 신규 `minimap`(`KEY_N`)의 `_keep_shortcut_free()` 마이그레이션이 누락되어 v0.5.0 `interface.cfg` 업그레이드 시 `KEY_N` 이중 바인딩(전투 키 입력마다 미니맵 점멸·디스크 쓰기 또는 `minimap` 영구 불능)이 발생하고, `defaults`가 인스턴스 변수여서 타이틀 복귀 후 `prefs.reset()`이 `project.godot` 원 기본값을 복원하지 못함.

---

## 3. Pass 1: Implementation Compliance

Phase 2 Pass 1(문서↔구현 양방향 정합성 · i18n · UI 계약 · Phase 범위)에서 신규 Finding **5건**(`IMP-F033` ~ `IMP-F037`: Minor 4건 `Needs Fix`, Info 1건 `Deferred to Later Phase`)을 기록합니다.

### [IMP-F033] 지도 툴바 한국어 7건 하드코딩(`hud.gd:513-532`) 및 `map_surface_hint` 정적 `"N:"` 단축키 하드코딩(`hud_ko.tres:55`)

- **Pass**: Implementation
- **Pattern**: `I18N-001`
- **Area**: UI 번역 외부화 및 동적 단축키 표시 (`game/scripts/hud.gd:513-532, 543`, `game/data/hud_ko.tres:55`, `game/data/map_ko.tres`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 2에서 새로 추가된 지도 툴바의 툴팁·접근성 이름 7건이 `hud.gd`에 한국어 리터럴로 직접 하드코딩되어 있고, `hud_ko.tres:55`의 `map_surface_hint`가 미니맵 토글 키를 `"N:"`으로 정적 고정해 키 재지정 시 오안내가 발생한다.
- **Evidence**:
  - 정적 전수 검사 실측(`game/scripts/hud.gd:513-532`): `513 "축소"`, `514 "지도 축소"`, `518 "지도 배율 초기화"`, `521 "확대"`, `522 "지도 확대"`, `531 " 표시 전환"` (`art/review/map_forest.png` 푸터 포커스 힌트에도 `"시설 표시 전환"`으로 직접 노출), `532 " 필터"` — 총 7건 한국어 리터럴 하드코딩.
  - `game/data/hud_ko.tres:55`: `map_surface_hint = "휠: 확대 · 드래그: 이동 · 활성 핀 클릭: 빠른 이동 · N: 미니맵 토글"` — `minimap.gd:167`은 `S.binding("minimap")`을 동적 참조하는 반면, 지도 푸터 힌트는 `"N:"`을 정적 문자열로 고정.
- **Expected**: 모든 사용자 노출 툴팁·접근성 이름은 `map_ko.tres`/`hud_ko.tres`로 외부화하고(`AGENTS.md §8.1`), 지도 푸터의 미니맵 토글 힌트는 `S.binding("minimap")`을 동적 대입해야 한다.
- **Actual**: 7개 UI 문자열이 스크립트에 하드코딩되어 있으며, 사용자가 설정에서 `minimap` 키를 변경해도 지도 힌트에는 여전히 `"N: 미니맵 토글"`이 표시된다.
- **Impact**: i18n 외부화 규약 위배 및 단축키 재지정 사용자에게 잘못된 조작 안내 노출.
- **Suggested Fix**: 7개 문자열을 `game/data/map_ko.tres` 키로 이관하고, `game/data/hud_ko.tres:55` `map_surface_hint`에 `%s` 자리표시자를 도입해 `hud.gd:543`에서 `S.t("map_surface_hint") % S.binding("minimap")`으로 치환한다.
- **Re-audit Method**: `game/scripts/` UI 스크립트 한국어 리터럴 0건 정적 검사 및 `minimap` 키를 `KEY_B`로 리매핑했을 때 지도 힌트에 `"B: 미니맵 토글"`이 반영됨을 확인한다.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#63` `PMU-P2-003`) 발굴, `p1-verifier` (`#68`) 확정. `art/review/map_forest.png` 육안 확인 포함.

---

### [IMP-F034] 지도 툴바 버튼 높이 `38px < 44px`(`designs.md:21`), 필터 OFF 글자색 미갱신·상태 미보존(`designs.md:34`) 및 범례 필터 미연동

- **Pass**: Implementation
- **Pattern**: `IMP-001` / `UI-002`
- **Area**: 지도 툴바 접근성·시각 피드백·상태 기억·범례 연동 (`game/scripts/hud.gd:256-261, 431, 498-540, 833`, `game/scripts/area_map.gd:1165-1218`, `designs.md:21, 34`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 지도 툴바 7개 버튼이 `_button()`의 `44px` 최소 높이를 `32`로 덮어써 `38px`로 축소되었고, 필터 OFF 시 글자색이 `S.GOLD` 그대로 남으며, 지도를 닫았다 열거나 창을 리사이즈하면 필터 선택 상태가 유실되고 범례도 필터 상태를 반영하지 않는다.
- **Evidence**:
  - `game/scripts/hud.gd:512, 516, 520, 530`: `_button()`(`hud.gd:833`)의 `44px` 최소 높이를 `custom_minimum_size.y = 32`로 덮어써, Godot `4.7.2` `100%` 배율 실측 시 7개 툴바 버튼 전원 **`38px` 높이**(`MapZoomOut=38×38`, `MapZoomReset=68×38`, `Filter*=54×38`) — `designs.md:21`("조작 높이 44px 이상") 미달.
  - `game/scripts/hud.gd:536`: 필터 OFF 전환 시 `normal` StyleBox만 교체하고 `font_color`는 초기 `S.GOLD(#f2c475)`를 유지(실측 `fc_on=f2c475 == fc_off=f2c475`).
  - `game/scripts/hud.gd:256-261, 431, 501`: `view_states["map"]`에 `filters`를 저장하지 않아 지도 재오픈(`M→M`) 또는 창 리사이즈(`hud.gd:431`) 시 필터가 모두 `true`로 초기화됨(실측 `after_toggle=false -> after_reopen=true`, `designs.md:34` "화면별 선택 · 필터 · 검색 · 스크롤 기억" 미충족).
  - `game/scripts/area_map.gd:1165-1218`: `_legend()`가 `filters` 상태와 연동되지 않아 숨긴 카테고리(표석/보물/지명/시설)도 강조 표기되며, Phase 1 `map_surface_hint`에서 제거된 보물상자 표식 설명이 범례에도 누락됨.
- **Expected**: 지도 툴바 버튼 최소 높이 `>= 44px`, OFF 버튼 글자색 `S.MUTED`/`S.PAPER` 구분, `view_states["map"]`를 통한 필터 상태 보존(재오픈·리사이즈 유지), 범례의 비활성 필터 감광 처리 및 보물상자 범례 보강이 이루어져야 한다.
- **Actual**: 버튼 `38px`, OFF 글자색 불변, 재오픈/리사이즈 시 필터 초기화, 범례 필터 미연동.
- **Impact**: `designs.md` 접근성 기준(44px) 및 화면 기억 계약 미달, 필터 토글 피드백 혼동.
- **Suggested Fix**: `hud.gd:512, 516, 520, 530`의 `y = 32` 덮어쓰기를 제거해 `44px` 기본값을 유지하고, `536`행에서 `font_color`를 `S.GOLD` vs `S.MUTED`로 갱신하며, `view_states["map"].filters`에 저장/복원을 연결하고 `area_map.gd:1165-1218` `_legend()`에서 비활성 필터 항목을 `S.MUTED` 감광 처리한다.
- **Re-audit Method**: `100%` 배율 툴바 버튼 7개 `size.y >= 44`, 필터 OFF 시 `font_color != S.GOLD`, `M` 재오픈 및 창 리사이즈 후 필터 보존, 54조합 지도 무클리핑 재확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#63` `PMU-P2-004`) 발굴, `p1-verifier` (`#68`) 확정.

---

### [IMP-F035] `tasks/volume_up_060.md` Section 6 내부·구현 간 카르토그래피 베이크 해상도·순서 모순 (`512×448` vs 실제 `256×224`)

- **Pass**: Implementation
- **Pattern**: `IMP-004` / `DOC-BACKFILL-001`
- **Area**: Phase 2 설계 문서 정합성 (`tasks/volume_up_060.md:156, 181`, `game/scripts/area_map.gd:461-521`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `tasks/volume_up_060.md:156`은 필드 베이크가 `512×448`에서 힐셰이드·고도·노이즈를 만든 뒤 `1024×896` 업스케일 후 등고선·암석 해칭을 그린다고 서술하지만, 실제 구현(`area_map.gd:461-521`)과 동일 문서 `181`행 실측 기록은 `256×224`에서 등고선·암석 해칭·도로 마스크까지 일괄 베이크한 뒤 `1024×896`으로 큐빅 업스케일한다.
- **Evidence**:
  - `tasks/volume_up_060.md:156`: `"필드 베이크: 512×448 북서(NW) 법선 힐셰이드·고도 색조·섬유 노이즈를 1024×896으로 업스케일한 뒤, 주(1.0m)/계(0.5m) 등고선, 급경사(slope > 0.13) 암석 해칭, 곡선 수면..."`
  - `game/scripts/area_map.gd:461-521` 및 `tasks/volume_up_060.md:181`: 실제로는 **`256×224`** 해상도에서 힐셰이드·고도 색조·섬유 노이즈·주(`1.0m`)/계(`0.5m`) 등고선·`slope > 0.13` 암석 해칭·도로 마스크를 일괄 베이크한 뒤 `1024×896`으로 큐빅 업스케일하고, 그 위에 곡선 수면·개울·교량/여울·`grove_samples` 수관·세트피스·외곽 `34px` 비네팅을 합성한다.
- **Expected**: 기획서 사양(`tasks/volume_up_060.md:156`), 검증 기록(`181`행), 실제 구현(`area_map.gd:461-521`)의 베이크 해상도와 합성 순서가 일치해야 한다.
- **Actual**: 같은 문서 내 `156`행(`512×448`, 업스케일 후 등고선/해칭)과 `181`행(`256×224`, 업스케일 전 일괄 베이크) 및 구현이 서로 모순된다.
- **Impact**: 후속 Phase 3 실내 지도 확장 및 Phase 6 카르토그래피 성능 최적화(`DBG-F064`) 시 잘못된 기준 해상도를 전제로 작업할 위험이 있다.
- **Suggested Fix**: `tasks/volume_up_060.md:156`을 실제 구현 및 `181`행에 맞춰 `256×224` 일괄 베이크(힐셰이드·고도 색조·섬유 노이즈·주/계 등고선·암석 해칭·도로 마스크) → `1024×896` 큐빅 업스케일 → 수면·개울·교량/여울·수관·세트피스·`34px` 비네팅 합성으로 정정한다.
- **Re-audit Method**: `tasks/volume_up_060.md:156, 181`과 `game/scripts/area_map.gd:461-521` 라인 대조 일치 확인.
- **Owner**: Coder
- **Notes**: `session-spec` (`#65` `SS-P2-003`) 발굴, `p1-verifier` (`#68`) 확정.

---

### [IMP-F036] `spec.md`·`designs.md` 등 기준 문서의 Phase 2 확정 계약 동기화 누락 (`_session_fog` 수명, `KEY_N` 입력표, `map_waypoint_travel` 경계, 실내 평면도 Phase 구분)

- **Pass**: Implementation
- **Pattern**: `IMP-004` / `DOC-BACKFILL-001`
- **Area**: 제품 기준·설계·보조 문서 동기화 (`spec.md:11`, `designs.md:8-9, 62-71`, `tasks/volume_up_060.md:55, 92, 163`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18`, `game/scripts/main.gd:40, 119, 181-186, 488, 516-531`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `spec.md:11`이 Phase 0 요약 1줄 그대로 남아 Phase 2 확정 계약과 Phase 3 실내 평면도 경계가 혼재되어 있고, `designs.md:62-71` 입력 표에 `N` 단축키가 누락되었으며, 4개 문서의 `"원정 세션 메모리(_session_fog)"` 표기가 귀환·사망 시 초기화되는 웨이포인트와 실제 수명이 다른 FoW(동일 슬롯 실행 세션 유지)와 혼동된다.
- **Evidence**:
  - `spec.md:11`: Phase 1을 반영한 `spec.md:8`과 달리 `spec.md:11`은 초기 개요 1줄만 유지해 Phase 2 확정 계약(`1024×896` CPU 베이크, `map_waypoint_travel` 보안 경계, `KEY_N`/`show_minimap`, `64×56` 448B FoW의 Schema v4 보존 및 메모리 생명주기)이 미동기화되어 있으며, Phase 3 범위인 **"마을 실내 평면도"**(`tasks/volume_up_060.md:55`)가 `(#5, Phase 2)`에 단계 구분 없이 병기됨.
  - `designs.md:9`, `tasks/volume_up_060.md:163`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18`: FoW를 `"원정 메모리"`/`"원정 세션 메모리(_session_fog)"`로 표기하지만, 실제 `main.gd:40, 119, 181-186, 488, 516-531`에서 웨이포인트(`world.active_waypoints`)는 **귀환·사망 시 초기화(원정 단위)**되는 반면 `_session_fog`는 **귀환·사망·난이도 변경 후에도 동일 슬롯 실행 세션 내 지역별(`region` 0~5)로 보존**되며 **타이틀 복귀·슬롯 전환·프로세스 재시작 시에만 초기화**됨(`session-spec` `#65` 독립 실측 확인).
  - `designs.md:62-71`: 입력 표에 Phase 2 추가 단축키 **`N`(미니맵 토글)** 행이 누락됨.
- **Expected**: `spec.md:11`, `designs.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `tasks/volume_up_060.md`가 Phase 2 확정 구현 계약, 실내 평면도의 Phase 3 경계, `_session_fog`의 정확한 수명, `N` 단축키를 일관되게 기록해야 한다.
- **Actual**: `spec.md:11` 미동기화 및 Phase 3 실내 평면도 혼재, `_session_fog` 수명 용어 불명확, `designs.md` 입력 표 `N` 누락.
- **Impact**: Phase 3 실내 평면도 착수 및 Phase 4 Save Schema v5 승격 시 FoW 초기화 시점·요구사항 경계 해석 혼선 소지.
- **Suggested Fix**: `spec.md:11`에 Phase 2 확정 계약을 보강하고 실내 평면도에 `(Phase 3 통합)`을 명시하며, 4개 문서에서 `_session_fog` 수명을 *"동일 슬롯 실행 세션 내 지역별 유지(귀환·사망·난이도 변경 시 보존, 타이틀 복귀·슬롯 전환·재시작 시 초기화)"*로 정정하고 `designs.md:62-71` 입력 표에 `N` 행을 추가한다.
- **Re-audit Method**: 5개 문서 해당 절과 `main.gd`/`hud_settings.gd`/`session.gd` 교차 대조 일치 확인.
- **Owner**: Coder
- **Notes**: `session-spec` (`#65` `SS-P2-004`) 발굴, `p1-verifier` (`#68`) 확정.

---

### [IMP-F037] `world.gd:413-428` `set_active_waypoints()` 활성 표석 FoW 24m 미개방 및 `minimap.gd:83` `World` 인스턴스 교체 캐시·`max_alpha` 예방

- **Pass**: Implementation
- **Pattern**: `IMP-002` / `DBG-001`
- **Area**: Phase 4 웨이포인트·FoW 복원 계약 정합 및 미니맵 캐시 키 (`game/scripts/world.gd:215-217, 413-451`, `game/scripts/minimap.gd:43-50, 82-92`, `game/scripts/world/fog_of_war.gd:123`)
- **Severity**: `Info`
- **Status**: `Deferred to Later Phase` *(Phase 4 Save Schema v5 연결 시 반영)*
- **Summary**: `world.gd`의 `build()`(`215-217`)와 `activate_waypoint()`(`443-447`)는 활성 웨이포인트 주변 `24.0m` FoW 개방을 보장하지만, Phase 4 세이브 복원 진입점인 `set_active_waypoints()`(`413-428`)는 이를 호출하지 않으며, `minimap.gd:83`은 `(_region, _fog_version)`만으로 캐시를 판정해 동일 지역 `World` 인스턴스 직접 교체 시 구 텍스처가 재사용될 여지가 있다.
- **Evidence**:
  - Godot `4.7.2` 실측(`world-terrain` `#64`): `world.build(0)` 직후 `world.set_active_waypoints(["0:wp_entry", "0:wp_west"])` 호출 시 `wp_west` 링은 활성(청록)으로 전환되나 `world.is_fog_revealed(wp_west.pos)`는 **`false → false`** 유지(반면 `activate_waypoint("0:wp_west")`는 `false → true`, `ver 2→3`).
  - `game/scripts/minimap.gd:43-50, 83`: 전 6지역 초기 `fog_version()`이 모두 `2`이므로 마을(`-1`) 경유 없이 동일 `region`의 새 `World` 인스턴스로 교체되면 `reg == _region` 및 `ver == _fog_version`이 성립해 `_fog_texture` 갱신이 생략될 수 있음.
  - `game/scripts/world/fog_of_war.gd:123`: `clampf(..., 0.0, max_alpha)`는 음수 `max_alpha` 전달 시 `min > max` 인자 위험이 있음(현 호출부 고정값 `0.72`에서는 정상).
- **Expected**: Phase 4에서 저장된 활성 웨이포인트를 복원할 때도 `24.0m` FoW 개방 계약(`tasks/volume_up_060.md:162`)이 일관 유지되고, 미니맵 FoW 캐시가 `World` 인스턴스 교체에 안전하며, `max_alpha`가 `[0.0, 1.0]`으로 정규화되어야 한다.
- **Actual**: Phase 2 일반 흐름(항상 마을 경유, `set_active_waypoints` 미호출)에서는 발현하지 않으나 Phase 4 Schema v5 복원 연결 시 계약 불일치 소지가 있다.
- **Impact**: 현 Phase 2 즉시 차단 사유 없음(`Info`).
- **Suggested Fix**: `world.gd:424` 루프에서 `if fog != null:` 각 활성 표석 위치에 `fog.reveal_circle(wp.pos, 24.0)`을 호출하고, `minimap.gd` FoW 캐시 키에 `world.get_instance_id()`를 포함하며, `fog_of_war.gd:123`에서 `var ma := clampf(max_alpha, 0.0, 1.0)`로 정규화한다.
- **Re-audit Method**: Phase 4에서 `set_active_waypoints(["0:wp_entry", "0:wp_west"])` 직후 `is_fog_revealed(wp_west.pos) == true` 및 동일 지역 새 `World` 주입 시 미니맵 텍스처 갱신을 검증한다.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#64` `WT-P2-004`) 발굴, `p1-verifier` (`#68`) 확정. Phase 4 이월 항목(`IMP-F032`, `tasks/volume_up_060.md:142`)과 연계 추적.

---

## 4. Pass 2: Debug / Engineering Quality

### 4.1 Part A (`docs/audit/audit_report_6.md` Known Issues) Re-audit #2 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #2) | 원제 (6차) · 심각도 | Re-audit #2 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`DBG-F055` (Re-audit #2)** | `game/tests/world_test.gd:315-343` 헤드리스 `MultiMesh.get_instance_transform()` 원점 반환으로 인한 그로브 3종 회귀 단언 False-Green · `Minor` | **`Resolved`** | `game/scripts/world/fields.gd:47, 995, 1027`, `game/scripts/world.gd:207`, `game/tests/world_test.gd:300-379` | 공식 QA `world_test.gd` (`211,280 checks`, `+25 checks`, 0 fail) + Godot `4.7.2` 독립 프로브(`#64`, `#68`) | 전 6지역 `grove_samples` **`7,084~7,153건`**(`> 6,000`), `world`↔`axes` 메타 일치(`axes_eq=true`), 좌표 분산 **`511.7~511.9 × 447.8~448.0m`**(`> 200m`), `oob=0`, `bad_water=0`, `bad_ford=0`, `bad_sp=0`, 16슬롯 MultiMesh 정수배 일치(`mm_div_err=0`). `world_test.gd:374-379` 결함 주입 자기검사(`bad_water=1, bad_sp=1`) 통과 + R3 독립 결함 주입(횡단+늪 슬롯9+늪 슬롯0) 시 `{bad_water: 2, bad_ford: 1}`(R3 늪 갈대 예외만 허용) 확인 | 없음 *(선택 개선: `world_test.gd:374-379` 자기검사에 `bad_ford` 1건 추가 가능)* |
| **`DBG-F053` (Re-audit #2)** | Phase 1 신규 기능 회귀 테스트 공백 및 수정된 기존 테스트(`world_test`, `terrain_query_test`) 단언 약화 · `Minor` *(6차 `Partially Resolved`)* | **`Resolved`** | 상기 동일 | 공식 QA **41/41 PASS** + `world_test.gd` (`211,280 checks`) | 6차에서 `Partially Resolved`였던 유일한 잔여 공백(9개 중 1개, `DBG-F055`)이 실효 메타 검증 + 결함 주입 자기검사로 완전 해소되어 **9/9 공백 전수 종결** | 없음 |
| **`DBG-F056` (Re-audit #2)** | `game/scripts/world/fields.gd:808` `_theme_setpieces()` 슬롯 2 보조 바이옴 프롭(`with_solid=false`) 물리 일관성 불일치 · `Minor` | **`Resolved`** *(신규 테스트 결함 `DBG-F063` 분리)* | `game/scripts/world/fields.gd:809` *(구 808)*, `game/tests/world_test.gd:380-396` | `world_test.gd` (`211,280`), `world_traversal_test.gd` (`102`), `tests/forest_paths.gd` (`566 wp`) + 전 6지역 30/30 실물 충돌체·물리 프로브(`#64`, `#68`) | **제품 코드 정상 해소 검증**: 전 6지역 × 5클러스터 = **30/30** 슬롯 2 세트피스(`prop_forest_giant_shroom`, `prop_desert_pots`, `prop_grave_crypt`, `prop_swamp_mangrove`, `prop_snow_ice_arch` 2-기둥 10개 포함 총 35개 `BoxShape3D`)에서 정확한 `BIOME_COLLIDERS * 1.05` 노드(`strict_node=30/30`) 및 해당 `StaticBody3D` 직접 3D 물리 충돌(`strict_phys=30/30`) 확인. 도로 최단 이격 **`8.53m`**, 횡단 간섭 `0/30`, `world.sites` 겹침 `0`, 보행 회귀 0건 | 신규 회귀 단언 `world_test.gd:380-396`이 인접 슬롯 1 간섭으로 30/30 False-Green → 신규 Minor **`DBG-F063`**으로 분리 추적 |

### 4.2 Phase 2 Pass 2 신규 Findings (8건: `DBG-F057` ~ `DBG-F064` — Major 4, Minor 3, Info 1)

#### [DBG-F057] 마을→필드 전환 시 `_layout()` 미호출로 코너 미니맵이 우상단 위치 패널을 `41.3~76.0px` 가림 + 숨김 상태(`show_minimap=false`) 10Hz 갱신/베이크 누수

- **Pass**: Debug
- **Pattern**: `DBG-001` / `UI-001` / `TEST-001`
- **Area**: 코너 미니맵 레이아웃 동기화 및 숨김 게이팅 (`game/scripts/hud.gd:182-203, 271-287, 375-405`, `tests/minimap_fow.gd:63-84`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `hud.gd:399`는 마을(`79.0`)과 필드(`135.0`)의 우상단 위치 패널 높이에 맞춰 미니맵 Y 좌표를 `_layout()`에서만 계산하지만, 마을↔필드 전환 경로(`hud.refresh()`, `hud.sync_minimap()`, `hud.close_panel()`) 어디에서도 `_layout()`을 호출하지 않아 매 출격마다 미니맵이 위치 패널 하단을 `41.3~76.0px` 덮는다. 또한 `sync_minimap()`이 `show_minimap=false` 또는 모달 열림 시에도 `minimap.update_state()`를 10Hz로 호출해 숨김 상태에서 약 `1s`의 초기 베이크와 갱신이 누수된다.
- **Evidence**:
  - `game/scripts/hud.gd:182-203, 271-287, 375-405`: `399`행 `loc_h := (79.0 if int(info.get("region", -1)) < 0 else 135.0) * float(prefs.prefs.text_scale)`는 `_layout()`에서만 실행되며, `refresh()`(`183`행에서 `previous_region`을 이미 계산함)·`sync_minimap()`(`375-378`행)·`close_panel()`(`271-287`행) 모두 `region` 변경 시 `_layout()`을 호출하지 않음.
  - Godot `4.7.2` 실측(마을→필드 `_enter(0, 0)` 직후, 수동 `_apply_settings()` 미호출 — `props-map-ui` `#63` · `session-spec` `#65` · `p1-verifier` `#68` 3자 독립 교차 재현):
    - `1280×720 · 100%`: `minimap.y=116.4` vs 필드 위치 패널 하단 `164.4` → **`48.0px` 겹침** (사냥 흔적·중간보스·지형 속도·게이지 가림)
    - `1280×720 · 150%`: `minimap.y=155.9` vs `231.9` → **`76.0px` 겹침**
    - `800×600 · 100%`: `minimap.y=93.2` vs `134.5` → **`41.3px` 겹침**
    - `800×600 · 150%`: `minimap.y=127.2` vs `192.6` → **`65.4px` 겹침**
    - 반대 방향(필드→마을 귀환 직후, `p1-verifier` `#68`): `gap=64.0px` 과대 공백 잔존.
  - 회귀 테스트 누락(`tests/minimap_fow.gd:63-84`): `78`행이 `_enter(0, 0)` 직후가 아니라 수동 `hud._apply_settings()` 호출 후에만 좌표를 검사하고 `_location()` 사각형 자체와의 비중첩을 검사하지 않아 결함을 놓침.
  - 숨김 상태 누수(`game/scripts/hud.gd:375-378`): `minimap.update_state(world, player, director)`를 `minimap.visible = ...`보다 먼저 무조건 호출. 독립 실측(`#63`, `#68`): `show_minimap=false`에서도 `STILL_UPDATED_WHEN_HIDDEN=true`이며 최초 필드 진입 시 숨겨진 미니맵을 위해 `AreaMap._charts[0]` 동기 베이크(**`1,012.18ms`**)와 10Hz FoW/배열 갱신이 실행됨.
- **Expected**: 마을↔필드 전환 직후 즉시 `_layout()`이 재계산되어 미니맵이 위치 패널 하단 `+8px`에 정확히 도킹되고, `show_minimap=false` 또는 모달 열림 중에는 `minimap.update_state()`와 차트 베이크가 건너뛰어져야 한다.
- **Actual**: 마차로 필드에 출발할 때마다 창 리사이즈나 메뉴 개폐 전까지 미니맵이 우상단 위치 패널을 `41.3~76.0px` 덮으며, 미니맵을 꺼도 10Hz 갱신과 1초대 초기 베이크가 실행된다.
- **Impact**: 모든 플레이어가 마을→필드 전환 시 매번 겪는 가시적 HUD 파손 및 미니맵 비활성화 사용자의 불필요한 `~1s` 메인 스레드 정지·CPU/GPU 낭비.
- **Suggested Fix**: (1) `game/scripts/hud.gd:182-203` `refresh()`에서 `previous_region != int(info.get("region", -1))`일 때 `_layout()`을 호출한다(모달 미개방 포함). (2) `hud.gd:375-378` `sync_minimap()`을 `var show := not panel_open() and bool(prefs.prefs.get("show_minimap", true)); minimap.visible = show; if not show: return; minimap.update_state(world, player, director)`로 선행 게이팅하고, `toggle_minimap()` ON 및 `close_panel()` 시 즉시 1회 동기화한다.
- **Re-audit Method**: `tests/minimap_fow.gd`에서 `_enter(0, 0)` 직후(`_apply_settings()` 미호출) `minimap.get_rect()` vs `_location()` 실제 사각형 비중첩을 4조합(`1280×720`/`800×600` × `100%`/`150%`) + 귀환 후 마을 간격 정상으로 검증하고, `show_minimap=false` 상태에서 필드 진입 시 `AreaMap._charts` 미베이크·`update_state` 미실행을 확인한다.
- **Owner**: Coder
- **Notes**: **Common Finding** (`props-map-ui` `#63` `PMU-P2-001` + `session-spec` `#65` 교차 재현 + `p1-verifier` `#68` 독립 재현). Phase 2 `HOLD` 직접 차단 사유, `XPF-F009` 연계.

---

#### [DBG-F058] 지도 확대(`> 1.0x`) 시 마을 건물 `_draw_footprints()` 미클리핑 범례 침범(`+386.9px`) 및 필드 화면 밖 마커 강제 클램프·나침반 겹침·오클릭 순간이동

- **Pass**: Debug
- **Pattern**: `DBG-001` / `UI-001`
- **Area**: 지도 확대 클리핑·마커 컬링·클릭 히트박스 (`game/scripts/area_map.gd:299-313, 704-705, 716, 757, 760, 791-876, 890, 1051-1064`, `art/review/v060_phase2_map_zoomed.png`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 지도 확대(`> 1.0x`) 시 마을 건물 폴리곤이 `chart` 사각형으로 클리핑되지 않아 우측 범례 위로 최대 `+386.9px` 넘쳐 텍스트를 덮으며, 필드 확대 시 화면 밖 시설·랜드마크·보물함·웨이포인트가 컬링되지 않고 `chart` 테두리로 강제 클램프되어 우상단 나침반 장미와 직접 겹치고 화면 밖 웨이포인트 오클릭 순간이동을 허용한다.
- **Evidence**:
  - **(a) 마을 확대 건물 미클리핑 (`area_map.gd:704-705, 1051-1064`)**: `_draw_footprints(chart)`가 `points.append(_at(p, chart))` 결과를 `chart`로 클리핑하지 않고 그대로 `draw_colored_polygon()`/`draw_polyline()` 호출(`AreaMap` 컨트롤 전체는 우측 범례까지 포함하므로 `clip_contents`도 미적용). Godot `4.7.2` 실측(`#63`, `#68`):
    - `Town 2.0x`: 건물 **16/18개(`59`정점)**이 `chart` 외부로 돌출, 우측 범례 방향 최대 **`+193.5px`** 침범.
    - `Town 2.5x` (`p1-verifier` `#68`): `footprints_outside_chart = 18/18`.
    - `Town 3.0x`: 건물 **18/18개(`74`정점)**이 돌출, 최대 **`+386.9px`** 침범(범례 텍스트 전면 덮음).
  - **(b) 필드 확대 화면 밖 마커 강제 클램프·나침반 충돌·오클릭 이동 (`area_map.gd:299-313, 791-876`)**: `arena`/`guardian`/`player`/`districts`는 `chart.has_point(...)`로 화면 밖을 컬링하는 반면(`716, 757, 760, 890`), `points`/`landmarks`/`caches`/`waypoints`는 `chart.has_point(raw)` 검사 없이 `_place_non_overlapping()`을 호출해 모든 화면 밖 마커를 `inner` 테두리에 강제 클램프함.
    - Godot `4.7.2` `2.2x`(`pan=(0.45, 0.50)`) 독립 실측(`#63`, `#68`) 및 `art/review/v060_phase2_map_zoomed.png` 육안 확인:
      - 화면 밖 랜드마크 `4개(②④⑤⑦)`, 시설 `2개(치유사·귀환표석)`, **웨이포인트 `3/3개`**(`off_wp_clamped=3`, `off_other_clamped=6`)가 지시선 없이 `chart` 테두리에 고정됨.
      - 화면 밖 `0:wp_north`(`raw=(727, -10)`)가 `draw=(601, 20)`에 클램프되어 **우상단 나침반 장미(`center=(605, 40), r=20`)와 직접 겹침**(`dist=23.3px < 28.5px`).
      - `waypoint_at(wp.draw_pos)`가 화면 밖 웨이포인트 **3/3 전부** 히트 반환(`0:wp_entry[active=true]`, `0:wp_west[active=true]`, `0:wp_north[active=false]`, `p1-verifier` `off_wp_clickable="0:wp_north"`) → 확대 상태에서 차트 가장자리 클릭 시 화면 밖 `150m+` 떨어진 표석으로 의도치 않은 순간이동 발생 가능.
- **Expected**: 확대 시 마을 건물 폴리곤은 `chart` 내부에만 클리핑되어 범례를 침범하지 않아야 하며, 화면 밖 필드 마커·웨이포인트는 확대 뷰포트 밖에서 컬링(`chart.has_point(raw)`)되어 나침반과 겹치거나 오클릭 순간이동을 유발하지 않아야 한다.
- **Actual**: 마을 확대 시 건물 폴리곤이 범례 위로 최대 `386.9px` 넘치고, 필드 확대 시 화면 밖 마커가 나침반을 덮으며 화면 밖 웨이포인트가 클릭 가능하다.
- **Impact**: Phase 2 핵심 기능인 줌/패닝 및 지도 클릭 빠른 이동의 시각 파손과 오조작 순간이동.
- **Suggested Fix**: (1) `_draw_footprints(chart)`에서 `Geometry2D.intersect_polygons(points, chart_poly)`로 클리핑(또는 마을 차트 베이크 텍스처에 건물 실루엣을 포함해 텍스처 크롭과 자동 정렬). (2) `_compute_overlay_layout()`에서 `points`/`landmarks`/`caches`/`waypoints` 모두 `if not chart.grow(6.0).has_point(raw): continue` 컬링을 적용하고, `waypoint_at()`에서도 `chart.has_point(wp.raw_pos)` 검증을 추가한다.
- **Re-audit Method**: `Town 2.0x/2.5x/3.0x` 건물 정점 `chart` 외곽 돌출 0건, `Field 2.2x` 화면 밖 `wp` `waypoint_at() == ""`·화면 밖 마커 클램프 0건·나침반 겹침 0건 테스트 추가 및 `art/review/v060_phase2_map_zoomed.png` 재캡처 육안 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`props-map-ui` `#63` `PMU-P2-002` + `p1-verifier` `#68` 독립 재현 및 시각 캡처 확인). Phase 2 `HOLD` 직접 차단 사유, `XPF-F010` 연계.

---

#### [DBG-F059] `FogOfWar.build_image()` 동기 전체 재빌드가 실시간 필드 이동 시 `7.96~18.04ms`(p95 `8.47~24.00ms`) 메인 스레드 프레임 스파이크 유발

- **Pass**: Debug
- **Pattern**: `PERF-001` / `DBG-002`
- **Area**: FoW 텍스처 생성 및 미니맵 실시간 갱신 (`game/scripts/world/fog_of_war.gd:98-126`, `game/scripts/minimap.gd:82-92`, `game/scripts/area_map.gd:166-171`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 플레이어가 미탐험 필드를 이동해 FoW 셀이 1개라도 개방될 때마다 `minimap.gd:82-92`가 매번 새 `FogOfWar`를 생성해 `build_image()`를 동기 호출하며, 이 함수가 전체 3,584픽셀에 대해 3×3 루프(32,256회)+`sin()`+`img.set_pixel()`을 GDScript로 재실행해 단독 호출만으로 60fps 프레임 예산(`16.7ms`)의 ~48%(유휴 CPU)에서 108~144%(부하 시)를 점유하는 프레임 스파이크를 초당 약 1.85회 발생시킨다.
- **Evidence**:
  - `game/scripts/world/fog_of_war.gd:103-125`: 변경 여부와 무관하게 매 호출마다 `3,584`회 `is_cell_revealed()` + `3,584 × 9 = 32,256`회 3×3 가중 평균 루프 + `3,584`회 `sin()` + `3,584`회 `img.set_pixel()` C++ Variant 호출을 메인 스레드에서 동기 실행.
  - `game/scripts/minimap.gd:83-92`: `world.fog_version()`이 1 증가할 때마다 `FogOfWar.new(_raw_fog)`로 448바이트 popcount까지 재실행한 뒤 `fog.build_image()` 전체를 동기 호출(전투·이동 중인 실시간 프레임에 실행).
  - **유휴 CPU 독립 20회 실측 (`p1-verifier` `#68`)**: `min = 7.03ms`, **`median = 7.96ms`**, **`p95 = 8.47ms`**, `max = 8.66ms` — 단일 함수 호출만으로 60fps 프레임 예산(`16.7ms`)의 **~48%** 단독 점유.
  - **병렬 부하 환경 30회 실측 (`world-terrain` `#64`)**: `FogOfWar.new(raw) + build_image()` `min = 12.693ms`, **`median = 18.043ms`**, `avg = 18.463ms`, **`p95 = 23.999ms`**, `max = 46.499ms` (분해 계측: `FogOfWar.new(raw) = 0.056ms`, **`build_image() = 22.017ms`**, `reveal_circle() = 0.030ms`).
  - 필드 주행 시뮬레이션(`5.0 m/s`, `main.gd:217` `0.1s` 주기 400틱 = 40초/200m 북상): **`74/400`틱(18.5%, 초당 ~1.85회)** `reveal_circle() > 0` → `fog_version()` 증가 → `build_image()` 전체 재빌드 발생.
- **Expected**: 실시간 필드 이동·전투 중 코너 미니맵 FoW 갱신 비용이 60fps 프레임 예산(`16.7ms`)을 위협하지 않도록 증분 갱신 `< 0.5ms`(최초 전체 빌드 `< 2.0ms`) 수준이어야 한다.
- **Actual**: 미탐험 구간 이동 중 초당 약 `1.85회`씩 유휴 `7.96~8.47ms`, 부하 시 `18.04~24.00ms`(최대 `46.50ms`)의 메인 스레드 스파이크가 반복 발생한다.
- **Impact**: 41액터 전투·이동 시 기존 렌더링 비용(`DBG-F036` v0.5.0 p95 `18.41ms`) 위에 `8~24ms` FoW 스파이크가 초당 ~1.85회 중첩되어 체감 히칭과 Phase 6 60fps(`p95 <= 16.7ms`) 게이트 악화를 직접 초래한다(`DBG-F057`의 숨김 시 미게이팅과 결합 시 `show_minimap=false`에서도 동일 스파이크 발생).
- **Suggested Fix**:
  1. `game/scripts/world/fog_of_war.gd`: `tone` 테이블(`PackedFloat32Array`, 3,584개)을 `static` 1회 사전 계산하고, `img.set_pixel()` 대신 RGBA8 `PackedByteArray`(14,336B) 직접 기록 + `Image.create_from_data()`/`ImageTexture.update()`로 전환한다.
  2. `FogOfWar` 내부에 캐시 `Image`/RGBA8 버퍼와 dirty 사각형(마지막 `reveal_circle`의 `[min_x-1..max_x+1, min_z-1..max_z+1]`, 약 `11×11 = 121`셀 — 전체 대비 **~30배 감소**)만 부분 갱신하는 API(예: `world.fog_image()` / `fog.update_image()`)를 제공하고, `minimap.gd:86`은 `FogOfWar.new(_raw_fog)` 대신 `world.fog`를 직접 재사용한다.
- **Re-audit Method**: Godot `4.7.2` 유휴 30회 반복 벤치마크에서 증분 갱신 `< 0.5ms` · 최초 전체 빌드 `< 2.0ms` 달성 및 `game/tests/fog_of_war_test.gd`에서 기존 전체 빌드와 픽셀 알파/페더링 100% 동일성을 검증한다.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#64` `WT-P2-001` + `p1-verifier` `#68` 유휴 CPU 독립 실측 확정). Phase 2 `HOLD` 직접 차단 사유, `XPF-F009` 연계.

---

#### [DBG-F060] 구 `interface.cfg` 업그레이드 시 신규 `minimap`(`KEY_N`) 단축키 충돌 해소 누락 및 타이틀 복귀 후 `prefs.reset()` 기본값 오염

- **Pass**: Debug
- **Pattern**: `DBG-001` / `SEC-004`
- **Area**: 단축키 설정 마이그레이션 및 초기화 경계 (`game/scripts/hud_settings.gd:10, 15-17, 43-46, 93-98`, `game/scripts/player.gd:362-377`, `game/scripts/main.gd:314-353`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `hud_settings.gd:43-46`이 신규 액션 `minimap`(`KEY_N`)에 대한 `_keep_shortcut_free()` 마이그레이션을 빠뜨려 구 v0.5.0 `interface.cfg` 업그레이드 시 `KEY_N` 이중 바인딩이 발생하고, `defaults`가 인스턴스 변수여서 타이틀 복귀(`main.tscn` 리로드) 후 `prefs.reset()`이 `project.godot` 원 기본값 대신 직전 커스텀 키로 기본값을 오염시킨다.
- **Evidence**:
  - **결함 A (`game/scripts/hud_settings.gd:43-46`)**: v0.2.0 `skills`(`KEY_K`) 및 v0.5.0 `use_potion`(`KEY_1`) 추가 시에는 기존 사용자 설정과의 충돌을 방지하려고 `_keep_shortcut_free("use_potion", ...)`(`44`행)·`_keep_shortcut_free("skills", ...)`(`45`행)를 호출했으나, v0.6.0 Phase 2 신규 액션 `minimap`(`KEY_N`, `physical_keycode=78`)에 대해서는 `_keep_shortcut_free("minimap", ...)` 호출이 누락됨.
  - Godot `4.7.2` 독립 실측(v0.5.0 사용자가 설정 화면에서 `dodge=["key", 78]`을 저장한 `interface.cfg` 로드 — `session-spec` `#65` + `p1-verifier` `#68` 재현): **`dodge=78 minimap=78 collision=true`** — 두 액션이 `KEY_N`에 동시 바인딩됨.
  - **결함 B (`game/scripts/hud_settings.gd:10, 15-17, 93-98`)**: `defaults`가 인스턴스 변수이며 `start()`에서 프로세스 전역 싱글톤 `InputMap.action_get_events(action)`을 매번 캡처함. 사용자가 `minimap`을 `KEY_B(66)`로 재지정·저장한 뒤 타이틀로 복귀(`_leave_for_title()` → `main.tscn` 리로드 → 신규 `Preferences.new().start()`)하면 `defaults["minimap"]`이 `KEY_N(78)`이 아닌 `KEY_B(66)`으로 덮어써져, 이후 설정의 **"기본값으로 되돌리기"**(`prefs.reset()`)가 원 기본값을 복원하지 못함.
  - Godot `4.7.2` 독립 실측(`#65`, `#68`): **`minimap_code_after_reset=66 expected=78`** (`ACTIONS` 15종 전체에 동일 영향).
- **Expected**: (1) 구 `interface.cfg`에서 기존 액션이 `KEY_N`을 점유 중이면 기존 사용자 할당을 우선 보존하고 `minimap`을 미사용 대체 키로 자동 배치해야 한다(`use_potion`/`skills` 마이그레이션 계약과 동일). (2) 타이틀 복귀 후에도 `prefs.reset()`은 `project.godot` 원 기본값(`KEY_N` 등 15종 전원)을 정확히 복원해야 한다.
- **Actual**: (1) `KEY_N` 이중 바인딩 발생. (2) 타이틀 복귀 후 `prefs.reset()`이 직전 커스텀 키를 기본값으로 영구 고착.
- **Impact**:
  - `dodge`/`attack`/`hook`/`spin`/`slam`을 `KEY_N`에 지정한 업그레이드 사용자는 `player._unhandled_input()`(`player.gd:362-377`)가 이벤트를 소비하지 않으므로 **전투 키를 누를 때마다 `main._unhandled_input()`(`main.gd:344-348`)의 `hud.toggle_minimap()`이 동시 발화**해 미니맵이 매번 점멸하고 `interface.cfg` 디스크 쓰기가 반복됨.
  - `interact`/`inventory`/`skills`/`map`/`use_potion`을 `KEY_N`에 지정한 사용자는 `main.gd:317-343`이 먼저 이벤트를 소비해 `minimap` 단축키가 영구 불능화됨.
  - 타이틀 복귀 후 키 초기화 버튼이 동작하지 않아 프로세스를 재시작하기 전까지 기본 키로 되돌릴 수 없음.
- **Suggested Fix**:
  - `game/scripts/hud_settings.gd:46`에 `_keep_shortcut_free("minimap", [KEY_B,KEY_V,KEY_C,KEY_G,KEY_H,KEY_J,KEY_U,KEY_Y,KEY_T,KEY_O,KEY_P,KEY_L,KEY_Z,KEY_X])`를 추가한다.
  - `game/scripts/hud_settings.gd:10`에 `static var _boot_defaults: Dictionary = {}`를 추가해 프로세스 최초 1회(`_boot_defaults.is_empty()`)만 `project.godot` 초기 `InputMap` 이벤트를 복제 저장하고, 이후 모든 `Preferences` 인스턴스의 `start()`는 `_boot_defaults`를 `defaults`에 복제해 사용한다.
- **Re-audit Method**: (1) `dodge=["key", KEY_N]` 기재 `interface.cfg`로 `Preferences.start()` 실행 시 `dodge == KEY_N` 보존 및 `minimap != KEY_N`(충돌 0건) 확인. (2) `minimap`→`KEY_B` 재지정·저장 후 신규 `Preferences.new().start()`→`reset()` 호출 시 `minimap == KEY_N(78)` 복원 확인(회귀 단언을 `audit_regression_test.gd`에 영구 등록).
- **Owner**: Coder
- **Notes**: **Common Finding** (`props-map-ui` `#63` 연계 메모 + `session-spec` `#65` `SS-P2-001` 실증 + `p1-verifier` `#68` 독립 재현). Phase 2 `HOLD` 직접 차단 사유, `XPF-F010` 연계.

---

#### [DBG-F061] 마을 확대 축척 막대 `5 m` 고정 최대 `46.9%` 오차(`area_map.gd:1012-1029`) + 범례 `탐방로` 선/글자 54/54 겹침(`area_map.gd:1216-1217`) + 나침반 4방위 구현

- **Pass**: Debug
- **Pattern**: `DBG-002` / `UI-001`
- **Area**: 축척 막대 수학·범례 렌더링·나침반 장미 (`game/scripts/area_map.gd:1002-1029, 1215-1217`, `tasks/volume_up_060.md:157`, `art/review/v060_phase2_map_forest.png`, `art/review/map_forest.png`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 마을 지도는 줌과 무관하게 축척 `step = 5.0`을 고정해 `2.0x`/`3.0x` 확대 시 실제 대비 `20.4%`/`46.9%`의 축척 오차가 발생하고, 범례 최하단 `탐방로` 선이 54/54 전 조합에서 첫 글자 `탐`과 겹치며, 문서의 `8방위 나침반 장미`가 `4방위`로만 구현되어 있다.
- **Evidence**:
  - **마을 축척 오차 (`game/scripts/area_map.gd:1015-1022`)**: `if int(map_data.region) >= 0:` 분기가 마을(`region < 0`)을 제외해 `step = 5.0` 고정. Godot `4.7.2` 실측: `Town 2.0x`에서 `raw=138.2px → 110.0px` 클램프되며 라벨 `"5 m"` 유지(실제 `3.98m`, **오차 `20.4%`**), `Town 3.0x`에서 `raw=207.3px → 110.0px` 클램프(실제 `2.65m`, **오차 `46.9%`**). *(필드는 전 폭·줌 `0.0%` 정확.)*
  - **범례 `탐방로` 겹침 (`game/scripts/area_map.gd:1216-1217`)**: `draw_line(pos + Vector2(1, -5), pos + Vector2(20, -5), ...)`의 끝점 `x=20`이 텍스트 시작점 `icon_r * 3.0`(`16.5~19.5px`)을 침범. Godot `4.7.2` 실측 **54/54 조합 전원 겹침**(`road_bar_x20_overlap_combos=54/54`), `art/review/v060_phase2_map_forest.png`·`art/review/map_forest.png` 육안 확인.
  - **나침반 방위 수 (`game/scripts/area_map.gd:1002-1008`)**: `tasks/volume_up_060.md:157`은 `8방위 나침반 장미`를 명시하나 `for k in 4:`로 4방위만 렌더(대각선 4침 누락).
- **Expected**: 마을 축척 막대도 `[1.0, 2.0, 5.0, 10.0]` 후보에서 동적 선택해 `1.0x~3.0x` 전 구간 오차 `< 1%`를 유지하고, `탐방로` 선은 `icon_r * 2.4` 이내에서 끝나 글자와 겹치지 않으며, 8방위 대각 침 4개를 포함해야 한다.
- **Actual**: 마을 확대 축척 최대 `46.9%` 오차, 범례 54/54 `탐방로` 겹침, 4방위 나침반.
- **Impact**: 마을 확대 시 축척 신뢰도 저하 및 모든 필드 지도 범례 최하단 시각 결함.
- **Suggested Fix**: `area_map.gd:1015`에 마을 후보 `[1.0, 2.0, 5.0, 10.0]` 동적 선택을 추가하고, `1216`행 선 끝점을 `minf(16.0, icon_r * 2.4)`로 단축하며, `1002`행에 45° 오프셋 소형 대각 침 4개를 추가한다.
- **Re-audit Method**: 마을 `1.0x~3.0x` 축척 오차 `< 1%`, 54조합 `road_end_x + 2.0 <= icon_r * 3.0`, 8방위 렌더 및 시각 캡처 재검수 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#63` `PMU-P2-005`) 발굴, `p1-verifier` (`#68`) 확정. `XPF-F010` 연계.

---

#### [DBG-F062] 코너 미니맵 세로 `14.3%`(필드)/`27.3%`(마을) 종횡비 왜곡 + `text_scale` 미적용(`10px` 고정) + `800×600·150%` 축하 배너 겹침(`34.4×44.6px`)

- **Pass**: Debug
- **Pattern**: `UI-001` / `IMP-001`
- **Area**: 코너 미니맵 투영·가독성·HUD 공존 (`game/scripts/minimap.gd:10, 100-112, 163-171`, `game/scripts/hud.gd:365, 395-405, 683-690`, `game/scripts/guardian_poi.gd:43-48`, `designs.md:112`, `tasks/volume_up_060.md:165`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 코너 미니맵의 정사각형 뷰포트에 직사각 월드 범위를 그대로 투영해 필드 세로 `14.3%`·마을 세로 `27.3%` 수직 신장이 발생하고, `text_scale` 속성이 `_draw()`에서 미사용되어 `150%` 배율에서도 `"북"`/`"14% [N]"`이 `10px` 고정이며, `800×600·150%`에서 보스전 중 레벨업 축하 배너가 미니맵과 `34.4×44.6px` 겹친다.
- **Evidence**:
  - **종횡비 왜곡 (`game/scripts/minimap.gd:101-103`)**: 미니맵 `chart`는 정사각형(`106×106` / `145×145`, `1:1`)인데 `_view_rect_local()`이 필드에서 `span = (112.0, 112.0 * 448/512 = 98.0)`(`8:7`), 마을에서 `_bounds = (28.0, 22.0)`(`14:11`)을 반환해 **필드 세로 `14.3%`, 마을 세로 `27.3%` 수직 신장** 발생(`tasks/volume_up_060.md:165` "필드 `112m` 정사각 추적" 불일치).
  - **`text_scale` 미적용 (`game/scripts/minimap.gd:10, 165, 168-171`)**: `hud.gd:365`가 `minimap.text_scale`을 전달하지만 `_draw()`에서 미사용 — `"북"` 및 `"%d%% [%s]"`가 `150%` 배율에서도 `10px` 고정(`designs.md:112` 보조 라벨 최소 `12px`, `art/review/v060_phase2_minimap_hud.png` 우측 육안 확인).
  - **축하 배너·POI 겹침 (`game/scripts/hud.gd:683-690`, `game/scripts/guardian_poi.gd:43-48`)**: Godot `4.7.2` 9조합 실측 시 `800×600 · 150%`에서 보스전 중 레벨업 축하 배너(`x:[100,700], y:[111,244]`)가 `CornerMinimap`(`x:[666,782], y:[199,315]`)과 **`34.4×44.6px` 겹침**. 또한 `guardian_poi.gd:44-48`은 우측 가장자리 화살표 클램프 시 미니맵 영역을 고려하지 않음.
- **Expected**: 필드 미니맵은 `Vector2(112.0, 112.0)` 정사각 추적(마을은 비율 유지 패딩 또는 정사각 크롭), 미니맵 라벨은 `text_scale`을 반영(`11~14px`, 배지 폭 클램프 포함), 9조합 전체에서 축하 배너·`GuardianPoi`가 미니맵과 겹치지 않아야 한다.
- **Actual**: 필드 `14.3%`/마을 `27.3%` 세로 왜곡, `10px` 고정, `800×600·150%` 축하 배너 `34.4×44.6px` 겹침.
- **Impact**: 미니맵 거리·각도 인지 왜곡, 고배율 접근성 저하, 소형 창 이벤트 배너 부분 겹침.
- **Suggested Fix**: `minimap.gd:103` `span := Vector2(FIELD_WINDOW_M, FIELD_WINDOW_M)`(마을은 `aspect` 정사각 패딩), 라벨 폰트 `clampi(roundi(10 * text_scale), 10, 14)` + 배지 폭 `chart.size.x - 4` 클램프, `hud.gd:683` `half_w` 계산 및 `guardian_poi.gd:44-48` 클램프에 미니맵 좌측 여유 반영.
- **Re-audit Method**: 필드 `_view_rect_local().size == Vector2(112, 112)`, `150%` 미니맵 라벨 `>= 12px`, 9조합 축하 배너↔미니맵 겹침 0건 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#63` `PMU-P2-006`) 발굴, `p1-verifier` (`#68`) 확정. `XPF-F009` 연계.

---

#### [DBG-F063] `world_test.gd:380-396` (`DBG-F056` 회귀 테스트) 과대 박스(`4.2×2.2×4.2m`)의 인접 슬롯 1(`3.18m`) 간섭으로 30/30(100%) False-Green

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: 세트피스 슬롯 2 충돌체 회귀 테스트 (`game/tests/world_test.gd:380-396`, `game/scripts/world/fields.gd:753-756, 808-809`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `DBG-F056`의 제품 코드 수정(`fields.gd:809`) 자체는 전 6지역 30/30 정상 반영되었으나, 이를 회귀 방어하기 위해 추가된 `world_test.gd:380-396`의 `4.2×2.2×4.2m` 박스 질의가 `3.18m` 거리의 인접 주 프롭(`biome_prop(1)`) 충돌체와 항상 겹쳐, 슬롯 2 충돌체가 완전히 제거되어도 30/30 전부 통과하는 False-Green 상태다.
- **Evidence**:
  - `game/scripts/world/fields.gd:753, 808-809`: `off1 = Vector3(2.8, 0, 1.5)` → 슬롯 2(`p1 = base + off1`)와 슬롯 1(`base`, `with_solid=true`)의 중심 거리는 전 6지역 **`3.18m`** 고정.
  - `game/tests/world_test.gd:384-396`: `box.size = Vector3(4.2, 2.2, 4.2)`(반폭 `2.1m`, 대각 `2.97m`)로 `state.intersect_shape(bq, 4)` 비공백 여부만 검사(충돌 주체 식별 없음).
  - Godot `4.7.2` 독립 결함 주입 실측(`world-terrain` `#64`, 전 6지역 30개 슬롯 2 세트피스의 실제 `CollisionShape3D` 35개를 메모리상 `disabled = true` 처리 후 `world_test.gd:384-396` 동일 쿼리 실행):
    - **R0** (`prop_forest_giant_shroom`): `5/5` False-Green (인접 `prop_forest_stone_wall` `d=3.11m` 히트)
    - **R1** (`prop_desert_pots`): `5/5` False-Green (인접 `prop_desert_obelisk` `d=1.99~3.18m` 히트)
    - **R2** (`prop_grave_crypt`): `5/5` False-Green (인접 `prop_grave_chapel_ruin` `d=2.06m` 히트)
    - **R3** (`prop_swamp_mangrove`): `5/5` False-Green (인접 `prop_swamp_jetty` `d=3.20m` 히트)
    - **R4** (`prop_snow_ice_arch`, 10개 기둥 비활성화): `5/5` False-Green (인접 `prop_snow_cabin_ruin` `d=3.42m` 히트)
    - **R5** (`prop_volcano_lava_rock`): `5/5` False-Green (인접 `prop_volcano_forge_ruin` `d=3.18m` 히트)
    - 합계: **`30/30 (100%)` False-Green** — `fields.gd:809`를 `false`로 되돌려도 테스트가 실패하지 않음.
- **Expected**: `fields.gd:809`의 `with_solid`가 `false`로 회귀할 경우 `world_test.gd`가 즉시 실패해야 한다.
- **Actual**: 슬롯 2 충돌체를 전부 비활성화해도 인접 슬롯 1 충돌체(및 경사 지형) 히트로 `slot2_missing == 0`이 유지된다.
- **Impact**: 현재 제품 코드는 정상(`strict_node=30/30, strict_phys=30/30`)이나, 향후 `fields.gd` 변경 시 `DBG-F056` 회귀를 자동 QA가 탐지하지 못한다.
- **Suggested Fix**: `world_test.gd:380-396`에서 반환된 `collider`의 `shape_find_owner`/`shape_owner_get_owner`로 `CollisionShape3D`를 조회해 (a) 로컬 XZ 중심이 `sp.pos` 반경 `< 1.8m` 이내이고 (b) `BoxShape3D.size`가 `BIOME_COLLIDERS[slot2_slug][0][1] * 1.05`와 일치(오차 `< 0.05m`, 아치는 `2`개 기둥 모두 확인)하는지 검증하거나, `biome_prop()` 충돌체 생성 시 `set_meta("prop_slug", slug)`를 기록해 `slug` 일치 히트만 인정하도록 수정한다.
- **Re-audit Method**: 수정된 단언에 대해 전 6지역 정상 통과 확인 + R0~R5 슬롯 2 `CollisionShape3D` 비활성화 주입 시 `30/30` 실패 탐지 확인.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#64` `WT-P2-002`) 발굴, `p1-verifier` (`#68`) 확정. Part A `DBG-F056`의 제품 수정은 `Resolved`로 종결하고 테스트 결함만 본 항목으로 분리.

---

#### [DBG-F064] `AreaMap.chart_texture()` 1회 동기 CPU 베이크 `575~1,204ms` 메인 스레드 블로킹 및 Phase 3 실내 `_charts` 캐시 키 충돌·`FORMAT_L8` 예방

- **Pass**: Debug
- **Pattern**: `DBG-002` / `ARCH-001`
- **Area**: 카르토그래피 캐시 성능·키 설계 (`game/scripts/area_map.gd:29, 443-448, 467, 660, 685`, `game/scripts/world/terrain.gd:33, 36`)
- **Severity**: `Info`
- **Status**: `Deferred to Later Phase` *(Phase 3 실내 캐시 키 보강 · Phase 6 베이크 최적화)*
- **Summary**: `AreaMap.chart_texture()` 2회차 캐시 적중은 `0.017~0.026ms`로 매우 빠르나 1회차 동기 CPU 베이크가 `575~1,204ms` 소요되어 최초 진입 지연에 합산되며, `_charts` 캐시 키가 `(region, bounds.size, target_size)`만 검사해 Phase 3 실내 8곳 추가 시 동일 크기 실내 간 캐시 충돌 소지가 있다.
- **Evidence**:
  - Godot `4.7.2` 실측 1회차(cold) 베이크:
    - `props-map-ui` (`#63`): 마을 `R-1` `575.5ms`, 필드 `R0` `898.0ms` / `R1` `960.1ms` / `R2` `1,018.8ms` / `R3` `1,095.7ms` / `R4` `1,052.7ms` / `R5` `1,204.0ms` (2회차 warm `0.018~0.026ms`, `same_ref=true`).
    - `p1-verifier` (`#68`): 필드 `1,007.85ms`, 마을 `601.34ms` (warm `0.021ms`/`0.017ms`, `same_tex=true`).
    - `world.build()`(`1.5~2.7s`)와 합산 시 최초 지역 진입 메인 스레드 정지가 `~2.5~3.9s`에 달함.
  - `game/scripts/area_map.gd:447`: `_charts` 캐시 키가 `(region, bounds.size, target_size)`만 비교하므로 Phase 3에서 `region == -1` 실내 8곳 평면도가 동일 `bounds.size`를 쓰면 캐시 충돌 위험이 있음. 또한 `467, 660`행은 `mask`가 1바이트 `FORMAT_L8`임을 암묵 가정함(`terrain.gd:33, 36`에서 현시점 충족).
- **Expected**: Phase 3 실내 도입 전 `_charts` 캐시 키에 스테이지/실내 ID(예: `data.get("chart_id", region)`)를 포함하고 `mask.get_format() != Image.FORMAT_L8` 방어를 두며, Phase 6에서 베이크 비용 최적화(또는 전환 화면 연동)를 검토한다.
- **Actual**: 현 Phase 2 결정론적 필드 6종 + 마을 1종에서는 캐시 충돌 없이 동작하며 1회성 진입 지연만 존재한다.
- **Impact**: Phase 2 즉시 차단 사유 없음(`Info`).
- **Suggested Fix**: Phase 3 진입 시 `_charts` 키에 `chart_id`를 포함하고 `FORMAT_L8` 가드를 추가하며, Phase 6 성능 게이트(`DBG-F054`)에서 베이크 비용 최적화를 함께 검토한다.
- **Re-audit Method**: Phase 3 실내 8곳 전환 시 캐시 충돌 0건, Phase 6 로딩/성능 프로파일링 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#63` `PMU-P2-007`) 발굴, `p1-verifier` (`#68`) 독립 계측 및 확정.

---

## 5. Pass 3: Security

### 5.1 검증된 Phase 2 정상 보안 · Save Schema v4 · 입력 경계 불변식

Godot `4.7.2 --headless` 독립 프로브(`AUDIT_PROBE2 checks=43 failures=0`, `p1-verifier` 교차 프로브, Windows 패키지 스모크)로 아래 Phase 2 핵심 보안 불변식이 모두 정상 작동함을 확인했습니다.

1. **`"map_waypoint_travel"` & `"waypoint_travel"` 실행 경계 (`main.gd:239-286, 380-458`, `session.gd:29-45`, `player.gd:221-240`)**:
   - 기존 `"waypoint_travel"`(`SEC-F006` 표석 근접 계약) 100% 보존 확인(표석 이탈 원격 호출 거부, 근접 활성 이동·도착 FoW 개방·`_session_fog` 동기화 정상).
   - `"map_waypoint_travel"` 거부 매트릭스 전수 차단: 비-지도 패널(`""`/`"inventory"`/`"waypoint"`/`"pause"`/`"settings"`), 마을(`region == -1`), 비문자열/빈/타지역/미존재 ID 6종(`null`/`123`/`""`/`"999:wp_west"`/`"1:wp_entry"`/`"0:nonexistent"`), 비활성 표석(`wp_north`), 자기 표석(`wp_west`), 사망(`player.hp <= 0`), 전투 직후(`player.combat_recent()`), `combat_lock > 0`, 추격 적(`pursuing_hero == true`), 적 공격 장판/예고(`hostile_attack_areas`), `error_layer` 활성 상태에서 이동 **0건**.
   - 투사체·적 시전 우회 불가 확인: 최장 비행 플레이어 투사체(`combat_moves.gd:39` `furnace_blower` `1.10s`)도 발사 시 `player._start_move`(`player.gd:562-563`)가 `mark_combat()`(`5.0s`)을 강제하므로 비행 중 비전투 판정 불가; 시전 중 적은 `enemy.gd:176-179, 249`로 `pursuing_hero == true` 유지.
   - 유효 지도 이동 시 `player.interrupt_action()`으로 `_move == ""` · `collision_mask == 5` · `_dodge_safe == false` 복원, 도착 FoW 개방 및 `nearby_waypoint` 즉시 동기화 확인.
2. **Save Schema v4 무손실 및 `_session_fog` 격리 (`main.gd:40, 119, 181-186, 488`, `slot_store.gd` 무변경)**:
   - `game/scripts/slot_store.gd`는 `git diff HEAD` **0줄**(Schema v4 검증·직렬화 무변경). FoW 개방·지도 이동·귀환 후 디스크 `slot-v4-*.sav` 검사 결과 `schema == 4`, `routes.size() == 30`, `fog_of_war`·`waypoints` 키 **0건**, `SlotStore.load_slot()` 정상 통과.
   - 슬롯 전환(`_load_slot(2, ...)`) 및 타이틀 복귀(`_leave_for_title()`, `session.act("return")` 성공 시)에서 `_session_fog.clear()` 동작으로 슬롯 간 안개 누수 **0건** 확인.
3. **`minimap`(`KEY_N`) 입력·설정 방어 및 배포 패키지 경계 (`main.gd:88-108, 314-353`, `hud_settings.gd:4-42, 72-91`)**:
   - `TitleScreen`(`hud.visible == false`), `LineEdit`(`CatalogSearch`) 포커스, 모달 열림, `player.hp <= 0`, `error_layer` 활성 상태에서 `KEY_N` 입력 미토글 확인.
   - 손상 `interface.cfg`(`show_minimap="not_a_bool"`) 로드 시 `saved is bool` 타입 가드로 기본값 `true` 폴백, `remap("minimap", LMB / SPACE)` → `"key_reserved"` 차단 및 파일 직접 변조 무시 확인.
   - Windows 배포 패키지 `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`pin.svg` 포함, `.mcp/` 및 `tests/` 미포함) 확인.

### 5.2 Pass 3 신규 Findings (2건: `SEC-F009` ~ `SEC-F010` — Minor 2)

#### [SEC-F009] `fog_of_war.gd:57-91` `reveal_circle()` `NAN`/`INF` 입력 미검증 상태 오염 및 `is_revealed()`/`_fog_revealed_local()` 비유한 가드 누락

- **Pass**: Security
- **Pattern**: `SEC-002` / `DBG-001`
- **Area**: FoW 좌표·반경 입력 경계 방어 (`game/scripts/world/fog_of_war.gd:57-91`, `game/scripts/area_map.gd:243-252`, `game/tests/fog_of_war_test.gd:19-48`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `FogOfWar.reveal_circle()`이 `local_pos.is_finite()` 및 `is_finite(radius)`를 검증하지 않아 `NAN`/`+INF` 입력 시 `clampi(floori(...), 0, GRID_W-1)`가 `0`으로 클램프되고 거리 비교(`> r_sq`)가 `false`로 통과하면서 실제 비트셋(`bits`)·`revealed_count`·`version`이 무단 오염된다.
- **Evidence**:
  - `game/scripts/world/fog_of_war.gd:64`: `if radius <= 0.0: return 0`만 검사해 `NAN`과 `+INF`를 그대로 통과시킴.
  - `game/scripts/world/fog_of_war.gd:68-87`: Godot `4.7.2` x86_64에서 `floori(NAN) == floori(INF) == INT64_MIN`이며 `clampi(..., 0, 63)`가 이를 유효 인덱스 `0`으로 변환하고, `80`행 `dx * dx + dz * dz > r_sq`가 `NAN`/`INF`에서 `false`가 되어 비트를 강제 설정.
  - Godot `4.7.2` 독립 실측(`world-terrain` `#64` + `p1-verifier` `#68` 교차 확인):
    - `reveal_circle(Vector2(NAN, 0.0), 34.0)` → **`added=10, count=10, ver=1→2`** 오염
    - `reveal_circle(Vector2(0.0, NAN), 34.0)` → **`added=10, count=10, ver=1→2`** 오염
    - `reveal_circle(Vector2(NAN, NAN), 34.0)` → **`added=1, count=1, ver=1→2, cell(0,0)=true`** 오염
    - `reveal_circle(Vector2(0.0, 0.0), NAN)` → **`added=1, count=1, ver=1→2, cell(0,0)=true`** 오염
    - `reveal_circle(Vector2(0.0, 0.0), INF)` → **`added=1, count=1, ver=1→2, cell(0,0)=true`** 오염
  - 추가 관찰: `is_revealed()`(`fog_of_war.gd:58-60`)와 `area_map.gd:247-250` `_fog_revealed_local()`은 현재 x86_64에서 `floori(NAN) < 0` 덕분에 우연히 `false`를 반환하나, 명시적 `is_finite()` 가드가 없어 타 아키텍처(예: ARM64 `0`)에 취약하며 `fog_of_war_test.gd`에 `NAN`/`INF`/음수 반경/변조 격리 테스트가 없음.
- **Expected**: 비유한(`NAN`, `±INF`) 좌표 또는 반경이 전달되면 상태를 일절 변경하지 않고 `reveal_circle()`은 `0`, `is_revealed()`/`_fog_revealed_local()`은 `false`를 반환해야 한다(`SEC-F008` 월드 질의 방어 기준 일관성).
- **Actual**: `NAN`/`+INF` 입력이 1~10개 셀을 무단 개방하고 `revealed_count`와 `version`을 증가시킨다.
- **Impact**: 일반 플레이 경로에서는 유한 좌표만 전달되나, 물리/텔레포트 이상 또는 향후 Phase 4 스킬·세이브 연동 시 비유한 값이 유입되면 FoW 비트셋과 탐험률이 조용히 오염된다.
- **Suggested Fix**: `fog_of_war.gd:64`에 `if not local_pos.is_finite() or not is_finite(radius) or radius <= 0.0: return 0`, `fog_of_war.gd:58` 및 `area_map.gd:247`에 `if not local_pos.is_finite(): return false`를 추가하고, `game/tests/fog_of_war_test.gd`에 `NAN`/`±INF`/음수 반경/배열 변조 격리 단위 테스트를 추가한다.
- **Re-audit Method**: 상기 5종 `NAN`/`INF` 케이스 전원 `added == 0`, `revealed_count == 0`, `version` 불변 및 확장된 `fog_of_war_test.gd` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#64` `WT-P2-003` + `p1-verifier` `#68` 독립 재현 확정).

---

#### [SEC-F010] `main.gd:275-286` `_service_context()`의 `error_layer` 가드 누락(`can_map_travel() == true`) 및 `audit_regression_test.gd:103` `UI_ACTIONS` `minimap`/`use_potion` 회귀 누락

- **Pass**: Security
- **Pattern**: `SEC-004` / `TEST-001`
- **Area**: 서비스 컨텍스트 단일 진실 공급원 및 입력 경계 회귀 테스트 (`game/scripts/main.gd:275-286, 315, 380-382`, `game/scripts/session.gd:38-45`, `game/tests/audit_regression_test.gd:94-105`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `_command()`(`main.gd:381`)와 `_unhandled_input()`(`main.gd:315`)은 `is_instance_valid(error_layer)`를 차단하지만, `_service_context()`(`main.gd:276`)가 이 조건을 누락해 저장 오류 재시도 모달(`error_layer`) 활성 중에도 `session.can_map_travel()`이 `true`를 반환한다. 또한 `audit_regression_test.gd:103`이 하드코딩 배열 4종만 검사해 `Preferences.UI_ACTIONS`의 `"minimap"`·`"use_potion"` LMB/`Space` 차단 회귀가 누락되어 있다.
- **Evidence**:
  - `game/scripts/main.gd:275-286`: `276`행은 `transitioning or shutting_down`만 검사하고 `is_instance_valid(error_layer)`가 빠져 있어, 필드(Region 0)에서 `error_layer` 활성 중 `hud.active == "map"`일 때 Godot `4.7.2` 실측 **`PROBE_ERROR_LAYER_IN_FIELD can_map_travel=true`** 반환(`session.service_at(...)`도 동일). *(단, `381`행과 `315`행이 실제 실행·입력을 차단하므로 현시점 악용은 불가.)*
  - `game/tests/audit_regression_test.gd:103`: `_check_ui_keybind_guards()`가 `for action in ["interact", "inventory", "skills", "map"]:`만 순회해 `Preferences.UI_ACTIONS`에 포함된 `"use_potion"`과 신규 `"minimap"`의 LMB/`Space` 차단 회귀 검증이 누락됨(제품 코드 `hud_settings.gd:5, 32, 37, 78, 84` 자체는 정상 차단 실측 완료).
- **Expected**: `_service_context()`가 `error_layer` 활성 시에도 빈 컨텍스트 `{}`를 반환해 `session.can_map_travel()`/`service_at()` 단일 진실 공급원을 유지하고, `audit_regression_test.gd`가 `Preferences.UI_ACTIONS` 전체(6종)를 회귀 검증해야 한다.
- **Actual**: `error_layer` 활성 중 `session.can_map_travel() == true` 반환; `audit_regression_test.gd`에서 `minimap`/`use_potion` 미검증.
- **Impact**: 현시점 `_command` `381`행이 실행을 막아 즉시 악용 불가하나, 향후 `can_map_travel()`/`service_at()`를 직접 참조하는 UI·서비스 확장 시 방어 불일치 위험 및 회귀 탐지 공백이 남는다.
- **Suggested Fix**: `game/scripts/main.gd:276` 조건에 `or is_instance_valid(error_layer)`를 추가하고, `game/tests/audit_regression_test.gd:103`을 `for action in Preferences.UI_ACTIONS:`로 변경하며 `DBG-F060` 회귀 단언을 함께 추가한다.
- **Re-audit Method**: `error_layer` 활성 중 `session.can_map_travel() == false` 및 `session.service_at("waypoint") == false` 확인, `audit_regression_test.gd`가 `UI_ACTIONS` 6종 전원 LMB/`Space` 차단을 통과하는지 확인한다.
- **Owner**: Coder
- **Notes**: `session-spec` (`#65` `SS-P2-002`) 발굴, `p1-verifier` (`#68`) 확정. `XPF-F010` 연계.

---

## 6. Cross-Pass Conflicts

### [XPF-F009] 미니맵 41/41 QA·시각 캡처 통과 주장 vs 실플레이 마을→필드 전환 `41.3~76.0px` 겹침·숨김 10Hz/베이크 누수·실시간 `build_image()` `7.96~24.00ms` 프레임 스파이크 충돌

- **Pass**: Cross-Pass
- **Pattern**: `IMP-003` / `DBG-001` / `PERF-001` / `TEST-001`
- **Area**: 코너 미니맵 HUD 통합·실시간 FoW 렌더링·회귀 테스트 실효성 (`game/scripts/hud.gd:182-203, 375-405`, `game/scripts/minimap.gd:82-112, 163-171`, `game/scripts/world/fog_of_war.gd:98-126`, `tests/minimap_fow.gd:63-84`, `tasks/volume_up_060.md:163-174`)
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `DBG-F057`, `DBG-F059`, `DBG-F062`, `IMP-F036`
- **Summary**: Pass 1 관점에서 코너 미니맵·FoW 기능은 구현 완료되어 `tests/minimap_fow.gd`(23 checks) 포함 41/41 QA와 `v060_phase2_minimap_hud.png` 캡처를 통과했으나, Pass 2 독립 실플레이 전환·성능 프로파일링에서 매 출격 시 위치 패널 가림(`41.3~76.0px`), 숨김 상태 10Hz/1초 베이크 누수, 이동 중 초당 ~1.85회 `7.96~24.00ms` 메인 스레드 프레임 스파이크가 확인되어 게이트 통과(`PASS`)와 충돌한다.
- **Conflict**:
  - **Implementation Pass**: `minimap.gd`와 `fog_of_war.gd`가 구현되어 공식 QA 41/41 및 정적 캡처(`v060_phase2_minimap_hud.png`)가 통과했다(`tasks/volume_up_060.md:172-174`).
  - **Debug / Engineering Pass**: 그러나 `tests/minimap_fow.gd:78`이 수동 `_apply_settings()` 호출 후에만 좌표를 검사해 실제 마을→필드 전환 시 `41.3~76.0px` 겹침(`DBG-F057`)을 놓쳤고, `show_minimap=false`에서도 10Hz 갱신·1초대 베이크가 돌며(`DBG-F057`), 미탐험 이동 중 `FogOfWar.build_image()`가 유휴 `7.96ms`(p95 `8.47ms`)·부하 `18.04ms`(p95 `24.00ms`) 프레임 스파이크를 유발한다(`DBG-F059`). 또한 종횡비 왜곡·`10px` 고정·`800×600·150%` 배너 겹침(`DBG-F062`)과 `_session_fog` 수명 문서 불명확(`IMP-F036`)이 동반된다.
- **Evidence**: `hud.gd:182-203, 375-405` 4조합 겹침 `41.3~76.0px` 및 `show_minimap=false` `1,012.18ms` 베이크 실측(`#63`, `#65`, `#68`); `fog_of_war.gd:98-126` 유휴 20회 `7.96ms`/p95 `8.47ms`(`#68`) 및 부하 30회 `18.04ms`/p95 `24.00ms`(`#64`); `minimap.gd:101-103, 165` 왜곡 및 `10px` 고정(`#63`).
- **Expected**: 공식 QA·캡처 통과가 실제 플레이 전환 상태의 HUD 비중첩, 숨김 상태 무작업, 60fps 예산 내 실시간 FoW 갱신(`증분 < 0.5ms`)과 일치해야 한다.
- **Actual**: 테스트 사전 조건(`_apply_settings()`)과 비부하 단발 실행이 실플레이 HUD 겹침·숨김 누수·실시간 스파이크를 은폐하고 있다.
- **Impact**: Phase 2 완료로 통과시킬 경우 모든 플레이어가 출격 시 HUD 겹침과 이동 중 주기적 끊김을 겪는다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 Debug Pass의 실플레이·성능 결함이 Implementation Pass의 기능 존재·QA 통과보다 우선한다. **`DBG-F057`, `DBG-F059` 시정 전까지 게이트 `HOLD`**를 유지한다.
- **Gate Impact**: **`HOLD`** (Phase 2 통과 및 Phase 3 진입 차단).
- **Required Fix Before PASS**: `DBG-F057`(전환 `_layout()` 호출 + `sync_minimap()` 선행 게이트 + `tests/minimap_fow.gd` 실전환 회귀), `DBG-F059`(RGBA8 버퍼 + dirty 영역 증분 갱신 `< 0.5ms`), 권장 연계 `DBG-F062`·`IMP-F036` 시정.
- **Suggested Fix**: Section 4.2의 `DBG-F057`, `DBG-F059`, `DBG-F062` 및 Section 3의 `IMP-F036` 수정안을 적용한다.
- **Re-audit Method**: `_apply_settings()` 미호출 실전환 4조합 비중첩, `show_minimap=false` 미베이크, 유휴 30회 증분 `< 0.5ms` 벤치마크 및 공식 QA 전수 재실행 확인.
- **Owner**: Coder
- **Notes**: `p1-verifier` (`#68`) 종합 확정. 활성 `HOLD`.

---

### [XPF-F010] 지도 줌/패닝·클릭 이동·`KEY_N` 완료 주장 vs 확대 마을 범례 침범·필드 화면 밖 오클릭/나침반 겹침·구 설정 `KEY_N` 충돌/`reset()` 불능 충돌

- **Pass**: Cross-Pass
- **Pattern**: `IMP-001` / `DBG-001` / `SEC-004` / `UI-001`
- **Area**: 지도 확대 렌더링·클릭 빠른 이동·단축키 설정 마이그레이션 및 입력 경계 (`game/scripts/area_map.gd:299-313, 704-705, 791-876, 1002-1064, 1215-1217`, `game/scripts/hud.gd:512-543`, `game/scripts/hud_settings.gd:10, 15-17, 43-46, 93-98`, `game/scripts/main.gd:275-286`)
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `DBG-F058`, `DBG-F060`, `DBG-F061`, `IMP-F033`, `IMP-F034`, `SEC-F010`
- **Summary**: Pass 1 관점에서 줌/패닝·클릭 이동·툴바·`KEY_N` 토글이 구현되어 `tests/area_map.gd`와 `tests/minimap_fow.gd`를 통과하고 `map_waypoint_travel`의 Pass 3 거부 매트릭스도 통과했으나, Pass 2/Pass 3 경계 검증에서 확대 시 마을 범례 침범(`+386.9px`)·화면 밖 웨이포인트 오클릭 이동·나침반 겹침(`DBG-F058`)과 v0.5.0 `interface.cfg` `KEY_N` 이중 바인딩·타이틀 복귀 후 `reset()` 불능(`DBG-F060`)이 확인되어 게이트 통과와 충돌한다.
- **Conflict**:
  - **Implementation / Security Core Pass**: `area_map.gd` 줌/패닝·필터·`map_waypoint_travel` 보안 거부 매트릭스(비전투/허용 목록/패널 가드)와 `KEY_N` 모달/LineEdit 방어가 구현되어 공식 QA 41/41을 통과했다.
  - **Debug / Input Boundary Pass**: 그러나 (1) 확대 뷰포트에서 마을 건물이 범례를 `+386.9px` 덮고, 필드 화면 밖 웨이포인트 3/3이 테두리에 클램프되어 나침반과 겹친 채 `waypoint_at()` 히트를 반환해 의도치 않은 순간이동을 유발하며(`DBG-F058`), (2) 구 `interface.cfg` 업그레이드 시 `KEY_N` 충돌 해소가 누락되어 전투 입력과 미니맵 토글이 동시 발화하거나 `minimap` 키가 불능화되고 타이틀 복귀 후 `prefs.reset()`이 영구 먹통이 된다(`DBG-F060`). 추가로 마을 축척 `46.9%` 오차·`탐방로` 54/54 겹침(`DBG-F061`), 툴바 `38px`/i18n(`IMP-F033`, `IMP-F034`), `_service_context()` `error_layer`·`UI_ACTIONS` 테스트 누락(`SEC-F010`)이 동반된다.
- **Evidence**: `Town 2.0x/3.0x` `+193.5~386.9px` 돌출 및 `Field 2.2x` `off_wp_clamped=3`/`off_wp_clickable="0:wp_north"`/`v060_phase2_map_zoomed.png` 육안 확인(`#63`, `#68`); `dodge=78 minimap=78 collision=true` 및 `after_reload_reset=66 expected=78`(`#65`, `#68`).
- **Expected**: 확대 뷰포트에서는 `chart` 내부 요소만 클리핑·표시·클릭 가능해야 하며, v0.5.0 업그레이드 사용자의 기존 키와 타이틀 복귀 후 `reset()` 계약이 무결하게 보존되어야 한다.
- **Actual**: 확대 시 시각 침범·오클릭 텔레포트가 가능하며, 구 설정 업그레이드 및 타이틀 복귀 후 입력 설정 계약이 깨진다.
- **Impact**: Phase 2 핵심 조작(지도 확대·클릭 이동·`KEY_N` 설정)에서 오조작 순간이동, 범례 가독성 파손, 전투 중 미니맵 점멸 및 키 초기화 불능이 발생한다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 Debug 및 입력 경계 결함이 우선한다. **`DBG-F058`, `DBG-F060` 시정 전까지 게이트 `HOLD`**를 유지한다.
- **Gate Impact**: **`HOLD`** (Phase 2 통과 및 Phase 3 진입 차단).
- **Required Fix Before PASS**: `DBG-F058`(마을 건물 `chart` 클리핑 + 필드 화면 밖 마커/웨이포인트 컬링·`waypoint_at` 제한), `DBG-F060`(`_keep_shortcut_free("minimap", ...)` + `static _boot_defaults`), 권장 연계 `DBG-F061`·`IMP-F033`·`IMP-F034`·`SEC-F010` 시정.
- **Suggested Fix**: Section 4.2의 `DBG-F058`, `DBG-F060`, `DBG-F061`, Section 3의 `IMP-F033`, `IMP-F034`, Section 5.2의 `SEC-F010` 수정안을 적용한다.
- **Re-audit Method**: `Town 2.0x~3.0x` 돌출 0건, `Field 2.2x` 화면 밖 `waypoint_at() == ""`·나침반 겹침 0건, 구 `KEY_N` 충돌 0건 및 타이틀 복귀 후 `reset() == KEY_N` 자동 회귀 테스트 + `v060_phase2_map_zoomed.png` 재캡처 육안 확인.
- **Owner**: Coder
- **Notes**: `p1-verifier` (`#68`) 종합 확정. 활성 `HOLD`.

---

## 7. Required Fixes Before PASS

### 7.1 P0 차단 항목 (Phase 2 `PASS` 및 Phase 3 진입 전 필수 시정 — Major 4건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P0-1** | **`DBG-F057`** *(연계: `XPF-F009`)* | Debug (`DBG-001`/`UI-001`/`TEST-001`) | `game/scripts/hud.gd:182-203, 271-287, 375-405`, `tests/minimap_fow.gd:63-84` | `hud.refresh()`에서 `previous_region != region` 시 `_layout()` 호출; `sync_minimap()`에서 `show` 판정 선행 게이트(`not show` 시 `update_state()`·베이크 건너뜀, ON/모달 닫힘 시 즉시 1회 동기화); `tests/minimap_fow.gd`에 `_apply_settings()` 미호출 실전환 비중첩 및 숨김 미베이크 회귀 단언 추가 |
| **P0-2** | **`DBG-F058`** *(연계: `XPF-F010`)* | Debug (`DBG-001`/`UI-001`) | `game/scripts/area_map.gd:299-313, 704-705, 791-876, 1051-1064`, `tests/area_map.gd` | `_draw_footprints(chart)` 폴리곤 `chart` 클리핑(`Geometry2D.intersect_polygons` 또는 베이크 통합); `_compute_overlay_layout()`에서 `points`/`landmarks`/`caches`/`waypoints` 화면 밖 컬링(`chart.grow(6.0).has_point(raw)`) + `waypoint_at()` `chart.has_point(raw_pos)` 검증; `v060_phase2_map_zoomed.png` 재캡처 |
| **P0-3** | **`DBG-F059`** *(연계: `XPF-F009`)* | Debug (`PERF-001`/`DBG-002`) | `game/scripts/world/fog_of_war.gd:98-126`, `game/scripts/minimap.gd:82-92`, `game/scripts/world.gd`, `game/tests/fog_of_war_test.gd` | `tone` 테이블 `static` 사전 계산 + RGBA8 `PackedByteArray` 직접 기록 + dirty 사각형(`[min_x-1..max_x+1, min_z-1..max_z+1]`) 증분 갱신(`world.fog` 직접 재사용)으로 실시간 갱신 `< 0.5ms`·최초 빌드 `< 2.0ms` 달성 |
| **P0-4** | **`DBG-F060`** *(연계: `XPF-F010`)* | Debug (`DBG-001`/`SEC-004`) | `game/scripts/hud_settings.gd:10, 15-17, 43-46, 93-98`, `game/tests/audit_regression_test.gd` | `_keep_shortcut_free("minimap", [KEY_B, ...])` 추가로 구 `interface.cfg` `KEY_N` 충돌 해소; `static var _boot_defaults` 도입으로 타이틀 복귀 후에도 `prefs.reset()`이 `project.godot` 원 기본값 15종 복원 보장 |

### 7.2 P1 권장 항목 (Phase 2 Re-audit #1 동시 일괄 정비 권장 — Minor 9건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`SEC-F009`** | Security (`SEC-002`/`DBG-001`) | `game/scripts/world/fog_of_war.gd:57-91`, `game/scripts/area_map.gd:243-252`, `game/tests/fog_of_war_test.gd` | `reveal_circle()`에 `is_finite()` 가드, `is_revealed()`/`_fog_revealed_local()`에 `local_pos.is_finite()` 가드 추가 + `NAN`/`±INF`/음수 반경/배열 변조 격리 단위 테스트 추가 |
| **P1-2** | **`SEC-F010`** | Security (`SEC-004`/`TEST-001`) | `game/scripts/main.gd:276`, `game/tests/audit_regression_test.gd:103` | `_service_context()`에 `or is_instance_valid(error_layer)` 추가; `audit_regression_test.gd:103`을 `Preferences.UI_ACTIONS` 6종 전수 순회로 교체 |
| **P1-3** | **`DBG-F063`** | Debug (`TEST-001`) | `game/tests/world_test.gd:380-396` *(및 선택 `fields.gd` 메타)* | `DBG-F056` 회귀 단언에서 인접 슬롯 1 간섭 배제(`CollisionShape3D` 중심 `< 1.8m` + `BIOME_COLLIDERS * 1.05` 크기 일치 또는 `prop_slug` 메타 검증) |
| **P1-4** | **`DBG-F061`** | Debug (`DBG-002`/`UI-001`) | `game/scripts/area_map.gd:1002-1029, 1215-1217` | 마을 축척 동적 후보 `[1.0, 2.0, 5.0, 10.0]` 적용(오차 `< 1%`), 범례 `탐방로` 선 `minf(16.0, icon_r * 2.4)` 단축, 8방위 나침반 대각 침 4개 추가 |
| **P1-5** | **`DBG-F062`** | Debug (`UI-001`/`IMP-001`) | `game/scripts/minimap.gd:10, 100-112, 163-171`, `game/scripts/hud.gd:683-690`, `game/scripts/guardian_poi.gd:43-48` | 필드 `112×112m` 정사각 추적(마을 비율 유지), `text_scale` 폰트(`10~14px`) 반영 및 배지 폭 클램프, `800×600·150%` 축하 배너·`GuardianPoi` 미니맵 회피 |
| **P1-6** | **`IMP-F033`** | Implementation (`I18N-001`) | `game/scripts/hud.gd:513-532, 543`, `game/data/hud_ko.tres:55`, `game/data/map_ko.tres` | 지도 툴바 한국어 리터럴 7건 `map_ko.tres` 외부화 및 `map_surface_hint` `%s` ← `S.binding("minimap")` 동적 치환 |
| **P1-7** | **`IMP-F034`** | Implementation (`IMP-001`/`UI-002`) | `game/scripts/hud.gd:256-261, 498-540`, `game/scripts/area_map.gd:1165-1218` | 툴바 버튼 `44px` 유지, 필터 OFF `font_color` 구분, `view_states["map"].filters` 저장/복원, 범례 비활성 감광 및 보물상자 범례 보강 |
| **P1-8** | **`IMP-F035`** | Implementation (`IMP-004`) | `tasks/volume_up_060.md:156` | 필드 베이크 해상도·순서를 실제 구현(`area_map.gd:461-521`) 및 `181`행과 일치(`256×224` 일괄 베이크 → `1024×896` 업스케일 → 수면/수관/비네팅) |
| **P1-9** | **`IMP-F036`** | Implementation (`IMP-004`) | `spec.md:11`, `designs.md:8-9, 62-71`, `tasks/volume_up_060.md:163`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18` | `spec.md:11` Phase 2 계약 보강 + 실내 평면도 `(Phase 3 통합)` 명시, 4개 문서 `_session_fog` 수명(동일 슬롯 실행 세션 유지) 정정, `designs.md` 입력 표 `N` 행 추가 |

---

## 8. Accepted Risks

### 8.1 Phase 2 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 처리한 신규 항목은 **0건**입니다.

### 8.2 구분 안내: `Deferred to Later Phase` 이월 추적 항목 (Accepted Risk 아님)

아래 항목은 위험 수용이 아니라 후속 Phase의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** (또는 예방 보강 이월) 항목입니다.

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F037`** *(신규)* | 7차 (Phase 2) | Info | **Phase 4** | `tasks/volume_up_060.md:142, 162` | `world.set_active_waypoints()` 24m FoW 개방 보강·`minimap.gd:83` `World` 인스턴스 ID 캐시 키·`fog_of_war.gd:123` `max_alpha` 정규화 — Phase 4 Save Schema v5 웨이포인트·FoW 영구 저장 연결 시 통합 검증 |
| **`DBG-F064`** *(신규)* | 7차 (Phase 2) | Info | **Phase 3 / Phase 6** | `tasks/volume_up_060.md:55, 76-78, 143` | `AreaMap.chart_texture()` cold `575~1,204ms` 베이크 최적화(Phase 6) 및 `_charts` 캐시 키 `chart_id` 추가·`FORMAT_L8` 가드(Phase 3 실내 8곳 평면도 도입 전 필수 적용) |
| `IMP-F031` *(기존)* | 5~6차 | Minor | **Phase 2~3** | `tasks/volume_up_060.md:141` | 비산림 바이옴 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`) 테마 분기 — Phase 2 보강 또는 Phase 3 폴리시 시 바이옴 시각 캡처 재검수 |
| `IMP-F032` *(기존)* | 5~6차 | Info | **Phase 4** | `tasks/volume_up_060.md:142`, `spec.md:8`, `designs.md:8`, `IMPLEMENTATION_SUMMARY.md:7-8`, `DESIGN_DECISIONS.md:14` | Phase 1 웨이포인트 원정 단위 비영속 운영·`world.set_active_waypoints()` 허용 목록 선반영(`SEC-F008`) 유지; Phase 4 Save Schema v5 영구 저장 연결 시 통합 검증 |
| `DBG-F054` *(기존)* | 5~6차 | Minor | **Phase 6** | `tasks/volume_up_060.md:76-78, 143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — Phase 6 성능 게이트 연계 |
| `DBG-F036` *(기존)* | 4~6차 | Major *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77, 143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(v0.6.0 최종 릴리스 전 필수 재측정) |
| `SEC-F007` *(기존 `Verified`)* | 5~6차 | Info | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8, 24` | 현시점 `.pck` 비혼입·54종 SVG `0 failures` 검증 유지; Phase 6 `*.blend,*.blend1` 방어 배제 및 `.pck` 55 GLB/`res://tests`/동적 SVG 스모크 확장 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`, `IMP-F027` Notes)은 `docs/audit/audit_report_4.md`~`6.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Needs Spec Clarification

### 활성 `Needs Spec Clarification` 항목: **0건**

- Phase 2 구현 요구사항(`tasks/volume_up_060.md` Section 2·6, `designs.md:21, 34, 112`, `AGENTS.md §8.1`)과 보안 경계(`map_waypoint_travel` vs `waypoint_travel`, Save Schema v4 무손실, `KEY_N` 설정 마이그레이션)의 의도와 수용 기준이 모두 명확하므로, 기획 질의가 필요한 불명확 항목은 **0건**입니다.
- 문서 간 용어·해상도 불일치(`IMP-F035`, `IMP-F036`) 역시 실제 구현과 복수 기준 문서의 의도가 일치하여 스펙 질의가 아닌 `Needs Fix`(문서 동기화)로 분류했습니다.

---

## 10. Re-audit Checklist

Phase 2 **Re-audit #1**에서 `PASS`로 전환하고 Phase 3에 진입하기 위해 아래 정량 게이트를 순서대로 검증합니다.

### 10.1 P0 차단 Major 4건 정량 재감사 게이트

- [ ] **`DBG-F057` 해소 확인**: 마을→필드 `_enter(0, 0)` 직후(`_apply_settings()` 미호출) `1280×720`/`800×600` × `100%`/`150%` 4조합 전원 `minimap.position.y >= location_bottom + 6px` 비중첩 및 필드→마을 귀환 후 정상 간격 확인; `show_minimap=false` 및 모달 열림 중 `AreaMap._charts` 미베이크·`minimap.update_state()` 미실행 확인 (`tests/minimap_fow.gd` 회귀 단언 포함).
- [ ] **`DBG-F058` 해소 확인**: `Town 2.0x`/`2.5x`/`3.0x`에서 건물 폴리곤 정점 `chart` 외곽 돌출 **0건**(범례 침범 `0px`); `Field 2.2x`에서 화면 밖 랜드마크·시설·보물함·웨이포인트 강제 클램프 **0건**, 나침반 장미 겹침 **0건**, 화면 밖 웨이포인트 `waypoint_at() == ""` 확인 (`tests/area_map.gd` 회귀 단언 + `art/review/v060_phase2_map_zoomed.png` 재캡처 육안 검수).
- [ ] **`DBG-F059` 해소 확인**: Godot `4.7.2` 유휴 CPU 30회 반복 벤치마크에서 FoW 증분 갱신 **`< 0.5ms`**(최초 전체 빌드 **`< 2.0ms`**) 달성 및 `game/tests/fog_of_war_test.gd`에서 기존 전체 빌드 대비 픽셀 알파/페더링 100% 동치 확인.
- [ ] **`DBG-F060` 해소 확인**: 구 v0.5.0 `interface.cfg`(`dodge=["key", KEY_N]`) 로드 시 `dodge == KEY_N` 보존 및 `minimap != KEY_N`(이중 바인딩 **0건**); `minimap`→`KEY_B` 저장 후 타이틀 복귀(`Preferences.new().start()`)→`prefs.reset()` 시 `minimap == KEY_N(78)` 복원(`ACTIONS` 15종 전원 원 기본값 복원, `audit_regression_test.gd` 회귀 단언 포함).

### 10.2 P1 권장 Minor 9건 정량 재감사 게이트

- [ ] **`SEC-F009`**: `FogOfWar.reveal_circle()` 5종 `NAN`/`INF` 입력(`Vector2(NAN,0)`, `Vector2(0,NAN)`, `Vector2(NAN,NAN)`, `radius=NAN`, `radius=INF`) 전원 `added == 0`·`revealed_count == 0`·`version` 불변, `is_revealed()`/`_fog_revealed_local()` `is_finite()` 가드 및 `fog_of_war_test.gd` 단위 테스트 통과.
- [ ] **`SEC-F010`**: `error_layer` 활성 중 `session.can_map_travel() == false`·`session.service_at("waypoint") == false` 및 `audit_regression_test.gd` `Preferences.UI_ACTIONS` 6종 전수 LMB/`Space` 차단 통과.
- [ ] **`DBG-F063`**: `world_test.gd:380-396` 수정 후 정상 빌드 통과 + R0~R5 슬롯 2 `CollisionShape3D` 비활성화 주입 시 `30/30` 실패 탐지 확인.
- [ ] **`DBG-F061`**: 마을 `1.0x~3.0x` 축척 막대 오차 `< 1%`, 54조합 범례 `탐방로` 선/글자 비중첩(`road_end_x + 2.0 <= icon_r * 3.0`), 8방위 나침반 대각 침 렌더 확인.
- [ ] **`DBG-F062`**: 미니맵 필드 `_view_rect_local().size == Vector2(112, 112)`(마을 비율 유지), `150%` 라벨 `>= 12px` 및 배지 폭 클램프, 9조합 축하 배너·`GuardianPoi`↔미니맵 겹침 **0건** 확인.
- [ ] **`IMP-F033`**: UI 스크립트 한국어 리터럴 하드코딩 **0건** 및 `minimap` 키를 `KEY_B`로 변경 시 `map_surface_hint`에 `"B:"` 동적 반영 확인.
- [ ] **`IMP-F034`**: `100%` 지도 툴바 버튼 7개 `size.y >= 44`, 필터 OFF `font_color != S.GOLD`, `M` 재오픈·리사이즈 후 필터 보존, 범례 비활성 감광 및 보물상자 범례 표시 확인.
- [ ] **`IMP-F035` / `IMP-F036`**: `tasks/volume_up_060.md:156, 163, 181`, `spec.md:11`, `designs.md:8-9, 62-71`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18`과 코드 1:1 정합 확인.

### 10.3 공식 빌드 · QA · 패키지 스모크 · 시각 캡처 최종 게이트

- [ ] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`**, 공식 QA **41/41+ PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root`, Windows 패키지 기동·생성·이어하기 PASS.
- [ ] Forward+ Vulkan 시각 캡처 재검수: `art/review/v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`, `map_forest.png`, `map_town.png` (나침반 비중첩, `탐방로` 비중첩, 8방위 나침반, `150%` 미니맵 라벨 가독성, 툴바 `44px`·i18n 확인).
- [ ] `XPF-F009`, `XPF-F010` 2건 모두 `Resolved` 전환 및 활성 Cross-Pass Conflicts **0건**.

---

## 11. Final Decision

### Final Decision: **`HOLD`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`** — 차단 Major 4건(`DBG-F057`~`060`)과 권장 Minor 9건 모두 원인이 국소 파일·함수 단위로 명확히 격리되어 있으며 구조적 재작성(`Rewrite Module`)이나 스펙 변경(`Revise Spec`) 없이 직접 시정 가능합니다.

#### Decision Rationale

1. **Part A Re-audit #2 완료 (`3/3 Resolved`)**: 직전 `audit_report_6.md`의 비차단 Known Issues 3건(`DBG-F055`, `DBG-F053`, `DBG-F056`)은 제품 수정과 그로브 메타 테스트 실효 검증까지 모두 종결되었습니다(신규 `DBG-F056` 테스트 단언의 인접 프롭 간섭은 별도 Minor `DBG-F063`으로 분리).
2. **Phase 2 차단 `Major` 4건 및 활성 Cross-Pass Conflicts 2건 잔존**: `AI_AUDIT_DOC_STANDARD.md` Section 9에 따라 `Major` Finding 4건(`DBG-F057` 미니맵 전환 겹침·숨김 누수, `DBG-F058` 확대 마을 범례 침범·필드 화면 밖 오클릭/나침반 겹침, `DBG-F059` `FogOfWar.build_image()` `7.96~24.00ms` 실시간 스파이크, `DBG-F060` 구 `interface.cfg` `KEY_N` 충돌·타이틀 복귀 후 `reset()` 오염)과 이를 반영한 활성 `XPF-F009`·`XPF-F010`이 해소되기 전까지 Phase 2 `PASS`를 부여할 수 없습니다.
3. **보안·빌드 기반은 건전**: 공식 QA **41/41 PASS**, Windows 패키지 스모크(54종 SVG) PASS, `map_waypoint_travel` 거부 매트릭스 및 Save Schema v4 무손실 호환성은 모두 검증되었으므로 차단 4건(+권장 Minor 9건)을 시정한 뒤 Phase 2 Re-audit #1로 신속히 통과할 수 있습니다.

#### Blocking & Remaining Risks

- **차단 리스크 (Phase 2 Re-audit #1 전 필수 해소)**:
  1. 실플레이 마을→필드 전환 시 코너 미니맵이 위치 패널을 `41.3~76.0px` 가리고 숨김 상태에서도 10Hz/1초대 베이크가 실행됨(`DBG-F057`).
  2. 지도 확대 시 마을 건물이 범례를 `+386.9px` 침범하고 필드 화면 밖 웨이포인트가 나침반 위에서 오클릭 순간이동을 유발함(`DBG-F058`).
  3. 미탐험 필드 이동 중 초당 ~1.85회 `FogOfWar.build_image()` 동기 스파이크(`7.96~24.00ms`)가 60fps 프레임 예산을 잠식함(`DBG-F059`).
  4. v0.5.0 업그레이드 사용자의 `KEY_N` 충돌 및 타이틀 복귀 후 `prefs.reset()` 불능(`DBG-F060`).
- **잔여 비차단·이월 리스크**: Minor 9건(`IMP-F033`~`036`, `DBG-F061`~`063`, `SEC-F009`~`010`)은 Phase 2 Re-audit #1 시정 단위에 일괄 정비를 권장하며, Phase 3~6 이월 항목(`IMP-F037`, `DBG-F064`, `IMP-F031`, `IMP-F032`, `DBG-F054`, `DBG-F036`, `SEC-F007`)은 Section 8.2 추적 계획에 따라 해당 Phase에서 검증합니다.

#### Phase 3 진입 조건

- Section 10.1의 **P0 차단 Major 4건(`DBG-F057`~`060`) 전수 시정 및 회귀 테스트 추가** (권장: Section 10.2 P1 Minor 9건 동시 정비), 공식 `scripts/build.py --target windows --test --smoke` **41/41+ PASS**, 시각 캡처 재검수를 통해 **Phase 2 Re-audit #1 `PASS`**를 획득한 뒤 Phase 3(마을 `96×80m` 확장 · 실내 8곳 · 여관)에 진입합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 1 보강(Part A Known Issues `DBG-F055`, `DBG-F053`, `DBG-F056`)이 모두 제품 수준에서 종결되었고, Phase 2의 고해상도 카르토그래피 공유 캐시·64×56 448B FoW·`map_waypoint_travel` 보안 경계·Save Schema v4 무손실 호환·공식 41/41 QA 및 Windows 패키지 스모크(54종 SVG)까지 견고하게 구현되었습니다.

다만 독립 런타임 교차 프로브와 시각 캡처 검수에서 실플레이 HUD 겹침·확대 클리핑/오클릭·실시간 FoW 프레임 스파이크·구 설정 `KEY_N` 마이그레이션/`reset()` 오염 등 **차단 `Major` 4건(`DBG-F057`~`060`)**이 확인되어 본 회차는 **`HOLD`**(`Repeated Failure Diagnosis: Continue`)로 판정했습니다. 아래 프롬프트를 참고해 `docs/audit/audit_report_7.md`의 각 Finding을 관련 프로젝트 문서 및 실제 코드와 대조한 뒤 시정하고, 회귀 테스트·공식 QA 41종+·시각 캡처 재검수 결과를 기록해 Phase 2 Re-audit #1을 진행해 주세요.

```text
docs/audit/audit_report_7.md의 v0.6.0 Phase 1 보강(Part A Re-audit #2) 및 Phase 2 정밀 감사 결과(최종 판정: HOLD, Repeated Failure Diagnosis: Continue)를 읽으세요.
Part A Known Issues 3건(DBG-F055, DBG-F053, DBG-F056)은 전원 Resolved로 종결되었으며, Phase 3 진입 전 Phase 2 차단 Major 4건과 권장 Minor 9건을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md) 및 실제 코드와 대조해 시정해야 합니다.

[P0 필수 시정 — Major 4건 (Phase 2 PASS 차단)]
1. DBG-F057 (hud.gd:182-203, 375-405 / tests/minimap_fow.gd:63-84):
   - hud.refresh()에서 previous_region != region일 때 _layout()을 호출해 마을→필드 전환 직후 코너 미니맵이 위치 패널을 41.3~76.0px 가리는 결함을 수정하세요.
   - hud.sync_minimap()에서 show := not panel_open() and show_minimap을 선행 확인해 숨김 상태일 때 minimap.update_state()와 1초대 초기 차트 베이크를 건너뛰고, 토글 ON·모달 닫힘 시 즉시 1회 동기화하세요.
   - tests/minimap_fow.gd에 _apply_settings() 미호출 실전환 비중첩(4조합+귀환) 및 show_minimap=false 미베이크 회귀 단언을 추가하세요.
2. DBG-F058 (area_map.gd:299-313, 704-705, 791-876, 1051-1064 / tests/area_map.gd):
   - _draw_footprints(chart)가 확대 시 마을 건물 폴리곤을 chart 사각형으로 클리핑(Geometry2D.intersect_polygons 또는 베이크 통합)해 우측 범례 침범(+386.9px)을 차단하세요.
   - _compute_overlay_layout()에서 points/landmarks/caches/waypoints가 화면 밖(chart.grow(6.0))이면 컬링하고, waypoint_at()에서도 chart.has_point(raw_pos)를 검증해 나침반 겹침과 화면 밖 오클릭 순간이동을 차단하세요.
3. DBG-F059 (fog_of_war.gd:98-126 / minimap.gd:82-92 / world.gd / fog_of_war_test.gd):
   - FogOfWar.build_image()의 tone 테이블을 static 사전 계산하고, img.set_pixel() 대신 RGBA8 PackedByteArray 직접 기록 + dirty 사각형([min_x-1..max_x+1, min_z-1..max_z+1]) 증분 갱신(minimap.gd는 world.fog 직접 재사용)으로 실시간 갱신 < 0.5ms, 최초 빌드 < 2.0ms를 달성하고 기존 픽셀 동치성을 검증하세요.
4. DBG-F060 (hud_settings.gd:10, 15-17, 43-46, 93-98 / audit_regression_test.gd):
   - _keep_shortcut_free("minimap", [KEY_B, KEY_V, ...])를 추가해 구 v0.5.0 interface.cfg의 KEY_N 이중 바인딩을 해소하세요.
   - static var _boot_defaults로 프로세스 최초 1회만 project.godot 초기 InputMap을 보관해 타이틀 복귀 후에도 prefs.reset()이 원 기본값(KEY_N 포함 15종)을 복원하도록 수정하고 회귀 테스트를 추가하세요.

[P1 일괄 정비 권장 — Minor 9건]
- SEC-F009: fog_of_war.gd:57-91 및 area_map.gd:247에 is_finite() 가드 추가 + fog_of_war_test.gd NAN/INF/음수/격리 테스트 추가.
- SEC-F010: main.gd:276 _service_context()에 or is_instance_valid(error_layer) 추가 + audit_regression_test.gd:103을 Preferences.UI_ACTIONS 6종 순회로 변경.
- DBG-F063: world_test.gd:380-396(DBG-F056 회귀 단언)이 인접 슬롯 1 충돌체를 오인하지 않도록 CollisionShape3D 중심/크기 또는 prop_slug 메타 검증으로 보강(비활성화 주입 시 30/30 실패 확인).
- DBG-F061: area_map.gd:1002-1029, 1215-1217 마을 축척 동적 후보 [1, 2, 5, 10], 범례 탐방로 선 단축(minf(16.0, icon_r * 2.4)), 8방위 나침반 대각 침 추가.
- DBG-F062: minimap.gd 필드 112×112m 정사각 추적(마을 비율 유지), text_scale 폰트 반영(10~14px+폭 클램프), 800×600·150% 축하 배너/guardian_poi.gd 미니맵 회피.
- IMP-F033: hud.gd:513-532 한국어 7건 map_ko.tres 외부화 및 hud_ko.tres:55 map_surface_hint에 S.binding("minimap") 동적 치환.
- IMP-F034: 지도 툴바 44px 높이 유지, 필터 OFF font_color 구분, view_states["map"].filters 보존, 범례 비활성 감광·보물상자 범례 보강.
- IMP-F035 & IMP-F036: tasks/volume_up_060.md:156(256×224 베이크 순서 정정), spec.md:11(Phase 2 계약 보강 + 실내 평면도 Phase 3 구분), 4개 문서 _session_fog 수명(동일 슬롯 실행 세션 유지) 정정, designs.md:62-71 입력 표 N 행 추가.

계약 변경이 필요하면 문서를 먼저 갱신하세요. 시정 후 python scripts/build.py --target windows --output <TEMP> --test --smoke(임시 폴더 삭제)로 공식 QA 41종+ 및 Windows 패키지 스모크를 통과시키고, art/review/v060_phase2_*.png 및 map_forest.png/map_town.png를 재캡처·확인한 뒤 결과를 기록하세요.
```
