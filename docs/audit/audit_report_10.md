# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 3 Re-audit #1 최종 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 3 Re-audit #1** (10차 보고서, 직전 `docs/audit/audit_report_9.md` `HOLD` 시정본 전수 재감사 및 Phase 4 진입 게이트 판정) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (수정 추적 **56개** · 미추적 **401개** = 총 **457건**, 본 보고서 작성 직전 기준 — 9차 454건 대비 `game/tests/appraisal_test.gd`·`game/tests/session_test.gd` 수정 +2개 및 `docs/audit/audit_report_9.md` 추가 +1개; `game/scripts/slot_store.gd` **`git diff HEAD` 0줄** Save Schema v4 무변경 보존) |
| **기준 문서** | `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `tasks/volume_up_060.md` (Section 7 · 감사 #9 시정 기록 `265-294`행), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 42종 QA·독립 정량 프로브·유휴 단독 `FOG_BENCH` 및 Forward+ Vulkan 시각 재캡처 4종 직접 육안 검수) |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 — Critical **0**, Major **0**, 미해결 Minor **0**, `Needs Spec Clarification` **0**, Security 차단 **0**, 활성 Cross-Pass Conflicts **0**; 공식 42/42 QA·Windows 56-SVG 스모크·Section 10 정량 프로브·시각 재캡처 4종 전수 PASS → **Phase 4 진입 승인**) |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`639.374s`**(10분 39.4초), 공식 QA **42/42 PASS** (`QA` 41종 + `tests/benchmark_cancel.gd`, `0 failures`), `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지(`GarbageHero-v0.5.0-windows-x86_64.zip`) 기동·마법사 생성·이어하기 PASS, **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**, `<TEMP>` 자동 삭제 확인 |
| **기존 15건 + XPF 2건 Re-audit #1** | 9차 `Needs Fix` **13/13 (Major 3/3 + Minor 10/10) 100% `Resolved`** + `SEC-F012` (`Info`) **`Resolved`** + Cross-Pass Conflicts **2/2 (`XPF-F011`, `XPF-F012`) 100% `Resolved`** = **16/16 `Resolved`**; `IMP-F043` (`Info`) **`Verified` *(Observation 유지)*** (활성 충돌 **0건**, 오탐 **0건**) |
| **Re-audit #1 신규 발견** | **비차단 `Info` Observation 1건 (`DBG-F073`, `Status: Verified` [Observation])** — `game/scripts/world/village_layout.gd:149`(`|dz| <= 1.90`) vs `game/scripts/world/village.gd:87`(`half_z = 1.70`) 교량 난간 외곽 램프 모서리(`0.65m×0.20m`) `ground_at()`↔물리 레이 최대 `0.1438m` 차(실 `CharacterBody3D.move_and_slide()` 측면 진입 4/4 끼임 0건·도로/앵커 미경유). 신규 Critical / Major / Minor / Security / Cross-Pass 결함 **0건**. |

### Phase 3 Re-audit #1 상태 전이 요약표 (`audit_report_9.md` 15건 + XPF 2건 + 10차 신규 1건)

| 구분 | 9차 상태 (`audit_report_9`) | 10차 Re-audit #1 상태 | 건수 | 해당 Finding ID |
| --- | --- | --- | ---: | --- |
| **Pass 1 기존 (6건)** | `Needs Fix` (Major 1, Minor 4), `Verified` *(Obs)* (Info 1) | **`Resolved` 5**, **`Verified` *(Obs 유지)* 1** | **6** | `Resolved`: `IMP-F038`, `IMP-F039`, `IMP-F040`, `IMP-F041`, `IMP-F042` / `Verified` *(Obs)*: `IMP-F043` |
| **Pass 2 기존 (7건)** | `Needs Fix` (Major 2, Minor 5) | **`Resolved` 7** | **7** | `Resolved`: `DBG-F066`, `DBG-F067`, `DBG-F068`, `DBG-F069`, `DBG-F070`, `DBG-F071`, `DBG-F072` |
| **Pass 3 기존 (2건)** | `Needs Fix` (Minor 1), `Verified` *(Obs)* (Info 1) | **`Resolved` 2** | **2** | `Resolved`: `SEC-F011`, `SEC-F012` |
| **기존 Individual 합계** | **`Needs Fix` 13 / `Verified` *(Obs)* 2** | **`Resolved` 14 / `Verified` *(Obs)* 1** | **15** | **9차 `Needs Fix` 13/13 + `SEC-F012` = 14건 `Resolved`, `IMP-F043` Obs 유지** |
| **10차 Re-audit #1 신규 (Pass 2)** | — *(신규)* | **`Verified` *(Observation — 비차단)*** | **1** | `DBG-F073` *(`Info`, 교량 난간 외곽 램프 `0.65m×0.20m` 모서리 높이 차 관찰)* |
| **Phase 3 누적 Individual 합계** | 15건 + 신규 1건 | **`Resolved` 14 / `Verified` *(Obs)* 2** | **16** | `IMP-F038`~`043`, `DBG-F066`~`073`, `SEC-F011`~`012` |
| **Cross-Pass Conflicts (별도)** | 활성 `Hold` 2건 | **`Resolved` 2 (활성 0건)** | **2** | `XPF-F011` (`Resolved`), `XPF-F012` (`Resolved`) |

### Phase 3 누적 Pass별 · 심각도별 집계 (기존 15건 + 10차 신규 1건 = 누적 16건)

| Audit Pass | Critical | Major | Minor | Info | 누적 합계 | 활성 잔여 (비차단 관찰 포함) | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **1** *(해소)* | **4** *(전원 해소)* | **1** *(Obs 유지)* | **6** | 활성 `Needs Fix` **0**, `Verified` *(Obs)* **1** (`IMP-F043`) | `IMP-F038` ~ `IMP-F043` |
| Pass 2: Debug Review | 0 | **2** *(전원 해소)* | **5** *(전원 해소)* | **1** *(10차 신규 Obs)* | **8** | 활성 `Needs Fix` **0**, `Verified` *(Obs)* **1** (`DBG-F073`) | `DBG-F066` ~ `DBG-F073` |
| Pass 3: Security & Packaging Review | 0 | 0 | **1** *(해소)* | **1** *(해소)* | **2** | 활성 `Needs Fix` **0**, 보안 차단 **0** | `SEC-F011` ~ `SEC-F012` |
| **Phase 3 누적 Individual Findings 합계** | **0** | **3** *(활성 **0**)* | **10** *(활성 **0**)* | **3** *(1 해소 · 2 Obs)* | **16** | **차단 0 / 미해결 `Needs Fix` 0 / 비차단 `Obs` 2 (`IMP-F043`, `DBG-F073`)** | **기존 15 + 신규 1 = 16 (전수 일치)** |
| Cross-Pass Conflicts *(별도 집계)* | — | **2** *(전원 해소)* | — | — | **2** | **활성 충돌 0건** (`XPF-F011`, `XPF-F012` 전원 `Resolved`) | `XPF-F011`, `XPF-F012` |

### Phase 3 Re-audit #1 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 / 16 기준, 누적 Individual 16건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Resolved` *(`Verified` 전환 종결)* | **14** | **Major 3**, **Minor 10**, **Info 1** | **Major (3/3)**: `IMP-F038`, `DBG-F066`, `DBG-F067` / **Minor (10/10)**: `IMP-F039`, `IMP-F040`, `IMP-F041`, `IMP-F042`, `DBG-F068`, `DBG-F069`, `DBG-F070`, `DBG-F071`, `DBG-F072`, `SEC-F011` / **Info (1)**: `SEC-F012` |
| `Verified` *(Observation — 비차단 참고)* | **2** | **Info 2** | `IMP-F043` *(기존 유지: 실배치 NPC 12/12 `Idle` `LOOP_LINEAR` 정상; `.glb.import` 원시 메타 정비 권고)*, **`DBG-F073`** *(10차 신규: 교량 난간 외곽 `0.65m×0.20m` 램프 모서리 높이 차 관찰)* |
| `Needs Fix` | **0** | — | 없음 *(차단·비차단 미해결 결함 0건)* |
| `Needs Documentation Recovery` | **0** | — | 없음 |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(10차 신규)* | **0** | — | 신규 0건 *(기존 Phase 4/6 장기 유보 5건 + `DBG-F064` Phase 6 부분 유지 — Section 8.3 참조)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `PASS`)* |
| **Phase 3 누적 Individual Findings 합계** | **16** | **Critical 0 / Major 3 / Minor 10 / Info 3** | **전수 일치 (`14 + 2 = 16`)** |
| *(별도 집계)* Cross-Pass Conflicts `Resolved` | **2** | **Major 2** *(전원 해소)* | `XPF-F011`, `XPF-F012` (활성 충돌 0건) |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/contact.gdshader`, `game/scripts/world/landscape.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/water.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (재촬영 시각 캡처 4종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 3 Re-audit #1 실측)**:
  - 3D GLB 에셋: `game/assets/models/village/` **40종** (기존 19종 + Phase 3 신규 21종, `.import` 40/40 완비), `game/assets/models/field/` **55종**, 전체 `game/assets/models/` **264종 GLB**, `game/` 내 `.blend` 파일 **0건**.
  - UI SVG 글리프: `game/assets/ui/glyphs/` 총 **56종 SVG** (기존 54종 + Phase 3 신규 `inn.svg`, `door.svg`, `.import` 56/56 완비, Windows 패키지 동적 스모크 `56 loaded, 0 failures`).
- **재감사 범위 및 읽기 전용 무오염 준수**:
  - 본 **Phase 3 Re-audit #1**은 `docs/audit/audit_report_9.md`의 **15 Individual Findings**(`IMP-F038`~`043`, `DBG-F066`~`072`, `SEC-F011`~`012`) 및 **2 Cross-Pass Conflicts**(`XPF-F011`, `XPF-F012`) 전수 재감사, 공식 42종 QA + Windows 56-SVG 패키지 스모크, 유휴 단독 `FOG_BENCH`, Section 10 정량 프로브, Forward+ Vulkan 시각 재캡처 4종 육안 검수, 수정 테스트 5종 단언 강도·비약화 감사를 포함합니다.
  - `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`9.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 3 Re-audit #1 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md` | 9차 Phase 3 `HOLD` 15 Individual + 2 XPF 원제·심각도·Section 10 정량 게이트 전수 대조, 마지막 ID(`IMP-F043`, `DBG-F072`, `SEC-F012`, `XPF-F012`) 및 장기 유보 5건 + `DBG-F064` Phase 6 부분 연속성 확인 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 7(`206-294`행) 및 감사 #9 시정 계획·결과(`265-294`행)와 실제 코드·테스트·시각 캡처 1:1 정합 확인 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:7`, `designs.md:10`의 Phase 3 확정 계약 백필(여관 숙박 5코인·버프 3종 가격/수치·Save Schema v4 무변경·런타임 수명주기·`chest`/`inn` 격리·엄격 `String`/원자적 갱신·`0.12s` 페이드/공통 정리·카메라 `15.0↔11.2`/헤드룸·지도 `768×604`/`512×448`·축척·문 아이콘·필터 격리) 구현 100% 일치 확인(**`IMP-F042` `Resolved`**) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | Phase 3 파일 책임·Save Schema v4(`slot_store.gd` 0줄 diff)·`_inn_buff` 런타임 메모리·42종 QA 기준과 모순 없음 확인 |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md` SVG 56종·공식 QA 42종 및 `scripts/build.py` 일치 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`), 3-Pass 재감사 및 Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16 규격 100% 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~9.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 56개 · 미추적 401개 = 총 457건)

> 본 보고서(`docs/audit/audit_report_10.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 9차 감사(수정 54개 · 미추적 400개 = 454건) 대비 Phase 3 감사 #9 시정 및 9차 보고서 발행으로 **수정 +2개(`game/tests/appraisal_test.gd`, `game/tests/session_test.gd`) · 미추적 +1개(`docs/audit/audit_report_9.md`)**가 추가되어 총 **457건**입니다(본 보고서 신규 작성 후 458건 예상).

- **수정 파일 (56개 — 9차 54개 + 시정 추가 수정 2개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py`
  - **데이터 · 번역 (6)**: `game/data/hud_ko.tres`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/progression.gd`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`
  - **게임 런타임 소스 (18)**: `game/scripts/area_map.gd`, `game/scripts/guardian_poi.gd`, `game/scripts/hud.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_settings.gd`, `game/scripts/hud_shell.gd`, `game/scripts/hud_style.gd`, `game/scripts/main.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`, `game/scripts/world/village.gd`
  - **테스트 (19 — 9차 대비 `+2`: `game/tests/appraisal_test.gd`, `game/tests/session_test.gd`)**:
    - `game/tests/` (13): **`appraisal_test.gd`**, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `expansion_030_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `quest_book_test.gd`, **`session_test.gd`**, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (6): `area_map.gd`, `field_services_input.gd`, `packaged_glyphs.gd`, `progression_input.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (6)**: `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`
- **신규 미추적 파일 (401개 — 9차 400개 + `audit_report_9.md` 1개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (5 — `+1`: `audit_report_9.md`)**: `docs/audit/audit_report_5.md`, `docs/audit/audit_report_6.md`, `docs/audit/audit_report_7.md`, `docs/audit/audit_report_8.md`, **`docs/audit/audit_report_9.md`**
  - **Phase 2~3 신규 런타임 데이터 · 소스 · 테스트 (14)**: `game/scripts/minimap.gd(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/tests/fog_of_war_test.gd(.uid)`, `tests/minimap_fow.gd`, `game/data/inn_rules.gd(.uid)`, `game/scripts/world/village_interior.gd(.uid)`, `game/scripts/world/village_layout.gd(.uid)`, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (9)**: Phase 1 3종(`v060_phase1_biomes.png`, `v060_phase1_forest.png`, `v060_phase1_map_forest.png`), Phase 2 3종(`v060_phase2_map_forest.png`, `v060_phase2_map_zoomed.png`, `v060_phase2_minimap_hud.png`), Phase 3 3종(`v060_phase3_village_overview.png`, `v060_phase3_interiors.png`, `v060_phase3_inn_ui.png`)
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/*.blend` 31종; `art/blender/village_assets_v060.py` + `art/blender/village/*.blend` 21종
  - **게임 3D 에셋 (312)**: `game/assets/models/field/` 186개(31 GLB + 62 PNG + 93 `.import`); `game/assets/models/village/` 126개(21 GLB + 42 PNG + 63 `.import`)
  - **UI SVG 글리프 (6)**: `pin.svg(.import)`, `door.svg(.import)`, `inn.svg(.import)`
- **교차 점검한 무변경 핵심 파일 (Save Schema v4 · CI/CD · 배포 경계)**:
  - `game/scripts/slot_store.gd` (`SCHEMA = 4`, **`git diff HEAD` 0줄**)
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 3 Re-audit #1 전수 점검 케이스)

1. **지형 · 아치 교량 · 도로망 · 프롭 충돌체 · 필드 슬롯 · 개울/실내 카메라 (`world-terrain` `#106` + `p1-verifier` `#109`)**:
   - **`DBG-F066` (`XPF-F011`)**: `village_layout.gd:143-155` `bridge_height_at()` 단일 원천, `height.gd:72-74`·`world.gd:39-42, 598-601` 실내 `0.0` 분리, `village.gd:83-118` 24세그먼트 `ConcavePolygonShape3D` 상판 + 좌/우 난간. 양 교량(`bridge_main`, `bridge_north`) 75점 하향 레이 vs `ground_at()`(`max_deck_err=0.0011m`, 교차 프로브 `0.0009m < 0.03m`, `max_glb_err=0.0000m`), 난간 차단 `4/4`, 실 `CharacterBody3D.move_and_slide()` 양방향 횡단(`peak_y=0.592m`) 및 램프 측면 진입 `4/4` 끼임 0건, 전 8개 실내 `ground_at() == 0.0000m` 확인. 외곽 램프 모서리(`0.65m×0.20m`) `0.1438m` 차는 신규 비차단 **`Info` Observation `DBG-F073`**으로 기록.
   - **`IMP-F038` (`XPF-F011`)**: `WELL_POS = (-14.5, 12.2)`, R0~R5 재설계(R0 남단 `z=39.0`, R2 동쪽 루프 완성) 및 동쪽 통/상자 이동. 6개 도로 `0.5m` 3D 캡슐(`r=0.34, h=1.52`) 스윕에서 중앙 분수대 로터리 외 차단 **`0건`**(`total_non_fountain_blocks=0`), `WELL_POS`↔`R3` 최소 거리 **`3.353m >= 2.5m`**(`well_on_r3 == false`), 19개 앵커 전원 통과 확인.
   - **`DBG-F069` (`XPF-F011`)**: 침엽수 41그루 중 개울 내부 **`0그루`**(최소 여백 `2.32m`), `StaticBody3D` `village_prop` 집계 `conifer=41, fence=4, lantern=8, bridge_deck=2, bridge_rail=4`, 수평 레이캐스트 울타리 `4/4`·가로등 `8/8` 실충돌, 도로/문/서비스 차단 `0건` 확인.
   - **`DBG-F071`**: `fields.gd:177, 797-805, 820-825, 882-894, 968, 1018` 비산림 슬롯 7 `rocks(1.10)`·`not shapes[variation].solids.is_empty()` 통일·`_theme_setpieces()` 바이옴 분기. R0~R5 세트피스 `slug` 실측(R1/R4/R5 `stump=0, moss=0, biome_rocks=11`; R2 `stump=0, moss=0, dead=6, biome_rocks=5`), R2 슬롯 5 `dead_tree(0.62)` 표본 `20/20` 충돌체 실재 확인.
   - **`IMP-F041` (지형·카메라)**: `terrain.gd:297-316` `VillageBrook` `z=[-78.00..+78.00]`(`130`정점, `min_ny=1.0`, `max_col_err=0.0`), `player.gd:197-201, 1113-1115`·`main.gd:200, 533, 591-597, 626` `set_camera_mode(indoor)` 실내 `size=11.2` + 헤드룸 `+1.61m` ↔ 야외 `size=15.0` 복원(`pos_err=0.0, size_err=0.0`) 전 경로 확인.
2. **지도 필터 격리 · 여관 배지 · 축척/범례 · 문 아이콘 · 56-SVG 핀 · NPC 루프 · 시각 캡처 4종 (`props-map-ui` `#104` + `p1-verifier` `#109`)**:
   - **`DBG-F068`**: `hud.gd:547` 비필드 격리 + `area_map.gd` `_filter_on()` `region < 0` 항상 `true`. 강제 4종 OFF 및 HUD 필드→마을→여관→필드 왕복에서 `town_pts=10/10, town_lbls=6/6, inn_pts=2/2`, 필드 복귀 후 필터 100% 보존 확인.
   - **`IMP-F039`**: `hud_shell.gd:87-104` 황동 프레임 `PanelContainer`(`64×64`) + `44×44` `inn.svg`(`Portraitinn`) + `hud_ko.tres:381-382` `inn_greeting` 툴팁. 타 6종 모달 초상화·툴팁 회귀 `0건` 확인.
   - **`IMP-F040`**: `area_map.gd:1133` 마을 축척 후보 `[2.0, 5.0, 10.0, 20.0]`, `has_way = not is_interior`. 3해상도×3배율×줌 1/2/3x + 좁은 창(`440×430`) 전수 `sb_issues=0, min_town_px=44.25 (>=42px), max_err=0.000%`, 실내 8/8 `has_way=false` 및 `"탐방로"` 0건 확인.
   - **`IMP-F041` (문 아이콘 · 시각 마감)**: `area_map.gd:30, 1224-1225, 1238-1239` `DOOR_ICONS` 4대 핵심 시설 전용 아이콘+`S.GOLD` 배경 vs 가정집 4채 `door`+`#d8b074` 배경(`door_icon_missing=0`). 3해상도×3배율 오버레이·여관 UI·버프 배지 비회귀(`0 issues`), 10개 UI 스크립트 i18n(`hud_ko` 394키, `map_ko` 160키, 누락·하드코딩 한글 0건) 및 재촬영 시각 캡처 4종 교차 육안 검수 통과.
   - **`SEC-F012` / `IMP-F043`**: `tests/packaged_glyphs.gd:23` `checked_refs` `"pin"`/`"inn"`/`"door"` 등록 + 56종 SVG `fail=0`; 실배치 NPC 12/12(`town_aps=5, int_aps=7, bad=0`) `Idle` `LOOP_LINEAR` 유지 확인.
3. **실내 전환 상태머신 · 창고 격리 · 여관 버프 원자성 · 포커스 체인 테스트 · 문서 백필 · Save v4 (`session-spec` `#103` + `p1-verifier` `#109`)**:
   - **`DBG-F067` (`XPF-F012`)**: `hud.gd:37, 229` `transitioning` 가드 + `main.gd:45-46, 225-230, 525-530, 537-636` `_begin_interior_transition()` / `_finish_interior_transition()` 공통 정리·`MOUSE_FILTER_STOP`·`player` 3종 처리 동결·`Tween.TWEEN_PAUSE_PROCESS`·2차 `interrupt_action()`·`_enter()`/`_leave_for_title()` 복원. 테스트 훅 `_fade_override`/`_force_interior_build_fail` 외부 인터페이스 비노출 확인. 독립 프로브(`dur=0.12`, 44 checks)로 `Quickpause` 차단·`player` 동결·`paused=true` 완주·`build_fail`·`shutting_down`·`_leave_for_title()` 정리 전수 통과.
   - **`SEC-F011` (`XPF-F012`)**: `session.gd:448-449` `store`/`withdraw` `service_at("chest")` 격리. 야외·`inn` 거부(`false`), `chest` 허용(`true`).
   - **`DBG-F070` (`XPF-F012`)**: `session.gd:464-468, 733-744` `raw_buff is String` 엄격 검증(`&"focus"`, `123`, `null` 거부) + `_inn_buff` 선설정·실패 롤백으로 `stamina` 구매 시 `changed` **1회** 발화 및 `SAVE_FAILED` 시 `changed` 0회·완전 롤백 확인.
   - **`DBG-F072` (`XPF-F012`)**: `tests/village_interiors.gd:245-273` 포커스 체인을 `InnBuff_breeze` 구매(`283`행) 이전으로 이동 + `not disabled` 단언 + `focus_chain_tested == 6` 강제 + 음의 주입(`FOCUS_NONE`) 시 실패 탐지(`normal_reach=true, broken_reach=false`) 실증.
   - **`IMP-F042`**: `spec.md:7`, `designs.md:10`, `tasks/volume_up_060.md:265-294` 100% 정합 확인. Save Schema v4(`slot_store.gd` 0줄 diff, `schema == 4`, `routes.size() == 30`, `inn_buff` 미혼입) 및 `SEC-F006` 비회귀 확인.
4. **공식 빌드 · 42종 QA · Windows 56-SVG 스모크 · 수정 테스트 5종 단언 강도 감사 (`p1-verifier` `#109`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 전수 실행, 유휴 단독 `FOG_BENCH`, 수정 테스트 5종(`tests/village_interiors.gd` 343 checks, `game/tests/world_test.gd` 210,770 checks, `game/tests/session_test.gd:214`, `game/tests/appraisal_test.gd:96`, `tests/packaged_glyphs.gd`) False-Green·약화 여부 점검(약화 0건, 강화 확인).

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 42종 · Windows 56-SVG 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `639.374s`(10분 39.4초), **42/42 QA PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`, `<TEMP>` 자동 삭제 확인 |
| 유휴 단독 `FOG_BENCH` 실측 | Godot `4.7.2 --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 `0.284s`, `33 checks, 0 failures`; `inc_median=0.023ms`, **`inc_p95=0.028ms (< 0.5ms)`**, `full_median=0.574ms`, **`full_p95=0.644ms (< 2.0ms)`** |
| 지형 · 교량 · 도로 · 프롭 충돌 · 필드 · 카메라 재감사 | Godot `4.7.2 --headless` 독립 Re-audit #1 본 프로브(`39s`) + 보완 프로브(`35s`, `#106`) | **PASS (`rc=0`)** | 대상 5건(`DBG-F066`, `IMP-F038`, `DBG-F069`, `DBG-F071`, `IMP-F041`) + `XPF-F011` 전원 `Resolved`; 신규 비차단 `Info` Observation **`DBG-F073`** 기록 |
| 지도 · 여관 UI · 아이콘 · 56-SVG · NPC · 시각 캡처 4종 재감사 | Godot `4.7.2 --headless` 독립 프로브 + UI 10종 정적 i18n 검사 + 캡처 4종 직접 육안 검수(`#104`) | **PASS (`rc=0`)** | 시정 5건(`DBG-F068`, `IMP-F039`, `IMP-F040`, `IMP-F041`, `SEC-F012`) 전원 `Resolved`, `IMP-F043` `Observation` 유지, 잔여·신규 결함 0건 |
| 전환 상태머신 · 창고 격리 · 여관 원자성 · 포커스 테스트 · 문서 재감사 | Godot `4.7.2 --headless` `tests/village_interiors.gd`(343) + 독립 프로브(44 checks) + `git diff HEAD -- game/scripts/slot_store.gd`(`#103`) | **PASS (`rc=0`)** | 대상 5건(`DBG-F067`, `SEC-F011`, `DBG-F070`, `DBG-F072`, `IMP-F042`) + `XPF-F012` 전원 `Resolved`, `slot_store.gd` 0줄 diff, 테스트 훅 비노출·테스트 비약화 확인 |
| Section 10 독립 교차 프로브 · 시각 캡처 4종 · Git 인벤토리 검증 | `p1-verifier` 독립 교차 프로브(`#109`) + 시각 캡처 4종 직접 열람 + `git status --short` / `git rev-parse --short HEAD` | **PASS (`rc=0`)** | `HEAD=65052a4`, 수정 56 / 미추적 401 (`457`줄), Section 10 전수 통과 및 `DBG-F072` 음의 주입 탐지 실증; 실패 명령 **0건** |

### 1.6 42종 공식 QA 스위트 및 Windows 패키지 스모크 전수 결과표 (9차 vs 10차 Re-audit #1 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`639.374s`**(10분 39.4초, 9차 `893.284s` 대비 `-253.910s`) · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 9차 결과 (`audit_report_9`) | 10차 Re-audit #1 결과 (`audit_report_10`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks / 0 fail) | **PASS (1,536 checks / 0 fail)** | `214`행 `service_query = {"id":"chest"}` 1줄 정렬(`SEC-F011`), 기존 단언 강도 100% 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks / 0 fail) | **PASS (71 checks / 0 fail)** | 성장·스킬 도메인 유지 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks / 0 fail) | **PASS (67 checks / 0 fail)** | 물약 검증·복구 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks / 0 fail) | **PASS (772 checks / 0 fail)** | 장비·거래 도메인 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (227 checks / 0 fail) | **PASS (216 checks / 0 fail)** | Phase 3 의뢰·마을 호환 유지 (`0 failures`) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks / 0 fail) | **PASS (37 checks / 0 fail)** | `96`행 `service_query = {"id":"chest"}` 1줄 정렬(`SEC-F011`), 기존 단언 강도 100% 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 타이틀·계승·`96×80m` 마을 진입 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks / 0 fail) | **PASS (115 checks / 0 fail)** | 구버전 캠페인 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·장비 교체 회복 불변식 유지 |
| 10 | `game/tests/world_test.gd` | PASS (210,219 checks / 0 fail) | **PASS (210,770 checks / 0 fail)** | **`+551 checks`**: `DBG-F066`(교량 레이/난간/실내 `0.0`)·`IMP-F038`(도로/우물)·`DBG-F069`(개울 침엽수/프롭 충돌)·`DBG-F071`(슬롯 5·7 충돌) 영구 회귀 단언 강화 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 checks / 0 fail) | **PASS (33 checks / 0 fail)** | 빌드 중 `FOG_BENCH`: `inc_med=0.030ms, inc_p95=0.036ms, full_med=0.832ms, full_p95=1.024ms`; **유휴 단독(`0.284s`)**: `inc_med=0.023ms, inc_p95=0.028ms (<0.5ms), full_med=0.574ms, full_p95=0.644ms (<2.0ms)` |
| 12 | `game/tests/expansion_030_test.gd` | PASS (57 checks / 0 fail) | **PASS (57 checks / 0 fail)** | v0.5.0 30노선 Schema v4 보존 유지 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,189 checks / 0 fail) | **PASS (1,189 checks / 0 fail)** | 7소지역 드롭 매핑 유지 |
| 14 | `game/tests/content_030_test.gd` | PASS (324 checks / 0 fail) | **PASS (324 checks / 0 fail)** | `512×448m`·7소지역·5보물함·3웨이포인트 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 checks / 0 fail) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 checks / 0 fail) | **PASS (75 checks / 0 fail)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 checks / 0 fail) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 checks / 0 fail) | **PASS (102 checks / 0 fail)** | 6지역 WASD 횡단 무회귀 유지 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 checks / 0 fail) | **PASS (94,154 checks / 0 fail)** | `analytic_us=82265` → `lut_us=1469` (**~56.0배 가속**, 동치 유지) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 checks / 0 fail) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()`·카메라 모드 회귀 없음 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail / 78종 100공격) | **PASS (0 fail / 78종 100공격)** | 적 수변 속도·비관통·공격 검증 유지 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (98 checks / 0 fail) | **PASS (99 checks / 0 fail)** | **`+1 check`**: 기존 `DBG-F060`·`SEC-F010` 포함 회귀 확장 통과 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs / 0 fail) | **PASS (12 pairs / 0 fail)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp / 0 fail) | **PASS (566 wp / 0 fail)** | 숲 양방향 왕복 주행 무회귀 유지 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0 fail) | **PASS (67 clicks / 0 fail)** | 성장 UI 실제 클릭 유지 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | `DBG-F068`(필터 격리)·`IMP-F040`(마을 축척 `[2,5,10,20]`/실내 탐방로 제외)·`IMP-F041`(시설 문 아이콘) 포함 통과 |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 |
| 31 | `tests/ui_030.gd` | PASS (25 checks / 0 fail) | **PASS (25 checks / 0 fail)** | HUD·지도 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 checks / 0 fail) | **PASS (73 checks / 0 fail)** | 공방 UI 기본 유지 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 checks / 0 fail) | **PASS (13 checks / 0 fail)** | 공방 UI 와이드 유지 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 checks / 0 fail) | **PASS (5 checks / 0 fail)** | HUD 힌트 안정성 유지 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 checks / 0 fail) | **PASS (43 checks / 0 fail)** | 공방 UI 검수 유지 (`SEC-F011` 호환 확인) |
| 36 | `tests/field_services_input.gd` | PASS (29 checks / 0 fail) | **PASS (29 checks / 0 fail)** | 현장 웨이포인트(`SEC-F006`) E2E·보안 경계 유지 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 유지 |
| 38 | `tests/potion_input.gd` | PASS (20 checks / 0 fail) | **PASS (20 checks / 0 fail)** | 물약 입력·소비 유지 |
| 39 | `tests/expedition_layout.gd` | PASS (1,169 checks / 0 fail) | **PASS (1,169 checks / 0 fail)** | 원정 HUD 레이아웃 유지 |
| 40 | `tests/minimap_fow.gd` | PASS (63 checks / 0 fail) | **PASS (63 checks / 0 fail)** | 미니맵·FoW·`KEY_N` 토글 E2E 무회귀 유지 |
| 41 | `tests/village_interiors.gd` | PASS (306 checks / 0 fail) | **PASS (343 checks / 0 fail)** | **`+37 checks`**: `DBG-F067`(`dur=0.12` 상태머신·Quickpause 차단·플레이어 동결·`paused=true` 비동결·조기 실패 `alpha=0` 복원)·`SEC-F011`·`DBG-F070`·`DBG-F072`(`focus_chain_tested == 6`) 영구 회귀 단언 강화 |
| 42 | `tests/benchmark_cancel.gd` | PASS (`rc=6`, 41액터 10샘플) | **PASS (`rc=6`, 41액터 10샘플)** | 벤치마크 일시정지 취소 종료코드 정상 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 56 SVG) | **PASS (`rc=0`, 56 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` 생성, **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** (`checked_refs` `"pin"`/`"inn"`/`"door"` 확장 완료, `.mcp/` 미포함), `Packaged windows game started, created a mage via the title and continued it.` |

### 1.7 Forward+ Vulkan 시각 재캡처 4종 직접 육안 검수 요약 (`#104` + `#109` 교차 열람)

| 캡처 경로 | 검수 대상 | Phase 3 Re-audit #1 육안 검수 소견 (9차 지적 해소 여부) |
| --- | --- | --- |
| `art/review/v060_phase3_village_overview.png` | 야외 `96×80m` 수레마을 전경 | **통과** — `VillageBrook` 남·북단이 화면 외곽(`z = -78..+78`)까지 자연스럽게 연장되어 9차의 직선 사각형 절단이 완전 제거됨(`IMP-F041`); 개울 수면 내 침엽수 0그루(`DBG-F069`); 우물(`WELL_POS`)이 남서쪽 풀밭으로 안전 이격되고 `R2` 동쪽 루프(북쪽 교량↔`house_4`↔남쪽 교량)가 자연 연결됨(`IMP-F038`). |
| `art/review/v060_phase3_interiors.png` | `shop`·`inn`·`elder`·`chest` 컷어웨이 실내 2×2 콜라주 | **통과** — `player.gd:set_camera_mode()` 헤드룸 보정(`+1.61m`) 반영으로 상점·여관·회관·창고 전 4곳에서 상단 NPC 머리 및 여관 벽난로 상부 여유가 확보되어 잘림·클리핑 0건(`IMP-F041`). |
| `art/review/v060_phase3_inn_ui.png` | `수레 쉼터 여관` 모달 UI | **통과** — 9차의 촌장 초상화(`elder.png`)가 제거되고 좌하단 레일에 황동 프레임(`64×64`) 중앙 `inn.svg` 배지(`Portraitinn`)가 정위치 배치됨(`IMP-F039`), 숙박/버프 3종 카드·지갑 클리핑 0건. |
| `art/review/map_town.png` | `96×80m` 수레마을 평면도 | **통과** — `DOOR_ICONS` 적용으로 4대 핵심 시설(`shop`/`inn`/`elder`/`chest`)과 가정집 4채(`door`)가 차트·범례 모두에서 즉각 구분됨(`IMP-F041`), 좌하단 `20 m` 동적 축척 선명(`IMP-F040`), 도로 `R1`/`R2`/`R3`의 건물·우물 관통 0건(`IMP-F038`). |

### 1.8 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status`·`git diff` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, 신규 `.uid`·56종 SVG·신규 21종 GLB 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 재감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제 |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 3 Re-audit #1 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 3 Re-audit #1 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 4~6 미구현 기능**: 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5 단일 승격 및 `waypoints`/`fog_of_war`/`inn_buff` 영구 저장(Phase 4), 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·콜드 베이크 사전 구움·문서 일괄 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, 4차 `DBG-F036`)와 연계 추적.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 중 기존 프로젝트 소스·테스트·문서·설정·에셋을 일절 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** — 직전 9차 감사(`docs/audit/audit_report_9.md`)에서 Phase 3 게이트 통과를 보류(`HOLD`)시켰던 **P0 차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`) + 활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`) + P1 권장 `Minor` 10건(`SEC-F011`, `DBG-F068`~`072`, `IMP-F039`~`042`) + `SEC-F012`(`Info`)**까지 총 **16/16건이 100% `Resolved`**로 교차 검증되었고, `IMP-F043`은 비차단 `Observation`으로 정상 유지되었습니다. 공식 빌드·QA **42/42 PASS** (`639.374s`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건), Windows 배포 패키지 스모크(**`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**), 유휴 단독 `FOG_BENCH` (`inc_p95=0.028ms`, `full_p95=0.644ms`), Save Schema v4 무변경(**`game/scripts/slot_store.gd` 0줄 diff**), Forward+ Vulkan 시각 재캡처 4종 육안 검수 및 수정 테스트 5종 단언 강도 감사까지 모두 통과해 **Phase 4(아이템·소모품·스킬 21종·상태이상·Save Schema v5 단일 승격) 진입을 승인**합니다.

### 2.1 `audit_report_9.md` 15건 + Cross-Pass Conflicts 2건 = 총 17건 전수 Re-audit #1 추적표

| # | Original Finding ID | Pass | 심각도 | 9차 상태 | Re-audit #1 상태 | 핵심 검증 근거 요약 |
| ---: | --- | :---: | :---: | :---: | :---: | --- |
| 1 | **`IMP-F038`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | `village_layout.gd` R0~R5 재설계·`WELL_POS=(-14.5,12.2)`; 6도로 `0.5m` 캡슐 스윕 로터리 외 차단 **0건**, `well_min_dist=3.353m`, 19개 앵커 전원 통과 |
| 2 | **`IMP-F039`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `hud_shell.gd:87-104` 황동 프레임 `inn.svg`(`Portraitinn`) + `hud_ko.tres:381-382` `inn_greeting` 툴팁; 타 6모달 회귀 0건, `v060_phase3_inn_ui.png` 확인 |
| 3 | **`IMP-F040`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `area_map.gd:1133` `[2,5,10,20]`(`min_town_px=44.25 >= 42px`, `max_err=0.000%`, `20 m` 축척) + 실내 8/8 `has_way=false`·`"탐방로"` 0건 |
| 4 | **`IMP-F041`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `DOOR_ICONS` 4대 시설 아이콘 구분, `player.gd` 실내 헤드룸 `+1.61m`(`size=11.2↔15.0` 원복 `err=0.0`), `VillageBrook` `z=-78..+78` 연장; 캡처 3종 육안 확인 |
| 5 | **`IMP-F042`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `spec.md:7`, `designs.md:10`, `tasks/volume_up_060.md:265-294` Phase 3 확정 계약·수치·UX·보안·Save v4 구현과 100% 정합 |
| 6 | **`IMP-F043`** *(Re-audit #1)* | Pass 1 | `Info` | `Verified` *(Obs)* | **`Verified` *(Obs 유지)*** | 실배치 NPC **12/12** (`town_aps=5, int_aps=7, bad=0`) `Idle` `LOOP_LINEAR` 정상 유지 (원시 `.glb.import` 일괄 정비는 비차단 Observation 유지) |
| 7 | **`DBG-F066`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `bridge_height_at()` + 24세그먼트 `ConcavePolygonShape3D` + 좌/우 난간; 양 교량 75점 레이 vs `ground_at()` `max_err=0.0011m` (`<0.03m`), 난간 `4/4`, `move_and_slide()` 횡단 `peak_y=0.592m`, 실내 `0.0000m` |
| 8 | **`DBG-F067`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `hud.transitioning` + `MOUSE_FILTER_STOP` + `player` 3종 동결 + `TWEEN_PAUSE_PROCESS` + `_finish_interior_transition()` 공통 정리; `dur=0.12` 프로브(44 checks)·`village_interiors.gd`(343 checks) 전수 통과, 훅 외부 비노출 |
| 9 | **`DBG-F068`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `hud.gd:547` 비필드 필터 격리 + `area_map.gd` `_filter_on()` `region < 0` 항상 `true`; 강제 OFF·HUD 왕복 `town 10/10, lbls 6/6, inn 2/2`, 필드 복귀 필터 보존 |
| 10 | **`DBG-F069`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | 침엽수 41그루 중 개울 내부 **0그루**(최소 여백 `2.32m`), `conifer=41, fence=4, lantern=8` 충돌체 실충돌 확인, 도로/문 차단 0건 |
| 11 | **`DBG-F070`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `session.gd:464-468` `raw_buff is String` 엄격 검증(`&"focus"`/`123`/`null` 거부) + `733-744`행 선설정·롤백(`stamina` `changed` **1회**, `SAVE_FAILED` 0회·완전 롤백) |
| 12 | **`DBG-F071`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `fields.gd:1018` `not shapes[variation].solids.is_empty()` 통일·슬롯 7 `rocks(1.10)`·`_theme_setpieces()` 바이옴 분기; R1/R2/R4/R5 `stump=0, moss=0`, R2 고사목 표본 `20/20` 충돌체 복구 |
| 13 | **`DBG-F072`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `tests/village_interiors.gd:245-273` 포커스 체인을 `InnBuff_breeze` 구매 이전 이동 + `focus_chain_tested == 6` 강제 + `FOCUS_NONE` 음의 주입 실패 탐지 실증 |
| 14 | **`SEC-F011`** *(Re-audit #1)* | Pass 3 | `Minor` | `Needs Fix` | **`Resolved`** | `session.gd:448-449` `store`/`withdraw` `service_at("chest")` 격리; 야외·`inn` 거부, `chest` 허용; `session_test.gd:214`·`appraisal_test.gd:96` 비약화 확인 |
| 15 | **`SEC-F012`** *(Re-audit #1)* | Pass 3 | `Info` | `Verified` *(Obs)* | **`Resolved`** | `tests/packaged_glyphs.gd:23` `checked_refs := {"pin": true, "inn": true, "door": true}` 등록 완료 + 56종 SVG `fail=0` |
| 16 | **`XPF-F011`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `DBG-F066`·`IMP-F038`·`DBG-F069`·`IMP-F041` 4건 전원 시정 + 3D 캡슐/레이/물리 횡단 및 시각 캡처 3종 교차 검증으로 충돌 완전 해소 |
| 17 | **`XPF-F012`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `DBG-F067`·`SEC-F011`·`DBG-F070`·`DBG-F072` 4건 전원 시정 + `dur=0.12` 상태머신·창고 격리·단일 발화·포커스 6/6 음의 주입 검증으로 충돌 완전 해소 |

### 2.2 10차 Re-audit #1 신규 발견 집계표

| 구분 | Critical | Major | Minor | Info | 합계 | 상세 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 신규 Individual Findings | **0** | **0** | **0** | **1** | **1** | **`DBG-F073`** (`Pass 2`, `Info`, `Status: Verified` [Observation] — 교량 난간 외곽 램프 `0.65m×0.20m` 모서리 높이 차 관찰, 비차단) |
| 활성 Cross-Pass Conflicts | — | **0** | — | — | **0** | `XPF-F011`, `XPF-F012` 전원 `Resolved` |
| `Needs Spec Clarification` | — | — | — | — | **0** | 확정 계약과 구현·문서 100% 일치 |

### 2.3 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 빌드 · QA · 스모크** | **42/42 PASS** (`639.374s`, `rc=0`, `ERROR/SCRIPT ERROR/WARNING: 0`) | `world_test` **210,770**(+551), `village_interiors` **343**(+37), `audit_regression_test` **99**(+1) |
| **Windows 배포 패키지** | **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** | `pin`/`inn`/`door` 정적 핀 + 56종 SVG 동적 스모크 + 패키지 기동·마법사 생성·이어하기 PASS |
| **`FOG_BENCH` 성능** | **유휴 단독(`0.284s`) `inc_med=0.023ms` (`p95=0.028ms < 0.5ms`), `full_med=0.574ms` (`p95=0.644ms < 2.0ms`)** | 빌드 중 `inc_med=0.030ms` (`p95=0.036ms`), `full_med=0.832ms` (`p95=1.024ms`), 33 checks |
| **시각 재캡처 4종 육안 검수** | `v060_phase3_village_overview.png`, `v060_phase3_interiors.png`, `v060_phase3_inn_ui.png`, `map_town.png` **4/4 통과** | 개울 연장·침엽수 0·도로/우물 이격·실내 헤드룸·황동 `inn.svg` 배지·`20 m` 축척·시설 문 4종 아이콘 확인 |
| **Save Schema v4 무변경** | **`game/scripts/slot_store.gd` `git diff HEAD` 0줄** | `schema == 4`, `routes.size() == 30`, `inn_buff` 런타임 키 디스크 미혼입 확인 |
| **수정 테스트 5종 단언 강도** | 약화 **0건**, False-Green **0건**, 전수 단언 강화 확인 | `session_test.gd:214`·`appraisal_test.gd:96` 각 1줄 구형 스텁 정렬; `DBG-F072` 음의 주입 탐지 실증 |

---

## 3. Pass 1 — Implementation Review

직전 9차 감사의 Pass 1 Finding **6건(`IMP-F038` ~ `IMP-F043`)**을 전수 재감사한 결과, **`Needs Fix` 5건(`IMP-F038` ~ `IMP-F042`) 전원 `Resolved`**, **`IMP-F043` (`Info`) `Verified` *(Observation 유지)***로 판정되었으며 **10차 Re-audit #1 신규 Pass 1 결함은 0건**입니다.

### 3.1 Pass 1 Findings Re-audit #1 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (9차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`IMP-F038`** *(Re-audit #1)* | `village_layout.gd:143-159` 야외 수레마을 도로망(`R1`·`R2`·`R3`)이 창고(`chest`)·가정집(`house_4`)·2층 여관(`inn`)·우물·게시판·마차 충돌체를 정면 관통 · `Major` | **`Resolved`** | `game/scripts/world/village_layout.gd:10, 158-174`, `game/scripts/world/village.gd:332-333`, `art/review/map_town.png`, `art/review/v060_phase3_village_overview.png` | `game/tests/world_test.gd` (**210,770 checks**, 0 fail) + `#106`/`#109` 6도로 `0.5m` 3D 캡슐(`r=0.34, h=1.52`) 스윕 + 시각 캡처 2종 육안 검수 | `WELL_POS=(-14.5, 12.2)` 이동, R0~R5 재설계(R0 남단 `z=39.0`, R2 동쪽 연결로 `bridge_north→(34.5,-13.0)→(35.5,-4.5)→(35.9,3.5)` 루프 완성), 동쪽 통/상자 `(19.5,-5.2)/(20.1,-4.8)` 이동. 6도로 스윕 결과 **분수대 로터리(`2.6m` 내 9건) 외 차단 `0건` (`total_non_fountain_blocks=0, oob=0`)**, `WELL_POS`↔`R3` 최소 거리 **`3.353m >= 2.5m`**(`well_on_r3=false`), 19개 앵커(`ENTRY`·`coach`·`traveler`·8 `door_*`·8 `return_*`) 전원 통과(`blocked=[]`) 및 시각 캡처 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F039`** *(Re-audit #1)* | 여관 모달(`active == "inn"`) 좌하단 초상화에 촌장(`elder.png`) 이미지와 촌장 의뢰 툴팁이 오표시됨 · `Minor` | **`Resolved`** | `game/scripts/hud_shell.gd:87-104`, `game/data/hud_ko.tres:381-382`, `art/review/v060_phase3_inn_ui.png` | `#104` 독립 프로브(여관+타 6모달) + 10개 UI 스크립트 i18n 정적 검사 + `art/review/v060_phase3_inn_ui.png` 육안 검수 | `hud.active == "inn"` 분기에서 `elder.png` 제거 후 황동 테두리 `PanelContainer`(`64×64`, `S.box(S.DEEP, S.GOLD, 6)`) + 중앙 `44×44` `inn.svg`(`Portraitinn`) + `tooltip_text = S.t("inn_greeting") + "\n" + S.t("inn_info")` 배치(`hud_ko.tres:381-382` `inn_greeting` 추가). 실측 `IMP_F039_INN ok=true node=Portraitinn tex=res://assets/ui/glyphs/inn.svg` (`Portraitelder == null`), 타 6모달(`elder`/`shop`/`traveler`/`field_merchant`/`healer`/`inventory`) 회귀 **`0건`**, 시각 캡처 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F040`** *(Re-audit #1)* | `96×80m` 확장 마을 지도 축척 후보 미갱신(`800×600` 축척 막대 `26.9~39.6px`) 및 8개 실내 지도 범례의 `탐방로` 잔존 · `Minor` | **`Resolved`** | `game/scripts/area_map.gd:1133, 1278-1279, 1295-1296, 1330, 1343, 1421-1424`, `art/review/map_town.png` | `tests/area_map.gd` + `#104` 3해상도×3배율×줌 1/2/3x + 좁은 창(`440×430`) 매트릭스 프로브 + `art/review/map_town.png` 육안 검수 | 야외 마을 축척 후보 `[2.0, 5.0, 10.0, 20.0]` 확장 및 `has_way = not is_interior`·`legend_metrics().has_way` 적용. 실측 **`sb_issues=0`, `min_town_px=44.25 (>=42px)`, `max_err=0.000%`, `narrow_sb={step: 20.0, px: 53.75, err_pct: 0.0}`**, 실내 8/8 `has_way == false` 및 `"탐방로"` 0건, 야외 마을·필드 0 `has_way == true` (`way_issues=0`), `map_town.png` `20 m` 축척 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F041`** *(Re-audit #1)* | 시각 캡처 4종 마감 결함 — 마을 지도 8개 문 아이콘 단일화, 실내 진입 상단 헤드룸 미세 클리핑, `VillageBrook` 남단 직선 절단 · `Minor` | **`Resolved`** | `game/scripts/area_map.gd:30, 1224-1225, 1238-1239`, `game/scripts/player.gd:197-201, 1113-1115`, `game/scripts/main.gd:200, 533, 591-597, 626`, `game/scripts/world/terrain.gd:297-316`, `art/review/map_town.png`, `art/review/v060_phase3_interiors.png`, `art/review/v060_phase3_village_overview.png` | `#104` 문 아이콘·3×3 UI 프로브 + `#106` 개울/카메라 전 경로 프로브 + `#104`/`#109` 시각 캡처 3종 교차 육안 검수 | `DOOR_ICONS` 4대 핵심 시설(`shop`/`inn`/`elder`/`chest`) 전용 아이콘+`S.GOLD` 배경 vs 가정집 4채(`door`+`#d8b074`) 구분(`door_icon_missing=0`); `set_camera_mode(indoor)` 실내 `size=11.2` + `focus_offset=UP*1.25 - SCREEN_DOWN*1.85`(헤드룸 `+1.61m`) ↔ 야외 `15.0` 복원(`pos_err=0.0, size_err=0.0`, 퇴장/출정/귀환/사망/실패/타이틀 리로드 전 경로 복원); `VillageBrook` `z=[-78.00..+78.00]`(`130`정점, `min_ny=1.0`, `max_col_err=0.0`) 연장 및 캡처 3종 육안 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F042`** *(Re-audit #1)* | `spec.md:7`과 `designs.md:10`에 Phase 3 확정 계약(야외 `96×80m`·실내 8곳·여관 숙박/버프·Save v4 보존·실내 전환/UX) 백필 누락 · `Minor` | **`Resolved`** | `spec.md:7`, `designs.md:10`, `tasks/volume_up_060.md:265-294` | `#103` 문서↔구현 전 항목 1:1 대조 | 여관 숙박(5코인)·버프 3종 가격/수치·Save Schema v4(`slot_store.gd` 0줄 diff)·런타임 메모리 수명주기·`chest`/`inn` 격리·엄격 `String`+원자적 갱신·`0.12s` 페이드/공통 정리·카메라 `15.0↔11.2`+헤드룸·지도 `768×604`/`512×448`·축척·문 아이콘·필터 격리 모두 구현과 100% 정합 확인 | 없음 / 신규 Finding 없음 |
| **`IMP-F043`** *(Re-audit #1)* | 신규 NPC GLB 3종(`.glb.import`) 원시 `Idle` `loop_mode = 0` 관찰 (실배치 12/12는 `village.gd:58-60` 런타임 패치로 정상) · `Info` | **`Verified` *(Observation 유지)*** | *(변경 없음 — `game/scripts/world/village.gd:58-60`)* | `#104` 실배치 NPC 12명 런타임 루프 프로브 | `IMP_F043_RUNTIME town_aps=5 town_bad=0 int_aps=7 int_bad=0` — 야외 5명·실내 7명 총 **12/12** `Idle` `Animation.LOOP_LINEAR` 정상 재생 유지. 원시 `.glb.import` 일괄 정비는 비차단 Observation으로 유지 | 비차단 Observation 유지 (Section 8.2) / 신규 Finding 없음 |

- **Pass 1 Re-audit #1 신규 발견**: **0건**.

---

## 4. Pass 2 — Debug Review

직전 9차 감사의 Pass 2 Finding **7건(`DBG-F066` ~ `DBG-F072`)**을 전수 재감사한 결과, **차단 `Major` 2건(`DBG-F066`, `DBG-F067`)과 권장 `Minor` 5건(`DBG-F068` ~ `DBG-F072`) 7/7 전원 `Resolved`**로 판정되었습니다. 한편 `DBG-F066` 교량 정밀 검증 과정에서 난간 바깥쪽 램프 모서리(`0.65m×0.20m`)의 `ground_at()`↔물리 레이 차이를 확인했으나, 실 플레이어 `CharacterBody3D.move_and_slide()` 4/4 끼임 0건·도로/앵커 미경유로 비차단 **`Info` Observation 1건(`DBG-F073`)**으로 Section 4.2에 기록합니다.

### 4.1 기존 Pass 2 Findings Re-audit #1 추적표 (`DBG-F066` ~ `DBG-F072`, 7/7 `Resolved`)

| Original Finding ID (Re-audit #1) | 원제 (9차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`DBG-F066`** *(Re-audit #1)* | 야외 동쪽 개울 아치 교량 2개(`bridge_main`, `bridge_north`)의 시각 상판(`+0.589m`)·목조 난간(`+1.929m`)에 대응하는 물리 충돌체 및 `height.gd` 보행 고도 공식 전무 · `Major` | **`Resolved`** | `game/scripts/world/village_layout.gd:143-155`, `game/scripts/world/height.gd:72-74`, `game/scripts/world.gd:39-42, 598-601`, `game/scripts/world/village.gd:83-118`, `game/tests/world_test.gd` | `game/tests/world_test.gd` (**210,770 checks**, 0 fail) + `#106` 75점×2교량 레이/실 `move_and_slide()` 횡단/측면 램프 진입 프로브 + `#109` 독립 교차 프로브 | `bridge_height_at()` 단일 원천(`0.17 + 0.42*(1-(adx/3.2)^2)`, 외곽 `0.65m` 선형 램프, `|dx|=3.2` 기울기 `-0.2625` vs `-0.2615` 연속) + `walking_surface(p, region, indoor)` 실내 `0.0` 분리 + 24세그먼트 `ConcavePolygonShape3D` 상판(`half_x=3.85, half_z=1.70`, `backface_collision=true`, `village_prop="bridge_deck"`) + 좌/우 난간(`g.solid((0,0.9,±1.82), (6.4,1.8,0.28))`, `village_prop="bridge_rail"`). 실측: 양 교량 75점 레이 vs `ground_at()` **`max_deck_err=0.0011m` (`#109` 교차 `0.0009m < 0.03m`)**, **`max_glb_err=0.0000m`**, `misses=0, bad_norm=0`; 난간 측면 레이 **`4/4` 차단**; 3D 캡슐 스윕 `0` 차단; 실 `CharacterBody3D.move_and_slide()` 양 교량 양방향 횡단 **`peak_y=0.592m`** 완주(`bridge_main` `+7.84m/-10.01m`, `bridge_north` `+10.09m/-9.99m`); 램프 측면 진입 **4/4 끼임 0건**; 전 8개 실내 `max |ground_at|=0.000000` | 비차단 `Info` Observation **`DBG-F073`** 기록(난간 외곽 램프 `0.65m×0.20m` 모서리, Section 4.2) |
| **`DBG-F067`** *(Re-audit #1)* | GPU 실내↔야외 `0.12s` 페이드 전환 상태머신 결함 — `Quick*` 클릭 트윈 동결·모달 암전·플레이어 미동결·조기 반환 영구 흑화면·헤드리스 CI 0% 커버리지 · `Major` | **`Resolved`** | `game/scripts/hud.gd:37, 229`, `game/scripts/main.gd:45-46, 225-230, 525-530, 537-636`, `tests/village_interiors.gd` | `tests/village_interiors.gd` (**343 checks**, `+37`, 0 fail) + `#103` 독립 프로브(**44 checks**, 0 fail) + `#109` 교차 프로브 | `hud.transitioning` 선두 `open_panel()` 가드 + `_begin_interior_transition()`에서 `transitioning`/`hud.transitioning` 활성화, `hud.close_panel()`, `_fade_rect.mouse_filter = MOUSE_FILTER_STOP`, `player.interrupt_action()` + `set_physics_process`/`set_process_unhandled_input`/`set_process_input(false)` 동결, 양 트윈 `Tween.TWEEN_PAUSE_PROCESS`, `tw_in` 후 2차 `interrupt_action()`, 모든 성공·실패(`_force_interior_build_fail`)·중단(`shutting_down`) 경로 `_finish_interior_transition()` 공통 정리(`alpha=0.0`, `MOUSE_FILTER_IGNORE`, 생존·비종료 시 `player` 복원, `transitioning=false`), `_enter()`/`_leave_for_title()` 복원. 실측(`dur=0.12`): `Quickpause`/`open_panel` 차단, `mouse_filter=0 (STOP)`, `player` 3종 동결, `paused=true` 완주, `build_fail`/`shutting_down`/`_leave_for_title()` 정리 전수 통과. 테스트 훅 2종 외부 인터페이스 미노출 확인(Section 5.2) | 없음 / 신규 Finding 없음 |
| **`DBG-F068`** *(Re-audit #1)* | 필드 지도 토글 필터(`map_filters`)가 필터 툴바가 없는 야외 마을·실내 8곳 지도까지 누출되어 10개 출입구·서비스·6구역 라벨을 무음 숨김 · `Minor` | **`Resolved`** | `game/scripts/hud.gd:547`, `game/scripts/area_map.gd:791, 797, 801, 812, 824, 917, 929, 942, 958, 980, 1124-1127, 1361-1364` | `tests/area_map.gd` + `#104` 강제 필터 OFF 및 필드↔마을↔여관↔필드 HUD 왕복 프로브 | `hud.gd:547` 비필드 시 4종 `true` 격리(`hud.map_filters` 미오염) + `area_map.gd` `_filter_on()` `region < 0` 항상 `true`. 실측: `AreaMap` 직접 4종 `false` 강제 및 HUD 왕복(필드 `Filterservices`/`Filterlandmarks` 끄기→마을→여관→필드) 모두 **`town_pts=10/10, town_lbls=6/6, inn_pts=2/2`**, 필드 복귀 시 `field_preserved=[false, false, false, false]` 100% 보존 | 없음 / 신규 Finding 없음 |
| **`DBG-F069`** *(Re-audit #1)* | 야외 `96×80m` 수레마을 `VillageBrook` 개울 수면 내 침엽수 2그루 배치 및 보행 구역 침엽수 41·울타리 4열·가로등 8개 충돌체 누락 · `Minor` | **`Resolved`** | `game/scripts/world/village.gd:217-224, 318-328, 347-377`, `game/tests/world_test.gd` | `game/tests/world_test.gd` (**210,770 checks**, 0 fail) + `#106`/`#109` 수면·충돌체·레이캐스트 프로브 + `v060_phase3_village_overview.png` 육안 검수 | 북측 침엽수 개울 수면(`BROOK_HALF_W + 1.8m`) 배제(16회 재시도·`village_conifers` 메타) + 침엽수·울타리 4개(`atan2(seg.x, seg.z)` 정렬)·가로등 8개 `g.solid` 추가. 실측: 침엽수 **`41`그루 중 `in_brook=0` (최소 개울 여백 `2.32m`)**, `StaticBody3D` `village_prop` `conifer=41, fence=4, lantern=8, bridge_deck=2, bridge_rail=4`, 수평 레이 울타리 **`4/4`**·가로등 **`8/8`** 실충돌, 도로/문/복귀점/서비스 차단 **`0건`** | 없음 / 신규 Finding 없음 |
| **`DBG-F070`** *(Re-audit #1)* | `session.gd:714-739` `_buy_inn_buff()` 이중 `changed.emit()`·중간 스냅샷 불일치 및 `inn_buff` `args.buff` 비엄격 `str()` 변환 · `Minor` | **`Resolved`** | `game/scripts/session.gd:464-468, 733-744`, `tests/village_interiors.gd` | `tests/village_interiors.gd` (**343 checks**, 0 fail) + `#103`/`#109` 원자성·롤백·타입 프로브 | `raw_buff is String` 엄격 검증(`StringName(&"focus")`, `123`, `null` 전부 거부 실측) + `_inn_buff`·`_messages` 선설정 후 `_commit(next)`, 실패 시 `_inn_buff = prev_buff` 롤백, 성공 시 `stamina` 증가분 회복. 실측: `stamina` 구매 시 `session.changed` 정확히 **1회** 발화(`coins`/`buff`/`max_hp` 일치, 부상 `50→75` 증가분만 회복), `SAVE_FAILED` 시 `changed` **0회**·`_inn_buff`·코인·HP 완전 롤백 확인 | 없음 / 신규 Finding 없음 |
| **`DBG-F071`** *(Re-audit #1)* | `fields.gd:1007` 하드코딩 슬롯 목록으로 `IMP-F031` R2 슬롯 5 고사목 431그루 충돌체 탈락 및 `_theme_setpieces()` 비산림 그루터기/이끼 바위 잔존 · `Minor` | **`Resolved`** | `game/scripts/world/fields.gd:177, 797-805, 820-825, 882-894, 968, 1018`, `game/tests/world_test.gd` | `game/tests/world_test.gd` (**210,770 checks**, 0 fail) + `game/tests/world_traversal_test.gd` (102 checks) + `#106` R0~R5 `slug`·충돌체 프로브 | 비산림 슬롯 7 `rocks(1.10)`으로 `solids=0` 정렬 + `1018`행 `not shapes[variation].solids.is_empty()` 통일 + `_theme_setpieces()` 바이옴 분기 적용. 실측(72개/지역): R0/R3 `stump=6, moss=5`; R1/R4/R5 **`stump=0, moss=0, biome_rocks=11`**; R2 **`stump=0, moss=0, dead=6, biome_rocks=5`**, R2 슬롯 5 `dead_tree(0.62)`(394본) `BOUNDS` 내 표본 **`20/20` 충돌체 실재**, 전 6지역 스폰(`2,495~2,603`)·충돌체(`1,734~3,878`) 안정 유지 | 없음 / 신규 Finding 없음 |
| **`DBG-F072`** *(Re-audit #1)* | `tests/village_interiors.gd:159, 182-190` 여관 모달 키보드 포커스 체인 단언이 `InnBuff_breeze` 구매 후 비활성화로 6/6 조합 전부 무음 스킵됨 · `Minor` | **`Resolved`** | `tests/village_interiors.gd:245-273` | `tests/village_interiors.gd` (**343 checks**, 0 fail) + `#109` `FOCUS_NONE` 음의 주입 탐지 프로브 | 3해상도(`800×600`/`1280×720`/`1920×1080`) × 2배율(`1.0`/`1.5`) 포커스 체인 검사를 `InnBuff_breeze` 구매(`283`행) 이전으로 이동 + `not disabled` 명시 단언(`265`행) + `focus_cur == last_btn`(`271`행) + `check(focus_chain_tested == 6)`(`273`행) 강제. `#109` 음의 주입(`FOCUS_NONE`)에서 **`normal_reach=true, broken_reach=false`** 실패 탐지 실증 완료 | 없음 / 신규 Finding 없음 |

### 4.2 Phase 3 Re-audit #1 신규 Pass 2 Finding (1건 — 비차단 `Info` Observation)

#### [DBG-F073] 아치 교량 난간 바깥쪽 램프 모서리(`0.65m×0.20m`) `bridge_height_at()`(`|dz| <= 1.90`) vs 물리 상판(`half_z = 1.70`) 폭 차이 관찰

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 야외 마을 아치 교량 보행 고도 공식(`game/scripts/world/village_layout.gd:143-155`) ↔ 물리 상판 메시 폭(`game/scripts/world/village.gd:83-98`) 경계 정합
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 비차단 참고)*
- **Summary**: `DBG-F066` 시정으로 양 교량 주 보행면(`|dz| <= 1.70`)과 난간(`|dx| <= 3.20`)의 물리·고도 오차가 `0.0011m`(`< 0.03m`) 이내로 완전히 정렬되었으나, 난간 바깥쪽 램프 끝단 모서리(`|dx| ∈ (3.20, 3.85]`, `|dz| ∈ (1.70, 1.90]`, `0.65m×0.20m` 구간)에서는 `bridge_height_at()`의 판정 폭(`1.90m`)이 `ConcavePolygonShape3D` 상판 반폭(`half_z = 1.70m`)보다 `0.20m` 넓어 `ground_at()`과 물리 레이 높이 사이에 최대 `0.1438m` 차이가 발생한다.
- **Evidence**:
  - `game/scripts/world/village_layout.gd:149`: `if adx > 3.85 or adz > 1.90: continue`
  - `game/scripts/world/village.gd:87`: `var half_z := 1.70` (`ConcavePolygonShape3D` 24세그먼트 상판 생성 반폭)
  - `#106` 독립 Re-audit #1 프로브 실측: 교량 주 보행면 75점(`dz ∈ [-1.4..1.4]`) `max_deck_err = 0.0011m`, `max_glb_err = 0.0000m`, `move_and_slide()` 양방향 횡단 `peak_y = 0.592m`, 램프 측면 진입(`+Z → 0`, `dx = -3.70..-3.30`) 실 `CharacterBody3D` **4/4 끼임 0건**; 반면 난간 외곽 띠(`|dx| ∈ (3.20, 3.85]`, `|dz| ∈ (1.70, 1.90]`)에서 `|ground_at() - ray_y|` 최대 **`0.1438m`** 관측.
- **Expected**: 향후 `ground_at()` 쿼리를 이펙트 접지·장식 배치·AI 경로에 직접 활용할 때 교량 전 영역(램프 끝단 모서리 포함)에서 `bridge_height_at()`의 `|dz|` 범위와 `village.gd` 물리 상판 `half_z`가 일치하면 불필요한 경계 높이 편차를 원천 차단할 수 있다.
- **Actual**: `bridge_height_at()`는 `|dz| <= 1.90`까지 램프 높이를 반환하지만 물리 상판 콜라이더는 `half_z = 1.70`까지 생성되어 난간 바깥쪽 `0.65m×0.20m` 모서리에서 최대 `0.1438m` 차이가 존재한다.
- **Impact**: **현 런타임 플레이 영향 없음(비차단)**. 실 플레이어 이동은 물리 `CharacterBody3D.move_and_slide()` 기반이며 측면 램프 진입 실측 4/4 끼임 0건이고, 마을 6개 도로·19개 앵커·NPC 모두 해당 외곽 띠를 경유하지 않는다. 다만 향후 Phase 4~6에서 `ground_at()` 기반 이펙트/그림자/데칼을 교량 램프 끝단 모서리에 배치할 경우 미세 부유(`<= 0.14m`) 가능성이 있다.
- **Suggested Fix**: 추후 마을 지형/폴리시 작업 시 `game/scripts/world/village_layout.gd:149`의 `adz > 1.90`을 `adz > 1.70`(또는 `village.gd:87` `half_z`와 공유 상수)으로 통일하거나, 램프 끝단 모서리(`adx > 3.20`)만 `adz <= 1.70`으로 제한해 물리 상판 폭과 1:1 정렬한다.
- **Re-audit Method**: 상수 통일 시 `bridge_main`/`bridge_north`의 `|dx| ∈ [3.20, 3.85] × |dz| ∈ [1.70, 1.95]` 격자에서 `|world.ground_at() - ray_y| < 0.03m` 및 `game/tests/world_test.gd` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#106`(`world-terrain`) 발굴, `#109`(`p1-verifier`) 교차 확인. 게이트 미차단 `Info` Observation(Section 8.2 등재).

---

## 5. Pass 3 — Security & Packaging Review

직전 9차 감사의 Pass 3 Finding **2건(`SEC-F011`, `SEC-F012`)** 모두 **`Resolved`**로 검증되었으며, `DBG-F067` 테스트 훅 비노출·`DBG-F070` 엄격 타입/롤백·Save Schema v4 무변경·수정 테스트 5종 비약화 점검까지 **신규 Pass 3 결함 0건**으로 통과했습니다.

### 5.1 Pass 3 Findings Re-audit #1 추적표 (`SEC-F011` ~ `SEC-F012`, 2/2 `Resolved`)

| Original Finding ID (Re-audit #1) | 원제 (9차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`SEC-F011`** *(Re-audit #1)* | `session.gd:446, 570-581` `store`/`withdraw` 액션의 `service_at("chest")` 격리 가드 누락 — 여관 등 타 실내·야외에서 창고 원격 입출고 가능 · `Minor` | **`Resolved`** | `game/scripts/session.gd:448-449`, `game/tests/session_test.gd:214`, `game/tests/appraisal_test.gd:96` | `game/tests/session_test.gd` (1,536 checks) + `game/tests/appraisal_test.gd` (37 checks) + `tests/village_interiors.gd` (343 checks) + `tests/ui_workshop_review.gd` (43 checks) + `#103`/`#109` 독립 보안 프로브 | `if action in ["store","withdraw"] and service_query.is_valid() and not service_at("chest"): return _fail("UNAVAILABLE")` 추가. 실측: 야외 마을·`inn` 실내 `store`/`withdraw` 거부(`false`), `chest` 실내 `anchors.chest` 정상 허용(`true`). `shop`/`elder`/`inn`/`chest` 독립 실내 4대 서비스 경계 완전 대칭 달성 | 없음 / 신규 Finding 없음 |
| **`SEC-F012`** *(Re-audit #1)* | `tests/packaged_glyphs.gd:23` 정적 `checked_refs` 핀 목록에 Phase 3 신규 `inn`/`door` 미등록 (`scripts/build.py` 동적 56종 스모크는 정상) · `Info` | **`Resolved`** | `tests/packaged_glyphs.gd:23` | `python scripts/build.py --target windows --output <TEMP> --test --smoke` + `#104` 56종 SVG 로드 프로브 | `tests/packaged_glyphs.gd:23` `var checked_refs := {"pin": true, "inn": true, "door": true}` 등록 확인; Windows 패키지 스모크 **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`** 및 `SEC_F012_SVGS total=56 fail=0` 통과 | 없음 *(기존 `export_presets.cfg` `*.blend` 필터는 `SEC-F007` Phase 6 유보 유지)* / 신규 Finding 없음 |

### 5.2 Pass 3 비회귀 · 보안 경계 · 테스트 신뢰도 교차 검증 요약

1. **`DBG-F067` 테스트 훅 비노출 (`SEC-002` 검증, `#103`)**: `game/scripts/main.gd:45-46`에 추가된 `_fade_override` 및 `_force_interior_build_fail`는 `main.gd` 내부 멤버 변수 전용이며, `game/` 전역 검색 결과 CLI 인자·환경변수·`settings.cfg`·`hud.command`·`session.act`·`ProjectSettings` 어디에도 노출되지 않아 배포 빌드에서 외부 악용 경로가 없음을 확인했습니다.
2. **`DBG-F070` 엄격 입력 검증 및 롤백 (`SEC-002`/`DBG-001`, `#103`·`#109`)**: `game/scripts/session.gd:464-468`에서 `raw_buff is String` 엄격 검사를 적용해 `StringName(&"focus")`·정수(`123`)·`null`을 모두 거부하며, `733-744`행에서 `_commit(next)` 실패(`SAVE_FAILED`) 시 `_inn_buff`·코인·HP를 완전 롤백하고 `changed`를 0회 발화함을 확인했습니다.
3. **Save Schema v4 무변경 및 런타임 격리 (`#103`·`#106`·`#109`)**: `git diff HEAD -- game/scripts/slot_store.gd` **0줄**, 디스크 저장 파일 `schema == 4`, `routes.size() == 30`, `inn_buff` 키 미혼입을 확인했습니다. 또한 `inn` 내부 `buy`/`set_difficulty`/`accept_quest` 차단, `chest` 내부 `inn_rest`/`inn_buff` 차단, `stamina` 필드 0 유지 및 귀환 시 해제, 필드 0 `SEC-F006` 원격 `waypoint_travel` 차단 및 지도 `map_waypoint_travel` 정상 동작 모두 비회귀를 확인했습니다.
4. **수정 테스트 5종 단언 강도 · 비약화 감사 (`#103`·`#109`)**:
   - `game/tests/session_test.gd:214` 및 `game/tests/appraisal_test.gd:96`: `git diff` 결과 각각 정확히 1줄(`session.service_query = func(): return {"id":"chest"}`)만 추가되었으며, 직전 테스트(`traveler` `210`행 / `field_merchant` `86-88`행)에 잔류하던 구형 `service_query` 스텁을 `SEC-F011` 도입에 맞춰 창고 테스트 직전 `"chest"`로 정렬한 것으로 기존 단언 강도 100% 유지(테스트 약화 0건)를 확인했습니다.
   - `tests/village_interiors.gd`(306→**343 checks**), `game/tests/world_test.gd`(210,219→**210,770 checks**), `tests/packaged_glyphs.gd`(`pin`/`inn`/`door` 정적 핀 확장): 모두 False-Green 없이 단언 강도가 실질적으로 강화되었으며, 특히 `DBG-F072`는 `FOCUS_NONE` 음의 주입 시 실패 탐지(`normal_reach=true, broken_reach=false`)를 실증했습니다.
- **Pass 3 Re-audit #1 신규 발견**: **0건**.

---

## 6. Cross-Pass Conflicts

직전 9차 감사의 활성 Cross-Pass Conflicts **2건(`XPF-F011`, `XPF-F012`) 모두 `Resolved`**로 해소되었으며, **10차 Re-audit #1 활성 Cross-Pass Conflicts는 0건**입니다.

### 6.1 기존 Cross-Pass Conflicts Re-audit #1 해소 근거표 (`2/2 Resolved`)

| Original XPF ID (Re-audit #1) | 원제 (9차) · 연계 Findings | 9차 상태 | Re-audit #1 상태 | 해소 근거 (`#103`, `#104`, `#106`, `#109`) |
| --- | --- | :---: | :---: | --- |
| **`XPF-F011`** *(Re-audit #1)* | `96×80m` 수레마을 시각/레이아웃 완료 주장 vs 아치 교량 보행·물리 누락(`DBG-F066`) 및 도로망 건물/우물 관통(`IMP-F038`) · 연계: `DBG-F066`, `IMP-F038`, `DBG-F069`, `IMP-F041` | `Hold` (`Major`) | **`Resolved`** | `DBG-F066`(양 교량 75점 레이 vs `ground_at()` `max_err=0.0011m < 0.03m`, 난간 `4/4` 차단, 실 `move_and_slide()` 횡단 `peak_y=0.592m`, 실내 `0.0000m`), `IMP-F038`(6도로 `0.5m` 캡슐 스윕 로터리 외 차단 `0건`, `well_min_dist=3.353m`, 19개 앵커 전원 통과), `DBG-F069`(개울 침엽수 `0그루`, `conifer=41`/`fence=4`/`lantern=8` 실충돌), `IMP-F041`(문 아이콘 4종·실내 헤드룸 `+1.61m`·개울 `z=-78..+78` 연장) 4건 전원 `Resolved` 및 시각 재캡처 3종 교차 육안 확인으로 Pass 1/Pass 2 충돌 완전 해소 |
| **`XPF-F012`** *(Re-audit #1)* | 실내 전환·격리·306 checks 통과 주장 vs GPU `0.12s` 페이드 데드락(`DBG-F067`)·창고 원격 입출고(`SEC-F011`)·헤드리스/포커스 검증 공백(`DBG-F072`) · 연계: `DBG-F067`, `SEC-F011`, `DBG-F070`, `DBG-F072` | `Hold` (`Major`) | **`Resolved`** | `DBG-F067`(`dur=0.12` 상태머신 `MOUSE_FILTER_STOP`·`hud.transitioning`·`player` 3종 동결·`TWEEN_PAUSE_PROCESS`·공통 정리 헬퍼·훅 비노출, 44 checks 프로브 + `village_interiors.gd` 343 checks 통과), `SEC-F011`(`store`/`withdraw` `service_at("chest")` 격리·수정 테스트 비약화), `DBG-F070`(`is String` 엄격 검증·단일 `changed` 발화·롤백), `DBG-F072`(여관 포커스 체인 `6/6` 실실행·`FOCUS_NONE` 음의 주입 실패 탐지) 4건 전원 `Resolved`로 Pass 1/Pass 2/Pass 3 충돌 완전 해소 |

- **10차 Re-audit #1 활성 Cross-Pass Conflicts**: **0건**.

---

## 7. Required Fixes Before PASS

### Phase 3 `PASS` 차단 필수 수정 항목: **0건**

- 직전 `docs/audit/audit_report_9.md` Section 7의 **P0 차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`) + 활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`)**은 물론, **P1 권장 `Minor` 10건(`SEC-F011`, `DBG-F068`~`072`, `IMP-F039`~`042`)과 `SEC-F012`(`Info`)**까지 16/16건 전원 시정·재감사 완료(`Resolved`)되었습니다.
- 신규 발굴된 `Critical`, `Major`, `Minor`, `Security`, `Cross-Pass` 결함 역시 **0건**이므로 Phase 3 `PASS` 및 Phase 4 진입을 차단하는 필수 수정 항목은 **0건**입니다.

---

## 8. Accepted Risks / Observations

### 8.1 Phase 3 Re-audit #1 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Phase 3 비차단 `Observations` (`Info` 2건 — 게이트 미차단 참고 항목)

아래 2건은 현 Phase 3 런타임·물리·배포 패키지 무결성에 결함이 없음(`Verified`)을 실측으로 확인했으나, 향후 유지보수·폴리시 차원에서 참고할 비차단 **`Info` Observation**입니다(`audit_report_9.md`의 `SEC-F012`는 10차에서 `Resolved` 전환 완료).

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F043`** *(유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원**(`town_aps=5, int_aps=7, bad=0`) `Idle` `LOOP_LINEAR` 정상 재생 유지(`village.gd:58-60` 런타임 패치). 향후 직접 인스턴스화 경로 회귀 예방을 위해 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |
| **`DBG-F073`** *(10차 신규)* | 10차 (Phase 3 Re-audit #1) | Pass 2 | `Info` / `Verified` *(Observation)* | `game/scripts/world/village_layout.gd:149`, `game/scripts/world/village.gd:87` | 아치 교량 난간 바깥쪽 램프 끝단 모서리(`|dx| ∈ (3.20, 3.85]`, `|dz| ∈ (1.70, 1.90]`, `0.65m×0.20m`)에서 `bridge_height_at()`(`|dz| <= 1.90`) vs 물리 상판(`half_z = 1.70`) 최대 `0.1438m` 차 관측. 실 `move_and_slide()` 4/4 끼임 0건·도로/앵커 미경유로 라이브 영향 없음; 향후 지형 폴리시 시 상수 통일 참고 |

### 8.3 장기 유보 항목 현황 (`Deferred to Later Phase` — 5건 + `DBG-F064` Phase 6 부분 유지)

아래 항목은 위험 수용(`Accepted Risk`)이 아니라 후속 Phase(Phase 4 / Phase 6)의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** 항목입니다.

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F037`** | 7~8차 | `Info` | **Phase 4** | `tasks/volume_up_060.md:142, 162, 189` | 2/3 조기 해소 완료(`minimap.gd` `_world_id`, `fog_of_war.gd` `max_alpha` 클램프). 잔여 1건 `world.gd:413-428` `set_active_waypoints()` 24m FoW 개방은 **Phase 4 Save Schema v5** 연결 시 통합 검증 |
| **`IMP-F032`** | 5~8차 | `Info` | **Phase 4** | `tasks/volume_up_060.md:142`, `spec.md:8`, `designs.md:8`, `DESIGN_DECISIONS.md:14` | Phase 1~3 웨이포인트 원정 단위 비영속 운영 유지; **Phase 4 Save Schema v5** 영구 저장(`waypoints`, `fog_of_war`, `inn_buff`) 단일 승격 시 통합 검증 |
| **`DBG-F064`** *(Phase 6 부분)* | 7~9차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189, 212-214, 248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드는 **`Resolved`** 완료; **Phase 6** 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78, 143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — **Phase 6** 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77, 143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(v0.6.0 최종 릴리스 전 필수 재측정) |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8, 24` | 현시점 `game/` `.blend` 0건 및 56종 SVG `0 failures` 유지; **Phase 6** `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`, `IMP-F027` Notes)은 `docs/audit/audit_report_4.md`~`9.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Needs Spec Clarification

### 활성 `Needs Spec Clarification` 항목: **0건**

- Phase 3의 모든 요구사항·수치·보안 경계·실내 전환 및 지도/여관 UX 계약이 `spec.md:7`, `designs.md:10`, `tasks/volume_up_060.md:265-294`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`와 실제 코드·테스트 간에 1:1로 동기화되어 기획 질의가 필요한 불명확 항목은 **0건**입니다.

---

## 10. Re-audit Checklist

### 10.1 `docs/audit/audit_report_9.md` Section 10.1 P0 차단 `Major` 3건 + `XPF` 2건 완료 대조표 (전수 완료)

- [x] **`DBG-F066` 해소 확인 (`XPF-F011`)**: `bridge_main` `(29.32, 3.50)` 및 `bridge_north` `(25.90, -14.00)` 75점 하향 레이캐스트와 `world.ground_at()`이 `village_bridge.glb` 시각 상판 상단과 **`max_deck_err=0.0011m` (`#109` `0.0009m < 0.03m`)**, `max_glb_err=0.0000m`로 일치하고, 양측 목조 난간 측면 레이캐스트 **`4/4` 차단**, 실 `CharacterBody3D.move_and_slide()` 양방향 횡단 **`peak_y=0.592m`** 및 측면 램프 진입 4/4 끼임 0건, 실내 8곳 `ground_at() == 0.0000m` 유지 확인 (`game/tests/world_test.gd` **210,770 checks**).
- [x] **`IMP-F038` 해소 확인 (`XPF-F011`)**: `VillageLayout.roads()` 6개 도로 전 구간 `0.5m` 3D 플레이어 캡슐(`r=0.34, h=1.52`) 스윕에서 중앙 분수대 로터리 외 차단 지점 **`0건`**(`well_on_r3 == false`, `well_min_dist=3.353m >= 2.5m`, 19개 앵커 전원 통과) 및 `art/review/map_town.png`·`v060_phase3_village_overview.png` 재캡처 육안 확인 완료.
- [x] **`DBG-F067` 해소 확인 (`XPF-F012`)**: `main.gd` `_fade_override = 0.12` 상태머신 회귀(`tests/village_interiors.gd` **343 checks** + `#103`/`#109` 독립 프로브)에서 (1) 전환 중 `MOUSE_FILTER_STOP` + `hud.transitioning`으로 `Quickpause`/`open_panel` 차단, (2) `player` 물리·입력 3종 동결 및 `tw_in` 후 2차 `interrupt_action()`, (3) 양 트윈 `TWEEN_PAUSE_PROCESS`로 `paused=true` 비동결 완주, (4) `_force_interior_build_fail`·`shutting_down`·`_leave_for_title()` 경로 `_fade_rect.color.a == 0.0`·`MOUSE_FILTER_IGNORE`·`transitioning == false`·생존 시 `player` 복원 확인 및 테스트 훅 외부 비노출 확인 완료.

### 10.2 `docs/audit/audit_report_9.md` Section 10.2 P1 권장 `Minor` 10건 + `SEC-F012` 완료 대조표 (전수 완료)

- [x] **`SEC-F011` (`XPF-F012`)**: 야외 마을 및 `inn` 실내에서 `store`/`withdraw` 거부(`UNAVAILABLE`), `chest` 실내 `anchors.chest` 정상 허용, `tests/village_interiors.gd`(343)·`tests/ui_workshop_review.gd`(43)·`game/tests/session_test.gd`(1,536)·`game/tests/appraisal_test.gd`(37) 비약화 통과 확인.
- [x] **`DBG-F068`**: `hud.map_filters` OFF 강제 및 필드→마을→여관→필드 왕복에서 야외 마을(`town_pts=10/10, town_lbls=6/6`)·`interior:inn`(`inn_pts=2/2`) 100% 표시 및 필드 재진입 시 필터 상태 보존 확인.
- [x] **`DBG-F069` (`XPF-F011`)**: 야외 마을 침엽수 41그루 중 `conifers_in_brook == 0`(최소 개울 여백 `2.32m`) 및 `conifer=41, fence=4, lantern=8` 충돌체 실충돌(`4/4`, `8/8`), 도로·문·서비스 무간섭 확인.
- [x] **`DBG-F070` (`XPF-F012`)**: `stamina` 구매 시 `session.changed` 발화 **1회**(`coins`/`buff`/`max_hp` 일치), `SAVE_FAILED` 시 `changed` 0회·`_inn_buff` 완전 롤백, `StringName(&"focus")`/`123`/`null` 거부 확인.
- [x] **`DBG-F071`**: `fields.gd:1018` `not shapes[variation].solids.is_empty()` 통일(R2 슬롯 5 고사목 표본 `20/20` 충돌체 복구), 비산림 `setpiece_props` `stump=0, moss=0`, `world_test.gd`(210,770)·`world_traversal_test.gd`(102) 통과 확인.
- [x] **`DBG-F072` (`XPF-F012`)**: `tests/village_interiors.gd:245-273` 여관 모달 키보드 포커스 체인 `6/6` 조합 실제 실행(`focus_chain_tested == 6`, `+37 checks` 중 포함) 및 `FOCUS_NONE` 음의 주입 시 실패 탐지(`normal_reach=true, broken_reach=false`) 실증 완료.
- [x] **`IMP-F039`**: `hud.open_panel("inn")` 좌하단 황동 프레임 `inn.svg`(`Portraitinn`) + `inn_greeting` 툴팁 배치, 타 6모달 회귀 0건, `v060_phase3_inn_ui.png` 재캡처 육안 확인 완료.
- [x] **`IMP-F040`**: 3해상도×3배율×줌 1/2/3x + `440×430` 마을 축척 막대 `min_town_px=44.25 >= 42.0`, `max_err=0.000%`, 실내 8/8 `has_way == false`·`"탐방로"` 0건 확인 완료.
- [x] **`IMP-F041` (`XPF-F011`)**: `map_town.png` 4대 핵심 시설(`door_shop`/`inn`/`elder`/`chest`) 전용 아이콘 구분, `v060_phase3_interiors.png` 상단 헤드룸(`+1.61m`) 확보, `v060_phase3_village_overview.png` `VillageBrook` `z=-78..+78` 연장 자연 마감 재캡처 육안 확인 완료.
- [x] **`IMP-F042`**: `spec.md:7`, `designs.md:10`, `tasks/volume_up_060.md:265-294` Phase 3 확정 계약·수치·UX·보안 경계 백필 100% 일치 확인 완료.
- [x] **`SEC-F012`**: `tests/packaged_glyphs.gd:23` `checked_refs`에 `"inn"`, `"door"` 추가 및 56종 SVG `0 failures` 확인 완료.

### 10.3 `docs/audit/audit_report_9.md` Section 10.3 공식 빌드 · QA · 스모크 · Save v4 · 시각 · XPF 최종 게이트 (전수 완료)

- [x] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`**(`639.374s`), 공식 QA **42/42 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**, Windows 패키지 기동·마법사 생성·이어하기 PASS (`<TEMP>` 자동 삭제 확인).
- [x] `git diff HEAD -- game/scripts/slot_store.gd` **0줄** (Save Schema v4 무변경 유지) 및 유휴 단독 `FOG_BENCH` **`inc_p95=0.028ms < 0.5ms`**, **`full_p95=0.644ms < 2.0ms`** 무회귀 확인.
- [x] Forward+ Vulkan 시각 재캡처 4종 육안 검수 완료: `art/review/v060_phase3_village_overview.png`, `art/review/v060_phase3_interiors.png`, `art/review/v060_phase3_inn_ui.png`, `art/review/map_town.png`.
- [x] `XPF-F011`, `XPF-F012` **2/2 `Resolved`** 전환 및 활성 Cross-Pass Conflicts **0건**.

### 10.4 Phase 4 착수 전 권장 회귀 체크 및 Phase 4/6 이월 추적 체크리스트

- [ ] **Phase 4 착수 시 Save Schema v5 단일 승격 통합 (`IMP-F037` 잔여 1건 · `IMP-F032`)**: `game/scripts/slot_store.gd` v4→v5 단일 마이그레이션 설계 시 `waypoints`, `fog_of_war`, `inn_buff` 영구 저장 계약 및 `world.gd:413-428` `set_active_waypoints()` 24m FoW 개방을 함께 반영·검증.
- [ ] **Phase 4 착수 시 여관 버프 프레임워크 확장 비회귀**: Phase 3 여관 버프 3종(`stamina`/`focus`/`breeze`) 및 상태이상·소모품·스킬 21종 연동 시 `session.gd` `is String` 엄격 검증·원자적 `changed.emit()` 1회·`SAVE_FAILED` 롤백 및 `chest`/`inn` 실내 서비스 격리(`SEC-F011`) 불변식 유지 확인.
- [ ] *(선택 비차단 참고)* **`IMP-F043` / `DBG-F073`**: 에셋 리임포트 시 7종 NPC `.glb.import` `Idle` `loop_mode = 1` 정비 및 마을 지형 폴리시 시 `village_layout.gd:149` `adz <= 1.90` ↔ `village.gd:87` `half_z = 1.70` 상수 통일 검토.
- [ ] **Phase 6 최종 릴리스 (`DBG-F064` Phase 6 부분 · `DBG-F054` · `DBG-F036` · `SEC-F007`)**: 콜드 베이크 사전 구움·MultiMesh/GLB 최적화, 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크(`p95 ≤ 16.7ms`), `export_presets.cfg` `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 검증.

---

## 11. Final Decision

### Final Decision: **`PASS`**

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 모든 게이트 조건 충족 근거)

1. **`audit_report_9.md` 시정 대상 16/16 (100%) `Resolved` 및 활성 충돌 0건**: Phase 3 `HOLD` 사유였던 P0 차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`), 활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`), P1 권장 `Minor` 10건(`SEC-F011`, `DBG-F068`~`072`, `IMP-F039`~`042`), 그리고 선택 `Info` 항목 `SEC-F012`까지 전수 시정이 코드·회귀 테스트 강화·독립 정량 프로브·재촬영 시각 캡처 4종으로 교차 입증되었습니다.
2. **공식 빌드 · 42/42 QA · Windows 56-SVG 스모크 · 성능 · Save v4 무결성**: 단일 공식 명령 `python scripts/build.py --target windows --output <TEMP> --test --smoke`가 `rc=0`(`639.374s`)으로 완료되었고, 공식 QA **42/42 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, **`PACKED_GLYPHS windows 56 loaded, 0 failures; isolated resource root`**, Windows 패키지 기동·마법사 생성·이어하기 스모크, 유휴 단독 `FOG_BENCH` (`inc_p95=0.028ms`, `full_p95=0.644ms`), Save Schema v4 무변경(`slot_store.gd` 0줄 diff) 및 수정 테스트 5종 비약화가 모두 확인되었습니다.
3. **Section 9 게이트 차단 항목 0건**: `Critical` **0**, `Major` **0**, 미해결 `Minor` **0**, `Needs Spec Clarification` **0**, Security 차단 **0**, 활성 Cross-Pass Conflicts **0**이며, 비차단 `Info` Observation 2건(`IMP-F043` 유지 + `DBG-F073` 신규)만 Section 8.2에 투명하게 기록되었습니다.

#### Remaining Non-blocking Observations & Later-Phase Risks

- **비차단 `Info` Observations 2건 (Section 8.2)**: `IMP-F043`(7종 NPC `.glb.import` 원시 `Idle` `loop_mode`, 실배치 12/12는 런타임 정상), `DBG-F073`(아치 교량 난간 바깥쪽 `0.65m×0.20m` 램프 모서리 `ground_at()`↔물리 레이 차, 실 `move_and_slide()` 4/4 끼임 0건).
- **장기 이월 항목 (Section 8.3)**: Phase 4(`IMP-F037` 잔여 1건 `set_active_waypoints()` 24m FoW 개방, `IMP-F032` Save Schema v5 영구 저장 통합) 및 Phase 6(`DBG-F064` 콜드 베이크, `DBG-F054`, `DBG-F036` 120초 GPU `p95 ≤ 16.7ms`, `SEC-F007`)은 각 Phase 게이트에서 추적·검증합니다.

#### Phase 4 Entry Approval

- **Phase 4 진입 승인**: v0.6.0 Phase 3(야외 `96×80m` 수레마을·아치 교량 2개·독립 실내 8곳·`0.12s` 페이드 전환 상태머신·여관 숙박/버프 3종·평면도/미니맵 통합·신규 21종 GLB·56종 SVG·Save Schema v4 보존)의 모든 품질·물리·보안·시각·문서 게이트가 **`PASS`**로 마감되었으므로 **Phase 4(아이템·소모품·스킬 21종·상태이상·Save Schema v5 단일 승격)** 착수를 승인합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 3 Re-audit #1에서 직전 9차 감사(`docs/audit/audit_report_9.md`)의 차단 `Major` 3건(`DBG-F066`, `IMP-F038`, `DBG-F067`), 활성 Cross-Pass Conflicts 2건(`XPF-F011`, `XPF-F012`), 권장 `Minor` 10건(`SEC-F011`, `DBG-F068`~`072`, `IMP-F039`~`042`), `SEC-F012` 전수(**16/16**)가 **`Resolved`**로 확인되었고, 공식 42/42 QA(`world_test` 210,770 · `village_interiors` 343 · `audit_regression_test` 99), Windows 56-SVG 패키지 스모크, 유휴 `FOG_BENCH` (`inc_p95=0.028ms`, `full_p95=0.644ms`), Save Schema v4 무변경(`slot_store.gd` 0줄 diff), Forward+ Vulkan 시각 재캡처 4종 육안 검수까지 모두 통과해 **최종 판정 `PASS` — Phase 4 진입 승인**으로 마감했습니다.

아래 프롬프트를 사용해 `docs/audit/audit_report_10.md`의 Phase 3 `PASS` 확정 결과 및 Phase 4 연계 유의사항을 프로젝트 기준 문서·실제 코드와 대조한 뒤 Phase 4 구현을 진행해 주세요.

```text
docs/audit/audit_report_10.md의 v0.6.0 Phase 3 Re-audit #1 최종 감사 결과(최종 판정: PASS, 9차 Needs Fix 13/13 + SEC-F012 + XPF 2/2 = 16/16 전원 Resolved, 공식 QA 42/42 PASS 및 Windows 56-SVG 패키지 스모크 PASS, 유휴 FOG_BENCH inc_p95=0.028ms / full_p95=0.644ms, Save Schema v4 slot_store.gd 0줄 diff 보존, Phase 4 진입 승인)를 읽으세요.
본 보고서의 Phase 4 연계 사항과 비차단 참고 항목을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, DESIGN_DECISIONS.md, IMPLEMENTATION_SUMMARY.md) 및 실제 코드와 대조한 뒤, Phase 4(아이템·소모품·스킬 21종·상태이상·Save Schema v5 단일 승격) 구현 시 아래 사항을 반영·유지해 주세요.

1. Save Schema v4 → v5 단일 승격 연계 (IMP-F037 잔여 1건 · IMP-F032):
   - game/scripts/slot_store.gd를 v5로 단일 승격할 때 Phase 1~3 이월 대상(waypoints, fog_of_war, inn_buff)과 Phase 4 신규 영속 데이터(소모품·스킬·상태이상 등)의 저장/복원·구 v4 마이그레이션·롤백 계약을 함께 설계하고 기준 문서(spec.md, DESIGN_DECISIONS.md, tasks/volume_up_060.md)를 먼저 갱신하세요.
   - game/scripts/world.gd:413-428 set_active_waypoints()에서 활성 표석 복원 시 각 표석 위치에 fog.reveal_circle(wp.pos, 24.0)을 연동하고 회귀 테스트로 고정하세요.

2. Phase 3 확정 보안·상태머신 불변식 비회귀 유지:
   - game/scripts/session.gd의 실내 서비스 격리(SEC-F011 store/withdraw service_at("chest"), inn_rest/inn_buff service_at("inn")), 엄격 타입 검증(is String), 단일 원자적 changed.emit() 및 SAVE_FAILED 롤백(DBG-F070) 패턴을 Phase 4 소모품·버프·스킬 액션에도 일관 적용하세요.
   - game/scripts/main.gd의 실내 전환 상태머신(DBG-F067: MOUSE_FILTER_STOP, hud.transitioning, player 동결, TWEEN_PAUSE_PROCESS, _finish_interior_transition() 공통 정리)과 tests/village_interiors.gd(343 checks)·game/tests/world_test.gd(210,770 checks) 회귀가 깨지지 않도록 유지하세요.

3. 비차단 Info Observations 참고 (게이트 미차단, 선택 정리):
   - IMP-F043: 향후 NPC 에셋 리임포트 시 game/assets/models/village/npc_*.glb.import 원시 Idle loop_mode = 1 일괄 정비를 검토하세요(현재 실배치 12/12는 village.gd:58-60 런타임 패치로 정상).
   - DBG-F073: 향후 마을 지형 폴리시 시 game/scripts/world/village_layout.gd:149 bridge_height_at()의 |dz| <= 1.90과 game/scripts/world/village.gd:87 물리 상판 half_z = 1.70을 공유 상수로 통일하는 것을 검토하세요(현재 실 move_and_slide() 4/4 끼임 0건).

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. Phase 4 구현 완료 후 공식 빌드·전체 QA·Windows 패키지 스모크(python scripts/build.py --target windows --output <TEMP> --test --smoke, 실행 후 <TEMP> 삭제 및 dist/ 보존)와 관련 회귀 테스트를 실행하고 결과를 기록해 주세요.
```
