# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 3 정밀 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 3 정밀 감사 + `audit_report_8.md` 선행 보강 3건 Re-audit** (9차 보고서, 야외 `96×80m` 수레마을·독립 실내 8곳·여관 숙박/버프·21종 GLB·56종 SVG·평면도/미니맵 통합 전수 감사 및 Phase 4 진입 게이트 판정) · 2026-12-19 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (수정 추적 **54개** · 미추적 **400개** = 총 **454건**, 본 보고서 작성 전 기준; `game/scripts/slot_store.gd` **`git diff HEAD` 0줄** Save Schema v4 무변경 보존) |
| **기준 문서** | `docs/audit/audit_report_8.md`, `docs/audit/audit_report_7.md`, `tasks/volume_up_060.md` (Section 7), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 42종 QA·독립 프로브·유휴 FoW 벤치마크 및 Forward+ Vulkan 시각 캡처 5종 직접 육안 검수) |
| **최종 판정 (Final Decision)** | **`HOLD`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 · `Repeated Failure Diagnosis`: **`Continue`** — 선행 보강 3건 전원 `Resolved` 및 공식 42/42 QA·Windows 56-SVG 스모크 통과 확인; 단, Phase 3 신규 차단 **`Major` 3건**[`IMP-F038`, `DBG-F066`, `DBG-F067`] 및 활성 Cross-Pass Conflicts **2건**[`XPF-F011`, `XPF-F012`] 해소·재감사 완료 전까지 Phase 4 진입 보류) |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`893.284s`**(14분 53.3초), 공식 QA **42/42 PASS** (`QA` 41종 + `tests/benchmark_cancel.gd`, `0 failures`), `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지(`GarbageHero-v0.5.0-windows-x86_64.zip`) 기동·마법사 생성·이어하기 PASS, `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`, `<TEMP>` 자동 삭제 확인 |
| **선행 보강 Re-audit (3건)** | **`DBG-F065`** → **`Resolved`**(`fog_of_war.gd:186, 202-315`, `33 checks`, 60-byte/7-alpha `diffs=0`, `a1a/a1b/a1c=0.000`) · **`DBG-F064` (Phase 3 선행 보강)** → **`Resolved`**(`chart_id` 9종 고유 캐시 + `FORMAT_L8` 방어 변환 100% 동치; Phase 6 콜드 베이크 사전 구움은 `Deferred to Later Phase` 유지) · **`IMP-F031`** → **`Resolved`**(`fields.gd:871-883` 비산림 슬롯 5/7 분기 및 `v060_phase1_biomes.png` 육안 확인; 잔여 `fields.gd:1007` `solids` 탈락·`_theme_setpieces()` 잔존은 신규 Minor **`DBG-F071`**로 분리) |
| **Phase 3 신규 발견 집계** | Individual Findings **15건** (`Critical` **0** / **`Major` 3** / **`Minor` 10** / `Info` **2**; `Needs Fix` **13** / `Verified` *(Observation)* **2** / `Needs Spec Clarification` **0** / `Accepted Risk` **0** / `Rejected as False Positive` **0**) + Cross-Pass Conflicts **2건** (`XPF-F011`, `XPF-F012`, 별도 집계, 모두 `Major` 활성 `Hold`) |

### `audit_report_8.md` 선행 보강 3건 Re-audit 요약표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit) | 직전 상태 (`audit_report_8`) | Phase 3 감사 상태 | 수정 파일 · 줄번호 | 검증 근거 및 후속 분리 추적 |
| --- | :---: | :---: | --- | --- |
| **`DBG-F065`** *(Re-audit #1)* | `Needs Fix` (`Minor`, 비차단 Known Issue) | **`Resolved`** | `game/scripts/world/fog_of_war.gd:186, 202-315`, `game/tests/fog_of_war_test.gd:105-126` | `reveal_circle()` `if added > 0:` 내 `_reset_clean = false` 반영, 미참조 `_inv_weight_table` 제거, 바이트 단위 비개방 스킵(`skip_hidden=true`) 60종 바이트 경계 + 7종 `max_alpha` 픽셀 동치 `diffs=0`, Case 1A/1B/1C `a1a/a1b/a1c=0.000` (`33 checks, 0 failures`), 유휴 `FOG_BENCH` `inc_med=0.031ms`/`full_med=0.865ms` 실측 |
| **`DBG-F064`** *(Phase 3 선행 보강 / Phase 6 이월)* | `Deferred to Later Phase` (`Info`) | **Phase 3 `Resolved` / Phase 6 `Deferred to Later Phase`** | `game/scripts/area_map.gd:454, 465-467, 763`, `game/scripts/minimap.gd:46, 49-54`, `game/scripts/world.gd:210, 383` | `chart_id` 기반 캐시 키 분리로 `"town"` + 실내 8곳(`"interior:*"`) **9종 고유 텍스처 캐시(`distinct=9/9`, 동일 크기 `house_1~3` 충돌 0건, 캐시 히트 4/4)** 및 `RGB8`/`RGBA8`→`FORMAT_L8` 방어 변환 100% 동치(`exact_match=true`, 4/4) 확정. Phase 6 콜드 베이크 사전 구움 최적화는 계획대로 `Deferred to Later Phase` 유지 |
| **`IMP-F031`** *(Re-audit #1)* | `Deferred to Later Phase` (`Minor`, Phase 2~3) | **`Resolved`** *(잔여 결함 `DBG-F071` 분리)* | `game/scripts/world/fields.gd:871-883`, `art/review/v060_phase1_biomes.png` | `_prototypes()` 비산림 슬롯 5/7 분기(R0/R3만 그루터기·이끼 바위 유지, R1/R4/R5 `rocks(0.85/1.15)`, R2 `dead_tree(0.62)`/`rocks(1.15)`), 전 6지역 `grove_samples` `6,944~7,153건` 유지 및 `v060_phase1_biomes.png` 육안 확인. 단, `fields.gd:1007` 하드코딩 목록 탈락(`solids` 유실) 및 `_theme_setpieces()`(`795, 811`행) 잔존은 신규 Minor **`DBG-F071`**로 분리 |

### Phase 3 신규 발견 Pass별 · 심각도별 집계 (Individual 15건 + Cross-Pass 2건)

| Audit Pass | Critical | Major | Minor | Info | 합계 | 주요 Status 분포 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **1** | **4** | **1** | **6** | `Needs Fix` 5, `Verified` *(Observation)* 1 (`IMP-F043`) | `IMP-F038` ~ `IMP-F043` |
| Pass 2: Debug Review | 0 | **2** | **5** | 0 | **7** | `Needs Fix` 7 | `DBG-F066` ~ `DBG-F072` |
| Pass 3: Security & Packaging Review | 0 | 0 | **1** | **1** | **2** | `Needs Fix` 1 (`SEC-F011`), `Verified` *(Observation)* 1 (`SEC-F012`) | `SEC-F011` ~ `SEC-F012` |
| **Phase 3 신규 Individual Findings 합계** | **0** | **3** | **10** | **2** | **15** | **`Needs Fix` 13 / `Verified` *(Observation)* 2** | **`IMP-F038`~`043`, `DBG-F066`~`072`, `SEC-F011`~`012`** |
| Cross-Pass Conflicts *(별도 집계)* | — | **2** | — | — | **2** | **활성 `Hold` 2건** (시정·재감사 필수) | `XPF-F011`, `XPF-F012` |

### Phase 3 신규 발견 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 기준, Individual 15건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Needs Fix` | **13** | **Major 3**, **Minor 10** | **Major (3)**: `IMP-F038`, `DBG-F066`, `DBG-F067` / **Minor (10)**: `IMP-F039`, `IMP-F040`, `IMP-F041`, `IMP-F042`, `DBG-F068`, `DBG-F069`, `DBG-F070`, `DBG-F071`, `DBG-F072`, `SEC-F011` |
| `Verified` *(Observation — 비차단 참고)* | **2** | **Info 2** | `IMP-F043` *(실배치 NPC 12/12 `Idle` `LOOP_LINEAR` 정상; `.glb.import` 원시 메타 정비 권고)*, `SEC-F012` *(동적 56-SVG 스모크 정상; `tests/packaged_glyphs.gd:23` 정적 핀 확장 권고)* |
| `Needs Documentation Recovery` | **0** | — | 없음 *(문서 백필 누락 `IMP-F042`는 `tasks/volume_up_060.md` Section 7·`IMPLEMENTATION_SUMMARY.md`에 확정 계약이 이미 존재하므로 `Needs Fix`로 분류)* |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 (신규 승인 0건) |
| `Deferred to Later Phase` *(신규)* | **0** | — | 신규 0건 *(기존 Phase 4/6 장기 유보 5건 + `DBG-F064` Phase 6 부분 유지 — Section 8.3 참조)* |
| `Rejected as False Positive` | **0** | — | 없음 (오탐 0건) |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `HOLD`는 차단 `Major` 3건 + 활성 Cross-Pass Conflicts `XPF-F011`~`012` 2건에 근거)* |
| **Phase 3 신규 Individual Findings 합계** | **15** | **Critical 0 / Major 3 / Minor 10 / Info 2** | **전수 일치 (`13 + 2 = 15`)** |
| *(별도 집계)* Cross-Pass Conflicts `Hold` | **2** | **Major 2** *(활성 차단)* | `XPF-F011`, `XPF-F012` |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/contact.gdshader`, `game/scripts/world/landscape.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/water.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 5종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 3 실측)**:
  - 3D GLB 에셋: `game/assets/models/village/` **40종** (기존 19종 + Phase 3 신규 **21종**, `.import` 40/40 완비, 고아 0종), `game/assets/models/field/` **55종**, 전체 `game/assets/models/` **264종 GLB**, `game/` 내 `.blend` 파일 **0건**.
  - UI SVG 글리프: `game/assets/ui/glyphs/` 총 **56종 SVG** (기존 54종 + Phase 3 신규 `inn.svg`, `door.svg`, `.import` 56/56 완비).
- **읽기 전용 무오염 준수**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`8.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 3 감사 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_8.md`, `docs/audit/audit_report_7.md` | 8차 Phase 2 `PASS` 선행 보강 권고(`DBG-F065`, `DBG-F064` Phase 3 부분, `IMP-F031`), 마지막 ID(`IMP-F037`, `DBG-F065`, `SEC-F010`, `XPF-F010`), 장기 유보 5건(`IMP-F037`, `IMP-F032`, `DBG-F054`, `DBG-F036`, `SEC-F007`) 연속성 대조 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 7(`206-263`행) Phase 3 선행 보강 3건·야외 `96×80m` 수레마을·독립 실내 8곳·여관 숙박/버프 3종·평면도/미니맵·21종 GLB·56종 SVG·42종 QA 계약 및 시각 검수 기록 대조 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:7, 11` 및 `designs.md:9-10, 21, 34` 대조 — `spec.md:11` 실내 평면도 반영은 확인되었으나 `spec.md:7`과 `designs.md:10`의 Phase 3 확정 계약 백필 누락 검출(**`IMP-F042`**) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `IMPLEMENTATION_SUMMARY.md:23-29`, `DESIGN_DECISIONS.md:32-39` Phase 3 파일 책임·Save v4 무변경(`slot_store.gd` 0줄 diff)·`_inn_buff` 런타임 메모리·`DBG-F064` `chart_id` 분리·42종 QA 기록 일치 확인 |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:60, 62` SVG `56종` 및 공식 QA `41종 + benchmark_cancel.gd = 42종`과 `scripts/build.py:24-38, 102-118, 165` 100% 일치 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`), 3-Pass 감사 및 Re-audit 추적 규격(Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16, 17) 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~8.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 54개 · 미추적 400개 = 총 454건)

> 본 보고서(`docs/audit/audit_report_9.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 8차 감사(수정 47개 · 미추적 237개 = 284건) 대비 Phase 3 구현·선행 보강으로 **수정 +7개 · 미추적 +163개(+170건)**가 추가되었습니다.

- **수정 파일 (54개 — 8차 47개 + Phase 3 추가 수정 7개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py` (공식 `QA` 40→41종: `tests/village_interiors.gd` 추가, `+benchmark_cancel = 42종`)
  - **데이터 · 번역 (6 — Phase 3 `+1`: `progression.gd`)**: `game/data/hud_ko.tres`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, **`game/data/progression.gd`**, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`
  - **게임 런타임 소스 (18 — Phase 3 `+1`: `village.gd`)**: `game/scripts/area_map.gd`, `game/scripts/guardian_poi.gd`, `game/scripts/hud.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_settings.gd`, `game/scripts/hud_shell.gd`, `game/scripts/hud_style.gd`, `game/scripts/main.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`, **`game/scripts/world/village.gd`**
  - **테스트 (17 — Phase 3 `+2`: `tests/progression_input.gd`, `tests/title_flow.gd`)**:
    - `game/tests/` (11): `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `expansion_030_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `quest_book_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (6): `area_map.gd`, `field_services_input.gd`, `packaged_glyphs.gd`, **`progression_input.gd`**, **`title_flow.gd`**, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (6 — Phase 3 `+3`: `village_npcs.py`, `potion.svg`, `search_field.svg`)**: **`art/blender/village_npcs.py`**, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, **`game/assets/ui/glyphs/potion.svg`**, **`game/assets/ui/glyphs/search_field.svg`**
- **신규 미추적 파일 (400개 — 8차 237개 + Phase 3 추가 163개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (4 — `+1`: `audit_report_8.md`)**: `docs/audit/audit_report_5.md`, `docs/audit/audit_report_6.md`, `docs/audit/audit_report_7.md`, **`docs/audit/audit_report_8.md`**
  - **Phase 2~3 신규 런타임 데이터 · 소스 · 테스트 (14 — Phase 3 `+7`)**:
    - Phase 2 (7): `game/scripts/minimap.gd(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/tests/fog_of_war_test.gd(.uid)`, `tests/minimap_fow.gd`
    - Phase 3 (7): **`game/data/inn_rules.gd(.uid)`**, **`game/scripts/world/village_interior.gd(.uid)`**, **`game/scripts/world/village_layout.gd(.uid)`**, **`tests/village_interiors.gd`**
  - **시각 캡처 리뷰 (9 — Phase 3 `+3`)**: Phase 1 3종 (`v060_phase1_biomes.png`, `v060_phase1_forest.png`, `v060_phase1_map_forest.png`) + Phase 2 3종 (`v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`) + Phase 3 3종 (**`v060_phase3_village_overview.png`**, **`v060_phase3_interiors.png`**, **`v060_phase3_inn_ui.png`**)
  - **Blender 생성 스크립트 · 원본 (54 — Phase 3 `+22`)**: Phase 1 `art/blender/field_props_v060.py` + `art/blender/field/*.blend` 31종; Phase 3 **`art/blender/village_assets_v060.py`** + **`art/blender/village/*.blend` 21종**
  - **게임 3D 에셋 (312 — Phase 3 `+126`)**: Phase 1 `game/assets/models/field/` 186개(31 GLB + 62 PNG + 93 `.import`); Phase 3 **`game/assets/models/village/` 126개(21 GLB + 42 Albedo/ORM PNG + 63 `.import`)**
  - **UI SVG 글리프 (6 — Phase 3 `+4`)**: Phase 1 `pin.svg(.import)` 2개; Phase 3 **`door.svg(.import)`**, **`inn.svg(.import)`** 4개
- **교차 점검한 무변경 핵심 파일 (Save Schema v4 · CI/CD · 배포 경계)**:
  - `game/scripts/slot_store.gd` (`SCHEMA = 4`, `git diff HEAD` **0줄**)
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 3 + 선행 보강 3건 전수 점검 케이스)

1. **선행 보강(`DBG-F065`, `IMP-F031`) · 야외 `96×80m` 수레마을 · 독립 실내 8곳 지형/충돌/카메라/조명 (`world-terrain` `#91` + `p1-verifier` `#94`)**:
   - `DBG-F065`: `_reset_clean = false`, 미참조 `_inv_weight_table` 제거, 바이트 단위 비개방 스킵(`skip_hidden=true`) 60종 바이트 경계 단일 셀 + 7종 정수배 `max_alpha` 픽셀 동치(`diffs=0`), Case 1A/1B/1C(`a1a/a1b/a1c=0.000`, `fog_of_war_test.gd` 33 checks).
   - `IMP-F031`: 전 6지역 `_prototypes()` 슬롯 5/7 분기·고도·`grove_samples`(`6,944~7,153건`)·`fields.gd:1007` 충돌체 누락(`solids` 탈락) 및 `_theme_setpieces()` 비산림 그루터기/이끼 바위 잔존 정밀 스캔(**`DBG-F071`** 분리).
   - 야외 `96×80m` 수레마을: `BOUNDS`/`TEXTURE_BOUNDS`/`1024×1024` 도로 마스크/`chart_id="town"`, `VillageBrook` 시각(`#6db3b8`, `UP`, `z=-46..58`)↔`surface_at()`(`shallow 0.70x`) 경계 오차 `0.00000m`, 8개 출입구/복귀좌표/야외 NPC 캡슐 클리어, 6개 도로 `0.5m` 3D 캡슐 전수 스윕(**`IMP-F038`**), 아치 교량 2개 GLB 상판/난간 AABB↔레이캐스트/`ground_at()` 대조(**`DBG-F066`**), 개울 위 침엽수 및 침엽수·울타리·가로등 충돌 스캔(**`DBG-F069`**).
   - 독립 실내 8곳(`shop`, `inn`, `elder`, `chest`, `house_1..4`): 8/8 `is_interior=true`, `region=-1`, `fog=null`, `chart_id="interior:<id>"`, `256×256 FORMAT_L8` 마스크, 4면 `boundary_wall`, 바닥 레이캐스트 `y=0.00m`, `entry→service_pos` 직선 무차단, 앞벽 `+Z` `0.32m` 컷어웨이(`fade_batches=0`, `occluding=false`), 가구 GLB 12종 네이티브 AABB↔`solid_size` 정합, 실내 조명 격리, 잘못된 `interior_id` 무오염, 16회 연속 입퇴장 노드/머티리얼 누수 `0건`(`children 3→3, materials 49→49`), 카메라 `15.0↔11.2` 원복 확인.
2. **신규 21종 GLB · SVG 56종 · `DBG-F064` Phase 3 보강 · 지도/미니맵 · 여관 UI/버프 HUD · i18n · 시각 (`props-map-ui` `#93` + `p1-verifier` `#94`)**:
   - `DBG-F064` Phase 3: `"town"` + 실내 8곳 **9종 고유 캐시(`distinct=9/9`, `house_1~3` 충돌 0건, 캐시 히트 4/4)** 및 `RGB8`/`RGBA8`→`FORMAT_L8` 방어 변환 100% 픽셀 동치(4/4).
   - 21종 GLB + 56종 SVG 정적·런타임 검증: 단일 메시(`meshes=1`), Albedo/ORM 2텍스처 결합, `.import` 누락 0건, 고아 0종, 실배치 NPC 12/12(야외 5 + 실내 7) `Idle` `LOOP_LINEAR` 정상, 원시 `.glb.import` `loop_mode=0` 관찰(**`IMP-F043`**), UI 10개 스크립트 `hud_ko`(393키)/`map_ko`(160키) 키 누락·하드코딩 한글 0건.
   - `AreaMap` & `Minimap`: 3해상도×3배율(야외 마을 13행·실내 8곳·필드 0 18행) 오버레이/범례 겹침 0건, `Minimap` 야외 `44×44m` 정사각·실내 8곳 종횡비 오차 `<0.01`, 필드 `map_filters` 마을/실내 누출 실측(**`DBG-F068`**), 확장 마을 축척 후보 미갱신·실내 `탐방로` 잔존(**`IMP-F040`**).
   - 여관 UI & HUD 버프: `_inn()` 3해상도×3배율 3상태·클리핑 0건, 버프 배지+보스바 9조합 비중첩(`bad=0`), 여관 좌하단 `elder.png` 초상화·의뢰 툴팁 오표시(**`IMP-F039`**), 시각 캡처 5종 직접 육안 검수(**`IMP-F041`**).
3. **여관 경제·전투 · 실내 전환 상태머신 · Pass 3 보안 · Save v4 보존 · 문서/패키징 (`session-spec` `#92` + `p1-verifier` `#94`)**:
   - 실내↔야외 `0.12s` 페이드 상태머신(`dur > 0.0` 재현 프로브): `_fade_layer=50`/`MOUSE_FILTER_IGNORE`/`TWEEN_PAUSE_BOUND` 경합(`Quickpause` 클릭→트윈 동결·모달 암전·`main.gd:408` 명령 무음 폐기), 페이드 중 `player` 입력/물리 미동결, 조기 반환 영구 흑화면(`_fade_rect.color.a=1.0`), 헤드리스 `dur=0.0` CI 0% 커버리지 실증(**`DBG-F067`**).
   - 여관·실내 보안 경계: 야외/타 실내/필드/사망/`transitioning`/`error_layer` `inn_rest`/`inn_buff` 차단, 잘못된 입력/코인 부족/만충/중복 구매 거부, `SAVE_FAILED` 완전 롤백, `stamina`/`focus`/`breeze` 전투·XP·이속·HP 클램프·생명주기 검증; 창고 `store`/`withdraw` `service_at("chest")` 격리 누락 실증(**`SEC-F011`**); `_buy_inn_buff()` 이중 `changed.emit()`·`args.buff` `str()` 변환 실증(**`DBG-F070`**).
   - Save Schema v4(`slot_store.gd` 0줄 diff, `slot-v4-*.sav` 런타임 키 유출 0건, 구 v4 24→30노선 승격), `SEC-F006`/`map_waypoint_travel` 무회귀, 기준 문서 6종 대조(**`IMP-F042`**), `tests/packaged_glyphs.gd:23` 정적 핀 목록 확인(**`SEC-F012`**).
4. **공식 빌드 · 전체 QA 42종 · Windows 56-SVG 스모크 · 테스트 단언 품질 감사 (`p1-verifier` `#94`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 전수 실행, 유휴 단독 `FOG_BENCH`, 신규 21종 GLB·NPC 실측, `tests/village_interiors.gd` 단언 강도 감사를 통한 포커스 체인 6/6 조합 무음 스킵 발굴(**`DBG-F072`**) 및 전 Finding 교차 검증(오탐 0건).

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 42종 · Windows 56-SVG 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `893.284s`(14분 53.3초), **42/42 QA PASS** (`0 failures`), `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`, `<TEMP>` 자동 삭제 확인 |
| 유휴 단독 `FOG_BENCH` 실측 | Godot `4.7.2 --headless --path game --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 `0.397s`, `33 checks, 0 failures`; `inc_median=0.031ms`, `inc_p95=0.047ms`, `full_median=0.865ms`, `full_p95=1.026ms` |
| 선행 보강 · 수레마을 `96×80m` · 실내 8곳 정밀 감사 | Godot `4.7.2 --headless` `fog_of_war_test.gd`(33) / `village_interiors.gd`(306) + 독립 프로브 2종(`#91`) | **PASS (`rc=0`)** | `DBG-F065`·`IMP-F031` `Resolved`; 신규 Major 2(`IMP-F038`, `DBG-F066`) · Minor 2(`DBG-F069`, `DBG-F071`) 발굴 |
| 21종 GLB · 56종 SVG · `DBG-F064` · 지도/미니맵 · 여관 UI · 시각 | Python 정적/i18n 검사 + Godot `4.7.2 --headless` 독립 프로브 3종 + 시각 캡처 5종 직접 육안 검수(`#93`) | **PASS (`rc=0`)** | `DBG-F064` Phase 3 `Resolved`; 신규 Minor 4(`IMP-F039`~`041`, `DBG-F068`) · Info 1(`IMP-F043`) 발굴 |
| 여관 경제/전투 · `0.12s` 페이드 상태머신 · 보안 · Save v4 · 문서 | Godot `4.7.2 --headless` `village_interiors.gd`(306) + 독립 프로브 3종 + `git diff HEAD -- game/scripts/slot_store.gd`(`#92`) | **PASS (`rc=0`)** | `slot_store.gd` 0줄 diff; 신규 Major 1(`DBG-F067`) · Minor 3(`SEC-F011`, `DBG-F070`, `IMP-F042`) · Info 1(`SEC-F012`) 발굴 |
| 테스트 품질 감사 · 교차 검증 · 인벤토리/줄번호 무결성 | `p1-verifier` 독립 교차 검증(`#94`) + `git status --short` + Python 읽기 전용 경로·줄번호 전수 대조 | **PASS (`rc=0`)** | 신규 Minor 1(`DBG-F072`) 추가, 오탐 0건, 수정 54 / 미추적 400 (`454`줄), 인용 경로·줄번호 100% 실존 확인; 실패 명령 **0건** |

### 1.6 42종 공식 QA 스위트 및 Windows 패키지 스모크 전수 결과표 (8차 41종 vs 9차 42종 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`893.284s`** (8차 `896.959s` 대비 `-3.675s`) · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 8차 결과 (`audit_report_8`) | 9차 Phase 3 결과 (`audit_report_9`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks / 0 fail) | **PASS (1,536 checks / 0 fail)** | Save Schema v4 무결성 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks / 0 fail) | **PASS (71 checks / 0 fail)** | 성장·스킬 도메인 유지 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks / 0 fail) | **PASS (67 checks / 0 fail)** | 물약 검증·복구 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks / 0 fail) | **PASS (772 checks / 0 fail)** | 장비·거래 도메인 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (221 checks / 0 fail) | **PASS (227 checks / 0 fail)** | **`+6 checks`**: Phase 3 의뢰·마을 호환 유지 |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks / 0 fail) | **PASS (37 checks / 0 fail)** | 감정 도메인 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 타이틀·계승·`96×80m` 마을 진입 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks / 0 fail) | **PASS (115 checks / 0 fail)** | 구버전 캠페인 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·장비 교체 회복 불변식 유지 |
| 10 | `game/tests/world_test.gd` | PASS (211,280 checks / 0 fail) | **PASS (210,219 checks / 0 fail)** | `96×80m` 마을·`DBG-F064` 9종 차트·`IMP-F031` 분기 반영 *(단, `fields.gd:1007` `solids` 탈락 및 마을 교량/도로 결함은 `DBG-F071`·`DBG-F066`·`IMP-F038` 참고)* |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (30 checks / 0 fail) | **PASS (33 checks / 0 fail)** | **`+3 checks`**: `DBG-F065` Case 1A/1B/1C 해소; `FOG_BENCH` 빌드 중 `inc_med=0.034ms, inc_p95=0.041ms, full_med=1.326ms, full_p95=1.571ms` / **유휴 단독(`0.397s`) `inc_med=0.031ms, inc_p95=0.047ms, full_med=0.865ms, full_p95=1.026ms`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (57 checks / 0 fail) | **PASS (57 checks / 0 fail)** | v0.5.0 30노선 Schema v4 보존 유지 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,189 checks / 0 fail) | **PASS (1,189 checks / 0 fail)** | 7소지역 드롭 매핑 유지 |
| 14 | `game/tests/content_030_test.gd` | PASS (324 checks / 0 fail) | **PASS (324 checks / 0 fail)** | `512×448m`·7소지역·5보물함·3웨이포인트 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 checks / 0 fail) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 checks / 0 fail) | **PASS (75 checks / 0 fail)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 checks / 0 fail) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 checks / 0 fail) | **PASS (102 checks / 0 fail)** | 6지역 WASD 횡단 무회귀 유지 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 checks / 0 fail) | **PASS (94,154 checks / 0 fail)** | `analytic_us=201775` → `lut_us=2973` (**~67.9배 가속**, 동치 유지) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 checks / 0 fail) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()` 회귀 없음 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail / 78종 100공격)** | 적 수변 속도·비관통·공격 검증 유지 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (98 checks / 0 fail) | **PASS (98 checks / 0 fail)** | `DBG-F060`·`SEC-F010` 영구 회귀 유지 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs / 0 fail) | **PASS (12 pairs / 0 fail)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp / 0 fail) | **PASS (566 wp / 0 fail)** | 숲 양방향 왕복 주행 무회귀 유지 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0 fail) | **PASS (67 clicks / 0 fail)** | 성장 UI 실제 클릭 유지 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | `DBG-F064` 9종 차트·`96×80m` 마을 포함 통과 *(단, 필터 누출·축척 후보·실내 `탐방로`는 `DBG-F068`·`IMP-F040` 참고)* |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 |
| 31 | `tests/ui_030.gd` | PASS (25 checks / 0 fail) | **PASS (25 checks / 0 fail)** | HUD·지도 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 checks / 0 fail) | **PASS (73 checks / 0 fail)** | 공방 UI 기본 유지 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 checks / 0 fail) | **PASS (13 checks / 0 fail)** | 공방 UI 와이드 유지 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 checks / 0 fail) | **PASS (5 checks / 0 fail)** | HUD 힌트 안정성 유지 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 checks / 0 fail) | **PASS (43 checks / 0 fail)** | 공방 UI 검수 유지 |
| 36 | `tests/field_services_input.gd` | PASS (29 checks / 0 fail) | **PASS (29 checks / 0 fail)** | 현장 웨이포인트(`SEC-F006`) E2E·보안 경계 유지 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 유지 |
| 38 | `tests/potion_input.gd` | PASS (20 checks / 0 fail) | **PASS (20 checks / 0 fail)** | 물약 입력·소비 유지 |
| 39 | `tests/expedition_layout.gd` | PASS (1,169 checks / 0 fail) | **PASS (1,169 checks / 0 fail)** | 원정 HUD 레이아웃 유지 |
| 40 | `tests/minimap_fow.gd` | PASS (63 checks / 0 fail) | **PASS (63 checks / 0 fail)** | 미니맵·FoW·`KEY_N` 토글 E2E 무회귀 유지 |
| 41 | `tests/village_interiors.gd` *(신규)* | — *(Phase 3 신규)* | **PASS (306 checks / 0 fail)** | 8곳 실내 입퇴장·카메라·여관 숙박/버프 3종·Save v4 보존 검증 *(단, `dur=0.0` 페이드 분기 미실행은 `DBG-F067`, `159, 182-190`행 포커스 체인 6/6 무음 스킵은 `DBG-F072` 참고)* |
| 42 | `tests/benchmark_cancel.gd` | PASS (`rc=6`) | **PASS (`rc=6`, 41액터 10샘플)** | 벤치마크 일시정지 취소 종료코드 정상 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 54 SVG) | **PASS (`rc=0`, 56 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` 생성, **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** (`inn.svg`·`door.svg` 포함, `.mcp/` 미포함), `Packaged windows game started, created a mage via the title and continued it.` |

### 1.7 Forward+ Vulkan 시각 캡처 5종 직접 육안 검수 요약 (`#93` + `#94` 교차 열람)

| 캡처 경로 | 검수 대상 | Phase 3 육안 검수 소견 및 연계 Finding |
| --- | --- | --- |
| `art/review/v060_phase3_village_overview.png` | 야외 `96×80m` 수레마을 전경 | 중앙 분수 광장·회관·상점·2층 여관·가정집·마차·우물·울타리·시안색 `VillageBrook` 개울과 아치 교량 2개 전반 구도·색감 양호. **단, 하단 남쪽 개울 수면 끝단이 풀밭 속에서 평평한 직선 사각형으로 절단되고 북쪽 아치 교량 동편 돌길이 빈 풀밭에서 끊김(`IMP-F041`)**; 교량 물리·도로 관통은 각각 **`DBG-F066`**, **`IMP-F038`** 참조. |
| `art/review/v060_phase3_interiors.png` | `shop`·`inn`·`elder`·`chest` 컷어웨이 실내 2×2 콜라주 | 따뜻한 `OmniLight3D` 조명·가구 GLB 12종·NPC·전면(`+Z`) `0.32m` 개방 문턱 품질 우수. **단, `inn`·`shop` 진입 직후(`size=11.2`) 상단 벽난로 윗부분과 여관주인/상인 머리 위 헤드룸이 뷰포트 상단 경계에 맞닿거나 미세 클리핑됨(`IMP-F041`)**. |
| `art/review/v060_phase3_inn_ui.png` | `수레 쉼터 여관` 모달 UI | `inn` 문양·숙박 버튼·버프 3종 카드·지갑·가독성 클리핑/중첩 0건. **단, 좌하단 레일 초상화에 촌장 얼굴(`elder.png`)이 오표시됨(`IMP-F039`)**. |
| `art/review/map_town.png` | `96×80m` 수레마을 평면도 | `수레 개울`·2교량·6구역 라벨·범례 거리·클리핑 0건. **단, 8개 건물 출입구가 전부 동일한 흰 `door` 아이콘으로 렌더링되어 4대 핵심 시설 구분 불가(`IMP-F041`)** 및 도로 `R1`/`R2`/`R3`가 창고·가정집 4·여관 건물 밑을 관통함(**`IMP-F038`**). |
| `art/review/v060_phase1_biomes.png` | `IMP-F031` 비산림 4바이옴 비교 | 사막(R1)·묘지(R2)·설산(R4)·화산(R5) 전경의 녹색 이끼 바위·그루터기 산포 해소 육안 확인(**`IMP-F031` `Resolved`** 시각 근거; 단, 세트피스 내 소규모 잔존 및 `solids` 탈락은 **`DBG-F071`** 참조). |

### 1.8 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status`·`git diff` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, 신규 `.uid`·56종 SVG·신규 21종 GLB 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제 |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 3 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 3 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 4~6 미구현 기능**: 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5 및 `waypoints`/`fog_of_war`/`inn_buff` 영구 저장(Phase 4), 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·콜드 베이크 사전 구움·문서 일괄 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, 4차 `DBG-F036`)와 연계 추적.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 중 프로젝트 소스·테스트·문서·설정·에셋을 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `HOLD`** (`Repeated Failure Diagnosis: Continue`) — 직전 8차 감사(`docs/audit/audit_report_8.md`)의 **선행 보강 권고 3건(`DBG-F065`, `DBG-F064` Phase 3 부분, `IMP-F031`)이 모두 `Resolved`**로 검증되었고, 공식 빌드·QA **42/42 PASS** (`893.284s`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건), Windows 배포 패키지 스모크(**`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**), Save Schema v4 무변경(**`game/scripts/slot_store.gd` 0줄 diff**) 및 신규 21종 GLB·독립 실내 8곳 자체의 구조·조명·누수 0건까지 견고하게 구현되었습니다. 그러나 독립 3D 물리/캡슐 스윕·실시간 GPU `0.12s` 페이드 상태머신 프로브·보안/테스트 감사에서 **Phase 3 실플레이·물리·전환 안정성을 직접 차단하는 `Major` 3건(`IMP-F038`, `DBG-F066`, `DBG-F067`)**과 **활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`)**이 확인되어 Phase 3 게이트 통과를 보류(`HOLD`)합니다.
- **선행 보강 3건 Re-audit 및 장기 유보 요약**:

| 구분 | Finding ID | Phase 3 판정 | 핵심 근거 · 후속 추적 |
| --- | --- | :---: | --- |
| 선행 보강 | **`DBG-F065`** | **`Resolved`** | `fog_of_war.gd:186` `_reset_clean = false`, 미참조 `_inv_weight_table` 제거, 바이트 스킵 60경계+7알파 `diffs=0`, Case 1A/1B/1C `a1a/a1b/a1c=0.000` (`33 checks`) |
| 선행 보강 | **`DBG-F064`** | **Phase 3 `Resolved` / Phase 6 `Deferred to Later Phase`** | `area_map.gd:454, 465-467, 763`·`minimap.gd:46, 49-54`·`world.gd:210, 383` `chart_id` 9종 고유 캐시(`distinct=9/9`, `house_1~3` 충돌 0) + `RGB8`/`RGBA8`→`L8` 100% 동치; Phase 6 콜드 베이크는 이월 유지 |
| 선행 보강 | **`IMP-F031`** | **`Resolved`** *(잔여 `DBG-F071` 분리)* | `fields.gd:871-883` 비산림 슬롯 5/7 분기 및 `v060_phase1_biomes.png` 육안 확인; 잔여 `fields.gd:1007` `solids` 탈락 및 `_theme_setpieces()` 잔존은 신규 Minor **`DBG-F071`** 분리 |
| 장기 유보 | `IMP-F037`, `IMP-F032` / `DBG-F054`, `DBG-F036`, `SEC-F007` | **`Deferred to Later Phase` 유지** | Phase 4(`IMP-F037`, `IMP-F032`) 및 Phase 6(`DBG-F054`, `DBG-F036`, `SEC-F007`, `DBG-F064` 콜드 베이크) 추적 유지 (Section 8.3 상세) |

- **Phase 3 신규 발견 심각도 · Pass별 집계 (신규 15건 + Cross-Pass Conflicts 2건 + `Needs Spec Clarification` 0건)**:

| Pass / 구분 | Critical | Major | Minor | Info | 합계 | Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 (Implementation) | 0 | **1** | **4** | **1** | **6** | `IMP-F038` (`Major`), `IMP-F039`~`042` (`Minor`), `IMP-F043` (`Info`) |
| Pass 2 (Debug) | 0 | **2** | **5** | 0 | **7** | `DBG-F066`~`067` (`Major`), `DBG-F068`~`072` (`Minor`) |
| Pass 3 (Security & Packaging) | 0 | 0 | **1** | **1** | **2** | `SEC-F011` (`Minor`), `SEC-F012` (`Info`) |
| **신규 Individual 합계** | **0** | **3** | **10** | **2** | **15** | `Needs Fix` 13 / `Verified` *(Observation)* 2 / `Needs Spec Clarification` **0** |
| **Cross-Pass Conflicts (별도)** | — | **2** | — | — | **2** | `XPF-F011` (`Major`, `Hold`), `XPF-F012` (`Major`, `Hold`) |

- **Phase 3 핵심 검증 실측 요약 (전수 42/42 QA 표: Section 1.6 · 시각 캡처 5종 표: Section 1.7)**:

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 빌드 · QA · 스모크** | **42/42 PASS** (`893.284s`, `rc=0`, `ERROR/SCRIPT ERROR/WARNING: 0`) | `scripts/build.py` `QA` 41종 + `benchmark_cancel.gd` (`tests/village_interiors.gd` 306 checks 포함) |
| **Windows 배포 패키지** | **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** | `inn.svg`·`door.svg` 포함 56종 SVG 로드 + 마법사 생성·이어하기 PASS (`tests/packaged_glyphs.gd:23` 정적 핀은 `SEC-F012`) |
| **`FOG_BENCH` 성능** | **유휴 `inc_med=0.031ms` (`p95=0.047ms`), `full_med=0.865ms` (`p95=1.026ms`)** | 빌드 중 `inc_med=0.034ms` (`p95=0.041ms`), `full_med=1.326ms` (`p95=1.571ms`) |
| **신규 21종 GLB · 실내 8곳** | 21/21 로드(`fails=0`), 실배치 NPC **12/12 `Idle` `LOOP_LINEAR`**, 16회 입퇴장 누수 `0건` | `village/` 40종 GLB, `game/` `.blend` 0건, 실내 8/8 조명·컷어웨이·카메라(`15.0↔11.2`) 정상 |
| **Save Schema v4 무변경** | **`game/scripts/slot_store.gd` `git diff HEAD` 0줄** | `slot-v4-*.sav` `schema==4`, `routes==30`, Phase 1~3 런타임 키 유출 0건, 구 v4 24→30노선 승격 통과 |
| **시각 캡처 5종 육안 검수** | 전반 구도·색감·조명·`IMP-F031` 양호; 세부 결함 4건 검출 | `IMP-F039`(여관 촌장 초상화), `IMP-F041`(8문 아이콘 단일화·실내 상단 헤드룸·개울 남단 절단) |
| **신규 Findings · XPF · 질의** | **15건** (`Critical 0 / Major 3 / Minor 10 / Info 2`) + **XPF 2건** (`Major 2`) | `Needs Spec Clarification`: **0건** · `Rejected as False Positive`: **0건** |

- **차단 `Major` 3건 + 활성 Cross-Pass Conflicts 2건 핵심 요약 (Phase 3 Re-audit #1 필수 시정)**:
  1. **`DBG-F066` (`Major`, Pass 2 · `XPF-F011`)**: 야외 동쪽 개울 아치 교량 2개(`bridge_main`, `bridge_north`)의 시각 상판 높이(`+0.589m`)·목조 난간(`+1.929m`)에 대응하는 물리 콜라이더 및 `height.gd:71-95` 보행 고도 공식이 전무해(`ray_y=0.000m`, `ground_at()=0.000m`), 영웅이 다리 상판 속으로 `0.59m`(신장의 39%) 파묻혀 지나가고 난간도 통과함.
  2. **`IMP-F038` (`Major`, Pass 1 · `XPF-F011`)**: `village_layout.gd:143-159`의 마을 도로망 `R1`/`R2`/`R3` 중심선이 건물 3채(`chest`, `house_4`, `inn`) 내부를 `4.5~5.0m` 정면 관통하고, `R3` 제어점이 우물(`WELL_POS`) 정중앙과 일치하며, `R1`이 광장 게시판·마차 충돌체와 충돌함(`0.5m` 캡슐 스윕 실결함 **40지점** 차단).
  3. **`DBG-F067` (`Major`, Pass 2 · `XPF-F012`)**: GPU 환경(`dur = 0.12s`) 실내↔야외 페이드 전환에서 `_fade_rect.mouse_filter = MOUSE_FILTER_IGNORE` + `TWEEN_PAUSE_BOUND`로 `Quick*` 단축버튼 클릭 시 페이드 동결·`layer=50` 모달 암전·`main.gd:408` 명령 무음 폐기가 발생하고, 페이드 중 플레이어 입력/물리가 동결되지 않으며, `tw_in` 후 조기 반환 시 `_fade_rect.color.a = 1.0` 영구 흑화면이 남음(헤드리스 `dur = 0.0` 단축으로 42종 CI 커버리지 **0%**).

---

## 3. Pass 1 — Implementation Review

### 3.1 선행 보강 Pass 1 Re-audit 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit) | 원제 · 심각도 | Re-audit 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`IMP-F031`** *(Re-audit #1)* | 비산림 바이옴(사막·묘지·설산·화산) 프로토타입 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`) 테마 이질 · `Minor` | **`Resolved`** *(잔여 결함 `DBG-F071` 분리)* | `game/scripts/world/fields.gd:871-883`, `art/review/v060_phase1_biomes.png` | `game/tests/world_test.gd` (**210,219 checks**, 0 fail) + `#91` 6지역 프로토타입/고도/그로브 프로브 + `#93` `v060_phase1_biomes.png` 육안 검수 | `_prototypes()` 슬롯 5·7이 R0/R3(숲·늪)만 그루터기·이끼 바위 유지, R1/R4/R5는 `rocks(0.85/1.15)`, R2는 `dead_tree(0.62)`/`rocks(1.15)`로 정상 분기. 전 6지역 `grove_samples` `6,944~7,153건`(`> 6,000`) 유지 및 `v060_phase1_biomes.png` 비산림 산포 해소 육안 확인 | 신규 Minor **`DBG-F071`** 분리 (`fields.gd:1007` 하드코딩 슬롯 목록에서 R2 슬롯 5 `dead_tree` 431그루·슬롯 7 `rocks` 1,653개 `solids` 탈락 및 `_theme_setpieces()` `795, 811`행 잔존) |

### 3.2 Phase 3 Pass 1 신규 Findings (6건: `IMP-F038` ~ `IMP-F043` — Major 1, Minor 4, Info 1)

#### [IMP-F038] `village_layout.gd:143-159` 야외 수레마을 도로망(`R1`·`R2`·`R3`)이 창고(`chest`)·가정집(`house_4`)·2층 여관(`inn`)·우물·게시판·마차 충돌체를 정면 관통

- **Pass**: Implementation
- **Pattern**: `IMP-002` / `DBG-001`
- **Area**: 야외 마을 도로망↔건물/시설 레이아웃 계약 정합 (`game/scripts/world/village_layout.gd:10, 40, 44, 64, 143-159`, `game/scripts/world/terrain.gd:269-270`, `game/scripts/world/village.gd:237, 255-274`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `VillageLayout.roads()`의 동서 주도로(`R1`), 북쪽 회랑(`R2`), 남쪽 주거로(`R3`) 중심선이 입장 가능 건물 3채(`chest`, `house_4`, `inn`)의 벽 내부를 `4.5~5.0m` 정면 관통하고, 주거로 제어점이 석조 우물(`WELL_POS`) 정중앙과 정확히 일치하며, 광장 동쪽 주도로가 게시판·마차 충돌체와 정면 충돌한다.
- **Evidence**:
  - `VillageLayout.roads()` 6개 도로 중심선 `0.5m` 간격 3D 플레이어 캡슐(`r=0.34, h=1.52`) 스윕 Godot `4.7.2` 실측(`#91` `WT-P3-002`, `#94` 교차 검증): 총 **49지점 차단**(중앙 분수대 로터리 `R0` 9지점 제외 **실결함 40지점**, `well_on_r3=true`).
    - **동서 주도로 `R1` (`village_layout.gd:150`, 24지점 차단)**:
      - `(-47.5, 2.5) → (-18.4, 2.5)` 구간이 **창고(`chest`, `(-22.0, 2.5)`, `5.0×4.0m`) 정중앙을 5.0m 관통** (10지점)
      - `(35.9, 3.5) → (47.5, 3.5)` 구간이 **동쪽 가정집(`house_4`, `(39.5, 3.5)`, `4.8×4.0m`) 정중앙을 5.0m 관통** (10지점)
      - `(0.0, 3.5) → (14.5, 5.6)` 구간이 **광장 게시판(`(4.6, 3.6)`, `1.7×0.38m`, `village.gd:237`)** 정면 충돌 (2지점), `(14.5, 5.6) → (26.32, 3.5)` 구간이 **마차(`(17.4, 3.8)`, `3.0×1.49m`, `village.gd:265`)** 충돌 (2지점)
    - **북쪽 회랑 `R2` (`village_layout.gd:152`, 9지점 차단)**:
      - `(15.0, -7.2) → (23.1, -14.0)` 구간이 **2층 여관(`inn`, `(15.5, -11.5)`, `7.6×5.6m`) 남동 모서리를 4.5m 관통** (9지점)
    - **남쪽 주거로 `R3` (`village_layout.gd:154`, 7지점 차단)**:
      - 제어점 `Vector2(-14.5, 15.8)`이 **`VillageLayout.WELL_POS`(`village_layout.gd:10`, `village.gd:274`)와 완전 일치**해 **석조 우물(`1.85×1.85m`)**이 도로 한복판을 차단 (7지점)
  - `terrain.gd:269-270`과 `area_map.gd`가 동일한 `VillageLayout.roads()`를 소비하므로 3D 지면 도로 텍스처와 `art/review/map_town.png`/코너 미니맵 모두에 건물 밑 유령 도로가 동시 노출됨.
- **Expected**: 마을의 모든 도로(`terrain.gd` 지면 도로 마스크, `map_town.png`, 미니맵)는 건물 본체 벽과 우물·게시판·마차를 우회해 문 앞·광장·교량을 매끄럽게 연결해야 하며, 중앙 분수대 로터리 제외 도로 중심선 캡슐 차단 지점이 **0건**이어야 한다.
- **Actual**: 3D 지면 흙길과 마을 평면도 양쪽에서 주도로·회랑·주거로가 창고·가정집 4·2층 여관 본체를 뚫고 지나가고, 주거로 정중앙을 우물이 막으며, 동서 주도로에 게시판·마차가 정면으로 걸린다.
- **Impact**: `96×80m` 수레마을의 핵심 시각 랜드마크(3D 지면 및 `map_town.png`/미니맵)에서 건물 아래 유령 도로가 즉시 노출되고, 도로를 따라 이동하는 플레이어가 건물·우물·게시판·마차에 정면으로 가로막힌다.
- **Suggested Fix**:
  1. `R1`(`village_layout.gd:150`): 서단을 창고 문 앞 `(-18.4, 2.5)`(또는 건물 남측 `z=7.5` 우회)로, 동단을 `house_4` 문 앞 `(35.9, 3.5)`(또는 남측 `z=8.5` 우회)로 정리하고, 광장 동쪽 경유점을 `(0, 5.2) → (14.5, 6.2) → (21.5, 6.2) → (b_main - 3.0, 3.5)`로 조정해 게시판(`(4.6, 3.6)`)·마차(`(17.4, 3.8)`)를 완전 회피한다.
  2. `R2`(`village_layout.gd:152`): 여관 문 앞 `(15.0, -7.2)`에서 동쪽으로 우회하는 `(21.5, -7.5) → (21.5, -14.0) → (b_north - 2.8, -14.0)` 경유점을 추가해 여관(`7.6×5.6m`) 충돌을 제거한다.
  3. `R3`(`village_layout.gd:154`): 제어점을 `(-14.5, 18.4)`로 옮기거나 `WELL_POS`를 `(-14.5, 13.2)`로 분리해 우물과 `>= 2.5m` 이격한다.
- **Re-audit Method**: `VillageLayout.roads()` 전 구간 `0.5m` 3D 캡슐 스윕에서 중앙 분수대 로터리 외 차단 **`0건`**(`well_on_r3 == false`)을 확인하고, `game/tests/world_test.gd`·`tests/village_interiors.gd` 실행 및 `art/review/map_town.png`·`v060_phase3_village_overview.png` 재캡처 육안 검수를 수행한다.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#91` `WT-P3-002`) 발굴, `p1-verifier` (`#94`) 교차 검증 및 ID 배정(`IMP-F038`). `XPF-F011` 핵심 원인.

---

#### [IMP-F039] 여관 UI(`active == "inn"`)에 촌장 초상화(`elder.png`)와 촌장 의뢰 대사 툴팁이 오표시됨

- **Pass**: Implementation
- **Pattern**: `UI-002` / `IMP-001`
- **Area**: 여관 모달 좌하단 레일 초상화 및 툴팁 (`game/scripts/hud_shell.gd:87-90`, `art/review/v060_phase3_inn_ui.png`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `hud_shell.gd:87`이 `"inn"` 모달을 `"elder"` 초상화 키로 매핑하여, 신규 여관주인 NPC(`npc_innkeeper`)로 연 여관 모달 좌하단에 촌장 초상화(`elder.png`)가 표시되고 마우스 호버 시 촌장의 의뢰 안내 문구(`elder_greeting`·`elder_caption`)가 툴팁으로 노출된다.
- **Evidence**:
  - `game/scripts/hud_shell.gd:87-90`: `var person: String = {"field_merchant":"traveler","healer":"elder","inn":"elder"}.get(hud.active, ...)` 및 `portrait.tooltip_text = S.t(person+"_greeting")+"\n"+S.t(person+"_caption")`.
  - Godot `4.7.2` 실측(`#93` `PM-P3-002`): `INN_PORTRAIT_EVIDENCE name=Portraitelder tex=res://assets/ui/portraits/elder.png tooltip=수레마을의 다음 이야기 | 성장과 탐험은 마을의 힘이 됩니다. 이미 이룬 일도 의뢰에 인정합니다.`
  - Forward+ Vulkan 시각 캡처 `art/review/v060_phase3_inn_ui.png` 육안 검수에서도 여관 모달 좌하단에 촌장 얼굴이 실제 렌더링됨을 확인.
- **Expected**: 여관 UI(`active == "inn"`) 좌하단에는 여관주인 초상화(또는 여관 전용 `inn.svg` 문양 배지)와 여관 전용 안내 툴팁(`inn_greeting`/`inn_subtitle`)이 표시되어야 한다.
- **Actual**: 촌장 초상화(`elder.png`)와 촌장 의뢰 설명 툴팁이 여관 UI에 그대로 노출된다.
- **Impact**: 신규 `npc_innkeeper` NPC와 상호작용해 여관 화면을 열었음에도 촌장 얼굴·의뢰 대사가 노출되어 몰입과 UI 일관성이 저하된다.
- **Suggested Fix**: `game/scripts/hud_shell.gd:87-90`에서 `hud.active == "inn"` 분기를 분리해 전용 여관주인 초상화(`res://assets/ui/portraits/innkeeper.png`, 미제작 시 `inn.svg` 황동 문양 배지)와 `hud_ko.tres`의 `inn_greeting`/`inn_subtitle` 기반 툴팁을 연결한다.
- **Re-audit Method**: `hud.open_panel("inn")` 실행 후 좌하단 초상화 텍스처 경로가 `elder.png`가 아니며 툴팁에 `elder_greeting`/`elder_caption`이 포함되지 않음을 런타임 프로브로 검증하고, `art/review/v060_phase3_inn_ui.png` 재캡처 육안 검수를 수행한다.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#93` `PM-P3-002`) 발굴, `p1-verifier` (`#94`) 확정.

---

#### [IMP-F040] `96×80m` 확장 마을 축척 후보 미갱신(`800×600` `36.75px` / 좁은 창 `26.88px` `< 42px`) 및 실내 지도 범례의 무관한 `탐방로` 행 잔존

- **Pass**: Implementation
- **Pattern**: `UI-003` / `IMP-001`
- **Area**: 마을 축척 막대 및 실내 8곳 평면도 범례 (`game/scripts/area_map.gd:1126, 1270, 1285, 1410-1412`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 3에서 야외 마을이 `28×24m → 96×80m`로 3.4배 확장되었으나 `_scale_bar_spec()`의 야외 마을 후보 배열이 `[1, 2, 5, 10]`에 머물러 `800×600·100%` 및 좁은 창에서 축척 막대가 목표 하한(`42px`) 미만으로 짧아지며, 실내 8곳 평면도 범례에는 실내에 존재하지 않는 `탐방로` 행이 무조건 출력된다.
- **Evidence**:
  - `game/scripts/area_map.gd:1126`: 야외 마을 축척 후보 배열이 `[1.0, 2.0, 5.0, 10.0]` 고정(`20.0` 부재).
  - Godot `4.7.2` 실측(`#93` `PM-P3-003`): `800×600, ts=1.0`(`704×310`)에서 `sb1={step: 10.0, px: 36.75, err_pct: 0.0}` (`< 42.0px`), 좁은 창(`440×430`)에서 `sb1={step: 10.0, px: 26.88, err_pct: 0.0}` (`< 42.0px`).
  - `game/scripts/area_map.gd:1270, 1285, 1410-1412`: `is_interior == true` 검사 없이 `Text.get_message("way")` (`"탐방로"`)를 범례 행 수 계산·텍스트 배열·렌더에 무조건 포함 — 실측 `INT_INN_LEGEND_LINES=["현재 위치", "탐방로", "마을 출구 · 1 m", "수레 쉼터 여관 · 5 m"]`.
- **Expected**: `96×80m` 야외 마을 축척 막대는 전 해상도·배율에서 설계 폭(`42~96px`)에 안정 진입해야 하고, 실내 8곳 평면도 범례에는 실내 요소만 표시되어야 한다.
- **Actual**: 저해상도·좁은 화면에서 마을 축척 막대가 `26.88~36.75px`로 과소 표시되고, 8곳 실내 지도 범례 모두에 야외 전용 `탐방로` 항목이 노출된다.
- **Impact**: 저해상도 마을 지도의 축척 시인성이 떨어지고 실내 평면도 범례에 실재하지 않는 항목이 노출되어 정보 신뢰도가 저하된다.
- **Suggested Fix**: `game/scripts/area_map.gd:1126`의 야외 마을 후보를 `[2.0, 5.0, 10.0, 20.0]`으로 확장하고, `1270, 1285, 1410-1412`행에서 `not is_interior`일 때만 `탐방로` 행을 집계·렌더링한다.
- **Re-audit Method**: `800×600·100%` 및 `440×430` 마을 축척 막대 `px >= 42.0`, `err_pct < 1%` 실측과 8곳 실내 `_legend_layout().lines`에 `"탐방로"` 미포함 및 `tests/area_map.gd` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#93` `PM-P3-003`) 발굴, `p1-verifier` (`#94`) 확정.

---

#### [IMP-F041] 시각 캡처 검수 결함: 마을 지도 8개 출입구 아이콘 무구분(`door` 단일화), 실내 진입 상단 헤드룸 클리핑, 개울 남단 직선 절단

- **Pass**: Implementation
- **Pattern**: `VIS-001` / `UI-003`
- **Area**: 마을 지도 아이콘 구분·실내 카메라 프레이밍·마을 개울 시각 마감 (`game/scripts/area_map.gd:1230`, `art/review/map_town.png`, `art/review/v060_phase3_interiors.png`, `art/review/v060_phase3_village_overview.png`, `tasks/volume_up_060.md:263`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 3 시각 캡처 3종 직접 육안 검수 결과, 마을 지도 위 8개 건물 출입구가 전부 동일한 `door` 아이콘으로 그려져 4대 핵심 시설 구분이 어렵고, 실내 진입 직후 상단 벽난로·NPC 머리가 뷰포트 상단 경계에 맞닿거나 미세 클리핑되며, 마을 전경 남쪽 개울 끝단이 풀밭 한가운데서 평평한 직선으로 절단되어 보인다.
- **Evidence**:
  - `game/scripts/area_map.gd:1230` & `art/review/map_town.png`: `var icon_id := "door" if kind.begins_with("door_") else ...`로 `door_shop`·`door_inn`·`door_elder`·`door_chest`·`door_house_1..4` 8개가 지도 위에서 모두 동일한 흰 문 아이콘으로만 렌더링되어 범례 거리(`m`) 대조 없이는 핵심 시설 위치를 즉시 식별할 수 없음.
  - `art/review/v060_phase3_interiors.png`: `inn`·`shop` 컷어웨이(`size = 11.2`) 진입 시 상단 벽난로 윗부분과 여관주인/상인 머리 위 여백이 뷰포트 상단 경계에 맞닿거나 미세 클리핑됨 (`tasks/volume_up_060.md:263`에도 인지 기록).
  - `art/review/v060_phase3_village_overview.png`: 화면 하단 남쪽 `VillageBrook` 수면이 풀밭 속에서 둥근 마감·외곽 연장 없이 평평한 직선 사각형 끝으로 끊기며, 북쪽 아치 교량 동편 돌길이 교량 직후 빈 풀밭에서 종료됨(물리/도로 관통 결함은 `DBG-F066`/`IMP-F038`과 별도의 시각 마감 항목).
- **Expected**: 마을 지도에서 4대 핵심 시설(`상점`/`여관`/`촌장 회관`/`창고`) 출입구가 가정집 4채와 아이콘으로 즉시 구분되고, 실내 진입 카메라에서 NPC 머리·벽난로 상단에 충분한 헤드룸이 확보되며, 개울 남단은 시야 외곽 연장 또는 자연 마감되어야 한다.
- **Actual**: 8개 출입구 아이콘이 모두 동일하고, 실내 진입 상단 여백이 빠듯하며, 마을 개울 남단이 직선 사각형으로 절단되어 보인다.
- **Impact**: 마을 지도 탐색 직관성과 Phase 3 핵심 볼륨업 구간의 실내/야외 시각 완성도가 저하된다.
- **Suggested Fix**: `game/scripts/area_map.gd:1230`에서 `door_shop→"shop"`, `door_inn→"inn"`, `door_elder→"elder"`, `door_chest→"chest"`로 매핑하고 `door_house_1..4`만 `"door"`를 유지하며, 실내 카메라 타깃 Z를 북쪽으로 `-0.6~-0.9m` 보정(또는 `size = 11.8~12.2`)하고, `VillageBrook` 남단을 시야 외곽까지 연장하거나 석재 수문/수풀로 마감한다.
- **Re-audit Method**: 수정 후 `art/review/map_town.png`, `art/review/v060_phase3_interiors.png`, `art/review/v060_phase3_village_overview.png`를 Forward+ Vulkan으로 재캡처해 4대 시설 아이콘 구분·실내 상단 헤드룸·개울 남단 마감을 육안 검수한다.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#93` `PM-P3-004`) 발굴, `p1-verifier` (`#94`) 확정.

---

#### [IMP-F042] 상위 제품·설계 문서(`spec.md:7`, `designs.md:10`)의 Phase 3 확정 계약 백필 누락

- **Pass**: Implementation
- **Pattern**: `IMP-004` / `DOC-BACKFILL-001`
- **Area**: 최상위 기준 문서 동기화 (`spec.md:7`, `designs.md:10`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `tasks/volume_up_060.md`(Section 7), `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`는 Phase 3 확정 계약과 수치로 갱신되었으나, 최상위 기준 문서인 `spec.md:7`과 `designs.md:10`은 Phase 0 당시 2문장 초안 요약 상태 그대로 남아 있다(Phase 1 `spec.md:8`/`designs.md:8` 및 Phase 2 `spec.md:11`/`designs.md:9` 백필 수준과 불일치).
- **Evidence**:
  - `spec.md:7`: 여관 숙박(5코인, HP/MP 전회복)·버프 3종 가격/효과(`stamina` 12코인 최대 HP +20% 최소 +25, `focus` 15코인 공격·주문력 +15% 최소 +2, `breeze` 15코인 이속 +12%·처치 XP +20%), Save Schema v4 무변경(`slot_store.gd` 0줄 diff)·런타임 메모리(`_inn_buff`) 생명주기·Phase 4 v5 영속화 전환, `0.12s` 페이드(`reduced_flash` 즉시)·카메라 `15.0↔11.2`, 신규 마을 GLB 21종·SVG 2종(총 56종) 계약이 미기재됨.
  - `designs.md:10`: `"짧은 페이드 전환으로 독립 실내 스테이지에 진입..."` 2문장만 존재하며 `0.12s` 페이드(`reduced_flash` 즉시) 및 전환 입력 차단 규칙, 카메라 `15.0↔11.2`, `+Z` `0.32m` 컷어웨이 턱, 여관 모달 UX(숙박·3종 버프 카드·HUD 버프 배지), 실내 `512×448` 목조 평면도·야외 `44×44m` 미니맵 추적 기준이 누락됨.
- **Expected**: Phase 1·2와 동일하게 Phase 3 완료 시점의 확정 계약·수치·UX 기준·보안/메모리 경계가 `spec.md:7`과 `designs.md:10`에도 동기화되어야 한다(`AGENTS.md §6.5`).
- **Actual**: `spec.md:7`과 `designs.md:10`이 Phase 0 초안 요약에 머물러 있다.
- **Impact**: Phase 4(Save Schema v5 승격 및 버프 프레임워크 확장) 작업 시 최상위 기준 문서에서 Phase 3 확정 수치·메모리 생명주기·실내 전환 계약을 직접 확인할 수 없다.
- **Suggested Fix**: `spec.md:7`과 `designs.md:10`을 `tasks/volume_up_060.md` Section 7 및 `IMPLEMENTATION_SUMMARY.md:23-29`의 Phase 3 확정 계약(본 감사 `DBG-F067` 페이드 전환 차단 규칙·`SEC-F011` 창고 격리 포함)과 일치하도록 보강한다.
- **Re-audit Method**: `spec.md:7`·`designs.md:10`과 실제 코드(`inn_rules.gd`, `session.gd`, `main.gd`, `village_layout.gd`, `village_interior.gd`)·`tasks/volume_up_060.md` Section 7 라인 대조 일치 확인.
- **Owner**: Coder
- **Notes**: `session-spec` (`#92` `SS-P3-004`) 발굴, `p1-verifier` (`#94`) 확정. 확정 기준은 이미 `tasks/volume_up_060.md` Section 7·`IMPLEMENTATION_SUMMARY.md`에 존재하므로 `Needs Spec Clarification`이 아닌 `Needs Fix`로 분류.

---

#### [IMP-F043] 신규 NPC 3종(및 기존 NPC 4종) `.glb.import` 원시 `Idle` `loop_mode = 0` (`village.gd:58-60` 런타임 패치 의존)

- **Pass**: Implementation
- **Pattern**: `ASSET-001`
- **Area**: NPC 애니메이션 임포트 메타데이터 (`game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60`)
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 현 런타임 12/12 정상, 원시 `.glb.import` 메타 정비 권고)*
- **Summary**: 신규 NPC 3종(`npc_innkeeper`, `npc_villager_a`, `npc_villager_b`) 모두 `Idle` 클립(`len=1.600s`)이 정상 포함되어 있으며 실제 게임 월드(`village.gd:58-60`)에서는 런타임으로 `Animation.LOOP_LINEAR`가 강제되어 야외 5명 + 실내 7명 총 12/12 전원 정상 반복 재생되나, `.glb.import` 원시 임포트 메타 자체는 `loop_mode = 0 (LOOP_NONE)` 상태다.
- **Evidence**:
  - Godot `4.7.2` 실측(`#93` `PM-P3-005`, `#94` 교차 검증): 원시 GLB 로드 시 `RAW_NPC npc_{innkeeper,villager_a,villager_b}.glb -> Idle loop_mode=0 (LOOP_LINEAR=1) len=1.600`.
  - 실배치 런타임 검증: `LIVE_TOWN aps=5 ap_bad=0`, `LIVE_INT_TOTAL aps=7 ap_bad=0` — 총 **12/12 전원** `is_playing()==true`, `current_animation=="Idle"`, `loop_mode==Animation.LOOP_LINEAR` 확인(`game/scripts/world/village.gd:58-60`에서 `clip.loop_mode = Animation.LOOP_LINEAR` 부여).
- **Expected**: 현 런타임 정상 동작 유지에 더해, 에셋 `.glb.import` 원시 메타 자체도 `LOOP_LINEAR`로 고정하면 향후 `village.gd`를 경유하지 않는 프리뷰·컷신·신규 스폰 경로에서도 정지 회귀(`REND-01`)를 원천 차단할 수 있다.
- **Actual**: 현 게임플레이상 결함은 **0건**이나 `village.gd:58-60`의 런타임 패치에 의존하고 있다.
- **Impact**: 현 Phase 3 런타임 영향 없음(비차단 `Info` Observation; 향후 NPC 직접 인스턴스화 경로 추가 시 주의 필요).
- **Suggested Fix**: 추후 에셋 리임포트 정비 시 7종 NPC `.glb.import`의 `Idle` 트랙 `loop_mode = 1 (LOOP_LINEAR)` 설정 권장.
- **Re-audit Method**: 원시 GLB 로드 시 `Idle.loop_mode == Animation.LOOP_LINEAR` 및 실배치 12/12 반복 재생 유지 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#93` `PM-P3-005`) 발굴, `p1-verifier` (`#94`) 교차 확인. 게이트 미차단 Observation(Section 8 참조).

---

## 4. Pass 2 — Debug Review

### 4.1 선행 보강 Pass 2 Re-audit 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit) | 원제 · 심각도 | Re-audit 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`DBG-F065`** *(Re-audit #1)* | `fog_of_war.gd` `reveal_circle()`의 `_reset_clean = false` 누락으로 `reset()` / `load_bytes(all_zeros)` / 색상·알파 변경 시 개방 픽셀 전체 소실 · `Minor` | **`Resolved`** | `game/scripts/world/fog_of_war.gd:186, 202-315`, `game/tests/fog_of_war_test.gd:105-126` | 공식 QA `game/tests/fog_of_war_test.gd` (**33 checks**, `+3`, 0 fail) + `#91` 바이트 스킵 60경계+7알파 프로브 + `#94` 유휴 단독 벤치마크 | `reveal_circle()` `if added > 0:` 내 `_reset_clean = false`(`186`행) 반영, 미참조 `_inv_weight_table` 제거(`has_inv_weight_table=false`). 신규 바이트 스킵(`skip_hidden=true`, `214-232`행) 60종 바이트 경계 단일 셀 `diffs=0` + 7종 정수배 `max_alpha`(`0.2..1.0`) `ma_diffs={}`(1-LSB 오차 0건). Case 1A/1B/1C `a1a/a1b/a1c=0.000`. 유휴 단독 `FOG_BENCH` **`inc_med=0.031ms` (`p95=0.047ms`), `full_med=0.865ms` (`p95=1.026ms`)** | 없음 / 신규 Finding 없음 |
| **`DBG-F064`** *(Phase 3 선행 보강)* | `AreaMap._charts` 캐시 키 충돌 예방(`chart_id`) 및 `FORMAT_L8` 방어 가드(Phase 3 부분) + cold 베이크 최적화(Phase 6 부분) · `Info` | **Phase 3 `Resolved` / Phase 6 `Deferred to Later Phase`** | `game/scripts/area_map.gd:454, 465-467, 763`, `game/scripts/minimap.gd:46, 49-54`, `game/scripts/world.gd:210, 383` | `tests/area_map.gd` + `game/tests/world_test.gd` + `#93` 9종 캐시·`RGB8`/`RGBA8`→`L8` 주입 프로브 | `_charts` 키가 `str(data.get("chart_id", region))`로 확장되어 `"town"` + 실내 8곳(`"interior:shop"`..`"interior:house_4"`) **9종 고유 텍스처 캐시(`distinct=9/9`, 동일 크기 `house_1~3` 충돌 0건, 캐시 히트 4/4)** 확인. `_chart()` `FORMAT_L8` 방어 변환(`465-467`행)에 `RGB8`/`RGBA8` 강제 주입 시 오류 0건·픽셀 100% 동치(`exact_match=true`, 4/4) | Phase 6 콜드 베이크 사전 구움(`res://assets/maps/`)은 기존 계획대로 `Deferred to Later Phase` 유지 / 신규 Finding 없음 |

### 4.2 Phase 3 Pass 2 신규 Findings (7건: `DBG-F066` ~ `DBG-F072` — Major 2, Minor 5, Info 0)

#### [DBG-F066] 마을 동쪽 개울 목조 아치 교량 2개(`bridge_main`·`bridge_north`) 상판 높이(`+0.589m`)·물리 콜라이더 및 난간(`+1.929m`) 충돌체 완전 누락

- **Pass**: Debug
- **Pattern**: `DBG-001` / `GEO-001`
- **Area**: 마을 교량 보행면·물리 충돌 정합 (`game/scripts/world/village.gd:83-85`, `game/scripts/world/height.gd:71-95`, `game/scripts/world.gd:39-42`, `art/blender/village_assets_v060.py:137-169`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `village_bridge.glb`는 중앙 아치 상판 높이가 `+0.589m`, 양측 목조 난간이 `+1.929m`인 아치 교량이나, `village.gd:83-85`와 `height.gd:71-95`가 마을 교량의 바닥/램프 콜라이더·보행 고도 공식·난간 충돌체를 전혀 구현하지 않아 영웅이 다리를 건널 때 나무 상판 속으로 `0.59m`(신장의 39%) 파묻혀 관통하고 양측 난간도 그대로 통과한다.
- **Evidence**:
  - `art/blender/village_assets_v060.py:143-166`: `village_bridge.glb`(`length=6.4m, width=3.8m`)의 상판 상단 공식은 `y = 0.17 + 0.42 * (1 - (x/3.2)^2)`로 중앙(`x=0`)에서 **`+0.590m`**, 양단(`|x|=3.2`)에서 **`+0.170m`**이며 좌우 난간 높이가 약 `1.93m`.
  - Godot `4.7.2` 실측(`#91` `WT-P3-001`, `#94` 교차 검증 — `bridge_main` `(29.32, 3.50)` 및 `bridge_north` `(25.90, -14.00)`):
    - GLB AABB: `size = (6.65, 2.11, 4.16)`, 보행 차선(`|z| <= 1.1`) 상판 높이 `deck_y = [-0.180..0.589]`, 중앙 `center_deck_y = [0.398..0.589]`, 난간 `rail_max_y = 1.929m`.
    - 물리 레이캐스트 및 높이 조회: **`phys_ground_y = 0.000m`**, **`world.ground_at() = 0.000m`**, **`rail_collider = false`**.
  - `game/scripts/world/village.gd:83-85`: `_place_glb("res://assets/models/village/village_bridge.glb", pos, 0.0, Vector3.ONE, false, false, false)`만 호출하고 `g.solid`/경사로 콜라이더 0건.
  - `game/scripts/world/height.gd:71-95`: `region < 0`이면 마을 교량 분기 없이 `altitude()`가 무조건 `0.0`을 반환.
- **Expected**: 영웅이 `bridge_main`/`bridge_north`를 건널 때 아치 목조 상판 위(`y ≈ 0.17~0.59m`)를 자연스럽게 밟고 지나가며(`|phys_y - visual_deck_y| < 0.03m`), 양측 목조 난간이 측면 이탈을 물리적으로 차단해야 한다(Phase 1 필드 교량 `DBG-F051` 기준과 동일).
- **Actual**: 영웅 발이 `y = 0.000m`에 고정되어 중앙 상판 아래로 `0.59m`(무릎~허리 높이) 잠긴 채 다리 판자를 관통하며, 양측 `1.93m` 목조 난간도 충돌 없이 그대로 통과한다.
- **Impact**: `house_4` 진입 주동선인 `bridge_main`과 북부 교량 `bridge_north`에서 모든 플레이어가 즉시 목격하는 명백한 3D 캐릭터 바닥 매몰·난간 관통 결함.
- **Suggested Fix**:
  1. `game/scripts/world/height.gd:71-95` `walking_surface(p, region)`(또는 `world.gd:39-42`에서 `region == -1 and interior_id.is_empty()`일 때)에 `VillageLayout.bridges()` 2개 구간(`|dz| <= 1.9`, `|dx| <= 3.6`)의 아치 상판/양단 램프 높이(`0.17 + 0.42 * (1.0 - (dx / 3.2)^2)`, `|dx| ∈ [3.0, 3.6]` `0.0` 보간)를 반영한다(실내에서는 `0.0` 유지).
  2. `game/scripts/world/village.gd:83-85` `village_bridge()`에 아치 보행면 근사 `ConvexPolygonShape3D`(또는 계단 없는 세그먼트 경사로) 물리 바닥 및 좌/우 난간 `g.solid(Vector3(0, 0.9, ±1.82), Vector3(6.4, 1.8, 0.28))`를 추가한다(아치 곡률을 낮추는 경우에도 시각 상판과 `height.gd`/물리 콜라이더를 단일 공식으로 일치).
- **Re-audit Method**: `bridge_main`·`bridge_north` 중앙(`x=0`)·중간(`±1.6m`)·양단(`±3.2m`) 하향 레이캐스트와 `world.ground_at()`이 GLB 시각 상판 상단과 `< 0.03m` 이내 일치하고, 측면 레이캐스트가 난간에 차단되며, 실내 8곳(`interior_id != ""`)에서는 `ground_at() == 0.0` 유지됨을 독립 프로브 및 `world_test.gd` 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#91` `WT-P3-001`) 발굴, `p1-verifier` (`#94`) 교차 검증 및 확정. `XPF-F011` 핵심 원인.

---

#### [DBG-F067] 실내↔야외 `0.12s` 페이드 전환 상태머신의 HUD/플레이어 입력 경합, 실패 시 영구 흑화면 데드락 및 헤드리스 CI 0% 커버리지

- **Pass**: Debug *(Pass 3 입력/상태 경계 교차 참조)*
- **Pattern**: `DBG-001` / `SEC-004` / `TEST-001`
- **Area**: 실내 전환 상태머신 (`game/scripts/main.gd:67-76, 407-409, 525-600`, `game/scripts/hud.gd:227-230, 908-919`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 실제 GPU 실행(`DisplayServer.get_name() != "headless"`, `reduced_flash == false`, `dur = 0.12s`)에서 `_enter_interior()`/`_exit_interior()`의 `await tw_in.finished`·`await tw_out.finished` 구간에 4가지 상태머신 결함(HUD 클릭 트윈 동결·모달 암전·명령 무음 폐기, 플레이어 물리/전투 입력 미동결, 조기 반환 시 영구 흑화면, 헤드리스 CI 0% 커버리지)이 동시 존재한다.
- **Evidence**:
  1. **HUD `Shortcuts` 클릭 → 페이드 동결 + 모달 암전 + 명령 무음 폐기**:
     - `game/scripts/main.gd:67-76`: `_fade_layer.layer = 50` (`HUD.layer = 10`보다 상위), `_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE`.
     - `game/scripts/main.gd:543, 561, 577, 594`: `create_tween()`이 기본 `TWEEN_PAUSE_BOUND`로 `Main`에 바인딩됨.
     - Godot `4.7.2` 실측(`#92` `SS-P3-001`, `#94` 교차 검증): `transitioning == true` & `tw_in` 진행 중(`a = 0.417`)에 좌상단 `Quickpause` 버튼이 클릭을 수신 → `hud.open_panel("pause")`가 `get_tree().paused = true` 설정 → `tw_in`이 `a = 0.417`에서 즉시 동결되어 `layer = 50` 반투명 흑막이 모달을 가리고, 이 상태에서 `hud.command`로 발행한 명령(`auto`/`title`/`quit`/`equip` 등)이 `main.gd:408` (`if transitioning: return`)에 의해 무음 폐기됨 확인(`seq`·`auto` 불변).
  2. **페이드 중 플레이어 물리·전투 입력 미동결**:
     - `game/scripts/main.gd:537, 573`: `player.interrupt_action()`은 `await tw_in.finished` 전에만 1회 호출되고 `player._physics_process()`·`_unhandled_input()`은 동결되지 않음(실측: `transitioning == true`에서 `is_physics_processing() == true`, `is_processing_unhandled_input() == true`, `_start_move("dodge", ...)` 실행 가능). `await tw_in.finished` 이후 목적지 텔레포트(`553`, `585`행) 전 2차 `interrupt_action()`도 없어 `0.12s` 동안 입력한 회피/공격/스킬(MP·쿨다운·`_move`/`collision_mask`)이 목적지로 누출됨.
  3. **조기 반환 시 영구 흑화면(`_fade_rect.color.a == 1.0`) 잔류**:
     - `game/scripts/main.gd:546-552, 580-582`: `await tw_in.finished` 직후 `world.build_interior(interior_id)`가 `false`를 반환하거나 `shutting_down`/인스턴스 유효성 실패로 조기 반환할 때 `_fade_rect.color.a = 0.0` 초기화가 누락되어 `layer = 50` 완전 불투명 검정 화면이 영구 잔류함.
  4. **CI 0% 커버리지**: `game/scripts/main.gd:526`이 `DisplayServer.get_name() == "headless"`에서 무조건 `0.0`을 반환해 `tests/village_interiors.gd` 포함 42종 QA가 `dur > 0.0` 분기를 단 1회도 실행하지 못함.
- **Expected**: `0.12s` 페이드 전환 전 구간에서 모든 마우스/HUD 단축버튼 및 플레이어 이동·전투 입력이 차단되고, 일시정지·오류·빌드 실패 등 모든 종료 경로에서 `_fade_rect.color.a = 0.0`·입력 복원·`transitioning = false`가 예외 없이 보장되며, 자동 회귀 테스트가 `dur > 0.0` 경로를 검증해야 한다.
- **Actual**: GPU 환경 `0.12s` 페이드 중 `Quick*` 클릭 시 트윈 동결·모달 암전·명령 무음 폐기가 발생하고, 플레이어 액션이 목적지로 누출되며, `tw_in` 후 조기 반환 시 영구 흑화면이 남는다.
- **Impact**: 실제 플레이어(GPU 환경)가 건물 출입 직전/도중 HUD 단축 아이콘 클릭이나 이동/스킬 입력을 할 때 UI 먹통·반투명 암전·원치 않는 MP/쿨다운 소모가 발생하며, 오류 경로에서는 복구 불가능한 흑화면으로 이어진다.
- **Suggested Fix**:
  1. `_enter_interior()`/`_exit_interior()` 진입 시 `_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP`으로 전환해 HUD 클릭을 차단하고(`hud.open_panel()`에도 `transitioning` 방어 추가 가능), `player.set_physics_process(false)`·`player.set_process_unhandled_input(false)`로 플레이어 입력/물리를 동결한다.
  2. `tw_in`/`tw_out`에 `tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`를 지정해 `error_layer`/일시정지 시 데드락을 방지하고, `await tw_in.finished` 이후 `player.interrupt_action()`을 재확인한다.
  3. 공통 정리 헬퍼(`_finish_interior_transition()`)를 두어 성공·실패·조기 반환 모든 분기에서 `_fade_rect.color.a = 0.0`, `_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE`, 플레이어 처리 복원, `transitioning = false`를 반드시 수행한다.
  4. `main.gd`에 테스트용 페이드 길이 오버라이드(예: `var _fade_override := -1.0`)를 두고 `tests/village_interiors.gd`에 `dur = 0.12` 상태머신 회귀(전환 중 `Quickpause`/플레이어 입력 차단, `paused=true` 비동결, 조기 실패 시 `alpha == 0.0` 복원)를 추가한다.
- **Re-audit Method**: `dur = 0.12`로 설정한 헤드리스 프로브 및 확장된 `tests/village_interiors.gd`에서 전환 중 `Quickpause` 클릭 차단·`player` 동결·`tw_in` 중 `paused=true` 비동결·조기 실패 시 `_fade_rect.color.a == 0.0` 복원을 검증한다.
- **Owner**: Coder
- **Notes**: `session-spec` (`#92` `SS-P3-001`) 발굴, `p1-verifier` (`#94`) 교차 검증 및 확정. `XPF-F012` 핵심 원인.

---

#### [DBG-F068] 필드 지도 필터(`map_filters`)가 토글 UI 없는 마을·실내 8곳 지도로 누출되어 마커·라벨 0건 소실

- **Pass**: Debug
- **Pattern**: `DBG-001` / `UI-001`
- **Area**: 지도 모달 필터 상태 격리 (`game/scripts/hud.gd:545, 568-582`, `game/scripts/area_map.gd:790, 823, 916, 979, 1350, 1371`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 필드 지도에서 `서비스`(`services`) 또는 `랜드마크`(`landmarks`) 필터를 끈 뒤 마을이나 실내 8곳 지도를 열면, 마을/실내 `MapToolbar`에는 필터 토글 버튼이 생성되지 않는데도(`if is_field:`) `AreaMap`이 해당 필터를 그대로 적용해 마을 출입구·시설 10종·구역 라벨 6종 및 실내 출구/시설 마커가 전부 사라지고 마을 내에서는 복구할 수 없다.
- **Evidence**:
  - `game/scripts/hud.gd:545`: `chart.filters = map_filters.duplicate()`가 `is_field` 여부와 무관하게 전달되며, `568`행(`if is_field:`)은 `region < 0`에서 필터 토글 버튼을 생성하지 않음.
  - `game/scripts/area_map.gd:790, 823, 916, 979, 1350, 1371`: `region < 0`(마을·실내)에서도 `filters["services"]`/`filters["landmarks"]`로 마커·라벨 렌더링 및 범례 명암을 제어함.
  - Godot `4.7.2` 실측(`#93` `PM-P3-001`): `services=false, landmarks=false` 설정 후 마을 및 여관 실내 지도 오픈 시 `HUD_TOWN_MAP_FILTER_LEAK filter_btns=0 shown_pts=0 shown_lbls=0`, `FILTER_LEAK_CHECK town_pts=0/10 town_labels=0/6 inn_pts=0/2`.
- **Expected**: 필터 UI를 제공하지 않는 야외 마을 및 실내 8곳 지도에서는 필드 `map_filters` 상태와 무관하게 모든 출입구·시설·출구 마커와 마을 구역 라벨이 항상 표시되어야 한다.
- **Actual**: 필드에서 끈 필터가 마을·실내 지도에 그대로 적용되어 마커·라벨이 0건으로 숨겨지고, 다시 필드로 출격하기 전까지 마을 안에서는 되돌릴 UI가 존재하지 않는다.
- **Impact**: 필드 탐험 중 지도 혼잡도를 줄이려 `서비스`/`랜드마크` 필터를 끈 플레이어가 귀환 후 마을·실내 지도에서 모든 문과 구역명을 잃는 UX 막힘 발생.
- **Suggested Fix**: `game/scripts/hud.gd:545`를 `chart.filters = map_filters.duplicate() if is_field else {"waypoints": true, "caches": true, "landmarks": true, "services": true}`로 수정하고, `game/scripts/area_map.gd:790, 823, 916, 979, 1350`에서도 `int(map_data.region) < 0`일 때는 `services`/`landmarks`를 항상 `true`로 평가하도록 방어한다.
- **Re-audit Method**: `hud.map_filters["services"]=false; hud.map_filters["landmarks"]=false` 상태에서 마을 및 `interior:inn` 지도를 열어 `shown_pts == 10`/`2`, `shown_lbls == 6` 출력과 필드 재진입 시 기존 필터 보존을 확인한다.
- **Owner**: Coder
- **Notes**: `props-map-ui` (`#93` `PM-P3-001`) 발굴, `p1-verifier` (`#94`) 확정.

---

#### [DBG-F069] 야외 마을 침엽수 2그루 동쪽 개울(`VillageBrook`) 수면 위 배치 및 보행 구역 내 침엽수 41그루·울타리 4열·가로등 8개 콜라이더 누락

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 야외 마을 식생·프롭 수면 배제 및 물리 충돌 (`game/scripts/world/village.gd:154-155, 175-185, 278-311`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `village.gd:303-308`이 북쪽 외곽 침엽수 36그루를 배치할 때 동쪽 개울 수면 검사를 하지 않아 침엽수 2그루가 개울 물속에 생성되며, 보행 구역(`96×80m`) 내부의 침엽수 41그루·나무 울타리 4열·가로등 8개에 물리 충돌체가 누락되어 플레이어가 그대로 관통한다.
- **Evidence**:
  - Godot `4.7.2` 실측(`#91` `WT-P3-003`): `village.gd:303-308`(`x∈[-47,47], z∈[-38,-29]`) 배치 침엽수 36그루 중 **2그루가 `VillageBrook` 수면(`shallow`) 내부에 생성**됨:
    - `(25.50, -31.66)` — 개울 중심 `x=27.28`, 반폭 `2.03m`, 거리 `1.78m <= 2.03m` (`surf=shallow`)
    - `(26.90, -33.24)` — 개울 중심 `x=27.63`, 반폭 `2.09m`, 거리 `0.73m <= 2.09m` (`surf=shallow`)
  - `game/scripts/world/village.gd:154-155, 175-185, 278-311`: 활엽수 14그루(`154-155`행)에는 `g.solid`가 있으나, 동일 보행 경계 내 침엽수 **41그루**(`303-311`행), 울타리 **4열**(`290-293`행), 가로등 **8개**(`278-284`행)에는 `g.solid`가 전무함.
- **Expected**: 마을 보행 구역 내 모든 침엽수는 개울 수면(`shallow`) 및 기슭(`+1.5m` 이상)을 회피해 육지에 배치되고, 보행 구역 내 나무·울타리·가로등은 일관된 물리 충돌체를 가져야 한다.
- **Actual**: 침엽수 2그루가 개울 물속에서 자라며 침엽수 41그루·울타리 4열·가로등 8개를 플레이어가 충돌 없이 관통한다.
- **Impact**: 개울 상류 수면 위 부유 나무 노출(Phase 1 `DBG-F046`과 동일 유형) 및 마을 외곽 울타리·나무·가로등 유령 관통.
- **Suggested Fix**: `village.gd:303-311` 침엽수 배치 시 `absf(pos.x - VillageLayout.brook_center_x(pos.z)) < VillageLayout.BROOK_HALF_W + 1.8`이면 건너뛰거나 재추첨하고, 보행 구역 내 침엽수(`0.42×1.8×0.42`), `fence()` 선분 박스(`0.25×0.95×len`), 가로등(`0.28×2.4×0.28`)에 `g.solid`를 추가한다(도로·문 앞 무간섭 재확인).
- **Re-audit Method**: 야외 마을 프로브에서 `conifers_in_brook == 0` 및 침엽수·울타리·가로등 캡슐 충돌 검출과 도로/문 앞 비중첩을 확인한다.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#91` `WT-P3-003`) 발굴, `p1-verifier` (`#94`) 확정. `XPF-F011` 연계.

---

#### [DBG-F070] `_buy_inn_buff()` 이중 `changed.emit()` 일시적 비일관 스냅샷 노출 및 `args.buff` `str()` 비엄격 타입 변환

- **Pass**: Debug *(Pass 3 입력 검증 교차 참조)*
- **Pattern**: `DBG-001` / `SEC-002`
- **Area**: 여관 버프 거래 상태 전이 및 입력 검증 (`game/scripts/session.gd:462-463, 714-739`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `_buy_inn_buff()`가 `_inn_buff`를 갱신하기 전에 `_commit(next)`를 호출해 `changed` 신호가 2회 발화되며 1차 발화 시 코인은 차감됐으나 버프·능력치가 구버전인 비일관 스냅샷이 구독자에게 노출되고, `args.buff`는 `is String` 엄격 타입 검사 없이 `str()`로 암묵 변환한다.
- **Evidence**:
  - `game/scripts/session.gd:730-733`: `var saved := _commit(next)`(내부 `176`행 1차 `changed.emit()`) → `_inn_buff = buff_id` → `changed.emit()`(2차).
  - Godot `4.7.2` 실측(`#92` `SS-P3-003`, `stamina` 구매 시 `session.changed` 구독 로그):
    `OBS_BUY_BUFF_EMIT_LOG=[{ "coins": 278, "buff": "", "max_hp": 108 }, { "coins": 278, "buff": "stamina", "max_hp": 133 }]`
    1차 발화에서 `coins`는 이미 `-12` 차감·저장되었으나 `buff == ""`, `max_hp == 108`로 일시 불일치 발생(`main._session_changed()` 및 HUD 이중 갱신). 반면 `act("return")`(`session.gd:631-636`)은 선변경 후 저장 실패 시 롤백하는 단일 `changed.emit()` 패턴을 이미 사용 중.
  - `game/scripts/session.gd:463`: `return _buy_inn_buff(str(args.get("buff", "")))` — `StringName(&"focus")` 전달 시 실측 `OBS_STRINGNAME_BUFF_ACCEPTED=true` (`equip_skill`·`waypoint_travel`·`map_waypoint_travel`의 `is String` 엄격 검증과 불일치).
- **Expected**: `inn_buff`는 `args.get("buff") is String`을 엄격 검증하고, `_inn_buff` 변경과 `_commit(next)`가 단일 원자적 `changed.emit()`으로 일관된 스냅샷을 전파(저장 실패 시 `_inn_buff` 롤백)해야 한다.
- **Actual**: `changed`가 2회 발화하며 1차 시점에 코인만 차감된 비일관 스냅샷이 전파되고, `StringName` 입력이 `str()`로 암묵 변환된다.
- **Impact**: `session.changed` 구독자(HUD 및 향후 Phase 4 버프 프레임워크/로거)의 중복 재계산과 1차 콜백 시점의 상태 불일치 위험, 액션 입력 타입 검증 일관성 저하.
- **Suggested Fix**:
  1. `game/scripts/session.gd:462-463`: `var raw_buff: Variant = args.get("buff", null); if not (raw_buff is String): return _fail("UNAVAILABLE"); return _buy_inn_buff(raw_buff as String)`.
  2. `game/scripts/session.gd:726-738`: `act("return")`과 동일하게 `_commit(next)` 직전에 `var prev_buff := _inn_buff; _inn_buff = buff_id`를 설정하고 `not saved` 시 `_inn_buff = prev_buff`로 롤백해 단일 `changed.emit()`과 일관 스냅샷을 보장한다(`hero.heal(hero.max_hp - prev_max_hp)`는 `if saved:` 직후 유지).
- **Re-audit Method**: `stamina` 구매 시 `session.changed` 발화 횟수 `== 1` 및 단일 발화 시점에 `coins`/`_inn_buff`/`max_hp` 동시 일치, `SAVE_FAILED` 시 `_inn_buff` 롤백, `&"focus"` 거부 확인.
- **Owner**: Coder
- **Notes**: `session-spec` (`#92` `SS-P3-003`) 발굴, `p1-verifier` (`#94`) 확정. `XPF-F012` 연계.

---

#### [DBG-F071] `IMP-F031` 후속 결함: `fields.gd:1007` 비산림 슬롯 5(R2 고사목 431그루)·슬롯 7(R1/2/4/5 바위 1,653개) `solids` 탈락 및 `_theme_setpieces()` 그루터기/이끼 바위 비산림 잔존

- **Pass**: Debug
- **Pattern**: `DBG-001` / `IMP-002`
- **Area**: 비산림 바이옴 프롭 물리 일관성 및 세트피스 테마 (`game/scripts/world/fields.gd:795, 811, 871-883, 946, 1007`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `IMP-F031` 시정으로 추가된 R2 슬롯 5 `dead_tree(0.62)`(431그루)와 R1/R2/R4/R5 슬롯 7 `rocks(1.15)`(1,653개)가 `_prototypes()`에서 `solids`를 생성하지만 `fields.gd:1007`의 하드코딩 슬롯 목록에서 제외되어 물리 충돌체가 전부 폐기되며, `_theme_setpieces()`(`795`, `811`행)에도 비산림 그루터기·녹색 이끼 바위가 여전히 잔존한다.
- **Evidence**:
  - Godot `4.7.2` 실측(`#91` `WT-P3-004`, `#94` 교차 검증):
    - R2(묘지) 슬롯 5: `dead_tree(0.62)` **431그루**(원본 높이 `3.52m`, 배치 높이 `1.5~2.7m`), `_prototypes()` `solids = 1` → `fields.gd:1007` `if variation in [0, 1, 2, 3, 4, 8, 9, 10]`에서 슬롯 `5` 제외로 **431그루 전부 충돌체 누락**(동일 지역 슬롯 4 `dead_tree`는 충돌체 보유).
    - R1/R2/R4/R5 슬롯 7: `rocks(1.15)` **`407 / 393 / 442 / 411개`(총 1,653개)**, `rocks()` `sc >= 1.15` 조건으로 `solids = 1` 생성 → `1007`행 슬롯 `7` 제외로 **1,653개 전부 충돌체 누락**.
    - `_theme_setpieces()`(`fields.gd:795, 811`): R1(사막)·R2(묘지)·R4(설산)·R5(화산)에 여전히 지역당 `prop_tree_stump = 6개`, `prop_boulder_moss = 5개` 배치.
- **Expected**: `_prototypes()`에서 `solids`를 생성하는 대형 프롭(특히 R2 고사목)은 `_groves()`에서도 일관되게 충돌체가 생성(소형 장식 바위는 `sc < 1.15`로 `solids=0` 정렬)되어야 하며, 비산림 바이옴 세트피스의 그루터기·녹색 이끼 바위도 바이옴 테마에 맞게 분기되어야 한다.
- **Actual**: R2 슬롯 5 고사목 431그루와 R1/2/4/5 슬롯 7 바위 1,653개의 `solids`가 조용히 폐기되고, 비산림 세트피스에 그루터기 6개·이끼 바위 5개가 남아 있다.
- **Impact**: 묘지(R2)에서 슬롯 4 고사목은 막히고 슬롯 5 고사목은 관통하는 물리 불일치 및 비산림 세트피스 내 소규모 테마 이질감.
- **Suggested Fix**: `fields.gd:883` 슬롯 7 소형 바위를 비충돌 의도라면 `rocks(Vector3.ZERO, 1.10, ...)`로 조정하고 `1007`행 조건을 `if not shapes[variation].solids.is_empty() and Layout.BOUNDS.has_point(p):`로 통일해 R2 슬롯 5 고사목 충돌체를 복구하며, `fields.gd:795, 811`도 `area in [0, 3]` 분기로 바이옴 암석/고사목으로 치환한다.
- **Re-audit Method**: R2 슬롯 5 고사목 충돌체 생성(`solids` 유무와 `1007`행 100% 일치), 비산림 `setpiece_props`의 `stump`/`moss` 0건, 및 `world_test.gd`·`world_traversal_test.gd` 통과 확인.
- **Owner**: Coder
- **Notes**: `world-terrain` (`#91` `WT-P3-004`) 발굴, `p1-verifier` (`#94`) 확정. `IMP-F031` Re-audit 종결에서 분리된 후속 결함.

---

#### [DBG-F072] `tests/village_interiors.gd:159, 182-190` 여관 모달 키보드 포커스 체인 단언이 직전 `InnBuff_breeze` 구매로 6/6 조합 100% 무음 스킵됨

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: Phase 3 여관 UI 키보드 접근성 회귀 테스트 (`tests/village_interiors.gd:159, 167-190`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `tests/village_interiors.gd`가 `159`행에서 `InnBuff_breeze` 버튼을 클릭해 `breeze` 버프를 활성화한 직후 `167-190`행의 3해상도×2배율 UI 검증 루프에 진입하여, `185`행의 `and not (last_btn as BaseButton).disabled` 조건이 항상 `false`(`breeze_btn_disabled=true`)가 되어 키보드 포커스 체인 단언이 6/6 조합 전부 무음 스킵된다.
- **Evidence**:
  - `tests/village_interiors.gd:159`: `await _click_node("InnBuff_breeze")` 실행으로 현재 활성 버프가 `"breeze"`가 되어 `InnBuff_breeze` 버튼이 `disabled = true`(중복 구매 방지 상태)로 전환됨.
  - `tests/village_interiors.gd:182-190`:
    - `183-184`: `focus_cur = ...find_child("Close")`, `last_btn = ...find_child("InnBuff_breeze")`.
    - `185`: `if is_instance_valid(focus_cur) and is_instance_valid(last_btn) and not (last_btn as BaseButton).disabled:` — `last_btn.disabled == true`이므로 `186-190`행(`check(focus_cur == last_btn, ...)`)이 3해상도(`800×600`, `1280×720`, `1920×1080`) × 2배율(`1.0`, `1.5`) **6/6 조합 전부 실행되지 않고 무음 통과**함(`#94` `p1-verifier` 독립 테스트 감사 실측 `breeze_btn_disabled=true`).
- **Expected**: `designs.md:21`("마지막 동작까지 키보드 접근")에 따라 여관 모달 키보드 포커스 체인 회귀 단언이 6/6 조합 모두에서 실제 실행되고, 검증 대상 버튼이 비활성이라 단언 자체가 건너뛰어지는 False-Green이 발생하지 않아야 한다.
- **Actual**: `InnBuff_breeze`가 이미 구매되어 비활성 상태이므로 6/6 조합 모두 `check()`가 0회 실행되어 여관 모달 키보드 포커스 체인이 회귀 테스트로 보호되지 않는다.
- **Impact**: 여관 모달 내 포커스 이동 경로가 깨져도 `tests/village_interiors.gd`(`306 checks`)가 이를 전혀 탐지하지 못하는 테스트 공백(False-Green).
- **Suggested Fix**: `tests/village_interiors.gd:182-190`에서 (a) 활성 버프(`breeze`) 상태에서 마지막 활성 버튼(`InnBuff_focus` 등 `not disabled`인 최하단 버튼)을 동적 탐색해 포커스 체인을 검증하고 활성 대상이 없으면 즉시 `check(false, ...)`로 실패시키거나, (b) 버프 미구매(또는 `stamina`/`focus` 활성) 상태에서 `InnBuff_breeze`까지 도달하는 6/6 조합 단언이 실제 실행되도록 순서를 재배치해 6건의 `check()`가 실제로 집계되게 한다.
- **Re-audit Method**: 수정된 `tests/village_interiors.gd` 실행 시 총 check 수가 최소 `+6`(306 → 312+ checks, 포커스 체인 6/6 조합 실제 실행) 증가하고, 의도적으로 `InnBuff_*`의 `focus_mode = Control.FOCUS_NONE` 주입 시 6/6 실패 탐지됨을 확인한다.
- **Owner**: Coder
- **Notes**: `p1-verifier` (`#94`) 독립 테스트 감사 발굴. `XPF-F012` 연계.

---

## 5. Pass 3 — Security & Packaging Review

### 5.1 검증된 Phase 3 정상 보안 · Save Schema v4 · 여관/실내 격리 · 패키징 불변식

Godot `4.7.2 --headless` 독립 보안·세션 프로브 3종(`#92`)과 공식 Windows 배포 빌드 스모크(`#94`)로 아래 핵심 불변식이 모두 정상 유지됨을 확인했습니다.

1. **Save Schema v4 무변경 및 호환성 (`game/scripts/slot_store.gd` 0줄 diff)**:
   - `git diff HEAD -- game/scripts/slot_store.gd` **0줄** 확정.
   - 여관 숙박·버프 구매·실내 입퇴장·원정 출발/귀환 후 디스크 `slot-v4-*.sav` 실측: `schema == 4`, `routes.size() == 30`, Phase 1~3 런타임 키(`inn_buff`/`interior_id`/`interior`/`town_return`/`fog_of_war`/`waypoints`) 유출 **0건**.
   - 구 v4(24노선·물약/난이도 미보유) 저장 파일의 Phase 3 로드→30노선+물약 자동 승격 정상 통과.
2. **여관 보안 · 경제 · 전투 · 생명주기 (`inn_rules.gd`, `session.gd`, `main.gd`)**:
   - 원격 차단: 야외 마을, 타 실내(`shop`/`elder`/`chest`/`house_1`), 필드 0, 사망(`hp <= 0`), `transitioning`, `error_layer` 모두에서 `inn_rest`/`inn_buff` `UNAVAILABLE` 차단.
   - 입력/경제/롤백: 빈 문자열·미지 키·`123`·`null`·누락 거부; 코인 부족(`4`/`11`/`14`) `LOW_COINS`; HP+MP 만충 시 `inn_rest` 거부; MP만 부족 또는 HP만 부족 시 `-5`코인 전회복 정상; 동일 버프 중복 구매 거부; `SAVE_FAILED` 시 `inn_rest`·`inn_buff` 모두 코인·HP·MP·`_inn_buff` 완전 롤백.
   - 전투 수치 및 악용 방지: `stamina`(12코인, `+20%` 최소 `+25`: `108→133` 및 `200→240`, 부상 `50→75` 증가분만 회복, 장비 탈착/재장착 무료 회복 악용 0건, `stamina→focus` 교체 시 HP `108/108` 클램프), `focus`(15코인, `+15%` 최소 `+2`, `_power`·`_spell_power` 동시 적용 및 근접 `attack1`/마법 `ember` `_strike_power` 반영), `breeze`(15코인, 이동속도 `+12%`, 필드 일반 처치 XP `6→7`·정예 `+14` `+20%` 적용, Lv 70 상한 초과 0).
   - 생명주기 격리: `inn → 야외 → shop → 야외 → 필드 0`까지 `_inn_buff` 유지; 필드 귀환(`_return_to_town`)·사망(`_on_death`)·슬롯 전환(`new`)·슬롯 교체(`replace`)·타이틀 복귀(`_leave_for_title`)에서 `_inn_buff` 및 `_has_town_return`/`_town_return_pos` 완전 초기화(귀환 시 `VillageLayout.ENTRY` 스폰·카메라 `15.0`).
3. **실내 8곳 시설 격리 및 기존 `SEC-F006`/`map_waypoint_travel` 무회귀**:
   - `inn` 실내에서 `shop`/`elder`/`chest`/`traveler`/`coach` `service_at() == false` 및 `buy`/`buy_potion`/`set_difficulty`/`accept_quest` 전원 차단(단, `store`/`withdraw` 누락은 아래 **`SEC-F011`** 참조).
   - 미지 `interior_id` 및 `transitioning` 중복 진입 차단; 필드 0 `SEC-F006` 원격 `waypoint_travel` 차단 및 `map_waypoint_travel` 정상 이동(`WP_REG activated=true remote_blocked=true map_ok=true`) 무회귀 확인.
4. **배포 패키지 경계**:
   - `game/` 내 `.blend` 파일 **0건**, Windows 패키지 스모크 **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** (`inn.svg`·`door.svg` 포함, `.mcp/`·`tests/` 미포함).

### 5.2 Pass 2 보안 경계 교차 참조

- **`DBG-F067` (`Major`, Pass 2 — `XPF-F012` 연계)**: 실내↔야외 `0.12s` 페이드 전환 중 `_fade_rect.mouse_filter = MOUSE_FILTER_IGNORE` 및 `player` 입력/물리 미동결은 런타임 입력 경계 위반(전환 중 UI 모달 개방·`main.gd:408` 명령 무음 폐기·목적지 액션 누출)을 동반하므로 Pass 3 재감사 시 함께 검증합니다.
- **`DBG-F070` (`Minor`, Pass 2 — `XPF-F012` 연계)**: `session.gd:463` `inn_buff`의 `str(args.get("buff", ""))` 비엄격 타입 변환은 기존 액션(`equip_skill`/`waypoint_travel`/`map_waypoint_travel`)의 `is String` 입력 경계와 통일이 필요합니다.

### 5.3 Phase 3 Pass 3 신규 Findings (2건: `SEC-F011` ~ `SEC-F012` — Minor 1, Info 1)

#### [SEC-F011] 독립 실내화된 창고(`store`/`withdraw`)의 `service_at("chest")` 격리 누락 — 야외 마을·타 실내에서 원격 입출고 허용

- **Pass**: Security
- **Pattern**: `SEC-004`
- **Area**: 마을 실내 서비스 접근 제어 (`game/scripts/session.gd:446, 570-581`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 3에서 창고(`chest`)가 독립 실내(`"chest"` 창고 작업실)로 분리되었고 상점(`shop`)·촌장(`elder`)·여관(`inn`) 액션은 모두 `session.gd`에서 `service_at(...)` 근접/실내 경계를 강제하지만, `store`/`withdraw`는 `if not town`(`446`행)만 검사해 야외 마을이나 여관·상점·촌장 회관·가정집 내부에서도 원격 입출고가 허용된다.
- **Evidence**:
  - `game/scripts/session.gd:454-457, 472, 478, 596, 612, 693, 715`: `buy`/`sell`/`set_difficulty`/`appraise`/`buy_potion`/`accept_quest`/`claim`/`inn_rest`/`inn_buff` 모두 `service_at(...)` 경계 검증 보유.
  - `game/scripts/session.gd:446, 570-581`: `if not town and action in ["store","withdraw","claim","depart"]:` 이후 `store`/`withdraw` 분기(`570-581`행)에 `service_at("chest")` 검사가 누락됨.
  - Godot `4.7.2` 실측(`#92` `SS-P3-002`, `#94` 교차 검증): `inn` 실내(`service == "inn"`, `service_at("chest") == false`)에서 `session.act("store", {"id": 999})` 및 `session.act("withdraw", {"id": 999})` 호출 시 **`OBS_REMOTE_STORE_IN_INN=true`**, **`OBS_REMOTE_WITHDRAW_IN_INN=true`** 확인.
- **Expected**: `service_query.is_valid()`인 런타임 환경에서는 `store`/`withdraw` 역시 창고 작업실(`chest`) 근접 범위(`service_at("chest")`)에서만 허용되어야 한다.
- **Actual**: 야외 마을 및 타 실내(`inn`/`shop`/`elder`/`house_1..4`) 어디서나 `store`/`withdraw` 원격 호출이 성공한다.
- **Impact**: Phase 3 독립 실내 시설 격리 경계의 비대칭 보안 공백(`shop`/`elder`/`inn`은 원격 차단, `chest`만 우회 가능).
- **Suggested Fix**: `game/scripts/session.gd:446` 직후(또는 `570`/`576`행)에 `if action in ["store", "withdraw"] and service_query.is_valid() and not service_at("chest"): return _fail("UNAVAILABLE")`를 추가한다. *(기존 단위 테스트 `appraisal_test`/`equipment_test`/`session_test`는 `service_query` 미바인딩이고, `tests/ui_workshop_review.gd:91`은 사전에 `_service("chest")` 이동 완료 상태이므로 회귀 없음.)*
- **Re-audit Method**: `inn` 실내 및 야외 마을에서 `store`/`withdraw` 거부(`UNAVAILABLE`), `chest` 실내 `anchors.chest`에서 정상 허용, 및 `tests/village_interiors.gd`·`tests/ui_workshop_review.gd`·`game/tests/session_test.gd` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `session-spec` (`#92` `SS-P3-002`) 발굴, `p1-verifier` (`#94`) 교차 검증 및 확정. `XPF-F012` 연계.

---

#### [SEC-F012] 패키징 문양 정적 핀 목록(`tests/packaged_glyphs.gd:23`) Phase 3 신규 `inn`/`door` 미등록 및 `export_presets.cfg` `.blend` 필터 유보 현황

- **Pass**: Security
- **Pattern**: `SEC-005` / `TEST-001`
- **Area**: 배포 패키징 무결성 검증 (`tests/packaged_glyphs.gd:23`, `scripts/build.py:165`, `game/export_presets.cfg:8, 24`)
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 동적 56-SVG 스모크 정상, 정적 핀 목록 확장 권고 · `SEC-F007` Phase 6 유보 연계)*
- **Summary**: `scripts/build.py:165`가 `game/assets/ui/glyphs/*.svg` 56종(`inn.svg`, `door.svg` 포함)을 동적 수집해 배포 `.pck` 로드를 검증하므로 현재 56종 패키징 무결성은 정상이나, `tests/packaged_glyphs.gd:23`의 정적 필수 핀(`checked_refs`)은 `{"pin": true}`만 유지하고 있어 `inn.svg`/`door.svg`가 소스 트리에서 실수로 삭제되어도 정적 핀 단계가 이를 탐지하지 못한다.
- **Evidence**:
  - `tests/packaged_glyphs.gd:23`: `var checked_refs := {"pin": true}` — Phase 3 신규 문양 `"inn"`, `"door"` 미등록(`#92` `SS-P3-005`, `#93`, `#94` 공동 확인).
  - `scripts/build.py:165` 실측: `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root` 정상 통과.
  - `game/export_presets.cfg:8, 24`: `exclude_filter="tests/*,.mcp/*"`는 기존 `SEC-F007`(Phase 6 `*.blend,*.blend1` 방어 배제 일괄 정비 예정) 유보 상태이며, 현재 `game/` 디렉터리 내 `.blend` 파일은 **0건** 확인.
- **Expected**: 동적 56종 검증에 더해 `tests/packaged_glyphs.gd:23` 정적 필수 핀 목록에도 Phase 3 필수 신규 문양(`inn`, `door`)을 명시해 소스 누락 회귀까지 차단하는 것이 바람직하다.
- **Actual**: 현재 Windows `.pck` 내 56종 SVG 로드 및 `.blend` 비혼입은 모두 정상이나, 정적 핀 목록이 Phase 1(`pin`) 시점에 머물러 있다.
- **Impact**: 현 배포 패키지 보안·무결성 차단 영향 없음(비차단 `Info` Observation).
- **Suggested Fix**: `tests/packaged_glyphs.gd:23`을 `var checked_refs := {"pin": true, "inn": true, "door": true}`로 확장 권장(`export_presets.cfg` `*.blend,*.blend1` 필터는 기존 계획대로 Phase 6 `SEC-F007` 일괄 정비 유지 가능).
- **Re-audit Method**: `tests/packaged_glyphs.gd:23` 확인 및 `python scripts/build.py --target windows --output <TEMP> --smoke` 실행 시 `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root` 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Observation** (`session-spec` `#92` `SS-P3-005` + `props-map-ui` `#93` + `p1-verifier` `#94`). 게이트 미차단 Observation(Section 8 참조).

---

## 6. Cross-Pass Conflicts

### [XPF-F011] `96×80m` 수레마을 도로망·아치 교량·개울·프롭 시각/레이아웃 완료 주장 vs 건물·우물 관통 및 교량 `+0.59m` 침강·난간/프롭 물리 누락 충돌

- **Pass**: Cross-Pass
- **Pattern**: `IMP-002` / `DBG-001` / `GEO-001`
- **Area**: 야외 `96×80m` 수레마을 도로망·동쪽 개울 아치 교량 2개·식생/프롭 배치 및 3D 물리 정합 (`game/scripts/world/village_layout.gd:10, 40, 44, 64, 143-159`, `game/scripts/world/village.gd:83-85, 175-185, 237, 255-311`, `game/scripts/world/height.gd:71-95`, `game/scripts/world/terrain.gd:269-270`, `art/blender/village_assets_v060.py:137-169`)
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `IMP-F038` (`Major`), `DBG-F066` (`Major`), `DBG-F069` (`Minor`), `IMP-F041` (`Minor`)
- **Summary**: Pass 1 관점의 구현·시각 캡처 기록(`tasks/volume_up_060.md` Section 7, `world_test.gd` 210,219 checks, `village_interiors.gd` 306 checks)은 `96×80m` 수레마을 도로·교량 2개·개울·건물 배치를 완료로 보고하나, Pass 1/Pass 2 독립 3D 캡슐 스윕과 레이캐스트에서 도로 `R1`/`R2`/`R3`의 건물 3채·우물·게시판·마차 정면 관통(실결함 40지점), 아치 교량 2개의 `+0.589m` 바닥 침강·난간 관통(`ray_y=0.000m`), 개울 위 침엽수 2그루 및 침엽수·울타리·가로등 충돌체 누락이 확인되어 게이트 통과(`PASS`)와 직접 충돌한다.
- **Conflict**:
  - **Implementation / Smoke Pass**: `VillageLayout` 단일 원천, `VillageBrook` 시각(`#6db3b8`)↔`surface_at()`(`0.00000m` 오차), 8개 출입구 캡슐 클리어, 공식 42/42 QA 및 전경 캡처가 통과했다.
  - **Layout / 3D Physics Debug Pass**: 그러나 (1) `bridge_main`/`bridge_north` GLB 상판(`+0.589m`)과 난간(`+1.929m`)에 물리 바닥/램프·난간 충돌체와 `height.gd` 고도 공식이 전무해 영웅이 다리 판자 속으로 `0.59m` 잠긴 채 걷고 난간을 통과하며(`DBG-F066`), (2) `VillageLayout.roads()`의 `R1`/`R2`/`R3`가 창고·가정집 4·2층 여관·우물·게시판·마차 충돌체를 40지점에서 정면 관통해 3D 지면과 `map_town.png` 양쪽에 유령 도로/길막힘을 만들고(`IMP-F038`), (3) 침엽수 2그루가 개울 물속에 서 있고 보행 구역 침엽수 41·울타리 4열·가로등 8개가 관통된다(`DBG-F069`).
- **Evidence**: `bridge_main`/`bridge_north` `center_deck_y=[0.398..0.589]`, `rail_max_y=1.929m` vs `phys_ground_y=0.000m`, `world.ground_at()=0.000m`, `rail_collider=false` (`#91` `WT-P3-001`, `#94`); `VillageLayout.roads()` `0.5m` 캡슐 스윕 실결함 `40지점`(`R1` 24 / `R2` 9 / `R3` 7, `well_on_r3=true`, `#91` `WT-P3-002`, `#94`); 침엽수 `(25.50,-31.66)`·`(26.90,-33.24)` `surf=shallow` 및 41/4/8 콜라이더 누락(`#91` `WT-P3-003`).
- **Expected**: `96×80m` 수레마을의 시각 지형·도로·교량·프롭과 3D 물리 보행면·충돌체·마을 지도가 1:1로 일치해야 하며, 영웅이 교량 상판을 밟고 난간에 막히며 도로를 따라 건물·우물 충돌 없이 보행할 수 있어야 한다.
- **Actual**: 기존 테스트(`world_test.gd`, `village_interiors.gd`)가 마을 도로 중심선 스윕과 마을 교량 상판/난간 레이캐스트를 검증하지 않아 명백한 3D 매몰·관통·건물 관통 도로가 QA 통과 뒤에 은폐되어 있다.
- **Impact**: Phase 3 완료로 통과시킬 경우 모든 플레이어가 수레마을 탐험 첫 1분 내에 건물 밑 도로·우물 길막힘·교량 하체 매몰과 난간/울타리 관통을 직접 겪는다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 3D 물리·레이아웃 결함(`DBG-F066`, `IMP-F038`)이 기존 QA 통과 주장보다 우선한다. **`DBG-F066`, `IMP-F038` 시정 및 회귀 단언 추가 전까지 게이트 `HOLD`**를 유지한다.
- **Gate Impact**: **`HOLD`** (Phase 3 통과 및 Phase 4 진입 차단).
- **Required Fix Before PASS**: `DBG-F066`(아치 교량 2개 `height.gd` 보행 고도 + 물리 상판/램프·난간 충돌체), `IMP-F038`(`R1`/`R2`/`R3` 도로 경로 우회 및 우물 이격, 로터리 외 차단 0건), 연계 권장 `DBG-F069`(개울 위 침엽수 제거 + 침엽수/울타리/가로등 `g.solid`)·`IMP-F041`(개울 남단 마감·지도 아이콘) 시정.
- **Suggested Fix**: Section 3.2의 `IMP-F038`, `IMP-F041` 및 Section 4.2의 `DBG-F066`, `DBG-F069` 수정안을 일괄 적용하고 마을 도로 스윕·교량 레이캐스트 회귀 단언을 `world_test.gd` 또는 `village_interiors.gd`에 추가한다.
- **Re-audit Method**: 교량 2곳 중앙/중간/양단 레이캐스트 & `world.ground_at()` 오차 `< 0.03m`·난간 차단, 도로 전 구간 `0.5m` 캡슐 스윕 로터리 외 `0건`, `conifers_in_brook == 0`, 재캡처 `v060_phase3_village_overview.png`·`map_town.png` 육안 검증.
- **Owner**: Coder
- **Notes**: `p1-verifier` (`#94`) 종합 확정. 활성 `HOLD`.

---

### [XPF-F012] 독립 실내 전환·여관/창고 격리·`village_interiors.gd` 306 checks 통과 주장 vs `0.12s` 페이드 입력 경합/영구 흑화면·창고 원격 입출고·헤드리스 검증 공백 충돌

- **Pass**: Cross-Pass
- **Pattern**: `DBG-001` / `SEC-004` / `TEST-001`
- **Area**: 실내 전환 상태머신·실내 서비스 접근 제어·여관 거래 원자성·헤드리스 회귀 테스트 신뢰성 (`game/scripts/main.gd:67-76, 407-409, 525-600`, `game/scripts/session.gd:446, 462-463, 570-581, 714-739`, `tests/village_interiors.gd:159, 182-190`)
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `DBG-F067` (`Major`), `SEC-F011` (`Minor`), `DBG-F070` (`Minor`), `DBG-F072` (`Minor`)
- **Summary**: Pass 1 관점에서 독립 실내 8곳 페이드 전환·여관 서비스·실내 격리가 구현되어 신규 `tests/village_interiors.gd`(306 checks) 포함 42/42 QA를 통과했으나, Pass 2/Pass 3 교차 검증에서 GPU 실행 전용 `0.12s` 페이드 전환의 입력 경합/트윈 동결/영구 흑화면(`DBG-F067`), 창고 `store`/`withdraw` 원격 격리 누락(`SEC-F011`), `_buy_inn_buff()` 이중 발화·비엄격 타입 변환(`DBG-F070`), 그리고 헤드리스 `dur=0.0` 단축 및 포커스 체인 6/6 조합 무음 스킵(`DBG-F072`)이라는 이중 검증 공백이 드러나 게이트 통과와 충돌한다.
- **Conflict**:
  - **Implementation / Headless QA Pass**: `tests/village_interiors.gd` 306 checks가 8곳 실내 입퇴장·카메라·여관 숙박/버프·3해상도 UI를 오류 0건으로 통과했고, `shop`/`elder`/`inn` 원격 차단이 정상 작동한다.
  - **Debug / Security / Test Quality Pass**: 그러나 (1) `main.gd:526`이 헤드리스에서 `dur=0.0`으로 강제 단축해 GPU `0.12s` 페이드 분기를 0%만 실행함으로써 `Quick*` 클릭 트윈 동결·모달 암전·명령 무음 폐기·플레이어 액션 누출·조기 반환 영구 흑화면(`DBG-F067`)을 완전히 놓쳤고, (2) `session.gd:446, 570-581`에 `service_at("chest")` 가드가 빠져 `inn` 등 타 실내·야외에서 창고 원격 입출고가 성공하며(`SEC-F011`), (3) `_buy_inn_buff()`가 비일관 1차 `changed` 스냅샷과 `StringName` 암묵 변환을 허용하고(`DBG-F070`), (4) `tests/village_interiors.gd:159, 182-190`이 직전 `InnBuff_breeze` 구매 상태 때문에 키보드 포커스 체인 검증을 6/6 조합 전부 무음 스킵했다(`DBG-F072`).
- **Evidence**: `dur=0.12` 프로브 `a=0.417` 동결·`main.gd:408` 명령 무음 폐기·`is_physics_processing()==true`·조기 반환 `a=1.0` 잔류(`#92` `SS-P3-001`, `#94`); `OBS_REMOTE_STORE_IN_INN=true` / `OBS_REMOTE_WITHDRAW_IN_INN=true`(`#92` `SS-P3-002`); `OBS_BUY_BUFF_EMIT_LOG` 2회 발화 및 `OBS_STRINGNAME_BUFF_ACCEPTED=true`(`#92` `SS-P3-003`); `tests/village_interiors.gd:159, 185` `breeze_btn_disabled=true` 6/6 스킵(`#94`).
- **Expected**: 실제 GPU 페이드 전환 전 구간에서 UI/플레이어 입력 차단과 실패 복원이 보장되고, 모든 독립 실내 서비스(`shop`/`elder`/`inn`/`chest`)가 대칭적으로 `service_at(...)` 경계를 강제하며, 자동 회귀 테스트가 `dur > 0.0` 전환과 6/6 포커스 체인을 실제로 실행·검증해야 한다.
- **Actual**: 헤드리스 단축(`dur=0.0`)과 비활성 버튼 가드가 GPU 상태머신 데드락·포커스 검증 공백을 가리고 있으며, 창고 서비스만 원격 격리가 빠져 있다.
- **Impact**: 실제 GPU 플레이어의 건물 출입 중 UI 먹통·암전·흑화면 데드락 위험과 독립 실내 보안 경계의 비대칭 공백이 잔존한다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 Debug 상태머신 결함(`DBG-F067`) 및 Security 경계(`SEC-F011`)가 헤드리스 QA 통과보다 우선한다. **`DBG-F067` 시정 및 `dur = 0.12` 회귀 검증 완료 전까지 게이트 `HOLD`**를 유지하며 `SEC-F011`, `DBG-F070`, `DBG-F072` 일괄 정비를 권고한다.
- **Gate Impact**: **`HOLD`** (Phase 3 통과 및 Phase 4 진입 차단).
- **Required Fix Before PASS**: `DBG-F067`(`MOUSE_FILTER_STOP` + `player` 입력/물리 동결 + `TWEEN_PAUSE_PROCESS` + 공통 정리 헬퍼 `_finish_interior_transition()` + `dur = 0.12` 회귀 테스트), `SEC-F011`(`store`/`withdraw` `service_at("chest")` 격리), `DBG-F070`(단일 `changed.emit()` + `is String` 엄격 검증), `DBG-F072`(여관 모달 포커스 체인 6/6 조합 실제 실행화).
- **Suggested Fix**: Section 4.2의 `DBG-F067`, `DBG-F070`, `DBG-F072` 및 Section 5.3의 `SEC-F011` 수정안을 일괄 적용한다.
- **Re-audit Method**: `dur = 0.12` 페이드 상태머신 프로브(`Quickpause` 차단·`player` 동결·`paused=true` 비동결·조기 실패 `alpha == 0.0`), `inn`/야외 `store`/`withdraw` 거부(`UNAVAILABLE`), `stamina` 구매 `changed` 1회 발화·`&"focus"` 거부, 및 확장된 `tests/village_interiors.gd` 포커스 체인 6/6 실제 실행 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `p1-verifier` (`#94`) 종합 확정. 활성 `HOLD`.

---

## 7. Required Fixes Before PASS

### 7.1 P0 차단 항목 (Phase 3 `PASS` 및 Phase 4 진입 전 필수 시정 — `Major` 3건 + `XPF` 2건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P0-1** | **`DBG-F066`** *(연계: **`XPF-F011`**)* | Debug (`DBG-001`/`GEO-001`) | `game/scripts/world/village.gd:83-85`, `game/scripts/world/height.gd:71-95`, `game/scripts/world.gd:39-42`, `art/blender/village_assets_v060.py:137-169` | 동쪽 개울 아치 교량 2개(`bridge_main`, `bridge_north`)의 시각 상판(`+0.17~0.59m`)과 일치하는 `height.gd` 보행 고도 공식(실내 `0.0` 유지) + `village.gd` 물리 상판/램프(`ConvexPolygonShape3D` 등) 및 좌/우 목조 난간 `g.solid` 추가 |
| **P0-2** | **`IMP-F038`** *(연계: **`XPF-F011`**)* | Implementation (`IMP-002`/`DBG-001`) | `game/scripts/world/village_layout.gd:10, 40, 44, 64, 143-159`, `game/scripts/world/terrain.gd:269-270`, `game/scripts/world/village.gd:237, 255-274` | `VillageLayout.roads()`의 `R1`/`R2`/`R3` 경유점을 창고(`chest`)·가정집(`house_4`)·2층 여관(`inn`)·게시판·마차·우물(`WELL_POS`)을 우회하도록 재설계(로터리 외 `0.5m` 캡슐 스윕 차단 **0건**) |
| **P0-3** | **`DBG-F067`** *(연계: **`XPF-F012`**)* | Debug (`DBG-001`/`SEC-004`/`TEST-001`) | `game/scripts/main.gd:67-76, 407-409, 525-600`, `game/scripts/hud.gd:227-230, 908-919`, `tests/village_interiors.gd` | 전환 중 `_fade_rect.mouse_filter = MOUSE_FILTER_STOP`, `player` 물리/입력 동결, `Tween.TWEEN_PAUSE_PROCESS`, 모든 분기 공통 정리 헬퍼(`alpha=0.0`, 입력 복원, `transitioning=false`), 및 `tests/village_interiors.gd` `dur=0.12` 상태머신 회귀 추가 |

- **연계 활성 Cross-Pass Conflicts (2건)**: **`XPF-F011`** (`IMP-F038` + `DBG-F066` [+ `DBG-F069`/`IMP-F041`] 시정으로 해소), **`XPF-F012`** (`DBG-F067` + `SEC-F011`/`DBG-F070`/`DBG-F072` 시정으로 해소).

### 7.2 P1 권장 항목 (Phase 3 Re-audit #1 동시 일괄 정비 권장 — `Minor` 10건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`SEC-F011`** *(연계: `XPF-F012`)* | Security (`SEC-004`) | `game/scripts/session.gd:446, 570-581` | `store`/`withdraw`에 `service_query.is_valid() and not service_at("chest")` `UNAVAILABLE` 경계 추가 |
| **P1-2** | **`DBG-F068`** | Debug (`DBG-001`/`UI-001`) | `game/scripts/hud.gd:545, 568-582`, `game/scripts/area_map.gd:790, 823, 916, 979, 1350, 1371` | 야외 마을·실내 8곳(`region < 0`) 지도에서 필드 `map_filters` 비적용(항상 전 마커·라벨 표시) |
| **P1-3** | **`DBG-F069`** *(연계: `XPF-F011`)* | Debug (`DBG-001`) | `game/scripts/world/village.gd:154-155, 175-185, 278-311` | 침엽수 배치 시 개울(`BROOK_HALF_W + 1.8m`) 배제 + 보행 구역 침엽수 41·울타리 4열·가로등 8개 `g.solid` 추가 |
| **P1-4** | **`DBG-F070`** *(연계: `XPF-F012`)* | Debug (`DBG-001`/`SEC-002`) | `game/scripts/session.gd:462-463, 714-739` | `args.buff is String` 엄격 검증 및 `_commit(next)` 전 `_inn_buff` 선설정·실패 롤백으로 단일 원자적 `changed.emit()` 보장 |
| **P1-5** | **`DBG-F071`** | Debug (`DBG-001`/`IMP-002`) | `game/scripts/world/fields.gd:795, 811, 871-883, 946, 1007` | `fields.gd:1007` `not shapes[variation].solids.is_empty()` 통일(슬롯 7 소형 바위는 `1.10` 조정) + `795, 811`행 `area in [0, 3]` 바이옴 분기 |
| **P1-6** | **`DBG-F072`** *(연계: `XPF-F012`)* | Debug (`TEST-001`) | `tests/village_interiors.gd:159, 182-190` | 여관 모달 키보드 포커스 체인 단언이 `InnBuff_breeze` 비활성화로 6/6 스킵되지 않도록 활성 대상 동적 탐색 또는 실행 순서 조정 |
| **P1-7** | **`IMP-F039`** | Implementation (`UI-002`/`IMP-001`) | `game/scripts/hud_shell.gd:87-90`, `art/review/v060_phase3_inn_ui.png` | 여관 모달(`active=="inn"`) 초상화(`elder.png` 제거 → 여관주인 초상화 또는 `inn.svg` 배지) 및 여관 전용 툴팁 분리 |
| **P1-8** | **`IMP-F040`** | Implementation (`UI-003`/`IMP-001`) | `game/scripts/area_map.gd:1126, 1270, 1285, 1410-1412` | 야외 마을 축척 후보 `[2.0, 5.0, 10.0, 20.0]` 확장(`>= 42px`) 및 `not is_interior` 조건으로 실내 범례 `탐방로` 제거 |
| **P1-9** | **`IMP-F041`** *(연계: `XPF-F011`)* | Implementation (`VIS-001`/`UI-003`) | `game/scripts/area_map.gd:1230`, 실내 카메라·`VillageBrook` 남단 | 마을 지도 4대 핵심 시설(`door_shop`/`inn`/`elder`/`chest`) 전용 아이콘 매핑, 실내 진입 상단 헤드룸 보정, 개울 남단 자연 마감 |
| **P1-10** | **`IMP-F042`** | Implementation (`IMP-004`/`DOC-BACKFILL-001`) | `spec.md:7`, `designs.md:10` | `spec.md:7`·`designs.md:10`에 Phase 3 확정 계약·수치·실내 전환/여관 UX·Save v4 경계 백필 |

---

## 8. Accepted Risks / Observations

### 8.1 Phase 3 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Phase 3 비차단 `Observations` (`Info` 2건 — 게이트 미차단 참고 항목)

아래 2건은 현 Phase 3 런타임 및 배포 패키지 무결성에 결함이 없음(`Verified`)을 실측으로 확인했으나, 향후 유지보수·회귀 예방 차원에서 정비를 권장하는 **`Info` Observation**입니다.

| Finding ID | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 정비 |
| --- | :---: | :---: | --- | --- |
| **`IMP-F043`** | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `Idle` `LOOP_LINEAR` 정상 재생 확인(`village.gd:58-60` 런타임 패치). 향후 직접 인스턴스화 경로 회귀 예방을 위해 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 설정 권장 |
| **`SEC-F012`** | Pass 3 | `Info` / `Verified` *(Observation)* | `tests/packaged_glyphs.gd:23`, `scripts/build.py:165`, `game/export_presets.cfg:8, 24` | `scripts/build.py:165` 동적 **56종 SVG** 스모크(`PACKED_GLYPHS windows 56 loaded, 0 failures`) 및 `game/` `.blend` 0건 정상. 소스 누락 예방 차원에서 `tests/packaged_glyphs.gd:23` `checked_refs`에 `"inn"`, `"door"` 추가 권장(`export_presets.cfg` `*.blend` 필터는 기존 `SEC-F007` Phase 6 유보 유지) |

### 8.3 장기 유보 항목 현황 (`Deferred to Later Phase` — 5건 + `DBG-F064` Phase 6 부분 유지)

아래 항목은 위험 수용(`Accepted Risk`)이 아니라 후속 Phase(Phase 4 / Phase 6)의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** 항목입니다(`audit_report_8.md` 대비 `IMP-F031`은 `Resolved` 전환·후속 `DBG-F071` 분리, `DBG-F064` Phase 3 선행 보강은 `Resolved` 전환).

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F037`** | 7~8차 | `Info` | **Phase 4** | `tasks/volume_up_060.md:142, 162, 189` | 2/3 조기 해소 완료(`minimap.gd` `_world_id`, `fog_of_war.gd` `max_alpha` 클램프). 잔여 1건 `world.gd:413-428` `set_active_waypoints()` 24m FoW 개방은 Phase 4 Save Schema v5 연결 시 통합 검증 |
| **`IMP-F032`** | 5~8차 | `Info` | **Phase 4** | `tasks/volume_up_060.md:142`, `spec.md:8`, `designs.md:8`, `DESIGN_DECISIONS.md:14` | Phase 1~3 웨이포인트 원정 단위 비영속 운영 유지; Phase 4 Save Schema v5 영구 저장(`waypoints`, `fog_of_war`, `inn_buff`) 연결 시 통합 검증 |
| **`DBG-F064`** *(Phase 6 부분)* | 7~8차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189, 212-214, 248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드는 **`Resolved`** 완료; Phase 6 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78, 143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — Phase 6 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77, 143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(v0.6.0 최종 릴리스 전 필수 재측정) |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8, 24` | 현시점 `game/` `.blend` 0건 및 56종 SVG `0 failures` 유지; Phase 6 `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`, `IMP-F027` Notes)은 `docs/audit/audit_report_4.md`~`8.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Needs Spec Clarification

### 활성 `Needs Spec Clarification` 항목: **0건**

- Phase 3의 모든 요구사항·수치·경계(야외 `96×80m` 수레마을, 독립 실내 8곳, `0.12s` 페이드 전환·카메라 `15.0↔11.2`, 여관 숙박 5코인·버프 3종 `stamina`/`focus`/`breeze` 가격·효과·생명주기, Save Schema v4 무변경 보존 및 Phase 4 v5 영속화 전환, `DBG-F064` `chart_id` 분리, 21종 GLB·56종 SVG)는 이미 `tasks/volume_up_060.md` Section 7, `IMPLEMENTATION_SUMMARY.md:23-29`, `DESIGN_DECISIONS.md:32-39`에 확정되어 있으므로 기획 질의가 필요한 불명확 항목은 **0건**입니다.
- `spec.md:7`과 `designs.md:10`의 미동기화(**`IMP-F042`**)는 기획 미정이 아니라 이미 확정된 Phase 3 계약의 최상위 기준 문서 백필 누락이므로 `Needs Spec Clarification`이 아닌 `Needs Fix`로 분류했습니다.

---

## 10. Re-audit Checklist

Phase 3 **Re-audit #1**에서 **`PASS`**로 전환하고 Phase 4에 진입하기 위해 아래 정량 게이트를 순서대로 검증합니다.

### 10.1 P0 차단 `Major` 3건 + `XPF` 2건 정량 재감사 게이트 (필수)

- [ ] **`DBG-F066` 해소 확인 (`XPF-F011`)**: `bridge_main` `(29.32, 3.50)` 및 `bridge_north` `(25.90, -14.00)` 중앙(`x=0`)·중간(`±1.6m`)·양단(`±3.2m`) 하향 레이캐스트와 `world.ground_at()`이 `village_bridge.glb` 시각 상판 상단과 `< 0.03m` 이내 일치하고, 양측 목조 난간 측면 레이캐스트가 물리 차단되며, 실내 8곳에서는 `ground_at() == 0.0` 유지됨을 확인(`world_test.gd` 또는 `village_interiors.gd` 회귀 단언 포함).
- [ ] **`IMP-F038` 해소 확인 (`XPF-F011`)**: `VillageLayout.roads()` 전 구간 `0.5m` 3D 플레이어 캡슐(`r=0.34, h=1.52`) 스윕에서 중앙 분수대 로터리 외 차단 지점 **`0건`**(`well_on_r3 == false`, 창고·가정집 4·2층 여관·게시판·마차·우물 관통 0건) 및 `art/review/map_town.png`·`v060_phase3_village_overview.png` 재캡처 육안 확인.
- [ ] **`DBG-F067` 해소 확인 (`XPF-F012`)**: `main.gd` 페이드 테스트 오버라이드(`dur = 0.12`)를 이용한 헤드리스 회귀 테스트(`tests/village_interiors.gd`) 및 독립 프로브에서 (1) 전환 중 `_fade_rect.mouse_filter == MOUSE_FILTER_STOP`으로 `Quickpause` 등 HUD 클릭 차단, (2) `player` 물리·비처리 입력 동결 및 목적지 텔레포트 전 `interrupt_action()` 확인, (3) `tw_in`/`tw_out` `TWEEN_PAUSE_PROCESS`로 일시정지 시 비동결, (4) `build_interior()` 실패·조기 반환 시 `_fade_rect.color.a == 0.0`·입력 복원·`transitioning == false` 확인.

### 10.2 P1 권장 `Minor` 10건 정량 재감사 게이트 (일괄 정비 권장)

- [ ] **`SEC-F011` (`XPF-F012`)**: `inn` 실내 및 야외 마을에서 `session.act("store", ...)`/`session.act("withdraw", ...)` 거부(`UNAVAILABLE`), `chest` 실내 `anchors.chest`에서 정상 허용, `tests/village_interiors.gd`·`tests/ui_workshop_review.gd`·`game/tests/session_test.gd` 통과 확인.
- [ ] **`DBG-F068`**: `hud.map_filters["services"]=false; hud.map_filters["landmarks"]=false` 상태에서 야외 마을(`shown_pts==10`, `shown_lbls==6`) 및 `interior:inn`(`shown_pts==2`) 마커·라벨 100% 표시 및 필드 재진입 시 필터 유지 확인.
- [ ] **`DBG-F069` (`XPF-F011`)**: 야외 마을 `conifers_in_brook == 0` 및 보행 구역 침엽수 41·울타리 4열·가로등 8개 캡슐 충돌 검출, 도로·문 앞 무간섭 확인.
- [ ] **`DBG-F070` (`XPF-F012`)**: `stamina` 구매 시 `session.changed` 발화 횟수 `== 1` 및 단일 발화 시점 `coins`/`_inn_buff`/`max_hp` 일치, `SAVE_FAILED` 시 `_inn_buff` 롤백, `StringName(&"focus")` 거부 확인.
- [ ] **`DBG-F071`**: `fields.gd:1007`과 `_prototypes()` `solids` 유무 100% 일치(R2 슬롯 5 고사목 충돌체 복구), 비산림 `setpiece_props`의 `stump`/`moss` 0건, `world_test.gd`·`world_traversal_test.gd` 통과 확인.
- [ ] **`DBG-F072` (`XPF-F012`)**: `tests/village_interiors.gd` 여관 모달 키보드 포커스 체인 6/6 조합 실제 실행(`check` 수 증가 + 포커스 차단 주입 시 6/6 실패 탐지) 확인.
- [ ] **`IMP-F039`**: `hud.open_panel("inn")` 좌하단 초상화가 `elder.png`가 아니며 툴팁에 촌장 의뢰 문구 미포함, `v060_phase3_inn_ui.png` 재캡처 육안 확인.
- [ ] **`IMP-F040`**: `800×600·100%` 및 `440×430` 마을 축척 막대 `px >= 42.0`, `err_pct < 1%` 및 8곳 실내 지도 `_legend_layout().lines`에 `"탐방로"` 미포함 확인.
- [ ] **`IMP-F041` (`XPF-F011`)**: `map_town.png` 4대 핵심 시설(`door_shop`/`inn`/`elder`/`chest`) 전용 아이콘 구분, `v060_phase3_interiors.png` 상단 헤드룸 확보, `v060_phase3_village_overview.png` 개울 남단 자연 마감 재캡처 육안 확인.
- [ ] **`IMP-F042`**: `spec.md:7`과 `designs.md:10`의 Phase 3 확정 계약·수치·UX·보안 경계 백필 일치 확인.
- [ ] *(선택 Observation)* **`SEC-F012`**: `tests/packaged_glyphs.gd:23` `checked_refs`에 `"inn"`, `"door"` 추가 확인.

### 10.3 공식 빌드 · QA · 패키지 스모크 · Save v4 · XPF 최종 게이트

- [ ] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`**, 공식 QA **42/42+ PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`, Windows 패키지 기동·마법사 생성·이어하기 PASS (`<TEMP>` 삭제).
- [ ] `git diff HEAD -- game/scripts/slot_store.gd` **0줄** (Save Schema v4 무변경 유지) 및 유휴 단독 `FOG_BENCH` `inc_p95 < 0.5ms`, `full_p95 < 2.0ms` 무회귀 확인.
- [ ] Forward+ Vulkan 시각 캡처 재검수: `art/review/v060_phase3_village_overview.png`, `art/review/v060_phase3_interiors.png`, `art/review/v060_phase3_inn_ui.png`, `art/review/map_town.png`.
- [ ] `XPF-F011`, `XPF-F012` **2/2 `Resolved`** 전환 및 활성 Cross-Pass Conflicts **0건**.

---

## 11. Final Decision

### Final Decision: **`HOLD`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`** — 차단 `Major` 3건(`IMP-F038`, `DBG-F066`, `DBG-F067`)과 권장 `Minor` 10건 모두 국소 파일·함수 단위로 원인과 수정 방법이 명확히 격리되어 있으며, 아키텍처 재작성(`Rewrite Module`)이나 기획 변경(`Revise Spec`) 없이 직접 시정 가능합니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 충족/미충족 근거)

1. **충족 항목 (기반 품질 · 선행 보강 · 패키징 · Save v4)**:
   - **`Critical` Finding 0건**, **`Needs Spec Clarification` 0건**, **오탐(False Positive) 0건**.
   - 직전 `audit_report_8.md` 선행 보강 권고 **3/3(`DBG-F065`, `DBG-F064` Phase 3 부분, `IMP-F031`) `Resolved`** 종결(잔여 `DBG-F071` 분리).
   - 공식 `python scripts/build.py --target windows --output <TEMP> --test --smoke` **42/42 QA PASS** (`893.284s`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건), Windows 패키지 스모크 **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**, 유휴 `FOG_BENCH` (`inc_med=0.031ms`, `full_med=0.865ms`), 신규 21종 GLB·실배치 NPC 12/12 `Idle` `LOOP_LINEAR`, 독립 실내 8/8 조명·컷어웨이·누수 0건, Save Schema v4 무변경(`slot_store.gd` 0줄 diff) 모두 확인.
2. **미충족 차단 항목 (`HOLD` 사유)**:
   - **`Major` Finding 3건 미해결**: `DBG-F066`(동쪽 개울 아치 교량 2개 `+0.589m` 상판·`+1.929m` 난간 물리/고도 전면 누락), `IMP-F038`(수레마을 도로 `R1`/`R2`/`R3`의 창고·가정집 4·2층 여관·우물·게시판·마차 40지점 정면 관통), `DBG-F067`(GPU `0.12s` 실내 페이드 전환 상태머신 입력 경합·트윈 동결·조기 반환 영구 흑화면·헤드리스 CI 0% 커버리지).
   - **활성 Cross-Pass Conflicts 2건 미해소**: **`XPF-F011`**(수레마을 시각/레이아웃 완료 주장 vs 3D 교량 매몰·도로 관통·프롭 충돌 누락), **`XPF-F012`**(실내 전환·격리·306 checks 통과 주장 vs `0.12s` 페이드 데드락·창고 원격 입출고·`dur=0.0` 및 포커스 체인 6/6 스킵 검증 공백).

#### Remaining Risks & Phase 4 Entry Gate

- **차단 리스크 (Phase 3 Re-audit #1 전 필수 해소)**: `DBG-F066`, `IMP-F038`, `DBG-F067` 및 연계 `XPF-F011`, `XPF-F012`.
- **권장 동시 해소 리스크**: `Minor` 10건(`SEC-F011`, `DBG-F068`~`072`, `IMP-F039`~`042`) — 특히 `SEC-F011`(창고 격리)·`DBG-F070`(여관 거래 원자성)·`DBG-F072`(여관 포커스 체인 회귀 실효화)는 Phase 4 Save Schema v5·버프 프레임워크 확장 전 정비가 강하게 권장됩니다.
- **Phase 4 진입 게이트**: Section 10.1의 P0 차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`)과 `XPF-F011`·`XPF-F012`를 시정(Section 10.2 P1 `Minor` 10건 일괄 정비 권장)하고, 공식 `scripts/build.py --target windows --test --smoke` **42/42+ PASS**·시각 캡처 재검수를 거쳐 **Phase 3 Re-audit #1 `PASS`**를 획득한 뒤 **Phase 4(아이템·소모품·스킬 21종·상태이상·Save Schema v5 단일 승격)**에 착수합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 3의 선행 보강 3건(`DBG-F065`, `DBG-F064` Phase 3 부분, `IMP-F031`)이 모두 종결되었고, 독립 실내 8곳의 구조·컷어웨이·조명·카메라·누수 0건, 여관 숙박/버프 전투 수치·롤백·생명주기, 신규 21종 GLB·56종 SVG, Save Schema v4 무변경(`slot_store.gd` 0줄 diff), 공식 42/42 QA 및 Windows 56-SVG 패키지 스모크까지 탄탄하게 구축되었습니다.

다만 독립 3D 캡슐/레이캐스트 스윕과 GPU `0.12s` 페이드 상태머신 프로브에서 **차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`)**과 **활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`)**이 확인되어 본 회차는 **`HOLD`**(`Repeated Failure Diagnosis: Continue`)로 판정했습니다. 아래 프롬프트를 사용해 `docs/audit/audit_report_9.md`의 각 Finding을 프로젝트 기준 문서 및 실제 코드와 대조한 뒤 시정하고, 회귀 테스트·공식 42종+ QA·시각 캡처 재검수 결과를 기록해 Phase 3 Re-audit #1을 진행해 주세요.

```text
docs/audit/audit_report_9.md의 v0.6.0 Phase 3 정밀 감사 결과(최종 판정: HOLD, Repeated Failure Diagnosis: Continue; 선행 보강 DBG-F065·DBG-F064 Phase 3·IMP-F031 전원 Resolved, 공식 QA 42/42 및 Windows 56-SVG 스모크 PASS, Save Schema v4 slot_store.gd 0줄 diff 보존)를 읽으세요.
각 Finding을 관련 프로젝트 문서(tasks/volume_up_060.md Section 7, spec.md, designs.md, IMPLEMENTATION_SUMMARY.md) 및 실제 코드와 대조한 뒤, Phase 4 진입 전 아래 P0 차단 Major 3건(XPF-F011, XPF-F012 연계)과 P1 권장 Minor 10건을 순서대로 시정해 주세요.

[P0 필수 시정 — Major 3건 + Cross-Pass Conflicts 2건 (Phase 3 PASS 차단)]
1. DBG-F066 (XPF-F011 연계 — game/scripts/world/village.gd:83-85, game/scripts/world/height.gd:71-95, game/scripts/world.gd:39-42, art/blender/village_assets_v060.py:137-169):
   - 야외 동쪽 개울 아치 교량 2개(bridge_main, bridge_north)의 시각 상판(+0.17~0.589m)과 일치하는 보행 고도 공식을 height.gd walking_surface()(또는 world.gd 야외 마을 분기, 실내 0.0 유지)에 반영하세요.
   - village.gd village_bridge()에 아치 보행면 물리 콜라이더(ConvexPolygonShape3D 또는 세그먼트 경사로) 및 좌/우 목조 난간 g.solid(Vector3(0, 0.9, ±1.82), Vector3(6.4, 1.8, 0.28))를 추가하고, 중앙/중간/양단 레이캐스트와 world.ground_at() 오차 < 0.03m 및 난간 차단을 회귀 단언으로 추가하세요.
2. IMP-F038 (XPF-F011 연계 — game/scripts/world/village_layout.gd:10, 40, 44, 64, 143-159, game/scripts/world/terrain.gd:269-270, game/scripts/world/village.gd:237, 255-274):
   - VillageLayout.roads()의 R1(창고 chest·가정집 house_4·게시판·마차 관통 24지점), R2(2층 여관 inn 남동 모서리 관통 9지점), R3(WELL_POS 우물 정중앙 일치 7지점) 경유점을 건물·프롭을 우회하도록 재설계하고 WELL_POS와 >= 2.5m 이격하세요.
   - 6개 도로 중심선 0.5m 3D 캡슐 스윕에서 중앙 분수대 로터리 외 차단 지점 0건(well_on_r3 == false)을 회귀 검증으로 고정하세요.
3. DBG-F067 (XPF-F012 연계 — game/scripts/main.gd:67-76, 407-409, 525-600, game/scripts/hud.gd:227-230, 908-919, tests/village_interiors.gd):
   - _enter_interior()/_exit_interior() 진입 시 _fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP으로 전환해 HUD Quick* 클릭을 차단하고(hud.open_panel() transitioning 방어 병행), player.set_physics_process(false)·set_process_unhandled_input(false)로 이동·전투 입력을 동결하세요.
   - tw_in/tw_out에 Tween.TWEEN_PAUSE_PROCESS를 적용하고, await tw_in.finished 이후 player.interrupt_action()을 재확인하며, 모든 성공·실패·조기 반환 분기에서 _fade_rect.color.a = 0.0·MOUSE_FILTER_IGNORE·player 복원·transitioning = false를 보장하는 공통 정리 헬퍼(_finish_interior_transition())를 도입하세요.
   - main.gd에 테스트용 페이드 길이 오버라이드(예: _fade_override)를 추가하고 tests/village_interiors.gd에 dur = 0.12 상태머신 회귀(Quickpause 클릭 차단, player 동결, paused=true 비동결, 조기 실패 alpha == 0.0 복원)를 추가하세요.

[P1 일괄 정비 권장 — Minor 10건]
- SEC-F011 (XPF-F012 연계 — game/scripts/session.gd:446, 570-581): store/withdraw에 service_query.is_valid() and not service_at("chest") UNAVAILABLE 격리 가드를 추가하고 야외·inn 원격 차단 및 chest 실내 허용을 검증하세요.
- DBG-F068 (game/scripts/hud.gd:545, 568-582, game/scripts/area_map.gd:790, 823, 916, 979, 1350, 1371): 야외 마을·실내 8곳(region < 0) 지도 오픈 시 필드 map_filters가 누출되지 않도록 필터를 전체 true로 고정하세요.
- DBG-F069 (XPF-F011 연계 — game/scripts/world/village.gd:154-155, 175-185, 278-311): 침엽수 배치 시 개울(BROOK_HALF_W + 1.8m) 수면을 배제해 물속 침엽수 2그루를 제거하고, 보행 구역 내 침엽수 41·울타리 4열·가로등 8개에 g.solid를 추가하세요.
- DBG-F070 (XPF-F012 연계 — game/scripts/session.gd:462-463, 714-739): inn_buff의 args.get("buff") is String 엄격 검증을 적용하고, _commit(next) 전 _inn_buff 선설정·실패 시 롤백 패턴으로 단일 원자적 changed.emit()을 보장하세요.
- DBG-F071 (game/scripts/world/fields.gd:795, 811, 871-883, 946, 1007): 883행 비충돌 소형 바위는 rocks(..., 1.10, ...)로 맞추고 1007행 조건을 `not shapes[variation].solids.is_empty()`로 통일해 R2 슬롯 5 고사목 431그루 충돌체를 복구하며, 795/811행 _theme_setpieces()도 area in [0, 3] 바이옴 분기를 적용하세요.
- DBG-F072 (XPF-F012 연계 — tests/village_interiors.gd:159, 182-190): 직전 InnBuff_breeze 구매로 disabled == true가 되어 6/6 조합 전부 무음 스킵되는 여관 모달 키보드 포커스 체인 단언을 활성 대상 버튼 검증 또는 순서 재배치로 실제 실행되게 수정하세요.
- IMP-F039 (game/scripts/hud_shell.gd:87-90): 여관 모달(active == "inn") 좌하단의 elder.png 초상화와 촌장 의뢰 툴팁을 여관주인 초상화(또는 inn.svg 배지) 및 여관 전용 툴팁으로 교체하세요.
- IMP-F040 (game/scripts/area_map.gd:1126, 1270, 1285, 1410-1412): 야외 96×80m 마을 축척 후보를 [2.0, 5.0, 10.0, 20.0]으로 확장(>= 42px)하고, not is_interior 조건으로 실내 8곳 범례에서 탐방로 행을 제거하세요.
- IMP-F041 (XPF-F011 연계 — game/scripts/area_map.gd:1230, 실내 카메라·VillageBrook): 마을 지도에서 door_shop/inn/elder/chest를 각 시설 아이콘으로 구분하고, 실내 진입 카메라 상단 헤드룸을 보정하며, VillageBrook 남단 직선 절단을 시야 외곽 연장 또는 자연 마감하세요.
- IMP-F042 (spec.md:7, designs.md:10): tasks/volume_up_060.md Section 7 및 IMPLEMENTATION_SUMMARY.md와 일치하도록 Phase 3 확정 계약·수치·실내 전환/여관 UX·Save v4 경계를 백필하세요.
- (선택 Observation SEC-F012) tests/packaged_glyphs.gd:23 checked_refs에 "inn", "door"를 추가하세요.

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. 시정 후 아래 명령으로 전체 회귀 및 패키지 스모크를 검증하고, Forward+ Vulkan 시각 캡처(v060_phase3_village_overview.png, v060_phase3_interiors.png, v060_phase3_inn_ui.png, map_town.png)를 재촬영·검수한 뒤 결과를 기록해 주세요:
- python scripts/build.py --target windows --output <TEMP> --test --smoke (실행 후 <TEMP> 삭제, dist/ 보존, 42/42+ QA PASS 및 PACKED_GLYPHS windows 56 loaded, 0 failures 확인)
- godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd (유휴 FOG_BENCH inc_p95 < 0.5ms, full_p95 < 2.0ms 무회귀 확인)
- git diff HEAD -- game/scripts/slot_store.gd (0줄 유지 확인)
```
