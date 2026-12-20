# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 5 + Part A 정밀 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 5 + Part A 정밀 감사** (13차 보고서, 직전 `docs/audit/audit_report_12.md` 선행 정리 Part A 6건+연계 `IMP-F049` 종결 재감사 및 Phase 5 본 구현[다종 혼합 무리·연속 2~3파 웨이브·네임드 18종·정예 6특성·6보스 2페이즈·신규 예고 4종·HUD/지도/미니맵/POI·영수증 보안] 3-Pass 최초 정밀 감사 및 Phase 6 진입 게이트 판정) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot` `config/version="0.5.0"`) + 미커밋·미추적 작업본 (본 보고서 작성 직전 `git status --short` **734건**: 수정 추적 **87개** · 미추적 **647개**; 12차 722건 대비 수정 `+3` [`game/data/expedition_ko.tres`, `game/data/monsters_ko.tres`, `game/scripts/monster_model.gd`] · 미추적 `+9` [`docs/audit/audit_report_12.md`, `game/data/encounters.gd(.uid)`, `game/tests/phase5_encounters_test.gd(.uid)`, `tests/phase5_combat_ui.gd`, `art/review/v060_phase5_{named_pack,wave_ambush,boss_phase2}.png`]; `game/scripts/slot_store.gd`는 Phase 5 기간 중 무변경[390줄 유지, Save Schema v5 보존]; 본 보고서 작성 후 735건 예상) |
| **기준 문서** | `docs/audit/audit_report_12.md`, `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `tasks/volume_up_060.md` (Section 3·8·8.1·9), `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 공식 46종 QA·Windows 79-SVG 패키지 스모크·단독 `--benchmark` 41액터·유휴 단독 `FOG_BENCH`·독립 런타임 프로브 및 Forward+ Vulkan 시각 캡처 3종 직접 육안 검수) |
| **자산 실측** | `game/assets/models/` 전체 GLB **309종** (`items/` **135종**, `field/` 55종, `village/` 40종 등), `game/assets/ui/items/item_000..134.png` **135종** (`384×384` RGBA), `game/assets/ui/glyphs/*.svg` **79종** (`.import` 79/79, Windows 패키지 동적 스모크 `79 loaded, 0 failures`), `game/` 내 `.blend*` **0건**, UI 17개 스크립트 `STRAY_KO_IN_UI=0` |
| **공식 빌드 · 46종 QA · 79-SVG 스모크** | **46/46 QA** (`scripts/build.py --target windows --test`, 로그 `2,277`줄, **`STRICT_HITS=0`**): 공식 등록 QA **45종** + `tests/benchmark_cancel.gd` (`paused=true actors=41 prior_samples=10`) = **46/46 PASS (`0 failures`)**, `ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` **0건**; 격리 Windows 패키지·스모크 (`scripts/build.py --target windows --output <TEMP> --smoke`): **`rc=0`** (`50.041s`, 로그 `1,996`줄, **`STRICT_HITS=0`**), `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,818,717` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제 확인(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` · 유휴 `FOG_BENCH`** | `--benchmark --benchmark-warmup=1 --benchmark-seconds=1` → **`rc=0`** (`11.224s`, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 145`, `median_ms: 6.999`, `p95_ms: 11.825`, `p99_ms: 12.962`); 유휴 단독 `FOG_BENCH` → **`rc=0`** (`0.378s`, `33/0`, **`inc_median_ms=0.024`, `inc_p95_ms=0.028 (< 0.5ms)`, `full_median_ms=0.642`, `full_p95_ms=0.839 (< 2.0ms)`**) |
| **Part A Re-audit (별도 추적)** | `audit_report_12.md` 선행 정리 6건(**`IMP-F055`**, **`IMP-F056`**, **`DBG-F087`**, **`DBG-F088`**, **`IMP-F057`**, **`DBG-F089`**) **6/6 `Resolved`** + 연계 **`IMP-F049`** 최종 **`Resolved` 완전 종결** (7/7 `Resolved`, `Regressed` **0건**) |
| **Phase 5 신규 발견 집계** | Individual Findings **15건** (`Critical` **0** / **`Major` 6** / **`Minor` 8** / `Info` **1**; `Needs Fix` **14** / `Verified` [Obs] **1**; `Needs Spec Clarification` **0** / `Accepted Risk` **0** / `Rejected as False Positive` **0**) + 활성 Cross-Pass Conflicts **3건** (`XPF-F017` ~ `XPF-F019`, 별도 집계, 전원 `Major` 활성 `Hold`) |
| **최종 판정 (Final Decision)** | **`HOLD`** (`AI_AUDIT_DOC_STANDARD.md` §9·§17 기준 · `Repeated Failure Diagnosis`: **`Continue`** — Part A 6/6+`IMP-F049`는 완전 종결되었고 공식 46/46 QA·79-SVG 스모크·`--benchmark` 41액터·유휴 `FOG_BENCH`도 전원 통과했으나, Phase 5 본 구현에서 **P0 차단 `Major` 6건** [`SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`] 및 **활성 Cross-Pass Conflicts 3건** [`XPF-F017`~`XPF-F019`]이 실증되어 시정 및 **Phase 5 Re-audit #1 `PASS`** 획득 전까지 **Phase 6 진입 보류**) |

### Part A 종결 Re-audit 요약표 (`audit_report_12.md` 연계 6건 + `IMP-F049` 최종 종결 · `AI_AUDIT_DOC_STANDARD.md` §16)

| Original Finding ID | 출처 회차 · 심각도 | 12차 상태 | 13차 Re-audit 상태 | 변경 파일 · 줄번호 | 핵심 종결 근거 | 잔여 연계 |
| --- | :---: | :---: | :---: | --- | --- | --- |
| **`IMP-F055`** *(Re-audit #1)* | 12차 · `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `game/data/item_catalog.json:2474,2634`, `game/tests/item_expansion_test.gd:244-252` | `106` `artifact=true`(`w=1`, `34`/`75`), `112` `artifact=false`(`w=4`, `26`/`57`), 135도안 풀↔카탈로그 불일치 0건, 회귀 단언 통과 | 없음 |
| **`IMP-F056`** *(Re-audit #1)* | 12차 · `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `game/data/item_catalog.json:2612,2717,3146`, `game/tests/item_expansion_test.gd:62-64` | `111`→`"stun_chance"`, `115`→`"poison_chance"`, `131`→`"burn_chance"`, 135도안 전수 `view.effects.has(view.effect_id)` 통과 | 없음 |
| **`IMP-F049`** *(Re-audit #2 — 연계 종결)* | 11~12차 · `Minor` | `Partially Resolved` | **`Resolved`** *(완전 종결)* | `IMP-F055`·`IMP-F056` 변경본 일체 | 12차 6세트 2W/2M/2A·12/12 `EFFECT_CAPS` 달성에 이어 메타데이터 회귀 2건(`IMP-F055`·`IMP-F056`) 모두 해소되어 최종 종결 | 없음 |
| **`DBG-F087`** *(Re-audit #1)* | 12차 · `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `game/tests/phase4_combat_test.gd:212-220,273-288,305-347` | 실 `scarab`(`setup(0,0,"normal",3)`)·`GUARDS`·`bypass_guard=false` `10→4` 대조군, 적 `berserk` `Mark` `12→15`(`1.25×`), `depart` 후 필드 `atk_elixir` `SAVE_FAILED` 롤백 단언(`PHASE4_COMBAT 203/0`) | 없음 |
| **`DBG-F088`** *(Re-audit #1)* | 12차 · `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `game/scripts/hud_art.gd:284-300`, `game/scripts/hud.gd:765-767,792-835`, `game/scripts/guardian_poi.gd:55-131` | 9조합×2상태×8방위 `P5_UI_9COMBO_OVERLAPS=0`(`cel` 18/18, `poi` 288/288), `1280×720` NW 수평 회피 불필요 수직 점프 해소(`jumped_v=false`), `PHASE4_UI_INPUT 129/0` | 없음 *(여관 버프 `800×600` `B∩L`은 신규 `DBG-F095` 분리)* |
| **`IMP-F057`** *(Re-audit #1)* | 12차 · `Info` *(Obs)* | `Verified` *(Obs)* | **`Resolved`** | `game/data/item_catalog.json:2296-2308,2909-2921`, `game/data/session_ko.tres:413-415,482-484`, `game/tests/item_expansion_test.gd:253-256`, `game/scripts/enemy.gd:915-920`, `spec.md:10`, `DESIGN_DECISIONS.md:56` | 갑옷 `99`(`heavy`, `신기루 비늘판갑`, G6 방어 `15`) > `122`(`cloth`, `서리털 누비외투`, G6 방어 `13`) 정합; 적 보호막 비우회 전량 흡수 `cue.emit("impact")`·`return 0`·상태이상/흡혈/마나 미발동(`spec.md:10` 일치) | 없음 *(어그로/`mark_combat` 엣지는 신규 `DBG-F094` 분리)* |
| **`DBG-F089`** *(Re-audit #1)* | 12차 · `Info` *(Obs)* | `Verified` *(Obs)* | **`Resolved`** | `game/scripts/session.gd:827-843,1023`, `game/scripts/main.gd:536-545`, `tasks/volume_up_060.md:355` | 야영지 유료 치유사 `hero.heal(hero.max_hp, false)` 중독 중 전회복(`100/100`), `use_consumable` 인자 우선순위 `slot→item` 양측 통일(`emits=1`), `tasks/volume_up_060.md:355` 건수 정정 확인 | 없음 |

### Phase 5 신규 발견 Pass별 · 심각도별 집계 (Individual 15건 + Cross-Pass 3건)

| Audit Pass | Critical | Major | Minor | Info | 합계 | 주요 Status 분포 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Review | 0 | **2** | **5** | **1** | **8** | `Needs Fix` 7 / `Verified` *(Obs)* 1 (`IMP-F065`) | `IMP-F058` ~ `IMP-F065` |
| Pass 2: Debug Review | 0 | **3** | **3** | 0 | **6** | `Needs Fix` 6 | `DBG-F090` ~ `DBG-F095` |
| Pass 3: Security & Packaging Review | 0 | **1** | 0 | 0 | **1** | `Needs Fix` 1 (경제·영수증 차단 1: `SEC-F015`) | `SEC-F015` |
| **Phase 5 신규 Individual Findings 합계** | **0** | **6** | **8** | **1** | **15** | **`Needs Fix` 14 / `Verified` *(Obs)* 1** | **`IMP-F058`~`065`, `DBG-F090`~`095`, `SEC-F015`** |
| Cross-Pass Conflicts *(별도 집계)* | — | **3** | — | — | **3** | **활성 `Hold` 3건** (시정·재감사 필수) | `XPF-F017` ~ `XPF-F019` |
| Part A Re-audit *(별도 집계)* | 0 | 0 | **4** *(+`IMP-F049`)* | **2** | **6** *(연계 7)* | **6/6 `Resolved` (+`IMP-F049` 최종 `Resolved` = 7/7 종결)** | `IMP-F055`~`057`, `DBG-F087`~`089` (+`IMP-F049`) |

### Phase 5 신규 발견 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 기준, Individual 15건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Needs Fix` | **14** | **Major 6**, **Minor 8** | **Major (6)**: `IMP-F058`, `IMP-F059`, `DBG-F090`, `DBG-F091`, `DBG-F092`, `SEC-F015` / **Minor (8)**: `IMP-F060`, `IMP-F061`, `IMP-F062`, `IMP-F063`, `IMP-F064`, `DBG-F093`, `DBG-F094`, `DBG-F095` |
| `Verified` *(신규 Observation — 비차단 참고)* | **1** | **Info 1** | **`IMP-F065`** (네임드 팩/3파 웨이브 `route.trace` 합산 가속 및 `boss`↔`named_boss` 동시 활성 시 HP 바 우선순위 관찰) *(기존 비차단 `Info` Observation `IMP-F043` 유지 — Section 8.2 참조)* |
| `Needs Documentation Recovery` | **0** | — | 없음 *(문서 드리프트 `IMP-F064`는 확정 Phase 5 QA 수량 대비 `BUILD_GUIDE.md:62` 미동기화이므로 `Needs Fix` 분류)* |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(13차 신규)* | **0** | — | 신규 0건 *(Part A 6/6 + `IMP-F049` 완전 종결; 기존 Phase 6 장기 이월 4건 `DBG-F064`·`DBG-F054`·`DBG-F036`·`SEC-F007` 및 기존 Obs `IMP-F043`은 Section 8 유지)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건 — 4명 감사원 전 보고 항목 `p4-verifier` 교차 실증)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `HOLD`는 차단 `Major` 6건 + 활성 Cross-Pass Conflicts `XPF-F017`~`019` 3건에 근거)* |
| **Phase 5 신규 Individual Findings 합계** | **15** | **Critical 0 / Major 6 / Minor 8 / Info 1** | **전수 일치 (`8 + 6 + 1 = 15`, `2 + 3 + 1 = 6 Major`, `5 + 3 + 0 = 8 Minor`, `1 + 0 + 0 = 1 Info`, `14 + 1 = 15`)** |
| *(별도 집계)* Cross-Pass Conflicts `Hold` | **3** | **Major 3** *(활성 차단)* | `XPF-F017`, `XPF-F018`, `XPF-F019` |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 데이터 정의: JSON (`game/data/item_catalog.json`, 135도안), GDScript 데이터 모듈(`encounters.gd` [Phase 5 신규], `status_effects.gd`, `loot_rules.gd`, `potions.gd`, `progression.gd`, `combat_moves.gd`, `inn_rules.gd`, `region_contracts.gd`, `monsters.gd`), 한국어 번역 리소스(`*.tres`, Phase 5 갱신 `expedition_ko.tres`·`monsters_ko.tres`·`hud_ko.tres`)
  - 셰이더: Godot Shader Language (`game/scripts/world/{contact,landscape,painted,village_prop,water}.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 3종 직접 육안 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황 (Phase 5 실측)**:
  - 3D GLB 에셋: `game/assets/models/` 전체 **309종 GLB** (`items/` **135종**, `field/` 55종, `village/` 40종 등), `game/` 내 `.blend*` 파일 **0건**.
  - 2D 아이템 아이콘: `game/assets/ui/items/item_000..134.png` **135종** (`384×384` RGBA·`.import` 완비).
  - UI SVG 글리프: `game/assets/ui/glyphs/*.svg` 총 **79종 SVG** (`.import` 79/79 완비, Windows 패키지 동적 스모크 `79 loaded, 0 failures`), UI 17개 스크립트 `STRAY_KO_IN_UI=0`.
- **읽기 전용 무오염 준수**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`12.md`를 일절 수정하지 않았으며, 모든 독립 프로브 스크립트와 Windows 패키징 출력은 시스템 임시 폴더(`<TEMP>`)·격리 `scratch/` 경로에서만 실행 후 삭제(`CLEANED_EXISTS=False`)했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 5 + Part A 감사 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_12.md`, `docs/audit/audit_report_11.md`, `docs/audit/audit_report_10.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md` | 12차 Phase 4 Re-audit #1 `PASS`의 Part A 선행 정리 6건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089`) + `IMP-F049` `Partially Resolved` 추적, 마지막 ID(`IMP-F057`, `DBG-F089`, `SEC-F014`, `XPF-F016`), 기존 비차단 Observation(`IMP-F043`) 및 Phase 6 장기 이월 4건 연속성 대조 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Section 8.1(`355`행) `DBG-F089` 수치 정정 확인 및 Section 9(`360-398`행) Part A 6건·Phase 5 본 구현 범위·검증 기록 대조 — 완료 주장과 실전투/디렉터 결함 충돌을 **`XPF-F017`~`XPF-F019`**로 기록 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | `spec.md:9`(출현률·전역 쿨다운 `45s`/`60s`·`MAX_EVENT_OVERFLOW = 6`·`NAMED_MIN_ENTRY_DIST = 28m`·네임드 18종·웨이브 2~3파·보스 호위·정예 6특성·6보스 2페이즈·신규 예고 4종·`benchmark_mode` 41액터), `spec.md:10`(`IMP-F057` 적 보호막 전량 흡수 `impact` 계약), `spec.md:11`(`DBG-F089` 야영지 치유사 전회복 계약) 대조; 부수 참고 `spec.md:5` `"Schema v4→v5 사전 설계"` 잔존(`IMP-F064` 참고) |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `IMPLEMENTATION_SUMMARY.md:51-63` Phase 5 구현·46/46 QA 요약 및 `DESIGN_DECISIONS.md:56` 적 보호막 정책 대조; 부수 참고 `IMPLEMENTATION_SUMMARY.md:49` 구 Phase 4 행 `PHASE4_UI_INPUT 123/0` 헤드리스 `116/0` 구분 미병기(`IMP-F064` 참고) |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:62` 통합 QA 게이트 수량이 구 `43종`/`총 44종`으로 잔존해 실제 `scripts/build.py:24-39` `45종`+`1`=`46종`과 불일치 검출(**`IMP-F064`**) |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, UTF-8·i18n 외부화(`AGENTS.md §8.1`, `STRAY_KO_IN_UI=0`), 3-Pass 감사·Cross-Pass 충돌 해결·Re-audit·Repeated Failure Diagnosis 규격(Section 3, 5, 6, 7, 8, 9, 10, 11, 13, 16, 17) 100% 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | Phase 6 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`, `p95 ≤ 16.7ms`) 및 4차 잔존 Minor 연속성 확인(`benchmark_mode=true` 41액터 보존 검증) |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~12.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 87개 · 미추적 647개 = 총 734건)

> 본 보고서(`docs/audit/audit_report_13.md`) 작성 직전 기준(`HEAD = 65052a4`). 직전 12차 감사(수정 84개 · 미추적 638개 = 722건) 대비 Phase 5 + Part A 구현 및 12차 보고서 발행으로 **수정 `+3`개(`game/data/expedition_ko.tres`, `game/data/monsters_ko.tres`, `game/scripts/monster_model.gd`) · 미추적 `+9`개(`docs/audit/audit_report_12.md`, `game/data/encounters.gd(.uid)`, `game/tests/phase5_encounters_test.gd(.uid)`, `tests/phase5_combat_ui.gd`, `art/review/v060_phase5_{named_pack,wave_ambush,boss_phase2}.png`)**가 추가되어 총 **734건**입니다(본 보고서 작성 후 735건 예상). 특히 **`game/scripts/slot_store.gd`**는 Phase 4 미커밋 변경분으로 `M` 표시되나 **Phase 5 기간 중 0줄 무변경(390줄 유지, Save Schema v5 보존)**을 확인했습니다.

- **수정 파일 (87개 — 12차 84개 + Phase 5 신규 수정 3개)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **프로젝트 설정 · 빌드 스크립트 (2)**: `game/project.godot`, `scripts/build.py` (공식 등록 QA 43→**45종**: `game/tests/phase5_encounters_test.gd`·`tests/phase5_combat_ui.gd` 추가, `+tests/benchmark_cancel.gd = 46종`)
  - **데이터 · 번역 (14 — 12차 대비 `+2`: `expedition_ko.tres`, `monsters_ko.tres`)**: `game/data/combat_moves.gd`, **`game/data/expedition_ko.tres`**, `game/data/hud_ko.tres`, `game/data/item_catalog.json`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, **`game/data/monsters_ko.tres`**, `game/data/potion_ko.tres`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`, `game/data/session_ko.tres`
  - **게임 런타임 소스 (29 — 12차 대비 `+1`: `monster_model.gd`)**:
    - `game/scripts/` (22): `area_map.gd`, `enemy.gd`, `equipment.gd`, `field_director.gd`, `guardian_poi.gd`, `hero_projectile.gd`, `hud.gd`, `hud_art.gd`, `hud_growth.gd`, `hud_potion.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, `main.gd`, `monster_attack.gd`, **`monster_model.gd`**, `player.gd`, `runtime_benchmark.gd`, `session.gd`, `slot_store.gd` *(Phase 5 무변경, 390줄·Schema v5 유지)*, `world.gd`
    - `game/scripts/world/` (7): `collision_surface.gd`, `field_layout.gd`, `fields.gd`, `height.gd`, `scenery_mesh.gd`, `terrain.gd`, `village.gd`
  - **테스트 (27)**:
    - `game/tests/` (18): `appraisal_test.gd`, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `equipment_test.gd`, `expansion_030_test.gd`, `expansion_session_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `potions_test.gd`, `progression_test.gd`, `quest_book_test.gd`, `save_guard_test.gd`, `session_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (9): `area_map.gd`, `field_services_input.gd`, `jobs_combat.gd`, `packaged_glyphs.gd`, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (10)**: `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, `game/assets/ui/glyphs/bow.svg`, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`, `game/assets/ui/glyphs/shield.svg`, `game/assets/ui/glyphs/skill_point.svg`, `game/assets/ui/glyphs/staff.svg`
  - *(수정 합계 검산: `5 + 2 + 14 + 29 + 27 + 10 = 87`)*
- **신규 미추적 파일 (647개 — 12차 638개 + Phase 5 신규 9개)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **과거 감사 보고서 (8 — `+1`: `audit_report_12.md`)**: `docs/audit/audit_report_5.md` ~ `docs/audit/audit_report_12.md`
  - **Phase 2~5 신규 런타임 · 테스트 (24 — `+5`)**:
    - 데이터 (6 — `+2`): `game/data/inn_rules.gd(.uid)`, `game/data/status_effects.gd(.uid)`, **`game/data/encounters.gd(.uid)`**
    - 런타임 스크립트 (8): `game/scripts/minimap.gd(.uid)`, `game/scripts/world/fog_of_war.gd(.uid)`, `game/scripts/world/village_interior.gd(.uid)`, `game/scripts/world/village_layout.gd(.uid)`
    - 테스트 (10 — `+3`): `game/tests/fog_of_war_test.gd(.uid)`, `game/tests/phase4_combat_test.gd(.uid)`, **`game/tests/phase5_encounters_test.gd(.uid)`**, `tests/minimap_fow.gd`, `tests/phase4_ui_input.gd`, **`tests/phase5_combat_ui.gd`**, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (16 — `+3`)**: Phase 1(3) + Phase 2(3) + Phase 3(3) + Phase 4(4) + **Phase 5(3)** (`art/review/v060_phase5_named_pack.png`, `art/review/v060_phase5_wave_ambush.png`, `art/review/v060_phase5_boss_phase2.png`)
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/*.blend` (31), `art/blender/village_assets_v060.py` + `art/blender/village/*.blend` (21)
  - **게임 3D/2D 에셋 (544)**: `game/assets/models/field/` (186), `game/assets/models/village/` (126), `game/assets/models/items/` (90: 신규 45 GLB + 45 `.import`), `game/assets/ui/items/` (90: 신규 45 PNG + 45 `.import`), `game/assets/ui/glyphs/` (52: 신규 26 SVG + 26 `.import`)
  - *(미추적 합계 검산: `1 + 8 + 24 + 16 + 54 + 544 = 647`; 총합 `87 + 647 = 734`)*
- **교차 점검한 무변경 핵심 파일 (세이브 · CI/CD · 배포 경계)**:
  - `game/scripts/slot_store.gd` *(Phase 5 diff 0줄, 390줄 유지)*, `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`

### 1.4 Cases Checked (Part A 6건 + `IMP-F049` 및 Phase 5 본 구현 전수 점검 케이스)

1. **Part A 아이템 정합(`IMP-F055`/`IMP-F056`/`IMP-F057` 갑옷) · Phase 5 보상·경제·루팅·소환/호위 (`p4-items` `#146` + `p4-verifier`)**:
   - **Part A 종결**: `IMP-F055`(`106` `artifact=true`/`112` `artifact=false`, R2 가중치/가격/출처 135도안 불일치 0), `IMP-F056`(`111`/`115`/`131` `effect_id` 교정 및 135도안 `view.effects.has(view.effect_id)` 단언), 연계 **`IMP-F049` 최종 `Resolved`**, `IMP-F057`(갑옷 `99`/`122` 명칭·방어 계수 `1.04`/`0.88`·G6 `15 > 13`) 확인.
   - **Phase 5 실측**: 네임드 18종 보상(`6×` 코인·`mini` XP·`grade_bonus=4`·100% 물약·`+2` 흔적), 웨이브 완주 보상(`4×` 코인·`2×` XP·`grade_bonus=2`·영수증 중복 차단), 48칸 바닥 FIFO, 차익거래 0건 정상. 반면 보스 2페이즈·네임드 18종 소환수 처치 시 풀 일반 보상·`normal_runs` 오염 무한 파밍 + 보스 호위 `field_id` 재입장 반복 수급(**`SEC-F015`**), 보스/네임드 사망 후 잔존 호위/소환수 영구 고아화(`MAX_EVENT_OVERFLOW=6` 잠식, **`DBG-F090`**) 및 `route.trace` 합산 가속·HP 바 우선순위 관찰(**`IMP-F065`**) 발굴.
2. **Part A 전투/테스트(`DBG-F087`/`IMP-F057` 보호막) · Phase 5 정예 6특성·네임드 18종·6보스 2페이즈·신규 예고 4종 (`p4-combat` `#149` + `p4-verifier`)**:
   - **Part A 종결**: `DBG-F087`(실 `scarab`+`GUARDS`+`10→4` 대조군, 적 `berserk` `Mark` `12→15`, `depart` 후 필드 `atk_elixir` `SAVE_FAILED` 롤백, `PHASE4_COMBAT 203/0`), `IMP-F057` 적 보호막(`cue.emit("impact")`, `spec.md:10` 일치) 확인.
   - **Phase 5 비회귀 & 결함**: 6보스 2페이즈 1회 전환·`DBG-F078` 빙결 시계 동기화·네임드 18종 데이터/`0.50s` 기절+`3.0s` 면역 정상. 반면 `snow_charger` `"double_charge"` 0-Mark 무공격 및 근접 네임드 5종 `reach=3.6m` 헛스윙(**`IMP-F058`**), `aegis` 개시 보호막 파괴 1프레임 이중 보호막(`51.5% HP`)·기절 중 `aegis`/`vanguard` 발동(**`DBG-F091`**), 회전 빔 수변 `2.27m` 절단 유령 피격(`4.50m`)·벽 관통 및 `track_hero` 벽 관통(**`DBG-F092`**), 보스/네임드 사망 후 150m 이탈 고아 호위·소환수 영구 미회수 및 후속 웨이브 무한 교착(**`DBG-F090`**), `vanguard` `AffixAura` 영구 누락(**`IMP-F060`**), `aegis` 원거리 저격 무응전·단독 팩 자기 어그로 누락(**`DBG-F094`**), 네임드 `kind="normal"` 부작용(`boss_damage`/`hook`/경직)·`_safe_summon_pos()` `is_safe` 누락(**`IMP-F061`**) 발굴.
3. **Part A 세션/문서(`DBG-F089`) · Phase 5 필드 디렉터·영수증 보안·Save v5·벤치마크·문서 (`p4-save-sec` `#148` + `p4-verifier`)**:
   - **Part A 종결**: `DBG-F089`(치유사 `heal(max_hp, false)` 중독 전회복 `100/100`, `use_consumable` `slot→item` 우선순위 통일 `emits=1`, `tasks/volume_up_060.md:355` 건수 정정) 확인.
   - **Phase 5 비회귀 & 결함**: `slot_store.gd` Phase 5 무변경(Save Schema v5 보존, `audit_regression_test.gd 134/0`), `record_wave_clear()`·네임드 `record_kill()` 중복 차단·롤백·`_drain_kills()` 부분 실패 재시도, 웨이브 48m 10s 이탈 정리, `runtime_benchmark.gd` `benchmark_mode=true` 41액터 보존 정상. 반면 소환수 `record_kill()` `normal_runs` 오염(**`SEC-F015`**), 보스 호위 `344.2m` 영구 고아화·다음 주기 호위 차단(**`DBG-F090`**), `trigger_named()`의 `MAX_EVENT_OVERFLOW=6` 및 `NAMED_MIN_ENTRY_DIST=28.0m` 동시 우회(**`IMP-F059`**), 웨이브 `headroom<=0` 예고 링 선삭제·네임드 56m 회수 쿨다운 누락/호위 분리·소환 안전구역 미검사·`_drain_kills`/`session` 가드 누락(**`DBG-F093`**), `BUILD_GUIDE.md:62` `43/44종` 잔존(**`IMP-F064`**) 발굴.
4. **Part A UI(`DBG-F088`) · Phase 5 HUD·지도/미니맵/POI·i18n·시각 캡처 3종 (`p4-ui-assets` `#147` + `p4-verifier`)**:
   - **Part A 종결**: `DBG-F088` 9조합×2상태×8방위 `cel∩(H,L,B,Q,M,S)==[]` (18/18), `poi∩(H,L,B,Q,M,S)==[]` (288/288), `1280×720` NW 수평 회피 `jumped_v=false` 확인(`PHASE4_UI_INPUT 129/0`).
   - **Phase 5 정적/시각 & 결함**: `STRAY_KO_IN_UI=0`, `AFFIX_*` 6/6·`NAMED_*` 18/18·`tr()` 15종·`S.t()` 104종 누락 0건, 라이브 보스 출현 축하 배너 재배치, 웨이브 배지 위치 패널 높이 불변, `mark_phase2()` 멱등, `area_map.gd` 네임드 라벨 겹침 0건 정상. 반면 `800×600` 여관 버프+`st=0` `_boss_box()` 위치 패널 중첩 `229~675 px²`(**`DBG-F095`**), 네임드 보스 바 제목 고정 폰트 `1280×720·150%` 7/18·`800×600` 18/18 절단(**`IMP-F062`**), 미니맵 네임드 적색 고정(`S.HOT`) 및 보스/네임드 보호막 5px 전고 덮어쓰기 저체력 HP 가림(**`IMP-F063`**) 발굴.
5. **공식 46종 QA · Windows 79-SVG 스모크 · 단독 `--benchmark` · 유휴 `FOG_BENCH` · 독립 프로브 · 테스트 품질 감사 (`p4-verifier`)**:
   - 공식 46/46 QA, Windows 79-SVG 격리 패키지 스모크, 단독 `--benchmark` 41액터, 유휴 단독 `FOG_BENCH`, `p5_probe.gd`(7/7 PASS) 및 4명 감사원 전 보고 항목 교차 실증(오탐 **0건**), Forward+ Vulkan 캡처 3종 직접 열람, 기존 테스트 비약화 및 신규 2종 테스트 사각지대 감사 완료.

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 46종 QA 게이트 | `python scripts/build.py --target windows --test` | **PASS (`rc=0`)** | 로그 `2,277`줄, **`STRICT_HITS=0`**(`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` 0건), 공식 등록 QA **45종** + `tests/benchmark_cancel.gd` (`paused=true actors=41 prior_samples=10`) = **46/46 PASS (`0 failures`)** *(1차 통합 실행 46/46 QA 직후 외부 `%TEMP%` 정리로 중단되어 아래 패키징·스모크를 격리 임시 경로로 즉시 완결 실행)* |
| Windows 배포 빌드 · 79-SVG 패키지 스모크 | `python scripts/build.py --target windows --output <TEMP> --smoke` | **PASS (`rc=0`)** | 소요 `50.041s`, 로그 `1,996`줄, **`STRICT_HITS=0`**, `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,818,717` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| 단독 `--benchmark` (41액터 보존) | `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` | **PASS (`rc=0`)** | `p4-verifier` 소요 `11.224s`, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**, `frames: 145`, `median_ms: 6.999`, `p95_ms: 11.825`, `p99_ms: 12.962` (`#148` 독립 `rc=0, min/max_actors=41, frames=146` 일치) |
| 유휴 단독 `FOG_BENCH` 실측 | `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | 소요 `0.378s`, `33 checks, 0 failures`, **`inc_median_ms=0.024`, `inc_p95_ms=0.028 (< 0.5ms)`, `full_median_ms=0.642`, `full_p95_ms=0.839 (< 2.0ms)`** (빌드 중 `inc_med=0.023/p95=0.030, full_med=0.661/p95=0.740`) |
| 교차 검증 독립 프로브 (`p4-verifier`) | Godot `4.7.2 --headless --fixed-fps 60` `p5_probe.gd` (`<TEMP>` 실행 후 삭제) | **PASS (`rc=0`)** | 소요 `8.544s`, `ok=7 fails=0`: Part A(`IMP-F055`/`056`/`057`/`DBG-F089`), `SUMMON_REWARD sum_coins=4`, `BOSS_DEATH_ORPHANS before=6 after_death=6 after_prune_far=6`, `DBG-F088` `P5_UI_9COMBO_OVERLAPS=0` 직접 실측 |
| 4개 도메인 독립 감사 (`#146`~`#149`) | Godot `4.7.2 --headless` 각 도메인 프로브 + 공식 스위트 단독 실행 + 정적 검사 + 캡처 3종 열람 | **PASS (`rc=0`)** | `#146`(경제/소환/호위), `#147`(UI 9조합/i18n/캡처 3종), `#148`(영수증/세이브 v5/디렉터/벤치마크/문서), `#149`(네임드 18종/6특성/6보스/예고 4종); `p4-verifier` 교차 검증 오탐 **0건** |
| Git 인벤토리 · 무오염 확인 | `git status --short`, `git rev-parse --short HEAD` | **PASS (`rc=0`)** | `HEAD=65052a4`, 수정 **87** · 미추적 **647** = 총 **734건**, `slot_store.gd` Phase 5 무변경(390줄), `dist/`·`docs/audit/audit_report_1..12.md` 무변경 확인 |

### 1.6 46종 공식 QA 스위트 및 Windows 79-SVG 패키지 스모크 전수 결과표 (12차 44종 vs 13차 46종 대비)

> 실행 환경: `scripts/build.py --target windows --test` (`2,277`줄, `STRICT_HITS=0`) + `--target windows --output <TEMP> --smoke` (`50.041s`, `1,996`줄, `STRICT_HITS=0`) · Godot `4.7.2.stable.official.ed1daf0bf` · **`rc=0`** · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0` · `FAIL: 0`.

| # | 테스트 / 검증 게이트 (`scripts/build.py:24-39` 실행 순) | 12차 결과 (`audit_report_12`) | 13차 Phase 5 결과 (`audit_report_13`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 / 0) | **PASS (1,536 / 0)** | Save Schema v5·세션 불변식 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (81 / 0) | **PASS (81 / 0)** | 21스킬·15랭크·4슬롯 무회귀 |
| 3 | `game/tests/potions_test.gd` | PASS (67 / 0) | **PASS (67 / 0)** | 소모품 6종·3단축슬롯 호환 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (1,087 / 0) | **PASS (1,087 / 0)** | 고유효과 12종·6세트·135도안 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (216 / 0) | **PASS (221 / 0)** | RNG 반복의뢰 건수 변동 정상 (`0 failures`) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 / 0) | **PASS (37 / 0)** | 감정·창고 격리(`SEC-F011`) 무회귀 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 5난이도·3프로필 타이틀 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 / 0) | **PASS (115 / 0)** | 구버전 v1→v5 이관 무회귀 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·장비 교체 회복 불변식 유지 |
| 10 | `game/tests/world_test.gd` | PASS (210,770 / 0) | **PASS (210,770 / 0)** | 수레마을·교량·필드 지형/충돌 무회귀 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 / 0) | **PASS (33 / 0)** | 빌드 중 `inc_med=0.023/p95=0.030, full_med=0.661/p95=0.740`; **유휴 단독(`0.378s`) `inc_med=0.024/p95=0.028 (<0.5ms), full_med=0.642/p95=0.839 (<2.0ms)`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (61 / 0) | **PASS (61 / 0)** | v2/v4→v5 보존 이관 무회귀 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (2,005 / 0) | **PASS (2,188 / 0)** | **`+183 checks`**: Part A `IMP-F055`(전 6지역 `artifact`·R2 가중치/가격)·`IMP-F056`(135도안 `effect_id` 키 일치)·`IMP-F057`(갑옷 `99`/`122` 위계) 회귀 강화 |
| 14 | `game/tests/content_030_test.gd` | PASS (459 / 0) | **PASS (459 / 0)** | 135도안 GLB/PNG 전수 확인 유지 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 / 0) | **PASS (2,124 / 0)** | 7소지역 스폰 밀도 무회귀 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 / 0) | **PASS (75 / 0)** | 동적 곡선 강·횡단 전투 유지 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 / 0) | **PASS (105 / 0)** | 전투·안전지대 경계 유지 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 / 0) | **PASS (102 / 0)** | 6지역 WASD 횡단 무회귀 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 / 0) | **PASS (94,154 / 0)** | 지형 LUT 동치 무회귀 |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 / 0) | **PASS (28 / 0)** | 곡선 수계 예고 기하 동치 유지 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 이동·전투·`interrupt_action()`·상태이상 무회귀 |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `MONSTER_TEST`: 적 수변·비관통·공격·`bypass_guard` 무회귀 |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav` 슬롯 잠금·원자 교체 유지 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (134 / 0) | **PASS (134 / 0)** | Save Schema v5 `SEC-F014`/`DBG-F086` 무회귀 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav.tmp` 재도전·전투 입력 유지 |
| 26 | `tests/mixed_groups.gd` | PASS (12 / 0) | **PASS (12 / 0)** | 전 6지역 혼합 무리 파트너 거리 유지 |
| 27 | `tests/forest_paths.gd` | PASS (0 fail) | **PASS (0 fail)** | 숲 양방향 왕복 주행 무회귀 |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0) | **PASS (67 clicks / 0)** | 4슬롯 성장 UI 실제 클릭 무회귀 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | 지도 필터·축척·실내 차트·네임드 마커 유지 |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 (`0 errors`) |
| 31 | `tests/ui_030.gd` | PASS (25 / 0, 24 clicks) | **PASS (25 / 0, 24 clicks)** | 135도안 아이콘·상점·HUD 계약 유지 |
| 32 | `tests/ui_workshop.gd` | PASS (73 / 0) | **PASS (73 / 0)** | 공방 UI 기본 (`WORKSHOP_UI`) 무회귀 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 / 0) | **PASS (13 / 0)** | 공방 UI 와이드 (`WORKSHOP_UI`) 무회귀 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 / 0) | **PASS (5 / 0)** | HUD 힌트 안정성 (`WORKSHOP_UI`) 무회귀 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 / 0) | **PASS (43 / 0)** | 공방 UI 검수 (`WORKSHOP_UI`) 무회귀 |
| 36 | `tests/field_services_input.gd` | PASS (29 / 0, 10 clicks) | **PASS (29 / 0, 10 clicks)** | 현장 웨이포인트(`SEC-F006`) E2E 무회귀 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투·상태이상 무회귀 |
| 38 | `tests/potion_input.gd` | PASS (20 / 0, 15 clicks) | **PASS (20 / 0, 15 clicks)** | 물약 입력·소비·단축키 무회귀 |
| 39 | `tests/expedition_layout.gd` | PASS (1,574 / 0) | **PASS (1,574 / 0)** | 원정 HUD·9칸 전투바·192px `ItemFilter` 무회귀 |
| 40 | `tests/minimap_fow.gd` | PASS (63 / 0) | **PASS (63 / 0)** | 미니맵·FoW·`KEY_N` 토글 무회귀 |
| 41 | `tests/village_interiors.gd` | PASS (343 / 0) | **PASS (343 / 0)** | 실내 8곳·`0.12s` 페이드·여관·창고 격리 무회귀 |
| 42 | `game/tests/phase4_combat_test.gd` | PASS (196 / 0) | **PASS (203 / 0)** | **`+7 checks`**: Part A `DBG-F087`(실 `scarab` 대조군·적 `berserk` `Mark`·필드 `atk_elixir` 롤백)·`IMP-F057`(보호막 `impact`)·`DBG-F089` 회귀 강화 |
| 43 | `tests/phase4_ui_input.gd` | PASS (116 / 0, 27 clicks) | **PASS (129 / 0, 27 clicks)** | **`+13 checks`**: Part A `DBG-F088` CHECK 125–129(`800×600` 보스전 회피·수평 회피 비점프) 회귀 강화 |
| 44 | `game/tests/phase5_encounters_test.gd` *(신규)* | — *(Phase 5 신규)* | **PASS (442 / 0)** | **주의: 회귀 사각지대 7개소** (`SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`, `IMP-F060` 미탐 — Section 1.7 참조) |
| 45 | `tests/phase5_combat_ui.gd` *(신규)* | — *(Phase 5 신규)* | **PASS (18 / 0)** | 헤드리스 `18/0` (Vulkan `--capture` `21/0`). **주의: 사각지대** (`DBG-F095` `inn_buff=""`만 검사, `IMP-F062`·`IMP-F063` 미검증) |
| 46 | `tests/benchmark_cancel.gd` | PASS (`rc=6`, 41액터 10샘플) | **PASS (`rc=6`, 41액터 10샘플)** | `paused=true actors=41 prior_samples=10` + 별도 단독 `--benchmark` **`rc=0`**, `assets_valid: true`, `min/max_actors: 41` |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 79 SVG) | **PASS (`rc=0`, 79 SVG)** | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,818,717` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `Packaged windows game started, created a mage via the title and continued it.` (`CLEANED_EXISTS=False`, `dist/` 무변경) |

### 1.7 테스트 품질 · 비약화 감사

- **기존 테스트 단언 약화**: **0건** — `item_expansion_test.gd`(`+183`), `phase4_combat_test.gd`(`+7`), `tests/phase4_ui_input.gd`(`+13`)를 포함한 기존 44종 전 스위트에서 기존 단언 강도가 유지되거나 Part A 시정에 맞춰 실질적으로 강화되었습니다.
- **신규 Phase 5 테스트 2종(`phase5_encounters_test.gd` `442/0`, `tests/phase5_combat_ui.gd` `18/0`)의 주요 회귀 사각지대 (8개소)**:
  1. **소환수 무보상·`normal_runs` 비오염 미검증 (`SEC-F015`)**: `game/tests/phase5_encounters_test.gd:443-445`가 소환수의 `MAX_EVENT_OVERFLOW = 6` 상한만 검사하고 소환수 처치 시 `record_kill()` 미호출·코인/XP/드롭/의뢰 0·`normal_runs` 무증가 및 보스 호위 재입장 중복 0을 검증하지 않음.
  2. **보스/네임드 사망 후 고아 호위·소환수 회수 및 후속 웨이브 교착 미검증 (`DBG-F090`)**: 보스/네임드 처치 후 `70~150m` 이탈·`_prune_events()` 시 `_live_event_count() == 0`, `boss_escorts.is_empty()`, 다음 주기 `spawn_boss_escorts() > 0`, 후속 웨이브 1파 스폰을 검증하지 않음.
  3. **`trigger_named()` 상한·입구 `28m` 안전 계약 미검증 (`IMP-F059`)**: 기존 이벤트 활성·입구 `20~32m` 경계에서 `trigger_named()` 호출 시 총 이벤트 액터 `<= 6` 및 `named_boss` 입구 거리 `>= 28.0m`를 검증하지 않음.
  4. **18종 네임드 실 시퀀스 0-Mark·사거리 헛스윙 미검증 (`IMP-F058`)**: `phase5_encounters_test.gd:51-157`이 18종 카탈로그·시각 노드 존재만 검사하고 `cast_index 0..2` 전 액션의 `_zones().size() > 0`과 `dist = reach - 0.1` 주 공격 `contains_point(hero)`를 검증하지 않음.
  5. **`aegis` 1프레임 이중 보호막·기절 중 특성 발동 미검증 (`DBG-F091`)**: 단일 프레임 특성 존재만 검사해 개시 보호막 파괴 직후 1프레임 재발동(`51.5% HP`)과 `stun` 중 `aegis`/`vanguard` 발동을 미탐.
  6. **수변/벽 회전 빔·`track_hero` 벽 관통 미검증 (`DBG-F092`)**: `phase5_encounters_test.gd:171-228`이 평지·무벽·무수변 환경에서만 예고 4종을 검사해 수변 135° 회전 유령 피격(`2.27m` vs `4.50m`)과 `layer 1` 벽 관통을 미탐.
  7. **`vanguard` `AffixAura` 누락 미검증 (`IMP-F060`)**: `phase5_encounters_test.gd:111`이 `EliteCrest`만 확인하고 6종 특성 전원 `AffixAura != null`을 검사하지 않음.
  8. **`800×600` 여관 버프 보스 바 중첩 미검증 (`DBG-F095`)**: `tests/phase5_combat_ui.gd:131`이 `inn_buff=""`·`ts=1.25`만 검사해 `inn_buff="stamina"` + `st=0` 조건의 `B∩L = 229~675 px²` 중첩을 미탐.

### 1.8 Forward+ Vulkan 시각 캡처 3종 교차 육안 검수 요약 (`#147` + `p4-verifier` 직접 열람)

| 캡처 경로 | 검수 대상 | Phase 5 교차 육안 검수 소견 및 연계 Finding |
| --- | --- | --- |
| `art/review/v060_phase5_named_pack.png` (`1280×720`) | 네임드 팩·보라색 HP 바·레벨 업 배너·미니맵 | `[네임드 · 광란의] 철송곳 이끼엄니` 보라색 HP 바 상단 노출, 하단 `레벨 11 · 레벨 업!` 배너 비중첩(`cel∩named_boss==0`), 분홍 오라·왕관 네임드 멧돼지+호위 무리·하단 토스트 정상. **결함**: 우측 미니맵 네임드 마커가 보라색(`#e2a8ff`)이 아닌 적색(`S.HOT`)으로 표시됨(**`IMP-F063`**). |
| `art/review/v060_phase5_wave_ambush.png` (`1280×720`) | 연속 습격 웨이브·위치 패널 배지·혼합 무리 | **PASS** — 우측 상단 위치 패널 `습격 1/3파` 배지·혼합 습격 무리·가시 예고·바닥 전리품·하단 토스트(`주의! 무리가 몰려옵니다 (1/3파)`) 클리핑 및 겹침 없음. |
| `art/review/v060_phase5_boss_phase2.png` (`1280×720`) | 6보스 2페이즈·보호막 게이지·도넛/회전 빔·호위 2체 | `수레등 고목왕 · 2단계` 상단 바·붉은 2페이즈 오라 링·도넛 안전 코어+회전 빔 예고·호위 2체·`필드보스 6m`/`귀환 표석 342m` POI·미니맵 보스 표시 정상. **결함**: 상단 보스 바 좌측 청록 보호막이 HP 바 전고(`5px`)를 덮어 저체력 구간 HP 가림 유발(**`IMP-F063`**). |

### 1.9 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (신규 `.uid`·309 GLB·135 PNG·79 SVG 로드 여부는 Godot 런타임 및 Windows 패키지 스모크로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제(`CLEANED_EXISTS=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 5 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 5 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 6 미구현 기능**: 최종 릴리스 성능 최적화·콜드 베이크 사전 구움(`DBG-F064`)·MultiMesh/GLB 최적화(`DBG-F054`)·`export_presets.cfg` `*.blend,*.blend1` 필터(`SEC-F007`)·최종 릴리스 문서 동기화.
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F036`)와 연계 추적 *(본 감사에서는 헤드리스 단독 `--benchmark` `rc=0, assets_valid=true, min/max_actors=41` 비회귀를 확인함)*.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 자연 플레이, OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 중 기존 프로젝트 소스·테스트·문서·설정·에셋을 일절 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `HOLD`** (`Repeated Failure Diagnosis`: **`Continue`**) — 직전 12차 감사(`docs/audit/audit_report_12.md`)의 Part A 선행 정리 6건(**`IMP-F055`**, **`IMP-F056`**, **`DBG-F087`**, **`DBG-F088`**, **`IMP-F057`**, **`DBG-F089`**)과 연계 **`IMP-F049`**가 **7/7 완전 `Resolved` 종결**되었고, Save Schema v5(`game/scripts/slot_store.gd`) 무변경·공식 **46/46 QA PASS**(`STRICT_HITS=0`)·Windows 79-SVG 패키지 스모크(`250,818,717` B, `79 loaded, 0 failures`)·단독 `--benchmark` 41액터(`rc=0`, `assets_valid: true`)·유휴 단독 `FOG_BENCH`(`inc_p95=0.028ms`, `full_p95=0.839ms`)·정적 i18n(`STRAY_KO_IN_UI=0`)도 모두 통과했습니다.
- 그러나 4개 도메인 독립 프로브와 `p4-verifier` 교차 실증(오탐 **0건**), Forward+ Vulkan 시각 캡처 3종 직접 육안 검수에서 Phase 5 본 구현의 경제/영수증 보안·디렉터 수명·전투/예고 공정성을 직접 차단하는 **P0 `Major` 6건**(**`SEC-F015`**, **`DBG-F090`**, **`IMP-F059`**, **`IMP-F058`**, **`DBG-F091`**, **`DBG-F092`**)과 **활성 Cross-Pass Conflicts 3건**(**`XPF-F017`**~**`XPF-F019`**), 그리고 **P1 권장 `Minor` 8건**(`IMP-F060`~`064`, `DBG-F093`~`095`) 및 **비차단 관찰 `Info` 1건**(`IMP-F065`)이 확인되어 **Phase 6 진입을 보류(`HOLD`)**합니다.
- 모든 차단 결함은 기획 모호성(`Needs Spec Clarification: 0건`)이나 전면 재설계 사유가 아니라 `field_director.gd`·`enemy.gd`·`monster_attack.gd`의 국소 구현 및 `phase5_encounters_test.gd`의 회귀 단언 공백에 명확히 국한되므로 `AI_AUDIT_DOC_STANDARD.md` §17 진단 결과 **`Continue`**로 판정합니다.

### 2.1 Part A 6건 + 연계 `IMP-F049` 종결 총괄표 (7/7 `Resolved`)

| # | Original Finding ID | Pass | 원 심각도 | 12차 상태 | 13차 Re-audit 상태 | 핵심 종결 근거 |
| ---: | --- | :---: | :---: | :---: | :---: | --- |
| A1 | **`IMP-F055`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `106` `artifact=true`(`w=1`, `34`/`75`), `112` `artifact=false`(`w=4`, `26`/`57`), 135도안 불일치 0, `item_expansion_test.gd:244-252` 통과 |
| A2 | **`IMP-F056`** *(Re-audit #1)* | Pass 1 | `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | `111`→`"stun_chance"`, `115`→`"poison_chance"`, `131`→`"burn_chance"`, `item_expansion_test.gd:62-64` 135도안 전수 단언 통과 |
| A3 | **`IMP-F049`** *(Re-audit #2 — 연계 종결)* | Pass 1 | `Minor` | `Partially Resolved` | **`Resolved`** *(완전 종결)* | 12차 6세트 2W/2M/2A·12/12 캡 달성에 이어 `IMP-F055`+`IMP-F056` 모두 해소되어 최종 종결 |
| A4 | **`DBG-F087`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | 실 `scarab`(`setup(0,0,"normal",3)`)·`GUARDS`·`10→4` 대조군, 적 `berserk` `Mark` `12→15`, `depart` 후 필드 `atk_elixir` `SAVE_FAILED` 롤백(`PHASE4_COMBAT 203/0`) |
| A5 | **`DBG-F088`** *(Re-audit #1)* | Pass 2 | `Minor` | `Needs Fix` *(Known)* | **`Resolved`** | 9조합×2상태×8방위 `P5_UI_9COMBO_OVERLAPS=0`(18/18 `cel`, 288/288 `poi`), NW 수평 회피 `jumped_v=false`(`PHASE4_UI_INPUT 129/0`) |
| A6 | **`IMP-F057`** *(Re-audit #1)* | Pass 1 | `Info` | `Verified` *(Obs)* | **`Resolved`** | 갑옷 `99`(`heavy`, G6 `15`) > `122`(`cloth`, G6 `13`) 정합 + 적 보호막 비우회 전량 흡수 `cue.emit("impact")`·`spec.md:10` 일치 |
| A7 | **`DBG-F089`** *(Re-audit #1)* | Pass 2 | `Info` | `Verified` *(Obs)* | **`Resolved`** | 유료 치유사 `heal(max_hp, false)` 중독 전회복(`100/100`), `use_consumable` `slot→item` 우선순위 통일(`emits=1`), `volume_up_060.md:355` 정정 |

### 2.2 Phase 5 신규 Findings 15건 + Cross-Pass Conflicts 3건 전수 요약표

| Pass / 구분 | Critical | Major | Minor | Info | 합계 | Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 (Implementation) | 0 | **2** | **5** | **1** | **8** | Major: `IMP-F058`, `IMP-F059` / Minor: `IMP-F060`~`064` / Info (`Verified` Obs): `IMP-F065` |
| Pass 2 (Debug) | 0 | **3** | **3** | 0 | **6** | Major: `DBG-F090`, `DBG-F091`, `DBG-F092` / Minor: `DBG-F093`~`095` |
| Pass 3 (Security & Packaging) | 0 | **1** | 0 | 0 | **1** | Major: `SEC-F015` |
| **Phase 5 신규 Individual 합계** | **0** | **6** | **8** | **1** | **15** | **`Needs Fix` 14 · `Verified` (Obs) 1 · `Needs Spec Clarification` 0 · 오탐 0** |
| **Cross-Pass Conflicts (별도)** | — | **3** | — | — | **3** | **`XPF-F017`**, **`XPF-F018`**, **`XPF-F019`** (전원 `Major`, 활성 `Hold`) |

### 2.3 Phase 5 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 46종 QA (`--test`)** | **46/46 PASS** (로그 `2,277`줄, **`STRICT_HITS=0`**) | 등록 45종 + `benchmark_cancel.gd` (`actors=41`): `PHASE5_ENCOUNTERS 442/0`, `PHASE5_COMBAT_UI 18/0`(Vulkan `21/0`), `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0`, `Item expansion 2,188/0` |
| **Windows 79-SVG 스모크** | **`rc=0`** (`50.041s`, 로그 `1,996`줄, **`STRICT_HITS=0`**) | `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,818,717` B**), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 |
| **단독 `--benchmark` (41액터)** | **`rc=0`**, **`assets_valid: true`**, **`min/max_actors: 41`** | `11.224s`, `frames: 145`, `median_ms: 6.999`, `p95_ms: 11.825`, `p99_ms: 12.962` (`#148` 독립 `frames: 146` 일치) |
| **유휴 단독 `FOG_BENCH`** | **`inc_p95_ms=0.028 (< 0.5ms)`**, **`full_p95_ms=0.839 (< 2.0ms)`** | 유휴 `0.378s`(`inc_med=0.024, full_med=0.642`, `33/0`); 빌드 중 `inc_med=0.023/p95=0.030, full_med=0.661/p95=0.740` |
| **독립 런타임 교차 프로브** | `p4-verifier` `p5_probe.gd` (`8.544s`, `ok=7 fails=0`) + 4명 도메인 감사원 전수 실측 | Part A 6/6+`IMP-F049` 종결, Phase 5 Major 6건·Minor 8건·Obs 1건 전수 교차 실증(**오탐 0건**) |
| **시각 캡처 3종 육안 검수** | `wave_ambush` **PASS**; `named_pack`·`boss_phase2` 세부 결함 2건 확인 | 미니맵 네임드 적색 점(`S.HOT`)·보스 바 보호막 전고 5px HP 덮임 → **`IMP-F063`** |
| **테스트 품질 · 비약화 감사** | 기존 44종 테스트 약화 **0건**; 신규 2종 회귀 사각지대 **8개소** 식별 | 사각지대 8개소로 인해 P0 Major 6건이 `442/0`·`18/0` PASS를 통과 → **`XPF-F017`~`XPF-F019`** |

---

## 3. Pass 1 — Implementation Review

Part A Pass 1 연계 항목 3건(`IMP-F055`, `IMP-F056`, `IMP-F057`)과 이에 연동된 11~12차 `Partially Resolved` 항목 **`IMP-F049`**까지 **4/4 완전 `Resolved` 종결**을 확인했습니다. 반면 Phase 5 본 구현에서는 **신규 Pass 1 Findings 8건**(**`Major` 2** [`IMP-F058`, `IMP-F059`], **`Minor` 5** [`IMP-F060`~`IMP-F064`], **`Info` 1** [`IMP-F065`, `Verified` Observation])이 확인되어 Section 3.2에 14개 필수 필드 완비 형식으로 기록합니다.

### 3.1 Part A Pass 1 Re-audit 추적표 (`IMP-F055`, `IMP-F056`, `IMP-F057` + 연계 `IMP-F049` — 4/4 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 · 심각도 | Re-audit 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`IMP-F055`** *(Re-audit #1)* | `item_catalog.json:2474,2634` `106`↔`112` `artifact` 플래그 미교체로 R2 드롭·가격·출처 3중 역전 · `Minor` | **`Resolved`** | `game/data/item_catalog.json:2474,2634`, `game/tests/item_expansion_test.gd:244-252` | `game/tests/item_expansion_test.gd` (**2,188/0**, `+183`), `#146`·`p4-verifier` `p5_probe.gd` 전수 검증 | `106` `"artifact": true`(기본 가중치 `1`, 상점 G0 `34`/행상 G1 `75`), `112` `"artifact": false`(기본 가중치 `4`, 상점 G0 `26`/행상 G1 `57`). 135도안 전수 풀↔카탈로그 `region`/`artifact` 불일치 **0건**, `item_expansion_test.gd:244-252` 6지역 전수·R2 위계 단언 통과 | 없음 | 없음 |
| **`IMP-F056`** *(Re-audit #1)* | `item_catalog.json:2612,2717,3146` 3종(`111`/`115`/`131`) `effect_id` 구값 잔존 및 테스트 공백 · `Minor` | **`Resolved`** | `game/data/item_catalog.json:2612,2717,3146`, `game/tests/item_expansion_test.gd:62-64` | `game/tests/item_expansion_test.gd` (**2,188/0**), `#146`·`p4-verifier` `p5_probe.gd` | `111`→`"stun_chance"`, `115`→`"poison_chance"`, `131`→`"burn_chance"` 교정. 135도안 전수 `effect_id`↔`effects` 키 불일치 **0건**, `item_expansion_test.gd:62-64` `view.effects.has(view.effect_id)` 실효 단언 통과 | 없음 | 없음 |
| **`IMP-F049`** *(Re-audit #2 — 최종 종결)* | 4/6 지역 세트 직업 적성 불일치 및 고유효과 3종 캡 도달 불가 *(12차 `Partially Resolved`)* · `Minor` | **`Resolved`** *(완전 종결)* | `IMP-F055`·`IMP-F056` 변경본 일체 (`game/data/item_catalog.json`, `game/tests/item_expansion_test.gd`) | `game/tests/item_expansion_test.gd` (**2,188/0**), `game/tests/equipment_test.gd` (**1,087/0**), `game/tests/phase4_combat_test.gd` (**203/0**) | 12차 달성분(6세트 2W/2M/2A 무페널티 + 12/12 `EFFECT_CAPS` 도달성) 무회귀 + 12차 잔여 메타데이터 회귀 2건(`IMP-F055`, `IMP-F056`) 모두 `Resolved` 확인되어 완전 종결 | 없음 | 없음 |
| **`IMP-F057`** *(Re-audit #1)* | 갑옷 `99`/`122` 명칭·방어 계수 vs `armor_class` 및 적 보호막 전량 흡수 피드백 · `Info` *(Obs)* | **`Resolved`** | `game/data/item_catalog.json:2296-2308,2909-2921`, `game/data/session_ko.tres:413-415,482-484`, `game/tests/item_expansion_test.gd:253-256`, `game/scripts/enemy.gd:915-920`, `spec.md:10`, `DESIGN_DECISIONS.md:56` | `game/tests/item_expansion_test.gd` (**2,188/0**), `game/tests/phase4_combat_test.gd` (**203/0**), `#146`·`#149`·`p4-verifier` 프로브 | ① `99`(`heavy`, `"신기루 비늘판갑"`, `defense=1.04`/`max_hp=1.10`, G6 방어 `15`/체력 `48`) > `122`(`cloth`, `"서리털 누비외투"`, `defense=0.88`/`max_hp=1.04`, G6 방어 `13`/체력 `48`) 정합·단언 통과. ② 비우회 적 보호막 전량 흡수 시 `cue.emit("impact")` 발행·`return 0`, `lifesteal`/`mana_on_hit`/상태이상 미발동(`IMP_F057_FULL_ABSORB deal_ok=false ecues=["impact"] e_hp=200 e_sh=40 h_hp=80 h_mp=10.0`), `spec.md:10` 100% 일치 | 보호막 원거리 저격 어그로/`mark_combat` 엣지는 별도 추적 | **`DBG-F094`** *(신규 `Minor`)* |

### 3.2 Phase 5 신규 Pass 1 Findings (8건: Major 2 · Minor 5 · Info 1 — `IMP-F058` ~ `IMP-F065`)

#### [IMP-F058] 네임드 `snow_charger` 주 공격 `"double_charge"` 미구현(0 Mark 무공격) 및 근접 네임드 5종 `reach=3.6m` 과팽창 허공 헛스윙

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `DBG-001`
- **Area**: 네임드 시퀀스 및 공격 사거리 설정(`game/scripts/enemy.gd:157,368,380,396-403,577-850`, `game/data/encounters.gd:36,37,42,47,52,55`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: ① 설산 네임드 `snow_charger`(`behavior="double_charge"`)가 `build_sequence()`의 `elif is_named:` 분기(`L396-403`)에서 `L410-411` `"double_charge" -> ["charge", "charge_short"]` 확장을 우회해 `begin("double_charge")`로 직접 전달함으로써 3주기 중 2회 주 공격이 0 Mark 무공격으로 파손된다. ② `setup_named()` `L157`의 `reach = maxf(float(row[5]), 3.6)` 일괄 팽창으로 인해 근접 사거리가 `2.30~3.30m`인 네임드 5종이 `3.15~3.45m`에서 접근을 멈추고 허공에 헛스윙한다.
- **Evidence**:
  - `game/scripts/enemy.gd:396-403`: `elif is_named:` 분기가 `L410-411`의 `"double_charge"` 매크로 치환을 건너뛰어 `begin()` `match`에 존재하지 않는 `"double_charge"`를 직접 전달.
  - `game/scripts/enemy.gd:157`: `reach = maxf(float(row[5]), 3.6)` 일괄 적용으로 `reach * 0.88 = 3.168m` 부근에서 접근 정지.
  - `#149`·`p4-verifier` 교차 독립 프로브 실측:
    - **`NAMED_BROKEN_ZERO_MARK_MOVES=["snow_charger:ci=0:act=double_charge(0_marks)", "snow_charger:ci=1:act=double_charge(0_marks)"]`**
    - **`NAMED_WHIFF_AT_3.15M`**: `forest_reaper`(`branch_shear` `3.00m`), `forest_bastion`(`log_guard` `2.30m`), `grave_reliquary`(`coffin_latch` `3.00m`), `swamp_maw`(`clam_snap` `2.80m`) 4종 전원 `3.15m` 적중 실패; **`DESERT_CITADEL_WHIFF_3.45M`**: `desert_citadel`(`sand_guard` `3.30m`) `3.45m` 적중 실패(총 5/18 네임드).
- **Expected**: 18종 네임드 전원의 시퀀스 모든 액션(`cast_index 0..2`)이 유효한 `Mark`를 생성해야 하며, 네임드가 접근을 정지하고 주 공격을 개시하는 `reach`가 주 공격 실사거리를 초과하지 않아야 한다.
- **Actual**: `snow_charger` 주 공격이 3주기 중 2회 0 Mark 허공 경직으로 무력화되고, 5/18 근접 네임드가 중거리(`3.15~3.45m`)에서 주 공격을 허공에 반복 헛스윙한다.
- **Impact**: 설산 네임드 1종의 주 패턴이 완전히 파손되며, 5종 근접 네임드가 원거리/창 상대 전투 AI에서 무력화되어 Phase 5 네임드 18종 전투 완성도를 직접 훼손한다.
- **Suggested Fix**: `build_sequence()`에서 `behavior` 확장 헬퍼(예: `"double_charge"` → `["charge", "charge_short"]`)를 공용화(또는 `begin()`에 `"double_charge"` 폴백 추가)하고, `setup_named()` `L157`의 무조건 `maxf(float(row[5]), 3.6)`를 제거해 `float(row[5])`를 유지(또는 `queued[0]`이 원거리/패턴 액션일 때만 `3.6m` 허용)한다.
- **Re-audit Method**: 18종 네임드 × `cast_index 0..2` 전 액션 `_zones().size() > 0` 및 `dist = reach - 0.1` 주 공격 `contains_point(hero) == true` 회귀 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-IMP-01`), `p4-verifier` 교차 확인. **`XPF-F018`** 연계.

#### [IMP-F059] `trigger_named()`의 `MAX_EVENT_OVERFLOW = 6` 액터 상한 및 `NAMED_MIN_ENTRY_DIST = 28.0m` 입구 안전 배제 계약 우회

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `DBG-001`
- **Area**: 필드 이벤트 디렉터 스폰 경계(`game/scripts/field_director.gd:396-401,447-464,579-607,642`, `game/data/encounters.gd:8,12`, `spec.md:9`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `spec.md:9`와 `encounters.gd:8,12`는 이벤트 초과 액터 상한 `MAX_EVENT_OVERFLOW = 6` 및 네임드 출현 입구 이격 `NAMED_MIN_ENTRY_DIST = 28.0m`를 계약하지만, `_live_event_count()`가 `named_boss`를 제외하고 `trigger_named()`/`spawn_boss_escorts()`가 상한 및 `28.0m` 앵커 거리를 검사하지 않아 두 계약이 동시에 우회된다.
- **Evidence**:
  - `game/scripts/field_director.gd:396-401`: `_live_event_count()`가 `event_enemies`만 집계하고 `named_boss`를 제외.
  - `game/scripts/field_director.gd:447-464,579-607`: `trigger_named()`와 `spawn_boss_escorts()`가 `MAX_EVENT_OVERFLOW`를 검사하지 않아 D3/D4 빈 필드에서도 `named(1)+호위(5)+소환(1)=7`체, 기존 이벤트 3체 시 `9`체 이상 초과.
  - `game/scripts/field_director.gd:588-593,642`: `_defeated()`(`L642`)가 **용사** 위치만 `>= 28m` 검사하고 `trigger_named()`(`L588-593`)는 `is_encounter_safe()`(`>= 18m`)만 검사해 네임드 앵커가 입구 `18~26m`에 생성.
  - `#148`·`p4-verifier` 교차 독립 프로브 실측:
    - **`OVERFLOW_NAMED ok=true pre_ev=3 post_ev=8 total_overflow=9(cap=6) hero_entry=32.0 named_entry=25.9(min=28.0)`**
    - **`NAMED_AT_20M spot_found=true spawned=true dist_from_entry=20.7(min=28.0)`**
- **Expected**: `named_boss`를 포함한 총 이벤트 초과 액터가 `MAX_EVENT_OVERFLOW = 6` 이하로 엄격 제한되고, `named_boss` 스폰 앵커는 항상 `world.entry_point()`로부터 `>= 28.0m`를 만족해야 한다.
- **Actual**: 이벤트 초과 액터가 `7~9+`체까지 누적(불지옥 40일반+보스+이벤트 = 50+체로 프레임 예산 위협)되고, 네임드 보스가 입구 `18~26m` 안전 경계 안쪽에 출현한다.
- **Impact**: `spec.md:9`의 액터 상한 및 입구 안전 배제 계약을 직접 위반하며 고난이도 프레임 드롭 및 입구 스폰킬 위험을 유발한다.
- **Suggested Fix**: `_live_event_count()`에 `named_boss`를 포함하고 `trigger_named()`/`spawn_boss_escorts()`가 `headroom = Encounters.MAX_EVENT_OVERFLOW - _live_event_count()`를 엄격 준수(`headroom < 1` 거부, 호위 `mini(escort_count, headroom - 1)`)하도록 수정한다. 아울러 `trigger_named()`와 네임드 스팟 탐색에 `_flat_dist(anchor, world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST`를 필수 조건으로 강제한다.
- **Re-audit Method**: 기존 이벤트 3체 + 입구 `32m` 용사 조건에서 `trigger_named()` 호출 시 총 이벤트 액터 `<= 6` 및 `named_boss` 입구 거리 `>= 28.0m`, 입구 `20m` 강제 호출 시 `false` 반환을 `game/tests/phase5_encounters_test.gd` 회귀 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#148` (`P5-SS-IMP-01`), `p4-verifier` 교차 확인. **`XPF-F017`** 연계.

#### [IMP-F060] `vanguard` 정예 특성 `AffixAura` 시각 링 영구 누락 (`monster_model.gd:195` ↔ `encounters.gd:30` 색상 충돌)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `TEST-001`
- **Area**: 정예 시각 마커(`game/scripts/monster_model.gd:175,195-196`, `game/data/encounters.gd:30`, `game/scripts/enemy.gd:188-189`, `game/tests/phase5_encounters_test.gd:111`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `encounters.gd:30`이 `vanguard` 특성 색상을 `"ffd37a"`로 지정했으나 `monster_model.gd:195`가 기본 인자와 같은 문자열(`if tint_hex != "ffd37a" and not tint_hex.is_empty():`)을 배제해 `vanguard` 정예만 `AffixAura` 시각 링이 영구 미생성되며, `phase5_encounters_test.gd:111`은 `EliteCrest`만 검사해 이를 미탐했다.
- **Evidence**:
  - `game/data/encounters.gd:30`: `vanguard` 색상 `"ffd37a"`.
  - `game/scripts/monster_model.gd:175,195-196`: `mark_elite(tint_hex: String = "ffd37a")`와 `if tint_hex != "ffd37a" and not tint_hex.is_empty():` 조건 충돌.
  - `#149`·`p4-verifier` 독립 프로브 실측: **`AFFIX_MISSING_AURA=["vanguard"]`** (타 5종 `aura=true`, `vanguard`만 `color=ffd37a aura=false`).
  - `game/tests/phase5_encounters_test.gd:111`: `EliteCrest` 존재만 확인.
- **Expected**: 정예 특성 6종 전원이 고유 색상의 `AffixAura` 링을 표시해 무특성 정예와 시각적으로 구분되어야 한다.
- **Actual**: `vanguard` 정예만 `AffixAura` 노드가 생성되지 않아 무특성 정예와 시각 구분이 불가능하다.
- **Impact**: 정예 6특성 중 `vanguard`(아군 가속 오라)의 전장 시각 시인성이 누락된다.
- **Suggested Fix**: `monster_model.gd:175`를 `mark_elite(tint_hex: String = "")`로 변경해 `if not tint_hex.is_empty():` 조건으로 통일하고, `enemy.gd:188`은 `not affix.is_empty()`일 때만 색상 헥스를 전달한다.
- **Re-audit Method**: 6종 정예 특성 전원 `visual.get_node_or_null("AffixAura") != null` 회귀 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-IMP-02`), `p4-verifier` 교차 확인. **`XPF-F018`** 연계.

#### [IMP-F061] 네임드 18종 `kind="normal"` 부작용(`boss_damage` +30% 미적용·`hook` 2.0m 끌림·매 타격 경직) 및 `_safe_summon_pos()` 안전지대 `is_safe` 누락

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `IMP-004`
- **Area**: 네임드 중급보스 피격/제어 및 소환 위치 계산(`game/scripts/enemy.gd:144,554-558,942,973`, `game/scripts/player.gd:1045`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 네임드 필드 중급보스 18종이 `kind="normal"`을 공유해 `boss_damage` 고유효과(+30%) 대상에서 제외되고 일반 몹처럼 `hook`에 `2.0m` 끌리며 매 타격 `Hit` 경직(`0.18s`)에 걸린다. 또한 `_safe_summon_pos()`가 `is_safe(p)` 검사를 누락해 안전지대 경계 안쪽 좌표를 반환할 수 있다.
- **Evidence**:
  - `game/scripts/player.gd:1045`: `kind in ["mini", "boss"]`만 검사해 `is_named` 제외.
  - `game/scripts/enemy.gd:144,942,973`: `kind == "normal"` 기준으로 `hook` 강제 이동 및 `hurt_pose = 0.18` 경직 적용.
  - `game/scripts/enemy.gd:554-558`: `_safe_summon_pos()`가 `is_safe(p)` 검사 누락(`place_pillar()` `L864`와 불일치).
  - `#149`·`p4-verifier` 독립 프로브 실측: **`NAMED_VS_MINI_INTERACTION named_dmg=20(boss_dmg_applied=false) mini_dmg=26 named_hurt_pose=0.18 mini_hurt_pose=0.00`**, **`NAMED_HOOK_PULL pulled_dist=2.00`**, **`SAFE_SUMMON_IN_SAFE_ZONE is_safe=true dist_to_safe=2.30`**.
- **Expected**: 네임드 필드 중급보스는 `mini`와 동일하게 `boss_damage` 보너스 대상이며 `hook` 강제 끌림·일반 타격 경직에 면역이어야 하고, `_safe_summon_pos()`는 입구 안전지대(`is_safe`) 내부 좌표를 반환하지 않아야 한다.
- **Actual**: 네임드가 `boss_damage`를 무시하고 갈퀴에 `2.0m` 끌리며 매 타격 경직되고, `_safe_summon_pos()`가 안전지대 내부 좌표를 허용한다.
- **Impact**: 보스 특화 장비 시너지가 네임드 중급보스에 미작동하고 갈퀴/평타 경직으로 네임드 전투 긴장감이 훼손되며 안전지대 경계 소환 누수가 가능하다.
- **Suggested Fix**: `game/scripts/player.gd:1045`에 `or bool(enemy.get("is_named"))`를 추가하고, `game/scripts/enemy.gd:942,973`에 `and not is_named`, `game/scripts/enemy.gd:556`에 `or is_safe(p)` 가드를 추가한다.
- **Re-audit Method**: 네임드 대상 `boss_damage` +30% 적용·`hook` `pulled_dist == 0`·`hurt_pose == 0` 및 `_safe_summon_pos()` `not is_safe(res)` 회귀 단언을 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-IMP-03`), `p4-verifier` 교차 확인. **`XPF-F018`** 연계.

#### [IMP-F062] `hud_art.gd:315-320` 네임드 보스 상단 바 제목 고정 폰트로 인한 `1280×720·150%` 및 `800×600` 7~18/18종 이름 말줄임 절단

- **Pass**: Implementation
- **Pattern**: `UI-002`
- **Area**: 보스/네임드 상단 HUD 제목 렌더링(`game/scripts/hud_art.gd:315-320`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `hud_art.gd:320`이 네임드 제목 `"[네임드 · %s] %s"`(최대 21자)를 동적 폰트 축소 없이 고정 `16 * text_scale`로 렌더링해 `1280×720·150%` 접근성 배율에서 `7/18`종, `800×600·125%/150%`에서는 `18/18`종 전원의 고유 이름이 말줄임(`…`)으로 절단된다.
- **Evidence**:
  - `game/scripts/hud_art.gd:315-320`: `_fit_font_px()` 미적용, 고정 `16 * text_scale` 출력.
  - `#147`·`p4-verifier` 18종 네임드 × 9조합(`title_font`, 가용 폭 `width - 14`) 전수 폭 실측:
    - `800×600 ts=1.00` (`256px`): 네임드 **5/18 절단** (최대 `257px` `'[네임드 · 철벽의] 천년껍질 고목달팽이'`).
    - `800×600 ts=1.25` (`256px`): 네임드 **18/18 절단** (최대 `321px`).
    - `800×600 ts=1.50` (`256px`): 네임드 **18/18 절단** (최대 `384px`, 고유 이름 절반 이상 소실).
    - `1280×720 ts=1.50` (`357px`): 네임드 **7/18 절단** (최대 `384px`).
    - *(6종 2페이즈 보스 전 9조합 0/6 무절단; `1920×1080` 전 배율 0/18 무절단.)*
- **Expected**: 9칸 전투바(`hud_art.gd` `_fit_font_px`)와 동일하게 보스/네임드 바 제목도 가용 폭에 맞춰 폰트를 동적 축소해 `1280×720·150%` 및 `800×600`에서도 고유 이름 식별이 유지되어야 한다.
- **Actual**: `[네임드 · 특성]` 접두사가 폭 대부분을 차지해 고배율(`150%`)·저해상도(`800×600`)에서 네임드 고유 이름이 잘린다.
- **Impact**: 접근성 고배율 또는 `800×600` 환경에서 네임드 보스의 이름 가독성이 크게 떨어진다.
- **Suggested Fix**: `game/scripts/hud_art.gd:320`에 `title_font` 기준 동적 폰트 피팅(`roundi(16 * text_scale)`→`11px`, `get_string_size(title) <= width - 14`)을 적용하고 필요 시 하강 배치된 좁은 `_boss_box` 폭을 소폭 확장한다.
- **Re-audit Method**: 18종 네임드 × 9조합에서 `1280×720·150%` `0/18` 절단 및 `800×600` 고유 이름 가독성 회복을 회귀 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#147` (`P5-UI-IMP-01`), `p4-verifier` 교차 확인.

#### [IMP-F063] 미니맵 네임드 마커 색상 미분리(`S.HOT` 적색 고정) 및 보스/네임드 보호막 게이지 전고(`5px`) 덮어쓰기 저체력 HP 가림

- **Pass**: Implementation
- **Pattern**: `UI-001`, `IMP-004`
- **Area**: 미니맵 목표 마커(`game/scripts/minimap.gd:26-27,82-91,185-190`), 보스/네임드 HP·보호막 바(`game/scripts/hud_art.gd:325-329`), 시각 캡처(`art/review/v060_phase5_named_pack.png`, `art/review/v060_phase5_boss_phase2.png`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 5 신규 시각 신호 두 곳에서 색상·레이어 규약이 불일치한다. ① `minimap.gd`가 `_guardian_is_named`를 구분하지 않아 네임드를 보스와 동일한 적색(`S.HOT`)으로 그려 HUD 바·전체 지도·POI의 보라색(`#e2a8ff`) 규약과 어긋난다. ② `hud_art.gd:325-329`가 보호막을 플레이어(`hud_art.gd:183` 상단 띠)와 달리 HP 바 전체 높이(`5px`, `alpha=0.90`)로 덮어 그려 저체력 구간 HP를 완전히 은폐한다.
- **Evidence**:
  - `game/scripts/minimap.gd:86-89,189`: `named_boss` 분기에서 `_has_guardian = true`만 설정하고 `_draw()`에서 무조건 `S.HOT` 적색 점 렌더링 — `art/review/v060_phase5_named_pack.png` 우측 미니맵 적색 점 육안 확인.
  - `game/scripts/hud_art.gd:325-329`: HP(`h=5`)와 보호막(`h=5`, `Color("#6ed0d8", 0.90)`)이 동일 사각형에 중첩되어 `aegis` 네임드(`28%`)·2페이즈 보스(`14%`)에서 `hp <= shield` 시 HP 완전 은폐 — `art/review/v060_phase5_boss_phase2.png` 좌측 `14%` 적색 HP 덮임 육안 확인.
- **Expected**: ① 미니맵 네임드 마커가 전체 지도·POI·HUD 바와 동일하게 보라색(`#e2a8ff`)으로 표시되어야 한다. ② 보스/네임드 보호막이 플레이어 HUD(`hud_art.gd:183`)와 일관된 상단 얇은 띠로 분리되어 저체력 HP와 보호막을 동시에 판독할 수 있어야 한다.
- **Actual**: 미니맵에서 네임드와 보스가 동일 적색으로 혼동되고, 저체력 보호막 보스/네임드의 실제 잔여 HP를 게이지로 확인할 수 없다.
- **Impact**: 미니맵 목표 식별성과 `aegis` 네임드·2페이즈 보스 마무리 타이밍 판독력이 저하된다.
- **Suggested Fix**: ① `game/scripts/minimap.gd`에 `var _guardian_is_named := false`를 추가해 `named_boss` 분기에서 `true`로 설정하고 `L189` 색상을 `Color("#e2a8ff") if _guardian_is_named else S.HOT`로 분기한다. ② `game/scripts/hud_art.gd:325-329`의 바 높이를 `6px`로 늘리고 보호막을 상단 `2.5px` 띠(플레이어 `hud_art.gd:183` 규약 통일)로 분리한다.
- **Re-audit Method**: 네임드 활성 시 `minimap._guardian_is_named == true`·`#e2a8ff` 렌더링, `hp=10% + shield=28%` 이중 가시성 및 `art/review/v060_phase5_{named_pack,boss_phase2}.png` 재캡처 육안 검수로 확인한다.
- **Owner**: Coder
- **Notes**: `#147` (`P5-UI-IMP-02`), `p4-verifier` 캡처 직접 육안 교차 확인.

#### [IMP-F064] `BUILD_GUIDE.md:62` 통합 QA 게이트 수량 Phase 5 미동기화 (`43/44종` 잔존 vs 실제 `45/46종`)

- **Pass**: Implementation
- **Pattern**: `IMP-004`
- **Area**: 빌드/QA 운영 문서(`BUILD_GUIDE.md:62`; 대조: `scripts/build.py:24-39`, `IMPLEMENTATION_SUMMARY.md:49,60`, `spec.md:5`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 5에서 `game/tests/phase5_encounters_test.gd`와 `tests/phase5_combat_ui.gd` 2종이 `scripts/build.py:24-39` `QA` 배열에 추가되어 공식 등록 QA가 **45종**(`+ benchmark_cancel.gd` = **총 46종**)이 되었으나 `BUILD_GUIDE.md:62`가 Phase 4 구 수치(`43종`/`총 44종`)를 유지하고 있다.
- **Evidence**:
  - `BUILD_GUIDE.md:62`: `공식 등록 QA 43종(... game/tests/phase4_combat_test.gd, tests/phase4_ui_input.gd ...)과 tests/benchmark_cancel.gd를 포함해 총 44종을 일괄 실행한다.`
  - `scripts/build.py:24-39`: `QA` 배열 45개(`phase5_encounters_test.gd`, `phase5_combat_ui.gd` 포함) + `tests/benchmark_cancel.gd` = 46종.
  - 부수 참고: `spec.md:5`에 `"Schema v4→v5 사전 설계"` 표현이 잔존하고, `IMPLEMENTATION_SUMMARY.md:49` 구 Phase 4 행의 `PHASE4_UI_INPUT 123/0`에 헤드리스 `116/0` 구분 병기가 누락됨(`#148`, `p4-verifier` 직접 확인).
- **Expected**: `BUILD_GUIDE.md:62`가 현재 공식 QA 게이트(`45종` + `benchmark_cancel.gd` = `총 46종`, Phase 5 2종 포함)와 1:1 일치해야 한다(`AGENTS.md` §6.5).
- **Actual**: `BUILD_GUIDE.md:62`에 구 Phase 4 수량(`43종`/`44종`)이 그대로 남아 있다.
- **Impact**: 운영자 및 Re-audit 검증 시 공식 QA 게이트 통과 기준 수량에 혼선을 유발한다.
- **Suggested Fix**: `BUILD_GUIDE.md:62`를 공식 등록 QA **45종**(`game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd` 포함)·총 **46종**으로 갱신하고, 부수로 `spec.md:5` 문구 정비 및 `IMPLEMENTATION_SUMMARY.md:49` 헤드리스/Vulkan 건수 병기를 정렬한다.
- **Re-audit Method**: `BUILD_GUIDE.md:62` 기재 수량과 `scripts/build.py:24-39` `QA` 길이(`45`)+`1`(`46`) 1:1 일치 여부를 대조 확인한다.
- **Owner**: Coder
- **Notes**: `#148` (`P5-SS-DOC-01`), `p4-verifier` 직접 대조 확인.

#### [IMP-F065] 네임드 팩/3파 웨이브의 `route.trace` 합산 가속 및 `boss`↔`named_boss` 동시 활성 시 HP 바 우선순위 관찰

- **Pass**: Implementation
- **Pattern**: `IMP-004`
- **Area**: 필드 디렉터 목표 표시 및 흔적 누적(`game/scripts/field_director.gd:759-781`, `game/scripts/session.gd:432-436`)
- **Severity**: `Info`
- **Status**: `Verified` *(Observation — 비차단 참고)*
- **Summary**: D2–D4 3파 웨이브(최대 12체 = `+12` 흔적) 및 네임드 팩(`+2` + 호위 `3~5`체 = `+5..+7` 흔적)이 사냥 중 `route.trace`를 빠르게 `12`에 도달시켜 네임드·웨이브 진행 중 2초 뒤 중간보스가 동시 등장할 수 있으며, 이때 `guardian_info()`(`L760`)가 `boss`를 우선 반환해 생존 중인 `named_boss` HP 바를 일시 가린다.
- **Evidence**:
  - `game/scripts/session.gd:432-436`: 네임드 본체 `+2`, 비호위 이벤트 적(웨이브·네임드 호위) 각 `+1` 흔적 누적(`spec.md:9` 위반 아님).
  - `game/scripts/field_director.gd:759-781`: `guardian_info()`가 `is_instance_valid(boss)`를 `is_instance_valid(named_boss)`보다 먼저 반환.
  - `#146` `PROBE3` 실측: `trace=10->0, phase=hunt->mini` 전환으로 네임드 진행 중 2초 뒤 중간보스 동시 출현 시 상단 바가 중간보스로 교체됨 확인.
- **Expected**: 현행 `spec.md:9` 계약(`boss > named_boss` 우선순위 및 보스전 호위 외 사냥 흔적 누적)에 위배되지는 않으나, 동시 교전 시 플레이어가 네임드 잔여 HP를 인지할 수 있도록 향후 밸런스/UX 폴리시 시 고려할 수 있다.
- **Actual**: 네임드·3파 웨이브 도중 중간보스가 출현하면 중간보스 처치 전까지 상단 HP 바가 `named_boss` 대신 `boss`를 표시한다.
- **Impact**: 계약 위반이나 기능 결함은 없는 비차단 UX 관찰 사항이다.
- **Suggested Fix**: 필수 수정 사항은 아니며, 향후 UX 폴리시 시 근접 타깃 우선 표시 또는 2단 보조 미니 바 검토를 참고한다.
- **Re-audit Method**: 비차단 Observation으로 별도 차단 게이트 없음(향후 UI/밸런스 조정 시 참고).
- **Owner**: Coder
- **Notes**: `#146` (`P5-ITEMS-OBS-01`), `p4-verifier` 교차 확인. Section 8.2 Observation 등재.

---

## 4. Pass 2 — Debug Review

Part A Pass 2 연계 항목 3건(`DBG-F087`, `DBG-F088`, `DBG-F089`)은 **3/3 완전 `Resolved`**로 교차 검증되었습니다. 반면 Phase 5 본 구현에서는 보스/네임드 사망 후 고아 호위·소환수 영구 미회수에 의한 웨이브 교착(**`DBG-F090`**), `aegis` 1프레임 이중 보호막 및 기절 중 특성 발동(**`DBG-F091`**), 회전 빔 수변 유령 피격·벽 관통 및 `track_hero` 벽 관통(**`DBG-F092`**) 등 **신규 Pass 2 Findings 6건**(**`Major` 3** · **`Minor` 3**)이 실증되었습니다.

### 4.1 Part A Pass 2 Re-audit 추적표 (`DBG-F087`, `DBG-F088`, `DBG-F089` — 3/3 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 · 심각도 | Re-audit 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`DBG-F087`** *(Re-audit #1)* | `phase4_combat_test.gd` `lizard` 픽스처 오기·`berserk` 단언 누락·`atk_elixir` 롤백 `depart` 이전 실행 · `Minor` | **`Resolved`** | `game/tests/phase4_combat_test.gd:212-220,273-288,305-347` | `game/tests/phase4_combat_test.gd` (**203/0**, `+7`), `#149`·`p4-verifier` 교차 확인 | 실 `scarab`(`setup(0,0,"normal",3)`, `behavior in Enemy.GUARDS`) + `bypass_guard=false` `10→4` 대조군 + DoT `5`/반사 `7`, 적 `berserk` `Mark` `12→15`(`1.25×`), `depart` 후 필드 `atk_elixir` `SAVE_FAILED` 롤백(`last_error == SAVE_FAILED` 단언) 완비 및 통과 | 없음 | 없음 |
| **`DBG-F088`** *(Re-audit #1)* | `800×600` 활성 보스전 `boss_rect` 회피 누락 + `guardian_poi.gd:81` stale `box` 버그 · `Minor` | **`Resolved`** | `game/scripts/hud_art.gd:284-300`, `game/scripts/hud.gd:765-767,792-835`, `game/scripts/guardian_poi.gd:55-131` | `tests/phase4_ui_input.gd` (**129/0**, `+13`, CHECK 125–129), `tests/phase5_combat_ui.gd` (**18/0**), `#147`·`p4-verifier` `p5_probe.gd` 9조합×2상태×8방위 프로브 | `hud_art.boss_rect(frame)` 반영 및 수평 회피 후 `box` 재계산 완료. 9조합×`{st=0,st=9}`×8방위 실측: **`P5_UI_9COMBO_OVERLAPS=0`** (`cel∩(H,L,B,Q,M,S)==[]` 18/18 OOB 0, `poi∩(H,L,B,Q,M,S)==[]` 288/288), `1280×720` NW 수평 회피 `raw_y=210.7 == actual_y=210.7`(`jumped_v=false`) | `800×600` 여관 버프+`st=0` 조건의 `B∩L`은 별도 분리 | **`DBG-F095`** *(신규 `Minor`)* |
| **`DBG-F089`** *(Re-audit #1)* | 중독 중 유료 치유사 회복·`use_consumable` 인자 우선순위 비대칭·`volume_up_060.md:355` 건수 표기 차 · `Info` *(Obs)* | **`Resolved`** | `game/scripts/session.gd:827-843,1023`, `game/scripts/main.gd:536-545`, `tasks/volume_up_060.md:355` | `game/tests/phase4_combat_test.gd` (**203/0**), `#148`·`p4-verifier` `p5_probe.gd` 프로브 | ① 야영지 유료 치유사 `hero.heal(hero.max_hp, false)` 중독 상태 전회복(`DBG_F089_HEAL ok=true hp=100(exp=100)`). ② `use_consumable` 인자 우선순위 `slot→item` 양측 통일(`{"slot": 2, "item": "mp_potion"}` → `route=-1 trans=true hud_trans=true emits=1`). ③ `tasks/volume_up_060.md:355` `PHASE4_UI_INPUT` 헤드리스 `116/0` / Vulkan `123/0`, `Quest book 216/0` 정정 확인 | 없음 | 없음 |

### 4.2 Phase 5 신규 Pass 2 Findings (6건: Major 3 · Minor 3 — `DBG-F090` ~ `DBG-F095`)

#### [DBG-F090] 보스·네임드 사망 시 잔존 `boss_escorts`·소환수 미정리 및 `is_boss_escort=true` 영구 미회수로 `MAX_EVENT_OVERFLOW=6` 고갈·후속 웨이브 무한 교착·다음 주기 호위 차단

- **Pass**: Debug
- **Pattern**: `DBG-001`, `IMP-001`
- **Area**: 필드 디렉터 소환/호위 수명 및 회수 파이프라인(`game/scripts/field_director.gd:403-419,435-445,447-464,556-560,613-617`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_on_summon_requested()`(`L445`)가 보스·네임드 모든 소환수에 `is_escort=true`를 부여하고 `boss`/`named_boss` 사망(`L613-617`) 시 소속 호위·소환수를 정리하지 않으며, `_prune_events()`(`L409-410`)가 `is_boss_escort == true` 개체를 `56m` 이탈 회수에서 영구 제외해 `MAX_EVENT_OVERFLOW=6`이 영구 고갈되고 후속 웨이브 무한 교착(`current=0`)과 다음 보스 주기 호위 차단이 발생한다.
- **Evidence**:
  - `game/scripts/field_director.gd:409-410`: `is_escort_actor == true` 개체는 보스/네임드가 사망하고 맵 끝까지 이탈해도 회수 대상에서 영구 제외.
  - `game/scripts/field_director.gd:445,448,613-617`: 소환수 `is_escort=true` 부여, `boss`/`named_boss` 사망 시 호위·소환수 미정리, `if not boss_escorts.is_empty(): return 0`으로 다음 주기 호위 차단.
  - **4자 교차 독립 프로브 실측**:
    - `p4-verifier` `p5_probe.gd`: **`BOSS_DEATH_ORPHANS before=6 after_death=6 after_prune_far=6`**
    - `#149`: **`BOSS_DEATH_OVERFLOW_DEADLOCK pre_live=6 pre_escorts=2 post_kill_live=6 post_prune_150m_live=6 wave_started=true wave_current_after_20s=0`** + **`NAMED_DEATH_150M_PRUNE cnt_pre=5 cnt_post=1 rem_is_boss_escort=[true]`**
    - `#148`: **`BOSS_ESCORT_ORPHAN live_pre=3 live_post_prune=3 escorts_post_prune=2 dist=344.2 next_cycle_spawn=0`**
    - `#146`: **`live_after_boss_death_70m_prune=1`**, **`named_summon_orphans_after_70m_prune=1`**
- **Expected**: 보스·네임드 사망 시 소속 소환수가 즉시 정리되고 잔존 보스 호위는 원거리 이탈 시 정상 회수(또는 즉시 퇴장)되어 `_live_event_count()`와 `boss_escorts`가 회복되고 다음 보스 주기 호위 및 후속 웨이브가 정상 동작해야 한다.
- **Actual**: 보스/네임드 사망 후 남은 호위·소환수가 `150~344m` 이탈 후에도 영구 잔존해 `MAX_EVENT_OVERFLOW=6` 슬롯을 잠식·고갈시키며, 후속 웨이브가 1파도 소환하지 못한 채 영구 교착(`current=0`)되거나 다음 주기 보스 호위가 영구 차단(`next_cycle_spawn=0`)된다.
- **Impact**: 장기 원정에서 Phase 5 핵심 이벤트(웨이브 습격·보스 호위·소환)가 영구 교착·마비된다.
- **Suggested Fix**: 소환수에 `is_summon=true, is_escort=false`를 분리 부여하고, `boss`/`named_boss` 사망(`field_director.gd:613-617`) 시 소속 `pack_id` 소환수를 즉시 정리하며 잔존 `boss_escorts`의 `is_boss_escort=false` 해제(또는 즉시 퇴장)를 수행한다. 아울러 `_prune_events()`에서 `not is_instance_valid(boss)`인 고아 호위를 정상 `56m` 회수하고 `boss_escorts` 배열을 정리한다.
- **Re-audit Method**: 보스+호위 2+소환 4 상태에서 보스 처치 후 `150m` 이탈·`_prune_events()` 실행 시 `_live_event_count() == 0`, `boss_escorts.is_empty() == true`, 다음 주기 `spawn_boss_escorts() > 0`, 후속 웨이브 1파 정상 스폰 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `p4-verifier` + `#146` (`P5-ITEMS-IMP-02`) + `#148` (`P5-SS-DBG-01`) + `#149` (`P5-COMBAT-DBG-03`) 4자 교차 실증. **`XPF-F017`** 연계.

#### [DBG-F091] `aegis` 정예/네임드 개시 보호막 파괴 1프레임 만에 이중 보호막(`51.5% HP`) 재발동 및 기절(`stun`) 중 `aegis`/`vanguard` 특성 발동

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 정예/네임드 특성 물리 루프(`game/scripts/enemy.gd:73,190-191,243-253,265`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_ready()`(`L190-191`)가 `aegis` 개시 보호막(`28% max_hp`) 부여 시 `affix_timer`를 `0.0`으로 방치해 보호막 파괴 직후 단 1프레임(`1/60s`) 만에 `24%` 보호막이 재발동(연속 `51.5% HP`)되며, `L243-253` 특성 발동 체크가 `L265` 기절 가드 이전에 실행되어 기절(`stun`) 중에도 `aegis` 보호막과 `vanguard` 아군 가속이 발동한다.
- **Evidence**:
  - `game/scripts/enemy.gd:190-191`: `aegis` 개시 보호막 부여 시 `affix_timer` 미설정(`0.0` 잔존).
  - `game/scripts/enemy.gd:243-253` ↔ `L265`: `StatusEffects.is_stunned(statuses)` 가드 이전에 `aegis`/`vanguard` 발동 코드 위치.
  - `#149`·`p4-verifier` 교차 독립 프로브 실측:
    - **`AEGIS_DOUBLE_SHIELD max_hp=68 open_sh=19 open_timer=0.00 after_break_sh=0 after_1frame_sh=16 timer_after=14.00 total_shield_pct=51.5%`**
    - **`AEGIS_WHILE_STUNNED stunned=true refreshed_shield=16`**
    - **`VANGUARD_WHILE_STUNNED stunned=true ally_haste=2.60`**
- **Expected**: `aegis` 개시 보호막 부여 시 `14.0s` 재사용 대기가 함께 시작되어 파괴 후 명확한 공백이 있어야 하며, 기절(`stun`) 중에는 `aegis` 재시전과 `vanguard` 가속 오라가 발동하지 않아야 한다.
- **Actual**: 모든 `aegis` 정예 및 6개 지역 `aegis` 네임드(6/18종)가 전투 개시 시 사실상 `51.5% HP` 연속 이중 보호막을 가지며, 기절 중에도 보호막과 아군 가속 버프를 시전한다.
- **Impact**: `aegis` 정예 및 6/18종 네임드의 전투 체감 체력이 의도 대비 과도하게 폭증하고, 기절 CC의 행동 차단 계약이 훼손된다.
- **Suggested Fix**: `game/scripts/enemy.gd:191`에 `affix_timer = 14.0`을 추가하고, `game/scripts/enemy.gd:243-253`의 `aegis`/`vanguard` 발동 조건에 `and not StatusEffects.is_stunned(statuses)`를 추가한다.
- **Re-audit Method**: `aegis` 개시 보호막 파괴 직후 1프레임에 `shield_amount() == 0` 유지 및 기절 상태에서 `aegis` 보호막/`vanguard` 가속 미발동 회귀 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-DBG-01`), `p4-verifier` 교차 확인. **`XPF-F018`** 연계.

#### [DBG-F092] 신규 예고 2종(`sweep` 회전 빔·`chain_chase` 추적 장판)의 벽 관통 및 수변 회전 빔 보이지 않는 유령 피격(`baked_mesh 2.27m` vs 판정 `6.80m`)

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 바닥 예고 메시·충돌·추적 파이프라인(`game/scripts/monster_attack.gd:65-88,298-308,318-321,336-356`, `game/scripts/enemy.gd:812,816,825,830-831,836,840,844,848`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: ① 회전 빔(`spin_speed != 0`)이 `_ready()`에서 초기 1방향 기준 `shoreline`으로 메시를 영구 절단(`2.27m`)해 강 방향 시전 후 육지로 135° 회전 시 시각 메시 너머 완전 빈 바닥(`4.50m`)에서 유령 피격이 발생한다. ② 회전 빔 5종과 `track_hero`(`chain_chase` 등) 모두 `layer 1` 벽 LOS 검사가 없어 고체 벽 뒤 플레이어를 관통해 타격·추적한다.
- **Evidence**:
  - `game/scripts/monster_attack.gd:4`: 계약 `"바닥 예고와 실제 판정은 같은 원점, 방향, 폭에서 계산된다"`.
  - `game/scripts/monster_attack.gd:65-88,298-308,318-321,336-356`: `spin_speed != 0` 메시 초기 1방향 수변 영구 절단, 적중 판정 `layer 1` 벽 레이캐스트 부재, `L319` `track_hero` `_clamp_zone_los` 미호출.
  - `#149`·`p4-verifier` 실 Region 0 `World` + `StaticBody3D` 벽 60Hz 독립 프로브 실측:
    - **`SWEEP_SHORELINE_PHANTOM_135DEG shoreline=true beam_len=6.80 baked_mesh_max=2.27 hero_dist=4.50 dry_walk=true phantom_hit=true rot_deg=130.8 hero_hp=92`**
    - **`SWEEP_WALL_60HZ hit_behind_wall=true hero_hp=92`** (`z=-2.0` 두께 `0.8m` 벽 뒤 `z=-4.5` 플레이어 피격)
    - **`TRACK_HERO_WALL_PENETRATION wall_z=-2.0 hero_z=-4.5 mark_init_z=-1.35 mark_after_track_z=-4.14 crossed_wall=true`**
- **Expected**: 회전 빔은 육지 방향 회전 시 전장이 시각적으로 표시되고 벽 뒤를 관통하지 않아야 하며, `track_hero`도 매 추적 프레임 `_clamp_zone_los`로 고체 벽을 넘지 않아야 한다.
- **Actual**: 수변에서 시전된 회전 빔이 육지 회전 시 2/3가 보이지 않는 유령 히트박스로 타격하고, 회전 빔과 `track_hero` 모두 `layer 1` 고체 벽을 관통한다.
- **Impact**: 바닥 예고 없는 부당한 피격과 엄폐물 무력화로 Phase 5 신규 패턴 및 6보스 2페이즈 전투 공정성이 직접 훼손된다.
- **Suggested Fix**: ① `game/scripts/monster_attack.gd`에서 `absf(spin_speed) > 0.001`이면 초기 1방향 `shoreline` 영구 절단을 비활성화하고, 적중 판정 직전 원점→플레이어 `layer 1` 벽 레이캐스트로 벽 뒤 피격을 차단한다. ② `game/scripts/monster_attack.gd:319`에서 `owner_enemy._clamp_zone_los(owner_enemy.hero.global_position)`을 적용해 벽 관통 추적을 차단한다.
- **Re-audit Method**: 수변 135° 회전 빔 `baked_mesh_max >= beam_len - 0.1`, 벽 뒤 회전 빔 `hero_hp == 100`, 벽 뒤 `track_hero` `crossed_wall == false` 회귀 단언을 `game/tests/phase5_encounters_test.gd`에 추가해 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-DBG-02`), `p4-verifier` 교차 확인. **`XPF-F019`** 연계.

#### [DBG-F093] 이벤트 디렉터·세션 경계 방어 4건(웨이브 `headroom<=0` 예고 링 선삭제·네임드 56m 회수 쿨다운 누락/호위 분리·소환 안전구역 미검사·`_drain_kills`/`session` 가드 누락)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `DBG-002`, `SEC-002`
- **Area**: 이벤트 디렉터 상태 전이 및 세션 방어 경계(`game/scripts/field_director.gd:410,420-430,441-443,494-527,553-559,638-639,650-653`, `game/scripts/session.gd:399,477`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 이벤트 디렉터 상태 전이와 세션 방어 경계 4개소에서 비정상 조건 시 시각 피드백 소실·쿨다운 무력화·안전구역 소환·유효 웨이브 보상 일괄 폐기/null 슬롯 크래시 위험이 남아 있다.
- **Evidence**:
  1. **웨이브 예고 링 선삭제 (`field_director.gd:553-559`)**: `_tick_wave()`가 `headroom <= 0` 검사 전에 `_clear_wave_markers()`(`L554`)를 호출해 예고 링만 삭제하고 `wave_cur=0` 상태로 지연 (`#148` 실측: `WAVE_STARVATION ok=true live_ev=13 markers_pre=4 markers_post=0 wave_cur=0 deferred=true`).
  2. **네임드 56m 이탈 회수 쿨다운 누락·호위 분리 (`field_director.gd:410,420-430`)**: `_prune_events()`의 네임드 `56m` 회수가 `next_named_at`을 미갱신(`#148` 실측: `NAMED_RETIRE_CD named_alive=false next_named_at=24.0(elapsed=100.0)`)하고, `L410`이 네임드 호위(`is_escort=false`)를 개별 회수해 `55m` 거리의 네임드 본체와 분리 가능.
  3. **소환수 안전지대 미검사 (`field_director.gd:441-443`)**: `_on_summon_requested()`가 `walkable_at(spot)`만 검사하고 `is_encounter_safe(spot)`(입구·야영지·웨이포인트 배제)을 미검사.
  4. **부분 큐 일괄 폐기 & `_slot` 가드 누락 (`field_director.gd:638-639,650-653`, `session.gd:399,477`)**: `_drain_kills()`가 비-`SAVE_FAILED` 오류 시 `pending_kills`와 함께 `pending_wave_clears`까지 일괄 삭제하며, `record_kill()`(`session.gd:399`)·`record_wave_clear()`(`L477`)에 `_slot == null or _slot.unreadable` 선행 가드가 누락됨.
- **Expected**: ① `headroom <= 0`이면 예고 링을 유지(또는 `trigger_wave()` 진입 단계 차단), ② 네임드 `56m` 회수 시 `next_named_at = elapsed + Encounters.NAMED_COOLDOWN * 0.5` 설정·호위 본체 수명 결속, ③ 소환 지점도 `is_encounter_safe(spot)` 검사, ④ 비-`SAVE_FAILED` 시 거절된 단일 킬만 `pop_front(); continue` 처리 및 `session.gd:399,477` `_slot` 가드 추가.
- **Actual**: 상술 4개 경계 조건에서 예고 링 조기 소실, 0초 재발동·호위 분리, 안전구역 내 소환, 유효 웨이브 보상 폐기/null 슬롯 크래시 가능성이 존재한다.
- **Impact**: 다중 이벤트 중첩 및 예외 경계에서의 UX 혼선·상태 불일치·예외 안정성 저하.
- **Suggested Fix**: `field_director.gd:554` `_clear_wave_markers()`를 `headroom <= 0` 분기 이후로 이동(및 `trigger_wave()` `headroom > 0` 확인), `L423`에 `next_named_at = elapsed + Encounters.NAMED_COOLDOWN * 0.5` 추가 및 호위 본체 결속, `L442`에 `is_encounter_safe(spot)` 체크 추가, `L650-653` 비-`SAVE_FAILED` 단건 `pop_front(); continue`, `session.gd:399,477`에 `_slot == null or _slot.unreadable` 가드를 추가한다.
- **Re-audit Method**: 4개 경계 조건 각각 단위 회귀 단언 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `#148` (`P5-SS-DBG-02`), `p4-verifier` 교차 확인. **`XPF-F017`** 연계.

#### [DBG-F094] `aegis` 보호막 원거리 저격 시 `alert_pack`/`mark_combat` 전면 미발동(무응전 프리딜) 및 단독 팩 피격 시 자기 어그로 미갱신

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 적 보호막 피격 어그로 및 플레이어 전투 상태 전환(`game/scripts/enemy.gd:91-99,917-924`, `game/scripts/player.gd:1053-1057`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `aegis` 네임드/정예를 감지 거리 밖(`10m > 6m`)에서 원거리 타격 시 `enemy.gd:920` `return 0`이 `alert_pack(6.0)`(`L924`)과 `player.mark_combat()`(`player.gd:1057`) 이전에 종료해 보호막이 다 깨질 때까지 무응전 프리딜을 허용하며, 단독 팩 개체 피격 시에도 `alert_pack()` `L95`(`node == self: continue`)가 자기 `pack_alert_timer`를 갱신하지 않는다.
- **Evidence**:
  - `game/scripts/enemy.gd:91-99,917-924`: 비우회 보호막 전량 흡수 시 `L920 return 0`으로 `L924 alert_pack(6.0)` 미도달; `alert_pack()` `L95` 자기 자신 제외.
  - `game/scripts/player.gd:1053-1057`: `damage <= 0` 조기 반환으로 `mark_combat()` 미호출.
  - `#149`·`p4-verifier` 독립 프로브 실측: **`AEGIS_NAMED_SNIPE_10M sh_pre=32 sh_post=22 esc_alert=0.00 nb_alert=0.00 hero_combat_recent=false`**, **`SOLO_PACK_SNIPE_SELF_ALERT nb_alert=0.00`**.
- **Expected**: 보호막에 전량 흡수되더라도 비우회 공격을 받은 적·소속 팩은 즉시 어그로가 깨어나고 플레이어는 전투 상태(`mark_combat()`)에 진입해야 한다(단 `spec.md:10`의 `lifesteal`/`mana_on_hit`/상태이상 차단 계약은 유지).
- **Actual**: 6종 `aegis` 네임드와 `aegis` 정예가 `10m` 원거리 저격에 전혀 반격·추격하지 않고 플레이어도 비전투 상태를 유지한다.
- **Impact**: 원거리 직업이 `aegis` 네임드/정예의 개시 보호막을 무위험으로 제거하고 비전투 상태까지 악용할 수 있다.
- **Suggested Fix**: `game/scripts/enemy.gd:918-920` 비우회 보호막 전량 흡수 및 `L923-924` 일반 피격에서 `pack_alert_timer = maxf(pack_alert_timer, 6.0)` + `alert_pack(6.0)`을 호출하고, `game/scripts/player.gd:1053-1057`에서 생존 적 보호막 흡수 시 `mark_combat()`은 호출하되 `spec.md:10`의 `lifesteal`/`mana_on_hit`/상태이상 차단은 유지한다.
- **Re-audit Method**: `10m` `aegis` 네임드 보호막 저격 시 `nb_alert >= 5.0`, `esc_alert >= 5.0`, `hero.combat_recent() == true` 및 `spec.md:10` `lifesteal`/`mana_on_hit`/상태이상 미발동 비회귀를 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#149` (`P5-COMBAT-DBG-04`), `p4-verifier` 교차 확인. Part A `IMP-F057` 종결 후 분리된 신규 엣지. **`XPF-F018`** 연계.

#### [DBG-F095] `800×600` 여관 버프 활성 + 무상태(`st=0`) 보스/네임드전에서 `_boss_box()`가 위치 패널 하단과 중첩(`B∩L`)

- **Pass**: Debug
- **Pattern**: `UI-003`
- **Area**: 상단 보스/네임드 바 하강 배치(`game/scripts/hud_art.gd:284-290` ↔ `game/scripts/hud_art.gd:331-340`, `tests/phase5_combat_ui.gd:131`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `_boss_box()` `L288`이 좁은 해상도(`800×600`)에서 보스/네임드 바를 상단 카드 아래로 내릴 때 `margin + hero_height() + 8.0`만 기준으로 삼아, 여관 버프 활성(`location` 높이 `158 * text_scale`) + 무상태(`st=0`, `hero` 높이 `144 * text_scale`) 조건에서 보스 바 우측 모서리가 위치 패널 좌하단과 `229~675 px²` 겹친다.
- **Evidence**:
  - `game/scripts/hud_art.gd:284-290`: `y = margin + hero_height() + 8.0` (`location_rect` 높이 미반영).
  - `tests/phase5_combat_ui.gd:131`: `inn_buff=""`·`ts=1.25`만 검사해 미탐.
  - `#147`·`p4-verifier` 독립 프로브 실측(`800×600`, `inn_buff="stamina"`, `st=0`):
    - `ts=1.25`: `lr=(487,18,293×169)` vs `br=(284,180,231×50)` → **`B∩L = (487,180,28×8) = 229 px²`**.
    - `ts=1.50`: `lr=(455,18,325×203)` vs `br=(284,211,231×60)` → **`B∩L = (455,211,60×11) = 675 px²`**.
    - *(대조: `inn=false`, `st=9`, `1280×720`·`1920×1080` 전 배율은 `0 px²`.)*
- **Expected**: 보스/네임드 바가 하강 배치될 때 영웅 카드와 위치 패널 중 더 큰 높이 아래에 배치되어 모든 해상도·배율·여관 버프 조합에서 `boss_rect.intersects(location_rect) == false`여야 한다.
- **Actual**: `800×600` `125%`/`150%` 여관 버프 원정 중 무상태 보스/네임드 조우 시 보스 바 우측 끝이 위치 패널 하단 흔적·여관 버프 줄과 `229~675 px²` 중첩된다.
- **Impact**: 저해상도 고배율 여관 버프 원정 중 보스/네임드 바 우측과 위치 패널 좌하단 가독성이 훼손된다.
- **Suggested Fix**: `game/scripts/hud_art.gd`에 `_location_height() -> float` 헬퍼를 분리하고 `_boss_box()` `L288` 하강 `y`를 `margin + maxf(hero_height(), _location_height()) + 8.0`으로 변경한다.
- **Re-audit Method**: `800×600` (`1.00/1.25/1.50`) × `inn_buff="stamina"` × `st=0`에서 `boss_rect(frame).intersects(location_rect(frame)) == false` 및 `cel∩(hr,lr,br,qr,mr,sr) == false`를 `tests/phase5_combat_ui.gd` 회귀 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#147` (`P5-UI-DBG-01`), `p4-verifier` 교차 확인. Part A `DBG-F088` 종결 후 분리된 여관 버프 엣지.

---

## 5. Pass 3 — Security & Packaging Review

### 5.1 Phase 5 신규 Pass 3 Findings (1건: Major 1 — `SEC-F015`)

#### [SEC-F015] 보스 2페이즈·네임드 18종 소환수 처치 시 풀 일반 보상 무한 파밍·`normal_runs` 영수증 오염 및 보스 호위 `field_id` 재입장 반복 수급

- **Pass**: Security
- **Pattern**: `SEC-001`, `IMP-001`
- **Area**: 소환수/보스 호위 스폰·보상·영수증 커밋 경로(`game/scripts/field_director.gd:71,154-155,287,291-311,328,435-464`, `game/scripts/enemy.gd:393,403,820-822,850`, `game/scripts/session.gd:294-298,363-395,412-473`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: ① 전 6필드보스 2페이즈(`summon_call`, 화산 `furnace_p2_meltdown`)와 네임드 18종(`summon_call`)이 제한 없이 반복 발행하는 `_on_summon_requested()` 소환수가 무보상 구분 없이 일반 이벤트 적(`_spawn_event_enemy`, 매번 새 `field_id-ev-<N>`)으로 생성되어 처치 시마다 `session.record_kill("normal", ...)`을 디스크 커밋함으로써 무한 코인·XP·장비·물약·반복 의뢰·튜토리얼 킬 파밍과 `normal_runs` 영수증 오염을 허용한다. ② `spawn_boss_escorts()`도 결정적 `boss_key` 대신 매 원정 `field_id`를 써 동일 보스 주기 귀환→재입장으로 호위 보상을 반복 수급할 수 있다.
- **Evidence**:
  - `game/scripts/enemy.gd:393,403,820-822,850`: 보스 2페이즈 및 네임드 18종이 전투 지속 중 횟수 제한 없이 `summon_requested` 반복 발행.
  - `game/scripts/field_director.gd:291-311,435-464`: `_on_summon_requested()`가 `is_summon` 구분 없이 `_spawn_event_enemy()`로 매번 새 `<field_id>-ev-<N>` 발급 → `_defeated()`가 `session.record_kill("normal", ...)` 호출; `spawn_boss_escorts()`도 매 원정 갱신되는 `field_id` 기반 ID 사용.
  - `game/scripts/session.gd:412-473`: `is_escort`는 `route.trace`(`L432`)만 제외하고 코인(`1~8`)·XP(`1×`)·장비 드롭(`22.0~42.8%`)·물약(`8%`)·`Quests.Repeat.kill`(`L418`)·`forest_kills`(`L428`)·`normal_runs` 영수증(`L416`)을 전부 지급/커밋.
  - **3자 교차 독립 프로브 실측**:
    - `#146` `PROBE1_BOSS_SUMMON_10x` (노말 R0 D0 보스 생존 중 소환수 10체 처치): `coins_delta=10`, `xp_delta=1030`(+1레벨+30XP), `forest_kills_delta=10`(튜토리얼 보너스 무기 3개 전부 수급), `repeat_quest_delta=5`(5/5 완료), `drops_delta=5`, `normal_runs=["5afcb6eac0883b786b37d6d5-ev"]`; 불지옥 R5 환산 시 10체당 **+80코인/+7,200 XP/기대값 4.28 G4+ 장비** 및 바닥 48칸 FIFO 축출 유발.
    - `#148` `SUMMON_KILL_EXPLOIT`: `spawned=true escorts=2 coin_gain=5 xp_gain=30 fk_gain=1 seq_delta=1 polluted_ev_runs=true`.
    - `p4-verifier` `p5_probe.gd`: `BUG_CHECK SUMMON_REWARD esc_n=2 live_ev=6 sum_coins=4`.
    - `#146` `PROBE2_BOSS_ESCORT`: 동일 `boss_key="0/1/boss/1"` 귀환→재입장 시 **`reentry_coins=1+1`, `escorts=1+1`** 중복 수령.
- **Expected**: ① 보스·네임드 전투 패턴 소환수는 전투 보조 액터로서 처치 시 `session.record_kill()`·`normal_runs` 기록·코인/XP/장비/물약/의뢰 갱신을 전혀 트리거하지 않아야 한다. ② 보스 호위는 보스 주기당 결정적 `boss_key` 기반 영수증(`"%s-esc-%d" % [boss_key, i]`) 또는 무보상 전투 호위로 제한해 보스 미처치 재입장 반복 수급을 차단해야 한다.
- **Actual**: 보스/네임드를 살려 둔 채 소환수만 처치해 무한 재화·경험치·장비·의뢰 파밍 및 `normal_runs` 오염·불필요 디스크 커밋이 가능하며, 보스 미처치 재입장으로 호위 보상도 반복 수급된다.
- **Impact**: 경제·성장·영수증 무결성을 직접 파괴하는 무한 파밍 취약점이며 바닥 고등급 전리품 48칸 FIFO 축출 및 세이브 오염을 초래한다 — **Phase 5 `PASS` 직접 차단**.
- **Suggested Fix**: ① `field_director.gd:_spawn_event_enemy()`(또는 전용 `_spawn_summon()`)에 `is_summon: bool = false` 분기를 추가해 소환수 사망 시 `pending_kills`/`session.record_kill()`을 생략(노드·`event_enemies` 정리만 수행)한다. ② `spawn_boss_escorts()`는 `boss_key` 기반 결정적 `spawn_id` (`"%s-esc-%d" % [boss_key, i]`) 또는 무보상 전투 호위로 제한한다.
- **Re-audit Method**: 실 `main.tscn`에서 보스 2페이즈·네임드 소환수 10체 처치 시 `seq_delta == 0`, `coins_delta == 0`, `xp_delta == 0`, `drops_delta == 0`, `potion_drops_delta == 0`, `repeat_quest_delta == 0`, `forest_kills_delta == 0`, `normal_runs` 무증가 및 동일 `boss_key` 귀환→재입장 호위 중복 보상 `0`을 `game/tests/phase5_encounters_test.gd` 회귀 단언으로 확인한다.
- **Owner**: Coder
- **Notes**: `#146` (`P5-ITEMS-IMP-01`, `P5-ITEMS-IMP-02`), `#148` (`P5-SS-SEC-01`), `p4-verifier` 3자 독립 실증. **`XPF-F017`** 연계.

### 5.2 Save Schema v5 무변경 · 영수증/패키징/벤치마크 비회귀 통과 요약

1. **Save Schema v5 무변경 및 무회귀 (`#148`, `p4-verifier`)**: `game/scripts/slot_store.gd`는 Phase 5 기간 중 0줄 무변경(390줄 유지, `SCHEMA = 5`), `game/tests/audit_regression_test.gd` **`134/0`**(`SEC-F014`/`DBG-F086` 비회귀), `record_wave_clear()` 커밋 후 v5 재로드 정합(`v5_reload=true`)을 확인했습니다.
2. **영수증 중복 차단 · `SAVE_FAILED` 원자적 롤백 · 부분 실패 재시도 (`#148`)**:
   - `record_wave_clear()`(`session.gd:475-497`): `WAVE_CLEAR_SEC rb=true ok=true emits=1 dup=false empty=false nan=false wrong=false v5_reload=true`.
   - 네임드 `record_kill()`(`session.gd:397-473`): `NAMED_KILL_SEC rb=true ok=true emits=1 dup=false`.
   - `_drain_kills()` 부분 실패 재시도(`field_director.gd:647-664`): 1차 킬 성공 후 2차 웨이브 `SAVE_FAILED` 유도 → `DRAIN_PARTIAL_FAIL d1=false pk=0 pw=1 halted=true | retry_d2=true coin_delta=4(exp=4) final_halted=false`(이중 지급·소프트락 없음).
   - `_prune_receipts()`(`session.gd:250-258`) 유지, `is_encounter_safe()`(`entry>=18m`/`healer,field_merchant>=14m`/`waypoint>=12m`), 웨이브 48m 10s 이탈 무보상 정리(`WAVE_RETIRE`), 사망/귀환 시 `director` 정지·파괴(`main.gd:703-733`) 확인.
3. **벤치마크 41액터 보존 · Windows 79-SVG 패키징 위생 (`p4-verifier`, `#148`)**:
   - `runtime_benchmark.gd:61-62` `benchmark_mode=true`로 단독 `--benchmark` **`rc=0`**, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`**(`frames: 145`, `p95_ms: 11.825`) 및 `tests/benchmark_cancel.gd` (`paused=true actors=41 prior_samples=10`) 보존 확인.
   - Windows 격리 스모크 `GarbageHero-v0.5.0-windows-x86_64.zip` (**`250,818,717` B**): **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, `.mcp/` 미혼입, `game/` `.blend*` **0건**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 무변경 확인(`export_presets.cfg` `*.blend` 방어 필터는 Phase 6 `SEC-F007` 유지).

---

## 6. Cross-Pass Conflicts

### [XPF-F017] 소환·호위·네임드 완료 주장(`phase5_encounters_test.gd` 442/0) vs 무한 소환 파밍·`normal_runs` 오염·고아 호위 영구 웨이브 교착·`MAX_EVENT_OVERFLOW=6`/`28m` 안전 계약 우회

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `SEC-F015` (`Major`), `DBG-F090` (`Major`), `IMP-F059` (`Major`), `DBG-F093` (`Minor`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `tasks/volume_up_060.md:375-390`과 `game/tests/phase5_encounters_test.gd:443-445` (`442/0`, 소환 `MAX_EVENT_OVERFLOW` 상한만 단언)는 소환·호위·네임드와 영수증 격리가 완료됐다고 판정했다.
  - **Debug & Security Pass (Pass 2 / Pass 3)**: 그러나 실 `main.tscn` 독립 프로브에서 소환수 처치 시 풀 보상 무한 파밍·`normal_runs` 오염 및 보스 호위 재입장 반복 수급(`SEC-F015`), 보스/네임드 사망 후 `is_boss_escort=true` 영구 미회수에 의한 `MAX_EVENT_OVERFLOW=6` 고갈·웨이브 `current=0` 무한 교착·다음 주기 호위 차단(`DBG-F090`), `trigger_named()`의 `MAX_EVENT_OVERFLOW=6` 및 `NAMED_MIN_ENTRY_DIST=28.0m` 동시 우회(`IMP-F059`), 웨이브 예고 링 선삭제·네임드 회수 쿨다운 누락 등 4종 경계 결함(`DBG-F093`)이 실증되었다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` §13에 따라 경제/영수증 보안·수명/교착·상한 계약이 미검증된 Pass 1 완료 주장은 무효화되며 `Hold`를 유지한다. `field_director.gd`/`session.gd`를 수정하고 `phase5_encounters_test.gd`에 3종 핵심 회귀 단언을 추가해야 한다.
- **Gate Impact**: **Phase 5 `HOLD`** (Phase 6 진입 차단).
- **Required Fix Before PASS**: `SEC-F015`, `DBG-F090`, `IMP-F059` 필수 시정(권장 `DBG-F093` 병행) 및 `phase5_encounters_test.gd`에 소환수 무보상/비오염·고아 호위 회수/웨이브 재개·`trigger_named()` `<=6`/`>=28m` 3종 회귀 단언 통과.

---

### [XPF-F018] 네임드 18종·정예 6특성 완료 주장 vs `snow_charger` 0-Mark 주 공격·5종 네임드 허공 헛스윙·`aegis` 1프레임 이중 보호막(`51.5% HP`)·기절 중 특성 발동·보호막 원거리 무응전

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `IMP-F058` (`Major`), `DBG-F091` (`Major`), `DBG-F094` (`Minor`), `IMP-F060` (`Minor`), `IMP-F061` (`Minor`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `game/tests/phase5_encounters_test.gd:51-157`은 네임드 18종 카탈로그·시각 노드(`EliteCrest`)·단일 프레임 특성 발동만 검증해 `100% PASS`로 완료를 선언했다.
  - **Debug / Combat Pass (Pass 2)**: 그러나 실제 전투 시퀀스·사거리·다중 프레임 물리 루프에서 `snow_charger` 0-Mark 주 공격 및 5/18 근접 네임드 `3.15~3.45m` 허공 헛스윙(`IMP-F058`), `aegis` 개시 보호막 파괴 1프레임 만에 이중 보호막(`51.5% HP`) 재발동 및 기절 중 `aegis`/`vanguard` 발동(`DBG-F091`), `aegis` 원거리 저격 무응전(`DBG-F094`), `vanguard` `AffixAura` 영구 누락(`IMP-F060`), 네임드 `boss_damage`/`hook`/경직 불일치 및 `_safe_summon_pos()` `is_safe` 누락(`IMP-F061`)이 확인되었다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` §10·§13에 따라 카탈로그 존재 확인만으로 전투 AI·특성 루프 완료를 인정할 수 없으므로 `Hold`를 유지한다. `IMP-F058`·`DBG-F091` 시정 및 전 18종 시퀀스/사거리·`aegis` 쿨다운/기절 회귀 단언 보강이 필수다.
- **Gate Impact**: **Phase 5 `HOLD`** (Phase 6 진입 차단).
- **Required Fix Before PASS**: `IMP-F058`, `DBG-F091` 필수 시정(권장 `IMP-F060`, `IMP-F061`, `DBG-F094` 병행) 및 전 18종 네임드 시퀀스/사거리·`aegis` `affix_timer`/기절 회귀 단언 통과.

---

### [XPF-F019] 신규 예고 4종 및 `monster_attack.gd:4` "바닥 예고=실제 판정" 계약 완료 주장 vs 회전 빔 수변 `2.27m` 절단 유령 피격(`4.50m`)·벽 관통 및 `track_hero` 벽 관통

- **Pass**: Cross-Pass
- **Severity**: `Major`
- **Status**: `Hold`
- **Related Findings**: `DBG-F092` (`Major`)
- **Conflict**:
  - **Implementation Pass (Pass 1)**: `game/scripts/monster_attack.gd:4` 계약과 `game/tests/phase5_encounters_test.gd:171-228`(평지·무벽·무수변 단위 테스트)은 신규 예고 4종(`sweep`, `chain_chase`, `donut_ring`, `summon_call`)이 정확히 동작한다고 판정했다.
  - **Debug / Geometry Pass (Pass 2)**: 그러나 실 Region 0 수변·고체 벽(`layer 1`) 환경 60Hz 프로브에서 회전 빔이 초기 1방향 수변 절단 후 육지 135° 회전 시 시각 메시 `2.27m` 너머 완전 빈 바닥 `4.50m`에서 유령 피격을 발생시키고, 회전 빔과 `track_hero` 모두 `layer 1` 벽을 관통함이 실증되었다(`DBG-F092`).
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` §13에 따라 평지 단위 테스트만으로 수변·엄폐물 전투 공정성을 통과시킬 수 없으므로 `Hold`를 유지한다. `monster_attack.gd`의 회전 빔 수변 절단 분기·벽 LOS 판정 및 `track_hero` `_clamp_zone_los` 적용과 실 환경 회귀 단언 보강이 필수다.
- **Gate Impact**: **Phase 5 `HOLD`** (Phase 6 진입 차단).
- **Required Fix Before PASS**: `DBG-F092` 시정 및 실 수변 135° 회전 빔(`baked_mesh_max >= beam_len - 0.1`)·벽 뒤 회전 빔(`hero_hp == 100`)·벽 뒤 `track_hero`(`crossed_wall == false`) 회귀 단언 통과.

---

## 7. Prioritized Action Plan

### 7.1 P0 차단 항목 (Phase 5 `PASS` 및 Phase 6 진입 전 필수 시정 — `Major` 6건 + `XPF` 3건 + 테스트 보강)

> **권장 실행 순서**: ① 경제/영수증·디렉터 수명·상한 계약(`XPF-F017`: `SEC-F015` → `DBG-F090` → `IMP-F059`) → ② 네임드 시퀀스/사거리·`aegis`/기절 루프(`XPF-F018`: `IMP-F058` → `DBG-F091`) → ③ 회전 빔/`track_hero` 수변·벽 공정성(`XPF-F019`: `DBG-F092`) → ④ `game/tests/phase5_encounters_test.gd` 회귀 단언 6종 일괄 보강.

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P0-1** | **`SEC-F015`** *(연계: **`XPF-F017`**)* | Security (`SEC-001`/`IMP-001`) | `game/scripts/field_director.gd:71,154-155,287,291-311,328,435-464`, `game/scripts/enemy.gd:393,403,820-822,850`, `game/scripts/session.gd:294-298,363-395,412-473` | `_spawn_event_enemy()`에 `is_summon: bool = false` 분기를 추가해 소환수 사망 시 `pending_kills`/`session.record_kill()` 완전 생략(무보상·`normal_runs` 비오염); `spawn_boss_escorts()`에 `boss_key` 기반 결정적 `spawn_id` (`"%s-esc-%d" % [boss_key, i]`) 또는 무보상 전투 호위 적용 |
| **P0-2** | **`DBG-F090`** *(연계: **`XPF-F017`**)* | Debug (`DBG-001`/`IMP-001`) | `game/scripts/field_director.gd:403-419,435-445,447-464,556-560,613-617` | 소환수 `is_summon=true, is_escort=false` 분리; `boss`/`named_boss` 사망(`L613-617`) 시 소속 `pack_id` 소환수 즉시 정리 및 잔존 `boss_escorts` `is_boss_escort=false` 해제(또는 즉시 퇴장); `_prune_events()`에서 `not is_instance_valid(boss)` 고아 호위 `56m` 정상 회수 및 `boss_escorts` 정리 |
| **P0-3** | **`IMP-F059`** *(연계: **`XPF-F017`**)* | Implementation (`IMP-001`/`DBG-001`) | `game/scripts/field_director.gd:396-401,447-464,579-607,642`, `game/data/encounters.gd:8,12` | `_live_event_count()`에 `named_boss` 포함; `trigger_named()`/`spawn_boss_escorts()`에 `headroom = MAX_EVENT_OVERFLOW - _live_event_count()` 엄격 준수(`headroom < 1` 거부, 호위 `mini(escort_count, headroom - 1)`); `trigger_named()`와 네임드 스팟 탐색에 `_flat_dist(anchor, world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST` 강제 |
| **P0-4** | **`IMP-F058`** *(연계: **`XPF-F018`**)* | Implementation (`IMP-001`/`DBG-001`) | `game/scripts/enemy.gd:157,368,380,396-403,577-850`, `game/data/encounters.gd:36,37,42,47,52,55` | `build_sequence()`에서 `"double_charge"` 등 `behavior` 확장 헬퍼 공용화(또는 `begin()` 폴백 추가); `setup_named()` `L157`의 무조건 `maxf(..., 3.6)` 제거(또는 원거리/패턴 액션 `queued[0]` 시에만 `3.6m` 허용) |
| **P0-5** | **`DBG-F091`** *(연계: **`XPF-F018`**)* | Debug (`DBG-001`) | `game/scripts/enemy.gd:73,190-191,243-253,265` | `enemy.gd:191`에 `affix_timer = 14.0` 추가로 `aegis` 개시 보호막 파괴 1프레임 이중 보호막 차단; `L243-253` 조건에 `and not StatusEffects.is_stunned(statuses)` 추가로 기절 중 `aegis`/`vanguard` 발동 차단 |
| **P0-6** | **`DBG-F092`** *(연계: **`XPF-F019`**)* | Debug (`DBG-001`) | `game/scripts/monster_attack.gd:65-88,298-308,318-321,336-356`, `game/scripts/enemy.gd:812,816,825,830-831,836,840,844,848` | `absf(spin_speed) > 0.001`일 때 초기 1방향 `shoreline` 영구 절단 비활성화 및 적중 판정 직전 원점→플레이어 `layer 1` 벽 레이캐스트로 벽 뒤 피격 차단; `L319`에서 `owner_enemy._clamp_zone_los(owner_enemy.hero.global_position)`으로 `track_hero` 벽 관통 차단 |

- **연계 활성 Cross-Pass Conflicts (3건)**: **`XPF-F017`** (`SEC-F015` + `DBG-F090` + `IMP-F059` + `DBG-F093`), **`XPF-F018`** (`IMP-F058` + `DBG-F091` + `DBG-F094` + `IMP-F060` + `IMP-F061`), **`XPF-F019`** (`DBG-F092`) — 위 P0 6건 시정 및 `game/tests/phase5_encounters_test.gd` 회귀 단언 보강 통과로 3건 모두 해소 가능.

### 7.2 P1 권장 항목 (Phase 5 Re-audit #1 동시 일괄 정비 권장 — `Minor` 8건)

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`DBG-F093`** *(연계: `XPF-F017`)* | Debug (`DBG-001`/`DBG-002`/`SEC-002`) | `game/scripts/field_director.gd:410,420-430,441-443,494-527,553-559,638-639,650-653`, `game/scripts/session.gd:399,477` | `_clear_wave_markers()`를 `headroom <= 0` 분기 이후로 이동(및 `trigger_wave()` `headroom > 0` 확인), `L423` `next_named_at = elapsed + NAMED_COOLDOWN * 0.5`·호위 본체 결속, `L442` `is_encounter_safe(spot)` 체크, `L650-653` 비-`SAVE_FAILED` 단건 `pop_front(); continue`, `session.gd:399,477` `_slot == null or _slot.unreadable` 가드 추가 |
| **P1-2** | **`IMP-F060`** *(연계: `XPF-F018`)* | Implementation (`IMP-001`/`TEST-001`) | `game/scripts/monster_model.gd:175,195-196`, `game/scripts/enemy.gd:188-189`, `game/tests/phase5_encounters_test.gd:111` | `mark_elite(tint_hex: String = "")` 기본값 변경·`if not tint_hex.is_empty():` 통일, `enemy.gd:188` `not affix.is_empty()` 조건 전달 및 6종 특성 전원 `AffixAura != null` 단언 추가 |
| **P1-3** | **`IMP-F061`** *(연계: `XPF-F018`)* | Implementation (`IMP-001`/`IMP-004`) | `game/scripts/enemy.gd:144,554-558,942,973`, `game/scripts/player.gd:1045` | `player.gd:1045`에 `or bool(enemy.get("is_named"))`, `enemy.gd:942,973`에 `and not is_named`, `enemy.gd:556`에 `or is_safe(p)` 가드 추가 |
| **P1-4** | **`DBG-F094`** *(연계: `XPF-F018`)* | Debug (`DBG-001`) | `game/scripts/enemy.gd:91-99,917-924`, `game/scripts/player.gd:1053-1057` | 비우회 보호막 전량 흡수 및 일반 피격에서 `pack_alert_timer = maxf(pack_alert_timer, 6.0)` + `alert_pack(6.0)` 호출, `player.gd:1053-1057` 생존 적 보호막 흡수 시 `mark_combat()` 호출(`spec.md:10` `lifesteal`/`mana_on_hit`/상태이상 차단은 유지) |
| **P1-5** | **`DBG-F095`** | Debug (`UI-003`) | `game/scripts/hud_art.gd:284-290,331-340`, `tests/phase5_combat_ui.gd:131` | `_location_height() -> float` 헬퍼 분리, `_boss_box()` `L288` 하강 `y`를 `margin + maxf(hero_height(), _location_height()) + 8.0`으로 변경 및 `800×600` 여관 버프 `st=0` 회귀 단언 추가 |
| **P1-6** | **`IMP-F062`** | Implementation (`UI-002`) | `game/scripts/hud_art.gd:315-320` | 보스/네임드 바 제목에 `title_font` 기준 동적 폰트 피팅(`16*text_scale`→`11px`) 적용(필요 시 하강 `_boss_box` 폭 소폭 확장) |
| **P1-7** | **`IMP-F063`** | Implementation (`UI-001`/`IMP-004`) | `game/scripts/minimap.gd:26-27,82-91,185-190`, `game/scripts/hud_art.gd:325-329`, `art/review/v060_phase5_{named_pack,boss_phase2}.png` | `minimap.gd`에 `_guardian_is_named` 추가해 `#e2a8ff` 색상 분기; `hud_art.gd:325-329` 바 높이 `6px` + 보호막 상단 `2.5px` 띠 분리 후 시각 캡처 2종 재촬영 육안 검수 |
| **P1-8** | **`IMP-F064`** | Implementation (`IMP-004`) | `BUILD_GUIDE.md:62` (부수 참고: `spec.md:5`, `IMPLEMENTATION_SUMMARY.md:49`) | `BUILD_GUIDE.md:62`를 공식 등록 QA **45종**(`phase5_encounters_test.gd`, `phase5_combat_ui.gd` 포함)·총 **46종**으로 동기화 및 `spec.md:5`·`IMPLEMENTATION_SUMMARY.md:49` 문구 정비 |

### 7.3 P2 참고 관찰 (비차단 `Info` Observation — 신규 1건 + 기존 1건)

- **`IMP-F065`** *(13차 신규, `Verified` Observation)*: 네임드 팩/3파 웨이브 `route.trace` 합산 가속 및 `boss`↔`named_boss` 동시 활성 시 상단 HP 바 우선순위 관찰(계약 위반 없음, 향후 UX 폴리시 참고).
- **`IMP-F043`** *(9차 유지, `Verified` Observation)*: NPC 7종 `.glb.import` 원시 `Idle` `loop_mode = 1` 향후 리임포트 시 일괄 정비 참고(`village.gd:58-60` 런타임 패치로 12/12 정상 재생 유지).

---

## 8. Accepted Risks, Known Issues, and Deferred Items

### 8.1 Accepted Risks (신규 승인 위험 수용: **0건**)

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Known Issues & Observations

- 직전 12차 보고서의 비차단 `Minor` Known Issues 4건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`)과 `Info` Observations 2건(`IMP-F057`, `DBG-F089`)은 Part A에서 **6/6 완전 `Resolved` 종결**되었습니다.
- 현시점 유지되는 비차단 `Info` Observations는 신규 1건(**`IMP-F065`**) + 기존 9차 유지 1건(**`IMP-F043`**) = 총 **2건**입니다.

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F065`** *(13차 신규)* | 13차 (Phase 5) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/scripts/field_director.gd:759-781`, `game/scripts/session.gd:432-436` | D2–D4 3파 웨이브(`+12` 흔적) 및 네임드 팩(`+5..+7` 흔적)의 `route.trace` 합산 가속으로 네임드/웨이브 중 중간보스가 동시 출현할 수 있으며 `guardian_info()`가 `boss`를 우선 표시(`spec.md:9` 위반 아님, 비차단 참고) |
| **`IMP-F043`** *(9차 유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_{innkeeper,villager_a,villager_b}.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `Idle` `LOOP_LINEAR` 정상 재생 유지(`village.gd:58-60` 런타임 패치); 향후 에셋 리임포트 시 7종 NPC `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

### 8.3 Deferred to Later Phase

#### A. Part A 선행 정리 6건 + 연계 `IMP-F049` 완전 종결 확인 (`7/7 Resolved`)

| Finding ID | 원래 출처 | 12차 상태 | 13차 최종 상태 | 종결 근거 |
| --- | :---: | :---: | :---: | --- |
| **`IMP-F055`** | 12차 (Phase 4 Re-audit #1) | `Needs Fix` *(Known)* | **`Resolved`** | `item_catalog.json:2474,2634` `106:true`/`112:false` 교정 및 `item_expansion_test.gd:244-252` 6지역 전수 단언 통과 |
| **`IMP-F056`** | 12차 (Phase 4 Re-audit #1) | `Needs Fix` *(Known)* | **`Resolved`** | `item_catalog.json:2612,2717,3146` `effect_id` 교정 및 `item_expansion_test.gd:62-64` 135도안 키 일치 단언 통과 |
| **`IMP-F049`** | 11~12차 (Phase 4) | `Partially Resolved` | **`Resolved` (완전 종결)** | 12차 6세트/12캡 달성에 이어 `IMP-F055`+`IMP-F056` 모두 해소되어 최종 종결 |
| **`DBG-F087`** | 12차 (Phase 4 Re-audit #1) | `Needs Fix` *(Known)* | **`Resolved`** | `phase4_combat_test.gd:212-220,273-288,305-347` 실 `scarab`/적 `berserk`/필드 `atk_elixir` 롤백 정정(`203/0`) |
| **`DBG-F088`** | 12차 (Phase 4 Re-audit #1) | `Needs Fix` *(Known)* | **`Resolved`** | `hud_art.boss_rect(frame)`·`guardian_poi.gd` `box` 재계산 반영, 9조합×2상태×8방위 `P5_UI_9COMBO_OVERLAPS=0`(`129/0`) |
| **`IMP-F057`** | 12차 (Phase 4 Re-audit #1) | `Verified` *(Obs)* | **`Resolved`** | 갑옷 `99`/`122` 명칭·방어(`15 > 13`) 정합 + 적 보호막 비우회 전량 흡수 `cue.emit("impact")`·`spec.md:10` 명시 |
| **`DBG-F089`** | 12차 (Phase 4 Re-audit #1) | `Verified` *(Obs)* | **`Resolved`** | 야영지 치유사 `heal(max_hp, false)` 중독 전회복 + `use_consumable` `slot→item` 우선순위 통일 + `volume_up_060.md:355` 정정 |

#### B. Phase 6 장기 이월 항목 4건 유지 (`Deferred to Later Phase` — 13차 신규 이월 0건)

| Finding ID | 출처 회차 | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 현재 상태 및 후속 검증 조건 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F064`** *(Phase 6 부분)* | 7~9차 | `Info` | **Phase 6** *(Phase 3 완료)* | `tasks/volume_up_060.md:189,212-214,248` | Phase 3 `chart_id` 캐시 분리(9종)·`FORMAT_L8` 방어 가드 완료; **Phase 6** 성능 게이트에서 `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`res://assets/maps/`) 최적화 검토 유지 |
| **`DBG-F054`** | 5~8차 | `Minor` | **Phase 6** | `tasks/volume_up_060.md:76-78,143` | 512×448m MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 — **Phase 6** 성능 게이트 연계 |
| **`DBG-F036`** | 4~8차 | `Major` *(4차)* | **Phase 6** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77,143` | 공식 Windows 릴리스 지옥 3 · 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표 *(Phase 5에서도 `benchmark_mode=true` 41액터 및 헤드리스 `--benchmark` `rc=0` 비회귀 유지 확인)* |
| **`SEC-F007`** | 5~8차 | `Info` *(Verified)* | **Phase 6** | `tasks/volume_up_060.md:143`, `game/export_presets.cfg:8,24` | 현시점 `game/` `.blend*` 0건 및 79종 SVG `0 failures` 유지; **Phase 6** `*.blend,*.blend1` 방어 배제 및 `.pck` 확장 스모크 정비 예정 |

> 참고: 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`; `IMP-F027`의 `% 5` 제거는 Phase 4 반영 완료)은 `docs/audit/audit_report_4.md`~`12.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Documentation Updates Required

### 9.1 Phase 5 문서 동기화 필요 항목 (`IMP-F064` 및 부수 정비)

| 대상 문서 · 줄번호 | 연계 Finding | 현재 기재 내용 | 필수 / 권장 갱신 내용 |
| --- | :---: | --- | --- |
| **`BUILD_GUIDE.md:62`** | **`IMP-F064`** (`Minor`, `Needs Fix`) | `공식 등록 QA 43종(... phase4_combat_test.gd, phase4_ui_input.gd ...)과 tests/benchmark_cancel.gd를 포함해 총 44종을 일괄 실행한다.` | `scripts/build.py:24-39` `QA` 배열 기준 **공식 등록 QA 45종**(`game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd` 포함)과 `tests/benchmark_cancel.gd`를 포함해 **총 46종**으로 동기화 |
| **`spec.md:5`** *(부수 참고)* | `IMP-F064` 참고 | `"상세 로드맵과 Schema v4→v5 사전 설계는 tasks/volume_up_060.md에서 관리한다."` | Save Schema v5 승격이 Phase 4에서 확정·종결되었으므로 `"Schema v5 확정 계약 및 상세 로드맵"` 등으로 문구 정비 권장 |
| **`IMPLEMENTATION_SUMMARY.md:49`** *(부수 참고)* | `IMP-F064` 참고 | 구 Phase 4 시정 행에 `PHASE4_UI_INPUT 123/0 (27 clicks)`만 표기 | `tasks/volume_up_060.md:355` 정정과 일치하도록 `PHASE4_UI_INPUT` 헤드리스 `116/0` / Forward+ Vulkan `--capture 123/0` 구분 병기 권장 |

### 9.2 `Needs Spec Clarification` 현황: **0건**

- Phase 5의 모든 핵심 계약(`MAX_EVENT_OVERFLOW = 6`, `NAMED_MIN_ENTRY_DIST = 28m`, 네임드 18종·정예 6특성·연속 2~3파 웨이브·6보스 2페이즈·신규 예고 4종·`monster_attack.gd:4` 바닥 예고=실제 판정·Save Schema v5 무변경·`benchmark_mode` 41액터·`spec.md:10` 적 보호막 계약·`spec.md:11` 치유사 전회복 계약)은 `spec.md:9-11`, `DESIGN_DECISIONS.md:56`, `tasks/volume_up_060.md` Section 9에 이미 명확히 확정되어 있어 기획 질의가 필요한 항목은 **0건**입니다.

---

## 10. Re-audit & Verification Criteria

Phase 5 **Re-audit #1**에서 **`PASS`**로 전환하고 Phase 6에 진입하기 위해 아래 정량 게이트를 순서대로 검증합니다.

### 10.1 P0 차단 `Major` 6건 + `XPF` 3건 정량 재감사 게이트 (필수)

- [ ] **`SEC-F015` (`XPF-F017`)**: 실 `main.tscn`에서 보스 2페이즈·네임드 18종 소환수 10체 처치 시 `seq_delta == 0`, `coins_delta == 0`, `xp_delta == 0`, `drops_delta == 0`, `potion_drops_delta == 0`, `repeat_quest_delta == 0`, `forest_kills_delta == 0`, `normal_runs` 무증가 확인; 동일 `boss_key` 귀환→재입장 시 보스 호위 중복 보상 `0` 회귀 단언(`phase5_encounters_test.gd`) 통과.
- [ ] **`DBG-F090` (`XPF-F017`)**: 보스+호위 2+소환 4 상태에서 보스 처치 후 `150m` 이탈·`_prune_events()` 실행 시 `_live_event_count() == 0`, `boss_escorts.is_empty() == true`, 다음 주기 `spawn_boss_escorts() > 0`, 후속 웨이브 1파 정상 스폰 단언 및 네임드 처치 후 `150m` 이탈 소환수 잔존 `0` 단언(`phase5_encounters_test.gd`) 통과.
- [ ] **`IMP-F059` (`XPF-F017`)**: 기존 이벤트 3체 + 입구 `32m` 용사 조건에서 `trigger_named()` 호출 시 총 이벤트 액터(`named_boss` 포함) `<= 6` 및 `named_boss` 입구 거리 `>= 28.0m`, 입구 `20m` 강제 호출 시 `false` 반환 단언(`phase5_encounters_test.gd`) 통과.
- [ ] **`IMP-F058` (`XPF-F018`)**: 18종 네임드 전원 × `cast_index 0..2` 전 액션 `_zones().size() > 0` (`snow_charger` `"double_charge"` 포함 0-Mark 0건) 및 전 18종 `dist = reach - 0.1` 주 공격 `contains_point(hero) == true` (근접 5종 헛스윙 0건) 회귀 단언(`phase5_encounters_test.gd`) 통과.
- [ ] **`DBG-F091` (`XPF-F018`)**: `aegis` 개시 보호막 파괴 직후 1프레임 `shield_amount() == 0` 유지(`affix_timer` 14.0s 기동) 및 기절(`stun`) 중 `aegis` 보호막/`vanguard` 가속 미발동 회귀 단언(`phase5_encounters_test.gd`) 통과.
- [ ] **`DBG-F092` (`XPF-F019`)**: 실 수변 135° 회전 빔 `baked_mesh_max >= beam_len - 0.1`(유령 피격 0건), 고체 벽(`layer 1`) 뒤 회전 빔 `hero_hp == 100`, 고체 벽 뒤 `track_hero` `crossed_wall == false` 회귀 단언(`phase5_encounters_test.gd`) 통과.

### 10.2 P1 권장 `Minor` 8건 정량 재감사 체크리스트

- [ ] **`DBG-F093` (`XPF-F017`)**: 웨이브 `headroom <= 0` 예고 링 유지(또는 진입 차단), 네임드 `56m` 회수 `next_named_at` 갱신·호위 본체 결속, 소환 `is_encounter_safe(spot)` 검사, `_drain_kills()` 비-`SAVE_FAILED` 단건 폐기 및 `session.gd:399,477` `_slot` 가드 단위 회귀 통과.
- [ ] **`IMP-F060` (`XPF-F018`)**: 정예 특성 6종 전원(`vanguard` 포함) `visual.get_node_or_null("AffixAura") != null` 회귀 단언 통과.
- [ ] **`IMP-F061` (`XPF-F018`)**: 네임드 대상 `boss_damage` +30% 적용, `hook` `pulled_dist == 0`, `hurt_pose == 0` 및 `_safe_summon_pos()` `not is_safe(res)` 단언 통과.
- [ ] **`DBG-F094` (`XPF-F018`)**: `10m` `aegis` 네임드 보호막 저격 시 `nb_alert >= 5.0`, `esc_alert >= 5.0`, `hero.combat_recent() == true` 확인(`spec.md:10` `lifesteal`/`mana_on_hit`/상태이상 차단 비회귀 포함).
- [ ] **`DBG-F095`**: `800×600` (`1.00/1.25/1.50`) × `inn_buff="stamina"` × `st=0`에서 `boss_rect(frame).intersects(location_rect(frame)) == false` 및 `cel∩(hr,lr,br,qr,mr,sr) == false` (`tests/phase5_combat_ui.gd` 회귀 단언 추가).
- [ ] **`IMP-F062`**: 18종 네임드 × 9조합(`800×600`/`1280×720`/`1920×1080` × `1.00/1.25/1.50`)에서 `1280×720·150%` `0/18` 절단 및 `800×600` 네임드 고유 이름 가독성 회복 확인.
- [ ] **`IMP-F063`**: 네임드 활성 시 `minimap._guardian_is_named == true`·`#e2a8ff` 렌더링, `hp=10% + shield=28%` 보스 바 HP·보호막(상단 `2.5px` 띠) 이중 가시성 확인.
- [ ] **`IMP-F064`**: `BUILD_GUIDE.md:62` 공식 등록 QA `45종`·총 `46종`과 `scripts/build.py:24-39` `QA` 길이(`45`)+`1`(`46`) 1:1 일치 및 `spec.md:5`·`IMPLEMENTATION_SUMMARY.md:49` 정비 확인.

### 10.3 공식 46/46+ QA · Windows 79-SVG 스모크 · `--benchmark` 41액터 · 유휴 `FOG_BENCH` · 시각 재캡처 2종 최종 게이트

- [ ] `python scripts/build.py --target windows --output <TEMP> --test --smoke` 실행 **`rc=0`**, **`STRICT_HITS=0`** (`ERROR:`/`SCRIPT ERROR:`/`WARNING:`/`FAIL` 0건), 공식 QA **46/46+ PASS (`0 failures`)**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 마법사 생성·이어하기 PASS (`<TEMP>` 삭제, `dist/` 보존).
- [ ] `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` **`rc=0`**, **`assets_valid: true`**, **`min_actors: 41, max_actors: 41`** 무회귀 확인.
- [ ] `godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd` 유휴 단독 `FOG_BENCH` **`inc_p95 < 0.5ms`**, **`full_p95 < 2.0ms`** 무회귀 확인.
- [ ] `game/scripts/slot_store.gd` Save Schema v5 무변경(390줄 유지) 및 `audit_regression_test.gd` `134/0` 비회귀 확인.
- [ ] Forward+ Vulkan 시각 캡처 2종 재촬영 육안 검수: `art/review/v060_phase5_named_pack.png`(우측 미니맵 네임드 보라색 `#e2a8ff` 점 확인) 및 `art/review/v060_phase5_boss_phase2.png`(보스 바 보호막 상단 `2.5px` 띠 분리 및 저체력 HP 가시성 확인).
- [ ] `XPF-F017`~`XPF-F019` **3/3 `Resolved`** 전환 및 활성 Cross-Pass Conflicts **0건**.

---

## 11. Final Decision

### Final Decision: **`HOLD`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` §17)**: **`Continue`**
  - 본 Phase 5 + Part A 정밀 감사에서 확인된 차단 `Major` 6건과 권장 `Minor` 8건 모두 기획 모호성(`Needs Spec Clarification: 0건`)이나 모듈 전면 재작성(`Rewrite Module`)·Phase 분할(`Split Phase`) 사유가 아닙니다. 모든 결함은 `field_director.gd`·`enemy.gd`·`monster_attack.gd`·`hud_art.gd`·`minimap.gd`·`monster_model.gd`·`player.gd`·`session.gd`·`BUILD_GUIDE.md`의 국소 구현 결손과 `game/tests/phase5_encounters_test.gd`·`tests/phase5_combat_ui.gd`의 회귀 단언 공백에 명확히 국한되므로, Section 7의 P0 차단 항목(`Major 6건` + `XPF 3건`)과 P1 권장 항목(`Minor 8건`)을 일괄 시정·회귀 테스트 보강 후 **Phase 5 Re-audit #1**으로 진행(`Continue`)하는 것이 적합합니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` §9 · §17 충족/미충족 근거)

1. **충족 항목 (Part A 완전 종결 · 공식 46/46 QA · 79-SVG 스모크 · 벤치마크 41액터 · FoW · Save v5 무변경)**:
   - **`Critical` Finding 0건**, **`Needs Spec Clarification` 0건**, **오탐(False Positive) 0건**, 기존 44종 테스트 단언 약화 **0건**.
   - `audit_report_12.md` Part A 선행 정리 **6/6**(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089`) 및 연계 **`IMP-F049`**까지 **7/7 완전 `Resolved` 종결**.
   - `game/scripts/slot_store.gd` Phase 5 무변경(Save Schema v5 보존), 공식 **46/46 QA PASS** (`STRICT_HITS=0`), Windows 격리 패키지(`250,818,717` B) **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, 단독 `--benchmark` **`rc=0`**, **`assets_valid: true`**, **41액터 보존**, 유휴 단독 `FOG_BENCH` (`inc_p95=0.028ms < 0.5ms`, `full_p95=0.839ms < 2.0ms`), `STRAY_KO_IN_UI=0`, `game/` `.blend*` 0건 확인.
2. **미충족 차단 항목 (`HOLD` 사유)**:
   - **Pass 3 Security 차단 `Major` 1건 (`SEC-F015`)**: 보스 2페이즈·네임드 18종 소환수 처치 시 풀 일반 보상 무한 파밍·`normal_runs` 영수증 오염 및 보스 호위 `field_id` 재입장 반복 수급.
   - **Pass 1 / Pass 2 차단 `Major` 5건**: `DBG-F090`(보스/네임드 사망 후 잔존 `boss_escorts`·소환수 미정리·`is_boss_escort=true` 영구 미회수로 `MAX_EVENT_OVERFLOW=6` 고갈·후속 웨이브 무한 교착·다음 주기 호위 차단), `IMP-F059`(`trigger_named()`의 `MAX_EVENT_OVERFLOW=6` 및 `NAMED_MIN_ENTRY_DIST=28.0m` 계약 동시 우회), `IMP-F058`(`snow_charger` `"double_charge"` 0-Mark 무공격 및 근접 네임드 5종 `reach=3.6m` 허공 헛스윙), `DBG-F091`(`aegis` 개시 보호막 파괴 1프레임 이중 보호막 `51.5% HP` 재발동 및 기절 중 `aegis`/`vanguard` 발동), `DBG-F092`(수변 회전 빔 `2.27m` 절단 유령 피격 `4.50m`·회전 빔 및 `track_hero` `layer 1` 벽 관통).
   - **활성 Cross-Pass Conflicts 3건 (`XPF-F017` ~ `XPF-F019`)**: Pass 1 완료 주장(`phase5_encounters_test.gd` 442/0)과 Pass 2/Pass 3 실측 결함·회귀 사각지대가 충돌해 3건 모두 활성 `Hold`.

#### Remaining Risks & Phase 6 Entry Gate

- **Phase 6 진입 보류**: 위 차단 `Major` 6건(`SEC-F015` 포함)과 활성 Cross-Pass Conflicts 3건(`XPF-F017`~`XPF-F019`)은 최종 릴리스 성능·밸런스·경제 무결성에 직결되므로 미해소 상태로 Phase 6에 진입할 수 없습니다.
- **Re-audit #1 통과 조건**: Section 7.1 P0 차단 6건(+ `XPF-F017`~`019` + `phase5_encounters_test.gd` 회귀 단언 보강) 필수 시정 및 Section 7.2 P1 권장 8건 일괄 정비 후, Section 10 정량 게이트(46/46+ QA·Windows 79-SVG 스모크·단독 `--benchmark` 41액터·유휴 `FOG_BENCH`·재캡처 2종 육안 검수)를 통과해 **Phase 5 Re-audit #1 `PASS`**를 획득하면 Phase 6에 진입합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 5 + Part A 정밀 감사에서 직전 12차 보고서(`docs/audit/audit_report_12.md`)의 **Part A 6건(`IMP-F055`, `IMP-F056`, `DBG-F087`, `DBG-F088`, `IMP-F057`, `DBG-F089`)과 연계 `IMP-F049`가 7/7 완전 `Resolved` 종결**되었고, Save Schema v5(`slot_store.gd`) 무변경·공식 **46/46 QA PASS**(`STRICT_HITS=0`)·Windows 79-SVG 스모크·단독 `--benchmark` 41액터·유휴 `FOG_BENCH`(`inc_p95=0.028ms`, `full_p95=0.839ms`)까지 모두 통과했습니다.

다만 독립 교차 검증에서 Phase 5 본 구현의 **P0 차단 `Major` 6건(`SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`), 활성 Cross-Pass Conflicts 3건(`XPF-F017`~`XPF-F019`), P1 권장 `Minor` 8건** 및 신규 테스트 사각지대가 확인되어 본 회차는 **`HOLD`**(`Repeated Failure Diagnosis: Continue`)로 판정했습니다. 아래 프롬프트를 사용해 `docs/audit/audit_report_13.md`의 각 Finding을 기준 문서 및 실제 코드와 대조해 시정하고, 회귀 단언 보강·공식 검증·재캡처 2종 검수 결과를 기록한 뒤 **Phase 5 Re-audit #1**을 진행해 주세요.

```text
docs/audit/audit_report_13.md의 v0.6.0 Phase 5 + Part A 정밀 감사 결과(최종 판정: HOLD, Repeated Failure Diagnosis: Continue; Part A 6건+IMP-F049 7/7 완전 Resolved; Phase 5 신규 15건 [Major 6, Minor 8, Info 1(Obs)] + 활성 Cross-Pass Conflicts 3건 [XPF-F017~F019], Needs Spec Clarification 0건)를 읽으세요.
각 Finding을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, DESIGN_DECISIONS.md, IMPLEMENTATION_SUMMARY.md, BUILD_GUIDE.md) 및 실제 코드와 대조한 뒤, Phase 6 진입 전 아래 P0 차단 Major 6건(XPF-F017~F019 연계)과 P1 권장 Minor 8건을 순서대로 시정하고 회귀 테스트를 보강해 주세요.

[P0 필수 시정 — Major 6건 + Cross-Pass Conflicts 3건 (Phase 5 PASS 차단)]
1. 소환·호위·네임드 영수증/수명/상한 계약 (XPF-F017):
   - SEC-F015 (game/scripts/field_director.gd:71,154-155,287,291-311,328,435-464, game/scripts/enemy.gd:393,403,820-822,850, game/scripts/session.gd:294-298,363-395,412-473): _spawn_event_enemy()에 is_summon: bool = false 분기를 추가해 보스 2페이즈·네임드 18종 소환수 사망 시 pending_kills/session.record_kill()을 생략(무보상·normal_runs 비오염, 노드/event_enemies 정리만 수행)하고, spawn_boss_escorts()는 boss_key 기반 결정적 spawn_id("%s-esc-%d" % [boss_key, i]) 또는 무보상 전투 호위로 제한해 보스 미처치 재입장 반복 수급을 차단하세요.
   - DBG-F090 (game/scripts/field_director.gd:403-419,435-445,447-464,556-560,613-617): 소환수에 is_summon=true, is_escort=false를 분리 부여하고, boss/named_boss 사망(L613-617) 시 소속 pack_id 소환수를 즉시 정리하며 잔존 boss_escorts의 is_boss_escort=false 해제(또는 즉시 퇴장)를 수행하세요. _prune_events()에서 not is_instance_valid(boss) 고아 호위를 56m 정상 회수하고 boss_escorts를 정리해 MAX_EVENT_OVERFLOW=6 고갈·웨이브 교착·다음 주기 호위 차단을 해소하세요.
   - IMP-F059 (game/scripts/field_director.gd:396-401,447-464,579-607,642, game/data/encounters.gd:8,12): _live_event_count()에 named_boss를 포함하고 trigger_named()/spawn_boss_escorts()가 headroom = MAX_EVENT_OVERFLOW - _live_event_count()를 엄격 준수(headroom < 1 거부, 호위 mini(escort_count, headroom - 1))하게 하며, trigger_named()와 네임드 스팟 탐색에 _flat_dist(anchor, world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST(28.0m)를 강제하세요.
   - 테스트 보강 (game/tests/phase5_encounters_test.gd): 소환수 10체 처치 시 seq_delta/coins/xp/drops/potion_drops/repeat_quest/forest_kills==0 및 normal_runs 무증가 + 동일 boss_key 재입장 호위 중복 0, 보스+호위2+소환4 처치 후 150m 이탈 _prune_events() 시 _live_event_count()==0·boss_escorts.is_empty()·다음 주기 호위 > 0·후속 웨이브 1파 스폰, 기존 이벤트 3체+입구 32m 용사 trigger_named() 시 총 이벤트 <= 6 및 named_boss 입구 >= 28.0m·입구 20m 거부 단언을 추가하세요.

2. 네임드 18종 시퀀스/사거리 · aegis 이중 보호막/기절 차단 (XPF-F018):
   - IMP-F058 (game/scripts/enemy.gd:157,368,380,396-403,577-850, game/data/encounters.gd:36,37,42,47,52,55): build_sequence()에서 "double_charge" 등 behavior 확장 헬퍼를 공용화(또는 begin() 폴백 추가)해 snow_charger 0-Mark 무공격을 해소하고, setup_named() L157의 무조건 maxf(float(row[5]), 3.6)를 제거(또는 원거리/패턴 queued[0] 시에만 3.6m 허용)해 근접 네임드 5종(forest_reaper, forest_bastion, grave_reliquary, swamp_maw, desert_citadel) 헛스윙을 수정하세요.
   - DBG-F091 (game/scripts/enemy.gd:73,190-191,243-253,265): enemy.gd:191에 affix_timer = 14.0을 추가해 aegis 개시 보호막 파괴 1프레임 이중 보호막(51.5% HP)을 차단하고, L243-253 조건에 and not StatusEffects.is_stunned(statuses)를 추가해 기절 중 aegis/vanguard 발동을 차단하세요.
   - 테스트 보강 (game/tests/phase5_encounters_test.gd): 18종 네임드 × cast_index 0..2 전 액션 _zones().size() > 0 및 dist = reach - 0.1 주 공격 contains_point(hero) == true, aegis 보호막 파괴 1프레임 뒤 shield_amount() == 0 및 기절 중 aegis/vanguard 미발동 회귀 단언을 추가하세요.

3. 신규 예고 수변/벽 공정성 (XPF-F019):
   - DBG-F092 (game/scripts/monster_attack.gd:65-88,298-308,318-321,336-356, game/scripts/enemy.gd:812,816,825,830-831,836,840,844,848): absf(spin_speed) > 0.001일 때 초기 1방향 shoreline 영구 절단을 비활성화하고 적중 판정 직전 원점→플레이어 layer 1 벽 레이캐스트로 벽 뒤 피격을 차단하며, L319에서 owner_enemy._clamp_zone_los(owner_enemy.hero.global_position)으로 track_hero 벽 관통 추적을 차단하세요.
   - 테스트 보강 (game/tests/phase5_encounters_test.gd): 실 수변 135도 회전 빔 baked_mesh_max >= beam_len - 0.1, 벽 뒤 회전 빔 hero_hp == 100, 벽 뒤 track_hero crossed_wall == false 회귀 단언을 추가하세요.

[P1 일괄 정비 권장 — Minor 8건]
- DBG-F093 (field_director.gd:410,420-430,441-443,494-527,553-559,638-639,650-653, session.gd:399,477): _clear_wave_markers()를 headroom <= 0 분기 이후로 이동(및 trigger_wave() headroom > 0 확인), L423 next_named_at = elapsed + Encounters.NAMED_COOLDOWN * 0.5 및 호위 본체 결속, L442 is_encounter_safe(spot) 체크, L650-653 비-SAVE_FAILED 단건 pop_front(); continue, session.gd:399,477 _slot == null or _slot.unreadable 가드 추가.
- IMP-F060 (monster_model.gd:175,195-196, enemy.gd:188-189, phase5_encounters_test.gd:111): mark_elite(tint_hex: String = "") 기본값 변경·if not tint_hex.is_empty(): 통일, enemy.gd:188 not affix.is_empty() 전달 및 6종 특성 전원 AffixAura != null 단언 추가.
- IMP-F061 (enemy.gd:144,554-558,942,973, player.gd:1045): player.gd:1045에 or bool(enemy.get("is_named")), enemy.gd:942,973에 and not is_named, enemy.gd:556에 or is_safe(p) 가드 추가.
- DBG-F094 (enemy.gd:91-99,917-924, player.gd:1053-1057): 비우회 보호막 전량 흡수 및 일반 피격에서 pack_alert_timer = maxf(pack_alert_timer, 6.0) + alert_pack(6.0) 호출, player.gd:1053-1057 생존 적 보호막 흡수 시 mark_combat() 호출(spec.md:10 lifesteal/mana_on_hit/상태이상 차단은 유지).
- DBG-F095 (hud_art.gd:284-290,331-340, tests/phase5_combat_ui.gd:131): _location_height() 헬퍼 분리 및 _boss_box() L288 하강 y를 margin + maxf(hero_height(), _location_height()) + 8.0으로 변경, 800x600 여관 버프 st=0 비중첩 회귀 단언 추가.
- IMP-F062 (hud_art.gd:315-320): 보스/네임드 바 제목에 title_font 기준 동적 폰트 피팅(16*text_scale -> 11px) 적용(필요 시 좁은 _boss_box 폭 소폭 확장)으로 1280x720·150% 0/18 절단 및 800x600 가독성 회복.
- IMP-F063 (minimap.gd:26-27,82-91,185-190, hud_art.gd:325-329): minimap.gd에 _guardian_is_named 추가해 #e2a8ff 분기, hud_art.gd:325-329 바 높이 6px + 보호막 상단 2.5px 띠(플레이어 hud_art.gd:183 통일) 분리.
- IMP-F064 (BUILD_GUIDE.md:62; 부수 참고 spec.md:5, IMPLEMENTATION_SUMMARY.md:49): BUILD_GUIDE.md:62를 공식 등록 QA 45종(game/tests/phase5_encounters_test.gd, tests/phase5_combat_ui.gd 포함)·총 46종으로 동기화하고 spec.md:5·IMPLEMENTATION_SUMMARY.md:49 문구도 함께 정비.

Save Schema v5(game/scripts/slot_store.gd 무변경)와 Part A 종결 불변식을 유지하세요. 시정 후 아래 명령으로 전체 회귀·패키지 스모크·벤치마크·성능을 검증하고 Forward+ Vulkan 시각 캡처 2종(art/review/v060_phase5_named_pack.png, art/review/v060_phase5_boss_phase2.png)을 재촬영·검수한 뒤 결과를 기록해 주세요:
- python scripts/build.py --target windows --output <TEMP> --test --smoke (실행 후 <TEMP> 삭제, dist/ 보존, 46/46+ QA PASS 및 PACKED_GLYPHS windows 79 loaded, 0 failures 확인)
- godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1 (assets_valid == true, min_actors == 41, max_actors == 41, exit 0 확인)
- godot --headless --path game --fixed-fps 60 --script tests/fog_of_war_test.gd (유휴 FOG_BENCH inc_p95 < 0.5ms, full_p95 < 2.0ms 무회귀 확인)
```
