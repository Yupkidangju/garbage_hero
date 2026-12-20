# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 4 최종 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 4 최종 정밀 감사 + `audit_report_10.md` 연계 이월 3건 Re-audit** (11차 보고서, 아이템 135도안·고유효과 12종·지역 세트 6종·소모품 6종·공용 상태이상 6종+영약 3종·스킬 21종·4슬롯 `Q/E/R/T`·Save Schema v5 단일 승격·신규 45 GLB/PNG·79 SVG·9칸 전투바 전수 감사 및 Phase 5 진입 게이트 판정) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` `config/version="0.5.0"`) + 미커밋·미추적 작업본 (본 보고서 작성 직전 `git status --short` **715건**: 수정 추적 **78개** · 미추적 **637개**; 10차 457건 대비 수정 `+22` · 미추적 `+236`; 본 보고서 추가 후 716건) |
| **기준 문서** | `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `tasks/volume_up_060.md` (Section 3·8), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 44종 QA·Windows 79-SVG 패키지 스모크·유휴 단독 `FOG_BENCH`·독립 런타임 프로브 및 Forward+ Vulkan 시각 캡처 4종 직접 육안 검수) |
| **자산 실측** | `game/assets/models/` 전체 GLB **309종** (`items/` **135종** [신규 `item_090..134` 45/45 유효 glTF2·`.import` 완비], `field/` 55종, `village/` 40종 등), `game/assets/ui/items/item_000..134.png` **135종** (신규 45종 전원 `384×384` RGBA·테두리 절단 0·중복 0), `game/assets/ui/glyphs/*.svg` **79종** (기존 56 + 신규 23종, `.import` 79/79), `game/` 내 `.blend*` **0건** |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`381.186s`**(6분 21.2초), 공식 QA **44/44 PASS** (등록 43종 + `tests/benchmark_cancel.gd`, `0 failures`), `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`; Windows 패키지 `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,740,633` B), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 자동 삭제(`TEMP_CLEANED exists=False`), `dist/` 무변경 |
| **유휴 단독 `FOG_BENCH` 실측** | `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` → **`rc=0`**, 소요 **`0.298s`**, `33 checks, 0 failures`; **`inc_median_ms=0.025`, `inc_p95_ms=0.030 (< 0.5ms)`, `full_median_ms=0.656`, `full_p95_ms=0.715 (< 2.0ms)`** (빌드 게이트 중: `inc_med=0.023, inc_p95=0.037, full_med=0.564, full_p95=0.605`) |
| **연계 이월 3건 Re-audit** | **`IMP-F037`** → **`Resolved`** (완전 종결) · **`DBG-F073`** → **`Resolved`** (완전 종결) · **`IMP-F032`** → **`Partially Resolved`** (Save Schema v5 핵심 승격·보존·이관 완료, v5 `_read()` 엣지 6종 `SEC-F014` 및 기준 문서 동기화 `IMP-F052` 시정 시 완전 종결) |
| **Phase 4 신규 발견 집계** | Individual Findings **26건** (`Critical` **0** / **`Major` 15** / **`Minor` 11** / `Info` **0**; 전원 `Needs Fix`; `Needs Spec Clarification` **0** / `Accepted Risk` **0** / `Rejected as False Positive` **0**) + Cross-Pass Conflicts **4건** (`XPF-F013` ~ `XPF-F016`, 별도 집계, 전원 `Major` 활성 `Hold`) |
| **최종 판정 (Final Decision)** | **`HOLD`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 · `Repeated Failure Diagnosis` Section 17: **`Continue`** — Critical **0**, **Major 15**, Minor **11**, Security 차단 **1건** [`SEC-F013`], 활성 Cross-Pass Conflicts **4건** [`XPF-F013`~`XPF-F016`] 해소 및 **Phase 4 Re-audit #1 `PASS`** 획득 전까지 **Phase 5 진입 보류**) |

### 연계 이월 항목 3건 Re-audit 요약표 (`audit_report_10.md` 연계 · `AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID | 출처 회차 · 심각도 | Phase 4 Re-audit 상태 | 변경 파일 · 줄번호 | 검증 근거 | 잔여 연계 |
| --- | :---: | :---: | --- | --- | --- |
| **`IMP-F037`** *(Re-audit #2 — 잔여 1건)* | 7~8차 · `Info` | **`Resolved`** *(완전 종결)* | `game/scripts/world.gd:516-536`, `game/scripts/main.gd:201-209`, `game/tests/phase4_combat_test.gd:206-222` | `world.set_active_waypoints()`가 `default_active` 보존·`raw_id is String and allowed.has(raw_id)` 허용 필터·활성 표석별 `fog.reveal_circle(wp.pos, 24.0)` 연동; `main.gd:201-209` `set_fog_bytes()` 후 `set_active_waypoints()` 호출. 독립 프로브(`p4-verifier`·`#121`): `west_center=true`, `18m=true`, `32m/40m=false`, 타 지역 ID(`1:wp_west`)·정수(`12345`) 필터링 확인 | 없음 |
| **`DBG-F073`** *(Re-audit #1 — 선택 정리)* | 10차 · `Info` *(Obs)* | **`Resolved`** *(완전 종결)* | `game/scripts/world/village_layout.gd:143,152`, `game/scripts/world/village.gd:87`, `spec.md:7`, `game/tests/phase4_combat_test.gd:201-205` | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화로 `bridge_height_at()`와 `village_bridge()` 물리 상판 반폭 1:1 정렬. 독립 프로브(`p4-verifier`·`#120` 520샘플): 양 교량 외곽 모서리 `\|dx\|∈(3.20,3.85]×\|dz\|∈(1.70,1.95]` **`max_outer_corner=0.0000m`** (10차 `0.1438m` → `0.0000m`), 주 상판 **`max_inner=0.0010m < 0.03m`** 확인 | 없음 |
| **`IMP-F032`** *(Re-audit #1 — Schema v5)* | 5~8차 · `Info` | **`Partially Resolved`** *(핵심 이관 완료 · 엣지 보강 연계)* | `game/scripts/slot_store.gd:5,44,93-138,300-316`, `game/scripts/session.gd:34-125,204-235`, `game/data/potions.gd:54-106`, `game/data/progression.gd:127-156,358-473` | `SCHEMA=5`(`slot-v5-0/1.sav`), 구 `slot-*.sav`·`slot-v2..4-*.sav` 원본 바이트 100% 보존, `"legacy"`=`schema < 4` 전용(v4 `"ready"`), v1/v2/v3/v4(마을·필드)→v5 무손실 이관, `waypoints`/`fog_of_war`/`inn_buff`/`consumables`/4슬롯·15랭크/`design 0..134` 영구 저장 및 양 뱅크 손상 시 v4 부활 차단, 61/67 변조 폴백 통과. **잔여**: v5 `_read()` 6종 엣지 검증(`SEC-F014`) 및 `spec.md:185-196`/`volume_up_060.md:80-93` 문서 동기화(`IMP-F052`) 완료 시 완전 `Resolved` | **`SEC-F014`**, **`IMP-F052`** |

### Phase 4 신규 발견 Pass별 · 심각도별 집계 (Individual 26건 + Cross-Pass 4건)

| Audit Pass | Critical | Major | Minor | Info | 합계 | 주요 Status 분포 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **5** | **6** | 0 | **11** | `Needs Fix` 11 | `IMP-F044` ~ `IMP-F054` |
| Pass 2: Debug Review | 0 | **9** | **4** | 0 | **13** | `Needs Fix` 13 | `DBG-F074` ~ `DBG-F086` |
| Pass 3: Security & Packaging Review | 0 | **1** | **1** | 0 | **2** | `Needs Fix` 2 (보안 차단 1: `SEC-F013`) | `SEC-F013` ~ `SEC-F014` |
| **Phase 4 신규 Individual Findings 합계** | **0** | **15** | **11** | **0** | **26** | **전원 `Needs Fix` (26/26)** | **`IMP-F044`~`054`, `DBG-F074`~`086`, `SEC-F013`~`014`** |
| Cross-Pass Conflicts *(별도 집계)* | — | **4** | — | — | **4** | **활성 `Hold` 4건** (시정·재감사 필수) | `XPF-F013` ~ `XPF-F016` |

### Phase 4 신규 발견 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 기준, Individual 26건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Needs Fix` | **26** | **Major 15**, **Minor 11** | **Major (15)**: `IMP-F044`, `IMP-F045`, `IMP-F046`, `IMP-F047`, `IMP-F048`, `DBG-F074`, `DBG-F075`, `DBG-F076`, `DBG-F077`, `DBG-F078`, `DBG-F079`, `DBG-F080`, `DBG-F081`, `DBG-F082`, `SEC-F013` / **Minor (11)**: `IMP-F049`, `IMP-F050`, `IMP-F051`, `IMP-F052`, `IMP-F053`, `IMP-F054`, `DBG-F083`, `DBG-F084`, `DBG-F085`, `DBG-F086`, `SEC-F014` |
| `Verified` *(신규 Observation)* | **0** | — | 신규 0건 *(기존 비차단 `Info` Observation `IMP-F043` 유지; `DBG-F073`은 `Resolved` 전환 — Section 8.2 참조)* |
| `Needs Documentation Recovery` | **0** | — | 없음 *(문서 드리프트 `IMP-F052`는 확정 Phase 4 계약 대비 기준 문서 미갱신이므로 `Needs Fix` 분류)* |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(신규)* | **0** | — | 신규 0건 *(기존 Phase 6 장기 유보 4건 `DBG-F064`[콜드 베이크]·`DBG-F054`·`DBG-F036`·`SEC-F007` 유지 — Section 8.3 참조; 단 `DBG-F077` `runtime_benchmark.gd:51` 파손은 Phase 4 차단 `Major`)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `HOLD`는 차단 `Major` 15건 + Security 차단 `SEC-F013` + 활성 Cross-Pass Conflicts `XPF-F013`~`016` 4건에 근거)* |
| **Phase 4 신규 Individual Findings 합계** | **26** | **Critical 0 / Major 15 / Minor 11 / Info 0** | **전수 일치 (`11 + 13 + 2 = 26`, `5 + 9 + 1 = 15 Major`, `6 + 4 + 1 = 11 Minor`)** |
| *(별도 집계)* Cross-Pass Conflicts `Hold` | **4** | **Major 4** *(활성 차단)* | `XPF-F013`, `XPF-F014`, `XPF-F015`, `XPF-F016` |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 데이터 정의: JSON (`game/data/item_catalog.json`, 135도안), GDScript 데이터 모듈(`status_effects.gd`, `loot_rules.gd`, `potions.gd`, `progression.gd`, `combat_moves.gd`, `inn_rules.gd`, `region_contracts.gd`), 한국어 번역 리소스(`*.tres`)
  - 셰이더: Godot Shader Language (`game/scripts/world/{contact,landscape,painted,village_prop,water}.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py` 및 Phase 4 신규 아이템 45종 생성 파이프라인)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 4종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 4 실측)**:
  - 3D GLB 에셋: `game/assets/models/` 전체 **309종 GLB** (`items/` **135종** [신규 `item_090..134` 45/45 유효 glTF2·`.import` 완비], `field/` **55종**, `village/` **40종** 등), `game/` 내 `.blend*` 파일 **0건**.
  - 2D 아이템 아이콘: `game/assets/ui/items/item_000..134.png` **135종** (신규 45종 전원 `384×384` RGBA·테두리 절단 0·중복 0·`.import` 완비).
  - UI SVG 글리프: `game/assets/ui/glyphs/*.svg` 총 **79종 SVG** (기존 56종 + Phase 4 신규 23종 [스킬 12 + 소모품 5 + 상태 6], `.import` 79/79 완비, Windows 패키지 동적 스모크 `79 loaded, 0 failures`).
- **읽기 전용 무오염 준수**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`10.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제(`TEMP_CLEANED exists=False`)했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 4 감사 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md` | 10차 Phase 3 Re-audit #1 `PASS` 연계 이월 3건(`IMP-F037` 잔여 1건, `DBG-F073`, `IMP-F032`), 마지막 ID(`IMP-F043`, `DBG-F073`, `SEC-F012`, `XPF-F012`), 기존 비차단 Observation(`IMP-F043`) 및 Phase 6 장기 유보 4건 연속성 대조 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 8(`296-333`행) Phase 4 아키텍처·체크리스트·검증 결과 및 Section 3(`80-93`행) Save Schema v5 표 대조 — Section 3의 `inn_buff {}`·`consumables` 표기가 실제 v5 구현과 불일치 검출(**`IMP-F052`**) |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:7,13-14,179,185-196`·`designs.md:11,15,114` 대조 — `spec.md:179` 이동상인 `"12종"` 및 `185-196`행 §5 저장 표 `slot-v4` 잔존 검출(**`IMP-F052`**); `spec.md:14` 정예/보스 `3.0s` 기절 면역 및 `spec.md:13` 전투 중 귀환 두루마리 차단 계약 대조(**`IMP-F046`**, **`SEC-F013`**) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `DESIGN_DECISIONS.md:46`(정예/보스 3.0s 면역) vs `IMPLEMENTATION_SUMMARY.md:39`(중간보스/보스 3.0s 면역) 드리프트(**`IMP-F052`**) 및 `IMPLEMENTATION_SUMMARY.md:42` `packaged_glyphs.gd` 동기화 과장(**`IMP-F054`**) 검출 |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:60,62` SVG **79종**·공식 등록 QA **43종** + `benchmark_cancel.gd` = **44종**과 `scripts/build.py` 일치 확인; 단 `BUILD_GUIDE.md:27-37` `--benchmark` 경로가 `runtime_benchmark.gd:51` `== 90` 하드코딩으로 `exit 3` 파손 검출(**`DBG-F077`**) |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`), 3-Pass 감사·Cross-Pass 충돌 해결·Re-audit·Repeated Failure Diagnosis 규격(Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16, 17) 100% 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 및 4차 잔존 Minor 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~10.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 78개 · 미추적 637개 = 총 715건)

> 본 보고서(`docs/audit/audit_report_11.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 10차 감사(수정 56개 · 미추적 401개 = 457건) 대비 Phase 4 구현 및 10차 보고서 발행으로 **수정 `+22`개 · 미추적 `+236`개(`+258건`)**가 추가되어 총 **715건**입니다(본 보고서 작성 후 716건).

- **수정 파일 (78개 — 10차 56개 + Phase 4 추가 수정 22개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py` (공식 등록 QA 41→43종: `game/tests/phase4_combat_test.gd`·`tests/phase4_ui_input.gd` 추가, `+benchmark_cancel = 44종`)
  - **데이터 · 번역 (12 — 10차 대비 `+6`)**: `game/data/combat_moves.gd`, `game/data/hud_ko.tres`, `game/data/item_catalog.json`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/potion_ko.tres`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`, `game/data/session_ko.tres`
  - **게임 런타임 소스 (26 — 10차 대비 `+8`)**:
    - `game/scripts/` (19): `area_map.gd`, `enemy.gd`, `equipment.gd`, `guardian_poi.gd`, `hero_projectile.gd`, `hud.gd`, `hud_art.gd`, `hud_growth.gd`, `hud_potion.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, `main.gd`, `monster_attack.gd`, `player.gd`, `session.gd`, `slot_store.gd`, `world.gd`
    - `game/scripts/world/` (7): `collision_surface.gd`, `field_layout.gd`, `fields.gd`, `height.gd`, `scenery_mesh.gd`, `terrain.gd`, `village.gd`
  - **테스트 (27 — 10차 대비 `+8`)**:
    - `game/tests/` (18): `appraisal_test.gd`, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `equipment_test.gd`, `expansion_030_test.gd`, `expansion_session_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `potions_test.gd`, `progression_test.gd`, `quest_book_test.gd`, `save_guard_test.gd`, `session_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (9): `area_map.gd`, `field_services_input.gd`, `jobs_combat.gd`, `packaged_glyphs.gd`, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (6)**: `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`
- **신규 미추적 파일 (637개 — 10차 401개 + Phase 4 추가 236개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (6 — `+1`: `audit_report_10.md`)**: `docs/audit/audit_report_5.md` ~ `docs/audit/audit_report_10.md`
  - **Phase 2~4 신규 런타임 · 테스트 (19 — `+5`)**:
    - 데이터 (4): `game/data/inn_rules.gd(.uid)`, **`game/data/status_effects.gd(.uid)`**
    - 런타임 스크립트 (8): `game/scripts/minimap.gd(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/scripts/world/village_interior.gd(.uid)`, `game/scripts/world/village_layout.gd(.uid)`
    - 테스트 (7): `game/tests/fog_of_war_test.gd(.uid)`, **`game/tests/phase4_combat_test.gd(.uid)`**, `tests/minimap_fow.gd`, **`tests/phase4_ui_input.gd`**, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (13 — `+4`)**: Phase 1(3) + Phase 2(3) + Phase 3(3) + **Phase 4(4)** (`v060_phase4_skills_ui.png`, `v060_phase4_items_sets.png`, `v060_phase4_consumables_ui.png`, `v060_phase4_hud_combat.png`)
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/*.blend` (31), `art/blender/village_assets_v060.py` + `art/blender/village/*.blend` (21)
  - **게임 3D/2D 에셋 (544 — `+226`)**: `game/assets/models/field/` (186), `game/assets/models/village/` (126), **`game/assets/models/items/` (90: 신규 45 GLB + 45 `.import`)**, **`game/assets/ui/items/` (90: 신규 45 PNG + 45 `.import`)**, `game/assets/ui/glyphs/` (52: 신규 26 SVG + 26 `.import` [Phase 1 `pin` + Phase 3 `inn`/`door` + Phase 4 23종])
  - *(합계 검산: `1 + 6 + 19 + 13 + 54 + 544 = 637`; `78 + 637 = 715`)*
- **교차 점검한 무변경 핵심 파일 (벤치마크 · CI/CD · 배포 경계)**:
  - **`game/scripts/runtime_benchmark.gd`** (`51`행 `Loot.BLUEPRINTS.size() == 90` 구형 하드코딩 잔존 검출 → **`DBG-F077`**)
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 4 + 연계 이월 3건 전수 점검 케이스)

1. **아이템 135도안 · 고유효과 12종 · 지역 세트 6종 · 소모품 6종 · 벤치마크 (`p4-items` `#119` + `p4-verifier`)**:
   - `item_catalog.json` 135도안(`0..134`) 스키마·고유효과(`EFFECT_CAPS` 12종)·`Loot.REGIONAL_DESIGNS` 6지역 18~19종 로테이션·`IMP-F027` `% 5` 제거 및 G0~G6 능력치 전수 계산(`verify_items.py`): `set_swamp` 양손 활(`114`)+방패(`116`) 상호 배타 충돌(**`IMP-F044`**), 신발 `113/123/134` `modifiers.defense` 폭증 `63~73`(**`IMP-F045`**), 4/6 세트 직업 적성 불일치 및 고유효과 3종 캡 도달 불가(**`IMP-F049`**), 신규 무기 이중 승산 지역 DPS 역전 및 `GEAR_PROFILES` 0/16 누락(**`IMP-F050`**), `DELTA_CDR` 부호 역전(**`IMP-F048`**), `runtime_benchmark.gd:51` `== 90` `exit 3` 파손(**`DBG-F077`**) 발굴.
   - 소모품 6종 쿨다운·갱신·귀환 경로: `main.gd:_refresh()` `consumables` 미갱신 쿨다운 영구 동결(**`DBG-F074`**), `hud.gd:_wallet_stamp()` 모달 동결(**`DBG-F075`**), `return_scroll` 귀환 정리·단일 커밋 누락(**`DBG-F076`**), `return_scroll` 전투 중 Fail-Open 우회(**`SEC-F013`**), 마을 영약 출발 증발 및 중독 `hp_potion` 이중 감쇄·토스트 불일치(**`DBG-F085`**) 발굴.
2. **공용 상태이상 6종+영약 3종 · 스킬 21종 · 전투 통합 · `DBG-F073` (`p4-combat` `#120` + `p4-verifier`)**:
   - **`DBG-F073` Re-audit #1**: `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화 후 양 교량 520샘플 외곽 모서리 **`max_outer_corner=0.0000m`**·주 상판 `max_inner=0.0010m` 확인 → **`Resolved`**.
   - 상태이상·전투 통합 실측: 기절 정예 `3.0s` 면역 누락 및 보스/중간보스 활성 기절 중 재갱신 무한 스턴락(**`IMP-F046`**), 중독 `heal_mult=0.65` 적 치유사 `enemy.gd:741` 미연동(**`IMP-F047`**), 빙결(`chill`) 중 `enemy.update_cast(delta*0.75)` vs `monster_attack.gd:299` `age += delta` 텔레그래프 탈동기화(**`DBG-F078`**), 전방 방어형 9종 내부 DoT/반사 피해 64% 감쇄(**`DBG-F079`**), 플레이어 도트 사망/기절 중 콤보 오발(**`DBG-F080`**), `StatusEffects.tick()` 큰 `delta` 다중 초과 발화·`NaN`/`INF`/`shield(0)` 가드 부재(**`DBG-F083`**), `player.gd:1050` 비행 중 투사체 `chill` 누출(**`DBG-F084`**), `piercing_arrow`/`glacial_lance` 장비 `pierce` 무시·`ember` `area` 미연동(**`IMP-F050`**), 적 `shield`/`berserk` 미연결 및 7/21 스킬 무음 시전(**`IMP-F051`**) 발굴.
3. **Save Schema v5 · `IMP-F037`/`IMP-F032` · 보안 경계 · 키바인딩 · 문서 동기화 (`p4-save-sec` `#121` + `p4-verifier`)**:
   - **`IMP-F037` Re-audit #2**: `world.gd:516-536` `set_active_waypoints()` `default_active` 보존·허용 필터·`fog.reveal_circle(wp.pos, 24.0)` 및 `main.gd:201-209` 순서 확인 → **`Resolved`**.
   - **`IMP-F032` Re-audit #1**: Save Schema v5(`slot-v5-0/1.sav`), v1~v4 원본 바이트 보존, `"legacy"`=`schema < 4` 전용, v1~v4→v5 무손실 이관, 양 뱅크 손상 시 v4 부활 차단 확인; 67종 변조 경계 중 61/67 폴백 통과 및 6종 누수(`v5_schema_float`, `v5_24_routes_no_diff`, `cons_extra_key`, `StringName` 3종)+구 액션 3종 `str()` 캐스팅(**`SEC-F014`**)과 기준 문서/주석 드리프트 5개소(**`IMP-F052`**)를 분리해 **`Partially Resolved`** 판정.
   - `return_scroll` 실 `main.tscn` 보안 프로브: 표석·치유사·필드상인 근접 전투 중 및 `error_layer`/`combat_lock` Fail-Open 우회 실증(**`SEC-F013`**), `return_scroll` `rest` 미플러시·2중 커밋 실증(**`DBG-F076`**), `hud_settings.gd` 구 `interface.cfg` 마이그레이션 우선순위 역전 및 `physical_keycode`-전용 합성 Space 가드 우회(**`DBG-F086`**) 발굴.
4. **3탭 성장 UI · 스킬 트리 · 가방/상점 소모품 · 9칸 전투바 · 배지/배너 · 79-SVG · 45 GLB/PNG · 시각 캡처 4종 (`p4-ui-assets` `#123` + `p4-verifier`)**:
   - 자산 전수 검증: 신규 45 GLB 유효 glTF2·`.import` 45/45, 신규 45 PNG `384×384` RGBA 절단 0·중복 0, 79 SVG `.import` 79/79, `game/` `.blend*` 0건.
   - UI/HUD 9조합(3해상도×3배율) 실측 및 캡처 4종 직접 육안 검수: `_wallet_stamp()` 모달 동결·`close_panel()` 후 `I/K/M/Esc` 27px 겹침(**`DBG-F075`**), 9칸 전투바 불투명 쿨다운 박스 `cd∩Space=true` 9/9·`T`/`2` 아이콘 차폐·`800×600·150%` 라벨 절단(**`DBG-F081`**), 상태/영약 배지 단일 행 `4~5/9` 절단·축하 배너 모달/HUD 차폐·`GuardianPoi` 겹침(**`DBG-F082`**), `hp_potion` 슬롯 2/3 오표시·`DELTA_CDR` 역전(**`IMP-F048`**), 공용 12스킬 트리 선행선 관통/중첩·두루마리 `"병"`·상점 5종 구매불가 사유·`UseItem_*` 아이콘·4세트 툴팁 생략(**`IMP-F053`**), `packaged_glyphs.gd` `checked_refs` 신규 스킬 12종 누락·`control_glyph()` 비존재 SVG 6건·64px 업스케일 흐림·`Assign0..3` `clip_text` 누락(**`IMP-F054`**) 발굴.
5. **공식 빌드 · 44종 QA · Windows 79-SVG 스모크 · 유휴 `FOG_BENCH` · 테스트 품질 감사 (`p4-verifier`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 완주, 유휴 단독 `FOG_BENCH`, 기존 10종+신규 2종+보조 6종 테스트 단언 강도·False-Green 감사 및 4명 감사원 발견사항 전수 교차 재현(오탐 0건).

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 44종 · Windows 79-SVG 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `381.186s`(6분 21.2초), **44/44 QA PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`, `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,740,633` B), `<TEMP>` 자동 삭제 확인 |
| 유휴 단독 `FOG_BENCH` 실측 | `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 `0.298s`, `33 checks, 0 failures`; `inc_median_ms=0.025`, **`inc_p95_ms=0.030 (< 0.5ms)`**, `full_median_ms=0.656`, **`full_p95_ms=0.715 (< 2.0ms)`** |
| 아이템 135도안 · 세트 · 밸런스 · 소모품 · 벤치마크 감사 | Python `verify_items.py` + Godot `4.7.2 --headless` 독립 프로브 (`#119`, `p4-verifier`) | **PASS (`rc=0`)** | `IMP-F044`, `IMP-F045`, `IMP-F048`, `IMP-F049`, `IMP-F050`, `DBG-F074`, `DBG-F075`, `DBG-F076`, `DBG-F077`, `DBG-F085`, `SEC-F013` 정량 실증 |
| 상태이상 · 21스킬 · 적/플레이어 전투 · `DBG-F073` 감사 | Godot `4.7.2 --headless` 독립 전투·교량 프로브 520샘플 (`#120`, `p4-verifier`) | **PASS (`rc=0`)** | `DBG-F073` `Resolved`(`max_outer_corner=0.0000m`); `IMP-F046`, `IMP-F047`, `IMP-F051`, `DBG-F078`, `DBG-F079`, `DBG-F080`, `DBG-F083`, `DBG-F084` 정량 실증 |
| Save v5 · 67종 변조 · `IMP-F037`/`IMP-F032` · `return_scroll` · 키바인딩 감사 | Godot `4.7.2 --headless` Save/보안/키 마이그레이션 프로브 (`#121`, `p4-verifier` `task-60`) | **PASS (`rc=0`)** | `IMP-F037` `Resolved`, `IMP-F032` `Partially Resolved`(61/67 폴백); `SEC-F013`, `SEC-F014`, `DBG-F076`, `DBG-F086`, `IMP-F052` 정량 실증 |
| UI 9조합 · 45 GLB/PNG · 79 SVG · 시각 캡처 4종 감사 | Python 에셋/SVG 검사 + Godot `4.7.2 --headless` 9조합 UI DOM 프로브 + 캡처 4종 직접 열람 (`#123`, `p4-verifier`) | **PASS (`rc=0`)** | 309 GLB·135 PNG·79 SVG·`.blend*` 0건 확인; `DBG-F075`, `DBG-F081`, `DBG-F082`, `IMP-F048`, `IMP-F053`, `IMP-F054` 정량·육안 실증 |
| 테스트 품질 감사 · Git 인벤토리 검증 | 수정/신규 테스트 18종 감사 + `git status --short` / `git rev-parse --short HEAD` | **PASS (`rc=0`)** | 기존 단언 약화 0건, 신규 테스트 False-Green 3개소 식별, `HEAD=65052a4`, 수정 78 / 미추적 637 (`715`건); 실패 명령 **0건** |

### 1.6 44종 공식 QA 스위트 및 Windows 79-SVG 패키지 스모크 전수 결과표 (10차 42종 vs 11차 44종 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`381.186s`** (6분 21.2초, 10차 `639.374s` 대비 `-258.188s`) · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 10차 결과 (`audit_report_10`) | 11차 Phase 4 결과 (`audit_report_11`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks / 0 fail) | **PASS (1,536 checks / 0 fail)** | Save Schema v5 전환·기존 단언 강도 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks / 0 fail) | **PASS (81 checks / 0 fail)** | **`+10 checks`**: 21스킬·15랭크·4슬롯 도메인 확장 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks / 0 fail) | **PASS (67 checks / 0 fail)** | 소모품 6종·3단축슬롯 호환 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks / 0 fail) | **PASS (1,087 checks / 0 fail)** | **`+315 checks`**: 고유효과 12종·세트·135도안 확장 |
| 5 | `game/tests/quest_book_test.gd` | PASS (216 checks / 0 fail) | **PASS (221 checks / 0 fail)** | **`+5 checks`**: Phase 4 보상·의뢰 호환 유지 |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks / 0 fail) | **PASS (37 checks / 0 fail)** | 감정·창고 격리(`SEC-F011`) 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 5난이도·3프로필 타이틀 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks / 0 fail) | **PASS (115 checks / 0 fail)** | 구버전 v1→v5 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·장비 교체 회복 불변식 유지 |
| 10 | `game/tests/world_test.gd` | PASS (210,770 checks / 0 fail) | **PASS (210,770 checks / 0 fail)** | 수레마을·교량·필드 지형/충돌 무회귀 유지 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 checks / 0 fail) | **PASS (33 checks / 0 fail)** | 빌드 중 `inc_med=0.023/p95=0.037, full_med=0.564/p95=0.605`; **유휴 단독(`0.298s`) `inc_med=0.025/p95=0.030 (<0.5ms), full_med=0.656/p95=0.715 (<2.0ms)`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (57 checks / 0 fail) | **PASS (61 checks / 0 fail)** | **`+4 checks`**: v2/v4→v5 보존 검증 추가 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,189 checks / 0 fail) | **PASS (1,694 checks / 0 fail)** | **`+505 checks`**: 135도안·전 6지역 행상 로테이션(R5 포함) 강화 |
| 14 | `game/tests/content_030_test.gd` | PASS (324 checks / 0 fail) | **PASS (459 checks / 0 fail)** | **`+135 checks`**: 135도안 GLB/PNG 전수 확인 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 checks / 0 fail) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 checks / 0 fail) | **PASS (75 checks / 0 fail)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 checks / 0 fail) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 checks / 0 fail) | **PASS (102 checks / 0 fail)** | 6지역 WASD 횡단 무회귀 유지 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 checks / 0 fail) | **PASS (94,154 checks / 0 fail)** | `analytic_us=90242` → `lut_us=1448` (**~62.3배 가속**, 동치 유지) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 checks / 0 fail) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()`·카메라 모드 유지 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail / 78종 100공격) | **PASS (0 fail / 78종 100공격)** | 적 수변 속도·비관통·공격 검증 유지 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav` 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (99 checks / 0 fail) | **PASS (103 checks / 0 fail)** | **`+4 checks`**: 18액션·15스킬·v5 변조 회귀 확장 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav.tmp` 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs / 0 fail) | **PASS (12 pairs / 0 fail)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp / 0 fail) | **PASS (566 wp / 0 fail)** | 숲 양방향 왕복 주행 무회귀 유지 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0 fail) | **PASS (67 clicks / 0 fail)** | 4슬롯 성장 UI 실제 클릭 유지 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | 지도 필터·축척·실내 차트 유지 |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 (`rc=0, 0 errors`) |
| 31 | `tests/ui_030.gd` | PASS (25 checks / 0 fail) | **PASS (25 checks / 0 fail)** | 135도안 아이콘·상점·`24 clicks` 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 checks / 0 fail) | **PASS (73 checks / 0 fail)** | 공방 UI 기본 (`36 clicks`) 유지 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 checks / 0 fail) | **PASS (13 checks / 0 fail)** | 공방 UI 와이드 (`5 clicks`) 유지 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 checks / 0 fail) | **PASS (5 checks / 0 fail)** | HUD 힌트 안정성 (`8 clicks`) 유지 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 checks / 0 fail) | **PASS (43 checks / 0 fail)** | 공방 UI 검수 (`31 clicks`) 유지 |
| 36 | `tests/field_services_input.gd` | PASS (29 checks / 0 fail) | **PASS (29 checks / 0 fail)** | 현장 웨이포인트(`SEC-F006`, `10 clicks`) 유지 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 (`brace` 보호막 흡수+감쇄 포함) 유지 |
| 38 | `tests/potion_input.gd` | PASS (20 checks / 0 fail) | **PASS (20 checks / 0 fail)** | `KEY_4`/`KEY_5` 갱신·물약 입력 (`15 clicks`) 유지 |
| 39 | `tests/expedition_layout.gd` | PASS (1,169 checks / 0 fail) | **PASS (1,574 checks / 0 fail)** | **`+405 checks`**: 원정 HUD·9칸 전투바 레이아웃 확장 |
| 40 | `tests/minimap_fow.gd` | PASS (63 checks / 0 fail) | **PASS (63 checks / 0 fail)** | 미니맵·FoW·`KEY_N` 토글 무회귀 유지 |
| 41 | `tests/village_interiors.gd` | PASS (343 checks / 0 fail) | **PASS (343 checks / 0 fail)** | 실내 8곳·`0.12s` 페이드·여관·포커스 6/6 무회귀 유지 |
| 42 | `game/tests/phase4_combat_test.gd` *(신규)* | — *(Phase 4 신규)* | **PASS (110 checks / 0 fail)** | **주의: False-Green 3건** (`IMP-F044` 딕셔너리 직접 주입, `IMP-F046` 만료 후 재기절만 검사, `SEC-F013` 스텁 컨텍스트) |
| 43 | `tests/phase4_ui_input.gd` *(신규)* | — *(Phase 4 신규)* | **PASS (47 checks / 0 fail / 23 clicks)** | **주의: False-Green 1건** (`DBG-F075` 모달 DOM 대신 `game.snapshot`만 검사; 상점 물약·3×2 배지 겹침 미검증) |
| 44 | `tests/benchmark_cancel.gd` | PASS (`rc=6`, 41액터 10샘플) | **PASS (`rc=6`, 41액터 10샘플)** | **주의**: `exit 6` 일시정지 취소만 검증해 `runtime_benchmark.gd:51` `== 90` 파손(**`DBG-F077`**) 미탐 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 56 SVG) | **PASS (`rc=0`, 79 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,740,633` B), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS *(단, `checked_refs` 신규 스킬 12종 누락은 `IMP-F054` 참조)* |

### 1.7 테스트 품질 감사 (기존 10종 + 신규 2종 + 보조 6종)

- **기존 테스트 단언 약화**: **0건** — `equipment_test.gd`(+315), `item_expansion_test.gd`(+505, R5 로테이션 강화), `content_030_test.gd`(+135), `progression_test.gd`(+10), `potions_test.gd`, `session_test.gd`, `expansion_030_test.gd`(+4, v2/v4→v5 추가), `expansion_session_test.gd`, `audit_regression_test.gd`(+4, 15스킬·v5 변조 강화), `jobs_combat.gd`, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `save_guard_test.gd`, `ui_030.gd`, `expedition_layout.gd`(+405), `quest_book_test.gd`(+5), `benchmark_cancel.gd` 모두 기존 단언 강도를 유지하거나 강화했습니다.
- **신규 테스트 False-Green 및 검증 공백 (3개소 + 벤치마크 1개소)**:
  1. `game/tests/phase4_combat_test.gd:99-111`: `Equipment.equip()`/`Equipment.valid_slots()`를 거치지 않고 슬롯 딕셔너리에 직접 아이템 ID를 주입해 **`set_swamp` 양손 활(`114`)+방패(`116`) 동시 착용 불가(`IMP-F044`)를 은폐**.
  2. `game/tests/phase4_combat_test.gd:55-64, 164-168`: 기절 만료 후 재기절만 검사해 **활성 기절 중 재갱신 무한 스턴락 및 정예 `3.0s` 면역 누락(`IMP-F046`)을 미탐**, 스텁 `service_query`만 사용해 **실 `main.gd:_service_context()`의 `{}` 반환 Fail-Open 전투 탈출 우회(`SEC-F013`)를 미탐**.
  3. `tests/phase4_ui_input.gd:74-75`: `AssignItem_*` 클릭 후 실제 모달 UI 컨트롤(`text`/`disabled`/`ItemCount_*`)이 아닌 `game.snapshot`만 검증해 **`_wallet_stamp()` 모달 동결 및 `close_panel()` 후 `I/K/M/Esc` 27px 겹침(`DBG-F075`)을 은폐**.
  4. `tests/benchmark_cancel.gd`: 일시정지 취소(`rc=6`)만 검증해 **`runtime_benchmark.gd:51` `Loot.BLUEPRINTS.size() == 90`에 의한 완주 시 무조건 `exit 3` 실패(`DBG-F077`)를 미탐**.

### 1.8 Forward+ Vulkan 시각 캡처 4종 교차 육안 검수 요약 (`#123` + `p4-verifier` 직접 열람)

| 캡처 경로 | 검수 대상 | Phase 4 교차 육안 검수 소견 및 연계 Finding |
| --- | --- | --- |
| `art/review/v060_phase4_skills_ui.png` | 3탭 성장·직업 기술·`Q/E/R/T` | 3탭(`공용 기술`/`직업 기술`/`능력치 배분`)·직업 3노드·`Q/E/R/T`·3D 프리뷰 정상. **결함**: `레벨 14 · 레벨 업!` 축하 배너가 상단 모달 헤더를 가림(**`DBG-F082`**), 좌측 `SkillIllustration` 64px SVG(`svg/scale=1.0`)가 `146×196`으로 2.3× 업스케일돼 흐림(**`IMP-F054`**), 하단 설명문은 `ScrollContainer` 2행 스크롤 경계. |
| `art/review/v060_phase4_items_sets.png` | 4피스 `솔방울 순찰 세트`·장비 상세 | 4피스 3D 착용 외형·7부위·`ItemSetInfo`(`(2)`/`(4)`) 정상 표시. **결함**: `레벨 14 · 레벨 업!` 축하 배너가 `장착 장비 4/7` 탭 중앙을 직접 차폐(**`DBG-F082`**). |
| `art/review/v060_phase4_consumables_ui.png` | 상설 상인 소모품 6종 구매 | 신규 5종 황동 SVG·구매 정상. **결함**: `귀환 두루마리`가 `보유 1 / 20병`으로 표기되고 토스트 `"귀환 두루마리을(를) 구입했습니다."` 출력(**`IMP-F053`**). |
| `art/review/v060_phase4_hud_combat.png` | 필드 전투 HUD·보호막·상태 배지·9칸 전투바 | `161 (+29) / 161`·`[29]`/`[30s]` 배지·`I/K/M/Esc` 8px 이격·`Space` 회피 아이콘 분리 확인. **결함**: `T`(`9.8`)·`2`(`35.0`) 불투명 쿨다운 박스가 방패/영약 아이콘을 크게 가림(**`DBG-F081`**), 3px 보호막 바(`#6ed0d8`) 대비 약함. |

### 1.9 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, 신규 `.uid`·45 GLB/PNG·79 SVG 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제(`TEMP_CLEANED exists=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 4 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 4 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 5~6 미구현 기능**: 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·콜드 베이크 사전 구움·`export_presets.cfg` `*.blend` 필터·최종 문서 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, `DBG-F036`)와 연계 추적 — 단, 해당 게이트 진입 자체를 막는 `runtime_benchmark.gd:51` `== 90` 파손은 Phase 4 차단 `Major`(`DBG-F077`)로 즉시 시정 대상.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 중 프로젝트 소스·테스트·문서·설정·에셋을 일절 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `HOLD`** (`Repeated Failure Diagnosis`: **`Continue`**) — Phase 4에서 135도안(신규 45 GLB/PNG)·고유효과 12종·지역 세트 6종·소모품 6종·공용 상태이상 6종+영약 3종·21스킬·4슬롯 `Q/E/R/T`·Save Schema v5 단일 승격·79종 SVG의 기반 구조가 구축되었고, 연계 이월 **`IMP-F037`과 `DBG-F073`이 완전 `Resolved`**, 공식 빌드·QA **44/44 PASS**(`381.186s`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건), Windows 79-SVG 패키지 스모크(`250,740,633` B, `79 loaded, 0 failures`), 유휴 단독 `FOG_BENCH`(`inc_p95=0.030ms`, `full_p95=0.715ms`)를 통과했습니다.
- 그러나 4개 도메인 독립 프로브·실 `main.tscn` 보안/UI DOM 테스트·시각 캡처 4종 교차 육안 검수에서 **Phase 4 실플레이·전투·UX·보안·벤치마크를 직접 차단하는 `Major` 15건(Pass 1 `5` · Pass 2 `9` · Pass 3 `1`)과 활성 Cross-Pass Conflicts 4건(`XPF-F013`~`XPF-F016`)**, 그리고 **권장 `Minor` 11건**이 확인되어 **Phase 4 게이트 통과 및 Phase 5 진입을 보류(`HOLD`)**합니다.
- 모든 차단 원인은 기획 모호성(`Needs Spec Clarification: 0건`)이나 전면 재설계 사유가 아니라, ① 신규 테스트(`phase4_combat_test.gd`·`tests/phase4_ui_input.gd`)의 국소 False-Green과 ② 기존 공유 경계(`_service_context()`, `_wallet_stamp()`, `_refresh()`, `runtime_benchmark.gd`, `enemy.take_hit()`, `monster_attack.gd`)와의 Phase 4 통합 누락에 명확히 국한되므로 `AI_AUDIT_DOC_STANDARD.md` Section 17 진단 결과 **`Continue`**로 판정합니다.

### 2.1 연계 이월 3건 Re-audit 추적표 (`audit_report_10.md` 연계)

| # | Original Finding ID | 출처 회차 · 심각도 | Phase 4 Re-audit 상태 | 핵심 검증 근거 및 잔여 연계 |
| ---: | --- | :---: | :---: | --- |
| 1 | **`IMP-F037`** *(Re-audit #2)* | 7~8차 · `Info` | **`Resolved`** | `world.gd:516-536` `set_active_waypoints()` `default_active` 보존·허용 필터·`fog.reveal_circle(wp.pos, 24.0)` 및 `main.gd:201-209` 순서 확인(`west_center=true`, `18m=true`, `32m/40m=false`, 타 지역/정수 필터링) |
| 2 | **`DBG-F073`** *(Re-audit #1)* | 10차 · `Info` *(Obs)* | **`Resolved`** | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화; 양 교량 520샘플 외곽 모서리 **`max_outer_corner=0.0000m`** (10차 `0.1438m` → `0.0000m`), 주 상판 `max_inner=0.0010m < 0.03m` |
| 3 | **`IMP-F032`** *(Re-audit #1)* | 5~8차 · `Info` | **`Partially Resolved`** | Save Schema v5(`slot-v5-0/1.sav`)·v1~v4 원본 바이트 보존·`"legacy"`=`schema < 4` 전용·무손실 이관·61/67 변조 폴백 완료; 잔여 **`SEC-F014`**(v5 `_read()` 6종 엣지) + **`IMP-F052`**(기준 문서 동기화) 시정 시 완전 `Resolved` |

### 2.2 Phase 4 신규 Findings 26건 + Cross-Pass Conflicts 4건 전수 요약표

| Pass / 구분 | Critical | Major | Minor | Info | 합계 | Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 (Implementation) | 0 | **5** | **6** | 0 | **11** | Major: `IMP-F044`~`048` / Minor: `IMP-F049`~`054` |
| Pass 2 (Debug) | 0 | **9** | **4** | 0 | **13** | Major: `DBG-F074`~`082` / Minor: `DBG-F083`~`086` |
| Pass 3 (Security & Packaging) | 0 | **1** | **1** | 0 | **2** | Major: `SEC-F013` / Minor: `SEC-F014` |
| **Phase 4 신규 Individual 합계** | **0** | **15** | **11** | **0** | **26** | **전원 `Needs Fix` (26/26)** · `Needs Spec Clarification` **0** · 오탐 **0** |
| **Cross-Pass Conflicts (별도)** | — | **4** | — | — | **4** | `XPF-F013`, `XPF-F014`, `XPF-F015`, `XPF-F016` (전원 `Major`, `Hold`) |

### 2.3 Phase 4 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 빌드 · QA · 스모크** | **44/44 PASS** (`381.186s`, `rc=0`, `ERROR/SCRIPT ERROR/WARNING: 0`) | 등록 43종 + `benchmark_cancel.gd`; 단 신규 2종 False-Green 및 `runtime_benchmark.gd:51` `exit 3` 파손(`DBG-F077`) 별도 확인 |
| **Windows 배포 패키지** | **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`** | `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,740,633` B), 마법사 생성·이어하기 PASS (`checked_refs` 신규 스킬 12종 누락은 `IMP-F054`) |
| **`FOG_BENCH` 성능** | **유휴 단독(`0.298s`) `inc_p95=0.030ms (< 0.5ms)`, `full_p95=0.715ms (< 2.0ms)`** | 빌드 중 `inc_med=0.023/p95=0.037`, `full_med=0.564/p95=0.605`, 33 checks |
| **신규 자산 (45 GLB/PNG · 23 SVG)** | 전체 **309 GLB** (`items/` 135)·**135 PNG** (`384×384` RGBA 절단/중복 0)·**79 SVG**·`.blend*` **0건** | 자산 파이프라인 무결성 양호 (스킬 64px 업스케일 흐림·비존재 SVG 6건은 `IMP-F054`) |
| **Save Schema v5 이관 · 보안** | v1~v4 원본 바이트 보존·무손실 이관·61/67 변조 폴백 통과 | 차단 보안 결함 **`SEC-F013`**(`return_scroll` 전투 중 Fail-Open) 및 6종 엣지 **`SEC-F014`** 확인 |
| **시각 캡처 4종 육안 검수** | 3탭·4피스 3D 착용·황동 SVG·보호막 게이지 기본 구도 양호; 세부 결함 4건 검출 | `DBG-F081`(불투명 쿨다운 아이콘 차폐), `DBG-F082`(축하 배너 모달 헤더/탭 차폐), `IMP-F053`(두루마리 `"병"`), `IMP-F054`(64px 업스케일 흐림) |

---

## 3. Pass 1 — Implementation Review

### 3.1 연계 이월 Pass 1 Re-audit 추적표 (`IMP-F037`, `IMP-F032`)

| Original Finding ID | 출처 · 심각도 | Re-audit 상태 | 변경 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 및 잔여 연계 |
| --- | :---: | :---: | --- | --- | --- |
| **`IMP-F037`** *(Re-audit #2 — 잔여 1건)* | 7~8차 · `Info` | **`Resolved`** | `game/scripts/world.gd:516-536`, `game/scripts/main.gd:201-209`, `game/tests/phase4_combat_test.gd:206-222` | `game/tests/phase4_combat_test.gd` + `#121`/`p4-verifier` 독립 표석·FoW 프로브 | `world.set_active_waypoints()`가 `default_active` 보존, `raw_id is String and allowed.has(raw_id)` 허용 필터 적용, 활성 표석마다 `fog.reveal_circle(wp.pos, 24.0)` 호출; `main.gd:201-209`가 `set_fog_bytes()` 후 `set_active_waypoints()` 순서 준수. 실측: `west_center=true`, `18m=true`, `32m/40m=false`, 타 지역 ID(`1:wp_west`)·정수(`12345`) 필터링 확인. 잔여 없음 |
| **`IMP-F032`** *(Re-audit #1 — Schema v5)* | 5~8차 · `Info` | **`Partially Resolved`** | `game/scripts/slot_store.gd:5,44,93-138,300-316`, `game/scripts/session.gd:34-125,204-235`, `game/data/potions.gd:54-106`, `game/data/progression.gd:127-156,358-473` | `expansion_session_test.gd`(115), `expansion_030_test.gd`(61), `session_test.gd`(1,536), `audit_regression_test.gd`(103), `#121`/`p4-verifier` 67종 변조·이관 프로브 | `SCHEMA=5`(`slot-v5-0/1.sav`), 구 `slot-*.sav`·`slot-v2..4-*.sav` 원본 바이트 100% 보존, `"legacy"`=`schema < 4` 전용(v4 `"ready"`), v1~v4→v5 무손실 이관, `waypoints`/`fog_of_war`/`inn_buff`/`consumables`/4슬롯·15랭크/`design 0..134` 영구 저장 및 양 뱅크 손상 시 v4 부활 차단, 61/67 변조 폴백 통과. **잔여 연계**: **`SEC-F014`**(v5 `_read()` 6종 엣지) 및 **`IMP-F052`**(`spec.md:185-196`/`volume_up_060.md:80-93` 동기화) 해소 시 완전 `Resolved` |

### 3.2 Phase 4 신규 Pass 1 Findings (11건: Major 5 · Minor 6 — `IMP-F044` ~ `IMP-F054`)

#### [IMP-F044] `set_swamp`(물안개 포식 세트) 4세트 달성 불가 — 양손무기(`bow 114`) + 방패(`shield 116`) 상호 배타 충돌 및 `phase4_combat_test.gd:99-111` False-Green

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`, `TEST-001`
- **Area**: 장비 세트 구성(`game/data/loot_rules.gd:38,43,81-85`, `game/data/item_catalog.json:2692-2771`) ↔ 장착·저장 검증(`game/scripts/equipment.gd:241,264-271`) 및 세트 회귀 테스트(`game/tests/phase4_combat_test.gd:99-111`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 늪 지역 세트 `set_swamp`의 4피스에 양손무기인 활(`114`)과 방패(`116`)가 동시에 편성되어 있어 정상 장착(`Equipment.equip()`)과 세이브 검증(`valid_slots()`) 규칙상 4세트 달성이 영구 불가능하며, `phase4_combat_test.gd:99-111`은 딕셔너리 직접 주입으로 이를 우회해 허위 통과(False-Green)했다.
- **Evidence**:
  - `game/data/loot_rules.gd:38,43,81-85`: `set_swamp.pieces = [114, 115, 116, 117]` 중 `114`는 `"bow" ∈ TWO_HANDED`, `116`은 `"shield"`.
  - `game/data/item_catalog.json:2692-2771`: `114`~`117`의 `set_id`가 `"set_swamp"`로 지정됨.
  - `game/scripts/equipment.gd:241,264-271`: 양손무기 착용 시 방패가 자동 해제되거나 `TWO_HANDS_BUSY`로 차단되며 `valid_slots()`도 양손무기+방패 동시 장착을 거절.
  - `game/tests/phase4_combat_test.gd:99-111`: `Equipment.equip()`·`valid_slots()`를 호출하지 않고 슬롯 딕셔너리에 직접 주입해 테스트.
  - `#120` 독립 실측 및 `p4-verifier` `verify_items.py` 교차 확인: `SET_EQUIP set_swamp count=3 active4=false valid_after=true errors=["116:TWO_HANDS_BUSY"] manual_valid=false` (타 5세트 전원 `count=4 active4=true`).
- **Expected**: 6종 지역 세트 모두 정상 장착(`Equipment.equip()`)과 세이브 검증(`Equipment.valid_slots()`)을 통과해 2세트 및 4세트 보너스를 달성할 수 있어야 한다.
- **Actual**: 활(`114`)과 방패(`116`)는 동시 착용이 불가해 실플레이에서 `set_swamp`은 최대 `3/4`까지만 가능하고 4세트 보너스(`공격 +7 · 흡혈 +5% · 반사 +10%`)가 영구 도달 불가 상태다.
- **Impact**: Phase 4 핵심 콘텐츠인 6종 지역 세트 중 1종의 4세트 효과가 완전히 사문화되며, 회귀 테스트도 이를 탐지하지 못한다.
- **Suggested Fix**: `set_swamp.pieces`에서 방패 `116`을 늪 비충돌 부위(예: `119` 투구)로 교체해 `[114, 115, 119, 117]`로 정렬하고 `game/data/item_catalog.json`의 `set_id`를 동기화한다. 아울러 `game/tests/phase4_combat_test.gd:99-111`을 실제 `Equipment.equip()` 순차 호출 + `Equipment.valid_slots()` 검증 경로로 교체한다.
- **Re-audit Method**: 6세트 전부를 `Session.act("equip")`으로 순차 장착해 `Equipment.valid_slots(data) == true` 및 `active_4 == true`가 6/6 통과함을 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-IMP-01`), `#120` (`P4-COMBAT-IMP-03`), `p4-verifier` 3자 교차 확인. **`XPF-F014`** 연계.

#### [IMP-F045] 신규 신발 3종(`113`/`123`/`134`) `modifiers.defense` 공식 오용으로 방어력 `63~73`(신화 방패 3배) 폭증

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 아이템 능력치 생성 공식(`game/data/loot_rules.gd:209,213-218`) 및 아이템 카탈로그(`game/data/item_catalog.json`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `loot_rules.gd:213-218`에서 `boots`의 기본 `values`에 `"defense"` 키가 없어 `values.get("defense", power) * modifiers["defense"]`가 원본 `power` 100%에 직접 곱해지는데, 신규 신발 3종(`113`/`123`/`134`)에 구 신발 `67`(`0.10`)의 10배인 `0.98~1.06`을 입력해 단일 신발 방어력이 동등급 방패·갑옷의 약 3배(`63~73`)로 폭증했다.
- **Evidence**:
  - `game/data/loot_rules.gd:209,213-218`: `boots` 기본 `values`에 `"defense"` 키가 존재하지 않아 `modifiers["defense"]`가 `power` 원본값에 직접 승산됨.
  - `game/data/item_catalog.json`: 신규 신발 `113`(`defense: 0.98`), `123`(`defense: 1.04`), `134`(`defense: 1.06`) vs 기존 신발 `67`(`defense: 0.10`).
  - `p4-verifier` `verify_items.py` 실측: `67` G0 `1..1`/G6 `5..7` 대비 `113` G0 `9..13`/G6 `42..63`, `123` G0 `10..14`/G6 `47..70`, `134` G0 `10..15`/G6 `49..73` (방패 `power*0.34` G6 최대 `24`, 중갑 `power*0.22` G6 `17~28`의 약 3배; 단일 신발로 K=60 피해 54.9% 감쇄).
- **Expected**: 신발의 교차 방어력은 기존 `67`(`0.10`, G0 `1` / G6 `5~9`) 수준을 유지하며 동등급 방패·갑옷을 하회해야 한다.
- **Actual**: `113`/`123`/`134` 신발이 G0 `9~15`, G6 `42~73`의 방어력을 부여해 방어구 위계가 붕괴(`set_snow` 포함)되었다.
- **Impact**: 신발 1부위가 방패와 갑옷의 합산 방어력을 압도하는 심각한 전투 밸런스 붕괴를 초래한다.
- **Suggested Fix**: `game/data/item_catalog.json`의 `113`/`123`/`134` `modifiers.defense`를 `0.10`/`0.12`/`0.13` 수준으로 조정하고, `game/tests/item_expansion_test.gd`에 신발·장신구의 방어력이 동등급 방패 최대 방어력 이하임을 강제하는 회귀 단언을 추가한다.
- **Re-audit Method**: 135도안 G0~G6 전수 계산에서 `113`/`123`/`134`의 G6 방어력이 `5~9` 범위이며 동등급 방패·갑옷 이하임을 확인한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-IMP-02`), `p4-verifier` 교차 확인. **`XPF-F014`** 연계.

#### [IMP-F046] 기절(`stun`) 정예 `3.0s` 면역 누락 및 보스·중간보스 활성 기절 중 재갱신 무한 스턴락 우회

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 공용 상태이상 프레임워크(`game/data/status_effects.gd:27-59,87-92`) 및 적 적용 경로(`game/scripts/enemy.gd:62,68-74,93`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `enemy.gd:71`이 `StatusEffects.apply()`에 `is_elite`를 전달하지 않아 정예 몬스터의 `3.0s` 기절 면역이 완전히 누락되었고, `status_effects.gd:46`이 이미 기절 중인 대상에 `stun` 재호출 시 잔여 시간을 리셋해 `_stun_immune`이 만료 시점에만 부여되는 구조를 우회함으로써 보스·중간보스 무한 스턴락이 가능하다.
- **Evidence**:
  - `spec.md:14`, `DESIGN_DECISIONS.md:46`: "정예/보스 `3.0s` 면역으로 무한 기절 차단" 명시.
  - `game/scripts/enemy.gd:62,68-74,93`: `apply_status()` 호출 시 `is_elite` 플래그를 전달하지 않음.
  - `game/data/status_effects.gd:27-59,87-92`: `_stun_immune`이 기절 만료 시점에만 부여되며, 활성 기절 중 `map.has("stun")` 재호출 시 `46`행 `cur.remaining = maxf(cur.remaining, dur)`로 지속시간이 무한 리셋됨.
  - `game/tests/phase4_combat_test.gd:55-64`: 기절 만료 후 재기절만 검사해 활성 기절 중 재갱신과 정예 면역을 미탐(False-Green).
  - `#120` 독립 실측: `ELITE_STUN is_elite=true expired=["stun"] imm_after=0.00 immediate_restun=true`, `BOSS_STUNLOCK total_stunned=2.50s refreshes=10 still_stunned=true boss_imm=0.00`.
- **Expected**: 정예·중간보스·필드보스 모두 기절 상한(`1.2s`/`0.5s`/`0.35s`) 및 `3.0s` 면역이 적용되어야 하며, 활성 기절 중 재적중으로 상한을 초과해 무한 기절을 유지할 수 없어야 한다.
- **Actual**: 정예 몬스터에 `3.0s` 면역이 전혀 작동하지 않고, 보스·중간보스는 `0.35s`/`0.50s` 만료 전 기절 재적중(`shock_stomp`/`iron_cleave`/`stun_chance`) 시 `_stun_immune`에 진입하지 않은 채 영구 스턴락이 가능하다.
- **Impact**: 보스·중간보스·정예의 모든 패턴을 기절 연타로 전면 무력화하는 전투 악용이 가능하다.
- **Suggested Fix**: ① `StatusEffects.apply()`에 `is_elite: bool = false` 매개변수를 추가하고 `enemy.gd:71`에서 `is_elite`를 전달(`was_heavy := is_boss or is_mini or is_elite`), ② `kind == "stun"`이 이미 `map.has("stun")`이면 재갱신을 거부(`return false`)하거나 적용 즉시 면역을 예약해 1회 기절 최대 지속시간 상한을 강제한다.
- **Re-audit Method**: 정예 기절 만료 직후 `imm_after >= 2.9`·재기절 거부, 보스 `0.25s` 간격 10회 기절 주입 시 `<= 0.35s` 초과 불가·`3.0s` 면역 진입을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-IMP-01`), `p4-verifier` 교차 확인. **`XPF-F014`**·`IMP-F052` 연계.

#### [IMP-F047] 중독(`poison`) 치유 억제(`heal_mult=0.65`)가 적 치유사(`enemy.gd:741` `support("heal")`)에 미연동

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 적 지원 치유(`game/scripts/enemy.gd:732-743`) ↔ 상태이상 치유 배율(`game/data/status_effects.gd:155-156`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `StatusEffects.heal_mult()`(`0.65`)가 정의되고 스킬 설명이 중독의 치유 억제를 명시하나, 적 치유사(`enemy.gd:741` `support("heal")`)가 `StatusEffects.heal_mult(ally.statuses)`를 호출하지 않아 적 대상 치유 억제 효과가 실전투에서 완전 고아(orphan) 상태다.
- **Evidence**:
  - `game/data/progression_ko.tres:54`: `DESC_venom_dart` — `"중독으로 지속 피해를 주고 치유를 억제합니다"`.
  - `game/data/status_effects.gd:155-156`: 중독 시 `heal_mult = 0.65` 반환.
  - `game/scripts/enemy.gd:741`: `ally.hp = mini(ally.max_hp, ally.hp + maxi(2, roundi(ally.max_hp * .08)))`에 `StatusEffects.heal_mult(ally.statuses)` 미호출.
  - `#120` 독립 실측: `POISON_ENEMY_HEAL normal_ally_hp=5 poisoned_ally_hp=5 poisoned=true`.
- **Expected**: 중독 상태인 적이 적 치유사(`heal`/`*_heal`)의 회복을 받을 때 회복량이 `0.65×`로 억제되어야 한다.
- **Actual**: 중독된 적의 회복량이 비중독 적과 100% 동일하게 적용된다.
- **Impact**: `venom_dart`·`viper_shot`·`poison_chance`의 핵심 전술(적 치유 억제)이 실전투에서 전혀 작동하지 않는다.
- **Suggested Fix**: `game/scripts/enemy.gd:741`을 `ally.hp = mini(ally.max_hp, ally.hp + maxi(1, roundi(ally.max_hp * 0.08 * StatusEffects.heal_mult(ally.statuses))))`로 수정한다.
- **Re-audit Method**: 비중독/중독 적 아군 쌍에 `healer.support("heal")` 호출 시 중독 아군의 회복량이 `0.65×`로 억제됨을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-IMP-02`), `p4-verifier` 교차 확인. **`XPF-F016`** 연계.

#### [IMP-F048] 장비 비교 `DELTA_CDR` 부호 역전(`재사용 +8%` vs `재사용 -8%`) 및 `hp_potion` 단축슬롯 2/3 미지원·오표시(`단축 슬롯 · 1` 고정)

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 장비 비교 문자열(`game/data/session_ko.tres:336`, `game/scripts/equipment.gd:181`) 및 가방 물약 슬롯 UI(`game/scripts/hud_potion.gd:35-42`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 재사용 대기시간 감소(`cdr`) 장비 비교 시 배지·세트 표기(`"재사용 -8%"`)와 반대 부호인 `"재사용 +8%"`가 출력되고, 가방 물약 탭의 `hp_potion` 카드는 실제 단축슬롯 위치와 무관하게 슬롯 1(`use_potion`) 고정 표기 및 단일 토글(`AssignPotion`)만 제공해 스왑 시 잘못된 단축키를 표시한다.
- **Evidence**:
  - ① `game/data/session_ko.tres:336`(`"DELTA_CDR": "재사용 %+d%%"`) + `game/scripts/equipment.gd:181`(`roundi(diff * 100.0)`): `item_092`(`cdr=0.08`) 장착 비교 시 배지(`hud_ko.tres:41` `"재사용 -8%"`)·세트(`session_ko.tres:343` `"재사용 -8%"`)와 반대로 `"재사용 +8%"` 출력(`p4-verifier` `verify_items.py`·`#119`·`#123` 3자 확인).
  - ② `game/scripts/hud_potion.gd:35-42`: `S.binding("use_potion")`(슬롯 0) 고정 표기 및 `AssignPotion` 단일 토글만 제공 → `mp_potion`을 슬롯 1에 배정하면 `Potions.assign_slot()`(`potions.gd:141-145`)이 `hp_potion`을 슬롯 2(`KEY_2`)로 스왑하지만 UI는 `"단축 슬롯 · 1"`로 거짓 표시하며 `hp_potion`의 슬롯 2/3 직접 지정이 불가능.
- **Expected**: CDR 비교 부호가 배지/세트 표기와 일관되어야 하며, 소모품 6종 모두 단축슬롯 1~3 지정 및 실제 바인딩 키 안내가 정확해야 한다(`designs.md:11,15`).
- **Actual**: CDR 증가 장비 비교 시 재사용이 늘어나는 것처럼 오표시되고, `hp_potion`이 슬롯 2/3으로 스왑되면 잘못된 단축키(`1`)가 표시된다.
- **Impact**: 장비 비교 판단을 오도하고 전투 중 회복 물약 단축키를 오안내한다.
- **Suggested Fix**: ① `game/data/session_ko.tres:336`을 `"DELTA_CDR": "재사용감소 %+d%%"`(또는 `equipment.gd:181`에서 `cdr` 부호 반전해 `"재사용 -8%"`)로 통일한다. ② `game/scripts/hud_potion.gd:35-42`에서 `slots.find("hp_potion")`의 실제 바인딩 키를 표기하고 기존 `AssignPotion` 호환 ID를 유지하면서 슬롯 1~3 배정 버튼을 제공한다.
- **Re-audit Method**: `item_092` 비교 텍스트 부호 일관성 단언 및 `slots=["mp_potion","hp_potion",""]` 상태에서 가방 물약 탭 `"단축 슬롯 · 2"` 표기·슬롯 2/3 배정 동작을 검증한다.
- **Owner**: Coder
- **Notes**: `#123` (`P4-UI-IMP-01`), `#119` (`P4-ITEMS-IMP-04`/`DBG-05`), `p4-verifier` 교차 확인. **`XPF-F015`** 연계.

#### [IMP-F049] 4/6 지역 세트 무기–갑옷 직업 적성 불일치(`set_snow` 마법사 `-20%` 페널티 등) 및 고유효과 3종(`burn`/`poison`/`stun_chance`) 캡 도달 불가

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 지역 세트 설계(`game/data/item_catalog.json`, `game/data/loot_rules.gd:60-96`) ↔ 직업 적성 공식(`game/scripts/equipment.gd:11,129-136`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 6종 지역 세트 중 4종에서 세트 무기와 세트 갑옷의 직업 적성이 충돌해 마법사·궁수 전용 무페널티 4세트가 0종이며, `burn_chance`/`poison_chance`/`stun_chance` 3종 고유효과는 동일 부위(검·철퇴·양손무기+방패)에 편중되어 `EFFECT_CAPS` 상한에 이론적으로 도달할 수 없다.
- **Evidence**:
  - `p4-verifier` `verify_items.py` 및 `#119` 실측:
    - ① `set_desert`(창 `98`[전사] + 경갑 `99`[궁수]), `set_grave`(철퇴 `106`[전사] + 천옷 `107`[마법사]), `set_swamp`(활 `114` + 방패 `116`), `set_snow`(지팡이 `121`[마법사] + 중갑 `122`[전사] → 마법사 `magic_factor=0.80` `-20%`, 전사 `weapon_factor=0.75` `-25%`); 6세트 중 마법사·궁수 무페널티 4세트 0종.
    - ② `burn_chance`(캡 `45%`) 전 3종(`90/102/128`)이 검 → 이론 최대 `36%`; `poison_chance`(캡 `45%`) 4종이 양손무기+방패 `116` 공존 불가 → 이론 최대 `34%`; `stun_chance`(캡 `25%`) 전 3종(`103/106/132`)이 철퇴 → 이론 최대 `20%`.
- **Expected**: 각 지역 세트 4피스가 최소 1개 직업의 무기·갑옷 적성에 정합하고, `EFFECT_CAPS`가 유효 장비 조합으로 도달 가능하거나 문서·UI 상한과 정합해야 한다.
- **Actual**: 마법사·궁수가 페널티 없이 완성할 수 있는 4세트가 0종이며 3개 고유효과 캡이 도달 불가 상태다.
- **Impact**: 세트 착용 시 직업 화력 역전(`set_snow` 마법사 실효 화력 `-30.4%`)과 상한 수치 괴리가 발생한다.
- **Suggested Fix**: `122`(`set_snow` 갑옷)를 `cloth`로 조정하는 등 `set_desert`/`set_grave`/`set_swamp`/`set_snow` 무기·갑옷 클래스를 3직업 각 2세트 균형으로 정렬하고, 비무기 부위에 `burn`/`poison`/`stun_chance`를 분산하거나 캡 수치를 재조정한다.
- **Re-audit Method**: 6세트 각각에 `weapon_factor == 1.0` 및 직업 갑옷 페널티 없음(`>= 1.0`)을 만족하는 직업이 1개 이상임을 단언하고, 12종 고유효과 도달 가능 최대치를 검증한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-IMP-03`, `P4-ITEMS-IMP-04`), `p4-verifier` 교차 확인.

#### [IMP-F050] 신규 무기 16종 `BLUEPRINTS×modifiers` 이중 승산 지역 DPS 역전·`GEAR_PROFILES` 0/16 누락 및 `piercing_arrow`/`glacial_lance` 장비 `pierce` 무시·`ember` `area` 미연동

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`, `IMP-004`
- **Area**: 무기 밸런스(`game/data/loot_rules.gd:35-40,203-218`, `game/data/item_catalog.json`, `game/data/combat_moves.gd:40-64`) 및 투사체/범위 스킬(`game/scripts/player.gd:870,919,957,965`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 신규 무기 8종이 이중 승산으로 화산 구도안을 역전하고 신규 무기 16종 전원이 `GEAR_PROFILES`에 미등록이며, `player.gd:870`이 `piercing_arrow`/`glacial_lance`의 관통 수를 `2`로 하드코딩해 `pierce=3` 장비 착용 시 직업 스킬이 기본공격보다 관통력이 낮아지고 `ember` 폭발 반경도 장비 `area`를 무시한다.
- **Evidence**:
  - `p4-verifier` `verify_items.py`·`#119`·`#120` 실측:
    - ① 신규 무기 8종(`96,103,112,118,121,128,132,133`)이 실효 배수 `1.309~1.463`으로 구 `0..89` 최대 `1.300` 초과(R0 숲 지팡이 `96` `1.309`·R2 묘지 지팡이 `112` `1.379` > R5 화산 지팡이 `39`), 신규 16종 무기 `GEAR_PROFILES` `0/16` 등록.
    - ② `game/scripts/player.gd:870`(`var pierce := 2 if _move in ["piercing_arrow", "glacial_lance"] else int(_strike_effects.pierce)`)로 `pierce=3` 장비 착용 시 기본공격 `4/4` 적중 vs 직업 스킬 `3/4` 역전(`#120` `PIERCE_TEST`); `919`행 `deepest`에 `"glacial_lance"` 누락; `957,965`행 `ember` 폭발 반경 `2.5` 하드코딩(`area` 미반영).
- **Expected**: 지역 진행에 따른 점진적 무기 위력과 고유효과 트레이드오프가 유지되고, 장비 `pierce`/`area`가 직업 스킬에 역전 없이 반영되어야 한다.
- **Actual**: 초반 신규 도안이 화산 구도안을 역전하고, 관통 3 장비 시 `piercing_arrow`/`glacial_lance` 관통이 감소하며 `ember`가 `area` 보너스를 무시한다.
- **Impact**: 지역별 장비 성장 체감 및 관통/범위 빌드 시너지가 저하된다.
- **Suggested Fix**: 신규 무기 이중 승산 배수를 조정하고 필요 시 `GEAR_PROFILES`를 보강한다. `game/scripts/player.gd:870`을 `mini(3, 2 + int(_strike_effects.pierce))` 또는 `maxi(2, int(_strike_effects.pierce))`로 변경하고, `919`행에 `"glacial_lance"` 추가 및 `ember` 폭발 반경에 `2.5 * (1.0 + float(effects.get("area", 0.0)))`를 연동한다.
- **Re-audit Method**: 지역별 G4 무기 DPS 단조성 점검 및 `pierce=3` 장비 상태에서 `piercing_arrow`/`glacial_lance` 4열 적중(`4/4`)과 `ember` `area` 확장을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-IMP-05`), `#120` (`P4-COMBAT-IMP-04`), `p4-verifier` 교차 확인.

#### [IMP-F051] 적(`enemy.gd`·`monster_attack.gd`) 공용 상태이상 `shield`/`berserk` 피해 공식 미연결 및 신규 스킬 7종 시전 효과음 누락

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 적 전투 상태이상(`game/scripts/enemy.gd:745-757`, `game/scripts/monster_attack.gd:330`) 및 스킬 오디오 큐(`game/scripts/player.gd:681-686,912`, `game/scripts/main.gd:805-827`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 공용 6종 상태이상(`spec.md:14`) 중 `shield`/`berserk`가 적 피격·공격 공식에 미연결되어 있고, 21스킬 중 `brace`와 신규 원거리/직업 스킬 6종(총 7종)의 시전 효과음이 누락되어 무음으로 시전된다.
- **Evidence**:
  - ① `spec.md:14`(공용 6종 `player`·`enemy` 공유) 대비 `game/scripts/enemy.gd:745-757`에 `StatusEffects.absorb_shield()` 미호출, `game/scripts/monster_attack.gd:330` `owner_enemy.power`에 `StatusEffects.damage_mult(owner_enemy.statuses)` 미적용.
  - ② `game/scripts/player.gd:681-686`(`brace` `_emit_cue` 미호출), `game/scripts/main.gd:811-827`(`ember`/`glacial_lance`/`piercing_arrow`/`viper_shot`/`rain_of_scrap`/`venom_dart` 매치 누락 → `_: return`).
  - `#120` 실측: `SKILLS_AUDIO_CHECK total=21 silent=["brace"] unmapped={"venom_dart","ember","glacial_lance","piercing_arrow","viper_shot","rain_of_scrap"}`.
- **Expected**: 적에게 `shield`/`berserk` 적용 시 보호막 흡수·공격력 `+25%`가 작동해야 하며, 21스킬 전수 시전 시 유효한 효과음이 재생되어야 한다.
- **Actual**: 적 `shield`/`berserk`는 피해 공식과 분리되어 있고(Phase 5 정예/보스 착수 시 즉각 결함화), 7/21 스킬이 무음으로 시전된다.
- **Impact**: 신규 원거리/직업 스킬의 타격감·피드백이 저하되고 Phase 5 공용 상태이상 기반이 불완전해진다.
- **Suggested Fix**: `enemy.gd:take_hit()`에 `StatusEffects.absorb_shield(statuses, damage)`를, `monster_attack.gd:330`에 `StatusEffects.damage_mult(owner_enemy.statuses)`를 적용한다. `main.gd:823` 매치에 누락 6종 스킬을 추가하고 `player.gd:686` `brace`에 `_emit_cue("nova")`를 추가한다.
- **Re-audit Method**: 적 `shield`/`berserk` 단위 회귀 테스트 및 21스킬 효과음 매핑률 `21/21` 검증을 수행한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-IMP-05`, `P4-COMBAT-IMP-06`), `p4-verifier` 교차 확인.

#### [IMP-F052] 기준 문서·코드 주석 양방향 드리프트 (`spec.md` §4·§5 `12종`/`slot-v4` 잔존, `tasks/volume_up_060.md` §3 `inn_buff {}`, `IMPLEMENTATION_SUMMARY.md` 정예 면역 불일치, `inn_rules.gd:2` 구 주석)

- **Pass**:
  - Implementation
- **Pattern**: `IMP-004`, `DOC-001`
- **Area**: 기준 문서 3종(`spec.md:179,185-196`, `tasks/volume_up_060.md:80-93`, `IMPLEMENTATION_SUMMARY.md:39`) 및 코드 주석(`game/data/inn_rules.gd:2`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 4 구현 및 Save Schema v5 승격이 완료되었으나 최상위 기준 문서(`spec.md` §4·§5), 사전 설계 스키마 표(`tasks/volume_up_060.md` §3), 구현 요약(`IMPLEMENTATION_SUMMARY.md:39`), `inn_rules.gd:2` 주석에 구형 Phase 1~3 정보와 불일치 명세가 5개소 잔존한다.
- **Evidence**:
  - `p4-verifier`·`#119`·`#121` 직접 확인:
    1. `spec.md:179`: 이동상인 품목 수 `"12종"` 잔존(실제 `Loot.REGIONAL_DESIGNS[r].size() + 1` = `18~19종`).
    2. `spec.md:185-196`: §5 저장 표에 v5 필드(`waypoints`/`fog_of_war`/`inn_buff`/`consumables`/4슬롯 `loadout`) 누락 및 `196`행 `slot-v4-0.sav`, `slot-v4-1.sav` 잔존.
    3. `tasks/volume_up_060.md:80-93`: §3 스키마 표가 `inn_buff`를 `{kind, bonus...} (없으면 {})`로 표기(실제 `slot_store.gd:100-103`은 엄격 `String`), `consumables`도 실제 이중 호환 구조와 불일치.
    4. `spec.md:14`·`DESIGN_DECISIONS.md:46`("정예/보스 3.0s 면역") vs `IMPLEMENTATION_SUMMARY.md:39`("중간보스/보스 3.0s 면역") 불일치(`IMP-F046` 연동).
    5. `game/data/inn_rules.gd:2`: `(Phase 3: 런타임 세션 메모리 관리, Schema v4 보존)` 구 주석 잔존.
- **Expected**: 기준 문서와 코드 주석이 Save Schema v5 및 Phase 4 확정 구현과 양방향 100% 일치해야 한다.
- **Actual**: 상위 기준 문서(`spec.md` §4·§5)와 사전 설계 표·주석에 구형 스키마·품목 수·불일치 면역 범위가 잔존한다.
- **Impact**: Phase 5~6 구현 및 재감사 시 세이브 파일명·`inn_buff` 타입·이동상인 품목 수·정예 면역 기준에 혼선을 유발한다.
- **Suggested Fix**: `spec.md:179,185-196`의 v5 파일명·필드·이동상인 품목 수를 갱신하고, `tasks/volume_up_060.md:80-93`을 확정 v5 구조(`inn_buff: String`, `consumables` 이중 호환)로 동기화하며, `IMP-F046` 시정에 맞춰 `IMPLEMENTATION_SUMMARY.md:39`와 `game/data/inn_rules.gd:2` 주석을 정렬한다.
- **Re-audit Method**: 기준 문서 3종 및 `inn_rules.gd`에서 구 `slot-v4`/`Schema v4 보존`/`inn_buff.*\{\}`/`12종` 잔존 0건과 정예/보스 3.0s 면역 일치 여부를 대조한다.
- **Owner**: Coder
- **Notes**: `#121` (`P4-SAVE-IMP-01`), `#119` (`P4-ITEMS-IMP-05`), `p4-verifier` 교차 확인. **`IMP-F032` 완전 종결 연계**.

#### [IMP-F053] 12공용 스킬 트리(`SkillGraph`) 선행 연결선 `rush` 카드 관통·구간 중첩 및 소모품 5종 UI 세부 누락(`귀환 두루마리` `20병`·상점 5종 구매 불가 사유·`UseItem_*` 아이콘·4세트 툴팁 `(2)` 생략)

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`
- **Area**: 스킬 트리 렌더링(`game/data/progression.gd:25-38`, `game/scripts/hud_skill_graph.gd:60-79`), 소모품 UI(`game/scripts/hud_potion.gd:77,125-130`, `game/scripts/hud_style.gd:59`, `game/data/hud_ko.tres:395`), 세트 요약 툴팁(`game/scripts/hud_shell.gd:182`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 공용 12스킬 트리의 선행 연결선이 타 스킬 카드(`rush`)를 관통하고 수평 구간이 완전 중첩되며, 비-물약 소모품(`귀환 두루마리`)의 단위(`병`)·상점 신규 5종 구매 불가 사유 라벨·소모품별 사용 아이콘·4세트 툴팁의 2세트 요약이 누락되었다.
- **Evidence**:
  - `p4-verifier`·`#123` 코드 분석 및 `art/review/v060_phase4_consumables_ui.png` 직접 육안 확인:
    - ① `shock_stomp(3,0)→war_cry(3,2)` 수직선이 `(3,1)` `rush` 카드를 관통하며, `rush(3,1)→aegis_ward(1,2)`와 `volley(1,1)→frost_wave(2,2)`/`venom_dart(0,2)`가 동일 `mid_y` `[col1,col2]` 구간에서 완전 중첩됨.
    - ② `귀환 두루마리`가 `보유 1 / 20병`으로 표기됨(`hud_ko.tres:395` 단일 `potion_count` 공용) 및 `"귀환 두루마리을(를) 구입했습니다."` 출력.
    - ③ 상점 신규 5종 카드에 구매 불가 사유 라벨 누락(`hud_potion.gd:126-130` vs `:104-105`, `designs.md:15`).
    - ④ `hud_style.gd:59`가 `UseItem_*` 전체에 `"potion"` 아이콘을 일괄 적용; `hud_shell.gd:182`가 4세트 활성 시 `StatSet_*` 툴팁에서 `bonus2_text`를 생략.
- **Expected**: 스킬 트리 선행 연결선이 타 카드를 관통·중첩하지 않고, 비-물약 소모품 단위(`개`)·상점 6종 구매 불가 사유·소모품별 고유 문양·4세트 툴팁의 2+4세트 병기가 완비되어야 한다.
- **Actual**: 선행선 관통/중첩, 두루마리 `"병"` 표기, 상점 5종 비활성 사유 누락, 모든 사용 버튼 붉은 물약 아이콘 고정, 4세트 툴팁 2세트 효과 생략이 발생한다.
- **Impact**: 스킬 트리 가독성과 상점·가방·세트 UI의 완성도가 저하된다.
- **Suggested Fix**: `progression.gd:25-38` 노드 배치 조정 또는 `hud_skill_graph.gd:74-78` 부모별 레인 오프셋을 도입한다. `hud_ko.tres`에 `consumable_count` (`"보유 %d / %d개"`)를 추가하고, `hud_potion.gd:130`에 구매 불가 사유 라벨과 `hud_potion.gd:80` `use_btn.icon = S.glyph(str(entry.glyph))`를 반영하며, `hud_shell.gd:182`에서 2세트+4세트 툴팁을 결합한다.
- **Re-audit Method**: 공용 12스킬 트리 캡처·상점 코인 부족/만석 사유 라벨·두루마리 단위/아이콘 및 4세트 툴팁 결합을 테스트 및 재캡처로 검수한다.
- **Owner**: Coder
- **Notes**: `#123` (`P4-UI-IMP-02`, `P4-UI-IMP-03`), `p4-verifier` 육안·코드 교차 확인.

#### [IMP-F054] 79종 SVG 참조 정합성 미비 — `tests/packaged_glyphs.gd:23-25` `checked_refs` 신규 스킬 12종 누락, `hud_style.gd:52-64` 비존재 SVG 6건, `SkillIllustration` 64px 확대 흐림 및 `Assign0..3` `clip_text` 누락

- **Pass**:
  - Implementation
- **Pattern**: `IMP-001`, `IMP-004`
- **Area**: 패키징 글리프 핀(`tests/packaged_glyphs.gd:23-25`), UI 문양 매핑(`game/scripts/hud_style.gd:52-64`), 성장 상세/슬롯 UI(`game/scripts/hud_growth.gd:94-95,143-147`, `art/ui_workshop/build_glyphs.py:92`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 패키징 정적 핀 `checked_refs`에 신규 스킬 SVG 12종이 누락되었고(`IMPLEMENTATION_SUMMARY.md:42` 과장), `hud_style.gd:52-64`에 비존재 SVG 경로 6건이 남아 있으며, 성장 화면 `SkillIllustration`의 64px 업스케일 흐림과 `Assign0..3` `clip_text` 누락이 확인되었다.
- **Evidence**:
  - `p4-verifier`·`#123` 직접 확인:
    - ① `tests/packaged_glyphs.gd:23-25`에 Phase 4 신규 23종 중 소모품 5 + 상태 6 = 11종만 등록되고 신규 스킬 SVG 12종(`skill_ignite_slash`..`skill_rain_of_scrap`) 누락(`IMPLEMENTATION_SUMMARY.md:42` "동기화" 과장).
    - ② `game/scripts/hud_style.gd:52-64` `control_glyph()`가 `Tabappraise`/`Tabquests`/`Tabdifficulty`/`Navhealer`/`Navfield_merchant`/`Navwaypoint`에 비존재 SVG 경로를 반환(`null`).
    - ③ `art/review/v060_phase4_skills_ui.png`에서 64px SVG(`svg/scale=1.0`)가 `146×196`으로 2.3× 업스케일돼 흐리고, `game/scripts/hud_growth.gd:143-147` `Assign0..3` `name_label`에 `clip_text`/`OVERRUN_TRIM_ELLIPSIS` 누락.
- **Expected**: 신규 23종 SVG 전원이 `checked_refs` 핀에 등록되고, `control_glyph()`가 실존 SVG 100%를 매핑하며, 스킬 일러스트 선명도 및 슬롯 라벨 클리핑 가드가 확보되어야 한다.
- **Actual**: `checked_refs` 12종 누락, 비존재 SVG 6건, 64px 업스케일 흐림, `clip_text` 누락이 존재한다.
- **Impact**: 패키징 정적 핀의 사각지대가 생기고 일부 탭/내비게이션 아이콘 누락 및 성장 화면 시각 품질 저하를 야기한다.
- **Suggested Fix**: ① `tests/packaged_glyphs.gd:23-25`에 `skill_*` 12종을 추가한다. ② `game/scripts/hud_style.gd:52-64`의 6개 ID를 실존 문양(`search`/`elder`/`shield`/`heart`/`traveler`/`pin`)으로 매핑한다. ③ `game/scripts/hud_growth.gd:143`에 `clip_text = true` + `OVERRUN_TRIM_ELLIPSIS`를 추가하고 스킬 SVG `svg/scale=3.0` 상향을 검토한다.
- **Re-audit Method**: `tests/packaged_glyphs.gd` 79종 + 신규 23종 `checked_refs` 통과, `control_glyph()` 비존재 경로 0건, 성장 화면 재캡처 육안 검수를 확인한다.
- **Owner**: Coder
- **Notes**: `#123` (`P4-UI-IMP-04`), `p4-verifier` 교차 확인.

---

## 4. Pass 2 — Debug Review

### 4.1 연계 이월 Pass 2 Re-audit 추적표 (`DBG-F073`)

| Original Finding ID | 출처 · 심각도 | Re-audit 상태 | 변경 파일 · 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 및 잔여 리스크 |
| --- | :---: | :---: | --- | --- | --- |
| **`DBG-F073`** *(Re-audit #1 — 선택 정리)* | 10차 · `Info` *(Obs)* | **`Resolved`** *(완전 종결)* | `game/scripts/world/village_layout.gd:143,152`, `game/scripts/world/village.gd:87`, `spec.md:7`, `game/tests/phase4_combat_test.gd:201-205` | `game/tests/phase4_combat_test.gd` + `#120`/`p4-verifier` 양 교량 520샘플 정밀 레이 프로브 | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화로 `bridge_height_at()`와 `village_bridge()` 물리 상판 반폭을 1:1 정렬. 실측(520샘플): 양 교량 외곽 모서리 `\|dx\|∈(3.20,3.85]×\|dz\|∈(1.70,1.95]` **`max_outer_corner=0.0000m`** (10차 `0.1438m` → `0.0000m`), 주 상판 **`max_inner=0.0010m < 0.03m`**. 잔여 리스크 없음 |

### 4.2 Phase 4 신규 Pass 2 Findings (13건: Major 9 · Minor 4 — `DBG-F074` ~ `DBG-F086`)

#### [DBG-F074] 소모품 6종 쿨다운 HUD·가방 UI 영구 동결 (`main.gd:_refresh()` `consumables` 미갱신, `hp_potion` v0.5.0 대비 회귀 포함)

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: 메인 HUD 갱신 파이프라인(`game/scripts/main.gd:322-347`) → 9칸 전투바(`game/scripts/hud_art.gd:317-356`) · 가방 물약 탭(`game/scripts/hud_potion.gd:18,22-23`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `main.gd:_refresh()`가 `snapshot.duplicate()`에 구형 `potion_cooldown`만 덮어쓰고 `consumables` 뷰를 갱신하지 않아, 소모품 6종(기존 `hp_potion` 포함 — v0.5.0 대비 회귀)의 쿨다운 표시가 초기값에 영구 동결되고 가방 `UseItem_*` 버튼도 쿨다운 만료 후 재활성화되지 않는다.
- **Evidence**:
  - `game/scripts/main.gd:322-347`: `potion_cooldown`만 갱신하고 `Potions.consumables_view(session._data, session._consumable_cooldowns)`를 병합하지 않음.
  - `game/scripts/hud_art.gd:327-333`: `info.consumables.items[id].remaining`을 먼저 읽어 `hp_potion`용 `potion_cooldown` 폴백(`328-330`행)이 dead code화됨.
  - `game/scripts/hud_potion.gd:18,22-23`: 동결된 `remaining`을 참조해 쿨다운 만료 후에도 `UseItem_*` 버튼이 영구 비활성화됨.
- **Expected**: `session.tick_potion_cooldown(delta)` 경과에 따라 9칸 전투바 소모품 3칸 쿨다운 숫자가 실시간 감소→소멸하고, 만료 즉시 가방 `UseItem_*` 버튼이 재활성화되어야 한다.
- **Actual**: 소모품 사용 직후 `remaining`이 초기값(`8.0`/`35.0`/`5.0`)에 고정되어 무관한 다음 `session.changed` 발화 전까지 카운트다운이 멈추며, 기존 `hp_potion`까지 v0.5.0 대비 회귀했다.
- **Impact**: 9칸 전투바의 소모품 3칸 및 가방 소모품 UX가 실전투에서 심각하게 파손된다.
- **Suggested Fix**: `game/scripts/main.gd:_refresh()`에서 `data["consumables"] = Potions.consumables_view(session._data, session._consumable_cooldowns)`(또는 `session.consumables_view()`)를 매 갱신마다 병합한다.
- **Re-audit Method**: `hp_potion`과 `atk_elixir` 사용 후 1초·만료 경과 시 `hud.art.info.consumables.items[id].remaining`이 실시간 감소→`0.0`이 되고 가방 `UseItem_*` 버튼이 재활성화됨을 회귀 테스트로 단언한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-DBG-01`), `p4-verifier` 교차 확인. **`XPF-F015`** 연계.

#### [DBG-F075] `hud.gd:_wallet_stamp()` `consumables`/`mp` 누락 및 `close_panel()` `_layout()` 미호출로 가방 물약 탭 UI 동결 · 닫기 후 `I/K/M/Esc`-상태 배지 27px 겹침

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: HUD 모달 상태 감지·레이아웃(`game/scripts/hud.gd:120-130,218-228,302-321`) 및 `tests/phase4_ui_input.gd:74-75`
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `hud.gd:_wallet_stamp()`에 `consumables`와 `mp`/`max_mp`가 누락되어 가방 물약 탭에서 신규 소모품 5종을 배정·사용해도 모달 DOM이 재렌더링되지 않으며, `panel_open()` 중 상태 배지가 생긴 뒤 `close_panel()`이 `_layout()`을 호출하지 않아 닫기 직후 `I/K/M/Esc` 버튼이 상태 배지와 27px 겹친다. `tests/phase4_ui_input.gd:74-75`는 UI DOM 대신 `game.snapshot`만 검증해 이를 은폐했다.
- **Evidence**:
  - `game/scripts/hud.gd:120-130`: `_wallet_stamp()`에 `info.get("consumables")` 및 `inventory/potion` 분기 `mp`/`max_mp` 누락.
  - `game/scripts/hud.gd:218-228,302-321`: `panel_open()` 중 `active_statuses` 변화 시 `_layout()` 미호출 및 `close_panel()`에서 `_layout()` 미호출.
  - `tests/phase4_ui_input.gd:74-75`: `AssignItem_*` 클릭 후 UI 버튼/카운트 DOM 대신 `game.snapshot`만 단언(False-Green).
  - `#121`·`#123` 2자 독립 실측: `AFTER assign_consumable(1, atk_elixir): snapshot_slot1='atk_elixir' UI_btn_text='슬롯 2 (2)' STALE=true`, `AFTER use_consumable(atk_elixir): UI_cnt_text='보유 3 / 20병' (snap=2) STALE=true`, `AFTER close_panel(): hero_bot=261.6 quick_rect.y=234.64 OVERLAP_HERO=true` (27px 겹침).
- **Expected**: 가방 물약 탭에서 소모품 배정/해제/사용 즉시 `ItemCount_*`·`UseItem_*.disabled`·`AssignItem_*.text`가 재렌더링되고, 모달 닫기 시 확장된 영웅 카드 아래로 `I/K/M/Esc` 버튼이 재배치되어야 한다.
- **Actual**: `coins`/`hp_potion`이 불변인 신규 5종 배정·사용 시 모달 UI가 동결되고, 가방에서 영약을 사용한 뒤 `Esc`로 닫으면 `I/K/M/Esc` 버튼이 상태 배지 위로 27px 겹친다.
- **Impact**: 가방 소모품 편집·사용 UX가 먹통처럼 보이고 `hud.gd:refresh()`의 배지 비중첩 시정이 모달 경유 시 우회된다.
- **Suggested Fix**: `hud.gd:121` `_wallet_stamp()`에 `info.get("consumables")`를 추가하고 `:122-125`에 `mp`/`max_mp`/`active_statuses`를 추가하며, `_section_change()`에 `wallet_state = _wallet_stamp()`, `close_panel()`(`319`행 부근)에 `_layout()` 호출을 추가한다. `tests/phase4_ui_input.gd`에 연속 배정·사용 직후 실제 UI DOM 텍스트·`disabled` 및 닫기 후 `quick.position.y >= hero_bot - 0.5` 단언을 추가한다.
- **Re-audit Method**: `Inventory -> Tabpotion`에서 연속 `AssignItem_*`/`UseItem_atk_elixir`/`UseItem_mp_potion` 클릭 직후 DOM 갱신 및 `Esc` 직후 겹침 0px를 검증한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-DBG-02`), `#121` (`P4-SAVE-DBG-01`), `#123` (`P4-UI-DBG-01`), `p4-verifier` 4자 교차 확인. **`XPF-F015`** 연계.

#### [DBG-F076] `return_scroll` 귀환 경로의 상태 정리 누락(`director.halted`/`flush_rest()`/`interrupt_action()`/`hud.transitioning`/`_prune_receipts()`) 및 `save_fog` 분리 2중 커밋·실패 무음 소실

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`, `ARCH-001`
- **Area**: 귀환 두루마리 실행 경로(`game/scripts/main.gd:529-545`, `game/scripts/session.gd:884-905`) vs 표준 귀환 경로(`game/scripts/main.gd:695-712`, `game/scripts/session.gd:616-628`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `return_scroll` 귀환 경로가 표준 포탈 귀환과 달리 `director.flush_rest()`/`halted`/`set_physics_process(false)`·`player.interrupt_action()`·`hud.transitioning`·`_prune_receipts(next)`를 누락했고, `session.save_fog()`를 별도 2차 커밋으로 분리해 `changed` 2회 발화 및 저장 실패 시 FoW 무음 소실을 유발한다.
- **Evidence**:
  - `game/scripts/main.gd:529-545`: 지연 `_enter(-1)` 전 `director.flush_rest()`/`halted=true`/`set_physics_process(false)`, `player.interrupt_action()`, `hud.transitioning=true` 미적용 및 `session.save_fog()` 별도 호출(실패 시 `_show_retry` 미연동).
  - `game/scripts/session.gd:884-905`: `_use_consumable("return_scroll")` 내 `_prune_receipts(next)` 누락 및 FoW 미포함 커밋.
  - `#121` 독립 실측(`p4-verifier`·`#119`·`#120` 4자 확인): `dir_halted=false rest_after=30(unflushed) changed_emits=2`.
- **Expected**: `return_scroll` 귀환도 일반 귀환과 동일하게 단일 원자적 커밋(`changed.emit() == 1`), `director.flush_rest()`/`halted=true`/`set_physics_process(false)`, `player.interrupt_action()`, `hud.transitioning=true`, `_prune_receipts(next)` 및 FoW 저장 실패 시 롤백/재시도를 보장해야 한다.
- **Actual**: `flush_rest()` 미호출로 휴식 시간 최대 4.9초가 유실되고, 지연 `_enter(-1)` 전 1프레임 동안 `director`/`player`/`hud.transitioning`이 미잠금이며, `_prune_receipts(next)` 누락·`changed` 2회 발화·FoW 저장 실패 무음 소실이 발생한다.
- **Impact**: 휴식 타이머 유실, 지연 프레임 입력/전투 경합, FoW 무음 소실 및 영수증 누적 위험이 발생한다.
- **Suggested Fix**: `session._use_consumable("return_scroll")`에 선택적 `fog_bytes`(검증 후 `next.fog_of_war` 반영)와 `_prune_receipts(next)`를 통합해 단일 `_commit(next)`로 처리하고, `main.gd:529-545`에 `director.flush_rest()`/`halted=true`/`set_physics_process(false)`·`player.interrupt_action()`·`hud.transitioning=true`를 표준 귀환과 동일하게 정렬한다.
- **Re-audit Method**: `rest` 페이즈 + 미저장 FoW 상태에서 `return_scroll` 사용 시 `changed_emits == 1`, `director.halted == true`, `rest` 반영, `fog_of_war` 동시 저장 및 `SAVE_FAILED` 완전 롤백을 단언한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-DBG-03`), `#120` (`P4-COMBAT-DBG-06`), `#121` (`P4-SAVE-DBG-02`), `p4-verifier` 4자 교차 확인. **`XPF-F013`** 연계.

#### [DBG-F077] `game/scripts/runtime_benchmark.gd:51`의 구형 `Loot.BLUEPRINTS.size() == 90` 하드코딩으로 공식 `--benchmark` 무조건 `exit 3` 실패

- **Pass**:
  - Debug
- **Pattern**: `BUILD-001`, `DBG-001`
- **Area**: 배포 성능 벤치마크 게이트(`game/scripts/runtime_benchmark.gd:48-51,124`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: Phase 4에서 `Loot.BLUEPRINTS.size()`가 `90`에서 `135`로 확장되었으나 `runtime_benchmark.gd:51`이 `== 90`을 하드코딩한 채 남아 공식 `--benchmark` 완주 시 무조건 `assets_valid = false` → `exit 3` 실패로 파손되었다.
- **Evidence**:
  - `game/scripts/runtime_benchmark.gd:51`: `assets_valid = assets_valid and Loot.BLUEPRINTS.size() == 90`.
  - `game/scripts/runtime_benchmark.gd:124`: `_complete(result, 0 if assets_valid ... else 3)`.
  - `tests/benchmark_cancel.gd`: 일시정지 취소(`exit 6`)만 검증하므로 완주 경로 `exit 3` 실패를 탐지하지 못함.
- **Expected**: 135도안 체제에서 135종 GLB/PNG가 정상 로드되면 `assets_valid == true` 및 종료 코드 `0`을 반환해야 한다.
- **Actual**: `135 == 90` 불일치로 공식 41액터 벤치마크 게이트가 항상 `exit 3`으로 실패한다.
- **Impact**: `BUILD_GUIDE.md:27-37` 공식 성능 검증 및 Phase 6 Windows 120초 GPU 성능 게이트(`DBG-F036`) 실행 자체가 불가능하다.
- **Suggested Fix**: `game/scripts/runtime_benchmark.gd:51`을 `Loot.BLUEPRINTS.size() == 135`로 갱신한다.
- **Re-audit Method**: `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` 실행 시 `assets_valid == true` 및 `exit 0` 반환을 확인한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-DBG-04`), `p4-verifier` 교차 확인. **`XPF-F014`** 연계.

#### [DBG-F078] 빙결 둔화(`chill`) 중 `enemy.update_cast(delta * 0.75)` vs `monster_attack.gd:299` `age += delta` 시계 탈동기화

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 적 시전 시계(`game/scripts/enemy.gd:165,201`) ↔ 공격 예고/판정 시계(`game/scripts/monster_attack.gd:294-340`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 적이 빙결(`chill`) 상태일 때 적 본체 시전(`enemy.update_cast`)은 `0.75×` 속도로 진행되지만 `monster_attack.gd:299`의 예고/판정 시계는 `age += delta`(`1.0×`)로 진행되어 바닥 예고와 피해 판정이 보스 자세·경고음보다 먼저 터지고 소멸하는 탈동기화가 발생한다.
- **Evidence**:
  - `game/scripts/enemy.gd:165,201`: `update_cast(delta * atk_mult)` (`atk_mult = 0.75`).
  - `game/scripts/monster_attack.gd:299`: `age += delta` (`StatusEffects.attack_cadence_mult()` 미적용).
  - `#120` 숲 보스 `roots`(`delay=1.2s, duration=0.3s`) 실측: `CHILL_DESYNC mark_fired_t=1.200 mark_freed_t=1.517 boss_active_t=1.617`.
- **Expected**: 적이 둔화되면 공격 준비·애니메이션·바닥 예고(`Mark`)·돌진 히트박스가 동일한 `0.75×` 시계로 동기화되어야 한다(`designs.md` §2/§4).
- **Actual**: 바닥 예고와 피해 판정이 `1.200s`에 발동하고 `1.517s`에 소멸한 뒤 보스는 `1.617s`에야 허공에 공격 자세·경고음을 실행하며, 돌진형은 돌진 종료 전 히트박스가 조기 소멸한다.
- **Impact**: `frost_wave`·`glacial_lance`·`arcane_tempest`·`rain_of_scrap`·`chill_chance` 사용 시 모든 적/보스 텔레그래프 신뢰성이 붕괴한다.
- **Suggested Fix**: `game/scripts/monster_attack.gd:299`에서 `var rate := StatusEffects.attack_cadence_mult(owner_enemy.statuses) if (owner_enemy != null and not (fired and effect == "pool")) else 1.0; age += delta * rate`를 적용한다.
- **Re-audit Method**: 둔화 보스 `roots` 및 둔화 `boar` `charge`에서 `|mark_fired_t - enemy_active_t| < 0.04s`임을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-DBG-01`), `p4-verifier` 교차 확인. **`XPF-F016`** 연계.

#### [DBG-F079] 전방 방어형 몬스터(`behavior in GUARDS` 9종)가 내부 DoT(화상·중독) 및 반사(`thorns`) 피해를 정면 방패로 64% 감쇄

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 적 피격 방패 판정(`game/scripts/enemy.gd:160-161,745-755`) 및 반사 호출(`game/scripts/player.gd:1082`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `enemy.gd:161`의 내부 DoT 피해와 `player.gd:1082`의 `thorns` 반사 피해가 방향성 없는 `incoming = Vector3.ZERO`로 `take_hit()`을 호출해 전방 방어형 몬스터 9종이 플레이어와 정면 대치 중 DoT/반사 피해를 방패로 64% 감쇄하고 매초 방패 타격음과 경직을 유발한다.
- **Evidence**:
  - `game/scripts/enemy.gd:161` `take_hit(dot_dmg)` 및 `game/scripts/player.gd:1082` `source_enemy.call("take_hit", reflect_dmg)`가 `incoming = Vector3.ZERO`로 호출됨.
  - `game/scripts/enemy.gd:749-755`: `incoming == Vector3.ZERO`일 때 플레이어 방향 기준 정면이면 `damage = maxi(1, roundi(amount * 0.36))` + `cue.emit("impact")` 및 `hurt_pose` 적용.
  - `p4-verifier` 독립 프로브 실측(`burn(10)` → `4`) 및 `#120` 실측(`scarab`: `dot_front=2 dot_back=5 thorns_front=3`, 정상 `5, 5, 7`).
- **Expected**: 상태이상 DoT 및 `thorns` 반사 피해는 방향성 물리 타격이 아니므로 전방 방패 감쇄·방패 타격음 영향을 받지 않아야 한다.
- **Actual**: 방어형 9종이 플레이어와 정면 대치 중 매초 화상/중독·반사 피해의 64%가 증발하고 방패 타격음·경직이 반복 발생한다.
- **Impact**: 전 6지역 방어형 적을 상대로 도트·반사 빌드 화력이 64% 손실된다.
- **Suggested Fix**: `enemy.gd:take_hit()`에 `bypass_guard: bool = false` 매개변수를 추가해 `enemy.gd:161`(DoT)과 `player.gd:1082`(thorns)에서 `true`를 전달한다(DoT 시 불필요한 `hurt_pose`도 억제).
- **Re-audit Method**: 정면 대치 `scarab` 대상 화상 `5`·반사 `7` 피해가 감쇄 없이 `5`·`7` 그대로 적용됨을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-DBG-02`), `p4-verifier` 독립 프로브 교차 확인. **`XPF-F016`** 연계.

#### [DBG-F080] `player.gd` 도트 사망(`444-453`) 및 기절(`252-258,478-479,508`) 시 진행 중 행동·콤보 예약 미중단으로 사망/기절 중 후속 공격 발동

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 플레이어 상태머신(`game/scripts/player.gd:252-258,444-453,478-479,508`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 플레이어가 도트 피해로 사망하거나 기절(`stun`)에 걸릴 때 진행 중 행동·예약 콤보(`_chain`)를 중단하지 않고 `508`행 `_advance_action_frame()`이 `hp <= 0`·기절 중에도 무조건 실행되어 사망/기절 상태에서 `attack2` 콤보가 발동하거나 사망 자세가 덮어쓰인다.
- **Evidence**:
  - `game/scripts/player.gd:252-258`: `apply_status("stun")` 시 `interrupt_action()` 미호출.
  - `game/scripts/player.gd:444-453`: 도트 사망 시 `_move`/`_chain`/`_fx` 미정리 및 보호막 완전 흡수 시 `health_changed` 미발행.
  - `game/scripts/player.gd:508`: `_advance_action_frame()`이 `hp <= 0`·기절 중에도 무조건 실행 → `_finish_move()` → `_start_move("attack2")` 또는 `_play("Locomotion")`.
  - `#120` 실측: `PLAYER_DOT_DEATH hp=0 moves_while_dead=["attack1",...,"attack2",...]`, `PLAYER_STUN_CHAIN stunned=true moves_while_stunned=["attack1",...,"attack2",...]`.
- **Expected**: 도트 사망 및 기절 즉시 진행 중인 행동/예약 콤보/VFX/회피 충돌무시가 중단되고, 사망·기절 중 새 행동이나 자세 덮어쓰기가 발생하지 않아야 한다.
- **Actual**: 도트 사망 중 사망 애니메이션이 덮어쓰이고, 사망/기절 상태에서 예약된 `attack2` 콤보가 시전된다.
- **Impact**: 플레이어 사망/기절 상태머신이 오염되며 도트·기절 적 패턴 도입 시 즉각 치명 결함으로 노출된다.
- **Suggested Fix**: ① `player.gd:450` 도트 사망 시 `interrupt_action()` 호출(및 `445`행 `abs_res.absorbed > 0`이면 `health_changed.emit`), ② `apply_status("stun")` 성공 시 `interrupt_action()` 호출, ③ `508`행 `_advance_action_frame()`은 `hp > 0 and _hurt_lock <= 0.0 and not StatusEffects.is_stunned(statuses)`일 때만 실행한다.
- **Re-audit Method**: 도트 사망·기절 직전 `_chain = true` 상태에서 10틱 진행 시 `_move == ""` 유지를 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-DBG-03`), `p4-verifier` 교차 확인. **`XPF-F016`** 연계.

#### [DBG-F081] 9칸 전투바 불투명 쿨다운 박스의 `Space` 키캡·`T`/`2` 아이콘 차폐(`cd∩Space=true` 9/9) 및 `800×600·150%` 슬롯 라벨 말줄임 절단

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 9칸 전투바 렌더링(`game/scripts/hud_art.gd:268,279-306,339-357`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 9칸 전투바의 쿨다운 박스가 불투명 `S.INK` 배경으로 키캡(`y+4`)과 아이콘(`y+6`) 위에 덮어 그려져 3해상도×3배율 9/9 전 조합에서 `Space` 키캡과 겹치고 `T`/`2` 아이콘을 차폐하며, `800×600·150%`에서는 슬롯 라벨이 말줄임 절단된다.
- **Evidence**:
  - `art/review/v060_phase4_hud_combat.png` 직접 육안 확인: `T`(`9.8`)가 방패 상단 2/3를, `2`(`35.0`)가 공격 영약 플라스크 전면을 차폐.
  - `game/scripts/hud_art.gd:296-300,351-355`: 불투명 `S.INK` 박스가 키캡 `y+4`·아이콘 `y+6` 위로 그려짐.
  - `#123` 9조합(3해상도×3배율) 전수 실측: `cd∩Space=true` **9/9 조합 전수**, `800×600·150%`에서 `atk_trunc=true(91/91)`(`"기본 공…"`), `vol_trunc=true(91/91)`(`"파편 사격"`·`"화염 베기"`·`"서리 파동"` 말줄임 절단).
- **Expected**: 9칸 전투바의 키캡·아이콘·쿨다운·라벨이 전 해상도·배율에서 비중첩·무절단으로 판독 가능해야 한다(`designs.md:11,114`).
- **Actual**: 쿨다운 중 `Space` 키캡과 쿨다운 박스가 9/9 전 조합에서 겹치고, `T`/`2` 아이콘이 불투명 박스에 가려지며, `800×600·150%`에서 슬롯 라벨이 절단된다.
- **Impact**: 전투 중 재사용 중인 스킬·소모품 식별이 어렵고 고배율 가독성이 크게 저하된다.
- **Suggested Fix**: ① 쿨다운 배경을 반투명 스크림(`Color(S.INK, 0.72)`)으로 처리하고 키캡을 쿨다운 이후(또는 비중첩 중앙/하단 오프셋)에 그려 `cd∩keycap == false`를 보장한다. ② `label_pt`를 `width`·`text_scale` 기준으로 동적 조정(`12~14pt`)해 `800×600·150%` 무절단을 확보한다.
- **Re-audit Method**: 9조합에서 `cd_rect.intersects(keycap_rect) == false` 및 `"기본 공격"`/21스킬 단축명 폭 `<= tile_w - 6` 단언 + `v060_phase4_hud_combat.png` 재캡처 육안 검수를 확인한다.
- **Owner**: Coder
- **Notes**: `#123` (`P4-UI-DBG-02`), `p4-verifier` 육안·코드 교차 확인. **`XPF-F015`** 연계.

#### [DBG-F082] 상태이상/영약 배지 단일 행 `break` 절단(`4~5/9`만 표시) 및 축하 배너(`SuccessIllustration`)·`GuardianPoi` 모달/상단 HUD 겹침

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 영웅 상태 배지(`game/scripts/hud_art.gd:81-83,138-156`), 축하 배너(`game/scripts/hud.gd:715-758`), 보스/수호자 화살표(`game/scripts/guardian_poi.gd:46,56-64`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 상태이상/영약 배지가 단일 행 초과 시 `break`로 묵시 탈락(`4~5/9`만 표시)하고, `z_index=40` 축하 배너가 모달 오픈 중에도 숨겨지지 않아 성장 헤더·장비 탭을 직접 차폐하며, 필드 저해상도/고배율에서 축하 배너와 `GuardianPoi`가 확장 영웅 카드·위치 패널과 겹친다.
- **Evidence**:
  - ① `game/scripts/hud_art.gd:81-83,148-149`: `hero_height()` 단일 행 `172*text_scale` 고정 + `if px + pw > max_x: break` → `#123` 9종 동시 활성 실측 `100%/125%` **`5/9`**, `150%` **`4/9`**만 노출(`berserk`·영약 3종 묵시 탈락).
  - ② `game/scripts/hud.gd:715-758`: 모달 오픈 중 `z_index=40` 배너 미숨김 → `art/review/v060_phase4_skills_ui.png` 상단 헤더 및 `art/review/v060_phase4_items_sets.png` `장착 장비 4/7` 탭 직접 차폐(`p4-verifier` 육안 확인); 필드 `800×600`(100/125/150%)·`1280×720·150%`·`1920×1080·150%`에서 `cel∩hero=true`, `cel∩loc=true`.
  - ③ `game/scripts/guardian_poi.gd:46,56-64`: `avoid_control`이 `minimap` 단독·`min_y=135*text_scale` 고정 → `800×600`(100/125/150%)에서 확장 영웅 카드·`quick`과 `poi∩(hero|q)=true`.
- **Expected**: 활성 상태/영약 배지가 누락 없이 표현되고, 축하 배너와 `GuardianPoi`가 모달 및 상단 HUD와 겹치지 않아야 한다.
- **Actual**: 다중 상태/영약 시 영약 배지가 묵시 소실되고, 축하 배너가 모달 탭과 상단 HUD를 가리며 `GuardianPoi`가 확장 영웅 카드와 겹친다.
- **Impact**: 전투 중 핵심 버프·디버프 인지 누락 및 모달/HUD 시각 충돌이 발생한다.
- **Suggested Fix**: ① `hud_art.gd` 상태 배지 2행 래핑 또는 `+N` 오버플로 칩을 추가하고 `hero_height()`·`hud.gd:refresh()`에 행 수를 연동한다. ② `hud.gd:open_panel()` 시 축하 배너를 숨기고(또는 모달 하단 이동) `_position_celebration()`에서 `hero_rect`/`location_rect` 사이로 `half_w`를 클램프한다. ③ `guardian_poi.gd` 회피 사각형에 영웅 카드·`quick`·위치 패널을 추가한다.
- **Re-audit Method**: 9상태+여관버프+축하배너 활성 9조합 교차검사(배지 9/9 또는 `+N`, `cel∩hero == false`, `cel∩loc == false`, `poi∩(hero|q) == false`) 및 모달 오픈 중 배너 비차폐 재캡처 검수를 확인한다.
- **Owner**: Coder
- **Notes**: `#123` (`P4-UI-DBG-03`), `p4-verifier` 육안·코드 교차 확인. **`XPF-F015`** 연계.

#### [DBG-F083] `StatusEffects.tick()` 큰 `delta` 도트 다중 초과 발화(`dt=100` → 100틱/500피해) 및 `apply()`/`tick()`의 `NaN`/`INF`/`0`-보호막 가드 부재

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 상태이상 틱/적용 경계(`game/data/status_effects.gd:31-32,47-50,62-93`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `StatusEffects.tick()`이 `entry.remaining` 차감을 `while` 루프 뒤(`86`행)에서 수행해 큰 `delta`(프레임 스파이크·Alt-Tab 복귀 등) 시 잔여 수명을 초과해 무한 틱이 발화(`dt=INF` 시 무한 루프 위험)되며, `NaN`/`INF` 입력 및 `power <= 0` 보호막 생성을 차단하지 않는다.
- **Evidence**:
  - `game/data/status_effects.gd:79-86`: `entry.remaining` 차감이 `while` 루프 뒤인 `86`행에 위치.
  - `p4-verifier` 독립 프로브 실측: `tick(burn 4s/5pwr, dt=100.0)` → **`dot_damage=500, dot_ticks=100`** (정상 최대 4틱/20피해), `apply("burn", NAN, NAN)` → `remaining: nan, power: nan` 저장.
  - `#120` 실측: `remaining=0.5, dt=3.0` → `3틱/15피해`, `shield(0.0)` 수용(`zero_shield_has=true`), `47-50`행 중복 `if/else`.
- **Expected**: 잔여 수명 내 틱만 발화하고, 비유한(`NaN`/`INF`) 입력 및 `power <= 0` 보호막 생성을 차단해야 한다.
- **Actual**: 큰 `delta` 입력 시 잔여 수명을 초과해 다중 틱이 발화하고 `NaN`/`INF`/`shield(0.0)`이 그대로 저장된다.
- **Impact**: 프레임 스파이크나 일시 정지 복귀 시 즉사급 도트 폭주 및 비유한 상태 오염 위험이 있다.
- **Suggested Fix**: `apply()`/`tick()` 선두에 `is_finite()` 가드를 두고, `shield` `pwr <= 0.0`을 거부하며, `tick()` 내 `var eff_dt := minf(dt, maxf(0.0, float(entry.remaining)))` 기준으로 틱을 계산하고 `47-50`행 중복을 정리한다.
- **Re-audit Method**: `remaining=0.5, tick_timer=0.1, dt=3.0` 시 `ticks == 1`, `burn 4s, dt=100.0` 시 `ticks <= 4`, `NAN`/`INF`/`shield(0.0)` 거부를 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `p4-verifier` (`task-60`) 및 `#120` (`P4-COMBAT-DBG-04`) 독립 교차 확인.

#### [DBG-F084] `player.gd:1050` `_deal_hit()`의 실시간 `self._move == "arcane_tempest"` 참조로 비행 중 원거리 투사체에 `chill` 누출

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 투사체 피격 처리(`game/scripts/player.gd:1030,1048-1051`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `_deal_hit()`가 피격 원천이 투사체인지 확인하지 않고 실시간 `self._move == "arcane_tempest"`를 참조해, 비행 중이던 원거리 투사체(`ember` 등)가 `arcane_tempest` 시전 타이밍에 착탄하면 원거리 적에게 `chill`이 잘못 누출된다.
- **Evidence**:
  - `game/scripts/player.gd:1050`: `if _move == "arcane_tempest": enemy.call("apply_status", "chill", 3.5, -1.0)` — `projectile` 여부 미확인.
  - `#120` 실측: `ember` 발사 후 비행 중 `arcane_tempest` 시전 시 사거리 `4.2m` 밖 `9.2m` 원거리 적에게 `ARCANE_BLEED far_e_hp_diff=32 statuses=["burn", "chill"]` 누출 확인.
- **Expected**: `arcane_tempest` 추가 `chill(3.5s)`는 `arcane_tempest` 자체 근접 파동 적중에만 적용되어야 한다.
- **Actual**: 비행 중이던 투사체가 `arcane_tempest` 시전 타이밍에 착탄하면 원거리 적에 `chill`이 부여된다.
- **Impact**: 마법사 스킬 간 의도치 않은 상태이상 누출이 발생한다.
- **Suggested Fix**: `game/scripts/player.gd:1050`을 `if not projectile and _move == "arcane_tempest":`로 제한(또는 보조 상태 스냅샷 인자 전달)한다.
- **Re-audit Method**: `ember` 비행 중 `arcane_tempest` 시전 시 `9.2m` 원거리 적이 `["burn"]`만 획득함을 단언한다.
- **Owner**: Coder
- **Notes**: `#120` (`P4-COMBAT-DBG-05`), `p4-verifier` 교차 확인.

#### [DBG-F085] 마을 영약 사용 후 마차 출발 시 버프 즉시 증발 및 중독 상태 `hp_potion` 이중 감쇄·토스트 불일치(`actual=25` vs `toast=38`)

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`
- **Area**: 영약 수명주기(`game/scripts/main.gd:165-198`, `game/scripts/session.gd:873-883`, `game/scripts/hud_potion.gd:16-28`) 및 물약 회복 계산(`game/scripts/session.gd:920-933`, `game/scripts/player.gd:236-237`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 마을에서 14코인 영약 3종 사용을 허용하지만 `_enter()`가 `player` 노드를 재생성해 마차 출발 즉시 30초 버프가 증발하고 35초 쿨다운/수량만 손실되며, 중독(`heal_mult=0.65`) 중 `hp_potion` 사용 시 부족분 클램프 후 `×0.65` 이중 감쇄와 허위 토스트(`actual=25` vs `toast=38`)가 발생한다.
- **Evidence**:
  - ① `game/scripts/main.gd:165-198`: `_enter()`가 `player` 노드를 재생성해 `statuses`가 초기화되나 마을에서 영약 3종 사용 허용 → 출발 즉시 30초 버프 증발·35초 쿨다운/수량만 소모(`#119`·`#120`).
  - ② `game/scripts/session.gd:920-933` + `game/scripts/player.gd:236-237`: 중독(`heal_mult=0.65`) 중 `hp_potion` 사용 시 `p4-verifier` 실측 `Poisoned hp_potion ok=true actual_healed=25 toast=["회복 물약으로 체력을 38 회복했습니다."]` 및 80/100 HP 시 부족분(20)에 먼저 클램프 후 `×0.65` 재적용(`13` 회복) 이중 감쇄 발생.
- **Expected**: 마을에서 사용한 영약이 출발과 동시에 무의미하게 증발하지 않도록 필드 전용 제한(또는 `_enter()` 이관)이 적용되고, 중독 시 `hp_potion`은 `heal_mult`를 회복량 공식에 선반영한 뒤 클램프해 실제 회복량과 토스트 수치가 일치해야 한다.
- **Actual**: 마을 영약 사용 후 출발 시 코인·수량·쿨다운만 손실되며, 중독 물약은 이중 감쇄와 허위 토스트가 발생한다.
- **Impact**: 소모품 낭비 UX 함정 및 중독 중 회복량 오표시를 초래한다.
- **Suggested Fix**: 영약 사용을 필드 전용으로 제한(또는 `_enter()` 시 잔여 `elixir_*` 이관)하고, `session.gd:920`에서 `StatusEffects.heal_mult(hero.statuses)`를 `Potions.recovery()`에 먼저 적용한 뒤 `max_hp - hp`로 클램프하고 실제 회복량(이중 적용 방지 인자 포함)으로 토스트를 출력한다.
- **Re-audit Method**: 마을 영약→출발 정책 검증 및 중독 80/100 HP `hp_potion` 실제 회복량 `20`·토스트 수치 일치를 단언한다.
- **Owner**: Coder
- **Notes**: `#119` (`P4-ITEMS-DBG-05`), `#120` (`P4-COMBAT-DBG-06`), `p4-verifier` (`task-60`) 3자 교차 확인.

#### [DBG-F086] `hud_settings.gd` 구 `interface.cfg` 마이그레이션 우선순위 역전(`use_potion=2`/`skills=N` 덮어쓰기) 및 `physical_keycode`-전용 합성 `InputEventKey` `UI_ACTIONS` Space 가드 우회

- **Pass**:
  - Debug
- **Pattern**: `DBG-001`, `SEC-001`
- **Area**: 입력 설정 마이그레이션 및 재지정 가드(`game/scripts/hud_settings.gd:58-64,73-84,95-100`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 구 `interface.cfg` 마이그레이션 시 `_keep_shortcut_free()`가 사용자 저장 여부를 확인하지 않고 호출되어 기존 사용자의 `use_potion=2`/`skills=N` 바인딩을 신규 기본 액션이 덮어쓰며, `remap()`이 `keycode`만 검사해 `physical_keycode`-전용 합성 `KEY_SPACE` 이벤트가 가드를 우회한다.
- **Evidence**:
  - `game/scripts/hud_settings.gd:59-64`: `_keep_shortcut_free()`가 사용자 저장 여부 `bindings.has(action)` 미확인 채 `use_potion`→`use_item_2`/`3`, `skills`→`minimap` 순 호출.
  - `game/scripts/hud_settings.gd:95-100`: `remap()`이 예약키/`UI_ACTIONS` `KEY_SPACE`를 `input.keycode`만 검사하고 `100`행은 `physical_keycode`로 바인딩.
  - `#121` 실측: `KEY_MIG2_ORDER use_potion=4(expected 2) use_item_2=2 skills=J(expected N) minimap=N`; `KEY_SYNTH_SPACE synth_space_res=ok u2_phys=32(KEY_SPACE=32)`.
- **Expected**: 구 `interface.cfg`의 사용자 명시 바인딩(`use_potion=KEY_2`, `skills=KEY_N`)은 보존하고 신규 기본 액션(`use_item_2`/`minimap`)을 대체 키로 이동해야 하며(`58`행 주석 계약), `physical_keycode`-전용 합성 키도 `UI_ACTIONS` Space·예약키 가드에 차단되어야 한다.
- **Actual**: v0.5.0 기존 사용자 바인딩이 신규 기본 액션에 밀려 덮어쓰기되고, `keycode=0, physical_keycode=KEY_SPACE` 이벤트가 가드를 통과한다.
- **Impact**: v0.5.0 사용자 키 설정이 강제 변조되고 키바인딩 예약키 가드가 불완전해진다.
- **Suggested Fix**: ① `hud_settings.gd:59-64`에서 `not bindings.has(action)`인 신규 기본 액션을 우선 이동하도록 조정한다. ② `95-100`행에서 `var code := input.physical_keycode if input.physical_keycode else input.keycode`를 선계산해 `input.keycode`·`code` 모두 예약키/`UI_ACTIONS` `KEY_SPACE` 검사를 적용한다.
- **Re-audit Method**: 구 `interface.cfg`(`use_potion=KEY_2`, `skills=KEY_N`) 로드 시 사용자 바인딩 보존·중복 0 확인 및 `keycode=0, physical_keycode=KEY_SPACE`에 대한 `remap("use_item_2", ev) == "key_reserved"`를 단언한다.
- **Owner**: Coder
- **Notes**: `#121` (`P4-SAVE-DBG-03`), `p4-verifier` 교차 확인.

---

## 5. Pass 3 — Security & Packaging Review

### 5.1 Phase 4 신규 Pass 3 Findings (2건: Major 1 · Minor 1 — `SEC-F013` ~ `SEC-F014`)

#### [SEC-F013] `return_scroll` 전투 중·`error_layer`/전환 중 Fail-Open 보안 경계 우회 — 표석·치유사·필드상인 근접 전투 중 즉시 귀환 가능 및 `combat_lock` 미반영

- **Pass**:
  - Security
- **Pattern**: `SEC-005`, `DBG-001`
- **Area**: 필드 서비스 컨텍스트(`game/scripts/main.gd:309-320`), 소모품 실행 경계(`game/scripts/session.gd:854,884-888`), 가방 비활성 사유(`game/scripts/hud_potion.gd:26-27`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `main.gd:_service_context()`가 전투 중 표석·치유사·필드상인 근접 또는 `error_layer`/전환 중일 때 빈 딕셔너리 `{}`를 반환하는데, `session.gd:884-888`이 `bool(context.get("in_combat", false))`로 Fail-Open 처리해 전투 중에도 표석·치유사·상인 근처에서 단축키 `1~3`으로 즉시 마을로 탈출할 수 있으며 `combat_lock > 0.0`도 반영되지 않는다.
- **Evidence**:
  - `game/scripts/main.gd:309-320`: `_service_context()`가 `error_layer`/`transitioning`/`shutting_down`(310-311행) 및 `id in ["field_merchant","healer","waypoint"] and has_field_threat()`(317-318행) 시 빈 딕셔너리 `{}` 반환; `320`행 `"in_combat": has_field_threat()`에 `combat_lock > 0.0` 누락(`319`행 `map_travel_ok`·`366`행 포탈 귀환과 불일치).
  - `game/scripts/session.gd:854,884-888`: `var context := service_query.call() ... if bool(context.get("in_combat", false)): return _refuse(...)` — `context`가 `{}`이면 `in_combat` 기본값 `false`로 Fail-Open 통과(대조: `can_map_travel()` `session.gd:135-142`은 `route` 일치 + `map_travel_ok` Fail-Closed).
  - `game/scripts/hud_potion.gd:26-27`: 가방 UI `_extra_reason()`도 전투 중 `SCROLL_COMBAT` 미표시.
  - **3자 독립 실측 (`p4-verifier` `task-60` + `#119` + `#121`)**: `Near waypoint in combat: has_field_threat=true, _service_context()={ } → return_scroll succeeded=true (active_route=-1)`; `#121`: `healer_ok=true`, `merch_ok=true`, `error_layer direct_act_succeeded=true`, `combat_lock=2.5 ctx_in_combat=false`.
- **Expected**: `spec.md:13`·`potion_ko.tres:29` 계약대로 전투 위협(`has_field_threat()`), `combat_lock > 0.0`, 전환/오류/종료, 컨텍스트 결손 시 위치와 무관하게 **항상 Fail-Closed 차단**되어야 한다.
- **Actual**: 필드 전투 중 표석(`2.6m`)·치유사(`2.5m`)·떠돌이 상인(`2.5m`) 근접 시 `_service_context()`가 `{}`를 반환해 단축키 `1~3`으로 전투 탈출 금지 경계를 완전히 우회해 즉시 마을로 도주할 수 있다.
- **Impact**: 전투 탈출 불가 보안 경계(`SEC-F006`·`map_waypoint_travel` 동급)가 실게임에서 무력화된다 — **Phase 4 `PASS` 직접 차단**.
- **Suggested Fix**: ① `main.gd:317-320`에서 전투 중 필드 서비스 차단 시 `{}` 대신 `id = ""`만 비우고 `"route"`, `"in_combat": has_field_threat() or combat_lock > 0.0`을 반환한다(`error_layer`/`transitioning`/`shutting_down`만 `{}` 유지). ② `session.gd:884-888`에서 `service_query.is_valid()` 시 `context.is_empty() or int(context.get("route", -1)) != int(_data.active_route)`이면 `_fail("UNAVAILABLE")`, `bool(context.get("in_combat", true))`이면 `_refuse(SCROLL_COMBAT)`로 Fail-Closed 전환한다. ③ `hud_potion.gd:_extra_reason()`에 전투 중 비활성화를 추가한다.
- **Re-audit Method**: 실 `main.tscn`에서 적 추격 중 플레이어를 `wp_entry`/`wp_west`/`healer`/`field_merchant` `2.0m` 내에 둔 상태, `combat_lock > 0`, `error_layer` 활성, `context == {}` 4조건 전원에서 `return_scroll` 거부 및 수량/`active_route` 불변을 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `p4-verifier` (`task-60`), `#119` (`P4-ITEMS-SEC-01`), `#121` (`P4-SAVE-SEC-01`) 3자 독립 실측 확인. **`XPF-F013`** 연계.

#### [SEC-F014] Save Schema v5 `_read()` 검증 경계 틈 6종 및 구 세션 액션(`learn_skill`/`allocate_stat`/`buy_potion`) 비엄격 `str()` 캐스팅

- **Pass**:
  - Security
- **Pattern**: `SEC-001`, `SEC-005`
- **Area**: 세이브 스키마 역직렬화 신뢰 경계(`game/scripts/slot_store.gd:66,115,132,150`, `game/data/potions.gd:84-106`, `game/data/progression.gd:374,399`) 및 세션 액션 입력 검증(`game/scripts/session.gd:714,744,747`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Save Schema v5 67종 변조 프로브에서 61/67은 정상 폴백했으나 6종(`schema` float `5.0`, v5 24노선+`difficulty_selected` 부재, `consumables` 여분 루트 키, `StringName` 키·직업 3종)이 정상 뱅크를 대체 통과했고, 구 세션 액션 3종이 여전히 비엄격 `str()` 캐스팅을 사용한다.
- **Evidence**:
  - `game/scripts/slot_store.gd:66`: `decoded.get("schema") != schema` (`is int` 누락 → float `5.0` 통과).
  - `game/scripts/slot_store.gd:150`: `_valid_difficulty_shape`가 `schema == 5`에서도 24노선+`difficulty_selected` 부재를 허용(불지옥 6노선 유실 변조 뱅크가 정상 30노선 뱅크 대체).
  - `game/data/potions.gd:84-106`: `valid_consumables` `cons.size() == 2` 미검증 → `consumables` 내부 임의 루트 키 통과(`p4-verifier` `task-60`: `consumables extra root key rejected=false`).
  - `game/scripts/slot_store.gd:115,132` & `game/data/progression.gd:374,399`: `bytes_to_var` 바이너리 역직렬화에서 `StringName` 키·값(`&"0"`/`&"warrior"`)이 `Dictionary.has()` 동등성으로 통과.
  - `game/scripts/session.gd:714,744,747`: `buy_potion`/`allocate_stat`/`learn_skill`이 `str(args.get(...))` 비엄격 캐스팅 사용(Phase 4 신규 액션 `is String`과 불일치).
  - `#121` 실측: `TRUST_CASES total=67 rejected_with_fallback=61 UNEXPECTED_ACCEPTED=["wp_key_stringname", "fog_key_stringname", "cons_extra_key", "prog_job_stringname", "v5_24_routes_no_diff", "v5_schema_float"]`; `STRICT_TYPE learn_sn=true alloc_sn=true`.
- **Expected**: v5 `_read()`는 정수 `schema == 5`, 30노선+`difficulty_selected` 필수, `consumables` 2키 엄격, 순수 `String` 키·값만 허용하고 위반 시 정상 뱅크로 폴백하며, 전 세션 액션 인자가 엄격 `is String`을 강제해야 한다.
- **Actual**: 6종 변조 `seq=11` v5 뱅크가 `seq=10` 정상 뱅크를 대체(`recovered=false`)하고 3개 구 액션이 `StringName`을 수용한다.
- **Impact**: 변조 바이너리 `.sav`에 대한 v5 2세대 폴백 신뢰 경계에 부분 누수가 존재한다(`v5_24_routes_no_diff` 등).
- **Suggested Fix**: ① `slot_store.gd:66`에 `not decoded.get("schema") is int or decoded.get("schema") != schema`, ② `slot_store.gd:150`에 `schema < 5 and data.routes.size() == Difficulty.LEGACY_ROUTE_COUNT`, ③ `potions.gd:85`에 `cons.size() == 2` 및 `counts` 키 `is String`, ④ `slot_store.gd:113,130`·`progression.gd:374` 키/직업 `is String`, ⑤ `session.gd:714,744,747`에 `is String` 가드를 추가한다.
- **Re-audit Method**: 6종 변조 뱅크(`seq=11`)+정상 뱅크(`seq=10`) 로드 시 전원 `seq=10`·`recovered=true` 폴백 및 3개 구 액션 `StringName` 거부를 회귀 단언으로 검증한다.
- **Owner**: Coder
- **Notes**: `#121` (`P4-SAVE-SEC-02`), `p4-verifier` (`task-60`) 교차 확인. **`IMP-F032` 완전 종결 연계**.

### 5.2 Pass 3 비회귀 · Save Schema v5 이관 · 패키징 경계 통과 요약

1. **Save Schema v5 핵심 승격·보존 무결성 (`#121`, `p4-verifier`)**: `slot-v5-0/1.sav` 단일 승격 시 구 `slot-*.sav`·`slot-v2..4-*.sav` 원본 바이트 100% 보존, `"legacy"` 상태의 `schema < 4` 전용화(v4 `"ready"` 유지), v1/v2/v3/v4(마을·필드)→v5 무손실 이관, 양 뱅크 손상 시 구 v4 부활 차단 및 61/67 변조 폴백 통과를 확인했습니다(잔여 6종 엣지는 `SEC-F014`).
2. **Phase 3 보안 경계 비회귀**: `SEC-F011`(`store`/`withdraw` `service_at("chest")`, `inn_rest`/`inn_buff` `service_at("inn")`), `DBG-F067` 실내 전환 상태머신 테스트 훅 비노출, `SEC-F006` 현장 웨이포인트 원격 차단 모두 비회귀 통과(`village_interiors.gd` 343, `field_services_input.gd` 29).
3. **Windows 배포 패키지 스모크 및 자산 위생**: `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,740,633` B) 격리 스모크에서 **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**·`.mcp/` 미혼입·`game/` `.blend*` **0건**·마법사 생성/이어하기 PASS·`<TEMP>` 자동 삭제 및 `dist/` 무변경을 확인했습니다(단, 정적 핀 `checked_refs` 신규 스킬 12종 보강은 `IMP-F054`, `export_presets.cfg` `*.blend` 필터는 Phase 6 `SEC-F007` 유지).

---

## 6. Cross-Pass Conflicts

### [XPF-F013] `return_scroll` 전투 차단·귀환 완료 주장(Pass 1) vs `_service_context()` Fail-Open 우회(Pass 3) 및 귀환 정리·단일 커밋 누락(Pass 2)

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `SEC-F013` (`Major`), `DBG-F076` (`Major`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `game/tests/phase4_combat_test.gd:164-168`이 스텁 `service_query`로 `return_scroll`의 전투 중 차단 및 귀환을 완료로 보고했다.
  - **Debug & Security Pass (Pass 2 / Pass 3)**: 그러나 실제 `game/scripts/main.gd:317-318`의 `SEC-F006` 전투 중 `return {}`와 충돌해 Pass 3 전투 탈출 금지 경계가 표석·치유사·필드상인 근접 시 Fail-Open으로 완전히 우회되고(`combat_lock > 0`·`error_layer` 포함, `SEC-F013`), 귀환 실행 경로도 `director.flush_rest()`/`halted`·`player.interrupt_action()`·`hud.transitioning`·`_prune_receipts()`·단일 커밋 FoW가 누락되었다(`DBG-F076`).
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 보안 경계가 약한 Pass 1 완료 주장은 무효화되며 `Hold`를 유지한다. `main.gd:_service_context()`·`session.gd:_use_consumable()`을 Fail-Closed 및 단일 원자적 귀환으로 재정렬하고 실 `main.tscn` 회귀 테스트로 고정해야 한다.
- **Gate Impact**: **Phase 4 `HOLD`** (Phase 5 진입 차단).
- **Required Fix Before PASS**: `SEC-F013`, `DBG-F076` 해소 및 실 `main.tscn` 4조건 차단·단일 커밋(`changed_emits == 1`) 회귀 확인.

---

### [XPF-F014] 135도안·6세트·기절 면역 완료 주장(Pass 1) vs `set_swamp` 4세트 불가·신발 방어 폭증·보스 무한 스턴락·`--benchmark` `exit 3` 파손 및 테스트 False-Green(Pass 2)

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `IMP-F044` (`Major`), `IMP-F045` (`Major`), `IMP-F046` (`Major`), `DBG-F077` (`Major`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: 공식 44종 QA(`phase4_combat_test.gd` 110/0, `benchmark_cancel.gd` PASS) 통과로 135도안·6세트·기절 면역 완료를 선언했다.
  - **Debug / Test Quality Pass (Pass 2)**: 그러나 `phase4_combat_test.gd:99-111`이 `Equipment.equip()`/`valid_slots()`를 우회해 `set_swamp` 양손 활(`114`)+방패(`116`) 동시 착용 불가를 은폐했고(`IMP-F044`), 신발 `113`/`123`/`134` 방어력 폭증(`63~73`, `IMP-F045`), 활성 기절 재갱신 보스 무한 스턴락·정예 `3.0s` 면역 누락(`IMP-F046`), `runtime_benchmark.gd:51` `== 90` 하드코딩에 의한 `--benchmark` 무조건 `exit 3` 파손(`DBG-F077`)이 존재한다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 Pass 2 빌드/벤치마크 파손 및 테스트 False-Green으로 인해 Pass 1 완료 주장은 통과 불가(`Hold`)다. 4건 시정 및 실 장착·연속 기절·벤치마크 완주 회귀 보강이 필수다.
- **Gate Impact**: **Phase 4 `HOLD`** (Phase 5 진입 차단).
- **Required Fix Before PASS**: `IMP-F044`, `IMP-F045`, `IMP-F046`, `DBG-F077` 해소 및 강화된 회귀 테스트(`Equipment.equip()` 6/6 세트, 보스/정예 기절 상한·면역, `--benchmark` `exit 0`) 통과.

---

### [XPF-F015] 소모품 6종·가방 물약 탭·9칸 전투바 UX 완료 주장(Pass 1) vs 쿨다운 HUD/가방 영구 동결·`_wallet_stamp()` 모달 동결·전투바/배지/배너 시각 충돌 및 `phase4_ui_input.gd` False-Green(Pass 2)

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `DBG-F074` (`Major`), `DBG-F075` (`Major`), `DBG-F081` (`Major`), `DBG-F082` (`Major`), `IMP-F048` (`Major`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `tests/phase4_ui_input.gd:74-75`(47/0)와 `tasks/volume_up_060.md:332`가 소모품 UI·9칸 전투바 비중첩 완료를 기록했다.
  - **Debug / UI Verification Pass (Pass 2)**: 그러나 테스트가 실제 모달 UI DOM 대신 `game.snapshot`만 단언해 `_wallet_stamp()` 모달 동결·`close_panel()` 후 `I/K/M/Esc` 27px 배지 겹침(`DBG-F075`)을 은폐했고, `main.gd:_refresh()` `consumables` 미갱신으로 소모품 6종 쿨다운이 영구 동결(`DBG-F074`, `hp_potion` v0.5.0 대비 회귀 포함), 실제 캡처·9조합에서 `cd∩Space=true`(9/9)·`T`/`2` 아이콘 차폐·`800×600·150%` 라벨 절단(`DBG-F081`), 다중 배지 `4~5/9` 탈락·축하 배너 모달 차폐·`GuardianPoi` 겹침(`DBG-F082`), `DELTA_CDR` 역전·`hp_potion` 슬롯 2/3 오표시(`IMP-F048`)가 확인되었다.
- **Resolution**: UI/시각/동적 상태 갱신의 Pass 2 결함으로 인해 Pass 1 UX 완료 주장을 보류(`Hold`)한다. 5건 일괄 시정 + DOM/9조합 회귀 테스트 + Forward+ Vulkan 재캡처 육안 검수가 필수다.
- **Gate Impact**: **Phase 4 `HOLD`** (Phase 5 진입 차단).
- **Required Fix Before PASS**: `DBG-F074`, `DBG-F075`, `DBG-F081`, `DBG-F082`, `IMP-F048` 해소 및 DOM/9조합 회귀·시각 재캡처 검수 통과.

---

### [XPF-F016] 공용 상태이상 6종 실전투 통합 완료 주장(Pass 1) vs 빙결 텔레그래프 탈동기화·방어형 DoT/반사 64% 감쇄·도트 사망/기절 콤보 오발·중독 적 치유 억제 미연동(Pass 2)

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `IMP-F047` (`Major`), `DBG-F078` (`Major`), `DBG-F079` (`Major`), `DBG-F080` (`Major`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `status_effects.gd` 단위 테스트(`game/tests/phase4_combat_test.gd:38-72`)만으로 공용 상태이상 6종의 실전투 통합 완료를 보고했다.
  - **Debug Pass (Pass 2)**: 그러나 실제 `enemy.gd`/`monster_attack.gd`/`player.gd` 전투 루프에서 빙결 시 텔레그래프 조기 폭발·소멸(`DBG-F078`), 방어형 9종 DoT/반사 피해 64% 감쇄(`DBG-F079`), 플레이어 도트 사망/기절 중 콤보 오발(`DBG-F080`), 적 치유사 중독 억제 0%(`IMP-F047`)가 발생한다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 10에 따라 단위 모듈의 존재만으로 실전투 시스템 통합을 통과시킬 수 없다. 4건 시정 및 실전투 런타임 회귀 테스트 보강 전까지 `Hold`를 유지한다.
- **Gate Impact**: **Phase 4 `HOLD`** (Phase 5 진입 차단).
- **Required Fix Before PASS**: `IMP-F047`, `DBG-F078`, `DBG-F079`, `DBG-F080` 해소 및 실전투 런타임 회귀 테스트 통과.

---

## 7. Required Fixes Before PASS

### 7.1 P0 차단 항목 (Phase 4 `PASS` 및 Phase 5 진입 전 필수 시정 — `Major` 15건 + `XPF` 4건)

> **권장 실행 순서**: ① 보안·귀환 경계(`XPF-F013`: `SEC-F013` → `DBG-F076`) → ② 벤치마크·아이템/기절 불변식(`XPF-F014`: `DBG-F077` → `IMP-F044` → `IMP-F045` → `IMP-F046`) → ③ 실전투 상태이상 통합(`XPF-F016`: `DBG-F078` → `DBG-F079` → `DBG-F080` → `IMP-F047`) → ④ HUD/모달/시각 충돌(`XPF-F015`: `DBG-F074` → `DBG-F075` → `IMP-F048` → `DBG-F081` → `DBG-F082`).

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P0-1** | **`SEC-F013`** *(연계: **`XPF-F013`**)* | Security (`SEC-005`/`DBG-001`) | `game/scripts/main.gd:309-320`, `game/scripts/session.gd:854,884-888`, `game/scripts/hud_potion.gd:26-27` | 전투 중 필드 서비스 차단 시 `_service_context()`가 `{}` 대신 `id=""` + `"route"` + `"in_combat": has_field_threat() or combat_lock > 0.0` 반환; `session.gd` Fail-Closed 전환(`context.is_empty()`/`route` 불일치 `UNAVAILABLE`, `in_combat` 기본값 `true`); 가방 전투 중 비활성화 추가 |
| **P0-2** | **`DBG-F076`** *(연계: **`XPF-F013`**)* | Debug (`DBG-001`/`ARCH-001`) | `game/scripts/main.gd:529-545`, `game/scripts/session.gd:884-905` | `return_scroll`에 `fog_bytes` 검증·반영과 `_prune_receipts(next)`를 단일 `_commit(next)`로 통합(`changed == 1`), `main.gd`에 `director.flush_rest()`/`halted=true`/`set_physics_process(false)`·`player.interrupt_action()`·`hud.transitioning=true` 정렬 |
| **P0-3** | **`DBG-F077`** *(연계: **`XPF-F014`**)* | Debug (`BUILD-001`/`DBG-001`) | `game/scripts/runtime_benchmark.gd:51` | 구형 `Loot.BLUEPRINTS.size() == 90` 하드코딩을 `135`로 갱신해 공식 `--benchmark` `exit 0` 복구 |
| **P0-4** | **`IMP-F044`** *(연계: **`XPF-F014`**)* | Implementation (`IMP-001`/`TEST-001`) | `game/data/loot_rules.gd:81-85`, `game/data/item_catalog.json:2692-2771`, `game/tests/phase4_combat_test.gd:99-111` | `set_swamp` 방패 `116`을 늪 비충돌 부위(예: `119` 투구)로 교체(`[114,115,119,117]`) 및 `item_catalog.json` `set_id` 동기화; `phase4_combat_test.gd` 딕셔너리 주입을 실제 `Equipment.equip()` + `valid_slots()` 경로로 교체 |
| **P0-5** | **`IMP-F045`** *(연계: **`XPF-F014`**)* | Implementation (`IMP-001`) | `game/data/item_catalog.json` (`113`, `123`, `134`), `game/tests/item_expansion_test.gd` | 신규 신발 `113`/`123`/`134` `modifiers.defense`(`0.98~1.06`)를 `0.10`/`0.12`/`0.13` 수준으로 조정하고 신발/장신구 방어력 `<=` 동등급 방패 최대 방어력 회귀 단언 추가 |
| **P0-6** | **`IMP-F046`** *(연계: **`XPF-F014`**)* | Implementation (`IMP-001`) | `game/data/status_effects.gd:27-59,87-92`, `game/scripts/enemy.gd:62,68-74,93`, `game/tests/phase4_combat_test.gd:55-64` | `StatusEffects.apply()`에 `is_elite: bool = false` 전달(`was_heavy := is_boss or is_mini or is_elite`) 및 활성 기절 중 `stun` 재갱신 거부(무한 스턴락 차단) + 정예·보스 연속 기절 회귀 단언 추가 |
| **P0-7** | **`DBG-F078`** *(연계: **`XPF-F016`**)* | Debug (`DBG-001`) | `game/scripts/monster_attack.gd:294-340` | `monster_attack.gd:299` `age` 진행에 `StatusEffects.attack_cadence_mult(owner_enemy.statuses)`(지속 풀 제외)를 적용해 빙결 둔화 중 적 시전과 바닥 예고/돌진 히트박스 시계 1:1 동기화 |
| **P0-8** | **`DBG-F079`** *(연계: **`XPF-F016`**)* | Debug (`DBG-001`) | `game/scripts/enemy.gd:160-161,745-755`, `game/scripts/player.gd:1082` | `enemy.gd:take_hit()`에 `bypass_guard: bool = false` 추가, 내부 DoT(`enemy.gd:161`)·`thorns` 반사(`player.gd:1082`)에서 `true` 전달(방패 64% 감쇄·타격음·DoT 경직 억제) |
| **P0-9** | **`DBG-F080`** *(연계: **`XPF-F016`**)* | Debug (`DBG-001`) | `game/scripts/player.gd:252-258,444-453,478-479,508` | 도트 사망(`450`행) 및 `apply_status("stun")` 성공 시 `interrupt_action()` 호출(보호막 완전 흡수 시 `health_changed.emit`), `508`행 `_advance_action_frame()`에 `hp > 0 and _hurt_lock <= 0.0 and not StatusEffects.is_stunned(statuses)` 가드 추가 |
| **P0-10** | **`IMP-F047`** *(연계: **`XPF-F016`**)* | Implementation (`IMP-001`) | `game/scripts/enemy.gd:741` | 적 치유사 `support("heal")` 회복량에 `StatusEffects.heal_mult(ally.statuses)`(`0.65×`) 적용 |
| **P0-11** | **`DBG-F074`** *(연계: **`XPF-F015`**)* | Debug (`DBG-001`/`TEST-001`) | `game/scripts/main.gd:322-347` | `main.gd:_refresh()`에 `data["consumables"] = Potions.consumables_view(session._data, session._consumable_cooldowns)` 매 갱신 병합으로 6종 쿨다운 실시간 감소 및 가방 `UseItem_*` 재활성화 복구 |
| **P0-12** | **`DBG-F075`** *(연계: **`XPF-F015`**)* | Debug (`DBG-001`/`TEST-001`) | `game/scripts/hud.gd:120-130,218-228,302-321`, `tests/phase4_ui_input.gd:74-75` | `_wallet_stamp()`에 `consumables`·`mp`/`max_mp`/`active_statuses` 추가, `_section_change()` 스탬프 갱신, `close_panel()` `_layout()` 호출 추가; `phase4_ui_input.gd` DOM 갱신·닫기 후 0px 겹침 단언 추가 |
| **P0-13** | **`IMP-F048`** *(연계: **`XPF-F015`**)* | Implementation (`IMP-001`) | `game/data/session_ko.tres:336`, `game/scripts/equipment.gd:181`, `game/scripts/hud_potion.gd:35-42` | `DELTA_CDR` 표기 부호를 배지/세트와 통일(`"재사용감소 %+d%%"` 또는 부호 반전), `hud_potion.gd` `hp_potion` 실제 슬롯 키 표기 및 슬롯 1~3 배정 버튼 제공(`AssignPotion` 호환 유지) |
| **P0-14** | **`DBG-F081`** *(연계: **`XPF-F015`**)* | Debug (`DBG-001`) | `game/scripts/hud_art.gd:268,279-306,339-357` | 9칸 전투바 쿨다운 배경 반투명 스크림(`Color(S.INK, 0.72)`) + 키캡 비중첩 배치(`cd∩keycap == false` 9/9) 및 `label_pt` 동적 조정으로 `800×600·150%` 슬롯 라벨 무절단 확보 |
| **P0-15** | **`DBG-F082`** *(연계: **`XPF-F015`**)* | Debug (`DBG-001`) | `game/scripts/hud_art.gd:81-83,138-156`, `game/scripts/hud.gd:715-758`, `game/scripts/guardian_poi.gd:46,56-64` | 상태 배지 2행 래핑 또는 `+N` 칩 + `hero_height()` 연동, `open_panel()` 시 축하 배너 숨김 및 상단 HUD 사이 클램프, `GuardianPoi` 회피 사각형에 영웅 카드·`quick`·위치 패널 추가 |

- **연계 활성 Cross-Pass Conflicts (4건)**: **`XPF-F013`** (`SEC-F013` + `DBG-F076`), **`XPF-F014`** (`IMP-F044` + `IMP-F045` + `IMP-F046` + `DBG-F077`), **`XPF-F015`** (`DBG-F074` + `DBG-F075` + `IMP-F048` + `DBG-F081` + `DBG-F082`), **`XPF-F016`** (`IMP-F047` + `DBG-F078` + `DBG-F079` + `DBG-F080`) — 위 P0 15건 시정 및 강화된 회귀 테스트 통과로 4건 모두 해소 가능.

### 7.2 P1 권장 항목 (Phase 4 Re-audit #1 동시 일괄 정비 권장 — `Minor` 11건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`SEC-F014`** *(연계: **`IMP-F032` 종결**)* | Security (`SEC-001`/`SEC-005`) | `game/scripts/slot_store.gd:66,115,132,150`, `game/data/potions.gd:84-106`, `game/data/progression.gd:374,399`, `game/scripts/session.gd:714,744,747` | v5 `_read()` 6종 경계 보강(`schema is int`, v5 30노선+`difficulty_selected` 필수, `cons.size() == 2`, `StringName` 키/직업 차단) + 구 액션 3종 `is String` 가드 추가 |
| **P1-2** | **`IMP-F052`** *(연계: **`IMP-F032` 종결**)* | Implementation (`IMP-004`/`DOC-001`) | `spec.md:179,185-196`, `tasks/volume_up_060.md:80-93`, `IMPLEMENTATION_SUMMARY.md:39`, `game/data/inn_rules.gd:2` | `spec.md` §4(`18~19종`)·§5(`slot-v5-0/1.sav`, v5 필드), `volume_up_060.md` §3(`inn_buff: String`, `consumables`), `IMPLEMENTATION_SUMMARY.md:39`(정예/보스 3.0s 면역), `inn_rules.gd:2` 구 주석 일괄 동기화 |
| **P1-3** | **`DBG-F083`** | Debug (`DBG-001`) | `game/data/status_effects.gd:31-32,47-50,62-93` | `apply()`/`tick()` 선두 `is_finite()` 가드, `shield(<=0)` 거부, `eff_dt = minf(dt, remaining)` 틱 상한, `47-50`행 중복 정리 |
| **P1-4** | **`DBG-F084`** | Debug (`DBG-001`) | `game/scripts/player.gd:1030,1048-1051` | `player.gd:1050`에 `not projectile` 조건 추가해 비행 중 투사체에 `arcane_tempest` `chill` 누출 차단 |
| **P1-5** | **`DBG-F085`** | Debug (`DBG-001`) | `game/scripts/main.gd:165-198`, `game/scripts/session.gd:873-883,920-933`, `game/scripts/player.gd:236-237` | 영약 필드 전용 제한(또는 `_enter()` 이관) 및 중독 `hp_potion` `heal_mult` 선반영 후 클램프·실제 회복량 토스트 일치 |
| **P1-6** | **`DBG-F086`** | Debug (`DBG-001`/`SEC-001`) | `game/scripts/hud_settings.gd:58-64,73-84,95-100` | 구 `interface.cfg` 마이그레이션 시 미저장 신규 기본 액션 우선 이동(`use_potion=2`/`skills=N` 보존) 및 `physical_keycode`-전용 `KEY_SPACE` 가드 차단 |
| **P1-7** | **`IMP-F049`** | Implementation (`IMP-001`) | `game/data/item_catalog.json`, `game/data/loot_rules.gd:60-96` | 6종 지역 세트 무기–갑옷 클래스를 3직업 각 2세트 무페널티 균형으로 정렬하고 `burn`/`poison`/`stun_chance` 분산 또는 캡 정합 |
| **P1-8** | **`IMP-F050`** | Implementation (`IMP-001`/`IMP-004`) | `game/data/loot_rules.gd:35-40`, `game/data/item_catalog.json`, `game/data/combat_moves.gd:40-64`, `game/scripts/player.gd:870,919,957,965` | 신규 무기 이중 승산 지역 역전 조정·`GEAR_PROFILES` 보강, `piercing_arrow`/`glacial_lance` 장비 `pierce` 반영·`deepest` 등록 및 `ember` `area` 연동 |
| **P1-9** | **`IMP-F051`** | Implementation (`IMP-001`) | `game/scripts/enemy.gd:745-757`, `game/scripts/monster_attack.gd:330`, `game/scripts/player.gd:681-686`, `game/scripts/main.gd:811-827` | 적 `take_hit()` `absorb_shield()`·`monster_attack.gd:330` `damage_mult()` 연결 및 누락 스킬 7종 효과음 매핑(`21/21`) |
| **P1-10** | **`IMP-F053`** | Implementation (`IMP-001`) | `game/data/progression.gd:25-38`, `game/scripts/hud_skill_graph.gd:60-79`, `game/scripts/hud_potion.gd:77,125-130`, `game/data/hud_ko.tres:395`, `game/scripts/hud_shell.gd:182` | 12공용 스킬 트리 선행선 관통/중첩 해소, `consumable_count`(`개`)·상점 5종 구매 불가 사유·`UseItem_*` 개별 문양·4세트 툴팁 2+4세트 병기 |
| **P1-11** | **`IMP-F054`** | Implementation (`IMP-001`/`IMP-004`) | `tests/packaged_glyphs.gd:23-25`, `game/scripts/hud_style.gd:52-64`, `game/scripts/hud_growth.gd:94-95,143-147`, `art/ui_workshop/build_glyphs.py:92` | `checked_refs` 신규 스킬 SVG 12종 추가, `control_glyph()` 비존재 SVG 6건 실존 문양 매핑, `Assign0..3` `clip_text`+`OVERRUN_TRIM_ELLIPSIS` 및 스킬 SVG `svg/scale` 선명도 개선 |

---

## 8. Accepted Risks / Observations

### 8.1 Phase 4 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 기존 비차단 `Observation` 유지 (1건: `IMP-F043`)

- 직전 10차 보고서의 2건 중 **`DBG-F073`은 Phase 4에서 `Resolved`(완전 종결)**로 전환되었고, 아래 1건만 비차단 `Info` Observation으로 유지합니다.

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F043`** *(유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `Idle` `LOOP_LINEAR` 정상 재생 유지(`village.gd:58-60` 런타임 패치). 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

### 8.3 장기 유보 항목 현황 (`Deferred to Later Phase` — Phase 6 4건 유지)

- 직전 10차 보고서의 Phase 4 이월 2건 중 **`IMP-F037`은 `Resolved`(완전 종결)**, **`IMP-F032`는 `Partially Resolved`**(잔여 `SEC-F014` + `IMP-F052` 해소 시 완전 `Resolved`)로 승격되었습니다. Phase 6 장기 유보 4건은 아래와 같이 유지됩니다.

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F064`** *(Phase 6 부분)* | 7~9차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189,212-214,248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드 완료; **Phase 6** 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78,143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — **Phase 6** 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77,143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표 *(주의: Phase 4 차단 **`DBG-F077`** `runtime_benchmark.gd:51` `== 90` 파손 시정이 선행되어야 실행 가능)* |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8,24` | 현시점 `game/` `.blend*` 0건 및 79종 SVG `0 failures` 유지; **Phase 6** `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`; `IMP-F027`의 `% 5` 제거는 Phase 4 반영 완료)은 `docs/audit/audit_report_4.md`~`10.md` 원문 추적 상태를 유지합니다.

---

## 9. Needs Spec Clarification

### 활성 `Needs Spec Clarification` 항목: **0건**

- Phase 4의 핵심 요구사항·수치·보안·UX 계약(135도안·6종 지역 세트 2/4세트 달성 가능성·고유효과 12종·소모품 6종 및 전투 중 귀환 두루마리 차단·공용 상태이상 6종 및 정예/보스 `3.0s` 기절 면역·21스킬·4슬롯 `Q/E/R/T`·Save Schema v5 단일 승격·9칸 전투바 비중첩)은 `spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md` Section 8에 이미 명확히 확정되어 있어 기획 질의가 필요한 불명확 항목은 **0건**입니다.
- `IMP-F052`는 기획 미정이 아니라 이미 확정된 Phase 4 계약 대비 일부 구형 문서/주석 미동기화이므로 `Needs Spec Clarification`이 아닌 `Needs Fix`로 분류했습니다.

---

## 10. Re-audit Checklist

Phase 4 **Re-audit #1**에서 **`PASS`**로 전환하고 Phase 5에 진입하기 위해 아래 정량 게이트를 순서대로 검증합니다.

### 10.1 P0 차단 `Major` 15건 + `XPF` 4건 정량 재감사 게이트 (필수)

- [ ] **`SEC-F013` (`XPF-F013`)**: 실 `main.tscn`에서 적 추격 중 플레이어를 `wp_entry`/`wp_west`/`healer`/`field_merchant` `2.0m` 내에 둔 상태, `combat_lock > 0.0`, `error_layer` 활성, `context == {}` 4조건 전원에서 `return_scroll` 거부(`SCROLL_COMBAT`/`UNAVAILABLE`) 및 수량·`active_route` 불변 확인; 가방 UI 전투 중 비활성화 확인.
- [ ] **`DBG-F076` (`XPF-F013`)**: `rest` 페이즈 + 미저장 FoW 상태에서 `return_scroll` 사용 시 `changed_emits == 1`, `director.halted == true`, `rest` 플러시 반영, `fog_of_war` 동시 저장, `_prune_receipts(next)` 적용 및 `SAVE_FAILED` 완전 롤백 확인.
- [ ] **`DBG-F077` (`XPF-F014`)**: `runtime_benchmark.gd:51` `Loot.BLUEPRINTS.size() == 135` 갱신 및 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` 실행 시 `assets_valid == true`, **`exit 0`** 확인.
- [ ] **`IMP-F044` (`XPF-F014`)**: 6종 지역 세트 전부를 `Session.act("equip")` 순차 장착해 `Equipment.valid_slots(data) == true` 및 `active_4 == true` 6/6 통과 확인(`phase4_combat_test.gd` 딕셔너리 직접 주입 제거).
- [ ] **`IMP-F045` (`XPF-F014`)**: 135도안 G0~G6 전수 계산에서 신규 신발 `113`/`123`/`134` G6 방어력이 `5~9` 범위이며 동등급 방패·갑옷 이하임과 회귀 단언 추가 확인.
- [ ] **`IMP-F046` (`XPF-F014`)**: 정예 몬스터 기절 만료 직후 `imm_after >= 2.9`·재기절 거부, 보스 `0.25s` 간격 10회 기절 주입 시 `<= 0.35s` 초과 불가·`3.0s` 면역 진입 회귀 단언 통과 확인.
- [ ] **`DBG-F078` (`XPF-F016`)**: 빙결 둔화 보스 `roots` 및 둔화 `boar` `charge`에서 `|mark_fired_t - enemy_active_t| < 0.04s` 동기화 확인.
- [ ] **`DBG-F079` (`XPF-F016`)**: 정면 대치 `scarab` 등 방어형 몬스터 대상 화상 `5`·`thorns` 반사 `7` 피해가 방패 감쇄 없이 `5`·`7` 그대로 적용됨 확인.
- [ ] **`DBG-F080` (`XPF-F016`)**: 도트 사망 및 기절 직전 `_chain = true` 상태에서 10틱 진행 시 `_move == ""` 유지 및 보호막 완전 흡수 시 `health_changed` 발행 확인.
- [ ] **`IMP-F047` (`XPF-F016`)**: 비중독/중독 적 아군 쌍에 `healer.support("heal")` 호출 시 중독 아군 회복량 `0.65×` 억제 확인.
- [ ] **`DBG-F074` (`XPF-F015`)**: `hp_potion`/`atk_elixir` 사용 후 1초·만료 경과 시 `hud.art.info.consumables.items[id].remaining` 실시간 감소→`0.0` 및 가방 `UseItem_*` 버튼 재활성화 확인.
- [ ] **`DBG-F075` (`XPF-F015`)**: `Inventory -> Tabpotion` 연속 `AssignItem_*`/`UseItem_atk_elixir`/`UseItem_mp_potion` 클릭 직후 모달 DOM 텍스트·`disabled` 즉시 갱신 및 `Esc` 닫기 직후 `quick.position.y >= hero_bot - 0.5`(겹침 0px) 확인(`tests/phase4_ui_input.gd` DOM 단언 추가).
- [ ] **`IMP-F048` (`XPF-F015`)**: `item_092` 비교 문자열 부호가 배지/세트 표기와 일관되고, `slots=["mp_potion","hp_potion",""]` 시 가방 물약 탭 `"단축 슬롯 · 2"` 표기 및 `hp_potion` 슬롯 1~3 배정 확인.
- [ ] **`DBG-F081` (`XPF-F015`)**: 3해상도×3배율 9조합에서 9칸 전투바 `cd_rect.intersects(keycap_rect) == false` 및 `"기본 공격"`/21스킬 단축명 폭 `<= tile_w - 6` 확인 + `v060_phase4_hud_combat.png` 재캡처 육안 검수.
- [ ] **`DBG-F082` (`XPF-F015`)**: 9상태+여관버프+축하배너 활성 9조합에서 배지 9/9(또는 `+N`), `cel∩hero == false`, `cel∩loc == false`, `poi∩(hero|q) == false` 및 모달 오픈 중 배너 비차폐 재캡처 검수.

### 10.2 P1 권장 `Minor` 11건 및 연계 `IMP-F032` 완전 종결 체크리스트

- [ ] **`SEC-F014` (`IMP-F032` 종결 연계)**: 6종 변조 v5 뱅크(`v5_schema_float`, `v5_24_routes_no_diff`, `cons_extra_key`, `StringName` 3종)가 `seq=10` 정상 뱅크로 67/67 100% 폴백하고 구 액션 3종이 `StringName`을 거부함 확인.
- [ ] **`IMP-F052` (`IMP-F032` 종결 연계)**: `spec.md:179,185-196`, `tasks/volume_up_060.md:80-93`, `IMPLEMENTATION_SUMMARY.md:39`, `game/data/inn_rules.gd:2`에서 구 `slot-v4`/`12종`/`inn_buff {}`/`Schema v4 보존` 0건 및 정예/보스 면역 일치 확인.
- [ ] **`DBG-F083`**: `StatusEffects.tick()` `remaining=0.5, dt=3.0` → `1틱`, `burn 4s, dt=100.0` → `<=4틱`, `NAN`/`INF`/`shield(0.0)` 거부 단언 확인.
- [ ] **`DBG-F084`**: `ember` 비행 중 `arcane_tempest` 시전 시 원거리 적이 `["burn"]`만 획득(비누출) 확인.
- [ ] **`DBG-F085`**: 마을 영약→출발 정책(필드 전용 또는 이관) 및 중독 80/100 HP `hp_potion` 실제 회복량 `20`·토스트 수치 일치 확인.
- [ ] **`DBG-F086`**: 구 `interface.cfg`(`use_potion=KEY_2`, `skills=KEY_N`) 마이그레이션 보존·중복 0 및 `keycode=0, physical_keycode=KEY_SPACE` `remap == "key_reserved"` 확인.
- [ ] **`IMP-F049`**: 6세트 각각 무페널티 직업 `>= 1` 및 고유효과 12종 도달 가능 최대치·캡 정합 확인.
- [ ] **`IMP-F050`**: 지역별 G4 무기 DPS 단조성·`GEAR_PROFILES` 점검 및 `pierce=3` 시 `piercing_arrow`/`glacial_lance` `4/4` 적중·`ember` `area` 확장 확인.
- [ ] **`IMP-F051`**: 적 `shield`/`berserk` 적용 단위 회귀 및 21스킬 시전 효과음 매핑률 `21/21` 확인.
- [ ] **`IMP-F053`**: 공용 12스킬 트리 선행선 비관통/비중첩, 두루마리 `"개"` 단위·상점 6종 구매 불가 사유·`UseItem_*` 개별 문양·4세트 툴팁 2+4세트 병기 확인.
- [ ] **`IMP-F054`**: `tests/packaged_glyphs.gd` `checked_refs` 신규 23종 전수 등록, `hud_style.gd` `control_glyph()` 비존재 SVG 0건, `Assign0..3` `clip_text` 및 스킬 일러스트 선명도 확인.

### 10.3 공식 빌드 · 44종 QA · 79-SVG 스모크 · `--benchmark` · 유휴 `FOG_BENCH` · 시각 재캡처 최종 게이트

- [ ] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`**, 공식 QA **44/44+ PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS (`<TEMP>` 삭제, `dist/` 보존).
- [ ] `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`exit 0`** (`assets_valid == true`, `DBG-F077` 해소) 확인.
- [ ] `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` 유휴 단독 `FOG_BENCH` **`inc_p95 < 0.5ms`**, **`full_p95 < 2.0ms`** 무회귀 확인.
- [ ] Forward+ Vulkan 시각 캡처 4종 재촬영 육안 검수: `art/review/v060_phase4_skills_ui.png`, `art/review/v060_phase4_items_sets.png`, `art/review/v060_phase4_consumables_ui.png`, `art/review/v060_phase4_hud_combat.png`.
- [ ] `XPF-F013`~`XPF-F016` **4/4 `Resolved`** 전환, `IMP-F032` **`Resolved`** 완전 종결 및 활성 Cross-Pass Conflicts **0건**.

---

## 11. Final Decision

### Final Decision: **`HOLD`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`**
  - 본 Phase 4 감사에서 확인된 차단 `Major` 15건과 `Minor` 11건 모두 기획 모호성(`Needs Spec Clarification: 0건`)이나 모듈 전면 재작성(`Rewrite Module`)·Phase 분할(`Split Phase`) 사유가 아닙니다. 원인이 ① 신규 테스트(`phase4_combat_test.gd`·`tests/phase4_ui_input.gd`)의 국소 False-Green(딕셔너리 직접 주입·만료 후 재기절만 검사·스텁 컨텍스트·DOM 미검증)과 ② 기존 공유 경계(`_service_context()`, `_wallet_stamp()`, `_refresh()`, `runtime_benchmark.gd`, `enemy.take_hit()`, `monster_attack.gd`)와의 Phase 4 통합 누락에 명확히 국한되므로, Section 7의 P0 차단 항목(`Major 15건` + `XPF 4건`)과 P1 권장 항목(`Minor 11건`)을 일괄 시정·회귀 테스트 강화 후 **Phase 4 Re-audit #1**으로 진행(`Continue`)하는 것이 적합합니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 충족/미충족 근거)

1. **충족 항목 (기반 구축 · 연계 해소 · 공식 빌드/스모크 · 자산 위생)**:
   - **`Critical` Finding 0건**, **`Needs Spec Clarification` 0건**, **오탐(False Positive) 0건**, 기존 테스트 10종+보조 6종 단언 약화 **0건**.
   - 연계 이월 3건 중 **`IMP-F037` (`Resolved`)** 및 **`DBG-F073` (`Resolved`)** 완전 종결, **`IMP-F032`** 핵심 Save Schema v5 승격·v1~v4 원본 바이트 보존·무손실 이관·61/67 변조 폴백 완료(`Partially Resolved`).
   - 공식 빌드 `python scripts/build.py --target windows --output <TEMP> --test --smoke` **`rc=0`** (`381.186s`), **44/44 QA PASS**, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건, Windows 패키지(`250,740,633` B) **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 유휴 단독 `FOG_BENCH` (`inc_p95=0.030ms < 0.5ms`, `full_p95=0.715ms < 2.0ms`), 309 GLB·135 PNG·79 SVG·`game/` `.blend*` 0건 확인.
2. **미충족 차단 항목 (`HOLD` 사유)**:
   - **Pass 3 Security 차단 `Major` 1건 (`SEC-F013`)**: `main.gd:_service_context()`의 전투 중 `{}` 반환과 `session.gd:884-888` Fail-Open이 맞물려 표석·치유사·필드상인 근접 전투 중 `return_scroll`로 즉시 마을 탈출 가능(`combat_lock`/`error_layer` 포함).
   - **Pass 1/Pass 2 차단 `Major` 14건**: `IMP-F044`(`set_swamp` 4세트 불가), `IMP-F045`(신발 `113/123/134` 방어 `63~73` 폭증), `IMP-F046`(정예 기절 면역 누락·보스 무한 스턴락), `IMP-F047`(적 치유사 중독 억제 0%), `IMP-F048`(`DELTA_CDR` 역전·`hp_potion` 슬롯 2/3 오표시), `DBG-F074`(소모품 6종 쿨다운 영구 동결), `DBG-F075`(`_wallet_stamp()` 모달 동결·닫기 후 27px 겹침), `DBG-F076`(`return_scroll` 귀환 정리·단일 커밋 누락), `DBG-F077`(`runtime_benchmark.gd:51` `== 90` `--benchmark` `exit 3` 파손), `DBG-F078`(빙결 텔레그래프 탈동기화), `DBG-F079`(방어형 DoT/반사 64% 감쇄), `DBG-F080`(도트 사망/기절 콤보 오발), `DBG-F081`(9칸 전투바 쿨다운 차폐·`800×600·150%` 절단), `DBG-F082`(배지 `4~5/9` 탈락·축하 배너 모달 차폐·`GuardianPoi` 겹침).
   - **활성 Cross-Pass Conflicts 4건 (`XPF-F013` ~ `XPF-F016`)**: 4개 핵심 영역 모두 Pass 1 완료 주장과 Pass 2/Pass 3 실측 결함·False-Green이 충돌해 `Hold` 상태.

#### Remaining Risks & Phase 5 Entry Gate

- **Phase 5 진입 보류**: 위 차단 `Major` 15건(`SEC-F013` 포함)과 활성 Cross-Pass Conflicts 4건(`XPF-F013`~`XPF-F016`)은 Phase 5(다종 무리·웨이브·네임드 18종·보스 2페이즈)가 직접 의존하는 전투·상태이상·장비·소모품·HUD·보안 기반이므로 미해소 상태로 Phase 5에 착수할 수 없습니다.
- **Re-audit #1 통과 조건**: Section 7.1 P0 차단 15건(+ 4 XPF) 필수 시정 및 Section 7.2 P1 권장 11건(`IMP-F032` 완전 종결 포함) 일괄 정비 후, Section 10 체크리스트(강화된 회귀 테스트·공식 44+ QA·Windows 79-SVG 스모크·`--benchmark` `exit 0`·유휴 `FOG_BENCH`·시각 재캡처 4종)를 통과해 **Phase 4 Re-audit #1 `PASS`**를 획득하면 Phase 5에 진입합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 4에서 135도안·45 GLB/PNG·79 SVG·21스킬·소모품 6종·상태이상 프레임워크·Save Schema v5 승격의 뼈대가 구축되었고, 연계 이월 **`IMP-F037`·`DBG-F073`이 완전 `Resolved`**, 공식 빌드·QA **44/44 PASS**(`381.186s`)·Windows 79-SVG 스모크·유휴 `FOG_BENCH`(`inc_p95=0.030ms`, `full_p95=0.715ms`)를 통과했습니다.

다만 독립 교차 검증에서 **Pass 3 보안 차단 `SEC-F013` 포함 `Major` 15건, 활성 Cross-Pass Conflicts 4건(`XPF-F013`~`XPF-F016`), 권장 `Minor` 11건**과 신규 테스트 False-Green 3개소가 확인되어 본 회차는 **`HOLD`**(`Repeated Failure Diagnosis: Continue`)로 판정했습니다. 아래 프롬프트를 사용해 `docs/audit/audit_report_11.md`의 각 Finding을 프로젝트 기준 문서 및 실제 코드와 대조해 시정하고, 회귀 테스트 강화·공식 검증·시각 재캡처 결과를 기록한 뒤 **Phase 4 Re-audit #1**을 진행해 주세요.

```text
docs/audit/audit_report_11.md의 v0.6.0 Phase 4 최종 감사 결과(최종 판정: HOLD, Repeated Failure Diagnosis: Continue; 연계 이월 IMP-F037·DBG-F073 Resolved, IMP-F032 Partially Resolved; Phase 4 신규 26건 [Major 15, Minor 11] + Cross-Pass Conflicts 4건 [XPF-F013~F016], Needs Spec Clarification 0건)를 읽으세요.
각 Finding을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, DESIGN_DECISIONS.md, IMPLEMENTATION_SUMMARY.md, BUILD_GUIDE.md) 및 실제 코드와 대조한 뒤, Phase 5 진입 전 아래 P0 차단 Major 15건(XPF-F013~F016 연계)과 P1 권장 Minor 11건(IMP-F032 완전 종결 포함)을 순서대로 시정해 주세요.

[P0 필수 시정 — Major 15건 + Cross-Pass Conflicts 4건 (Phase 4 PASS 차단)]
1. 보안·귀환 경계 (XPF-F013):
   - SEC-F013 (main.gd:309-320, session.gd:854,884-888, hud_potion.gd:26-27): 전투 중 필드 서비스 차단 시 _service_context()가 {} 대신 id="" + "route" + "in_combat": has_field_threat() or combat_lock > 0.0을 반환하게 하고, session.gd에서 context.is_empty()/route 불일치 UNAVAILABLE 및 in_combat 기본값 true로 Fail-Closed 전환하며 가방 UI에도 전투 중 비활성화를 표시하세요. 실 main.tscn 4조건(표석/치유사/상인 2m 내 전투, combat_lock>0, error_layer, context=={}) 거부 회귀를 추가하세요.
   - DBG-F076 (main.gd:529-545, session.gd:884-905): return_scroll에 선택적 fog_bytes 검증·반영과 _prune_receipts(next)를 통합해 단일 _commit(next)(changed_emits==1)로 처리하고, main.gd에 director.flush_rest()/halted=true/set_physics_process(false)·player.interrupt_action()·hud.transitioning=true를 표준 귀환과 동일하게 정렬하세요.

2. 벤치마크·아이템/세트·기절 면역 (XPF-F014):
   - DBG-F077 (game/scripts/runtime_benchmark.gd:51): Loot.BLUEPRINTS.size() == 90을 135로 갱신해 --benchmark 완주 exit 0을 복구하세요.
   - IMP-F044 (loot_rules.gd:81-85, item_catalog.json:2692-2771, phase4_combat_test.gd:99-111): set_swamp 방패 116을 비충돌 부위(예: 119 투구)로 교체하고 item_catalog.json set_id를 동기화하며, phase4_combat_test.gd의 딕셔너리 직접 주입을 실제 Equipment.equip() + valid_slots() 6/6 검증으로 교체하세요.
   - IMP-F045 (item_catalog.json 113/123/134, item_expansion_test.gd): 신규 신발 113/123/134 modifiers.defense를 0.10/0.12/0.13 수준(G6 방어 5~9)으로 조정하고 신발/장신구 방어력 <= 동등급 방패 최대 방어력 회귀 단언을 추가하세요.
   - IMP-F046 (status_effects.gd:27-59,87-92, enemy.gd:62,68-74,93, phase4_combat_test.gd:55-64): StatusEffects.apply()에 is_elite를 전달(was_heavy := is_boss or is_mini or is_elite)하고 활성 기절 중 stun 재갱신을 거부해 무한 스턴락을 차단하며, 정예 3.0s 면역·보스 0.25s 간격 10회 연속 기절 상한 회귀 단언을 추가하세요.

3. 공용 상태이상 실전투 통합 (XPF-F016):
   - DBG-F078 (monster_attack.gd:294-340): age 진행에 StatusEffects.attack_cadence_mult(owner_enemy.statuses)(지속 풀 제외)를 적용해 빙결 둔화 중 적 시전과 바닥 예고/돌진 히트박스 시계를 동기화(|mark_fired_t - enemy_active_t| < 0.04s)하세요.
   - DBG-F079 (enemy.gd:160-161,745-755, player.gd:1082): enemy.take_hit()에 bypass_guard: bool = false를 추가해 내부 DoT와 thorns 반사가 전방 방어형 9종의 방패 64% 감쇄·타격음·DoT 경직을 받지 않게 수정하세요.
   - DBG-F080 (player.gd:252-258,444-453,478-479,508): 도트 사망 및 apply_status("stun") 성공 시 interrupt_action()을 호출(보호막 완전 흡수 시 health_changed.emit)하고, 508행 _advance_action_frame()에 hp > 0 and _hurt_lock <= 0.0 and not StatusEffects.is_stunned(statuses) 가드를 추가하세요.
   - IMP-F047 (enemy.gd:741): 적 치유사 support("heal") 회복량에 StatusEffects.heal_mult(ally.statuses)(0.65×)를 연동하세요.

4. 소모품·HUD·모달·9칸 전투바 UX/시각 (XPF-F015):
   - DBG-F074 (main.gd:322-347): _refresh()에 data["consumables"] = Potions.consumables_view(session._data, session._consumable_cooldowns)를 매 갱신 병합해 소모품 6종 쿨다운 실시간 감소 및 가방 UseItem_* 재활성화를 복구하세요.
   - DBG-F075 (hud.gd:120-130,218-228,302-321, tests/phase4_ui_input.gd:74-75): _wallet_stamp()에 consumables·mp/max_mp/active_statuses를 추가하고 _section_change() 스탬프 갱신 및 close_panel() _layout() 호출을 추가하세요. tests/phase4_ui_input.gd에 실제 모달 DOM 갱신과 Esc 닫기 후 I/K/M/Esc-배지 0px 겹침 단언을 추가하세요.
   - IMP-F048 (session_ko.tres:336, equipment.gd:181, hud_potion.gd:35-42): DELTA_CDR 부호를 배지/세트 표기와 통일하고, hud_potion.gd hp_potion에 실제 슬롯 키 표기 및 슬롯 1~3 배정 버튼(AssignPotion 호환 유지)을 제공하세요.
   - DBG-F081 (hud_art.gd:268,279-306,339-357): 9칸 전투바 쿨다운을 반투명 스크림 + 키캡 비중첩(cd∩keycap==false 9/9)으로 수정하고 label_pt를 동적 조정해 800×600·150% 라벨 무절단을 확보하세요.
   - DBG-F082 (hud_art.gd:81-83,138-156, hud.gd:715-758, guardian_poi.gd:46,56-64): 상태 배지 2행 래핑 또는 +N 오버플로 칩 + hero_height() 연동, open_panel() 시 축하 배너 숨김 및 상단 HUD 사이 클램프, GuardianPoi 회피 사각형에 영웅 카드·quick·위치 패널을 추가하세요.

[P1 일괄 정비 권장 — Minor 11건 (IMP-F032 완전 종결 포함)]
- SEC-F014 (slot_store.gd:66,115,132,150, potions.gd:84-106, progression.gd:374,399, session.gd:714,744,747): v5 _read() 6종 경계(schema is int, v5 30노선+difficulty_selected 필수, cons.size()==2, StringName 키/직업 차단) 보강 및 구 액션 3종 is String 가드 추가.
- IMP-F052 (spec.md:179,185-196, tasks/volume_up_060.md:80-93, IMPLEMENTATION_SUMMARY.md:39, inn_rules.gd:2): Save Schema v5 파일명·필드·inn_buff:String·이동상인 18~19종·정예/보스 3.0s 면역·구 주석을 기준 문서와 양방향 동기화.
- DBG-F083 (status_effects.gd:31-32,47-50,62-93): is_finite() 가드, shield(<=0) 거부, eff_dt=minf(dt, remaining) 틱 상한, 47-50행 중복 정리.
- DBG-F084 (player.gd:1050): `if not projectile and _move == "arcane_tempest":`로 투사체 chill 누출 차단.
- DBG-F085 (main.gd:165-198, session.gd:873-883,920-933, player.gd:236-237): 영약 필드 전용 제한(또는 _enter() 이관) 및 중독 hp_potion heal_mult 선반영 후 클램프·토스트 수치 일치.
- DBG-F086 (hud_settings.gd:58-64,73-84,95-100): 구 interface.cfg 미저장 신규 기본 액션 우선 이동(사용자 use_potion/skills 보존) 및 physical_keycode-전용 KEY_SPACE 가드 차단.
- IMP-F049 (item_catalog.json, loot_rules.gd:60-96): 6세트 무기-갑옷 직업 적성 3직업 균형 정렬 및 burn/poison/stun_chance 캡 도달 정합.
- IMP-F050 (loot_rules.gd, item_catalog.json, combat_moves.gd, player.gd:870,919,957,965): 신규 무기 이중 승산 지역 DPS 역전 조정·GEAR_PROFILES 보강, piercing_arrow/glacial_lance 장비 pierce 반영·deepest 등록·ember area 연동.
- IMP-F051 (enemy.gd:745-757, monster_attack.gd:330, player.gd:681-686, main.gd:811-827): 적 shield/berserk 피해 공식 연결 및 7종 누락 스킬 효과음 매핑(21/21).
- IMP-F053 (progression.gd:25-38, hud_skill_graph.gd:60-79, hud_potion.gd:77,125-130, hud_ko.tres:395, hud_shell.gd:182): 12공용 스킬 트리 선행선 관통/중첩 해소, 비-물약 단위("개")·상점 5종 구매 불가 사유·UseItem_* 고유 문양·4세트 툴팁 2+4세트 병기.
- IMP-F054 (tests/packaged_glyphs.gd:23-25, hud_style.gd:52-64, hud_growth.gd:94-95,143-147, build_glyphs.py:92): checked_refs 신규 스킬 12종 추가, control_glyph() 비존재 SVG 6건 실존 매핑, Assign0..3 clip_text+OVERRUN_TRIM_ELLIPSIS 및 스킬 일러스트 선명도 개선.

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. 시정 후 아래 명령으로 전체 회귀·패키지 스모크·벤치마크·성능을 검증하고 Forward+ Vulkan 시각 캡처 4종(art/review/v060_phase4_{skills_ui,items_sets,consumables_ui,hud_combat}.png)을 재촬영·검수한 뒤 결과를 기록해 주세요:
- python scripts/build.py --target windows --output <TEMP> --test --smoke (실행 후 <TEMP> 삭제, dist/ 보존, 44/44+ QA PASS 및 PACKED_GLYPHS windows 79 loaded, 0 failures 확인)
- godot --headless --path game --fixed-fps 60 -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1 (assets_valid == true, exit 0 확인)
- godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd (유휴 FOG_BENCH inc_p95 < 0.5ms, full_p95 < 2.0ms 무회귀 확인)
```
