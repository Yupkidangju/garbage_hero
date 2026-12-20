# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 5 Re-audit #1 최종 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 5 Re-audit #1** (14차 보고서, 직전 `docs/audit/audit_report_13.md` `HOLD` 시정본 전수 재감사 및 Phase 6 진입 게이트 판정) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` `config/version="0.5.0"`) + 미커밋·미추적 작업본 (본 보고서 작성 직전 `git status --short` **735건**: 수정 추적 **87개** · 미추적 **648개**; 13차 734건 대비 미추적 `+1` [`docs/audit/audit_report_13.md`], 수정 파일 목록 동일 87개 유지[`game/scripts/field_director.gd`, `game/scripts/enemy.gd`, `game/scripts/monster_attack.gd`, `game/scripts/monster_model.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/hud_art.gd`, `game/scripts/minimap.gd`, `game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd`, `BUILD_GUIDE.md`, `spec.md`, `IMPLEMENTATION_SUMMARY.md`, `tasks/volume_up_060.md`, `art/review/v060_phase5_{named_pack,boss_phase2}.png` 갱신]; `game/scripts/slot_store.gd` Phase 5 전체 무변경 390줄 유지 [`SHA-256: CD889E66...`, Save Schema v5 보존]; 본 보고서 작성 후 **736건** [수정 87 · 미추적 649] 예상) |
| **기준 문서** | `docs/audit/audit_report_13.md`, `docs/audit/audit_report_12.md`, `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `tasks/volume_up_060.md` (Section 3·8·8.1·9·9.1), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 단일 통합 빌드·공식 46종 QA·Windows 79-SVG 패키지 스모크·단독 `--benchmark` 41액터·유휴 단독 `FOG_BENCH`·독립 런타임 교차 프로브 및 Forward+ Vulkan 시각 재캡처 2종 직접 육안 검수) |
| **자산 실측** | `game/assets/models/` 전체 GLB **309종** (`items/` **135종**, `field/` 55종, `village/` 40종 등), `game/assets/ui/items/item_000..134.png` **135종** (`384×384` RGBA), `game/assets/ui/glyphs/*.svg` **79종** (`.import` 79/79, Windows 패키지 동적 스모크 `79 loaded, 0 failures`), `game/` 내 `.blend*` **0건**, UI 17개 스크립트 `STRAY_KO_IN_UI=0` |
| **공식 빌드 · 46종 QA · 79-SVG 스모크** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 통합 실행 → **`BUILD_RC=0`**, 소요 **`821.930s`** (13분 41.9초), 총 로그 **`4,249`줄**, **`STRICT_HITS=0`** (`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` **0건**), 공식 QA **46/46 PASS (`0 failures`)** (등록 QA **45종** + `tests/benchmark_cancel.gd` [`BENCHMARK_CANCEL paused=true actors=41 prior_samples=10`]), Windows 패키지 `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,823,862` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `Packaged windows game started, created a mage via the title and continued it.`, `<TEMP>` 삭제 완료(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` · 유휴 `FOG_BENCH`** | 완전 유휴 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` → **`rc=0`** (`10.851s`, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 146`, `median_ms: 7.027`, `p95_ms: 11.649`, `p99_ms: 12.637`; `#160` 독립 `rc=0, assets_valid=true, min/max_actors=41, frames=136, median_ms=4.894` 일치); 완전 유휴 단독 `FOG_BENCH` → **`rc=0`** (`0.295s`, `FOG_OF_WAR checks=33 failures=0`, **`inc_median_ms=0.023`**, **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_median_ms=0.618`**, **`full_p95_ms=0.842 (< 2.0ms)`**; 빌드 중 `inc_med=0.030/p95=0.037, full_med=0.549/p95=0.575`) |
| **기존 15건 + XPF 3건 Re-audit #1** | 13차 기존 15건 중 **`Resolved` 14건** (**Major 6/6 100% 해소** + **Minor 8/8 100% 해소**) + **`Verified` *(Obs 유지)* 1건** (`IMP-F065`) · `Partially Resolved` **0건** · `Still Open` **0건** · `Regressed` **0건**; Cross-Pass Conflicts **3/3 (`XPF-F017`~`XPF-F019`) 100% `Resolved`** (활성 충돌 **0건**); 직전 13차 Part A 종결 **7/7** 무회귀 유지 |
| **Re-audit #1 신규 발견** | **1건** = 비차단 `Minor` Known Issue **1건** (**`DBG-F096`**, `Pass 2 — Debug`, `Status: Needs Fix`: 호위 미출현 단독 필드보스 `boss.pack_id == ""` 사망 시 2페이즈 소환수 즉시 정리 누락); 신규 Critical / Major / Security / Cross-Pass Findings **0건**, 오탐 **0건**, 기존 테스트 약화 **0건** |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` §9·§16·§17 기준 · `Repeated Failure Diagnosis`: **`Continue`** — Critical **0**, 활성 Major **0** [6/6 해소], Security 잔존 **0** [`SEC-F015` 해소 + Save Schema v5 `slot_store.gd` 무변경], `Needs Spec Clarification` **0**, 활성 Cross-Pass Conflicts **0** [3/3 해소], 공식 46/46 QA·79-SVG 스모크·`--benchmark` 41액터·유휴 `FOG_BENCH`·시각 재캡처 2종 전수 PASS; 신규 비차단 `Minor` Known Issue 1건 **`DBG-F096`**은 §9에 따라 Section 8.2 `Known Issues`로 명시 이관하고 Phase 6 착수 초입 2줄 선행 정리를 권고 → **Phase 6 진입 승인**) |

### Phase 5 Re-audit #1 상태 전이 요약표 (기존 15건 + 신규 1건 + XPF 3건 + Part A 7/7 유지)

| 구분 | 직전 상태 (`audit_report_13`) | 14차 Re-audit #1 상태 | 건수 | 해당 Finding ID |
| --- | --- | --- | ---: | --- |
| **Part A 종결 유지 (별도 추적, 7건)** | `Resolved` 7 (7/7 종결) | **`Resolved` 7 (7/7 무회귀 유지)** | **7** | `IMP-F055`, `IMP-F056`, `IMP-F049`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089` |
| **Pass 1 기존 (8건)** | `Needs Fix` 7 (Major 2, Minor 5) / `Verified` *(Obs)* 1 | **`Resolved` 7** / **`Verified` *(Obs 유지)* 1** | **8** | `Resolved`: `IMP-F058`, `IMP-F059` (Major 2/2), `IMP-F060`~`064` (Minor 5/5) / `Verified` *(Obs)*: `IMP-F065` (Info 1) |
| **Pass 2 기존 (6건)** | `Needs Fix` 6 (Major 3, Minor 3) | **`Resolved` 6** | **6** | `Resolved`: `DBG-F090`, `DBG-F091`, `DBG-F092` (Major 3/3), `DBG-F093`, `DBG-F094`, `DBG-F095` (Minor 3/3) |
| **Pass 3 기존 (1건)** | `Needs Fix` 1 (Major 1) | **`Resolved` 1** | **1** | `Resolved`: `SEC-F015` (Major 1/1) |
| **기존 Individual 합계 (15건)** | **`Needs Fix` 14 (Major 6, Minor 8) / `Verified` 1** | **`Resolved` 14 / `Verified` *(Obs)* 1** | **15** | **Major 6/6 (100%) + Minor 8/8 (100%) 해소, `Partially Resolved` 0, `Still Open` 0, `Regressed` 0** |
| **14차 신규 Pass 1 (0건)** | — *(신규)* | — | **0** | 없음 |
| **14차 신규 Pass 2 (1건)** | — *(신규)* | **`Needs Fix` *(Known)* 1** | **1** | Known (`Minor`): **`DBG-F096`** (단독 필드보스 `boss.pack_id == ""` 사망 시 2페이즈 소환수 즉시 정리 누락) |
| **14차 신규 Pass 3 (0건)** | — *(신규)* | — | **0** | 없음 *(보안 차단 0, 보안 잔존 0)* |
| **Phase 5 누적 Individual 합계** | 기존 15 + 신규 1 | **`Resolved` 14 / `Needs Fix` *(Known)* 1 / `Verified` *(Obs)* 1** | **16** | `IMP-F058`~`065` (8), `DBG-F090`~`096` (7), `SEC-F015` (1) |
| **Cross-Pass Conflicts (별도, 3건)** | 활성 `Hold` 3건 (`Major` 3) | **`Resolved` 3 (활성 0건)** | **3** | `XPF-F017`, `XPF-F018`, `XPF-F019` (3/3 `Resolved`) |

### Phase 5 누적 Pass별 · 심각도별 집계 (기존 15건 + 14차 신규 1건 = 누적 Individual 16건)

| Audit Pass | Critical | Major | Minor | Info | 누적 합계 | 활성 잔여 (비차단 Known Issue · Obs 포함) | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **2** *(2/2 해소)* | **5** *(5/5 해소)* | **1** *(Obs 유지)* | **8** | 차단 **0** / 비차단 Known **0** / Obs **1** (`IMP-F065`) | `IMP-F058` ~ `IMP-F065` |
| Pass 2: Debug Review | 0 | **3** *(3/3 해소)* | **4** *(3 해소 · 1 신규 Known)* | 0 | **7** | 차단 **0** / 비차단 Known **1** (**`DBG-F096`**) | `DBG-F090` ~ `DBG-F096` |
| Pass 3: Security & Packaging Review | 0 | **1** *(1/1 해소)* | 0 | 0 | **1** | 차단 **0** / 보안 잔존 **0** | `SEC-F015` |
| **Phase 5 누적 Individual 합계** | **0** | **6** *(활성 **0**)* | **9** *(8 해소 · 1 신규 Known)* | **1** *(Obs)* | **16** | **차단 0 / 비차단 Known 1 (`DBG-F096`) / 비차단 Obs 1 (`IMP-F065`)** | **기존 15 + 신규 1 = 16 (`8 + 7 + 1 = 16`)** |
| Cross-Pass Conflicts *(별도 집계)* | — | **3** *(3/3 해소)* | — | — | **3** | **활성 충돌 0건** (`XPF-F017`~`XPF-F019` 전원 `Resolved`) | `XPF-F017` ~ `XPF-F019` |
| Part A 종결 유지 *(별도 집계)* | 0 | 0 | **4** *(+`IMP-F049`)* | **2** | **7** | **잔여 0건** (`IMP-F055`~`057`, `DBG-F087`~`089`, `IMP-F049` 7/7 무회귀) | `IMP-F055`~`057`, `DBG-F087`~`089`, `IMP-F049` |

### Phase 5 Re-audit #1 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 / 16 기준, 누적 Individual 16건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Resolved` *(`Verified` 전환 종결)* | **14** | **Major 6**, **Minor 8** | **Major (6/6)**: `IMP-F058`, `IMP-F059`, `DBG-F090`, `DBG-F091`, `DBG-F092`, `SEC-F015` / **Minor (8/8)**: `IMP-F060`, `IMP-F061`, `IMP-F062`, `IMP-F063`, `IMP-F064`, `DBG-F093`, `DBG-F094`, `DBG-F095` |
| `Needs Fix` *(비차단 Known Issue)* | **1** | **Minor 1** | **`DBG-F096`** (호위 미출현 단독 필드보스 `boss.pack_id == ""` 사망 시 2페이즈 소환수 즉시 정리 누락 — Phase 6 착수 초입 2줄 선행 정리 권고) |
| `Verified` *(비차단 Observation)* | **1** | **Info 1** | **`IMP-F065`** (`boss > named_boss` HUD/미니맵 우선순위 일관성 및 `route.trace` 합산 관찰 유지 — 기존 9차 Obs `IMP-F043`과 함께 Section 8.2 유지) |
| `Partially Resolved` | **0** | — | 없음 |
| `Still Open` | **0** | — | 없음 |
| `Regressed` | **0** | — | 없음 |
| `Needs Documentation Recovery` | **0** | — | 없음 |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(14차 신규)* | **0** | — | 신규 0건 *(기존 Phase 6 장기 이월 4건 `DBG-F064`·`DBG-F054`·`DBG-F036`·`SEC-F007` 및 기존 Obs `IMP-F043`은 Section 8 유지)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `PASS`)* |
| **Phase 5 누적 Individual 합계** | **16** | **Critical 0 / Major 6 / Minor 9 / Info 1** | **전수 일치 (`14 + 1 + 1 = 16`, `8 + 7 + 1 = 16`)** |
| *(별도 집계)* Cross-Pass Conflicts `Resolved` | **3** | **Major 3** *(전원 해소)* | `XPF-F017`, `XPF-F018`, `XPF-F019` (활성 충돌 **0건**) |
| *(별도 집계)* Part A 종결 `Resolved` 유지 | **7** | **Minor 5**, **Info 2** | `IMP-F055`, `IMP-F056`, `IMP-F049`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089` (7/7 무회귀) |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 데이터 정의: JSON (`game/data/item_catalog.json`, 135도안), GDScript 데이터 모듈(`encounters.gd`, `status_effects.gd`, `loot_rules.gd`, `potions.gd`, `progression.gd`, `combat_moves.gd`, `inn_rules.gd`, `region_contracts.gd`, `monsters.gd`), 한국어 번역 리소스(`*.tres`: `expedition_ko.tres`, `monsters_ko.tres`, `hud_ko.tres`, `session_ko.tres` 등)
  - 셰이더: Godot Shader Language (`game/scripts/world/{contact,landscape,painted,village_prop,water}.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (재촬영 시각 캡처 2종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 5 Re-audit #1 실측)**:
  - 3D GLB 에셋: `game/assets/models/` 전체 **309종 GLB** (`items/` **135종**, `field/` 55종, `village/` 40종 등), `game/` 내 `.blend*` 파일 **0건**.
  - 2D 아이템 아이콘: `game/assets/ui/items/item_000..134.png` **135종** (`384×384` RGBA·`.import` 완비).
  - UI SVG 글리프: `game/assets/ui/glyphs/*.svg` 총 **79종 SVG** (`.import` 79/79 완비, Windows 패키지 동적 스모크 `79 loaded, 0 failures`), UI 17개 스크립트 `STRAY_KO_IN_UI=0`.
- **재감사 범위 및 읽기 전용 무오염 준수**:
  - 본 **Phase 5 Re-audit #1**은 `docs/audit/audit_report_13.md`의 **기존 15 Individual Findings**(`IMP-F058`~`065`, `DBG-F090`~`095`, `SEC-F015`), **3 Cross-Pass Conflicts**(`XPF-F017`~`019`), Section 10 정량 게이트 전 항목, 직전 13차 Part A 7/7 및 Save Schema v5(`slot_store.gd` 390줄 무변경) 비회귀, 단일 통합 빌드 + 공식 **46종 QA** + Windows **79-SVG 패키지 스모크**, 완전 유휴 단독 **`--benchmark`**(41액터), 완전 유휴 단독 **`FOG_BENCH`**, 3개 도메인(`#158`·`#159`·`#160`) + `p4-verifier` 교차 독립 런타임 프로브, Forward+ Vulkan 재촬영 시각 캡처 2종 육안 검수, 테스트 비약화 및 사각지대 해소 감사를 전수 수행했습니다.
  - `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`13.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제(`CLEANED_EXISTS=False`)했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 5 Re-audit #1 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_13.md`, `docs/audit/audit_report_12.md`, `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md` | 13차 Phase 5 `HOLD` 15 Individual + 3 XPF 원제·심각도·Section 10 정량 게이트 전수 대조, 마지막 ID(`IMP-F065`, `DBG-F095`, `SEC-F015`, `XPF-F019`) 연속성 및 Part A 7/7·Phase 6 장기 이월 4건·기존 Obs `IMP-F043` 확인 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 9.1(`400-418`행) 감사 #13 시정 계획·14/14 시정 내역·검증 기록 대조 — 코드·테스트·시각 캡처 2종 실측과 1:1 정합 확인(단독 보스 `pack_id == ""` 엣지는 신규 `DBG-F096` 분리) |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:5` `"Schema v5 확정 계약"`·`spec.md:9` Phase 5 시정 계약(`MAX_EVENT_OVERFLOW = 6` `named_boss` 포함, `entry >= 28m`, `boss_key` 결정적 호위 영수증 `"%s-esc-%d"`, 전투 소환수 무보상·본체 사망 시 즉시 정리, 수변 회전 빔 전장 표시 및 `layer 1` 벽 차단, `benchmark_mode` 41액터)·`spec.md:10` 적 보호막 계약과 실제 구현 대조(**`IMP-F064` `Resolved`**; 단독 보스 즉시 정리 부분 불일치는 `DBG-F096`으로 분리) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `IMPLEMENTATION_SUMMARY.md:49` `PHASE4_UI_INPUT` 헤드리스 `116/0` / Vulkan `--capture 123/0` 구분 병기 및 `L64` 감사 #13 시정 완료·`46/46 PASS`·`PHASE5_ENCOUNTERS 619/0`·`PHASE5_COMBAT_UI 27/0(Vulkan 30/0)` 동기화 확인(**`IMP-F064` `Resolved`**) |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:62` 공식 등록 QA **45종**(`game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd` 포함) + `tests/benchmark_cancel.gd` = **총 46종**으로 `scripts/build.py:24-39`와 1:1 일치 확인(**`IMP-F064` `Resolved`**) |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8 무BOM·LF·i18n 외부화(`AGENTS.md §8.1`, `STRAY_KO_IN_UI=0`), 3-Pass 재감사 및 Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16, 17 규격 100% 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 및 `benchmark_mode=true` 41액터 보존 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~13.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 87개 · 미추적 648개 = 총 735건)

> 본 보고서(`docs/audit/audit_report_14.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 13차 감사(수정 87개 · 미추적 647개 = 734건) 대비 13차 보고서 발행(`docs/audit/audit_report_13.md`)으로 **미추적 `+1`개**가 추가되어 총 **735건**이며, 수정 추적 파일 수는 동일 **87개**를 유지했습니다(Phase 5 감사 #13 시정에서 기존 수정/미추적 범위 내 `game/scripts/field_director.gd`, `game/scripts/enemy.gd`, `game/scripts/monster_attack.gd`, `game/scripts/monster_model.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/hud_art.gd`, `game/scripts/minimap.gd`, `game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd`, `BUILD_GUIDE.md`, `spec.md`, `IMPLEMENTATION_SUMMARY.md`, `tasks/volume_up_060.md`, `art/review/v060_phase5_{named_pack,boss_phase2}.png`가 갱신됨; 본 보고서 작성 후 **736건** [수정 87 · 미추적 649] 예상). **`game/scripts/slot_store.gd`**는 Phase 5 전체 기간 중 **0줄 무변경(390줄 유지, `SHA-256: CD889E66...`, Save Schema v5 보존)**입니다.

- **수정 파일 (87개 — 13차와 동일 목록 유지)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py` (공식 등록 QA **45종** + `tests/benchmark_cancel.gd` = **46종**)
  - **데이터 · 번역 (14)**: `game/data/combat_moves.gd`, `game/data/expedition_ko.tres`, `game/data/hud_ko.tres`, `game/data/item_catalog.json`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/monsters_ko.tres`, `game/data/potion_ko.tres`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`, `game/data/session_ko.tres`
  - **게임 런타임 소스 (29)**:
    - `game/scripts/` (22): `area_map.gd`, **`enemy.gd`**, `equipment.gd`, **`field_director.gd`**, `guardian_poi.gd`, `hero_projectile.gd`, `hud.gd`, **`hud_art.gd`**, `hud_growth.gd`, `hud_potion.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, `main.gd`, **`monster_attack.gd`**, **`monster_model.gd`**, **`player.gd`**, `runtime_benchmark.gd`, **`session.gd`**, `slot_store.gd` *(Phase 5 전체 무변경, 390줄·`SHA-256: CD889E66...`·Schema v5 유지)*, `world.gd`
    - `game/scripts/world/` (7): `collision_surface.gd`, `field_layout.gd`, `fields.gd`, `height.gd`, `scenery_mesh.gd`, `terrain.gd`, `village.gd`
  - **테스트 (27)**:
    - `game/tests/` (18): `appraisal_test.gd`, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `equipment_test.gd`, `expansion_030_test.gd`, `expansion_session_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `potions_test.gd`, `progression_test.gd`, `quest_book_test.gd`, `save_guard_test.gd`, `session_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (9): `area_map.gd`, `field_services_input.gd`, `jobs_combat.gd`, `packaged_glyphs.gd`, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (10)**: `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, `game/assets/ui/glyphs/bow.svg`, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`, `game/assets/ui/glyphs/shield.svg`, `game/assets/ui/glyphs/skill_point.svg`, `game/assets/ui/glyphs/staff.svg`
  - *(수정 합계 검산: `5 + 2 + 14 + 29 + 27 + 10 = 87`)*
- **신규 미추적 파일 (648개 — 13차 647개 + `audit_report_13.md` 1개)**:
  - **기획서 (1)**: **`tasks/volume_up_060.md`** (Section 9.1 시정 내역 갱신)
  - **과거 감사 보고서 (9 — `+1`: `audit_report_13.md`)**: `docs/audit/audit_report_5.md` ~ `docs/audit/audit_report_13.md`
  - **Phase 2~5 신규 런타임 · 테스트 (24)**:
    - 데이터 (6): `game/data/inn_rules.gd(.uid)`, `game/data/status_effects.gd(.uid)`, `game/data/encounters.gd(.uid)`
    - 런타임 스크립트 (8): **`game/scripts/minimap.gd`**`(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/scripts/world/village_interior.gd(.uid)`, `game/scripts/world/village_layout.gd(.uid)`
    - 테스트 (10): `game/tests/fog_of_war_test.gd(.uid)`, `game/tests/phase4_combat_test.gd(.uid)`, **`game/tests/phase5_encounters_test.gd`**`(.uid)`, `tests/minimap_fow.gd`, `tests/phase4_ui_input.gd`, **`tests/phase5_combat_ui.gd`**, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (16)**: Phase 1(3) + Phase 2(3) + Phase 3(3) + Phase 4(4) + Phase 5(3: **`art/review/v060_phase5_named_pack.png`**·**`art/review/v060_phase5_boss_phase2.png`** 재촬영 갱신, `art/review/v060_phase5_wave_ambush.png` 유지)
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/*.blend` (31), `art/blender/village_assets_v060.py` + `art/blender/village/*.blend` (21)
  - **게임 3D/2D 에셋 (544)**: `game/assets/models/field/` (186), `game/assets/models/village/` (126), `game/assets/models/items/` (90: 신규 45 GLB + 45 `.import`), `game/assets/ui/items/` (90: 신규 45 PNG + 45 `.import`), `game/assets/ui/glyphs/` (52: 신규 26 SVG + 26 `.import`)
  - *(미추적 합계 검산: `1 + 9 + 24 + 16 + 54 + 544 = 648`; 총합 `87 + 648 = 735`)*
- **교차 점검한 무변경 핵심 파일 (세이브 · CI/CD · 배포 경계)**:
  - `game/scripts/slot_store.gd` *(Phase 5 diff 0줄, 390줄 유지, `SHA-256: CD889E66...`)*, `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 5 Re-audit #1 전수 점검 케이스)

1. **필드 디렉터 · 영수증 보안 · Save Schema v5 · 벤치마크 · 기준 문서 (`p4-save-sec` `#160` + `p4-verifier`)**:
   - **`SEC-F015` (`XPF-F017`)**: 소환수 `is_summon=true, is_escort=false` 분리 및 `_defeated()`(`field_director.gd:656-665`) `record_kill()` 생략(10체 처치 시 `seq_delta/coins/xp/lvl/drops/potion_drops/forest_kills==0`, `normal_runs` 불변); `spawn_boss_escorts()`(`L475-480`) 결정적 `esc_id = "%s-esc-%d" % [bk, i]` 발급 및 Save Schema v5 디스크 직렬화·재로드 후 동일 주기 중복 보상 0·다음 주기(`12/2/boss/1-esc-0`) 정상 허용(`ESCORT_V5_RELOAD`) 확인.
   - **`DBG-F090` (`XPF-F017`)**: 보스+호위2+소환4 처치 후 `150m` 이탈·`_prune_events()` 실행 시 `_live_event_count()==0`, `boss_escorts.is_empty()==true`, 다음 주기 `spawn_boss_escorts()>0`, 후속 웨이브 1파 정상 스폰, 네임드 사망 시 `rem_sum=0` 즉시 정리 + 90m 이탈 `0` 확인. 단, 호위 미출현 단독 보스(`boss.pack_id == ""`) 사망 직후 2페이즈 소환수 즉시 정리 누락 엣지를 양자 독립 프로브로 교차 실증해 신규 비차단 `Minor` Known Issue **`DBG-F096`**으로 분리 기록.
   - **`IMP-F059` (`XPF-F017`)**: `_live_event_count()`(`L401-408`) `named_boss` 포함·`is_queued_for_deletion()` 반영, `spawn_boss_escorts()`·`trigger_named()` `headroom = MAX_EVENT_OVERFLOW - _live_event_count()` 엄격 준수 및 `NAMED_MIN_ENTRY_DIST = 28.0m` 강제(`OVERFLOW_CAP`, `pre3+hero@32.0m -> ok=true live=6(<=6) named_dist=31.0(>=28)`, 입구 `20m` 거부) 확인.
   - **`DBG-F093` (`XPF-F017`)**: 4/4 하위 항목(웨이브 `headroom<=0` 예고 링 유지/만석 차단, 네임드 `56m` 회수 `next_named_at = elapsed + NAMED_COOLDOWN * 0.5`·호위 `bound_to_named` 결속 `NAMED_BIND`, `_on_summon_requested()` `is_encounter_safe(spot)` 검사, `_drain_kills()` 비-`SAVE_FAILED` 단건 `pop_front(); continue` 및 `session.gd:399,477` `_slot == null or _slot.unreadable` 가드) 전수 통과 확인.
   - **`IMP-F064` · 비회귀**: `BUILD_GUIDE.md:62`(`45종/총 46종`), `spec.md:5,9`, `IMPLEMENTATION_SUMMARY.md:49,64` 동기화 완료; `slot_store.gd` 390줄(`SHA-256: CD889E66...`) 무변경, `audit_regression_test.gd` `134/0`, `SEC-F013`·`DBG-F076`·단독 `--benchmark` 41액터 비회귀 확인.
2. **네임드 18종 · 정예 6특성 · 6보스 2페이즈 · 신규 예고 4종 · 어그로/보호막 (`p4-combat` `#159` + `p4-verifier`)**:
   - **`IMP-F058` (`XPF-F018`)**: `_expand_behavior()` 공용화(Boss P2·Named·Normal 전 경로) 및 `begin()` `L751` `"double_charge"` 폴백, `setup_named()` `L158` `reach = float(row[5])` 직접 대입 확인. 18종 네임드 전수 `reach == row[5]`, 18종×`cast_index 0..2` **0-Mark 0건**(`snow_charger` `ci=0` `["charge","charge_short","donut_ring"]`, `ci=1` `["chain_chase","charge","charge_short"]`), 18종 주공격 `reach - 0.1` 적중 실패 **0건** 확인.
   - **`DBG-F091` (`XPF-F018`)**: `aegis` 개시 보호막 직후 `affix_timer = 14.0` 설정(개시 `shield=19`, 파괴 후 1프레임·10s 재부여 0, 14s 경과 후 정상 재부여 `sh=16`), 기절 중 `aegis`/`vanguard` 전면 차단 및 기절 해제 후 `vanguard` 정상 가속(`2.60s`) 확인.
   - **`DBG-F092` (`XPF-F019`)**: `monster_attack.gd:76` `absf(spin_speed) <= 0.001` 분기로 회전 빔 1방향 `shoreline` 영구 절단 제거(`shoreline=false, baked_mesh_max=6.80`), `_has_wall_between()` 지형 추종 `1.1m` 분할 `layer 1` 레이캐스트로 벽 뒤 회전 빔 차단(`hp=100` vs 개활지 `hp=92`), `track_hero` `owner_enemy._clamp_zone_los()` 적용(`z=-2.0` 벽 앞 `dz=-1.35` 클램프), `DBG-F078` 빙결 동기화(`mf=1.150, ea=1.150`) 비회귀 확인.
   - **`IMP-F060` / `IMP-F061` / `DBG-F094` (`XPF-F018`)**: `mark_elite(tint_hex: String = "")` 통일로 6종 특성 전원(`vanguard` `"ffd37a"` 포함) `AffixAura != null` (`missing=[]`)·무특성 정예 `AffixAura == null`; `player.gd:1045` `enemy.get("is_named") == true` null-안전(`arsenal_test.gd` 0 fail)·네임드 `boss_damage +30%`(`100→130`)·`hook`/경직 면역·`_safe_summon_pos()` `is_safe(p)` 차단; 보호막 비우회 흡수/피격 시 `pack_alert_timer=6.0`+`alert_pack(6.0)`·생존 적 보호막 흡수 `mark_combat()`(`spec.md:10` 흡혈·마나·상태이상 차단 불변, `bypass_guard=true` DoT 오발동 차단) 확인.
3. **HUD · 미니맵 · 동적 폰트 · 시각 재캡처 2종 · i18n (`p4-ui-assets` `#158` + `p4-verifier`)**:
   - **`DBG-F095`**: `_location_height()` 분리 및 `_boss_box()` `y = margin + maxf(hero_height(), _location_height()) + 8.0` 적용. `#158` 18케이스 매트릭스(`B∩L 18/18==0, cel 18/18==0, poi 288/288==0`) + `p4-verifier` `p5r1_probe.gd` 36조합 `ui_overlaps==0` + `PHASE5_COMBAT_UI 27/0` CHECK 21–26 PASS 확인.
   - **`IMP-F062`**: `_fit_title_px()`/`boss_title_fit_px()` 동적 폰트 피팅(`16*text_scale → min 11px`) 및 수직 중앙 정렬 `ty`. `#158` 216케이스 + `p4-verifier` `p5r1_probe.gd` 162케이스 실측: **`trunc_total=0/216`**, **`vclip_total=0/162`**, **`min_px_seen=15`**, `title_overflows == 0` 확인.
   - **`IMP-F063` · 캡처 2종 · 비회귀**: `minimap.gd` `_guardian_is_named` 추가·`L194` `Color("#e2a8ff") if _guardian_is_named else S.HOT` 전이 5단계 전수 일치, `hud_art.gd:355-360` 보스 바 `6.0px` + 보호막 상단 `2.5px` 청록 띠 분리, `v060_phase5_named_pack.png`·`v060_phase5_boss_phase2.png` 양자 직접 육안 검수 **2/2 PASS**, `STRAY_KO_IN_UI=0`, `DBG-F088`(`PHASE4_UI_INPUT 129/0`) 비회귀 및 `IMP-F065` Observation 유지 확인.
4. **공식 단일 통합 빌드 · 46종 QA · Windows 79-SVG 스모크 · 단독 `--benchmark` · 유휴 `FOG_BENCH` · 테스트 비약화 감사 (`p4-verifier`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 통합 완주(`821.930s`, `STRICT_HITS=0`), 완전 유휴 단독 `--benchmark`, 완전 유휴 단독 `FOG_BENCH`, `p5r1_probe.gd` 교차 검증(오탐 0건), 13차 사각지대 8/8 해소 및 테스트 비약화 감사 완료.

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 단일 통합 빌드 · 전체 QA 46종 · Windows 79-SVG 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 **`821.930s`** (13분 41.9초), 로그 **`4,249`줄**, **`STRICT_HITS=0`** (`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` 0건), 공식 QA **46/46 PASS (`0 failures`)**, `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,823,862` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| 단독 `--benchmark` (완전 유휴, 41액터 보존) | `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` | **PASS (`rc=0`)** | `p4-verifier` 소요 **`10.851s`**, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 146`, `median_ms: 7.027`, `p95_ms: 11.649`, `p99_ms: 12.637` (`#160` 독립 `rc=0, assets_valid=true, min/max_actors=41, frames=136, median_ms=4.894` 일치) |
| 유휴 단독 `FOG_BENCH` 실측 | `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 **`0.295s`**, `FOG_OF_WAR checks=33 failures=0`, **`inc_median_ms=0.023`**, **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_median_ms=0.618`**, **`full_p95_ms=0.842 (< 2.0ms)`** (빌드 중 `inc_med=0.030/p95=0.037, full_med=0.549/p95=0.575`) |
| 종합 교차 독립 프로브 (`p4-verifier`) | Godot `4.7.2 --headless --fixed-fps 60` `p5r1_probe.gd` (`<TEMP>` 실행 후 삭제) | **PASS (`rc=0`)** | `SEC-F015`·`DBG-F090`·`IMP-F059`·`IMP-F058`·`DBG-F091`·`DBG-F092`·`DBG-F095`·`IMP-F062`·`IMP-F063` 전수 교차 실증 + 단독 보스 소환수 즉시 정리 누락 **`PROBE_NO_ESCORT_BOSS_SUMMON`** (`DBG-F096`) 교차 재현 |
| 3개 도메인 독립 재감사 (`#158`~`#160`) | Godot `4.7.2 --headless` 각 도메인 프로브 + 공식 스위트 단독 재실행 + 정적 검증 + 캡처 2종 열람 | **PASS (`rc=0`)** | `#158`(UI 18/216매트릭스·미니맵 5전이·캡처 2종), `#159`(전투 회귀 7종 + `REAUDIT1_SUMMARY 49/0`), `#160`(디렉터·Save v5 디스크 리로드 `ESCORT_V5_RELOAD`·`OVERFLOW_CAP`·`NAMED_BIND`·`SOLO_BOSS_SUMMON`·문서 대조); 실패 명령 **0건**, 오탐 **0건** |
| Git 인벤토리 · 무오염 · Save v5 체크섬 | `git status --short`, `git rev-parse --short HEAD`, SHA-256 검증 | **PASS (`rc=0`)** | `HEAD=65052a4`, 수정 **87** · 미추적 **648** = 총 **735건**, `slot_store.gd` 390줄(`SHA-256: CD889E66...`) 무변경, `dist/`·`docs/audit/audit_report_1..13.md` 무변경, `game/` `.blend*` 0건, `STRAY_KO_IN_UI=0` |

### 1.6 46종 공식 QA 스위트 및 Windows 79-SVG 패키지 스모크 전수 결과표 (13차 vs 14차 Re-audit #1 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 통합 실행 · Godot `4.7.2.stable.official.ed1daf0bf` · 소요 **`821.930s`** (13분 41.9초) · 총 로그 **`4,249`줄** · **`BUILD_RC=0`** · **`STRICT_HITS=0`** (`ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `FAIL: 0`).

| # | 테스트 / 검증 게이트 (`scripts/build.py:24-39` 실행 순) | 13차 결과 (`audit_report_13`) | 14차 Re-audit #1 결과 (`audit_report_14`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 / 0) | **PASS (1,536 / 0)** | Save Schema v5·세션 불변식 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (81 / 0) | **PASS (81 / 0)** | 21스킬·15랭크·4슬롯 무회귀 |
| 3 | `game/tests/potions_test.gd` | PASS (67 / 0) | **PASS (67 / 0)** | 소모품 6종·3단축슬롯 호환 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (1,087 / 0) | **PASS (1,087 / 0)** | 고유효과 12종·6세트·135도안 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (221 / 0) | **PASS (216 / 0)** | RNG 반복의뢰 건수 변동 정상 (`0 failures`) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 / 0) | **PASS (37 / 0)** | 감정·창고 격리(`SEC-F011`) 무회귀 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 5난이도·3프로필 타이틀 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 / 0) | **PASS (115 / 0)** | 구버전 v1→v5 이관 무회귀 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `player.gd:1045` `enemy.get("is_named") == true` `MockEnemy` null-안전 비회귀 확인 |
| 10 | `game/tests/world_test.gd` | PASS (210,770 / 0) | **PASS (210,770 / 0)** | 수레마을·교량·필드 지형/충돌 무회귀 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 / 0) | **PASS (33 / 0)** | 빌드 중 `inc_med=0.030/p95=0.037, full_med=0.549/p95=0.575`; **유휴 단독(`0.295s`) `inc_med=0.023/p95=0.028 (<0.5ms), full_med=0.618/p95=0.842 (<2.0ms)`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (61 / 0) | **PASS (61 / 0)** | v2/v4→v5 보존 이관 무회귀 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (2,188 / 0) | **PASS (2,188 / 0)** | Part A `IMP-F055`·`IMP-F056`·`IMP-F057` 무회귀 유지 |
| 14 | `game/tests/content_030_test.gd` | PASS (459 / 0) | **PASS (459 / 0)** | 135도안 GLB/PNG 전수 확인 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 / 0) | **PASS (2,124 / 0)** | 7소지역 스폰 밀도 무회귀 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 / 0) | **PASS (75 / 0)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 / 0) | **PASS (105 / 0)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 / 0) | **PASS (102 / 0)** | 6지역 WASD 횡단 무회귀 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 / 0) | **PASS (94,154 / 0)** | 지형 LUT 동치 무회귀 (`analytic_us=120694 lut_us=2161`) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 / 0) | **PASS (28 / 0)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 이동·전투·`interrupt_action()`·상태이상 무회귀 (`579 rendered frames`) |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `species=78 attacks=100, max_vertex_error=0.003` 무회귀 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav` 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (134 / 0) | **PASS (134 / 0)** | Save Schema v5 `SEC-F014`/`DBG-F086` 무회귀 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav.tmp` 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 / 0) | **PASS (12 / 0)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (0 fail) | **PASS (0 fail)** | 숲 양방향 왕복 주행 무회귀 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0) | **PASS (67 clicks / 0)** | 4슬롯 성장 UI 실제 클릭 무회귀 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | 지도 필터·축척·실내 차트·네임드 마커 유지 |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 (`0 errors`) |
| 31 | `tests/ui_030.gd` | PASS (25 / 0, 24 clicks) | **PASS (25 / 0, 24 clicks)** | 135도안 아이콘·상점·HUD 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 / 0, 36 clicks) | **PASS (73 / 0, 36 clicks)** | 공방 UI 기본 (`WORKSHOP_UI`) 무회귀 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 / 0, 5 clicks) | **PASS (13 / 0, 5 clicks)** | 공방 UI 와이드 (`WORKSHOP_UI`) 무회귀 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 / 0, 8 clicks) | **PASS (5 / 0, 8 clicks)** | HUD 힌트 안정성 (`WORKSHOP_UI`) 무회귀 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 / 0, 31 clicks) | **PASS (43 / 0, 31 clicks)** | 공방 UI 검수 (`WORKSHOP_UI`) 무회귀 |
| 36 | `tests/field_services_input.gd` | PASS (29 / 0, 10 clicks) | **PASS (29 / 0, 10 clicks)** | 현장 웨이포인트(`SEC-F006`) E2E 무회귀 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투·상태이상 무회귀 |
| 38 | `tests/potion_input.gd` | PASS (20 / 0, 15 clicks) | **PASS (20 / 0, 15 clicks)** | 물약 입력·소비·단축키 무회귀 |
| 39 | `tests/expedition_layout.gd` | PASS (1,574 / 0) | **PASS (1,574 / 0)** | 원정 HUD·9칸 전투바·192px `ItemFilter` 무회귀 |
| 40 | `tests/minimap_fow.gd` | PASS (63 / 0) | **PASS (63 / 0)** | 미니맵·FoW·`KEY_N` 토글 무회귀 |
| 41 | `tests/village_interiors.gd` | PASS (343 / 0) | **PASS (343 / 0)** | 실내 8곳·`0.12s` 페이드·여관·창고 격리 무회귀 |
| 42 | `game/tests/phase4_combat_test.gd` | PASS (203 / 0) | **PASS (203 / 0)** | Part A `DBG-F087`·`IMP-F057`·`DBG-F089` 무회귀 유지 |
| 43 | `tests/phase4_ui_input.gd` | PASS (129 / 0, 27 clicks) | **PASS (129 / 0, 27 clicks)** | Part A `DBG-F088` CHECK 121–129 무회귀 유지 |
| 44 | `game/tests/phase5_encounters_test.gd` | PASS (442 / 0) | **PASS (619 / 0)** | **`+177 checks`**: 13차 사각지대 **7/7 해소**(`SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`, `IMP-F060` + `IMP-F061`/`DBG-F093`/`DBG-F094` 단언 보강) *(단독 보스 소환수 즉시 정리 1건만 `DBG-F096` 추가 권고)* |
| 45 | `tests/phase5_combat_ui.gd` | PASS (18 / 0) | **PASS (27 / 0)** | **`+9 checks`** (Forward+ Vulkan `--capture` **`30/0`**): 13차 사각지대 해소(`DBG-F095` CHECK 21–26, `IMP-F062` CHECK 27, `IMP-F063` 미니맵 보라색 분기 보강) |
| 46 | `tests/benchmark_cancel.gd` | PASS (`actors=41`) | **PASS (`actors=41`)** | `BENCHMARK_CANCEL paused=true actors=41 prior_samples=10` + 별도 유휴 단독 `--benchmark` **`rc=0`**, `assets_valid: true`, `min/max_actors: 41` |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 79 SVG) | **PASS (`rc=0`, 79 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,823,862` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `Packaged windows game started, created a mage via the title and continued it.` (`CLEANED_EXISTS=False`, `dist/` 무변경) |

### 1.7 테스트 품질 · 비약화 감사 및 13차 사각지대 8/8 해소 확인

- **기존 테스트 단언 약화**: **0건** — 기존 44종 전 스위트의 단언 강도가 무회귀로 유지되었으며, Phase 5 신규 스위트 2종은 **`phase5_encounters_test.gd` `442→619 (+177 checks)`**, **`tests/phase5_combat_ui.gd` `18→27 (+9 checks, Vulkan 30/0)`**로 실질적 회귀 단언이 대폭 보강되었습니다.
- **13차 Section 1.7 회귀 사각지대 8/8 해소 확인**:
  1. `SEC-F015` (`game/tests/phase5_encounters_test.gd:683-707,722-740`): 소환수 10체 처치 시 `coins/xp/lvl/drops/potion_drops/forest_kills==0`·`normal_runs` 불변 및 동일 `boss_key` 보스 호위 재입장 중복 0 단언 추가 확인.
  2. `DBG-F090` (`game/tests/phase5_encounters_test.gd:708-756`): 보스+호위2+소환4 처치 후 `150m` 이탈·`_prune_events()` 시 `_live_event_count()==0`, `boss_escorts.is_empty()==true`, 다음 주기 `spawn_boss_escorts()>0`, 후속 웨이브 1파 스폰 및 네임드 처치 후 소환수 정리 단언 추가 확인.
  3. `IMP-F059` (`game/tests/phase5_encounters_test.gd:757-767`): `MAX_EVENT_OVERFLOW = 6` (`named_boss` 포함) 및 `trigger_named()` 입구 `20m` 거부·`>= 28.0m` 강제 단언 추가 확인.
  4. `IMP-F058` (`game/tests/phase5_encounters_test.gd:91-133`): 18종 네임드 × `cast_index 0..2` 전 액션 0-Mark 0건(`snow_charger` 포함) 및 `reach - 0.1` 주공격 적중 단언 추가 확인.
  5. `DBG-F091` (`game/tests/phase5_encounters_test.gd:183-195,212-218`): `aegis` 개시 보호막 파괴 1프레임 뒤 재발동 0 및 기절 중 `aegis`/`vanguard` 차단 단언 추가 확인.
  6. `DBG-F092` (`game/tests/phase5_encounters_test.gd:437-539`): 수변 회전 빔 `shoreline` 미절단, `layer 1` 벽 뒤 회전 빔 차단, 벽 뒤 `track_hero` 클램프 단언 추가 확인.
  7. `IMP-F060` (`game/tests/phase5_encounters_test.gd:156,220-228`): 정예 특성 6종 전원(`vanguard` 포함) `AffixAura != null` 및 무특성 정예 `AffixAura == null` 단언 추가 확인.
  8. `DBG-F095`·`IMP-F062`·`IMP-F063` (`tests/phase5_combat_ui.gd:57,127,149-182`): `800×600` (`1.00/1.25/1.50`) 여관 버프+`st=0` `br∩lr==0`·`cel` 비중첩(CHECK 21–26), 18종×9조합 동적 제목 무절단(CHECK 27), 미니맵 네임드 분기 검증 보강 확인.
- **신규 테스트 보강 권고 (1건, 비차단 Known Issue 분리)**:
  - `game/tests/phase5_encounters_test.gd:679`가 보스 소환 정리 테스트에서 `spawn_boss_escorts()`를 선행 호출해 호위 미출현 단독 보스(`boss.pack_id == ""`) 경로를 탐지하지 못했습니다 → 신규 비차단 `Minor` Known Issue **`DBG-F096`**에 단독 보스 회귀 단언 추가를 권고합니다.

### 1.8 Forward+ Vulkan 시각 재캡처 2종 교차 육안 검수 요약 (`#158` + `p4-verifier` 직접 열람, 2/2 PASS)

| 캡처 경로 | 검수 대상 | Phase 5 Re-audit #1 육안 검수 소견 (13차 `IMP-F063` 해소 확인) |
| --- | --- | --- |
| `art/review/v060_phase5_named_pack.png` (`1280×720`) | 네임드 팩·보라색 HP 바·레벨 업 배너·미니맵 | **PASS** — 13차에서 적색(`S.HOT`)으로 오표시되던 우측 미니맵 네임드 마커가 보라색 **`#e2a8ff`** 점으로 명확히 구분 표시됨(`IMP-F063` 해소); 상단 `[네임드 · 광란의] 철송곳 이끼엄니` 보라색 HP 바 무절단(`IMP-F062`) 및 하단 `레벨 11 · 레벨 업!` 축하 배너 비중첩(`cel∩named_boss==0`), 분홍 오라·왕관·호위 무리·하단 토스트 정상. |
| `art/review/v060_phase5_boss_phase2.png` (`1280×720`) | 6보스 2페이즈·보호막 게이지 분리·도넛/회전 빔·미니맵 | **PASS** — 13차에서 HP 바 전고(`5px`)를 덮던 보호막이 `6.0px` 바 상단 **`2.5px` 청록 보호막 띠**로 깔끔히 분리되어 하단 **`3.5px` 적색 HP**가 보호막 아래에서도 명확히 동시 가시됨(`IMP-F063` 해소); 우측 미니맵 필드보스 점은 적색(`S.HOT`)으로 네임드와 구분 유지, 붉은 2페이즈 오라 링·도넛 안전 코어·회전 빔 예고·호위 2체·POI 정상. |

> 참고: `art/review/v060_phase5_wave_ambush.png` (`1280×720`)는 13차에서 이미 `PASS` 확인되어 무변경 유지되었습니다.

### 1.9 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (신규 `.uid`·309 GLB·135 PNG·79 SVG 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 재감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제(`CLEANED_EXISTS=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 5 Re-audit #1 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 5 Re-audit #1 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 6 미구현 기능**: 최종 릴리스 성능 최적화·콜드 베이크 사전 구움(`DBG-F064`)·MultiMesh/GLB 최적화(`DBG-F054`)·`export_presets.cfg` `*.blend,*.blend1` 필터(`SEC-F007`)·최종 릴리스 문서 동기화.
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F036`)와 연계 추적 *(본 재감사에서는 완전 유휴 헤드리스 단독 `--benchmark` `rc=0, assets_valid=true, min/max_actors=41` 비회귀를 확인함)*.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 중 기존 프로젝트 소스·테스트·문서·설정·에셋을 일절 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** (`Repeated Failure Diagnosis`: **`Continue`**) — 직전 13차 감사(`docs/audit/audit_report_13.md`)에서 Phase 5 게이트 통과를 보류(`HOLD`)시켰던 **P0 차단 `Major` 6/6건 (Pass 1 `2` [`IMP-F058`, `IMP-F059`] · Pass 2 `3` [`DBG-F090`, `DBG-F091`, `DBG-F092`] · Pass 3 `1` [`SEC-F015`])과 활성 Cross-Pass Conflicts 3/3건 (`XPF-F017`~`XPF-F019`), 그리고 P1 권장 `Minor` 8/8건 (`IMP-F060`~`064`, `DBG-F093`~`095`)까지 14/14 전 항목이 100% `Resolved`**로 교차 검증되었습니다(`IMP-F065` `Info` Observation은 `Verified` 유지, `Partially Resolved` **0건**, `Still Open` **0건**, `Regressed` **0건**, 직전 Part A 7/7 무회귀 유지).
- 단일 통합 공식 빌드·QA·스모크(`python scripts/build.py --target windows --output <TEMP> --test --smoke`)가 **`BUILD_RC=0`** (`821.930s`, 로그 `4,249`줄, **`STRICT_HITS=0`**), **46/46 QA PASS** (`phase5_encounters_test.gd` **`619/0`** [`+177`], `tests/phase5_combat_ui.gd` **`27/0`** [`+9`, Vulkan `--capture` `30/0`]), Windows 패키지(`250,823,862` B) **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS로 완주했습니다. 또한 완전 유휴 단독 `--benchmark` **`rc=0`** (`assets_valid=true`, 41액터 `p95_ms=11.649`), 완전 유휴 단독 `FOG_BENCH` (`inc_p95_ms=0.028 < 0.5ms`, `full_p95_ms=0.842 < 2.0ms`), Save Schema v5(`game/scripts/slot_store.gd` 390줄·`SHA-256: CD889E66...`) 무변경, Forward+ Vulkan 시각 재캡처 2종 교차 육안 검수(**2/2 PASS**)까지 모두 통과했습니다.
- 재감사 심화 교차 프로브(`p4-verifier` + `#160`)에서 발굴된 신규 발견 **1건**(**`DBG-F096`**, `Pass 2 — Debug`, `Minor`, `Needs Fix`: 호위 미출현 단독 필드보스 `boss.pack_id == ""` 사망 직후 2페이즈 소환수 즉시 정리 누락)은 소환수가 무보상(`is_summon=true`)·`normal_runs` 비오염이며 `>56m` 이탈 시 정상 회수(`after_120m_prune=0` / `after_150m_prune=0`)되어 영구 누수·웨이브 교착·경제 파밍이 발생하지 않는 비차단 결함입니다. 따라서 `AI_AUDIT_DOC_STANDARD.md` §9에 따라 Section 8.2 `Known Issues`로 명시 이관하고 **Phase 6(성능 최적화·배포 폴리시·최종 릴리스) 진입을 승인**하되, **`DBG-F096`**은 Phase 6 착수 초입에 2줄 보정 + 단독 보스 회귀 단언으로 선행 정리할 것을 권고합니다.

### 2.1 기존 15건 + Cross-Pass Conflicts 3건 + Part A 7/7 유지 Re-audit #1 총괄 추적표

| # | Original Finding ID | Pass | 심각도 | 13차 상태 | 14차 Re-audit #1 상태 | 핵심 검증 근거 요약 |
| ---: | --- | :---: | :---: | :---: | :---: | --- |
| A1–A7 | `IMP-F055`~`057`, `DBG-F087`~`089`, `IMP-F049` | Part A | `Minor`/`Info` | `Resolved` (7/7) | **`Resolved` 유지 (7/7 비회귀)** | `item_expansion_test.gd` `2,188/0`, `phase4_combat_test.gd` `203/0`, `tests/phase4_ui_input.gd` `129/0` 무회귀 확인 |
| 1 | **`IMP-F058`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | `_expand_behavior()` 전 경로 공용화·`begin()` 폴백·`reach = float(row[5])`; 18종×`ci=0..2` **0-Mark 0건**, 주공격 `reach-0.1` 실패 **0건** |
| 2 | **`IMP-F059`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | `_live_event_count()` `named_boss` 포함·`is_queued_for_deletion()` 반영; `headroom` 엄격 준수(`live=6 <= 6`), `NAMED_MIN_ENTRY_DIST = 28.0m` 강제(`20m` 거부) |
| 3 | **`IMP-F060`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `mark_elite(tint_hex = "")` 통일; 정예 6특성 전원(`vanguard` `"ffd37a"` 포함) `AffixAura != null` (`missing=[]`), 무특성 정예 `null` 유지 |
| 4 | **`IMP-F061`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `player.gd:1045` `enemy.get("is_named") == true` (`arsenal_test.gd` 0 fail), `boss_damage +30%`(`100→130`), `hook`/경직 면역, `_safe_summon_pos()` `is_safe(p)` 차단 |
| 5 | **`IMP-F062`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `_fit_title_px()`/`boss_title_fit_px()` 동적 폰트 피팅(`16*ts→11px`)·수직 중앙 정렬; **`trunc_total=0/216`**, **`vclip_total=0/162`**, `min_px_seen=15` |
| 6 | **`IMP-F063`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `minimap.gd` `_guardian_is_named` 보라색 `#e2a8ff` 전이 5단계 통과, 보스 바 `6.0px`+상단 `2.5px` 청록 보호막 띠 분리, 재캡처 2종 육안 **2/2 PASS** |
| 7 | **`IMP-F064`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `BUILD_GUIDE.md:62` `45종/총 46종` 1:1 일치, `spec.md:5,9` 확정 계약 반영, `IMPLEMENTATION_SUMMARY.md:49,64` 헤드리스/Vulkan 구분·시정 기록 동기화 |
| 8 | **`IMP-F065`** *(Re-audit #1)* | Pass 1 | `Info` | `Verified` *(Obs)* | **`Verified` *(Obs 유지)*** | `boss > named_boss` HUD/미니맵 우선순위 일관성 및 `route.trace` 합산 관찰 유지(계약 위반 없음, Section 8.2 유지) |
| 9 | **`DBG-F090`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 소환수 `is_summon`/`is_escort` 분리, 보스/네임드 사망 정리 및 비생존 호위 `56m` 회수(`150m` 이탈 `live=0`, `boss_escorts=[]`, 다음 주기 호위>0, 웨이브 1파 스폰) *(단독 보스 즉시 정리 엣지만 **`DBG-F096`** 분리)* |
| 10 | **`DBG-F091`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `aegis` 개시 직후 `affix_timer = 14.0`(1프레임·10s 재부여 0, 14s 후 `sh=16`), 기절 중 `aegis`/`vanguard` 전면 차단·해제 후 정상 가속(`2.60s`) |
| 11 | **`DBG-F092`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `absf(spin_speed) <= 0.001` 수변 1방향 절단 제거(`baked_mesh_max=6.80`), `_has_wall_between()` `layer 1` 벽 차단(`hp=100`), `track_hero` `_clamp_zone_los()`(`dz=-1.35`), `DBG-F078` 비회귀 |
| 12 | **`DBG-F093`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | 웨이브 만석 차단·예고 링 유지, 네임드 `56m` 회수 쿨다운·호위 결속(`NAMED_BIND`), 소환 `is_encounter_safe`, `_drain_kills()` 단건 폐기·`session.gd:399,477` `_slot` 가드 4/4 통과 |
| 13 | **`DBG-F094`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | 비우회 보호막 전량 흡수/일반 피격 `pack_alert_timer=6.0`+`alert_pack(6.0)`, 생존 적 보호막 흡수 `mark_combat()`(`spec.md:10` 차단 불변, DoT 오발동 차단) |
| 14 | **`DBG-F095`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `_location_height()` 분리·`_boss_box()` `maxf(hero_height(), _location_height()) + 8.0`; `#158` 18케이스(`B∩L 18/18==0, cel 18/18==0, poi 288/288==0`) + 36조합 `0` |
| 15 | **`SEC-F015`** *(Re-audit #1)* | Pass 3 | `Major` | `Needs Fix` | **`Resolved`** | 소환수 10체 처치 `seq/coins/xp/lvl/drops/potion_drops/forest_kills==0`·`normal_runs` 불변; 보스 호위 결정적 `"%s-esc-%d"` Save v5 디스크 재로드 중복 0·다음 주기 허용(`ESCORT_V5_RELOAD`) |
| X1 | **`XPF-F017`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `SEC-F015` + `DBG-F090` + `IMP-F059` + `DBG-F093` 4/4 `Resolved` 및 `phase5_encounters_test.gd` 619/0 회귀 단언 보강 완료 *(단독 보스 엣지만 비차단 `DBG-F096` 분리)* |
| X2 | **`XPF-F018`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `IMP-F058` + `DBG-F091` + `DBG-F094` + `IMP-F060` + `IMP-F061` 5/5 `Resolved` 및 전 18종·6특성·`aegis` 회귀 단언 통과 |
| X3 | **`XPF-F019`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `DBG-F092` `Resolved` 및 실 수변 회전 빔·`layer 1` 벽 차단·`track_hero` 클램프 회귀 단언 통과 |

### 2.2 14차 Re-audit #1 신규 발견 집계표 (1건 — 차단 결함 0건)

| 구분 | Critical | Major | Minor | Info | 합계 | 상세 Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 신규 (Implementation) | 0 | 0 | 0 | 0 | **0** | 없음 |
| Pass 2 신규 (Debug) | 0 | 0 | **1** | 0 | **1** | Known (`Minor`, `Needs Fix`): **`DBG-F096`** (호위 미출현 단독 필드보스 `boss.pack_id == ""` 사망 시 2페이즈 소환수 즉시 정리 누락) |
| Pass 3 신규 (Security & Packaging) | 0 | 0 | 0 | 0 | **0** | 없음 *(보안 차단 0, 보안 잔존 0)* |
| **신규 Individual 합계** | **0** | **0** | **1** | **0** | **1** | **비차단 Known Issue 1 (`Minor`)** |
| 활성 Cross-Pass Conflicts | — | **0** | — | — | **0** | `XPF-F017`~`XPF-F019` 3/3 `Resolved` |
| `Needs Spec Clarification` | — | — | — | — | **0** | 확정 계약과 구현·문서 일치 |

### 2.3 Phase 5 Re-audit #1 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 단일 통합 빌드 · 46종 QA** | **46/46 PASS** (`821.930s`, `BUILD_RC=0`, 로그 `4,249`줄, **`STRICT_HITS=0`**) | `PHASE5_ENCOUNTERS` **`619/0`** (`+177`), `PHASE5_COMBAT_UI` **`27/0`** (`+9`, Vulkan `--capture` `30/0`), `Arsenal 0 fail`, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0`, `Audit regression 134/0`, `BENCHMARK_CANCEL actors=41` |
| **Windows 79-SVG 스모크** | **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`** | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,823,862` B**), 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` (완전 유휴)** | **`rc=0`**, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`** | `10.851s`, `frames: 146`, `median_ms: 7.027`, `p95_ms: 11.649`, `p99_ms: 12.637` (`#160` 독립 `frames=136, median_ms=4.894` 일치) |
| **유휴 단독 `FOG_BENCH`** | **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_p95_ms=0.842 (< 2.0ms)`** | 유휴 `0.295s`(`inc_med=0.023, full_med=0.618`, `33/0`); 빌드 중 `inc_med=0.030/p95=0.037, full_med=0.549/p95=0.575` |
| **독립 런타임 교차 프로브** | `p4-verifier` `p5r1_probe.gd` + 3명 도메인 감사원(`#158`~`#160`) 전수 실측 | 14/14 시정 전수 교차 실증(오탐 **0건**), 단독 보스 즉시 정리 누락 **`DBG-F096`** 양자 독립 교차 확인(`PROBE_NO_ESCORT_BOSS_SUMMON` / `SOLO_BOSS_SUMMON`) |
| **시각 재캡처 2종 육안 검수** | `v060_phase5_named_pack.png`, `v060_phase5_boss_phase2.png` **2/2 PASS** | 미니맵 보라색 `#e2a8ff` 마커·보스 바 상단 `2.5px` 청록 보호막 띠 분리 및 하단 `3.5px` 적색 HP 동시 가시 양자 육안 확인 |
| **테스트 품질 · 비약화 감사** | 기존 46종 테스트 약화 **0건**, 13차 회귀 사각지대 **8/8 해소** | 단독 보스 소환수 즉시 정리 1개소만 `DBG-F096` 회귀 단언 보강 권고 |

---

## 3. Pass 1 — Implementation Review

직전 13차 감사의 기존 Pass 1 Finding **8건(`IMP-F058` ~ `IMP-F065`)**은 **Major 2/2 (`IMP-F058`, `IMP-F059`) + Minor 5/5 (`IMP-F060`~`064`) = 7/7 전원 `Resolved`**로 교차 검증되었고, 비차단 참고 항목 **`IMP-F065` (`Info`)**는 계약 위반 없는 **`Verified` *(Observation)*** 상태를 유지했습니다. Re-audit #1에서 신규 Pass 1 Finding은 **0건**입니다.

### 3.1 기존 Pass 1 Findings Re-audit #1 추적표 (`IMP-F058` ~ `IMP-F065`, 8건: `Resolved` 7 · `Verified` [Obs] 1, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 (13차) · 심각도 | Re-audit #1 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`IMP-F058`** *(Re-audit #1)* | 네임드 `snow_charger` 주 공격 `"double_charge"` 미구현(0 Mark 무공격) 및 근접 네임드 5종 `reach=3.6m` 과팽창 허공 헛스윙 · `Major` (`XPF-F018`) | **`Resolved`** | `game/scripts/enemy.gd:158,390-427,751`, `game/tests/phase5_encounters_test.gd:91-133` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#159` `REAUDIT1_SUMMARY 49/0`, `p4-verifier` `p5r1_probe.gd` | `_expand_behavior()` 공용화(`"wheel"`, `"double_bell"`, `"double_charge"`, `"pincers"`)가 Boss P2(`L410-412`)·Named(`L416-422`)·Normal(`L426`) 전 경로에 적용되고 `begin()` `L751` `"double_charge"` 폴백이 추가됨. `setup_named()` `L158` `reach = float(row[5])` 직접 대입으로 무조건 `3.6m` 하한 제거. 실측: 18종 네임드 전수 `reach == row[5]`, 18종×`cast_index 0..2` **0-Mark 0건**, `snow_charger` `ci=0` `["charge","charge_short","donut_ring"]` · `ci=1` `["chain_chase","charge","charge_short"]`, 18종 주공격 `reach - 0.1` 적중 실패 **0건**(`branch_shear`/`crosswind` V자 쌍날 원설계 확인) | 비차단 메모: `enemy.gd:18` `DASH_ACTIONS`에 `"double_charge"` 미등재이나 `build_sequence()`가 항상 `["charge","charge_short"]`로 전개해 런타임 영향 없음 | 없음 |
| **`IMP-F059`** *(Re-audit #1)* | `trigger_named()`의 `MAX_EVENT_OVERFLOW = 6` 액터 상한 및 `NAMED_MIN_ENTRY_DIST = 28.0m` 입구 안전 배제 계약 우회 · `Major` (`XPF-F017`) | **`Resolved`** | `game/scripts/field_director.gd:359-408,465-471,603-640`, `game/tests/phase5_encounters_test.gd:757-767` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#160` 스트레스 프로브, `p4-verifier` `p5r1_probe.gd` | `_live_event_count()`(`L401-408`)에 `named_boss` 포함·`is_queued_for_deletion()` 반영; `spawn_boss_escorts()`(`L466-471`)·`trigger_named()`(`L607-609,631`) `headroom = MAX_EVENT_OVERFLOW - _live_event_count()` 엄격 준수; `trigger_named()`(`L616-625`) 및 `_find_safe_spots(..., min_entry_dist)`(`L369,387`) `NAMED_MIN_ENTRY_DIST = 28.0m` 강제. 실측: `p5r1_probe.gd` `pre3+hero@32.0m -> ok=true live=6(<=6) named_dist=31.0(>=28)` + `#160` `OVERFLOW_CAP esc_capped=1 live_esc=6 full_rej=false one_ok=true live_one=6 one_dist=31.0` + `phase5_encounters_test.gd:757-767` 입구 `20m` 거부 PASS | 없음 | 없음 |
| **`IMP-F060`** *(Re-audit #1)* | `vanguard` 정예 특성 `AffixAura` 시각 링 영구 누락 (`monster_model.gd:195` ↔ `encounters.gd:30` 색상 충돌) · `Minor` (`XPF-F018`) | **`Resolved`** | `game/scripts/monster_model.gd:175,195-196`, `game/scripts/enemy.gd:189-190`, `game/tests/phase5_encounters_test.gd:156,220-228` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#159` `REAUDIT1_SUMMARY 49/0` | `mark_elite(tint_hex: String = "")`에서 `not tint_hex.is_empty()` 조건 통일 및 `enemy.gd:189-190` 색상 전달. 실측: 6종 특성 전원(`vanguard` `"ffd37a"` 포함) `AffixAura != null` (`missing=[]`), 무특성 정예 `AffixAura == null` 유지 | 없음 | 없음 |
| **`IMP-F061`** *(Re-audit #1)* | 네임드 18종 `kind="normal"` 부작용(`boss_damage` +30% 미적용·`hook` 2.0m 끌림·매 타격 경직) 및 `_safe_summon_pos()` 안전지대 `is_safe` 누락 · `Minor` (`XPF-F018`) | **`Resolved`** | `game/scripts/player.gd:1045`, `game/scripts/enemy.gd:565-569,959,990`, `game/tests/phase5_encounters_test.gd:376-405` | `game/tests/phase5_encounters_test.gd` (**619/0**), `game/tests/arsenal_test.gd` (**0 fail**), `#159` `REAUDIT1_SUMMARY 49/0` | `player.gd:1045` `enemy.get("is_named") == true` (`null` 안전 — `arsenal_test.gd` `MockEnemy` 0 fail 비회귀), 네임드 `boss_damage +30%`(`100→130`), `enemy.gd:959,990` `not is_named`로 `hook` 끌림/경직 면역, `enemy.gd:565-569` `_safe_summon_pos()` `is_safe(p)` 차단 확인 | 없음 | 없음 |
| **`IMP-F062`** *(Re-audit #1)* | `hud_art.gd:315-320` 네임드 보스 상단 바 제목 고정 폰트로 인한 `1280×720·150%` 및 `800×600` 7~18/18종 이름 말줄임 절단 · `Minor` | **`Resolved`** | `game/scripts/hud_art.gd:289-303,341-350`, `tests/phase5_combat_ui.gd:166-182` | `tests/phase5_combat_ui.gd` (**27/0**, Vulkan `30/0`), `#158` 216케이스 프로브, `p4-verifier` `p5r1_probe.gd` 162케이스 프로브 | `_fit_title_px()`/`boss_title_fit_px()` 동적 폰트 피팅(`16*text_scale → min 11px`) 및 수직 중앙 정렬 `ty` 적용. 실측: **`trunc_total=0/216`**, **`vclip_total=0/162`**, **`min_px_seen=15`**, `title_overflows == 0`, CHECK 27 PASS | 없음 | 없음 |
| **`IMP-F063`** *(Re-audit #1)* | 미니맵 네임드 마커 색상 미분리(`S.HOT` 적색 고정) 및 보스/네임드 보호막 게이지 전고(`5px`) 덮어쓰기 저체력 HP 가림 · `Minor` | **`Resolved`** | `game/scripts/minimap.gd:28,87,92,95,121,194`, `game/scripts/hud_art.gd:354-360`, `tests/phase5_combat_ui.gd:57,127`, `art/review/v060_phase5_{named_pack,boss_phase2}.png` | `tests/phase5_combat_ui.gd` (**27/0**), `tests/minimap_fow.gd` (**63/0**), `#158` 5단계 전이 프로브 + `#158`·`p4-verifier` 캡처 2종 직접 열람 육안 검수 | ① `minimap.gd` `_guardian_is_named` 추가·`L194` `Color("#e2a8ff") if _guardian_is_named else S.HOT` 분기 + 전이 실측(`named=[true,true]→boss=[true,false]→none=[false,false]→named2=[true,true]→town=[false,false]`). ② `hud_art.gd:355-360` 보스 바 `6.0px` + 보호막 상단 `2.5px` 청록 띠 분리. ③ `v060_phase5_named_pack.png` 우측 미니맵 보라색 `#e2a8ff` 마커 및 `v060_phase5_boss_phase2.png` 상단 `2.5px` 청록 보호막 띠 아래 `3.5px` 적색 HP 동시 가시·미니맵 적색 보스 구분 육안 확인 (**2/2 PASS**) | 없음 | 없음 |
| **`IMP-F064`** *(Re-audit #1)* | `BUILD_GUIDE.md:62` 통합 QA 게이트 수량 Phase 5 미동기화 (`43/44종` 잔존 vs 실제 `45/46종`) · `Minor` | **`Resolved`** | `BUILD_GUIDE.md:62`, `spec.md:5,9`, `IMPLEMENTATION_SUMMARY.md:49,64` | `#160`·`p4-verifier` 기준 문서 vs `scripts/build.py:24-39` 1:1 대조 | `BUILD_GUIDE.md:62` 공식 등록 QA **45종**(`phase5_encounters_test.gd`, `phase5_combat_ui.gd` 포함)·총 **46종**으로 `scripts/build.py:24-39`와 1:1 일치; `spec.md:5` `"Schema v5 확정 계약"`·`spec.md:9` Phase 5 시정 계약 반영; `IMPLEMENTATION_SUMMARY.md:49` `PHASE4_UI_INPUT` 헤드리스 `116/0` / Vulkan `123/0` 구분 병기 및 `L64` 시정 기록 동기화 확인 | 없음 | 없음 |
| **`IMP-F065`** *(Re-audit #1)* | 네임드 팩/3파 웨이브의 `route.trace` 합산 가속 및 `boss`↔`named_boss` 동시 활성 시 HP 바 우선순위 관찰 · `Info` *(Obs)* | **`Verified`** *(Obs 유지)* | *(비차단 Observation 유지 — `game/scripts/minimap.gd:83-92`, `game/scripts/field_director.gd:839-854`)* | `#158` 미니맵 우선순위 전이 실측 (`named→boss` 일관성 확인) | `boss > named_boss` HUD/미니맵 우선순위 일관성(`minimap.gd:83-92`, `field_director.gd:839-854`) 및 `route.trace` 합산 관찰은 계약 위반 없는 비차단 참고 사항으로 Section 8.2 유지 | 없음 *(향후 UX 폴리시 참고)* | 없음 |

### 3.2 Pass 1 Re-audit #1 신규 발견: **0건**

- Re-audit #1에서 신규 Pass 1 Finding은 **0건**입니다.

---

## 4. Pass 2 — Debug Review

직전 13차 감사의 기존 Pass 2 Finding **6건(`DBG-F090` ~ `DBG-F095`, Major 3 + Minor 3)**은 **6/6 (100%) 전원 `Resolved`**로 교차 검증되었습니다. 다만 `DBG-F090` 시정 검증 과정의 심화 교차 프로브(`p4-verifier` `p5r1_probe.gd` + `#160` `P5-RA1-SS-01`)에서 호위 미출현 단독 필드보스의 `boss.pack_id == ""` 초기화 누락으로 인한 보스 사망 직후 2페이즈 소환수 즉시 정리 누락 엣지가 실증되어, 이를 신규 비차단 `Minor` Known Issue **`DBG-F096`**으로 분리해 Section 4.2에 14개 필수 필드 완비 형식으로 기록합니다.

### 4.1 기존 Pass 2 Findings Re-audit #1 추적표 (`DBG-F090` ~ `DBG-F095`, 6/6 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 (13차) · 심각도 | Re-audit #1 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`DBG-F090`** *(Re-audit #1)* | 보스·네임드 사망 시 잔존 `boss_escorts`·소환수 미정리 및 `is_boss_escort=true` 영구 미회수로 `MAX_EVENT_OVERFLOW=6` 고갈·후속 웨이브 무한 교착·다음 주기 호위 차단 · `Major` (`XPF-F017`) | **`Resolved`** | `game/scripts/field_director.gd:410-444,460,642-653,669-681`, `game/tests/phase5_encounters_test.gd:708-756` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#160` 독립 프로브, `p4-verifier` `p5r1_probe.gd` | 소환수 `is_summon=true, is_escort=false` 분리, 보스 사망(`L669-676`) 시 소속 `pack_id` 소환수 정리·`is_boss_escort=false` 해제·`boss_escorts.clear()`, 네임드 사망(`L677-681`) 시 소속 소환수 즉시 정리, `_prune_events()`(`L419-443`) 비생존 보스 호위 `56m` 회수·생존 보스/네임드 결속. 실측: 보스+호위2+소환4 처치 후 `150m` 이탈 시 `_live_event_count()==0`, `boss_escorts.is_empty()==true`, 다음 주기 `spawn_boss_escorts()>0`, 후속 웨이브 1파 스폰 통과; 네임드 처치 시 `rem_sum=0` 즉시 정리 + 90m 이탈 `0`; 영구 고아·`MAX_EVENT_OVERFLOW=6` 고갈·웨이브 교착·다음 주기 호위 차단 **완전 해소** | 호위 미출현 단독 보스 `pack_id == ""` 사망 직후 즉시 정리 누락 엣지(비차단, `>56m` 정상 회수) | **`DBG-F096`** (`Minor`) |
| **`DBG-F091`** *(Re-audit #1)* | `aegis` 정예/네임드 개시 보호막 파괴 1프레임 만에 이중 보호막(`51.5% HP`) 재발동 및 기절(`stun`) 중 `aegis`/`vanguard` 특성 발동 · `Major` (`XPF-F018`) | **`Resolved`** | `game/scripts/enemy.gd:191-193,245,251`, `game/tests/phase5_encounters_test.gd:183-195,212-218` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#159` `REAUDIT1_SUMMARY 49/0` | `aegis` 개시 보호막 직후 `affix_timer = 14.0` 설정; `aegis`(`L245`)·`vanguard`(`L251`) `not StatusEffects.is_stunned(statuses)` 가드 추가. 실측: 개시 `shield=19, affix_timer=14.0` → 파괴 후 1프레임·10s 시점 재부여 0(`sh=0, timer=4.00`) → 14s 경과 후 정상 재부여(`sh=16, timer=13.75`); 기절 중 `aegis`/`vanguard` 전면 차단, 기절 해제 후 `vanguard` 정상 가속(`2.60s`) 확인 | 없음 | 없음 |
| **`DBG-F092`** *(Re-audit #1)* | 신규 예고 2종(`sweep` 회전 빔·`chain_chase` 추적 장판)의 벽 관통 및 수변 회전 빔 보이지 않는 유령 피격(`baked_mesh 2.27m` vs 판정 `6.80m`) · `Major` (`XPF-F019`) | **`Resolved`** | `game/scripts/monster_attack.gd:76,310-330,340-344,377-378`, `game/tests/phase5_encounters_test.gd:437-539` | `game/tests/phase5_encounters_test.gd` (**619/0**), `game/tests/mark_geometry_test.gd` (**28/0**), `#159` `REAUDIT1_SUMMARY 49/0` | ① `L76` `absf(spin_speed) <= 0.001` 분기로 회전 빔 1방향 `shoreline` 영구 절단 제거(`shoreline=false, baked_mesh_max=6.80`). ② `L310-330,377-378` `_has_wall_between()` 지형 추종 `1.1m` 분할 `layer 1` 레이캐스트로 벽 뒤 회전 빔 차단(`hp=100` vs 개활지 `hp=92`). ③ `L340-344` `track_hero` `owner_enemy._clamp_zone_los()` 적용(`z=-2.0` 벽 앞 `dz=-1.35` 클램프). `DBG-F078` 빙결 동기화(`mf=1.150, ea=1.150`) 비회귀 확인 | 없음 | 없음 |
| **`DBG-F093`** *(Re-audit #1)* | 이벤트 디렉터·세션 경계 방어 4건(웨이브 `headroom<=0` 예고 링 선삭제·네임드 56m 회수 쿨다운 누락/호위 분리·소환 안전구역 미검사·`_drain_kills`/`session` 가드 누락) · `Minor` (`XPF-F017`) | **`Resolved`** | `game/scripts/field_director.gd:411-435,454-458,518-520,578-583,709-729`, `game/scripts/session.gd:399,477`, `game/tests/phase5_encounters_test.gd:768-802` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#160` 경계 프로브(`NAMED_BIND`, `ESCORT_V5_RELOAD`) | 4/4 하위 항목 통과 — ① `trigger_wave()` 만석 차단·`_tick_wave()` `headroom<=0` 이후 `_clear_wave_markers()` 이동. ② `56m` 네임드 회수 `next_named_at = elapsed + NAMED_COOLDOWN * 0.5`·호위 `bound_to_named` 결속(`NAMED_BIND ok=true bound_kept=true retired_all=true`). ③ `_on_summon_requested()` `is_encounter_safe(spot)` 검사. ④ `_drain_kills()` 비-`SAVE_FAILED` 단건 `pop_front(); continue` 및 `session.gd:399,477` `_slot == null or _slot.unreadable` 가드(`unread_k=false unread_w=false wc_rb=true wc_retry=true`) | 없음 | 없음 |
| **`DBG-F094`** *(Re-audit #1)* | `aegis` 보호막 원거리 저격 시 `alert_pack`/`mark_combat` 전면 미발동(무응전 프리딜) 및 단독 팩 피격 시 자기 어그로 미갱신 · `Minor` (`XPF-F018`) | **`Resolved`** | `game/scripts/enemy.gd:928-941`, `game/scripts/player.gd:1048-1060`, `game/tests/phase5_encounters_test.gd:407-432` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#159` `REAUDIT1_SUMMARY 49/0` | 비우회(`not bypass_guard`) 보호막 전량 흡수·일반 피격 시 `pack_alert_timer = maxf(..., 6.0)` + `alert_pack(6.0)`(단 `bypass_guard=true` DoT 오발동 차단); `player.gd:1048-1060` 생존 적 보호막 흡수 시 `mark_combat()` 호출하되 `return false` 유지로 `spec.md:10` 흡혈·마나·상태이상 차단 불변 확인 | 없음 | 없음 |
| **`DBG-F095`** *(Re-audit #1)* | `800×600` 여관 버프 활성 + 무상태(`st=0`) 보스/네임드전에서 `_boss_box()`가 위치 패널 하단과 중첩(`B∩L`) · `Minor` | **`Resolved`** | `game/scripts/hud_art.gd:228,284-287,305-311,368`, `tests/phase5_combat_ui.gd:149-165` | `tests/phase5_combat_ui.gd` (**27/0**, Vulkan `30/0`), `#158` 18케이스 매트릭스, `p4-verifier` `p5r1_probe.gd` 36조합 | `_location_height()` 분리 및 `_boss_box()` 하강 `y = margin + maxf(hero_height(), _location_height()) + 8.0`. 실측: `#158` 18케이스 매트릭스(`B∩L 18/18==0, cel 18/18==0, poi 288/288==0`) + `p4-verifier` `p5r1_probe.gd` 36조합 `ui_overlaps==0` + `PHASE5_COMBAT_UI 27/0` CHECK 21–26 PASS | 없음 | 없음 |

### 4.2 Phase 5 Re-audit #1 신규 Pass 2 Findings (1건: 비차단 `Minor` Known Issue — `DBG-F096`)

#### [DBG-F096] 호위 미출현 단독 필드보스(`boss.pack_id == ""`) 사망 시 2페이즈 소환수 즉시 정리 누락 (`spec.md:9` 부분 불일치)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `IMP-004`
- **Area**: 필드 디렉터 보스 `pack_id` 초기화 및 소환수 정리(`game/scripts/field_director.gd:153-155,270-289,448-471,642-653,669-676`, `game/data/encounters.gd:15-19`, `spec.md:9`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: `boss.pack_id`가 `spawn_boss_escorts()`(`L469-470`) 내부에서만 초기화되어, 호위 확률 미당첨(`encounters.gd:15-19`: 노말 92% ~ 불지옥 70%) 또는 출현 시점 `headroom <= 0`으로 단독 출현한 필드보스는 `pack_id == ""` 상태로 2페이즈 소환수를 생성한다. 그 결과 보스 사망(`L670-672`) 시 `_free_pack_summons("")`가 `L643`(`if dead_pack.is_empty(): return`)에서 조기 종료해 소환수가 즉시 정리되지 않고 아레나에 잔존한다.
- **Evidence**:
  - `game/scripts/field_director.gd:153-155,270-289,469-470`: `_spawn(..., -1)`이 `pack_id`를 미설정하며, `spawn_boss_escorts()` 미호출 시 `boss.pack_id == ""` 유지.
  - `game/scripts/field_director.gd:460,642-644,670-672`: `_on_summon_requested()`가 빈 `pack_id`를 소환수에 전달 → 보스 사망 시 `_free_pack_summons("")` 무동작 반환(`game/tests/phase5_encounters_test.gd:679`는 `spawn_boss_escorts()` 선행 호출로 미탐).
  - **양자 교차 독립 런타임 프로브 실측**:
    - `p4-verifier` `p5r1_probe.gd`: **`PROBE_NO_ESCORT_BOSS_SUMMON pack_id='' before=3 after_boss_death=3 after_120m_prune=0`**
    - `p4-save-sec` `#160`: **`SOLO_BOSS_SUMMON boss_pack='' pre=3 mid=2 sum_zero=true after_death=2 after_150m_prune=0`**
- **Expected**: `spec.md:9` 계약(`"전투 소환수 ... 본체 사망 시 즉시 정리"`)에 따라 호위 동반 여부와 무관하게 필드보스 사망 시 2페이즈 소환수가 즉시 정리되어야 한다.
- **Actual**: 호위 동반 보스(8~30%)만 사망 시 소환수가 즉시 정리되고, 호위 미동반 단독 보스(70~92%)는 사망 직후 2페이즈 소환수 2~3체가 아레나에 남아 플레이어를 계속 공격한다(단, `is_summon=true` 무보상·`normal_runs` 비오염이며 `is_boss_escort=false`로 `>56m` 이탈 시 `after_120m_prune=0`/`after_150m_prune=0` 정상 회수됨).
- **Impact**: 영구 `MAX_EVENT_OVERFLOW` 고갈·웨이브 교착·무한 파밍은 발생하지 않아 비차단이나, 대다수 보스전에서 `spec.md:9`의 즉시 정리 계약 및 생존 보스 `bound_to_boss` 일관성이 어긋나고 보스 처치 전리품 습득 시 불필요한 잔존 전투가 이어진다.
- **Suggested Fix**: `game/scripts/field_director.gd:286` (`_spawn()` `if slot < 0:` 분기) 또는 `L459` (`_on_summon_requested()`)에 `if str(enemy_node.pack_id).is_empty(): enemy_node.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]` 2줄을 추가해 단독 보스에도 고유 `pack_id`를 보장한다.
- **Re-audit Method**: `spawn_boss_escorts()` 미호출 단독 보스 + 2페이즈 소환수 3체 상태에서 보스 처치 직후 `_live_event_count() == 0` 회귀 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `p4-verifier` + `#160` (`P5-RA1-SS-01`) 양자 독립 실증. `DBG-F090`/`XPF-F017`의 P0 영구 누수·웨이브 교착·다음 주기 차단은 완전 해소되어 `Resolved`, 본 엣지만 비차단 `Minor` Known Issue로 분리해 Section 8.2에 등재(Phase 6 착수 초입 2줄 선행 정리 권고).

---

## 5. Pass 3 — Security & Packaging Review

직전 13차 감사의 Pass 3 Finding **1건(`SEC-F015`, `Major`)이 `Resolved`**로 교차 검증되었으며, Save Schema v5(`game/scripts/slot_store.gd` 390줄 무변경), `audit_regression_test.gd` `134/0`, Phase 4 보안 경계(`SEC-F013`·`DBG-F076`), `--benchmark` 41액터, Windows 79-SVG 패키지 스모크까지 **신규 Pass 3 결함 0건(보안 차단 0건, 보안 잔존 0건)**으로 완전 통과했습니다.

### 5.1 기존 Pass 3 Findings Re-audit #1 추적표 (`SEC-F015`, 1/1 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 (13차) · 심각도 | Re-audit #1 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`SEC-F015`** *(Re-audit #1)* | 보스 2페이즈·네임드 18종 소환수 처치 시 풀 일반 보상 무한 파밍·`normal_runs` 영수증 오염 및 보스 호위 `field_id` 재입장 반복 수급 · `Major` (`XPF-F017`) | **`Resolved`** | `game/scripts/enemy.gd:76`, `game/scripts/field_director.gd:291-312,448-485,655-665`, `game/tests/phase5_encounters_test.gd:683-707,722-740` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#160` 디스크 재로드 프로브(`ESCORT_V5_RELOAD`, `SOLO_BOSS_SUMMON`), `p4-verifier` `p5r1_probe.gd` | ① 소환수 `is_summon=true, is_escort=false` 분리 및 `_defeated()`(`L656-665`)에서 `record_kill()` 완전 생략 — `p5r1_probe.gd`·`#160`·`PHASE5_ENCOUNTERS 619/0`에서 소환수 10체 처치 시 `seq_delta=0, coins/xp/lvl/drops/potion_drops/forest_kills==0, normal_runs` 불변 확인. ② `spawn_boss_escorts()`(`L475-480`) 결정적 `esc_id = "%s-esc-%d" % [bk, i]` 발급 — `p5r1_probe.gd` 및 `#160` `ESCORT_V5_RELOAD esc_n=2 gain=8 v5_ok=true load_ok=true dup0=false dup1=false next_cyc=true`로 Save Schema v5 디스크 직렬화·재로드 후 동일 `boss_key` 재입장 중복 보상 0 및 다음 주기 `12/2/boss/1-esc-0` 정상 허용 확인 | 없음 | 없음 |

### 5.2 Save Schema v5 무변경 · 보안 경계 · 벤치마크 · Windows 79-SVG 패키징 비회귀 요약

1. **Save Schema v5 무변경 및 신뢰 경계 비회귀 (`#160`, `p4-verifier`)**: `game/scripts/slot_store.gd`는 Phase 5 전체 기간 중 0줄 무변경(**390줄 유지**, **`SHA-256: CD889E66...`**, `SCHEMA = 5`), `game/tests/audit_regression_test.gd` **`134/0`**(`SEC-F014`·`DBG-F086` 비회귀), `game/tests/save_guard_test.gd` `0 fail`, `game/tests/expansion_session_test.gd` `115/0`, `game/tests/expansion_030_test.gd` `61/0` 전원 통과를 확인했습니다.
2. **Phase 3~4 보안 경계 비회귀 (`#160`, `p4-verifier`)**: `SEC-F013`(`game/scripts/main.gd:275-288` 전투 중 `return_scroll` Fail-Closed), `DBG-F076`(단일 원자적 귀환 커밋·롤백), `SEC-F011`(창고/여관 서비스 격리), `SEC-F006`(전투 중 현장 표석 차단, `tests/field_services_input.gd` `29/0`), `game/tests/phase4_combat_test.gd` `203/0` 모두 무회귀 통과했습니다.
3. **벤치마크 41액터 보존 및 Windows 79-SVG 패키징 위생 (`p4-verifier`, `#160`)**:
   - 완전 유휴 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1`: **`rc=0`** (`10.851s`, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 146`, `median_ms: 7.027`, `p95_ms: 11.649`, `p99_ms: 12.637`) 및 `tests/benchmark_cancel.gd` (`BENCHMARK_CANCEL paused=true actors=41 prior_samples=10`) 보존 확인.
   - Windows 격리 스모크 `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,823,862` B**): **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `.mcp/` 미혼입, `game/` 내 `.blend*` **0건**, UI 17스크립트 `STRAY_KO_IN_UI=0`, `Packaged windows game started, created a mage via the title and continued it.`, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 확인 *(기존 `export_presets.cfg` `*.blend,*.blend1` 방어 필터는 Phase 6 `SEC-F007` 유지)*.
- **Pass 3 Re-audit #1 신규 발견**: **0건** (보안 차단 0건, 보안 잔존 0건).

---

## 6. Cross-Pass Conflicts

직전 13차 감사의 활성 Cross-Pass Conflicts **3건(`XPF-F017`, `XPF-F018`, `XPF-F019`)이 3/3 (100%) 전원 `Resolved`**로 해소되었으며, **14차 Re-audit #1 활성 Cross-Pass Conflicts는 0건**입니다.

### 6.1 기존 Cross-Pass Conflicts Re-audit #1 해소 추적표 (`XPF-F017` ~ `XPF-F019`, 3/3 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original XPF ID | 원제 (13차) · 연계 Findings | 13차 → 14차 상태 | Changed documents/files | Tests/commands re-run | 해소 근거 (`#158`~`#160`, `p4-verifier`) | 잔여 리스크 · 신규 연계 |
| --- | --- | :---: | --- | --- | --- | --- |
| **`XPF-F017`** *(Re-audit #1)* | 소환·호위·네임드 완료 주장(`phase5_encounters_test.gd` 442/0) vs 무한 소환 파밍·`normal_runs` 오염·고아 호위 영구 웨이브 교착·`MAX_EVENT_OVERFLOW=6`/`28m` 안전 계약 우회 · 연계: `SEC-F015`, `DBG-F090`, `IMP-F059`, `DBG-F093` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/enemy.gd:76`, `game/scripts/field_director.gd:291-312,359-485,518-520,578-583,603-681,709-729`, `game/scripts/session.gd:399,477`, `game/tests/phase5_encounters_test.gd:683-802` | `game/tests/phase5_encounters_test.gd` (**619/0**), `#160`(`ESCORT_V5_RELOAD`, `OVERFLOW_CAP`, `NAMED_BIND`, `NAMED_DEATH_CLEAN`), `p4-verifier` `p5r1_probe.gd` | `SEC-F015`(소환수 10체 무보상·`normal_runs` 비오염 + 보스 호위 결정적 `"%s-esc-%d"` Save v5 재로드 중복 0), `DBG-F090`(보스/네임드 사망 정리·비생존 호위 `56m` 회수·`150m` 이탈 `live=0`·다음 주기 호위>0·웨이브 1파 스폰), `IMP-F059`(`named_boss` 포함 `headroom<=6` + `entry>=28.0m` 강제), `DBG-F093`(4/4 경계 방어) **4/4 `Resolved`** 및 회귀 단언 실효 통과로 Pass 1/Pass 2/Pass 3 충돌 완전 해소 | 호위 미출현 단독 보스 `pack_id == ""` 사망 직후 즉시 정리 엣지(비차단, 무보상·`>56m` 회수) / **`DBG-F096`** (`Minor`) |
| **`XPF-F018`** *(Re-audit #1)* | 네임드 18종·정예 6특성 완료 주장 vs `snow_charger` 0-Mark 주 공격·5종 네임드 허공 헛스윙·`aegis` 1프레임 이중 보호막(`51.5% HP`)·기절 중 특성 발동·보호막 원거리 무응전 · 연계: `IMP-F058`, `DBG-F091`, `DBG-F094`, `IMP-F060`, `IMP-F061` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/enemy.gd:158,189-193,245,251,390-427,565-569,751,928-941,959,990`, `game/scripts/monster_model.gd:175,195-196`, `game/scripts/player.gd:1045,1048-1060`, `game/tests/phase5_encounters_test.gd:91-133,156,183-228,376-432` | `game/tests/phase5_encounters_test.gd` (**619/0**), `game/tests/arsenal_test.gd` (**0 fail**), `#159` `REAUDIT1_SUMMARY 49/0`, `p4-verifier` `p5r1_probe.gd` | `IMP-F058`(18종×`ci=0..2` 0-Mark 0건, 주공격 `reach-0.1` 실패 0건), `DBG-F091`(`aegis` `affix_timer=14.0`·기절 중 `aegis`/`vanguard` 차단), `IMP-F060`(6특성 전원 `AffixAura != null`), `IMP-F061`(네임드 `boss_damage +30%`·`hook`/경직 면역·`_safe_summon_pos` `is_safe` 차단), `DBG-F094`(보호막 저격 `pack_alert_timer=6.0`+`alert_pack`+`mark_combat`, `spec.md:10` 불변) **5/5 `Resolved`**로 Pass 1/Pass 2 충돌 완전 해소 | 없음 / 신규 없음 |
| **`XPF-F019`** *(Re-audit #1)* | 신규 예고 4종 및 `monster_attack.gd:4` "바닥 예고=실제 판정" 계약 완료 주장 vs 회전 빔 수변 `2.27m` 절단 유령 피격(`4.50m`)·벽 관통 및 `track_hero` 벽 관통 · 연계: `DBG-F092` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/monster_attack.gd:76,310-330,340-344,377-378`, `game/tests/phase5_encounters_test.gd:437-539` | `game/tests/phase5_encounters_test.gd` (**619/0**), `game/tests/mark_geometry_test.gd` (**28/0**), `#159` `REAUDIT1_SUMMARY 49/0` | `DBG-F092` **1/1 `Resolved`**: `absf(spin_speed) <= 0.001` 수변 1방향 절단 제거(`shoreline=false, baked_mesh_max=6.80`), `_has_wall_between()` `layer 1` 벽 차단(`hp=100` vs 개활지 `hp=92`), `track_hero` `_clamp_zone_los()` 벽 앞 클램프(`dz=-1.35`), `DBG-F078` 빙결 동기화 비회귀 확인으로 Pass 1/Pass 2 충돌 완전 해소 | 없음 / 신규 없음 |

- **14차 Re-audit #1 활성 Cross-Pass Conflicts**: **0건**.

---

## 7. Prioritized Action Plan

### 7.1 P0 차단 항목 (Phase 5 `PASS` 및 Phase 6 진입 차단): **0건**

- 직전 `docs/audit/audit_report_13.md` Section 7.1의 **P0 차단 `Major` 6건 (`SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`) + 활성 Cross-Pass Conflicts 3건 (`XPF-F017`~`XPF-F019`)** 및 Section 7.2 **P1 권장 `Minor` 8건**이 **14/14 (100%) `Resolved`**로 확인되었고, 신규 `Critical`·`Major`·`Security`·`Cross-Pass` 결함도 **0건**이므로 **Phase 6 진입을 차단하는 P0 필수 수정 항목은 0건**입니다.

### 7.2 P1 Phase 6 착수 초입 선행 정리 권고 (비차단 `Minor` Known Issue 1건)

> 아래 1건은 Phase 5 게이트를 차단하지 않으나(`AI_AUDIT_DOC_STANDARD.md` §9 `Known Issues` 이관), Phase 6 본 작업에 착수하기 직전 첫 작업 단위에서 2줄 보정 및 회귀 단언 1건을 추가하면 `spec.md:9`의 "전투 소환수 본체 사망 시 즉시 정리" 계약을 단독 보스(70~92%) 경로까지 100% 완결할 수 있습니다.

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`DBG-F096`** *(14차 신규 Known Issue)* | Debug (`DBG-001`/`IMP-004`) | `game/scripts/field_director.gd:286,459`, `game/tests/phase5_encounters_test.gd` | `_spawn()` `if slot < 0:` 분기(`L286`) 또는 `_on_summon_requested()`(`L459`)에 `if str(enemy_node.pack_id).is_empty(): enemy_node.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]` 2줄을 추가하고, `spawn_boss_escorts()` 미호출 단독 보스 + 2페이즈 소환수 3체 처치 직후 `_live_event_count() == 0` 회귀 단언 추가 |

### 7.3 P2 장기 이월 및 비차단 참고 항목 (Phase 6 장기 이월 4건 + Observations 2건)

| 우선순위 | Finding ID | 구분 | 대상 파일 · 기준 문서 | Phase 6 연계 및 참고 내용 |
| :---: | --- | :---: | --- | --- |
| **P2-1** | **`DBG-F064`** | Phase 6 장기 이월 (`Info`) | `tasks/volume_up_060.md:189,212-214,248`, `game/scripts/area_map.gd` | `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 |
| **P2-2** | **`DBG-F054`** | Phase 6 장기 이월 (`Minor`) | `tasks/volume_up_060.md:76-78,143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 |
| **P2-3** | **`DBG-F036`** | Phase 6 장기 이월 (`Major`, 4차) | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `BUILD_GUIDE.md` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 · `1920×1080` Forward+ Vulkan 120초 GPU 벤치마크 **`p95 ≤ 16.7ms`** 달성 |
| **P2-4** | **`SEC-F007`** | Phase 6 장기 이월 (`Info`) | `game/export_presets.cfg:8,24`, `tasks/volume_up_060.md:143` | `export_presets.cfg` `*.blend,*.blend1` 방어 배제 필터 명시 및 `.pck` 확장 스모크 정비 |
| **P2-5** | **`IMP-F065`** | 비차단 Observation (`Info`) | `game/scripts/field_director.gd:839-854`, `game/scripts/session.gd:432-436` | 네임드 팩/3파 웨이브 `route.trace` 합산 가속 및 `boss > named_boss` 상단 HP 바 우선순위(계약 위반 없음, 향후 UX 폴리시 참고) |
| **P2-6** | **`IMP-F043`** | 비차단 Observation (`Info`, 9차) | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC 12/12 `Idle` `LOOP_LINEAR` 유지; 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

---

## 8. Accepted Risks, Known Issues, and Deferred Items

### 8.1 Accepted Risks (신규 승인 위험 수용: **0건**)

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Known Issues & Observations

#### A. 비차단 `Minor` Known Issues (1건 — `AI_AUDIT_DOC_STANDARD.md` §9 이관 · Phase 6 초입 2줄 정리 권고)

| Finding ID | Pass | 심각도 / Status | 연계 기존 ID | 대상 파일 · 줄번호 | 요약 및 비차단 근거 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F096`** | Pass 2 | `Minor` / `Needs Fix` *(Known Issue)* | `DBG-F090` | `game/scripts/field_director.gd:153-155,270-289,448-471,642-653,669-676`, `game/data/encounters.gd:15-19`, `spec.md:9` | 호위 미출현 단독 필드보스(70~92%) `boss.pack_id == ""`로 인해 보스 사망 직후 2페이즈 소환수가 즉시 정리되지 않음(단, `is_summon=true` 무보상·`normal_runs` 비오염이며 `>56m` 이탈 시 `after_120m_prune=0`/`after_150m_prune=0` 정상 회수되어 영구 누수·웨이브 교착·무한 파밍 없으므로 게이트 비차단) |

#### B. 비차단 `Info` Observations (2건 — 13차 유지 1건 + 9차 유지 1건)

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F065`** *(13차 유지)* | 13차 (Phase 5) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/scripts/field_director.gd:839-854`, `game/scripts/minimap.gd:83-92`, `game/scripts/session.gd:432-436` | `boss > named_boss` HUD/미니맵 우선순위 일관성 및 D2–D4 3파 웨이브/네임드 팩 `route.trace` 합산 가속 관찰(`spec.md:9` 위반 없음, 향후 UX 폴리시 참고) |
| **`IMP-F043`** *(9차 유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `Idle` `LOOP_LINEAR` 정상 재생 유지(`village.gd:58-60` 런타임 패치); 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

### 8.3 Deferred to Later Phase

#### A. Phase 5 기존 14건 + Part A 7/7 완전 종결 확인

- **Phase 5 기존 시정 대상 14건 (`Major` 6 + `Minor` 8) + Cross-Pass Conflicts 3건 (`XPF-F017`~`019`)**: 본 14차 Re-audit #1에서 **14/14 + 3/3 (100%) 전원 `Resolved`**로 종결되었습니다(`IMP-F065` `Info` Obs는 Section 8.2 유지).
- **Part A 종결 7건 (`IMP-F055`, `IMP-F056`, `IMP-F049`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089`)**: 직전 13차 종결 상태를 유지하며 본 재감사에서도 **7/7 무회귀**를 확인했습니다.

#### B. Phase 6 장기 이월 항목 4건 유지 (`Deferred to Later Phase` — 14차 신규 이월 0건)

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F064`** *(Phase 6 부분)* | 7~9차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189,212-214,248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드 완료; **Phase 6** 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78,143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — **Phase 6** 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77,143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표 *(Phase 5 Re-audit #1에서도 `benchmark_mode=true` 41액터 및 완전 유휴 헤드리스 `--benchmark` `rc=0, assets_valid=true` 비회귀 유지 확인)* |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8,24` | 현시점 `game/` `.blend*` 0건 및 79종 SVG `0 failures` 유지; **Phase 6** `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`; `IMP-F027`의 `% 5` 제거는 Phase 4 반영 완료)은 `docs/audit/audit_report_4.md`~`13.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Documentation Updates Required

### 9.1 Phase 5 문서 동기화 완료 확인 (`IMP-F064` `Resolved` · `Needs Spec Clarification: 0건`)

- 직전 13차 감사에서 지적된 운영·기준 문서 드리프트 **`IMP-F064`**와 부수 참고 2개소가 모두 동기화 완료(**`Resolved`**)되었습니다:
  1. `BUILD_GUIDE.md:62`: 공식 등록 QA **45종**(`game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd` 포함) + `tests/benchmark_cancel.gd` = **총 46종**으로 `scripts/build.py:24-39`와 1:1 일치 확인.
  2. `spec.md:5,9`: `"Schema v5 확정 계약"` 표현 정리 및 Phase 5 시정 확정 계약(`MAX_EVENT_OVERFLOW = 6` `named_boss` 포함, `entry >= 28m`, 결정적 호위 영수증 `"%s-esc-%d"`, 전투 소환수 무보상·본체 사망 시 즉시 정리, 수변 회전 빔 전장 표시·`layer 1` 벽 차단, `benchmark_mode` 41액터) 동기화 확인.
  3. `IMPLEMENTATION_SUMMARY.md:49,64`: `PHASE4_UI_INPUT` 헤드리스 `116/0` / Forward+ Vulkan `--capture 123/0` 구분 병기 및 감사 #13 시정 완료·`46/46 PASS`·`PHASE5_ENCOUNTERS 619/0`·`PHASE5_COMBAT_UI 27/0(Vulkan 30/0)` 기록 동기화 확인.
  4. `tasks/volume_up_060.md:400-418`: Section 9.1 감사 #13 시정 계획·14/14 완료 내역·검증 결과 동기화 확인.
- **활성 `Needs Spec Clarification` 항목**: **0건** — Phase 5 확정 계약과 기준 문서·구현·테스트가 명확히 확정되어 있습니다.

### 9.2 Phase 6 착수 시 참고 문서 정비 (필수 차단: **0건**)

- **필수 차단 문서 갱신**: **0건**.
- **Phase 6 최종 릴리스 시 동기화 예정**: `DBG-F096` 선행 정리 후 Phase 6 성능 최적화·릴리스 버전(`config/version`, `README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`, `IMPLEMENTATION_SUMMARY.md`, `LESSONS_LEARNED.md`, `tasks/volume_up_060.md`) 일괄 갱신.

---

## 10. Re-audit & Verification Criteria

### 10.1 `docs/audit/audit_report_13.md` Section 10.1 P0 차단 `Major` 6건 + `XPF` 3건 완료 대조표 (6/6 전수 달성)

- [x] **`SEC-F015` (`XPF-F017`)**: 소환수 10체 처치 시 `seq_delta == 0`, `coins/xp/lvl/drops/potion_drops/forest_kills == 0`, `normal_runs` 불변 및 보스 호위 결정적 `"%s-esc-%d"` Save Schema v5 디스크 재로드 후 동일 `boss_key` 중복 보상 `0`·다음 주기 정상 허용(`ESCORT_V5_RELOAD`, `phase5_encounters_test.gd:683-707,722-740`) 확인.
- [x] **`DBG-F090` (`XPF-F017`)**: 보스+호위 2+소환 4 처치 후 `150m` 이탈·`_prune_events()` 실행 시 `_live_event_count() == 0`, `boss_escorts.is_empty() == true`, 다음 주기 `spawn_boss_escorts() > 0`, 후속 웨이브 1파 정상 스폰 및 네임드 처치 시 소환수 즉시 정리(`rem_sum=0`)·90m 이탈 `0` 확인(`phase5_encounters_test.gd:708-756`) *(호위 미출현 단독 보스 즉시 정리 엣지는 비차단 `DBG-F096` 분리)*.
- [x] **`IMP-F059` (`XPF-F017`)**: `_live_event_count()` `named_boss` 포함·`is_queued_for_deletion()` 반영, 기존 이벤트 3체 + 입구 `32m` 용사 `trigger_named()` 시 총 이벤트 액터 `6 (<= 6)` 및 `named_boss` 입구 거리 `31.0m (>= 28.0m)`, 입구 `20m` 강제 호출 `false` 거부(`OVERFLOW_CAP`, `phase5_encounters_test.gd:757-767`) 확인.
- [x] **`IMP-F058` (`XPF-F018`)**: 18종 네임드 전원 × `cast_index 0..2` 전 액션 0-Mark `0건`(`snow_charger` `"double_charge"` 전개 포함) 및 전 18종 `reach == row[5]`·`dist = reach - 0.1` 주 공격 적중 실패 `0건`(`REAUDIT1_SUMMARY 49/0`, `phase5_encounters_test.gd:91-133`) 확인.
- [x] **`DBG-F091` (`XPF-F018`)**: `aegis` 개시 보호막 파괴 직후 1프레임·10s `shield_amount() == 0` 유지(`affix_timer = 14.0` 기동, 14s 경과 후 `sh=16` 정상 재부여) 및 기절(`stun`) 중 `aegis`/`vanguard` 전면 차단·해제 후 정상 가속(`phase5_encounters_test.gd:183-195,212-218`) 확인.
- [x] **`DBG-F092` (`XPF-F019`)**: 실 수변 회전 빔 `shoreline=false, baked_mesh_max=6.80`(유령 피격 0건), 고체 벽(`layer 1`) 뒤 회전 빔 차단(`hp=100` vs 개활지 `hp=92`), 벽 뒤 `track_hero` `_clamp_zone_los()` 클램프(`dz=-1.35`) 및 `DBG-F078` 빙결 동기화 비회귀(`phase5_encounters_test.gd:437-539`) 확인.

### 10.2 `docs/audit/audit_report_13.md` Section 10.2 P1 권장 `Minor` 8건 완료 대조표 (8/8 전수 달성)

- [x] **`DBG-F093` (`XPF-F017`)**: 웨이브 `headroom <= 0` 만석 차단·예고 링 유지, 네임드 `56m` 회수 `next_named_at = elapsed + NAMED_COOLDOWN * 0.5`·호위 `bound_to_named` 결속(`NAMED_BIND`), 소환 `is_encounter_safe(spot)`, `_drain_kills()` 비-`SAVE_FAILED` 단건 폐기 및 `session.gd:399,477` `_slot` 가드 4/4 통과 확인(`phase5_encounters_test.gd:768-802`).
- [x] **`IMP-F060` (`XPF-F018`)**: 정예 특성 6종 전원(`vanguard` `"ffd37a"` 포함) `AffixAura != null` (`missing=[]`) 및 무특성 정예 `AffixAura == null` 확인(`phase5_encounters_test.gd:156,220-228`).
- [x] **`IMP-F061` (`XPF-F018`)**: `player.gd:1045` `enemy.get("is_named") == true` (`arsenal_test.gd` 0 fail), 네임드 `boss_damage +30%`(`100→130`), `hook`/경직 면역 및 `_safe_summon_pos()` `is_safe(p)` 차단 확인(`phase5_encounters_test.gd:376-405`).
- [x] **`DBG-F094` (`XPF-F018`)**: `aegis` 비우회 보호막 저격 시 `pack_alert_timer=6.0`, `alert_pack(6.0)`, `hero.mark_combat()` 발동 및 `spec.md:10` `lifesteal`/`mana_on_hit`/상태이상 차단 불변·DoT 오발동 차단 확인(`phase5_encounters_test.gd:407-432`).
- [x] **`DBG-F095`**: `800×600` (`1.00/1.25/1.50`) 여관 버프+`st=0` 포함 18케이스(`B∩L 18/18==0, cel 18/18==0, poi 288/288==0`) + 36조합 `ui_overlaps==0` 및 `tests/phase5_combat_ui.gd` CHECK 21–26 PASS 확인.
- [x] **`IMP-F062`**: 18종 네임드·6종 보스 × 9조합 동적 폰트 피팅 실측 **`trunc_total=0/216`**, **`vclip_total=0/162`**, **`min_px_seen=15`**, `tests/phase5_combat_ui.gd` CHECK 27 PASS 확인.
- [x] **`IMP-F063`**: `minimap.gd` `_guardian_is_named` 보라색 `#e2a8ff` 전이 5단계 통과 및 `hud_art.gd:354-360` 보스 바 `6.0px`+보호막 상단 `2.5px` 청록 띠 분리 확인.
- [x] **`IMP-F064`**: `BUILD_GUIDE.md:62` 공식 등록 QA `45종`·총 `46종`과 `scripts/build.py:24-39` 1:1 일치 및 `spec.md:5,9`·`IMPLEMENTATION_SUMMARY.md:49,64` 동기화 확인.

### 10.3 `docs/audit/audit_report_13.md` Section 10.3 공식 46/46 QA · Windows 79-SVG 스모크 · `--benchmark` 41액터 · 유휴 `FOG_BENCH` · Save v5 · 시각 재캡처 2종 최종 게이트 (전수 달성)

- [x] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 통합 실행 **`BUILD_RC=0`** (`821.930s`, 로그 `4,249`줄, **`STRICT_HITS=0`**), 공식 QA **46/46 PASS (`0 failures`)**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, Windows 패키지(`250,823,862` B) 마법사 생성·이어하기 PASS (`CLEANED_EXISTS=False`, `dist/` 보존).
- [x] `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` 완전 유휴 **`rc=0`** (`10.851s`, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 146`, `p95_ms: 11.649`) 무회귀 확인.
- [x] `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` 완전 유휴 단독 `FOG_BENCH` **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_p95_ms=0.842 (< 2.0ms)`** (`33/0`, `0.295s`) 무회귀 확인.
- [x] `game/scripts/slot_store.gd` Save Schema v5 무변경(**390줄 유지**, **`SHA-256: CD889E66...`**) 및 `game/tests/audit_regression_test.gd` **`134/0`** 비회귀 확인.
- [x] Forward+ Vulkan 시각 재캡처 2종 교차 육안 검수 **2/2 PASS**: `art/review/v060_phase5_named_pack.png`(우측 미니맵 네임드 보라색 `#e2a8ff` 마커 확인) 및 `art/review/v060_phase5_boss_phase2.png`(보스 바 상단 `2.5px` 청록 보호막 띠 분리 및 하단 `3.5px` 적색 HP 동시 가시 확인).
- [x] `XPF-F017`~`XPF-F019` **3/3 `Resolved`** 전환 및 활성 Cross-Pass Conflicts **0건**.

### 10.4 Phase 6 착수 초입 `DBG-F096` 선행 정리 기준 및 Phase 6 최종 릴리스 게이트 체크리스트

- [ ] **`DBG-F096` 선행 정리 기준 (Phase 6 착수 초입 권고)**: `game/scripts/field_director.gd:286` 또는 `L459`에 단독 보스 고유 `pack_id` 초기화 2줄 추가 후, `spawn_boss_escorts()` 미호출 단독 보스 + 2페이즈 소환수 3체 처치 직후 `_live_event_count() == 0` 회귀 단언이 포함된 `game/tests/phase5_encounters_test.gd` 통과 확인.
- [ ] **Phase 6 성능·최적화 (`DBG-F064` · `DBG-F054`)**: `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 검토 및 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 적용.
- [ ] **Phase 6 공식 GPU 벤치마크 게이트 (`DBG-F036`)**: 공식 Windows 릴리스 지옥 3 · 화산 41액터 · `1920×1080` Forward+ Vulkan · 예열 30초 + 수집 120초 벤치마크에서 **`p95 ≤ 16.7ms`**, `assets_valid == true`, `min/max_actors == 41` 달성 확인.
- [ ] **Phase 6 패키징·보안·문서 마감 (`SEC-F007`)**: `game/export_presets.cfg` `*.blend,*.blend1` 방어 배제 필터 명시 및 `.pck` 확장 스모크 정비, `v0.6.0` 최종 문서(`README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`, `IMPLEMENTATION_SUMMARY.md`, `LESSONS_LEARNED.md`) 동기화 및 공식 46/46+ QA + Windows 79-SVG 스모크 최종 통과.

---

## 11. Final Decision

### Final Decision: **`PASS`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`**
  - 차단 실패가 **0건**이며, 신규 발굴된 비차단 `Minor` Known Issue 1건(**`DBG-F096`**)은 `field_director.gd` 2줄 보정 및 회귀 단언 1건 추가로 원인과 해법이 완전히 국소화되어 있으므로 구조 재작성이나 Phase 분할 없이 정상 진행(`Continue`)할 수 있습니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 · Section 16 · Section 17 충족 근거)

1. **차단 게이트 100% 충족 (§9 · §16)**: `Critical` **0건**, 활성 `Major` **0건** (13차 차단 Major **6/6 `Resolved`**), 보안 잔존 **0건** (`SEC-F015` **`Resolved`** + `game/scripts/slot_store.gd` Save Schema v5 무변경 390줄 유지), `Needs Spec Clarification` **0건**, 활성 Cross-Pass Conflicts **0건** (`XPF-F017`~`XPF-F019` **3/3 `Resolved`**), P1 권장 `Minor` **8/8 `Resolved`**, 직전 Part A **7/7** 무회귀가 교차 입증되었습니다.
2. **공식 단일 통합 빌드 · 46/46 QA · Windows 79-SVG 스모크 · `--benchmark` · `FOG_BENCH` · 시각 재캡처 2종 전수 통과**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` **`BUILD_RC=0`** (`821.930s`, 로그 `4,249`줄, **`STRICT_HITS=0`**), 공식 QA **46/46 PASS** (`PHASE5_ENCOUNTERS 619/0`, `PHASE5_COMBAT_UI 27/0` [Vulkan `30/0`]), Windows 패키지(`250,823,862` B) **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS (`CLEANED_EXISTS=False`, `dist/` 보존).
   - 완전 유휴 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`rc=0`**, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `p95_ms: 11.649`.
   - 완전 유휴 단독 `FOG_BENCH` **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_p95_ms=0.842 (< 2.0ms)`** (`33/0`).
   - 3명 도메인 감사원(`#158`~`#160`) + `p4-verifier` 교차 독립 프로브(오탐 **0건**), Forward+ Vulkan 시각 재캡처 2종 육안 검수(**2/2 PASS**), 기존 테스트 비약화 감사(약화 **0건**, 13차 사각지대 **8/8 해소**) 전수 통과.
3. **비차단 신규 엣지 투명 이관 (§9)**: 호위 미출현 단독 필드보스의 소환수 즉시 정리 누락(**`DBG-F096`**, `Minor`)은 무보상·`normal_runs` 비오염·`>56m` 정상 회수로 영구 누수·웨이브 교착·무한 파밍이 없으므로 §9 규정에 따라 Section 8.2 `Known Issues`로 명시 이관하며 Phase 6 진입을 차단하지 않습니다.

#### Remaining Non-blocking Known Issues, Observations & Later-Phase Risks

- **비차단 `Minor` Known Issue 1건 (Section 8.2 — Phase 6 착수 초입 2줄 선행 정리 권고)**: **`DBG-F096`** (`field_director.gd:286`/`L459` 호위 미출현 단독 보스 `boss.pack_id == ""` 2페이즈 소환수 즉시 정리 누락).
- **비차단 `Info` Observations 2건 (Section 8.2)**: `IMP-F065`(`boss > named_boss` HUD/미니맵 우선순위 및 `route.trace` 합산 관찰), `IMP-F043`(NPC `.glb.import` 원시 `Idle` 루프).
- **Phase 6 장기 이월 4건 (Section 8.3)**: `DBG-F064`(콜드 베이크 사전 구움), `DBG-F054`(MultiMesh/GLB 최적화), `DBG-F036`(공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms`), `SEC-F007`(`export_presets.cfg` `*.blend,*.blend1` 필터 및 `.pck` 확장 스모크).

#### Phase 6 Entry Approval

- **Phase 6 진입 승인**: v0.6.0 Phase 5(다종 혼합 무리·연속 2~3파 웨이브·네임드 필드 중급보스 18종·정예 6특성·6보스 2페이즈·신규 바닥 예고 4종·HUD/미니맵/POI/동적 폰트·영수증/소환수 보안 격리·Save Schema v5 무변경 보존)의 모든 차단 품질·전투·UX·보안·벤치마크·시각·문서 게이트가 **`PASS`**로 마감되었으므로 **Phase 6(성능 최적화·배포 폴리시·최종 릴리스)** 착수를 승인합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 5 Re-audit #1에서 직전 13차 감사(`docs/audit/audit_report_13.md`)의 **차단 `Major` 6/6건, 활성 Cross-Pass Conflicts 3/3건(`XPF-F017`~`XPF-F019`), P1 권장 `Minor` 8/8건이 14/14 (100%) 전원 `Resolved`**로 교차 검증되었고(직전 Part A 7/7 무회귀 유지), 단일 통합 공식 빌드·**46/46 QA PASS**(`821.930s`, `STRICT_HITS=0`), Windows **79-SVG 스모크**, 완전 유휴 단독 **`--benchmark`** 41액터(`rc=0`, `assets_valid=true`), 완전 유휴 단독 **`FOG_BENCH`**(`inc_p95=0.028ms`, `full_p95=0.842ms`), Save Schema v5(`slot_store.gd` 390줄) 무변경, Forward+ Vulkan 시각 재캡처 2종 육안 검수(**2/2 PASS**)까지 전수 통과해 **최종 판정 `PASS` — Phase 6 진입 승인**으로 마감했습니다.

아래 프롬프트를 사용해 `docs/audit/audit_report_14.md`의 Phase 5 `PASS` 확정 결과와 Phase 6 착수 초입 선행 정리 권고 1건(`DBG-F096`)·장기 이월 4건을 기준 문서 및 실제 코드와 대조한 뒤 Phase 6 작업을 진행해 주세요.

```text
docs/audit/audit_report_14.md의 v0.6.0 Phase 5 Re-audit #1 최종 감사 결과(최종 판정: PASS, Repeated Failure Diagnosis: Continue; 13차 차단 Major 6/6 + XPF 3/3 + P1 Minor 8/8 전원 14/14 Resolved, Part A 7/7 무회귀 유지, 단일 통합 공식 빌드·46/46 QA·Windows 79-SVG 스모크·단독 --benchmark 41액터 exit 0·유휴 FOG_BENCH inc_p95=0.028ms / full_p95=0.842ms·Save Schema v5 무변경·시각 재캡처 2종 전수 PASS, Phase 6 진입 승인)를 읽으세요.
본 보고서의 비차단 Known Issue 1건(DBG-F096)과 Phase 6 본 범위(장기 이월 4건 포함)를 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, DESIGN_DECISIONS.md, IMPLEMENTATION_SUMMARY.md, BUILD_GUIDE.md) 및 실제 코드와 대조한 뒤, 아래 순서로 Phase 6 작업을 진행해 주세요.

1. Phase 6 착수 초입 선행 정리 권고 (비차단 Minor Known Issue 1건):
   - DBG-F096 (game/scripts/field_director.gd:286,459, game/tests/phase5_encounters_test.gd): 호위 미출현 단독 필드보스(노말 92% ~ 불지옥 70%)가 boss.pack_id == "" 상태로 2페이즈 소환수를 생성해 보스 사망 직후 _free_pack_summons("")가 조기 반환하는 엣지를 해소하세요. _spawn()의 if slot < 0: 분기(L286) 또는 _on_summon_requested()(L459)에 `if str(enemy_node.pack_id).is_empty(): enemy_node.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]` 2줄을 추가하고, spawn_boss_escorts() 미호출 단독 보스 + 2페이즈 소환수 3체 처치 직후 _live_event_count() == 0 회귀 단언을 game/tests/phase5_encounters_test.gd에 추가하세요.

2. Phase 6 본 범위 및 장기 이월 4건 + 비차단 참고(IMP-F065, IMP-F043):
   - DBG-F064 (game/scripts/area_map.gd, tasks/volume_up_060.md): AreaMap.chart_texture() 콜드 베이크 사전 구움(res://assets/maps/) 최적화 검토 및 적용.
   - DBG-F054 (tasks/volume_up_060.md): 512x448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 clustered_sites 최적화.
   - DBG-F036 (docs/audit/audit_report_4.md, docs/audit/audit_4_remediation.md, BUILD_GUIDE.md): 공식 Windows 릴리스 지옥 3 · 화산 41액터 · 1920x1080 Forward+ Vulkan 120초 GPU 벤치마크에서 p95 <= 16.7ms 목표 달성 검증.
   - SEC-F007 (game/export_presets.cfg:8,24): Windows/Linux 프리셋 exclude_filter에 *.blend,*.blend1 방어 배제를 명시하고 .pck 확장 스모크를 정비.
   - 비차단 Observations 참고: IMP-F065(boss > named_boss HUD 우선순위 및 route.trace 합산), IMP-F043(향후 NPC 에셋 리임포트 시 7종 .glb.import 원시 Idle loop_mode = 1 정비).

3. Phase 4~5 확정 불변식 유지:
   - Save Schema v5(game/scripts/slot_store.gd 390줄·40/40 변조 경계) 무회귀 보존, SEC-F013 전투 중 return_scroll Fail-Closed 및 DBG-F076 단일 원자적 귀환 커밋 유지, SEC-F015 소환수 무보상·normal_runs 비오염 및 보스 호위 결정적 영수증("%s-esc-%d") 유지, benchmark_mode=true 41액터 유지, 79 SVG 정적 핀(checked_refs 26/26) 및 UI 17개 스크립트 STRAY_KO_IN_UI=0 유지.

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. 선행 정리 및 Phase 6 구현 완료 후 아래 명령으로 전체 회귀·패키지 스모크·벤치마크·성능을 검증하고 결과를 기록해 주세요:
- python scripts/build.py --target windows --output <TEMP> --test --smoke (실행 후 <TEMP> 삭제, dist/ 보존, 46/46+ QA PASS, STRICT_HITS=0 및 PACKED_GLYPHS windows 79 loaded, 0 failures 확인)
- godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1 (assets_valid == true, min_actors == 41, max_actors == 41, exit 0 확인) + Phase 6 공식 Windows 릴리스 120초 GPU 벤치마크(p95 <= 16.7ms)
- godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd (유휴 FOG_BENCH inc_p95 < 0.5ms, full_p95 < 2.0ms 무회귀 확인)
```
