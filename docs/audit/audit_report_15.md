# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 6 최종 릴리스 감사 보고서

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **v0.6.0 Phase 6 최종 릴리스 감사** (15차 보고서, 직전 `docs/audit/audit_report_14.md` 이월 5건 및 v0.6.0 최종 성능·패키징·릴리스 게이트 전수 검증) · 2026-12-20 KST |
| **기준 커밋 / 작업본** | `HEAD = 65052a4` (`feat: release Garbage Hero v0.5.0`, `main` 브랜치, `game/project.godot:6` `config/version="0.6.0"`) + 미커밋·미추적 작업본 (본 보고서 작성 직전 `git status --short` **750건**: 수정 **93** · 미추적 **657**; `--untracked-files=all` **779건**: 수정 **93** · 미추적 **686** — 14차 87/648 대비 Phase 6 수정 `+6`[`CHANGELOG.md`, `LESSONS_LEARNED.md`, `README.md`, `art/blender/village_assets.py`, `game/export_presets.cfg`, `game/scripts/world/village_ink.gd`], 미추적 `+38`[`docs/audit/audit_report_14.md`, `tasks/evidence/performance060-release.json`, `art/maps/bake_charts.gd`, `art/review/v060_phase6_field_opt.png`, `game/assets/maps/` 15 PNG + 15 `.import`, `game/scripts/world/painted_solid.gdshader`, `game/scripts/world/painted_solid.gdshader.uid`, `game/scripts/world/village_prop_solid.gdshader`, `game/scripts/world/village_prop_solid.gdshader.uid`]; 본 보고서 작성 후 `git status --short` **751건**[수정 93 · 미추적 658] / `--untracked-files=all` **780건**[수정 93 · 미추적 687]; **`game/scripts/slot_store.gd` 390줄 무변경 [`SHA-256: CD889E66F4CE20AF9A2A3D629E850D16D4BF9684B242D26EAC2B55AF4B901A6F`, Save Schema v5 불변 보존]**) |
| **기준 문서** | `docs/audit/audit_report_14.md`, `docs/audit/audit_report_13.md`, `docs/audit/audit_report_12.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `docs/audit/audit_report_7.md`, `docs/audit/audit_report_5.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md`, `tasks/evidence/performance060-release.json`, `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, 공식 단일 통합 빌드·46종 QA·확장 `.pck` 스모크, 공식 Windows 릴리스 120초 Forward+ Vulkan GPU 벤치마크 독립 재현 [`AMD Radeon 780M Graphics`, `1920×1080`, VSync OFF], 단독 헤드리스 `--benchmark`, 완전 유휴 단독 `FOG_BENCH`, Python 독립 `GDPC` `.pck` 바이너리 파싱, 교차 런타임 프로브 및 Forward+ Vulkan 시각 회귀 캡처 직접 육안 검수) |
| **자산 · 위생 실측** | `game/assets/models/` GLB **309종**(바퀴형 필드 프롭 6종 바이너리 파싱 실측 **`22,884 tris`**: `42,100→22,884` **-45.6%**, `game/assets/models/village/village_carriage.glb` `12,240 tris` 보존), `game/assets/ui/items/item_000.png`~`game/assets/ui/items/item_134.png` **135종**, `game/assets/ui/glyphs/` SVG **79종**(79/79 `.import`), `game/assets/maps/` 사전 구움 PNG **15종**(마을 1 `768×604` · 필드 6 `1024×896` · 실내 8 `512×448`, 15/15 `.import` `compress/mode=0`), `game/` 내 `.blend`·`.pyc`·`override.cfg` **0건**, 전체 `game/scripts/` 45스크립트 **`STRAY_KO_IN_UI=0`**, `dist/` v0.6.0 오염 **0건**, `docs/audit/audit_report_1.md`~`docs/audit/audit_report_14.md` 무변경 |
| **공식 빌드 · 46종 QA · 확장 `.pck` 스모크** | `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` 독립 실행 → **`BUILD_RC=0`**, 소요 **`435.76s`** (7분 15.8초; 14차 `821.930s` 대비 **1.89× 단축**), 로그 **`4,282`줄**, **`STRICT_HITS=0`** (`SCRIPT ERROR:`/`ERROR:`/`WARNING:`/`FAIL` **0건**), 공식 QA **46/46 PASS (`0 failures`)** (등록 45종 + `tests/benchmark_cancel.gd` [`actors=41`]), ZIP `GarbageHero-v0.6.0-windows-x86_64.zip` (`254,416,224` B, 7 entries), EXE SHA-256 `D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562` · PCK SHA-256 `DF137C4783F4EE3355DA6EF900B3F733B8530652C9A502D6DFCFACC1E9BF6976`(코더 기록과 100% 바이트 일치), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, 독립 `GDPC` 파싱 **1,985엔트리** 누출 **0건**(`.mcp=0`, `tests=0`, `blend=0`), `<TEMP>` 삭제 완료(`CLEANED_EXISTS=False`), `dist/` 보존 |
| **공식 120초 GPU 벤치마크 · 헤드리스 · `FOG_BENCH`** | **공식 Windows 릴리스 120초 GPU 벤치마크** (`GarbageHero.exe`, `debug_build=false`, `editor_binary=false`, `AMD Radeon 780M Graphics`, `1920×1080`, `forward_plus`, VSync OFF, 지옥 3 · 화산 41액터, `warmup_s=30`, `sample_s=120`, `assets_valid=true`): 코더 증빙(`tasks/evidence/performance060-release.json`) `frames=12,542, median_ms=9.518,` **`p95_ms=14.608` (`≤ 16.7ms` PASS)**, `p99_ms=16.650` · **감사관 독립 재현**(`BENCH_RC=0`, `WALL_S=159.471s`, `LOG_ERRORS=0`) `frames=11,173, median_ms=10.652,` **`p95_ms=16.601` (`≤ 16.7ms` PASS, v0.5.0 `18.410ms` 대비 -9.8%)**, `p99_ms=19.678` (-29.4%), `action_signals` 100% 결정론적 일치; **단독 헤드리스 `--benchmark`**: `rc=0` (`11.626s`, `assets_valid=true`, `min/max_actors=41`, `frames=136`, `median_ms=5.215`, `p95_ms=21.309`, `version="0.6.0"`); **완전 유휴 단독 `FOG_BENCH`**: `rc=0` (`0.411s`, `33/0`, **`inc_median_ms=0.035 / inc_p95_ms=0.060 (<0.5ms)`**, **`full_median_ms=0.643 / full_p95_ms=0.771 (<2.0ms)`**) |
| **기존 이월 5건 + 관찰 2건 추적** | 기존 이월 **5건**(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`) **5/5 (100%) 전원 `Resolved`** (`Partially Resolved` 0, `Still Open` 0, `Regressed` 0) + 기존 비차단 관찰 **2건**(`IMP-F065`, `IMP-F043`) **`Verified` *(Obs 유지)***; Phase 5 `XPF-F017`~`XPF-F019` 3/3 `Resolved` 및 Part A 7/7 무회귀 유지 |
| **15차 신규 발견 (7건)** | **7건** = 비차단 `Minor` Known Issues **5건** (**`IMP-F066`**, **`IMP-F067`**, **`DBG-F097`**, **`DBG-F098`**, **`SEC-F016`**) + 비차단 `Info` Observations **2건** (**`DBG-F099`**, **`SEC-F017`**); 신규 `Critical` **0건**, 신규 `Major` **0건**, 실물 `.pck`/세이브 보안 누출 **0건**, 활성 Cross-Pass Conflicts **0건** (다음 미사용 ID `XPF-F020`), `Needs Spec Clarification` **0건**, 오탐 **0건** (후보 4건 교차 프로브 기각), 기존 테스트 약화 **0건** |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` §9·§16·§17 기준 · `Repeated Failure Diagnosis`: **`Continue`** — Critical **0**, 활성 Major **0**, 실물 보안·패키징 누출 **0**, `Needs Spec Clarification` **0**, 활성 Cross-Pass Conflicts **0**, 기존 이월 **5/5 `Resolved`**, 공식 46/46 QA·확장 `.pck` 스모크·독립 120초 GPU 벤치마크(`p95=16.601ms ≤ 16.7ms`)·헤드리스 벤치·유휴 `FOG_BENCH`·시각 회귀 4종·Save Schema v5 불변 보존 전수 통과; 신규 비차단 `Minor` Known Issues **5건**은 §9에 따라 Section 8.2 `Known Issues`로 명시 이관하며 `v0.6.0` 공개 태그 푸시 직전 경량 프리-릴리스 폴리시 일괄 반영을 강하게 권고함) |

### Phase 6 최종 감사 상태 전이 요약표 (기존 이월 5건 + 관찰 2건 + 15차 신규 7건 + Cross-Pass Conflicts 0건)

| 구분 | 직전 상태 (`audit_report_14` 이전) | 15차 Phase 6 감사 상태 | 건수 | 해당 Finding ID |
| --- | --- | --- | ---: | --- |
| **Pass 1 기존 관찰 (2건)** | `Verified` *(Obs)* 2 (`Info` 2) | **`Verified` *(Obs 유지)* 2** | **2** | `IMP-F065` (13~14차), `IMP-F043` (9~14차) |
| **Pass 2 기존 이월 (4건)** | `Needs Fix` 1 (`Minor` 1) / `Deferred` 3 (`Major` 1, `Minor` 1, `Info` 1) | **`Resolved` 4 (4/4 100%)** | **4** | **`DBG-F096`** (`Minor`), **`DBG-F054`** (`Minor`), **`DBG-F064`** (`Info`), **`DBG-F036`** (`Major`) |
| **Pass 3 기존 이월 (1건)** | `Deferred` 1 (`Info` 1) | **`Resolved` 1 (1/1 100%)** | **1** | **`SEC-F007`** (`Info`) |
| **기존 추적 합계 (7건)** | **이월 5 (`Major` 1, `Minor` 2, `Info` 2) + Obs 2 (`Info` 2)** | **`Resolved` 5 / `Verified` *(Obs)* 2** | **7** | **이월 5/5 (100%) 해소, `Partially Resolved` 0, `Still Open` 0, `Regressed` 0** |
| **15차 신규 Pass 1 (2건)** | — *(신규)* | **`Needs Fix` *(Known)* 2** | **2** | Known (`Minor`): **`IMP-F066`**, **`IMP-F067`** |
| **15차 신규 Pass 2 (3건)** | — *(신규)* | **`Needs Fix` *(Known)* 2 / `Verified` *(Obs)* 1** | **3** | Known (`Minor`): **`DBG-F097`**, **`DBG-F098`** / Obs (`Info`): **`DBG-F099`** |
| **15차 신규 Pass 3 (2건)** | — *(신규)* | **`Needs Fix` *(Known)* 1 / `Verified` *(Obs)* 1** | **2** | Known (`Minor`): **`SEC-F016`** / Obs (`Info`): **`SEC-F017`** |
| **15차 신규 Individual 합계 (7건)** | — *(신규)* | **`Needs Fix` *(Known)* 5 / `Verified` *(Obs)* 2** | **7** | **Critical 0 / Major 0 / Minor 5 (Known) / Info 2 (Obs)** |
| **Phase 6 추적 + 신규 총괄 (14건)** | 기존 7 + 신규 7 | **`Resolved` 5 / `Needs Fix` *(Known)* 5 / `Verified` *(Obs)* 4** | **14** | 기존 7 (`5 Resolved + 2 Obs`) + 신규 7 (`5 Known + 2 Obs`) = **14** |
| **Cross-Pass Conflicts (별도)** | Phase 5 `XPF-F017`~`019` `Resolved` 3 | **활성 0건** *(다음 ID `XPF-F020`)* | **0** | 신규 Cross-Pass Conflicts **0건** (Phase 5 3/3 `Resolved` 무회귀 유지) |

### 15차 Phase 6 Pass별 · 심각도별 집계 (신규 Individual 7건 + 기존 이월 5건 해소 · Obs 2건 유지)

| Audit Pass | Critical | Major | Minor | Info | 신규 합계 | 기존 추적 결과 (7건) | 활성 잔여 (비차단 Known · Obs 포함) | 15차 신규 ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- | --- |
| Pass 1: Implementation Review | 0 | 0 | **2** *(Known)* | 0 | **2** | Obs 2 유지 (`IMP-F065`, `IMP-F043`) | 차단 **0** / 비차단 Known **2** (`IMP-F066`, `IMP-F067`) / Obs **2** (`IMP-F065`, `IMP-F043`) | `IMP-F066` ~ `IMP-F067` |
| Pass 2: Debug Review | 0 | 0 | **2** *(Known)* | **1** *(Obs)* | **3** | 이월 **4/4 `Resolved`** (`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`) | 차단 **0** / 비차단 Known **2** (`DBG-F097`, `DBG-F098`) / Obs **1** (`DBG-F099`) | `DBG-F097` ~ `DBG-F099` |
| Pass 3: Security & Packaging Review | 0 | 0 | **1** *(Known)* | **1** *(Obs)* | **2** | 이월 **1/1 `Resolved`** (`SEC-F007`) | 차단 **0** / 실물 누출 **0** / 비차단 Known **1** (`SEC-F016`) / Obs **1** (`SEC-F017`) | `SEC-F016` ~ `SEC-F017` |
| **15차 신규 Individual 합계** | **0** | **0** | **5** | **2** | **7** | **이월 5/5 `Resolved` + Obs 2 유지** | **차단 0 / 비차단 Known 5 (`Minor`) / 비차단 Obs 4 (`Info`)** | **신규 7 (`2 + 3 + 2 = 7`)** |
| Cross-Pass Conflicts *(별도 집계)* | — | **0** | — | — | **0** | Phase 5 `XPF-F017`~`019` 3/3 `Resolved` 유지 | **활성 충돌 0건** *(다음 ID `XPF-F020`)* | 없음 |

### 15차 Phase 6 Status별 집계 (`AI_AUDIT_DOC_STANDARD.md` Section 7 / 16 기준, 기존 추적 7건 + 신규 7건 = 14건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Resolved` *(`Verified` 전환 종결)* | **5** | **Major 1**, **Minor 2**, **Info 2** | **Major (1/1)**: `DBG-F036` / **Minor (2/2)**: `DBG-F096`, `DBG-F054` / **Info (2/2)**: `DBG-F064`, `SEC-F007` |
| `Needs Fix` *(비차단 Known Issue)* | **5** | **Minor 5** | **`IMP-F066`** (`README.md` 안내 불일치), **`IMP-F067`** (`CHANGELOG.md:15` 상대 링크 404 · `BUILD_GUIDE.md:25` 구버전 예시), **`DBG-F097`** (`minimap.gd` `_draw_sig` 상자/표석 상태 누락), **`DBG-F098`** (`fields.gd` 64m 셀 `visibility_range_end=76.0` 시각 팝인), **`SEC-F016`** (`tests/packaged_glyphs.gd` `.pck` 검증 False-Green 사각지대) |
| `Verified` *(비차단 Observation)* | **4** | **Info 4** | **15차 신규 (2)**: **`DBG-F099`** (`tests/area_map.gd` 사전 구움 지도 픽셀 동치/`CompressedTexture2D` 미단언), **`SEC-F017`** (`tasks/volume_up_060.md` 로컬 절대경로 6건) / **기존 유지 (2)**: `IMP-F065`, `IMP-F043` |
| `Partially Resolved` | **0** | — | 없음 |
| `Still Open` | **0** | — | 없음 |
| `Regressed` | **0** | — | 없음 |
| `Needs Documentation Recovery` | **0** | — | 없음 |
| `Needs Spec Clarification` | **0** | — | 없음 |
| `Accepted Risk` | **0** | — | 없음 *(신규 위험 수용 0건)* |
| `Deferred to Later Phase` *(15차 신규)* | **0** | — | 신규 0건 *(기존 Phase 6 장기 이월 4건 + 14차 Known 1건 모두 5/5 `Resolved` 종결)* |
| `Rejected as False Positive` | **0** | — | 없음 *(오탐 0건 — 검증 후보 4건은 교차 프로브로 사전 기각 완료, Section 1.4·4.3 참조)* |
| `Hold` *(개별 Finding)* | **0** | — | 없음 *(최종 판정 `PASS`)* |
| **Phase 6 총괄 합계 (기존 7 + 신규 7)** | **14** | **Critical 0 / Major 1(해소) / Minor 7(2 해소 · 5 Known) / Info 6(2 해소 · 4 Obs)** | **전수 일치 (`5 + 5 + 4 = 14`; 기존 7 + 신규 7 = 14)** |
| *(별도 집계)* Cross-Pass Conflicts | **0** *(활성)* | — | 활성 충돌 **0건** (Phase 5 `XPF-F017`~`019` 3/3 `Resolved` 유지; 다음 ID `XPF-F020`) |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트 + GitHub Actions 릴리스 워크플로)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `game/project.godot:5-6` `config/name="고물용사 · Garbage Hero"`, **`config/version="0.6.0"`**)
  - 데이터 정의: JSON (`game/data/item_catalog.json`, 135도안), GDScript 데이터 모듈(`game/data/encounters.gd`, `game/data/status_effects.gd`, `game/data/loot_rules.gd`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/combat_moves.gd`, `game/data/inn_rules.gd`, `game/data/region_contracts.gd`, `game/data/monsters.gd`, `game/data/difficulty_rules.gd`), 한국어 번역 리소스(`game/data/expedition_ko.tres`, `game/data/monsters_ko.tres`, `game/data/hud_ko.tres`, `game/data/map_ko.tres`, `game/data/potion_ko.tres`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/session_ko.tres`)
  - 셰이더: Godot Shader Language 7종 (`game/scripts/world/contact.gdshader`, `game/scripts/world/landscape.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/painted_solid.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/village_prop_solid.gdshader`, `game/scripts/world/water.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Godot 사전 구움 도구 (`art/maps/bake_charts.gd`), Blender 5.2 스크립트 (`art/blender/village_assets.py`, `art/blender/field_props_v060.py`, `art/blender/village_assets_v060.py`, `art/blender/village_npcs.py`)
  - 렌더링 백엔드: Forward+ Vulkan (`AMD Radeon 780M Graphics`, `1920×1080` 공식 120초 GPU 벤치마크·시각 회귀·팝인/그림자 픽셀 대조 실측), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저 없음. 공식 Godot `4.7.2.stable.official.ed1daf0bf` 단일 바이너리·릴리스 템플릿 및 Python 표준 라이브러리 기반 빌드/검증 스크립트 사용.
- **자산 · 위생 실측 (v0.6.0 Phase 6 최종)**:
  - 3D GLB 에셋: `game/assets/models/` 전체 **309종 GLB**. 바퀴형 필드 프롭 6종 바이너리 파싱 실측 총 **`22,884 tris`** (`game/assets/models/field/prop_wrecked_wagon.glb` `4,608`, `game/assets/models/field/prop_broken_cart.glb` `2,016`, `game/assets/models/field/prop_forest_log_wagon.glb` `4,288`, `game/assets/models/field/prop_desert_caravan_wreck.glb` `3,540`, `game/assets/models/field/prop_grave_hearse_wreck.glb` `4,176`, `game/assets/models/field/prop_volcano_minecart.glb` `4,256` — 기존 `42,100` 대비 **`-45.6%`**); 마을 히어로 에셋 `game/assets/models/village/village_carriage.glb` **`12,240 tris`** 보존.
  - 2D 아이템 아이콘: `game/assets/ui/items/item_000.png` ~ `game/assets/ui/items/item_134.png` **135종** (`384×384` RGBA).
  - UI SVG 글리프: `game/assets/ui/glyphs/` 총 **79종 SVG** (`.import` 79/79 완비, Windows `.pck` 스모크 `79 loaded, 0 failures`, `GDPC` 파싱 `.svg.import` 79 + `.ctex` 79).
  - 사전 구움 고해상도 지도: `game/assets/maps/` 총 **15종 PNG** (`town.png` `768×604`, `field_0.png`~`field_5.png` 6종 `1024×896`, `interior_shop.png`·`interior_inn.png`·`interior_elder.png`·`interior_chest.png`·`interior_house_1.png`~`interior_house_4.png` 8종 `512×448`; 15/15 `.import` `compress/mode=0` 무손실 설정).
  - 위생 및 i18n: `game/` 내 `.blend`·`.pyc`·`override.cfg` **0건**, 전체 `game/scripts/` 45스크립트 **`STRAY_KO_IN_UI=0`**, `dist/` v0.6.0 오염 **0건**, `docs/audit/audit_report_1.md`~`docs/audit/audit_report_14.md` 무변경.
  - Save Schema v5 불변 보존: `game/scripts/slot_store.gd` **390줄**, `SCHEMA = 5`, `MAGIC = "GH01"`, **`SHA-256: CD889E66F4CE20AF9A2A3D629E850D16D4BF9684B242D26EAC2B55AF4B901A6F`** (Phase 5~6 전 기간 0바이트 무변경).
- **최종 릴리스 감사 범위 및 읽기 전용 무오염 준수**:
  - 본 **15차 v0.6.0 Phase 6 최종 릴리스 감사**는 `docs/audit/audit_report_14.md`의 이월 5건(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`) 및 비차단 관찰 2건(`IMP-F065`, `IMP-F043`) 전수 추적, v0.6.0 최종 릴리스 문서(`README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`, `IMPLEMENTATION_SUMMARY.md`, `LESSONS_LEARNED.md`, `spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `.github/workflows/build-release.yml`) 양방향 동기화, 공식 단일 통합 Windows 빌드·**46종 QA**·확장 `.pck` 스모크, **공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현**, 단독 헤드리스 `--benchmark`, 완전 유휴 `FOG_BENCH`, 독립 Python `GDPC` `.pck` 바이너리 검사, 교차 런타임/Forward+ Vulkan 픽셀 프로브, 시각 회귀 4종 직접 육안 검수, 테스트 비약화 감사를 전수 수행했습니다.
  - `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 감사 전 과정에서 기존 프로젝트 소스·테스트·문서·설정·에셋·`dist/`·`docs/audit/audit_report_1.md`~`docs/audit/audit_report_14.md`를 단 1바이트도 수정·삭제하지 않았으며, Windows 패키징 출력 및 임시 프로브는 격리 임시 디렉터리(`<TEMP>`)에서 실행 후 삭제(`CLEANED_EXISTS=False`)했습니다.

### 1.2 점검 문서 및 누락 문서 (`AI_AUDIT_DOC_STANDARD.md` Section 2 대조)

| 구분 | 문서 경로 | Phase 6 최종 릴리스 감사 활용 및 동기화 확인 |
| --- | --- | --- |
| **직전·연계 감사 기준** | `docs/audit/audit_report_14.md`, `docs/audit/audit_report_13.md`, `docs/audit/audit_report_12.md`, `docs/audit/audit_report_9.md`, `docs/audit/audit_report_8.md`, `docs/audit/audit_report_7.md`, `docs/audit/audit_report_5.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | 이월 5건(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`)·관찰 2건(`IMP-F065`, `IMP-F043`) 원제·완료 조건·`v0.5.0` GPU 벤치마크 기준선(`p95=18.410ms`) 및 마지막 ID(`IMP-F065`, `DBG-F096`, `SEC-F015`, `XPF-F019`) 연속성 확인 |
| **점검 완료 (현행 기획 · 실측)** | `tasks/volume_up_060.md`, `tasks/evidence/performance060-release.json` | Section 10(`420-461`행) Phase 6 성능·사전 구움·패키징·최종 검증 기록 및 코더 공식 120초 GPU 실측 JSON(`p95_ms=14.608`, `frames=12,542`)과 감사관 독립 재현 대조 *(로컬 엔진 절대경로 6건은 신규 `SEC-F017` 관찰 기록)* |
| **점검 완료 (제품 · 설계 · 기록)** | `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `LESSONS_LEARNED.md` | `IMPLEMENTATION_SUMMARY.md:66-77` Phase 6 요약·`LESSONS_LEARNED.md:23-29` v0.6.0 교훈 반영 확인; `spec.md:5,9` Save Schema v5·단독 보스 소환수 즉시 정리 계약(`DBG-F096` 해소) 일치 확인 |
| **점검 완료 (사용자 · 배포 · CI)** | `README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`, `.github/workflows/build-release.yml`, `game/export_presets.cfg`, `scripts/build.py`, `scripts/install_ci_godot.py` | `v0.6.0` 버전 일치(`game/project.godot:6`, `CHANGELOG.md:3`) 및 `.github/workflows/build-release.yml:83,94` 태그 릴리스 노트 추출 경로 대조 → `README.md:7,50,68` 사용자 안내 불일치(**`IMP-F066`**) 및 `CHANGELOG.md:15` 상대 링크 404·`BUILD_GUIDE.md:25` 구버전 예시(**`IMP-F067`**) 발굴 |
| **점검 완료 (거버넌스 · 라이선스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `LICENSE`, `NOTICE`, `licenses/Godot-COPYRIGHT.txt`, `licenses/Godot-LICENSE.txt`, `game/assets/fonts/OFL.txt` | D3D 프로토콜, UTF-8 무BOM·LF·i18n 외부화(`STRAY_KO_IN_UI=0`), 배포 ZIP 라이선스 5종 동봉 확인 및 3-Pass 최종 감사 규격 100% 준수 |
| **누락 문서 (Missing Inputs)** | ADR 디렉터리 · 칸반 보드(kanban_board) · 보안 정책서(SECURITY) · 감사 로드맵(audit_roadmap) | 저장소 정책(`spec.md:200`)상 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`game/export_presets.cfg`, `docs/audit/audit_report_1.md`~`docs/audit/audit_report_14.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 750건 [수정 93 · 미추적 657] / `--untracked-files=all`: 779건 [수정 93 · 미추적 686])

> 본 보고서(`docs/audit/audit_report_15.md`) 작성 직전 기준(`HEAD = 65052a4`). 기본 `git status --short`에서는 신규 미추적 디렉터리 2곳(`art/maps/` 1파일, `game/assets/maps/` 30파일)이 디렉터리 단위로 접혀 **750건**(수정 **93** · 미추적 **657**)으로 표시되며, 개별 파일 전개(`--untracked-files=all`) 기준 **779건**(수정 **93** · 미추적 **686**; `686 - 31 + 2 = 657`)입니다. 직전 14차(수정 87 · 미추적 648) 대비 Phase 6에서 정확히 **수정 `+6`개** · **미추적 `+38`개**가 추가되었습니다. 본 보고서 작성 후 `git status --short` **751건**(수정 93 · 미추적 658) / `--untracked-files=all` **780건**(수정 93 · 미추적 687)이 됩니다. **`game/scripts/slot_store.gd`**는 Phase 5~6 전 기간 중 **0바이트 무변경(390줄 유지, `SHA-256: CD889E66F4CE20AF9A2A3D629E850D16D4BF9684B242D26EAC2B55AF4B901A6F`, Save Schema v5 보존)**입니다.

- **수정 파일 (93개 — 14차 87개 + Phase 6 신규 수정 `+6`개)**:
  - **기준 · 릴리스 문서 (8 — `+3`: `CHANGELOG.md`, `LESSONS_LEARNED.md`, `README.md`)**: `BUILD_GUIDE.md`, **`CHANGELOG.md`**, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, **`LESSONS_LEARNED.md`**, **`README.md`**, `designs.md`, `spec.md`
  - **프로젝트 설정 · 내보내기 · 빌드 스크립트 (3 — `+1`: `game/export_presets.cfg`)**: `game/project.godot` (`config/version="0.6.0"`), **`game/export_presets.cfg`**, `scripts/build.py` (공식 등록 QA **45종** + `tests/benchmark_cancel.gd` = **46종**, 확장 `.pck` 스모크)
  - **데이터 · 번역 (14 — 14차와 동일)**: `game/data/combat_moves.gd`, `game/data/expedition_ko.tres`, `game/data/hud_ko.tres`, `game/data/item_catalog.json`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/monsters_ko.tres`, `game/data/potion_ko.tres`, `game/data/potions.gd`, `game/data/progression.gd`, `game/data/progression_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`, `game/data/session_ko.tres`
  - **게임 런타임 소스 (30 — `+1`: `game/scripts/world/village_ink.gd`)**:
    - `game/scripts/` (22): **`area_map.gd`**, **`enemy.gd`**, `equipment.gd`, **`field_director.gd`**, `guardian_poi.gd`, `hero_projectile.gd`, `hud.gd`, `hud_art.gd`, `hud_growth.gd`, `hud_potion.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, **`main.gd`**, **`monster_attack.gd`**, **`monster_model.gd`**, `player.gd`, `runtime_benchmark.gd`, `session.gd`, `slot_store.gd` *(Phase 5~6 무변경, 390줄·Schema v5 유지)*, **`world.gd`**
    - `game/scripts/world/` (8): `collision_surface.gd`, **`field_layout.gd`**, **`fields.gd`**, `height.gd`, **`scenery_mesh.gd`**, **`terrain.gd`**, `village.gd`, **`village_ink.gd`**
  - **테스트 (27 — 14차와 동일 목록 내 Phase 6 보강)**:
    - `game/tests/` (18): `appraisal_test.gd`, `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `equipment_test.gd`, `expansion_030_test.gd`, `expansion_session_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `potions_test.gd`, `progression_test.gd`, `quest_book_test.gd`, `save_guard_test.gd`, `session_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (9): **`area_map.gd`**, `field_services_input.gd`, `jobs_combat.gd`, **`packaged_glyphs.gd`**, `potion_input.gd`, `progression_input.gd`, `retry_cleave.gd`, `title_flow.gd`, `ui_030.gd`
  - **자산 도구 · UI 글리프 · 시각 캡처 리뷰 (11 — `+1`: `art/blender/village_assets.py`)**: **`art/blender/village_assets.py`**, `art/blender/village_npcs.py`, `art/review/map_forest.png`, `art/review/map_town.png`, `art/ui_workshop/build_glyphs.py`, `game/assets/ui/glyphs/bow.svg`, `game/assets/ui/glyphs/potion.svg`, `game/assets/ui/glyphs/search_field.svg`, `game/assets/ui/glyphs/shield.svg`, `game/assets/ui/glyphs/skill_point.svg`, `game/assets/ui/glyphs/staff.svg`
  - *(수정 합계 검산: `8 + 3 + 14 + 30 + 27 + 11 = 93`)*
- **신규 미추적 파일 (개별 전개 686개 — 14차 648개 + Phase 6 `+38`개)**:
  - **기획서 · 성능 실측 증빙 (2 — `+1`)**: `tasks/volume_up_060.md`, **`tasks/evidence/performance060-release.json`**
  - **과거 감사 보고서 (10 — `+1`: `docs/audit/audit_report_14.md`)**: `docs/audit/audit_report_5.md` ~ `docs/audit/audit_report_14.md`
  - **Phase 2~6 신규 런타임 · 셰이더 · 테스트 (28 — `+4`)**:
    - 데이터 (6): `game/data/inn_rules.gd`, `game/data/inn_rules.gd.uid`, `game/data/status_effects.gd`, `game/data/status_effects.gd.uid`, `game/data/encounters.gd`, `game/data/encounters.gd.uid`
    - 런타임 스크립트 · Early-Z 셰이더 (12 — `+4`): **`game/scripts/minimap.gd`**, `game/scripts/minimap.gd.uid`, `game/scripts/world/fog_of_war.gd`, `game/scripts/world/fog_of_war.gd.uid`, `game/scripts/world/village_interior.gd`, `game/scripts/world/village_interior.gd.uid`, `game/scripts/world/village_layout.gd`, `game/scripts/world/village_layout.gd.uid`, **`game/scripts/world/painted_solid.gdshader`**, **`game/scripts/world/painted_solid.gdshader.uid`**, **`game/scripts/world/village_prop_solid.gdshader`**, **`game/scripts/world/village_prop_solid.gdshader.uid`**
    - 테스트 (10): `game/tests/fog_of_war_test.gd`, `game/tests/fog_of_war_test.gd.uid`, `game/tests/phase4_combat_test.gd`, `game/tests/phase4_combat_test.gd.uid`, **`game/tests/phase5_encounters_test.gd`**, `game/tests/phase5_encounters_test.gd.uid`, `tests/minimap_fow.gd`, `tests/phase4_ui_input.gd`, `tests/phase5_combat_ui.gd`, `tests/village_interiors.gd`
  - **시각 캡처 리뷰 (17 — `+1`)**: Phase 1~5 16종 + Phase 6 **`art/review/v060_phase6_field_opt.png`**
  - **사전 구움 지도 생성 도구 (1 — `+1`)**: **`art/maps/bake_charts.gd`**
  - **Blender 생성 스크립트 · 원본 (54)**: `art/blender/field_props_v060.py` + `art/blender/field/` (31 `.blend`), `art/blender/village_assets_v060.py` + `art/blender/village/` (21 `.blend`)
  - **사전 구움 고해상도 지도 에셋 (30 — `+30`)**: **`game/assets/maps/`** 15 PNG + 15 `.import` (`town.png`, `field_0.png`~`field_5.png`, `interior_shop.png`, `interior_inn.png`, `interior_elder.png`, `interior_chest.png`, `interior_house_1.png`~`interior_house_4.png` 및 각 `.png.import`)
  - **게임 3D/2D 에셋 (544)**: `game/assets/models/field/` (186; 바퀴형 필드 프롭 6종 `detail='field'` 재생성 반영), `game/assets/models/village/` (126), `game/assets/models/items/` (90), `game/assets/ui/items/` (90), `game/assets/ui/glyphs/` (52)
  - *(미추적 합계 검산: `2 + 10 + 28 + 17 + 1 + 54 + 30 + 544 = 686`; 총합 `93 + 686 = 779`; `git status --short` 접힘 검산 `686 - 31 + 2 = 657`, 총합 `93 + 657 = 750`)*
- **교차 점검한 무변경 핵심 파일 (세이브 · CI/CD · 격리 · 라이선스)**:
  - `game/scripts/slot_store.gd` *(Phase 5~6 diff 0바이트, 390줄 유지)*, `game/.mcp/.gdignore`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`, `LICENSE`, `NOTICE`, `licenses/Godot-COPYRIGHT.txt`, `licenses/Godot-LICENSE.txt`, `game/assets/fonts/OFL.txt`

### 1.4 Cases Checked (Phase 6 최종 릴리스 감사 전수 점검 케이스 및 기각된 후보 4건)

1. **문서 · 릴리스 계약 · 사용자 가이드 양방향 감사 (Pass 1)**:
   - `game/project.godot:6` (`0.6.0`) ↔ `CHANGELOG.md:3` ↔ `.github/workflows/build-release.yml:83,94` 태그 릴리스 노트 추출 경로 대조 → `CHANGELOG.md:15` GitHub Releases 상대 링크 404 및 `BUILD_GUIDE.md:25` `v0.3.0` 예시 잔존 발굴(**`IMP-F067`**).
   - `README.md:7,50,68` ↔ `game/data/hud_ko.tres:454,456,458` · `game/data/progression.gd:40-41` · `game/project.godot:34-37` · `game/scripts/world/village_layout.gd:6,14,39` · `game/scripts/player.gd:18-19` · `art/review/map_town.png` 대조 → 여관 버프 정식 명칭(`튼튼한 식사`/`맑은 집중`/`가벼운 발걸음`)·`Q/E/R/T` 4슬롯·단축키 `1/2/3`·`N`·마차 위치(오른쪽) 불일치 발굴(**`IMP-F066`**).
   - 기존 관찰 2건(`IMP-F065`, `IMP-F043`) 현 설계 및 런타임 유지 확인(`Verified` *[Obs 유지]*).
2. **이월 4건 해소 · 런타임/렌더링 성능 · 교차 프로브 감사 (Pass 2)**:
   - **`DBG-F096`**: `game/scripts/field_director.gd:285-289,462-463` 단독 보스 고유 `pack_id` 초기화 + `game/tests/phase5_encounters_test.gd:745-756` (`622/0`) + 독립 프로브 `PROBE_DBG_F096` (`pack_id=62dd60860f95cc6d2dea719b-boss-17 before=3 after=0`) 완전 해소 확인.
   - **`DBG-F054`**: 바퀴형 필드 프롭 6종 GLB 바이너리 삼각형 파싱(`42,100→22,884 tris`, -45.6%) + `village_carriage.glb`(`12,240 tris`) 보존, MultiMesh 64m 셀/8m 공간 해시/68m 컬링, `scenery_mesh.gd` 32m 셀, `terrain.gd` `PackedByteArray`+차분 법선+76m `WalkableRidge`, `world.gd` 5m `clustered_sites` 해시, `world_test.gd` `210,869/0`, 공식 통합 빌드 `821.9→435.76s` 검증 완료. 단, 64m MultiMesh 셀 확대 대비 `fields.gd:1060` `visibility_range_end = 76.0` 미상향으로 인한 화면 내 시각 팝인을 실 `1920×1080` Forward+ Vulkan 픽셀 대조(`VK2_R4`, `VK2_EXACT_CUTOFF`)로 실증해 신규 비차단 `Minor` Known Issue **`DBG-F098`**으로 분리.
   - **`DBG-F064`**: `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` (100% 비트 일치), `use_prebaked=true` 15/15 `CompressedTexture2D` / `false` 15/15 `ImageTexture`, 총 로딩 시간 `7,723.02ms → 163.80ms` (**47.1× 단축**: 마을 `419.71→3.55ms` [118×], 필드 `841.46~1,115.15→20.34~27.79ms` [34~49×], 실내 8종 `1,512.91→14.03ms` [108×]) 검증 완료. 향후 stale PNG 자동 탐지를 위해 `tests/area_map.gd:83-95` 보강 관찰을 **`DBG-F099`**로 분리.
   - **`DBG-F036`**: `SHADOW_ORTHOGONAL`, Early-Z 전용 셰이더 2종(`painted_solid.gdshader`, `village_prop_solid.gdshader`), `world.gd` 캐시·무할당 `movement_speed_at()`, `enemy.gd` `max_slides=3`·정지 스킵, `monster_model.gd`/`monster_attack.gd`/`main.gd`/`minimap.gd` 최적화 및 `runtime_benchmark.gd` 무변경 확인. 갓 빌드한 `GarbageHero.exe`로 **공식 120초 GPU 벤치마크 독립 재현(`p95_ms=16.601 ≤ 16.7ms`, `action_signals` 100% 일치)** 통과. 단, `minimap.gd:126-137` `_draw_sig` 해시 최적화에서 보물 상자 개봉(`c.opened`)·표석 활성(`wp.active`) 상태 변화가 누락되어 정지 상태에서 마커 색상이 갱신되지 않는 엣지를 `PROBE_MINIMAP_CACHE`·`PROBE_MINIMAP_WP`로 실증해 신규 비차단 `Minor` Known Issue **`DBG-F097`**로 분리.
3. **보안 · 패키징 · `GDPC` 바이너리 · 로컬 경로 위생 감사 (Pass 3)**:
   - **`SEC-F007`**: `game/export_presets.cfg:8,24` Windows/Linux 대칭 `exclude_filter="tests/*,.mcp/*,*.blend,*.blend1"` 및 확장 `.pck` 스모크 적용 확인. 독립 Python `GDPC` 바이너리 파싱(`file_count=1,985`)에서 실물 `GarbageHero.pck`의 `.mcp=0`, `tests=0`, `*.blend*=0`, `maps=15+.ctex 15`, `glyphs=79+.ctex 79`, `items=135`, `models=309`, `.gdc=57`, raw `.gd=0`을 직접 증명해 **`SEC-F007` `Resolved`** 판정.
   - 다만 `PROBE_PCK_ISO` 격리 마운트 프로브로 `tests/packaged_glyphs.gd:3-22,41-51,58-70`의 검증 사각지대(`FileAccess.get_file_as_string("res://scripts/hud_shell.gd")` 항상 `""`, `_scan_forbidden_blend()` `.godot/imported/` 918엔트리 및 `*.blend2+` 미스캔, `tests/` 2개·`.mcp/` 구 파일명 표본 편중)를 실증해 신규 비차단 `Minor` Known Issue **`SEC-F016`**으로 분리.
   - 공개 문서 8종 내 로컬 경로·비밀값/PII 0건 확인, 작업 기록 `tasks/volume_up_060.md:255,290,325,354,389,451` 내 개발자 로컬 엔진 절대경로 6건을 신규 `Info` Observation **`SEC-F017`**로 분리.
4. **기각된 후보 4건 (독립 프로브 반증 완료 · 오탐 0건)**:
   - **`SHADOW_ORTHO_CUTOFF` 기각**: `game/scripts/world.gd:473-474`의 `directional_shadow_max_distance` (`28`/`40`)가 원거리 그림자를 절단할 우려를 실 Forward+ Vulkan 픽셀 대조로 검증한 결과, 양성 대조군(`5m`/`10m`) 포함 전원 `0 px` 변화(`PROBE_VK_SHADOW_OUTDOOR R4 (76,20) diff_40_vs_90=0, diff_40_vs_10=0`; `PROBE_VK_SHADOW_INDOOR inn (0,3.5) diff_28_vs_60=0, diff_28_vs_5=0`) → Godot 4.7.2 `PROJECTION_ORTHOGONAL` 카메라는 `directional_shadow_max_distance`를 무시하므로 결함 없음.
   - **`ENEMY_OPT_EDGE` 기각**: `game/scripts/enemy.gd:302-315` 정지 적 `move_and_slide()` 스킵이 경사면에서 `hook` 끌림+`stun` 시 부유/관통을 유발할 우려를 실측한 결과 `PROBE_ENEMY_EDGE slope_ny=0.9910 landed=true y_err_before=0.0520 max_y_err=0.0000 on_floor_after=true` → 결함 없음.
   - **`PREBAKED_MAP_PARITY` 기각**: `terrain.gd:stamp()` `round()` 변경 이후 사전 구움 PNG 15종 stale 우려를 실측한 결과 `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` → 완벽 일치.
   - **`minimap.gd` `text_scale`/`S.binding("minimap")` `_draw_sig` 누락의 실플레이 버그화 기각**: `game/scripts/hud.gd:333,418,464`가 설정 적용·레이아웃·패널 닫기마다 무조건 `minimap.queue_redraw()`를 호출해 실플레이 stale이 발생하지 않음(방어적 포함 권장만 `DBG-F097` Notes에 메모).

### 1.5 실행한 감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 단일 통합 Windows 빌드 · 46종 QA · 확장 `.pck` 스모크 (`p6-verifier`) | `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 **`435.76s`** (7분 15.8초; 14차 `821.930s` 대비 1.89× 단축), 로그 **`4,282`줄**, **`STRICT_HITS=0`**, 공식 QA **46/46 PASS (`0 failures`)**, `GarbageHero-v0.6.0-windows-x86_64.zip` (`254,416,224` B, 7 entries), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, 마법사 생성·이어하기 PASS, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 보존 |
| 공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현 (`p6-verifier`, `DBG-F036`) | `GarbageHero.exe --resolution 1920x1080 --disable-vsync -- --benchmark --benchmark-output=<TEMP>/perf.json` | **PASS (`rc=0`)** | **`WALL_S=159.471s`**, `LOG_ERRORS=0`, `AMD Radeon 780M Graphics`, `forward_plus`, `debug_build=false`, `editor_binary=false`, `min/max_actors=41`, `warmup_s=30.0`, `sample_s=120.0`, `assets_valid=true`, `frames=11,173`, `median_ms=10.652`, **`p95_ms=16.601` (`≤ 16.7ms` PASS, -0.099ms 여유)**, `p99_ms=19.678`, `action_signals={hit:930, hook:10, hurt:203, slam:6, spin:6, swing1:167, swing2:36}`(코더 기록과 100% 일치) |
| 단독 헤드리스 `--benchmark` (41액터 보존) | `godot --headless --path game -- --benchmark --benchmark-warmup=1 --benchmark-seconds=1` | **PASS (`rc=0`)** | `WALL_S=11.626s`, `assets_valid=true`, `min_actors=41`, `max_actors=41`, `frames=136`, `median_ms=5.215`, `p95_ms=21.309`, `p99_ms=23.785`, `version="0.6.0"`, `difficulty_rank=3`, `action_signals={hit:2, hurt:3, swing1:2}` |
| 완전 유휴 단독 `FOG_BENCH` 실측 | `godot --headless --path game --fixed-fps 60 --script res://tests/fog_of_war_test.gd` | **PASS (`rc=0`)** | `WALL_S=0.411s`, `FOG_OF_WAR checks=33 failures=0`, **`inc_median_ms=0.035`**, **`inc_p95_ms=0.060 (< 0.5ms)`**, **`full_median_ms=0.643`**, **`full_p95_ms=0.771 (< 2.0ms)`** |
| 독립 Python `GDPC` `.pck` 바이너리 헤더 파싱 (`p6-verifier`) | 갓 빌드한 `GarbageHero.pck` (`219,201,056` B) 바이너리 엔트리 전수 파싱 | **PASS (`rc=0`)** | `magic=b'GDPC', fmt_ver=4, godot=4.7.2, flags=2, file_base=112, file_count=1,985`; **`.mcp/` = 0건, `tests/` = 0건, `*.blend*` = 0건**; `assets/maps/*.png.import` = 15 + `.ctex` = 15; `assets/ui/glyphs/*.svg.import` = 79 + `.ctex` = 79; `assets/ui/items/` = 135; `assets/models/*.glb` = 309; `.gdc` = 57; raw `.gd` = 0 |
| 교차 런타임 · Forward+ Vulkan 픽셀 프로브 | 격리 임시 스크립트 (`PROBE_MAP_PARITY`, `PROBE_DBG_F096`, `PROBE_MINIMAP_CACHE`, `PROBE_MINIMAP_WP`, `VK2_R4`, `VK2_EXACT_CUTOFF`, `PROBE_PCK_ISO`, `PROBE_VK_SHADOW_*`, `PROBE_ENEMY_EDGE`) | **PASS (`rc=0`)** | `DBG-F064` 15/15 비트 일치·47.1× 단축 및 `DBG-F096` 해소 확인; 신규 3건(`DBG-F097`, `DBG-F098`, `SEC-F016`) 실증; 후보 4건 반증 기각(오탐 0건); 임시 스크립트 삭제 완료 |
| Git 인벤토리 · Save v5 체크섬 · GLB 삼각형 파싱 · 시각 검수 | `git status --short`, SHA-256 검증, GLB 바이너리 파서, 캡처 4종 양자 직접 열람 | **PASS (`rc=0`)** | `HEAD=65052a4`, 수정 93 · 미추적 657(`--all` 686), `slot_store.gd` 390줄(`SHA-256: CD889E66...`) 무변경, 바퀴형 필드 프롭 6종 `22,884 tris`(-45.6%), `STRAY_KO_IN_UI=0`, 캡처 4종 육안 검수 PASS |

### 1.6 46종 공식 QA 스위트 · Windows 확장 `.pck` 스모크 및 공식 120초 GPU 벤치마크 대조표

> 실행 환경: `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` 단일 통합 실행 · Godot `4.7.2.stable.official.ed1daf0bf` · 소요 **`435.76s`** (7분 15.8초; 14차 `821.930s` 대비 **1.89× 단축**) · 총 로그 **`4,282`줄** · **`BUILD_RC=0`** · **`STRICT_HITS=0`** (`SCRIPT ERROR: 0`, `ERROR: 0`, `WARNING: 0`, `FAIL: 0`).

| # | 테스트 / 검증 게이트 (`scripts/build.py:24-39` 실행 순) | 14차 결과 (`audit_report_14`) | 15차 최종 감사 결과 (`audit_report_15`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 / 0) | **PASS (1,536 / 0)** | Save Schema v5 · 세션 불변식 무회귀 |
| 2 | `game/tests/progression_test.gd` | PASS (81 / 0) | **PASS (81 / 0)** | 21스킬 · 15랭크 · 4슬롯 무회귀 |
| 3 | `game/tests/potions_test.gd` | PASS (67 / 0) | **PASS (67 / 0)** | 소모품 6종 · 3단축슬롯 호환 무회귀 |
| 4 | `game/tests/equipment_test.gd` | PASS (1,087 / 0) | **PASS (1,087 / 0)** | 고유효과 12종 · 6세트 · 135도안 무회귀 |
| 5 | `game/tests/quest_book_test.gd` | PASS (216 / 0) | **PASS (221 / 0)** | RNG 반복의뢰 건수 변동 정상 (`0 failures`) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 / 0) | **PASS (37 / 0)** | 감정 · 창고 격리(`SEC-F011`) 무회귀 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 5난이도 · 3프로필 타이틀 흐름 무회귀 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 / 0) | **PASS (115 / 0)** | 구버전 v1→v5 무손실 이관 무회귀 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기 · `is_named` null-안전 비회귀 |
| 10 | `game/tests/world_test.gd` | PASS (210,770 / 0) | **PASS (210,869 / 0)** | **`+99 checks`**: `terrain.gd:stamp()` `PackedByteArray`+`round()` 전환 및 `DBG-F054` 최적화 반영 전수 통과 |
| 11 | `game/tests/fog_of_war_test.gd` | PASS (33 / 0) | **PASS (33 / 0)** | 빌드 중 `inc_med=0.025/p95=0.030, full_med=0.689/p95=0.746`; **유휴 단독(`0.411s`) `inc_med=0.035/p95=0.060 (<0.5ms), full_med=0.643/p95=0.771 (<2.0ms)`** |
| 12 | `game/tests/expansion_030_test.gd` | PASS (61 / 0) | **PASS (61 / 0)** | v2/v4→v5 보존 이관 무회귀 |
| 13 | `game/tests/item_expansion_test.gd` | PASS (2,188 / 0) | **PASS (2,188 / 0)** | Part A `IMP-F055`·`IMP-F056`·`IMP-F057` 무회귀 |
| 14 | `game/tests/content_030_test.gd` | PASS (459 / 0) | **PASS (459 / 0)** | 135도안 GLB/PNG 전수 무회귀 |
| 15 | `game/tests/ecology_test.gd` | PASS (2,124 / 0) | **PASS (2,124 / 0)** | 7소지역 스폰 밀도 무회귀 |
| 16 | `game/tests/combat_expansion_test.gd` | PASS (75 / 0) | **PASS (75 / 0)** | 동적 곡선 강 · 횡단 전투 무회귀 |
| 17 | `game/tests/combat_boundary_test.gd` | PASS (105 / 0) | **PASS (105 / 0)** | 전투 · 안전지대 경계 무회귀 |
| 18 | `game/tests/world_traversal_test.gd` | PASS (102 / 0) | **PASS (102 / 0)** | 6지역 WASD 횡단 · `movement_speed_at()` 무회귀 |
| 19 | `game/tests/terrain_query_test.gd` | PASS (94,154 / 0) | **PASS (94,154 / 0)** | 지형 LUT 동치 무회귀 (`analytic_us=116143 lut_us=1662`) |
| 20 | `game/tests/mark_geometry_test.gd` | PASS (28 / 0) | **PASS (28 / 0)** | 곡선 수계 예고 기하 동치 · `triangle()` 최적화 무회귀 |
| 21 | `game/tests/player_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 이동 · 전투 · `interrupt_action()` · 상태이상 무회귀 (`579 rendered frames`) |
| 22 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `MONSTER_TEST failures=0` (`max_slides=3`·정지 스킵 무회귀) |
| 23 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | `slot-v5-*.sav` 슬롯 잠금 · 원자 교체 무회귀 |
| 24 | `game/tests/audit_regression_test.gd` | PASS (134 / 0) | **PASS (134 / 0)** | Save Schema v5 `SEC-F014`/`DBG-F086` 무회귀 |
| 25 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전 · 전투 입력 무회귀 |
| 26 | `tests/mixed_groups.gd` | PASS (12 / 0) | **PASS (12 / 0)** | 전 6지역 혼합 무리 파트너 거리 무회귀 |
| 27 | `tests/forest_paths.gd` | PASS (0 fail) | **PASS (0 fail)** | `FOREST_WALK branches=2 round_trip_waypoints=566` (0 fail) |
| 28 | `tests/progression_input.gd` | PASS (67 clicks / 0) | **PASS (67 clicks / 0)** | 4슬롯 성장 UI 실제 클릭 무회귀 |
| 29 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | **`DBG-F064` 보강**: 15종 사전 구움 지도 크기·로딩 `<500ms` 단언 추가 통과 *(픽셀 동치/`CompressedTexture2D` 경로 보강 관찰 `DBG-F099`)* |
| 30 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 무회귀 (`0 errors`) |
| 31 | `tests/ui_030.gd` | PASS (25 / 0, 24 clicks) | **PASS (25 / 0, 24 clicks)** | 135도안 아이콘 · 상점 · HUD 계약 무회귀 |
| 32 | `tests/ui_workshop.gd` | PASS (73 / 0, 36 clicks) | **PASS (73 / 0, 36 clicks)** | 공방 UI 기본 (`WORKSHOP_UI`) 무회귀 |
| 33 | `tests/ui_workshop_wide.gd` | PASS (13 / 0, 5 clicks) | **PASS (13 / 0, 5 clicks)** | 공방 UI 와이드 (`WORKSHOP_UI`) 무회귀 |
| 34 | `tests/ui_hint_stability.gd` | PASS (5 / 0, 8 clicks) | **PASS (5 / 0, 8 clicks)** | HUD 힌트 안정성 (`WORKSHOP_UI`) 무회귀 |
| 35 | `tests/ui_workshop_review.gd` | PASS (43 / 0, 31 clicks) | **PASS (43 / 0, 31 clicks)** | 공방 UI 검수 (`WORKSHOP_UI`) 무회귀 |
| 36 | `tests/field_services_input.gd` | PASS (29 / 0, 10 clicks) | **PASS (29 / 0, 10 clicks)** | 현장 웨이포인트(`SEC-F006`) E2E 무회귀 |
| 37 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 · 상태이상 무회귀 |
| 38 | `tests/potion_input.gd` | PASS (20 / 0, 15 clicks) | **PASS (20 / 0, 15 clicks)** | 물약 입력 · 소비 · 단축키 무회귀 |
| 39 | `tests/expedition_layout.gd` | PASS (1,574 / 0) | **PASS (1,574 / 0)** | 원정 HUD · 9칸 전투바 · 192px `ItemFilter` 무회귀 |
| 40 | `tests/minimap_fow.gd` | PASS (63 / 0) | **PASS (63 / 0)** | 미니맵 · FoW · `KEY_N` 토글 무회귀 *(정지 중 상자/표석 색상 갱신 단언 권고 `DBG-F097`)* |
| 41 | `tests/village_interiors.gd` | PASS (343 / 0) | **PASS (343 / 0)** | 실내 8곳 · `0.12s` 페이드 · 여관 · 창고 격리 무회귀 |
| 42 | `game/tests/phase4_combat_test.gd` | PASS (203 / 0) | **PASS (203 / 0)** | Part A `DBG-F087`·`IMP-F057`·`DBG-F089` 무회귀 |
| 43 | `tests/phase4_ui_input.gd` | PASS (129 / 0, 27 clicks) | **PASS (129 / 0, 27 clicks)** | Part A `DBG-F088` CHECK 121–129 무회귀 |
| 44 | `game/tests/phase5_encounters_test.gd` | PASS (619 / 0) | **PASS (622 / 0)** | **`+3 checks`**: `DBG-F096` 단독 보스 고유 `pack_id` 및 2페이즈 소환수 3체 즉시 정리 단언 통과 (`L745-756`) |
| 45 | `tests/phase5_combat_ui.gd` | PASS (27 / 0) | **PASS (27 / 0)** | Phase 5 UI · 동적 제목 · 미니맵 네임드 분기 무회귀 |
| 46 | `tests/benchmark_cancel.gd` | PASS (`actors=41`) | **PASS (`actors=41`)** | `BENCHMARK_CANCEL paused=true actors=41 prior_samples=10` + 별도 헤드리스 `--benchmark` `rc=0, assets_valid=true, min/max_actors=41` |
| **패키지** | **Windows 배포 빌드 + 확장 `.pck` 스모크 (`tests/packaged_glyphs.gd` 포함)** | PASS (`rc=0`, 79 SVG) | **PASS (`rc=0`, 79 SVG + 15 maps + 누출 0)** | `GarbageHero-v0.6.0-windows-x86_64.zip` (`254,416,224` B, 7 entries; 감사 재빌드 ZIP SHA-256 `9DED1F3495A64114DCA1F7FDD3A81595C43BAAF758BC78F8681C9DF4D6DFF050`), EXE `109,268,480` B (`D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`) · PCK `219,201,056` B (`DF137C4783F4EE3355DA6EF900B3F733B8530652C9A502D6DFCFACC1E9BF6976`) 코더와 100% 바이트 일치, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, 라이선스 5종 동봉, 독립 `GDPC` 파싱 1,985엔트리 누출 0건 (`CLEANED_EXISTS=False`, `dist/` 보존) |

#### 공식 Windows 릴리스 120초 GPU 벤치마크 3자 대조표 (`DBG-F036` · `AMD Radeon 780M Graphics`, `1920×1080`, `forward_plus`, VSync OFF, 지옥 3 · 화산 41액터, `warmup_s=30.0`, `sample_s=120.0`, `debug_build=false`, `editor_binary=false`, `assets_valid=true`)

| 측정 주체 · 기준 | `frames` | `median_ms` | **`p95_ms` (목표 `≤ 16.7ms`)** | `p99_ms` | `action_signals` | 판정 및 비고 |
| --- | ---: | ---: | ---: | ---: | --- | :---: |
| **`v0.5.0` 기준선** (`docs/audit/audit_4_remediation.md`) | 10,659 | 11.952 | **18.410** *(+1.710ms 초과)* | 27.882 | — *(v0.5.0 전투 수치)* | **`HOLD`** |
| **v0.6.0 코더 증빙** (`tasks/evidence/performance060-release.json`) | 12,542 *(+17.7%)* | 9.518 *(-20.4%)* | **14.608** *(-2.092ms 여유, -20.7%)* | 16.650 *(-40.3%)* | `hit:930, hook:10, hurt:203, slam:6, spin:6, swing1:167, swing2:36` | **`PASS`** *(냉각 상태)* |
| **v0.6.0 감사관 독립 재현** (`p6-verifier`, 갓 빌드한 `GarbageHero.exe`, `BENCH_RC=0`, `WALL_S=159.471s`, `LOG_ERRORS=0`) | 11,173 *(+4.8%)* | 10.652 *(-10.9%)* | **16.601** *(-0.099ms 여유, -9.8%)* | 19.678 *(-29.4%)* | `hit:930, hook:10, hurt:203, slam:6, spin:6, swing1:167, swing2:36` *(100% 일치)* | **`PASS`** *(7분 빌드 직후 열 부하 상태)* |

> **정직한 기술 소견 (열 스로틀링 여유 관리)**: 코더 측정(냉각 상태 `14.608ms`)과 감사관 독립 재현(7분 통합 빌드 직후 내장 APU 열·부스트 상태 `16.601ms`) 모두 필수 게이트 `p95 ≤ 16.7ms`를 독립 통과했고 `action_signals`가 100% 결정론적으로 일치해 **`DBG-F036`은 `Resolved`**입니다. 다만 장시간 부하 시 Radeon 780M 열 스로틀링 구간에서 여유가 `0.099ms`로 좁아질 수 있으므로, 향후 추가 렌더링 기능이나 `DBG-F098`(`visibility_range_end = 100.0`) 반영 시 프레임 예산 회귀 관리가 필요합니다.

### 1.7 테스트 품질 · 비약화 감사 및 회귀 보강 평가

- **기존 테스트 단언 약화**: **0건** — 공식 등록 QA 45종 + `tests/benchmark_cancel.gd` = **46종 전 스위트**의 단언 강도가 무회귀로 유지되었으며, Phase 6 변경에 맞춰 `game/tests/world_test.gd` **`210,770 → 210,869 (+99 checks)`**, `game/tests/phase5_encounters_test.gd` **`619 → 622 (+3 checks, DBG-F096)`**, `tests/area_map.gd:83-95` (15종 사전 구움 지도 크기·로딩 `<500ms` 단언) 및 `tests/packaged_glyphs.gd` (`.pck` 내 지도 15종·핵심 GLB 4종·누출 검사)가 보강되었습니다.
- **회귀 테스트 사각지대 및 보강 권고 (3건 — 각 해당 Finding에 연결)**:
  1. `tests/minimap_fow.gd`: 정지 상태에서 보물 상자 개봉(`c.opened`)·표석 활성(`wp.active`) 시 `minimap._draw_sig` 갱신 및 재그리기 단언이 누락됨 → **`DBG-F097`** (`Minor`).
  2. `tests/area_map.gd:83-95`: 사전 구움 PNG 15종의 로드·크기·시간만 단언하고 `AreaMap.chart_texture()`의 `CompressedTexture2D` 반환 경로 및 `bake_chart_image()` 픽셀 동치 단언이 없음 → **`DBG-F099`** (`Info` Observation).
  3. `tests/packaged_glyphs.gd` 및 `scripts/build.py:smoke()`: `.pck` 내 `hud_shell.gd` 소스 문자열 읽기가 `.gdc` 컴파일로 항상 `""`을 반환하는 False-Green 및 `_scan_forbidden_blend()`/`.mcp`/`tests/` 표본 제한 → **`SEC-F016`** (`Minor`).

### 1.8 Forward+ Vulkan 시각 회귀 캡처 4종 교차 육안 검수 요약 (`p6-world-perf` + `p6-verifier` 직접 열람, 4/4 PASS)

| 캡처 경로 | 검수 대상 | Phase 6 최종 감사 육안 검수 소견 |
| --- | --- | --- |
| `art/review/v060_phase6_field_opt.png` (`1280×720`) | 바퀴형 필드 프롭 최적화 · `SHADOW_ORTHOGONAL` · 사전 구움 미니맵 | **PASS** — `detail='field'` 16세그먼트 바퀴/8스포크 통나무 마차(`prop_forest_log_wagon.glb`) 실루엣 정상, `SHADOW_ORTHOGONAL` 그림자 선명, 지표 암석·꽃 접지 자연스러움, 우측 사전 구움 `field_0` 미니맵 선명도 정상. |
| `art/review/map_town.png` | 사전 구움 수레마을 `768×604` 지도 · 150% 범례 · 건물 배치 | **PASS** — 사전 구움 카르토그래피·오버레이·150% 범례 비중첩·무절단 정상. 광장 `(0,5.2)` 기준 마차 정거장 `(14.5,6.2)`이 화면 **오른쪽**, 여관 `(15.5,-11.5)`이 오른쪽 위임을 시각 교차 확인(`IMP-F066` 근거). |
| `art/review/map_forest.png` | 사전 구움 `field_0` `1024×896` 지도 · 150% 범례 · 수계/도로 | **PASS** — 사전 구움 고해상도 카르토그래피·힐셰이드·등고선·수계·오버레이·150% 범례 비중첩·무절단 정상. |
| `art/review/v060_phase5_boss_phase2.png` (`1280×720`) | Phase 5 보스 2페이즈 · 보호막 띠 분리 · 미니맵 | **PASS** — 기존 Phase 5 재감사본 무변경·무회귀 유지 확인. |

> 참고: 별도 Forward+ Vulkan `1920×1080` 비교 프로브(`VK2_R4`)에서 설원 `R4 (74,10)` 지점 `visibility_range_end=76.0` vs `120.0`의 거대 얼음 아치(`prop_snow_ice_arch`) 소실/팝인(`diff_px=17,751`, 화면 상단 28% 깊이)을 직접 육안 확인해 **`DBG-F098`**로 확정 기록했습니다.

### 1.9 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치(`main`)·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (신규 사전 구움 15 PNG·309 GLB·135 PNG·79 SVG 임포트 및 `.pck` 포함 여부는 Godot 런타임과 독립 `GDPC` 바이너리 파서로 검증 완료) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 자동 삭제(`CLEANED_EXISTS=False`) |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 6 최종 릴리스 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | 라이선스 동봉 파일 존재 확인 외 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드·패키지 스모크는 GitHub Actions(`.github/workflows/build-release.yml`) Ubuntu 러너에서 태그/푸시 시 자동 수행(단, `game/export_presets.cfg:24` Linux 프리셋 `exclude_filter` 대칭성은 정적 검증 완료).
  - **장기 수동 플레이 · OS 접근성 보조기구**: 전 30노선 전체 인적 체감 밸런스 완주, OS별 IME/스크린리더 출력.
  - **직접 파일 수정 및 Git 커밋/태그 푸시**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1 및 `AGENTS.md` Section 7에 따라 감사 중 기존 파일 수정이나 커밋·푸시·태그를 수행하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** (`Repeated Failure Diagnosis`: **`Continue`**) — v0.6.0 Phase 6 최종 릴리스 감사에서 직전 14차 보고서(`docs/audit/audit_report_14.md`)로부터 이월된 **5건의 추적 항목 전원 (`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`)이 5/5 (100%) `Resolved`**로 독립 교차 검증되었습니다(기존 비차단 관찰 2건 `IMP-F065`·`IMP-F043`은 `Verified` *[Obs 유지]*, `Partially Resolved` **0건**, `Still Open` **0건**, `Regressed` **0건**, Phase 5 `XPF-F017`~`XPF-F019` 3/3 `Resolved` 및 Part A 7/7 무회귀 유지).
- **공식 품질 · 성능 · 패키징 게이트 전수 통과**:
  - 단일 통합 공식 빌드·QA·확장 `.pck` 스모크(`python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke`)가 **`BUILD_RC=0`** (`435.76s` — 14차 `821.930s` 대비 1.89× 단축, 로그 `4,282`줄, **`STRICT_HITS=0`**), **46/46 QA PASS**(`world_test.gd` `210,869/0`, `phase5_encounters_test.gd` `622/0`, `tests/area_map.gd` 0 fail), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**로 완주했고, EXE·PCK SHA-256이 코더 기록과 100% 바이트 일치했습니다.
  - 독립 Python `GDPC` 바이너리 헤더 파싱(`file_count=1,985`)으로 실물 `GarbageHero.pck` 내 **`.mcp/` 0건 · `tests/` 0건 · `*.blend*` 0건**, 사전 구움 지도 15종 + `.ctex` 15종, SVG 79종 + `.ctex` 79종, 아이템 135종, GLB 309종, 컴파일 `.gdc` 57종(raw `.gd` 0건)을 직접 증명했습니다.
  - 갓 빌드한 Windows 릴리스 바이너리(`GarbageHero.exe`)로 수행한 **공식 120초 Forward+ Vulkan GPU 벤치마크 독립 재현**에서 `frames=11,173`, `median_ms=10.652`, **`p95_ms=16.601` (`≤ 16.7ms` PASS; `v0.5.0` `18.410ms` 대비 -9.8%)**, `p99_ms=19.678` (-29.4%), `action_signals` 100% 결정론적 일치를 확인해 4차 이후 장기 난제였던 **`DBG-F036`을 종결**했습니다(단, 냉각 상태 `14.608ms` 대비 장시간 빌드 직후 열 부하 구간에서 여유가 `0.099ms`로 좁아질 수 있음을 투명 기록).
  - Save Schema v5(`game/scripts/slot_store.gd` 390줄·`SHA-256: CD889E66...`) 0바이트 무변경, 완전 유휴 `FOG_BENCH`(`inc_p95=0.060ms < 0.5ms`, `full_p95=0.771ms < 2.0ms`), 단독 헤드리스 `--benchmark`(`rc=0`, `assets_valid=true`, `41액터`), Forward+ Vulkan 시각 회귀 4종 직접 육안 검수(**4/4 PASS**)까지 전수 통과했습니다.
- **신규 비차단 발견 7건 투명 이관 및 태그 푸시 전 경량 폴리시 권고**: 심화 교차 검증(실 `1920×1080` Forward+ Vulkan 픽셀 대조, 격리 `.pck` 마운트, 릴리스 워크플로·문서 대조)에서 발굴된 신규 **7건**은 모두 **차단 결함 0건**(`Critical 0`, `Major 0`, 실물 보안 누출 0, 활성 `XPF` 0)이며, 비차단 **`Minor` Known Issues 5건**(`IMP-F066`, `IMP-F067`, `DBG-F097`, `DBG-F098`, `SEC-F016`)과 **`Info` Observations 2건**(`DBG-F099`, `SEC-F017`)으로 구성됩니다. `AI_AUDIT_DOC_STANDARD.md` §9에 따라 Section 8.2 `Known Issues & Observations`로 명시 이관하고 **v0.6.0 최종 릴리스 `PASS`를 승인**하되, 실제 `v0.6.0` 공개 태그 푸시 직전에 경량 프리-릴리스 폴리시(특히 `IMP-F067` `CHANGELOG.md:15` 절대 태그 URL, `DBG-F098` `fields.gd:1060` `visibility_range_end = 100.0`, `DBG-F097` `minimap.gd` `_draw_sig` 비트마스크, `IMP-F066` `README.md`, `SEC-F016` `scripts/build.py:smoke()` GDPC 파싱 보강)를 일괄 반영할 것을 강하게 권고합니다.

### 2.1 기존 이월 5건 + 비차단 관찰 2건 Phase 6 최종 추적 총괄표 (`AI_AUDIT_DOC_STANDARD.md` §16 6필드 완비)

| Original finding ID | Pass · 심각도 · 전이 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | --- | --- | --- | --- | --- |
| **`DBG-F096`** *(14차 Known)* | Pass 2 · `Minor` · `Needs Fix` → **`Resolved`** | `game/scripts/field_director.gd:285-289,462-463`, `game/tests/phase5_encounters_test.gd:745-756` | `game/tests/phase5_encounters_test.gd` (**622/0**, `+3`), 독립 프로브 `PROBE_DBG_F096` | `_spawn()` `if slot < 0:` 및 `_on_summon_requested()`에 빈 `pack_id` 고유 초기화(`"%s-boss-%d"`) 적용; `PROBE_DBG_F096 pack_id=62dd60860f95cc6d2dea719b-boss-17 before=3 after=0` 및 `phase5_encounters_test.gd` 622/0 통과 | 없음 | 없음 |
| **`DBG-F054`** *(5~8차 장기)* | Pass 2 · `Minor` · `Deferred` → **`Resolved`** | `art/blender/village_assets.py`, `art/blender/field_props_v060.py`, `game/assets/models/field/` 바퀴형 6종 GLB, `game/scripts/world/fields.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`, `game/scripts/world.gd` | `game/tests/world_test.gd` (**210,869/0**, `+99`), 공식 통합 빌드 (`435.76s`), GLB 바이너리 파싱, `art/review/v060_phase6_field_opt.png` 육안 검수 | 바퀴형 필드 프롭 6종 `42,100→22,884 tris`(-45.6%; `village_carriage.glb` `12,240 tris` 보존), MultiMesh 64m/8m 해시/68m 컬링, `scenery_mesh.gd` 32m, `terrain.gd` `PackedByteArray`+차분 법선+76m `WalkableRidge`, `world.gd` 5m `clustered_sites`, 빌드 `821.9→435.76s` (1.89×) | 64m 셀 확대 대비 `fields.gd:1060` `visibility_range_end=76.0` 미상향에 따른 화면 내 시각 팝인(충돌/로직 무영향, 비차단) | **`DBG-F098`** (`Minor`) |
| **`DBG-F064`** *(7~9차 장기)* | Pass 2 · `Info` · `Deferred` → **`Resolved`** | `game/assets/maps/` 15 PNG + 15 `.import`, `game/scripts/area_map.gd:32,457-504`, `art/maps/bake_charts.gd`, `tests/area_map.gd:83-95` | `tests/area_map.gd` (**0 fail**), `PROBE_MAP_PARITY`, `art/review/map_town.png`·`art/review/map_forest.png` 육안 검수 | `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` (100% 비트 일치), `use_prebaked=true` 15/15 `CompressedTexture2D` / `false` 15/15 `ImageTexture`, 총 시간 `7,723.02→163.80ms` (**47.1× 단축**: 마을 118×, 필드 34~49×, 실내 108×), CPU 폴백·`FORMAT_L8` 가드 유지 | 향후 지형·도로 변경 시 stale PNG 회귀를 `tests/area_map.gd`가 자동 감지하지 못함(현시점 15/15 일치) | **`DBG-F099`** (`Info` Obs) |
| **`DBG-F036`** *(4~8차 장기)* | Pass 2 · `Major` · `Deferred` → **`Resolved`** | `game/scripts/world.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/village_ink.gd`, `game/scripts/world/painted_solid.gdshader`, `game/scripts/world/village_prop_solid.gdshader`, `game/scripts/enemy.gd`, `game/scripts/monster_model.gd`, `game/scripts/monster_attack.gd`, `game/scripts/main.gd`, `game/scripts/minimap.gd`, `tasks/evidence/performance060-release.json` | 공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현(`GarbageHero.exe`, `BENCH_RC=0`), 헤드리스 `--benchmark`(`rc=0`), 46/46 QA, `PROBE_MINIMAP_CACHE`·`PROBE_MINIMAP_WP` | `SHADOW_ORTHOGONAL`, Early-Z 셰이더 2종, 무할당 `movement_speed_at()`, `enemy.gd` `max_slides=3`·정지 스킵 등 적용(`runtime_benchmark.gd` 무변경); 코더 **`p95=14.608ms`** + 감사관 독립 재현 **`p95=16.601ms ≤ 16.7ms`** PASS (`v0.5.0` `18.410ms` 대비 -9.8%, `action_signals` 100% 일치) | ① 장시간 열 부하 시 Radeon 780M 여유 `0.099ms` 주의; ② `minimap.gd:126-137` `_draw_sig` 상자/표석 상태 누락(0.1m 이동 시 자가 회복, 비차단) | **`DBG-F097`** (`Minor`) |
| **`SEC-F007`** *(5~8차 장기)* | Pass 3 · `Info` · `Deferred` → **`Resolved`** | `game/export_presets.cfg:8,24`, `tests/packaged_glyphs.gd`, `scripts/build.py:162-177` | 공식 Windows 패키지 스모크 (`BUILD_RC=0`), Python 독립 `GDPC` `.pck` 파싱(`1,985`엔트리), `PROBE_PCK_ISO` | Windows/Linux 대칭 `exclude_filter="tests/*,.mcp/*,*.blend,*.blend1"` 적용, `PACKED_GLYPHS windows 79 loaded, 0 failures`, `PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`, 독립 `GDPC` 파싱 실물 `.pck` **`.mcp=0, tests=0, *.blend*=0`, `maps=15`, `glyphs=79`** 직접 증명 | 검증 스크립트 `tests/packaged_glyphs.gd` 자체의 `.gdc` 컴파일 문자열 빈값 및 `.godot/imported/` 미스캔 사각지대(실물 `.pck`는 누출 0건) | **`SEC-F016`** (`Minor`) |
| **`IMP-F065`** *(13~14차 Obs)* | Pass 1 · `Info` · `Verified` → **`Verified` *(Obs 유지)*** | *(현 설계 보존 — `game/scripts/field_director.gd:839-854`, `game/scripts/minimap.gd:85-97`)* | `tests/phase5_combat_ui.gd` (**27/0**), `tests/minimap_fow.gd` (**63/0**) | `boss > named_boss` HUD/미니맵 우선순위 일관성 및 `route.trace` 합산 현 설계 무회귀 보존 확인 | 없음 *(향후 UX 폴리시 참고)* | 없음 |
| **`IMP-F043`** *(9~14차 Obs)* | Pass 1 · `Info` · `Verified` → **`Verified` *(Obs 유지)*** | *(현 설계 보존 — `game/scripts/world/village.gd:58-60`, `game/assets/models/village/npc_innkeeper.glb`, `game/assets/models/village/npc_villager_a.glb`, `game/assets/models/village/npc_villager_b.glb`)* | `tests/village_interiors.gd` (**343/0**), `game/tests/world_test.gd` (**210,869/0**) | 실배치 NPC 12/12 전원 `village.gd:58-60` 런타임 `LOOP_LINEAR` 정상 재생 무회귀 유지 | 없음 *(향후 NPC 리임포트 시 `.glb.import` 일괄 정비 참고)* | 없음 |

### 2.2 15차 Phase 6 신규 발견 집계표 (7건 — 차단 결함 0건)

| 구분 | Critical | Major | Minor | Info | 합계 | 상세 Finding ID |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1 신규 (Implementation) | 0 | 0 | **2** | 0 | **2** | Known (`Minor`, `Needs Fix`): **`IMP-F066`** (`README.md` v0.6.0 사용자 안내 불일치), **`IMP-F067`** (`CHANGELOG.md:15` 상대 링크 404 · `BUILD_GUIDE.md:25` 구버전 예시) |
| Pass 2 신규 (Debug) | 0 | 0 | **2** | **1** | **3** | Known (`Minor`, `Needs Fix`): **`DBG-F097`** (`minimap.gd` `_draw_sig` 상자/표석 상태 누락), **`DBG-F098`** (`fields.gd` 64m 셀 `visibility_range_end=76.0` 시각 팝인) / Obs (`Info`, `Verified`): **`DBG-F099`** (`tests/area_map.gd` 픽셀 동치·`CompressedTexture2D` 미단언) |
| Pass 3 신규 (Security & Packaging) | 0 | 0 | **1** | **1** | **2** | Known (`Minor`, `Needs Fix`): **`SEC-F016`** (`tests/packaged_glyphs.gd` `.pck` 검증 False-Green 사각지대) / Obs (`Info`, `Verified`): **`SEC-F017`** (`tasks/volume_up_060.md` 로컬 절대경로 6건) |
| **신규 Individual 합계** | **0** | **0** | **5** | **2** | **7** | **차단 0 / 비차단 Known Issues 5 (`Minor`) / 비차단 Observations 2 (`Info`)** |
| 활성 Cross-Pass Conflicts | — | **0** | — | — | **0** | 활성 충돌 0건 *(다음 미사용 ID `XPF-F020`)* |
| `Needs Spec Clarification` | — | — | — | — | **0** | 확정 계약과 구현·문서 명확 일치 |

### 2.3 v0.6.0 Phase 6 최종 핵심 검증 실측 요약

| 검증 영역 | 핵심 실측 결과 | 비고 |
| --- | --- | --- |
| **공식 단일 통합 빌드 · 46종 QA** | **46/46 PASS** (`435.76s`, `BUILD_RC=0`, 로그 `4,282`줄, **`STRICT_HITS=0`**) | 14차 `821.930s` 대비 **1.89× 단축**; `world_test.gd` **`210,869/0`** (`+99`), `phase5_encounters_test.gd` **`622/0`** (`+3`), `tests/area_map.gd` 0 fail, `Audit regression 134/0`, `BENCHMARK_CANCEL actors=41` |
| **Windows 패키지 · 독립 `GDPC` 검사** | **`PACKED_GLYPHS 79/0`**, **`PACKED_ASSETS maps=15 blend_leaks=0 tests_leaks=0`** | ZIP `254,416,224` B (7 entries), EXE·PCK SHA-256 코더와 100% 바이트 일치, 라이선스 5종 동봉, 독립 `GDPC` 파싱 **1,985엔트리** `.mcp=0 / tests=0 / *.blend*=0`, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 보존 |
| **공식 120초 GPU 벤치마크 (`DBG-F036`)** | 코더 **`p95=14.608ms`** · 감사관 독립 재현 **`p95=16.601ms ≤ 16.7ms`** | `GarbageHero.exe`, Radeon 780M, `1920×1080`, `forward_plus`, 지옥 3 · 화산 41액터, `action_signals` 100% 결정론적 일치(`v0.5.0` `18.410ms` 대비 -9.8% / `p99` -29.4%) |
| **사전 구움 지도 15종 (`DBG-F064`)** | **`PROBE_MAP_PARITY` 15/15 `diff_bytes=0, max_diff=0`**, **`7,723.02→163.80ms` (47.1×)** | `use_prebaked=true` 15/15 `CompressedTexture2D` / `false` 15/15 `ImageTexture`; 마을 118×, 필드 34~49×, 실내 8종 108× 단축 |
| **헤드리스 `--benchmark` · 유휴 `FOG_BENCH`** | 헤드리스 **`rc=0`** (`assets_valid=true`, 41액터, `11.626s`) · `FOG_BENCH` **`inc_p95=0.060ms / full_p95=0.771ms`** | `FOG_BENCH` 유휴 단독 `0.411s` (`33/0`, 기준 `<0.5ms` / `<2.0ms` 충분 여유) |
| **Save Schema v5 · 시각 회귀 · 오탐 통제** | `slot_store.gd` 390줄(`SHA-256: CD889E66...`) 무변경 · 시각 캡처 **4/4 PASS** · 오탐 **0건** | 바퀴형 필드 프롭 6종 `22,884 tris`(-45.6%), `STRAY_KO_IN_UI=0`, 후보 4건 교차 프로브 반증 기각, 테스트 약화 0건 |

---

## 3. Pass 1 — Implementation Review

기존 Pass 1 비차단 관찰 **2건(`IMP-F065`, `IMP-F043`)**은 현 설계 및 런타임 동작이 무회귀로 보존되어 **`Verified` *(Obs 유지)*** 상태를 유지했습니다. 한편 v0.6.0 최종 릴리스 문서(`README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`)와 실제 런타임·`.github/workflows/build-release.yml` 릴리스 노트 추출 경로를 양방향 대조한 결과, 차단 결함(`Critical`/`Major`)은 **0건**이었으나 비차단 **`Minor` Known Issues 2건(`IMP-F066`, `IMP-F067`)**을 발굴해 Section 3.2에 14필드 완비 형식으로 기록합니다.

### 3.1 기존 Pass 1 Observations Phase 6 추적표 (`IMP-F065`, `IMP-F043` — 2건 `Verified` *[Obs 유지]*, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 · 심각도 | Phase 6 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`IMP-F065`** *(13~14차 Obs)* | 네임드 팩/3파 웨이브 `route.trace` 합산 가속 및 `boss > named_boss` HP 바·미니맵 우선순위 관찰 · `Info` | **`Verified`** *(Obs 유지)* | *(현 설계 보존 — `game/scripts/field_director.gd:839-854`, `game/scripts/minimap.gd:85-97`, `tasks/volume_up_060.md:447`)* | `tests/phase5_combat_ui.gd` (**27/0**), `tests/minimap_fow.gd` (**63/0**) | `boss > named_boss` HUD/미니맵 우선순위 일관성 및 `route.trace` 합산 현 설계 무회귀 유지(`spec.md:9` 위반 없음) | 없음 *(향후 UX 폴리시 참고)* | 없음 |
| **`IMP-F043`** *(9~14차 Obs)* | 일부 NPC `.glb.import` 원시 `Idle` 루프 미설정(런타임 `village.gd:58-60` 패치로 정상 재생) · `Info` | **`Verified`** *(Obs 유지)* | *(현 설계 보존 — `game/scripts/world/village.gd:58-60`, `game/assets/models/village/npc_innkeeper.glb`, `game/assets/models/village/npc_villager_a.glb`, `game/assets/models/village/npc_villager_b.glb`, `tasks/volume_up_060.md:447`)* | `tests/village_interiors.gd` (**343/0**), `game/tests/world_test.gd` (**210,869/0**) | 실배치 NPC **12/12 전원** `village.gd:58-60` 런타임 `LOOP_LINEAR` 유지 확인(리임포트 미수행 정책 일치) | 없음 *(향후 NPC 에셋 리임포트 시 `.glb.import` 일괄 정비 참고)* | 없음 |

### 3.2 15차 신규 Pass 1 Findings (2건: 비차단 `Minor` Known Issues — `IMP-F066`, `IMP-F067`)

#### [IMP-F066] `README.md` v0.6.0 사용자 안내(여관 버프 명칭·4슬롯/직업 스킬·단축키·마을 마차 위치) 불일치

- **Pass**: Implementation
- **Pattern**: `IMP-004`
- **Area**: 사용자 진입 문서(`README.md:7,50,68`) vs 실제 번역 리소스·입력 설정·마을 좌표 계약(`game/data/hud_ko.tres:454,456,458`, `game/data/progression.gd:40-41`, `game/project.godot:34-45`, `game/scripts/world/village_layout.gd:6,14,39`, `game/scripts/player.gd:18-19`, `art/review/map_town.png`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: `README.md`가 v0.6.0 상단 요약 섹션을 신설했으나, 여관 원정 버프 3종의 명칭이 인게임 정식 한글명과 다르고, 하단 `성장과 장비 조작` 및 `실행` 조작 안내가 구버전(`Q/E/R` 3슬롯, `1/2/3`·`N` 누락, 확장 전 `"마을 오른쪽 위 마차"`) 문구를 그대로 유지해 실제 v0.6.0 게임 플레이와 어긋난다.
- **Evidence**:
  - `README.md:7`: `"상호 배타 원정 버프 3종(\`체력\`/\`집중\`/\`바람\`)"`으로 표기(초안 문서 `tasks/volume_up_060.md:54`의 `강인함/예리함/바람걸음`도 상이) ↔ 인게임 실제 번역 `game/data/hud_ko.tres:454,456,458`은 **`튼튼한 식사`**, **`맑은 집중`**, **`가벼운 발걸음`**.
  - `README.md:50`: `"공통 기술은 최대 5등급까지 키우고 배운 기술을 Q/E/R에 배치할 수 있다."` ↔ 실제 `game/data/progression.gd:40-41` (`SLOT_COUNT := 4`, `MAX_RANK := 5`) 및 `game/project.godot:34-37` (`hook=Q`, `spin=E`, `slam=R`, `skill_4=T`)은 **공용 12 + 직업별 3×3 = 21스킬 전부 1~5랭크**, **`Q/E/R/T` 4슬롯** 배치.
  - `README.md:68`: 조작 안내에 스킬 **`Q/E/R/T`**, 소모품 **`1/2/3`**, 코너 미니맵 토글 **`N`**(`game/project.godot:34-45`)이 누락되어 있으며, `"마을 오른쪽 위 마차로 걸어가 F를 누르면"`이라고 안내 ↔ `game/scripts/world/village_layout.gd:6,14,39` (`ENTRY = (0, 5.2)`, `OUTDOOR_SERVICES.coach = (14.5, 6.2)`, `BUILDINGS[inn].pos = (15.5, -11.5)`), 등각 투영 축 `game/scripts/player.gd:18-19` (`SCREEN_RIGHT`, `SCREEN_DOWN`), 그리고 직접 육안 검수한 `art/review/map_town.png` 기준 마차 정거장은 광장 **오른쪽**(동남측 마차 정거장)이고 **오른쪽 위**는 **여관**이다.
- **Expected**: 대표 사용자 진입 문서 `README.md`의 여관 버프 명칭, 성장/기술 슬롯 안내, 기본 단축키 및 수레마을 마차 위치 설명이 v0.6.0 실제 게임 UI·입력·좌표 계약과 1:1 일치해야 한다.
- **Actual**: `README.md:7`은 비공식 약칭(`체력`/`집중`/`바람`), `README.md:50`은 구 `Q/E/R` 3슬롯, `README.md:68`은 `Q/E/R/T`·`1/2/3`·`N` 누락 및 확장 전 `"오른쪽 위 마차"` 설명을 그대로 노출하고 있다.
- **Impact**: 게임 런타임 기능·저장·성능에는 영향이 없는 비차단 결함이나, v0.6.0 신규 플레이어가 여관 버프 명칭·`T` 4번째 스킬 슬롯·`1/2/3` 소모품·`N` 미니맵 토글·마차 방향을 오인할 수 있다.
- **Suggested Fix**: `README.md:7`을 `튼튼한 식사`/`맑은 집중`/`가벼운 발걸음`으로 교정하고, `README.md:50`을 공용 12 + 직업 3×3(21스킬) 1~5랭크 및 **`Q/E/R/T` 4슬롯**으로 갱신하며, `README.md:68`에 `Q/E/R/T`·`1/2/3`·`N` 단축키를 보강하고 `"마을 오른쪽 마차 정거장"`으로 방향을 교정한다.
- **Re-audit Method**: 수정된 `README.md:7,50,68`을 `game/data/hud_ko.tres:454-458`, `game/data/progression.gd:40-41`, `game/project.godot:34-45`, `game/scripts/world/village_layout.gd:6,14,39`, `art/review/map_town.png`와 재대조해 4개 항목 불일치 0건을 확인한다.
- **Owner**: Coder
- **Notes**: v0.6.0 `PASS` 게이트 비차단(`Minor` Known Issue, Section 8.2 이관). `v0.6.0` 태그 푸시 직전 경량 프리-릴리스 폴리시에 `IMP-F067`과 함께 일괄 반영을 권고.

#### [IMP-F067] `CHANGELOG.md:15` GitHub Release 상대 링크 깨짐(404) 및 `BUILD_GUIDE.md:25` 구버전(`v0.3.0`) 예시 잔존

- **Pass**: Implementation
- **Pattern**: `BUILD-001`, `IMP-004`
- **Area**: 릴리스 노트 CI 자동 게시 경로(`CHANGELOG.md:15`, `.github/workflows/build-release.yml:83,94`) 및 배포 체크섬 안내(`BUILD_GUIDE.md:25`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: GitHub Actions 릴리스 워크플로가 `CHANGELOG.md`의 `## [0.6.0]` 절을 그대로 추출해 GitHub Release 본문에 게시하는데, `CHANGELOG.md:15`가 저장소 상대 경로 링크를 사용해 릴리스 페이지에서 404 깨진 링크가 발생한다. 아울러 `BUILD_GUIDE.md:25` Windows SHA-256 검증 예시에 구버전 파일명(`v0.3.0`)이 잔존한다.
- **Evidence**:
  - `.github/workflows/build-release.yml:83,94`: `awk -v heading="## [${TAG#v}]" ... CHANGELOG.md > "$RUNNER_TEMP/notes.md"` 후 `gh release create "$TAG" ... --notes-file "$RUNNER_TEMP/notes.md"`로 원문을 그대로 GitHub Release 본문에 게시.
  - `CHANGELOG.md:15`: `[실측 기록](tasks/evidence/performance060-release.json)` — 상대 경로이므로 GitHub Releases(`/releases/tag/v0.6.0`)에서는 저장소 파일로 해석되지 않고 404가 발생함(반면 직전 릴리스 `CHANGELOG.md:38` `v0.5.0`은 절대 태그 URL `https://github.com/Yupkidangju/garbage_hero/blob/v0.5.0/docs/audit/audit_4_remediation.md`를 사용해 정상 동작함).
  - `BUILD_GUIDE.md:25`: ``Windows는 `Get-FileHash -Algorithm SHA256 .\GarbageHero-v0.3.0-windows-x86_64.zip` 결과를 목록의 같은 파일과 비교한다.`` — 현재 `game/project.godot:6` `config/version="0.6.0"`과 3개 마이너 버전 괴리.
- **Expected**: `CHANGELOG.md` 릴리스 절의 외부 참조 링크는 GitHub Releases 페이지에서도 클릭 가능한 절대 태그 URL(`https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json`)을 사용하고, `BUILD_GUIDE.md:25` 체크섬 예시는 현행 릴리스 버전(`v0.6.0`)과 일치해야 한다.
- **Actual**: `CHANGELOG.md:15`에 상대 링크가 남아 있어 `v0.6.0` 태그 게시 시 GitHub Release 노트의 실측 링크가 404로 깨지며, `BUILD_GUIDE.md:25`에는 `v0.3.0` 예시가 남아 있다.
- **Impact**: 빌드·QA·실행 바이너리에는 영향이 없는 비차단 결함이나, `v0.6.0` 공개 릴리스 직후 사용자가 릴리스 노트의 핵심 성능 증빙 링크를 클릭했을 때 404 오류를 만나 신뢰도가 저하된다.
- **Suggested Fix**:
  1. `CHANGELOG.md:15`의 `[실측 기록](tasks/evidence/performance060-release.json)`을 `[실측 기록](https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json)`으로 전환한다.
  2. `BUILD_GUIDE.md:25`의 `GarbageHero-v0.3.0-windows-x86_64.zip`을 `GarbageHero-v0.6.0-windows-x86_64.zip`으로 갱신한다.
- **Re-audit Method**: `.github/workflows/build-release.yml:83`과 동일한 `awk` 명령으로 `## [0.6.0]` 절을 추출했을 때 상대 링크가 0건이고 절대 태그 URL이 `tasks/evidence/performance060-release.json`과 일치하는지, `BUILD_GUIDE.md:25`가 `v0.6.0`으로 갱신되었는지 확인한다.
- **Owner**: Coder
- **Notes**: v0.6.0 `PASS` 게이트 비차단이나 `v0.6.0` 태그 푸시 직전 최우선(`P1-1`) 2줄 보정을 강하게 권고함(Section 7.2·8.2 참조).

---

## 4. Pass 2 — Debug Review

직전 14차 보고서(`docs/audit/audit_report_14.md`)에서 Phase 6로 이월되었던 Pass 2 Finding **4건(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036` — Major 1 + Minor 2 + Info 1)**은 **4/4 (100%) 전원 `Resolved`**로 독립 교차 검증되었습니다. 다만 Phase 6 최적화 구현(`minimap.gd` `_draw_sig`, `fields.gd` 64m MultiMesh 셀, `tests/area_map.gd` 사전 구움 지도 테스트)을 심화 교차 프로브와 실 `1920×1080` Forward+ Vulkan 픽셀 대조로 감사하는 과정에서 비차단 **`Minor` Known Issues 2건(`DBG-F097`, `DBG-F098`)** 및 비차단 **`Info` Observation 1건(`DBG-F099`)**을 발굴해 Section 4.2에 14필드 완비 형식으로 기록합니다. 또한 4건의 후보 가설은 실측 프로브로 반증 기각(오탐 **0건**, Section 4.3 참조)했습니다.

### 4.1 기존 Pass 2 이월 Findings Phase 6 추적표 (`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036` — 4/4 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 · 심각도 | Phase 6 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`DBG-F096`** *(14차 Known)* | 호위 미출현 단독 필드보스(`boss.pack_id == ""`) 사망 시 2페이즈 소환수 즉시 정리 누락 · `Minor` | **`Resolved`** | `game/scripts/field_director.gd:285-289,462-463`, `game/tests/phase5_encounters_test.gd:745-756` | `game/tests/phase5_encounters_test.gd` (**622/0**, `+3`), 독립 프로브 `PROBE_DBG_F096` | `_spawn()` `if slot < 0:` 및 `_on_summon_requested()`에 `if str(enemy.pack_id).is_empty(): enemy.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]` 적용. 실측: `PROBE_DBG_F096 pack_id=62dd60860f95cc6d2dea719b-boss-17 before=3 after=0` 및 `phase5_encounters_test.gd:745-756` 3건 회귀 단언 통과(`spec.md:9` 완전 충족) | 없음 | 없음 |
| **`DBG-F054`** *(5~8차 장기)* | 512×448m MultiMesh 셀 통합 · 단일 GLB 컬링 · 바퀴 폴리곤 · 초기 빌드 `clustered_sites` 최적화 · `Minor` | **`Resolved`** | `art/blender/village_assets.py`, `art/blender/field_props_v060.py`, `game/assets/models/field/` 바퀴형 6종 GLB, `game/scripts/world/fields.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`, `game/scripts/world.gd` | `game/tests/world_test.gd` (**210,869/0**, `+99`), 공식 통합 빌드 (`435.76s`), GLB 바이너리 파싱, `art/review/v060_phase6_field_opt.png` 육안 검수 | 바퀴형 필드 프롭 6종 바이너리 파싱 실측 `22,884 tris`(`prop_wrecked_wagon.glb` `4,608`, `prop_broken_cart.glb` `2,016`, `prop_forest_log_wagon.glb` `4,288`, `prop_desert_caravan_wreck.glb` `3,540`, `prop_grave_hearse_wreck.glb` `4,176`, `prop_volcano_minecart.glb` `4,256` — `42,100→22,884`, **-45.6%**; `village_carriage.glb` `12,240 tris` 보존), MultiMesh 64m/8m 해시/68m 컬링, `scenery_mesh.gd` 32m 셀, `terrain.gd` `PackedByteArray`+차분 법선+76m `WalkableRidge`, `world.gd` 5m `clustered_sites`, 통합 빌드 `821.9→435.76s` (1.89× 단축), `world_test.gd` 210,869/0 통과 | 64m 셀 확대 대비 `fields.gd:1060` `visibility_range_end = 76.0` 미상향에 따른 거대 프롭 시각 팝인(비차단) | **`DBG-F098`** (`Minor`) |
| **`DBG-F064`** *(7~9차 장기)* | `AreaMap.chart_texture()` 콜드 베이크 사전 구움(`game/assets/maps/`) 최적화 · `Info` | **`Resolved`** | `game/assets/maps/` 15 PNG + 15 `.import` (`compress/mode=0`), `game/scripts/area_map.gd:32,457-504`, `art/maps/bake_charts.gd`, `tests/area_map.gd:83-95` | `tests/area_map.gd` (**0 fail**), 독립 프로브 `PROBE_MAP_PARITY`, `art/review/map_town.png`·`art/review/map_forest.png` 육안 검수 | `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` (**15/15 100% 비트 일치**), `use_prebaked=true` 15/15 `CompressedTexture2D` / `false` 15/15 `ImageTexture`; 전체 합계 `7,723.02ms → 163.80ms` (**47.1× 단축**: 마을 `419.71→3.55ms` [118×], 필드 `841.46~1,115.15→20.34~27.79ms` [34~49×], 실내 8종 `1,512.91→14.03ms` [108×]); 커스텀 `bounds`/`chart_id` CPU 폴백 및 `FORMAT_L8` 방어 유지 | 향후 지형·도로 수정 시 stale PNG 회귀를 자동 감지하는 동치 단언 부재(현시점 15/15 비트 일치) | **`DBG-F099`** (`Info` Obs) |
| **`DBG-F036`** *(4~8차 장기)* | 공식 Windows 릴리스 지옥 3 · 화산 41액터 `1920×1080` Forward+ Vulkan 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표 · `Major` | **`Resolved`** | `game/scripts/world.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/village_ink.gd`, `game/scripts/world/painted_solid.gdshader`, `game/scripts/world/village_prop_solid.gdshader`, `game/scripts/enemy.gd`, `game/scripts/monster_model.gd`, `game/scripts/monster_attack.gd`, `game/scripts/main.gd`, `game/scripts/minimap.gd`, `tasks/evidence/performance060-release.json` | 공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현(`GarbageHero.exe`, `BENCH_RC=0`, `WALL_S=159.471s`), 단독 헤드리스 `--benchmark`(`rc=0`), 공식 46/46 QA, `PROBE_MINIMAP_CACHE`·`PROBE_MINIMAP_WP` | `SHADOW_ORTHOGONAL`, Early-Z 전용 셰이더 2종, 캐시·무할당 `movement_speed_at()`, `enemy.gd` `max_slides=3`·정지 스킵 등 적용(`runtime_benchmark.gd` 무변경). 코더 증빙 `frames=12,542, median_ms=9.518,` **`p95_ms=14.608` (`≤ 16.7ms` PASS)**, `p99_ms=16.650` + **감사관 독립 재현** `frames=11,173, median_ms=10.652,` **`p95_ms=16.601` (`≤ 16.7ms` PASS, `v0.5.0` `18.410ms` 대비 -9.8%)**, `p99_ms=19.678` (-29.4%), `action_signals` 100% 일치 | ① 장시간 열 부하 시 Radeon 780M 여유 `0.099ms` 주의; ② `minimap.gd:126-137` `_draw_sig` 최적화 시 상자/표석 상태 누락(비차단) | **`DBG-F097`** (`Minor`) |

### 4.2 15차 신규 Pass 2 Findings (3건: 비차단 `Minor` Known Issues 2건 + `Info` Observation 1건 — `DBG-F097`, `DBG-F098`, `DBG-F099`)

#### [DBG-F097] `minimap.gd:126-137` `_draw_sig` 해시에 보물 상자 개봉(`c.opened`)·표석 활성(`wp.active`) 상태 누락으로 정지 상태 마커 색상 갱신 누락

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 실시간 코너 미니맵 재그리기 최적화(`game/scripts/minimap.gd:76-84,126-137,193-202`, `tests/minimap_fow.gd`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: Phase 6 프레임 최적화(`DBG-F036`)로 도입된 `minimap.gd:126-137`의 `_draw_sig` 해시가 `_waypoints.size()`와 `_caches.size()` 개수만 포함하고 각 요소의 상태(`c.opened`, `wp.active`)를 반영하지 않아, 플레이어가 정지한 채 보물 상자를 개봉하거나 중계 표석을 활성화할 때 미니맵 마커 색상이 즉시 갱신되지 않는다.
- **Evidence**:
  - `game/scripts/minimap.gd:76-84,126-137`: `_waypoints`에 `{"pos", "active"}`, `_caches`에 `{"pos", "opened"}`를 기록하지만 `L132` 해시는 `_waypoints.size(), _caches.size(), _services.size()`만 포함한다. 실제 렌더링 `L197`은 `S.MUTED if c.opened else S.GOLD`, `L202`는 `S.MINT if wp.active else S.MUTED`를 사용한다.
  - 정지 상태 조건 분석: 상자 개봉(`2.2m < 34.0m` FoW 반경으로 이미 개방 완료)과 표석 활성(상호작용 거리 `6m` + 표석 개방 반경 `24m = 30m < 34m` 삼각부등식으로 플레이어 기존 FoW 반경 내부에 포함되어 `fog.version` 불변) 모두 다른 해시 키(`_player_local`, `_facing`, `_fog_version`, `_caches.size()`, `_waypoints.size()`)를 변화시키지 않아 `sig == _draw_sig`로 `queue_redraw()`가 스킵된다.
  - **`p6-verifier` 독립 런타임 프로브 실측**:
    - **`PROBE_MINIMAP_CACHE open_ok=true sig_same=true draws=0 cache_opened_in_mini=true caches_size=1`**
    - **`PROBE_MINIMAP_WP act_ok=true sig_same=true draws=0 fog_same=true wp_active_count=2 wp_size=3`**
- **Expected**: 플레이어가 보물 상자를 개봉(`GOLD → MUTED`)하거나 중계 표석을 활성화(`MUTED → MINT`)한 즉시 정지 상태에서도 코너 미니맵의 해당 마커 색상이 즉시 갱신되어야 한다.
- **Actual**: 상자 개봉 및 표석 활성 직후 정지 상태에서는 `_draw_sig`가 동일하게 계산되어 `draws=0`으로 미니맵이 재그리기되지 않으며, 플레이어가 `0.1m` 이상 이동하거나 시선을 회전할 때까지 이전 색상(미개봉 금색 / 비활성 회색)이 잔존한다.
- **Impact**: `0.1m` 이동 또는 방향 전환 시 자가 회복되고 게임 상태·저장·전체 지도(`AreaMap`)에는 영향이 없는 비차단 UX 결함이나, 상호작용 직후 즉각적 시각 피드백 일관성이 떨어진다.
- **Suggested Fix**: `game/scripts/minimap.gd:76-84` 루프에서 추가 힙 할당 없이 정수 비트마스크 `var wp_active_mask := 0` (`if bool(wp.active): wp_active_mask |= 1 << wp_i`) 및 `var cache_open_mask := 0` (`if is_open: cache_open_mask |= 1 << cache_i`)를 누적해 `L126-134` `_draw_sig` 해시에 포함한다. 또한 `tests/minimap_fow.gd`에 정지 상태 상자 개봉·표석 활성 직후 `_draw_sig` 변경(또는 `draw` 시그널 발생) 회귀 단언을 추가한다.
- **Re-audit Method**: `PROBE_MINIMAP_CACHE`·`PROBE_MINIMAP_WP` 동등 시나리오가 포함된 `tests/minimap_fow.gd`를 실행해 `sig_same == false` 및 `draws >= 1` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: `game/scripts/hud.gd:333,418,464`가 설정 적용·레이아웃·패널 닫기마다 무조건 `minimap.queue_redraw()`를 호출하므로 `text_scale`/`S.binding("minimap")`의 실플레이 stale은 발생하지 않음(기각). 다만 방어적 코딩 차원에서 `_draw_sig`에 `roundi(text_scale * 100.0)` 및 `S.binding("minimap")`을 함께 포함해 두는 것을 권장한다.

#### [DBG-F098] `fields.gd:1029,1060-1061` 64m MultiMesh 셀 확대 대비 `visibility_range_end = 76.0` 미상향으로 인한 화면 내 시각 팝인

- **Pass**: Debug
- **Pattern**: `DBG-001`, `IMP-001`
- **Area**: 필드 MultiMesh 공간 분할 및 거리 컬링(`game/scripts/world/fields.gd:1029,1057-1063`, `game/assets/models/field/prop_snow_ice_arch.glb`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: Phase 6 최적화(`DBG-F054`)에서 MultiMesh 셀 크기를 `32m → 64m`로 2배 확대(셀 반대각선 `+22.62m` 증가)하면서 `grove.visibility_range_end = 76.0` / `visibility_range_end_margin = 8.0`은 그대로 유지했다. Godot 4.7.2는 MultiMesh의 가시 거리를 전체 셀 AABB 중심 거리(`d_center`) 기준으로 판정하므로, 대형 셀의 화면 안쪽 가장자리에 놓인 대형 필드 프롭(예: 설원 `prop_snow_ice_arch`)이 카메라 화면 상단 28% 깊이까지 진입한 상태에서 완전히 사라졌다가 갑자기 팝인(pop-in)한다.
- **Evidence**:
  - `game/scripts/world/fields.gd:1029,1060-1061`: `var key := Vector3i(floori(p.x / 64.0), floori(p.y / 64.0), variation)`으로 64m 셀을 구성하되, `grove.visibility_range_end = 76.0`, `grove.visibility_range_end_margin = 8.0`을 기존 32m 셀 값 그대로 유지.
  - **`p6-verifier` 실 `1920×1080` Forward+ Vulkan 픽셀 대조 및 정확한 컷오프 실측**:
    - 엔진 판정식 실증: **`VK2_EXACT_CUTOFF var=13 cnt=5 total_cell_px=328 d_origin=84.05 d_center=79.81 d_surface=41.66 engine_cutoff=79.85`** — Godot 4.7.2가 `d_surface`(`41.66m`)가 아닌 셀 AABB 중심 거리 `d_center`(`79.81m`)로 `visibility_range_end`를 평가함을 `0.05m` 정밀도로 실증.
    - 설원 `R4` 실렌더 픽셀 차분(`visibility_range_end = 76.0` vs `120.0`):
      - **`R4 (74,10) base=0 76_vs_120={diff_px=17751, max_d=142, bbox=[0,107,1813,303]}`** — 거대 얼음 아치(`prop_snow_ice_arch`)와 그림자가 `1920×1080` 화면 상단 `y=107..303`(화면 상단 28% 깊이)까지 완전히 소실되었다가 갑작스레 팝인함을 직접 육안 비교 확인.
      - **`R4 (75,13) diff_px=9371 (max_d=145, bbox=[0,0,1919,182])`**
      - **`R4 (65,2) diff_px=13369 (max_d=203)`**
      - **`R4 (68,8) diff_px=322`**
- **Expected**: 64m MultiMesh 셀에 배치된 대형 필드 프롭과 그 그림자는 직교 카메라 가시 프러스텀 내부에 이미 진입한 상태에서 갑작스럽게 사라지거나 팝인하지 않아야 한다.
- **Actual**: 셀 AABB 중심이 카메라에서 `76.0m + margin` 바깥에 놓이면 셀 안쪽 끝(`d_surface ≈ 41.66m`)이 화면 상단 28% 깊이까지 들어와 있는데도 MultiMesh 전체가 컬링되어 거대 프롭이 소실된 뒤 이동 중 갑자기 나타난다.
- **Impact**: 충돌체(`StaticBody3D`), 스폰, 전투 판정, 세이브 로직에는 전혀 영향이 없는 순수 시각 결함(비차단)이나, 설원 등 대형 프롭이 배치된 구역을 이동할 때 화면 상단부에서 눈에 띄는 팝인이 발생한다.
- **Suggested Fix**: `game/scripts/world/fields.gd:1060`의 `grove.visibility_range_end`를 `76.0`에서 **`100.0`**으로 상향(`grove.visibility_range_end_margin = 8.0` 유지; 셀 반대각선 증가분 `+22.62m` 보정)해 64m 셀 안쪽 프롭이 프러스텀 진입 전에 컬링 해제되도록 한다.
- **Re-audit Method**: `fields.gd:1060` 상향 후 ① 설원 `R4 (74,10)`·`(75,13)`·`(65,2)` Forward+ Vulkan `1920×1080` 픽셀 대조(`100.0` vs `120.0`)에서 `diff_px == 0`을 확인하고, ② 공식 Windows 릴리스 120초 GPU 벤치마크(`DBG-F036`)가 `p95 ≤ 16.7ms`를 유지하는지 확인한다.
- **Owner**: Coder
- **Notes**: 64m 셀 확대 자체(`DBG-F054`)는 드로우콜·노드 수 `-66.1%`로 유효하므로 `DBG-F054`는 `Resolved`로 마감하고, 본 1줄 상수 불일치만 비차단 `Minor` Known Issue로 분리했다. `v0.6.0` 태그 푸시 직전 경량 폴리시 적용을 강하게 권고한다(단, 상향 후 화산 41액터 GPU 프레임 영향이 미미한지 확인 권장).

#### [DBG-F099] `tests/area_map.gd:83-95` 사전 구움 지도 15종 ↔ 런타임 CPU 베이크 픽셀 동치 및 `CompressedTexture2D` 반환 경로 미단언

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: 사전 구움 카르토그래피 회귀 테스트(`tests/area_map.gd:83-95`, `game/scripts/area_map.gd:32,457-504`, `art/maps/bake_charts.gd`)
- **Severity**: `Info` *(비차단 Observation)*
- **Status**: `Verified`
- **Summary**: 현시점 15종 사전 구움 지도(`game/assets/maps/`)는 독립 프로브 `PROBE_MAP_PARITY`에서 런타임 `bake_chart_image()` 출력과 `diff_bytes=0, max_diff=0`으로 100% 비트 일치함이 검증되었다. 그러나 공식 QA 스위트 `tests/area_map.gd:83-95`는 파일 로드·크기·로딩 시간(`<500ms`)만 단언할 뿐, `AreaMap.chart_texture()`가 실제로 `CompressedTexture2D`를 반환하는지 및 `bake_chart_image()` 출력과 픽셀이 일치하는지는 자동 검증하지 않는다.
- **Evidence**:
  - `tests/area_map.gd:83-95`: `load(p_path) as Texture2D`의 크기(`768×604`, `1024×896`, `512×448`)와 15종 총 로딩 시간 `pre_ms < 500.0`만 단언.
  - `p6-verifier` 독립 프로브 `PROBE_MAP_PARITY`: 현시점 15/15종 모두 `diff_bytes=0, max_diff=0`, `use_prebaked=true` 시 15/15 `CompressedTexture2D`, `false` 시 15/15 `ImageTexture`, 총 `7,723.02ms → 163.80ms` (47.1× 단축) 확인.
- **Expected**: 향후 지형·도로·실내 레이아웃 수정 후 `art/maps/bake_charts.gd` 재실행을 누락하더라도 공식 `--test` 단계에서 stale PNG 회귀를 자동 감지할 수 있어야 한다.
- **Actual**: 현시점에는 15/15 비트 일치가 충족되어 결함은 없으나, 미래 변경 시 자동 회귀 방지망이 크기·로딩 속도 단언에 그친다.
- **Impact**: 현재 릴리스 동작에는 영향이 없는 비차단 관찰 사항이나, 후속 패치(v0.6.1+)에서 지형/도로 변경 시 사전 구움 지도 불일치를 놓칠 위험이 있다.
- **Suggested Fix**: `tests/area_map.gd:83-95`에 대표 지역 3종(`town`, `field_0`, `interior_inn`)을 대상으로 ① `AreaMap.chart_texture(snap) is CompressedTexture2D` 반환 경로 확인 및 ② `prebaked.get_image()`와 `AreaMap.bake_chart_image(snap)`의 픽셀 바이트 일치(`diff == 0`) 단언을 추가한다.
- **Re-audit Method**: `tests/area_map.gd` 실행 통과(`0 failures`) 및 임시 픽셀 변조 시 단언이 실패함을 확인한다.
- **Owner**: Coder
- **Notes**: 현시점 15/15 비트 일치를 독립 검증했으므로 `Status: Verified` (`Info` Observation)로 Section 8.2에 기록한다.

### 4.3 기각된 Pass 2 후보 4건 교차 검증 기록 (오탐 0건)

| 후보 가설 | 검증 대상 코드 | 독립 프로브 실측 결과 | 판정 |
| --- | --- | --- | :---: |
| `SHADOW_ORTHO_CUTOFF` (28m/40m 원거리 그림자 절단 우려) | `game/scripts/world.gd:473-474` | `PROBE_VK_SHADOW_OUTDOOR R4 (76,20) diff_40_vs_90=0, diff_40_vs_10=0`; `PROBE_VK_SHADOW_INDOOR inn (0,3.5) diff_28_vs_60=0, diff_28_vs_5=0` (Godot 4.7.2 `PROJECTION_ORTHOGONAL` 카메라는 `directional_shadow_max_distance` 미적용) | **기각 (결함 없음)** |
| `ENEMY_OPT_EDGE` (경사면 정지 적 `hook`+`stun` 부유 우려) | `game/scripts/enemy.gd:302-315` | `PROBE_ENEMY_EDGE slope_ny=0.9910 landed=true y_err_before=0.0520 max_y_err=0.0000 on_floor_after=true` | **기각 (결함 없음)** |
| `PREBAKED_MAP_PARITY` (`terrain.gd` `round()` 이후 stale PNG 우려) | `game/assets/maps/` 15종, `game/scripts/world/terrain.gd` | `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` (100% 비트 일치) | **기각 (결함 없음)** |
| `minimap.gd` `text_scale`/`S.binding("minimap")` 실플레이 stale 우려 | `game/scripts/minimap.gd:126-137`, `game/scripts/hud.gd:333,418,464` | `hud.gd` 설정 적용·레이아웃·패널 닫기마다 무조건 `minimap.queue_redraw()` 호출 확인 | **기각 (`DBG-F097` Notes 메모)** |

---

## 5. Pass 3 — Security & Packaging Review

직전 14차 보고서에서 Phase 6로 이월되었던 Pass 3 Finding **1건(`SEC-F007`, `Info`)이 `Resolved`**로 교차 검증되었습니다. 갓 빌드한 실물 Windows 배포 패키지(`GarbageHero.pck`)에 대해 독립 Python `GDPC` 바이너리 헤더 파싱(`1,985`엔트리 전수 검사)을 수행한 결과, **실물 보안·패키징 누출은 0건**(`.mcp=0`, `tests=0`, `*.blend*=0`, raw `.gd=0`)이며 Save Schema v5(`game/scripts/slot_store.gd` 390줄)도 Phase 5~6 전 기간 무변경 보존되었습니다. 다만 스모크 검증 스크립트 자체의 사각지대 **1건(`SEC-F016`, `Minor` Known Issue)**과 작업 기록 문서 내 로컬 엔진 절대경로 **1건(`SEC-F017`, `Info` Observation)**을 발굴해 Section 5.3에 14필드 완비 형식으로 기록합니다.

### 5.1 기존 Pass 3 이월 Finding Phase 6 추적표 (`SEC-F007` — 1/1 `Resolved`, `AI_AUDIT_DOC_STANDARD.md` §16)

| Original finding ID | 원제 · 심각도 | Phase 6 상태 | Changed documents/files | Tests/commands re-run | Passing evidence | Remaining risks | New findings |
| --- | --- | :---: | --- | --- | --- | --- | --- |
| **`SEC-F007`** *(5~8차 장기)* | `export_presets.cfg` `*.blend,*.blend1` 방어 배제 필터 명시 및 `.pck` 확장 스모크 정비 · `Info` | **`Resolved`** | `game/export_presets.cfg:8,24`, `tests/packaged_glyphs.gd`, `scripts/build.py:162-177` | 공식 Windows 통합 빌드 + 확장 `.pck` 스모크 (`BUILD_RC=0`), Python 독립 `GDPC` `.pck` 바이너리 파싱(`1,985`엔트리), `PROBE_PCK_ISO` | `game/export_presets.cfg:8,24` Windows/Linux 대칭 `exclude_filter="tests/*,.mcp/*,*.blend,*.blend1"` 적용; 공식 스모크 `PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root` + `PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`; **독립 Python `GDPC` 바이너리 검사(`file_count=1,985`)에서 `.mcp=0, tests=0, *.blend*=0, maps=15(+15 .ctex), glyphs=79(+79 .ctex)` 실물 누출 0건 직접 증명** | 검증 스크립트 `tests/packaged_glyphs.gd` 자체의 `.gdc` 빈 문자열 읽기 및 `.godot/imported/` 미스캔 사각지대(실물 `.pck` 안전) | **`SEC-F016`** (`Minor`) |

### 5.2 Save Schema v5 불변 · 독립 `GDPC` `.pck` 바이너리 검사 · 배포 위생 · 라이선스 동봉 요약

1. **Save Schema v5 불변 및 신뢰 경계 비회귀**:
   - `game/scripts/slot_store.gd`: **390줄**, `SCHEMA = 5`, `MAGIC = "GH01"`, **`SHA-256: CD889E66F4CE20AF9A2A3D629E850D16D4BF9684B242D26EAC2B55AF4B901A6F`** (Phase 5~6 전 기간 0바이트 무변경).
   - `game/tests/audit_regression_test.gd` **`134/0`**, `game/tests/save_guard_test.gd` **`0 fail`**, `game/tests/expansion_session_test.gd` **`115/0`**, `game/tests/expansion_030_test.gd` **`61/0`**, `game/tests/session_test.gd` **`1,536/0`** 전수 무회귀.
2. **실물 Windows 배포 아티팩트 · 결정적 바이너리 일치 · 독립 `GDPC` 파싱 (`p6-verifier`)**:
   - `GarbageHero-v0.6.0-windows-x86_64.zip`: `254,416,224` B, 7 entries (감사 재빌드 ZIP SHA-256 `9DED1F3495A64114DCA1F7FDD3A81595C43BAAF758BC78F8681C9DF4D6DFF050` — ZIP 엔트리 타임스탬프 외 내부 바이너리 완전 결정적 일치).
   - `GarbageHero.exe`: `109,268,480` B, SHA-256 **`D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562`** (코더 기록과 100% 바이트 일치).
   - `GarbageHero.pck`: `219,201,056` B, SHA-256 **`DF137C4783F4EE3355DA6EF900B3F733B8530652C9A502D6DFCFACC1E9BF6976`** (코더 기록과 100% 바이트 일치).
   - 라이선스 5종 동봉 확인(`LICENSE`, `NOTICE`, `licenses/Godot-COPYRIGHT.txt`, `licenses/Godot-LICENSE.txt`, 및 `game/assets/fonts/OFL.txt` → 패키지 내 `NotoSansKR-OFL.txt`).
   - **독립 Python `GDPC` 바이너리 헤더 파싱 실측**: `magic=b'GDPC', fmt_ver=4, godot=4.7.2, flags=2, file_base=112, file_count=1,985`:
     - 금지 자산 누출: **`.mcp/` = 0건**, **`tests/` = 0건**, **`*.blend*` = 0건**, raw `.gd` = **0건** (컴파일 `.gdc` **57건**).
     - 필수 자산 완비: `assets/maps/` `.png.import` **15건** + `.godot/imported/` `.ctex` **15건**; `assets/ui/glyphs/` `.svg.import` **79건** (raw `.svg` 0건) + `.ctex` **79건**; `assets/ui/items/` **135건**; `assets/models/` `.glb` **309건**.
3. **로컬 환경·비밀값·PII 위생**:
   - 1차 공개 문서 8종(`README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md`, `spec.md`, `designs.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `LESSONS_LEARNED.md`) 내 개발자 로컬 절대경로 **0건**, 비밀값·API 키·토큰·PII **0건**.
   - `game/` 내 `.blend`·`.pyc`·`override.cfg` **0건**, `dist/` 오염 **0건**, `<TEMP>` 삭제 완료(`CLEANED_EXISTS=False`).

### 5.3 15차 신규 Pass 3 Findings (2건: 비차단 `Minor` Known Issue 1건 + `Info` Observation 1건 — `SEC-F016`, `SEC-F017`)

#### [SEC-F016] `tests/packaged_glyphs.gd` `.pck` 누출·정적 글리프 검증의 False-Green 사각지대

- **Pass**: Security
- **Pattern**: `SEC-006`, `TEST-001`
- **Area**: 배포 `.pck` 자동 검증 스크립트 및 빌드 스모크(`tests/packaged_glyphs.gd:3-22,41-51,58-70`, `scripts/build.py:162-177`, `game/export_presets.cfg:8,24`)
- **Severity**: `Minor` *(비차단 Known Issue)*
- **Status**: `Needs Fix`
- **Summary**: 실물 `GarbageHero.pck` 자체는 독립 `GDPC` 바이너리 검사 결과 누출 **0건**으로 완전히 안전하지만, 이를 자동 감시하는 `tests/packaged_glyphs.gd`에 세 가지 False-Green 사각지대가 존재해 향후 신규 글리프 추가나 에셋 누출 회귀를 놓칠 위험이 있다.
- **Evidence**:
  - **사각지대 ① `hud_shell.gd` 정적 글리프 정규식 추출 무효화 (`tests/packaged_glyphs.gd:41-51`)**: 릴리스 내보내기 시 `.gd` 스크립트가 `.gdc`/`.gd.remap`으로 컴파일되므로 격리 프로젝트에서 `FileAccess.get_file_as_string("res://scripts/hud_shell.gd")`가 항상 빈 문자열 `""`을 반환해 `rx.search_all(shell_src)`가 0건만 탐색한다(현재는 `L44-49` 하드코딩 `checked_refs` 26종에만 의존).
  - **사각지대 ② `_scan_forbidden_blend()` 스캔 범위 불완전 (`tests/packaged_glyphs.gd:3-22,68-70`)**: 하위 디렉터리 4곳(`res://assets`, `res://scripts`, `res://data`, `res://scenes`)만 재귀 스캔하고 `.godot/imported/`(918엔트리)·루트(`res://`)·`.blend.import`·`.blend2+`·`DirAccess.open() == null` 실패를 탐지하지 못한다.
  - **사각지대 ③ `tests/`·`.mcp/` 표본 편중 (`tests/packaged_glyphs.gd:58-66`)**: `tests/` 누출 검사가 2개 파일(`session_test.gd`, `world_test.gd`)만 조회하고 `.mcp/` 검사도 구 파일명(`mcp_bridge.gd`, `config.json`)에 편중되어 있다.
  - **`p6-verifier` 격리 `.pck` 마운트 프로브 실측**:
    - **`PROBE_PCK_ISO loaded=true shell_len=0 rx_hits=0 file_gd=false file_gdc=true res_gd=true cnt_assets=921 cnt_scripts=97 cnt_godot_imp=918 mcp_dir=false tests_dir=false`**
- **Expected**: `scripts/build.py --smoke` 및 `tests/packaged_glyphs.gd`는 `.pck` 전체 엔트리(1,985건)에 대해 `.mcp/`·`tests/`·`*.blend*` 누출 0건을 결정론적으로 보증하고, `hud_shell.gd`의 실제 원본 소스에서 정적 SVG 참조를 1건 이상 추출해 비공백 단언으로 검증해야 한다.
- **Actual**: 실물 `GarbageHero.pck`는 누출 0건이지만 `tests/packaged_glyphs.gd`의 `shell_src` 길이가 항상 `0`(`rx_hits=0`)이고 `.godot/imported/` 918엔트리와 전체 `GDPC` 디렉터리 테이블을 스캔하지 못한다.
- **Impact**: 현재 릴리스 `.pck`에는 누출이 전혀 없어 즉시 보안 사고는 없는 비차단 결함이나, 향후 버전에서 신규 `hud_shell.gd` 정적 SVG 참조 누락이나 `.blend2`/신규 `tests/` 파일 혼입 회귀가 발생해도 스모크가 False-Green으로 통과할 수 있다.
- **Suggested Fix**:
  1. `scripts/build.py:smoke()` (`L162-177`)에 Python `GDPC` 헤더·엔트리 테이블 전수 파싱 검증(`file_count > 0`, 모든 엔트리 경로에 `.mcp/`, `tests/`, `.blend` 패턴 0건 단언)을 추가한다.
  2. `scripts/build.py:168-172` 매니페스트 JSON에 원본 `game/scripts/hud_shell.gd` 경로를 전달하고, `tests/packaged_glyphs.gd:41-51`이 해당 원본 파일을 읽어 `not shell_src.is_empty()` 및 `rx.search_all(shell_src).size() > 0`을 명시 단언하게 한다.
  3. 방어적 보강으로 `game/export_presets.cfg:8,24`의 `*.blend,*.blend1`을 `*.blend*`로 확장하는 것을 권장한다.
- **Re-audit Method**: `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --smoke` 실행 시 ① Python `GDPC` 엔트리 전수 검증 통과(`file_count > 0`, 금지 패턴 0건) 및 ② `tests/packaged_glyphs.gd` `shell_len > 0, rx_hits > 0` 통과를 확인한다.
- **Owner**: Coder
- **Notes**: 독립 `GDPC` 바이너리 검사로 실물 `.pck` 안전성이 완전 증명되었으므로 `SEC-F007`은 `Resolved`로 마감하고, 스모크 검증기 자체의 방어 깊이 보강만 비차단 `Minor` Known Issue(`SEC-F016`)로 분리했다.

#### [SEC-F017] `tasks/volume_up_060.md` 내 개발자 로컬 엔진 절대경로 6건 기재

- **Pass**: Security
- **Pattern**: `SEC-002`
- **Area**: 내부 기획·검증 기록 문서 위생(`tasks/volume_up_060.md:255,290,325,354,389,451`)
- **Severity**: `Info` *(비차단 Observation)*
- **Status**: `Verified`
- **Summary**: 1차 공개 문서 8종(`README.md`, `CHANGELOG.md`, `BUILD_GUIDE.md` 등)에는 개발자 로컬 경로·비밀값·PII가 0건이나, 저장소 추적 예정 기획·검증 기록 `tasks/volume_up_060.md`에 개발자 워크스테이션 로컬 엔진 절대경로(`C:\LocalDev\godot_engine\current\godot.exe`)가 6회 기재되어 있다.
- **Evidence**:
  - `tasks/volume_up_060.md:255,290,325,354,389,451`: `--godot C:\LocalDev\godot_engine\current\godot.exe` 6건 기재.
  - 1차 공개 문서 8종 및 배포 `.pck`/ZIP: 로컬 경로 **0건**, 비밀값·PII **0건**.
- **Expected**: 공개 저장소에 커밋되는 작업 기록 문서에서도 환경 의존적 로컬 절대경로 대신 `<GODOT_PATH>` 등 이식 가능한 표기를 사용하는 것이 바람직하다.
- **Actual**: `tasks/volume_up_060.md` 6개 행에 `C:\LocalDev\godot_engine\current\godot.exe`가 그대로 기재되어 있다(사용자 계정명·비밀키·PII는 미포함).
- **Impact**: 개인 식별 정보나 자격 증명 노출이 전혀 없고 배포 패키지에도 포함되지 않아 보안 위협은 없는 비차단 위생 관찰 사항이다.
- **Suggested Fix**: 공개 커밋 전 `tasks/volume_up_060.md:255,290,325,354,389,451`의 `C:\LocalDev\godot_engine\current\godot.exe` 6건을 `<GODOT_PATH>`로 일괄 치환한다.
- **Re-audit Method**: `tasks/volume_up_060.md`에서 `LocalDev` 문자열 검색 결과가 0건인지 확인한다.
- **Owner**: Coder
- **Notes**: `Status: Verified` (`Info` Observation)로 Section 8.2에 기록한다.

---

## 6. Cross-Pass Conflicts

**15차 v0.6.0 Phase 6 최종 릴리스 감사의 활성 Cross-Pass Conflicts는 0건**입니다(다음 미사용 ID: **`XPF-F020`**).

### 6.1 직전 Phase 5 Cross-Pass Conflicts 종결 유지 및 15차 무충돌 확인

| 구분 | ID 범위 | 상태 | 확인 근거 |
| --- | --- | :---: | --- |
| **Phase 5 기존 Cross-Pass Conflicts (3건)** | `XPF-F017`, `XPF-F018`, `XPF-F019` | **`Resolved` 3/3 무회귀 유지** | `game/tests/phase5_encounters_test.gd` **`622/0`** (`DBG-F096` 추가 포함), `tests/phase5_combat_ui.gd` **`27/0`**, Save Schema v5 `slot_store.gd` 390줄 무변경으로 재발 0건 |
| **15차 Phase 6 신규 Cross-Pass Conflicts (0건)** | *(다음 미사용 ID `XPF-F020`)* | **활성 0건** | 신규 7건(`IMP-F066`, `IMP-F067`, `DBG-F097`, `DBG-F098`, `DBG-F099`, `SEC-F016`, `SEC-F017`)은 모두 국소적 비차단 `Minor`/`Info` 항목이며, Pass 1/Pass 2/Pass 3 간 하드 게이트 상충(예: 구현 완료 주장 vs 실물 보안 누출 또는 공식 빌드/벤치 실패)이 전혀 없음 |

---

## 7. Prioritized Action Plan

### 7.1 P0 차단 항목 (v0.6.0 최종 릴리스 `PASS` 차단): **0건**

- 직전 `docs/audit/audit_report_14.md`의 이월 **5건**(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`)이 **5/5 (100%) `Resolved`**로 독립 검증되었고, 신규 `Critical` **0건**, 신규 `Major` **0건**, 실물 보안·패키징 누출 **0건**, `Needs Spec Clarification` **0건**, 활성 Cross-Pass Conflicts **0건**이므로 **v0.6.0 최종 릴리스 `PASS`를 차단하는 P0 필수 수정 항목은 0건**입니다.

### 7.2 P1 `v0.6.0` 공개 태그 푸시 직전 경량 프리-릴리스 폴리시 강력 권고 (비차단 `Minor` Known Issues 5건)

> 아래 5건은 `AI_AUDIT_DOC_STANDARD.md` §9 기준에 따라 v0.6.0 `PASS` 판정을 차단하지 않으므로 Section 8.2 `Known Issues`로 명시 이관합니다. 다만 모두 수정 규모가 매우 작고(1~25줄 수준) 공개 릴리스 완성도·릴리스 노트 무결성·시각 품질·CI 회귀 방어에 직접 기여하므로, **`v0.6.0` Git 태그 푸시 직전 단일 경량 프리-릴리스 폴리시 커밋으로 일괄 반영**할 것을 강하게 권고합니다.

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **P1-1** | **`IMP-F067`** | Implementation (`BUILD-001`/`IMP-004`) | `CHANGELOG.md:15`, `BUILD_GUIDE.md:25` | `CHANGELOG.md:15` 상대 링크를 절대 태그 URL(`https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json`)로 전환해 GitHub Release 404 방지 + `BUILD_GUIDE.md:25` `v0.3.0→v0.6.0` 갱신 |
| **P1-2** | **`DBG-F098`** | Debug (`DBG-001`/`IMP-001`) | `game/scripts/world/fields.gd:1060` | 64m MultiMesh 셀 반대각선 증가 보정으로 `grove.visibility_range_end = 100.0` 상향(`margin = 8.0` 유지) + `R4 (74,10)` 실렌더 팝인 `diff_px == 0` 및 GPU 벤치마크 무회귀 확인 |
| **P1-3** | **`DBG-F097`** | Debug (`DBG-001`) | `game/scripts/minimap.gd:76-84,126-137`, `tests/minimap_fow.gd` | 무할당 정수 비트마스크 `wp_active_mask`/`cache_open_mask` 누적 후 `_draw_sig` 포함(방어적으로 `roundi(text_scale * 100.0)`·`S.binding("minimap")` 병기 권장) + `tests/minimap_fow.gd` 정지 상태 상자/표석 갱신 회귀 단언 추가 |
| **P1-4** | **`IMP-F066`** | Implementation (`IMP-004`) | `README.md:7,50,68` | 여관 버프 정식 명칭(`튼튼한 식사`/`맑은 집중`/`가벼운 발걸음`), 21스킬 1~5랭크·`Q/E/R/T` 4슬롯, 단축키 `1/2/3`·`N`, 마을 마차 위치(`오른쪽 마차 정거장`) 동기화 |
| **P1-5** | **`SEC-F016`** | Security (`SEC-006`/`TEST-001`) | `scripts/build.py:162-177`, `tests/packaged_glyphs.gd:3-22,41-51`, `game/export_presets.cfg:8,24` | `scripts/build.py:smoke()`에 Python `GDPC` 엔트리 전수 파싱 검증(`file_count > 0`, 금지 패턴 0건) 추가, 매니페스트로 원본 `game/scripts/hud_shell.gd` 경로 전달·비공백/정규식 매치 단언 추가 + `export_presets.cfg:8,24` `*.blend*` 방어 확장 권장 |

### 7.3 P2 후속 유지보수 및 비차단 참고 항목 (`Info` Observations 4건: 신규 2건 + 기존 유지 2건)

| 우선순위 | Finding ID | 구분 | 대상 파일 · 줄번호 | 참고 및 개선 내용 |
| :---: | --- | --- | --- | --- |
| **P2-1** | **`SEC-F017`** | 15차 신규 Obs (`Info`) | `tasks/volume_up_060.md:255,290,325,354,389,451` | 공개 커밋 전 개발자 로컬 절대경로 6건을 `<GODOT_PATH>`로 치환 권장 |
| **P2-2** | **`DBG-F099`** | 15차 신규 Obs (`Info`) | `tests/area_map.gd:83-95` | 대표 지역(`town`, `field_0`, `interior_inn`)의 `CompressedTexture2D` 반환 경로 및 `bake_chart_image()` 픽셀 일치 자동 단언 보강 권장 |
| **P2-3** | **`IMP-F065`** | 기존 유지 Obs (`Info`) | `game/scripts/field_director.gd:839-854`, `game/scripts/minimap.gd:85-97` | `boss > named_boss` HUD/미니맵 우선순위 및 `route.trace` 합산 관찰 유지(계약 위반 없음) |
| **P2-4** | **`IMP-F043`** | 기존 유지 Obs (`Info`) | `game/assets/models/village/npc_innkeeper.glb`, `game/assets/models/village/npc_villager_a.glb`, `game/assets/models/village/npc_villager_b.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC 12/12 런타임 `LOOP_LINEAR` 유지; 향후 에셋 리임포트 시 `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

---

## 8. Accepted Risks, Known Issues, and Deferred Items

### 8.1 Accepted Risks (신규 승인 위험 수용: **0건**)

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 승인 처리한 신규 항목은 **0건**입니다.

### 8.2 Known Issues & Observations

#### A. 비차단 `Minor` Known Issues (5건 — `AI_AUDIT_DOC_STANDARD.md` §9 이관 · `v0.6.0` 태그 푸시 직전 경량 폴리시 강력 권고)

| Finding ID | Pass | 심각도 / Status | 연계 기존 ID | 대상 파일 · 줄번호 | 요약 및 비차단 근거 |
| --- | :---: | :---: | :---: | --- | --- |
| **`IMP-F066`** | Pass 1 | `Minor` / `Needs Fix` *(Known Issue)* | — | `README.md:7,50,68`, `game/data/hud_ko.tres:454,456,458`, `game/data/progression.gd:40-41`, `game/project.godot:34-45`, `game/scripts/world/village_layout.gd:6,14,39` | `README.md` 여관 버프 약칭·구 `Q/E/R` 3슬롯·단축키 `1/2/3`/`N` 누락·`"오른쪽 위 마차"` 문구 불일치(인게임 런타임/저장/성능 정상, 문서 안내 드리프트) |
| **`IMP-F067`** | Pass 1 | `Minor` / `Needs Fix` *(Known Issue)* | — | `CHANGELOG.md:15`, `.github/workflows/build-release.yml:83,94`, `BUILD_GUIDE.md:25` | `CHANGELOG.md:15` 상대 링크가 GitHub Releases 본문 추출 시 404 발생 및 `BUILD_GUIDE.md:25` `v0.3.0` 예시 잔존(빌드·패키지 무영향, 태그 푸시 전 2줄 보정 권고) |
| **`DBG-F097`** | Pass 2 | `Minor` / `Needs Fix` *(Known Issue)* | `DBG-F036` | `game/scripts/minimap.gd:76-84,126-137,193-202`, `tests/minimap_fow.gd` | 정지 상태 보물 상자 개봉(`c.opened`)·표석 활성(`wp.active`) 시 `_draw_sig` 불변으로 마커 색상 갱신 누락(`0.1m` 이동/회전 시 자가 회복, 게임 로직·저장·전체 지도 무영향) |
| **`DBG-F098`** | Pass 2 | `Minor` / `Needs Fix` *(Known Issue)* | `DBG-F054` | `game/scripts/world/fields.gd:1029,1060-1061`, `game/assets/models/field/prop_snow_ice_arch.glb` | 64m MultiMesh 셀 확대 대비 `visibility_range_end=76.0` 미상향으로 대형 프롭 화면 상단 28% 팝인(`diff_px=17,751`; 충돌체·스폰·로직 무영향, 1줄 상수 상향으로 해소 가능) |
| **`SEC-F016`** | Pass 3 | `Minor` / `Needs Fix` *(Known Issue)* | `SEC-F007` | `tests/packaged_glyphs.gd:3-22,41-51,58-70`, `scripts/build.py:162-177`, `game/export_presets.cfg:8,24` | 검증 스크립트 자체의 `.gdc` 빈 문자열 읽기(`shell_len=0`) 및 `.godot/imported/` 미스캔 사각지대(독립 `GDPC` 바이너리 검사로 실물 `.pck` 누출 0건 직접 증명 완료) |

#### B. 비차단 `Info` Observations (4건 — 15차 신규 2건 + 기존 유지 2건)

| Finding ID | 출처 회차 | Pass | 심각도 / Status | 대상 파일 · 줄번호 | 관찰 요약 및 권장 참고 |
| --- | :---: | :---: | :---: | --- | --- |
| **`DBG-F099`** *(15차 신규)* | 15차 (Phase 6) | Pass 2 | `Info` / `Verified` *(Observation)* | `tests/area_map.gd:83-95`, `game/scripts/area_map.gd:32,457-504` | 현시점 15/15종 비트 일치(`diff_bytes=0`) 확인 완료; 향후 지형/도로 변경 시 stale PNG 자동 탐지를 위해 대표 3종 `CompressedTexture2D`·픽셀 동치 단언 보강 권장 |
| **`SEC-F017`** *(15차 신규)* | 15차 (Phase 6) | Pass 3 | `Info` / `Verified` *(Observation)* | `tasks/volume_up_060.md:255,290,325,354,389,451` | 작업 기록 문서 내 개발자 로컬 엔진 절대경로 6건 기재(비밀값·PII 미포함, 공개 커밋 전 `<GODOT_PATH>` 치환 권장) |
| **`IMP-F065`** *(13~14차 유지)* | 13차 (Phase 5) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/scripts/field_director.gd:839-854`, `game/scripts/minimap.gd:85-97`, `game/scripts/session.gd:432-436` | `boss > named_boss` HUD/미니맵 우선순위 일관성 및 3파 웨이브/네임드 팩 `route.trace` 합산 가속 관찰(`spec.md:9` 위반 없음) |
| **`IMP-F043`** *(9~14차 유지)* | 9차 (Phase 3) | Pass 1 | `Info` / `Verified` *(Observation)* | `game/assets/models/village/npc_innkeeper.glb`, `game/assets/models/village/npc_villager_a.glb`, `game/assets/models/village/npc_villager_b.glb`, `game/scripts/world/village.gd:58-60` | 실배치 NPC **12/12 전원** `village.gd:58-60` 런타임 `LOOP_LINEAR` 유지; 향후 리임포트 시 `.glb.import` 원시 `Idle` `loop_mode = 1` 일괄 정비 참고 |

### 8.3 Deferred to Later Phase

#### A. Phase 6 이월 5건 완전 종결 및 누적 무회귀 확인

- **Phase 6 이월 5건 (`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`)**: 본 15차 최종 릴리스 감사에서 **5/5 (100%) 전원 `Resolved`**로 완전 종결되었습니다.
- **선행 Phase 누적 종결 항목 무회귀 유지**: Phase 5 기존 14/14 + `XPF-F017`~`019` 3/3 및 Part A 7/7(`IMP-F055`~`057`, `DBG-F087`~`089`, `IMP-F049`) 모두 공식 46/46 QA에서 무회귀 유지되었습니다.

#### B. 15차 신규 장기 이월 항목: **0건**

- 본 15차 최종 릴리스 감사에서 차기 버전으로 새로 장기 이월(`Deferred to Later Phase`)한 항목은 **0건**입니다.

> 참고: v0.5.0 4차 감사의 역사적 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 경제 밸런스 관찰(`IMP-F010`)은 `docs/audit/audit_report_4.md`~`docs/audit/audit_report_14.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Documentation Updates Required

### 9.1 Phase 6 기준 문서 동기화 확인 및 `Needs Spec Clarification`: **0건**

- `game/project.godot:6` (`config/version="0.6.0"`), `CHANGELOG.md:3-16` (`## [0.6.0]`), `IMPLEMENTATION_SUMMARY.md:66-77` (Phase 6 요약), `LESSONS_LEARNED.md:23-29` (v0.6.0 마감 교훈), `tasks/volume_up_060.md:420-461` (Section 10 최종 실측 기록), `tasks/evidence/performance060-release.json` (공식 120초 GPU 실측 JSON), `BUILD_GUIDE.md:37,60,62` (0.6.0 실측 링크·패키징 배제·45/46 QA 게이트)가 핵심 계약 및 실측과 일치함을 확인했습니다.
- **활성 `Needs Spec Clarification` 항목**: **0건** — v0.6.0 출시 계약, 성능 목표(`p95 ≤ 16.7ms`), Save Schema v5 불변, 패키징 경계 모두 모호성 없이 확정되어 있습니다.

### 9.2 `v0.6.0` 공개 태그 푸시 직전 권장 문서 보정 (필수 차단: **0건** · 비차단 Known/Obs 3건)

| 구분 | 대상 문서 · 줄번호 | 권장 보정 내용 | 연계 ID |
| :---: | --- | --- | :---: |
| 권장 (Known) | `CHANGELOG.md:15` | `[실측 기록](tasks/evidence/performance060-release.json)` → 절대 태그 URL `[실측 기록](https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json)` 전환 | **`IMP-F067`** |
| 권장 (Known) | `BUILD_GUIDE.md:25` | `GarbageHero-v0.3.0-windows-x86_64.zip` → `GarbageHero-v0.6.0-windows-x86_64.zip` 갱신 | **`IMP-F067`** |
| 권장 (Known) | `README.md:7,50,68` | 여관 버프 정식 명칭(`튼튼한 식사`/`맑은 집중`/`가벼운 발걸음`), 21스킬 1~5랭크·`Q/E/R/T` 4슬롯, 단축키 `1/2/3`·`N`, 마을 마차 위치(`오른쪽 마차 정거장`) 동기화 | **`IMP-F066`** |
| 참고 (Obs) | `tasks/volume_up_060.md:255,290,325,354,389,451` | 개발자 로컬 엔진 절대경로 6건을 `<GODOT_PATH>`로 치환 | **`SEC-F017`** |

---

## 10. Re-audit & Verification Criteria

### 10.1 `docs/audit/audit_report_14.md` Section 10.4 Phase 6 최종 릴리스 게이트 완료 대조표 (전수 달성)

- [x] **`DBG-F096` 선행 정리 완료**: `game/scripts/field_director.gd:285-289,462-463` 단독 보스 고유 `pack_id` 초기화 적용, `game/tests/phase5_encounters_test.gd:745-756` (`622/0`) 및 독립 프로브 `PROBE_DBG_F096` (`before=3 after=0`) 통과 확인.
- [x] **`DBG-F054` 월드·에셋·빌드 최적화 완료**: 바퀴형 필드 프롭 6종 `42,100→22,884 tris`(-45.6%; `village_carriage.glb` `12,240 tris` 보존), MultiMesh 64m/8m 해시/68m 컬링, `scenery_mesh.gd` 32m, `terrain.gd` `PackedByteArray`+차분 법선+76m `WalkableRidge`, `world.gd` 5m `clustered_sites`, `world_test.gd` **`210,869/0`** 및 통합 빌드 **`821.9→435.76s`**(1.89× 단축) 확인 *(64m 셀 `visibility_range_end` 1줄 상향만 비차단 `DBG-F098` 분리)*.
- [x] **`DBG-F064` 사전 구움 지도 15종 완료**: `game/assets/maps/` 15 PNG(`compress/mode=0`), `area_map.gd` `use_prebaked`/`bake_chart_image()`·CPU 폴백·`FORMAT_L8` 방어, `PROBE_MAP_PARITY` **15/15 `diff_bytes=0, max_diff=0`**, 총 로딩 **`7,723.02→163.80ms` (47.1× 단축)**, `tests/area_map.gd` 0 fail 확인 *(대표 3종 동치 단언 보강은 `DBG-F099` Obs)*.
- [x] **`DBG-F036` 공식 Windows 릴리스 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 달성**: `GarbageHero.exe` (`debug_build=false`, `editor_binary=false`, Radeon 780M, `1920×1080`, `forward_plus`, 지옥 3 · 화산 41액터, `30s+120s`, `assets_valid=true`) 코더 **`p95=14.608ms`** + 감사관 독립 재현 **`p95=16.601ms ≤ 16.7ms`** PASS (`action_signals` 100% 결정론적 일치) 확인 *(정지 미니맵 상자/표석 색상 엣지만 비차단 `DBG-F097` 분리)*.
- [x] **`SEC-F007` 패키징 배제 및 확장 `.pck` 스모크 완료**: `game/export_presets.cfg:8,24` Windows/Linux 대칭 `exclude_filter="tests/*,.mcp/*,*.blend,*.blend1"`, `PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`, `PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`, 독립 `GDPC` 파싱 **1,985엔트리** 누출 **0건**(`.mcp=0, tests=0, *.blend*=0`), 라이선스 5종 동봉 확인 *(검증 스크립트 사각지대 보강만 비차단 `SEC-F016` 분리)*.
- [x] **공식 46/46 QA · Save Schema v5 · 헤드리스 벤치 · 유휴 `FOG_BENCH` · 시각 회귀 전수 통과**: `BUILD_RC=0` (`435.76s`, `STRICT_HITS=0`), `slot_store.gd` 390줄(`SHA-256: CD889E66...`) 무변경, 단독 헤드리스 `--benchmark` `rc=0` (`41액터`), 유휴 `FOG_BENCH` `inc_p95=0.060ms / full_p95=0.771ms`, 시각 캡처 4종(`v060_phase6_field_opt.png`, `map_town.png`, `map_forest.png`, `v060_phase5_boss_phase2.png`) 육안 검수 **4/4 PASS**.

### 10.2 `v0.6.0` 공개 태그 푸시 직전 경량 프리-릴리스 폴리시 검증 체크리스트 (선택 권장 반영 시)

- [ ] **`IMP-F067`**: `CHANGELOG.md:15` 절대 태그 URL(`https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json`) 전환 및 `BUILD_GUIDE.md:25` `v0.6.0` 갱신 확인.
- [ ] **`DBG-F098`**: `game/scripts/world/fields.gd:1060` `grove.visibility_range_end = 100.0` 상향 후 설원 `R4 (74,10)` Forward+ Vulkan 팝인 `diff_px == 0` 및 공식 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 무회귀 확인.
- [ ] **`DBG-F097`**: `game/scripts/minimap.gd:76-84,126-137` 무할당 비트마스크 `wp_active_mask`/`cache_open_mask` 반영 및 `tests/minimap_fow.gd` 정지 상태 상자 개봉/표석 활성 재그리기 회귀 단언 통과 확인.
- [ ] **`IMP-F066`**: `README.md:7,50,68` 여관 버프 정식 명칭·21스킬 `Q/E/R/T` 4슬롯·단축키 `1/2/3`·`N`·마차 위치(오른쪽) 동기화 확인.
- [ ] **`SEC-F016`**: `scripts/build.py:smoke()` Python `GDPC` 엔트리 전수 파싱 검증 및 `tests/packaged_glyphs.gd` 원본 `hud_shell.gd` 비공백/정규식 매치 단언(+ `game/export_presets.cfg:8,24` `*.blend*`) 통과 확인.
- [ ] **`DBG-F099` · `SEC-F017` (선택)**: `tests/area_map.gd` 대표 3종 `CompressedTexture2D`·픽셀 동치 단언 추가 및 `tasks/volume_up_060.md` 로컬 절대경로 6건 `<GODOT_PATH>` 치환.
- [ ] **GitHub Actions 태그 릴리스 CI 검증**: `v0.6.0` 태그 푸시 시 `.github/workflows/build-release.yml` Windows + Ubuntu Linux 양 플랫폼 패키지 빌드·스모크·`SHA256SUMS.txt` 게시 및 GitHub Release 노트 링크 정상 동작 확인.

---

## 11. Final Decision

### Final Decision: **`PASS`**

- **Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17)**: **`Continue`**
  - 차단 실패가 **0건**이며, 신규 발굴된 비차단 `Minor` Known Issues 5건(`IMP-F066`, `IMP-F067`, `DBG-F097`, `DBG-F098`, `SEC-F016`)과 `Info` Observations 2건(`DBG-F099`, `SEC-F017`)은 모두 원인과 국소 수정 해법이 완전히 특정되어 있으므로 구조 재작성이나 릴리스 보류 없이 정상 진행(`Continue`)할 수 있습니다.

#### Decision Rationale (`AI_AUDIT_DOC_STANDARD.md` Section 9 · Section 16 · Section 17 충족 근거)

1. **차단 게이트 100% 충족 (§9 · §16)**: `Critical` **0건**, 활성 `Major` **0건** (`DBG-F036` 해소 포함 이월 **5/5 `Resolved`**), 실물 보안·패키징 누출 **0건** (독립 `GDPC` 바이너리 파싱 1,985엔트리 `.mcp=0, tests=0, *.blend*=0` + Save Schema v5 `slot_store.gd` 390줄 0바이트 무변경), `Needs Spec Clarification` **0건**, 활성 Cross-Pass Conflicts **0건** (다음 미사용 ID `XPF-F020`)이 교차 입증되었습니다.
2. **공식 단일 통합 빌드 · 46/46 QA · 독립 120초 GPU 벤치마크 · 확장 `.pck` 스모크 · 시각 회귀 전수 통과**:
   - `python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke` **`BUILD_RC=0`** (`435.76s` — 14차 대비 1.89× 단축, 로그 `4,282`줄, **`STRICT_HITS=0`**), 공식 QA **46/46 PASS** (`world_test.gd` `210,869/0`, `phase5_encounters_test.gd` `622/0`, `tests/area_map.gd` 0 fail), **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, EXE·PCK SHA-256 코더 기록과 100% 바이트 일치, 라이선스 5종 동봉, `<TEMP>` 삭제(`CLEANED_EXISTS=False`), `dist/` 보존.
   - 갓 빌드한 `GarbageHero.exe` 공식 120초 GPU 벤치마크 독립 재현 **`BENCH_RC=0`**, `LOG_ERRORS=0`, `frames=11,173`, `median_ms=10.652`, **`p95_ms=16.601` (`≤ 16.7ms` PASS; `v0.5.0` `18.410ms` 대비 -9.8%)**, `p99_ms=19.678` (-29.4%), `action_signals` 코더 실측(`p95=14.608ms`)과 100% 결정론적 일치.
   - `PROBE_MAP_PARITY` 전 15종 `diff_bytes=0, max_diff=0` (47.1× 단축), 단독 헤드리스 `--benchmark` **`rc=0`** (`assets_valid=true`, 41액터), 완전 유휴 단독 `FOG_BENCH` **`inc_p95_ms=0.060 (<0.5ms)`** / **`full_p95_ms=0.771 (<2.0ms)`**, Forward+ Vulkan 시각 회귀 4종 육안 검수(**4/4 PASS**), 후보 4건 교차 프로브 기각(오탐 **0건**), 테스트 비약화 감사(약화 **0건**) 전수 통과.
3. **비차단 신규 발견 투명 이관 (§9)**: 신규 비차단 `Minor` Known Issues **5건**(`IMP-F066`, `IMP-F067`, `DBG-F097`, `DBG-F098`, `SEC-F016`)과 `Info` Observations **2건**(`DBG-F099`, `SEC-F017`)은 §9 규정에 따라 Section 8.2에 투명 이관하며 `v0.6.0` 최종 `PASS`를 차단하지 않습니다.

#### Remaining Non-blocking Known Issues, Observations & Thermal Margin Note

- **비차단 `Minor` Known Issues 5건 (Section 8.2 — `v0.6.0` 공개 태그 푸시 직전 경량 프리-릴리스 폴리시 강력 권고)**: **`IMP-F067`**(`CHANGELOG.md:15` 절대 URL · `BUILD_GUIDE.md:25` `v0.6.0`), **`DBG-F098`**(`fields.gd:1060` `visibility_range_end = 100.0`), **`DBG-F097`**(`minimap.gd:126-137` `_draw_sig` 비트마스크), **`IMP-F066`**(`README.md:7,50,68` 사용자 안내), **`SEC-F016`**(`scripts/build.py:smoke()` Python `GDPC` 파싱 + `tests/packaged_glyphs.gd` 원본 `hud_shell.gd` 단언).
- **비차단 `Info` Observations 4건 (Section 8.2)**: `DBG-F099`(`tests/area_map.gd` 대표 3종 동치 단언), `SEC-F017`(`tasks/volume_up_060.md` 로컬 절대경로 6건 `<GODOT_PATH>` 치환), `IMP-F065`(기존 유지), `IMP-F043`(기존 유지).
- **Radeon 780M 장시간 열 스로틀링 여유 메모**: 코더 냉각 상태 `p95=14.608ms`와 감사관 7분 빌드 직후 열 부하 상태 `p95=16.601ms` 모두 `≤ 16.7ms` 게이트를 통과했으나, 열 부하 시 여유가 `0.099ms`로 좁아지므로 향후 프리-릴리스 폴리시(`DBG-F098` `visibility_range_end = 100.0`) 또는 v0.6.1+ 렌더링 변경 시 공식 120초 GPU 벤치마크로 프레임 예산 회귀를 반드시 점검할 것을 권고합니다.

#### v0.6.0 Final Release Approval

- **v0.6.0 최종 릴리스 승인**: 고물용사(Garbage Hero) **v0.6.0 볼륨업(Phase 1~6)**의 모든 기능·확장 월드·사전 구움 지도·실내 8곳/여관·135도안/21스킬/6소모품/6상태이상·Save Schema v5 불변 보존·네임드 18종/정예 6특성/6보스 2페이즈·공식 46/46 QA·Windows 확장 `.pck` 스모크·독립 `GDPC` 누출 0건·공식 120초 GPU 벤치마크(`p95 ≤ 16.7ms`) 게이트가 **`PASS`**로 마감되었으므로 **v0.6.0 릴리스 출시를 승인**합니다. (실제 `v0.6.0` 공개 태그 푸시 직전 Section 7.2의 경량 프리-릴리스 폴리시 5건 일괄 반영 후 사용자 승인 하에 커밋·태그 푸시 및 GitHub Actions Windows/Linux 양 플랫폼 최종 검증을 권장합니다.)

---

## 12. Coder Handoff

v0.6.0 Phase 6 최종 릴리스 감사(`docs/audit/audit_report_15.md`)에서 기존 이월 **5건(`DBG-F096`, `DBG-F054`, `DBG-F064`, `DBG-F036`, `SEC-F007`)이 5/5 (100%) 전원 `Resolved`**로 독립 검증되었고(기존 관찰 `IMP-F065`·`IMP-F043` `Verified` 유지, Phase 5 `XPF-F017`~`019` 3/3 무회귀 유지), 공식 단일 통합 빌드·**46/46 QA PASS**(`435.76s`, `STRICT_HITS=0`), Windows 확장 `.pck` 스모크(`79 SVG`, `15 maps`, 누출 0건), 독립 `GDPC` 바이너리 파싱(`1,985`엔트리 누출 0건), 공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현(**`p95=16.601ms ≤ 16.7ms`**, 코더 `14.608ms`, `action_signals` 100% 일치), Save Schema v5(`game/scripts/slot_store.gd` 390줄) 무변경, Forward+ Vulkan 시각 회귀 4종(**4/4 PASS**)까지 전수 통과해 **최종 판정 `PASS` — v0.6.0 릴리스 승인**으로 마감했습니다.

아래 프롬프트를 사용해 `docs/audit/audit_report_15.md`의 비차단 Known Issues 5건 및 Observations 2건을 관련 기준 문서와 실제 코드에 대조한 뒤, `v0.6.0` 공개 태그 푸시 직전 경량 프리-릴리스 폴리시를 반영해 주세요.

```text
docs/audit/audit_report_15.md의 v0.6.0 Phase 6 최종 릴리스 감사 결과(최종 판정: PASS, Repeated Failure Diagnosis: Continue; 기존 이월 5/5 [DBG-F096, DBG-F054, DBG-F064, DBG-F036, SEC-F007] 전원 Resolved, 공식 단일 통합 빌드 435.76s · 46/46 QA PASS · STRICT_HITS=0, 확장 .pck 스모크 79 SVG / 15 maps / 누출 0건 및 독립 GDPC 바이너리 1,985엔트리 누출 0건, 공식 Windows 릴리스 120초 GPU 벤치마크 독립 재현 p95=16.601ms <= 16.7ms [코더 14.608ms, action_signals 100% 일치], Save Schema v5 slot_store.gd 390줄 무변경, 시각 회귀 4/4 PASS)를 읽으세요.
본 보고서의 v0.6.0 공개 태그 푸시 직전 경량 프리-릴리스 폴리시 권고 항목(비차단 Minor Known Issues 5건 + Info Observations 2건)을 관련 프로젝트 문서(README.md, CHANGELOG.md, BUILD_GUIDE.md, tasks/volume_up_060.md, .github/workflows/build-release.yml) 및 실제 코드와 대조한 뒤, 아래 순서로 반영해 주세요.

1. P1 경량 프리-릴리스 폴리시 권고 (비차단 Minor Known Issues 5건):
   - IMP-F067 (CHANGELOG.md:15, BUILD_GUIDE.md:25): .github/workflows/build-release.yml:83,94가 CHANGELOG.md ## [0.6.0] 절을 GitHub Release 본문으로 추출할 때 404가 발생하지 않도록 CHANGELOG.md:15의 상대 링크를 절대 태그 URL(https://github.com/Yupkidangju/garbage_hero/blob/v0.6.0/tasks/evidence/performance060-release.json)로 전환하고, BUILD_GUIDE.md:25의 Windows 체크섬 예시 파일명을 GarbageHero-v0.6.0-windows-x86_64.zip으로 갱신하세요.
   - DBG-F098 (game/scripts/world/fields.gd:1060): 64m MultiMesh 셀 반대각선 증가로 인해 설원 prop_snow_ice_arch 등이 화면 상단 28% 깊이까지 소실 후 팝인하는 현상을 해소하기 위해 grove.visibility_range_end를 76.0에서 100.0으로 상향(margin = 8.0 유지)하고, Forward+ Vulkan 실렌더(R4 (74,10)) 팝인 0px 및 공식 120초 GPU 벤치마크 p95 <= 16.7ms 무회귀를 확인하세요.
   - DBG-F097 (game/scripts/minimap.gd:76-84,126-137, tests/minimap_fow.gd): update_state()에서 무할당 정수 비트마스크 wp_active_mask / cache_open_mask를 누적해 _draw_sig 해시에 포함하고(방어적으로 roundi(text_scale * 100.0) 및 S.binding("minimap") 병기 권장), tests/minimap_fow.gd에 정지 상태 보물 상자 개봉 및 표석 활성 직후 _draw_sig 변경/재그리기 회귀 단언을 추가하세요.
   - IMP-F066 (README.md:7,50,68): 여관 원정 버프 3종을 인게임 정식 명칭(튼튼한 식사 / 맑은 집중 / 가벼운 발걸음, game/data/hud_ko.tres:454,456,458)으로 교정하고, README.md:50을 21스킬 1~5랭크 및 Q/E/R/T 4슬롯으로 갱신하며, README.md:68에 Q/E/R/T · 1/2/3 · N 단축키와 수레마을 마차 정거장 방향(오른쪽)을 동기화하세요.
   - SEC-F016 (scripts/build.py:162-177, tests/packaged_glyphs.gd:3-22,41-51, game/export_presets.cfg:8,24): scripts/build.py:smoke()에 Python GDPC 바이너리 엔트리 전수 파싱 검증(file_count > 0, .mcp/ · tests/ · .blend 패턴 0건)을 추가하고, 매니페스트로 원본 game/scripts/hud_shell.gd 경로를 전달해 tests/packaged_glyphs.gd가 비공백 소스 및 정규식 매치(>0)를 단언하도록 보강하며, game/export_presets.cfg:8,24의 *.blend,*.blend1을 *.blend*로 방어 확장하는 것을 검토하세요.

2. P2 선택 위생·회귀 보강 (Info Observations 2건):
   - SEC-F017 (tasks/volume_up_060.md:255,290,325,354,389,451): 공개 커밋 전 로컬 엔진 절대경로 6건을 <GODOT_PATH>로 치환하세요.
   - DBG-F099 (tests/area_map.gd:83-95): 대표 지역(town, field_0, interior_inn)에 대해 AreaMap.chart_texture()의 CompressedTexture2D 반환 경로 및 bake_chart_image() 픽셀 일치 단언 추가를 검토하세요.

3. 불변식 유지 및 최종 확인:
   - Save Schema v5(game/scripts/slot_store.gd 390줄) 무변경, 309 GLB · 135 PNG · 79 SVG · 15 사전 구움 지도, STRAY_KO_IN_UI=0, dist/ 및 docs/audit/audit_report_1.md~docs/audit/audit_report_15.md 보존을 유지하세요.
   - 폴리시 반영 후 아래 명령으로 최종 회귀·패키징·성능을 재확인하고 결과를 기록하세요(커밋·태그 푸시는 사용자의 명시적 승인 후 수행):
     * python scripts/build.py --godot <GODOT_PATH> --target windows --output <TEMP> --test --smoke (46/46 QA PASS, STRICT_HITS=0, PACKED_GLYPHS 79/0, PACKED_ASSETS maps=15 blend_leaks=0 tests_leaks=0, GDPC 전수 파싱 누출 0건 확인 후 <TEMP> 삭제)
     * 공식 Windows 릴리스 120초 GPU 벤치마크(GarbageHero.exe --resolution 1920x1080 --disable-vsync -- --benchmark) p95_ms <= 16.7ms 무회귀 확인
     * godot --headless --path game --fixed-fps 60 --script res://tests/fog_of_war_test.gd (inc_p95 < 0.5ms, full_p95 < 2.0ms 확인)
```
