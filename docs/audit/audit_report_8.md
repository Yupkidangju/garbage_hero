# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 2 Re-audit #1 최종 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **Phase 2 Re-audit #1** (8차 보고서, 직전 `docs/audit/audit_report_7.md` `HOLD` 시정본 전수 재감사 및 Phase 3 진입 게이트 판정) · 2026-12-19 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (`v0.6.0` Phase 1 보강 + Phase 2 구현·시정본: 수정 **47개** · 미추적 **237개** = 총 **284건**, 본 보고서 작성 전 기준 — 7차 282건 대비 `game/scripts/guardian_poi.gd` 1개 추가 수정 + `docs/audit/audit_report_7.md` 1개 추가) |
| **기준 문서** | `docs/audit/audit_report_7.md`, `docs/audit/audit_report_6.md`, `tasks/volume_up_060.md`, `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 QA·독립 프로브·유휴 벤치마크 및 재촬영 Forward+ Vulkan 시각 캡처 5종 직접 육안 검수) |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 — Critical **0**, Major **0**, `Needs Spec Clarification` **0**, Security 차단 **0**, 활성 Cross-Pass Conflicts **0**; 공식 41/41 QA·Windows 패키지 스모크·시각 캡처 5종 전수 PASS → **Phase 3 진입 승인 권고**) |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`896.959s`**, 공식 QA **41/41 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지(`GarbageHero-v0.5.0-windows-x86_64.zip`) 기동·마법사 생성·이어하기 PASS, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`<TEMP>` 삭제 완료 `cleaned_exists=False`) |
| **기존 15건 + XPF 2건 Re-audit #1** | 7차 `Needs Fix` **13/13 (Major 4/4 + Minor 9/9) 100% `Resolved`** + `Deferred to Later Phase` **2건 유지** (`IMP-F037` [2/3 조기 해소, `set_active_waypoints()` 24m만 Phase 4 유지], `DBG-F064` [Phase 3/6 유지]) = **15/15**; Cross-Pass Conflicts **2/2 `Resolved`** (`XPF-F009`, `XPF-F010`, 활성 충돌 **0건**) |
| **Re-audit #1 신규 발견** | **비차단 `Minor` Known Issue 1건 (`DBG-F065`)** — `game/scripts/world/fog_of_war.gd:208-219` `reveal_circle()`의 `_reset_clean = false` 누락(현 Phase 2 라이브 런타임 호출부 미발현, Phase 3 착수 초반 1줄 보강 권고). 신규 Critical / Major / Security 결함 **0건**. |

### Phase 2 Re-audit #1 상태 전이 요약표 (기존 15건 + XPF 2건 + 신규 1건)

| 구분 | 7차 상태 (`audit_report_7`) | Re-audit #1 상태 | 건수 | 해당 Finding ID |
| --- | --- | --- | ---: | --- |
| **Pass 1 기존 (5건)** | `Needs Fix` (Minor 4), `Deferred` (Info 1) | **`Resolved` 4**, **`Deferred to Later Phase` 1** | **5** | `Resolved`: `IMP-F033`, `IMP-F034`, `IMP-F035`, `IMP-F036` / `Deferred`: `IMP-F037` *(2/3 조기 해소)* |
| **Pass 2 기존 (8건)** | `Needs Fix` (Major 4, Minor 3), `Deferred` (Info 1) | **`Resolved` 7**, **`Deferred to Later Phase` 1** | **8** | `Resolved`: `DBG-F057`, `DBG-F058`, `DBG-F059`, `DBG-F060`, `DBG-F061`, `DBG-F062`, `DBG-F063` / `Deferred`: `DBG-F064` |
| **Pass 3 기존 (2건)** | `Needs Fix` (Minor 2) | **`Resolved` 2** | **2** | `Resolved`: `SEC-F009`, `SEC-F010` |
| **기존 Individual 합계** | **`Needs Fix` 13 / `Deferred` 2** | **`Resolved` 13 / `Deferred` 2** | **15** | **7차 `Needs Fix` 13/13 (100%) 해소** |
| **Re-audit #1 신규 (Pass 2)** | — *(신규)* | **`Needs Fix` (비차단 Known Issue)** | **1** | `DBG-F065` *(Minor, `fog_of_war.gd:208-219` `_reset_clean = false` 누락)* |
| **Phase 2 누적 Individual 합계** | 15건 + 신규 1건 | **`Resolved` 13 / `Needs Fix` 1 (비차단) / `Deferred` 2** | **16** | `IMP-F033`~`037`, `DBG-F057`~`065`, `SEC-F009`~`010` |
| **Cross-Pass Conflicts (별도)** | 활성 `Hold` 2건 | **`Resolved` 2 (활성 0건)** | **2** | `XPF-F009` (`Resolved`), `XPF-F010` (`Resolved`) |

### Phase 2 누적 Pass별 · 심각도별 집계 (기존 15건 + 신규 1건 = 누적 16건)

| Audit Pass | Critical | Major | Minor | Info | 누적 합계 | 활성 잔여 (비차단 포함) | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Compliance | 0 | 0 | **4** *(전원 해소)* | **1** *(이월)* | **5** | 활성 `Needs Fix` **0**, `Deferred` **1** (`IMP-F037`) | `IMP-F033` ~ `IMP-F037` |
| Pass 2: Debug / Engineering Quality | 0 | **4** *(전원 해소)* | **4** *(3 해소 · 1 신규 비차단)* | **1** *(이월)* | **9** | 활성 `Needs Fix` **1** (비차단 Minor `DBG-F065`), `Deferred` **1** (`DBG-F064`) | `DBG-F057` ~ `DBG-F065` |
| Pass 3: Security | 0 | 0 | **2** *(전원 해소)* | 0 | **2** | 활성 `Needs Fix` **0**, 보안 차단 **0** | `SEC-F009` ~ `SEC-F010` |
| **Phase 2 누적 Individual Findings 합계** | **0** | **4** *(활성 **0**)* | **10** *(활성 비차단 **1**)* | **2** *(이월 **2**)* | **16** | **차단 0 / 비차단 Known Issue 1 (`DBG-F065`) / `Deferred` 2** | **기존 15 + 신규 1 = 16 (전수 일치)** |
| Cross-Pass Conflicts (별도 집계) | — | — | — | — | **2** | **활성 충돌 0건** (`XPF-F009`, `XPF-F010` 전원 `Resolved`) | `XPF-F009`, `XPF-F010` |

### Phase 2 Re-audit #1 Status별 집계 (누적 Individual Findings 16건 기준)

| Status (`AI_AUDIT_DOC_STANDARD.md` Section 7 / 16) | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Resolved` *(`Verified` 전환 종결)* | **13** | **Major 4**, **Minor 9** | **Major (4/4)**: `DBG-F057`, `DBG-F058`, `DBG-F059`, `DBG-F060` / **Minor (9/9)**: `IMP-F033`, `IMP-F034`, `IMP-F035`, `IMP-F036`, `DBG-F061`, `DBG-F062`, `DBG-F063`, `SEC-F009`, `SEC-F010` |
| `Needs Fix` *(신규 비차단 Known Issue)* | **1** | **Minor 1** | `DBG-F065` *(Phase 3 착수 초반 1줄 보강 권고, 현 Phase 2 라이브 미발현)* |
| `Deferred to Later Phase` | **2** | **Info 2** | `IMP-F037` *(Phase 4; `_world_id`·`max_alpha` 2/3 조기 해소, `set_active_waypoints` 24m만 유지)*, `DBG-F064` *(Phase 3 `chart_id`·`FORMAT_L8` / Phase 6 cold 베이크)* |
| `Needs Documentation Recovery` | **0** | — | 없음 |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 (신규 승인 0건) |
| `Rejected as False Positive` | **0** | — | 없음 (오탐 0건) |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(차단 항목 0건, 최종 판정 `PASS`)* |
| **Phase 2 누적 Individual Findings 합계** | **16** | **Critical 0 / Major 4 / Minor 10 / Info 2** | **전수 일치 (13 + 1 + 2 = 16)** |
| *(별도 집계)* Cross-Pass Conflicts `Resolved` | **2** | Major 2 *(전원 해소)* | `XPF-F009`, `XPF-F010` (활성 충돌 0건) |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/landscape.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/water.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/contact.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`)
  - 렌더링 백엔드: Forward+ Vulkan (재촬영 시각 캡처 5종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황**: `game/assets/models/field/` 총 **55종 GLB** (전체 152종 GLB), `game/assets/ui/glyphs/` 총 **54종 SVG** (`pin.svg` 포함).

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Re-audit #1 감사 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_7.md`, `docs/audit/audit_report_6.md` | 7차 Phase 2 `HOLD` 15건 Finding(`IMP-F033`~`037`, `DBG-F057`~`064`, `SEC-F009`~`010`) + 2건 XPF(`XPF-F009`~`010`) 원제·심각도·Section 10 정량 게이트 대조, 기존 이월 항목(`IMP-F031`, `IMP-F032`, `DBG-F054`, `DBG-F036`, `SEC-F007`) 연속성 확인 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | `156`행·`181`행 베이크 해상도(`256×224` 일괄 베이크 → `1024×896` 큐빅 업스케일 → 수면/수관/비네팅) 100% 일치(`IMP-F035` 해소), `163`행 `_session_fog` 수명 정정(`IMP-F036` 해소), `189`행 `IMP-F037`/`DBG-F064` 이월 추적 등재 및 `191-200`행 감사 #7 시정 체크리스트 확인 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:11` Phase 2 확정 계약 보강 및 실내 평면도 `(Phase 3 통합)` 명시, `designs.md:9, 71` Phase 2 확정 계약·`_session_fog` 수명·입력 표 `N` 행 추가 및 `designs.md:21, 34, 112` 44px/필터 기억/12px 준수 확인 (`IMP-F034`, `IMP-F036`, `DBG-F062` 해소) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `DESIGN_DECISIONS.md:27` 및 `IMPLEMENTATION_SUMMARY.md:18, 21` `_session_fog` 수명 통일 및 감사 #7 시정·41/41 QA 기록 일치 확인 (`IMP-F036` 해소) |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:60, 62` SVG `54종` 및 공식 QA `40종 + benchmark_cancel.gd = 41종`과 `scripts/build.py:24-37, 101-106` 일치 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`), 3-Pass 재감사 규격(Section 3, 6, 7, 9, 12, 13, 16) 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~7.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 47개 · 미추적 237개 = 총 284건)

> 본 보고서(`docs/audit/audit_report_8.md`) 작성 직전 기준. 직전 7차 감사(수정 46개 · 미추적 236개 = 282건) 대비 **`game/scripts/guardian_poi.gd` 1개 추가 수정(`DBG-F062` 미니맵 회피)** 및 **`docs/audit/audit_report_7.md` 1개 추가**(+2건)로 작업 범위가 정확히 격리되어 있습니다.

- **수정 파일 (47개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py`
  - **데이터 · 번역 (5)**: `game/data/hud_ko.tres`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`
  - **게임 런타임 소스 (17 — 7차 대비 `guardian_poi.gd` +1)**: `game/scripts/area_map.gd`, **`game/scripts/guardian_poi.gd`**, `game/scripts/hud.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_settings.gd`, `game/scripts/hud_shell.gd`, `game/scripts/hud_style.gd`, `game/scripts/main.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`
  - **테스트 (15)**:
    - `game/tests/` (11): `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `expansion_030_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `quest_book_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (4): `area_map.gd`, `field_services_input.gd`, `packaged_glyphs.gd`, `ui_030.gd`
  - **자산 도구 · 재촬영 시각 캡처 리뷰 (3)**: `art/ui_workshop/build_glyphs.py`, `art/review/map_forest.png`, `art/review/map_town.png`
- **신규 미추적 파일 (237개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (3 — 7차 대비 `audit_report_7.md` +1)**: `docs/audit/audit_report_5.md`, `docs/audit/audit_report_6.md`, **`docs/audit/audit_report_7.md`**
  - **Phase 2 신규 런타임 소스 · 테스트 (7)**: `game/scripts/minimap.gd`, `game/scripts/minimap.gd.uid`, `game/scripts/world/fog_of_war.gd`, `game/scripts/world/fog_of_war.gd.uid`, `game/tests/fog_of_war_test.gd`, `game/tests/fog_of_war_test.gd.uid`, `tests/minimap_fow.gd`
  - **시각 캡처 리뷰 (6)**: Phase 1 3종 (`art/review/v060_phase1_biomes.png`, `v060_phase1_forest.png`, `v060_phase1_map_forest.png`) + Phase 2 재촬영 3종 (`art/review/v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`)
  - **Blender 생성 스크립트 · 원본 (32)**: `art/blender/field_props_v060.py`, `art/blender/field/*.blend` 31종
  - **게임 3D 에셋 (186)**: `game/assets/models/field/` 내 신규 31종 GLB + 62종 Albedo/ORM PNG + 93종 `.import`
  - **UI SVG 글리프 (2)**: `game/assets/ui/glyphs/pin.svg`, `game/assets/ui/glyphs/pin.svg.import`
- **교차 점검한 무변경 핵심 파일 (Save Schema v4 · CI/CD · 배포 경계)**:
  - `game/scripts/slot_store.gd` (`SCHEMA = 4`, `git diff HEAD` **0줄**)
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 2 Re-audit #1 전수 점검 케이스)

1. **카르토그래피 지도 · 미니맵 · HUD · i18n · 시각 (`props-map-ui` `#77` + `p1-verifier` `#82`)**:
   - **`DBG-F057`**: 수동 `_apply_settings()` 미호출 마을→필드→귀환 실전환 4조합(`1280×720`/`800×600` × `100%`/`150%`) 미니맵↔위치 패널(`hud_art.location_rect()`) 실제 사각형 비중첩(`gap=6.9~8.0px`) 및 `show_minimap=false`/모달 열림 시 `AreaMap._charts` 미베이크·`update_state()` 미실행, 토글 ON·모달 닫힘 즉시 동기화 실측.
   - **`DBG-F058`**: 마을 확대 `1.0x/2.0x/2.5x/3.0x` `_clipped_footprints()` `Geometry2D.intersect_polygons()` 클리핑 후 외곽 돌출 정점 0건, 필드 `2.2x` 4개 패닝 중심 스위프 화면 밖 마커 컬링·나침반 모서리 `waypoint_at()` 차단·마커 겹침 0건, 54조합 `1.0x` `reserved_overlaps == 0` 실측.
   - **`DBG-F061`**: 마을 동적 축척 `[1, 2, 5, 10]` 전 구간(`1.0x=5m`, `2.0x/2.5x/3.0x=2m`) 오차 `0.00%`, 범례 `탐방로` `road_end_x + 2.0 <= text_x` 54/54 비중첩, 8방위 나침반 45° 보조 대각 침 4개 렌더 실측.
   - **`DBG-F062`**: 미니맵 필드 `112.0×112.0m` 정사각 추적(왜곡 `0.0%`), 마을 비율 유지 레터박스, `150%` 라벨 폰트 `14px >= 12px` 및 배지 폭 클램프, **보스바 활성 주입 상태** 9조합(`3해상도 × 3배율`) + `GuardianPoi` 우측 4방향 비중첩 `0/9건` 실측.
   - **`IMP-F033` / `IMP-F034`**: UI 스크립트 8종 전수 정적 i18n 검사(`missing_hud=[]`, `missing_map=[]`, `hardcoded_kr=[]`), `minimap`→`KEY_B` 리매핑 시 `MapSurfaceHint` `"B:"` 즉시 반영, 툴바 7개 버튼 `>= 44px`, 필터 OFF `font_color` `#f2c475`→`#bdc9bd`(`S.MUTED`) 전환, 지도 재오픈 후 필터·색상 유지, `보물 상자` 행 추가 포함 최악 18행 범례 54조합 클리핑·겹침 `0/54건` 실측.
   - **`DBG-F064`**: `tasks/volume_up_060.md:189` Phase 3/6 이월 추적 확인. 재촬영 Forward+ Vulkan 캡처 5종 직접 육안 검수.
2. **FoW · 월드 · 테스트 (`world-terrain` `#80` + `p1-verifier` `#82`)**:
   - **`DBG-F059`**: 정적 `_tone_table`·정수 `_alpha_lut_for()`·RGBA8 `PackedByteArray` 직접 기록·dirty 사각형 증분 갱신 및 `minimap.gd:86` `world.fog_image()` 직접 재사용 검증. 단독 유휴 CPU 벤치마크(`inc_median=0.026ms`, `inc_p95=0.031ms`, `full_median=1.074ms`, `full_p95=1.235ms`)·병렬 부하 프로브(`inc_med=0.053~0.062ms`), 정상 탐험/4모서리/상좌변/중첩원/전체개방/무작위 비트셋 픽셀 100% 동치 검증, 및 리라이트 유입 엣지 결함(`_reset_clean` 누락 3종 Case 1A/1B/1C) 독립 재현·신규 비차단 Minor **`DBG-F065`** 확정.
   - **`SEC-F009`**: `is_revealed()`, `reveal_circle()`, `_fog_revealed_local()` `is_finite()` 선행 가드 및 `minf(radius, 1024.0)` 상한; 셀 `(0,0)` 개방 상태에서 `NAN`/`±INF`/음수/`0` 반경 10조합 주입 및 `to_bytes()`/`load_bytes()` 양방향 격리 검증(`reveal_fails=0`, `is_rev_bad=false`, `am_bad=false`).
   - **`DBG-F063`**: `fields.gd:140-141` `prop_slug` 메타 및 `world_test.gd:380-418` 엄격 검증(`prop_slug` + 거리 `<= 3.6m` + `BIOME_COLLIDERS * 1.05` ±`0.08m` + 박스 수); 전 6지역 30/30 정상 통과 + 슬롯 2 `CollisionShape3D` 35개 전부 비활성화 시 **`30/30` (100%) 탐지** + R4 `prop_snow_ice_arch` 2-기둥 중 1기둥만 비활성화해도 **`5/5` (100%) 탐지** 검증.
   - **`IMP-F037`**: `minimap.gd` `_world_id` 캐시 키(동일 지역 `w1→w2` 교체 갱신) 및 `fog_of_war.gd:288` `clampf(max_alpha, 0.0, 1.0)` 2건 조기 반영 확인; `world.gd:413-428` `set_active_waypoints()` 24m 개방은 `tasks/volume_up_060.md:189` Phase 4 이월 유지 확인.
3. **설정 · 보안 · 세션 · Save v4 · 문서 (`session-spec` `#78` + `p1-verifier` `#82`)**:
   - **`DBG-F060`**: `static var _boot_defaults` 1회 캡처 + 매 `start()` 복제·복원 + `_keep_shortcut_free("minimap", ...)` 실측 — 구 `dodge=KEY_N` 보존·`minimap=KEY_B` 이동, 연쇄 충돌 `dodge=KEY_N`+`hook=KEY_B`→`minimap=KEY_V`, `skills=KEY_N` 중복 0건, `minimap`→`KEY_B`·`attack(LMB)`→`KEY_Z` 저장 후 신규 `Preferences.new().start()`(타이틀 복귀)→`reset()` 15종 전원 원 기본값 복원, `interface.cfg` 삭제 복원, 손상 `show_minimap` 및 `SPACE`/`LMB` 변조 거절 유지.
   - **`SEC-F010`**: `main.gd:277` `_service_context()` `is_instance_valid(error_layer)` 가드 — `_show_retry()` 활성 시 `can_map_travel()==false`·`service_at("waypoint")==false`·명령 차단 → `_retry_saves()` 해제 후 `true` 복귀 확인; `audit_regression_test.gd:104-106` `Preferences.UI_ACTIONS` 6종 전원 LMB/`Space` 거절 통과(`98 checks, 0 failures`).
   - **`IMP-F035` / `IMP-F036`**: 5개 기준 문서(`tasks/volume_up_060.md`, `spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`) 코드 1:1 정합 대조.
   - **무회귀 확인**: `map_waypoint_travel`/`waypoint_travel` 보안 경계, `slot_store.gd` 0줄 변경 Schema v4(`schema==4`, `routes==30`, FoW/웨이포인트 키 0건), 슬롯 2 전환·타이틀 복귀 `_session_fog.clear()` 격리 확인.
4. **공식 빌드 · 전체 QA 41종 · Windows 패키지 스모크 · 독립 교차 검증 (`p1-verifier` `#82`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 공식 파이프라인 전수 실행, Section 10 정량 프로브·단독 유휴 FoW 벤치마크·`DBG-F065` 독립 재현·시각 캡처 5종 직접 검수 및 `<TEMP>` 정리·워킹트리 무오염 확인.

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 41종 · Windows 패키지 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `896.959s`, **41/41 QA PASS**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root`, `<TEMP>` 삭제 완료(`cleaned_exists=False`) |
| 카르토그래피 · 미니맵 · HUD · i18n · 시각 재감사 | Godot `4.7.2 --headless` 격리 런타임 프로브 + Python UI 8종 i18n 정적 검사 + `art/review/*.png` 5종 육안 검수 | **PASS (`rc=0`)** | 대상 7건 중 6건 `Resolved` + `DBG-F064` `Deferred` 유지, 신규 결함 **0건** |
| FoW · 월드 · 테스트 재감사 + 단독 유휴 FoW 벤치마크 | Godot `4.7.2 --headless` `fog_of_war_test.gd`(30) / `world_test.gd`(211,280) + 격리 프로브 2종 + `p1-verifier` 단독 유휴 벤치마크 | **PASS (`rc=0`)** | 대상 4건 중 3건 `Resolved` + `IMP-F037` `Deferred` 유지; 단독 유휴 `inc_med=0.026ms`/`p95=0.031ms`, `full_med=1.074ms`/`p95=1.235ms`; 신규 비차단 Minor **`DBG-F065`** 확정 |
| 설정 · 보안 · 세션 · Save v4 · 문서 재감사 | Godot `4.7.2 --headless` `audit_regression_test.gd`(98) + 독립 프로브(`REAUDIT1_PROBE checks=34 failures=0`) | **PASS (`rc=0`)** | 대상 4/4 `Resolved`, Schema v4/`_session_fog`/`map_waypoint_travel` 무회귀, 신규 결함 **0건** |
| `p1-verifier` 독립 Section 10 정량 교차 프로브 · 시각 검수 | Godot `4.7.2 --headless` 독립 교차 프로브(`R1_SEC009`, `R1_F060`, `R1_F057`, `R1_F058`, `R1_SEC010`, `R1_F063_R0`, `XVER_WTP2R1001`) + 캡처 5종 직접 열람 | **PASS (`rc=0`)** | 7차 차단 Major 4/4 + Minor 9/9 해소 교차 확정 및 `DBG-F065` 독립 재현(`case1a_center_a=0.718, case1b_center_a=0.718`) |
| 변경 인벤토리 · 경로/줄번호 무결성 검증 | `git status --short`, `git rev-parse --short HEAD`, `git diff HEAD -- game/scripts/slot_store.gd`, Python 읽기 전용 경로·줄번호 대조 | **PASS (`rc=0`)** | 수정 47 / 미추적 237 (`284`줄), `slot_store.gd` diff 0줄, 인용 경로·줄번호 100% 실존 확인; 실패 명령 **0건** |

### 1.6 41종 공식 QA 스위트 및 Windows 패키지 스모크 전수 결과표 (7차 vs Re-audit #1 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`896.959s`** (7차 `1200.635s` 대비 `-303.676s`) · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 7차 결과 (`audit_report_7`) | Re-audit #1 결과 (`audit_report_8`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks / 0 fail) | **PASS (1,536 checks / 0 fail)** | Save Schema v4 무결성 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks / 0 fail) | **PASS (71 checks / 0 fail)** | 성장·스킬 도메인 유지 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks / 0 fail) | **PASS (67 checks / 0 fail)** | 물약 검증·복구 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks / 0 fail) | **PASS (772 checks / 0 fail)** | 장비·거래 도메인 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (216 checks / 0 fail) | **PASS (221 checks / 0 fail)** | 외곽 소지역·랜드마크 호환 유지 (`221 checks` 실측) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks / 0 fail) | **PASS (37 checks / 0 fail)** | 감정 도메인 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 타이틀·계승·진입 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks / 0 fail) | **PASS (115 checks / 0 fail)** | 구버전 캠페인 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·직업 무기 유지 |
| 10 | `game/tests/world_test.gd` | PASS (211,280 checks / 0 fail) | **PASS (211,280 checks / 0 fail)** | `DBG-F063` 해소: `prop_slug`·거리·크기·박스 수 엄격 검증 전환(별도 비활성화 주입 `30/30` + R4 1기둥 `5/5` 100% 탐지) |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (15 checks / 0 fail) | **PASS (30 checks / 0 fail)** | **`+15 checks`**: `DBG-F059`·`SEC-F009` 회귀 강화 (`build.py` 내 `FOG_BENCH inc_median=0.025ms, inc_p95=0.032ms, full_median=1.244ms, full_p95=1.490ms`; 단독 유휴 CPU **`inc_median=0.026ms, inc_p95=0.031ms, full_median=1.074ms, full_p95=1.235ms`** — 구 `7.96~18.04ms` 대비 ~300~660배 단축). *(단, `_reset_clean` API 엣지 단언은 `DBG-F065` 후속 보강 대상.)* |
| 12 | `game/tests/expansion_030_test.gd` | PASS (57 checks / 0 fail) | **PASS (57 checks / 0 fail)** | v0.5.0 30노선 Schema v4 보존 유지 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,189 checks / 0 fail) | **PASS (1,189 checks / 0 fail)** | 7소지역 드롭 매핑 유지 |
| 14 | `game/tests/content_030_test.gd` | PASS (324 checks / 0 fail) | **PASS (324 checks / 0 fail)** | `512×448m`·7소지역·5보물함·3웨이포인트 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 checks / 0 fail) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 checks / 0 fail) | **PASS (75 checks / 0 fail)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 checks / 0 fail) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 checks / 0 fail) | **PASS (102 checks / 0 fail)** | 6지역 WASD 횡단 무회귀 유지 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 checks / 0 fail) | **PASS (94,154 checks / 0 fail)** | `analytic_us=286196` → `lut_us=5582` (**~51.3배 가속**, 동치 유지) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 checks / 0 fail) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()` 회귀 없음 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 적 수변 속도·비관통 유지 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (85 checks / 0 fail) | **PASS (98 checks / 0 fail)** | **`+13 checks`**: `DBG-F060`(`KEY_N` 마이그레이션·타이틀 복귀 후 15종 `reset()`) 및 `SEC-F010`(`Preferences.UI_ACTIONS` 6종 LMB/`Space` 차단) 영구 회귀 등록 완료 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs / 0 fail) | **PASS (12 pairs / 0 fail)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp / 0 fail) | **PASS (566 wp / 0 fail)** | 숲 양방향 왕복 주행 무회귀 유지 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0 fail) | **PASS (67 clicks / 0 fail)** | 성장 UI 실제 클릭 유지 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | `DBG-F058`·`DBG-F061`·`IMP-F033`·`IMP-F034`·`SEC-F010` 확장 통과(마을 `2.0x~3.0x` 클립·축척, 필드 `2.2x` 컬링·`reserved_overlaps==0`, 44px 툴바·필터 보존·`KEY_B` 힌트·`error_layer`·54조합) |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 |
| 31 | `tests/ui_030.gd` | PASS (25 checks · 24 clicks / 0 fail) | **PASS (25 checks · 24 clicks / 0 fail)** | HUD·지도 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 checks · 36 clicks / 0 fail) | **PASS (73 checks · 36 clicks / 0 fail)** | 공방 UI 기본 유지 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 checks · 5 clicks / 0 fail) | **PASS (13 checks · 5 clicks / 0 fail)** | 공방 UI 와이드 유지 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 checks · 8 clicks / 0 fail) | **PASS (5 checks · 8 clicks / 0 fail)** | HUD 힌트 안정성 유지 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 checks · 31 clicks / 0 fail) | **PASS (43 checks · 31 clicks / 0 fail)** | 공방 UI 검수 유지 |
| 36 | `tests/field_services_input.gd` | PASS (29 checks · 10 clicks / 0 fail) | **PASS (29 checks · 10 clicks / 0 fail)** | 현장 웨이포인트(`SEC-F006`) E2E·보안 경계 유지 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 유지 |
| 38 | `tests/potion_input.gd` | PASS (20 checks · 15 clicks / 0 fail) | **PASS (20 checks · 15 clicks / 0 fail)** | 물약 입력·소비 유지 |
| 39 | `tests/expedition_layout.gd` | PASS (1,169 checks / 0 fail) | **PASS (1,169 checks / 0 fail)** | 원정 HUD 레이아웃 유지 |
| 40 | `tests/minimap_fow.gd` | PASS (23 checks / 0 fail) | **PASS (63 checks / 0 fail)** | **`+40 checks`**: `DBG-F057`(수동 `_apply_settings()` 미호출 실전환 비중첩·숨김 미베이크)·`DBG-F062`(`112×112m`·`150% >= 12px`·축하 배너/`GuardianPoi` 회피) 영구 회귀 등록 완료 |
| 41 | `tests/benchmark_cancel.gd` | PASS (`rc=6`) | **PASS (`rc=6`)** | 벤치마크 일시정지 취소 종료코드 정상 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`) | **PASS (`rc=0`)** | `GarbageHero-v0.5.0-windows-x86_64.zip` 생성, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`pin.svg` 포함, `.mcp/` 미포함), 패키지 실행·마법사 생성·이어하기 PASS |

### 1.7 재촬영 Forward+ Vulkan 시각 캡처 5종 직접 육안 검수 요약 (`#77` + `#82` 교차 열람)

| 캡처 경로 | 검수 대상 | Re-audit #1 육안 검수 소견 (7차 지적 사항 해소 여부) |
| --- | --- | --- |
| `art/review/v060_phase2_map_forest.png` | 숲 필드 `1.0x` 카르토그래피 지도 + 양피지 FoW | **통과** — 8방위 나침반 대각 침 4개 추가, `44px` 툴바, 범례 `보물 상자` 행 추가 및 하단 `탐방로` 선/글자 간격 분리(`DBG-F061`, `IMP-F034` 해소), FoW·힐셰이드·등고선·`80 m` 축척 선명 확인. |
| `art/review/v060_phase2_map_zoomed.png` | 숲 필드 `220%` 확대 뷰포트 | **통과** — 7차에서 나침반 위를 덮던 회색 핀(`wp_north`)과 우하단·테두리 화면 밖 마커 몰림이 완전 제거되어 뷰포트 내부 마커(`①②③`, `물레방아 숲길`)와 `40 m` 축척·8방위 나침반만 깨끗하게 표시됨(`DBG-F058` 해소). |
| `art/review/v060_phase2_minimap_hud.png` | 원정 HUD + 코너 미니맵 (`1280×720·100%`, `800×600·150%`) | **통과** — 양 해상도·배율 모두 우상단 위치 패널 하단 정위치 도킹(`DBG-F057` 해소), `112×112m` 정사각 도로 비율 복원, `150%` `"북"`·`"9% [N]"` 배지 크기 확대 및 가독성 개선 확인(`DBG-F062` 해소). |
| `art/review/map_forest.png` | 숲 필드 `150%` 배율 지도 | **통과** — 클리핑·중첩 0건, `보물 상자` 범례 추가, `탐방로` 간격 분리, 푸터 `"보물 표시 전환"`(`map_ko.tres` 외부화) 정상 반영 확인(`IMP-F033`, `IMP-F034`, `DBG-F061` 해소). |
| `art/review/map_town.png` | 마을 `1.0x` 평면도 | **통과** — 8방위 나침반·`5 m` 축척·`탐방로` 간격 분리·건물 평면도 회귀 0건 확인(`DBG-F058`, `DBG-F061` 해소). |

### 1.8 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status`·`git diff` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, `.uid`·54종 SVG·31종 GLB 로드 여부는 Godot 런타임 및 패키지 스모크로 확인) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 재감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 즉시 삭제(`cleaned_exists=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 2 Re-audit #1 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 2 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 3~6 미구현 기능**: 마을 `96×80m` 확장·실내 8곳·실내 평면도·여관 숙박/버프(Phase 3), 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5 및 `waypoints`/`fog_of_war` 영구 저장(Phase 4), 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·문서 일괄 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, 4차 `DBG-F036`)와 연계 추적.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 중 프로젝트 소스·테스트·문서·설정·에셋을 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** — 직전 7차 감사(`docs/audit/audit_report_7.md`)에서 Phase 2 게이트 통과를 보류(`HOLD`)시켰던 **`Needs Fix` 13건 전원(차단 Major 4/4 `DBG-F057`~`060` + 권장 Minor 9/9 `IMP-F033`~`036`, `DBG-F061`~`063`, `SEC-F009`~`010`)이 100% `Resolved`**로 검증되었고, 활성 Cross-Pass Conflicts **2/2(`XPF-F009`, `XPF-F010`) 역시 완전히 해소**되었습니다. 공식 빌드·전체 QA **41/41 PASS** (`896.959s`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건) 및 Windows 배포 패키지 스모크(`PACKED_GLYPHS windows 54 loaded, 0 failures`)·재촬영 Vulkan 시각 캡처 5종까지 모두 통과해 **Phase 3 진입을 승인 권고**합니다.
- **핵심 시정 성과 (13/13 `Needs Fix` 100% 해소 및 회귀 테스트 영구 강화)**:
  - **`DBG-F059` ~300~660배 성능 개선**: `FogOfWar`를 정적 `_tone_table` + 정수 `_alpha_lut_for()` + RGBA8 `PackedByteArray` 직접 기록 + dirty 사각형 증분 갱신(`world.fog_image()` 직접 재사용)으로 전환해, 실시간 증분 갱신 비용을 **구 유휴 `7.96ms`(p95 `8.47ms`)·부하 `18.04ms`(p95 `24.00ms`) → 신 단독 유휴 중앙값 `0.026ms` / p95 `0.031ms` (`< 0.5ms`), 전체 빌드 중앙값 `1.074ms` / p95 `1.235ms` (`< 2.0ms`)**로 약 **300~660배 단축**하면서 정상 탐험·경계·모서리·무작위 비트셋 픽셀 100% 동치성을 확보했습니다(`game/tests/fog_of_war_test.gd` 15→**30 checks**).
  - **`DBG-F057` · `DBG-F058` · `DBG-F061` · `DBG-F062` HUD·카르토그래피·미니맵 완결**: 마을↔필드 전환 즉시 `_layout()` + `hud_art.location_rect()` 단일 원천 도킹(4조합 `gap=6.9~8.0px`, 숨김/모달 미베이크·즉시 동기화), 마을 확대 `2.0x~3.0x` `Geometry2D.intersect_polygons()` 클리핑(외곽 돌출 `0건`, 동적 축척 오차 `0.00%`), 필드 `2.2x` 화면 밖 마커 컬링·나침반 모서리 `waypoint_at()` 차단(`reserved_overlaps=0`), 8방위 나침반, 범례 `탐방로` 54/54 비중첩, 미니맵 `112×112m` 정사각·`150%` `14px` 라벨·보스바 활성 9조합 축하 배너/`GuardianPoi` 비중첩을 모두 독립 실측으로 확정했습니다(`tests/minimap_fow.gd` 23→**63 checks**).
  - **`DBG-F060` · `SEC-F009` · `SEC-F010` · `DBG-F063` 입력·보안·테스트 신뢰도 강화**: 구 `interface.cfg` `KEY_N` 마이그레이션 및 `static var _boot_defaults` 타이틀 복귀 후 15종 `reset()` 복원, `error_layer` `_service_context()` 차단 및 `Preferences.UI_ACTIONS` 6종 회귀(`game/tests/audit_regression_test.gd` 85→**98 checks**), `FogOfWar` `is_finite()` 가드, `fields.gd` `prop_slug` 메타 기반 `DBG-F063` 결함 주입 **30/30(100%) + R4 1기둥 5/5(100%)** 탐지 실효화를 완료했습니다.
  - **`IMP-F033` · `IMP-F034` · `IMP-F035` · `IMP-F036` i18n·UX·문서 동기화**: UI 8종 스크립트 한국어 리터럴 하드코딩 **0건**, `KEY_B` 동적 힌트, 툴바 `44px`·필터 색상/재오픈 보존·`보물 상자` 18행 범례 54/54 비중첩, 기준 문서 5종 베이크 순서·Phase 2/3 경계·`_session_fog` 수명·`N` 입력 표를 1:1 동기화했습니다.
- **신규 발견 비차단 Known Issue (`DBG-F065`, Minor) 맥락**:
  - `DBG-F059` 리라이트에서 도입된 `game/scripts/world/fog_of_war.gd:208-219` `reveal_circle()`이 `added > 0`일 때 `_reset_clean = false`를 누락해, `reset()`·`load_bytes(all_zeros)`·색상/알파 변경 시 `update_image()`/`build_image()`가 이미 개방된 픽셀을 불투명 안개로 덮어쓰는 API 엣지 결함이 확인되었습니다(`#80`, `#82` 독립 재현 `center.a = 0.718`).
  - 단, 현 Phase 2 전체 런타임 호출부(`minimap.gd:86`, `area_map.gd:167`, `main.gd:185`)가 모두 고정 색 `#cbb98f, 0.72`만 사용하고 `.reset()`을 호출하지 않으므로 **현 라이브 게임플레이 영향 0건(비차단)**입니다. Phase 3 착수 초반(또는 Phase 4 세이브 연동 전) `fog_of_war.gd:210`에 `_reset_clean = false` 1줄과 회귀 단언 3종을 추가할 것을 권고합니다.
- **Phase 3 진입 적합성 및 선행 주의사항**:
  - 모든 Phase 2 품질·성능·보안·문서 게이트를 충족해 **Phase 3(마을 `96×80m` 확장 · 실내 8곳 · 여관) 진입에 적합**합니다.
  - Phase 3 실내 8곳 평면도 구현 직전, 기존 이월 항목인 **`DBG-F064`의 `AreaMap._charts` 캐시 키(`chart_id`) 보강 및 `FORMAT_L8` 가드**와 신규 **`DBG-F065` 1줄 보강**을 Phase 3 초반 정리 단위로 선반영하면 실내 전환 캐시 충돌과 FoW API 회귀 위험을 사전에 차단할 수 있습니다.

---

## 3. Pass 1: Implementation Compliance (Re-audit #1)

직전 7차 감사의 Pass 1 Finding **5건(`IMP-F033` ~ `IMP-F037`)**을 재감사한 결과, **`Needs Fix` 4건(`IMP-F033`~`036`) 전원 `Resolved`**, **`Deferred to Later Phase` 1건(`IMP-F037`) 유지**(하위 3개 항목 중 2건 조기 해소)로 판정되었으며 **Re-audit #1 신규 Pass 1 발견은 0건**입니다.

### 3.1 Pass 1 Findings Re-audit #1 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (7차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`IMP-F033` (Re-audit #1)** | 지도 툴바 한국어 7건 하드코딩(`hud.gd:513-532`) 및 `map_surface_hint` 정적 `"N:"` 단축키 하드코딩(`hud_ko.tres:55`) · `Minor` | **`Resolved`** | `game/scripts/hud.gd:545-566, 579`, `game/data/map_ko.tres:141-148`, `game/data/hud_ko.tres:55` | Python UI 스크립트 8종 정적 i18n 검사 + Godot `4.7.2` 독립 프로브(`#77`) + `tests/area_map.gd` + `art/review/map_forest.png` 육안 검수 | UI 스크립트 8종 전수 검사 `missing_hud=[]`, `missing_map=[]`, **`hardcoded_kr=[]` (0건)** 확인. `minimap`→`KEY_B` 리매핑 시 `MapSurfaceHint`에 `"B:"` 즉시 반영(`hint_has_B=true`). `map_forest.png` 푸터 `"보물 표시 전환"` 외부화 노출 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F034` (Re-audit #1)** | 지도 툴바 버튼 높이 `38px < 44px`(`designs.md:21`), 필터 OFF 글자색 미갱신·상태 미보존(`designs.md:34`) 및 범례 필터 미연동 · `Minor` | **`Resolved`** | `game/scripts/hud.gd:250-253, 277, 535, 543-572`, `game/scripts/area_map.gd:1179-1200, 1259-1327`, `game/data/map_ko.tres:148` | Godot `4.7.2` 독립 프로브(`#77`) + `tests/area_map.gd` 54조합 + `art/review/v060_phase2_map_forest.png`·`map_forest.png` 육안 검수 | 툴바 7개 버튼 전원 **`>= 44px`**(`Toolbar <44px=[]`). 필터 OFF 시 `font_color` `#f2c475`→`#bdc9bd`(`S.MUTED`) 전환, 지도 닫기→재오픈 후 필터·색상 모두 유지(`persisted_reopen=true, persisted_color=true`). 범례 비활성 감광 및 `보물 상자` 행 추가 후 **최악 18행 범례 54조합 가로/세로 클리핑·겹침 `0/54건`** 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F035` (Re-audit #1)** | `tasks/volume_up_060.md` Section 6 내부·구현 간 카르토그래피 베이크 해상도·순서 모순 (`512×448` vs 실제 `256×224`) · `Minor` | **`Resolved`** | `tasks/volume_up_060.md:156, 181` *(대조: `game/scripts/area_map.gd:461-653`)* | 문서↔구현 라인 1:1 대조(`#78`) | `tasks/volume_up_060.md:156`이 `256×224`(높이 격자 `261×229` 동등 해상도) 일괄 베이크(NW 힐셰이드·고도 색조·섬유 노이즈·`1.0m`/`0.5m` 등고선·`slope > 0.13` 암석 해칭·2계층 도로망) → `1024×896` 큐빅 업스케일 → 곡선 수면·개울·교량/여울·`grove_samples` 수관·세트피스·외곽 `34px` 비네팅 합성으로 `181`행 및 `area_map.gd:461-653`과 **100% 일치** | 없음 / 신규 Finding 없음 |
| **`IMP-F036` (Re-audit #1)** | `spec.md`·`designs.md` 등 기준 문서의 Phase 2 확정 계약 동기화 누락 (`_session_fog` 수명, `KEY_N` 입력표, `map_waypoint_travel` 경계, 실내 평면도 Phase 구분) · `Minor` | **`Resolved`** | `spec.md:11`, `designs.md:9, 71`, `tasks/volume_up_060.md:163, 191-200`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18, 21` | 기준 문서 5종↔`main.gd`·`hud_settings.gd`·`session.gd` 교차 대조(`#78`) | `spec.md:11` Phase 2 확정 계약 보강 및 마을 실내 평면도 **`(Phase 3 통합)`** 명시; `designs.md:9, 71` Phase 2 확정 계약 및 입력 표 `N` 행 추가; 5개 문서 전원 `_session_fog` 수명(*동일 슬롯 실행 세션 내 지역별 유지 — 귀환/사망/난이도 변경 시 보존, 타이틀 복귀/슬롯 전환/재시작 시 초기화; 원정 단위 초기화되는 활성 웨이포인트와 구분*) 통일 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F037` (Re-audit #1)** | `world.gd:413-428` `set_active_waypoints()` 활성 표석 FoW 24m 미개방 및 `minimap.gd:83` `World` 인스턴스 교체 캐시·`max_alpha` 예방 · `Info` | **`Deferred to Later Phase`** *(2/3 조기 해소, 1/3 Phase 4 이월 유지)* | `tasks/volume_up_060.md:189`, `game/scripts/minimap.gd:12, 84-93, 104`, `game/scripts/world/fog_of_war.gd:288`, `game/scripts/world.gd:413-428` | Godot `4.7.2` 동일 지역 `World` 교체·`max_alpha` 경계 프로브(`#80`) + 문서 추적 확인 | **조기 해소 2건**: (1) `minimap.gd:12, 84-93, 104` `_world_id = world.get_instance_id()` 캐시 키 반영(동일 지역 `w1→w2` 교체 시 `_world_id` 갱신 및 `w2.fog_image(44,28).a == 0.000` 확인); (2) `fog_of_war.gd:288` `clampf(max_alpha, 0.0, 1.0)` 정규화 반영(`-0.5→0.000`, `1.5→1.000`, `NAN→0.000`). **이월 유지 1건**: `world.gd:413-428` `set_active_waypoints()` 24m FoW 개방(`set_active_wp_rev=false`)은 `tasks/volume_up_060.md:189` Phase 4 Save Schema v5 연결 시 반영 예정 | Phase 4 Schema v5 연결 시 `set_active_waypoints()` 24m FoW 개방 검증 필요 / 신규 Finding 없음 |

- **Pass 1 Re-audit #1 신규 발견**: **0건**.

---

## 4. Pass 2: Debug / Engineering Quality (Re-audit #1)

직전 7차 감사의 Pass 2 Finding **8건(`DBG-F057` ~ `DBG-F064`)**을 재감사한 결과, **`Needs Fix` 7건(차단 Major 4/4 `DBG-F057`~`060` + Minor 3/3 `DBG-F061`~`063`) 전원 `Resolved`**, **`Deferred to Later Phase` 1건(`DBG-F064`) 유지**로 판정되었습니다. 한편 `DBG-F059` 리라이트 검수 과정에서 현 Phase 2 라이브 런타임에서는 미발현하는 API 엣지 결함 **비차단 `Minor` Known Issue 1건(`DBG-F065`)**을 신규 발굴해 Section 4.2에 기록합니다.

### 4.1 기존 Pass 2 Findings Re-audit #1 추적표 (`DBG-F057` ~ `DBG-F064`, 8건 — `AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (7차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`DBG-F057` (Re-audit #1)** | 마을→필드 전환 시 `_layout()` 미호출로 코너 미니맵이 우상단 위치 패널을 `41.3~76.0px` 가림 + 숨김 상태(`show_minimap=false`) 10Hz 갱신/베이크 누수 · **`Major`** | **`Resolved`** | `game/scripts/hud.gd:189-215, 300-304, 392-408, 424-434`, `game/scripts/hud_art.gd:200-208`, `tests/minimap_fow.gd:62-110` | 공식 QA `tests/minimap_fow.gd` (**63 checks**, `+40`, 0 fail) + `#77` 4조합 실전환 프로브 + `#82` 독립 프로브(`R1_F057`) + `v060_phase2_minimap_hud.png` 육안 검수 | 수동 `_apply_settings()` 미호출 실전환(마을→필드→귀환) 4조합 전원 비중첩(`1280×720·100/150%` **`gap=8.0px`**, `800×600·100/150%` **`gap=6.9px`**, `R1_F057 gap_800_150=6.9`); `hud_art.location_rect()` 단일 원천 도킹. `hidden_skip=true`(`hidden_baked=false`), `toggle_sync=true`, `modal_skip=true`, `close_sync=true` 확인 | 없음 / 신규 Finding 없음 |
| **`DBG-F058` (Re-audit #1)** | 지도 확대(`> 1.0x`) 시 마을 건물 `_draw_footprints()` 미클리핑 범례 침범(`+386.9px`) 및 필드 화면 밖 마커 강제 클램프·나침반 겹침·오클릭 순간이동 · **`Major`** | **`Resolved`** | `game/scripts/area_map.gd:310-312, 826-894, 958-1008, 1109-1138`, `tests/area_map.gd` | 공식 QA `tests/area_map.gd` (0 fail) + `#77` 확대/패닝 스위프 프로브 + `#82` 독립 프로브(`R1_F058`) + `v060_phase2_map_zoomed.png`·`map_town.png` 육안 검수 | 마을 확대 `1.0x/2.0x/2.5x/3.0x` `_clipped_footprints()` `Geometry2D.intersect_polygons()` 클리핑 후 외곽 돌출 정점 **`0건`**(`clipped_polys=18/7/1/1`, `town_out=0`, 구 `+386.9px` 완전 해소). 필드 `2.2x` 4개 패닝 중심 스위프에서 화면 밖 웨이포인트 컬링(`field_off_placed=0`)·`waypoint_at()` 나침반 모서리 차단(`compass_wp_hit=""`)·마커 겹침 **`0건`**. 54조합 `1.0x` `reserved_overlaps=0` | 없음 *(팬/줌 시 고정 월드 마커가 사용자 드래그로 HUD 오버레이 아래를 지나는 동작은 자연스러운 팬 동작 — Section 4.3 참고)* / 신규 Finding 없음 |
| **`DBG-F059` (Re-audit #1)** | `FogOfWar.build_image()` 동기 전체 재빌드가 실시간 필드 이동 시 `7.96~18.04ms`(p95 `8.47~24.00ms`) 메인 스레드 프레임 스파이크 유발 · **`Major`** | **`Resolved`** *(리라이트 API 엣지 결함 `DBG-F065` 별도 분리)* | `game/scripts/world/fog_of_war.gd:12-103, 170-322`, `game/scripts/world.gd:484-485`, `game/scripts/minimap.gd:12, 83-105`, `game/tests/fog_of_war_test.gd:78-166` | 공식 QA `fog_of_war_test.gd` (**30 checks**, `+15`, 0 fail) + `#80` 동치·부하 프로브 + `#82` 단독 유휴 CPU 벤치마크 | **성능**: 단독 유휴 CPU **`inc_median=0.026ms` (`p95=0.031ms < 0.5ms`)**, **`full_median=1.074ms` (`p95=1.235ms < 2.0ms`)**; `build.py` 내 `inc_median=0.025ms`/`p95=0.032ms`, `full_median=1.244ms`/`p95=1.490ms`; `#80` 단독 `0.027ms`/`0.032ms`, `0.957ms`/`1.104ms`; 병렬 부하 `0.053~0.062ms` — 구 `7.96~18.04ms` 대비 **~300~660배 단축**. **픽셀 동치성**: 정상 탐험(`diff_fresh=0, diff_ref=0`), 4모서리(`corners=0`), 상/좌 변(`edge_t=0, edge_l=0`), 중첩 원(`overlap=0`), 전체 개방(`full=0`), 무작위 비트셋 `load_bytes`(`rand=0`) 100% 동치. `minimap.gd:86` `world.fog_image()` 직접 재사용 확인 | **신규 비차단 Minor `DBG-F065`** 분리 (`reveal_circle()` `_reset_clean = false` 누락; 현 Phase 2 라이브 런타임 미발현) + Section 4.3 미사용 `_inv_weight_table` 메모 |
| **`DBG-F060` (Re-audit #1)** | 구 `interface.cfg` 업그레이드 시 신규 `minimap`(`KEY_N`) 단축키 충돌 해소 누락 및 타이틀 복귀 후 `prefs.reset()` 기본값 오염 · **`Major`** | **`Resolved`** | `game/scripts/hud_settings.gd:11, 16-32, 61, 109-114`, `game/tests/audit_regression_test.gd:109-169` | 공식 QA `audit_regression_test.gd` (**98 checks**, `+13`, 0 fail) + `#78` `REAUDIT1_PROBE` + `#82` 독립 프로브(`R1_F060`) | (1) 구 `dodge=KEY_N` 로드 → `dodge=KEY_N(78)` 보존·`minimap=KEY_B(66)` 자동 이동·15액션 중복 `0건`(`R1_F060 legacy_dodge=78 legacy_mini=66 collision=false`); (2) 연쇄 충돌 `dodge=KEY_N`+`hook=KEY_B` → `minimap=KEY_V(86)` 선택·중복 `0건`; (3) `skills=KEY_N` → 중복 `0건`; (4) `minimap`→`KEY_B`·`attack(LMB)`→`KEY_Z` 저장 후 신규 `Preferences.new().start()`→`reset()` 시 15종 전원 원 기본값(`minimap=KEY_N(78)`, `attack=LMB`) 복원(`reset_after_reload=78`); (5) `interface.cfg` 삭제 복원·손상/변조 거절 유지 | 없음 *(특수 레거시 `skills=KEY_N` 우선순위 참고는 Section 4.3 참조, 중복 0건)* / 신규 Finding 없음 |
| **`DBG-F061` (Re-audit #1)** | 마을 확대 축척 막대 `5 m` 고정 최대 `46.9%` 오차(`area_map.gd:1012-1029`) + 범례 `탐방로` 선/글자 54/54 겹침(`area_map.gd:1216-1217`) + 나침반 4방위 구현 · `Minor` | **`Resolved`** | `game/scripts/area_map.gd:1033-1038, 1049-1087, 1195, 1242, 1316-1317`, `tests/area_map.gd` | 공식 QA `tests/area_map.gd` + `#77` 프로브 + `#82` 독립 프로브(`R1_F058`) + 5종 캡처 육안 검수 | 마을 동적 축척 `[1, 2, 5, 10]`: `1.0x=5m`, `2.0x/2.5x/3.0x=2m` 전 구간 오차 **`0.00%`**(`town_scale_max_err=0.00%`, 구 `46.9%` 해소). 범례 `탐방로` `road_end_x + 2.0 <= text_x` **54/54 비중첩**(구 54/54 겹침 해소). 나침반 45° 보조 대각 침 4개 추가(8방위 완성, 캡처 육안 확인) | 없음 / 신규 Finding 없음 |
| **`DBG-F062` (Re-audit #1)** | 코너 미니맵 세로 `14.3%`(필드)/`27.3%`(마을) 종횡비 왜곡 + `text_scale` 미적용(`10px` 고정) + `800×600·150%` 축하 배너 겹침(`34.4×44.6px`) · `Minor` | **`Resolved`** | `game/scripts/minimap.gd:112-125, 144-148, 182-196`, `game/scripts/hud.gd:435-436, 724-743`, `game/scripts/guardian_poi.gd:8, 56-65`, `game/scripts/main.gd:62`, `tests/minimap_fow.gd:127-145` | 공식 QA `tests/minimap_fow.gd` (**63 checks**) + `#77` 보스바 활성 9조합 프로브 + `v060_phase2_minimap_hud.png` 육안 검수 | 필드 추적 창 **`112.0×112.0m`** 정사각(왜곡 `0.0%`), 마을 비율 유지 레터박스, `150%` 라벨 폰트 **`14px >= 12px`** + 배지 폭 클램프. **보스바 활성 주입 상태** 9조합(`3해상도 × 3배율`) + `GuardianPoi` 우측 4방향 실측에서 위치 패널·단축키·스킬바·축하 배너·POI 겹침 **`0/9건`** 확인 | 없음 *(`tests/minimap_fow.gd:136` 보스 미주입 관찰은 Section 4.3 참고)* / 신규 Finding 없음 |
| **`DBG-F063` (Re-audit #1)** | `world_test.gd:380-396` (`DBG-F056` 회귀 테스트) 과대 박스(`4.2×2.2×4.2m`)의 인접 슬롯 1(`3.18m`) 간섭으로 30/30(100%) False-Green · `Minor` | **`Resolved`** | `game/scripts/world/fields.gd:140-141`, `game/tests/world_test.gd:380-418` | 공식 QA `world_test.gd` (**211,280 checks**, 0 fail) + `#80` 전 6지역 결함 주입 프로브 + `#82` 독립 프로브(`R1_F063_R0`) | `fields.gd:140-141` `prop_slug` 메타 부여 및 `world_test.gd:380-418` `prop_slug` + 거리 `<= 3.6m` + `BIOME_COLLIDERS * 1.05` (±`0.08m`) + 박스 수 엄격 검증. 독립 결함 주입 실측: 정상 `normal_miss=0/30` → 슬롯 2 `CollisionShape3D` 35개 전부 비활성화 시 **`disabled_detected=30/30` (100% 탐지)**(`R1_F063_R0 5/5`) → R4 `prop_snow_ice_arch` 2-기둥 중 1개 기둥만 비활성화해도 **`5/5` (100%) 탐지** 확인 | 없음 / 신규 Finding 없음 |
| **`DBG-F064` (Re-audit #1)** | `AreaMap.chart_texture()` 1회 동기 CPU 베이크 `575~1,204ms` 메인 스레드 블로킹 및 Phase 3 실내 `_charts` 캐시 키 충돌·`FORMAT_L8` 예방 · `Info` | **`Deferred to Later Phase`** *(이월 유지)* | `tasks/volume_up_060.md:189` *(참조: `game/scripts/area_map.gd:443-448`)* | 문서 이월 추적 대조(`#77`) | `tasks/volume_up_060.md:189`에 Phase 3(`chart_id` 캐시 키·`FORMAT_L8` 가드) 및 Phase 6(cold 베이크 최적화) 이월 추적 정상 등재 확인 | Phase 3 실내 8곳 평면도 도입 직전 `chart_id` 캐시 키·`FORMAT_L8` 가드 선반영 필요 / 신규 Finding 없음 |

### 4.2 Re-audit #1 신규 발견 Finding (1건 — 비차단 `Minor` Known Issue)

#### [DBG-F065] `fog_of_war.gd:208-219` `reveal_circle()`의 `_reset_clean = false` 갱신 누락으로 `reset()` / `load_bytes(all_zeros)` / 색상·알파 변경 시 개방 픽셀 전체 소실

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: FoW 증분 이미지 상태 전이 (`game/scripts/world/fog_of_war.gd:121, 147, 208-219, 285-317`, `game/tests/fog_of_war_test.gd:78-166`)
- **Severity**: `Minor` *(비차단 Known Issue — 현 Phase 2 라이브 런타임 경로에서는 미발현)*
- **Status**: `Needs Fix`
- **Summary**: `DBG-F059` 성능 리라이트에서 도입된 `_reset_clean` 플래그가 `reset()`(`121`행)과 `load_bytes(all_zeros)`(`147`행)에서 `true`로 설정되지만, `reveal_circle()`(`208-219`행)이 `added > 0`일 때 `_reset_clean = false`로 해제하지 않아, `reset()`·`load_bytes(all_zeros)`·`fog_color`/`max_alpha` 변경과 결합된 3종 API 시퀀스에서 `update_image()`/`build_image()`가 이미 개방된 셀을 모두 불투명 안개로 덮어쓴다.
- **Evidence**:
  - `game/scripts/world/fog_of_war.gd:208-219`: `if added > 0:` 블록이 `revealed_count`, `version`, `_dirty_min_x/max_x/min_z/max_z`만 갱신하고 `_reset_clean = false`를 누락.
  - `game/scripts/world/fog_of_war.gd:291-306`:
    - `need_alloc` 경로(`291-295`행): `_reset_clean`이 `true`인 채 남아 `_dirty_all = not _reset_clean`이 `false`가 되므로 `302`행(`_reset_clean = false`)이 미실행된다. 첫 `update_image(c1)` 직후 `_dirty_max_x = -1`로 초기화된 상태에서 다른 색/알파로 `update_image(c2)`/`build_image(c2)`를 호출하면 `_rgba`가 전량 불투명(`_hidden_rgba_for`)으로 재할당된 뒤 `_dirty_all == false` · `_dirty_max_x == -1`로 알파 재계산이 완전히 생략된다.
    - `not need_alloc` + `_dirty_all` 경로(`297-306`행): 기존 버퍼가 할당된 상태에서 `reset()` 또는 `load_bytes(all_zeros)` → `reveal_circle()` → 동일 색 `update_image()`를 호출하면 `if _reset_clean and not need_alloc:`이 참이 되어 `_rgba = _hidden_rgba_for(fog_color, ma)`로 덮어쓴 뒤 `_dirty_*`를 초기화해 방금 개방한 셀을 통째로 유실한다.
  - **Godot `4.7.2` 2자 독립 실측 (`world-terrain` `#80` `WT-P2R1-001` 3종 재현 + `p1-verifier` `#82` 독립 교차 재현)**:
    1. **Case 1A (`update_image` → `reset()` → `reveal_circle` → `update_image(동일색)`)**: `#80` **`diffs=92, max_d=183, center(32,6).a=0.718`** (기대 `0.000`); `#82` **`XVER_WTP2R1001 case1a_center_a=0.718`**.
    2. **Case 1B (`new()` → `reveal_circle` → `update_image(c1)` → `build_image(c2)` — 실제 `World.build(0)` 객체 재현)**: `w1.fog_image(#cbb98f)` `ENTRY(32,50).a=0.000` → 직후 `w1.fog.build_image()`(`#c6b388` 기본색) 호출 시 `#80` **`ENTRY(32,50).a=0.718` (`revealed_count=60, diffs=96, max_d=183`)**; `#82` **`XVER_WTP2R1001 case1b_center_a=0.718`**.
    3. **Case 1C (`update_image` → `load_bytes(all_zeros)` → `reveal_circle` → `update_image(동일색)`)**: `#80` **`diffs=88, max_d=183, center(32,50).a=0.718`** (기대 `0.000`).
  - **비차단 근거 (전체 런타임 호출부 전수 검사)**: `game/scripts/` 전역 검색 결과 런타임 호출부는 `minimap.gd:86`(`world.fog_image(Color("#cbb98f"), 0.72)` 고정), `area_map.gd:167`(별도 `FogOfWar.new(raw)`에 `revealed_count > 0` 및 `Color("#cbb98f"), 0.72` 고정), `main.gd:185`(`update_image` 이전 비공백 `_session_fog`만 로드)뿐이며 런타임 `.reset()` 호출이 `0건`이므로 현 Phase 2 실제 게임플레이에서는 발현하지 않는다.
- **Expected**: `reset()`, `load_bytes(all_zeros)`, 또는 `fog_color`/`max_alpha` 변경 직후 `update_image()`/`build_image()`를 호출해도 현재 `bits`의 개방 상태와 100% 일치하는 페더링 이미지를 반환해야 한다.
- **Actual**: 상기 3종 API 시퀀스에서 모든 개방 셀의 알파가 미탐험 불투명 안개(`alpha = max_alpha`, 약 `0.718`)로 덮어써진다.
- **Impact**: 현 Phase 2 라이브 플레이 영향 없음(비차단 `Minor` Known Issue). 단, Phase 4 세이브 로드/초기화(`reset()` / 빈 세이브 `load_bytes(all_zeros)`) 또는 향후 FoW 색상·테마 동적 변경 시 안개 이미지가 전면 불투명화될 위험이 있다.
- **Suggested Fix**: `game/scripts/world/fog_of_war.gd:210` (`if added > 0:` 내부)에 `_reset_clean = false` 1줄을 추가하고, `game/tests/fog_of_war_test.gd`에 Case 1A(`reset→reveal→update`), Case 1B(`reveal→update(c1)→build(c2)`), Case 1C(`update→load_bytes(zeros)→reveal→update`) 회귀 단언을 보강한다. *(선택 정리: `fog_of_war.gd:13, 37, 64`의 미참조 `static var _inv_weight_table`도 함께 제거 가능.)*
- **Re-audit Method**: Godot `4.7.2 --headless`로 확장된 `game/tests/fog_of_war_test.gd` 및 Case 1A/1B/1C 독립 프로브를 실행해 전수 `diffs == 0` 및 중심 픽셀 알파 `0.000`을 확인한다.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#80` `WT-P2R1-001` 발굴 + `p1-verifier` `#82` 독립 재현 확정). `AI_AUDIT_DOC_STANDARD.md` Section 8·9에 따라 비차단 `Minor` Known Issue로 등록하며 Phase 2 `PASS`를 차단하지 않음; Phase 3 착수 초반 1줄 보강 권고.

### 4.3 비차단 참고 메모 (Finding 미승격 관찰 3건)

아래 3건은 결함이나 계약 위배가 아니거나 이미 독립 실측으로 무결성이 확보되어 개별 Finding으로 승격하지 않고 향후 유지보수 참고 메모로만 기록합니다.

1. **`game/scripts/hud_settings.gd:59-61` 레거시 `skills=KEY_N` 우선순위 관찰 (`#78`)**: `_keep_shortcut_free("skills", ...)`(`60`행)가 `_keep_shortcut_free("minimap", ...)`(`61`행)보다 먼저 호출되므로, 구 `interface.cfg`에 `skills=KEY_N`이 명시된 특수 경우에는 `skills`가 대체 키로 이동하고 `minimap`이 `KEY_N`을 유지한다. 단, 15액션 중복은 **0건**이며 모든 액션이 정상 동작하므로 기능·충돌 결함이 아니다.
2. **`tests/minimap_fow.gd:136` 축하 배너 테스트의 보스 미주입 경로 (`#77`)**: `tests/minimap_fow.gd:136`은 `info["boss"]`를 주입하지 않아 상단 `top_y=18` 경로만 실행한다. 단, 본 Re-audit #1에서 `props-map-ui`(`#77`)가 `boss` 활성 주입 상태(`top_y=111`) 포함 9조합 + `GuardianPoi` 우측 4방향을 독립 실측해 **`0/9건` 비중첩**을 확정했다. 향후 테스트 보강 시 `info["boss"]` 주입 1건을 추가하면 커버리지가 더욱 견고해진다. *(참고: 확대 지도에서 사용자가 임의로 `player`/`arena` 같은 고정 월드 좌표를 우상단 나침반·좌하단 축척 바로 아래로 드래그할 때 고정 마커가 HUD 오버레이 아래를 지나는 것은 팬/줌 지도의 자연스러운 동작이며 화면 밖 컬링·오클릭 결함과 무관함.)*
3. **`game/scripts/world/fog_of_war.gd:13, 37, 64` 미참조 `static var _inv_weight_table` 잔존 (`#80`, `#82`)**: `_ensure_tables()`가 1회 3,584요소를 채우나 정수 LUT(`_alpha_lut_for()`) 전환 이후 읽는 곳이 없다. 런타임 성능·정확도 영향은 없으며 `DBG-F065` 1줄 보강 시 함께 정리할 수 있다.

---

## 5. Pass 3: Security (Re-audit #1)

직전 7차 감사의 Pass 3 Finding **2건(`SEC-F009`, `SEC-F010`)** 모두 **`Resolved`**로 검증되었으며, 기존 Phase 2 보안 경계·Save Schema v4·`_session_fog` 격리 무회귀 확인 결과 **Re-audit #1 신규 보안 발견은 0건(보안 차단 0건)**입니다.

### 5.1 기존 Pass 3 Findings Re-audit #1 추적표 (`SEC-F009` ~ `SEC-F010`, 2건 — `AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (7차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`SEC-F009` (Re-audit #1)** | `fog_of_war.gd:57-91` `reveal_circle()` `NAN`/`INF` 입력 미검증 상태 오염 및 `is_revealed()`/`_fog_revealed_local()` 비유한 가드 누락 · `Minor` | **`Resolved`** | `game/scripts/world/fog_of_war.gd:162-173`, `game/scripts/area_map.gd:243-245`, `game/tests/fog_of_war_test.gd:48-77` | 공식 QA `fog_of_war_test.gd` (**30 checks**, 0 fail) + `#80` 10조합 주입 프로브 + `#82` 독립 프로브(`R1_SEC009`) | `is_revealed()`, `reveal_circle()`, `_fog_revealed_local()` 전원 `is_finite()` 선행 가드 + `minf(radius, 1024.0)` 상한 적용. 셀 `(0,0)`을 의도 개방한 상태에서 `NAN`/`±INF`/음수/`0` 반경 10조합 주입 시 **`reveal_fails=0`, `is_rev_bad=false`, `am_bad=false`** (`R1_SEC009 bad=0`). `fog_of_war_test.gd:48-77` 8종 비유한/음수 입력 + `to_bytes()`/`load_bytes()` 양방향 변조 격리 통과 | 없음 / 신규 Finding 없음 |
| **`SEC-F010` (Re-audit #1)** | `main.gd:275-286` `_service_context()`의 `error_layer` 가드 누락(`can_map_travel() == true`) 및 `audit_regression_test.gd:103` `UI_ACTIONS` `minimap`/`use_potion` 회귀 누락 · `Minor` | **`Resolved`** | `game/scripts/main.gd:276-278`, `game/tests/audit_regression_test.gd:95-106`, `tests/area_map.gd` | 공식 QA `audit_regression_test.gd` (**98 checks**, 0 fail) + `tests/area_map.gd` + `#78` `REAUDIT1_PROBE` + `#82` 독립 프로브(`R1_SEC010`) | `main.gd:277` `_service_context()`에 `or is_instance_valid(error_layer)` 가드 추가. Region 0 `wp_entry` 앞 지도 오픈 후 `_show_retry()`로 `error_layer` 활성 시 **`can_map_travel()==false`**, **`service_at("waypoint")==false`**(`R1_SEC010 err_can_map=false err_svc_wp=false`), `_command("map_waypoint_travel")`/`_command("waypoint_travel")` 모두 차단 → `_retry_saves()` 해제 후 `true` 복귀 확인. `audit_regression_test.gd:104-106` `Preferences.UI_ACTIONS` 6종(`use_potion`, `interact`, `inventory`, `skills`, `map`, `minimap`) 전원 LMB/`Space` 거절 통과 | 없음 / 신규 Finding 없음 |

### 5.2 Phase 2 보안 경계 · Save Schema v4 · `_session_fog` 무회귀 확인

- **`map_waypoint_travel` & `waypoint_travel` 실행 경계 (`game/scripts/main.gd:384-458`, `game/scripts/session.gd:29-45`)**: 원격 `waypoint_travel` 차단(`SEC-F006` 보존), 유효 `map_waypoint_travel` 시 `player.interrupt_action()`(`_move==""`, `collision_mask==5`, `_dodge_safe==false`)·도착 FoW 개방·`_session_fog[0]` 동기화·패널 닫기 무회귀 확인(`#78`).
- **Save Schema v4 무손실 및 `_session_fog` 격리 (`game/scripts/slot_store.gd` 무변경)**: `git diff HEAD -- game/scripts/slot_store.gd` **0줄**, 디스크 커밋 `slot-v4-*.sav`에서 `schema==4`, `routes.size()==30`, `fog_of_war`·`waypoints` 키 **0건** 재확인. 슬롯 2 전환(`_load_slot(2, ...)`) 및 타이틀 복귀(`_leave_for_title()`) 시 `_session_fog.clear()` 및 슬롯 간 FoW 미누수 재확인(`#78`).
- **배포 패키지 경계**: `GarbageHero-v0.5.0-windows-x86_64.zip` 스모크에서 `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`pin.svg` 포함, `.mcp/` 및 `tests/` 미포함) 재확인(`#82`).
- **Pass 3 Re-audit #1 신규 발견**: **0건**.

---

## 6. Cross-Pass Conflicts (Re-audit #1)

직전 7차 감사의 활성 Cross-Pass Conflicts **2건(`XPF-F009`, `XPF-F010`)** 모두 원인 Finding이 전수 해소되어 **`Resolved`**로 종결되었습니다. **현재 활성 Cross-Pass Conflicts는 0건**입니다.

### [XPF-F009] (Re-audit #1) 미니맵 41/41 QA·시각 캡처 통과 주장 vs 실플레이 마을→필드 전환 `41.3~76.0px` 겹침·숨김 10Hz/베이크 누수·실시간 `build_image()` `7.96~24.00ms` 프레임 스파이크 충돌

- **Related Findings**: `DBG-F057` (`Resolved`), `DBG-F059` (`Resolved`), `DBG-F062` (`Resolved`), `IMP-F036` (`Resolved`)
- **Status (Re-audit #1)**: **`Resolved`** *(7차 `Hold` → 해소)*
- **Conflict (7차 원 충돌)**: Implementation Pass의 기능 구현·QA/정적 캡처 통과 주장과 Debug Pass의 실플레이 마을→필드 전환 겹침(`41.3~76.0px`)·숨김 10Hz/베이크 누수·`build_image()` `7.96~24.00ms` 프레임 스파이크가 충돌함.
- **Resolution (Re-audit #1 해소 근거)**:
  - `DBG-F057` 해소: `hud.gd:189-215, 300-304, 392-408, 424-434`·`hud_art.gd:200-208` 시정으로 `_apply_settings()` 미호출 실전환 4조합 비중첩(`gap=6.9~8.0px`) 및 숨김/모달 미베이크·즉시 동기화가 `tests/minimap_fow.gd`(**63 checks**)와 독립 프로브(`#77`, `#82`)로 입증됨.
  - `DBG-F059` 해소: `fog_of_war.gd` 정적 LUT·RGBA8 버퍼·dirty 증분 갱신 및 `minimap.gd:86` `world.fog_image()` 재사용으로 단독 유휴 증분 **`0.026ms` (p95 `0.031ms < 0.5ms`)**·전체 **`1.074ms` (p95 `1.235ms < 2.0ms`)** 및 픽셀 100% 동치가 입증됨(`game/tests/fog_of_war_test.gd` **30 checks**). *(신규 비차단 API 엣지 `DBG-F065`는 라이브 호출부 미발현으로 충돌을 재유발하지 않음.)*
  - 연계 `DBG-F062`(`112×112m`·`150%` `14px`·보스바 활성 9조합 비중첩) 및 `IMP-F036`(_session_fog 수명 5개 문서 통일) 역시 전원 해소되어 Pass 1과 Pass 2 판정이 완전히 합치함.
- **Gate Impact**: **None (해소 완료)**.
- **Required Fix Before PASS**: **없음 (완료)**.

---

### [XPF-F010] (Re-audit #1) 지도 줌/패닝·클릭 이동·`KEY_N` 완료 주장 vs 확대 마을 범례 침범·필드 화면 밖 오클릭/나침반 겹침·구 설정 `KEY_N` 충돌/`reset()` 불능 충돌

- **Related Findings**: `DBG-F058` (`Resolved`), `DBG-F060` (`Resolved`), `DBG-F061` (`Resolved`), `IMP-F033` (`Resolved`), `IMP-F034` (`Resolved`), `SEC-F010` (`Resolved`)
- **Status (Re-audit #1)**: **`Resolved`** *(7차 `Hold` → 해소)*
- **Conflict (7차 원 충돌)**: Implementation/Security Core Pass의 줌/패닝·`map_waypoint_travel` 보안·`KEY_N` 구현 통과와 Debug/Input Boundary Pass의 확대 마을 범례 침범(`+386.9px`)·필드 화면 밖 오클릭/나침반 겹침·구 `interface.cfg` `KEY_N` 이중 바인딩·타이틀 복귀 후 `reset()` 오염이 충돌함.
- **Resolution (Re-audit #1 해소 근거)**:
  - `DBG-F058` 해소: `area_map.gd:310-312, 826-894, 958-1008, 1109-1138` 시정으로 마을 `2.0x~3.0x` 외곽 돌출 `0건`, 필드 `2.2x` 화면 밖 마커 컬링·나침반 모서리 `waypoint_at() == ""`·54조합 `reserved_overlaps == 0` 및 재촬영 `v060_phase2_map_zoomed.png` 육안 검증 완료(`#77`, `#82`).
  - `DBG-F060` 해소: `hud_settings.gd:11, 16-32, 61, 109-114` 시정으로 구 `interface.cfg` `KEY_N` 충돌 0건(`legacy_dodge=78, legacy_mini=66`) 및 타이틀 복귀 후 `prefs.reset()` 15종 원 기본값 복원(`reset_after_reload=78`)이 `audit_regression_test.gd`(**98 checks**)와 독립 프로브(`#78`, `#82`)로 입증됨.
  - 연계 `DBG-F061`(마을 축척 `0.00%` 오차·`탐방로` 54/54 비중첩·8방위 나침반), `IMP-F033`(하드코딩 0건·`KEY_B` 동적 힌트), `IMP-F034`(`44px`·필터 보존·`보물 상자` 18행 범례 54/54 비중첩), `SEC-F010`(`_service_context()` `error_layer` 차단·`UI_ACTIONS` 6종 회귀) 전원 해소로 3-Pass 판정이 완전히 합치함.
- **Gate Impact**: **None (해소 완료)**.
- **Required Fix Before PASS**: **없음 (완료)**.

---

## 7. Required Fixes Before PASS

### 7.1 차단 항목: **0건 — Phase 2 `PASS` 달성**

- `AI_AUDIT_DOC_STANDARD.md` Section 9 기준에 따라 Phase 2 통과를 차단하는 **`Critical` / `Major` / 보안 경계 / 활성 Cross-Pass Conflicts / `Needs Spec Clarification` 항목은 모두 0건**입니다.
- 직전 7차 감사의 P0 차단 Major 4건(`DBG-F057`~`060`)과 P1 권장 Minor 9건(`IMP-F033`~`036`, `DBG-F061`~`063`, `SEC-F009`~`010`) 전수(13/13)가 시정 및 재검증되어 **Phase 2 게이트 `PASS`를 달성**했습니다.

### 7.2 비차단 후속 권장 항목 (Phase 3 착수 초반 선행 정리 — Phase 2 PASS 미차단)

아래 2건은 Phase 2 `PASS`를 막지 않으나, Phase 3 실내 확장 및 Phase 4 세이브 연동을 앞두고 Phase 3 착수 초반에 선행 반영할 것을 권고합니다.

| 구분 | Finding ID | 심각도 / 상태 | 대상 파일 · 줄번호 | 권장 작업 요약 |
| --- | --- | :---: | --- | --- |
| **비차단 Known Issue (신규 1건)** | **`DBG-F065`** | `Minor` / `Needs Fix` *(비차단)* | `game/scripts/world/fog_of_war.gd:208-219`, `game/tests/fog_of_war_test.gd` | `reveal_circle()` `if added > 0:` 내부(`210`행)에 `_reset_clean = false` 1줄 추가 및 Case 1A/1B/1C 회귀 단언 3종 보강 *(선택: `13, 37, 64`행 미사용 `_inv_weight_table` 정리)* |
| **Phase 3 선행 권장 (이월 항목)** | **`DBG-F064`** *(Phase 3 부분)* | `Info` / `Deferred to Later Phase` | `game/scripts/area_map.gd:443-448, 467, 660` | Phase 3 실내 8곳 평면도 도입 직전 `AreaMap._charts` 캐시 키에 `chart_id`(실내/스테이지 식별자) 추가 및 `mask.get_format() != Image.FORMAT_L8` 방어 가드 반영 *(cold 베이크 최적화는 Phase 6 유지)* |

---

## 8. Accepted Risks

### 8.1 Phase 2 Re-audit #1 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 구분 안내 1: 비차단 `Known Issues` (1건 — `Accepted Risk` 아님)

아래 항목은 위험 수용이 아니라 현 Phase 2 라이브 런타임에서 미발현하는 비차단 `Minor` 결함으로, Phase 3 착수 초반 1줄 보강 및 회귀 검증이 예정된 **`Known Issue`**입니다.

| Finding ID | 출처 회차 | 심각도 | Status | 대상 파일 · 줄번호 | 비차단 근거 및 해소 예정 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F065`** *(신규)* | 8차 (Phase 2 Re-audit #1) | `Minor` | `Needs Fix` *(비차단 Known Issue)* | `game/scripts/world/fog_of_war.gd:208-219` | 현 Phase 2 런타임 호출부 전부(`minimap.gd:86`, `area_map.gd:167`, `main.gd:185`) 고정 색 `#cbb98f, 0.72` 및 `.reset()` 미호출로 라이브 영향 **0건**. Phase 3 착수 초반 `_reset_clean = false` 1줄 + Case 1A/1B/1C 회귀 테스트 보강 권고 |

### 8.3 구분 안내 2: `Deferred to Later Phase` 이월 추적 항목 (`Accepted Risk` 아님)

아래 항목은 위험 수용이 아니라 후속 Phase의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** 항목입니다.

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F037`** *(Re-audit #1 갱신)* | 7차 (Phase 2) | `Info` | **Phase 4** | `tasks/volume_up_060.md:189`, `tasks/volume_up_060.md:142, 162` | **2/3 조기 해소 확인**(`minimap.gd` `_world_id` 캐시 키, `fog_of_war.gd:288` `clampf(max_alpha, 0.0, 1.0)`). 잔여 1건 `world.gd:413-428` `set_active_waypoints()` 24m FoW 개방은 Phase 4 Save Schema v5 웨이포인트·FoW 영구 저장 연결 시 통합 검증 |
| **`DBG-F064`** | 7차 (Phase 2) | `Info` | **Phase 3 / Phase 6** | `tasks/volume_up_060.md:189`, `tasks/volume_up_060.md:55, 76-78, 143` | Phase 3 실내 8곳 평면도 도입 전 `_charts` `chart_id` 캐시 키·`FORMAT_L8` 가드 적용, Phase 6 성능 게이트에서 cold `575~1,204ms` 베이크 최적화 검토 |
| `IMP-F031` *(기존)* | 5~6차 | `Minor` | **Phase 2~3** | `tasks/volume_up_060.md:141` | 비산림 바이옴 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`) 테마 분기 — Phase 3 폴리시 시 바이옴 시각 캡처 재검수 |
| `IMP-F032` *(기존)* | 5~6차 | `Info` | **Phase 4** | `tasks/volume_up_060.md:142`, `spec.md:8`, `designs.md:8`, `IMPLEMENTATION_SUMMARY.md:7-8`, `DESIGN_DECISIONS.md:14` | Phase 1 웨이포인트 원정 단위 비영속 운영·`world.set_active_waypoints()` 허용 목록 선반영(`SEC-F008`) 유지; Phase 4 Save Schema v5 영구 저장 연결 시 통합 검증 |
| `DBG-F054` *(기존)* | 5~6차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78, 143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — Phase 6 성능 게이트 연계 |
| `DBG-F036` *(기존)* | 4~6차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77, 143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(v0.6.0 최종 릴리스 전 필수 재측정) |
| `SEC-F007` *(기존 `Verified`)* | 5~6차 | `Info` | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8, 24` | 현시점 `.pck` 비혼입·54종 SVG `0 failures` 검증 유지; Phase 6 `*.blend,*.blend1` 방어 배제 및 `.pck` 55 GLB/`res://tests`/동적 SVG 스모크 확장 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`, `IMP-F027` Notes)은 `docs/audit/audit_report_4.md`~`7.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Needs Spec Clarification

### 활성 `Needs Spec Clarification` 항목: **0건**

- Phase 2 구현 요구사항, 카르토그래피 베이크 사양(`tasks/volume_up_060.md:156, 181`), Phase 2/3 실내 평면도 경계(`spec.md:11`), `_session_fog` 생명주기(5개 문서 통일), `KEY_N` 입력 계약(`designs.md:71`) 및 보안 경계(`map_waypoint_travel` vs `waypoint_travel`, Save Schema v4)가 모두 문서·코드·테스트 간에 1:1로 확정되어 기획 질의가 필요한 불명확 항목은 **0건**입니다.

---

## 10. Re-audit Checklist

### 10.1 `docs/audit/audit_report_7.md` Section 10 전체 완료 확인표 (Re-audit #1 검증 완료)

#### P0 차단 Major 4건 정량 게이트 (4/4 완료)

- [x] **`DBG-F057` 해소 확인**: 수동 `_apply_settings()` 미호출 마을→필드→귀환 실전환 4조합(`1280×720`/`800×600` × `100%`/`150%`) 전원 비중첩(`gap=6.9~8.0px`); `show_minimap=false` 및 모달 열림 중 `AreaMap._charts` 미베이크(`hidden_baked=false`)·`update_state()` 미실행, 토글 ON·모달 닫힘 즉시 동기화 확인 (`tests/minimap_fow.gd` **63 checks**).
- [x] **`DBG-F058` 해소 확인**: `Town 2.0x`/`2.5x`/`3.0x` 건물 폴리곤 외곽 돌출 **0건**(`town_out=0`), `Field 2.2x` 화면 밖 마커·웨이포인트 강제 클램프 **0건**(`field_off_placed=0`), 나침반 장미 겹침 **0건**, 화면 밖 웨이포인트 `waypoint_at() == ""`(`compass_wp_hit=""`), 54조합 `reserved_overlaps == 0` (`tests/area_map.gd` + `art/review/v060_phase2_map_zoomed.png` 육안 검수).
- [x] **`DBG-F059` 해소 확인**: Godot `4.7.2` 단독 유휴 CPU 벤치마크에서 FoW 증분 갱신 중앙값 **`0.026ms` / p95 `0.031ms < 0.5ms`**, 최초 전체 빌드 중앙값 **`1.074ms` / p95 `1.235ms < 2.0ms`** 달성 및 정상/경계/모서리/중첩/랜덤 픽셀 100% 동치 확인 (`game/tests/fog_of_war_test.gd` **30 checks**).
- [x] **`DBG-F060` 해소 확인**: 구 v0.5.0 `interface.cfg`(`dodge=["key", KEY_N]`) 로드 시 `dodge == KEY_N(78)` 보존·`minimap == KEY_B(66)` 자동 이동(충돌 **0건**, 연쇄 충돌·`skills=KEY_N` 포함); `minimap`→`KEY_B`·`attack`→`KEY_Z` 저장 후 타이틀 복귀(`Preferences.new().start()`)→`prefs.reset()` 시 15종 전원 원 기본값(`minimap == KEY_N(78)`, `attack == LMB`) 복원 확인 (`game/tests/audit_regression_test.gd` **98 checks**).

#### P1 권장 Minor 9건 정량 게이트 (9/9 완료)

- [x] **`SEC-F009`**: `is_revealed()`, `reveal_circle()`, `_fog_revealed_local()` `is_finite()` 가드 및 `minf(radius, 1024.0)` 상한; `NAN`/`±INF`/음수/`0` 반경 10조합 주입 `reveal_fails=0`, `is_rev_bad=false`, `am_bad=false` + `fog_of_war_test.gd:48-77` 통과.
- [x] **`SEC-F010`**: `main.gd:277` `_service_context()` `error_layer` 가드로 `error_layer` 활성 시 `can_map_travel()==false`·`service_at("waypoint")==false` 확인 및 `audit_regression_test.gd:104-106` `Preferences.UI_ACTIONS` 6종 전원 LMB/`Space` 차단 통과.
- [x] **`DBG-F063`**: `fields.gd:140-141` `prop_slug` 메타 및 `world_test.gd:380-418` 엄격 검증(211,280 checks) + 전 6지역 슬롯 2 비활성화 주입 **`30/30` (100%)** 및 R4 1기둥 비활성화 **`5/5` (100%)** 탐지 확인.
- [x] **`DBG-F061`**: 마을 `1.0x~3.0x` 동적 축척 오차 **`0.00%`**, 54조합 범례 `탐방로` `road_end_x + 2.0 <= text_x` **54/54 비중첩**, 8방위 나침반 대각 침 4개 렌더 확인.
- [x] **`DBG-F062`**: 미니맵 필드 `112.0×112.0m` 정사각 추적(마을 비율 유지 레터박스), `150%` 라벨 `14px >= 12px` 및 배지 폭 클램프, 보스바 활성 주입 9조합 축하 배너·`GuardianPoi`↔미니맵 겹침 **0/9건** 확인.
- [x] **`IMP-F033`**: UI 스크립트 8종 한국어 리터럴 하드코딩 **0건**(`hardcoded_kr=[]`) 및 `minimap`→`KEY_B` 변경 시 `MapSurfaceHint` `"B:"` 동적 반영 확인.
- [x] **`IMP-F034`**: 지도 툴바 버튼 7개 `>= 44px`, 필터 OFF `font_color` `#f2c475`→`#bdc9bd` 전환, 재오픈 후 필터·색상 유지, 범례 감광 및 `보물 상자` 행 추가 포함 18행 범례 54/54 비중첩·무클리핑 확인.
- [x] **`IMP-F035` / `IMP-F036`**: `tasks/volume_up_060.md:156, 163, 181, 189, 191-200`, `spec.md:11`, `designs.md:9, 71`, `DESIGN_DECISIONS.md:27`, `IMPLEMENTATION_SUMMARY.md:18, 21`과 코드 1:1 정합 확인.

#### 공식 빌드 · QA · 패키지 스모크 · 시각 캡처 · XPF 최종 게이트 (전수 완료)

- [x] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`**, 소요 `896.959s`, 공식 QA **41/41 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root`, Windows 패키지 기동·마법사 생성·이어하기 PASS (`<TEMP>` 삭제 완료).
- [x] Forward+ Vulkan 시각 캡처 5종 재검수 완료: `art/review/v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`, `map_forest.png`, `map_town.png`.
- [x] `XPF-F009`, `XPF-F010` **2/2 `Resolved`** 전환 및 활성 Cross-Pass Conflicts **0건**.

### 10.2 후속 추적 체크리스트 (Phase 3 착수 초반 및 Phase 3~6 이월)

- [ ] **Phase 3 착수 초반 (`DBG-F065`, 비차단 Minor Known Issue)**: `game/scripts/world/fog_of_war.gd:210` (`if added > 0:` 내부)에 `_reset_clean = false` 1줄 추가 + `game/tests/fog_of_war_test.gd`에 Case 1A(`reset→reveal→update`), Case 1B(`reveal→update(c1)→build(c2)`), Case 1C(`update→load_bytes(zeros)→reveal→update`) `diffs == 0` 회귀 단언 추가 *(선택: `fog_of_war.gd:13, 37, 64` 미사용 `_inv_weight_table` 정리)*.
- [ ] **Phase 3 실내 8곳 평면도 도입 직전 (`DBG-F064` Phase 3 부분)**: `game/scripts/area_map.gd:443-448` `_charts` 캐시 키에 `chart_id` 추가 및 `467, 660`행 `mask.get_format() != Image.FORMAT_L8` 방어 가드 추가 후 실내 8곳 전환 시 캐시 충돌 0건 검증.
- [ ] **Phase 3 폴리시 (`IMP-F031`)**: 비산림 바이옴 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`) 테마 분기 적용 및 바이옴 시각 캡처 재검수.
- [ ] **Phase 4 Save Schema v5 (`IMP-F037` 잔여 1건 · `IMP-F032`)**: `world.gd:413-428` `set_active_waypoints()`에 각 활성 표석 위치 `fog.reveal_circle(wp.pos, 24.0)` 추가 및 `waypoints`/`fog_of_war` 영구 저장·복원 통합 검증.
- [ ] **Phase 6 최종 릴리스 (`DBG-F054` · `DBG-F036` · `DBG-F064` Phase 6 부분 · `SEC-F007`)**: MultiMesh/GLB/cold 베이크 최적화, 공식 Windows 릴리스 지옥 3·화산 41액터 120초 GPU 벤치마크(`p95 ≤ 16.7ms`), `export_presets.cfg` `*.blend,*.blend1` 배제 및 `.pck` 확장 스모크 검증.

---

## 11. Final Decision

### Final Decision: **`PASS`**

#### Decision Rationale

1. **7차 `Needs Fix` 13/13 (100%) 및 활성 Cross-Pass Conflicts 2/2 완전 해소**: Phase 2 `HOLD` 사유였던 차단 `Major` 4건(`DBG-F057`, `DBG-F058`, `DBG-F059`, `DBG-F060`)과 권장 `Minor` 9건(`IMP-F033`~`036`, `DBG-F061`~`063`, `SEC-F009`~`010`), 그리고 `XPF-F009`·`XPF-F010` 2건이 모두 코드 수정·회귀 테스트 확대·독립 정량 프로브·재촬영 시각 캡처 5종으로 교차 입증되었습니다.
2. **공식 빌드 · 전체 QA 41종 · Windows 패키지 스모크 무결성**: 단일 공식 명령 `python scripts/build.py --target windows --output <TEMP> --test --smoke`가 `rc=0`(`896.959s`)으로 완료되었고, 공식 QA **41/41 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` 및 패키지 기동·마법사 생성·이어하기 스모크를 통과했습니다.
3. **게이트 차단 항목 0건 (`AI_AUDIT_DOC_STANDARD.md` Section 9 충족)**: Critical **0**, Major **0**, `Needs Spec Clarification` **0**, Security 차단 **0**, 활성 Cross-Pass Conflicts **0**이며, 신규 발굴된 **`DBG-F065`**는 현 Phase 2 런타임에서 미발현하는 비차단 `Minor` Known Issue로 Section 8.2 및 Section 10.2에 명시적으로 추적 분리되었습니다.

#### Remaining Non-blocking Risks

- **비차단 Known Issue 1건 (`DBG-F065`, Minor)**: `fog_of_war.gd:208-219` `reveal_circle()`의 `_reset_clean = false` 누락으로, 현 Phase 2 라이브 호출부에서는 발현하지 않으나 Phase 4 세이브 초기화/색상 변경 전 1줄 보강 및 회귀 테스트 추가가 필요합니다.
- **후속 Phase 이월 항목 (Section 8.3)**: Phase 3 실내 8곳 평면도 도입 시 `DBG-F064`의 `_charts` `chart_id` 캐시 키·`FORMAT_L8` 가드를 선행 반영해야 하며, `IMP-F031`(Phase 3), `IMP-F037` 잔여 1건·`IMP-F032`(Phase 4), `DBG-F054`·`DBG-F036`·`DBG-F064`(cold 베이크)·`SEC-F007`(Phase 6)은 각 Phase 게이트에서 검증합니다.

#### Phase 3 Entry Recommendation

- **Phase 3 진입 승인 권고**: v0.6.0 Phase 2(고해상도 카르토그래피·줌/패닝/필터·`map_waypoint_travel` 보안 경계·`64×56` 448B 증분 FoW·실시간 코너 미니맵)의 모든 게이트가 **`PASS`**로 마감되었으므로 **Phase 3(마을 `96×80m` 확장 · 실내 8곳 · 여관)** 작업에 진입할 것을 승인 권고합니다. Phase 3 첫 커밋/작업 단위 초반에 **`DBG-F065` 1줄 보강**과 **`DBG-F064` `chart_id` 캐시 키 선반영**을 함께 정리하면 가장 안전합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 2 Re-audit #1에서 직전 7차 감사(`docs/audit/audit_report_7.md`)의 차단 Major 4건(`DBG-F057`~`060`)과 권장 Minor 9건(`IMP-F033`~`036`, `DBG-F061`~`063`, `SEC-F009`~`010`) 전수(13/13)가 완벽히 해소되었고, 특히 `FogOfWar` 증분 갱신 ~300~660배 가속(`0.026ms`/`p95 0.031ms`), `tests/minimap_fow.gd`(63 checks)·`game/tests/audit_regression_test.gd`(98 checks)·`game/tests/fog_of_war_test.gd`(30 checks) 회귀 보강, 공식 QA **41/41 PASS** 및 Windows 패키지 스모크·시각 캡처 5종까지 모두 통과해 **최종 판정 `PASS` — Phase 3 진입 승인 권고**를 드립니다.

Phase 3 작업을 시작하실 때 초반 정리 단계로 아래 2가지 소규모 예방 보강(신규 비차단 Known Issue **`DBG-F065`** 1줄 수정 + Phase 3 실내 8곳 도입 전 **`DBG-F064`** 캐시 키 준비)을 먼저 반영하시면 Phase 3~4 작업 중 회귀를 원천 방지할 수 있습니다.

```text
docs/audit/audit_report_8.md의 v0.6.0 Phase 2 Re-audit #1 최종 감사 결과(최종 판정: PASS, 7차 Needs Fix 13/13 전원 Resolved, XPF 2/2 Resolved, 공식 QA 41/41 PASS 및 Windows 패키지 스모크 PASS, Phase 3 진입 승인 권고)를 읽으세요.
본 보고서의 비차단 Known Issue 1건과 Phase 3 선행 권장 항목을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md) 및 실제 코드와 대조한 뒤, Phase 3(마을 96×80m 확장 · 실내 8곳 · 여관) 착수 초반에 아래 2건을 먼저 정리하고 Phase 3 본 구현을 진행해 주세요.

1. DBG-F065 (비차단 Minor Known Issue — game/scripts/world/fog_of_war.gd:208-219, game/tests/fog_of_war_test.gd):
   - reveal_circle()의 `if added > 0:` 블록(210행 부근)에 `_reset_clean = false` 1줄을 추가해 reset() / load_bytes(all_zeros) / fog_color·max_alpha 변경 시 update_image()·build_image()가 개방 픽셀을 불투명 안개로 덮어쓰는 API 엣지 결함을 보강하세요.
   - game/tests/fog_of_war_test.gd에 Case 1A(update→reset→reveal→update), Case 1B(reveal→update(c1)→build(c2)), Case 1C(update→load_bytes(zeros)→reveal→update) 회귀 단언(diffs == 0)을 추가하세요.
   - (선택 정리) fog_of_war.gd:13, 37, 64의 미참조 static var _inv_weight_table도 함께 정리할 수 있습니다.

2. DBG-F064 Phase 3 선행 반영 (game/scripts/area_map.gd:443-448, 467, 660):
   - Phase 3 실내 8곳 평면도를 도입하기 전에 AreaMap._charts 캐시 키에 스테이지/실내 식별자(예: data.get("chart_id", region))를 포함하고, mask.get_format() != Image.FORMAT_L8 방어 가드를 추가해 동일 크기 실내 간 차트 캐시 충돌을 방지하세요.

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. 수정 후 관련 테스트(fog_of_war_test.gd, area_map.gd 등)와 공식 빌드·QA 검증을 실행해 결과를 기록해 주세요.
```
