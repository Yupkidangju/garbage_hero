# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 1 정밀 감사

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 일시** | 2026-12-19 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (`v0.6.0 Phase 1`, 수정 26개 · 신규 222개 파일) |
| **기준 문서** | `tasks/volume_up_060.md`, `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60`) |
| **최종 판정 (Final Decision)** | **`HOLD`** (Repeated Failure Diagnosis: `Continue`) |
| **공식 QA 실측 요약** | `scripts/build.py` 공식 QA 38종 + `tests/benchmark_cancel.gd` = 총 **39종** 실측 결과 **35/39 PASS, 4 FAIL** (총 420.073s, 경고 0건; 실패: `content_030_test` 7건, `combat_expansion_test` 36건, `tests/mixed_groups` 6건[실제품 회귀], `tests/ui_030` 2건) |
| **신규 3D 자산·호환 요약** | 신규 31종 GLB(`31/31` 로드·단일 메시·ORM AO·고아 0종), Save Schema v4 보존 및 v0.5.0 30노선 무손실 호환, `game/` 내 `.blend`/리뷰 이미지 비혼입 검증 완료 |

### Pass별 · 심각도별 발견 집계

| Audit Pass | Critical | Major | Minor | Info | 합계 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Pass 1: Implementation Compliance | 0 | 4 | 6 | 1 | **11** | `IMP-F022` ~ `IMP-F032` |
| Pass 2: Debug / Engineering Quality | 0 | 9 | 6 | 0 | **15** | `DBG-F040` ~ `DBG-F054` |
| Pass 3: Security | 0 | 1 | 0 | 2 | **3** | `SEC-F006` ~ `SEC-F008` |
| **총계 (Individual Findings)** | **0** | **14** | **12** | **3** | **29** | `IMP-F022`~`032`, `DBG-F040`~`054`, `SEC-F006`~`008` |
| Cross-Pass Conflicts (별도 집계) | — | — | — | — | **3** | `XPF-F006` ~ `XPF-F008` |

### Status별 발견 집계 (총 29건)

| Status | 건수 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | --- | --- |
| `Needs Fix` | **23** | Major 14, Minor 9 | `IMP-F022`~`028`, `IMP-F030`, `DBG-F040`~`053`, `SEC-F006` |
| `Needs Spec Clarification` | **1** | Minor 1 | `IMP-F029` |
| `Deferred to Later Phase` | **3** | Minor 2, Info 1 | `IMP-F031`, `IMP-F032`, `DBG-F054` |
| `Verified` | **2** | Info 2 | `SEC-F007`, `SEC-F008` |
| `Accepted Risk` | **0** | — | 없음 (Phase 1 신규 승인 0건) |
| `Rejected as False Positive` | **0** | — | 없음 (교차 검증 오탐 0건) |
| **합계** | **29** | **Major 14 / Minor 12 / Info 3** | **전수 일치 (23 + 1 + 3 + 2 + 0 + 0 = 29)** |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 배포/QA 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직·테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/landscape.gdshader`, `game/scripts/world/village_prop.gdshader` 등)
  - 빌드·자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 검수), 헤드리스 검증(`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 표준 라이브러리 기반 `scripts/build.py` 사용.

### 1.2 점검 문서 및 누락 문서 (Required Inputs 대조)

| 구분 | 문서 경로 | 감사 활용 및 상태 |
| --- | --- | --- |
| **점검 완료 (현행 기준)** | `tasks/volume_up_060.md` | v0.6.0 6단계 로드맵, Phase 1 상세 사양·체크리스트·검증 기록·후속 폴리시 메모 |
| **점검 완료 (현행 기준)** | `spec.md`, `designs.md` | 제품 계약, Save Schema v4, 512×448m 필드·웨이포인트·UI·접근성(800×600·150%) 요구사항 |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | 모듈 계약 및 설계 결정 이력 (Phase 1 미동기화 확인 → `IMP-F026`) |
| **점검 완료 (빌드·운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | 빌드·QA·벤치마크 절차 및 과거 회귀 맥락 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | 작업 규칙, 3-Pass 감사 규격, Phase Gate 및 ID 체계 기준 |
| **점검 완료 (직전 감사)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | 기존 ID 범위(`IMP-F021`, `DBG-F039`, `SEC-F005`, `XPF-F005`) 및 `DBG-F036` 이월 상태 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 문서 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 내 미존재. 설계 결정은 `DESIGN_DECISIONS.md`, 작업 상태는 `tasks/volume_up_060.md`, 보안·저장 경계는 `spec.md`·`export_presets.cfg`, 감사 연속성은 `docs/audit/audit_report_1~4.md`로 대체 확인 |

### 1.3 점검 대상 소스 · 테스트 · 설정 · CI/CD · 빌드 · 에셋 파일 목록

- **수정 파일 (26개, `git status --short` 기준)**:
  - 문서(2): `spec.md`, `designs.md`
  - 데이터·번역(4): `game/data/hud_ko.tres`, `game/data/map_ko.tres`, `game/data/loot_rules.gd`, `game/data/region_contracts.gd`
  - 게임 런타임 소스(11): `game/scripts/area_map.gd`, `game/scripts/hud.gd`, `game/scripts/hud_shell.gd`, `game/scripts/main.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/terrain.gd`
  - 테스트(7): `game/tests/audit_regression_test.gd`, `game/tests/enemy_test.gd`, `game/tests/mark_geometry_test.gd`, `game/tests/terrain_query_test.gd`, `game/tests/world_test.gd`, `game/tests/world_traversal_test.gd`, `tests/area_map.gd`
  - 시각 캡처 리뷰(2): `art/review/map_forest.png`, `art/review/map_town.png`
- **신규 미추적 파일 (222개)**:
  - 기획서(1): `tasks/volume_up_060.md`
  - Blender 생성 스크립트·원본(32): `art/blender/field_props_v060.py`, `art/blender/field/*.blend` 31종
  - 시각 캡처 리뷰(3): `art/review/v060_phase1_forest.png`, `art/review/v060_phase1_biomes.png`, `art/review/v060_phase1_map_forest.png`
  - 게임 3D 에셋(186): `game/assets/models/field/` 내 신규 31종 GLB + 62종 Albedo/ORM PNG + 93종 `.import`
- **교차 점검한 무변경 핵심 파일(설정·CI/CD·빌드·연동 소스·테스트)**:
  - 설정·빌드·CI/CD: `game/project.godot`, `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/build.py`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`
  - 연동 소스: `game/scripts/slot_store.gd`, `game/scripts/field_director.gd`, `game/scripts/quest_book.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_style.gd`, `game/scripts/player.gd`, `game/scripts/enemy.gd`, `game/scripts/monster_attack.gd`, `game/scripts/guardian_poi.gd`, `game/scripts/world/village_ink.gd`, `game/data/quests_ko.tres`, `game/data/item_catalog.json`
  - 테스트: `scripts/build.py` 등록 QA 38종 + `tests/benchmark_cancel.gd` + `tests/field_performance.gd` + `tests/packaged_glyphs.gd`

### 1.4 Cases Checked (감사 점검 케이스)

1. **세션 · Save Schema v4 호환 · 계약/루팅/퀘스트 · 웨이포인트**: v0.5.0 30노선 Schema v4 저장 로드 및 신규 랜드마크/보물함 상호작용, 6지역×7소지역 스폰 및 `district 5..6` 40/60 루팅 비율, 웨이포인트-시설 이격 및 표석 충돌체 간격, `main.gd:_command("waypoint_travel")` 원격·사망·액션 중 호출 재현, 문서/번역/패키징 경계 점검.
2. **31종 3D 프롭 GLB · 필드 배치 · 렌더링 · 지도/HUD**: 31종 GLB/PNG/임포트/단일 메시/UV·정점색/피벗/ORM AO/셰이더/고아 여부 전수 검사, 전 6지역 `_theme_setpieces()`·`landmarks()`·`_groves()` 중첩 및 수면 배치 실측, 슬롯 9·10 및 `biome_prop()` GLB AABB vs 충돌체 대조, `hud_shell.gd` SVG 아이콘 존재성, `area_map.gd` 6지역 마커 중첩 및 `800×600·150%` 폰트 폭 실측, 시각 캡처 5종 육안 검수.
3. **512×448m 지형 · 곡선 수계 · O(1) LUT · 충돌 · 이동**: 6지역 지형 경사·`collision_surface` 삼각형 분할 일치·외곽 스커트·1024² 도로 마스크·원경 36산, `_near_water` bit 1/2 및 `_deep_prefix` vs 해석 함수 전수 비교, 12개 여울 Z경계 60Hz `constrain_motion` 탈출 테스트, 개울 시각 Catmull-Rom vs 논리 직선 이탈 측정, 교량 램프 양단 레이캐스트·`BridgeRail` 장애물 인덱싱, 유기적 연못 AABB 3,600각도 샘플링, 스폰 밀도·오프로드 공백 실측.
4. **공식 QA 스위트 · 회귀 테스트 · 단기 성능**: `scripts/build.py` 등록 QA 38종 + `tests/benchmark_cancel.gd` 전수 실행, 7종 수정 테스트의 `git diff HEAD` 단언 변화 점검, 실패 테스트(`combat_expansion_test`, `mixed_groups`) 원인 분리 프로브, 6지역 월드 빌드/노드/삼각형/LUT 통계 및 단기 헤드리스 41액터 벤치마크.

### 1.5 실행한 감사 명령어 및 실패 명령 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | --- | --- |
| 공식 QA 38종 + 취소 테스트 | `godot --headless --path game --fixed-fps 60 --script <각 테스트 39종>` (`scripts/build.py:24-37` 목록 + `tests/benchmark_cancel.gd`) | **일부 실패 (35/39 PASS, 4 FAIL)** | 총 420.073s, 경고 0건. 실패 4종: `content_030_test`, `combat_expansion_test`, `tests/mixed_groups`, `tests/ui_030` |
| 단기 헤드리스 성능 참고 측정 | `godot --headless --path game --fixed-fps 60 --script ../tests/field_performance.gd -- --benchmark-warmup=2 --benchmark-seconds=5` | **PASS (rc=0)** | 41/41 액터, 690프레임, `median=5.282ms`, `p95=19.562ms`, `p99=23.84ms` (디버그 헤드리스 참고치) |
| v0.5.0 세이브·웨이포인트 프로브 | Godot 4.7.2 헤드리스 격리 스크립트(`v050_full` Schema v4 로드, `waypoint_travel` 원격·사망·회피 중 재현, 7소지역 스폰/루팅 전수 실측) | **완료 (재현 성공)** | Schema v4 호환 정상 확인; `DBG-F044`, `SEC-F006` 재현 확정 |
| 지형·LUT·여울·개울·교량 프로브 | Godot 4.7.2 헤드리스 + Python 6지역 격자·3,600각도·60Hz 탈출·레이캐스트 전수 측정 | **완료 (재현 성공)** | `IMP-F023`, `IMP-F029`, `DBG-F041`~`043`, `DBG-F048`~`052` 수치 확정 |
| 31종 GLB·프롭·지도·UI 프로브 | Godot 4.7.2 헤드리스 GLB/AABB/배치/씬 통계/폰트 폭 측정 및 `art/review/*.png` 육안 검수 | **완료 (재현 성공)** | `IMP-F024`, `IMP-F025`, `IMP-F028`, `DBG-F045`~`047`, `DBG-F054` 수치 확정 |
| 변경 파일·회귀 diff 점검 | `git rev-parse --short HEAD`, `git status --short`, `git diff HEAD -- game/tests/ tests/` | **PASS (rc=0)** | 수정 26개 · 신규 222개 확인, 감사 중 기존 파일 변경 0건 유지 |

### 1.6 39종 공식 QA 테스트 전체 실측 결과표

> 실행 환경: Godot `4.7.2.stable.official.ed1daf0bf`, `--headless --fixed-fps 60`, 총 소요 `420.073s`, 엔진 경고 0건.

| # | 테스트 스크립트 | 결과 | 소요(s) | 체크 / 실패 수 | 비고 |
| ---: | --- | :---: | ---: | --- | --- |
| 1 | `game/tests/session_test.gd` | PASS | 22.15 | 1,536 checks / 0 fail | Schema v4 무결성 (Section 5 포함) |
| 2 | `game/tests/progression_test.gd` | PASS | 0.29 | 71 checks / 0 fail | 성장·스킬 도메인 |
| 3 | `game/tests/potions_test.gd` | PASS | 8.36 | 67 checks / 0 fail | 물약 검증·복구(`DBG-F037` 회귀) |
| 4 | `game/tests/equipment_test.gd` | PASS | 1.67 | 772 checks / 0 fail | 장비·거래 도메인 |
| 5 | `game/tests/quest_book_test.gd` | PASS | 1.49 | 212 checks / 0 fail | 의뢰 도메인 (Section 5 포함) |
| 6 | `game/tests/appraisal_test.gd` | PASS | 1.12 | 37 checks / 0 fail | 감정 도메인 |
| 7 | `tests/title_flow.gd` | PASS | 19.86 | 0 fail | 타이틀·계승·진입 흐름 |
| 8 | `game/tests/expansion_session_test.gd` | PASS | 0.85 | 115 checks / 0 fail | 구버전 캠페인 이관 (Section 5 포함) |
| 9 | `game/tests/arsenal_test.gd` | PASS | 1.04 | 0 fail | 무기고·직업 무기 |
| 10 | `game/tests/world_test.gd` | PASS | 19.27 | 146,790 checks / 0 fail | Section 5 포함 (단언 약화/미검사 공백: `DBG-F053`) |
| 11 | `game/tests/expansion_030_test.gd` | PASS | 0.73 | 43 checks / 0 fail | v2 저장 계승 (Section 5 포함) |
| 12 | `game/tests/item_expansion_test.gd` | PASS | 1.20 | 1,147 checks / 0 fail | Section 5 포함 (`district 0..4`만 순회: `DBG-F053`) |
| 13 | `game/tests/content_030_test.gd` | **FAIL** | 0.95 | 312 checks / **7 fail** | `10,29`행 구 `256×224`/5소지역 단언 미갱신 (`IMP-F022`) |
| 14 | `game/tests/ecology_test.gd` | PASS | 52.43 | 2,124 checks / 0 fail | 스폰 밀도·7소지역 순회 (Section 5 포함) |
| 15 | `game/tests/combat_expansion_test.gd` | **FAIL** | 20.68 | 75 checks / **36 fail** | `108-130`행 구 직선 강·다리·늪 좌표 미갱신 (실좌표 프로브 42/42 PASS → `IMP-F022`) |
| 16 | `game/tests/combat_boundary_test.gd` | PASS | 5.26 | 105 checks / 0 fail | 전투·안전지대 경계 |
| 17 | `game/tests/world_traversal_test.gd` | PASS | 22.54 | 102 checks / 0 fail | Section 5 포함 (임계 소폭 완화: `DBG-F053`) |
| 18 | `game/tests/terrain_query_test.gd` | PASS | 1.23 | 19,332 checks / 0 fail | `analytic_us=118496`, `lut_us=1912` (~62배 가속; 횡단·`r=1.8` 누락: `DBG-F041`/`049`/`053`) |
| 19 | `game/tests/mark_geometry_test.gd` | PASS | 2.74 | 28 checks / 0 fail | 곡선 수계 예고 기하 동치 (Section 5 포함) |
| 20 | `game/tests/player_test.gd` | PASS | 0.67 | 0 fail / 579f | 플레이어 이동·전투 |
| 21 | `game/tests/enemy_test.gd` | PASS | 9.09 | 0 fail | 적 수변 속도·비관통 (Section 5 포함) |
| 22 | `game/tests/save_guard_test.gd` | PASS | 8.71 | 0 fail | 슬롯 잠금·원자 교체 |
| 23 | `game/tests/audit_regression_test.gd` | PASS | 6.86 | 79 checks / 0 fail | Section 5 포함 (`383-384`행 구 강 좌표 잔존 false green: `DBG-F048`) |
| 24 | `tests/retry_cleave.gd` | PASS | 5.95 | 0 fail | 재도전·전투 입력 |
| 25 | `tests/mixed_groups.gd` | **FAIL** | 26.11 | 12 pairs / **6 fail** | **실제품 회귀**: 전 6지역 `slots=0/1` 거리 `6.54~7.00m > 5.0m` (`DBG-F040`) |
| 26 | `tests/forest_paths.gd` | PASS | 10.82 | 566 wp / 0 fail | 숲 양방향 왕복 주행 (Section 5 포함) |
| 27 | `tests/progression_input.gd` | PASS | 16.84 | 67 clicks / 0 fail | 성장 UI 실제 클릭 |
| 28 | `tests/area_map.gd` | PASS | 11.58 | 0 fail | Section 5 포함 (웨이포인트/소지역/보물함/횡단 미검증: `DBG-F053`) |
| 29 | `tests/audio_shutdown.gd` | PASS | 8.50 | 0 fail | 오디오 종료 안정성 |
| 30 | `tests/ui_030.gd` | **FAIL** | 49.98 | 25 checks / **2 fail** | `158-159`행 구 `256×224`/5소지역/3보물함 단언 미갱신 (`IMP-F022`) |
| 31 | `tests/ui_workshop.gd` | PASS | 13.99 | 73 checks / 0 fail | 공방 UI 기본 |
| 32 | `tests/ui_workshop_wide.gd` | PASS | 5.25 | 13 checks / 0 fail | 공방 UI 와이드 |
| 33 | `tests/ui_hint_stability.gd` | PASS | 9.20 | 5 checks / 0 fail | HUD 힌트 안정성 |
| 34 | `tests/ui_workshop_review.gd` | PASS | 11.02 | 43 checks / 0 fail | 공방 UI 검수 |
| 35 | `tests/field_services_input.gd` | PASS | 12.77 | 16 checks / 0 fail | 치유사·상인 클릭 (Section 5 포함; 웨이포인트 미포함: `DBG-F053`) |
| 36 | `tests/jobs_combat.gd` | PASS | 0.68 | 0 fail | 3직업 전투 |
| 37 | `tests/potion_input.gd` | PASS | 13.70 | 20 checks / 0 fail | 물약 입력·소비 |
| 38 | `tests/expedition_layout.gd` | PASS | 6.50 | 1,169 checks / 0 fail | 원정 HUD 레이아웃 |
| 39 | `tests/benchmark_cancel.gd` | PASS | 8.00 | rc=6 정상 | 벤치마크 일시정지 취소 종료코드 검증 |

### 1.7 수정된 7종 테스트(`git diff HEAD -- game/tests/ tests/`) 회귀 단언 점검 요약

| 수정 테스트 | 주요 변경 및 회귀 약화 진단 | 연계 Finding |
| --- | --- | --- |
| `game/tests/terrain_query_test.gd` | `r=20.0` 케이스 및 `BOUNDS`/강 경계 epsilon 전수 스위프 삭제; `r=1.8`과 횡단 지점 전폭 `surface_at` 미검증으로 LUT 결함 미탐지 | `DBG-F041`, `DBG-F049`, `DBG-F053` |
| `game/tests/world_test.gd` | `check_height_grid` 양성 `is_flat()==true` 단언 삭제(대체 없음), 오차 완화(`0.005→0.05`, `0.014→0.03`, `0.023→0.035`), 도로 샘플 간격 `1m→2m`, 비-강 연못 5종/늪 2종·다중 강 스팬·프롭 간섭/수면/AABB 미검사 | `DBG-F045`~`047`, `DBG-F053` |
| `game/tests/world_traversal_test.gd` | 4횡단·5보물함·3웨이포인트 추가는 긍정적이나 도착 임계 `0.14→0.22`, 접지 오차 `0.08→0.09` 소폭 완화 | `DBG-F053` |
| `game/tests/audit_regression_test.gd` | `313-314`행 서안 탈출만 `river_center_x(0, 0.0)`로 갱신하고 `383-384`행 구 좌표(`-78.9, 0.0` = 현 `ground`) 방치 → `DBG-F003` 회귀 무효화 | `DBG-F048` |
| `game/tests/mark_geometry_test.gd` | 기존 단언 약화 없음 | — |
| `game/tests/enemy_test.gd` | 기존 단언 약화 없음 | — |
| `tests/area_map.gd` | 기존 단언 약화 없음 (단, Phase 1 신규 웨이포인트·7소지역·5보물함·4횡단·범례 클리핑 미검증) | `IMP-F025`, `IMP-F028`, `DBG-F053` |

### 1.8 31종 GLB · 6지역 월드 빌드/노드 · LUT · 단기 헤드리스 벤치마크 실측표

| 측정 항목 | 실측 결과 | 비고 |
| --- | --- | --- |
| **신규 31종 GLB 무결성** | `loaded=31/31`, `mesh_ok=31/31`, `total_verts=63,323`, `total_tris=60,280`, Albedo/ORM `62/62`, `.import` `93/93`, `issues=[]` | 총 GLB `20.53 MB`(166.4~1,774.9 KB), PNG `17.67 MB`, 전부 단일 메시/단일 노드(`m=1, n=1`), 바닥 피벗 `min_y ∈ [-0.160, 0.000]`, 고아 0종 |
| **6지역 월드 빌드 시간** | `1,532 ~ 2,709 ms / 지역` | 초기 진입 로딩 지연 요인(`DBG-F054`) |
| **O(1) LUT 초기 빌드 · 메모리** | `73.45 ~ 99.13 ms / 지역` (6지역 총 `1,192.9 ms`), `~1.15 MB / 지역` (`_near_water` 229,376 B + `_deep_prefix` 921,348 B, 총 `~6.9 MB`) | `terrain_query_test` 기준 약 62배 가속(`analytic_us=118496` → `lut_us=1912`) |
| **`MeshInstance3D` 노드 수** | `1,554 ~ 1,595 개 / 지역` | `Painter` 9m 셀 1,313개 + `WalkableRidge` 255개 + 단일 GLB ~74~78개(`visibility_range_end` 미설정) |
| **`MultiMeshInstance3D` 노드 수** | `3,844 ~ 4,583 개 / 지역` (R0: 4,582개 / 11,054 인스턴스, **평균 2.41개/노드**) | R0 분포: `1개: 1,382 / 2~4개: 2,842 / 5~9개: 358 / 10+: 0` (`DBG-F054`) |
| **총 씬 삼각형 수** | R0 **9.08M**(MM 8.65M + 단일 0.43M), R3 6.28M, R2 6.22M, R4 4.53M, R1 3.81M, R5 2.47M | 바퀴형 프롭 6종 `3,872~8,320 tris` 고세분화(`DBG-F054`) |
| **물리 노드 · 스폰 후보** | `StaticBody3D` `316~340`, `CollisionShape3D` `1,402~2,692`, `sites` `1,869~1,928` | `FieldDirector` 1,928후보 스캔 평균 `197.3 µs (0.20ms)/0.25s`, 보스 공터 39m 내 비중복 스폰 58~68개 |
| **단기 헤드리스 벤치마크 (참고치)** | `tests/field_performance.gd` (warmup 2s, 5s 수집): `rc=0`, 41/41 액터, 690프레임, `median=5.282ms`, `p95=19.562ms`, `p99=23.84ms` | 디버그 에디터 헤드리스 참고치. 공식 릴리스 120초 GPU 기준은 Phase 6(`DBG-F036`) 연계 |

### 1.9 검증 완료된 정상 불변식 (Verified Baseline)

1. **Save Schema v4 보존 및 v1~v4(v0.5.0 30노선 포함) 무손실 호환**: `slot_store.gd`(`SCHEMA = 4`) 무변경, `session.gd`는 36행 `"waypoint"` 허용 1줄만 추가. `field_layout.gd:41-49`는 기존 인덱스(`TITLES[0..3]`, `"grotto"`, `CACHE_SLUGS[0..2]`, `districts[0..4]`)를 유지하고 신규 항목을 후미 추가. `v050_full` 헤드리스 실측에서 v0.5.0 30노선 저장 로드 `ok=true, err="", schema=4, active_route=-1`, 구 기록 100% 보존, 구 보물함 재개봉 차단(`false`), 신규 랜드마크(`0:lumber_camp`) 발견 및 신규 보물함(`0:cache_outpost`) 개봉·저장 정상 확인. `world.gd:434-443` `drop_point()`가 구 256×224m 드롭 좌표도 안전 복구.
2. **7소지역 스폰 · 40/60 루팅 · 번역 키 · 서비스 거리**: 6지역×7소지역(42개) 전 소지역 최소 `110`개(`110~798`) 유효 스폰 보유, `loot_rules.gd:76-105`의 `district_5`/`district_6` 공통 40% / 지역 60% 정수 비율(`common_weight * 3 == regional_weight * 2`) 유지, `field_director.gd:211-220` `% 10` 배열 초과 없음. `hud_ko.tres`(346키)·`map_ko.tres`(123키) 누락 0건 및 UI 스크립트 하드코딩 한글 0건. 웨이포인트-시설 최소 거리 `wp_entry`↔`return` `8.6m`, 외곽↔치유사/상인 `≥64.7m`(상호작용 반경 겹침 0건), 표석 충돌체↔`wp.pos` `1.075m` 이격(끼임 없음).
3. **31종 3D 프롭 무결성 · 셰이더 바인딩 · 자산 격리**: 신규 31종 GLB 전부 단일 메시·단일 노드·`TEXCOORD_0`·`COLOR_0`·유효 Cycles AO ORM·`village_prop.gdshader` 정상 바인딩, 고아 프롭 0종. `.blend`·리뷰 PNG는 `art/`에 완전 격리(`game/` 내부 0건).
4. **지형 기본 구조 · 외곽 스커트 · 원경 36산 · 핵심 LUT 불변식**: `BOUNDS = Rect2(-256,-224,512,448)`, `CELL_SIZE = 2.0`, `height.gd`↔`collision_surface.gd` 삼각형 분할 100% 일치, 6지역 최대 경사 `6.84°(R2)~19.71°(R4)`(`floor_max_angle 45°` 대비 안전), `DeepRiverWalls` 4m 현 최대 편차 `0.048~0.070m`, 1024² 도로 마스크 외곽 테두리 비영 픽셀 `0/4096` + `TerrainSkirt0~3` 유령 도로 0건, 원경 36산 `max_z = -233.16~-227.76m`(보행 경계 침범 0건), `walkable_at()`·연못/개울 LUT bit 1·`_deep_prefix` 깊은물 거짓 양성 0건, 현행 런타임 반경(`≤1.08m`) `clear_for_body()` 오차 0건, 경계 코너 소프트락 0건, 런타임 전투/AI 스크립트 내 구 `256×224` 하드코딩 0건.

---

## 2. Excluded Scope

### 2.1 제외 디렉터리 및 사유

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 이력·HEAD 해시·`git diff`/`git status` 조회 외 내부 오브젝트 감사 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 산출물 (단, 신규 31종 GLB/PNG `.godot/imported/` 캐시 존재 여부만 읽기 확인) |
| `dist/` | 이전 빌드 아카이브 | v0.5.0 이전 패키징 산출물로 Phase 1 소스 변경과 무관 |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 로그·증거 보존 디렉터리로 Phase 1 현행 감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무·참조·과거 미디어 | Phase 1 변경 없음 (라이선스·과거 버전 스크린샷 참조 전용) |

### 2.2 Cases Excluded (미검증 · 범위 외 케이스)

- **Phase 2~6 미구현 기능**: 고해상도 카르토그래피 지도·줌/패닝·미니맵·탐험 안개(Phase 2), 마을 96×80m 확장·독립 실내 8곳·여관 숙박/버프(Phase 3), 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5(Phase 4), 다종 무리·연속 웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 최적화·문서 일괄 동기화(Phase 6).
- **공식 Windows 릴리스 GPU 120초 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · VSync 해제 · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트 및 4차 `DBG-F036`과 연계되어 본 Phase 1 감사에서는 5초 단기 헤드리스 참고치만 측정.
- **Linux 네이티브 데스크톱 GPU 및 신규 배포 `.pck` 패키징 빌드·기동 스모크**: 공식 QA 4종 실패로 패키징 게이트(`scripts/build.py --target windows/linux --smoke`) 진입 전 중단.
- **장기 수동 플레이 · 체감 밸런스 · OS 접근성 보조기구**: 전 30노선 자연 플레이, 보물함 3→5개 증가에 따른 경제 체감 밸런스, OS별 한글 IME 조합 및 스크린리더 음성 출력.
- **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1 원칙에 따라 프로젝트 소스·테스트·문서·설정·에셋의 수정은 수행하지 않음.

---

## 3. Pass 1: Implementation Compliance Findings

### [IMP-F022] `tasks/volume_up_060.md` "전체 검증 통과" 주장과 `scripts/build.py` 공식 QA 스위트 4종 실패 불일치

- **Pass**: Implementation
- **Pattern**: `IMP-003` / `BUILD-001`
- **Area**: 완료 기준 주장 및 공식 빌드 QA 스위트 동기화 (`tasks/volume_up_060.md`, `scripts/build.py`, `game/tests/content_030_test.gd`, `game/tests/combat_expansion_test.gd`, `tests/ui_030.gd`, `tests/mixed_groups.gd`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `tasks/volume_up_060.md`는 15개 발췌 테스트 결과를 근거로 Phase 1 "전체 검증 통과 (`0 failures`)"를 체크했으나, `scripts/build.py`에 등록된 공식 QA 38종(+ `benchmark_cancel.gd` = 39종) 실측 결과 4종이 실패한다.
- **Evidence**:
  - `tasks/volume_up_060.md:99`: `- [x] Godot 임포트 + 테스트 갱신 및 전체 검증 통과 (0 failures)` (Section 5 표 104~121행에는 15종만 기록).
  - `scripts/build.py:24-37`: 공식 빌드 게이트 `QA` 배열에 38종 등록.
  - Godot `4.7.2` 헤드리스 전수 실측(39종 중 **35 PASS, 4 FAIL**):
    1. `game/tests/content_030_test.gd:10, 29` (`0.95s`, 312 checks, **7 failures**): `Layout.BOUNDS.size == Vector2(256, 224)`, `Layout.new(region).districts.size() == 5` 구 상수 고정.
    2. `game/tests/combat_expansion_test.gd:108-130` (`20.68s`, 75 checks, **36 failures**): 구 직선 강(`-74 - r * 0.8`)·다리(`z = -34`)·늪(`70, 20`) 하드코딩 미갱신. (단, v0.6.0 실좌표 대조 프로브에서 회피·돌진·넉백·얕은물/늪 속도·HUD 상태 **42/42 PASS** 확인 → 제품 결함 아닌 테스트 미갱신으로 분리.)
    3. `tests/ui_030.gd:158-159` (`49.98s`, 25 checks, **2 failures**): `chart.map_data.bounds.size == Vector2(256, 224)`, `districts.size() == 5`, `caches.size() == 3` 구 상수 고정.
    4. `tests/mixed_groups.gd` (`26.11s`, 12 pairs, **6 failures**): 전 6지역 `slots=0/1` 파트너 거리 `6.54~7.00m > 5.0m` (**실제품 회귀**, `DBG-F040`에 별도 추적).
- **Expected**: Phase 1 완료 선언 시 `scripts/build.py --test`에 등록된 공식 QA 전체가 신규 512×448m·7소지역·5보물함·곡선 수계 사양과 동기화되어 `0 failures`로 통과하고, 검증 기록 문서가 공식 스위트 전체 결과를 정확히 반영해야 한다.
- **Actual**: 미갱신 구 테스트 3종과 실제품 회귀 1종으로 공식 QA 스위트가 4/39 실패 상태임에도 문서에 "전체 검증 통과"로 기록되어 있다.
- **Impact**: 공식 빌드·배포 명령(`python scripts/build.py --test`)이 실패해 패키징 게이트 진입이 차단되며, 완료 문서가 실제 품질 상태를 과대 표기한다.
- **Suggested Fix**: (1) `game/tests/content_030_test.gd:10, 29`를 `512×448m`, `7`소지역 기준으로 갱신, (2) `game/tests/combat_expansion_test.gd:108-130`을 `Layout.river_center_x()`·실제 `crossings`·`waters` 동적 좌표 조회로 갱신, (3) `tests/ui_030.gd:158-159`를 `512×448m`, `7`소지역, `5`보물함 기준으로 갱신, (4) `DBG-F040`(`tests/mixed_groups.gd`) 수정 후 `scripts/build.py --test` 39종 전체 통과 결과를 `tasks/volume_up_060.md` Section 5에 동기화한다.
- **Re-audit Method**: `python scripts/build.py --test` 실행 시 등록 38종 + `tests/benchmark_cancel.gd` 전원 종료 코드 0 및 `0 failures` 확인, `tasks/volume_up_060.md:99, 104-121` 기록 대조.
- **Owner**: Coder
- **Notes**: **Common Finding** (`p1-verifier` `#39` + `session-spec` `#36` `SS-IMP-001`). `XPF-F007` 연계.

---

### [IMP-F023] `height.gd` 외곽 웨이포인트 12곳 평탄화 누락 (기획서 사양 불일치 및 표석 링 지면 침하/부유)

- **Pass**: Implementation
- **Pattern**: `IMP-001` / `IMP-003`
- **Area**: 지형 높이맵 평탄화 계약 (`tasks/volume_up_060.md:25`, `game/scripts/world/height.gd:178-186`, `game/scripts/world/fields.gd:565-579`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `tasks/volume_up_060.md`는 입구·아레나·웨이포인트·수변 평탄화를 명시했으나 `height.gd`에 웨이포인트 평탄화가 구현되지 않아 전 6지역 외곽 웨이포인트 12곳이 경사면에 배치되고 수평 링 메시가 지면에 매몰·부유한다.
- **Evidence**:
  - `tasks/volume_up_060.md:25`: `height.gd` 변경 사양에 **"입구·아레나·웨이포인트·수변 평탄화"** 명시.
  - `game/scripts/world/height.gd:178-186`: `sample_height()`는 `river_dist`, `Layout.ENTRY`, `Layout.ARENAS[region]`, `Layout.PONDS[region]`만 `smoothstep`으로 평탄화하고 `waypoints`를 포함하지 않음.
  - `game/scripts/world/fields.gd:565-579`: 수평 `TorusMesh`(외반경 `1.24m`)를 `altitude(p) + 0.08m`에 고정 배치.
  - Godot 4.7.2 전 6지역 실측: `wp_entry`만 `ENTRY`(14m) 반경 내라 `h = 0.0m`이고, 외곽 `wp_west`·`wp_north` **12곳 전원**이 경사면에 위치(`h = 0.275 ~ 2.325m`; `p1-verifier` 독립 재현 `max_h = 2.323m`, 표석↔링 `1.55m` 고저차 최대 `0.121m` [R3 `wp_north`, 경사 `0.078`], R4 `wp_north` `0.098m`, R4 `wp_west` `h = 2.325m`). R3 `wp_north` 링 양단 고저차 `±0.097m`로 상경사측 `-0.017m` 지면 침하, 하경사측 `+0.177m` 부유 발생.
- **Expected**: `tasks/volume_up_060.md:25` 사양대로 6지역 × 3웨이포인트(18곳) 모두 주변이 평탄화되어 표석과 링 전체가 지면에 수평 정합되어야 한다(또는 경사면 허용으로 사양을 변경할 경우 문서 수정 및 링 법선 경사 정렬이 필요).
- **Actual**: 외곽 웨이포인트 12곳에 평탄화가 누락되어 문서 사양과 불일치하며 링 메시가 경사면에서 침하·부유한다.
- **Impact**: 기획서↔지형 구현 직접 불일치, 전 지역 외곽 웨이포인트 시각 결함, Phase 2 카르토그래피 등고선/웨이포인트 렌더링 시 고도 가정 혼선.
- **Suggested Fix**: `field_layout.gd`에 정적 `waypoint_positions(region)` 헬퍼를 추출하고 `height.gd:178-186`에서 3개 웨이포인트 주변을 평탄화(`smoothstep(4.0, 12.0, dist)` 등)한 뒤, `world_test.gd`에 웨이포인트 표석·링 외곽(`±1.24m`) 고도차 검증을 추가한다. (경사면 유지 선택 시 `tasks/volume_up_060.md:25` 갱신 및 `fields.gd:565-579` 법선 정렬 적용 — Section 9 참고.)
- **Re-audit Method**: 6지역 × 3웨이포인트에서 `wp.pos`, `wp.pos ± (1.24, 1.24)`, 표석 좌표의 고도차 `< 0.02m` 실측 및 `world_test.gd` 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-IMP-001` + `session-spec` `#36` `SS-IMP-002` + `p1-verifier` `#39` 독립 재현). `XPF-F008` 연계.

---

### [IMP-F024] `hud_shell.gd`의 미존재 `pin.svg` 참조로 웨이포인트 패널 헤더·탭 아이콘 공백

- **Pass**: Implementation
- **Pattern**: `IMP-001` / `IMP-003`
- **Area**: HUD 웨이포인트 패널 SVG 아이콘 리소스 계약 (`game/scripts/hud_shell.gd:11-12, 106-107`, `game/assets/ui/glyphs/`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `hud_shell.gd`가 웨이포인트 서비스 패널 헤더와 네비게이션 탭 아이콘으로 `res://assets/ui/glyphs/pin.svg`를 참조하지만 해당 SVG 파일이 존재하지 않아 두 위치 모두 빈 아이콘(`texture == null`)으로 표시된다.
- **Evidence**:
  - `game/scripts/hud_shell.gd:11-12`: `var crest: String = {"healer":"heart","field_merchant":"traveler","waypoint":"pin"}.get(hud.active,hud.active)` → `res://assets/ui/glyphs/pin.svg` 로드 (`MenuCrest`).
  - `game/scripts/hud_shell.gd:106-107`: 동일 매핑으로 네비게이션 탭 아이콘(`NavContext`)에 `res://assets/ui/glyphs/pin.svg` 로드.
  - `game/assets/ui/glyphs/` 53종 SVG 전수 점검 및 Godot 4.7.2 헤드리스 실측: `ResourceLoader.exists("res://assets/ui/glyphs/pin.svg") == false`, `S.texture("res://assets/ui/glyphs/pin.svg") == null`. (`pin`은 `game/scripts/hud_style.gd:141-142`의 CanvasItem 벡터 `S.icon()`에만 존재.)
  - `tests/packaged_glyphs.gd`는 `game/assets/ui/glyphs/*.svg`에 실제 존재하는 파일만 순회하므로 스크립트의 미존재 SVG 참조 회귀를 탐지하지 못함.
- **Expected**: `waypoint` 서비스 패널의 헤더 문장(`MenuCrest`)과 네비게이션 탭(`NavContext`, "표석")이 실제 로드 가능한 SVG 아이콘으로 렌더링되어야 한다(`designs.md:25, 38`).
- **Actual**: 존재하지 않는 `pin.svg`를 참조해 두 UI 영역 모두 빈 투명 사각형이 표시된다.
- **Impact**: Phase 1 신규 UI인 중계 표석 패널의 시각적 식별성 저하 및 UI 자산 경로 계약 위반.
- **Suggested Fix**: `game/assets/ui/glyphs/pin.svg`를 기존 글리프 양식과 동일하게 생성·임포트하고(`BUILD_GUIDE.md` 글리프 목록/수도 동기화), `tests/packaged_glyphs.gd` 또는 HUD 테스트에 `hud_shell.gd` 정적 참조 아이콘 전수 존재 검증을 추가한다.
- **Re-audit Method**: `ResourceLoader.exists("res://assets/ui/glyphs/pin.svg") == true` 확인, `hud.open_panel("waypoint")` 후 `MenuCrest.texture != null` 및 `NavContext` 아이콘 `texture != null` 검증, `tests/packaged_glyphs.gd` 통과 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-IMP-001`, `p1-verifier` `#39` 독립 재현 확정. `DBG-F053` 연계.

---

### [IMP-F025] `area_map.gd` 웨이포인트 범례 누락 및 전 6지역 마커·보물함·소지역 라벨 중첩/은폐

- **Pass**: Implementation
- **Pattern**: `IMP-001` / `IMP-003`
- **Area**: 지역 지도 Phase 1 호환성 및 가독성 (`game/scripts/area_map.gd:169-178, 243-262, 320-369`, `game/scripts/world/field_layout.gd:199, 272-302`, `game/data/hud_ko.tres:55`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `area_map.gd`에 웨이포인트 범례·안내가 누락되어 있으며, 전 6지역에서 동일 좌표 및 근접 배치로 랜드마크 `⑤`가 동굴 보물함을 완전히 가리고 `⑥`·`⑦`·웨이포인트가 소지역 라벨을 덮는다.
- **Evidence**:
  - 시각 캡처: `art/review/v060_phase1_map_forest.png`(=`art/review/map_forest.png` 바이트 동일) 육안 검수 및 전 6지역 좌표 실측(매 지역 동일 9건 중첩):
    1. **보물함 완전 은폐**: `LM#5(grotto)`와 `cache_grotto`가 동일 좌표(`d = 0.0m`, `field_layout.gd:199, 274, 281`)이며 `_draw()`가 랜드마크 원(`r = 10.3px`, `area_map.gd:173`)을 보물함(`r = 7.5px`, `260행`) 위에 그려 `⑤`가 동굴 보물함을 완전히 은폐(지도에 5개 중 4개만 시인).
    2. **소지역 라벨 침범**: `LM#6`·`LM#7`이 `districts[5]/[6].pos + (±6, +6)`(`d = 8.5m`, `field_layout.gd:272-273`)에 위치해 `⑥`/`⑦` 배지가 `"서쪽 벌목지"`·`"동쪽 이끼 고원"` 라벨 위를 덮고, `wp_north`(`districts[3].pos + (-12, 12)`, `298-302행`) 회색 점이 `"이끼 낀 유적"` 라벨 텍스트를 직접 덮음.
    3. **웨이포인트 은폐 · 범례 부재**: `wp_entry`(`ENTRY + (7, -5)`, `d = 8.6m`)가 플레이어/귀환 표석 아래 묻히고, `wp_west`(`LM#6`과 `d = 7.2m`, `district_5`에서 `(12, 10)`)가 `⑥`과 소지역 라벨 사이에 묻힘. `_legend()`(`area_map.gd:320-369`)와 `map_surface_hint`(`game/data/hud_ko.tres:55`)에 웨이포인트 표식(민트/회색 점) 설명이 전혀 없음.
- **Expected**: Phase 1 최소 호환 지도에서도 5보물함·7랜드마크·7소지역·3웨이포인트가 서로 가리지 않고 식별 가능하며 범례/안내로 웨이포인트 표식의 의미(활성/비활성)가 전달되어야 한다(`tasks/volume_up_060.md:29`, `designs.md:8, 48`).
- **Actual**: 동굴 보물함 1개가 완전히 가려지고 신규 랜드마크 2개·웨이포인트 3개가 라벨·아이콘과 겹치며, 웨이포인트 표식이 범례에도 없다.
- **Impact**: 플레이어가 5번째 보물함과 3개 중계 표석의 위치·활성 상태를 지도에서 판독하기 어렵다.
- **Suggested Fix**: (a) `area_map.gd`에서 소지역 라벨 그리기 순서/회피 오프셋을 조정하고 `cache_grotto`·`waypoints`에 근접 충돌 시 픽셀 오프셋(예: `+10px`)을 적용(필요 시 `field_layout.gd:272-302`의 동굴 보물함/외곽 표식 좌표 미세 이격 병행), (b) 웨이포인트 전용 마커(`S.icon(self, "pin", ...)` 등)와 `_legend()`·`map_surface_hint` 안내를 추가한다.
- **Re-audit Method**: `tests/area_map.gd --capture` 재실행 후 `v060_phase1_map_forest.png`에서 5개 보물함·3개 웨이포인트·7개 소지역 라벨·7개 랜드마크 번호의 비은폐·비겹침과 범례 표기를 좌표 단언 및 육안으로 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-IMP-002`, `p1-verifier` `#39` 캡처 확인, `world-terrain` `#38` 교차 참고. `XPF-F008` 연계.

---

### [IMP-F026] 보조 기준 문서(`IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`) Phase 1 계약 미동기화 및 `tasks/volume_up_060.md` 강 공식·횡단 램프 표기 불일치

- **Pass**: Implementation
- **Pattern**: `IMP-004` / `DOC-BACKFILL-001`
- **Area**: 기준 문서↔Phase 1 구현 계약 동기화 (`IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md:24-25`, `BUILD_GUIDE.md:60,62`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 모듈 계약과 설계 결정을 담는 보조 기준 문서가 v0.5.0 시점에 멈춰 있고, `tasks/volume_up_060.md`의 강 수학 모델(Catmull-Rom vs 이중 사인)과 횡단 램프 범위(전 `crossings` vs 교량 2곳) 설명도 실제 코드와 다르다.
- **Evidence**:
  - `IMPLEMENTATION_SUMMARY.md:80-96` (`git diff HEAD` 0줄): 필드 시설 표(92행)에 `return`/`healer`/`field_merchant`만 기재되어 Phase 1 신규 계약인 `waypoint`(반경 `2.6m`), `world.waypoint_points()`/`waypoint_near()`/`activate_waypoint()`/`set_active_waypoints()`, `session.service_at("waypoint")`, HUD `"waypoint"` 패널 및 `"waypoint_travel"` 명령, `512×448m`·7소지역·7랜드마크·5보물함·신규 31종 GLB(총 152종)가 전면 누락됨.
  - `DESIGN_DECISIONS.md:1-10`: Phase 1 핵심 설계 결정(Schema v4 유지 + 웨이포인트 원정 단위 비영속 운영, `loot_rules` `index % 5` 임시 브리지, 해석 사행 강 모델) 미기록.
  - `tasks/volume_up_060.md:24`: "곡선 Catmull-Rom 강"으로 기재되었으나 실제 `game/scripts/world/field_layout.gd:54-58, 358-366`은 단조 이중 사인 해석 곡선 `RIVER_BASE_X + AMP1*sin(z*0.022+ph) + AMP2*sin(z*0.047-0.6*ph)` 및 가변 반폭 `6.2 + 1.6*sin(z*0.031+1.4*ph)`을 사용(Catmull-Rom은 도로·개울에 사용).
  - `tasks/volume_up_060.md:25`: "모든 `crossings` 램프"로 기재되었으나 실제 `game/scripts/world/height.gd:54-56`은 `kind == "bridge"` 2곳만 램프를 생성하고 `"ford"` 2곳은 `h = 0` 평탄 수변으로 처리.
  - (기존 잔존 문서 드리프트 참고: `BUILD_GUIDE.md:60` SVG `52종`→실제 `53종`, `BUILD_GUIDE.md:62` `25종`→실제 `38종`, `spec.md:200` `DESIGN_DECISIONS.md` 미생성 문구 vs 파일 실제 존재.)
- **Expected**: 현행 모듈 계약 및 기술 사양 문서가 Phase 1 실제 구현과 모순되지 않거나 중간 스냅샷 범위를 명시해야 한다.
- **Actual**: 후속 Phase 작업자가 참조하는 보조 기준 문서와 Phase 1 기술 사양 문구가 실제 구현과 불일치한다.
- **Impact**: Phase 2(카르토그래피 지도)·Phase 4(Schema v5 웨이포인트 영구 저장) 작업 시 구 계약이나 잘못된 강 곡선 공식을 참조할 위험.
- **Suggested Fix**: (1) `tasks/volume_up_060.md:24-25`를 "이중 사인 해석 사행 강" 및 "교량(`bridge`) 램프 + 여울(`ford`) 평탄 수변"으로 현행화, (2) `IMPLEMENTATION_SUMMARY.md`에 v0.6.0 Phase 1 중간 기준(신규 웨이포인트 API·512×448m·7/7/5/3 계약) 반영, (3) `DESIGN_DECISIONS.md`에 Phase 1 호환성·수계 모델 결정을 추기, (4) `BUILD_GUIDE.md:60, 62`의 글리프·QA 수치도 함께 정리한다.
- **Re-audit Method**: `tasks/volume_up_060.md:24-25`, `IMPLEMENTATION_SUMMARY.md:80-96`, `DESIGN_DECISIONS.md`를 `field_layout.gd`/`height.gd`/`world.gd`/`session.gd`/`main.gd`/`hud.gd` 실제 시그니처와 대조.
- **Owner**: Coder
- **Notes**: **Common Finding** (`session-spec` `#36` `SS-IMP-003`·`SS-IMP-002` + `world-terrain` `#38` `WT-IMP-002`). 강 곡선 공식 현행화는 `DOC-BACKFILL-001` 성격(코드·테스트·O(1) 설계 의도 일치)으로 통합 관리. `XPF-F006` 연계.

---

### [IMP-F027] `loot_rules.gd` 신규 소지역 `5·6`의 `index % 5` 암묵 매핑 미문서화 및 `quests_ko.tres:13` 구 3종 문구 미동기화

- **Pass**: Implementation
- **Pattern**: `DOC-BACKFILL-001` / `IMP-001`
- **Area**: 드롭 테이블 브리지 및 보물 의뢰 텍스트 동기화 (`game/data/loot_rules.gd:76-80, 265-272`, `game/data/quests_ko.tres:13`, `game/scripts/quest_book.gd:141-143`, `spec.md:159`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 신규 외곽 소지역 `5·6`이 `index % 5`로 `district_0`/`district_1` 도안에 집중 매핑되는 규칙이 문서·출처 텍스트에 누락되어 있으며, 보물 의뢰 목표 문구가 기존 3종 보물함만 안내한다.
- **Evidence**:
  - `game/data/loot_rules.gd:76-80`: `_district_index()`가 `district_5 → 0`, `district_6 → 1` (`index % 5`)로 매핑. `game/data/item_catalog.json` 90도안은 모두 `district: 0..4`(`0:3, 1:2, 2:2, 3:2, 4:4`)만 보유하므로 외곽 소지역 5·6 및 `cache_outpost`/`cache_shrine` 개봉 시 `district_0`/`district_1` 도안이 4배 집중 드롭되나 `loot_rules.gd:265-272` `source_text`와 `spec.md:159`에 미기재.
  - `game/data/quests_ko.tres:13`: `"treasure_goal": "%s의 동굴·폐허·전망대 중 한 곳에서 보물상자를 열어 보세요."` — 실제 `game/scripts/quest_book.gd:141-143`은 신규 `outpost`(전초 보관함)·`shrine`(제단함) 포함 5종 모두 달성 인정.
- **Expected**: 보물 의뢰 안내 문구가 5종 보물함 계약을 정확히 반영하고, Phase 4(신규 45도안 추가) 이전의 `district 5..6 → index % 5` 임시 드롭 브리지가 문서에 명시되어야 한다.
- **Actual**: 의뢰 텍스트가 구 3종만 표기하고, 외곽 소지역 드롭 집중 규칙이 비문서화 상태다.
- **Impact**: 플레이어가 신규 보물함 2종이 보물 의뢰에 인정되지 않는다고 오해하거나 도안 출처 표기와 실제 드롭 구역이 어긋나 보일 수 있다.
- **Suggested Fix**: `game/data/quests_ko.tres:13`을 5종 보물함(또는 `"%s 곳곳의 숨겨진 보물상자 중 한 곳을 열어 보세요."`)을 포괄하는 문구로 수정하고, `spec.md:159` 또는 `tasks/volume_up_060.md`에 Phase 4 이전 `district 5..6 → index % 5` 임시 호환 브리지를 명시한다.
- **Re-audit Method**: `quests_ko.tres:13` 문구와 `spec.md:159`/`tasks/volume_up_060.md` 기재 내용 확인 및 `quest_book_test.gd` 실행.
- **Owner**: Coder
- **Notes**: `session-spec` `#36` `SS-IMP-005`. 밸런스 관찰 참고(`Info`): `session.gd:358, 367`의 보물함 보상(`8 + difficulty*4`코인 + 보스급 `grade_bonus=6`)이 지역당 3→5개로 67% 증가했으며, 4배 면적 확장에 따른 의도적 보상으로 보이나 Phase 6 종합 밸런스 점검 대상으로 기록.

---

### [IMP-F028] `area_map.gd` `800×600` · `150%` 글자 배율에서 우측 범례 가로 클리핑

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 지도 UI 반응형 레이아웃 (`game/scripts/area_map.gd:154, 330, 375`, `designs.md:21, 112`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 최소 지원 해상도 `800×600`과 최대 글자 배율 `150%` 조합에서 지도 우측 범례의 시설 거리 문자열이 가용 텍스트 폭을 `6px` 초과해 우측 끝이 절단된다.
- **Evidence**:
  - `game/scripts/area_map.gd:154`: `var legend_width := minf(size.x*0.34, 210.0*text_scale)` → `800×600`(`map_w=720px`), `text_scale=1.5`에서 `legend_width=244.8px`, `max_w=249.8px`, `icon_r=7.9px`, `text_w=226px`, `fs=22px`.
  - Godot 4.7.2 폰트 폭 실측: `"야영지 치유사  ·  245 m"` 폭 = **`232px > 226px`** (`clip=true`). `area_map.gd:375` `draw_string()`은 말줄임표나 폰트 축소 없이 우측 끝을 절단함. (`1280×720`·`1920×1080`은 `text_w=296px > 232px`로 정상, 세로 넘침 `v_over=false`.)
- **Expected**: `800×600` 및 `150%` 글자 크기에서 텍스트 겹침·클리핑 없이 표시되어야 한다(`designs.md:21, 112`).
- **Actual**: `800×600`·`150%`에서 거리 표시가 포함된 긴 범례 항목이 우측에서 잘린다.
- **Impact**: 소형 창 + 고배율 접근성 설정 시 시설 거리 일부가 잘려 가독성이 떨어진다.
- **Suggested Fix**: `area_map.gd:330`에서 최장 범례 문자열 폭이 `text_w`를 초과할 때 `fs`를 동적 축소하거나, `800×600`·`150%` 조합에서 `narrow` 모드 임계값 상향·말줄임 처리를 적용한다(Phase 2 지도 개편 시 함께 근본 반영 가능).
- **Re-audit Method**: `800×600`·`text_scale=1.5` 조건에서 전 범례 문자열 폭 `<= text_w` 단언 테스트 추가 및 캡처 육안 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-IMP-003`.

---

### [IMP-F029] Region 3 `3:temple_marsh` 늪 수면의 동부 외곽 주도로(`route 5`) 침수·차단

- **Pass**: Implementation
- **Pattern**: `SPEC-GAP-001`
- **Area**: 수계 폴리곤 ↔ 주도로망 배치 정책 (`game/scripts/world/field_layout.gd:66, 234-238`, `game/scripts/world/terrain.gd:357-396`)
- **Severity**: `Minor`
- **Status**: `Needs Spec Clarification`
- **Summary**: 물안개 늪(Region 3)의 `3:temple_marsh` 늪 폴리곤이 tier 0 주도로 `route 5` 중앙을 덮어 주도로가 시각적으로 끊기고 `0.6x` 늪 감속 구간이 발생하나, 의도된 연출인지 좌표 중첩인지 기획이 불명확하다.
- **Evidence**:
  - `game/scripts/world/field_layout.gd:66, 234-238`: Region 3 `3:temple_marsh`(`center=(164, -142)`, `rx=19, ry=13`)가 tier 0 주도로 `route 5`(`ruin (183.4, -124)` → `(114, -162)`) 중앙을 직접 덮음 (Godot 4.7.2 실측: `pond_overlaps=["route5 in 3:temple_marsh"]`).
  - `game/scripts/world/terrain.gd:357-396`: 불투명 늪 수면(`y = 0.035`)이 지면 도로 마스크 위에 그려져 주도로가 수면 아래로 사라지고, 통행 시 `0.6x` 늪 감속이 적용됨.
  - 6지역 8개 연못/늪 중 유일하게 `3:temple_marsh`만 주도로를 침범.
- **Expected**: 주도로(tier 0)는 수계와 분리해 가독성과 `1.0x` 통행 속도를 유지할지, 물안개 늪 테마 연출로서 주도로 일부 침수를 허용할지 기획 확정 필요.
- **Actual**: 별도 명세 없이 Region 3 주도로 1곳만 늪 수면에 잠겨 있다.
- **Impact**: 물안개 늪 동북부 주도로의 시각 단절 및 예상치 못한 `0.6x` 감속 구간 발생.
- **Suggested Fix**: 기획 확인 후 (A) 비의도적 중첩이면 `field_layout.gd:66`의 `3:temple_marsh` 중심을 도로 밖(예: `(150, -162)` 또는 `(180, -158)`)으로 이동, (B) 의도된 늪지 연출이면 `tasks/volume_up_060.md`에 명시적 예외로 기록한다.
- **Re-audit Method**: 6지역 전 `routes` 샘플에서 비-강 `waters` 겹침 `0건`(또는 승인 예외 기록 대조) 확인.
- **Owner**: Human / Architect
- **Notes**: `world-terrain` `#38` `WT-IMP-003`. Section 9 `Needs Spec Clarification` 상세 등재.

---

### [IMP-F030] 입구 이중 표지판 중복, 웨이포인트 전투차단 "대화" 문구 불일치, 화산 광차 저대비

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 필드 입구 프롭 배치 · HUD 전투차단 문구 · 프롭 시각 대비 (`game/scripts/world/fields.gd:245-248, 374`, `game/scripts/hud_art.gd:62-63`, `game/scripts/main.gd:312`, `game/data/hud_ko.tres:18-19`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 필드 입구에 구 절차적 표지판과 신규 GLB 표지판이 3.1m 간격으로 중복 배치되었고, 웨이포인트 전투 차단 시 NPC 전용 "대화" 문구가 출력되며, 화산 광차 프롭의 지면 대비 시인성이 낮다.
- **Evidence**:
  - **입구 표지판 중복**: `fields.gd:245-248`(`return_shrine` 절차적 나무 표지판 `(1.73, 0, 9.9)`) 옆 `3.1m`에 `fields.gd:374`(`trailhead` `prop_wooden_signpost` `(4.8, 0, 9.8)`, 동부 도로 중심 `1.8m`)가 추가되어 깃발 양옆에 유사 표지판 2개 공존(`art/review/v060_phase1_forest.png` 좌상단).
  - **전투 차단 문구 불일치**: `hud_art.gd:62-63` 및 `main.gd:312`가 `service == "waypoint"` 전투 차단 시 NPC 대화 전용 키 `field_service_wait`("전투 종료 후 대화")와 `field_service_combat`("...대화할 수 있습니다.")를 재사용(`hud_ko.tres:18-19`).
  - **화산 광차 저대비**: `art/review/v060_phase1_biomes.png` 우하단 `prop_volcano_minecart`가 어두운 금속 색상 + 오클루전 디더링 시 화산 지면과 대비가 낮아 실루엣 판독이 약함.
- **Expected**: 입구 소품 중복 배제, 무생물 표석에 맞는 이용 문구, 지면과 구분되는 프롭 실루엣 대비 확보.
- **Actual**: 표지판 이중 배치, 표석에 "대화" 문구 출력, 화산 광차 저대비.
- **Impact**: 경미한 시각·UX 완성도 저하(차단 사유 아님).
- **Suggested Fix**: `return_shrine()`의 구 절차적 표지판을 제거하고 `trailhead()`의 `prop_wooden_signpost` GLB로 일원화(도로에서 3m+ 이격); `waypoint` 전투 차단 시 `"전투 종료 후 이용"` 등 전용 키 분기; 화산 광차 알베도에 따뜻한 황동/잉걸불 포인트 대비 소폭 보강.
- **Re-audit Method**: 입구 캡처 및 전투 중 웨이포인트 접근 HUD 캡처 육안 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-IMP-005`.

---

### [IMP-F031] 비산림 바이옴(사막·묘지·설산·화산)의 나무 그루터기(슬롯 5)·녹색 이끼 바위(슬롯 7) 테마 이질감

- **Pass**: Implementation
- **Pattern**: `IMP-004` / `IMP-001`
- **Area**: 바이옴별 산포 프롭 아트 정합성 (`game/scripts/world/fields.gd:753, 755`, `art/blender/field_props_v060.py:264, 266`, `tasks/volume_up_060.md:132`)
- **Severity**: `Minor`
- **Status**: `Deferred to Later Phase`
- **Summary**: 도끼 박힌 나무 그루터기(슬롯 5)와 녹색 이끼 바위(슬롯 7)가 사막·묘지·설산·화산에도 전 지역 동일하게 대량 산포되어 바이옴 이질감이 발생하며, 후속 폴리시 메모에는 슬롯 5만 기록되어 슬롯 7이 누락되었다.
- **Evidence**:
  - `game/scripts/world/fields.gd:753, 755`: 슬롯 5(`prop_tree_stump`, 전 지역 2,926개 — 사막 505·설산 492·화산 495)와 슬롯 7(`prop_boulder_moss`, 알베도에 녹색 이끼 `'698b55'`/`'7ba05c'` 베이크 `field_props_v060.py:264, 266`, 전 지역 2,930개 — 사막 490·설산 530·화산 477)이 전 6지역 동일 배치.
  - 시각 캡처: `art/review/v060_phase1_biomes.png` 상단 중앙(사막 모래 위 도끼 그루터기 7개)·하단 중앙(눈밭 위 녹색 이끼 바위와 그루터기)·하단 우측(화산재 위 그루터기).
  - `tasks/volume_up_060.md:131-132`: 후속 폴리시 메모(Phase 2~3 반영 권장)에 슬롯 5(`tree_stump`)만 기재하고 슬롯 7(`boulder_moss`) 누락.
- **Expected**: 바이옴별 테마 일관성이 유지되고, Phase 2~3로 이월된 폴리시 목록이 누락 없이 기록되어야 한다.
- **Actual**: 사막·설산·화산에 그루터기와 녹색 이끼 바위가 대량 산포되며 문서 이월 목록에 슬롯 7이 빠져 있다.
- **Impact**: 기능 차단 없으나 6바이옴 시각 통일성 저하.
- **Suggested Fix**: `tasks/volume_up_060.md:132` 이월 목록에 슬롯 7(`boulder_moss`)을 추기하고, Phase 2~3 폴리시에서 `fields.gd:753, 755`의 슬롯 5를 비산림 바이옴용 소형 암석/파편으로, 슬롯 7을 `area in [0, 3]` 외에는 `field_rock`(바이옴 `ROCK_TINTS` 적용)으로 분기한다.
- **Re-audit Method**: `tasks/volume_up_060.md:132` 슬롯 7 기재 확인; Phase 2~3 반영 후 `v060_phase1_biomes.png` 재캡처에서 사막·설산·화산 내 그루터기/녹색 이끼 바위 부재 확인.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-IMP-004`. 이월 추적 문서: `tasks/volume_up_060.md:131-132` (Phase 2~3).

---

### [IMP-F032] Phase 4 선행 미호출 API(`world.set_active_waypoints`) 및 Phase 1 웨이포인트 원정 단위 비영속성 안내 누락

- **Pass**: Implementation
- **Pattern**: `IMP-002`
- **Area**: Phase 경계 및 선행 스캐폴딩 분류 (`game/scripts/world.gd:361-368`, `designs.md:8`, `game/data/hud_ko.tres:348-350`, `tasks/volume_up_060.md:87`)
- **Severity**: `Info`
- **Status**: `Deferred to Later Phase`
- **Summary**: Phase 4 Save Schema v5 복원용 `world.set_active_waypoints()`가 미호출 상태로 선행 배치되었으며(`Intentional but Undocumented`), Phase 1에서 웨이포인트 활성이 원정 단위 비영속 상태임이 설계·안내 문구에 명시되지 않았다.
- **Evidence**:
  - `game/scripts/world.gd:361-368`: `set_active_waypoints(ids: Array)` 정의 존재, 프로젝트 전체 호출부 0건(도달 불가, Phase 4 `tasks/volume_up_060.md:87` Schema v5 `waypoints` 필드 복원용 선행 스캐폴딩).
  - `designs.md:8` 및 `game/data/hud_ko.tres:348-350`: Phase 1에서 활성 웨이포인트가 원정 단위 메모리 상태이며 귀환/재접속 시 `wp_entry`만 활성으로 초기화된다는 제약이 명시되지 않음(`tasks/volume_up_060.md:87` v4 표에만 간접 기재).
- **Expected**: 후속 Phase 선행 API의 의도와 Phase 1 비영속 동작 범위가 코드 주석·설계 문서에 명확히 기록되어야 한다.
- **Actual**: 미호출 메서드가 Phase 연계 주석 없이 존재하며, 설계 문서에 Phase 1 비영속 동작 설명이 빠져 있다.
- **Impact**: 테스터가 귀환 후 `wp_west`/`wp_north` 초기화를 저장 결함으로 오인하거나 미호출 API가 검증 없이 방치될 수 있다(차단 사유 아님).
- **Suggested Fix**: `world.gd:361`에 Phase 4 v5 연동 예정 주석을 추가(및 `SEC-F008` 허용 목록 필터 보강 연계)하고, `spec.md:8`·`designs.md:8`에 Phase 1 원정 단위 유지·Phase 4 영구 저장 전환을 명시한다.
- **Re-audit Method**: `world.gd:361`, `spec.md:8`, `designs.md:8` 명시 여부 확인 및 Phase 4 Save Schema v5 연동 시 호출·테스트 검증.
- **Owner**: Coder
- **Notes**: `session-spec` `#36` `SS-IMP-004`. `AI_AUDIT_DOC_STANDARD.md` Section 14 분류: `Intentional but Undocumented` (미도달 선행 스캐폴딩). 이월 추적 문서: `tasks/volume_up_060.md:54-62, 87` (Phase 4).

---

## 4. Pass 2: Debug / Engineering Quality Findings

### [DBG-F040] 입구 첫 포켓 고립으로 전 6지역 혼합 무리(`slots=0/1`) 파트너 거리(`6.54~7.00m > 5.0m`) 회귀

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: 512×448m 스폰 포켓 배치 및 혼합 무리 생성 (`tests/mixed_groups.gd`, `game/scripts/world.gd:209-217`, `game/scripts/world/field_layout.gd:318-330`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `tests/mixed_groups.gd` 실행 시 전 6지역의 첫 번째 혼합 무리(`slots=0/1`) 파트너 간 거리가 `6.54~7.00m`로 최대 허용치 `5.0m`를 초과해 6/12 실패하는 실제품 회귀가 발생한다.
- **Evidence**:
  - `tests/mixed_groups.gd` Godot 4.7.2 헤드리스 실측 (`26.11s`, 12 pairs, **6 failures**): 전 6지역에서 `slots=0/1` 파트너 거리 `6.54 ~ 7.00m > 5.0m`.
  - R0 정밀 진단: `front` 스폰 좌표 local `(1.36, 165.08)` 주변 반경 `5.0m` 내에 다른 유효 스폰 후보가 **0개**(치유사 `(-16.03, 167.26)` 반경 `16m` 배제 + `ENTRY` 반경 `10m` 배제 + 입구 소품 간섭이 겹쳐 첫 포켓에 단일 후보만 고립 잔존) → `rear` 파트너가 다음 포켓 `(0.47, 158.21)`에 고립 스폰됨.
- **Expected**: 혼합 무리의 `front`/`rear` 파트너는 전 6지역 모든 슬롯에서 유효 스폰 후보가 `≤ 5.0m` 반경 내에 공존해 응집된 무리를 형성해야 한다.
- **Actual**: 512×448m 확장 및 입구 주변 배치 변경으로 첫 포켓이 고립되면서 전 6지역 첫 혼합 무리가 `6.54~7.00m`로 분리 스폰된다.
- **Impact**: 공식 QA 스위트(`scripts/build.py`) 실패 차단 및 실제 필드 입구 첫 조우에서 혼합 무리(전위/후위 연동) 붕괴.
- **Suggested Fix**: `field_layout.gd:318-330` 또는 `world.gd:209-217`에서 입구 첫 스폰 포켓을 치유사(16m)·`ENTRY`(10m)·입구 프롭 배제 반경 밖으로 이동하거나 다중 유효 후보(반경 5m 내 최소 2~3개)가 확보되지 않은 고립 단일 후보를 포켓 선택에서 제외하도록 보정한다.
- **Re-audit Method**: `godot --headless --path game --fixed-fps 60 --script ../tests/mixed_groups.gd` 실행 시 전 6지역 12/12 pairs `<= 5.0m`, `0 failures` 확인.
- **Owner**: Coder
- **Notes**: `p1-verifier` `#39` 단독 신규 발견(실측 확정). `IMP-F022`, `DBG-F050`, `XPF-F007` 연계.

---

### [DBG-F041] O(1) LUT(`_near_water` bit 1) 횡단 지점 마진 누락으로 24개 횡단 `surface_at()` ↔ `_surface_analytic()` 전 지역 불일치

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: O(1) 공간 LUT 동치성 (`game/scripts/world/field_layout.gd:141-161, 464-486, 565-572`, `game/tests/terrain_query_test.gd:42-59`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_ensure_lut()`가 `crossings` 사각형 영역을 bit 1에 직접 마킹하지 않고 좌측 `floori()` 1m 오프셋도 보상하지 않아, 전 6지역 24개 횡단 지점(교량 12·여울 12) 양단에서 `surface_at()`이 `_surface_analytic()`과 불일치한다.
- **Evidence**:
  - `field_layout.gd:141-161`: 각 `crossing.half_size.x = (rx_max - rx_min) * 0.5 + 5.5`로 `cz ± half_y` 구간 강 사행 극값 양쪽에 `5.5m` 추가 확장.
  - `field_layout.gd:464-486`: `_ensure_lut()`는 각 행 `z`에서 `z ± 2.0`만 샘플링해 `x >= r_min_x - 5.5 and x <= r_max_x + 5.5`일 때만 `flags |= 1` 설정(`crossings` 사각형 자체 미마킹, `floori()` 좌측 1m 미보상).
  - `field_layout.gd:565-572`: bit 1이 0이면 `_surface_analytic()`을 생략하고 `{"kind": "ground", "speed": 1.0, "walkable": true}` 즉시 반환.
  - Godot 4.7.2 전 6지역 실측: 24개 횡단 지점 내부 총 **1,559표본 불일치** (R0 252[여울165/교량87], R1 304[243/61], R2 222[144/78], R3 351[264/87], R4 241[180/61], R5 189[99/90]; `p1-verifier` 0.5m 격자 독립 재현 780건 일치). 예: `0:north_ford@(-142.5, -184.95)` → LUT `ground(speed=1.0)` vs 해석 `shallow(speed=0.7)`.
  - `terrain_query_test.gd:42-59`: `crossings` 전폭 `surface_at` 검증 누락으로 미탐지.
- **Expected**: `surface_at(p)`는 `BOUNDS` 내 모든 좌표에서 `_surface_analytic(p)`와 100% 동치여야 한다.
- **Actual**: 전 6지역 24개 횡단 지점 양단 1~3m 구간에서 LUT가 `ground(1.0)`을 오반환해 여울 70% 감속·물발자국·HUD 표면 표시가 누락된다.
- **Impact**: O(1) LUT↔해석 동치 불변식 위반, 여울·교량 진입 경계의 속도 급변 및 표면 상태 표시 불일치.
- **Suggested Fix**: `field_layout.gd:_ensure_lut()`에서 모든 `crossings`의 `Rect2(cr.pos - cr.half_size, cr.half_size * 2.0).grow(1.5)` 범위에 `flags |= 1`을 명시 설정하고 강 bit 1 좌측 마진을 `r_min_x - 6.5`로 확대한다. `terrain_query_test.gd`에 횡단 지점 전폭 `surface_at == _surface_analytic` 검증을 추가한다.
- **Re-audit Method**: 6지역 × 4횡단 지점 전체 `Rect2` 0.5m 격자에서 `surface_at == _surface_analytic` 불일치 `0건` 및 `terrain_query_test.gd` 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-001` + `p1-verifier` `#39` 독립 재현). `DBG-F049`, `DBG-F053`, `XPF-F007` 연계.

---

### [DBG-F042] `constrain_motion` + `_escape_clearance` 여울(Ford) Z경계 마진 내 연속 탈출 기울기 부재 (36/36 케이스 60Hz 탈출 정지)

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: 이동 제약 · 수변 탈출 로직 (`game/scripts/world.gd:72-86, 100-115`, `game/scripts/enemy.gd:428, 746`, `game/scripts/player.gd:951`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 여울(`ford`) 내부 Z경계 마진(`[half_y - radius, half_y)`)에 액터가 진입하면 `_escape_clearance()`가 연속 기울기 없이 이산 8방위 카운트만 평가해 60Hz 1틱 이동으로 점수가 증가하지 않고 전 방향 이동이 정지한다.
- **Evidence**:
  - `game/scripts/world.gd:72-86`: `!_body_surface_clear(point, radius)` 상태에서 `sc > best_score`(엄격 부등호)일 때만 탈출 이동 허용.
  - `game/scripts/world.gd:100-114`: `point`가 `crossing` 내부(`on_crossing == true`)이면 `deep_escape_score`를 생략하고 이산 8방위 카운트(`ring_clear * 0.25`)만 평가.
  - 여울(`ford`, 난간 없음, `0.7x` 속도 → 플레이어 60Hz 틱당 `0.058m`) Z경계 안쪽 `[half_y - radius, half_y)` 마진에서 1틱 이동으로 `ring_clear` 정수가 변하지 않아 `sc == best_score` → **전 방향 `constrain_motion == Vector3.ZERO`**.
  - Godot 4.7.2 전 6지역 실측: 6지역 × 2여울(12곳) × `dz ∈ {0.05, 0.15, 0.25}` **36/36 전 건**(`p1-verifier` 독립 재현 일치)에서 북(여울 중앙 방향)·동·서 60Hz 스텝 반환 길이 `< 0.001m` (완전 정지).
- **Expected**: `on_crossing == true`이면서 `!_body_surface_clear(point, radius)`인 경우에도 횡단 중심 Z(`crossing.pos.y`) 방향으로 연속적인 양(+)의 탈출 기울기를 제공해야 한다.
- **Actual**: 이산 `ring_clear` 고원으로 인해 여울 가장자리에서 60Hz 탈출 이동이 전 방향 차단된다(적 몸체 압박·`constrain_motion` 직접 호출 경로 `enemy.gd:428, 746`, `player.gd:951`·4m 현 오차 구간에서 소프트락 위험).
- **Impact**: `DBG-F003` 탈출 불변식 위반 및 여울 경계 압박·넉백 시 액터 이동 정지(소프트락) 위험.
- **Suggested Fix**: `world.gd:_escape_clearance()`에서 `on_crossing == true`일 때 해당 `crossing`의 Z마진 침범 깊이 `maxf(0.0, absf(point.y - crossing.pos.y) - (crossing.half_size.y - radius))`에 연속 페널티(`-pen_z * 10.0`)를 부여한다.
- **Re-audit Method**: `audit_regression_test.gd`에 6지역 12여울 Z경계(`dz = 0.05, 0.15, 0.25`)에서 여울 중앙 방향 60Hz 스텝(`5.0 * 0.7 / 60`)이 `constrain_motion`으로 정상 진행(`> 0.04m`)함을 단언하는 회귀 테스트 추가 및 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-003` + `p1-verifier` `#39` 독립 재현).

---

### [DBG-F043] 개울(`stream`) 시각 Catmull-Rom 리본과 논리 직선 세그먼트 얕은물 판정 간 전 지역 4.17~4.68m 이탈

- **Pass**: Debug
- **Pattern**: `DBG-002` / `IMP-001`
- **Area**: 수계 시각↔논리 단일 원천 (`game/scripts/world/field_layout.gd:332-348, 553-557`, `game/scripts/world/terrain.gd:39-60`, `game/scripts/world/fields.gd:323-324`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 개울의 시각 메시는 급반전 제어점 위에서 Catmull-Rom 스플라인으로 크게 오버슈트해 그려지지만, 논리 얕은물 판정은 제어점 간 직선 세그먼트만 사용해 전 6지역에서 4.17~4.68m 이탈이 발생한다.
- **Evidence**:
  - `fields.gd:323-324` & `terrain.gd:39-60`: 개울 시각 메시는 `terrain.ribbon(stream, ...)`으로 Catmull-Rom(`cubic_interpolate`) 스플라인 생성.
  - `field_layout.gd:332-344`: 512×448m 확장으로 `stream[1]→stream[2]`(~57m) 직후 `stream[2]→stream[3]`(5.6m) 및 `stream[3]→stream[4]` 급반전이 배치되어 스플라인 오버슈트 발생.
  - `field_layout.gd:553-557`: `_surface_analytic()`은 직선 세그먼트 `get_closest_point_to_segment(point, stream[i], stream[i+1]) < 0.82`로만 얕은물 판정.
  - Godot 4.7.2 + Python 6지역 실측: 시각 개울 중심선↔논리 직선 세그먼트 최대 이탈 **R0 4.17m, R1 4.28m, R2 4.28m, R3 4.17m, R4 4.38m, R5 4.68m**. 예: R0 시각 개울 중심 `(-70.224, 18.32)`에서 `surface_at = ground (1.0x)`, 반면 시각 개울과 `2.80m` 떨어진 마른 풀밭 `(-58.0, -21.0)`에서 `surface_at = shallow (0.7x)` (`p1-verifier` 재현 일치).
- **Expected**: `spec.md:47, 49`에 따라 보이는 개울 물줄기와 얕은물(`0.7x` 감속·물발자국) 판정 중심선이 일치(`오차 < 0.25m`)해야 한다.
- **Actual**: 보이는 물 위를 `1.0x` 마른 땅으로 건너고 `3~4m` 떨어진 마른 풀밭에서 `0.7x` 감속과 물파문이 발생한다.
- **Impact**: 시각↔물리 단일 원천 계약 위반 및 수계 가독성·전투 이동 예측성 저하.
- **Suggested Fix**: `field_layout.gd` 생성자에서 급굴곡 제어점 간격을 정리하고 `stream`을 Catmull-Rom으로 미리 조밀 리샘플링(예: `3~4m` 간격)해 저장하여 `terrain.ribbon`, `_surface_analytic`, `_stream_bounds`, `area_map`이 동일 폴리라인을 공유하도록 통일한다.
- **Re-audit Method**: 6지역 `terrain.ribbon(stream)` 중심 샘플 전원이 `surface_at.kind in ["shallow", "bridge"]`이고 시각↔논리 오차 `< 0.25m`임을 검증하는 테스트 실행.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-004` + `p1-verifier` `#39` 독립 재현). `XPF-F008` 연계.

---

### [DBG-F044] `main.gd:_command("waypoint_travel")` 이동 후 `nearby_waypoint` stale·`player._move`/VFX 미취소·사망/자기표석 가드 및 피드백 누락

- **Pass**: Debug
- **Pattern**: `DBG-001` / `DBG-002`
- **Area**: 웨이포인트 텔레포트 상태 전이 무결성 (`game/scripts/main.gd:212-216, 301-315, 360-370, 393`, `game/scripts/hud.gd:1151`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `waypoint_travel` 명령이 플레이어 좌표와 속도만 덮어쓰고 서비스 상태 재계산, 진행 중 행동/VFX 중단, 사망·자기표석 가드, 실패 피드백을 모두 누락해 상태 불일치와 아티팩트를 유발한다.
- **Evidence**:
  - `game/scripts/main.gd:360-370, 393`: `player.global_position = wp.pos; player.velocity = Vector3.ZERO; hud.close_panel(); _sound("pickup"); hud.toast(str(wp.name))` 후 `_update_service()` 없이 `_refresh()` 호출.
  - Godot 4.7.2 헤드리스 실측 재현:
    1. `wp_west`→`wp_entry` 이동 직후 `_update_service()` 미호출로 `main.nearby_waypoint == "0:wp_west"`, `hud.info.nearby_waypoint == "0:wp_west"`(출발지 잔존, 다음 `ui_clock`까지 최대 `0.1s` stale).
    2. `player._move == "dodge"` 중 텔레포트 후에도 `player._move == "dodge"` 유지(`_fx.interrupt()`·행동 초기화 미호출) → 도착지에서 잔여 돌진/회피/공격 및 200m+ 검 궤적 리본 위험.
    3. `player.hp = 0` 상태에서 `_command("waypoint_travel", {"id": "0:wp_entry"})` 실행 시 `pos_dist_to_entry = 0.0`으로 사망 캐릭터가 순간이동됨.
    4. `wp.id == nearby_waypoint` 자기 표석 이동 차단 및 거절(전투 위협·미발견·무효 ID) 시 사용자 피드백 토스트 누락.
    5. `main.gd:212-216` 자동 활성화가 `0.1s` `ui_clock`에만 의존해 급접근 직후 `F` 입력 시 비활성 표석 패널이 열리며 `hud.gd:1151`이 `"현재 위치"`를 비활성 회색(`S.MUTED`)으로 그리는 경합 존재.
- **Expected**: 텔레포트 전 생존·유효/활성/타 표석 검증을 수행하고 실패 시 사유를 안내하며, 성공 시 진행 중 플레이어 동작/VFX를 중단하고 `_update_service()`를 즉시 호출해 도착지 상태와 동기화해야 한다.
- **Actual**: 좌표/속도만 변경하고 생존·액션 중단·서비스 재계산·실패 피드백이 누락되었다.
- **Impact**: 이동 직후 재상호작용 시 출발지가 "현재 위치"로 표시되는 오작동, 잔여 액션/검 궤적 아티팩트, 사망 직전 경합 텔레포트 발생 가능.
- **Suggested Fix**: `main.gd:360-370`에서 `is_instance_valid(player) and player.hp > 0`, `session.service_at("waypoint")` 검증(`SEC-F006` 통합), `wp.id != nearby_waypoint` 체크, 실패 시 전용 토스트 출력, 성공 시 플레이어 `_move`/VFX 중단 헬퍼 호출 및 `_update_service()` 즉시 실행을 적용한다. `main.gd:301-315` `interact` 시점에도 6m 내 미활성 웨이포인트 즉시 활성화를 보강한다.
- **Re-audit Method**: 헤드리스 통합 테스트에서 이동 직후 `nearby_waypoint == target_id`, `player._move == ""`, `hp <= 0`/전투 중/미발견/자기표석 거부 및 토스트 발행 검증.
- **Owner**: Coder
- **Notes**: `session-spec` `#36` `SS-DBG-001`, `p1-verifier` `#39` 코드 확인. `SEC-F006`, `XPF-F006`과 동일 수정 단위로 통합 수리 권장.

---

### [DBG-F045] `_groves()`가 `_theme_setpieces()` 및 랜드마크 5~6 오프셋을 회피하지 않아 세트피스 50.3%·외곽 랜드마크 47.2% 직접 관통

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: 필드 세트피스·랜드마크·식생 배치 정합성 (`game/scripts/world/fields.gd:438, 653, 891-894, 937-938`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_theme_setpieces()`가 배치한 좌표 목록을 `_groves()`에 전달하지 않고 `_beside_landmark()`가 외곽 랜드마크 5~6의 실제 오프셋 위치를 회피하지 않아, 전체 세트피스의 절반 이상이 나무·바위와 직접 관통한다.
- **Evidence**:
  - `game/scripts/world/fields.gd:653, 937-938`: `_theme_setpieces()`의 클러스터 좌표 `placed: Array[Vector2]`가 함수 종료 시 폐기되어 직후 실행되는 `_groves()`에 전달되지 않음.
  - `game/scripts/world/fields.gd:438, 891-894`: `landmarks()` 신규 외곽 랜드마크 `i = 5, 6`은 `off = center + (-18, +12)` / `(+14, +12)`(`center`에서 `18.4~21.6m` 이격)에 배치되나 `_beside_landmark()`는 `spot.pos`(`center`) 반경 `9m`(`< 81`)만 회피함.
  - Godot 4.7.2 전 6지역 실측(`_groves()` 동일 시드 재현):
    - `_theme_setpieces()` 66개/지역(총 396개) 중 **199개(50.3%, 지역당 30~35개)**가 반경 `3.0m` 내 `_groves()` 프롭과 중첩(그중 `tall` 나무/바위 직접 관통 **131건**, 총 겹침 **299건**).
    - 랜드마크 5~6 대형 세트피스 6개/지역(총 36개) 중 **17개(47.2%)**가 반경 `3.5m` 내 `_groves()`와 중첩(`tall` 직접 관통 **10건**, 총 **32건**).
  - 시각 캡처 육안 확인: `art/review/v060_phase1_forest.png` 하단 좌(벌목마차 정면을 버섯·소나무 관통)·하단 우(폐허벽을 소나무 3그루 관통), `art/review/v060_phase1_biomes.png` 전 6패널(사막 폐허벽+수정, 묘지 영구차+소나무, 늪 폐허벽+활엽수 2그루, 설산 폐허벽+소나무 3그루, 화산 폐허벽+바위).
- **Expected**: 스토리텔링 세트피스와 외곽 랜드마크 주변에 식생·바위 배제 반경을 적용해 나무가 건물·마차·폐허를 관통하지 않아야 한다(`tasks/volume_up_060.md:28, 133`).
- **Actual**: 세트피스의 50.3%와 외곽 랜드마크의 47.2%에서 나무·바위·버섯이 구조물을 직접 관통·매몰시킨다.
- **Impact**: Phase 1 핵심 볼륨업 자산(31종 프롭·22개 세트피스/지역)의 시각 품질을 전 6지역에 걸쳐 심각하게 손상하고, 충돌체 중첩과 오클루전 디더링 시야 방해를 유발한다.
- **Suggested Fix**: `fields.gd`에 인스턴스 필드 `_setpiece_footprints: Array[Vector3]`(`Vector3(x, z, clear_radius)`)를 추가해 `_theme_setpieces()`(반경 `6.5~7.5m`), `landmarks()`의 실제 `off`(반경 `7.5~8.5m`), `outer_ruins()`를 등록하고, `_groves()`에서 `tall`·비-`tall` 모두 해당 반경 내 배치를 제외한다.
- **Re-audit Method**: `world_test.gd`에 전 6지역 `_groves()` 배치와 세트피스/랜드마크 5~6 간 최소 거리 `>= 4.5m` 단언을 추가해 통과시키고, `v060_phase1_forest.png`·`v060_phase1_biomes.png` 재캡처 육안 검수.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-DBG-001`, `p1-verifier` `#39` 캡처·코드 확인. `DBG-F053`, `XPF-F007`, `XPF-F008` 연계.

---

### [DBG-F046] `_groves()` 비-`tall` 산포 및 `_theme_setpieces()` 서브프롭의 얕은 물(414)·늪(44)·여울(18)·개울(12, 모닥불 3개 포함) 수면 위 배치

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: 수계(강·연못·개울·여울) 프롭 제외 로직 (`game/scripts/world/fields.gd:622, 683-699, 816, 837`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_groves()`가 `tall == true` 슬롯에만 비-지면 및 `blocks_crossing` 배제를 적용하고 `_cluster_clear()`가 얕은 개울·서브프롭 오프셋 지면을 검사하지 않아 총 488개의 육상 프롭(물 위 타오르는 모닥불 3개 포함)이 수면 위에 배치된다.
- **Evidence**:
  - `game/scripts/world/fields.gd:816`: `if tall and surface.kind != "ground": continue`로 `tall`만 비-지면 제외; 837행 `blocks_crossing`도 `if tall:`에만 적용.
  - `game/scripts/world/fields.gd:622, 683-699`: `_cluster_clear()`는 `clear_for_body(p, 4.5)`(깊은 물·경계만 검사)만 확인하고 얕은 물·개울 및 오프셋 서브프롭(`±3.4m`)의 지면 상태를 미검사.
  - Godot 4.7.2 전 6지역 실측:
    - `_groves()` 비-`tall`: **얕은 물(`shallow`) 414개**(R0:72, R1:77, R2:71, R3:57, R4:66, R5:71 — `prop_tree_stump` 53, `prop_boulder_moss` 45, `field_rock` 51, 슬롯 9 대형 41[묘지 석관 7·설산 얼음아치 7·화산 용암바위 6·사막 항아리 6·숲 버섯 12 등], 풀/꽃 224) + **늪(`swamp`) 44개**(R3, 그루터기 3·바위 10·갈대 4 등) + **여울(`ford`) 위 18개**(R1/R2/R5 그루터기 포함).
    - `_theme_setpieces()` 단일 프롭: **얕은 물(`stream`) 위 12개** — **물 위에 타오르는 `prop_campfire` 3개**(R1 `(-50,-119)`, R3 `(-60,-128)`, R5 `(-48,-124)`), `prop_camp_tent`(R4 `(-67,56)`), `prop_volcano_forge_ruin`(R5 `(-66,50)`), `prop_grave_crypt`(R2 `(-61,56)`), `prop_barricade`(R4 `(-58,-60)`), `prop_forest_giant_shroom`(R0 `(-66,43)`), `prop_boulder_moss`(R3 `(-68,54)`), `prop_wooden_signpost` 3개(R0/R3/R5).
  - 시각 캡처: `art/review/v060_phase1_forest.png` 우상단 사행 강 양쪽 얕은 물띠 안에 그루터기와 버섯이 떠 있음 확인.
- **Expected**: 수생 식생(늪지 갈대 등 명시적 예외)을 제외한 모든 육상 프롭과 세트피스는 `surface.kind == "ground"`에만 배치되고 여울 통행로를 침범하지 않아야 한다.
- **Actual**: 수백 개의 그루터기·석관·바위와 모닥불·천막·제련소 폐허가 얕은 강물·개울·여울 위에 배치된다.
- **Impact**: 물 위 모닥불, 강물 속 그루터기·석관 등 명백한 시각 결함 및 여울 통행로 가시성 저하.
- **Suggested Fix**: (a) `_groves()`에서 `surface.kind != "ground"`일 때 늪지 갈대(`area == 3 and variation == 9`) 외 전 슬롯을 제외하고 `blocks_crossing`을 모든 프롭에 적용(여울 포함), (b) `_cluster_clear()`에서 중심 및 반경 `4.5m` 8방위 샘플이 모두 `surface_at().kind == "ground"`인지 검사(개울 `DBG-F043` 리샘플링 수정과 연계).
- **Re-audit Method**: 전 6지역 `_theme_setpieces()` 전 프롭과 `_groves()` 육상 슬롯이 `surface_at().kind == "ground"` 및 여울 비침범임을 검증하는 회귀 단언을 `world_test.gd`에 추가하고 강가 캡처를 재검수.
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-DBG-002`, `p1-verifier` `#39` 캡처·코드 확인. `DBG-F043`, `DBG-F053`, `XPF-F007`, `XPF-F008` 연계.

---

### [DBG-F047] `_groves()` 슬롯 9·10 대형 프롭(~5,936개) 충돌체 누락 및 `biome_prop()` 90° 회전 보트·역전 얼음 아치 충돌체 결함

- **Pass**: Debug
- **Pattern**: `DBG-002` / `IMP-001`
- **Area**: 3D 프롭 물리 충돌 정합성 (`game/scripts/world/fields.gd:97-111, 501, 757-772, 859`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `_groves()` 충돌체 생성 조건이 슬롯 10을 누락하고 슬롯 9를 `with_solid=false`로 생성해 ~5,936개의 대형 프롭이 유령 통과되며, `biome_prop()` 고정 3규격 `BoxShape3D`가 늪 보트를 90° 회전시키고 얼음 아치 중앙 통로를 투명 벽으로 막는다.
- **Evidence**:
  - **A. `_groves()` 슬롯 9·10 충돌체 누락 (`fields.gd:757-772, 859`)**:
    - 859행 `if variation in [0, 1, 2, 3, 4, 8] and Layout.BOUNDS.has_point(p):`가 슬롯 `10`을 누락 → 771~772행에서 `solids`를 생성한 **설산 `conifer` 474그루**와 **화산 `basalt` 497개**의 충돌체가 폐기됨.
    - 760~770행 `biome_prop(..., with_solid = false)` 호출로 **사막 오벨리스크(485개, 높이 2.4m), 묘지 석관(500개, 1.86×2.48m), 늪 맹그로브(494개, 높이 4.0m), 숲 거대버섯(500개, 2.5×1.8m), 설산 얼음아치(493개, 폭 4.0m), 화산 용암바위(490개), 사막 항아리(529개)** 등 **~4,965개**(설산/화산 슬롯 10 포함 총 **~5,936개**) 대형 장애물 충돌체 누락.
  - **B. `biome_prop()` 고정 3규격 `BoxShape3D` vs 실측 GLB AABB 불일치 (`fields.gd:97-111, 501`, `p1-verifier` 독립 GLB AABB 재현 일치)**:
    - `prop_swamp_sunken_boat`: 실측 GLB `xz=(1.99, 3.59)`(Z 장축) vs 충돌체 `(2.80, 1.50, 1.65)`(X 장축) → **90° 회전 오배치**(Z 방향 `1.04m` 통과, X 방향 `0.58m` 투명 벽).
    - `prop_snow_ice_arch`: 실측 GLB `xz=(4.02, 1.16)`(양 기둥 `x=±1.48m`, 중앙 빈 통로) vs `fields.gd:501`(설산 랜드마크 3, `with_solid=true`) 충돌체 `(1.10, 1.30, 1.10)` → **중앙 빈 통로를 투명 벽으로 막고 양쪽 얼음 기둥(`1.46m`)은 충돌 없음**.
    - 추가 불일치: `prop_desert_obelisk`(`1.99×2.29`, 중심 `+0.29,+0.43` vs `2.40×1.20` → Z `0.98m` 돌출, X `0.49m` 투명 벽), `prop_snow_cabin_ruin`(`3.11×2.64` vs `2.40×1.20`), `prop_swamp_jetty`(`2.06×2.38` vs `2.40×1.20`), `prop_grave_chapel_ruin`(`3.46×1.32` 아치문 vs 단일 `2.40×1.20`), `prop_volcano_forge_ruin`(`3.64×1.98` vs `2.40×1.20`), `prop_grave_crypt`(`1.86×2.48` vs `1.10×1.10`).
- **Expected**: 대형 나무·석조 구조물·폐허·선박은 메시 축·크기에 맞는 충돌체를 가져야 하며, 아치 구조물은 양쪽 기둥에만 충돌체를 배치해 중앙 통로 통행이 가능해야 한다.
- **Actual**: ~5,936개 대형 프롭이 통과되고, 고체 늪 보트에는 90° 틀어진 투명 벽이, 얼음 아치에는 중앙 통로 차단 역전 충돌체가 생성된다.
- **Impact**: 동일한 설산 소나무 중 일부는 막고 일부는 통과하며, 보트 옆 투명 벽 걸림 및 아치 통로 차단으로 전투 엄폐·우회 감각이 붕괴한다.
- **Suggested Fix**: (a) `fields.gd`에 18종 바이옴 프롭별 충돌체 명세 테이블(`BIOME_COLLIDERS`, 아치형 2종 `prop_snow_ice_arch`·`prop_grave_chapel_ruin`은 좌/우 기둥 2-박스 지원)을 도입, (b) `_groves()` 859행에 슬롯 10(설산 침엽수·화산 현무암)과 대형 석조 슬롯 9(`grave_crypt`, `volcano_lava_rock`, `desert_obelisk`, `swamp_mangrove` 등)를 기존 셀 단위 `StaticBody3D` 공유 방식으로 포함(노드 증가 억제), (c) 충돌체 보강 후 `world_test.gd` 도로·스폰 비충돌을 재검증한다.
- **Re-audit Method**: GLB AABB 대비 충돌체 축·오버행 오차 검증 스크립트 및 6지역 `world_test.gd` + `world_traversal_test.gd` 통과 확인(보트·아치 통과/차단 포함).
- **Owner**: Coder
- **Notes**: `props-map-ui` `#37` `PMU-DBG-003`, `p1-verifier` `#39` GLB AABB 실측 재현. `XPF-F007`, `XPF-F008` 연계.

---

### [DBG-F048] `audit_regression_test.gd:383-384` 구 256×224m 강 좌표(`-78.9, 0.0`) 잔존으로 `DBG-F003` 회귀 테스트 무효화

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: 회귀 테스트 무결성 (`game/tests/audit_regression_test.gd:377-388`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `DBG-F003`(적 깊은물 영구 동결 방지) 회귀 테스트의 383~384행이 구 256×224m 강 좌표(`-78.9, 0.0`)를 유지해 현재 R0에서는 마른 땅(`ground`, `speed=1.0`)에서 실행되며 항상 통과(false green)한다.
- **Evidence**:
  - `game/tests/audit_regression_test.gd:383-384`:
    `swimmer.home = w.axes.to_global(Vector3(-85.0, 0.0, 0.0))`
    `swimmer.global_position = w.axes.to_global(Vector3(-78.9, 0.0, 0.0))`
  - 같은 파일 313~314행(서안 탈출)은 `river_center_x(0, 0.0)`로 갱신했으나 383~384행은 누락.
  - Godot 4.7.2 실측(`p1-verifier` 재현 일치): 현 R0 `z = 0.0` 강은 `cx = -130.25, hw = 6.75`(`[-137.0, -123.5]`)이며 `(-78.9, 0.0)`은 강에서 약 `45m` 떨어진 **`{"kind": "ground", "speed": 1.0, "walkable": true}`**.
- **Expected**: `DBG-F003` 회귀 테스트는 실제 깊은물(`kind == "deep", speed == 0.0`) 위에서 `enemy.gd:183-185`의 최소 탈출 속도(`0.55`)와 탈출 성공을 검증해야 한다.
- **Actual**: 마른 땅(`speed == 1.0`)에서 실행되어 깊은물 탈출 로직이 고장 나도 통과한다.
- **Impact**: 과거 1~3차 감사에서 고정했던 핵심 회귀(`DBG-F003`) 보호막이 무력화되었다.
- **Suggested Fix**: `audit_regression_test.gd:383-384` 좌표를 `w.Layout.river_center_x(0, 0.0)` 기반으로 수정하고 `check(w.surface_at(swimmer.global_position).kind == "deep", ...)` 사전 단언을 추가한다.
- **Re-audit Method**: `godot --headless --path game --fixed-fps 60 --script res://tests/audit_regression_test.gd` 실행 시 사전 단언(`kind == "deep"`)과 탈출 속도 단언 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-005` + `p1-verifier` `#39` diff·실측 재현). `XPF-F007` 연계.

---

### [DBG-F049] O(1) LUT(`_near_water` bit 2) 좌측 `floori()` 및 Z드리프트 누락으로 `clear_for_body(p, r)` (`1.6 < r <= 1.8`) 거짓 양성

- **Pass**: Debug
- **Pattern**: `DBG-002` / `TEST-001`
- **Area**: O(1) 공간 LUT 반경 판정 (`game/scripts/world/field_layout.gd:464-468, 487-488, 605-609`, `game/tests/terrain_query_test.gd:52`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `_near_water` bit 2 마진이 `floori()` 좌측 최대 1m 오프셋과 사행 강 Z드리프트를 충분히 포함하지 않아, `1.6 < radius <= 1.8` 구간에서 서안 깊은물 인접 좌표를 `clear_for_body == true`로 오판한다.
- **Evidence**:
  - `field_layout.gd:487-488`: `dz ∈ [-2.0, 2.0]` 기준 `x ∈ [r_min_x - 2.6, r_max_x + 2.6]`에만 bit 2 설정.
  - `field_layout.gd:605-609`: `clear_for_body()`는 `radius <= 1.8`이고 bit 2 == 0이면 즉시 `true` 반환. 셀 좌측 `x = floori(point.x)`에서 `point.x + 1.8`은 `x + 2.8m`, `point.y + 1.8`은 `z + 2.8m`에 도달하며 사행 강 기울기(`≤ 1.05m/m`)로 추가 `~0.84m` 이동 가능.
  - Godot 4.7.2 실측: `R0 (-152.01, -116.99) r=1.80`, `R0 (-152.01, -99.01) r=1.70`, `R3 (-167.01, -147.01) r=1.80`, `R5 (-148.01, -219.99) r=1.80` 모두 `clear_for_body=true` vs 9표본 해석 `false` (`p1-verifier` 독립 재현 154건, `min_r_fail = 1.75`). 현행 런타임 반경(`0.34 / 0.74 / 1.08`)은 오차 0건.
  - `terrain_query_test.gd:52`: `[0.0, 0.34, 0.75, 1.35, 3.0]`만 검사해 빠른 경로 상한 `1.8` 미검증.
- **Expected**: `clear_for_body(p, radius)` 빠른 경로(`radius <= 1.8`)가 전 범위에서 9표본 해석 판정과 100% 동치여야 한다.
- **Actual**: `1.6 < radius <= 1.8`에서 서안 깊은물 인접 좌표가 통행 가능으로 오판된다.
- **Impact**: 현재 런타임 최대 반경(`1.08m`)에서는 미발현이나 Phase 5 대형 네임드·보스·AoE에서 `1.7~1.8m` 반경 사용 시 깊은물 침범 위험.
- **Suggested Fix**: `_ensure_lut()`의 `dz` 샘플을 `[-3.0, -1.5, 0.0, 1.5, 3.0]`으로, bit 2 X 범위를 `[r_min_x - 3.6, r_max_x + 2.6]`(또는 양측 `±3.6`)으로 확장하거나 `clear_for_body` 빠른 경로 상한을 `radius <= 1.5`로 축소한다. `terrain_query_test.gd:52`에 `1.75`, `1.8` 테스트 반경을 추가한다.
- **Re-audit Method**: 6지역 서안/동안 경계 `r = 1.7, 1.75, 1.8` 포함 `terrain_query_test.gd` `0 failures` 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-002` + `p1-verifier` `#39` 독립 재현). `DBG-F041`, `DBG-F053`, `XPF-F007` 연계.

---

### [DBG-F050] 외곽 웨이포인트 스폰 배제 누락(최단 `0.88~1.20m`) 및 `SPAWN_RADIUS(39m)` 유지로 인한 `D0` 밀도 부족·오프로드 ~12% 공백

- **Pass**: Debug
- **Pattern**: `DBG-001` / `DBG-002` / `ARCH-001`
- **Area**: 512×448m 스폰 배제 반경 및 밀도 분포 (`game/scripts/world.gd:209-217`, `game/scripts/field_director.gd:10-11`, `game/scripts/world/field_layout.gd:315-330`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 스폰 후보 필터가 `layout.waypoints`를 배제하지 않아 외곽 웨이포인트 표석 링 바로 위(`0.88~1.20m`)에 몬스터가 스폰되며, 구 `SPAWN_RADIUS=39m` 유지로 `D0` 고난이도 밀도 부족과 오프로드 ~12% 무인 공백이 발생한다.
- **Evidence**:
  - `game/scripts/world.gd:209-217`: `ENTRY(10m)`, `ARENAS(10m)`, `healer(16m)`, `field_merchant(16m)`, `crossings`는 배제하나 `layout.waypoints` 배제 누락.
  - `game/scripts/world/field_layout.gd:315-330`: `wp_positions[1..2]`까지 오솔길을 연결하고 도로 변에만 `pockets` 생성.
  - Godot 4.7.2 전 6지역 실측:
    - 최단 스폰 지점: `wp_north` **`0.88~0.9m`**, `wp_west` **`1.20m`**, `wp_entry` **`6.9~7.2m`** (표석 링 반경 `1.24m` 내부 포함, `NORMAL_PURSUIT` 어려움 `9.0m` / 매우어려움+ `12.1m` 이내).
    - `field_director.gd:10-11`(`SPAWN_RADIUS = 39.0`, `RETIRE_RADIUS = 48.0`) 기준 `D0` 반경 39m 내 원시 후보 수: **R4 28개**, R0 38개, R1/R5 39개(지옥·불지옥 일반 상한 40체 미달).
    - 32m 격자 보행 구역 중 **21~24/191 지점(11.0~12.5%)**이 39m 내 후보 0개(오프로드 무인 지대), 추가 10~13지점(6%)이 16개 미만.
- **Expected**: 전투 위협 시 차단되는 현장 서비스인 웨이포인트 주변에도 최소 `10~12m`(권장 `12m` 또는 `16m`) 스폰 배제 완충을 두고, 전 7소지역과 오프로드에서 적정 스폰 밀도를 유지해야 한다.
- **Actual**: 외곽 표석 링 내부(`0.88~1.20m`)에 적이 스폰되어 텔레포트 도착·접근 시 즉시 어그로/전투 차단이 발생하며, R4 `D0` 후보 부족 및 오프로드 12% 공백이 존재한다.
- **Impact**: 외곽 웨이포인트 도착 직후 불공정 교전·이용 차단 및 고난이도 `D0`·오프로드 탐험 밀도 저하.
- **Suggested Fix**: `world.gd:209-211`에 `for wp in layout.waypoints: if p.distance_to(wp.pos) < 12.0:`(최소 `10.0m`) 배제 조건을 추가하고, `D0` 주변과 도로 간 오프로드 여백에 보조 스폰 포켓을 보강한다(또는 Phase 5 출현 개편 시 `SPAWN_RADIUS`와 통합 조정).
- **Re-audit Method**: `world_test.gd`에 6지역 × 3웨이포인트 최단 스폰 거리 `>= 10.0m`(또는 `12.0m`) 단언 추가, 전 7소지역 39m 내 비중복 스폰 가능 수 `>= 40` 확인 및 `ecology_test.gd` 통과.
- **Owner**: Coder
- **Notes**: **Common Finding** (`session-spec` `#36` `SS-DBG-002` + `world-terrain` `#38` `WT-DBG-007`). `DBG-F040` 입구 포켓 수정과 함께 스폰 분포 균형 검증 필요.

---

### [DBG-F051] 교량 램프 단일 Z단면 오차(`5.02cm`)·R4 여울 `0.82m` 언덕 오분류 및 `BridgeRail` 이름 충돌·`_index_obstacles()` 16/24 누락

- **Pass**: Debug
- **Pattern**: `DBG-002` / `ARCH-001`
- **Area**: 교량/여울 지형·충돌체·장애물 인덱싱 (`game/scripts/world/terrain.gd:436-482`, `game/scripts/world/height.gd:179-185`, `game/scripts/world.gd:405`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 교량 램프가 단일 Z단면 높이만 샘플링하고 횡단 패딩 외곽이 평탄화되지 않아 `5.02cm` 단차와 R4 여울 `0.82m` 언덕 얕은물 오분류가 발생하며, `BridgeRail` 이름 중복 및 `> 20m` 길이 필터로 24개 난간 중 16개가 `_obstacles`에서 누락된다.
- **Evidence**:
  - **(a) 교량 램프 Z단면 오차 & 여울 언덕 오분류**: `terrain.gd:436, 443, 453-454`가 판자·기둥·충돌 램프를 `z = center.y` 단일 단면으로만 샘플링하고 `height.gd:179-185`는 `crossings` `5.5m` 패딩 외곽을 평탄화하지 않음. Godot 4.7.2 실측: `1:north_bridge@(-169.8, -114.3)` 물리 `ray = 0.110m` vs `ground_at = 0.059m` (**`5.02cm` 오차**, `world_test.gd:219` `3cm` 기준 초과; 테스트는 중앙만 검사); R4 `north_bridge` 서측 끝 지반 `0.2956m`(데크 `0.22m` 초과, Z양단 차 `0.1215m`); R4 `river_ford` 서측 끝은 **`0.8187m` 마른 언덕**이나 `crossing` 사각형 내부라 `shallow (0.7x)`로 오분류.
  - **(b) `BridgeRail` 이름 충돌 & `_index_obstacles()` 탈락**: `terrain.gd:473`이 두 교량 모두 `"BridgeRail0"/"BridgeRail1"`을 부여해 두 번째 교량 난간이 `@StaticBody3D@...`으로 자동 개명됨. 또한 `world.gd:405`의 `maxf(box.size.x, box.size.z) > 20` 경계벽 제외 필터에 의해 전 6지역 24개 난간 중 **16개(`21.1~25.7m`, R0/R1/R3/R4 각 2개, R2/R5 전 4개)**가 `_obstacles`에서 제외되어 난간 육지 끝단(`3.7m`) `drop_point()` 회피 누락 가능.
- **Expected**: 교량·여울 전폭 지반이 평탄화되어 물리 램프↔`ground_at` 오차 `< 0.03m`를 유지하고, 전 난간이 고유 이름을 가지며 경계벽과 구분되어 `_obstacles`에 등록되어야 한다.
- **Actual**: 교량 가장자리 `5.02cm` 오차, R4 여울 `0.82m` 경사면 감속 오분류, 난간 이름 충돌 및 16/24 장애물 인덱스 누락이 발생한다.
- **Impact**: 교량 가장자리 미세 단차, 여울 육지 끝단 부자연스러운 감속, 난간 끝단 드롭 겹침 가능성.
- **Suggested Fix**: (1) `height.gd:179-185`에서 `crossings` 사각형 외곽까지 평탄화 포함(R4 여울·교량 경사 동시 해소), (2) `terrain.gd:453-459`에서 `center.y ± half.y` 양단 높이 개별 샘플링, (3) `terrain.gd:473`에 `crossing.id` 포함 고유 이름 부여 + 외곽 경계벽 메타(`boundary_wall`) 기반으로 `world.gd:405` 필터링 전환.
- **Re-audit Method**: 6지역 전 교량 양단(`±(half.y - 0.15)`) 레이캐스트↔`ground_at` 오차 `< 0.03m`, R4 여울 지반 평탄화, 전 4개 `BridgeRail` 고유 이름 및 `_obstacles` 인덱싱 확인.
- **Owner**: Coder
- **Notes**: `world-terrain` `#38` `WT-DBG-006`.

---

### [DBG-F052] 유기적 연못/늪 28정점 AABB(`water.rect`)가 해석 곡선(`_point_in_organic`) 외곽을 최대 `10.76cm` 절단

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 수계 폴리곤 AABB 경계 (`game/scripts/world/field_layout.gd:170-173, 410-416, 550`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 유기적 연못/늪의 선행 AABB `water.rect`가 28개 이산 정점의 최소/최대로만 계산되어 부드러운 극좌표 해석 곡선의 실제 극값을 최대 `10.76cm` 절단한다.
- **Evidence**:
  - `field_layout.gd:170-171, 550`: 28정점 `_organic_polygon()` 정점 최소/최대로 `p_rect`를 계산한 뒤 `(water.rect as Rect2).has_point(point) and _point_in_organic(water, point)`로 선행 판정.
  - 전 8개 연못/늪 3,600각도 실측: 69~340 각도 구간이 `water.rect` 밖으로 돌출 — 최대 `0:pond_east` **`0.1076m`**, `5:ash_pool` **`0.0830m`**, `3:reed_marsh` **`0.0655m`**.
- **Expected**: 선행 AABB `water.rect`는 `_point_in_organic()` 내부 영역 전체를 완전히 포함해야 한다.
- **Actual**: 극값 부근 최대 `10.8cm`의 해석 영역이 직사각형 AABB에 의해 평평하게 절단된다.
- **Impact**: 수변 극값에서 미세한 직선 절단 경계 발생(치명도는 낮으나 단순 1줄 보정으로 완전 해소 가능).
- **Suggested Fix**: `field_layout.gd:171`에서 `var p_rect := _poly_bounds(poly).grow(0.25)`(또는 이론 상한 `1.24 * Vector2(rx, ry)`)로 확장한다.
- **Re-audit Method**: 전 8개 연못/늪 경계 3,600각도 샘플에서 `water.rect.has_point(p) == true` 100% 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`world-terrain` `#38` `WT-DBG-008` + `p1-verifier` `#39`).

---

### [DBG-F053] Phase 1 신규 기능 회귀 테스트 공백 및 수정된 기존 테스트(`world_test`, `terrain_query_test`) 단언 약화

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: 회귀 테스트 커버리지 및 단언 강도 (`game/tests/world_test.gd`, `game/tests/terrain_query_test.gd`, `game/tests/world_traversal_test.gd`, `game/tests/item_expansion_test.gd`, `game/tests/expansion_030_test.gd`, `game/tests/quest_book_test.gd`, `tests/area_map.gd`, `tests/field_services_input.gd`, `tests/packaged_glyphs.gd`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: Phase 1 핵심 신규 기능(웨이포인트 E2E·보안 경계, 7소지역 드롭, v0.5.0 v4 호환, 프롭 간섭·수면·AABB, 정적 SVG 참조)에 대한 실패모드 회귀 테스트가 부재하고, 기존 `world_test`·`terrain_query_test`의 일부 단언이 완화·삭제되어 다수 Major 결함이 미검출되었다.
- **Evidence**:
  - **신규 기능 회귀 공백**:
    - 웨이포인트 E2E(`main.gd` 6m 자동 활성화·`F` 패널·전투차단·원격/사망 `waypoint_travel` 거부·이동 후 `nearby_waypoint`/액션 초기화) 테스트 **0건**(`world_test`/`world_traversal_test` 배치·접근만 존재).
    - `game/tests/item_expansion_test.gd:79`: `for district in 5:` 고정으로 신규 `district_5`/`district_6`의 `drop_weights`/`draw_design` 미검증.
    - `expansion_030_test.gd`/`quest_book_test.gd`/`session_test.gd`: 신규 `outpost`/`shrine` 보물함, `TITLES[r][4..5]` 랜드마크, `repeat_quests` `district 5..6`/`patrol 4..5`, v0.5.0 30노선 Schema v4 무손실 로드 회귀 부재.
    - `tests/area_map.gd`: 웨이포인트·7소지역·5보물함·4횡단·`800×600·150%` 범례 클리핑 미검증.
    - `tests/packaged_glyphs.gd`: `hud_shell.gd` 정적 참조 SVG(`pin.svg`) 존재성 미검증.
    - `world_test.gd`: 세트피스-`_groves()` 간섭, 비-`tall` 수면 배치, GLB AABB vs 충돌체 정합성 미검증.
  - **기존 단언 약화 (`git diff HEAD -- game/tests/ tests/`)**:
    - `terrain_query_test.gd`: `r=20.0` 및 `BOUNDS`/강 경계 epsilon 전수 스위프 삭제, `r=1.8`·횡단 전폭 `surface_at` 미검증.
    - `world_test.gd`: `check_height_grid` 양성 `is_flat()==true` 단언 삭제(대체 없음), 오차 완화(`0.005→0.05`, `0.014→0.03`, `0.023→0.035`), 도로 샘플 간격 `1m→2m`, 비-강 연못 5종/늪 2종·다중 강 스팬 미검사.
    - `world_traversal_test.gd`: 도착 임계 `0.14→0.22`, 접지 오차 `0.08→0.09` 완화.
- **Expected**: Phase 1 신규 기능의 실패모드와 기존 지형/LUT/호환성 불변식이 명시적 회귀 단언으로 고정되어야 한다(`AI_AUDIT_DOC_STANDARD.md` `TEST-001`).
- **Actual**: 스모크 수준 검증과 일부 단언 약화로 인해 `IMP-F024`, `IMP-F025`, `DBG-F041`, `DBG-F044`~`047`, `DBG-F049`, `SEC-F006`이 기존 테스트 통과 속에서 누출되었다.
- **Impact**: 후속 Phase 2~6 변경 시 동일 결함의 재발을 자동 QA가 차단하지 못한다.
- **Suggested Fix**: (1) `tests/field_services_input.gd`(또는 신규 `tests/waypoint_input.gd`)에 웨이포인트 E2E 및 원격·사망·전투 거부 회귀 추가, (2) `item_expansion_test.gd:79`를 `for district in 7:`로 확장, (3) `expansion_030_test`/`quest_book_test`에 v0.5.0 Schema v4 호환 및 신규 랜드마크/보물함/반복의뢰 추가, (4) `terrain_query_test`/`world_test`/`tests/area_map`/`tests/packaged_glyphs`에 삭제·완화 단언 복원 및 횡단 LUT·프롭 간섭·수면·AABB·SVG 참조 단언 추가.
- **Re-audit Method**: 신규·복원 회귀 테스트 전원 `0 failures` 확인 및 의도적 경계 제거 시 실패 재현 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`p1-verifier` `#39` + `session-spec` `#36` `SS-DBG-003` + `props-map-ui` `#37` + `world-terrain` `#38`). `XPF-F007` 연계.

---

### [DBG-F054] 512×448m 확장 시 MultiMesh 파편화(평균 2.41)·`Painter` 9m 셀(1,313 MI)·단일 GLB 컬링 부재·고폴리곤 바퀴·초기 빌드 1.5~2.7s 지연

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 512×448m 렌더링·물리·로딩 스케일링 (`game/scripts/world/fields.gd:32-42, 855, 874-888`, `game/scripts/world/scenery_mesh.gd:42`, `game/scripts/world/terrain.gd`, `art/blender/field_props_v060.py`, `tasks/volume_up_060.md:72-74`)
- **Severity**: `Minor`
- **Status**: `Deferred to Later Phase`
- **Summary**: 4배 면적 확장과 16슬롯×32m 셀 분할로 `MultiMeshInstance3D`가 최대 4,583개(평균 2.41 인스턴스/노드)로 파편화되고, 단일 GLB 컬링 범위가 없으며, 바퀴형 프롭이 3,872~8,320 tris로 고세분화되어 초기 빌드 1.5~2.7s 및 Phase 6 프레임 예산 압박 요인이 된다.
- **Evidence**:
  - 전 6지역 Godot 4.7.2 헤드리스 씬 통계 실측:
    - `MultiMeshInstance3D`: **3,844~4,583개/지역** (R0: 4,582개, 인스턴스 11,054개 → **평균 2.41개/노드**, 분포 `1개: 1,382 / 2~4개: 2,842 / 5~9개: 358 / 10+: 0`; 32m 셀 × 16슬롯 × 2파트[메시+접촉그림자]).
    - `MeshInstance3D`: **1,554~1,595개/지역** (`Painter` 9m 셀 1,313개 + `WalkableRidge` 255개 + `fields.gd:32-42` `_place_glb_mesh()` 단일 GLB ~74~78개 `visibility_range_end` 미설정 → 512m 전역 상시 렌더·그림자 대상).
    - 총 씬 삼각형 수: R0 **9.08M**(MM 8.65M + 단일 0.43M), R3 6.28M, R2 6.22M, R4 4.53M, R1 3.81M, R5 2.47M.
    - 고폴리곤 바퀴형 GLB(`add_wagon_wheel` 고세분화): `prop_wrecked_wagon` `8,320 tris`, `prop_forest_log_wagon` `8,000 tris`, `prop_grave_hearse_wreck` `7,888 tris`, `prop_volcano_minecart` `7,696 tris`, `prop_desert_caravan_wreck` `6,324 tris`, `prop_broken_cart` `3,872 tris` (타 프롭 `144~1,944 tris` 대비 4~20배).
    - 물리 노드: `StaticBody3D` `316~340개`, `CollisionShape3D` `1,402~2,692개`.
    - 초기 빌드 지연: 지역당 `build_ms = 1,532 ~ 2,709 ms`, 6지역 LUT 총 `1,192.9 ms`.
    - 단기 헤드리스 참고 벤치마크(`tests/field_performance.gd --benchmark-warmup=2 --benchmark-seconds=5`): 41/41 액터, 690프레임, `median=5.282ms`, `p95=19.562ms`, `p99=23.84ms` (디버그 에디터 헤드리스 참고치).
- **Expected**: 4배 면적 확장 후에도 드로우콜·배칭 효율·로딩 시간을 억제해 Phase 6 Windows 릴리스 41액터 `p95 ≤ 16.7ms` 목표(`tasks/volume_up_060.md:73`, 4차 `DBG-F036`)를 달성해야 한다.
- **Actual**: MultiMesh 과파편화, `Painter` 9m 셀 다수화, 단일 GLB 거리 컬링 부재, 바퀴형 프롭 고폴리곤, 1.5~2.7s 지역 빌드 시간이 누적되어 있다.
- **Impact**: Phase 1 즉시 차단 사유는 아니나, Phase 5(41액터 + 2페이즈·네임드 VFX) 결합 및 Phase 6 릴리스 성능 게이트(`DBG-F036`) 통과에 직접적 부담을 준다.
- **Suggested Fix**: Phase 6 성능 최적화 단계에서 (a) `_groves()` 셀 크기 `48~64m` 확대 및 접촉 그림자 전 슬롯 단일 셀 MultiMesh 통합(MultiMesh 50~70% 절감), (b) `_place_glb_mesh()` 단일 GLB에 `visibility_range_end = 72.0` + `margin = 8.0` 적용, (c) `Painter` 셀 크기 상향 검토, (d) `field_props_v060.py` 바퀴 세그먼트 최적화 및 씬 빌드 프로파일링을 수행한다.
- **Re-audit Method**: Phase 6 공식 Windows 릴리스 120초 GPU 벤치마크(`p95 ≤ 16.7ms`), 지역 빌드 시간, `MultiMeshInstance3D`/`MeshInstance3D` 노드 수 대조.
- **Owner**: Coder
- **Notes**: **Common Finding** (`p1-verifier` `#39` + `props-map-ui` `#37` `PMU-DBG-004`). 이월 추적 문서: `tasks/volume_up_060.md:72-74` (Phase 6) 및 4차 감사 `DBG-F036` 연계. `XPF-F008` 연계.

---

## 5. Pass 3: Security Findings

### [SEC-F006] `main.gd:_command("waypoint_travel")`의 서비스 근접성(`session.service_at("waypoint")`) 및 입력 타입·생존 검증 우회

- **Pass**: Security
- **Pattern**: `SEC-004`
- **Area**: 현장 서비스 실행 경계 및 명령 입력 검증 (`game/scripts/main.gd:311, 360-370`, `game/scripts/session.gd:29-36`, `game/scripts/hud.gd:209`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `session.service_at("waypoint")`가 정의한 표석 근접·생존·비전투·활성 노선 단일 경계가 UI 열기 시에만 호출되고 실제 실행 핸들러 `main.gd:_command("waypoint_travel")`에서는 우회되어, 필드 어디서나(심지어 사망 상태에서도) 원격 순간이동이 가능하다.
- **Evidence**:
  - `game/scripts/session.gd:29-36`: `service_at(id)`에 `"waypoint"`를 추가해 표석 근접성(`world.waypoint_near`), 생존(`player.hp > 0`), 비전투(`not has_field_threat()`), 활성 노선 일치를 단일 경계로 정의.
  - `game/scripts/main.gd:311` 및 `game/scripts/hud.gd:209`: 패널 열기 단계에서만 `session.service_at("waypoint")` 호출.
  - `game/scripts/main.gd:360-370`: 실행 핸들러는 `if region >= 0 and not has_field_threat():`만 검사하고 `session.service_at("waypoint")`, `args.get("id") is String` 타입 검증, `is_instance_valid(player) and player.hp > 0`, `is_instance_valid(world)` 검증을 모두 누락.
  - Godot 4.7.2 헤드리스 실측 재현: 보스 공터(`boss_point`, 표석과 ~350m 이격, `service_at("waypoint") == false`)에서 `main._command("waypoint_travel", {"id": "0:wp_entry"})` 실행 시 즉시 `wp_entry`로 순간이동(`dist_to_wp_entry = 0.0`). `player.hp = 0` 상태에서도 이동 성공.
- **Expected**: `healer`/`field_merchant`/`coach`/`cache`(`session.gd:434, 460, 578, 647`, `main.gd:343, 374`)와 동일하게 Phase 1 표석 앞 상호작용 계약(`designs.md:8`)을 UI와 독립적으로 실행 핸들러(`_command`)에서 `session.service_at("waypoint")` 및 엄격한 입력 타입(`args.get("id") is String`)으로 강제해야 한다.
- **Actual**: UI 가드에만 의존하고 실행 핸들러에서 `service_at("waypoint")`·생존·입력 타입 검증을 누락해 단일 명령 호출로 원격·사망 텔레포트가 허용된다.
- **Impact**: Phase 1 서비스 경계 계약 위반이며, Phase 2 지도 빠른 이동 도입 시 출처별 권한·전제 조건 분리가 불명확해지는 구조적 보안·무결성 결함.
- **Suggested Fix**: `main.gd:360-370`에서 `args.get("id") is String`, `session.service_at("waypoint")`, `is_instance_valid(player) and player.hp > 0`, `is_instance_valid(world)`를 필수 선행 조건으로 강제한다(Phase 2 지도 빠른 이동 도입 시 별도 명시적 액션·권한 경계로 분리).
- **Re-audit Method**: `tests/field_services_input.gd`와 동일한 방식으로 표석 외 위치(`boss_point`, `entry_point`), `hp <= 0`, 전투 중, 비문자열 `id`에서 `_command("waypoint_travel", ...)` 호출 시 위치 불변 및 거절 확인.
- **Owner**: Coder
- **Notes**: `session-spec` `#36` `SS-SEC-001`, `p1-verifier` `#39` 코드 확인. `DBG-F044`, `XPF-F006`과 동일 수정 단위.

---

### [SEC-F007] 배포 `.pck` 경계 현시점 비혼입 및 웨이포인트 UI 마크업 안전성 확인 (방어적 `*.blend` 필터·GLB/SVG 스모크 보강 권고)

- **Pass**: Security
- **Pattern**: `SEC-002` / `SEC-006` / `SEC-008` / `BUILD-001`
- **Area**: 배포 `.pck` 패키징 격리, 자산 디렉터리 위생 및 HUD 입력 표면 (`game/export_presets.cfg:8,24`, `game/assets/models/field/`, `game/scripts/hud.gd:1137-1155`, `scripts/build.py:160-173`, `tests/packaged_glyphs.gd:13-21`)
- **Severity**: `Info`
- **Status**: `Verified`
- **Summary**: 현시점 `game/` 트리 내 `.blend`/리뷰 이미지/임시파일 혼입은 0건이며 웨이포인트 UI의 마크업 주입 표면도 없음을 검증 완료했다. 다만 향후 패키징 회귀 차단을 위해 `*.blend` 방어 배제와 GLB/SVG 스모크 확장을 권고한다.
- **Evidence**:
  - `game/` 트리 전수 검사: `.blend` 0건, 리뷰 PNG 0건(전부 `art/blender/`, `art/review/` 격리); `game/assets/models/field/`는 55 GLB(기존 24 + 신규 31) / 110 PNG / 165 `.import` 외 잡파일 0건.
  - `game/export_presets.cfg:8, 24`: 양 플랫폼 `export_filter="all_resources"`, `exclude_filter="tests/*,.mcp/*"` + `game/.mcp/.gdignore` 유지.
  - `game/scripts/hud.gd:1137-1155` `_waypoint()`: `Label` 일반 텍스트만 사용(BBCode/마크업 주입 불가), 버튼 콜백은 `world.waypoint_points()` 고정 ID만 전달.
  - 예방 보강 관찰: `export_presets.cfg:8, 24`에 `*.blend,*.blend1` 방어 배제가 미등록이고, `scripts/build.py:160-173`·`tests/packaged_glyphs.gd:13-21`은 `.mcp/` 미혼입과 SVG 53종 로드만 검사할 뿐 `res://tests` 미혼입·필드 55 GLB 로드·정적 SVG 참조를 자동 검사하지 않음.
- **Expected**: 현시점 개발 파일 비혼입과 UI 마크업 안전성 유지(충족) 및 향후 패키징 자동 방어선 확보.
- **Actual**: 현시점 격리·UI 안전성 기준을 모두 충족하나, 방어적 필터(`*.blend`)와 신규 GLB 스모크 자동 검사는 미등록 상태.
- **Impact**: 현시점 차단 사유 없음(`Info` / `Verified`).
- **Suggested Fix**: Phase 6 패키징 전 `export_presets.cfg:8, 24`에 `*.blend,*.blend1` 배제를 추가하고, `tests/packaged_glyphs.gd`에 `res://tests` 미혼입 + 필드 55 GLB 로드 + `hud_shell.gd` 정적 SVG 참조 검증을 확장한다.
- **Re-audit Method**: `python scripts/build.py --target windows --smoke` 실행 후 `.pck` 내 `.blend`/`tests`/`.mcp` 부재 및 필드 GLB 55종·SVG 로드 확인.
- **Owner**: Auditor / Coder
- **Notes**: **Common Finding** (`session-spec` `#36` `SS-SEC-002` + `props-map-ui` `#37` `PMU-SEC-001`).

---

### [SEC-F008] 지형/LUT 경계·NaN 안전성 확인 (Phase 4 전 `world.gd:set_active_waypoints()` 허용 목록 필터 보강 권고)

- **Pass**: Security
- **Pattern**: `SEC-004` / `SEC-005`
- **Area**: 공간 질의 입력 경계, 저장 키 검증 및 웨이포인트 상태 주입 (`game/scripts/world/field_layout.gd:359, 365, 419-425, 525, 566-570, 588-592, 620-627`, `game/scripts/quest_book.gd:80-113`, `game/scripts/world.gd:361-386`)
- **Severity**: `Info`
- **Status**: `Verified`
- **Summary**: Phase 1 지형/LUT API의 NaN/INF/OOB 방어, 저장 키 정규 포맷 검증, `activate_waypoint()` 허용 목록 검증은 안전하게 동작함을 확인했다. Phase 4용 미호출 `set_active_waypoints()`에는 연결 전 허용 목록 필터 보강을 권고한다.
- **Evidence**:
  - `field_layout.gd:359, 365, 420, 525, 566-570, 588-592, 620-627`: `region` 범위 검사 및 `clampi(0, 5)`, `surface_at`/`walkable_at`/`entirely_walkable`의 `BOUNDS` 포함 검사(NaN/INF 시 안전 거부) + `clampi(0, LUT_W - 1)`로 배열 OOB 불가.
  - `quest_book.gd:80-113` & `field_layout.gd:419-425`: `valid_cache()`/`valid_landmark()`가 정규 포맷 일치 검증으로 비정상·교차지역 키 차단.
  - `world.gd:370-386`: `activate_waypoint(id)`는 `_layout.waypoints` 허용 목록을 검증함.
  - 예방 보강 관찰: Phase 4 세이브 복원용 미호출 `world.gd:361-368` `set_active_waypoints(ids: Array)`는 허용 목록 검증 없이 임의 문자열을 `active_waypoints`에 삽입하며 `default_active` 보존도 강제하지 않음.
- **Expected**: Phase 1 호출 경로는 비정상 입력에 안전해야 하며(충족), Phase 4 저장 복원 진입점도 `_layout.waypoints` 허용 목록 필터와 `default_active` 보존을 강제해야 한다.
- **Actual**: Phase 1 호출 경로는 안전하고 `set_active_waypoints()`는 미호출 상태이나 필터가 부재하다.
- **Impact**: 현시점 차단 사유 없음(`Info` / `Verified`).
- **Suggested Fix**: Phase 4 Save Schema v5 연결 전 `world.gd:361-368`에서 `_layout.waypoints`에 존재하는 ID만 반영하고 `default_active` 웨이포인트를 항상 활성 유지하도록 보강한다.
- **Re-audit Method**: Phase 4 저장/로드 감사 시 변조 `waypoints` 배열 로드 테스트로 비허용 ID 배제 및 `default_active` 보존 확인.
- **Owner**: Coder
- **Notes**: `world-terrain` `#38` `WT-SEC-001` (`session-spec` `#36` 저장 키 검증 확인 포함). `IMP-F032` 연계.

---

## 6. Cross-Pass Conflicts

### [XPF-F006] 웨이포인트 기능 구현 완료 및 UI 가드 vs 실행 경계 우회·텔레포트 상태 손상 충돌

- **Related Findings**: `IMP-F026`, `DBG-F044`, `SEC-F006`
- **Conflict**:
  - **Pass 1 (Implementation)**: `designs.md:8`의 중계 표석 기능, `session.gd:36`의 `service_at("waypoint")` 정의, `hud.gd:1137-1155` 패널, `main.gd:311` UI 열기 가드가 구현되어 있다(`IMP-F026`은 보조 문서 계약 미동기화 수준의 Minor).
  - **Pass 2 (Debug) & Pass 3 (Security)**: 그러나 실행 핸들러 `main.gd:360-370`은 `session.service_at("waypoint")`·입력 타입(`String`)·생존(`hp > 0`) 검증을 전혀 호출하지 않아 보스 공터(~350m 이격)나 사망 상태에서도 원격 텔레포트가 가능하고(`SEC-F006`), 이동 직후 `nearby_waypoint` stale·`player._move`/VFX 미취소·자기표석 차단 및 실패 토스트 누락(`DBG-F044`)이 동시에 발생한다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13 원칙에 따라 UI 단계 가드가 존재하는 의도된 기능이라도 실행 핸들러의 보안·상태 경계가 우회되면 `Needs Fix` / `HOLD`로 판정한다. `main.gd:360-370` 단일 실행 경계에서 `session.service_at("waypoint")`·입력 타입·생존 검증·액션/VFX 중단·`_update_service()` 즉시 재계산을 함께 강제하고, Phase 2 지도 빠른 이동 도입 시 별도 명시적 명령/권한 경계로 분리하며 보조 문서 계약(`IMP-F026`)을 동기화한다.
- **Gate Impact**: **`HOLD`** (Major 2건 `DBG-F044`, `SEC-F006` 직접 차단)
- **Required Fix Before PASS**: `main.gd:360-370`에 `args.get("id") is String`, `session.service_at("waypoint")`, `is_instance_valid(player) and player.hp > 0`, `is_instance_valid(world)`, `wp.id != nearby_waypoint` 검증 + 진행 중 `_move`/VFX 중단 + `_update_service()` 즉시 호출 + 실패 토스트 추가; 원격·사망·전투 중·비문자열 ID·이동 직후 상태 회귀 테스트 통과.

---

### [XPF-F007] 발췌 15종 테스트 통과("전체 검증 통과") 주장 vs 공식 39종 QA 실패 및 테스트 약화·false green 충돌

- **Related Findings**: `IMP-F022`, `DBG-F040`, `DBG-F041`, `DBG-F045`, `DBG-F046`, `DBG-F047`, `DBG-F048`, `DBG-F049`, `DBG-F053`
- **Conflict**:
  - **Pass 1 (Implementation)**: `tasks/volume_up_060.md:99, 104-121`은 15개 발췌 테스트(`world_test` 146,790 checks, `terrain_query_test` 19,332 checks, `audit_regression_test` 79 checks 등)의 `0 failures`를 근거로 "전체 검증 통과"를 선언했다.
  - **Pass 2 (Debug)**: 공식 `scripts/build.py` 39종 전수 실측에서는 4종(`content_030_test`, `combat_expansion_test`, `tests/mixed_groups`[실제품 회귀 `DBG-F040`], `tests/ui_030`)이 실패하고, 통과한 15종 내부에서도 구 좌표 방치(`audit_regression_test:383-384`, `DBG-F048`)·기존 단언 약화(`world_test`, `terrain_query_test`, `DBG-F053`)·신규 실패모드 미검사 때문에 `DBG-F041`(횡단 LUT 1,559건)·`DBG-F045`(세트피스 50.3% 관통)·`DBG-F046`(수면 488개 배치)·`DBG-F047`(5,936개 충돌체 누락·회전/역전 아치)·`DBG-F049`(bit 2 `r=1.7~1.8` 오판)가 모두 false green으로 은폐되었다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 9·13·`IMP-003`·`TEST-001`에 따라 발췌 15종 통과는 Phase 1 완료 또는 패키징 가능성을 입증하지 못한다. 공식 `scripts/build.py --test` 39종 전수 통과와 실제 실패모드 회귀 단언 복원을 Phase 1 필수 게이트로 적용한다.
- **Gate Impact**: **`HOLD`** (공식 빌드 QA 게이트 실패 및 다수 Pass 2 Major 결함의 false green 은폐 차단)
- **Required Fix Before PASS**: `DBG-F040` 실제품 회귀 및 미갱신 3종 테스트(`IMP-F022`) 수정, `DBG-F048` 구 강 좌표 갱신, `DBG-F041`·`DBG-F045`~`047` 수정 및 약화/누락 회귀 단언 복원(`DBG-F053`) 후 `scripts/build.py` 39/39 PASS 달성 및 `tasks/volume_up_060.md` Section 5 동기화.

---

### [XPF-F008] 31종 3D 프롭·512×448m 지형·시각 캡처 자산 완료 vs 배치·충돌·수계·지도 결함 및 성능 예산 긴장 충돌

- **Related Findings**: `IMP-F023`, `IMP-F025`, `DBG-F043`, `DBG-F045`, `DBG-F046`, `DBG-F047`, `DBG-F054`
- **Conflict**:
  - **Pass 1 (Implementation)**: 신규 31종 GLB 생성·임포트·셰이더·전 지역 배치(고아 0종)와 시각 캡처 3종 생성이 완료되어 볼륨업 자산 생산 자체는 달성되었다.
  - **Pass 2 (Debug)**: 그러나 지형 평탄화·스플라인 단일 원천 누락(`IMP-F023` 링 침하/부유, `DBG-F043` 개울 4.17~4.68m 이탈), 프롭 배치·충돌 결함(`DBG-F045` 세트피스 50.3% 관통, `DBG-F046` 수면 488개 배치, `DBG-F047` 5,936개 충돌체 누락·90° 회전/역전 아치), 지도 은폐(`IMP-F025`)가 런타임 품질을 저해한다. 동시에 `DBG-F047` 충돌체 추가는 `DBG-F054`(MultiMesh 4,582개 파편화·물리 노드 증가·Phase 6 `p95 ≤ 16.7ms` 목표)와 자원 예산 긴장 관계에 있다.
- **Resolution**: 자산 존재·로드 성공과 런타임 지형·물리·시각 정합성을 분리 판정한다. Phase 1 통과를 위해 정확성 차단 Major 6건(`IMP-F023`, `IMP-F025`, `DBG-F043`, `DBG-F045`~`047`)을 우선 수리하되, `DBG-F047` 충돌체 추가 시 개별 `StaticBody3D`를 늘리지 않고 기존 셀 단위 `StaticBody3D`에 `CollisionShape3D`를 합쳐 물리 노드 부담을 억제하며, `DBG-F054`의 대규모 MultiMesh 셀 통합·바퀴 폴리곤 최적화는 Phase 6 성능 게이트로 이월 추적한다.
- **Gate Impact**: **`HOLD`** (Major 6건 `IMP-F023`, `IMP-F025`, `DBG-F043`, `DBG-F045`, `DBG-F046`, `DBG-F047` 해결 필수; `DBG-F054`는 Phase 6 이월)
- **Required Fix Before PASS**: 웨이포인트 평탄화(`IMP-F023`), 지도 마커/범례 정리(`IMP-F025`), 개울 Catmull-Rom 조밀 리샘플링 단일 원천화(`DBG-F043`), `_setpiece_footprints` 기반 `_groves()` 배제(`DBG-F045`), 비-지면·여울 육상 프롭 배제(`DBG-F046`), `BIOME_COLLIDERS` 테이블 및 슬롯 9·10 셀 공유 충돌체 보강(`DBG-F047`) 완료 후 테스트 및 시각 캡처 3종 재검수.

---

## 7. Required Fixes Before PASS

Phase 1 `HOLD` 해제를 위해 **14개 Major 차단 항목 전원 수정**과 연계 테스트·문서 동기화가 필수입니다. 수정 간 의존성과 충돌을 줄이기 위해 우선순위·모듈별로 정리했습니다.

### 7.1 Major 차단 항목 수정 매트릭스 (14건)

| 우선순위 | Finding ID | Pass | 수정 대상 모듈 | 핵심 수정 내용 |
| :---: | --- | --- | --- | --- |
| **P0** | `SEC-F006` | Security | `game/scripts/main.gd:360-370` | `waypoint_travel`에 `args.get("id") is String`, `session.service_at("waypoint")`, `player.hp > 0`, `is_instance_valid(world)` 강제 |
| **P0** | `DBG-F044` | Debug | `game/scripts/main.gd:212-216, 301-315, 360-370` | 이동 전 자기표석 차단·실패 토스트, 이동 시 진행 중 `_move`/VFX 중단 + `_update_service()` 즉시 호출, `interact` 시 6m 내 즉시 활성화 |
| **P0** | `DBG-F041` | Debug | `game/scripts/world/field_layout.gd:464-486` | `_ensure_lut()` bit 1에 모든 `crossings` `Rect2.grow(1.5)` 명시 마킹 및 강 좌측 마진 `r_min_x - 6.5` 확대 (`DBG-F049` bit 2·`DBG-F052` AABB `.grow(0.25)` 동시 수정 권장) |
| **P0** | `DBG-F042` | Debug | `game/scripts/world.gd:100-115` | `_escape_clearance()` `on_crossing == true` 분기에 여울 Z경계 침범 연속 페널티(`-pen_z * 10.0`) 추가 |
| **P0** | `DBG-F040` | Debug | `game/scripts/world/field_layout.gd:318-330`, `game/scripts/world.gd:209-217` | 입구 첫 포켓 고립 해소(치유사 16m·`ENTRY` 10m 배제 밖 배치 또는 반경 5m 내 다중 후보 확보)로 6지역 `tests/mixed_groups.gd` `<= 5.0m` 복구 (`DBG-F050` 웨이포인트 10~12m 스폰 배제 동시 반영 권장) |
| **P1** | `DBG-F043` | Debug | `game/scripts/world/field_layout.gd:332-348, 553-557`, `terrain.gd`, `fields.gd` | `stream` 급굴곡 정리 및 Catmull-Rom 조밀 리샘플링(3~4m) 저장으로 시각 리본·`_surface_analytic`·`_stream_bounds`·`area_map` 단일 원천 통일 |
| **P1** | `IMP-F023` | Impl | `game/scripts/world/field_layout.gd`, `game/scripts/world/height.gd:178-186` | 정적 `waypoint_positions(region)` 추출 및 `height.gd` 외곽 웨이포인트 12곳 평탄화(`smoothstep`) 추가 (`DBG-F051` 교량/여울 외곽 평탄화 동시 반영 권장) |
| **P1** | `DBG-F045` | Debug | `game/scripts/world/fields.gd:438, 653, 891-894, 937-938` | `_setpiece_footprints`에 `_theme_setpieces()`(`6.5~7.5m`)·`landmarks()` `off`(`7.5~8.5m`)·`outer_ruins()` 등록 후 `_groves()` 전면 회피 |
| **P1** | `DBG-F046` | Debug | `game/scripts/world/fields.gd:622, 683-699, 816, 837` | `_groves()` 비-지면 제외(늪 갈대 예외) 및 `blocks_crossing`을 비-`tall` 포함 전 슬롯 적용; `_cluster_clear()`에 4.5m 8방위 `"ground"` 검사 추가 |
| **P1** | `DBG-F047` | Debug | `game/scripts/world/fields.gd:97-111, 501, 757-772, 859` | 18종 `BIOME_COLLIDERS` 테이블 도입(보트 축 정합, 얼음아치·예배당아치 2-기둥 박스), `_groves()` 슬롯 10 및 대형 슬롯 9 셀 공유 충돌체 포함 |
| **P2** | `IMP-F024` | Impl | `game/assets/ui/glyphs/pin.svg`, `game/scripts/hud_shell.gd:11-12, 106-107` | `pin.svg` 생성·임포트(또는 유효 SVG 매핑)로 웨이포인트 패널 `MenuCrest`·`NavContext` 아이콘 복구 |
| **P2** | `IMP-F025` | Impl | `game/scripts/area_map.gd:169-178, 243-262, 320-369`, `game/data/hud_ko.tres:55` | `cache_grotto`·웨이포인트·소지역 라벨 그리기 순서/오프셋 분리, 웨이포인트 전용 마커 및 `_legend()`/`map_surface_hint` 추가 (`IMP-F028` 800×600·150% 범례 폭 축소 동시 반영 권장) |
| **P2** | `DBG-F048` | Debug | `game/tests/audit_regression_test.gd:383-384` | 구 강 좌표 `(-78.9, 0.0)`을 `Layout.river_center_x(0, 0.0)` 기반으로 수정하고 `kind == "deep"` 사전 단언 추가 |
| **P2** | `IMP-F022` | Impl | `game/tests/content_030_test.gd`, `combat_expansion_test.gd`, `tests/ui_030.gd`, `tasks/volume_up_060.md` | 미갱신 3종 테스트를 512×448m·7소지역·5보물함·곡선 수계 동적 좌표로 갱신, 공식 QA 39/39 PASS 달성 후 `tasks/volume_up_060.md` Section 5 동기화 |

### 7.2 수정 모듈별 상세 체크리스트 (Major 14건 + 연계 테스트 · 문서)

- **모듈 A · 웨이포인트 명령 및 상태 경계 (`game/scripts/main.gd`, `game/scripts/hud_art.gd`, `game/data/hud_ko.tres`)**
  - [ ] **[P0 Major · `SEC-F006`]** `main.gd:360-370` `waypoint_travel`에 `args.get("id") is String`, `session.service_at("waypoint")`, `is_instance_valid(player) and player.hp > 0`, `is_instance_valid(world)` 선행 강제.
  - [ ] **[P0 Major · `DBG-F044`]** `wp.id == nearby_waypoint` 자기표석 차단, 실패 사유 토스트, 이동 시 진행 중 `player._move`/VFX 중단 및 `_update_service()` 즉시 실행, `interact` 시 6m 내 즉시 활성화 보강.
  - [ ] **[연계 Minor · `IMP-F030`]** `hud_art.gd:62-63`·`main.gd:312` 웨이포인트 전투 차단 문구를 `"전투 종료 후 이용"` 전용 키로 분기.
- **모듈 B · 레이아웃 · O(1) LUT · 스폰 · 탈출 이동 (`game/scripts/world/field_layout.gd`, `game/scripts/world.gd`)**
  - [ ] **[P0 Major · `DBG-F041`]** `field_layout.gd:_ensure_lut()` bit 1에 전 `crossings` `Rect2.grow(1.5)` 마킹 및 강 좌측 마진 `r_min_x - 6.5` 확대.
  - [ ] **[P0 Major · `DBG-F042`]** `world.gd:_escape_clearance()` `on_crossing == true` 분기에 여울 Z경계 침범 연속 페널티(`-pen_z * 10.0`) 추가.
  - [ ] **[P0 Major · `DBG-F040`]** 입구 첫 스폰 포켓 고립 해소(반경 5m 내 다중 유효 후보 확보)로 전 6지역 `tests/mixed_groups.gd` `<= 5.0m` 복구.
  - [ ] **[P1 Major · `DBG-F043`]** `field_layout.gd` 개울(`stream`) 급굴곡 제어점 정리 및 Catmull-Rom 조밀 리샘플링(`3~4m`) 단일 원천 저장.
  - [ ] **[연계 Minor · `DBG-F049`, `DBG-F050`, `DBG-F052`, `IMP-F029`]** bit 2 X/Z 마진 확장(`DBG-F049`), `world.gd:209-211` 웨이포인트 `10~12m` 스폰 배제 및 `D0`/오프로드 보강(`DBG-F050`), 연못 AABB `.grow(0.25)`(`DBG-F052`), `3:temple_marsh` 주도로 침수 기획 확정 후 반영(`IMP-F029`).
- **모듈 C · 지형 평탄화 · 교량 · 프롭 배치 및 충돌 (`game/scripts/world/height.gd`, `terrain.gd`, `fields.gd`)**
  - [ ] **[P1 Major · `IMP-F023`]** `field_layout.gd` 정적 `waypoint_positions(region)` 추출 및 `height.gd:178-186` 외곽 웨이포인트 12곳 평탄화 추가(또는 문서 수정 + 경사 정렬).
  - [ ] **[P1 Major · `DBG-F045`]** `fields.gd`에 `_setpiece_footprints`를 도입해 `_theme_setpieces()`(`6.5~7.5m`), `landmarks()` `off`(`7.5~8.5m`), `outer_ruins()`를 등록하고 `_groves()` 전면 회피.
  - [ ] **[P1 Major · `DBG-F046`]** `_groves()` 비-지면 제외(늪 갈대 예외) 및 `blocks_crossing`을 전 슬롯에 적용; `_cluster_clear()`에 4.5m 8방위 `"ground"` 검사 추가.
  - [ ] **[P1 Major · `DBG-F047`]** 18종 `BIOME_COLLIDERS` 테이블 도입(보트 축 정합, 얼음아치·예배당아치 2-기둥 박스) 및 `_groves()` 슬롯 10·대형 슬롯 9 충돌체를 셀 공유 `StaticBody3D`로 추가.
  - [ ] **[연계 Minor · `DBG-F051`, `IMP-F030`]** `height.gd` 교량/여울 패딩 외곽 평탄화·`terrain.gd` 양단 높이 샘플링·`BridgeRail` 고유 이름 + `boundary_wall` 메타(`DBG-F051`), 입구 표지판 일원화 및 화산 광차 대비 보강(`IMP-F030`).
- **모듈 D · UI 아이콘 · 지역 지도 · i18n (`game/assets/ui/glyphs/`, `hud_shell.gd`, `area_map.gd`, `game/data/`)**
  - [ ] **[P2 Major · `IMP-F024`]** `game/assets/ui/glyphs/pin.svg` 추가·임포트(또는 유효 SVG 매핑)로 웨이포인트 `MenuCrest`·`NavContext` 아이콘 공백 복구.
  - [ ] **[P2 Major · `IMP-F025`]** `area_map.gd` 보물함(`cache_grotto`)·웨이포인트·소지역 라벨 그리기 순서/오프셋 분리, 웨이포인트 전용 마커 및 `_legend()`/`map_surface_hint` 안내 추가.
  - [ ] **[연계 Minor · `IMP-F028`, `IMP-F027`]** `area_map.gd:330` `800×600·150%` 범례 폭 동적 폰트 축소(`IMP-F028`), `quests_ko.tres:13` 5종 보물함 문구 동기화(`IMP-F027`).
- **모듈 E · 공식 QA 테스트 · 회귀 복원 · 문서 동기화 (`game/tests/`, `tests/`, `tasks/volume_up_060.md`, 기준 문서)**
  - [ ] **[P2 Major · `DBG-F048`]** `game/tests/audit_regression_test.gd:383-384` 구 강 좌표(`-78.9, 0.0`)를 `Layout.river_center_x(0, 0.0)` 기반으로 갱신하고 `kind == "deep"` 사전 단언 추가.
  - [ ] **[P2 Major · `IMP-F022`]** `content_030_test.gd:10,29`, `combat_expansion_test.gd:108-130`, `tests/ui_030.gd:158-159`를 512×448m·7소지역·5보물함·곡선 수계 동적 좌표로 갱신 후 `python scripts/build.py --test` 39/39 PASS 달성 및 `tasks/volume_up_060.md` Section 5 동기화.
  - [ ] **[연계 Minor · `DBG-F053`, `IMP-F026`, `IMP-F027`, `IMP-F031`]** 웨이포인트 E2E/경계·7소지역 드롭·v0.5.0 v4 호환·프롭 간섭/수면/AABB·정적 SVG 참조 회귀 추가 및 약화 단언 복원(`DBG-F053`), `tasks/volume_up_060.md:24-25, 132`·`IMPLEMENTATION_SUMMARY.md`·`DESIGN_DECISIONS.md`·`BUILD_GUIDE.md`·`spec.md:159` 동기화(`IMP-F026`, `IMP-F027`, `IMP-F031`).

---

## 8. Accepted Risks

### 8.1 Phase 1 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 설명·영향 범위·승인 소유자·만료 조건·재검토 조건이 부여된 신규 `Accepted Risk`는 **0건**입니다.
- 차단 Major 14건은 모두 `Needs Fix`로 유지하며, 위험 수용 처리로 우회하지 않습니다.

### 8.2 구분 안내: `Deferred to Later Phase` 이월 추적 항목 (Accepted Risk 아님)

아래 항목은 위험 수용(`Accepted Risk`)이 아니라 후속 Phase의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** 항목입니다.

| Finding ID | 심각도 | 이월 대상 Phase | 추적 근거 문서 | 이월 사유 및 검증 조건 |
| --- | :---: | :---: | --- | --- |
| `IMP-F031` | Minor | Phase 2~3 | `tasks/volume_up_060.md:131-132` | 비산림 바이옴 슬롯 5(그루터기)·슬롯 7(녹색 이끼 바위) 테마 분기 폴리시 (문서 132행에 슬롯 7 추기 필요) |
| `IMP-F032` | Info | Phase 4 | `tasks/volume_up_060.md:54-62, 87` | Phase 4 Save Schema v5 `waypoints` 영구 저장 연결용 미호출 `set_active_waypoints()` 및 비영속성 안내 (`SEC-F008` 허용 목록 필터 보강 동반) |
| `DBG-F054` | Minor | Phase 6 | `tasks/volume_up_060.md:72-74` | 512×448m MultiMesh 파편화(4,582개)·`Painter` 9m 셀·단일 GLB 컬링·고폴리곤 바퀴·초기 빌드 1.5~2.7s 최적화 |
| `DBG-F036` *(4차 이월)* | Major *(4차)* | Phase 6 | `docs/audit/audit_report_4.md`, `audit_4_remediation.md`, `tasks/volume_up_060.md:73` | 공식 Windows 릴리스 지옥 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(4차 시정 `18.410ms` HOLD; v0.6.0 최종 릴리스 전 Phase 6에서 공식 재측정 필수) |

> 참고: 직전 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 밸런스 관찰(`IMP-F010`)은 `docs/audit/audit_report_4.md` 원문 추적 상태를 그대로 유지합니다.

---

## 9. Needs Spec Clarification

### 9.1 공식 `Needs Spec Clarification` 항목 (1건)

#### [IMP-F029] Region 3(물안개 늪) `3:temple_marsh`의 동부 외곽 주도로(`route 5`) 침수·차단 의도 확인
- **질문**: `game/scripts/world/field_layout.gd:66, 234-238`에서 `3:temple_marsh`(`center=(164, -142)`, `rx=19, ry=13`)가 tier 0 주도로 `route 5`(`(183.4, -124) → (114, -162)`) 중앙을 덮어 도로가 시각적으로 단절되고 `0.6x` 늪 감속이 발생합니다. 이는 (A) 좌표 중첩으로 수정해야 할 배치 오류인지, (B) 물안개 늪 지역 특성을 드러내기 위한 의도된 주도로 침수 연출인지 기획 확정이 필요합니다.
- **선택지 및 후속 조치**:
  - **선택지 A (주도로 비침수 유지, 타 5지역·타 7개 연못과 일관)**: `field_layout.gd:66`의 `3:temple_marsh` 중심을 도로 밖(예: `(150, -162)` 또는 `(180, -158)`)으로 이동하고 `world_test.gd`에 주도로↔비-강 수면 비겹침 검증 추가.
  - **선택지 B (늪지 연출 허용)**: `tasks/volume_up_060.md` 및 `designs.md`에 Region 3 `route 5` 의도적 침수 예외를 명시하고, Phase 2 카르토그래피 지도에서 침수 도로가 자연스럽게 표현되도록 반영.

### 9.2 착수 전 정책 확인 참고 (Status: `Needs Fix` 유지)

- **`IMP-F023` (외곽 웨이포인트 평탄화 vs 경사면 허용)**: 현재 `tasks/volume_up_060.md:25`가 **"입구·아레나·웨이포인트·수변 평탄화"**를 명시하고 있어 `Needs Fix`로 판정했습니다. 기본 권장 방향은 문서 사양대로 `height.gd:178-186`에 3개 웨이포인트 평탄화를 추가하는 것이나, 만약 지형 기복감을 위해 외곽 웨이포인트 경사면 배치를 의도적으로 유지하려 한다면 착수 전 `tasks/volume_up_060.md:25` 문구를 수정하고 `fields.gd:565-579`의 링 메시가 지형 경사 법선에 맞춰 기울어지도록(매몰/부유 `0m`) 변경해야 합니다.

---

## 10. Re-audit Checklist

`AI_AUDIT_DOC_STANDARD.md` Section 16에 따라 수정 범위와 연결된 모든 Pass를 재감사합니다.

### 10.1 Finding ID별 재감사 매핑 및 통과 조건

| Finding ID | 재감사 Pass | 실행 명령 / 검증 수단 | 정량적 통과 조건 |
| --- | --- | --- | --- |
| `IMP-F022` | Pass 1, Pass 2 | `python scripts/build.py --test` | 등록 QA 38종 + `tests/benchmark_cancel.gd` = **39/39 PASS (`0 failures`, `ERROR` 0건)**; `tasks/volume_up_060.md` Section 5 동기화 |
| `IMP-F023` | Pass 1, Pass 2 | `world_test.gd` + 6지역 웨이포인트 고도 프로브 | 6지역 × 3웨이포인트(18곳) `wp.pos`, `wp.pos ± (1.24, 1.24)`, 표석 좌표 고도차 `< 0.02m` (또는 문서 수정 + 경사 정렬 시 매몰/부유 `0m`) |
| `IMP-F024` | Pass 1, Pass 2 | `tests/packaged_glyphs.gd` + HUD `waypoint` 패널 프로브 | `ResourceLoader.exists("res://assets/ui/glyphs/pin.svg") == true`, `MenuCrest.texture != null`, `NavContext` 아이콘 `texture != null` |
| `IMP-F025` | Pass 1, Pass 2 | `tests/area_map.gd --capture` + 6지역 좌표 겹침 검사 | 5보물함·7랜드마크·7소지역 라벨·3웨이포인트 비은폐·비겹침, `_legend()`/`map_surface_hint` 웨이포인트 표기 확인 |
| `DBG-F040` | Pass 2 | `godot --headless --path game --fixed-fps 60 --script ../tests/mixed_groups.gd` | 6지역 12/12 pairs 파트너 거리 `<= 5.0m`, `0 failures` |
| `DBG-F041` | Pass 2 | `terrain_query_test.gd` + 24횡단 `0.5m` 격자 프로브 | 6지역 24개 횡단 전폭 `surface_at == _surface_analytic` 불일치 **`0건`** |
| `DBG-F042` | Pass 2 | `audit_regression_test.gd` (여울 Z경계 회귀 추가) | 6지역 12여울 × `dz ∈ {0.05, 0.15, 0.25}` 36/36 케이스 60Hz 탈출 스텝 길이 `> 0.04m` |
| `DBG-F043` | Pass 2 | `world_test.gd` + 6지역 개울 리본 중심선 프로브 | `terrain.ribbon(stream)` 중심 샘플 전원 `surface_at.kind in ["shallow", "bridge"]`, 시각↔논리 이탈 `< 0.25m` |
| `DBG-F044` | Pass 2, Pass 3 | `tests/field_services_input.gd` (또는 `tests/waypoint_input.gd`) | 이동 직후 `nearby_waypoint == target_id`, `player._move == ""`, `hp <= 0`/전투 중/미발견/자기표석 거부 및 토스트 출력, 급접근 `F` 활성 일치 |
| `DBG-F045` | Pass 2 | `world_test.gd` + `v060_phase1_forest.png`/`biomes.png` 재캡처 | 전 6지역 `_groves()`↔`_theme_setpieces()`/`landmarks()` 5~6 최소 거리 `>= 4.5m`(중첩 0건), 재캡처 육안 관통 0건 |
| `DBG-F046` | Pass 2 | `world_test.gd` + `v060_phase1_forest.png` 재캡처 | `_theme_setpieces()` 전 프롭 및 `_groves()` 육상 슬롯(늪 갈대 제외) 100% `surface.kind == "ground"` 및 여울 비침범, 물 위 모닥불 0건 |
| `DBG-F047` | Pass 2 | GLB AABB 대조 스크립트 + `world_test.gd` + `world_traversal_test.gd` | 슬롯 10 및 대형 슬롯 9 충돌체 생성(셀 공유), 보트 축 오차 0, 얼음·예배당 아치 2-기둥 충돌(중앙 통로 통과 가능), 도로·스폰 비충돌 유지 |
| `DBG-F048` | Pass 2 | `godot --headless --path game --fixed-fps 60 --script res://tests/audit_regression_test.gd` | `383-384`행 `surface_at(swimmer.global_position).kind == "deep"` 사전 단언 및 탈출 속도 단언 통과 |
| `SEC-F006` | Pass 3, Pass 2 | `tests/field_services_input.gd` (또는 `tests/waypoint_input.gd`) | 표석 외 위치(`boss_point`, `entry_point`), `hp <= 0`, 전투 중, 비문자열 `id`에서 `_command("waypoint_travel", ...)` 호출 시 위치 불변(`0 failures`) |
| `IMP-F026`~`030`, `DBG-F049`~`053` | Pass 1, Pass 2 | 문서 대조 + `terrain_query_test`/`world_test`/`item_expansion_test`/`area_map` | `r=1.75, 1.8` bit 2 오차 0건, 웨이포인트 최단 스폰 `>= 10m`, 교량 양단 레이 오차 `< 0.03m`, `BridgeRail` 24/24 인덱싱, 연못 AABB 돌출 0건, `800×600·150%` 범례 폭 `<= text_w`, `IMP-F029` 기획 확정, 문서 동기화 완료 |

### 10.2 재감사 체크박스

- [ ] **P0 보안·이동·스폰**: `SEC-F006`, `DBG-F044`, `DBG-F041`, `DBG-F042`, `DBG-F040` 수정 및 회귀 테스트 통과
- [ ] **P1 수계·지형·프롭·충돌**: `DBG-F043`, `IMP-F023`, `DBG-F045`, `DBG-F046`, `DBG-F047` 수정 및 `world_test`/`world_traversal_test` 통과
- [ ] **P2 UI·지도·QA·회귀**: `IMP-F024`, `IMP-F025`, `DBG-F048`, `IMP-F022` 수정 및 공식 QA **39/39 PASS** 달성
- [ ] **연계 Minor·회귀 복원**: `DBG-F049`~`053`, `IMP-F026`~`028`, `IMP-F030` 정리 및 `IMP-F029` 기획 확정 반영
- [ ] **시각 캡처 재검수**: `art/review/v060_phase1_forest.png`, `v060_phase1_biomes.png`, `v060_phase1_map_forest.png` 재캡처 후 관통·수면 배치·지도 은폐/범례 해소 육안 확인
- [ ] **이월 목록 정비**: `IMP-F031`(슬롯 7 추기), `IMP-F032`/`SEC-F008`(Phase 4), `DBG-F054`/`DBG-F036`/`SEC-F007`(Phase 6) 추적 상태 유지 확인

---

## 11. Final Decision

### Final Decision: **`HOLD`**

#### Decision Rationale
- v0.6.0 Phase 1 작업본은 총 **29건의 개별 발견** 중 **Critical 0건, Major 14건**(Pass 1: 4, Pass 2: 9, Pass 3: 1), **Minor 12건**, **Info 3건**과 **Cross-Pass Conflicts 3건**(`XPF-F006`~`008`)을 포함하고 있습니다.
- `scripts/build.py` 공식 QA 39종 실측에서 4종이 실패(`tests/mixed_groups.gd` 실제품 회귀 1종 + 미갱신 테스트 3종)했으며, Pass 3 보안 경계(`SEC-F006` 원격·사망 텔레포트 우회)와 Pass 2 핵심 지형·물리·프롭 정합성 결함(`DBG-F040`~`048`)이 Phase 1 완료 게이트를 직접 차단합니다(`AI_AUDIT_DOC_STANDARD.md` Section 9·13).

#### Repeated Failure Diagnosis (`AI_AUDIT_DOC_STANDARD.md` Section 17): **`Continue`**
- **판단 근거**: Phase 1의 핵심 기반 아키텍처 — `512×448m` 좌표계, `CELL_SIZE=2.0` 지형·충돌 삼각형 일치, O(1) LUT 기본 구조(약 62배 가속), 외곽 스커트·원경 36산·1024² 도로 마스크, 신규 31종 3D 프롭 GLB·ORM AO·셰이더·i18n 무결성, Save Schema v4 보존 및 v0.5.0 30노선 무손실 호환, `game/` 내 `.blend`/리뷰 비혼입 — 은 모두 건전하게 검증되었습니다.
- 차단 Major 14건은 구조적 재설계(`Rewrite Module` / `Split Phase`)가 필요한 결함이 아니라, 명확한 파일·줄번호와 수정 방향이 확정된 국소적 경계·배치·충돌·테스트 보강 항목이므로 **`Continue`** 전략으로 일괄 시정 후 재감사하는 것이 가장 효율적입니다.

#### Remaining Risks (Phase 1 PASS 이후에도 지속 추적할 리스크)
1. **성능 예산 누적 (`DBG-F054` + 4차 `DBG-F036`)**: 512×448m 확장으로 MultiMesh 파편화(최대 4,583개/평균 2.41)·초기 빌드 1.5~2.7s·단기 헤드리스 `p95=19.562ms`가 관측되었으므로, Phase 5 전투 확장과 결합 전후로 Phase 6 공식 Windows 릴리스 120초 GPU 벤치마크(`p95 ≤ 16.7ms`)에서 반드시 최적화·검증해야 합니다.
2. **Phase 4 저장 스키마 승격 경계 (`IMP-F032` + `SEC-F008`)**: Save Schema v5 도입 시 `world.set_active_waypoints()`에 허용 목록 검증 및 `default_active` 보존을 누락하면 손상·변조 세이브 주입 위험이 생깁니다.
3. **보물함 보상 밸런스 (`IMP-F027` Notes)**: 지역당 보물함이 3→5개로 증가함에 따른 코인·보스급 보너스 수급 증가(+67%)는 Phase 6 종합 밸런스 검증 대상입니다.
4. **방어적 패키징 스모크 (`SEC-F007`)**: Phase 6 릴리스 패키징 전 `*.blend,*.blend1` 배제 및 `.pck` 내 55종 GLB·정적 SVG 참조 자동 검증 확장을 권장합니다.

#### Re-audit Conditions for `PASS`
1. **14개 Major 차단 항목 전원 수정 완료** (`IMP-F022`~`025`, `DBG-F040`~`048`, `SEC-F006`) 및 `XPF-F006`~`008` 해소.
2. **`scripts/build.py` 공식 QA 39/39 PASS** (`0 failures`, 엔진 `ERROR` 0건) + 복원·신규 회귀 단언 통과.
3. **`IMP-F029` 기획 확정** 및 결정에 따른 코드 또는 문서 반영.
4. **시각 캡처 3종 재검수 완료** (`art/review/v060_phase1_forest.png`, `v060_phase1_biomes.png`, `v060_phase1_map_forest.png`).
5. **문서 동기화**: `tasks/volume_up_060.md` Section 5(39종 전체 결과 반영)·Section 2(강/램프 설명)·이월 메모(슬롯 7) 및 `IMPLEMENTATION_SUMMARY.md`/`DESIGN_DECISIONS.md` 현행화.

---

## 12. Coder Handoff

이번 Phase 1 구현에서는 512×448m 확장, 31종 3D 프롭 GLB 제작·임포트·셰이더 바인딩, O(1) LUT 가속, Save Schema v4 무손실 호환, i18n 및 `.blend` 격리 등 핵심 골격이 탄탄하게 갖춰졌습니다. 본 보고서는 그 기반 위에서 Phase 2로 넘어가기 전에 정렬해야 할 실행 경계·지형/수계 동치성·프롭 배치/충돌·공식 QA 4종을 증거 기반으로 정리한 협력적 인계 자료입니다.

각 항목은 무조건적인 지시문이 아니라 검증 근거이므로, 실제 코드와 `spec.md`·`designs.md`·`tasks/volume_up_060.md`를 직접 대조해 확인한 뒤 우선순위(`P0 → P1 → P2`) 순으로 수정하고 `Section 10` 재감사 기준을 실행해 결과를 기록해 주세요. 특히 `IMP-F029`(Region 3 주도로 침수 의도)와 `IMP-F023`(외곽 웨이포인트 평탄화 vs 경사 정렬)은 구현 의도가 문서와 다를 경우 문서를 먼저 갱신한 뒤 코드를 정렬해 주시기 바랍니다.

```text
docs/audit/audit_report_5.md의 최신 v0.6.0 Phase 1 감사 결과를 읽으세요.
각 Finding을 관련 프로젝트 문서(tasks/volume_up_060.md, spec.md, designs.md, IMPLEMENTATION_SUMMARY.md, DESIGN_DECISIONS.md)와 실제 코드에 대조해 확인한 뒤 필요한 수정을 진행하세요.

우선순위는 다음과 같습니다:
1. P0 (보안·상태·이동·스폰): SEC-F006 + DBG-F044(main.gd:_command("waypoint_travel")의 service_at("waypoint")·타입·생존·액션 중단·_update_service() 즉시 호출), DBG-F041(field_layout.gd LUT bit 1 횡단 마진 + DBG-F049/DBG-F052 병행), DBG-F042(world.gd 여울 Z경계 연속 탈출 기울기), DBG-F040(입구 첫 포켓 고립 해소로 tests/mixed_groups.gd 6/6 복구 + DBG-F050 웨이포인트 스폰 배제).
2. P1 (수계·지형·프롭·충돌): DBG-F043(stream Catmull-Rom 조밀 리샘플링 단일 원천화), IMP-F023(height.gd 외곽 웨이포인트 12곳 평탄화 + DBG-F051 교량/여울 보정), DBG-F045(_groves()의 세트피스/LM 5~6 회피), DBG-F046(비-지면·여울 육상 프롭 및 물 위 모닥불 배제), DBG-F047(BIOME_COLLIDERS 축/아치 2-기둥 정합 및 슬롯 9·10 셀 공유 충돌체 보강).
3. P2 (UI·지도·QA·회귀·문서): IMP-F024(pin.svg 추가 및 정적 참조 검증), IMP-F025 + IMP-F028(area_map.gd 마커/라벨 분리·웨이포인트 범례·800x600 150% 폭 조정), DBG-F048(audit_regression_test.gd:383-384 실강 좌표 갱신), IMP-F022 + DBG-F053(미갱신 3종 테스트 갱신 및 회귀 단언 복원), IMP-F026/027/030 문서·문구 동기화.

계약이나 기획 판단이 필요한 항목(IMP-F029 Region 3 주도로 침수 의도, IMP-F023 평탄화 정책)은 문서를 먼저 확정한 뒤 코드를 정렬하세요.
수정 완료 후 python scripts/build.py --test(공식 QA 39종)와 Section 10 재감사 항목, 시각 캡처 3종(art/review/v060_phase1_*.png)을 재실행하고 결과를 기록하세요.
```
