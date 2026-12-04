# D3D Audit Report — Garbage Hero (`v0.3.0`)

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **프로젝트명** | 고물용사 · Garbage Hero (`d:\godot\garbagehero`) |
| **대상 버전** | `0.3.0` (`game/project.godot:6`) |
| **감사 회차** | Audit Turn `#1` (`docs/audit/audit_report_1.md`) |
| **작성 시각** | 2026-12-05 (KST) |
| **기준 문서** | `AI_AUDIT_DOC_STANDARD.md`, `AGENTS.md` |
| **감사 실행 모델** | 3-Pass Cooperative Audit (Pass 1: Implementation Compliance / Pass 2: Debug & Engineering Quality / Pass 3: Security) + 4개 영역 병렬 정적 감사 및 독립 검증자(`verifier`) 런타임 교차 검증 |
| **실행 엔진 / 환경** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, headless `--fixed-fps 60`) |
| **런타임 테스트 결과** | `scripts/build.py` QA 25/25 PASS (91,000+ 체크), `benchmark_cancel.gd` PASS, `save_guard_test.gd` PASS, `audio_shutdown.gd` PASS, `ui_workshop_wide.gd` PASS, **`tests/area_map.gd` FAIL** (`:55`) |
| **교차 검증 오탐율** | 4개 영역 High 및 주요 Medium 발견 사항 기준 오탐(False Positive) **0건** |
| **발견 사항 집계** | **Pass 1**: Major 8, Minor 7, Info 1(Verified) / **Pass 2**: Critical 3, Major 11, Minor 10 / **Pass 3**: Major 2, Minor 1, Info 2(1 Clarification, 1 Verified) / **Cross-Pass Conflicts**: 3건 |
| **최종 판정 (Final Decision)** | **`HOLD`** |

> **핵심 요약**: 기존 `scripts/build.py` QA 25종은 전원 통과했으나, 실제 코드·런타임 교차 검증에서 **영구 소프트락 가능 결함 3건(`DBG-F001`, `DBG-F002`, `DBG-F003`)**, **78종 몬스터 애니메이션 정지(`DBG-F004`, 런타임 실측 확인)**, **Forward+ 외곽선 이중 감마 및 서브픽셀 클램핑(`DBG-F005`)**, **전투·조작·오디오·UI 주요 결함(`IMP-F002~F004`, `IMP-F013`, `DBG-F006~F011`)**, **성장·경제·밸런스 결함(`IMP-F005~F007`)**, **세이브 입력 검증 및 패키징 보안 경계 결함(`SEC-F001`, `SEC-F002`)**, **노후 테스트 실패(`tests/area_map.gd:55`) 및 CI 테스트 4종 누락(`DBG-F012`)**이 확인되어 `HOLD` 판정합니다.

---

## 1. Audit Scope

### 1.1 프로젝트 메타데이터 및 기술 스택

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: Desktop 3D Action RPG Game (오프라인 단일 사용자, PC 키보드·마우스 기준)
- **언어 / 프레임워크 / 런타임**:
  - 게임 로직·데이터·테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config_version=5`)
  - 셰이더: Godot Shading Language (`.gdshader`, Forward+ 렌더러, `msaa_3d=1`, 60Hz 고정 물리 틱)
  - 빌드/CI 자동화: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`), GitHub Actions (`.github/workflows/build-release.yml`), Windows Batch (`Play.cmd`)
- **적용 프로젝트 유형 필수 점검 패턴 (`AI_AUDIT_DOC_STANDARD.md` Section 19 — Game / Desktop)**:
  - Game: `IMP-002`, `IMP-003`, `DBG-002`, `TEST-001`, `BUILD-001`
  - Desktop: `IMP-001`, `BUILD-001`, `ARCH-002`, `SEC-002`, `SEC-007` (및 세이브/경로 경계 `SEC-004`, `SEC-005`, `SEC-006`)

### 1.2 Documents Inspected

- **거버넌스·표준 문서**: `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `AI_CODING_STANDARD.md`, `AI_IMPLEMENTATION_DOC_STANDARD.md`
- **핵심 프로젝트 문서**: `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`
- **작업·마일스톤 문서**: `tasks/expansion_030.md`, `tasks/ui_workshop_refactor.md` (및 `tasks/` 하위 작업 기록 목록 확인)

### 1.3 Missing Inputs

`AI_AUDIT_DOC_STANDARD.md` Section 2 기준 프로젝트 루트에 존재하지 않아 감사 입력에서 누락된 문서:

| 누락 입력 | 감사 영향 및 분류 |
| --- | --- |
| `DESIGN_DECISIONS.md` | 장기 기술 의사결정 및 트레이드오프 근거 부재 (`Excluded Scope` / `Needs Spec Clarification` 참조) |
| ADR 문서 (`docs/adr/` 등) | 아키텍처 변경·대체 관계 기록 부재 |
| `audit_roadmap.md` | Phase 게이트 및 기지 위험 관리 계획 부재 |
| `kanban_board.md` | 공식 작업 상태 및 미완료 항목 보드 부재 (`tasks/todo.md`가 일부 역할을 대체하나 현행화 미확인) |
| `SECURITY.md` 등 보안 전용 문서 | 세이브 입력 신뢰 경계, `--benchmark` 플래그, 환경변수 오버라이드, `.mcp` 격리에 관한 명시적 보안 경계 정책 부재 (`SEC-F004`) |
| `.env.example` 등 환경 설정 예시 문서 | `GARBAGEHERO_SAVE_DIR`, `GARBAGEHERO_SETTINGS_PATH`, `GODOT_PATH` 런타임 환경변수 계약이 코드·`BUILD_GUIDE.md`에 분산됨 |

### 1.4 Files Inspected

- **코어·전투·루프·세이브 스크립트 (`game/scripts/`)**: `main.gd`, `player.gd`, `hero_projectile.gd`, `hero_equipment.gd`, `combat_fx.gd`, `enemy.gd`, `monster_attack.gd`, `monster_model.gd`, `character_ink.gd`, `field_director.gd`, `guardian_poi.gd`, `world.gd`, `session.gd`, `slot_store.gd`, `save_guard.gd`, `equipment.gd`, `area_map.gd`, `runtime_benchmark.gd`
- **UI/HUD 스크립트 (`game/scripts/hud*.gd`)**: `hud.gd`, `hud_art.gd`, `hud_catalog.gd`, `hud_growth.gd`, `hud_hero_preview.gd`, `hud_inventory.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_style.gd`, `hud_travel_stamp.gd`, `hud_workshop.gd`
- **월드·지형·셰이더 (`game/scripts/world/`, `game/assets/models/`)**: `field_layout.gd`, `fields.gd`, `terrain.gd`, `height.gd`, `collision_surface.gd`, `scenery_mesh.gd`, `village.gd`, `village_ink.gd`, `landscape.gdshader`, `water.gdshader`, `village_prop.gdshader`, `painted.gdshader`, `character_paint.gdshader`, `character_outline.gdshader` 등 총 14종(월드) + 3종(캐릭터 셰이더)
- **데이터·로컬라이제이션 (`game/data/`)**: `item_catalog.json`, `loot_rules.gd`, `progression.gd`, `monsters.gd`, `combat_moves.gd`, `quest_book.gd`, `expedition_ko.tres`, `quests_ko.tres`, `progression_ko.tres`, `session_ko.tres`, `monsters_ko.tres`, `hud_ko.tres`, `map_ko.tres`
- **씬·에셋 정적 전수 검사**: `game/scenes/main.tscn`, GLB 바이너리 헤더 122종(주인공 1, 몬스터 78, 마을 19, 필드 24) + 아이템 GLB 88종, `.glb.import` 210종, UI 에셋 158종(SVG 52, 아이템 88, 스킬 6, 지역 6, 초상 4, 워크숍 2), `game/assets/fonts/NotoSansKR.ttf`(`fvar` 테이블)
- **설정·빌드·CI·패키징**: `game/project.godot`, `game/export_presets.cfg`, `game/.mcp/.gdignore`, `Play.cmd`, `scripts/build.py`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`
- **테스트 스위트 (`game/tests/` 22종, `tests/` 26종 — 총 48개 스크립트)**: `build.py` 등록 QA 25종 + `tests/benchmark_cancel.gd` + 누락 테스트 4종(`game/tests/save_guard_test.gd`, `tests/audio_shutdown.gd`, `tests/ui_workshop_wide.gd`, `tests/area_map.gd`) + `tests/packaged_glyphs.gd`

### 1.5 Cases Checked 및 감사 실행 명령

모든 런타임 검증은 워킹트리 오염 없이(0건 변경) 읽기 전용으로 수행했습니다.

| 검증 범주 | 실행 명령 / 방법 | 결과 |
| --- | --- | --- |
| `scripts/build.py` 등록 QA 25종 | Godot 4.7.2 `--headless --fixed-fps 60` (unit/domain 17종 + integration/UI 8종) | **25/25 PASS** (0 failures, 0 errors/warnings; 총 91,000+ 체크 통과: `session` 1,176, `world` 54,365, `terrain_query` 31,392, `ecology` 1,402, `item_expansion` 1,124, `equipment` 736, `content_030` 306, `quest_book` 140, `expansion_session` 115, `combat_expansion` 75, `progression` 66, `world_traversal` 48, `expansion_030` 42, `mark_geometry` 13, `arsenal`/`player`/`enemy` 0 fail; integration 8종 `retry_cleave`, `mixed_groups` 12쌍, `forest_paths` 210웨이포인트, `progression_input` 66클릭, `ui_030` 25체크, `ui_workshop` 68체크, `ui_hint_stability` 5체크, `ui_workshop_review` 5체크) |
| 벤치마크 취소 회귀 | `tests/benchmark_cancel.gd` (`--benchmark`) | **PASS** (예상 종료코드 6, pause 시 점수 폐기 JSON 정상) |
| QA 누락: 크로스 프로세스 락 | `game/tests/save_guard_test.gd` | **PASS** (0 failures) |
| QA 누락: 오디오 종료 누수 | `tests/audio_shutdown.gd --verbose` | **PASS** (exit 0, `AudioStreamWAV`/RID/orphan 누수 0건) |
| QA 누락: 와이드 워크숍 UI | `tests/ui_workshop_wide.gd` | **PASS** (13 checks, 0 failures) |
| QA 누락: 지역 지도 검증 | `tests/area_map.gd` | **FAIL** (`tests/area_map.gd:55` `ERROR: Expanded chart and its landmarks` — v0.2.0 `Vector2(128,112)`/landmark 4개 단언 미갱신) |
| 몬스터 GLB 루프 모드 런타임 실측 | Godot 런타임 로드 검사 (`acorn_mouse.glb`, `wheelback.glb`) | **결함 실증 (`DBG-F004`)**: `acorn_mouse.glb`(`Idle loop=0, len=1.17`, `Run loop=0, len=0.35`), `wheelback.glb`(`Idle loop=0, len=2.22`, `Run loop=0, len=0.88`) 모두 `Animation.LOOP_NONE(0)` |
| 정적 무결성 교차 검사 | 카탈로그 88종, 몬스터 78종, `*_ko.tres` 7종, GLB 122+88종, `.glb.import` 210종, UI 158종, 문서 참조 파일 17종 | `terrain_boundary` 번역 키 누락(`IMP-F014`) 및 `.glb.import` `loop_mode` 0/210(`DBG-F004`) 외 에셋·카탈로그·번역 핵심 무결성 정상 확인 |

---

## 2. Excluded Scope

### 2.1 제외 디렉터리 및 아티팩트

| 경로 / 대상 | 제외 사유 |
| --- | --- |
| `.git/`, `game/.godot/` | Git 내부 메타데이터 및 Godot 자동 생성 임포트 캐시 |
| `dist/`, `artifacts/` | 사전 생성 배포 산출물 디렉터리. 감사 중 수정·재빌드를 금지하는 원칙(`AI_AUDIT_DOC_STANDARD.md` 3.1)에 따라 패키징 재실행은 제외하고 `export_presets.cfg`, `scripts/build.py`, `tests/packaged_glyphs.gd` 정적 검증으로 대체 |
| `art/` (`*.blend`, Blender 생성 스크립트, 리뷰 이미지), `docs/media/`, `design-system/`, `tasks/evidence/` | 원화·제작 소스·히스토리컬 증거·문서 스크린샷 트리. 실제 게임에 포함되는 `game/assets/` 산출물만 감사 대상으로 포함 |
| `game/.mcp/screenshots/`, `game/.mcp/scripts/` 내부 내용 | 개발/자동화 보조 산출물이므로 게임 로직 감사에서는 제외하되, 배포 `.pck` 혼입 방지 경계는 Pass 3(`SEC-F002`)에서 별도 감사 |
| `licenses/`, `LICENSE`, `NOTICE` | 제3자 라이선스 본문 자체의 법률 검토는 제외 (`scripts/build.py:68-71`의 배포 복사 경로만 확인) |

### 2.2 Cases Excluded (미실행 검증 케이스)

- **실제 Forward+ GPU 렌더링·셰이더 컴파일·실시간 프레임 측정**: headless 환경 전용 실행으로 실제 GPU 드라이버 상의 셰이더 컴파일, MSAA 2X 외곽선 가독성, 150% UI 실화면 클리핑, 한글 IME 실시간 조합 체감은 정적 코드/셰이더 분석으로만 검증됨.
- **24개 전체 노선 자연 입력 완주**: 24개 노선 중 15개 노선의 자연 입력 플레이 완주는 미실행.
- **신규 릴리스 패키지 빌드 및 `smoke()` 실행**: 읽기 전용 감사 원칙에 따라 실제 `--export-release` 산출물 생성·추출 실행은 미수행(수정 후 재감사 필수 조건으로 이관).
- **게임패드 입력 테스트**: `designs.md:42-50`이 PC 키보드·마우스 기준 범위를 명시하고 있어 게임패드 미지원은 결함 대상에서 제외.

---

## 3. Pass 1: Implementation Compliance Findings

### [IMP-F001] `spec.md` 및 `IMPLEMENTATION_SUMMARY.md`의 v0.3.0 구현 대비 문서 드리프트 및 명세 불일치 (`DOC-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-004`, `IMP-002`
- **Area**: 문서-코드 양방향 정합성 (`spec.md`, `IMPLEMENTATION_SUMMARY.md`)
- **Severity**: `Major`
- **Status**: `Needs Fix` (난이도별 적 조합 및 예비 보스 공터는 `Needs Spec Clarification` 병행)
- **Summary**: `spec.md` 1~5절과 `IMPLEMENTATION_SUMMARY.md` 모듈 계약이 구 버전(v0.1/v0.2) 수치와 시그니처에 머물러 있으며, 난이도별 적 조합 배치 및 예비 보스 공터 요구사항이 실제 v0.3.0 구현과 모순됩니다.
- **Evidence**:
  - `spec.md:54-75, 91, 121, 134-137`
  - `IMPLEMENTATION_SUMMARY.md:48-55`
  - 대조 코드: `game/scripts/field_director.gd:134-135, 154-155`, `game/scripts/world.gd:183-184`, `game/data/loot_rules.gd:80-102`, `game/data/quest_book.gd:10-35`, `game/scripts/equipment.gd:130-177`
- **Expected**: 기준 문서(`spec.md`)와 구현 요약(`IMPLEMENTATION_SUMMARY.md`)의 수치·시그니처·규칙이 현재 `0.3.0` 구현과 일치하거나, 의도된 변경/미구현 항목이 명시되어야 합니다.
- **Actual**:
  1. **문서 본문 노후화 (`Design Drift` / Stale Summary)**: `spec.md` 1~5절에 v0.1/v0.2 수치(몬스터 45종, 동시 상한 10/14/18/24, 공통 드롭 20%/4%, 이동상인 3종, 의뢰 18개)가 잔존하여 실제 v0.3.0 구현(78종, 16/24/32/40, 공통 12%/2.8%, 이동상인 12종, 의뢰 24개)과 모순됩니다. `IMPLEMENTATION_SUMMARY.md:48-55`도 v0.1.0 시그니처(`player.configure`, 일반 몬스터 5/6종, 퀘스트 0~6)를 유지합니다.
  2. **난이도별 적 조합 불일치**: `spec.md:71-72`는 쉬움 단일 읽기 / 일반부터 원거리·방어 조합을 명시하나, `field_director.gd:134-135, 154-155`는 `difficulty` 분기 없이 쉬움(0)에서도 3인 조합(`Book.GROUPS[region]`)을 밀집 배치합니다.
  3. **예비 보스 공터 미구현**: `spec.md:91`은 길 막힘 시 예비 공터 사용을 명시하나, `world.gd:183-184`는 단일 `Layout.ARENAS[region]`만 반환합니다.
- **Impact**: 후속 개발자·감사원이 `spec.md`와 `IMPLEMENTATION_SUMMARY.md`를 신뢰할 수 없어 회귀 기준과 기획 의도 판정이 흔들립니다.
- **Suggested Fix**: `spec.md` 본문 표와 `IMPLEMENTATION_SUMMARY.md` 모듈 계약을 v0.3.0 구현 기준으로 현행화하고, 쉬움 조합 배치 및 예비 보스 공터는 기획 의도 확정 후 코드 또는 문서를 일치시키세요.
- **Re-audit Method**: 수정된 `spec.md`·`IMPLEMENTATION_SUMMARY.md`의 수치·시그니처·규칙을 `monsters.gd`, `loot_rules.gd`, `quest_book.gd`, `equipment.gd`, `field_director.gd`, `world.gd`와 1:1 재대조합니다.
- **Owner**: Architect / Coder
- **Notes**: `IMPLEMENTATION_SUMMARY.md:42`의 실패 테스트(`tests/area_map.gd`) 링크 문제는 `DBG-F012`와 연계됩니다.

---

### [IMP-F002] 일시정지 중 `AudioStreamPlayer` 풀(`voices`) 동결로 메뉴·합성·구매 효과음 누락 및 해제 시 일괄 폭주 (`CORE-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `IMP-003`
- **Area**: 오디오 피드백 계약 (`spec.md:21`, UI/일시정지 연동)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 메뉴 오픈 시 `get_tree().paused = true`가 적용되지만 `voices` `AudioStreamPlayer` 풀의 `process_mode`가 기본 `PROCESS_MODE_INHERIT`여서 일시정지 중 모든 메뉴·합성·구매 효과음이 재생되지 않고 해제 시 한꺼번에 폭주합니다.
- **Evidence**: `game/scripts/main.gd:49, 53, 233-235, 271-272, 345-348, 379-411`, `spec.md:21`
- **Expected**: `spec.md:21`("레벨업과 합성 성공을 시각·음향으로 구별")에 따라 메뉴 일시정지 상태에서도 합성·구매·수령·장착·축하 효과음이 즉시 재생되어야 하며, 일시정지 해제 시 과거 효과음이 누적 폭발하지 않아야 합니다.
- **Actual**: `hud.process_mode = PROCESS_MODE_ALWAYS`(`main.gd:49`)와 달리 `main` 및 `_setup_sound()`에서 생성하는 8개 `AudioStreamPlayer`(`main.gd:345-348`)가 일시정지에 동결되어 `merge`/`buy`/`claim`/`equip` 음향(`271-272`)과 `hud.celebrated`→`_sound("fusion")`가 무음 처리되고, 메뉴를 닫는 순간 최대 8개 효과음이 동시 재생됩니다.
- **Impact**: 핵심 보상 피드백(합성·구매·의뢰 수령)이 침묵하며, 메뉴 종료 시 불쾌한 오디오 겹침(클리핑)이 발생합니다.
- **Suggested Fix**: UI/축하용 `AudioStreamPlayer`(또는 `_setup_sound()`의 보이스 풀)에 `voice.process_mode = Node.PROCESS_MODE_ALWAYS`를 설정하거나 UI/전투 보이스 풀을 분리하세요.
- **Re-audit Method**: 일시정지된 메뉴에서 합성/구매/장착 호출 시 해당 `AudioStreamPlayer`가 `can_process() == true`로 즉시 재생되고 해제 시 대기 재생이 없는지 자동 회귀 테스트 및 수동 청음으로 확인합니다.
- **Owner**: Coder
- **Notes**: `tests/audio_shutdown.gd`와 함께 종료 시 정리 회귀도 재확인합니다.

---

### [IMP-F003] 지역 지도(`area_map.gd`) 조기 `return`으로 개울·소형 목교 렌더링 데드 코드화 (`UI-02(1)`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 지역 지도 UI / 지형 정보 표시 (`designs.md:24`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `world.gd`가 모든 필드의 `_map`에 `"waters"`와 `"stream"`을 함께 넣는데 `area_map.gd:175-177`이 `has("waters")` 분기에서 조기 `return`하여 개울과 소형 목교 그리기가 도달 불가 데드 코드가 됩니다.
- **Evidence**: `game/scripts/area_map.gd:174-198`, `game/scripts/world.gd:136-138`, `game/scripts/world/field_layout.gd:140-156`, `designs.md:24`
- **Expected**: 실제 이동속도 0.7배 감속을 유발하는 개울(`stream`)과 소형 목교(`BRIDGE_REGIONS`)가 강/늪(`waters`)과 함께 지역 지도에 모두 표시되어야 합니다(`designs.md:24`).
- **Actual**: `area_map.gd:175-177`의 `if map_data.has("waters"): _draw_water(chart); return`이 항상 참이 되어 178~197행의 개울·소형 목교 렌더링이 실행되지 않습니다.
- **Impact**: 플레이어가 지도를 보고 이동속도 감속 구역(개울)과 도하 지점(목교)을 파악할 수 없습니다.
- **Suggested Fix**: `area_map.gd:177`의 조기 `return`을 제거하여 `_draw_water(chart)` 이후 개울과 소형 목교도 함께 렌더링하세요.
- **Re-audit Method**: 갱신된 `tests/area_map.gd`에 `waters`+`stream` 공존 필드에서 개울·목교 픽셀/드로우 검증을 추가하고 시각 스크린샷으로 확인합니다.
- **Owner**: Coder
- **Notes**: `DBG-F012`(`tests/area_map.gd` 노후화) 수정과 함께 검증하세요.

---

### [IMP-F004] 0.3.0 두 번째 중간보스 6종의 HUD 목표·지역 지도·마차 노선표 명칭 불일치 (`SCEN-01` / `UI-02(2)`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 시나리오·UI 표시 정합성 (Common Finding — `loop-scenario` + `rendering-ui`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 2차 중간보스(`state.minis == 1`) 출현 시 상단 보스 체력바는 2차 중간보스 이름을 표시하지만, 우상단 목표·지역 지도·마차 노선표는 1차 중간보스 이름만 고정 출력합니다.
- **Evidence**: `game/scripts/hud_art.gd:147`, `game/scripts/area_map.gd:43-44`, `game/scripts/hud.gd:862`, `game/scripts/field_director.gd:96`, `game/data/hud_ko.tres:50-55`, `game/data/monsters_ko.tres:78-83`
- **Expected**: 1차/2차 중간보스 출현 단계(`minis == 0` / `1`)에 맞는 정확한 중간보스 명칭이 보스 바·우상단 목표·지역 지도·마차 상세 UI 전반에서 일치해야 합니다.
- **Actual**: `field_director.gd:96`은 `MINI_SECOND[region]`(예: `도끼등 오소리대장`)을 스폰하나, `hud_art.gd:147`, `area_map.gd:44`, `hud.gd:862`는 `S.t("mini%d" % region)`만 참조해 1차 중간보스(예: `덫뿔사슴`)를 출력합니다.
- **Impact**: 6개 지역 전체의 2차 중간보스 조우 시 화면 내 UI 요소 간 보스 이름이 서로 모순됩니다.
- **Suggested Fix**: `Monsters.NAMES.get_message(Monsters.display_key(region, "mini", int(world.get("minis", 0))))`를 공통 참조하고, 마차 노선표에는 해당 지역 1·2차 중간보스를 모두 표시하세요.
- **Re-audit Method**: 6개 지역 `minis == 0` 및 `minis == 1` 상태에서 HUD 목표 텍스트·지도 범례·보스 바·마차 UI 문자열 일치 단위/UI 테스트를 실행합니다.
- **Owner**: Coder
- **Notes**: 2명의 감사원이 독립적으로 동일 결함을 확인한 Common Finding입니다.

---

### [IMP-F005] 레거시 무료 기술(`spin`, `slam`) 선습득 시 영구 스킬 포인트 1~2점 손실 및 `slam` 해금 알림 누락 (`PROG-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `IMP-003`
- **Area**: 성장·스킬 트리·마일스톤 보상
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 플레이어가 마일스톤 달성 전 레벨업 포인트로 `spin`(Lv 2) 또는 `slam`(Lv 4)을 먼저 배우면 무료 지급 마일스톤이 무효화되어 스킬 포인트 1~2점을 영구 손실하며, `slam` 무료 지급 시 알림도 출력되지 않습니다.
- **Evidence**: `game/scripts/session.gd:240-244, 321-325`, `game/data/progression.gd:36-51, 92-102`
- **Expected**: 첫 합성(`spin`) 및 숲 보스 격파(`slam`) 무료 지급 마일스톤은 선습득 여부와 무관하게 공정한 스킬 포인트 가치(환급 또는 무료 1등급 부여)를 보장하고, 두 해금 모두 알림 문구를 제공해야 합니다.
- **Actual**: 쉬움 솔방울 숲 보스 조우 전 필수 처치만으로 최소 204 XP(레벨 4 이상)가 쌓여 기술 트리에서 `spin`/`slam`을 선습득할 수 있는데, `Growth.grant_legacy(p, skill)`(`progression.gd:92-94`)는 이미 `p.ranks[skill] > 0`이면 환급 없이 `false`를 반환합니다. 또한 `session.gd:243`의 `slam` 지급 시 `UNLOCK_SPIN`(`session.gd:325`)과 달리 알림이 전혀 발행되지 않습니다.
- **Impact**: 정상 플레이 경로에서 영구적인 세이브 불이익(스킬 포인트 1~2점 영구 손실) 및 피드백 누락이 발생합니다.
- **Suggested Fix**: `grant_legacy()`에서 이미 `p.ranks[skill] > 0`이고 `skill not in p.grants`인 경우 `p.grants.append(skill)` 및 `p.skill_points += 1`을 환급(`_valid_ranks`의 `accounted_ranks == p.level - 1` 불변식 정합)하고, `slam` 지급 시 해금 알림 키(`UNLOCK_SLAM`)를 추가하세요.
- **Re-audit Method**: `progression_test.gd`/`session_test.gd`에 선습득 후 마일스톤 달성 시 포인트 환급, `slot_store` 유효성 통과, `slam` 알림 발행 회귀 테스트를 추가해 검증합니다.
- **Owner**: Coder
- **Notes**: `slot_store.gd`의 `Growth.valid()` 불변식과의 정합성 검증 필수.

---

### [IMP-F006] 이동상인(등급 1) vs 상설 상점 주문 제작(등급 0) 15개 도안 가격 역전 (`ECON-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 상점·이동상인 경제 위계
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 위치 기반 `REGIONAL_PRICES = [18, 24, 20]` 오버라이드가 0.2.0 레거시 지역 도안 18종 중 15종에서 등급 1 이동상인 가격을 동일 도안 등급 0 상설 상점 가격 이하로 역전시킵니다.
- **Evidence**: `game/scripts/equipment.gd:6, 142-153, 162-176`, `game/data/loot_rules.gd:38-45`
- **Expected**: 등급 1(등급 0 3개 합성 가치)을 판매하는 이동상인 가격은 동일 도안의 등급 0 상설 상점 가격보다 일관되게 높고 합리적인 배수 위계를 유지해야 합니다.
- **Actual**: 예: 5지역 `#6 도가니칼` 상점 G0=28코인 vs 이동상인 G1=18코인, 4지역 `#27 덧기운 설산 갑옷` 상점 G0=30코인 vs 이동상인 G1=20코인, 3지역 `#26 수련씨 목걸이` 상점 G0=28코인 vs 이동상인 G1=20코인. 나머지 신도안·유물도 G1이 G0보다 겨우 +4코인 비쌀 뿐입니다(예: 유물 G0=34~38 vs G1=38~42).
- **Impact**: 상설 상점 주문 제작 시스템의 경제적 의미가 훼손되고 등급 간 가격 논리가 붕괴합니다.
- **Suggested Fix**: 위치 기반 `REGIONAL_PRICES` 오버라이드를 제거하고, 상설 상점(G0) 기본가에서 등급 1 배수(예: 2.0~2.5배)를 적용해 상점·이동상인 가격 위계를 통일하세요.
- **Re-audit Method**: 전 88종 도안에 대해 `이동상인(G1) 가격 > 상설 상점(G0) 가격 > 판매가` 단조 위계 불변식 테스트를 `equipment_test.gd`에 추가해 검증합니다.
- **Owner**: Coder
- **Notes**: `IMP-F009`(`ECON-02`) 코인 경제 조정과 함께 검토하세요.

---

### [IMP-F007] 무제한 레벨·능력치 스케일링 및 선형 방어력 감산으로 인한 후반/불지옥(Lv 70) 전투 붕괴 (`BAL-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `SPEC-GAP-001`
- **Area**: 전투·성장 밸런스 및 UI 상태 연동
- **Severity**: `Major`
- **Status**: `Needs Fix` (`Needs Spec Clarification` 병행 — 목표 곡선 확정 필요)
- **Summary**: 상한 없는 선형 XP 곡선과 선형 방어 감산으로 후반(불지옥 Lv 70) 전투 긴장감이 붕괴하며, 치명타 100% 초과 투자 손실과 Lv 28 이후 스킬 배지 영구 점등이 발생합니다.
- **Evidence**: `game/data/progression.gd:36-59, 132-138`, `game/scripts/player.gd:714`, `game/scripts/enemy.gd:67-70`, `game/scripts/monster_attack.gd:323`, `game/scripts/hud_shell.gd:107-115`
- **Expected**: 24노선 최종 단계(불지옥 화산 Lv 70)에서도 공격·방어 밸런스가 유지되고, 투자 불가/초과 스탯과 만렙 이후 스킬 포인트 배지가 플레이어를 오도하지 않아야 합니다.
- **Actual**:
  1. `_xp_next(level) = 30 + 15*(level-1)`에 상한이 없어 24노선을 각 1보스 주기만 순차 진행해도 **Lv 106(능력치 315점, 스킬 105점)**에 도달, 공격력 500~700+로 최종 보스(체력 1,691)를 2~3타에 처치합니다.
  2. `player.gd:714` 선형 감산(`maxi(1, amount - _defense)`)에서 Lv 70 최종 보스 공격력은 44인 반면 한손+방패 방어 세팅은 G4 평균 방어 42, G5 58, G6 평균 74(최대 90)에 도달해 **모든 피해가 1로 고정**됩니다.
  3. `agility` 배분에 상한·리스펙이 없어 치명타 100% 초과 포인트가 영구 소실되며, 6개 스킬 만렙(소모 최대 27점, Lv 28) 이후 남는 스킬 포인트 때문에 `hud_shell.gd:107-115` 초록 배지가 영구 점등됩니다.
- **Impact**: 후반 난이도(어려움·불지옥)의 핵심 게임플레이가 무력화되고, UI 알림 배지 신뢰도와 스탯 투자 경험이 손상됩니다.
- **Suggested Fix**: 방어력을 비율 감쇄(`amount * K / (K + defense)`)로 전환하고, 레벨 상한 또는 비선형 XP 곡선, 민첩 치명타 상한 가드(또는 초과분 치명 피해 전환), 모든 스킬 만렙 시 배지 숨김/포인트 전환처를 도입하세요.
- **Re-audit Method**: Lv 1~70 구간 시뮬레이션(24노선 순차 진행 XP, 최종 보스 TTK/피격 피해, 치명타 상한, 만렙 배지 상태)을 `progression_test.gd`에 회귀 테스트로 고정합니다.
- **Owner**: Architect / Coder
- **Notes**: 구체적 레벨 상한·방어 상수 `K`는 Section 9(`Needs Spec Clarification`)에서 먼저 확정하세요.

---

### [IMP-F008] 이동상인 유물 로테이션이 방문 횟수가 아닌 보스 `cycle` 기준이라 동일 주기 재방문 시 미변경 (`LOOT-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 이동상인 루팅·방문 로테이션 (`spec.md:19`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 이동상인 유물 선택 인덱스가 보스 격파 시에만 증가하는 `route.cycle`을 사용해, 동일 주기 내 1차·2차 중간보스 처치 후 재방문 시 유물이 교대되지 않습니다.
- **Evidence**: `game/scripts/session.gd:231, 246, 367-370`, `game/scripts/equipment.gd:163-165`, `game/data/hud_ko.tres:21`, `spec.md:19`
- **Expected**: 이동상인 방문마다 해당 지역의 유물 후보가 교대 노출되어야 합니다.
- **Actual**: `session.gd:369`가 `"visit": next.routes[visit_route].cycle`을 대입해, 필드보스를 격파하기 전에는 1차·2차 중간보스 귀환 모두 `visit == 1`이 되어 `artifacts[1]`(방어구/장신구 유물)만 반복 판매됩니다. 0~4지역 무기 유물(`#29, #34, #40, #46, #51`)은 보스 격파 후 짝수 주기에서만 등장합니다(5지역은 유물 `#57` 1종).
- **Impact**: 초반/중반 플레이어가 이동상인에게서 지역 무기 유물을 자연스럽게 접하기 어렵습니다.
- **Suggested Fix**: 보스 `cycle`과 분리된 누적 방문 횟수(전역 또는 지역별 `traveler_visits`)를 저장해 매 방문마다 유물이 교대되도록 수정하세요.
- **Re-audit Method**: 동일 주기 내 1차·2차 중간보스 귀환 2회 연속 호출 시 0~4지역 유물이 서로 다르게 노출되는지 `session_test.gd`로 검증합니다.
- **Owner**: Coder
- **Notes**: 세이브 스키마에 `traveler_visits`를 추가할 경우 `slot_store.gd` 마이그레이션/검증(`SEC-F001`)도 함께 갱신하세요.

---

### [IMP-F009] 자동 합성 시 판매 가치 역전(-33%~-99%) 및 전 지역·전 난이도 몬스터 코인 보상 고정 (`ECON-02`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `SPEC-GAP-001`
- **Area**: 코인 경제·합성 수익 구조
- **Severity**: `Minor`
- **Status**: `Needs Fix` (`Needs Spec Clarification` 병행)
- **Summary**: 판매가 `2*(grade+1)` 공식으로 자동 합성 시 아이템 판매 가치가 최대 -99% 역전되며, 몬스터 처치 코인이 쉬움 숲(Lv 1)과 불지옥 화산(Lv 70)에서 동일하게 고정되어 있습니다.
- **Evidence**: `game/scripts/session.gd:217, 230, 237, 327-341, 433-437`, `game/scripts/equipment.gd:142-153`
- **Expected**: 고등급 합성품 판매 시 지나친 역손실이 발생하지 않고, 고난이도·후반 지역 사냥이 초반 쉬움 지역보다 높은 코인 효율을 제공해야 합니다.
- **Actual**: G0 3개(6코인)가 기본 `auto=true`로 자동 합성되면 G1 1개(4코인, -33%), 729개(1,458→14코인, -99%)로 가치가 급감합니다. 또한 처치 코인(`normal=1, elite=3, mini=5, boss=20`, 주기당 ~58코인)이 전 지역·난이도 고정이라 후반 주문 제작 신화급(20,412~27,702코인)에 352~478주기가 소요되며 코인 파밍 최적처가 쉬움 숲(Lv 1)으로 역전됩니다.
- **Impact**: 코인 수익을 위해 편의 기능(자동 합성)을 꺼야 하고, 고난이도 파밍 동기가 저하됩니다.
- **Suggested Fix**: 판매가를 등급에 따라 비선형 상향하고, 몬스터·보스 코인 보상도 난이도·필드 레벨에 비례 스케일링하세요.
- **Re-audit Method**: 등급별 판매가 비율 및 난이도별 주기당 기대 코인 수익을 `equipment_test.gd`/`session_test.gd`에서 검증합니다.
- **Owner**: Architect / Coder
- **Notes**: 무한 코인 차익거래 방지 불변식(구매 최저가 > 판매가)은 유지해야 합니다.

---

### [IMP-F010] 무기별 공격 프레임(`GEAR_PROFILES`)과 힘 평탄 가산으로 후반/고티어 무기의 DPS 역전 (`BAL-02`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 무기 티어·전투 DPS 밸런스
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 무기별 공격 프레임 차이에 비례한 공격력/모션 배율 보정이 부족하고 `strength` 평탄 가산(`+2 ATK`)이 모든 타격에 동일 적용되어, 후반·고티어·중량 무기가 기본/초반 무기보다 낮은 DPS를 보입니다.
- **Evidence**: `game/data/combat_moves.gd:25-49`, `game/data/loot_rules.gd:12-33`, `game/data/progression.gd:133`
- **Expected**: 후반 지역·중량 무기 도안이 기본/초반 도안 대비 일관된 성능 우위 또는 명확한 트레이드오프(단발 화력·사거리·범위)를 가져야 합니다.
- **Actual**: G6 평균 기준 활 `#31`(20f, 179.0 DPS) > 5지역 `#33`(35f, 117.6 DPS, -34%), 지팡이 `#38`(28f, 191.9 DPS) > 5지역 `#39`(44f, 150.0 DPS < 기본 `#8` 155.8 DPS), 창 0지역 `#41`(155.9) > 5지역 `#45`(131.2), 메이스 0지역 `#47`(186.9) > 유물 `#51`(170.9), 검 3지역 `#4`(125.7) < 기본 `#0`(131.7). 고힘(+200 ATK) 구간에서는 빠른 무기 편차가 약 70%까지 확대됩니다.
- **Impact**: 후반 지역 해금 무기와 유물 무기의 파밍 보람이 반감됩니다.
- **Suggested Fix**: 중량·저속 무기의 공격력 배수 또는 모션 `power` 배율을 프레임에 비례 보정하세요.
- **Re-audit Method**: 무기군별·지역별 DPS 테이블을 산출하는 밸런스 단위 테스트로 기본 무기 대비 후반 무기 열위 역전을 검증합니다.
- **Owner**: Architect / Coder
- **Notes**: `IMP-F007`(`BAL-01`)의 힘 스케일링 조정과 연계 검토가 필요합니다.

---

### [IMP-F011] 자동 합성 정렬(`less_valuable`)이 고정 스탯 순서만 사용해 방어구·신발·장신구의 주 능력치 소모 (`EQUIP-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 자동 합성 우선순위·장비 보존
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `less_valuable(a, b)`가 부위별 주 능력치를 고려하지 않고 고정 `STATS` 순서(`atk → crit → defense → max_hp → speed`)만 비교해 신발·방패·투구·목걸이의 우수한 개체가 합성 재료로 소모될 수 있습니다.
- **Evidence**: `game/data/loot_rules.gd:36, 174-178`, `game/scripts/session.gd:339`
- **Expected**: 동일 도안 4개 이상 자동 합성 시 각 장비 부위/도안의 주 능력치가 낮은 개체가 우선 재료로 소모되어야 합니다.
- **Actual**: 신발 4종(`#64, #65, #67, #68` — `speed` 최후순위), 방패 `#59`(`crit` > `defense`), 투구 `#74`(`atk` > `defense`/`max_hp`), 체력 목걸이 `#85`(`crit` > `max_hp`)에서 주 능력치가 높은 개체가 보조 스탯 차이로 먼저 소모됩니다.
- **Impact**: 자동 합성 편의 기능이 플레이어가 기대하는 주 스탯 우수 장비를 잃게 만들 수 있습니다.
- **Suggested Fix**: 부위(`slot`/`kind`)별 주 스탯 우선순위 또는 주 스탯 가중 점수 기준으로 `less_valuable()`를 개선하세요.
- **Re-audit Method**: 신발/방패/투구/목걸이 4개 자동 합성 시 주 스탯 최고 개체가 보존되는 회귀 테스트를 `equipment_test.gd`에 추가합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [IMP-F012] 고유 패시브 효과(`pierce`/`lifesteal`/`area`) 합계·상한 UI 미표시, 장비 비교 누락 및 `pierce` 적용 불일치 (`EQUIP-02` / `CORE-13(5)`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 장비 고유 효과 UI·문구-구현 정합성 (Common Finding — `items-economy` + `core-controls`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` (`Needs Spec Clarification` 병행 — `volley` 관통 적용 여부)
- **Summary**: 장비 고유 효과의 총합·상한이 UI와 장비 비교에 전혀 표시되지 않으며, `EFFECT_PIERCE` 문구("기본 투사체")와 실제 `volley` 스킬 관통 적용이 불일치합니다.
- **Evidence**: `game/scripts/equipment.gd:23-49`, `game/scripts/hud_shell.gd:117-138`, `game/scripts/hud_growth.gd:8-9`, `game/scripts/player.gd:458-460, 560`, `game/data/session_ko.tres:312`, `game/data/loot_rules.gd:47`
- **Expected**: 플레이어가 활성 고유 효과 합계와 상한(`EFFECT_CAPS`), 교체 시 고유 효과 증감을 UI에서 확인할 수 있고, 툴팁 문구와 실제 전투 판정이 일치해야 합니다.
- **Actual**:
  1. `EFFECT_CAPS = {"pierce":3, "lifesteal":0.12, "area":0.35}` 초과 손실(예: 범위 42%→35%, 흡혈 14%→12%)이 안내 없이 발생합니다.
  2. `compare_text`(`equipment.gd:37-49`)가 고유 효과·무기 프레임·사거리를 비교하지 않아 동일 기본 스탯 유물 교체 시 `"능력치 변화 없음"`을 출력합니다.
  3. `session_ko.tres:312`는 `"기본 투사체가 적 %d명을 추가 관통합니다."`이나 `player.gd:560`은 `volley` 스킬에도 적용합니다. 또한 `pierce` 보유 장비가 `#34 혜성궤도 활(2)` 1종뿐이라 상한 3 도달이 불가합니다.
- **Impact**: 유물 빌드 구성 시 의사결정 정보가 누락되고 툴팁 설명과 실제 전투 동작이 어긋납니다.
- **Suggested Fix**: 전투 능력 요약에 활성 고유 효과·상한을 표시하고, `compare_text`에 고유 효과 증감을 반영하며, `volley` 관통 적용과 `EFFECT_PIERCE` 문구를 일치시키세요.
- **Re-audit Method**: 고유 효과 합산·상한 표시, `compare_text` 출력, `volley` 관통 계약을 `equipment_test.gd`·`combat_expansion_test.gd`에서 검증합니다.
- **Owner**: Architect / Coder
- **Notes**: 2명의 감사원이 `EFFECT_PIERCE` 불일치를 독립 식별했습니다.

---

### [IMP-F013] 150% 글자 배율 및 고정 픽셀 좌표 레이아웃의 겹침·클리핑 다발 (`UI-04`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 접근성(150% 글자 배율)·반응형 레이아웃 (`designs.md:30, 92`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 다수의 HUD·메뉴·지도·POI 컨트롤이 `text_scale`을 무시하거나 고정 픽셀 좌표를 사용하여 150% 글자 배율에서 텍스트 잘림·컴포넌트 겹침·레이아웃 붕괴가 발생합니다.
- **Evidence**:
  - `game/scripts/hud_workshop.gd:11-15` (고정 헤더 `h=63`, 구분선 `y=65`, 레일 `y=78`, 푸터 `size.y-125`)
  - `game/scripts/hud_art.gd:134-136, 187, 212-227` (우상단 지역명/상태 겹침, 하단 기술 슬롯 `h=86`·`46×28` 쿨다운 박스 침범, 키캡 아이콘 가림)
  - `game/scripts/hud_inventory.gd:22, 102-138` (`helmet` 슬롯이 `CharacterPreview` 상단 40~48px 덮음, 150%에서 3열 비활성화 — `designs.md:30` 위배)
  - `game/scripts/hud_shell.gd:49` (`FocusHint` `custom_minimum_size.y=23` + `clip_text=true`로 150% 20px 한글 받침 클리핑)
  - `game/scripts/hud.gd:496-503` (`_celebrate` `y=18..104`, 폭 `390px`, `wrap=false` 고정 → 보스 체력바 겹침·가로 넘침)
  - `game/scripts/hud_skill_graph.gd:17, 32-39, 59` / `hud_growth.gd:71-81, 109-123` / `hud_catalog.gd:55-59` (150% 등급 점 겹침, 좁은 2열 `slam`/`rush` 카드 겹침, 등급 점 `5` 하드코딩)
  - `game/scripts/area_map.gd:91-92, 140, 296-339` (좁은 모드+150%에서 11~12줄 범례가 `~103px` 초과·우측 경계 침범)
  - `game/scripts/guardian_poi.gd:30-44` & `game/scripts/main.gd:55, 317-325` (POI `13px` 고정·HUD 겹침, `error_layer` `text_scale` 미반영)
- **Expected**: 100%/125%/150% 모든 글자 배율에서 텍스트 클리핑·요소 겹침·정보 유실이 없어야 합니다.
- **Actual**: 위 8개 영역에서 150% 배율 시 구분선 관통, 한글 받침 잘림, `helmet` 슬롯 프리뷰 덮침, 축하 배너-보스 바 충돌, 범례 넘침이 발생합니다.
- **Impact**: 공식 지원 접근성 옵션(150% 글자 배율)의 실사용 가독성이 크게 저하됩니다.
- **Suggested Fix**: 고정 픽셀 오프셋을 `text_scale` 또는 실제 컨트롤 `get_rect()`/`size` 기반으로 동적 계산하고, `hud_workshop.gd` 장식을 컨테이너 높이에 연동하며, `helmet` 슬롯과 `CharacterPreview` `offset_top`을 분리(`>=92px`)하고, `guardian_poi.gd`·`error_layer`에도 `text_scale`을 반영하세요.
- **Re-audit Method**: `tests/ui_workshop.gd`, `tests/ui_workshop_wide.gd`, `tests/ui_hint_stability.gd`에 150% 경계·비겹침·높이 여유 검증을 보강하고 1280×720 / 800×600 150% 실화면 스크린샷을 검수합니다.
- **Owner**: Coder
- **Notes**: `DBG-F011`(`UI-03`)과 함께 해결해야 실제 800×600/720p 반응형 검증이 유효해집니다.

---

### [IMP-F014] 번역 누락(`terrain_boundary`), UI 문구·아이콘 불일치, 도달 불가 귀환 UI, `designs.md` 드리프트 및 데드 코드 (`I18N-01` / `LOOP-03` / `REND-05`)

- **Pass**: Implementation
- **Pattern**: `IMP-002`, `IMP-004`
- **Area**: 로컬라이제이션·UI 폴리싱·데드 코드 정리
- **Severity**: `Minor`
- **Status**: `Needs Fix` (귀환 확인 UI 유지 여부는 `Needs Spec Clarification`)
- **Summary**: `terrain_boundary` 번역 키 누락, 상점/창고/잠금/귀환 UI 문구·아이콘 불일치, 도달 불가 귀환 확인 모달, `designs.md:92` 팔레트·여백 드리프트, 미사용 키 25+건 및 대규모 데드 코드가 잔존합니다.
- **Evidence**:
  - 번역 누락: `game/scripts/hud_art.gd:160`, `game/scripts/world/field_layout.gd:139` (`"boundary"` → `S.t("terrain_boundary")` 빈 문자열)
  - 문구/아이콘 불일치: `game/scripts/hud.gd:948` (검색 빈 결과에 `search_empty` 대신 `filter_empty`), `hud.gd:986` (창고 출고 버튼 `store.svg` 고정), `hud_inventory.gd:59` (잠금 해제 `unlock.svg` 미사용), `hud_shell.gd:9` (귀환 모달 `inventory.svg` 매핑)
  - 도달 불가 코드 (`Accidental / Orphan Code`): `game/scripts/main.gd:210-212, 260-262` & `game/scripts/hud.gd:118, 374-376` (`"return"` 확인 모달)
  - 미사용 키/데드 코드: `hud_ko.tres` 23건(`text_100/125/150` 이중 `%%`, `lock_spin`, `lock_slam`, `quest_prereq`, `buy_shop`, `buy_traveler` 등), `map_ko.tres:8`(`places`), `session_ko.tres:67`(`MERGED`), `monster_model.gd:91-130, 150-779, 799-825` (~680줄 프로시저럴 폴백), `field_director.gd:8, 13`(`SPECIES`, `PARTNERS`), `monsters.gd:72-75`(`population()`), `hud.gd:686-786`(`_balance`/`_selected_in`/`_worn_slots`), `session.gd:36, 362, 369`(미사용 `traveler.price = 18`)
  - 디자인 문서 드리프트: `designs.md:92` (구 0.1.0 팔레트 `#182331`, `#66DCC6`, `#FF824D`·3% 여백·720p 최소 16px vs 실제 0.3.0 `#13232c`, `#83dec0`, `#ff9164`·2.3% 여백·11~13px in `hud_style.gd:4-14`, `hud_art.gd:50`)
- **Expected**: 모든 런타임 키가 번역 사전에 존재하고, UI 문구·아이콘이 의미와 일치하며, 미사용 데드 코드 및 문서 드리프트가 정리되어야 합니다.
- **Actual**: 경계 지형 명칭이 빈 문자열로 출력되고, 아이콘/검색 빈 문구가 어긋나며, 도달 불가 UI·미사용 키·구버전 팔레트 문서가 방치되어 있습니다.
- **Impact**: 경계 지형 HUD 표기 누락, 잘못된 UI 피드백/아이콘, 그리고 데드 코드·미사용 번역 키·구 팔레트 문서로 인한 유지보수 혼선이 발생합니다.
- **Suggested Fix**: `terrain_boundary` 키를 추가하고 검색 빈 문구·출고/잠금해제/귀환 아이콘을 교정하며, 귀환 확인 UI 정책 확정 후 미사용 코드·키를 정리하고 `designs.md:92`를 현행화하세요.
- **Re-audit Method**: `S.t(...)` 호출 키 전수 검사 스크립트, UI 버튼 아이콘 매핑 확인, `designs.md:92`와 `hud_style.gd` 대조로 검증합니다.
- **Owner**: Coder / Architect
- **Notes**: `monster_model.gd` 프로시저럴 폴백 제거 전 테스트 의존 여부를 먼저 확인하세요.

---

### [IMP-F015] 인벤토리 `장착 장비` 탭 무장 해제 시 상세 미표시, 필터 오염 및 경미 상태 결함 (`INV-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`
- **Area**: 인벤토리 UI 상태·세션 보조 API
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 무기 해제 후 `장착 장비` 탭 오픈 시 우측 상세 패널이 비어 있고, 아바타 슬롯 클릭이 `소지품` 탭 필터를 오염시키며, 도안 보유 수량·치명타 0% 배지·합성 공격력 증감 표시에 경미 오차가 있습니다.
- **Evidence**: `game/scripts/hud_inventory.gd:38-44, 62-68, 135-140`, `game/scripts/hud_shell.gd:123-124`, `game/scripts/session.gd:265, 318`
- **Expected**: `장착 장비` 탭은 첫 비어있지 않은 슬롯을 폴백 선택하고, 슬롯 선택이 `소지품` 필터를 오염시키지 않으며, 도안 보유 수량·치명타 0% 배지·`atk_delta`가 정확해야 합니다.
- **Actual**:
  - `hud_inventory.gd:38-44`: 무기 해제 + 방어구 착용 상태에서 `shown`이 `{}`로 남아 상세 패널이 공백입니다.
  - `hud_inventory.gd:135-140`: `_slot_select`가 `hud.inventory_filter`를 덮어써 `소지품` 탭 복귀 시 필터가 변경됩니다.
  - `hud_inventory.gd:62-68`: `"이 도안 보유 %d개"`가 `bag`만 세고 장착/창고 보유분을 제외합니다.
  - `hud_shell.gd:124`: `show_zero == false`로 치명타 보정 `-1`/`-2` 장비 12종의 0등급 `crit == 0` 배지가 숨겨집니다(툴팁에는 `치명타 0%` 표시).
  - `session.gd:318` `_new_merge.atk_delta`가 맨손 공격력 4를 미차감; `session.gd:265` `open_cache()`에 `_slot == null` 가드 생략(`act()` 347행은 검사).
- **Impact**: 인벤토리 탐색 및 장비 비교 시 미세한 혼란을 유발합니다.
- **Suggested Fix**: `equipped` 탭의 선택 슬롯 상태(`selected_slot`)를 `inventory_filter`와 분리해 첫 비어있지 않은 슬롯을 폴백 표시하고, 도안 보유 수량 기준을 명시/통합하며, `open_cache()` null 가드 및 `atk_delta` 계산을 보정하세요.
- **Re-audit Method**: 무기 해제 상태의 `equipped` 탭 열기, 슬롯 클릭 후 `소지품` 탭 복귀, `open_cache()` 미초기화 호출을 단위/UI 테스트로 검증합니다.
- **Owner**: Coder
- **Notes**: `INV-01`의 `route.drops` 무제한 누적은 `DBG-F021`에, 미사용 `traveler.price`는 `IMP-F014`에 분리 기록했습니다.

---

### [IMP-F016] 정상 구현 및 핵심 불변식 검증 완료 요약 (`INFO-01` / `LOOP-04`)

- **Pass**: Implementation
- **Pattern**: `IMP-003`
- **Area**: 정적 데이터·에셋·전투 기반·게임 루프 불변식
- **Severity**: `Info`
- **Status**: `Verified`
- **Summary**: 핵심 데이터 카탈로그, 3D/UI 에셋 매핑, 24노선·24의뢰 구조, 거래/롤백 불변식은 누락 없이 정상 구현되어 있습니다.
- **Evidence**: `game/data/item_catalog.json`, `game/data/monsters.gd`, `game/data/combat_moves.gd`, `game/data/quest_book.gd`, `game/data/*_ko.tres`, `game/scripts/{session,slot_store,player,hud_hero_preview}.gd`, `game/assets/` 전수 검사
- **Expected**: 데이터·에셋·로컬라이제이션·핵심 게임 규칙 불변식이 일관되게 유지되어야 합니다.
- **Actual**:
  - **아이템·에셋**: 총 88종(`0..87` 중복 0), `BLUEPRINTS` 88행 일치, `item_000..087.{png,glb}` 88/88 실존, `hero.glb` 부착 본 10종 일치, `TOWN`/`REGIONAL`/`ARTIFACT` 풀 정확히 1회 배치, 공통 40% : 지역 60%, 등급 가중치 합계 `100.0`, 구매 최저가(8) > 판매가로 무한 차익거래 불가, 양손 무기 교체 롤백 및 장비 교체 체력 악용 차단 정상.
  - **몬스터·모델·UI 에셋**: 78종 `behavior`가 `enemy.gd`에 1:1 매핑, 122종 GLB(주인공 1 + 몬스터 78 + 마을 19 + 필드 24) 전원 실존, 79종 캐릭터 GLB 7~18개 애니메이션 클립 보유, `NotoSansKR.ttf` `fvar` 가변 폰트 정상, UI 에셋 158종 누락 0건, 하드코딩 한글 0건, `hud_hero_preview.gd` `own_world_3d=true` 격리 및 `_camera.free()` 누수 방지 정상.
  - **진행·전투 기반**: 24노선 선형 해금·엔딩, 보스 고유 `spawn_id` 중복 처치 방어, `_accept_normal` 구간 병합, 24의뢰 선행 조건·소급 달성·중복 수령 차단, 60Hz 8프레임 회피 무적·0.48초 피격 무적·히트스톱 3프레임, `WorldBoundaryShape3D(y=0)`, `prepare_shutdown()` 오디오 정리 정상.
- **Impact**: 수정 작업 시 반드시 보존해야 할 검증된 베이스라인입니다.
- **Suggested Fix**: 수정 없음 (회귀 방지 유지).
- **Re-audit Method**: 기존 `scripts/build.py` QA 25종 재실행으로 불변식 회귀 없음 확인.
- **Owner**: Auditor
- **Notes**: Pass 1 정적 불변식이 양호하더라도 Pass 2/3 결함으로 인해 전체 판정은 `HOLD`입니다.

---

## 4. Pass 2: Debug / Engineering Quality Findings

### [DBG-F001] 귀환 전환(`_return_to_town`)과 동일 프레임 `field_director._physics_process` 경합으로 오탐 저장 실패 모달 및 영구 소프트락 (`LOOP-01`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `DBG-002`, `TEST-001`
- **Area**: 씬 전환·세션 커밋 동시성 및 오류 복구
- **Severity**: `Critical`
- **Status**: `Hold`
- **Summary**: `_return_to_town()`이 `active_route = -1`을 즉시 커밋한 뒤 씬 교체만 프레임 끝으로 지연해, 동일 프레임 `field_director._physics_process()`가 `false`를 받아 오탐 `save_failed` 모달을 띄우며 마을 진입 후 "다시 시도"가 영구 실패하는 탈출 불가 소프트락으로 직결됩니다.
- **Evidence**: `game/scripts/main.gd:160, 210-212, 275-278, 290-296`, `game/scripts/field_director.gd:82-105, 174-192`, `game/scripts/session.gd:200-206, 290-293`
- **Expected**: 귀환 전환 개시 즉시 필드 디렉터의 휴식 틱·처치 기록 처리가 중단되어야 하며, 실제 I/O 오류가 아닌 상태 불일치로 저장 실패 모달이 표시되지 않아야 합니다.
- **Actual**:
  1. `_unhandled_input`(귀환 `F`)이 `_physics_process`보다 먼저 실행되고, `field_director.gd:82`는 `main.transitioning`을 검사하지 않습니다.
  2. 보스 처치 후 휴식(`phase == "rest"`) 중 `F`로 귀환할 때 같은 프레임에 `rest_clock + delta >= 1.0`이면 `session.tick_rest()`가 `index != _data.active_route`로 `false`를 반환(`last_error` 미설정) → `field_director.gd:102-103`이 `save_failed.emit(_retry_rest)`를 발행합니다.
  3. 원거리 투사체(활·지팡이·파편 사격)는 발사 시 `combat_lock`을 걸지 않으므로(`main.gd:276`은 `"hit"`/`"hurt"`만 검사) 비행 중 귀환하거나 사망 직후 적이 처치되면 `record_kill()`이 `false`를 반환해 `save_failed.emit(_drain_kills)`가 발행됩니다.
  4. **교차 검증 확인**: 마을 진입 후 이미 `active_route == -1`이므로 오류 모달의 "다시 시도"를 눌러도 `_retry_rest`/`_drain_kills`가 영구 실패하여 게임을 강제 종료하기 전까지 탈출 불가(소프트락) 상태에 빠집니다.
- **Impact**: 정상적인 필드 귀환·휴식·원거리 사냥 중 게임이 영구 일시정지 소프트락에 빠집니다.
- **Suggested Fix**: `_return_to_town()`에서 `session.act("return", {})` 직전에 `if is_instance_valid(director): director.halted = true; director.set_physics_process(false)`로 즉시 중단하고, `field_director.gd`는 `session.last_error == Loot.caption("SAVE_FAILED")`인 실제 I/O 실패일 때만 `save_failed`를 발행하세요.
- **Re-audit Method**: 휴식 틱 경계 프레임에 귀환 실행 및 투사체 처치 직전 귀환 실행 시 `save_failed`가 발행되지 않고 정상 마을 복귀하는 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: P0 최우선 차단 결함. `XPF-F003`과 연계됩니다.

---

### [DBG-F002] `field_director._retry_rest()` 재시도 중 `_drain_kills()` 실패 시 영구 소프트락 및 휴식 시간 중복 차감 (`LOOP-02`)

- **Pass**: Debug
- **Pattern**: `DBG-002`, `TEST-001`
- **Area**: 저장 실패 재시도 큐 상태 머신
- **Severity**: `Critical`
- **Status**: `Hold`
- **Summary**: `_retry_rest()`가 `tick_rest()`와 `_drain_kills()`를 한 재시도 콜백에 결합해, `tick_rest()` 성공 직후 `_drain_kills()`가 실패하면 다음 재시도에서 이미 종료된 `rest` 페이즈를 다시 호출해 영구 소프트락을 일으킵니다.
- **Evidence**: `game/scripts/field_director.gd:107-109`, `game/scripts/session.gd:290-299`, `game/scripts/main.gd:328-338`
- **Expected**: 저장 재시도 콜백은 이미 커밋 완료된 단계(`tick_rest`)를 멱등하게 건너뛰고 미완료 단계(`_drain_kills`)만 재시도해야 합니다.
- **Actual**: `rest == 1`에서 `tick_rest` 실패로 `_retry_rest`가 `retry_tasks`에 등록되고 `pending_kills`도 대기 중일 때, 사용자가 "다시 시도"를 눌러 `tick_rest`는 성공(`rest` 1→0, `phase = "hunt"`)했으나 `_drain_kills()`가 실패하면 `_retry_rest`가 큐 선두에 잔류합니다. 다음 재시도 시 `tick_rest`가 `phase != "rest"`로 무조건 `false`를 반환해 오류 모달에서 영구 탈출 불가(`rest > 1`이면 재시도마다 휴식 초 중복 차감)가 됩니다.
- **Impact**: 일시적 디스크 저장 실패 복구 메커니즘 자체가 영구 소프트락을 유발합니다.
- **Suggested Fix**: `pending_rest_ticks` 상태를 분리해 `tick_rest` 성공 시 즉시 0으로 차감하고, 재시도 함수에서는 `pending_rest_ticks > 0`일 때만 `tick_rest`를 호출한 뒤 `_drain_kills()`를 수행하세요.
- **Re-audit Method**: `tick_rest` 1회 실패→성공 + `_drain_kills` 1회 실패→성공 시나리오를 모의 디스크 오류로 주입하는 결정적 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: P0 최우선 차단 결함.

---

### [DBG-F003] `world.constrain_motion` 경계/깊은물 마진 진입 시 탈출 불가 영구 끼임(소프트락) (`CORE-04`)

- **Pass**: Debug
- **Pattern**: `DBG-002`, `TEST-001`
- **Area**: 물리 이동 제약·지형 충돌·교량 충돌체
- **Severity**: `Critical`
- **Status**: `Hold`
- **Summary**: 캐릭터가 교량 측면(충돌체 부재)이나 적 밀림으로 `deep` 수역·맵 경계 `radius` 마진 내부로 밀려 들어가면 `constrain_motion()`이 모든 방향에 `Vector3.ZERO`를 반환하고 `deep`에서 `speed = 0.0`이 곱해져 영구 이동 불가 소프트락에 빠집니다.
- **Evidence**: `game/scripts/world.gd:58-77`, `game/scripts/world/field_layout.gd:156, 158-179`, `game/scripts/world/terrain.gd:287-316`, `game/scripts/player.gd:299, 340-350`, `game/scripts/enemy.gd:163-167, 196-199`
- **Expected**: 교량 측면은 물리 충돌체로 이탈을 방지하고, 캐릭터가 어떤 경위로든 경계/깊은물 마진에 진입하더라도 안전 지형 방향으로 탈출할 수 있어야 합니다.
- **Actual**:
  1. 강 교량(`terrain.gd:287-306`)은 시각 난간만 있고 측면 충돌체가 없습니다.
  2. `constrain_motion()`(`world.gd:66-71`)은 이동 후 위치가 `_body_surface_clear(candidate, radius) == true`일 때만 이동을 허용하므로, 시작점이 마진 내부(플레이어 0.34m, 보스 최대 1.08m)로 1틱 이동량(~0.058m) 이상 진입하면 마른 땅으로 걸어 나와도 다음 스텝이 여전히 마진 안이어서 전 방향 `Vector3.ZERO`를 반환합니다.
  3. `deep` 셀에 닿으면 `surface.speed == 0.0`(`field_layout.gd:156`)이 이동·회피·넉백까지 0배로 곱해 완전 소프트락됩니다.
- **Impact**: 전투 중 밀림 또는 교량 통과 시 플레이어가 영구 끼임(귀환 표석 도달 불가·사망 전까지 진행 불가)에 빠지거나 보스가 영구 정지합니다.
- **Suggested Fix**: 시작점이 `!_body_surface_clear(start, radius)`일 때는 안전 지형과의 거리를 줄이거나 `walkable_at` 회복 방향의 탈출 이동을 허용하고, 탈출 시 `speed` 하한을 두며, 교량 양측 난간에 `StaticBody3D` 충돌체를 추가하세요.
- **Re-audit Method**: 경계 마진·깊은물 인접 좌표 및 교량 측면에서 플레이어/보스 이동·탈출을 검증하는 회귀 테스트를 `world_traversal_test.gd`에 추가합니다.
- **Owner**: Coder
- **Notes**: P0 최우선 차단 결함.

---

### [DBG-F004] 전 78종 몬스터 GLB의 `Idle`/`Run` 루프 모드 미설정으로 애니메이션 1회 재생 후 정지(슬라이딩) (`REND-01`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: 3D 애니메이션·GLB 임포트 계약 (런타임 실측 확인)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 78종 몬스터 GLB의 `Idle`/`Run` 클립에 `LOOP_LINEAR`가 설정되지 않아 대기·추적 시작 약 1초 뒤 끝 프레임에 고정되어 동상처럼 미끄러집니다.
- **Evidence**:
  - `game/scripts/monster_model.gd:81-90, 780-792` (대조: `game/scripts/player.gd:828-829`, `game/scripts/world/village.gd:52-53`)
  - `game/assets/models/**/*.glb.import` 210종 전수 검사 (`_subresources={}`, `loop_mode` 0/210)
  - 런타임 실측(`verifier`): `acorn_mouse.glb`(`Idle loop=0, len=1.17`, `Run loop=0, len=0.35`), `wheelback.glb`(`Idle loop=0, len=2.22`, `Run loop=0, len=0.88`)
- **Expected**: 모든 몬스터의 `Idle` 및 `Run` 애니메이션 클립은 `Animation.LOOP_LINEAR`로 연속 루프 재생되어야 합니다.
- **Actual**: GLB 임포트 기본값이 `Animation.LOOP_NONE(0)`인데 `monster_model.gd`가 `loop_mode`를 설정하지 않고 781행 `if next==pose and age>0 and next in ["Idle","Run"]: return`으로 재호출도 차단하여 1회 재생 후 정지합니다.
- **Impact**: 게임 내 전 78종(일반 60 + 중간보스 12 + 필드보스 6) 몬스터의 시각 품질과 동작 가독성이 심각하게 훼손됩니다.
- **Suggested Fix**: `monster_model.gd:build()`(86~89행)에서 `animator`의 `Idle`/`Run` 클립에 `clip.loop_mode = Animation.LOOP_LINEAR`를 일괄 지정(또는 `.glb.import` `_subresources` 루프 설정)하세요.
- **Re-audit Method**: 전 78종 몬스터 `MonsterModel` 인스턴스화 후 `Idle`/`Run` 클립의 `loop_mode == Animation.LOOP_LINEAR`를 단언하는 자동 테스트를 `enemy_test.gd` 또는 신규 테스트에 추가해 검증합니다.
- **Owner**: Coder
- **Notes**: P0 즉시 체감 결함.

---

### [DBG-F005] `character_outline.gdshader`의 Forward+ 이중 감마 변환으로 외곽선 색조 붕괴 및 720p 서브픽셀 클램핑 (`REND-02`)

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: Forward+ 셰이더 렌더링·외곽선 품질
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `: source_color` 유니폼에 수동 `pow(ink_color, vec3(2.2))`를 이중 적용해 Forward+에서 외곽선이 순흑색으로 붕괴하고, 월드 상한 `0.010`이 720p 직교 시야에서 0.48px 서브픽셀로 강제 축소됩니다.
- **Evidence**: `game/assets/models/character_outline.gdshader:5, 15-17, 22`, `game/project.godot:24`, `game/scripts/player.gd:122-123`
- **Expected**: Forward+ 기본 렌더러에서 의도된 남색 잉크(`#1c1f33`)가 정확히 표현되고, 720p 기준 외곽선 두께가 1px 안팎으로 안정적으로 렌더되어야 합니다.
- **Actual**:
  1. 5행 `uniform vec3 ink_color : source_color`가 Forward+(`OUTPUT_IS_SRGB == false`)에서 이미 Linear 변환됨에도 22행이 `pow(ink_color, vec3(2.2))`를 재적용해 선형 `~0.00006`의 순흑색으로 붕괴합니다.
  2. 15~17행 `physical_limit = 0.010`이 직교 `size=15.0`, 720p에서 `0.010 × 720 / 15 = 0.48px`로 `desired(0.82px)`보다 작아 강제 축소되며 MSAA 2X에서도 점선·깜빡임이 발생합니다.
- **Impact**: 주인공·NPC·몬스터 전원의 아트 디렉션(남색 잉크 외곽선)이 깨지고 720p에서 외곽선이 끊겨 보입니다.
- **Suggested Fix**: 22행을 `ALBEDO = ink_color;`로 단순화하고, `physical_limit`를 직교 15m 시야 기준 1px 이상(예: `0.022~0.028`)으로 조정하세요.
- **Re-audit Method**: 셰이더 수정 후 720p/1080p Forward+ GPU 실렌더 스크린샷에서 외곽선 색상과 연속성을 육안·픽셀 샘플링으로 재검증합니다.
- **Owner**: Coder
- **Notes**: 실제 GPU Forward+ 환경 확인 필수.

---

### [DBG-F006] GUI 소비를 무시하는 `Input` 직접 폴링으로 퀵버튼 클릭 시 오발 공격 및 `Space` 메뉴 닫기 시 회피 누수 (`CORE-02`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: 입력 라우팅·일시정지 해제 경계
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `player._physics_process()`가 GUI 소비 여부를 무시하고 전역 `Input`을 직접 폴링하며 `NOTIFICATION_UNPAUSED`가 `attack`만 보호해, 퀵버튼 클릭 시 공격 오발 및 `Space` 메뉴 닫기 시 회피 오발이 발생합니다.
- **Evidence**: `game/scripts/player.gd:247-249, 252-261, 288, 366, 373`, `game/scripts/hud.gd:385-387, 659-669`, `game/project.godot:33`
- **Expected**: HUD 버튼 클릭은 캐릭터 공격을 발동시키지 않아야 하며, 키보드(`Space`)로 메뉴를 닫은 프레임에 `dodge`나 스킬이 누수 발동되지 않아야 합니다.
- **Actual**:
  1. HUD 퀵버튼 4종(`Quickinventory`/`Quickskills`/`Quickmap`/`Quickpause`)이 `ACTION_MODE_BUTTON_RELEASE`인 반면 `player`는 마우스 다운 시점에 전역 `attack`을 폴링해 패널 오픈 직전 버튼 방향으로 공격을 오발합니다.
  2. 메뉴에서 포커스된 `Resume`/`Close` 버튼을 `Space`(`ui_accept`)로 닫으면 같은 프레임에 일시정지가 풀리며 `NOTIFICATION_UNPAUSED`가 보호하지 않는 `dodge`가 즉시 발동합니다.
- **Impact**: 쿨타임 낭비, 의도치 않은 회피 이동(위험 장판 진입), 조작감 저하가 상시 발생합니다.
- **Suggested Fix**: 전투 액션 입력을 `_unhandled_input()`에서 래치(latch)해 GUI가 소비한 클릭을 배제하고, `NOTIFICATION_UNPAUSED` 시 `dodge`·스킬 슬롯에도 release 대기 또는 1틱 입력 무시 가드를 적용하세요.
- **Re-audit Method**: 퀵버튼 마우스 클릭 및 `Space` 메뉴 닫기 시 공격/회피가 발동하지 않는 회귀 테스트를 `player_test.gd` 또는 통합 테스트에 추가합니다.
- **Owner**: Coder
- **Notes**: `DBG-F007`과 입력 파이프라인을 통합 설계하세요.

---

### [DBG-F007] `hud._input()` 선점 소비 및 LMB/`Space` 메뉴 단축키 재지정 허용으로 UI 클릭 불능·드롭다운 `Esc` 오동작·오류 모달 배후 입력 누수 (`CORE-03` / `UI-05`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: 키 리매핑·UI 입력 우선순위 (Common Finding — `core-controls` + `rendering-ui`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `hud._input()`이 GUI보다 먼저 단축키와 `ui_cancel`을 소비하고 `hud_settings.gd`가 LMB·`Space`의 메뉴 단축키 바인딩을 허용해, UI 클릭 불능·드롭다운 `Esc` 오동작·저장 오류 모달 배후 메뉴 조작이 발생합니다.
- **Evidence**: `game/scripts/hud.gd:220-250`, `game/scripts/hud_settings.gd:66-81`, `game/scripts/main.gd:298-338`
- **Expected**: 리매핑으로 메뉴 UI 조작이 마비되지 않아야 하고, 열린 드롭다운에서 `Esc`는 드롭다운만 닫으며, 최상위 저장 오류 모달(`error_layer`) 활성 중에는 배후 메뉴 입력이 완전 차단되어야 합니다.
- **Actual**:
  1. `hud_settings.gd:74-77`이 `inventory`/`skills`/`map`에 LMB(`button_index == 1`) 바인딩을 허용하고, `hud._input()`이 GUI 버튼 클릭보다 먼저 소비해 모든 메뉴 버튼 클릭이 불능화됩니다.
  2. `hud_settings.gd:70` 예약 키에 `KEY_SPACE`가 누락되어 메뉴 단축키에 `Space` 지정 시 포커스 버튼 실행 대신 패널 전환/닫기가 선점됩니다.
  3. `ItemFilter`(`OptionButton`) 팝업 중 `Esc`를 누르면 드롭다운 대신 모달 전체가 닫힙니다.
  4. `main.gd:304` `error_layer`(layer 100) 표시 중에도 `I`/`K`/`M`/`Esc`로 배후 메뉴를 조작할 수 있습니다.
- **Impact**: 사용자가 설정 화면에서 스스로 마우스/키보드 조작 불능 상태에 빠지거나 저장 오류 복구 중 상태가 꼬일 수 있습니다.
- **Suggested Fix**: UI 단축키(`inventory`, `skills`, `map`, `interact`)의 LMB 및 `KEY_SPACE` 바인딩을 차단하고, `hud._input()`의 패널 토글/`ui_cancel`을 `_unhandled_input()`으로 이동하거나 열린 `PopupMenu` 및 `error_layer` 활성 검사를 선행하세요.
- **Re-audit Method**: LMB/`Space` 재지정 거부, `OptionButton` 팝업 중 `Esc` 동작, `error_layer` 표시 중 단축키 차단 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: 2명의 감사원이 독립 식별한 Common Finding입니다.

---

### [DBG-F008] 오르막/능선에서 갈퀴(`_hook`) 및 근접 시야선(`_has_clear_path`)이 보행 지면(Layer 1)에 막혀 사거리 절단·판정 누락 (`CORE-05`)

- **Pass**: Debug
- **Pattern**: `DBG-002`, `TEST-001`
- **Area**: 3D 지형 레이캐스트·전투 판정
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 보행 가능 경사 지면(`SlopingTerrainCollision`)이 벽과 동일한 Layer 1에 배치된 상태에서 `player._hook()`과 `_has_clear_path()`가 수평/직선 단일 레이캐스트를 사용해 오르막·능선에서 공격이 지면에 차단됩니다.
- **Evidence**: `game/scripts/player.gd:551-554, 635-645`, `game/scripts/world/collision_surface.gd:24-35`, `game/scripts/world/height.gd:4` (대조: `game/scripts/enemy.gd:331-349`)
- **Expected**: 벽이나 장애물이 없는 보행 가능 오르막/능선에서는 갈퀴(`hook`), 강타/파동(`nova`), 창(`spear`)이 정상 사거리와 판정을 유지해야 합니다.
- **Actual**: 지형 높이가 최대 4.9m인데 `player._hook()`이 수평 벡터(`y=0`)로 `y+0.72` 높이에서 6.0~8.1m 단일 레이를 쏘므로 0.72m 이상 오르는 모든 오르막에서 지면에 부딪혀 사거리가 1~2m로 절단됩니다. `enemy.gd:331-349`는 `ground_point()` 기반 1.1m 분할 레이로 해결했으나 `player.gd`에는 누락되었습니다.
- **Impact**: 고저차가 큰 숲/사막/설산/화산에서 언덕 위 적을 상대로 갈퀴·근접 기술이 빈번하게 불발합니다.
- **Suggested Fix**: `player._hook()`과 `_has_clear_path()`에도 `terrain_world.ground_at()` 기반 분할 레이캐스트를 적용하거나, 보행 지면과 벽/장애물의 충돌 레이어를 분리하세요.
- **Re-audit Method**: 경사로(오르막/능선) 위 적 대상 `hook`/`spear`/`nova` 명중 회귀 테스트를 `combat_expansion_test.gd` 또는 `player_test.gd`에 추가합니다.
- **Owner**: Coder
- **Notes**: `DBG-F009`의 지팡이 오르막 클리핑과 근본 원인(Layer 1 공유)이 같습니다.

---

### [DBG-F009] 투사체(`volley`/`staff`/`bow`) 근접 발사 시 3발 전탄 증발, 지팡이 지면 클리핑 소멸 및 역방향 발사 (`CORE-06`)

- **Pass**: Debug
- **Pattern**: `DBG-002`, `TEST-001`
- **Area**: 원거리 투사체 발사·조준 판정
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `volley` 3발 루프 전 단일 레이 조기 반환으로 전탄 증발이 발생하고, 오르막에서 `staff` 끝이 지면 아래로 들어가 불발되며, `_shot_direction()`의 `chest` 기준 `along` 계산으로 근접 적에게 역방향 발사가 발생합니다.
- **Evidence**: `game/scripts/player.gd:557-596, 599-618`
- **Expected**: `volley`의 각 탄환이 독립적으로 발사·판정되고, 오르막에서도 지팡이 투사체가 지면에 막혀 증발하지 않으며, 모든 투사체는 항상 플레이어 전방 목표를 향해 발사되어야 합니다.
- **Actual**:
  1. `player.gd:565-583`: `spread = [-17°, 0°, +17°]` 루프 전 단일 `chest → origin` 레이가 근접 적 1명에 걸리면(`pierce == 0`) 580행 `return`으로 나머지 2발을 포기하고 6초 쿨타임만 소모합니다.
  2. `player.gd:562-583`: `staff` `origin`이 `WeaponGrip` 전방 1.17m+여서 오르막 지면 아래로 들어가면 벽 충돌로 오판해 불발합니다.
  3. `player.gd:603-618`: `_shot_direction()`이 `along`을 `chest` 기준으로 계산해 `origin`보다 가까운 적에게 `destination`이 `origin` 뒤에 놓이며 뒤로 발사됩니다.
- **Impact**: 원거리 무기(활·지팡이)와 파편 사격 스킬의 근접전·경사로 신뢰성이 심각하게 떨어집니다.
- **Suggested Fix**: 근접 장애물·피격 검사를 각 탄환 루프 내부로 이동하고, `origin.y`를 `ground_at(origin) + 0.35` 이상으로 클램프하며, `_shot_direction()`을 `origin` 기준(또는 `along > origin.distance_to(chest)`)으로 보정하세요.
- **Re-audit Method**: 근접 적 정면 `volley` 3발 생성, 오르막 `staff` 발사, 초근접 적 대상 투사체 전방 벡터(`dot(facing) > 0`) 검증 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: P0 전투 핵심 결함.

---

### [DBG-F010] 검색 입력·모든 메뉴 클릭마다 모달·`LineEdit`·3D `SubViewport`(`hero.glb` 40k tris) 전체 파괴·재생성 (`UI-01`)

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: UI 렌더링 아키텍처·IME 안정성·성능
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 검색 입력과 모든 사소한 메뉴 클릭이 `_drop_modal()`을 통해 전체 모달, `LineEdit`, MSAA 2X 3D `SubViewport`(40,756 tris `hero.glb` + 39본 `AnimationTree`)를 전면 파괴·재생성하여 한글 IME 조합 깨짐과 프레임 스터터를 유발합니다.
- **Evidence**: `game/scripts/hud.gd:112-158, 320-352, 570-574, 714-716, 755-757, 799-802`, `game/scripts/hud_inventory.gd:104-106`, `game/scripts/hud_growth.gd:74-81`, `game/scripts/hud_hero_preview.gd:13-76`, `game/scripts/hud_skill_graph.gd:64-66`
- **Expected**: 검색 입력 중 `LineEdit` 인스턴스가 유지되어 한글 IME 조합이 끊기지 않아야 하며, 아이템/스킬 선택 시 `SubViewport`와 3D 캐릭터 씬을 재사용해 부분 갱신해야 합니다.
- **Actual**: `CatalogSearch.text_changed`, 아이템 클릭(`_choose`), 재료 토글(`_toggle_material`), 상세 펼치기(`_toggle_details`), 스킬 선택(`_select`)마다 전체 모달이 `queue_free()` 후 재생성됩니다. 또한 `open_panel()`이 `wallet_state`를 동기화하지 않아 패널 오픈 직후 첫 `refresh()` 시 추가 풀 리렌더가 발생합니다.
- **Impact**: 한국어 기본 게임에서 장비 검색 IME 입력이 깨지고, 메뉴 탐색마다 3D 프리뷰가 0프레임 리셋되며 스터터가 발생합니다.
- **Suggested Fix**: `LineEdit`·목록·상세 패널과 `SubViewport` 프리뷰를 유지·부분 갱신 구조로 분리하고(장비/스킬 변경 시에만 `hero.configure_build()` / `preview.replay()` 호출), `open_panel()` 시 `wallet_state`를 동기화하세요.
- **Re-audit Method**: 검색어 변경 및 아이템/스킬 선택 시 `LineEdit`·`SubViewport`의 `get_instance_id()`가 동일하게 유지되는 회귀 테스트를 `tests/ui_workshop.gd`에 추가하고 Windows 한글 IME 수동 입력으로 재확인합니다.
- **Owner**: Coder
- **Notes**: P1 핵심 UI 결함.

---

### [DBG-F011] `canvas_items`+`expand` 스트레치와 반응형 분기 충돌 및 `tests/ui_workshop.gd`의 테스트-런타임 계약 괴리 (`UI-03`)

- **Pass**: Debug
- **Pattern**: `TEST-001`, `BUILD-001`
- **Area**: 해상도 스케일링·반응형 레이아웃·UI 테스트 신뢰성
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `project.godot`의 `canvas_items`+`expand` 설정으로 인해 실제 800×600 창에서도 논리 뷰포트가 1280×720 아래로 내려가지 않아 반응형 분기가 사문화되고 62.5% 일괄 축소로 가독성이 붕괴하지만, `tests/ui_workshop.gd`가 `content_scale_size`를 인위 덮어써 이 결함을 은폐했습니다.
- **Evidence**: `game/project.godot:12-15`, `game/scripts/hud.gd:304-309, 693-695`, `game/scripts/hud_workshop.gd:13`, `game/scripts/hud_art.gd:47-51`, `game/scripts/area_map.gd:91, 138`, `tests/ui_workshop.gd:166-167`, `designs.md:20, 92`
- **Expected**: 실제 `800×600` 창에서 반응형 좁은 레이아웃 분기가 정상 발동해 가독성이 유지되어야 하며, UI 테스트는 실제 런타임 스케일 계약을 그대로 검증해야 합니다.
- **Actual**:
  1. `canvas_items`+`expand`에서 `800×600` 창은 `scale=0.625`, 논리 크기 `1280×960`이 되어 `screen.size.x < 1050`·`content_width() < 650`·`view.x < 1020`·`AreaMap size.x < 490` 분기가 전혀 작동하지 않으며, 12px 라벨이 물리 7.5px로 뭉개집니다.
  2. `hud_art.gd:47`은 720p에서도 `factor = 720/780 = 0.923` 비정수 축소를 적용합니다.
  3. `tests/ui_workshop.gd:166-167`이 `root.content_scale_size = Vector2i(800, 600)`을 인위 덮어써 실제 런타임과 다른 조건에서 통과했습니다.
- **Impact**: `designs.md:20` 검증 대상 해상도인 `800×600`에서 UI 가독성이 붕괴하며, 기존 UI 테스트가 이를 탐지하지 못합니다.
- **Suggested Fix**: 창 크기 기반 반응형 전환을 위해 `window/stretch/mode="disabled"`(+DPI 스케일)로 전환하거나 물리 창 크기(`DisplayServer.window_get_size()`) 기준 `content_scale_factor` 하한을 두고, `hud_art.gd:47` 기준 높이를 `720.0`으로 맞추며, `tests/ui_workshop.gd:166-167`이 실제 런타임 스케일 설정을 우회하지 않도록 수정하세요.
- **Re-audit Method**: 실제 창 크기 `800×600`, `1280×720`, `1920×1080`에서 반응형 분기 진입 여부와 최소 물리 폰트 크기 측정 테스트를 실행합니다.
- **Owner**: Coder
- **Notes**: `XPF-F001` Cross-Pass Conflict 대상입니다.

---

### [DBG-F012] `tests/area_map.gd:55` 노후 테스트 실패 방치 및 핵심 회귀·패키징 테스트 4종의 `build.py` QA/CI 누락 (`VERIFIER-TEST-01`)

- **Pass**: Debug
- **Pattern**: `BUILD-001`, `TEST-001`
- **Area**: 빌드·CI 품질 게이트·테스트 스위트 정합성
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `IMPLEMENTATION_SUMMARY.md:42`에서 검증 근거로 인용되는 `tests/area_map.gd`가 실제로 FAIL 상태이며, 핵심 안전·패키징·누수·와이드 UI 테스트 4종이 `scripts/build.py` QA/smoke에서 누락되어 CI에서 실행되지 않습니다.
- **Evidence**: `tests/area_map.gd:55`, `IMPLEMENTATION_SUMMARY.md:42`, `scripts/build.py:24-34, 116-141`, `game/tests/save_guard_test.gd`, `tests/packaged_glyphs.gd`, `tests/audio_shutdown.gd`, `tests/ui_workshop_wide.gd`
- **Expected**: 문서에 인용된 모든 테스트가 현재 0.3.0 규격에 맞게 통과하고, 크로스 프로세스 락·패키지 무결성·오디오 누수·와이드 UI 회귀 테스트가 CI 빌드 게이트에 통합 실행되어야 합니다.
- **Actual**:
  1. `tests/area_map.gd:55`가 v0.2.0 규격(`Vector2(128,112)`, landmark 4개)을 단언해 `ERROR: Expanded chart and its landmarks`로 실패합니다.
  2. `game/tests/save_guard_test.gd`, `tests/packaged_glyphs.gd`, `tests/audio_shutdown.gd`, `tests/ui_workshop_wide.gd` 4종이 `scripts/build.py:24-34` `QA` 및 `smoke()`(`116-141`)에 등록되지 않았습니다.
- **Impact**: CI가 녹색(PASS)이어도 세이브 락 회귀, 오디오 종료 누수, 패키지 내 SVG 로드 실패 및 `.mcp` 혼입을 전혀 탐지하지 못합니다.
- **Suggested Fix**: `tests/area_map.gd`를 v0.3.0 규격(`256×224`, 5명소, 개울·목교·2차 중간보스 검증 포함)으로 갱신해 `QA`에 편입하고, `save_guard_test.gd`, `audio_shutdown.gd`, `ui_workshop_wide.gd`를 `build.py` `QA`에, `packaged_glyphs.gd`를 `build.py` `smoke()`에 편입하세요.
- **Re-audit Method**: `python scripts/build.py --test --smoke` 실행 로그에서 신규 편입 5종 테스트가 모두 실행·PASS함을 확인합니다.
- **Owner**: Coder
- **Notes**: `SEC-F002` 및 `XPF-F002`와 직접 연결됩니다.

---

### [DBG-F013] 회피(`dodge`)·돌진(`rush`) 중 적 충돌 마스크(Layer 4) 유지로 포위 시 제자리 끼임 및 돌진 차단 (`CORE-07`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 전투 이동·충돌 레이어
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `dodge` 무적 구간 및 `rush` 돌진 구간에도 플레이어 `collision_mask`에 적 레이어(Layer 4)가 유지되어 포위 시 탈출 불가·돌진 즉시 정지가 발생합니다.
- **Evidence**: `game/scripts/player.gd:94, 450-472`, `game/scripts/enemy.gd:91-92`, `game/data/combat_moves.gd:12, 18`, `designs.md:63`
- **Expected**: 회피는 벽에서만 이동을 종료하며(`designs.md:63`), 적 무리에 포위되었을 때 회피/돌진으로 빠져나올 수 있어야 합니다.
- **Actual**: 어려움/불지옥(동시 32~40마리)에서 적 몸통(`CylinderShape3D`)에 둘러싸이면 회피가 제자리에서 1.3초 쿨타임만 소모하고 `rush`(3.6m)도 첫 적 앞에서 즉시 멈춥니다.
- **Impact**: 고난이도 밀집 전투에서 회피·돌진 기술의 핵심 유틸리티가 무력화됩니다.
- **Suggested Fix**: `dodge` 활성 구간(및 `rush` 활성 구간)에는 `collision_mask`에서 Layer 4를 일시 제외하고 종료 시 복원하세요.
- **Re-audit Method**: 적 4마리로 플레이어를 사방 포위한 상태에서 `dodge`/`rush` 호출 시 탈출 거리 확보를 검증하는 단위 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: 벽(Layer 1) 충돌은 유지되어야 합니다.

---

### [DBG-F014] 몬스터 `zone()` 공격의 벽 관통(시야선 미검사) 및 무한 추적(리시 부재) / 안전지대 원거리 일방 사격 (`CORE-08`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 몬스터 AI·전투 공정성
- **Severity**: `Minor`
- **Status**: `Needs Fix` (`Needs Spec Clarification` 병행 — 안전지대 어그로 정책)
- **Summary**: 몬스터 `zone()` 공격이 벽 시야선을 검사하지 않아 벽 너머 비대칭 피격이 발생하고, `home` 기준 추적 리시가 없어 보스를 입구 안전지대 앞까지 유인해 일방 사격할 수 있습니다.
- **Evidence**: `game/scripts/enemy.gd:151-158, 215-234, 358-359`, `game/scripts/monster_attack.gd:275-285` (대조: `game/scripts/player.gd:546`, `game/scripts/enemy.gd:344-348`)
- **Expected**: 근접/원점형 적 공격은 벽에 차단되어야 하며, 보스/일반 몬스터가 공터를 지나치게 벗어나 안전지대 치즈 공략에 무방비로 노출되지 않아야 합니다.
- **Actual**: 바위/폐허 뒤 적이 벽 너머 발밑에 `poison`/`sand`/`ice`/`eruption`/`hammer`/`follow`/`cleave`를 적중시키며, 보스를 90m 떨어진 입구 `SAFE_RADIUS(4m)` 앞까지 끌어와 원거리 무피해 사격이 가능합니다.
- **Impact**: 벽을 끼고 싸울 때 불공정 피격이 발생하고, 반대로 보스전 난이도를 무피해로 우회할 수 있습니다.
- **Suggested Fix**: `enemy.seek()` 공격 개시 시 시야선 검사(원점형 근접 `zone` 벽 차단)와 `home` 기준 최대 추적 리시를 도입하고, 안전지대 원거리 어그로 정책을 확정해 반영하세요.
- **Re-audit Method**: 벽 차폐 상태의 적 `zone` 공격 비발동/비적중 및 리시 한계 초과 시 귀환 검증 테스트를 추가합니다.
- **Owner**: Architect / Coder
- **Notes**: 안전지대 내 원거리 공격 제한 여부와 리시 거리는 Section 9 확인 필요.

---

### [DBG-F015] 몬스터 패턴 타이밍·텔레그래프·지형 불일치 (`CORE-09`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 보스/몬스터 공격 패턴·텔레그래프 정확성
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 일부 보스/몬스터 패턴에서 공격 판정이 `"Recover"` 포즈 구간까지 연장되거나, 소진 후 허위 회복 예고, 벽 너머 분열탄, 감속 시 본체-폭발 지점 괴리, 얼음 기둥 지형 미접지가 발생합니다.
- **Evidence**: `game/scripts/enemy.gd:267-277, 381, 395-399, 412, 451, 457-460, 513-516, 536-537, 545-549, 568-575, 606-626`
- **Expected**: 모든 패턴의 텔레그래프·애니메이션 포즈·실제 피격 위치·생성 구조물이 지형과 타이밍에 정확히 동기화되어야 합니다.
- **Actual**:
  1. `bellows`(`568-575`, `duration=0.30` 후 `Recover` 전환 vs 2차 외곽 파동 `delay+0.44`), `timber_sweep`(`457-460`), `sand_guard`(`395,399`), `owl_swoop`(`412`), `ember_tail`(`451`)에서 회복 포즈 중 후속타 발동.
  2. `lamplighter`(`"heal"`, `547-549`)가 `support_charges > 0` 검사 없이 3회 소진 후에도 빈 녹색 회복 예고를 계속 표시.
  3. `spark`(`"fork"`, `513-515`)가 주 탄환이 벽에 막혀도 항상 `origin + facing * 3.0`에서 분열 2발 생성.
  4. `catfish`(`"breach"`, 늪지 0.60x 감속)가 `0.88s` 동안 최대 4.75m만 이동하나 폭발 장판은 6.1m `target`에 고정 발동해 1.5~3m 어긋남.
  5. `ice_ram`의 `place_pillar(target + facing * 1.05)`(`537, 606-626`)가 `ground_point()`·`walkable_at()` 검증 없이 경사에서 부양/매몰되거나 깊은 물에 생성.
- **Impact**: 플레이어가 보스 회복 타이밍을 보고 진입했다가 피격당하거나 허위/어긋난 텔레그래프로 오판합니다.
- **Suggested Fix**: `active_duration`을 마지막 자식 `Mark` 종료 시점에 맞추고, `"heal"`에 `support_charges > 0` 가드 추가, `fork` 분열점 벽 클램프, `breach`/`burrow` 도착점 동기화, `place_pillar()` 지면 접지·통행 가능 검증을 적용하세요.
- **Re-audit Method**: 각 5개 패턴의 타이밍/충전/충돌/접지 불변식을 `enemy_test.gd`·`ecology_test.gd`에 회귀 테스트로 추가합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [DBG-F016] 갈퀴(`hook`) 당기기 시 경사로 오르막 즉시 정지 및 내리막 공중 부양 (`CORE-10`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 경사로 물리·넉백/끌어당김 이동
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `enemy.take_hit()`의 `pull` 처리가 지면 높이 보정과 법선 슬라이딩 없이 수평 `move_and_collide(motion)`을 1회 호출해 오르막에서 즉시 걸리고 내리막에서 허공으로 순간이동합니다.
- **Evidence**: `game/scripts/enemy.gd:663-668` (대조: `game/scripts/player.gd:737-767`)
- **Expected**: 갈퀴 당기기가 경사면을 따라 매끄럽게 이동하며 지면에 접지되어야 합니다.
- **Actual**: `motion = flat(pull).limit_length(2.0)`(`y=0`)을 단발 호출해 오르막 경사면에 걸려 거의 끌려오지 않고 내리막에서는 공중에 뜬 뒤 낙하합니다.
- **Impact**: 경사로가 많은 필드에서 갈퀴(Q)의 핵심 기능(적 끌어당기기)이 일관되지 않게 동작합니다.
- **Suggested Fix**: `player.apply_knockback()`과 동일한 분할 스텝 + `ground_at` 높이 보정 + `floor_max_angle` 슬라이딩·`apply_floor_snap()`을 적용하세요.
- **Re-audit Method**: 오르막/내리막 경사로에서 `enemy.take_hit()` `pull` 호출 후 이동 거리와 지면 접지 오차를 테스트합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [DBG-F017] 사망 연출(0.62초) 중 입력·귀환·메뉴·전리품 습득 잠금 누수 (`CORE-11` / `LOOP-03`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `DBG-002`
- **Area**: 사망 상태 머신·입력 차단 (Common Finding — `core-controls` + `loop-scenario`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `player.hp <= 0` 직후 0.62초 사망 연출 동안 입력·귀환·메뉴 열기·전리품 습득이 차단되지 않고 치명타 즉사 시 `combat_lock`도 설정되지 않습니다.
- **Evidence**: `game/scripts/main.gd:159-174, 203-231, 275-284`, `game/scripts/player.gd:275-280, 725-728`, `game/scripts/field_director.gd:90, 241-251`
- **Expected**: `player.hp <= 0`가 된 순간부터 마을 복귀 완료 전까지 모든 메뉴·상호작용·귀환 입력과 전리품 자동 습득이 차단되어야 합니다.
- **Actual**: 사망 연출 0.62초 동안 `main.transitioning`이 `false`이고 `"death"` 큐가 `combat_lock`을 설정하지 않아(`main.gd:276`), `I`/`K`/`M`/`Esc`로 메뉴를 열어 사망 타이머를 무기한 정지하거나 `F`로 상자 열기/귀환(`DBG-F001` 유발 가능)을 실행하고 시체 주변 전리품을 계속 습득합니다.
- **Impact**: 사망 직후 상태 전이 경합(`DBG-F001` 소프트락 연계) 및 비정상 상태(사망 중 메뉴 조작·전리품 습득)가 발생합니다.
- **Suggested Fix**: `main._unhandled_input()`, `main._physics_process()`, `field_director._collect_nearby()`에 `player.hp <= 0` 가드를 추가하고, `_player_cue`의 `combat_lock` 조건에 `"death"`를 포함하세요.
- **Re-audit Method**: 사망 연출 중 `I`/`K`/`M`/`Esc`/`F` 입력과 드롭 근접 시 모두 무시되는 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: 2명의 감사원이 독립 식별한 Common Finding입니다.

---

### [DBG-F018] 보물상자 상호작용 기준점(`cache.pos`)과 실제 상자 모델(`-1.4m` 북쪽) 및 2D/3D 거리 판정 불일치 (`FIELD-01`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 월드 상호작용·공간 판정 정합성
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 보물상자 3D 메시·충돌체는 `cache.pos + (0, -1.4)`에 배치되나 프롬프트(`cache_near`)는 `cache.pos` 기준 2D `<= 2.0m`, 열기(`_open_nearby_cache`)는 3D `<= 2.5m`를 검사합니다.
- **Evidence**: `game/scripts/world/fields.gd:473-509`, `game/scripts/world.gd:219-224`, `game/scripts/main.gd:237-247`
- **Expected**: 상자 프롬프트와 `F` 상호작용 실행이 실제 보물상자 3D 모델 중심 좌표 및 동일한 거리 공식 기준으로 일치해야 합니다.
- **Actual**: 실제 상자 북쪽/뒤쪽 면에 밀착(`p + (0, -2.1)`)하면 `cache.pos`와의 거리가 2.1m > 2.0m가 되어 프롬프트가 뜨지 않고, 반대로 상자 남쪽 3.4m 떨어진 허공에서 열 수 있습니다. 경사면에서는 2D/3D 판정 불일치도 발생합니다.
- **Impact**: 보물상자 앞에서 상호작용이 안 되거나 멀리 떨어진 허공에서 열리는 어색한 조작감이 생깁니다.
- **Suggested Fix**: `cache_near`와 `_open_nearby_cache`가 실제 상자 중심 좌표(`cache.pos + Vector3(0, 0, -1.4)` 또는 상자 모델을 `cache.pos`에 배치)와 동일한 2D 거리 판정을 공유하도록 통일하세요.
- **Re-audit Method**: 18개 전체 보물상자의 사방 4방향 밀착 좌표에서 프롬프트 표시와 열기 실행이 100% 일치하는지 `world_test.gd`에서 검증합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [DBG-F019] 필드 지형·식생 렌더링 성능 병목 및 외곽 나무·랜드마크 구조물 충돌체 누락 (`REND-03`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 3D 렌더링 성능·월드 충돌체 누락
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `WalkableRidge`가 120,520삼각형 단일 메시로 비청킹 제출되고 `Terrain`과 중복 오버드로우되며, `fields.gd:37,47`의 구 v0.1.0 `±17.2×15.5` 가드 및 `g.solid()` 누락으로 외곽 나무와 대형 랜드마크가 그대로 관통됩니다.
- **Evidence**: `game/scripts/world/terrain.gd:85-106, 126-158`, `game/scripts/world/fields.gd:21-68, 197-218, 520-525, 575-632`, `game/scripts/world/village_prop.gdshader:38-47`
- **Expected**: 시야 컬링이 가능한 청크 지형·적정 식생 렌더 비용을 유지하고, 모든 외곽 나무와 대형 랜드마크 구조물이 물리 충돌체를 가져야 합니다.
- **Actual**:
  1. `WalkableRidge`(`262×230×2 = 120,520` tris)가 청킹·LOD 없이 매 프레임 전 정점·그림자 패스에 제출되고 `y=-0.08` 아래 `340×310` `Terrain` 평면이 동일 `landscape.gdshader`로 전 화면 오버드로우를 유발합니다.
  2. `_groves()`가 `field_broadleaf_*.glb`(7,376 tris) 수백~천여 그루를 `occluding=true`(프래그먼트 `discard`로 Early-Z 비활성) + `visibility_range_end` 미설정으로 배치하고 1,500+ `CollisionShape3D`를 단일 `StaticBody3D`에 추가합니다.
  3. `fields.gd:37,47`의 구 `absf(pos.x) < 17.2 and absf(pos.z) < 15.5` 가드 때문에 `outer_ruins()`(`±100, ±65`)의 1.45배 나무에 충돌체가 누락되고, `belfry`, `ruin`, `water_gate`, `furnace`, `rocks`, `crystal`, `basalt`(`fields.gd:57-218`)는 `g.solid()` 호출이 전혀 없습니다.
- **Impact**: 플레이어가 종루·유적·수문·용광로·바위·외곽 나무를 유령처럼 관통하며, 활엽수 밀집 필드에서 불필요한 GPU 정점·그림자·Early-Z 비용이 누적됩니다.
- **Suggested Fix**: `fields.gd:37,47`의 구 크기 가드를 현재 `256×224` 필드 경계에 맞게 수정하고 대형 랜드마크에 `g.solid()`를 추가하며, `WalkableRidge` 청킹(`32×32m`)·외곽 테두리 `Terrain` 분리·그로브 `visibility_range_end`/비차폐 재질 분리를 적용하세요.
- **Re-audit Method**: 외곽 소지역 나무 및 랜드마크 좌표의 충돌체 존재를 `world_test.gd`에서 검증하고, 수정 전후 드로우콜/정점/p95 프레임 타임을 `runtime_benchmark.gd`로 비교합니다.
- **Owner**: Coder
- **Notes**: 충돌체 누락 수정 시 `forest_paths.gd` 등 이동 경로 회귀 테스트를 반드시 재실행해 통로 막힘이 없음을 확인하세요.

---

### [DBG-F020] 지도 텍스처 캐시 매 출정 미스(129k 픽셀 동기 래스터화), 10Hz 스냅샷 낭비 및 프리뷰/월드 톤매퍼 불일치 (`REND-04`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 런타임 CPU/렌더링 효율·색감 일관성
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `area_map.gd` 캐시 키가 매 출정마다 새로 생성되는 텍스처의 `instance_id`에 의존해 항상 미스하며, 닫힌 지도 10Hz 스냅샷 호출·비표시 POI 매 프레임 재그리기·프리뷰/월드 톤매퍼 불일치가 존재합니다.
- **Evidence**: `game/scripts/area_map.gd:96-131`, `game/scripts/main.gd:164-201`, `game/scripts/guardian_poi.gd:12-13`, `game/scripts/world.gd:162`, `game/scripts/hud_hero_preview.gd:36`
- **Expected**: 결정적 지형 지도는 지역별로 1회 캐시되고, 지도가 닫혀 있거나 POI가 비표시일 때 불필요한 갱신을 생략하며, 프리뷰와 본편 톤매퍼가 일치해야 합니다.
- **Actual**: 매 원정 첫 `M` 오픈 시 메인 스레드에서 `384×336 = 129,024`픽셀을 GDScript로 재계산해 프레임 히치가 발생하고, `main.gd:165,198`이 지도 비표시 중에도 초당 10회 `AREA_MAP.snapshot()`을 호출하며, `guardian_poi.gd:12-13`이 마을에서도 매 프레임 `queue_redraw()`를 호출합니다. 또한 월드는 `TONE_MAPPER_LINEAR`, 프리뷰는 `TONE_MAPPER_FILMIC`을 사용합니다.
- **Impact**: 첫 지도 오픈 시 프레임 히치, 평시 불필요한 CPU 오버헤드, 장비 프리뷰-본편 색감 괴리가 발생합니다.
- **Suggested Fix**: 지도 텍스처를 `region` 키로 캐시하고, `AREA_MAP.snapshot()`을 지도 패널 오픈/갱신 시에만 생성하며, `guardian_poi.gd`는 `visible and is_instance_valid(director)`일 때만 재그리기하고, 프리뷰/월드 톤매퍼를 통일하세요.
- **Re-audit Method**: 동일 지역 2회 출정 시 지도 텍스처 캐시 히트 검증 및 톤매퍼 일치 확인으로 재감사합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [DBG-F021] `normal_runs`/`route.drops` 무제한 누적 및 휴식 구간 매초 동기 디스크 저장(30회/주기) (`SAVE-02` / `INV-01(4)`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 세이브 크기 증가·디스크 I/O·드롭 관리 (Common Finding — `loop-scenario` + `items-economy`)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `normal_runs`와 `route.drops`에 정리·상한 정책이 없어 장기 플레이 시 세이브 파일과 3D 씬이 무한 비대화되고, 보스 처치 후 30초 휴식 동안 매초 전체 세이브 동기 쓰기+재읽기를 30회 반복합니다.
- **Evidence**: `game/scripts/session.gd:159-198, 290-299`, `game/scripts/field_director.gd:48, 97-105, 115-120, 211-251`, `game/scripts/slot_store.gd:106-122`, `game/scripts/main.gd:88`
- **Expected**: 만료된 이전 원정의 `normal_runs`가 정리되고 `route.drops`에 상한/토스트 쓰로틀이 있으며, 휴식 틱은 과도한 매초 동기 디스크 쓰기를 유발하지 않아야 합니다.
- **Actual**: 출정마다 새 24자리 hex `field_id`가 생성되어 분절 구간이 영구 누적되고, 가방 만원 시 미수집 드롭이 세이브·3D 노드로 무한 누적되며 1.5m 내 미수집 드롭마다 3초 간격 `BAG_FULL` 토스트를 반복 발행합니다. 휴식 30초 동안 매초 전체 직렬화·SHA-256·파일 쓰기·재읽기·`ui_state()` 재계산이 30회 발생합니다.
- **Impact**: 장기 세이브 I/O 지연, SSD 불필요 쓰기 누적, 휴식 중 프레임 미세 끊김 및 토스트 스팸이 발생합니다.
- **Suggested Fix**: `start_slot()`/`act("return")` 시 만료 원정 `normal_runs`를 정리하고, `tick_rest`를 5초 단위 또는 휴식 종료/귀환/처치 시점 일괄 커밋으로 완화하며, `route.drops` 상한 정책과 `BAG_FULL` 토스트 쓰로틀을 도입하세요.
- **Re-audit Method**: 다회 출정·귀환 후 `normal_runs` 크기 상계, `route.drops` 상한, 휴식 30초당 `slot_store.commit()` 호출 횟수 감소 검증 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: 2명의 감사원이 `route.drops` 무제한 누적을 독립 식별했습니다.

---

### [DBG-F022] `slot_store.commit()`의 비원자적 교체(`remove_absolute` 후 `rename_absolute`) 및 실패 시 `.tmp` 잔존 (`SAVE-03`)

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 파일 영속성·Windows 파일 시스템 안정성
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 비활성 뱅크를 먼저 삭제한 뒤 `.tmp`를 이름 변경하는 비원자적 교체로 인해 Windows 백신/인덱서 일시 잠금 시 비활성 뱅크가 소실될 수 있으며, 검증 실패 시 `.tmp` 파일이 삭제되지 않습니다.
- **Evidence**: `game/scripts/slot_store.gd:116-122`
- **Expected**: 2세대 뱅크 교체 중 일시적 I/O 실패가 발생하더라도 기존 뱅크 파일이나 임시 파일 찌꺼기 없이 안전하게 복구되어야 합니다.
- **Actual**: `DirAccess.remove_absolute(path)` 성공 후 `DirAccess.rename_absolute(temp_path, path)`가 실패하면 비활성 뱅크가 사라진 단일 복사본 상태가 되며, 116행 `_read(temp_path) != data` 실패 시 `temp_path`가 디스크에 남습니다.
- **Impact**: Windows 환경에서 저장 신뢰성(2세대 뱅크 이중화)이 저하될 수 있습니다.
- **Suggested Fix**: 검증 실패 시 `temp_path`를 제거하고, `rename_absolute` 실패 시 짧은 재시도 또는 기존 뱅크 백업 유지 후 교체하는 안전한 순서를 적용하세요.
- **Re-audit Method**: 실패 경로에서 `.tmp` 미잔존 및 교체 재시도 동작을 `session_test.gd`에서 검증합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

### [DBG-F023] `Play.cmd` 잘못된 `GODOT_PATH` 무경고 폴백, 환경변수 조회 분산 및 단위·GPU·노선 테스트 커버리지 공백 (`VERIFIER-INFRA-01`)

- **Pass**: Debug
- **Pattern**: `BUILD-001`, `TEST-001`, `ARCH-001`
- **Area**: 실행 스크립트·구성 중앙화·테스트 커버리지
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `Play.cmd`가 잘못된 `GODOT_PATH`를 무경고 폴백하고 엔진 버전(4.7.2)을 검사하지 않으며, 런타임 환경변수가 두 스크립트에 분산 조회되고, 6개 런타임 모듈의 단위 테스트가 부재합니다.
- **Evidence**: `Play.cmd:3-5`, `game/scripts/main.gd:73`, `game/scripts/hud_settings.gd:12`, `game/tests/` (22종), `tests/` (26종)
- **Expected**: 실행 스크립트가 잘못된 경로·엔진 버전 불일치를 명확히 알리고, 환경변수 해석이 중앙화되며, 핵심 런타임 모듈이 단위 테스트로 보호되어야 합니다.
- **Actual**:
  1. `Play.cmd:3-5`: `GODOT_PATH`가 존재하지 않는 경로여도 경고 없이 `godot.exe`로 폴백하며 `4.7.2` 버전 확인이 없습니다.
  2. `GARBAGEHERO_SAVE_DIR`(`main.gd:73`)와 `GARBAGEHERO_SETTINGS_PATH`(`hud_settings.gd:12`)가 개별 스크립트에서 직접 `OS.get_environment()`를 호출합니다(`ARCH-001`).
  3. `character_ink.gd`, `village_ink.gd`, `combat_fx.gd`, `hero_equipment.gd`, `guardian_poi.gd`, `field_director.gd` 단위 테스트가 부재하며, CI는 headless 전용이라 GPU 셰이더 컴파일/렌더 결함을 검출하지 못하고 24노선 중 15노선은 자연 입력 완주가 미검증 상태입니다.
- **Impact**: 로컬 실행 트러블슈팅이 지연되고, 테스트 부재 모듈(`field_director.gd`, `combat_fx.gd`, `guardian_poi.gd` 등)에서 다수의 이번 감사 결함이 사전에 걸러지지 못했습니다.
- **Suggested Fix**: `Play.cmd`에 잘못된 `GODOT_PATH` 경고 및 버전 확인 안내를 추가하고, 최소 `field_director.gd`·`guardian_poi.gd`·`combat_fx.gd` 중심의 회귀 테스트를 보강하며, 환경변수 조회를 공통 설정 헬퍼로 집약하는 것을 권장합니다.
- **Re-audit Method**: 잘못된 `GODOT_PATH` 실행 시 명확한 안내 출력 확인 및 신규 단위 테스트 실행 통과를 확인합니다.
- **Owner**: Coder
- **Notes**: headless CI 한계는 릴리스 전 수동 GPU 스모크 체크리스트(Section 10)로 보완합니다.

---

### [DBG-F024] 경미 전투·물리·렌더링·성능 최적화 결함 모음 (`CORE-12` / `CORE-13` / `REND-05`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 전투 세부 판정·렌더링 디테일·미세 성능
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 매 물리 틱 중복 지형 조회, 평면 텔레그래프 캐시 키 미양자화, `mudling` 시각/판정 90° 괴리, `combat_fx` 잔상, `EliteCrest` 고정 높이·씬 캐시 부재·3D 데미지 폰트 미지정 등 경미 품질 이슈가 다수 존재합니다.
- **Evidence**:
  - `game/scripts/player.gd:335, 347` (`movement_surface_at()` 대신 5회 `ground_at` 호출 `surface_at()` 사용)
  - `game/scripts/monster_attack.gd:66, 222` (미양자화 `float` `floor_offset` 캐시 키)
  - `game/scripts/enemy.gd:676-677` vs `494-495` (`mudling` 분열 시각 월드 X축 `±0.40` vs 판정 `right` 축 → 동/서 방향 90° 괴리)
  - `game/scripts/hero_projectile.gd:23` (`look_at(origin + _direction)` `UP` 공선 가드 부재)
  - `game/scripts/combat_fx.gd:57, 118-127` (`interrupt()`가 `"thrust"`/`"ring"` 잔상 미제거 — `designs.md:68`; `Label3D`에 `NotoSansKR.ttf` 미지정)
  - `game/scripts/enemy.gd:148, 163, 196` & `game/scripts/monster_attack.gd:51, 158, 170, 276` (낙하 속도 상한 클램프 부재, `is_instance_valid(terrain)` 권장)
  - `game/scripts/monster_model.gd:82, 132-148` (정적 `PackedScene` 캐시 부재, `mark_elite()` 고정 높이 `y=1.38..1.78` 부착으로 소형 몬스터 머리 위로 붕 뜨며 `body` 애니메이션 미추종)
  - `game/project.godot:34-36` & `game/data/combat_moves.gd:21` (Q/E/R 액션명 구버전 `"hook"/"spin"/"slam"` 유지 — `interface.cfg` 가독성 경미 이슈)
- **Expected**: 지형 조회와 텔레그래프 캐시가 효율적으로 동작하고, 시각 연출(`mudling`, `combat_fx`, `EliteCrest`, `Label3D`)이 물리/폰트 계약과 일치해야 합니다.
- **Actual**: 상기 8개 지점에서 불필요한 연산, 90° 시각 괴리, 피격 취소 잔상, 정예 표식 부유, 폴백 폰트 렌더링이 발생합니다.
- **Impact**: 매 물리 틱 CPU 낭비, 텔레그래프 캐시 효율 저하, 전투 시각-판정 불일치 및 정예/데미지 연출 완성도 저하가 누적됩니다.
- **Suggested Fix**: `player.gd`에 `movement_surface_at()` 적용, `floor_offset` 양자화(`roundi(floor_offset * 100.0)`), `mudling` 시각 오프셋 로컬 축 통일, `look_at` 공선 가드, `combat_fx.interrupt()`에 `"thrust"`/`"ring"` 포함 및 `NotoSansKR.ttf` 지정, `monster_model.gd` 정적 씬 캐시 및 AABB 상단 기준 `EliteCrest` 부착을 적용하세요.
- **Re-audit Method**: 수정된 각 모듈의 단위 테스트(`player_test.gd`, `enemy_test.gd`, `mark_geometry_test.gd`) 및 3D 시각 확인으로 재감사합니다.
- **Owner**: Coder
- **Notes**: 개별 항목은 Minor이나 누적 체감 품질과 CPU 효율 개선 폭이 큽니다.

---

## 5. Pass 3: Security Findings

### [SEC-F001] 세이브 파일(`slot-v3-*.sav` 및 v1/v2) 역직렬화 입력의 핵심 스키마·타입·범위 검증 누락 및 `unreadable` 초기화 순서 결함 (`SAVE-01`)

- **Pass**: Security
- **Pattern**: `SEC-004`, `SEC-005`
- **Area**: 신뢰 경계 입력 검증·영속성 무결성·로컬 서비스 거부(DoS) 방어 (Common Finding — `loop-scenario` + `items-economy`)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `slot_store.gd`가 `bytes_to_var(bytes)`(`allow_objects=false` 기본값으로 임의 객체 RCE는 차단됨) 및 SHA-256 체크섬 이후 핵심 세이브 필드(`routes[i]`, `bag`/`chest`/`drops`, `coins`, `next_id`, `active_route`, `pending_traveler`, `rng`, `traveler`)의 타입·범위·전역 ID 유일성을 검증하지 않고, `session.gd`가 `unreadable` 검사 전 `_data`를 선대입합니다.
- **Evidence**: `game/scripts/slot_store.gd:26-56, 83-98`, `game/scripts/session.gd:45-48, 103-147, 368-369`, `game/scripts/equipment.gd:58-87`, `game/data/loot_rules.gd:147-148, 265-271`
- **Expected**: 외부 디스크 파일에서 역직렬화된 모든 구조체·배열·인덱스·정수·부동소수점(`is_finite()`)이 엄격한 스키마 화이트리스트 검증을 거쳐야 하며, 손상/변조 시 이전 정상 뱅크로 안전 폴백하고 `unreadable == true`일 때 `_data`는 빈 상태로 격리되어야 합니다.
- **Actual**:
  1. `routes[i]`의 `Dictionary` 여부 및 필수 키(`phase`, `trace`, `minis`, `cycle`, `rest`, `cleared`, `drops`)·범위 미검증 (`slot_store.gd:96` `data.routes[index].cycle` 직접 접근 크래시 가능).
  2. `coins >= 0`, `next_id`, `active_route`(-1..23), `pending_traveler`(-1..5) 미검증 (`pending_traveler = 99`일 때 `session.gd:368` `_route()`가 `-1` 반환 → `next.routes[-1]`이 23번 노선 오참조).
  3. `bag`(<=30), `chest`(<=120), `routes[i].drops` 내부 아이템의 `design`(0..87), `grade`(0..6), `pos.is_finite()`, 전역 ID 유일성 및 `next_id > max_id` 미검증 → 범위 밖 `design`은 `BLUEPRINTS[design]`(`loot_rules.gd:148`) 인덱스 크래시, 중복 ID는 `Equipment.valid_slots()`(`equipment.gd:70`) 실패로 `SAVE_FAILED` 영구 루프(로컬 DoS) 유발.
  4. `Equipment.valid_slots()`(`equipment.gd:78-84`)가 음수 스탯(`<0`)을 허용하고, `schema == 1` 마이그레이션 경로는 `slot_store.gd:49`를 건너뛰어 `equipped` 검증 없이 통과합니다.
  5. `session.gd:45-48`이 `_slot.unreadable` 확인 전에 `_data = _new_slot()`을 선대입해 손상 파일 로드 실패 직후에도 `ui_state()`/`world_state()`/`can_travel()`가 새 게임 상태를 노출합니다.
- **Impact**: 변조된(유효 SHA-256으로 재계산된) 세이브 파일이나 마이그레이션/버그로 손상된 세이브가 크래시 또는 영구 `SAVE_FAILED`를 일으키고, 실제 손상 파일에서 `unreadable` 상태 격리가 약화됩니다.
- **Suggested Fix**: `slot_store.gd:_read()`에 `routes[i]`, 아이템 컨테이너(`bag`/`chest`/`drops`), 전역 ID 유일성, `next_id > max_id`, `coins >= 0`, 인덱스 범위, 음수 스탯 차단, `rng`/`traveler`/`normal_runs` 타입 검증을 추가하고(`schema == 1` 포함), `session.gd:46-48`의 `if _slot.unreadable: return _fail("LOAD_FAILED")`를 `_data = _new_slot()` 이전으로 이동하세요.
- **Re-audit Method**: 손상/경계 위반 세이브 픽스처(범위 초과 `design`/`pending_traveler`, 중복 ID, 음수 스탯, `unreadable` 두 뱅크 모두 손상 등)에 대해 안전한 뱅크 폴백 및 `unreadable` 빈 상태 격리를 검증하는 보안 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: SHA-256이 단순 디스크 비트 손상은 차단하지만, 보안 감사 관점에서 로컬 파일 입력은 신뢰 경계 외부로 취급해야 합니다.

---

### [SEC-F002] 개발·자동화 전용 `.mcp/` 디렉터리의 배포 패키지(`.pck`) 배제가 `.gdignore`에만 의존하며 CI 패키징 검증 누락 (`VERIFIER-PKG-01`)

- **Pass**: Security
- **Pattern**: `SEC-002`, `SEC-006`, `BUILD-001`
- **Area**: 배포 빌드 격리·개발 브리지 혼입 차단
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 개발/자동화 도구 경로(`game/.mcp/`)의 배포 패키지 배제가 `game/export_presets.cfg`의 명시적 `exclude_filter`가 아닌 숨김 파일 `game/.mcp/.gdignore` 존재에만 의존하며, 혼입을 탐지하는 `tests/packaged_glyphs.gd`가 `scripts/build.py` CI/패키지 검증에서 누락되어 있습니다.
- **Evidence**: `game/export_presets.cfg:8, 24` (`exclude_filter="tests/*"`), `game/.mcp/.gdignore`, `game/.mcp/scripts/*.gd`, `tests/packaged_glyphs.gd:19-21` (`ResourceLoader.exists("res://.mcp/mcp_bridge.gd")`), `scripts/build.py:116-141`
- **Expected**: 개발 전용 `.mcp/` 자산·스크립트·브리지(`mcp_bridge.gd`)가 `export_presets.cfg`에서 명시적으로 배제되고, 모든 릴리스 패키지 빌드(`build.py --smoke` / CI)에서 `.pck` 내부 미혼입이 자동 검증되어야 합니다.
- **Actual**: `export_presets.cfg`는 `"tests/*"`만 배제하고 `.mcp/*`를 명시하지 않습니다. `.gdignore`가 실수로 삭제되거나 리소스 스캔이 우회되면 개발 스크립트/브리지 파일이 배포 `.pck`에 혼입될 수 있으며, 현재 `build.py` `smoke()`가 `tests/packaged_glyphs.gd`를 호출하지 않아 CI에서도 이를 놓칩니다.
- **Impact**: 개발 전용 자동화 코드/브리지(로컬 제어 경로)가 사용자 배포 패키지에 잔류할 위험이 있습니다(`SEC-002`).
- **Suggested Fix**: `game/export_presets.cfg:8, 24`의 `exclude_filter`를 `"tests/*,.mcp/*"`(및 필요 시 `"tests/*,.mcp/*,*.uid"` 등 정책에 맞게)로 명시 강화하고, `scripts/build.py` `smoke()` 단계에서 `tests/packaged_glyphs.gd`를 반드시 실행하며 `.mcp/` 전체 경로 미혼입을 검증하세요.
- **Re-audit Method**: 수정 후 `scripts/build.py --smoke`를 실행해 생성된 `GarbageHero.pck` 내 `.mcp/` 리소스 0건 및 52개 SVG 로드가 통과하는지 확인합니다.
- **Owner**: Coder
- **Notes**: `XPF-F002` Cross-Pass Conflict 대상입니다.

---

### [SEC-F003] `save_guard.gd` 루프백 TCP 포트 대역(23000~44999)과 Linux 임시 포트 중첩 및 충돌 시 영구 실행 차단 (`SAVE-04`)

- **Pass**: Security
- **Pattern**: `SEC-003`, `SEC-007`
- **Area**: 로컬 네트워크 서비스 경계·로컬 DoS 탄력성
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 저장 슬롯 배타 잠금용 루프백 `TCPServer`(`127.x.y.z:23000..44999`)가 비루프백 노출은 차단하나, Linux ephemeral 포트 대역(`32768..44999`)과 중첩되어 타 프로세스의 와일드카드(`0.0.0.0:<port>`) 점유 시 게임 실행이 영구 차단됩니다.
- **Evidence**: `game/scripts/save_guard.gd:17-28`, `game/scripts/main.gd:76-80`
- **Expected**: 로컬 단일 인스턴스 잠금이 비임시 포트 대역 또는 OS 파일 잠금을 사용하고, 충돌·소켓 생성 오류 시 원인을 구분 안내하거나 안전하게 폴백할 수 있어야 합니다.
- **Actual**:
  1. 루프백 전용 바인딩(`127.0.0.1` / `127.x.y.z`, 연결 `take_connection()` 미수락)이므로 외부 네트워크 공격면은 없습니다(`SEC-003` 비루프백 노출 없음 확인).
  2. 그러나 해시 기반 단일 포트 `23000..44999` 중 `32768..44999`가 Linux 기본 ephemeral 범위와 겹쳐, 무관한 로컬 서비스나 프로세스가 `0.0.0.0:<port>`를 점유하면 `"다른 게임 창에서 이 저장 슬롯을 사용 중입니다"`에 막혀 실행이 영구 거부됩니다.
  3. `ERR_ALREADY_IN_USE` 외 소켓 오류(`ERR_CANT_CREATE` 등)가 `"저장 파일을 확인할 수 없습니다"`로 뭉뚱그려집니다.
- **Impact**: Linux 배포 타깃(`export_presets.cfg` preset.1)에서 간헐적/영구적 기동 불가(로컬 포트 충돌 DoS)가 발생할 수 있습니다.
- **Suggested Fix**: 포트 범위를 비임시 대역(예: `20000..32000`)으로 축소하고, 대체 포트 시퀀스 또는 OS 파일 잠금 폴백 및 소켓 오류 코드별 안내 분리를 적용하세요.
- **Re-audit Method**: `game/tests/save_guard_test.gd`에 포트 범위(`20000..32000`) 검증 및 소켓 오류 분기 테스트를 추가해 실행합니다.
- **Owner**: Coder
- **Notes**: `save_guard.gd:40-59`의 심볼릭 링크/정션 정규화(최대 32홉)는 경로 우회 방어 측면에서 양호합니다.

---

### [SEC-F004] 배포 빌드 내 `--benchmark` CLI 모드 및 환경변수 경로 오버라이드 경계 미명세 (`ARCH/SEC-BOUNDARY`)

- **Pass**: Security
- **Pattern**: `SEC-002`, `SEC-004`
- **Area**: 배포 모드 격리·경로 경계 명세
- **Severity**: `Info`
- **Status**: `Needs Spec Clarification`
- **Summary**: 배포 실행 파일이 `--benchmark` 사용자 CLI 인자와 `GARBAGEHERO_SAVE_DIR`, `GARBAGEHERO_SETTINGS_PATH` 환경변수 경로 오버라이드를 그대로 수용하나, `SECURITY.md` 등 경계 문서가 없어 의도된 운영 사양인지 개발 전용 격리 대상인지 불명확합니다.
- **Evidence**: `game/scripts/main.gd:38-43, 67-70, 73`, `game/scripts/hud_settings.gd:12`, `scripts/build.py:132-135`
- **Expected**: 배포 바이너리에서 허용되는 CLI 인자·환경변수·쓰기 경로 경계와 개발 전용 플래그가 문서에 명확히 구분되어야 합니다.
- **Actual**: `build.py:132-135`의 패키지 스모크 테스트가 `GARBAGEHERO_SAVE_DIR`·`GARBAGEHERO_SETTINGS_PATH`를 의도적으로 사용하며, `runtime_benchmark.gd`는 별도 임시 샌드박스를 생성합니다. 오프라인 로컬 게임이므로 원격 권한 상승 위험은 낮으나, 배포 바이너리에 벤치마크 자동화 진입점이 상존하는 정책이 문서화되지 않았습니다.
- **Impact**: 추후 보안 재감사 시 의도된 스모크/벤치마크 인터페이스인지 제거 대상 개발 우회인지 판정 기준이 모호해집니다.
- **Suggested Fix**: `spec.md` 또는 `BUILD_GUIDE.md`의 운영/보안 절에 허용된 CLI 인자(`--benchmark`) 및 환경변수(`GARBAGEHERO_SAVE_DIR`, `GARBAGEHERO_SETTINGS_PATH`)의 적용 범위와 제약(로컬 단일 사용자 전용, 민감 경로 쓰기 주의)을 명시하세요.
- **Re-audit Method**: 문서화 후 `main.gd`/`hud_settings.gd`/`build.py` 구현과 경계 문구를 대조 확인합니다.
- **Owner**: Architect / Human
- **Notes**: `AI_AUDIT_DOC_STANDARD.md` Section 1 원칙에 따라 추측하지 않고 `Needs Spec Clarification`으로 분리합니다.

---

### [SEC-F005] 공급망·CI·비밀정보·외부 네트워크 경계 검증 요약

- **Pass**: Security
- **Pattern**: `SEC-001`, `SEC-003`, `SEC-006`
- **Area**: CI 공급망·비밀정보·네트워크 표면
- **Severity**: `Info`
- **Status**: `Verified`
- **Summary**: 오프라인 로컬 게임으로서 비밀키/인증/외부 통신 표면이 없으며, CI 엔진 다운로드 무결성 핀 고정과 워크플로 권한 분리가 적절히 구현되어 있습니다.
- **Evidence**: `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`, `game/scripts/slot_store.gd:36`, `game/scripts/save_guard.gd:18-20, 40-59`
- **Expected**: 비밀정보 평문 저장 부재, 비루프백 무인증 노출 부재, CI 툴체인 해시 검증 및 최소 권한 유지가 충족되어야 합니다.
- **Actual**:
  - `scripts/install_ci_godot.py`: Godot `4.7.2` 바이너리 SHA-256 핀 고정 확인.
  - `.github/workflows/build-release.yml`: 태그-`project.godot`-`CHANGELOG.md` 버전 정합성 검사 및 최소 권한 분리 확인.
  - `slot_store.gd:36`: `bytes_to_var(bytes)` 기본값(`allow_objects=false`) 사용으로 역직렬화 객체 실행 차단.
  - `save_guard.gd:18-20, 40-59`: 루프백(`127.x.y.z`) 전용 바인딩 및 심볼릭 링크/정션 32홉 정규화 확인.
  - 외부 HTTP/WebSocket/인증/시크릿 저장 코드 부재 확인.
- **Impact**: 기본 공급망·네트워크 보안 토대는 양호합니다.
- **Suggested Fix**: 수정 없음 (유지).
- **Re-audit Method**: 릴리스 워크플로 및 `install_ci_godot.py` 변경 시 재검토.
- **Owner**: Auditor
- **Notes**: `SEC-F001`, `SEC-F002`, `SEC-F003` 해소 전까지는 Pass 3 전체가 PASS로 전환되지 않습니다.

---

## 6. Cross-Pass Conflicts

### [XPF-F001] UI 테스트 통과(Pass 1/QA) vs 실제 800×600 런타임 반응형 분기 사문화(Pass 2)

- **Related Findings**: `IMP-F016`, `DBG-F011` (`UI-03`), `IMP-F013` (`UI-04`)
- **Conflict**:
  - **Pass 1 / 기존 QA**: `tests/ui_workshop.gd`(68체크)와 `tests/ui_workshop_wide.gd`(13체크)가 모두 PASS하여 `designs.md:20`의 `800×600` 반응형 UI 요건이 충족된 것으로 보입니다.
  - **Pass 2 (Debug)**: 실제 `project.godot:12-15`의 `canvas_items`+`expand` 설정에서는 800×600 창에서도 논리 뷰포트가 1280×960이 되어 반응형 분기가 실행되지 않으며, `tests/ui_workshop.gd:166-167`이 `root.content_scale_size = Vector2i(800, 600)`을 인위 덮어써 테스트가 런타임 결함을 은폐했습니다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 13에 따라 테스트 상의 통과를 런타임 완료로 인정하지 않고 `Needs Fix`를 적용합니다. 런타임 스케일 정책과 UI 테스트가 동일한 계약을 사용하도록 함께 수정해야 합니다.
- **Gate Impact**: `HOLD` 유지 (Major).
- **Required Fix Before PASS**: `DBG-F011`의 스트레치/반응형 분기 및 `tests/ui_workshop.gd:166-167` 테스트 계약 정합화 완료.

---

### [XPF-F002] `.gdignore` 기반 패키징 배제 전제(Pass 1) vs 명시적 Export 필터 및 CI 검증 부재(Pass 2/3)

- **Related Findings**: `IMP-F016`, `DBG-F012`, `SEC-F002`
- **Conflict**:
  - **Pass 1**: 저장소에 `game/.mcp/.gdignore`와 `tests/packaged_glyphs.gd`가 존재해 `.mcp` 배제 의도가 구현되어 있습니다.
  - **Pass 2 / Pass 3**: `game/export_presets.cfg:8, 24`에 `.mcp/*` 배제 규칙이 누락되어 `.gdignore` 단일 파일에만 의존하고 있으며, `tests/packaged_glyphs.gd`가 `scripts/build.py` CI/smoke에서 실행되지 않아 회귀 시 `.mcp` 브리지가 배포 `.pck`에 혼입되어도 탐지되지 않습니다.
- **Resolution**: Security/Build 게이트를 우선 적용하여 `Needs Fix`로 판정합니다.
- **Gate Impact**: `HOLD` 유지 (Major).
- **Required Fix Before PASS**: `export_presets.cfg`에 `.mcp/*` 명시 배제 추가 및 `scripts/build.py` `smoke()`에 `tests/packaged_glyphs.gd` 자동 실행 편입.

---

### [XPF-F003] 2세대 뱅크·SHA-256 세이브 설계 및 1,176체크 통과(Pass 1) vs 런타임 귀환/재시도 소프트락 및 스키마 미검증(Pass 2/3)

- **Related Findings**: `IMP-F016`, `DBG-F001`, `DBG-F002`, `SEC-F001`
- **Conflict**:
  - **Pass 1**: `slot_store.gd`/`session.gd`가 2세대 뱅크·SHA-256·원자적 롤백을 구현했고 `session_test.gd` 1,176체크가 전원 통과했습니다.
  - **Pass 2 / Pass 3**: 실제 필드 귀환 전환 경합(`DBG-F001`) 및 재시도 큐 순서 결함(`DBG-F002`)이 영구 소프트락을 유발하고, `slot_store._read()` 스키마 검증 공백 및 `session.gd:45-48` 초기화 순서 결함(`SEC-F001`)이 크래시·`SAVE_FAILED` 루프를 유발합니다.
- **Resolution**: `AI_AUDIT_DOC_STANDARD.md` Section 9·13에 따라 단위 테스트 통과나 기능 존재를 안정성/보안 PASS로 간주하지 않고 `HOLD`를 유지합니다.
- **Gate Impact**: `HOLD` 유지 (Critical 2건 + Security Major 1건).
- **Required Fix Before PASS**: `DBG-F001`, `DBG-F002`, `SEC-F001` 수정 및 회귀 테스트 통과.

---

## 7. Required Fixes Before PASS

`AI_AUDIT_DOC_STANDARD.md` Section 9 Phase Gate 규칙상 모든 `Critical` 항목과 `Accepted Risk` 승인을 받지 않은 `Major` 항목이 해소되어야 `PASS` 전환이 가능합니다.

### P0 — 즉시 차단 (Critical 소프트락·크래시·즉시 체감 Major 결함)

1. **`DBG-F001` (`LOOP-01`, Critical)**: `_return_to_town()` 즉시 `director` 정지 + `field_director.gd` 실제 I/O 오류(`SAVE_FAILED`) 한정 시그널 발행.
2. **`DBG-F002` (`LOOP-02`, Critical)**: `field_director.gd` `pending_rest_ticks` 분리로 `_retry_rest()` 영구 소프트락·중복 차감 해소.
3. **`DBG-F003` (`CORE-04`, Critical)**: `world.constrain_motion` 마진 내부 탈출 허용 + `deep` 탈출 최소 속도 + 교량 측면 `StaticBody3D` 충돌체 추가.
4. **`DBG-F004` (`REND-01`, Major)**: `monster_model.gd:build()`에서 78종 몬스터 `Idle`/`Run` 클립 `Animation.LOOP_LINEAR` 설정.
5. **`IMP-F002` (`CORE-01`, Major)**: `main.gd` UI/축하 오디오 보이스 `PROCESS_MODE_ALWAYS` 적용(또는 풀 분리).
6. **`DBG-F006` (`CORE-02`, Major)**: `player.gd` 전투 입력 `_unhandled_input()` 래치화 + `NOTIFICATION_UNPAUSED` `dodge`/스킬 보호.
7. **`DBG-F007` (`CORE-03` / `UI-05`, Major)**: `hud_settings.gd` LMB/`KEY_SPACE` 메뉴 단축키 금지 + `hud._input()` 팝업·`error_layer` 가드/`_unhandled_input()` 이동.
8. **`DBG-F008` (`CORE-05`, Major)**: `player._hook()`·`_has_clear_path()` 지면 분할 레이캐스트 또는 지면/벽 레이어 분리.
9. **`DBG-F009` (`CORE-06`, Major)**: `volley` 루프 내부 개별 판정, `staff` `origin.y` 지면 보정, `_shot_direction()` `origin` 기준 역방향 발사 수정.
10. **`SEC-F001` (`SAVE-01`, Major)**: `slot_store._read()` 전체 스키마/범위/전역 ID 유일성 검증 보강 + `session.gd:46-48` `unreadable` 선검사 이동.

### P1 — 핵심 Major 결함 (UI·렌더링·진행·경제·CI/보안 게이트)

11. **`DBG-F010` (`UI-01`, Major)**: `hud.gd` `LineEdit`·목록·3D `SubViewport` 부분 갱신 분리 및 `open_panel()` `wallet_state` 동기화.
12. **`IMP-F003` (`UI-02(1)`, Major)**: `area_map.gd:177` 조기 `return` 제거(개울·소형 목교 표시 복원).
13. **`IMP-F004` (`SCEN-01` / `UI-02(2)`, Major)**: HUD·지도·마차 UI의 1·2차 중간보스 이름 동적 통일.
14. **`DBG-F005` (`REND-02`, Major)**: `character_outline.gdshader` 이중 감마 제거 및 `physical_limit` 조정.
15. **`IMP-F005` (`PROG-01`, Major)**: `progression.gd` `grant_legacy()` 선습득 스킬 포인트 환급 + `slam` 해금 알림 추가.
16. **`IMP-F006` (`ECON-01`, Major)**: `equipment.gd` 위치 기반 `REGIONAL_PRICES` 제거 및 G0→G1 가격 위계 통일.
17. **`IMP-F007` (`BAL-01`, Major)**: 비율 방어 감쇄, 레벨/XP 곡선, 치명타 100% 상한, 만렙 스킬 배지 숨김(Section 9 수치 확정 선행).
18. **`DBG-F011` (`UI-03`, Major)**: 800×600 실제 반응형 분기 작동화 + `hud_art.gd` 720p 정수 스케일 + `tests/ui_workshop.gd:166-167` 계약 일치.
19. **`IMP-F013` (`UI-04`, Major)**: 150% 글자 배율 8개 영역 동적 레이아웃 보정.
20. **`DBG-F019` (`REND-03`, Major)**: `fields.gd:37,47` 구 가드 수정·랜드마크 충돌체 추가 + `WalkableRidge` 청킹/그로브 최적화.
21. **`DBG-F017` (`CORE-11`, Major)**: `player.hp <= 0` 사망 연출 중 입력·메뉴·전리품 습득 차단 및 `death` `combat_lock`.
22. **`DBG-F012` + `SEC-F002` (Major)**: `tests/area_map.gd` 0.3.0 갱신, `export_presets.cfg` `.mcp/*` 배제 명시, `scripts/build.py` QA/smoke에 5종(`area_map`, `save_guard_test`, `packaged_glyphs`, `audio_shutdown`, `ui_workshop_wide`) 편입.
23. **`IMP-F001` (`DOC-01`, Major)**: `spec.md` 및 `IMPLEMENTATION_SUMMARY.md` v0.3.0 현행화(Section 9 명세 확정 사항 반영).

### P2 — Minor 품질·밸런스·인프라 개선 (또는 명시적 Deferred/Known Issue 분류 대상)

- 전투/물리: `DBG-F013` (`CORE-07`), `DBG-F014` (`CORE-08`), `DBG-F015` (`CORE-09`), `DBG-F016` (`CORE-10`), `DBG-F018` (`FIELD-01`), `DBG-F024` (`CORE-12/13`, `REND-05`)
- 세이브/잠금: `DBG-F021` (`SAVE-02`), `DBG-F022` (`SAVE-03`), `SEC-F003` (`SAVE-04`)
- 경제/장비/UI: `IMP-F008` (`LOOT-01`), `IMP-F009` (`ECON-02`), `IMP-F010` (`BAL-02`), `IMP-F011` (`EQUIP-01`), `IMP-F012` (`EQUIP-02`), `IMP-F014` (`I18N-01`/`LOOP-03`), `IMP-F015` (`INV-01`), `DBG-F020` (`REND-04`), `DBG-F023` (`Play.cmd`·커버리지)

---

## 8. Accepted Risks

- **현재 공식 승인된 `Accepted Risk`: 0건**
- `AI_AUDIT_DOC_STANDARD.md` Section 7 규칙에 따라 위험 설명·영향 범위·책임자(Owner)·만료/재검토 조건에 대한 사용자(Human)의 명시적 승인 없이는 어떠한 `Critical` 또는 `Major` 항목도 `Accepted Risk`로 분류하지 않으며 모두 `Hold`/`Needs Fix`로 유지합니다.
- **참고 (향후 인간 승인 시 후보 검토 가능 항목)**:
  - 게임패드 미지원(`designs.md:42-50` PC 키보드·마우스 범위로 이미 명세상 제외).
  - GitHub Actions headless 환경의 Forward+ GPU 렌더 검증 한계(릴리스 전 수동 GPU 체크리스트 의무화를 조건으로 운영 위험 수용 검토 가능).

---

## 9. Needs Spec Clarification

구현 수정 전 기획/아키텍처 확정이 필요한 항목(`AI_AUDIT_DOC_STANDARD.md` Section 1·7 — 추측 금지):

| 번호 | 관련 Finding | 불명확 사항 | 결정 선택지 |
| --- | --- | --- | --- |
| 1 | `IMP-F001` | 쉬움 난이도 적 조합 배치 (`spec.md:71-72` "쉬움 단일 읽기" vs `field_director.gd:134-135,154-155` 전 난이도 3인 조합) | (A) 코드에 `difficulty == 0` 단일 읽기 분기 복원 / (B) `spec.md`를 0.3.0 전 난이도 조합으로 개정 |
| 2 | `IMP-F001` | 예비 보스 공터 (`spec.md:91` vs `world.gd:183-184` 단일 `ARENAS[region]`) | (A) 예비 공터 폴백 구현 / (B) 0.3.0 넓은 지형 설계로 불필요함을 `spec.md`에 반영해 조항 삭제 |
| 3 | `IMP-F014` | 미도달 귀환 확인 모달 (`hud.gd:374-376`, `main.gd:260-262`) | (A) 현재 즉시 귀환 유지 후 데드 코드·키 삭제 / (B) 귀환 표석 상호작용 시 확인 모달 복원 |
| 4 | `IMP-F012` | `EFFECT_PIERCE` 적용 범위 (`session_ko.tres:312` "기본 투사체" vs `player.gd:560` `volley` 포함) 및 상한 `3` 도달 불가 | (A) 문구를 `volley` 포함으로 수정 / (B) `volley`에서 `pierce` 제외; 상한 `3` 유지 시 보조 관통 장비 추가 여부 확정 |
| 5 | `DBG-F014` | 입구 안전지대(`SAFE_RADIUS=4m`) 내 원거리 보스 어그로 치즈 공략 허용 여부 및 리시 거리 | (A) 몬스터 최대 추적 리시 도입 + 안전지대 공격 제한 / (B) 리시만 도입 |
| 6 | `IMP-F007`, `IMP-F009`, `IMP-F010` | 후반 전투·경제 밸런스 목표 수치(레벨 상한/XP 곡선, 비율 방어 감쇄 상수 `K`, 등급별 판매가, 난이도별 코인 배수, 무기 DPS 목표) | 수치 표를 `spec.md`에 먼저 확정한 뒤 코드·테스트 반영 |
| 7 | `SEC-F004` | 배포 바이너리 내 `--benchmark` 플래그 및 `GARBAGEHERO_SAVE_DIR`/`GARBAGEHERO_SETTINGS_PATH` 환경변수 허용 경계 | (A) 로컬 전용 운영/테스트 인터페이스로 문서화 후 유지 / (B) 릴리스 빌드에서 `--benchmark` 제거 또는 제한 |
| 8 | `Missing Inputs` | `DESIGN_DECISIONS.md`, `audit_roadmap.md`, `SECURITY.md` 등 확장 거버넌스 문서 생성 범위 | 이번 마일스톤에서 신규 작성할지 기존 `spec.md`/`BUILD_GUIDE.md`에 통합할지 결정 |

---

## 10. Re-audit Checklist

`AI_AUDIT_DOC_STANDARD.md` Section 16에 따라 수정 영역과 연결된 모든 Pass를 재실행하며, 재감사 보고서(`docs/audit/audit_report_2.md`)에서는 기존 Finding ID에 `Re-audit #1`을 붙여 추적합니다.

### 10.1 필수 자동화 검증 명령 (재감사 게이트)

1. `python scripts/build.py --test` — 기존 25종 + 신규 편입 4종(`tests/area_map.gd`, `game/tests/save_guard_test.gd`, `tests/audio_shutdown.gd`, `tests/ui_workshop_wide.gd`) + 이번 감사 P0/P1 신규 회귀 테스트 전원 PASS (0 failures, 0 `ERROR`/`SCRIPT ERROR`).
2. `python scripts/build.py --target windows --smoke` (및 CI Linux 타깃) — 패키지 추출 실행, 유효 세이브 생성, **`tests/packaged_glyphs.gd`** 52개 SVG 로드 및 `.mcp/` 미혼입 PASS.
3. 몬스터 78종 GLB `Idle`/`Run` `Animation.LOOP_LINEAR` 자동 단언 테스트 PASS.
4. 손상/경계 위반 세이브 픽스처(`SEC-F001`) 및 `unreadable` 격리 회귀 테스트 PASS.

### 10.2 수동 GPU / 인터랙티브 재검증 항목 (headless 보완)

- [ ] Forward+ 실제 GPU 환경(720p / 1080p)에서 `character_outline.gdshader` 남색 잉크 색조 및 외곽선 연속성 확인 (`DBG-F005`).
- [ ] Windows 한글 IME로 상점/도감 검색창 타이핑 시 조합 끊김 없음 및 아이템/스킬 클릭 시 프리뷰 리셋/스터터 없음 확인 (`DBG-F010`).
- [ ] 실제 창 크기 `800×600`, `1280×720` × 글자 배율 `100%`/`150%`에서 겹침·받침 잘림·반응형 전환 정상 작동 확인 (`DBG-F011`, `IMP-F013`).
- [ ] 필드 휴식 중 귀환, 투사체 비행 중 귀환, 교량 통과, 오르막 갈퀴·지팡이·파편 사격, 2차 중간보스 조우, 메뉴 일시정지 중 합성/구매 음향 수동 플레이 검증 (`DBG-F001`, `DBG-F003`, `DBG-F008`, `DBG-F009`, `IMP-F002`, `IMP-F004`).

### 10.3 Finding ID별 재감사 매핑

| Pass | 대상 Finding ID | 필수 재감사 Pass | 핵심 합격 증거 |
| --- | --- | --- | --- |
| Pass 1 | `IMP-F001` | Pass 1 | `spec.md`·`IMPLEMENTATION_SUMMARY.md` v0.3.0 수치/시그니처 일치 및 명세 확정 |
| Pass 1 | `IMP-F002`~`IMP-F007`, `IMP-F013` | Pass 1 + Pass 2 | 오디오 `PROCESS_MODE_ALWAYS`, 개울/목교·2차 중간보스, 포인트 환급, 가격 위계, 밸런스, 150% UI 테스트·스크린샷 |
| Pass 1 | `IMP-F008`~`IMP-F012`, `IMP-F014`~`IMP-F015` | Pass 1 (+ Pass 2 해당 시) | 로테이션/경제/DPS/자동합성/고유효과/번역/인벤토리 수정 또는 명시적 Deferred 분류 |
| Pass 2 | `DBG-F001`~`DBG-F003` (Critical) | Pass 2 + Pass 3(세이브) | 소프트락 3종 재현 시나리오 회귀 테스트 PASS |
| Pass 2 | `DBG-F004`~`DBG-F012`, `DBG-F017`, `DBG-F019` | Pass 2 + Pass 1(문서/UI) | 78종 루프 단언, GPU 외곽선, 입력 래치/리매핑, 레이캐스트/투사체, 부분 갱신, 800×600 계약, `build.py` QA/smoke PASS, 충돌체 검증 |
| Pass 2 | `DBG-F013`~`DBG-F016`, `DBG-F018`, `DBG-F020`~`DBG-F024` | Pass 2 | 관련 단위/회귀 테스트 및 벤치마크 확인 |
| Pass 3 | `SEC-F001`~`SEC-F004` | Pass 3 + Pass 2(빌드/테스트) + Pass 1(보안 문서) | 세이브 변조/경계 테스트, `.pck` `.mcp/*` 미혼입 확인, 포트 범위/폴백, 경계 문서화 |
| Cross-Pass | `XPF-F001`~`XPF-F003` | Pass 1 + 2 + 3 | 연결 Finding 전원 해소 및 상충 해소 확인 |

---

## 11. Final Decision

### 판정: **`HOLD`**

### Decision Rationale

`AI_AUDIT_DOC_STANDARD.md` Section 9 Phase Gate 규칙에 따라 아래 사유로 **`HOLD`** 판정합니다:

1. **Critical 결함 3건 잔존**: `DBG-F001`(귀환 전환 경합 오탐 저장 오류 영구 소프트락), `DBG-F002`(_retry_rest 재시도 큐 영구 소프트락), `DBG-F003`(경계/깊은물 마진 및 교량 측면 충돌체 부재로 인한 영구 끼임 소프트락) — Critical 1건이라도 존재 시 PASS 불가.
2. **Pass 1/2/3 Major 결함 21건 및 Cross-Pass Conflict 3건 잔존**: 런타임 실측된 전 78종 몬스터 애니메이션 정지(`DBG-F004`), Forward+ 외곽선 이중 감마(`DBG-F005`), 일시정지 오디오 동결(`IMP-F002`), 입력·리매핑 UI 마비(`DBG-F006`, `DBG-F007`), 오르막/근접 전투 판정 결함(`DBG-F008`, `DBG-F009`), IME 깨짐·3D 프리뷰 매 클릭 재생성(`DBG-F010`), 지도 개울 누락·2차 중간보스 이름 불일치(`IMP-F003`, `IMP-F004`), 800×600 반응형 사문화 및 테스트 괴리(`DBG-F011`, `XPF-F001`), 150% UI 클리핑(`IMP-F013`), 외곽 나무·랜드마크 충돌체 누락(`DBG-F019`), 사망 연출 입력·전리품 누수(`DBG-F017`), 성장·가격·후반 밸런스 붕괴(`IMP-F005`, `IMP-F006`, `IMP-F007`), 문서 드리프트(`IMP-F001`), 노후 테스트 실패 및 CI 누락(`DBG-F012`), 세이브 스키마 미검증(`SEC-F001`), `.mcp` 패키징 배제 경계 미강화(`SEC-F002`, `XPF-F002`).
3. **명세 확정 대기 사항 8건(`Section 9`)**: 일부 기획·밸런스·보안 경계 항목은 코드 수정 전 문서 기준 확정이 필요합니다.

### Remaining Risks

- **Headless 전용 자동 검증 한계**: 실제 GPU Forward+ 렌더링·셰이더 컴파일·실시간 프레임 타임·Windows 한글 IME 조합 체감은 수동/GPU 환경에서 별도 재검증이 필요합니다.
- **미검증 노선 및 단위 테스트 공백**: 24노선 중 15노선의 자연 입력 완주 및 6개 런타임 스크립트(`character_ink.gd`, `village_ink.gd`, `combat_fx.gd`, `hero_equipment.gd`, `guardian_poi.gd`, `field_director.gd`)의 독립 단위 테스트가 부재합니다.
- **감사 시점 워킹트리 미커밋 변경분**: 프로젝트 루트에 다수의 수정/추적되지 않은 파일(아트·스크립트·문서·테스트)이 커밋되지 않은 상태로 공존하므로, 수정 작업 전 기준 스냅샷/변경 범위를 명확히 관리해야 합니다.

### Re-audit Conditions (PASS 전환 조건)

1. Section 7 **P0(Critical 3건 + Major 7건)** 및 **P1(Major 14건)** 전원 수정(또는 인간 승인 하에 명시적 `Accepted Risk` 기록).
2. Section 9 `Needs Spec Clarification` 8건에 대해 기획/문서 결정 확정 및 `spec.md`·`designs.md`·`IMPLEMENTATION_SUMMARY.md` 선동기화.
3. Section 10.1 자동화 검증 명령 전원 PASS(0 failures, 0 engine errors) 및 10.2 수동 GPU/IME/800×600/150% 체크리스트 확인 증거 확보.
4. `docs/audit/audit_report_2.md`에서 기존 Finding ID별 `Re-audit #1` 해소 판정 완료.

---

## 12. Coder Handoff

아래 프롬프트를 별도의 구현(Coder) 에이전트에 그대로 복사해 수정 작업을 진행하세요. 본 감사 보고서는 무조건적 변경 명령이 아니라 검증·인계용 증거이므로, 각 항목을 현재 사용자 요청·기준 문서(`spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `BUILD_GUIDE.md`) 및 실제 코드와 대조한 뒤 수정하세요.

```text
`docs/audit/audit_report_1.md`의 최신 감사 결과(Audit Turn #1, 판정: HOLD)를 정독하세요.
각 발견 사항(Pass 1 `IMP-F001`~`IMP-F015`, Pass 2 `DBG-F001`~`DBG-F024`, Pass 3 `SEC-F001`~`SEC-F004`, Cross-Pass `XPF-F001`~`XPF-F003`)을 관련 프로젝트 문서(`spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `BUILD_GUIDE.md`) 및 실제 코드와 대조한 뒤 필요한 수정을 진행하세요.

진행 원칙:
1. Section 9(`Needs Spec Clarification`)에 해당하는 계약·밸런스·보안 경계 변경은 추측하지 말고, 필요한 경우 사용자 확인 또는 문서(`spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`) 선갱신 후 코드를 동기화하세요.
2. 수정 우선순위는 Section 7의 P0(소프트락 `DBG-F001`~`DBG-F003`, 몬스터 루프 `DBG-F004`, 오디오·입력·전투 `IMP-F002`/`DBG-F006`~`DBG-F009`, 세이브 스키마 검증 `SEC-F001`) → P1(UI/렌더링/진행/경제/CI·`.mcp` 패키징 경계 `DBG-F010`~`DBG-F012`/`DBG-F017`/`DBG-F019`/`IMP-F001`/`IMP-F003`~`IMP-F007`/`IMP-F013`/`SEC-F002`) → P2 순으로 진행하세요.
3. 수정 완료 후 `scripts/build.py --test`(신규 편입 테스트 및 실패 수정된 `tests/area_map.gd` 포함)와 `scripts/build.py --smoke`(`tests/packaged_glyphs.gd` 포함) 및 새로 추가한 회귀 테스트를 실행하고, 각 Finding ID별로 수정 파일·실행 명령·통과 증거·남은 수동 GPU 검증 항목을 정리해 보고하세요.
```
