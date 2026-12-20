# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 4 Re-audit #1 최종 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 4 Re-audit #1** (12차 보고서, 직전 `docs/audit/audit_report_11.md` `HOLD` 시정본 전수 재감사·연계 이월 `IMP-F032` 최종 종결 및 Phase 5 진입 게이트 판정) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` `config/version="0.5.0"`) + 미커밋·미추적 작업본 (본 보고서 작성 직전 `git status --short` **722건**: 수정 추적 **84개** · 미추적 **638개**; 11차 715건 대비 수정 `+6` [`game/assets/ui/glyphs/{bow,shield,skill_point,staff}.svg`, `game/scripts/field_director.gd`, `game/scripts/runtime_benchmark.gd`] · 미추적 `+1` [`docs/audit/audit_report_11.md`]; 본 보고서 작성 후 723건 예상) |
| **기준 문서** | `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `tasks/volume_up_060.md` (Section 3·8·8.1), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 44종 QA·Windows 79-SVG 패키지 스모크·단독 `--benchmark`·유휴 단독 `FOG_BENCH`·독립 런타임 프로브 및 Forward+ Vulkan 시각 캡처 4종 직접 육안 검수) |
| **자산 실측** | `game/assets/models/` 전체 GLB **309종** (`items/` **135종** [신규 `item_090..134` 45/45 유효 glTF2·`.import` 완비], `field/` 55종, `village/` 40종 등), `game/assets/ui/items/item_000..134.png` **135종** (`384×384` RGBA·절단 0·중복 0), `game/assets/ui/glyphs/*.svg` **79종** (`64×64` 62 + `192×192` 16 + `20×20` 1, XML 오류 0, `.import` 79/79), `game/` 내 `.blend*` **0건** |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`543.655s`** (9분 3.7초), 총 로그 `4,201`줄, **`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` 0건 (`STRICT_HITS=0`)**, 공식 QA **44/44 PASS** (등록 43종 + `tests/benchmark_cancel.gd`, `0 failures`), Windows 패키지 `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,788,875` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제 확인(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` · 유휴 `FOG_BENCH`** | `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` → **`rc=0`** (`11.737s`, **`assets_valid: true`**, `min/max_actors: 41`, `frames: 146`, `median_ms: 6.968`, `p95_ms: 11.239`, `p99_ms: 12.54`); 유휴 단독 `FOG_BENCH` → **`rc=0`** (`0.296s`, `33/0`, **`inc_median_ms=0.027`, `inc_p95_ms=0.042 (< 0.5ms)`, `full_median_ms=0.624`, `full_p95_ms=0.648 (< 2.0ms)`**) |
| **연계 이월 3건 Re-audit** | **`IMP-F032`** *(11차 `Partially Resolved`)* → **`Resolved` (완전 종결)** · **`IMP-F037`** → **`Resolved` 유지 (비회귀)** · **`DBG-F073`** → **`Resolved` 유지 (비회귀)** — **3/3 완전 종결** |
| **기존 26건 + XPF 4건 Re-audit #1** | 기존 26건 중 **`Resolved` 25건** (**Major 15/15 100% 해소** + **Minor 10/11 해소**) + **`Partially Resolved` 1건** (`IMP-F049`, Minor) · `Still Open` **0건** · `Regressed` **0건**; Cross-Pass Conflicts **4/4 (`XPF-F013`~`XPF-F016`) 100% `Resolved`** (활성 충돌 **0건**) |
| **Re-audit #1 신규 발견** | **6건** = 비차단 `Minor` Known Issues **4건** (`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`, `Status: Needs Fix`) + 비차단 `Info` Observations **2건** (`IMP-F057`, `DBG-F089`, `Status: Verified` [Observation]); 신규 Critical / Major / Security / Cross-Pass 결함 **0건** |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` §9·§16·§17 기준 · `Repeated Failure Diagnosis`: **`Continue`** — Critical **0**, 활성 Major **0** [15/15 해소], Security 잔존 **0** [2/2 해소 + `IMP-F032` 종결], `Needs Spec Clarification` **0**, 활성 Cross-Pass Conflicts **0** [4/4 해소]; 잔여 비차단 `Minor` Known Issues **4건**은 §9에 따라 `Known Issues`로 명시 이관하며 Phase 5 착수 초입 선행 정리 권고 → **Phase 5 진입 승인**) |

### Phase 4 Re-audit #1 상태 전이 요약표 (연계 이월 3건 + 기존 26건 + 신규 6건 + XPF 4건)

| 구분 | 직전 상태 (`audit_report_11`) | 12차 Re-audit #1 상태 | 건수 | 해당 Finding ID |
| --- | --- | --- | ---: | --- |
| **연계 이월 (별도 추적, 3건)** | `Resolved` 2 (`IMP-F037`, `DBG-F073`), `Partially Resolved` 1 (`IMP-F032`) | **`Resolved` 3 (3/3 완전 종결)** | **3** | **`IMP-F032`** (`Partially Resolved` → **`Resolved`**), `IMP-F037` (`Resolved` 유지), `DBG-F073` (`Resolved` 유지) |
| **Pass 1 기존 (11건)** | `Needs Fix` (Major 5, Minor 6) | **`Resolved` 10**, **`Partially Resolved` 1** | **11** | `Resolved`: `IMP-F044`~`048` (Major 5/5), `IMP-F050`~`054` (Minor 5) / `Partially Resolved`: **`IMP-F049`** (Minor 1) |
| **Pass 2 기존 (13건)** | `Needs Fix` (Major 9, Minor 4) | **`Resolved` 13** | **13** | `Resolved`: `DBG-F074`~`082` (Major 9/9), `DBG-F083`~`086` (Minor 4/4) |
| **Pass 3 기존 (2건)** | `Needs Fix` (Major 1, Minor 1) | **`Resolved` 2** | **2** | `Resolved`: `SEC-F013` (Major 1/1), `SEC-F014` (Minor 1/1) |
| **기존 Individual 합계 (26건)** | **`Needs Fix` 26 (Major 15, Minor 11)** | **`Resolved` 25 / `Partially Resolved` 1** | **26** | **Major 15/15 (100%) + Minor 10/11 해소, `Still Open` 0, `Regressed` 0** |
| **12차 신규 Pass 1 (3건)** | — *(신규)* | **`Needs Fix` *(Known)* 2 / `Verified` *(Obs)* 1** | **3** | Known (`Minor`): `IMP-F055`, `IMP-F056` / Obs (`Info`): `IMP-F057` |
| **12차 신규 Pass 2 (3건)** | — *(신규)* | **`Needs Fix` *(Known)* 2 / `Verified` *(Obs)* 1** | **3** | Known (`Minor`): `DBG-F087`, `DBG-F088` / Obs (`Info`): `DBG-F089` |
| **12차 신규 Pass 3 (0건)** | — *(신규)* | — | **0** | 없음 *(보안 차단 0, 보안 잔존 0)* |
| **Phase 4 누적 Individual 합계** | 기존 26 + 신규 6 | **`Resolved` 25 / `Partially Resolved` 1 / `Needs Fix` *(Known)* 4 / `Verified` *(Obs)* 2** | **32** | `IMP-F044`~`057` (14), `DBG-F074`~`089` (16), `SEC-F013`~`014` (2) |
| **Cross-Pass Conflicts (별도, 4건)** | 활성 `Hold` 4건 (`Major` 4) | **`Resolved` 4 (활성 0건)** | **4** | `XPF-F013`, `XPF-F014`, `XPF-F015`, `XPF-F016` (4/4 `Resolved`) |

### Phase 4 누적 Pass별 · 심각도별 집계 (기존 26건 + 12차 신규 6건 = 누적 Individual 32건)

| Audit Pass | Critical | Major | Minor | Info | 누적 합계 | 활성 잔여 (비차단 Known Issues · Obs 포함) | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **5** *(5/5 해소)* | **8** *(5 해소 · 1 부분 · 2 신규 Known)* | **1** *(신규 Obs)* | **14** | 차단 **0** / 부분해소 **1** (`IMP-F049`) / 비차단 Known **2** (`IMP-F055`~`056`) / Obs **1** (`IMP-F057`) | `IMP-F044` ~ `IMP-F057` |
| Pass 2: Debug Review | 0 | **9** *(9/9 해소)* | **6** *(4 해소 · 2 신규 Known)* | **1** *(신규 Obs)* | **16** | 차단 **0** / 비차단 Known **2** (`DBG-F087`~`088`) / Obs **1** (`DBG-F089`) | `DBG-F074` ~ `DBG-F089` |
| Pass 3: Security & Packaging Review | 0 | **1** *(1/1 해소)* | **1** *(1/1 해소)* | 0 | **2** | 차단 **0** / 보안 잔존 **0** | `SEC-F013` ~ `SEC-F014` |
| **Phase 4 누적 Individual 합계** | **0** | **15** *(활성 **0**)* | **15** *(10 해소 · 1 부분 · 4 신규 Known)* | **2** *(신규 Obs)* | **32** | **차단 0 / 부분해소 1 / 비차단 Known 4 / 비차단 Obs 2** | **기존 26 + 신규 6 = 32 (`14 + 16 + 2 = 32`)** |
| Cross-Pass Conflicts *(별도 집계)* | — | **4** *(4/4 해소)* | — | — | **4** | **활성 충돌 0건** (`XPF-F013`~`XPF-F016` 전원 `Resolved`) | `XPF-F013` ~ `XPF-F016` |
| 연계 이월 Re-audit *(별도 집계)* | 0 | 0 | 0 | **3** *(3/3 해소)* | **3** | **잔여 0건** (`IMP-F032`·`IMP-F037`·`DBG-F073` 3/3 `Resolved`) | `IMP-F032`, `IMP-F037`, `DBG-F073` |

### Phase 4 Re-audit #1 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 / 16 기준, 누적 Individual 32건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Resolved` *(`Verified` 전환 종결)* | **25** | **Major 15**, **Minor 10** | **Major (15/15)**: `IMP-F044`, `IMP-F045`, `IMP-F046`, `IMP-F047`, `IMP-F048`, `DBG-F074`, `DBG-F075`, `DBG-F076`, `DBG-F077`, `DBG-F078`, `DBG-F079`, `DBG-F080`, `DBG-F081`, `DBG-F082`, `SEC-F013` / **Minor (10/11)**: `IMP-F050`, `IMP-F051`, `IMP-F052`, `IMP-F053`, `IMP-F054`, `DBG-F083`, `DBG-F084`, `DBG-F085`, `DBG-F086`, `SEC-F014` |
| `Partially Resolved` | **1** | **Minor 1** | **`IMP-F049`** *(6세트 2W/2M/2A 무페널티 및 12/12 `EFFECT_CAPS` 도달성 달성 완료; 시정 과정의 카탈로그 메타데이터 미동기화를 신규 `IMP-F055`·`IMP-F056`으로 분리 추적)* |
| `Needs Fix` *(비차단 Known Issues)* | **4** | **Minor 4** | **`IMP-F055`** (`106`↔`112` `artifact` 플래그), **`IMP-F056`** (`111`/`115`/`131` `effect_id` 구값), **`DBG-F087`** (`phase4_combat_test.gd` 픽스처/단언 오기 3개소), **`DBG-F088`** (`800×600` 보스전 `boss_rect` 회피 누락·`guardian_poi.gd:81` stale `box`) — Phase 5 착수 초입 선행 정리 권고 |
| `Verified` *(비차단 Observation)* | **2** | **Info 2** | **`IMP-F057`** (갑옷 `99`/`122` 명칭·방어 vs `armor_class` 및 적 보호막 전량 흡수 시 타격 피드백 생략), **`DBG-F089`** (중독 중 치유사 회복·`use_consumable` 인자 우선순위·`volume_up_060.md:355` 건수 표기 차) |
| `Needs Documentation Recovery` | **0** | — | 없음 |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(12차 신규)* | **0** | — | 신규 0건 *(Phase 4 이월 3건 `IMP-F032`·`IMP-F037`·`DBG-F073` 전원 `Resolved` 종결; 기존 Phase 6 장기 이월 4건 `DBG-F064`·`DBG-F054`·`DBG-F036`·`SEC-F007` 및 기존 Obs `IMP-F043`은 Section 8 유지)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `PASS`)* |
| **Phase 4 누적 Individual 합계** | **32** | **Critical 0 / Major 15 / Minor 15 / Info 2** | **전수 일치 (`25 + 1 + 4 + 2 = 32`)** |
| *(별도 집계)* Cross-Pass Conflicts `Resolved` | **4** | **Major 4** *(전원 해소)* | `XPF-F013`, `XPF-F014`, `XPF-F015`, `XPF-F016` (활성 충돌 0건) |
| *(별도 집계)* 연계 이월 `Resolved` | **3** | **Info 3** *(전원 해소)* | `IMP-F032` (12차 종결), `IMP-F037` (유지), `DBG-F073` (유지) |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 데이터 정의: JSON (`game/data/item_catalog.json`, 135도안), GDScript 데이터 모듈(`status_effects.gd`, `loot_rules.gd`, `potions.gd`, `progression.gd`, `combat_moves.gd`, `inn_rules.gd`, `region_contracts.gd`, `monsters.gd`), 한국어 번역 리소스(`*.tres`)
  - 셰이더: Godot Shader Language (`game/scripts/world/{contact,landscape,painted,village_prop,water}.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (재촬영 시각 캡처 4종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 4 Re-audit #1 실측)**:
  - 3D GLB 에셋: `game/assets/models/` 전체 **309종 GLB** (`items/` **135종** [신규 `item_090..134` 45/45 유효 glTF2·`.import` 완비], `field/` **55종**, `village/` **40종** 등), `game/` 내 `.blend*` 파일 **0건**.
  - 2D 아이템 아이콘: `game/assets/ui/items/item_000..134.png` **135종** (신규 45종 전원 `384×384` RGBA·테두리 절단 0·중복 0·`.import` 완비).
  - UI SVG 글리프: `game/assets/ui/glyphs/*.svg` 총 **79종 SVG** (`64×64` 62종 + 192px 황동 선명화 `192×192` 16종 + `20×20` 1종, XML 오류 0, `.import` 79/79 완비, Windows 패키지 동적 스모크 `79 loaded, 0 failures`).
- **재감사 범위 및 읽기 전용 무오염 준수**:
  - 본 **Phase 4 Re-audit #1**은 `docs/audit/audit_report_11.md`의 **26 Individual Findings**(`IMP-F044`~`054`, `DBG-F074`~`086`, `SEC-F013`~`014`), **4 Cross-Pass Conflicts**(`XPF-F013`~`016`), 연계 이월 **`IMP-F032`** 최종 종결 및 **`IMP-F037`/`DBG-F073`** 비회귀, 공식 44종 QA + Windows 79-SVG 패키지 스모크, 단독 `--benchmark`, 유휴 단독 `FOG_BENCH`, 4개 도메인 + 교차 검증 독립 프로브, Forward+ Vulkan 재촬영 시각 캡처 4종 육안 검수, 테스트 비약화 감사를 전수 수행했습니다.
  - `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`11.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제(`CLEANED_EXISTS=False`)했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 4 Re-audit #1 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md` | 11차 Phase 4 `HOLD` 26 Individual + 4 XPF + 연계 `IMP-F032` 원제·심각도·Section 10 정량 게이트 전수 대조, 마지막 ID(`IMP-F054`, `DBG-F086`, `SEC-F014`, `XPF-F016`) 및 Phase 6 장기 유보 4건·`IMP-F043` 연속성 확인 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 3(`80-93`행) `Save Schema v4 → v5 확정 계약`(`inn_buff: String`, `consumables`+`potions` 동기화) 및 Section 8.1(`335-358`행) 감사 #11 시정 기록 대조 — **`IMP-F052` 해소** 확인 *(단, `355`행 요약 테스트 건수 미세 드리프트는 비차단 `Info` Observation `DBG-F089`로 기록)* |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:13,179,185-196`의 `slot-v5-0/1.sav`·v5 전 필드·엄격 경계·`ELIXIR_TOWN`·`return_scroll` Fail-Closed·이동상인 품목 수·정예/보스 `3.0s` 기절 면역 및 `designs.md:11,15,114` UI 계약과 실제 구현 100% 정합 확인(**`IMP-F052` `Resolved`**) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `IMPLEMENTATION_SUMMARY.md:39,49`의 `"정예/중간보스/필드보스 3.0s 면역 잠금"`·Save v5·79 SVG 정적 핀(`packaged_glyphs.gd` 26/26) 동기화 및 `DESIGN_DECISIONS.md:46` 일치 확인 |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md` SVG 79종·공식 QA 44종 및 `--benchmark` 경로(`runtime_benchmark.gd:51` `== 135`, `DBG-F077` 해소) 실제 실행 일치 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`, `STRAY_KO_IN_UI=0`), 3-Pass 재감사 및 Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16, 17 규격 100% 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 연속성 확인(`DBG-F077` 해소로 실행 경로 복구 완료) |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~11.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 84개 · 미추적 638개 = 총 722건)

> 본 보고서(`docs/audit/audit_report_12.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 11차 감사(수정 78개 · 미추적 637개 = 715건) 대비 Phase 4 감사 #11 시정 및 11차 보고서 발행으로 **수정 `+6`개(`game/assets/ui/glyphs/bow.svg`, `game/assets/ui/glyphs/shield.svg`, `game/assets/ui/glyphs/skill_point.svg`, `game/assets/ui/glyphs/staff.svg`, `game/scripts/field_director.gd`, `game/scripts/runtime_benchmark.gd`) · 미추적 `+1`개(`docs/audit/audit_report_11.md`)**가 추가되어 총 **722건**입니다(본 보고서 작성 후 723건 예상).

- **수정 파일 (84개 — 11차 78개 + 시정 추가 수정 6개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py`
  - **데이터 · 번역 (12)**: `game/data/combat_moves.gd`, `game/data/hud_ko.tres`, `game/data/item_catalog.json`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/potion_ko.tres`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`, `game/data/session_ko.tres`
  - **게임 런타임 소스 (28 — 11차 대비 `+2`: `field_director.gd`, `runtime_benchmark.gd`)**:
    - `game/scripts/` (21): `area_map.gd`, `enemy.gd`, `equipment.gd`, **`field_director.gd`**, `guardian_poi.gd`, `hero_projectile.gd`, `hud.gd`, `hud_art.gd`, `hud_growth.gd`, `hud_potion.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, `main.gd`, `monster_attack.gd`, `player.gd`, **`runtime_benchmark.gd`**, `session.gd`, `slot_store.gd`, `world.gd`
    - `game/scripts/world/` (7): `collision_surface.gd`, `field_layout.gd`, `fields.gd`, `height.gd`, `scenery_mesh.gd`, `terrain.gd`, `village.gd`
  - **테스트 (27)**:
    - `game/tests/` (18): `appraisal_test.gd`, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `equipment_test.gd`, `expansion_030_test.gd`, `expansion_session_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `potions_test.gd`, `progression_test.gd`, `quest_book_test.gd`, `save_guard_test.gd`, `session_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (9): `area_map.gd`, `field_services_input.gd`, `jobs_combat.gd`, `packaged_glyphs.gd`, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (10 — 11차 대비 `+4`: `bow.svg`, `shield.svg`, `skill_point.svg`, `staff.svg`)**:
    - `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, **`game/assets/ui/glyphs/bow.svg`**, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`, **`game/assets/ui/glyphs/shield.svg`**, **`game/assets/ui/glyphs/skill_point.svg`**, **`game/assets/ui/glyphs/staff.svg`**
  - *(수정 합계 검산: `5 + 2 + 12 + 28 + 27 + 10 = 84`)*
- **신규 미추적 파일 (638개 — 11차 637개 + `audit_report_11.md` 1개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (7 — `+1`: `audit_report_11.md`)**: `docs/audit/audit_report_5.md` ~ `docs/audit/audit_report_11.md`
  - **Phase 2~4 신규 런타임 · 테스트 (19)**:
    - 데이터 (4): `game/data/inn_rules.gd(.uid)`, `game/data/status_effects.gd(.uid)`
    - 런타임 스크립트 (8): `game/scripts/minimap.gd(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/scripts/world/village_interior.gd(.uid)`, `game/scripts/world/village_layout.gd(.uid)`
    - 테스트 (7): `game/tests/fog_of_war_test.gd(.uid)`, `game/tests/phase4_combat_test.gd(.uid)`, `tests/minimap_fow.gd`, `tests/phase4_ui_input.gd`, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (13)**: Phase 1(3) + Phase 2(3) + Phase 3(3) + Phase 4 재촬영 4종(`art/review/v060_phase4_skills_ui.png`, `art/review/v060_phase4_items_sets.png`, `art/review/v060_phase4_consumables_ui.png`, `art/review/v060_phase4_hud_combat.png`)
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/*.blend` (31), `art/blender/village_assets_v060.py` + `art/blender/village/*.blend` (21)
  - **게임 3D/2D 에셋 (544)**: `game/assets/models/field/` (186), `game/assets/models/village/` (126), `game/assets/models/items/` (90: 신규 45 GLB + 45 `.import`), `game/assets/ui/items/` (90: 신규 45 PNG + 45 `.import`), `game/assets/ui/glyphs/` (52: 신규 26 SVG + 26 `.import`)
  - *(미추적 합계 검산: `1 + 7 + 19 + 13 + 54 + 544 = 638`; 총합 `84 + 638 = 722`)*
- **교차 점검한 무변경 핵심 파일 (CI/CD · 배포 경계)**:
  - `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Phase 4 Re-audit #1 전수 점검 케이스)

1. **Save Schema v5 · 보안 경계 · 키바인딩 · 벤치마크 · 기준 문서 · `IMP-F032`/`IMP-F037` (`p4-save-sec` `#133` + `p4-verifier`)**:
   - **`SEC-F013` (`XPF-F013`)**: 실 `main.tscn` 8조건(표석·치유사·필드상인 근접 전투 / `combat_lock=2.5` / `error_layer` / `transitioning` / 사망 / `in_combat` 키 누락·노선 불일치) 전수 거부, 가방 `UseItem_return_scroll.disabled=true` 확인.
   - **`DBG-F076` (`XPF-F013`)**: `return_scroll`의 `fog_bytes`/`rest_ticks`/`_prune_receipts` 단일 `_commit(next)`(`changed_emits=1`), `SAVE_FAILED` 원자적 롤백(`emits=0`), `director.halted`/`set_physics_process(false)`/`player.interrupt_action()`/`transitioning`/`hud.transitioning` 정렬 및 지연 `_enter(-1)` 완료 시 플래그 복원 확인.
   - **`DBG-F077` (`XPF-F014`)**: `runtime_benchmark.gd:51` `== 135` 갱신 및 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` 2자 독립 실행(`p4-verifier` `rc=0, assets_valid=true, frames=146, p95_ms=11.239` / `#133` `rc=0, assets_valid=true, frames=145`) 확인.
   - **`SEC-F014` + `IMP-F032` 최종 종결**: v5 6종 신뢰 경계(`schema is int`, v5 30노선+`difficulty_selected` 필수, `cons.size()==2`, `StringName` 키·직업 차단) + 레거시 액션 3종 `is String` 가드. `#133` 40/40 및 `p4-verifier` 21/21 변조 v5 뱅크 폴백, `NO_RESURRECT_V4`(`state=damaged`), `MIG_V4`(`sum=ready/intact=true`) 확인.
   - **`IMP-F052` / `DBG-F085` / `DBG-F086` / 비회귀**: `spec.md`·`tasks/volume_up_060.md`·`IMPLEMENTATION_SUMMARY.md`·`inn_rules.gd:2` 동기화, 마을 영약 거부(`ELIXIR_TOWN`)·중독 `hp_potion` 토스트 일치, 구 `interface.cfg` 2패스 마이그레이션 및 `physical_keycode`-전용 `KEY_SPACE` 차단, `IMP-F037`(`west_rev=true, north_rev=false`)·`SEC-F011`·`SEC-F006`·`DBG-F067` 비회귀 확인.
2. **공용 상태이상 6종 · 스킬 21종 · 실전투 통합 · `DBG-F073` (`p4-combat` `#134` + `p4-verifier`)**:
   - **`IMP-F046` (`XPF-F014`)**: 실 `Enemy` 프로브 14/14 PASS — 정예(`is_elite=true`) 기절 시전 취소(`marks 1→0`)·`1.200s` 상한·활성 재갱신 거부·만료 직후 `3.000s` 면역(`3.05s` 후 허용), 보스 `0.10s×15` 연타 총 `0.350s <= 0.35s`·`3.0s` 면역, 미니 `0.50s`+`3.0s` 면역 확인.
   - **`DBG-F078`/`DBG-F079`/`DBG-F080`/`IMP-F047` (`XPF-F016`)**: 빙결 보스 `roots`·`boar` `charge` `|Δ|=0.000s` 및 `toad` `poison` 장판 발사 후 `1.0×`(`2.550s`), 실 방어형 `scarab`(`setup(0,0,"normal",3)`, `behavior="shield" ∈ GUARDS`) 정면 일반 타격 감쇄 + `burn`/`thorns` 100% 관통(`cues=[]`, `hurt_pose=0.0`), 플레이어 보호막 전량 흡수/만료 `health_changed`·`dodge` 중 기절 `collision_mask=5` 복원·기절/DoT 사망 콤보 미발동, 실 `lamplighter` 중독 치유 `0.65×`(`+16` vs `+10`, 하한 `+1`) 확인.
   - **`DBG-F083`/`DBG-F084`/`IMP-F050`(스킬)/`IMP-F051`/`DBG-F073`**: `is_finite`/`shield(<=0)` 거부/`eff_dt` 틱 상한, 비행 중 투사체 `chill` 비누출, `piercing_arrow`/`glacial_lance` `pierce` `0→3/5, 3→4/5, 99→4/5`·`deepest` 일치·`ember` `area` `+35%` 캡, 적 `shield`/`berserk`(`12→15`)·21/21 스킬 SFX(`silent=[]`, `unmapped=[]`) 확인. 단, `phase4_combat_test.gd`의 `lizard` 픽스처 오기·`berserk` 단언 누락을 `DBG-F087`로, 적 보호막 전량 흡수 시 타격 피드백 생략을 `IMP-F057`로 기록.
3. **135도안 · 고유효과 12종 · 지역 세트 6종 · 소모품 6종 · 경제/밸런스 (`p4-items` `#135` + `p4-verifier`)**:
   - **`IMP-F044`/`IMP-F045` (`XPF-F014`)**: `set_swamp.pieces=[114,115,119,117]` 교체 후 6/6 세트 비중복·비충돌·24피스 `SETS`↔`item_catalog.json` 일치 및 실 `Session.act("equip")`+`valid_slots()`+`active_4` 6/6 확인; 신발 `113/123/134` `defense` `0.10/0.12/0.13` 조정 후 전 등급 G0~G6 비방패 방어 `<=` 동등급 방패 최대 위반 0건 확인.
   - **`IMP-F048`(CDR)/`IMP-F049`/`IMP-F050`(무기)/`DBG-F085`(소모품)**: `DELTA_CDR` 부호 반전(`재사용 -8%`/`+8%`), 6세트 2W/2M/2A 무페널티 + 12/12 `EFFECT_CAPS` 도달성, 신규 16무기 `GEAR_PROFILES` 16/16(총 39/39)·이중 승산 0건·배수 `1.02~1.29` 단조화, 경제/합성 차익거래 0건, 장비 교체 회복 불변식 유지 확인.
   - 단, `IMP-F049` 시정 중 누락된 `item_catalog.json` 메타데이터 회귀 2건(`106`↔`112` `artifact` 미교체 → **`IMP-F055`**, `111`/`115`/`131` `effect_id` 구값 잔존 → **`IMP-F056`**)을 발굴해 `IMP-F049`를 **`Partially Resolved`**로 판정하고, 갑옷 `99`/`122` 명칭·방어를 **`IMP-F057`**, `phase4_combat_test.gd:206-211` `atk_elixir` 롤백 조기 거부를 **`DBG-F087`**, `session.gd:992` 중독 치유사 엣지를 **`DBG-F089`**에 기록.
4. **3탭 성장 UI · 스킬 트리 · 가방/상점 · 9칸 전투바 · 배지/배너 · 79 SVG · 192px 비대화 · 시각 캡처 4종 (`p4-ui-assets` `#136` + `p4-verifier`)**:
   - **`DBG-F074`/`DBG-F075`/`IMP-F048`(UI)/`DBG-F081`/`DBG-F082` (`XPF-F015`)**: `atk_elixir` HUD 쿨다운 `35.0→29.9→0.0` 실시간 감소 및 `UseItem_*` 재활성, `_wallet_stamp()` 모달 DOM 즉시 갱신 및 `Esc` 닫기 후 `0px` 겹침, `hp_potion` 슬롯 1~3 배정·실제 슬롯 키 표기, 9조합×9슬롯 `cd∩keycap == false` (81/81)·29라벨 절단 0건(9/9), 9상태 2행+`+N` 칩 카드 내부 수납(9/9)·`open_panel()` 배너 숨김·비보스 9/9 및 `1280×720`/`1920×1080` 보스전 6/6 `0 px²` 확인. 단, `800×600` 활성 보스전 `boss_rect` 회피 누락 및 `guardian_poi.gd:81` stale `box` 버그를 신규 비차단 `Minor` **`DBG-F088`**로 기록.
   - **`IMP-F053`/`IMP-F054`/캡처 4종/i18n**: 12공용 평면 4×3 트리(관통/겹침/교차 0), 두루마리 `"개"`·상점 `BuyReason_*`·`UseItem_*` 개별 SVG·4세트 툴팁 `(2)+(4)` 병기, `checked_refs` 26/26(신규 23종 누락 0)·`control_glyph()` 깨진 SVG 0·`Assign0..3` 말줄임·192px 16종 SVG 선명화 및 14모달/탭 `ItemFilter` 비대화 회귀 0건, UI 17스크립트 `STRAY_KO_IN_UI=0`, 79 SVG XML 오류 0, Forward+ Vulkan 시각 캡처 4종 교차 육안 검수 4/4 PASS 확인.
5. **공식 빌드 · 44종 QA · Windows 79-SVG 스모크 · 유휴 `FOG_BENCH` · 76/76 종합 프로브 · 테스트 비약화 감사 (`p4-verifier`)**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` 전수 실행, 단독 `--benchmark`, 유휴 단독 `FOG_BENCH`, 76/76 종합 독립 프로브, 4명 감사원 발견사항 전수 교차 재현 및 테스트 단언 약화 감사 수행.

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 44종 · Windows 79-SVG 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `543.655s`(9분 3.7초), 로그 `4,201`줄, **`STRICT_HITS=0`**(`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` 0건), **44/44 QA PASS**, `GarbageHero-v0.5.0-windows-x86_64.zip` (`250,788,875` B), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `<TEMP>` 삭제(`CLEANED_EXISTS=False`) |
| 단독 `--benchmark` 완주 (`DBG-F077`) | `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` | **PASS (`rc=0`)** | `p4-verifier` 소요 `11.737s`, **`assets_valid: true`**, `min/max_actors: 41`, `frames: 146`, `median_ms: 6.968`, `p95_ms: 11.239`, `p99_ms: 12.54` (`#133` 독립 실행 `RC=0, assets_valid=true, frames=145` 일치) |
| 유휴 단독 `FOG_BENCH` 실측 | `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 `0.296s`, `FOG_OF_WAR checks=33 failures=0`, **`inc_median_ms=0.027`, `inc_p95_ms=0.042 (< 0.5ms)`, `full_median_ms=0.624`, `full_p95_ms=0.648 (< 2.0ms)`** |
| 종합 교차 독립 프로브 (`p4-verifier`) | Godot `4.7.2 --headless --fixed-fps 60` 종합 프로브 (`<TEMP>` 실행 후 삭제) | **PASS (`rc=0`)** | 소요 `7.984s`, **`76/76 PASS`**: 21종 변조 v5·`SEC-F013`·`DBG-F076`·`IMP-F044`~`048`·`DBG-F078`~`086`·`IMP-F051` + `IMP-F055`/`IMP-F056` 라이브 교차 재현 |
| 도메인별 독립 재감사 4조 (`#133`~`#136`) | Godot `4.7.2 --headless` 각 도메인 프로브 + 공식 스위트 단독 실행 + 정적 검증 + 캡처 4종 열람 | **PASS (`rc=0`)** | `#133`(40/40 변조 v5·8조건 `SEC-F013`·`DBG-F076`), `#134`(56 실전투 단언·21스킬 SFX), `#135`(135도안 G0~G6·12/12 캡·차익거래 0), `#136`(9조합×8방위·14모달 192px·`STRAY_KO_IN_UI=0`·79 SVG·캡처 4종); 실패 명령 **0건** |
| Git 작업본 인벤토리 · 경로 검증 | `git status --short`, `git rev-parse --short HEAD` | **PASS (`rc=0`)** | `HEAD=65052a4`, 수정 **84** · 미추적 **638** = 총 **722건** (`dist/`·기존 보고서 1~11차 무변경 확인) |

### 1.6 44종 공식 QA 스위트 및 Windows 79-SVG 패키지 스모크 전수 결과표 (11차 vs 12차 Re-audit #1 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`543.655s`** (9분 3.7초) · 총 로그 `4,201`줄 · **`rc=0`** · **`STRICT_HITS=0`** (`ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `FAIL: 0`).

| # | 테스트 / 검증 게이트 (`scripts/build.py` 실행 순) | 11차 결과 (`audit_report_11`) | 12차 Re-audit #1 결과 (`audit_report_12`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 / 0) | **PASS (1,536 / 0)** | Save Schema v5·세션 불변식 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (81 / 0) | **PASS (81 / 0)** | 21스킬·15랭크·4슬롯·평면 4×3 트리 무회귀 |
| 3 | `game/tests/potions_test.gd` | PASS (67 / 0) | **PASS (67 / 0)** | 소모품 6종·3단축슬롯·v5 엄격 검증 호환 |
| 4 | `game/tests/equipment_test.gd` | PASS (1,087 / 0) | **PASS (1,087 / 0)** | 고유효과 12종·세트·135도안·`DELTA_CDR` 정합 |
| 5 | `game/tests/quest_book_test.gd` | PASS (221 / 0) | **PASS (216 / 0)** | Phase 4 보상·의뢰 호환 유지 (`0 failures`; `tasks/volume_up_060.md:355` `227/0` 표기 차는 `DBG-F089` 참고) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 / 0) | **PASS (37 / 0)** | 감정·창고 격리(`SEC-F011`) 무회귀 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 5난이도·3프로필 타이틀 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 / 0) | **PASS (115 / 0)** | 구버전 v1→v5 (`seq 2329`) 이관 무회귀 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·장비 교체 회복 불변식 유지 |
| 10 | `game/tests/world_test.gd` | PASS (210,770 / 0) | **PASS (210,770 / 0)** | 수레마을·교량·필드 지형/충돌 무회귀 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 / 0) | **PASS (33 / 0)** | 빌드 중 `inc_med=0.020/p95=0.024, full_med=0.545/p95=0.687`; **유휴 단독(`0.296s`) `inc_med=0.027/p95=0.042 (<0.5ms), full_med=0.624/p95=0.648 (<2.0ms)`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (61 / 0) | **PASS (61 / 0)** | v2/v4→v5 보존 이관 무회귀 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (1,694 / 0) | **PASS (2,005 / 0)** | **`+311 checks`**: `IMP-F045`(신발/비방패 방어 상한)·`IMP-F048`(`DELTA_CDR` 부호)·`IMP-F050`(신규 16무기 `GEAR_PROFILES`/이중 승산) 회귀 강화 *(단, `artifact`·`effect_id` 정합 단언은 `IMP-F055`/`IMP-F056` 보강 권고)* |
| 14 | `game/tests/content_030_test.gd` | PASS (459 / 0) | **PASS (459 / 0)** | 135도안 GLB/PNG 전수 확인 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 / 0) | **PASS (2,124 / 0)** | 7소지역 스폰 밀도 무회귀 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 / 0) | **PASS (75 / 0)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 / 0) | **PASS (105 / 0)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 / 0) | **PASS (102 / 0)** | 6지역 WASD 횡단 무회귀 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 / 0) | **PASS (94,154 / 0)** | 지형 LUT 동치 무회귀 |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 / 0) | **PASS (28 / 0)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | 이동·전투·`interrupt_action()`·상태이상 무회귀 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail / 78종 100공격) | **PASS (0 fail / 78종 100공격)** | 적 수변·비관통·공격·`bypass_guard` 무회귀 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav` 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (103 / 0) | **PASS (134 / 0)** | **`+31 checks`**: `SEC-F014`(6종 v5 변조 경계 + 레거시 3액션 `StringName` 거부)·`DBG-F086`(구 `interface.cfg` 마이그레이션 + `physical_keycode` `KEY_SPACE` 차단) 회귀 강화 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav.tmp` 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 pairs / 0) | **PASS (12 pairs / 0)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (566 wp / 0) | **PASS (566 wp / 0)** | 숲 양방향 왕복 주행 무회귀 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0) | **PASS (67 clicks / 0)** | 4슬롯 성장 UI 실제 클릭 무회귀 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | 지도 필터·축척·실내 차트 유지 |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 (`0 errors`) |
| 31 | `tests/ui_030.gd` | PASS (25 / 0, 24 clicks) | **PASS (25 / 0, 24 clicks)** | 135도안 아이콘·상점·HUD 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 / 0) | **PASS (73 / 0)** | 공방 UI 기본 (`WORKSHOP_UI`) 무회귀 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 / 0) | **PASS (13 / 0)** | 공방 UI 와이드 (`WORKSHOP_UI`) 무회귀 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 / 0) | **PASS (5 / 0)** | HUD 힌트 안정성 (`WORKSHOP_UI`) 무회귀 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 / 0) | **PASS (43 / 0)** | 공방 UI 검수 (`WORKSHOP_UI`) 무회귀 |
| 36 | `tests/field_services_input.gd` | PASS (29 / 0, 10 clicks) | **PASS (29 / 0, 10 clicks)** | 현장 웨이포인트(`SEC-F006`) E2E 무회귀 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투·상태이상 무회귀 |
| 38 | `tests/potion_input.gd` | PASS (20 / 0, 15 clicks) | **PASS (20 / 0, 15 clicks)** | 물약 입력·소비·단축키 무회귀 |
| 39 | `tests/expedition_layout.gd` | PASS (1,574 / 0) | **PASS (1,574 / 0)** | 원정 HUD·9칸 전투바·192px `ItemFilter` 폭 제한 무회귀 |
| 40 | `tests/minimap_fow.gd` | PASS (63 / 0) | **PASS (63 / 0)** | 미니맵·FoW·`KEY_N` 토글 무회귀 |
| 41 | `tests/village_interiors.gd` | PASS (343 / 0) | **PASS (343 / 0)** | 실내 8곳·`0.12s` 페이드·여관·창고 격리·포커스 6/6 무회귀 |
| 42 | `game/tests/phase4_combat_test.gd` | PASS (110 / 0) | **PASS (196 / 0)** | **`+86 checks`**: 11차 False-Green 2개소 해소(`Session.act("equip")` 6/6 세트, 정예/보스 기절 면역, 실 `main.tscn` `SEC-F013`·`DBG-F076`·`DBG-F078`·`DBG-F080`·`IMP-F047`·`DBG-F083`~`085`·`IMP-F050` 추가) *(신규 픽스처/단언 오기 3개소는 `DBG-F087`로 분리)* |
| 43 | `tests/phase4_ui_input.gd` | PASS (47 / 0, 23 clicks) | **PASS (116 / 0, 27 clicks)** | **`+69 checks`** (Vulkan `--capture` `123/0`): 11차 False-Green 해소(`DBG-F074` 쿨다운 감소, `DBG-F075` 모달 DOM·닫기 0px, `IMP-F048`, `DBG-F081` 9조합 81/81, `DBG-F082` 배지/배너, `IMP-F053` 4×3 트리/단위/툴팁 추가) |
| 44 | `tests/benchmark_cancel.gd` | PASS (`rc=6`, 41액터 10샘플) | **PASS (`rc=6`, 41액터 10샘플)** | `paused=true actors=41 prior_samples=10` 취소 정상 + 별도 단독 `--benchmark` **`rc=0`**(`DBG-F077` 해소) |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 79 SVG) | **PASS (`rc=0`, 79 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,788,875` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`** (`checked_refs` 26/26 — 신규 23종 누락 0), `Packaged windows game started, created a mage via the title and continued it.` |

### 1.7 테스트 품질 · 비약화 감사

- **기존 테스트 단언 약화**: **0건** — `item_expansion_test.gd`(+311), `phase4_combat_test.gd`(+86), `tests/phase4_ui_input.gd`(+69), `audit_regression_test.gd`(+31)를 포함한 44종 전체 스위트에서 기존 단언 강도가 유지되거나 실질적으로 강화되었습니다.
- **11차 False-Green 3개소 + 벤치마크 1개소 해소 확인**:
  1. `game/tests/phase4_combat_test.gd:123-167`: 딕셔너리 직접 주입을 제거하고 실제 `Session.act("equip")` + `Equipment.valid_slots()` + 6/6 `active_4` 검증으로 교체 완료(`IMP-F044`).
  2. `game/tests/phase4_combat_test.gd:55-77, 455-476`: 정예 `3.0s` 기절 면역·보스 활성 기절 중 재갱신 거부(`IMP-F046`) 및 실 `main.tscn` 전투 중 표석/치유사/상인 근접 `return_scroll` 차단(`SEC-F013`)으로 교체 완료.
  3. `tests/phase4_ui_input.gd:103-176`: `game.snapshot` 대신 실제 모달 UI DOM 텍스트·`disabled`·닫기 후 `hero_bot` 대조(`DBG-F075`) 및 9조합 쿨다운·라벨·배지·배너 검증으로 교체 완료.
  4. `game/scripts/runtime_benchmark.gd:51`: `Loot.BLUEPRINTS.size() == 135` 갱신 및 단독 `--benchmark` **`exit 0`** 실측 확인(`DBG-F077`).
- **신규 테스트 보강 권고(비차단 Known Issues 분리)**:
  - `game/tests/phase4_combat_test.gd:268`(`lizard` 비방어형 픽스처 오기)·`:294-298`(`berserk` 단언 누락)·`:206-211`(`atk_elixir` 롤백 `depart` 이전 실행) → **`DBG-F087`** (프로덕션 코드는 4인 + `p4-verifier` 독립 실프로브 통과).
  - `game/tests/item_expansion_test.gd:62`(`effect_id` 키 일치 미검증 및 `REGIONAL_DESIGNS`/`ARTIFACT_DESIGNS` `artifact` 플래그 미검증) → **`IMP-F055`**, **`IMP-F056`**.

### 1.8 Forward+ Vulkan 시각 캡처 4종 교차 육안 검수 요약 (`#136` + `p4-verifier` 직접 열람, 4/4 PASS)

| 캡처 경로 | 검수 대상 | Phase 4 Re-audit #1 육안 검수 소견 (11차 지적 해소 여부) |
| --- | --- | --- |
| `art/review/v060_phase4_skills_ui.png` (`1280×720`) | 3탭 성장·직업 기술·`Q/E/R/T` | **통과** — 11차의 상단 모달 헤더 축하 배너 차폐 완전 제거(`DBG-F082`), 좌측 `SkillIllustration` 192px 황동 `shield.svg` 선명도 양호(`IMP-F054`), 3탭·직업 3노드·`Q/E/R/T` 슬롯·`T 칸 비우기`·3D 프리뷰 정상. |
| `art/review/v060_phase4_items_sets.png` (`1280×720`) | 4피스 `잿불 용광로 세트`·장비 상세 | **통과** — 11차의 `장착 장비 4/7` 탭 축하 배너 가림 완전 해소(`DBG-F082`), `잿불 용광로 세트 (4/4)` + `ItemSetInfo` `(2)`/`(4)` 민트 활성 강조 병기(`IMP-F053`), 192px 아이콘 비대화 없음(`IMP-F054`). |
| `art/review/v060_phase4_consumables_ui.png` (`1280×720`) | 상설 상인 소모품 6종 구매 | **통과** — `귀환 두루마리` 단위 `보유 1 / 20개` 정정 및 토스트 `'귀환 두루마리 1개를 구입했습니다.'` 조사 정정 확인(`IMP-F053`). |
| `art/review/v060_phase4_hud_combat.png` (`1280×720`) | 필드 전투 HUD·보호막·배지·9칸 전투바 | **통과** — `T`(`11.7`)·`2`(`33.7`) 쿨다운이 키캡 하단 반투명 스크림(`Color(S.INK, 0.72)`)으로 분리되어 하부 방패/영약 아이콘 투과 및 `cd∩keycap` 비중첩 확인(`DBG-F081`), 보호막 `129 (+23) / 129`, `[23]`/`[30s]` 배지 및 하단 `I K M Esc` 단축바 깔끔히 분리(`DBG-F075`/`DBG-F082`). |

### 1.9 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (신규 `.uid`·45 GLB/PNG·79 SVG 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 재감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제(`CLEANED_EXISTS=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 4 Re-audit #1 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 4 Re-audit #1 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 5~6 미구현 기능**: 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·콜드 베이크 사전 구움(`DBG-F064`)·MultiMesh/GLB 최적화(`DBG-F054`)·`export_presets.cfg` `*.blend` 필터(`SEC-F007`)·최종 문서 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F036`)와 연계 추적 *(단, 실행 자체를 막던 `DBG-F077`은 이번 회차에서 `rc=0, assets_valid=true`로 해소 완료)*.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 중 기존 프로젝트 소스·테스트·문서·설정·에셋을 일절 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** (`Repeated Failure Diagnosis`: **`Continue`**) — 직전 11차 감사(`docs/audit/audit_report_11.md`)에서 Phase 4 게이트 통과를 보류(`HOLD`)시켰던 **P0 차단 `Major` 15/15건 (Pass 1 `5` · Pass 2 `9` · Pass 3 `1` [`SEC-F013`])과 활성 Cross-Pass Conflicts 4/4건 (`XPF-F013`~`XPF-F016`)이 100% `Resolved`**로 교차 검증되었습니다. 아울러 P1 권장 `Minor` 11건 중 **10/11건이 `Resolved`**(`SEC-F014`·`IMP-F052` 해소로 연계 이월 **`IMP-F032`까지 3/3 완전 종결**)되었고, **`IMP-F049`**는 핵심 목표(6세트 2W/2M/2A 무페널티 + 12/12 `EFFECT_CAPS` 도달성)를 달성한 뒤 카탈로그 메타데이터 미동기화 2건을 비차단 `Minor` Known Issues(`IMP-F055`, `IMP-F056`)로 분리해 **`Partially Resolved`**로 판정했습니다.
- 공식 빌드·QA **44/44 PASS** (`543.655s`, 로그 `4,201`줄, `STRICT_HITS=0`), Windows 79-SVG 패키지 스모크(`250,788,875` B, `PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`), 단독 `--benchmark` **`rc=0`**(`assets_valid=true`, 41액터 `p95_ms=11.239`), 유휴 단독 `FOG_BENCH` (`inc_p95=0.042ms < 0.5ms`, `full_p95=0.648ms < 2.0ms`), `p4-verifier` 76/76 종합 독립 프로브 및 4명 도메인 감사원 독립 프로브, Forward+ Vulkan 재촬영 시각 캡처 4종 교차 육안 검수(4/4 PASS)가 모두 통과했습니다.
- 신규 발굴된 **비차단 `Minor` Known Issues 4건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`)**과 **비차단 `Info` Observations 2건(`IMP-F057`, `DBG-F089`)**은 모두 크래시·보안 경계·진행 불가·`Major` 게이트 위반에 해당하지 않으므로 `AI_AUDIT_DOC_STANDARD.md` §9에 따라 Section 8.2 `Known Issues`로 명시 이관하고 **Phase 5(다종 무리·웨이브·네임드 18종·보스 2페이즈) 진입을 승인**하되, 위 `Minor` 4건은 Phase 5 착수 초입에 선행 정리할 것을 권고합니다.

### 2.1 연계 이월 3건 + 기존 26건 + Cross-Pass Conflicts 4건 = 총 33건 Re-audit #1 총괄 추적표

| # | Original Finding ID | Pass | 심각도 | 11차 상태 | 12차 Re-audit #1 상태 | 핵심 검증 근거 요약 |
| ---: | --- | :---: | :---: | :---: | :---: | --- |
| L1 | **`IMP-F032`** *(Re-audit #2 — 종결)* | Pass 1 | `Info` | `Partially Resolved` | **`Resolved`** *(완전 종결)* | `SEC-F014`(40/40 & 21/21 변조 폴백) + `IMP-F052`(기준 문서 4종 동기화) 해소; v1~v4 무손실 이관·원본 보존·`NO_RESURRECT_V4` 확인 |
| L2 | **`IMP-F037`** *(비회귀 유지)* | Pass 1 | `Info` | `Resolved` | **`Resolved`** *(비회귀)* | `world.set_active_waypoints()` 24m FoW 개방 비회귀(`phase4_combat_test.gd:514-529`, `west_rev=true, north_rev=false`) |
| L3 | **`DBG-F073`** *(비회귀 유지)* | Pass 2 | `Info` | `Resolved` | **`Resolved`** *(비회귀)* | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수 비회귀(`phase4_combat_test.gd:509-513` PASS) |
| 1 | **`IMP-F044`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | `set_swamp=[114,115,119,117]`, 6/6 세트 비중복·비충돌·24피스 `set_id` 100% 일치·실 `Session.act("equip")`+`valid_slots()` 6/6 통과 |
| 2 | **`IMP-F045`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | 신발 `113/123/134` `defense` `0.10/0.12/0.13`, 전 등급 G0~G6 `113`(1..6)·`123`(1..8)·`134`(1..9), 동등급 방패 초과 0건 |
| 3 | **`IMP-F046`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | 실 정예 `1.20s`+`3.0s` 면역(`3.05s` 후 허용)·시전 취소, 보스 `0.10s×15` 총 `0.350s <= 0.35s`+`3.0s` 면역, 미니 `0.50s`+`3.0s` 면역 |
| 4 | **`IMP-F047`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | 실 `lamplighter` `support("heal")`: 비중독 `+16`, 중독 `+10`(`0.65×`), 저체력 중독 `+1`(`maxi(1,...)`) |
| 5 | **`IMP-F048`** *(Re-audit #1)* | Pass 1 | `Major` | `Needs Fix` | **`Resolved`** | `DELTA_CDR` `(-diff)` 반전(`'재사용 -8%'`/`'+8%'`), `hp_potion` 슬롯 1~3 배정(`AssignItem_hp_potion_0..2`)·실제 슬롯 키 표기 |
| 6 | **`IMP-F049`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Partially Resolved`** | 6세트 2W/2M/2A 무페널티 + 12/12 `EFFECT_CAPS` 도달성 달성; 잔여 메타데이터 회귀를 `IMP-F055`·`IMP-F056` 및 `IMP-F057`로 분리 |
| 7 | **`IMP-F050`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | 신규 16무기 `GEAR_PROFILES` 16/16(총 39/39)·이중 승산 0·`1.02~1.29` 단조화; `piercing_arrow`/`glacial_lance` `pierce`·`deepest`·`ember` `area` 연동 |
| 8 | **`IMP-F051`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | 적 `shield=12` 흡수(`10→0`, 후속 `10→8`)·적 `berserk` `Mark` `12→15`(`1.25×`)·21/21 스킬 SFX(`silent=[]`, `unmapped=[]`) *(테스트 단언 누락 `DBG-F087`, 피드백 관찰 `IMP-F057` 분리)* |
| 9 | **`IMP-F052`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `spec.md:13,190,192,196`·`tasks/volume_up_060.md:80-93`·`IMPLEMENTATION_SUMMARY.md:39,49`·`inn_rules.gd:2` 양방향 동기화 완료 |
| 10 | **`IMP-F053`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | 12공용 평면 4×3 트리(관통/겹침/교차 0), 두루마리 `'개'` 단위/조사, 상점 5종 `BuyReason_*`, `UseItem_*` 개별 SVG, 4세트 툴팁 `(2)+(4)` 병기 |
| 11 | **`IMP-F054`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` | **`Resolved`** | `checked_refs` 26/26(신규 23종 누락 0), `control_glyph()` 깨진 SVG 0, `Assign0..3` 말줄임, 192px SVG 16종 선명화 + 14모달 `ItemFilter` 비대화 0 |
| 12 | **`DBG-F074`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `main.gd:345` `_refresh()` `consumables` 실시간 병합; HUD 쿨다운 `35.0→29.9→0.0` 감소 및 가방 `UseItem_*` 즉시 재활성 |
| 13 | **`DBG-F075`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `_wallet_stamp()` 확장·`_section_change()` 갱신·`close_panel()` `_layout()`; `assign`/`use` DOM 즉시 갱신 및 `Esc` 닫기 `0px` 겹침 |
| 14 | **`DBG-F076`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `return_scroll` `fog_bytes`/`rest_ticks`/`_prune_receipts` 단일 `_commit(next)`(`emits=1`)·`SAVE_FAILED` 롤백(`emits=0`)·`director.halted`/`transitioning` 정렬·지연 복원 |
| 15 | **`DBG-F077`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | `runtime_benchmark.gd:51` `== 135`; 단독 `--benchmark` **`rc=0`**, **`assets_valid=true`**, 41액터 `p95_ms=11.239` |
| 16 | **`DBG-F078`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 빙결 보스 `roots`·`boar` `charge` `\|Δ\|=0.000s`, 빙결 `toad` `poison` 윈드업 동기화 + 발사 후 장판 `1.0×`(`2.550s`) |
| 17 | **`DBG-F079`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 실 방어형 `scarab` 정면 타격 `20→7`/`10→4` 감쇄 + `burn` DoT·`thorns` 반사 100% 관통(`cues=[]`, `hurt_pose=0.0`) *(테스트 `lizard` 오기는 `DBG-F087` 분리)* |
| 18 | **`DBG-F080`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 보호막 전량 흡수/만료 `health_changed`, `dodge` 중 기절 `collision_mask=5` 복원, 기절/DoT 사망 콤보 미발동, 적 DoT 처치 무회귀 |
| 19 | **`DBG-F081`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 9조합 × 9슬롯 `cd∩keycap == false` (81/81), 29전 라벨 절단 0건 (9/9), 반투명 스크림 `Color(S.INK, 0.72)` 캡처 확인 |
| 20 | **`DBG-F082`** *(Re-audit #1)* | Pass 2 | `Major` | `Needs Fix` | **`Resolved`** | 9상태 2행+`+N` 칩 카드 내부 수납(9/9), 모달 배너 숨김, 비보스 9/9 및 `1280×720`/`1920×1080` 보스전 6/6 `0 px²` *(`800×600` 보스전 엣지는 `DBG-F088` 분리)* |
| 21 | **`DBG-F083`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `is_finite()`, `shield(<=0)` 거부, `eff_dt=minf(dt, rem_before)` (`0.5s/dt=3.0→1틱`, `4s/dt=100→4틱`), 중복 분기 정리 |
| 22 | **`DBG-F084`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | `player.gd:1061` `not projectile` 가드로 비행 중 `ember`/`venom_dart` 착탄 시 `arcane_tempest` `chill` 누출 차단, 근접 파동 `chill` 유지 |
| 23 | **`DBG-F085`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | 영약 3종 마을 거부(`ELIXIR_TOWN`)+가방 비활성, 중독 `hp_potion` `heal_mult(0.65×)` 선반영·이중 감쇄 제거·토스트 일치(`80/100→+20`, `20/100→+23`) |
| 24 | **`DBG-F086`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` | **`Resolved`** | 2패스 마이그레이션으로 구 `interface.cfg`(`use_potion=2`, `skills=N`) 보존·중복 0, `physical_keycode`-전용 `KEY_SPACE` `key_reserved` 차단, `reset()` 18액션 원복 |
| 25 | **`SEC-F013`** *(Re-audit #1)* | Pass 3 | `Major` | `Needs Fix` | **`Resolved`** | 전투 중 표석/치유사/상인 근접 `id=""`+`route`+`in_combat`, `combat_lock > 0` 포함, `session.gd` Fail-Closed(`in_combat` 기본 `true`), 실 `main.tscn` 8조건 전원 거부 |
| 26 | **`SEC-F014`** *(Re-audit #1)* | Pass 3 | `Minor` | `Needs Fix` | **`Resolved`** | v5 6종 경계 + 레거시 3액션 `is String` 완료; 40/40(`#133`) 및 21/21(`p4-verifier`) 변조 v5 폴백 + `StringName` 7/7 거부 (`IMP-F032` 종결) |
| X1 | **`XPF-F013`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `SEC-F013` + `DBG-F076` 전원 해소(Fail-Closed 전투 경계·단일 원자적 귀환 커밋) |
| X2 | **`XPF-F014`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `IMP-F044` + `IMP-F045` + `IMP-F046` + `DBG-F077` 전원 해소(6/6 세트·신발 방어·정예/보스 기절 면역·`--benchmark` `exit 0`) |
| X3 | **`XPF-F015`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `DBG-F074` + `DBG-F075` + `IMP-F048` + `DBG-F081` + `DBG-F082` 전원 해소 *(잔여 `800×600` 보스전 엣지는 비차단 `DBG-F088` 분리)* |
| X4 | **`XPF-F016`** *(Re-audit #1)* | Cross-Pass | `Major` | `Hold` | **`Resolved`** | `IMP-F047` + `DBG-F078` + `DBG-F079` + `DBG-F080` 전원 해소(중독 적 치유·빙결 텔레그래프·방패형 DoT/반사·플레이어 DoT/기절 중단) |

### 2.2 12차 Re-audit #1 신규 발견 집계표 (6건 — 차단 결함 0건)

| 구분 | Critical | Major | Minor | Info | 합계 | 상세 Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 신규 (Implementation) | 0 | 0 | **2** | **1** | **3** | Known (`Minor`, `Needs Fix`): **`IMP-F055`**, **`IMP-F056`** / Obs (`Info`, `Verified`): **`IMP-F057`** |
| Pass 2 신규 (Debug) | 0 | 0 | **2** | **1** | **3** | Known (`Minor`, `Needs Fix`): **`DBG-F087`**, **`DBG-F088`** / Obs (`Info`, `Verified`): **`DBG-F089`** |
| Pass 3 신규 (Security & Packaging) | 0 | 0 | 0 | 0 | **0** | 없음 *(보안 차단 0, 보안 잔존 0)* |
| **신규 Individual 합계** | **0** | **0** | **4** | **2** | **6** | **비차단 Known Issues 4 (`Minor`) + 비차단 Obs 2 (`Info`)** |
| 활성 Cross-Pass Conflicts | — | **0** | — | — | **0** | `XPF-F013`~`XPF-F016` 4/4 `Resolved` |
| `Needs Spec Clarification` | — | — | — | — | **0** | 확정 계약과 구현·문서 100% 일치 |

### 2.3 Phase 4 Re-audit #1 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 빌드 · 44종 QA** | **44/44 PASS** (`543.655s`, `rc=0`, 로그 `4,201`줄, **`STRICT_HITS=0`**) | `PHASE4_COMBAT` **196/0**(`+86`), `PHASE4_UI_INPUT` **116/0**(`+69`, 27 clicks; Vulkan `--capture` `123/0`), `Item expansion` **2,005/0**(`+311`), `Audit regression` **134/0**(`+31`) |
| **Windows 79-SVG 스모크** | **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`** | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,788,875` B**), 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` (`DBG-F077`)** | **`rc=0`**, **`assets_valid: true`**, `min/max_actors: 41`, `frames: 146` | `median_ms=6.968`, `p95_ms=11.239`, `p99_ms=12.54` (`11.737s`, `#133` 독립 `rc=0, frames=145` 일치) |
| **유휴 단독 `FOG_BENCH`** | **`inc_p95_ms=0.042 (< 0.5ms)`**, **`full_p95_ms=0.648 (< 2.0ms)`** | 유휴 `0.296s`(`inc_med=0.027, full_med=0.624`, `33/0`); 빌드 중 `inc_med=0.020/p95=0.024, full_med=0.545/p95=0.687` |
| **독립 런타임 프로브** | `p4-verifier` **`76/76 PASS` (`7.984s`)** + 4명 도메인 감사원 전수 실측 | 40/40 변조 v5·8조건 `SEC-F013`·56 실전투·135도안 G0~G6·12/12 캡·차익거래 0·9조합×8방위·14모달 192px·`STRAY_KO_IN_UI=0` |
| **시각 캡처 4종 육안 검수** | `skills_ui`, `items_sets`, `consumables_ui`, `hud_combat` **4/4 PASS** | 배너 모달 가림 제거, 192px 방패 선명화, 두루마리 `'개'`/조사, 반투명 쿨다운 스크림 키캡 분리 육안 확인 |
| **테스트 비약화 감사** | 기존 테스트 약화 **0건**, 11차 False-Green 3개소 + 벤치마크 1개소 전원 해소 | 신규 시정 테스트 픽스처 오기/누락 3개소는 비차단 Known Issue **`DBG-F087`**로 분리 기록 |

---

## 3. Pass 1 — Implementation Review

연계 이월 Pass 1 항목 2건(`IMP-F032`, `IMP-F037`)은 **2/2 완전 `Resolved`**(특히 `IMP-F032` Save Schema v5는 잔여 `SEC-F014`·`IMP-F052` 해소로 최종 종결), 직전 11차 감사의 기존 Pass 1 Finding 11건(`IMP-F044`~`IMP-F054`)은 **Major 5/5 + Minor 5 = 10건 `Resolved`**, **`IMP-F049` 1건 `Partially Resolved`**로 재감사되었습니다. `IMP-F049` 시정 과정에서 누락된 카탈로그 메타데이터 회귀 2건은 신규 비차단 `Minor` Known Issues(**`IMP-F055`**, **`IMP-F056`**)로, Phase 5 참고 관찰은 `Info` Observation(**`IMP-F057`**)으로 Section 3.3에 14개 필수 필드와 함께 기록합니다.

### 3.1 연계 이월 Pass 1 Re-audit 추적표 (`IMP-F032`, `IMP-F037` — 2/2 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original Finding ID | 원제 · 심각도 | Re-audit 상태 | 변경 문서 / 파일 · 줄번호 | 재실행 테스트 / 명령어 | 통과 근거 | 잔여 리스크 | 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`IMP-F032`** *(Re-audit #2 — 완전 종결)* | Phase 1~3 이월 Save Schema v5 단일 승격 (`waypoints`·`fog_of_war`·`inn_buff`·소모품·4슬롯 영구 저장) · `Info` | **`Resolved`** *(완전 종결)* | `game/scripts/slot_store.gd:66,113-115,133-135,156`, `game/data/potions.gd:87-98`, `game/data/progression.gd:374-375,400-408`, `game/scripts/session.gd:714-718,747-752`, `spec.md:190,192,196`, `tasks/volume_up_060.md:80-93`, `IMPLEMENTATION_SUMMARY.md:39,49`, `game/data/inn_rules.gd:2` | `game/tests/audit_regression_test.gd` (**134/0**), `game/tests/expansion_030_test.gd` (**61/0**), `game/tests/expansion_session_test.gd` (**115/0**), `game/tests/session_test.gd` (**1,536/0**), `#133` 40종 및 `p4-verifier` 21종 변조 프로브 | 11차 잔여 게이트 2건(**`SEC-F014`** 6종 경계 + **`IMP-F052`** 기준 문서 동기화) 모두 해소. v1~v4→v5 무손실 이관(`MIG_V4 sum=ready/intact=true`), 구 파일 원본 보존, `"legacy"`=`schema < 4` 전용, 40/40 및 21/21 변조 v5 뱅크 정상 `seq=10` 폴백, 양 뱅크 손상 시 v4 부활 차단(`NO_RESURRECT_V4 state=damaged`), `VALID_MAX_V5`(`design=134`/`fog=448B`/`inn_buff=focus`/`3 wp`) 확인 | 없음 | 없음 |
| **`IMP-F037`** *(비회귀 유지)* | `world.gd:set_active_waypoints()` 활성 표석 24m FoW 개방 · `Info` | **`Resolved`** *(비회귀)* | *(11차 완료 유지 — `game/scripts/world.gd:516-536`, `game/scripts/main.gd:201-209`, `game/tests/phase4_combat_test.gd:514-529`)* | `game/tests/phase4_combat_test.gd` (**196/0**) + `#133` 비회귀 프로브 | `world.set_active_waypoints()` 24m FoW 개방 및 허용 필터 비회귀 확인(`keys=["0:wp_entry","0:wp_west"]`, `west_rev=true, north_rev=false`) | 없음 | 없음 |

### 3.2 기존 Pass 1 Findings Re-audit #1 추적표 (`IMP-F044` ~ `IMP-F054`, 11건: `Resolved` 10 · `Partially Resolved` 1, §16)

| Original Finding ID | 원제 (11차) · 심각도 | Re-audit #1 상태 | 변경 문서 / 파일 · 줄번호 | 재실행 테스트 / 명령어 | 통과 근거 | 잔여 리스크 | 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`IMP-F044`** *(Re-audit #1)* | `set_swamp`(물안개 포식 세트) 4세트 달성 불가 — 양손무기(`bow 114`) + 방패(`shield 116`) 상호 배타 충돌 및 `phase4_combat_test.gd` False-Green · `Major` (`XPF-F014`) | **`Resolved`** | `game/data/loot_rules.gd:66-95`, `game/data/item_catalog.json:2683-2835`, `game/tests/phase4_combat_test.gd:123-167` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#135`/`p4-verifier` 6세트 전수 프로브 | `set_swamp.pieces=[114,115,119,117]`(활·경갑·투구·목걸이)로 방패 충돌 제거. 6/6 세트 `dup_slot=false`, `2H+shield=false`, 24피스 `SETS`↔`item_catalog.json` `set_id` 100% 일치(`90`/`106`/`116` `set_id=""`), 실 `Session.act("equip")`+`Equipment.valid_slots()`+6/6 `active_4` 통과 | 없음 | 없음 |
| **`IMP-F045`** *(Re-audit #1)* | 신규 신발 3종(`113`/`123`/`134`) `modifiers.defense` 공식 오용으로 방어력 `63~73`(신화 방패 3배) 폭증 · `Major` (`XPF-F014`) | **`Resolved`** | `game/data/item_catalog.json:2670,2938,3231`, `game/tests/item_expansion_test.gd:216-228` | `game/tests/item_expansion_test.gd` (**2,005/0**, `+311`) + `#135`/`p4-verifier` 135도안 G0~G6 전수 계산 | `modifiers.defense`를 `113:0.10`, `123:0.12`, `134:0.13`으로 조정. 전 등급 G0~G6 실측 `113`(G0 `1..1`/G6 `4..6`), `123`(G0 `1..2`/G6 `5..8`), `134`(G0 `1..2`/G6 `6..9` ≤ `18`), 전 비방패 부위 방어 ≤ 동등급 방패 최대(`G0:7..G6:32`) 위반 **0건** | 없음 | 없음 |
| **`IMP-F046`** *(Re-audit #1)* | 기절(`stun`) 정예 `3.0s` 면역 누락 및 보스·중간보스 활성 기절 중 재갱신 무한 스턴락 우회 · `Major` (`XPF-F014`) | **`Resolved`** | `game/data/status_effects.gd:27,37-47,52-54,97-101`, `game/scripts/enemy.gd:71`, `game/tests/phase4_combat_test.gd:55-77` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#134` 실 `Enemy` 14/14 프로브 + `p4-verifier` 종합 프로브 | 정예(`is_elite=true`) 기절 시 시전 취소(`marks 1→0`)·`1.200s` 상한·활성 재갱신 거부(`rem=0.800`)·만료 직후 `imm=3.000s` 재기절 거부(`3.05s` 후 허용); 보스 `0.10s×15` 연타 총 `0.350s <= 0.35s`+`3.0s` 면역; 미니 `0.50s`+`3.0s` 면역; 일반 적 활성 재갱신 거부 확인 | 없음 | 없음 |
| **`IMP-F047`** *(Re-audit #1)* | 중독(`poison`) 치유 억제(`heal_mult=0.65`)가 적 치유사(`enemy.gd:741` `support("heal")`)에 미연동 · `Major` (`XPF-F016`) | **`Resolved`** | `game/scripts/enemy.gd:741`, `game/tests/phase4_combat_test.gd:278-293` | `game/tests/phase4_combat_test.gd` (**196/0**) + `game/tests/enemy_test.gd` (`0 fail`) + `#134` 실 `lamplighter` 프로브 | 실 `lamplighter` `support("heal")`: 비중독(`200 HP`) `+16`, 중독(`200 HP`) `+10`(`0.65×`), 저체력 중독(`10 HP`) `+1`(`maxi(1,...)` 하한) 실측 확인 | 없음 | 없음 |
| **`IMP-F048`** *(Re-audit #1)* | 장비 비교 `DELTA_CDR` 부호 역전(`재사용 +8%` vs `재사용 -8%`) 및 `hp_potion` 단축슬롯 2/3 미지원·오표시 · `Major` (`XPF-F015`) | **`Resolved`** | `game/scripts/equipment.gd:180-183`, `game/data/session_ko.tres:336-337`, `game/scripts/hud_potion.gd:46-63`, `game/tests/item_expansion_test.gd:229-234`, `tests/phase4_ui_input.gd:103-106` | `game/tests/item_expansion_test.gd` (**2,005/0**) + `tests/phase4_ui_input.gd` (**116/0**) + `#135`/`#136`/`p4-verifier` 프로브 | `DELTA_CDR` `(-diff)` 반전으로 `item_092` 장착 시 `'재사용 -8%'`, 해제 시 `'+8%'` 통일; `hp_potion` 슬롯 1~3 배정(`AssignItem_hp_potion_0..2`, 구 `AssignPotion` 호환) 및 슬롯 2 스왑 시 `PotionSlotLabel='단축 슬롯 · 2'` 정확 표기 확인 | 없음 | 없음 |
| **`IMP-F049`** *(Re-audit #1)* | 4/6 지역 세트 무기–갑옷 직업 적성 불일치 및 고유효과 3종(`burn`/`poison`/`stun_chance`) 캡 도달 불가 · `Minor` | **`Partially Resolved`** | `game/data/loot_rules.gd:49,54,66-95`, `game/data/item_catalog.json`, `game/data/session_ko.tres:386-511`, `game/tests/phase4_combat_test.gd:124-167` | `game/tests/phase4_combat_test.gd` (**196/0**) + `game/tests/item_expansion_test.gd` (**2,005/0**) + `#135`/`p4-verifier` 12효과·6세트 전수 탐색 | **달성**: ① 6세트 2W(`set_desert`/`set_volcano`)·2M(`set_grave`/`set_snow`)·2A(`set_forest`/`set_swamp`) 무페널티 달성; ② 12/12 `EFFECT_CAPS` 유효 7슬롯+세트 전수 도달성 달성(`burn 0.51/0.45`, `poison 0.49/0.45`, `stun 0.26/0.25` 등). **잔여**: 시정 중 `item_catalog.json`의 `106`↔`112` `artifact` 및 `111`/`115`/`131` `effect_id` 미동기화 | R2 드롭/가격/출처 역전 및 `effect_id` 메타 드리프트(비차단) | **`IMP-F055`** (`Minor`), **`IMP-F056`** (`Minor`), **`IMP-F057`** (`Info`) |
| **`IMP-F050`** *(Re-audit #1)* | 신규 무기 16종 `BLUEPRINTS×modifiers` 이중 승산 지역 DPS 역전·`GEAR_PROFILES` 0/16 누락 및 `piercing_arrow`/`glacial_lance` `pierce`·`ember` `area` 미연동 · `Minor` | **`Resolved`** | `game/data/combat_moves.gd:64-79`, `game/data/loot_rules.gd:35-40`, `game/data/item_catalog.json`, `game/scripts/player.gd:880,929,967-977`, `game/tests/item_expansion_test.gd:235-241`, `game/tests/phase4_combat_test.gd:369-417` | `game/tests/item_expansion_test.gd` (**2,005/0**) + `game/tests/phase4_combat_test.gd` (**196/0**) + `#134`/`#135` 독립 프로브 | 신규 16무기 `GEAR_PROFILES` 16/16(총 39/39, 누락·미사용 0), 전 56무기 `modifiers.atk` 이중 승산 0건, 신규 16무기 배수 `1.02~1.29` 단조화(역전 0); `piercing_arrow`/`glacial_lance` `pierce` `0→3/5, 2→3/5, 3→4/5, 99→4/5`(캡 3)·`deepest` 조준 일치·`ember` `area` `+35%` 캡 연동 확인 | 없음 | 없음 |
| **`IMP-F051`** *(Re-audit #1)* | 적(`enemy.gd`·`monster_attack.gd`) 공용 상태이상 `shield`/`berserk` 피해 공식 미연결 및 신규 스킬 7종 시전 효과음 누락 · `Minor` | **`Resolved`** | `game/scripts/enemy.gd:756-759`, `game/scripts/monster_attack.gd:333-334`, `game/scripts/player.gd:696`, `game/scripts/main.gd:842` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#134`/`p4-verifier` 적 `shield`/`berserk`·21스킬 SFX 프로브 | 적 `shield=12` 1차 `10→0`(잔여 2)·2차 `10→8` 흡수; 적 `berserk` 실 `Mark` 타격 `12→15`(`1.25×`); **21/21 스킬** 전수 실 시전 효과음 매핑(`silent=[]`, `unmapped=[]`) 확인 | 테스트 `berserk` 단언 누락 및 Phase 5 적 보호막 피드백 참고 | **`DBG-F087`** (`Minor`), **`IMP-F057`** (`Info`) |
| **`IMP-F052`** *(Re-audit #1)* | 기준 문서·코드 주석 양방향 드리프트 (`spec.md` §4·§5 `12종`/`slot-v4`, `volume_up_060.md` §3 `inn_buff {}`, `IMPLEMENTATION_SUMMARY.md` 정예 면역, `inn_rules.gd:2`) · `Minor` | **`Resolved`** | `spec.md:13,179,190,192,196`, `tasks/volume_up_060.md:80-93`, `IMPLEMENTATION_SUMMARY.md:39,49`, `game/data/inn_rules.gd:2` | `#133` 기준 문서 4종 1:1 대조 및 `slot_store.gd`/`session.gd` 교차 확인 | `spec.md` `slot-v5-0/1.sav`·v5 전 필드·엄격 경계·`ELIXIR_TOWN`·`return_scroll` Fail-Closed·이동상인 품목 수, `volume_up_060.md` §3 `inn_buff: String`·`consumables`, `IMPLEMENTATION_SUMMARY.md:39,49` 정예/보스 `3.0s` 면역, `inn_rules.gd:2` Schema v5 영속화 주석 모두 양방향 동기화 완료(`IMP-F032` 종결) | `volume_up_060.md:355` 요약 건수 미세 차 | **`DBG-F089`** (`Info`) |
| **`IMP-F053`** *(Re-audit #1)* | 12공용 스킬 트리 선행 연결선 `rush` 카드 관통·구간 중첩 및 소모품 5종 UI 세부 누락(두루마리 `20병`·상점 5종 사유·`UseItem_*` 아이콘·4세트 툴팁) · `Minor` | **`Resolved`** | `game/data/progression.gd:25-38`, `game/scripts/hud_skill_graph.gd:60-104`, `game/scripts/hud_potion.gd:16-18,100,152-154`, `game/data/hud_ko.tres:396`, `game/data/potion_ko.tres:33`, `game/scripts/hud_shell.gd:182-185` | `tests/phase4_ui_input.gd` (**116/0**) + `#136` 프로브 + 시각 캡처 2종(`items_sets`, `consumables_ui`) 육안 검수 | 공용 12스킬 평면 4×3 트리+밴드 레인 분리(관통/겹침/교차 **0건**), 귀환 두루마리 `'보유 1 / 20개'`·`'1개를 구입했습니다.'`, 상점 5종 `BuyReason_*`(코인 부족/보관 한도), `UseItem_*` 5종 개별 SVG 아이콘, 4세트 `StatSet_*` 툴팁 `(2)+(4)` 병기 확인 | 없음 | 없음 |
| **`IMP-F054`** *(Re-audit #1)* | 79종 SVG 참조 정합성 미비 — `checked_refs` 신규 스킬 12종 누락, `control_glyph()` 비존재 SVG 6건, `SkillIllustration` 64px 흐림, `Assign0..3` `clip_text` 누락 · `Minor` | **`Resolved`** | `tests/packaged_glyphs.gd:26-28`, `game/scripts/hud_style.gd:53-61`, `game/scripts/hud_growth.gd:145-146`, `art/ui_workshop/build_glyphs.py:92`, `game/scripts/hud.gd:832-855,963-964`, `game/assets/ui/glyphs/{bow,shield,skill_point,staff}.svg` | Windows 79-SVG 스모크 + `tests/expedition_layout.gd` (**1,574/0**) + `#136` 14모달 192px 비대화 전수 스캔 + `v060_phase4_skills_ui.png` 육안 검수 | `checked_refs` **26/26**(신규 23종 누락 0), `control_glyph()` 깨진 SVG 0건, `Assign0..3` `clip_text`+말줄임, 192px 황동 SVG 16종 선명화 + `ItemFilter` `fit_to_longest_item=false`/`icon_max_width=24`(4종 필터 동일 `236×44`/`236×49`) 및 14개 모달/탭 `800×600`·`1280×720`×`1.0/1.5` 비대화 회귀 **0건** 확인 | 없음 | 없음 |

### 3.3 Phase 4 Re-audit #1 신규 Pass 1 Findings (3건: 비차단 `Minor` Known Issues 2 · `Info` Observation 1)

#### [IMP-F055] `game/data/item_catalog.json:2474,2634` `106`↔`112` `artifact` 플래그 미교체로 R2 드롭 가중치·상점/행상 가격·도감 출처 표기 3중 역전 (`IMP-F049` 시정 회귀)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `IMP-004`
- **Area**: 아이템 카탈로그 메타데이터(`game/data/item_catalog.json:2474,2634`) ↔ R2 루팅·출처(`game/data/loot_rules.gd:49,54,141,334`) · 가격 계산(`game/scripts/equipment.gd:308`) · 도감 역할명(`game/data/session_ko.tres:435,453`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — Phase 5 착수 초입 선행 정리 권고)*
- **Summary**: `IMP-F049` 직업 세트 균형 시정 시 `loot_rules.gd:49,54`에서 `112`(`set_grave` 지팡이)를 `REGIONAL_DESIGNS[2]`로, `106`(철퇴)을 `ARTIFACT_DESIGNS[2]`로 교체했으나 `item_catalog.json`의 `"artifact"` 불리언을 맞교체하지 않아 R2 드롭 가중치·상점/행상 가격 위계·도감 출처 표기가 모두 반대로 동작한다.
- **Evidence**:
  - `game/data/loot_rules.gd:49,54`: `REGIONAL_DESIGNS[2]`에 `112` 편입, `ARTIFACT_DESIGNS[2]`에 `106` 편입 (`session_ko.tres:435` `ROLE_106="...묘지 유물 철퇴"`, `:453` `ROLE_112="...묘지 세트 지팡이"`).
  - `game/data/item_catalog.json:2474`: `id=106` `"artifact": false` 잔존; `game/data/item_catalog.json:2634`: `id=112` `"artifact": true` 잔존.
  - `p4-verifier` 종합 프로브(`re1_probe`) 및 `#135` 2자 독립 실측: `106_art=false 112_art=true`; `loot_rules.gd:141` 드롭 가중치 `112` `weight=1` vs `106` `weight=4`; `equipment.gd:308` 가격 `112` 상점 G0 `38`/행상 G1 `84`(정상 `26`/`57` 대비 `+46%`) vs `106` 상점 G0 `22`/행상 G1 `48`(정상 `34`/`75` 대비 `-35%`, R2 유물≤일반 가격 역전 14쌍; 단 차익거래는 0건); `loot_rules.gd:334` 출처 `112` `"유물 드롭"` vs `106` `"지역 드롭"`.
- **Expected**: `REGIONAL_DESIGNS` 소속 지역 세트 무기 `112`는 `"artifact": false`(`weight=4`, 일반 가격 `26`/`57`, `"지역 드롭"`), `ARTIFACT_DESIGNS` 소속 유물 `106`은 `"artifact": true`(`weight=1`, 유물 가격 `34`/`75`, `"유물 드롭"`)로 `loot_rules.gd`와 1:1 일치해야 한다.
- **Actual**: `item_catalog.json:2474,2634`에 교체 전 구값이 남아 드롭 가중치가 4배 역전되고 가격·도감 출처 문구가 서로 바뀌어 표시된다.
- **Impact**: 실행 오류·획득 불가·경제 차익거래는 없으나(게이트 비차단), 묘지(R2)에서 `set_grave` 세트 무기(`112`) 파밍 빈도가 의도의 1/4로 줄고 가격은 `+46%` 비싸지며 도감 출처가 역할명과 모순된다.
- **Suggested Fix**: `game/data/item_catalog.json:2474`(`id=106`)를 `"artifact": true`로, `game/data/item_catalog.json:2634`(`id=112`)를 `"artifact": false`로 수정하고, `game/tests/item_expansion_test.gd`에 `REGIONAL_DESIGNS` 전원 `artifact == false` 및 `ARTIFACT_DESIGNS` 전원 `artifact == true` 일치 회귀 단언을 추가한다.
- **Re-audit Method**: `106`/`112`의 `artifact` 플래그, R2 드롭 가중치(`106:1`, `112:4`), 상점/행상 가격(`106:34/75`, `112:26/57`), `source_text` 및 `game/tests/item_expansion_test.gd` 신규 단언 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#135` (`P4-ITEMS-R1-IMP-01`), `p4-verifier` 교차 라이브 재현 완료. `IMP-F049` `Partially Resolved` 분리 항목(Section 8.2 Known Issue 등재).

#### [IMP-F056] `game/data/item_catalog.json:2612,2717,3146` 3종 도안(`111`/`115`/`131`) `effect_id` 구값 잔존 및 `item_expansion_test.gd:62` 검증 공백 (`IMP-F049` 시정 회귀)

- **Pass**: Implementation
- **Pattern**: `IMP-004`, `TEST-001`
- **Area**: 아이템 카탈로그 고유효과 메타(`game/data/item_catalog.json:2612-2615,2717-2720,3146-3149`), 도안 뷰(`game/data/loot_rules.gd:347`), 아이템 확장 테스트(`game/tests/item_expansion_test.gd:62`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — Phase 5 착수 초입 선행 정리 권고)*
- **Summary**: `IMP-F049` 12종 고유효과 캡 도달성 재배치 시 `111`/`115`/`131` 3종 도안의 `effects` 딕셔너리와 `ROLE_*` 설명은 갱신했으나 보조 식별자 `effect_id`가 교체 전 구값으로 남았고, `item_expansion_test.gd:62`가 비어 있음 동치만 검사해 이를 탐지하지 못했다.
- **Evidence**:
  - `game/data/item_catalog.json:2612-2615`: `id=111`(성당 창살방패) `effect_id="thorns"` vs `effects={"stun_chance": 0.12}`.
  - `game/data/item_catalog.json:2717-2720`: `id=115`(수초 비늘갑옷) `effect_id="thorns"` vs `effects={"poison_chance": 0.15}`.
  - `game/data/item_catalog.json:3146-3149`: `id=131`(흑요석 불씨반지) `effect_id="crit_damage"` vs `effects={"burn_chance": 0.15}`.
  - `game/tests/item_expansion_test.gd:62`: `view.effect_id.is_empty() == view.effect_text.is_empty()`만 검사하고 `view.effects.has(view.effect_id)` 키 일치를 미검증.
  - `p4-verifier` 종합 프로브(`re1_probe`) 및 `#135` 2자 독립 실측: `111/115/131` 3종 `effect_id` 불일치 재현 확인(타 132종 정상).
- **Expected**: `item_catalog.json`의 `effect_id`가 해당 도안의 실제 `effects` 키와 1:1 일치해야 하며, `item_expansion_test.gd:62`가 불일치 시 즉시 실패해야 한다.
- **Actual**: `Loot.design_view()`(`loot_rules.gd:347`)가 실제 적용 효과(`effects`/`effect_text`)와 모순된 구 `effect_id`를 반환한다.
- **Impact**: 현재 전투 효과 계산과 `effect_text` 표시는 `effects` 딕셔너리를 직접 읽어 정상 작동하므로(게이트 비차단) 즉시 런타임 오류는 없으나, 향후 Phase 5~6에서 `effect_id` 기반 도감 필터·아이콘·배지 연동 시 오분류를 유발한다.
- **Suggested Fix**: `game/data/item_catalog.json:2612`→`"stun_chance"`, `:2717`→`"poison_chance"`, `:3146`→`"burn_chance"`로 수정하고, `game/tests/item_expansion_test.gd:62`에 `if not view.effect_id.is_empty(): check(view.effects.has(view.effect_id), ...)` 단언을 추가한다.
- **Re-audit Method**: 135도안 전수 `effect_id`↔`effects` 키 일치 단언이 포함된 `game/tests/item_expansion_test.gd` 실행 및 `0 failures` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#135` (`P4-ITEMS-R1-IMP-02`), `p4-verifier` 교차 라이브 재현 완료. `IMP-F049` `Partially Resolved` 분리 항목(Section 8.2 Known Issue 등재).

#### [IMP-F057] Phase 5 참고 관찰 — 갑옷 `99`·`122` 명칭/방어 계수 vs `armor_class` 불일치 및 적 보호막 전량 흡수 시 플레이어 타격 피드백 생략

- **Pass**: Implementation
- **Pattern**: `IMP-004`
- **Area**: 갑옷 카탈로그·번역(`game/data/item_catalog.json:2296-2308,2909-2921`, `game/data/session_ko.tres:413,482,484`) 및 적 보호막 피격 경로(`game/scripts/enemy.gd:756-759`, `game/scripts/player.gd:1053-1056`)
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 비차단 참고)*
- **Summary**: ① `IMP-F049` 직업 균형으로 갑옷 `99`(`set_desert`)와 `122`(`set_snow`)의 `armor_class`를 교체하면서 기존 명칭·설명·방어 계수(`0.88`/`1.04`)가 새 방어구 분류(`heavy`/`cloth`)와 엇갈린 상태로 남았다. ② 적이 `shield`로 플레이어 타격을 100% 흡수할 때 `enemy.take_hit()`가 `0`을 반환해 `player._deal_hit()`의 타격음·이펙트·전투 갱신·상태이상·`mana_on_hit`이 일괄 생략된다.
- **Evidence**:
  - ① `game/data/item_catalog.json:2296-2308` `99`(`armor_class="heavy"`, 방어 계수 `0.88`, 경갑 `91` `0.95`보다 낮음) ↔ `game/data/session_ko.tres:413` `"신기루 비단조끼"`; `game/data/item_catalog.json:2909-2921` `122`(`armor_class="cloth"`, 방어 계수 `1.04`, 중갑 `99` `0.88`보다 높음) ↔ `game/data/session_ko.tres:482,484` `"서리털 판금갑옷"` / `"푸른 강철판"` (`#135` `OBS-01`).
  - ② `game/scripts/enemy.gd:756-759` 보호막 전량 흡수 시 `return 0` → `game/scripts/player.gd:1053-1056` `if damage <= 0: return false` 조기 종료 (`#134` `OBS-01` 프로브: `INFO_SHIELD_ABSORB deal_ok=false esh_shield=40 esh_statuses=["shield"] hero_mp=10.0 cues=[]`).
- **Expected**: ① 중갑/천옷 분류와 이름·설명·방어 계수 위계가 일관되면 아이템 직관성이 높아진다. ② Phase 5 보호막 보유 네임드/보스 도입 시 보호막 타격에 대한 최소 청각/시각 피드백(`cue.emit("impact")`) 및 보호막 위 상태이상/마나 회복 정책이 확정되어야 한다.
- **Actual**: ① 직업 적성 수치는 정상이나 명칭·설명·방어 계수가 `armor_class`와 엇갈린다. ② Phase 4에는 보호막 자가 시전 적이 없어 실플레이 영향은 없으나, 향후 보호막 적 추가 시 전량 흡수 타격이 무음·무이펙트로 느껴질 수 있다.
- **Impact**: 현 Phase 4 실플레이 결함 없음(비차단 참고). Phase 5 네임드/보스 설계 및 텍스트 폴리시 시 정비 대상이다.
- **Suggested Fix**: ① `99`·`122`의 방어 계수(`1.04`↔`0.88`) 및 명칭/설명(`session_ko.tres:413,482,484`)을 `heavy`/`cloth` 분류에 맞춰 정리한다. ② Phase 5 보호막 적 도입 시 `enemy.gd:758` 전량 흡수 분기에 `cue.emit("impact")`를 추가하고 보호막 위 상태이상·`mana_on_hit` 적용 규칙을 `spec.md`에 명시한다.
- **Re-audit Method**: Phase 5 감사 시 보호막 보유 적 대상 타격 큐(`impact`) 발화 및 갑옷 `99`/`122` 텍스트·방어 위계를 확인한다.
- **Owner**: Coder
- **Notes**: `#134` (`P4-COMBAT-R1-OBS-01`) 및 `#135` (`P4-ITEMS-R1-OBS-01`) 통합 기록(Section 8.2 Observation 등재).

---

## 4. Pass 2 — Debug Review

연계 이월 Pass 2 항목 1건(`DBG-F073`)은 **`Resolved` 비회귀 유지**, 직전 11차 감사의 기존 Pass 2 Finding **13건(`DBG-F074` ~ `DBG-F086`, Major 9 + Minor 4)은 13/13 (100%) 전원 `Resolved`**로 교차 검증되었습니다. 다만 재감사 심화 검증에서 발견된 테스트 픽스처 오기/단언 누락 3개소(**`DBG-F087`**)와 `800×600` 활성 보스전 `boss_rect` 회피 누락·`guardian_poi.gd:81` stale `box` 버그(**`DBG-F088`**)를 신규 비차단 `Minor` Known Issues로, 소소한 런타임/문서 관찰 3건을 `Info` Observation(**`DBG-F089`**)으로 Section 4.3에 기록합니다.

### 4.1 연계 이월 Pass 2 Re-audit 추적표 (`DBG-F073` — 비회귀 유지, §16)

| Original Finding ID | 원제 · 심각도 | Re-audit 상태 | 변경 문서 / 파일 · 줄번호 | 재실행 테스트 / 명령어 | 통과 근거 | 잔여 리스크 | 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`DBG-F073`** *(비회귀 유지)* | 아치 교량 난간 외곽 램프 모서리 `bridge_height_at()` vs 물리 상판 `half_z` 폭 차 · `Info` | **`Resolved`** *(비회귀)* | *(11차 완료 유지 — `game/scripts/world/village_layout.gd:143,152`, `game/scripts/world/village.gd:87`, `game/tests/phase4_combat_test.gd:509-513`)* | `game/tests/phase4_combat_test.gd` (**196/0**) + `game/tests/world_test.gd` (**210,770/0**) | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수 유지 및 `phase4_combat_test.gd:509-513` 회귀 단언 PASS 확인 | 없음 | 없음 |

### 4.2 기존 Pass 2 Findings Re-audit #1 추적표 (`DBG-F074` ~ `DBG-F086`, 13/13 `Resolved`, §16)

| Original Finding ID | 원제 (11차) · 심각도 | Re-audit #1 상태 | 변경 문서 / 파일 · 줄번호 | 재실행 테스트 / 명령어 | 통과 근거 | 잔여 리스크 | 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`DBG-F074`** *(Re-audit #1)* | 소모품 6종 쿨다운 HUD·가방 UI 영구 동결 (`main.gd:_refresh()` `consumables` 미갱신) · `Major` (`XPF-F015`) | **`Resolved`** | `game/scripts/main.gd:345` | `tests/phase4_ui_input.gd` (**116/0**) + `#136` 실시간 쿨다운 프로브 | `_refresh()` 매 틱 `"consumables": session.consumables_view()` 병합. `atk_elixir` HUD 쿨다운 `35.0→29.9→0.0` 실시간 감소 및 0초 도달 시 가방 `UseItem_atk_elixir` 즉시 재활성(`reenabled=true`) 확인 | 없음 | 없음 |
| **`DBG-F075`** *(Re-audit #1)* | `hud.gd:_wallet_stamp()` `consumables`/`mp` 누락 및 `close_panel()` `_layout()` 미호출로 가방 UI 동결·닫기 후 27px 겹침 · `Major` (`XPF-F015`) | **`Resolved`** | `game/scripts/hud.gd:121-129,206,221-222,327,993`, `tests/phase4_ui_input.gd:107-109,139-148` | `tests/phase4_ui_input.gd` (**116/0**) + `#136` DOM/닫기 프로브 | `_wallet_stamp()` 확장(`consumables`/`mp`/`max_mp`/`active_statuses`/`in_combat`), `_section_change()` 갱신, `refresh()` 영웅 높이 변화 시·`close_panel()` `_layout()` 호출. `assign`/`use` DOM 즉시 갱신(`'슬롯 2 해제'`, `'보유 2 / 20병'`·`disabled=true`) 및 `Esc` 닫기 후 `hero_end_y=261.6 < quick_y=272.4` (`0px` 겹침) 확인 | 없음 | 없음 |
| **`DBG-F076`** *(Re-audit #1)* | `return_scroll` 귀환 경로의 상태 정리 누락 및 `save_fog` 분리 2중 커밋·실패 무음 소실 · `Major` (`XPF-F013`) | **`Resolved`** | `game/scripts/main.gd:535-564`, `game/scripts/field_director.gd:155-170`, `game/scripts/session.gd:902-942`, `game/tests/phase4_combat_test.gd:477-500` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#133`/`p4-verifier` 원자성·지연 복원 프로브 | `fog_bytes`/`rest_ticks`/`_prune_receipts(next)` 단일 `_commit(next)`(`ok_emits=1`), `SAVE_FAILED` 완전 롤백(`rb_ok=true`, `emits=0`), `director.halted=true`·`set_physics_process(false)`·`player.interrupt_action()`·`transitioning`/`hud.transitioning` 정렬 및 지연 `_enter(-1)` 완료 시 플래그 복원 확인 | 없음 | 없음 |
| **`DBG-F077`** *(Re-audit #1)* | `runtime_benchmark.gd:51` 구형 `Loot.BLUEPRINTS.size() == 90` 하드코딩으로 `--benchmark` 무조건 `exit 3` 실패 · `Major` (`XPF-F014`) | **`Resolved`** | `game/scripts/runtime_benchmark.gd:51` | 단독 `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` (`p4-verifier` + `#133` 2자 실행) + `tests/benchmark_cancel.gd` (`rc=6`) | `Loot.BLUEPRINTS.size() == 135` 갱신. `p4-verifier` **`rc=0`**, **`assets_valid: true`**, `min/max_actors: 41`, `frames: 146`, `median_ms=6.968`, `p95_ms=11.239`, `p99_ms=12.54` (`#133` `rc=0, assets_valid=true, frames=145` 일치) | 없음 | 없음 |
| **`DBG-F078`** *(Re-audit #1)* | 빙결 둔화(`chill`) 중 `enemy.update_cast(delta*0.75)` vs `monster_attack.gd:299` `age += delta` 시계 탈동기화 · `Major` (`XPF-F016`) | **`Resolved`** | `game/scripts/monster_attack.gd:3,301-302`, `game/tests/phase4_combat_test.gd:298-326` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#134`/`p4-verifier` 빙결 보스/돌진/독장판 프로브 | 빙결 보스 `roots` `fired=1.617s/active=1.617s`(`\|Δ\|=0.000s`), 빙결 `boar` `charge` `fired=0.867s/active=0.867s`(`\|Δ\|=0.000s`), 빙결 `toad` `poison`(`effect=="pool"`) 윈드업 동기화(`0.717s`) + 발사 후 장판 정상 `1.0×`(`2.550s`), 비빙결 보스 무회귀 확인 | 없음 | 없음 |
| **`DBG-F079`** *(Re-audit #1)* | 전방 방어형 몬스터(`GUARDS` 9종)가 내부 DoT 및 반사(`thorns`) 피해를 정면 방패로 64% 감쇄 · `Major` (`XPF-F016`) | **`Resolved`** *(프로덕션 완료)* | `game/scripts/enemy.gd:161,745,749,802`, `game/scripts/player.gd:1093` | `#134` 및 `p4-verifier` 실 방어형 `scarab`(`setup(0,0,"normal",3)`, `behavior="shield" ∈ GUARDS`) 프로브 + `enemy_test.gd` (`0 fail`) | 실 `scarab` 정면 일반 타격(`bypass_guard=false`) `20→7`/`10→4`·`cues=["impact"]`·`hurt_pose=0.18` 유지, 실 `burn` DoT `5/5`·`thorns` 반사 `7/7` 100% 관통(`bypass_guard=true`, `cues=[]`, `hurt_pose=0.0`) 확인 | 회귀 테스트 픽스처 오기(`lizard`) | **`DBG-F087`** (`Minor`) |
| **`DBG-F080`** *(Re-audit #1)* | `player.gd` 도트 사망 및 기절 시 진행 중 행동·콤보 예약 미중단으로 사망/기절 중 후속 공격 발동 · `Major` (`XPF-F016`) | **`Resolved`** | `game/scripts/player.gd:257-261,454-461,516-517`, `game/tests/phase4_combat_test.gd:327-357` | `game/tests/phase4_combat_test.gd` (**196/0**) + `game/tests/player_test.gd` (`0 fail`) + `#134` 프로브 6/6 | 보호막 전량 흡수/만료 `health_changed` 발행, `dodge` 중 기절 `collision_mask=5(1\|4)`·`_dodge_safe=false` 복원, 기절 15프레임·도트 사망 50프레임 `_chain` 콤보 `attack2` 발동 **0건**, 적 도트 처치 `defeated=1` 무회귀 확인 | 없음 | 없음 |
| **`DBG-F081`** *(Re-audit #1)* | 9칸 전투바 불투명 쿨다운 박스의 `Space` 키캡·`T`/`2` 아이콘 차폐(`cd∩Space=true` 9/9) 및 `800×600·150%` 라벨 절단 · `Major` (`XPF-F015`) | **`Resolved`** | `game/scripts/hud_art.gd:317-461`, `tests/phase4_ui_input.gd:167-176` | `tests/phase4_ui_input.gd` (**116/0**) + `#136` 9조합×9슬롯×29라벨 프로브 + `v060_phase4_hud_combat.png` 육안 검수 | `skill_slot_metrics()`(`cd_y = y+4+cap_h+2`)·반투명 스크림 `Color(S.INK, 0.72)`·`_fit_font_px()` 적용. 9조합×9슬롯 **`cd∩keycap == false` (81/81)**, **29개 전 라벨 절단 `0건` (9/9)** 및 캡처 아이콘 투과 육안 확인 | 없음 | 없음 |
| **`DBG-F082`** *(Re-audit #1)* | 상태/영약 배지 단일 행 `break` 절단(`4~5/9`) 및 축하 배너·`GuardianPoi` 모달/상단 HUD 겹침 · `Major` (`XPF-F015`) | **`Resolved`** *(주 해상도/비보스 완료)* | `game/scripts/hud_art.gd:81-148`, `game/scripts/hud.gd:283,328-330,749-817`, `game/scripts/main.gd:70`, `game/scripts/guardian_poi.gd:58-92` | `tests/phase4_ui_input.gd` (**116/0**) + `#136`/`p4-verifier` 9조합×8방위 프로브 + 캡처 3종 육안 검수 | 9상태 2행+`+N` 칩 카드 내부 수납(`9+0`/`8+1`, `out=false`, `ovl=false`, 9/9), `open_panel()` 배너 숨김(캡처 2종 확인), 비보스 9/9(`72/72` POI) 및 `1280×720`/`1920×1080` 보스전 6/6 **`0 px²`** 확인 | `800×600` 활성 보스전 엣지 중첩 | **`DBG-F088`** (`Minor`) |
| **`DBG-F083`** *(Re-audit #1)* | `StatusEffects.tick()` 큰 `delta` 도트 다중 초과 발화 및 `NaN`/`INF`/`0`-보호막 가드 부재 · `Minor` | **`Resolved`** | `game/data/status_effects.gd:28-36,48-55,68-70,85-96`, `game/tests/phase4_combat_test.gd:78-89` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#134` 경계 프로브 | `is_finite()` 가드(`NAN`/`±INF` 거부), `shield(0.0)` 거부, `eff_dt=minf(dt, rem_before)`(`rem=0.5, dt=3.0` → 1틱/5피해; `burn 4s, dt=100` → 4틱/20피해), 중복 분기 정리 확인 | 없음 | 없음 |
| **`DBG-F084`** *(Re-audit #1)* | `player.gd:1050` `_deal_hit()` 실시간 `self._move == "arcane_tempest"` 참조로 비행 중 투사체에 `chill` 누출 · `Minor` | **`Resolved`** | `game/scripts/player.gd:1061`, `game/tests/phase4_combat_test.gd:358-368` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#134` 실 비행 투사체 3/3 프로브 | `not projectile` 가드로 비행 중 `ember`/`venom_dart` 착탄 시 `9.2m` 원거리 적 `["burn"]`/`["poison"]`만 획득(`chill` 비누출), `2.5m` 근접 파동 `["burn","chill"]` 정상 부여 확인 | 없음 | 없음 |
| **`DBG-F085`** *(Re-audit #1)* | 마을 영약 사용 후 마차 출발 증발 및 중독 상태 `hp_potion` 이중 감쇄·토스트 불일치 · `Minor` | **`Resolved`** | `game/scripts/session.gd:880-884,957-972`, `game/scripts/player.gd:233-242`, `game/scripts/hud_potion.gd:30-31`, `game/data/potion_ko.tres:29`, `game/tests/phase4_combat_test.gd:214-229` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#133`/`#135`/`p4-verifier` 3자 프로브 | 영약 3종 마을 거부(`ELIXIR_TOWN`)+가방 UI 비활성 동기화; 중독 `hp_potion` `heal_mult(0.65×)` 선반영·`hero.heal(recovery, false)` 이중 감쇄 제거 및 토스트 1:1 일치(`80/100→+20`, `20/100→+23`, `50/100→+23`) 확인 | 테스트 롤백 조기 거부 및 치유사 엣지 | **`DBG-F087`** (`Minor`), **`DBG-F089`** (`Info`) |
| **`DBG-F086`** *(Re-audit #1)* | `hud_settings.gd` 구 `interface.cfg` 마이그레이션 우선순위 역전 및 `physical_keycode`-전용 합성 `KEY_SPACE` 가드 우회 · `Minor` | **`Resolved`** | `game/scripts/hud_settings.gd:58-72,103-108`, `game/tests/audit_regression_test.gd:655-678` | `game/tests/audit_regression_test.gd` (**134/0**, `+31`) + `#133`/`p4-verifier` 마이그레이션·합성키 프로브 | 2패스 마이그레이션으로 구 `interface.cfg` 명시 키(`use_potion=KEY_2`, `skills=KEY_N`, `dodge=KEY_T`) 보존·신규 기본 액션 이동(`dups=0`), `keycode=0, physical_keycode=KEY_SPACE`/`KEY_ESCAPE` `key_reserved` 차단, `reset()` 18액션 원복 확인 | 없음 | 없음 |

### 4.3 Phase 4 Re-audit #1 신규 Pass 2 Findings (3건: 비차단 `Minor` Known Issues 2 · `Info` Observation 1)

#### [DBG-F087] `game/tests/phase4_combat_test.gd:268,294-298,206-211` 회귀 테스트 픽스처 오기(`lizard`)·적 `berserk` 단언 누락·`atk_elixir` 롤백 조기 거부

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: Phase 4 전투 회귀 테스트(`game/tests/phase4_combat_test.gd:206-211,266-277,294-298`) ↔ 몬스터 정의(`game/data/monsters.gd:8,13`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — 프로덕션 코드는 독립 실프로브 통과, Phase 5 착수 초입 선행 정리 권고)*
- **Summary**: 감사 #11 시정 과정에서 `phase4_combat_test.gd`에 추가된 3개 회귀 블록에 픽스처 오기와 단언 누락이 존재한다: ① `DBG-F079` 테스트가 방어형 `scarab` 대신 비방어형 `lizard`를 생성하고 `bypass_guard=false` 대조군이 없어 False-Green이며, ② `IMP-F051` 블록은 주석에 `berserk`를 표기했으나 실제 단언이 빠졌고, ③ `atk_elixir` `SAVE_FAILED` 롤백 테스트가 `depart` 전 마을에서 실행되어 커밋 전 `ELIXIR_TOWN`으로 조기 거부된다.
- **Evidence**:
  - ① `game/tests/phase4_combat_test.gd:268`: `scarab.setup(1, 0, "normal", 2, "p4-guard")` → `game/data/monsters.gd:8,13` 기준 실제 생성 종은 `species="lizard"`, `behavior="sand" ∉ Enemy.GUARDS` (`#134` 프로브: `INFO_FIXTURE setup(1,0,normal,2): species=lizard behavior=sand in_GUARDS=false`; 실제 방어형 `scarab`은 `setup(0, 0, "normal", 3)`). 또한 `bypass_guard=false` 감쇄 대조 단언 누락.
  - ② `game/tests/phase4_combat_test.gd:294-298`: 주석 `+ berserk boosts attack` 대비 실제 코드는 `shield` 흡수만 단언하고 `monster_attack.gd:333` `berserk` `1.25×` 단언이 부재(`#134`).
  - ③ `game/tests/phase4_combat_test.gd:206-211`: `depart`(`220`행) 이전 마을 상태에서 `atk_elixir` `SAVE_FAILED` 롤백을 실행해 `session.gd:881`(`ELIXIR_TOWN`)에서 커밋 경로 진입 전에 거부됨(`#135` `OBS-02`).
  - 프로덕션 코드 검증: `#134`, `#135`, `p4-verifier` 3자 독립 실프로브에서 실 `scarab` 방패 감쇄+DoT/반사 관통, 적 `berserk` `Mark` `12→15`(`1.25×`), 필드 `atk_elixir` `SAVE_FAILED` 롤백 모두 정상 동작 확인.
- **Expected**: 회귀 테스트가 실제 `Enemy.GUARDS` 방어형(`scarab`, `setup(0,0,"normal",3)`)과 감쇄 대조군, 적 `berserk` `1.25×` 피해, 필드 상태 `atk_elixir` `SAVE_FAILED` 커밋 롤백을 각각 실질적으로 잠가야 한다.
- **Actual**: 프로덕션 코드는 정상이나 위 3개소 회귀가 향후 재발하더라도 `phase4_combat_test.gd`가 이를 자동 탐지하지 못하는 사각지대가 존재한다.
- **Impact**: 현재 런타임 결함은 없으나(게이트 비차단) Phase 5 전투/보스 리팩토링 시 `DBG-F079`·`IMP-F051`·`atk_elixir` 롤백 회귀를 자동 차단하는 안전망이 약하다.
- **Suggested Fix**: ① `phase4_combat_test.gd:268`을 `scarab.setup(0, 0, "normal", 3, "p4-guard")`로 수정하고 `check(scarab.behavior in Enemy.GUARDS)` 및 `take_hit(10, Vector3.ZERO, Vector3.ZERO, false) == 4` 대조군을 추가한다. ② `:298` 뒤에 적 `berserk` `Mark` 피해 `1.25×` 단언을 추가한다. ③ `:206-211` `atk_elixir` `SAVE_FAILED` 롤백 테스트를 `depart`(`:220`) 이후 필드 문맥으로 이동한다.
- **Re-audit Method**: `game/tests/phase4_combat_test.gd`에서 `scarab.behavior in Enemy.GUARDS`·정면 감쇄 대조·적 `berserk` `1.25×`·필드 `atk_elixir` `SAVE_FAILED` 롤백 단언 통과 및 `0 failures`를 확인한다.
- **Owner**: Coder
- **Notes**: `#134` (`P4-COMBAT-R1-DBG-01`) + `#135` (`P4-ITEMS-R1-OBS-02` ①) 통합 기록(Section 8.2 Known Issue 등재).

#### [DBG-F088] `800×600` 활성 보스전 시 `boss_rect` 회피 누락 및 `guardian_poi.gd:81` stale `box` 버그로 인한 `cel∩boss`·`poi∩boss` 중첩

- **Pass**: Debug
- **Pattern**: `DBG-001`, `IMP-001`
- **Area**: HUD 보스 바/축하 배너/POI 회피 배치(`game/scripts/hud.gd:749-763,786,802-817`, `game/scripts/guardian_poi.gd:73-90`, `game/scripts/hud_art.gd:281-293`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — `1280×720`/`1920×1080` 전 배율 및 `800×600` 비보스 `0 px²`, Phase 5 착수 초입 선행 정리 권고)*
- **Summary**: `DBG-F082` 시정으로 비보스 9/9 조합과 `1280×720`/`1920×1080` 보스전 6/6 조합의 겹침은 모두 `0 px²`로 해소되었으나, ① `hud_art.gd:287`이 `800×600`에서 보스 바를 영웅 카드 아래(`y = margin + hero_height() + 8`)로 내리는 반면 `hud.gd:poi_avoid_rects()`와 `_position_celebration()`이 `boss_rect`를 참조하지 않고, ② `guardian_poi.gd:81`이 수평 회피(74/78행) 후 `box`를 재계산(85-90행)하기 전에 구 `box`로 `box.intersects(ar)`를 재검사해 무조건 수직 하향 점프를 유발함으로써 `800×600` 활성 보스전에서 `cel∩boss`·`poi∩boss` 중첩이 발생한다.
- **Evidence**:
  - `game/scripts/hud_art.gd:281-293`: 상단 카드 사이가 좁을 때(`800×600`) 보스 바를 `y = margin + hero_height() + 8`로 하강 배치.
  - `game/scripts/hud.gd:749-763,786,802-817`: `poi_avoid_rects()` 및 `_position_celebration()`에 `boss_rect` 회피 누락.
  - `game/scripts/guardian_poi.gd:73-90`: 74·78행에서 `center.x`를 수평 이동한 뒤 `85-90`행 `box` 재계산 이전인 `81`행에서 구 `box`로 `if box.intersects(ar):`를 검사해 수평 회피로 이미 해소된 경우에도 `center.y = ar.end.y + radius + 4.0`로 강제 하향 점프.
  - `#136` 독립 `800×600` 보스전 프로브 실측 (`st=0` 일반 보스전 포함): `ts=1.00 (st=0)` `boss=(284,149,232×40)` vs `cel=(287,80,224×136)` **`ov=9,067 px²`** / `poi(-1,-1)=(285,152,95×47)` **`ov=3,544 px²`**; `ts=1.25 (st=0/9)` `poi(-1,-1)` **`ov=5,499 px²`**; `ts=1.50 (st=0/9)` `cel` **`ov=842 px²`** / `poi(-1,-1)` **`ov=8,166 px²`**. (`1280×720`·`1920×1080` 6/6 및 비보스 9/9 `0 px²` 확인.)
- **Expected**: `800×600` 활성 보스전에서도 `celebration` 배너와 `GuardianPoi`가 하강한 보스 체력 바를 가리지 않아야 하며, `guardian_poi.gd`는 수평 회피 후 갱신된 `box` 기준으로만 수직 폴백을 수행해야 한다.
- **Actual**: 최소 해상도(`800×600`) 보스전 중 레벨업 축하 배너 및 북향 `GuardianPoi`가 보스 바 위에 `842~9,067 px²` 중첩되고, 전 해상도에서 수평 회피 성공 시에도 불필요한 대각선 하향 점프가 발생한다.
- **Impact**: 표준/고해상도(`1280×720`/`1920×1080`) 및 비보스 플레이 영향은 없으나(게이트 비차단), `800×600` 보스전 중 보스 HP 바 가독성이 일시 저하된다. Phase 5 보스 2페이즈 착수 초입에 선행 정리하는 것이 바람직하다.
- **Suggested Fix**: ① `game/scripts/hud_art.gd`에 `boss_rect(frame: Vector2) -> Rect2`(비보스 시 `Rect2()`)를 추가하고 `game/scripts/hud.gd:poi_avoid_rects()`에 포함한다. ② `hud.gd:_position_celebration()`에서 `boss_r := art.boss_rect(frame)`를 반영해 상단 간격 분기 충돌 시 하단 분기로 전환하고 `lower_y = maxf(lower_y, boss_r.end.y + 8.0)`를 적용한다. ③ `game/scripts/guardian_poi.gd:80-81` 사이에 `box` 재계산 헬퍼 호출을 삽입한다.
- **Re-audit Method**: `800×600` (`1.00`/`1.25`/`1.50`) 활성 보스 + 0/9상태 + 축하배너 + 8방위 POI 프로브에서 `cel∩boss == 0 px²` 및 `poi∩boss == 0 px²`와 `tests/phase4_ui_input.gd` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#136` (`P4-UI-R1-DBG-01`) 발굴(Section 8.2 Known Issue 등재). `DBG-F082` `Resolved`에서 `800×600` 보스전 엣지만 분리.

#### [DBG-F089] 비차단 관찰 — 중독 중 유료 치유사 회복 엣지(`session.gd:992`), `use_consumable` 인자 우선순위 비대칭, `tasks/volume_up_060.md:355` 테스트 건수 표기 미세 차

- **Pass**: Debug
- **Pattern**: `DBG-001`, `IMP-004`
- **Area**: 캠프 치유사 회복(`game/scripts/session.gd:992`), 소모품 호출 인자 해석(`game/scripts/main.gd:537` vs `game/scripts/session.gd:827`), 작업 기록 요약(`tasks/volume_up_060.md:355`)
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 비차단 참고)*
- **Summary**: 재감사 교차 점검에서 기능·게이트를 차단하지 않는 소소한 설계/문서 관찰 3건을 확인했다: ① 전투 직후 잔여 중독 중 유료 치유사 이용 시 65%만 회복되는 엣지, ② `main.gd:537`과 `session.gd:827` 간 `item`/`slot` 인자 평가 순서 비대칭, ③ `tasks/volume_up_060.md:355`의 요약 테스트 건수 표기와 공식 헤드리스 실측 간 미세 차이.
- **Evidence**:
  - ① `game/scripts/session.gd:992`: `_treat_at_camp`가 `hero.heal(hero.max_hp)` 기본 `apply_status_mult=true`를 호출해 잔여 `poison` 중 유료 치유사 사용 시 완전 회복 대신 `65%`만 회복(`#135` `OBS-02` ②).
  - ② `game/scripts/main.gd:537`(`item` 우선) vs `game/scripts/session.gd:827`(`slot` 우선): 현 호출부(`main.gd:361-365`, `hud_potion.gd:99`)는 `slot`과 `item`을 배타 전달하므로 실무 영향 없음(`#133`).
  - ③ `tasks/volume_up_060.md:355`: `PHASE4_UI_INPUT` 헤드리스/Vulkan 모두 `123/0` 표기(실측 헤드리스 **`116/0`**, Vulkan `--capture` **`123/0`**) 및 `Quest book 227/0` 표기(실측 **`216/0`**).
- **Expected**: ① 유료 치유사가 잔여 중독과 무관하게 완전 회복을 보장할지 여부가 명확하면 플레이어 기대와 일치한다. ② `main.gd`·`session.gd` 인자 우선순위가 일치하면 향후 호출부 확장 시 혼선이 없다. ③ 작업 기록의 헤드리스/Vulkan 수치와 실제 빌드 로그 수치가 일치해야 한다.
- **Actual**: 현 플레이·공식 44/44 QA에는 영향이 없으나(비차단), 치유사 엣지·우선순위 비대칭·보조 요약 수치 미세 차가 존재한다.
- **Impact**: 게임플레이·빌드·보안 영향 없음(비차단 참고).
- **Suggested Fix**: ① 필요 시 `session.gd:992`를 `hero.heal(hero.max_hp, false)`(또는 치유사 이용 시 디버프 해제)로 검토한다. ② `main.gd:537`과 `session.gd:827`의 `slot`/`item` 우선순위를 하나로 통일한다. ③ Phase 5 작업 시 `tasks/volume_up_060.md:355`의 헤드리스 `PHASE4_UI_INPUT 116/0` (Vulkan `--capture 123/0`) 및 `Quest book 216/0` 표기를 정렬한다.
- **Re-audit Method**: Phase 5 착수/감사 시 관련 수정 여부 및 `tasks/volume_up_060.md` 요약 수치 정합을 참고 확인한다.
- **Owner**: Coder
- **Notes**: `#133`, `#135` (`P4-ITEMS-R1-OBS-02` ②), `p4-verifier` 통합 기록(Section 8.2 Observation 등재).

---

## 5. Pass 3 — Security & Packaging Review

직전 11차 감사의 Pass 3 Finding **2건(`SEC-F013` `Major`, `SEC-F014` `Minor`) 모두 `Resolved`**로 교차 검증되었으며, 연계 이월 **`IMP-F032` Save Schema v5**의 40/40·21/21 변조 신뢰 경계와 Phase 3 보안 경계(`SEC-F011`·`SEC-F006`·`DBG-F067`), Windows 79-SVG 패키지 스모크, 테스트 신뢰도까지 **신규 Pass 3 결함 0건(보안 차단 0건, 보안 잔존 0건)**으로 완전 통과했습니다.

### 5.1 기존 Pass 3 Findings Re-audit #1 추적표 (`SEC-F013` ~ `SEC-F014`, 2/2 `Resolved`, §16)

| Original Finding ID | 원제 (11차) · 심각도 | Re-audit #1 상태 | 변경 문서 / 파일 · 줄번호 | 재실행 테스트 / 명령어 | 통과 근거 | 잔여 리스크 | 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`SEC-F013`** *(Re-audit #1)* | `return_scroll` 전투 중·`error_layer`/전환 중 Fail-Open 보안 경계 우회 — 표석·치유사·필드상인 근접 전투 중 즉시 귀환 가능 및 `combat_lock` 미반영 · `Major` (`XPF-F013`) | **`Resolved`** | `game/scripts/main.gd:311-324,346`, `game/scripts/session.gd:895-901`, `game/scripts/hud_potion.gd:32-36`, `game/scripts/hud.gd:129`, `game/tests/phase4_combat_test.gd:455-476` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#133` 실 `main.tscn` 8조건 프로브 + `p4-verifier` 종합 프로브 | 전투 중 표석/치유사/필드상인 근접 시 `{}` 대신 `id=""`+`route`+`in_combat: has_field_threat() or combat_lock > 0.0` 반환; `session.gd`는 `service_query` 무효·`context.is_empty()`·`route` 불일치 시 `UNAVAILABLE`, `in_combat` 기본값 `true`로 Fail-Closed 전환; 가방 `UseItem_return_scroll.disabled=true` 동기화. 실 `main.tscn` 8조건(표석·치유사·상인 근접 전투 / `combat_lock=2.5` / `error_layer` / `transitioning` / 사망 / `in_combat` 키 누락·노선 불일치) 전원 거부(수량 `5`·`active_route=0` 불변, `service_at("waypoint")=false`) 확인 | 없음 | 없음 |
| **`SEC-F014`** *(Re-audit #1)* | Save Schema v5 `_read()` 검증 경계 틈 6종 및 구 세션 액션(`learn_skill`/`allocate_stat`/`buy_potion`) 비엄격 `str()` 캐스팅 · `Minor` (`IMP-F032` 종결 게이트) | **`Resolved`** | `game/scripts/slot_store.gd:66,113-115,133-135,156`, `game/data/potions.gd:87-98`, `game/data/progression.gd:374-375,400-408`, `game/scripts/session.gd:714-718,747-752`, `game/tests/audit_regression_test.gd:607-654` | `game/tests/audit_regression_test.gd` (**134/0**, `+31`) + `#133` 40종 및 `p4-verifier` 21종 변조 v5 프로브 | v5 6종 틈(`schema is int`, v5 30노선+`difficulty_selected` 필수, `cons.size()==2`, `waypoints`/`fog_of_war`/`cons`/`counts`/`ranks` `String` 키·`job is String`) + 레거시 액션 3종 `is String` 가드 완료. **`TRUST_REAUDIT total=40 rejected=40 accepted=[]`**(`#133`) 및 **21/21 폴백**(`p4-verifier`), `STRICT_TYPES sn=(false×7) ok=(true×3)`, `NO_RESURRECT_V4`(`state=damaged`), `MIG_V4`(`sum=ready/intact=true`) 확인 → **`IMP-F032` 완전 종결** | 없음 | 없음 |

### 5.2 Pass 3 비회귀 · 보안 경계 · 패키징 · 테스트 신뢰도 요약

1. **Save Schema v5 신뢰 경계 완전성 (`#133`, `p4-verifier`)**: 40/40(`#133`) 및 21/21(`p4-verifier`) 변조 v5 뱅크가 예외 없이 거절되어 정상 `seq=10` 뱅크로 폴백했고, v5 양 뱅크 손상 시 구 v4 파일로 부활하지 않음(`NO_RESURRECT_V4 state=damaged/unreadable=true`), 구 v1~v4 원본 바이트 100% 보존 및 무손실 이관(`expansion_030_test` `61/0`, `expansion_session_test` `115/0`)을 확인했습니다.
2. **Phase 3~4 보안 경계 비회귀**: `SEC-F013`(전투 중 귀환 두루마리 8조건 Fail-Closed), `SEC-F011`(`store`/`withdraw` `service_at("chest")`, `inn_rest`/`inn_buff` `service_at("inn")`), `SEC-F006`(전투 중 현장 표석 차단, `field_services_input.gd` `29/0`), `DBG-F067`(실내 전환 상태머신, `village_interiors.gd` `343/0`), `DBG-F086`(`physical_keycode`-전용 `KEY_SPACE`/`KEY_ESCAPE` `key_reserved` 차단) 모두 비회귀 통과했습니다.
3. **Windows 배포 패키지 스모크 및 자산 위생**: `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,788,875` B**) 격리 스모크에서 **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `checked_refs` 26/26(신규 23종 누락 0), `.mcp/` 미혼입, `game/` 내 `.blend*` **0건**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`) 및 `dist/` 무변경을 확인했습니다 *(기존 `export_presets.cfg` `*.blend` 필터는 Phase 6 `SEC-F007` 유지)*.
4. **테스트 신뢰도**: 기존 테스트 약화 **0건**, 11차 False-Green 3개소 + 벤치마크 1개소 전원 해소(신규 테스트 픽스처 오기/누락 3개소는 프로덕션 정상 검증 후 비차단 `DBG-F087`로 분리).
- **Pass 3 Re-audit #1 신규 발견**: **0건** (보안 차단 0건, 보안 잔존 0건).

---

## 6. Cross-Pass Conflicts

직전 11차 감사의 활성 Cross-Pass Conflicts **4건(`XPF-F013` ~ `XPF-F016`)이 4/4 (100%) 전원 `Resolved`**로 해소되었으며, **12차 Re-audit #1 활성 Cross-Pass Conflicts는 0건**입니다.

### 6.1 기존 Cross-Pass Conflicts Re-audit #1 해소 추적표 (`XPF-F013` ~ `XPF-F016`, 4/4 `Resolved`, §16)

| Original XPF ID | 원제 (11차) · 연계 Findings | 11차 → 12차 상태 | 변경 문서 / 파일 | 재실행 테스트 / 명령어 | 해소 근거 (`#133`~`#136`, `p4-verifier`) | 잔여 리스크 · 신규 연계 |
| --- | --- | :---: | --- | --- | --- | --- |
| **`XPF-F013`** *(Re-audit #1)* | `return_scroll` 전투 차단·귀환 완료 주장 vs `_service_context()` Fail-Open 우회(`SEC-F013`) 및 귀환 정리·단일 커밋 누락(`DBG-F076`) · 연계: `SEC-F013`, `DBG-F076` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/main.gd:311-324,346,535-564`, `game/scripts/field_director.gd:155-170`, `game/scripts/session.gd:895-942`, `game/scripts/hud_potion.gd:32-36`, `game/scripts/hud.gd:129`, `game/tests/phase4_combat_test.gd:455-500` | `game/tests/phase4_combat_test.gd` (**196/0**) + `#133`/`p4-verifier` 실 `main.tscn` 8조건·단일 커밋 프로브 | `SEC-F013`(전투 중 표석/치유사/상인 근접·`combat_lock`·`error_layer`·누락 컨텍스트 8조건 Fail-Closed 거부) 및 `DBG-F076`(`fog_bytes`/`rest_ticks`/`_prune_receipts` 단일 `_commit(next)` `emits=1`·`SAVE_FAILED` 롤백·`director.halted`/`transitioning` 정렬·지연 복원) 2/2 `Resolved`로 Pass 1/Pass 2/Pass 3 충돌 완전 해소 | 없음 / 신규 없음 |
| **`XPF-F014`** *(Re-audit #1)* | 135도안·6세트·기절 면역 완료 주장 vs `set_swamp` 4세트 불가(`IMP-F044`)·신발 방어 폭증(`IMP-F045`)·보스 무한 스턴락(`IMP-F046`)·`--benchmark` `exit 3`(`DBG-F077`) · 연계: `IMP-F044`, `IMP-F045`, `IMP-F046`, `DBG-F077` | `Hold` (`Major`) → **`Resolved`** | `game/data/loot_rules.gd:66-95`, `game/data/item_catalog.json`, `game/data/status_effects.gd:27,37-47,52-54,97-101`, `game/scripts/enemy.gd:71`, `game/scripts/runtime_benchmark.gd:51`, `game/tests/phase4_combat_test.gd:55-77,123-167`, `game/tests/item_expansion_test.gd:216-228` | `phase4_combat_test.gd` (**196/0**), `item_expansion_test.gd` (**2,005/0**), 단독 `--benchmark` (**`rc=0`**), `#133`·`#134`·`#135`·`p4-verifier` 프로브 | `IMP-F044`(실 `Session.act("equip")` 6/6 세트 `valid_slots`+`active_4`), `IMP-F045`(신발 `113/123/134` G6 방어 `4..9 <= 18`), `IMP-F046`(실 정예 `1.20s`+`3.0s` 면역, 보스 `0.35s` 상한+`3.0s` 면역), `DBG-F077`(`runtime_benchmark.gd:51` `== 135`, `--benchmark` **`rc=0, assets_valid=true`**) 4/4 `Resolved`로 Pass 1/Pass 2 충돌 완전 해소 | 없음 / 신규 없음 |
| **`XPF-F015`** *(Re-audit #1)* | 소모품 6종·가방·9칸 전투바 UX 완료 주장 vs 쿨다운 영구 동결(`DBG-F074`)·모달 DOM 동결(`DBG-F075`)·`DELTA_CDR`/슬롯(`IMP-F048`)·전투바/배지/배너 시각 충돌(`DBG-F081`, `DBG-F082`) · 연계: `DBG-F074`, `DBG-F075`, `IMP-F048`, `DBG-F081`, `DBG-F082` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/main.gd:70,345`, `game/scripts/hud.gd:121-129,206,221-222,283,327-330,749-817,993`, `game/scripts/hud_art.gd:81-148,317-461`, `game/scripts/hud_potion.gd:46-63`, `game/scripts/equipment.gd:180-183`, `game/data/session_ko.tres:336-337`, `game/scripts/guardian_poi.gd:58-92`, `tests/phase4_ui_input.gd:103-176` | `tests/phase4_ui_input.gd` (**116/0**, Vulkan `123/0`), `item_expansion_test.gd` (**2,005/0**), `#136`/`p4-verifier` 9조합 프로브 + 시각 캡처 4종 육안 검수 | 5/5 전원 `Resolved` 확인: 실시간 쿨다운 `35.0→29.9→0.0`, 모달 DOM 즉시 갱신 및 닫기 `0px`, `DELTA_CDR` 부호 및 `hp_potion` 슬롯 1~3 배정, 9조합 81/81 `cd∩keycap == false`·29라벨 절단 0, 9상태 2행+`+N` 칩·모달 배너 숨김·비보스 9/9 및 `1280×720`/`1920×1080` 보스전 6/6 `0 px²` + 재캡처 4종 통과로 Pass 1/Pass 2 충돌 해소 | `800×600` 보스전 엣지 중첩(비차단) / **`DBG-F088`** (`Minor`) |
| **`XPF-F016`** *(Re-audit #1)* | 공용 상태이상 6종 실전투 통합 완료 주장 vs 중독 적 치유(`IMP-F047`)·빙결 텔레그래프(`DBG-F078`)·방어형 DoT/반사(`DBG-F079`)·플레이어 DoT/기절 콤보(`DBG-F080`) · 연계: `IMP-F047`, `DBG-F078`, `DBG-F079`, `DBG-F080` | `Hold` (`Major`) → **`Resolved`** | `game/scripts/enemy.gd:161,741,745,749,802`, `game/scripts/monster_attack.gd:3,301-302`, `game/scripts/player.gd:257-261,454-461,516-517,1093`, `game/tests/phase4_combat_test.gd:278-357` | `phase4_combat_test.gd` (**196/0**), `enemy_test.gd` (`0 fail`), `player_test.gd` (`0 fail`), `#134`/`p4-verifier` 실전투 독립 프로브 | 4/4 전원 프로덕션 `Resolved` 확인: 실 `lamplighter` 중독 치유 `0.65×`, 빙결 보스/돌진/독장판 시계 `\|Δ\|=0.000s`, 실 방어형 `scarab` 정면 감쇄 유지 + DoT/반사 100% 관통, 플레이어 보호막 `health_changed`·기절/도트 사망 콤보 미발동으로 Pass 1/Pass 2 충돌 완전 해소 | `DBG-F079` 테스트 픽스처 오기(비차단) / **`DBG-F087`** (`Minor`) |

- **12차 Re-audit #1 활성 Cross-Pass Conflicts**: **0건**.

---

## 7. Prioritized Action Plan

### 7.1 P0 차단 항목 (Phase 4 `PASS` 및 Phase 5 진입 차단): **0건**

- 직전 `docs/audit/audit_report_11.md` Section 7.1의 **P0 차단 `Major` 15건 + 활성 Cross-Pass Conflicts 4건 (`XPF-F013`~`XPF-F016`)** 및 연계 이월 **`IMP-F032`** 종결 게이트(`SEC-F014`, `IMP-F052`)가 **100% `Resolved`**로 확인되었고, 신규 `Critical`·`Major`·`Security`·`Cross-Pass` 결함도 **0건**이므로 **Phase 5 진입을 차단하는 P0 필수 수정 항목은 0건**입니다.

### 7.2 P1 Phase 5 착수 초입 선행 정리 권장 (비차단 `Minor` Known Issues 4건)

> 아래 4건은 Phase 4 게이트를 차단하지 않으나(`AI_AUDIT_DOC_STANDARD.md` §9 `Known Issues` 이관), Phase 5(다종 무리·네임드 18종·보스 2페이즈) 본 구현에 착수하기 직전 첫 커밋/작업 단위에서 함께 정리하면 메타데이터·회귀 안전망·저해상도 보스전 UI 품질을 가장 적은 비용으로 완결할 수 있습니다.

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`IMP-F055`** *(`IMP-F049` 연계)* | Implementation (`IMP-001`/`IMP-004`) | `game/data/item_catalog.json:2474,2634`, `game/tests/item_expansion_test.gd` | `id=106` `"artifact": true`, `id=112` `"artifact": false` 교정 + `REGIONAL_DESIGNS` 전원 `artifact == false` / `ARTIFACT_DESIGNS` 전원 `artifact == true` 일치 단언 추가 |
| **P1-2** | **`IMP-F056`** *(`IMP-F049` 연계)* | Implementation (`IMP-004`/`TEST-001`) | `game/data/item_catalog.json:2612,2717,3146`, `game/tests/item_expansion_test.gd:62` | `111` `"stun_chance"`, `115` `"poison_chance"`, `131` `"burn_chance"`로 `effect_id` 교정 + `item_expansion_test.gd:62`에 `view.effects.has(view.effect_id)` 일치 단언 추가 |
| **P1-3** | **`DBG-F087`** *(`DBG-F079`/`IMP-F051`/`DBG-F085` 테스트 보강)* | Debug (`TEST-001`) | `game/tests/phase4_combat_test.gd:206-211,266-277,294-298` | `:268` `setup(0, 0, "normal", 3)` 실 `scarab` 교정 + `check(scarab.behavior in Enemy.GUARDS)` + `bypass_guard=false` `10→4` 대조군 추가, `:298` 뒤 적 `berserk` `Mark` `1.25×` 단언 추가, `:206-211` `atk_elixir` `SAVE_FAILED` 롤백을 `depart` 이후 필드로 이동 |
| **P1-4** | **`DBG-F088`** *(`DBG-F082` 저해상도 보스전 엣지)* | Debug (`DBG-001`/`IMP-001`) | `game/scripts/hud_art.gd:281-293`, `game/scripts/hud.gd:749-763,786,802-817`, `game/scripts/guardian_poi.gd:73-90` | `hud_art.gd`에 `boss_rect(frame)` 추가 후 `hud.gd:poi_avoid_rects()`·`_position_celebration()`에 반영, `guardian_poi.gd:80-81` 사이에 `box` 재계산 헬퍼 삽입 |

### 7.3 P2 비차단 참고 항목 (`Info` Observations 2건 + 기존 1건)

| 우선순위 | Finding ID | Pass | 참고 대상 파일 · 줄번호 | 권장 검토 시점 및 내용 |
| :---: | --- | :---: | --- | --- |
| **P2-1** | **`IMP-F057`** *(12차 신규 Obs)* | Implementation (`IMP-004`) | `game/data/item_catalog.json:2296-2308,2909-2921`, `game/data/session_ko.tres:413,482,484`, `game/scripts/enemy.gd:756-759`, `game/scripts/player.gd:1053-1056` | Phase 5 보호막 보유 네임드/보스 도입 시 `enemy.gd:758` 전량 흡수 분기 `cue.emit("impact")` 및 보호막 위 상태이상/`mana_on_hit` 정책 확정; 갑옷 `99`/`122` 명칭·방어 계수 vs `armor_class` 정비 |
| **P2-2** | **`DBG-F089`** *(12차 신규 Obs)* | Debug (`DBG-001`/`IMP-004`) | `game/scripts/session.gd:827,992`, `game/scripts/main.gd:537`, `tasks/volume_up_060.md:355` | `session.gd:992` 중독 중 유료 치유사 `apply_status_mult=false` 검토, `main.gd:537`↔`session.gd:827` 인자 우선순위 통일, `tasks/volume_up_060.md:355` 테스트 건수 표기(`PHASE4_UI_INPUT` 헤드리스 `116/0` vs Vulkan `123/0`, `Quest book 216/0`) 정렬 |
| **P2-3** | **`IMP-F043`** *(9차 유지 Obs)* | Implementation | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC 12/12 `Idle` `LOOP_LINEAR` 정상 유지; 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

---

## 8. Accepted Risks, Known Issues, and Deferred Items

### 8.1 Accepted Risks (신규 승인 위험 수용: **0건**)

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Known Issues & Observations

#### A. 비차단 `Minor` Known Issues (4건 — `AI_AUDIT_DOC_STANDARD.md` §9 이관 · Phase 5 초입 정리 권고)

| Finding ID | Pass | 심각도 / Status | 연계 기존 ID | 대상 파일 · 줄번호 | 요약 및 비차단 근거 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F055`** | Pass 1 | `Minor` / `Needs Fix` *(Known Issue)* | `IMP-F049` | `game/data/item_catalog.json:2474,2634`, `game/data/loot_rules.gd:49,54,141,334`, `game/scripts/equipment.gd:308` | `106`↔`112` `artifact` 플래그 미교체로 R2 드롭 가중치·가격·출처 3중 역전(획득·장착·차익거래 0건으로 게이트 비차단) |
| **`IMP-F056`** | Pass 1 | `Minor` / `Needs Fix` *(Known Issue)* | `IMP-F049` | `game/data/item_catalog.json:2612,2717,3146`, `game/tests/item_expansion_test.gd:62` | `111`/`115`/`131` `effect_id` 구값 잔존 및 `item_expansion_test.gd:62` 키 일치 검증 공백(실전투 `effects`·`effect_text`는 정상으로 게이트 비차단) |
| **`DBG-F087`** | Pass 2 | `Minor` / `Needs Fix` *(Known Issue)* | `DBG-F079`, `IMP-F051`, `DBG-F085` | `game/tests/phase4_combat_test.gd:206-211,266-277,294-298`, `game/data/monsters.gd:8,13` | `DBG-F079` `lizard` 픽스처 오기·`IMP-F051` `berserk` 단언 누락·`atk_elixir` 롤백 `depart` 이전 실행(프로덕션 코드는 3자 독립 실프로브 통과로 게이트 비차단) |
| **`DBG-F088`** | Pass 2 | `Minor` / `Needs Fix` *(Known Issue)* | `DBG-F082` | `game/scripts/hud.gd:749-763,786,802-817`, `game/scripts/guardian_poi.gd:73-90`, `game/scripts/hud_art.gd:281-293` | `800×600` 활성 보스전 `boss_rect` 회피 누락 + `guardian_poi.gd:81` stale `box` 버그(`1280×720`/`1920×1080` 전 배율 및 `800×600` 비보스 `0 px²`로 게이트 비차단) |

#### B. 비차단 `Info` Observations (3건 — 12차 신규 2건 + 기존 9차 유지 1건)

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F057`** *(12차 신규)* | 12차 (Phase 4 Re-audit #1) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/data/item_catalog.json:2296-2308,2909-2921`, `game/data/session_ko.tres:413,482,484`, `game/scripts/enemy.gd:756-759`, `game/scripts/player.gd:1053-1056` | 갑옷 `99`/`122` 명칭·방어 계수 vs `armor_class` 불일치 및 적 보호막 전량 흡수 시 플레이어 타격 피드백(`impact`/상태이상/`mana_on_hit`) 생략 — Phase 5 보호막 적 도입 시 정책 확정 참고 |
| **`DBG-F089`** *(12차 신규)* | 12차 (Phase 4 Re-audit #1) | Pass 2 | `Info` / `Verified` *(Observation)* | `game/scripts/session.gd:827,992`, `game/scripts/main.gd:537`, `tasks/volume_up_060.md:355` | 중독 중 유료 치유사 회복(`apply_status_mult=true` 65% 회복), `main.gd:537`↔`session.gd:827` 인자 우선순위 비대칭, `tasks/volume_up_060.md:355` 요약 테스트 건수 미세 차 |
| **`IMP-F043`** *(9차 유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `Idle` `LOOP_LINEAR` 정상 재생 유지(`village.gd:58-60` 런타임 패치); 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

### 8.3 Deferred to Later Phase

#### A. Phase 4 이월 항목 3건 전원 종결 확인 (`3/3 Resolved`)

| Finding ID | 원래 이월 출처 | 11차 상태 | 12차 Re-audit #1 최종 상태 | 종결 근거 |
| --- | :---: | :---: | :---: | --- |
| **`IMP-F032`** | 5~8차 (Phase 1→4) | `Partially Resolved` | **`Resolved` (완전 종결)** | Save Schema v5 승격·v1~v4 무손실 이관·원본 보존 완료 + `SEC-F014`(40/40·21/21 변조 폴백) + `IMP-F052`(기준 문서 동기화) 모두 해소 |
| **`IMP-F037`** | 7~8차 (Phase 2→4) | `Resolved` | **`Resolved` (비회귀 유지)** | `world.set_active_waypoints()` 24m FoW 개방·허용 필터 비회귀(`phase4_combat_test.gd:514-529`, `west_rev=true, north_rev=false`) |
| **`DBG-F073`** | 10차 (Phase 3→4) | `Resolved` | **`Resolved` (비회귀 유지)** | `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수 비회귀(`phase4_combat_test.gd:509-513` PASS) |

#### B. Phase 6 장기 이월 항목 4건 유지 (`Deferred to Later Phase` — 신규 이월 0건)

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F064`** *(Phase 6 부분)* | 7~9차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189,212-214,248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드 완료; **Phase 6** 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78,143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — **Phase 6** 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77,143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표 *(선행 차단 **`DBG-F077`**이 12차에서 **`Resolved`** 해소되어 실행 경로 복구 완료)* |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8,24` | 현시점 `game/` `.blend*` 0건 및 79종 SVG `0 failures` 유지; **Phase 6** `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`; `IMP-F027`의 `% 5` 제거는 Phase 4 반영 완료)은 `docs/audit/audit_report_4.md`~`11.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Documentation Updates Required

### 9.1 Phase 4 문서 동기화 해소 확인 (`IMP-F052` `Resolved` · `Needs Spec Clarification: 0건`)

- 직전 11차 감사에서 지적된 기준 문서·코드 주석 드리프트 **`IMP-F052`** 5개소가 모두 양방향 동기화 완료(`Resolved`)되었습니다:
  1. `spec.md:13,179,190,192,196`: `slot-v5-0.sav`/`slot-v5-1.sav`, Save Schema v5 전 필드(`waypoints`/`fog_of_war`/`inn_buff`/`consumables`/4슬롯), 엄격 경계, 영약 필드 전용(`ELIXIR_TOWN`), `return_scroll` Fail-Closed 및 이동상인 품목 수 동기화 완료.
  2. `tasks/volume_up_060.md:80-93`: Section 3 Save Schema v5 표를 확정 구현(`inn_buff: String`, `consumables`+`potions` 이중 호환)으로 동기화 완료.
  3. `IMPLEMENTATION_SUMMARY.md:39,49`: `"정예/중간보스/필드보스 3.0s 면역 잠금"`·Save Schema v5·79종 SVG 정적 핀(`checked_refs` 26/26) 동기화 완료.
  4. `game/data/inn_rules.gd:2`: Save Schema v5 영속화 반영 주석 갱신 완료.
- **활성 `Needs Spec Clarification` 항목**: **0건** — Phase 4 확정 계약과 기준 문서·구현·테스트가 100% 일치합니다.

### 9.2 Phase 5 착수 시 권장 미세 문서 정비 (비차단)

- **필수 차단 문서 갱신**: **0건**.
- **권장 미세 정비 (Phase 5 착수 초입)**:
  1. `tasks/volume_up_060.md:355` (`DBG-F089`): 감사 #11 시정 검증 요약에서 `PHASE4_UI_INPUT` 헤드리스(`116/0`)와 Forward+ Vulkan `--capture`(`123/0`) 실측 건수를 구분 표기하고, `Quest book` 건수를 실제 로그(`216/0`)와 일치하도록 정정.
  2. `spec.md` / `game/data/session_ko.tres` (`IMP-F057`): Phase 5 보호막 보유 네임드/보스 도입 시 보호막 전량 흡수 시 타격 피드백(`impact`)·상태이상·`mana_on_hit` 규칙을 `spec.md`에 선기입하고, 갑옷 `99`/`122` 명칭·방어 정비 시 `session_ko.tres:413,482,484`를 함께 동기화.

---

## 10. Re-audit & Verification Criteria

### 10.1 `docs/audit/audit_report_11.md` Section 10.1 P0 차단 `Major` 15건 + `XPF` 4건 완료 대조표 (전수 달성)

- [x] **`SEC-F013` (`XPF-F013`)**: 실 `main.tscn` 8조건(표석·치유사·필드상인 근접 전투, `combat_lock=2.5`, `error_layer`, `transitioning`, 사망, `in_combat` 키 누락·노선 불일치) 전원 `return_scroll` 거부(`false`, 수량 `5`·`active_route=0` 불변) 및 가방 `UseItem_return_scroll.disabled=true` 확인.
- [x] **`DBG-F076` (`XPF-F013`)**: `rest` 페이즈 + 미저장 FoW 상태에서 `return_scroll` 단일 `_commit(next)`(`ok_emits=1`), `director.halted=true`, `rest` 플러시 반영(`30→25`), `fog_of_war` 동시 저장, `_prune_receipts(next)`, `SAVE_FAILED` 롤백(`emits=0`) 및 지연 `_enter(-1)` 완료 시 `transitioning`/`hud.transitioning` 복원 확인.
- [x] **`DBG-F077` (`XPF-F014`)**: `runtime_benchmark.gd:51` `Loot.BLUEPRINTS.size() == 135` 갱신 및 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`rc=0`**, **`assets_valid: true`**, `min/max_actors=41`, `p95_ms=11.239` 확인.
- [x] **`IMP-F044` (`XPF-F014`)**: 6/6 지역 세트 전원 `Session.act("equip")` 순차 장착 → `Equipment.valid_slots(data) == true` 및 `active_4 == true` 통과 확인(`phase4_combat_test.gd:123-167` 딕셔너리 직접 주입 제거).
- [x] **`IMP-F045` (`XPF-F014`)**: 135도안 G0~G6 전수 계산에서 신발 `113`(G6 `4..6`)·`123`(G6 `5..8`)·`134`(G6 `6..9` ≤ `18`) 및 전 비방패 부위 방어 ≤ 동등급 방패 최대 위반 0건 + `item_expansion_test.gd:216-228` 회귀 단언 통과 확인.
- [x] **`IMP-F046` (`XPF-F014`)**: 실 정예 `1.20s` 상한·시전 취소·만료 직후 `3.00s` 면역(`3.05s` 후 재허용), 보스 `0.10s×15` 연타 총 `0.350s <= 0.35s`·`3.0s` 면역 진입, 미니 `0.50s`+`3.0s` 면역 확인.
- [x] **`DBG-F078` (`XPF-F016`)**: 빙결 보스 `roots`·`boar` `charge` `|Δ| = 0.000s (< 0.04s)` 및 빙결 `toad` `poison` 윈드업 동기화 + 발사 후 장판 `1.0×`(`2.550s`) 확인.
- [x] **`DBG-F079` (`XPF-F016`)**: 실 방어형 `scarab`(`setup(0,0,"normal",3)`, `behavior="shield" ∈ GUARDS`) 정면 대치 시 일반 타격 `20→7`/`10→4` 감쇄 유지 + `burn` DoT `5/5`·`thorns` 반사 `7/7` 100% 관통(`cues=[]`, `hurt_pose=0.0`) 확인 *(테스트 픽스처 보강은 `DBG-F087` 이관)*.
- [x] **`DBG-F080` (`XPF-F016`)**: 보호막 전량 흡수/만료 `health_changed` 발행, `dodge` 중 기절 `collision_mask=5` 복원, 기절/도트 사망 직전 `_chain=true` 상태에서 후속 `attack2` 콤보 발동 0건 확인.
- [x] **`IMP-F047` (`XPF-F016`)**: 실 `lamplighter` `support("heal")` 비중독 `+16` vs 중독 `+10`(`0.65×`), 저체력 중독 `+1`(`maxi(1,...)`) 확인.
- [x] **`DBG-F074` (`XPF-F015`)**: `atk_elixir` 사용 후 HUD 쿨다운 `35.0→29.9→0.0` 실시간 감소 및 0초 도달 시 가방 `UseItem_atk_elixir` 즉시 재활성 확인.
- [x] **`DBG-F075` (`XPF-F015`)**: `Inventory -> Tabpotion` 연속 `AssignItem_*`/`UseItem_*` 클릭 직후 모달 DOM 즉시 갱신 및 `Esc` 닫기 후 `hero_end_y=261.6 < quick_y=272.4` (`0px` 겹침) 확인(`tests/phase4_ui_input.gd` DOM 단언 추가).
- [x] **`IMP-F048` (`XPF-F015`)**: `item_092` 비교 문자열 `'재사용 -8%'`(해제 `'+8%'`) 부호 통일, `hp_potion` 슬롯 1~3 배정(`AssignItem_hp_potion_0..2`) 및 슬롯 2 스왑 시 `'단축 슬롯 · 2'` 정확 표기 확인.
- [x] **`DBG-F081` (`XPF-F015`)**: 9조합 × 9슬롯 `cd∩keycap == false` (81/81), 29개 전 라벨 절단 0건 (9/9), `v060_phase4_hud_combat.png` 반투명 스크림 아이콘 투과 육안 확인.
- [x] **`DBG-F082` (`XPF-F015`)**: 9상태 2행+`+N` 칩 카드 내부 수납(9/9), `open_panel()` 배너 숨김(캡처 2종 확인), 비보스 9/9(72/72 POI) 및 `1280×720`/`1920×1080` 보스전 6/6 `0 px²` 확인 *(`800×600` 보스전 엣지는 비차단 `DBG-F088` 이관)*.

### 10.2 `docs/audit/audit_report_11.md` Section 10.2 P1 권장 `Minor` 11건 + `IMP-F032` 완료 대조표 (10/11 `Resolved` + 1 `Partially Resolved` + `IMP-F032` 종결)

- [x] **`SEC-F014` (`IMP-F032` 종결)**: 40/40(`#133`) 및 21/21(`p4-verifier`) 변조 v5 뱅크 정상 `seq=10` 폴백, 구 액션 3종 포함 `StringName` 7/7 거부 확인.
- [x] **`IMP-F052` (`IMP-F032` 종결)**: `spec.md:13,179,190,192,196`·`tasks/volume_up_060.md:80-93`·`IMPLEMENTATION_SUMMARY.md:39,49`·`game/data/inn_rules.gd:2` 구형 표기 0건 및 정예/보스 `3.0s` 면역 일치 확인 → **`IMP-F032` 최종 `Resolved` 종결**.
- [x] **`DBG-F083`**: `is_finite()`, `shield(0.0)` 거부, `remaining=0.5, dt=3.0` → 1틱/5피해, `burn 4s, dt=100` → 4틱/20피해 확인.
- [x] **`DBG-F084`**: `ember`/`venom_dart` 비행 중 `arcane_tempest` 시전 시 `9.2m` 원거리 적 `chill` 비누출, 근접 파동 `chill` 정상 부여 확인.
- [x] **`DBG-F085`**: 영약 3종 마을 거부(`ELIXIR_TOWN`)+가방 UI 비활성, 중독 `hp_potion` `80/100→+20`·`20/100→+23` 실제 회복량과 토스트 1:1 일치 확인.
- [x] **`DBG-F086`**: 구 `interface.cfg`(`use_potion=KEY_2`, `skills=KEY_N`) 보존·중복 0, `keycode=0, physical_keycode=KEY_SPACE` `key_reserved` 차단, `reset()` 18액션 원복 확인.
- [~] **`IMP-F049`** *(핵심 목표 달성 · 메타데이터 잔여 분리)*: 6세트 2W/2M/2A 무페널티 및 12/12 `EFFECT_CAPS` 도달성 달성 완료; 시정 과정의 카탈로그 메타데이터 2건은 비차단 Known Issues **`IMP-F055`**(`106`↔`112` `artifact`)·**`IMP-F056`**(`111`/`115`/`131` `effect_id`)로 분리 추적.
- [x] **`IMP-F050`**: 신규 16무기 `GEAR_PROFILES` 16/16(총 39/39)·이중 승산 0·배수 `1.02~1.29` 단조화; `piercing_arrow`/`glacial_lance` `pierce` `4/5`(캡 3)·`deepest` 등록·`ember` `area` `+35%` 캡 확인.
- [x] **`IMP-F051`**: 적 `shield` 흡수·적 `berserk` `Mark` `1.25×` 및 21/21 스킬 SFX 매핑 확인 *(테스트 단언 보강은 `DBG-F087` 이관)*.
- [x] **`IMP-F053`**: 12공용 평면 4×3 트리(관통/겹침/교차 0), 두루마리 `'개'` 단위/조사, 상점 5종 `BuyReason_*`, `UseItem_*` 개별 SVG, 4세트 툴팁 `(2)+(4)` 병기 확인.
- [x] **`IMP-F054`**: `checked_refs` 26/26(신규 23종 누락 0), `control_glyph()` 깨진 SVG 0, `Assign0..3` 말줄임, 192px SVG 16종 선명화 + 14모달 `ItemFilter` 비대화 회귀 0건 확인.

### 10.3 `docs/audit/audit_report_11.md` Section 10.3 공식 빌드 · 44종 QA · 79-SVG 스모크 · `--benchmark` · 유휴 `FOG_BENCH` · 시각 재캡처 최종 게이트 (전수 달성)

- [x] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행 **`rc=0`** (`543.655s`, 로그 `4,201`줄, `STRICT_HITS=0`), 공식 QA **44/44 PASS (`0 failures`)**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, Windows 패키지(`250,788,875` B) 기동·마법사 생성·이어하기 PASS (`CLEANED_EXISTS=False`, `dist/` 보존).
- [x] `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`rc=0`** (`assets_valid: true`, `min/max_actors: 41`, `p95_ms=11.239`, `DBG-F077` 해소) 확인.
- [x] `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` 유휴 단독 `FOG_BENCH` **`inc_p95_ms=0.042 (< 0.5ms)`**, **`full_p95_ms=0.648 (< 2.0ms)`** 무회귀 확인.
- [x] Forward+ Vulkan 재촬영 시각 캡처 4종 교차 육안 검수 **4/4 PASS**: `art/review/v060_phase4_skills_ui.png`, `art/review/v060_phase4_items_sets.png`, `art/review/v060_phase4_consumables_ui.png`, `art/review/v060_phase4_hud_combat.png`.
- [x] `XPF-F013`~`XPF-F016` **4/4 `Resolved`**, `IMP-F032` **`Resolved`** 완전 종결 및 활성 Cross-Pass Conflicts **0건**.

### 10.4 Phase 5 착수 초입 Known Issues 4건 완료 검증 기준 및 Phase 6 이월 체크리스트

- [ ] **`IMP-F055` 완료 기준**: `game/data/item_catalog.json:2474` `106.artifact == true`, `:2634` `112.artifact == false`, R2 드롭 가중치 `106:1`/`112:4`, 상점/행상 가격 `106:34/75`·`112:26/57`, `source_text` 일치 및 `game/tests/item_expansion_test.gd` 전수 일치 단언 통과.
- [ ] **`IMP-F056` 완료 기준**: `game/data/item_catalog.json:2612` `"stun_chance"`, `:2717` `"poison_chance"`, `:3146` `"burn_chance"` 수정 및 `game/tests/item_expansion_test.gd:62` `view.effects.has(view.effect_id)` 135도안 전수 단언 통과.
- [ ] **`DBG-F087` 완료 기준**: `game/tests/phase4_combat_test.gd:268` 실 `scarab`(`setup(0,0,"normal",3)`) + `check(scarab.behavior in Enemy.GUARDS)` + `bypass_guard=false` `10→4` 대조군, `:298` 뒤 적 `berserk` `Mark` `1.25×` 단언, `depart` 이후 필드 `atk_elixir` `SAVE_FAILED` 롤백 단언 통과.
- [ ] **`DBG-F088` 완료 기준**: `800×600` (`1.00`/`1.25`/`1.50`) 활성 보스 + 0/9상태 + 축하배너 + 8방위 POI 프로브에서 `cel∩boss == 0 px²` 및 `poi∩boss == 0 px²` 확인 + `guardian_poi.gd:81` `box` 재계산 후 수평 해소 시 불필요한 수직 점프 0건 확인.
- [ ] *(선택 참고)* **`IMP-F057` / `DBG-F089` / `IMP-F043`**: Phase 5 보호막 적 도입 시 `enemy.gd:758` `cue.emit("impact")` 및 정책 확정, 갑옷 `99`/`122` 텍스트/방어 정비, `session.gd:992` 치유사 엣지·`tasks/volume_up_060.md:355` 건수 표기 정렬, NPC `.glb.import` 정비.
- [ ] **Phase 6 최종 릴리스 (`DBG-F064` · `DBG-F054` · `DBG-F036` · `SEC-F007`)**: 콜드 베이크 사전 구움·MultiMesh/GLB 최적화, 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크(`p95 ≤ 16.7ms`), `export_presets.cfg` `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 검증.

---

## 11. Final Decision

### Final Decision: **`PASS`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`**
  - 차단 실패가 **0건**이며, 신규 발굴된 비차단 `Minor` Known Issues 4건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`)은 카탈로그 JSON 5개 필드 동기화·회귀 테스트 3블록 정정·`800×600` 보스전 UI 경계 보정으로 원인이 국소적이고 수정 방향이 명확하므로 구조 재작성이나 Phase 분할 없이 Phase 5 착수 초입에 정상 진행(`Continue`)할 수 있습니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 · Section 16 · Section 17 충족 근거)

1. **차단 게이트 100% 충족 (§9 · §16)**: `Critical` **0건**, 활성 `Major` **0건** (11차 차단 Major **15/15 `Resolved`**), 보안 잔존 **0건** (`SEC-F013`·`SEC-F014` 2/2 `Resolved` + 연계 이월 **`IMP-F032` 최종 `Resolved` 종결**), `Needs Spec Clarification` **0건**, 활성 Cross-Pass Conflicts **0건** (`XPF-F013`~`XPF-F016` 4/4 `Resolved`), 연계 이월 3건(`IMP-F032`, `IMP-F037`, `DBG-F073`) **3/3 완전 종결**이 입증되었습니다.
2. **공식 빌드 · 44/44 QA · 79-SVG 스모크 · `--benchmark` · `FOG_BENCH` · 시각 4종 전수 통과**:
   - `python scripts/build.py --target windows --output <TEMP> --test --smoke` **`rc=0`** (`543.655s`, 로그 `4,201`줄, `STRICT_HITS=0`), 공식 QA **44/44 PASS**, Windows 패키지(`250,788,875` B) **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS (`CLEANED_EXISTS=False`, `dist/` 보존).
   - 단독 `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`rc=0`**, **`assets_valid: true`**, 41액터 `p95_ms=11.239` (`DBG-F077` 해소).
   - 유휴 단독 `FOG_BENCH` **`inc_p95_ms=0.042 (< 0.5ms)`**, **`full_p95_ms=0.648 (< 2.0ms)`** 무회귀.
   - `p4-verifier` 76/76 종합 독립 프로브 + 4명 도메인 감사원 독립 프로브 + Forward+ Vulkan 시각 캡처 4종 교차 육안 검수(4/4 PASS) + 테스트 비약화 감사(약화 0건) 전수 통과.
3. **비차단 잔여 항목 투명 이관 (§9)**: `Minor` 4건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`, `IMP-F049` `Partially Resolved` 연계)과 `Info` Observations 2건(`IMP-F057`, `DBG-F089`)은 §9의 `Explicitly move remaining Minor findings to Known Issues or a later Phase` 규정에 따라 Section 8.2에 빠짐없이 기록·추적하며, Phase 5 진입을 차단하지 않습니다.

#### Remaining Non-blocking Known Issues, Observations & Later-Phase Risks

- **비차단 `Minor` Known Issues 4건 (Section 8.2 — Phase 5 착수 초입 선행 정리 권고)**: `IMP-F055`(`106`↔`112` `artifact` 플래그), `IMP-F056`(`111`/`115`/`131` `effect_id` 구값), `DBG-F087`(`phase4_combat_test.gd` 픽스처/단언 3개소), `DBG-F088`(`800×600` 보스전 `boss_rect` 회피 누락·`guardian_poi.gd:81` stale `box`).
- **비차단 `Info` Observations 3건 (Section 8.2)**: `IMP-F057`(갑옷 `99`/`122` 명칭·방어 및 적 보호막 전량 흡수 피드백), `DBG-F089`(중독 치유사·인자 우선순위·`volume_up_060.md:355` 건수 표기), `IMP-F043`(NPC `.glb.import` 원시 `Idle` 루프).
- **Phase 6 장기 이월 4건 (Section 8.3)**: `DBG-F064`(콜드 베이크), `DBG-F054`(MultiMesh/GLB 최적화), `DBG-F036`(공식 Windows 120초 GPU `p95 ≤ 16.7ms` — `DBG-F077` 해소로 실행 가능), `SEC-F007`(`export_presets.cfg` `*.blend` 필터).

#### Phase 5 Entry Approval

- **Phase 5 진입 승인**: v0.6.0 Phase 4(135도안·신규 45 GLB/PNG·고유효과 12종·지역 세트 6종·소모품 6종·공용 상태이상 6종+영약 3종·21스킬·4슬롯 `Q/E/R/T`·9칸 전투바·79 SVG·Save Schema v5 단일 승격 및 이월 3건 종결)의 모든 차단 품질·전투·UX·보안·벤치마크·시각·문서 게이트가 **`PASS`**로 마감되었으므로 **Phase 5(다종 무리·웨이브·네임드 18종·보스 2페이즈)** 착수를 승인합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 4 Re-audit #1에서 직전 11차 감사(`docs/audit/audit_report_11.md`)의 차단 `Major` 15/15건, 활성 Cross-Pass Conflicts 4/4건(`XPF-F013`~`XPF-F016`), P1 권장 `Minor` 10/11건, 연계 이월 `IMP-F032`·`IMP-F037`·`DBG-F073` 3/3건이 모두 **`Resolved`**로 확인되었고(`IMP-F049`는 핵심 목표 달성 후 메타데이터 회귀만 분리해 `Partially Resolved`), 공식 44/44 QA(`543.655s`, `STRICT_HITS=0`), Windows 79-SVG 스모크, 단독 `--benchmark` **`rc=0`**, 유휴 `FOG_BENCH` (`inc_p95=0.042ms`, `full_p95=0.648ms`), Forward+ Vulkan 시각 캡처 4종 육안 검수까지 전수 통과해 **최종 판정 `PASS` — Phase 5 진입 승인**으로 마감했습니다.

아래 프롬프트를 사용해 `docs/audit/audit_report_12.md`의 Phase 4 `PASS` 확정 결과와 Phase 5 착수 초입 선행 정리 권고 4건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`)을 프로젝트 기준 문서·실제 코드와 대조한 뒤 Phase 5 구현을 진행해 주세요.

```text
docs/audit/audit_report_12.md의 v0.6.0 Phase 4 Re-audit #1 최종 감사 결과(최종 판정: PASS, Repeated Failure Diagnosis: Continue; 11차 차단 Major 15/15 + XPF 4/4 + 연계 이월 IMP-F032·IMP-F037·DBG-F073 3/3 전원 Resolved, 공식 44/44 QA·Windows 79-SVG 스모크·단독 --benchmark exit 0·유휴 FOG_BENCH inc_p95=0.042ms / full_p95=0.648ms·시각 캡처 4종 전수 PASS, Phase 5 진입 승인)를 읽으세요.
본 보고서의 비차단 Known Issues 4건과 Phase 5 연계 참고 사항을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, DESIGN_DECISIONS.md, IMPLEMENTATION_SUMMARY.md, BUILD_GUIDE.md) 및 실제 코드와 대조한 뒤, Phase 5(다종 무리·웨이브·네임드 18종·보스 2페이즈) 착수 초입에 아래 4건을 먼저 정리하고 본 구현을 진행해 주세요.

1. Phase 5 착수 초입 선행 정리 (비차단 Minor Known Issues 4건):
   - IMP-F055 (game/data/item_catalog.json:2474,2634, game/tests/item_expansion_test.gd): id=106을 "artifact": true, id=112를 "artifact": false로 교정하고, REGIONAL_DESIGNS 전원 artifact==false / ARTIFACT_DESIGNS 전원 artifact==true 일치 회귀 단언을 추가하세요.
   - IMP-F056 (game/data/item_catalog.json:2612,2717,3146, game/tests/item_expansion_test.gd:62): 111("stun_chance"), 115("poison_chance"), 131("burn_chance")의 effect_id를 실제 effects 키와 일치시키고, item_expansion_test.gd:62에 view.effects.has(view.effect_id) 전수 단언을 추가하세요.
   - DBG-F087 (game/tests/phase4_combat_test.gd:206-211,266-277,294-298): :268 픽스처를 실 방어형 scarab(setup(0, 0, "normal", 3))으로 교정하고 check(scarab.behavior in Enemy.GUARDS) 및 bypass_guard=false 10->4 대조군을 추가하며, :298 뒤에 적 berserk Mark 1.25x 단언을 추가하고, :206-211 atk_elixir SAVE_FAILED 롤백 테스트를 depart 이후 필드 문맥으로 이동하세요.
   - DBG-F088 (game/scripts/hud_art.gd:281-293, game/scripts/hud.gd:749-763,786,802-817, game/scripts/guardian_poi.gd:73-90): hud_art.gd에 boss_rect(frame)를 추가해 hud.gd:poi_avoid_rects()와 _position_celebration()에 반영하고, guardian_poi.gd:80-81 사이에 box 재계산 헬퍼를 넣어 800x600 보스전 cel∩boss == 0 px² 및 poi∩boss == 0 px²를 보장하세요.

2. Phase 5 구현 시 비차단 참고(IMP-F057, DBG-F089, IMP-F043) 및 Phase 4 불변식 유지:
   - IMP-F057: Phase 5 보호막 보유 네임드/보스 도입 시 enemy.gd:758 전량 흡수 분기 타격 피드백(cue.emit("impact")) 및 보호막 위 상태이상/mana_on_hit 정책을 spec.md에 명시하고, 갑옷 99/122의 명칭·방어 계수 vs armor_class 정합을 함께 검토하세요.
   - DBG-F089: session.gd:992 중독 중 유료 치유사 회복(apply_status_mult=false 검토), main.gd:537과 session.gd:827의 use_consumable 인자 우선순위 통일, tasks/volume_up_060.md:355 테스트 건수 표기(PHASE4_UI_INPUT 헤드리스 116/0 vs Vulkan 123/0, Quest book 216/0) 정정을 참고하세요.
   - Phase 4 확정 불변식(Save Schema v5 40/40 변조 경계, SEC-F013 전투 중 return_scroll Fail-Closed, DBG-F076 단일 원자적 귀환 커밋, 정예/보스 3.0s 기절 면역, 빙결 텔레그래프 동기화, runtime_benchmark.gd 135도안 --benchmark exit 0, 79 SVG 정적 핀 26/26)을 회귀 없이 유지하세요.

계약 변경이 필요하면 관련 기준 문서를 먼저 갱신하세요. 선행 정리 및 Phase 5 구현 완료 후 공식 빌드·전체 QA·Windows 패키지 스모크(python scripts/build.py --target windows --output <TEMP> --test --smoke, 실행 후 <TEMP> 삭제 및 dist/ 보존), 단독 --benchmark, 유휴 FOG_BENCH 및 관련 회귀 테스트를 실행하고 결과를 기록해 주세요.
```
