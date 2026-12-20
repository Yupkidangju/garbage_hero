# D3D Audit Report — 고물용사(Garbage Hero) v0.6.0 Phase 1 Re-audit #1

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **감사 회차 / 일시** | **Phase 1 Re-audit #1** (6차 보고서, 직전 `docs/audit/audit_report_5.md` 시정 재감사) · 2026-12-19 KST |
| **기준 커밋 / 작업본** | `65052a4` (`feat: release Garbage Hero v0.5.0`, `game/project.godot` 버전 `0.5.0`) + 미커밋·미추적 작업본 (`v0.6.0 Phase 1` 시정 완료본: 수정 42개 · 미추적 225개 = 총 267건) |
| **기준 문서** | `docs/audit/audit_report_5.md`, `tasks/volume_up_060.md`, `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`, `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md`, `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` |
| **실행 런타임** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, `--headless --fixed-fps 60` 및 Forward+ Vulkan 시각 캡처 검수) |
| **최종 판정 (Final Decision)** | **`PASS`** (`AI_AUDIT_DOC_STANDARD.md` Section 9 기준: Critical 0, Major 0, `Needs Spec Clarification` 0, Security 차단 0, 활성 Cross-Pass Conflict 0) |
| **공식 빌드 · QA · 스모크 실측** | `python scripts/build.py --target windows --output <TEMP> --test --smoke` → **`rc=0`**, 소요 **`852.781s`**, 공식 QA **39/39 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지(`GarbageHero-v0.5.0-windows-x86_64.zip`) 기동·생성·이어하기 PASS, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` |
| **기존 29건 + XPF 3건 재감사** | 기존 29건: **`Resolved` 24** (Major **14/14 전수 해소** + Minor 9 + Info 1) · **`Partially Resolved` 1** (`DBG-F053`) · **`Deferred to Later Phase` 3** (`IMP-F031`, `IMP-F032`, `DBG-F054`) · **`Verified` 1** (`SEC-F007`) = **29/29** / Cross-Pass Conflicts(`XPF-F006`~`008`): **3/3 `Resolved`** |
| **Re-audit #1 신규 발견** | **비차단 `Minor` 2건** (`DBG-F055`, `DBG-F056`) — Known Issues로 분리 등록, Phase 2 초반 보강 권고 (`Critical`/`Major` 0건) |

### Re-audit #1 상태 전이 요약표 (5차 `audit_report_5.md` → 6차 `audit_report_6.md`)

| 구분 | 5차 기준 건수 | `Resolved` | `Partially Resolved` | `Deferred to Later Phase` | `Verified` | 신규 `Needs Fix` (Known Issue) | 잔존 차단 (Critical/Major) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Pass 1: Implementation Compliance (`IMP-F022`~`032`) | 11 | **9** | 0 | **2** | 0 | 0 | **0** |
| Pass 2: Debug / Engineering Quality (`DBG-F040`~`054`) | 15 | **13** | **1** | **1** | 0 | **2** (`DBG-F055`, `DBG-F056`) | **0** |
| Pass 3: Security (`SEC-F006`~`008`) | 3 | **2** | 0 | 0 | **1** | 0 | **0** |
| **기존 29건 합계** | **29** | **24** | **1** | **3** | **1** | — | **0** |
| **신규 2건 포함 누적 합계 (31건)** | **31** | **24** | **1** | **3** | **1** | **2** | **0** |
| Cross-Pass Conflicts (`XPF-F006`~`008`, 별도 집계) | 3 | **3** | 0 | 0 | 0 | 0 | **0** |

### Pass별 · 심각도별 발견 집계 (기존 29건 재감사 + 신규 2건)

| Audit Pass | Critical | Major | Minor | Info | 합계 | Re-audit #1 상태 요약 | Finding ID 범위 |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Pass 1: Implementation Compliance (기존) | 0 | 4 *(4 해소)* | 6 *(5 해소, 1 이월)* | 1 *(1 이월)* | **11** | Resolved 9, Deferred 2 | `IMP-F022` ~ `IMP-F032` |
| Pass 2: Debug / Engineering Quality (기존) | 0 | 9 *(9 해소)* | 6 *(4 해소, 1 부분해소, 1 이월)* | 0 | **15** | Resolved 13, Partially Resolved 1, Deferred 1 | `DBG-F040` ~ `DBG-F054` |
| Pass 3: Security (기존) | 0 | 1 *(1 해소)* | 0 | 2 *(1 선반영 해소, 1 검증유지)* | **3** | Resolved 2 (`SEC-F006`, `SEC-F008`), Verified 1 (`SEC-F007`) | `SEC-F006` ~ `SEC-F008` |
| **기존 Individual Findings 소계** | **0** | **14 *(14/14 해소)*** | **12** | **3** | **29** | **Resolved 24 / Partially Resolved 1 / Deferred 3 / Verified 1** | `IMP-F022`~`032`, `DBG-F040`~`054`, `SEC-F006`~`008` |
| Pass 2: Re-audit #1 신규 발견 (Known Issues) | 0 | 0 | **2** *(비차단)* | 0 | **2** | Needs Fix 2 (Phase 2 초반 보강 권고) | `DBG-F055`, `DBG-F056` |
| **누적 총계 (Individual Findings)** | **0** | **14 *(잔존 0)*** | **14 *(활성 Known 2 + 부분 1 + 이월 2)*** | **3 *(잔존 차단 0)*** | **31** | **차단 0건 (PASS)** | `IMP-F022`~`032`, `DBG-F040`~`056`, `SEC-F006`~`008` |
| Cross-Pass Conflicts (별도 집계) | — | — | — | — | **3** | **3/3 Resolved (활성 0건)** | `XPF-F006` ~ `XPF-F008` |

### Status별 발견 집계 (기존 29건 + 신규 2건 = 31건)

| Status | 기존 29건 | 신규 2건 | 누적 합계 | 심각도 분포 | 해당 Finding ID |
| --- | ---: | ---: | ---: | --- | --- |
| `Resolved` *(재감사 해소)* | **24** | 0 | **24** | Major 14, Minor 9, Info 1 | `IMP-F022`~`030`, `DBG-F040`~`052`, `SEC-F006`, `SEC-F008` *(Verified 포함)* |
| `Partially Resolved` | **1** | 0 | **1** | Minor 1 | `DBG-F053` *(9개 공백 중 8개 해소; 잔여 1건 `DBG-F055` 분리)* |
| `Deferred to Later Phase` | **3** | 0 | **3** | Minor 2, Info 1 | `IMP-F031` *(Phase 2~3)*, `IMP-F032` *(Phase 4)*, `DBG-F054` *(Phase 6)* |
| `Verified` | **1** | 0 | **1** | Info 1 | `SEC-F007` *(54종 정적 검증 보강 · Phase 6 예방 이월 추적)* |
| `Needs Fix` *(신규 Known Issues)* | **0** | **2** | **2** | Minor 2 *(비차단)* | `DBG-F055`, `DBG-F056` |
| `Needs Spec Clarification` | **0** | 0 | **0** | — | 없음 (`IMP-F029` 선택지 A 확정·해소) |
| `Accepted Risk` | **0** | 0 | **0** | — | 없음 (신규 승인 0건) |
| `Rejected as False Positive` | **0** | 0 | **0** | — | 없음 |
| `Hold` | **0** | 0 | **0** | — | 없음 |
| **합계** | **29** | **2** | **31** | **Critical 0 / Major 14(잔존 0) / Minor 14 / Info 3** | **전수 일치 (24 + 1 + 3 + 1 = 29; + 2 = 31)** |

---

## 1. Audit Scope

### 1.1 프로젝트 및 실행 환경 인벤토리

- **프로젝트 경로**: `d:\godot\garbagehero`
- **프로젝트 유형**: 3D 액션 RPG 데스크톱 게임 (Godot 4 게임 클라이언트 + Blender 3D 자산 생성 파이프라인 + Python 빌드/QA/패키징 스크립트)
- **사용 언어 · 프레임워크 · 런타임**:
  - 게임 로직 · 테스트: GDScript (Godot `4.7.2.stable.official.ed1daf0bf`, `config/name="고물용사 · Garbage Hero"`, `config/version="0.5.0"`)
  - 셰이더: Godot Shader Language (`game/scripts/world/landscape.gdshader`, `game/scripts/world/village_prop.gdshader`, `game/scripts/world/water.gdshader`, `game/scripts/world/painted.gdshader`, `game/scripts/world/contact.gdshader`)
  - 빌드 · 자산 도구: Python 3 (`scripts/build.py`, `scripts/install_ci_godot.py`, `art/ui_workshop/build_glyphs.py`), Blender 5.2 스크립트 (`art/blender/field_props_v060.py`)
  - 렌더링 백엔드: Forward+ Vulkan (시각 캡처 5종 검수), 헤드리스 검증 (`--headless --fixed-fps 60`)
- **의존성 매니페스트**: 별도 외부 패키지 매니저(`package.json`, `pyproject.toml`, `Cargo.toml` 등) 없음. Godot 단일 바이너리(`4.7.2.stable.official.ed1daf0bf`) 및 Python 표준 라이브러리 기반 스크립트 사용.
- **자산 현황**: `game/assets/models/field/` 총 **55종 GLB** (기존 24 + 신규 31; 전체 152종 GLB), `game/assets/ui/glyphs/` 총 **54종 SVG** (`pin.svg` 신규 추가).

### 1.2 점검 문서 및 누락 문서 (Required Inputs 대조)

| 구분 | 문서 경로 | 재감사 활용 및 상태 |
| --- | --- | --- |
| **직전 감사 기준** | `docs/audit/audit_report_5.md` | 5차 감사 29건 Finding (`IMP-F022`~`032`, `DBG-F040`~`054`, `SEC-F006`~`008`), 3건 `XPF-F006`~`008`, Section 10 정량 재감사 게이트 기준 |
| **점검 완료 (현행 기획)** | `tasks/volume_up_060.md` | Phase 1~6 로드맵, 감사 #5 확정 정책(`34-38`행: `IMP-F023`, `IMP-F029` 선택지 A, `IMP-F027`), 39/39 검증 기록(`106-139`행), 이월 추적 메모(`140-143`행) 동기화 확인 |
| **점검 완료 (제품 · 설계)** | `spec.md`, `designs.md` | 수계 공식, Save Schema v4 보존, Phase 1 원정 단위 웨이포인트 비영속성, 외곽 `district_5`/`district_6` `index % 5` 임시 매핑, `DESIGN_DECISIONS.md` 현행 관리 정책 정합화 확인 |
| **점검 완료 (보조 기준)** | `IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md` | `v0.6.0 Phase 1 확장 계약 (2026-12-19 기준)` 및 감사 #5 시정 결정 6건 동기화·심볼 실존 대조 완료 |
| **점검 완료 (빌드 · 운영)** | `BUILD_GUIDE.md`, `README.md`, `CHANGELOG.md`, `LESSONS_LEARNED.md` | `BUILD_GUIDE.md:60, 62` SVG `54종(정적 참조 포함)` 및 공식 QA `38종 + benchmark_cancel.gd = 39종` 동기화 확인 |
| **점검 완료 (거버넌스)** | `AGENTS.md`, `AI_AUDIT_DOC_STANDARD.md` | D3D 프로토콜, 3-Pass 재감사 규격(Section 3, 6, 9, 12, 16) 준수 |
| **점검 완료 (4차 이월)** | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md` | 4차 이월 항목 `DBG-F036`(Phase 6 Windows 릴리스 120초 GPU 벤치마크 `p95 ≤ 16.7ms`) 연속성 확인 |
| **누락 문서 (Missing Inputs)** | `ADR` 디렉터리, `kanban_board.md`, `SECURITY.md`, `audit_roadmap.md` | 저장소 정책(`spec.md:200`)상 별도 빈 껍데기 문서를 두지 않고 `DESIGN_DECISIONS.md`, `tasks/volume_up_060.md`, `spec.md`/`BUILD_GUIDE.md`/`export_presets.cfg`, `docs/audit/audit_report_1~5.md`로 대체 운용 중 |

### 1.3 점검 대상 변경 파일 인벤토리 (`git status --short`: 수정 42개 · 미추적 225개 = 총 267건)

- **수정 파일 (42개, 5차 26개 대비 시정 과정에서 16개 추가 수정)**:
  - **기준 문서 (5)**: `BUILD_GUIDE.md`, `DESIGN_DECISIONS.md`, `IMPLEMENTATION_SUMMARY.md`, `designs.md`, `spec.md`
  - **데이터 · 번역 (5)**: `game/data/hud_ko.tres`, `game/data/loot_rules.gd`, `game/data/map_ko.tres`, `game/data/quests_ko.tres`, `game/data/region_contracts.gd`
  - **게임 런타임 소스 (14)**: `game/scripts/area_map.gd`, `game/scripts/hud.gd`, `game/scripts/hud_art.gd`, `game/scripts/hud_shell.gd`, `game/scripts/main.gd`, `game/scripts/player.gd`, `game/scripts/session.gd`, `game/scripts/world.gd`, `game/scripts/world/collision_surface.gd`, `game/scripts/world/field_layout.gd`, `game/scripts/world/fields.gd`, `game/scripts/world/height.gd`, `game/scripts/world/scenery_mesh.gd`, `game/scripts/world/terrain.gd`
  - **테스트 (15)**:
    - `game/tests/` (11): `audit_regression_test.gd`, `combat_expansion_test.gd`, `content_030_test.gd`, `enemy_test.gd`, `expansion_030_test.gd`, `item_expansion_test.gd`, `mark_geometry_test.gd`, `quest_book_test.gd`, `terrain_query_test.gd`, `world_test.gd`, `world_traversal_test.gd`
    - `tests/` (4): `area_map.gd`, `field_services_input.gd`, `packaged_glyphs.gd`, `ui_030.gd`
  - **자산 도구 · 시각 캡처 리뷰 (3)**: `art/ui_workshop/build_glyphs.py`, `art/review/map_forest.png`, `art/review/map_town.png`
- **신규 미추적 파일 (225개, 5차 222개 대비 +3개: `audit_report_5.md`, `pin.svg`, `pin.svg.import`)**:
  - **기획서 (1)**: `tasks/volume_up_060.md`
  - **직전 감사 보고서 (1)**: `docs/audit/audit_report_5.md`
  - **Blender 생성 스크립트 · 원본 (32)**: `art/blender/field_props_v060.py`, `art/blender/field/*.blend` 31종
  - **시각 캡처 리뷰 (3)**: `art/review/v060_phase1_biomes.png`, `art/review/v060_phase1_forest.png`, `art/review/v060_phase1_map_forest.png`
  - **게임 3D 에셋 (186)**: `game/assets/models/field/` 내 신규 31종 GLB + 62종 Albedo/ORM PNG + 93종 `.import`
  - **UI SVG 글리프 (2)**: `game/assets/ui/glyphs/pin.svg`, `game/assets/ui/glyphs/pin.svg.import`
- **교차 점검한 무변경 핵심 파일 (설정 · CI/CD · 빌드 · 연동 소스)**:
  - `game/project.godot`, `game/export_presets.cfg`, `game/.mcp/.gdignore`, `scripts/build.py`, `scripts/install_ci_godot.py`, `.github/workflows/build-release.yml`
  - `game/scripts/slot_store.gd` (`SCHEMA = 4`, 0줄 변경), `game/scripts/field_director.gd`, `game/data/quest_book.gd`, `game/scripts/hud_style.gd`, `game/scripts/enemy.gd`, `game/scripts/monster_attack.gd`, `game/data/item_catalog.json`

### 1.4 Cases Checked (Re-audit #1 점검 케이스)

1. **세션 · 보안 경계 · 계약 · 문서 (`session-spec`, 독립 프로브 33/33 checks PASS)**: `main.gd:366-400` `waypoint_travel` 원격(보스 공터)·비문자열/빈문자열/타지역/미존재 ID 6종·전투 중·사망(`hp=0`)·자기표석·미활성 표석 전수 차단 및 토스트 확인; 실제 `player._start_move("dodge", ...)` 5틱 진행 중 텔레포트 시 `player.interrupt_action()` 상태·`collision_mask=5(1|4)`·VFX·`nearby_waypoint` 즉시 동기화; 급접근 `F` 경합(`ui_clock = 0.09`); v0.5.0 30노선 Schema v4 무손실 호환(`v050_full`); `world.set_active_waypoints()` 허용 목록 필터; 5개 기준 문서↔코드 심볼 대조; `game/` 트리 위생 및 54종 SVG 정적 참조 검증.
2. **지형 · 곡선 수계 · O(1) LUT · 충돌 · 이동 (`world-terrain`, 격리 프로브 + QA 4종 PASS)**: 6지역 × 3웨이포인트(18곳) 중심·링(`±1.24m`)·표석 고도차(`IMP-F023`); 24횡단(0.5m) + 소교량 3곳(0.25m) LUT bit 1 동치(`DBG-F041`); 6지역 448행 bit 2 최악 코너(`r=1.75, 1.80`) 및 `_deep_prefix` 거짓 양성(`DBG-F049`); 12여울 × 남·북 양측 × 3오프셋 72/72 60Hz 탈출 및 외측 차단(`DBG-F042`); 개울 리샘플링 중심선 5점/세그먼트 시각↔논리 일치(`DBG-F043`); 12교량 양단 물리 레이캐스트·12여울 전폭 평탄화·`BridgeRail` 24/24 고유 이름/인덱싱(`DBG-F051`); 8연못 3,600각도 AABB 포함(`DBG-F052`) 및 전 도로 비침수(`IMP-F029`); 웨이포인트 12m 스폰 배제·42소지역 밀도·오프로드 공백(`DBG-F050`); 전 6지역 최대 경사·도로 마스크 테두리 회귀 검증.
3. **3D 프롭 31종 · 필드 배치 · 물리 · 지도/HUD · 시각 캡처 (`props-map-ui`, 6지역 계측 + 54조합 지도 + 3D 물리 캡슐 + 육안 검수)**: `pin.svg` 64×64 로드 및 `MenuCrest`/`NavContext` 텍스처 확인(`IMP-F024`); 6지역 × 3해상도(`800×600`, `1280×720`, `1920×1080`) × 3배율(`1.0`, `1.25`, `1.5`) 최악 16행 범례 54조합 지도 중첩·클리핑·연못 삼각분할 검증(`IMP-F025`, `IMP-F028`); 독립 `_groves()` RNG 재현을 통한 세트피스/LM5~6 이격(`DBG-F045`) 및 비-지면/여울 배제(`DBG-F046`) 실측; 18종 `BIOME_COLLIDERS` GLB AABB 대조 및 보트·아치 2종 3D 캡슐 통과/차단 실측(`DBG-F047`); 입구 표지판 단일화·전투차단 `"이용"` 문구·화산 광차 알베도 휘도 개선(`IMP-F030`); `art/review/` 시각 캡처 5종 직접 육안 검수; `world_test.gd:315-343` 헤드리스 `MultiMesh.get_instance_transform()` 실증 및 `fields.gd:808` 충돌체 누락 검출.
4. **공식 빌드 · 전체 QA 39종 · Windows 패키지 스모크 · 교차 검증 (`p1-verifier`)**: `scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 공식 파이프라인 전수 실행, Section 10 정량 프로브 독립 교차 재현, `DBG-F055`/`DBG-F056` 독립 재현 확정, 워킹트리 비오염 확인.

### 1.5 실행한 재감사 명령어 및 결과 요약

| 목적 | 실행 명령어 (요약) | 결과 | 비고 |
| --- | --- | :---: | --- |
| 공식 빌드 · 전체 QA 39종 · Windows 패키지 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS (`rc=0`)** | 소요 `852.781s`, 39/39 QA PASS, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, `PACKED_GLYPHS windows 54 loaded, 0 failures`, `<TEMP>` 삭제 완료 |
| 세션 · 보안 · Schema v4 독립 프로브 | Godot `4.7.2` 헤드리스 격리 스크립트(`REAUDIT1_SESSION_SPEC_PROBE`) | **PASS (`rc=0`)** | 33/33 checks, 0 failures, 경고/에러 0건 |
| 지형 · LUT · 여울 · 개울 · 교량 독립 프로브 | Godot `4.7.2` 헤드리스 격리 스크립트(`reaudit1_terrain_probe.gd`) + 핵심 QA 4종 | **PASS (`rc=0`)** | 6지역 전 항목 통과 (`wp_dh=0.0000m`, `cr_miss=0`, `bit2_miss=0`, `72/72` 여울 탈출, `pond_aabb=0`) |
| 3D 프롭 · 54조합 지도 · 3D 캡슐 · 시각 검수 | Godot `4.7.2` 헤드리스 종합 프로브 + Python 18종 GLB AABB/알베도/i18n 정적 검증 + `art/review/*.png` 5종 육안 검수 | **PASS (`rc=0`)** | 기존 대상 전원 해소; 신규 비차단 Minor 2건(`DBG-F055`, `DBG-F056`) 발굴 |
| Section 10 정량 교차 프로브 & 신규 결함 재현 | Godot `4.7.2` 헤드리스 독립 교차 검증 스크립트(`p1-verifier`) | **PASS (`rc=0`)** | `f041=0`, `f049=0`, `f052=0`, `f043_max_dev=0.0927m`, `f023=0.0000m`, `f042=72/72`, `DBG-F055`/`056` 독립 재현 확정 |
| 변경 인벤토리 · 파일/줄번호 무결성 확인 | `git status --short`, `git rev-parse HEAD`, Python 읽기 전용 파일·줄번호 대조 | **PASS (`rc=0`)** | 수정 42 / 미추적 225 (`267`줄) 및 인용 경로/줄번호 100% 실존 일치; 실패 명령 **0건** |

### 1.6 39종 공식 QA 스위트 및 Windows 패키지 스모크 전수 결과표 (5차 vs Re-audit #1 대비)

> 실행 환경: `python scripts/build.py --target windows --output <TEMP> --test --smoke` · Godot `4.7.2.stable.official.ed1daf0bf` · 총 소요 **`852.781s`** · `rc=0` · `ERROR: 0` · `SCRIPT ERROR: 0` · `WARNING: 0`.

| # | 테스트 / 검증 게이트 | 5차 결과 (`audit_report_5`) | Re-audit #1 결과 (`audit_report_6`) | 변화 및 검증 비고 |
| ---: | --- | :---: | :---: | --- |
| 1 | `game/tests/session_test.gd` | PASS (1,536 checks) | **PASS (1,536 checks / 0 fail)** | Schema v4 무결성 유지 |
| 2 | `game/tests/progression_test.gd` | PASS (71 checks) | **PASS (71 checks / 0 fail)** | 성장·스킬 도메인 유지 |
| 3 | `game/tests/potions_test.gd` | PASS (67 checks) | **PASS (67 checks / 0 fail)** | 물약 검증·복구 유지 |
| 4 | `game/tests/equipment_test.gd` | PASS (772 checks) | **PASS (772 checks / 0 fail)** | 장비·거래 도메인 유지 |
| 5 | `game/tests/quest_book_test.gd` | PASS (212 checks) | **PASS (216 checks / 0 fail)** | `+4 checks`: 외곽 소지역 5·6 / 랜드마크 4·5 호환 회귀 추가(`IMP-F027`, `DBG-F053`) |
| 6 | `game/tests/appraisal_test.gd` | PASS (37 checks) | **PASS (37 checks / 0 fail)** | 감정 도메인 유지 |
| 7 | `tests/title_flow.gd` | PASS (0 fail) | **PASS (0 fail)** | 타이틀·계승·진입 흐름 유지 |
| 8 | `game/tests/expansion_session_test.gd` | PASS (115 checks) | **PASS (115 checks / 0 fail)** | 구버전 캠페인 이관 유지 |
| 9 | `game/tests/arsenal_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 무기고·직업 무기 유지 |
| 10 | `game/tests/world_test.gd` | PASS (146,790 checks) | **PASS (211,255 checks / 0 fail)** | `+64,465 checks`: 평탄화·주도로·교량/난간·개울·스폰·프롭 단언 대폭 확충 *(단, `315-343`행 그로브 3종은 `DBG-F055` 참고)* |
| 11 | `game/tests/expansion_030_test.gd` | PASS (43 checks) | **PASS (57 checks / 0 fail)** | `+14 checks`: v0.5.0 30노선 Schema v4 보존·신규 랜드마크/보물함 회귀(`IMP-F027`, `DBG-F053`) |
| 12 | `game/tests/item_expansion_test.gd` | PASS (1,147 checks) | **PASS (1,189 checks / 0 fail)** | `+42 checks`: `for district in 7:` 7소지역 전수 40/60 및 `index % 5` 확장(`IMP-F027`, `DBG-F053`) |
| 13 | `game/tests/content_030_test.gd` | **FAIL (7 fail)** | **PASS (324 checks / 0 fail)** | **해소 (`IMP-F022`)**: `512×448m`·7소지역·5보물함·3웨이포인트 갱신 |
| 14 | `game/tests/ecology_test.gd` | PASS (2,124 checks) | **PASS (2,124 checks / 0 fail)** | 7소지역 스폰 밀도 유지 |
| 15 | `game/tests/combat_expansion_test.gd` | **FAIL (36 fail)** | **PASS (75 checks / 0 fail)** | **해소 (`IMP-F022`)**: 동적 곡선 강·횡단·수계 좌표 조회로 갱신 |
| 16 | `game/tests/combat_boundary_test.gd` | PASS (105 checks) | **PASS (105 checks / 0 fail)** | 전투·안전지대 경계 유지 |
| 17 | `game/tests/world_traversal_test.gd` | PASS (102 checks) | **PASS (102 checks / 0 fail)** | 6지역 WASD 횡단·보물함·웨이포인트 접근 유지 |
| 18 | `game/tests/terrain_query_test.gd` | PASS (19,332 checks) | **PASS (94,154 checks / 0 fail)** | `+74,822 checks`: 24횡단 전폭(`DBG-F041`), 8연못 3,600각도(`DBG-F052`), `r=1.7/1.75/1.8/20.0`·epsilon 스위프(`DBG-F049`, `DBG-F053`); `analytic_us=84433` → `lut_us=1415` (**~59.7배 가속**) |
| 19 | `game/tests/mark_geometry_test.gd` | PASS (28 checks) | **PASS (28 checks / 0 fail)** | 곡선 수계 예고 기하 동치 유지 |
| 20 | `game/tests/player_test.gd` | PASS (0 fail / 579f) | **PASS (0 fail / 579f)** | `interrupt_action()` 추가 후 이동·전투 회귀 없음 |
| 21 | `game/tests/enemy_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 적 수변 속도·비관통 유지 |
| 22 | `game/tests/save_guard_test.gd` | PASS (0 fail) | **PASS (0 fail)** | 슬롯 잠금·원자 교체 유지 |
| 23 | `game/tests/audit_regression_test.gd` | PASS (79 checks) | **PASS (85 checks / 0 fail)** | `+6 checks`: `DBG-F048` 실강+`deep`, `DBG-F042` 36/36 여울 60Hz 탈출, `DBG-F051` 난간 4/4 인덱싱, `IMP-F024` 정적 SVG |
| 24 | `tests/retry_cleave.gd` | PASS (0 fail) | **PASS (0 fail)** | 재도전·전투 입력 유지 |
| 25 | `tests/mixed_groups.gd` | **FAIL (6 fail)** | **PASS (12 pairs / 0 fail)** | **해소 (`DBG-F040`, `IMP-F022`)**: 전 6지역 고립 단일 스폰 제거, `slots=0/1` 포함 12/12 `<= 5.0m` |
| 26 | `tests/forest_paths.gd` | PASS (566 wp / 0 fail) | **PASS (566 wp / 0 fail)** | 숲 양방향 왕복 주행 유지 |
| 27 | `tests/progression_input.gd` | PASS (67 clicks) | **PASS (67 clicks / 0 fail)** | 성장 UI 실제 클릭 유지 |
| 28 | `tests/area_map.gd` | PASS (0 fail) | **PASS (0 fail)** | `IMP-F025`/`IMP-F028` 전 6지역 마커/라벨 중첩 `0` 및 `800×600·150%` 범례 폭 단언 추가 |
| 29 | `tests/audio_shutdown.gd` | PASS (0 fail) | **PASS (0 fail)** | 오디오 종료 안정성 유지 |
| 30 | `tests/ui_030.gd` | **FAIL (2 fail)** | **PASS (25 checks · 24 clicks / 0 fail)** | **해소 (`IMP-F022`)**: `512×448m`·7소지역·4횡단·5보물함·3웨이포인트 갱신 |
| 31 | `tests/ui_workshop.gd` | PASS (73 checks) | **PASS (73 checks / 0 fail)** | 공방 UI 기본 유지 |
| 32 | `tests/ui_workshop_wide.gd` | PASS (13 checks) | **PASS (13 checks / 0 fail)** | 공방 UI 와이드 유지 |
| 33 | `tests/ui_hint_stability.gd` | PASS (5 checks) | **PASS (5 checks / 0 fail)** | HUD 힌트 안정성 유지 |
| 34 | `tests/ui_workshop_review.gd` | PASS (43 checks) | **PASS (43 checks / 0 fail)** | 공방 UI 검수 유지 |
| 35 | `tests/field_services_input.gd` | PASS (16 checks) | **PASS (29 checks · 10 clicks / 0 fail)** | `+13 checks`: `SEC-F006`·`DBG-F044`·`IMP-F024`·`IMP-F030` 웨이포인트 E2E 및 보안 경계 전수 추가 |
| 36 | `tests/jobs_combat.gd` | PASS (0 fail) | **PASS (0 fail)** | 3직업 전투 유지 |
| 37 | `tests/potion_input.gd` | PASS (20 checks) | **PASS (20 checks / 0 fail)** | 물약 입력·소비 유지 |
| 38 | `tests/expedition_layout.gd` | PASS (1,169 checks) | **PASS (1,169 checks / 0 fail)** | 원정 HUD 레이아웃 유지 |
| 39 | `tests/benchmark_cancel.gd` | PASS (`rc=6`) | **PASS (`rc=6`)** | 벤치마크 일시정지 취소 종료코드 정상 |
| **패키지** | **Windows 배포 빌드 + 스모크 (`tests/packaged_glyphs.gd` 포함)** | 미실행 *(5차 QA 4종 실패로 차단)* | **PASS (`rc=0`)** | `GarbageHero-v0.5.0-windows-x86_64.zip` 생성, `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` (`pin.svg` 포함, `.mcp/` 미포함), 패키지 실행·마법사 생성·이어하기 PASS |

### 1.7 6지역 씬 · 프롭 · 충돌체 · 지형 · 시각 캡처 재계측 요약 (5차 vs Re-audit #1)

| 측정 항목 | 5차 실측 | Re-audit #1 실측 | 비고 |
| --- | --- | --- | --- |
| **웨이포인트 18곳 고도차 (`IMP-F023`)** | 최대 `dh = 0.121m` (`h = 2.325m`) | **`wp_h = 0.0000m`, `wp_dh = 0.0000m`** | 6지역 × 3곳 전원 완전 평탄화 (`< 0.02m`) |
| **24횡단 LUT 불일치 (`DBG-F041`)** | `1,559`건 (0.5m 격자 780건) | **`0`건** (24횡단 + 소교량 3곳 전수) | `surface_at == _surface_analytic` 100% 동치 |
| **여울 Z경계 60Hz 탈출 (`DBG-F042`)** | `0/36` 통과 (36/36 정지) | **`72/72` 탈출 성공** + **`72/72` 외측 차단 유지** | 남·북 양측 전수 확장 검증 |
| **개울 시각↔논리 이탈 (`DBG-F043`)** | `4.17 ~ 4.68m` | **중심선 이탈 `0.000m`** (`miss=0`, 최대 편차 `0.0927m < 0.25m`) | Catmull-Rom 3m 단일 리샘플링 통일 |
| **세트피스↔그로브 간섭 (`DBG-F045`)** | 세트피스 50.3% · LM5~6 47.2% 관통 | **`near_lm56 = 0`**, **`min_sp_grove = 5.50 ~ 5.54m`** (`>= 4.5m`) | 독립 RNG 재생 + Vulkan 시각 캡처 확인 |
| **프롭 수면 · 여울 배치 (`DBG-F046`)** | 얕은물 414 · 늪 44 · 여울 18 · 개울 12 (모닥불 3) | **`sp_non_ground = 0`**, **`bad_water = 0`** *(R3 갈대 예외 5건)*, **`ford = 0`** | 물 위 모닥불·강가 부유 프롭 0건 |
| **슬롯 9·10 충돌체 · 아치/보트 (`DBG-F047`)** | ~5,936개 누락 · 보트 90° 회전 · 아치 중앙 차단 | **슬롯 9·10 solid 100% 생성**, 보트 Z장축(`1.82×1.00×3.45`), 아치 2종 2-기둥 중앙 개방(`1.86m`/`1.60m`) | `SB 319~341` (5차 `316~340`, 급증 억제), `CS 1,729~3,868` (5차 `1,402~2,692`) |
| **지도 54조합 매트릭스 (`IMP-F025`/`028`)** | 매 지역 9건 중첩 · `800×600·150%` 6px 클리핑 | **54/54조합 `overlaps = 0`**, **`has_wp = true`**, 가로/세로 클리핑 **0건** | 8개 연못 삼각분할 `8/8` 정상 |
| **씬 노드 · 삼각형 · 스폰 (`DBG-F050`/`054`)** | `MM 3,844~4,583`, `tris 2.47~9.08M`, `sites 1,869~1,928` | `MM 3,963~4,711`, `tris 2.35~8.86M`, `sites 2,495~2,663`, 최단 WP 스폰 `12.01~12.08m`, `D0` 39m 최소 `70개` | `FieldDirector` 0.25s 스캔 `0.24~0.33ms`; 최대 경사 `9.7°~23.2° ≤ 45°` |
| **시각 캡처 5종 육안 검수** | 관통·수면 부유·지도 은폐·이중 표지판·저대비 광차 확인 | `v060_phase1_forest.png`, `v060_phase1_biomes.png`, `v060_phase1_map_forest.png`, `map_forest.png`, `map_town.png` **5/5 통과** | 관통·수면 부유·지도 은폐 0건, 단일 이정표·평탄 표석 링·황동/불씨 광차 대비 확인 |

### 1.8 Excluded Scope (제외 디렉터리 및 Cases Excluded)

| 제외 경로 | 분류 | 제외 사유 |
| --- | --- | --- |
| `.git/` | VCS 메타데이터 | 커밋 해시(`65052a4`)·브랜치·`git status` 조회 외 내부 오브젝트 제외 |
| `game/.godot/` | 자동 생성 캐시 | 엔진 재생성 임포트 캐시 (단, `pin.svg` `.ctex` 및 31종 GLB/PNG 임포트 로드 여부는 Godot 런타임으로 확인) |
| `dist/` | 이전 릴리스 아카이브 | v0.5.0 기존 배포물 보존; 본 재감사 Windows 패키지 빌드는 격리 임시 디렉터리(`<TEMP>`)에서 수행 후 즉시 삭제 |
| `artifacts/` | 과거 감사 산출물 | 3·4차 감사 재현 증거 보존 디렉터리로 현행 Phase 1 재감사 범위 외 |
| `licenses/`, `design-system/`, `docs/media/` | 법무 · 참조 · 과거 미디어 | Phase 1 시정 변경 없음 |

- **Cases Excluded (미검증 · 범위 외 케이스)**:
  - **Phase 2~6 미구현 기능**: 카르토그래피 지도·줌/패닝·미니맵·탐험 안개(Phase 2), 마을 `96×80m` 확장·실내 8곳·여관 숙박/버프(Phase 3), 상태이상·135도안·소모품 6종·스킬 21종·Save Schema v5(Phase 4), 다종 무리·웨이브·네임드 18종·보스 2페이즈(Phase 5), 최종 릴리스 성능 최적화·문서 일괄 동기화(Phase 6).
  - **공식 Windows 릴리스 120초 GPU 벤치마크**: `BUILD_GUIDE.md` 공식 조건(지옥 3 · 화산 41액터 · 1920×1080 Vulkan Forward+ · 예열 30초 + 수집 120초 · `p95 ≤ 16.7ms`)은 Phase 6 성능 게이트(`DBG-F054`, 4차 `DBG-F036`)와 연계 추적.
  - **Linux 네이티브 데스크톱 GPU 및 Linux 패키지 스모크**: 본 실행 환경은 Windows x86_64이며 Linux 빌드는 CI(`.github/workflows/build-release.yml`) 및 Phase 6 최종 릴리스에서 수행.
  - **장기 수동 플레이 · 체감 밸런스 · OS 접근성 보조기구**: 전 30노선 자연 플레이, 보물함 3→5개 증가에 따른 경제 체감 밸런스(`IMP-F027` Notes), OS별 IME/스크린리더 출력.
  - **직접 파일 수정**: `AI_AUDIT_DOC_STANDARD.md` Section 3.1에 따라 재감사 중 프로젝트 소스·테스트·문서·설정·에셋을 수정하지 않음.

---

## 2. Executive Summary

- **최종 판정: `PASS`** — 직전 5차 감사(`docs/audit/audit_report_5.md`, `HOLD`)에서 지적된 **차단 Major 14건(`IMP-F022`~`025`, `DBG-F040`~`048`, `SEC-F006`)이 전원 `Resolved`** 되었고, **Cross-Pass Conflicts 3건(`XPF-F006`~`008`) 역시 전원 `Resolved`**, **`Needs Spec Clarification` 1건(`IMP-F029`)도 기획 확정·코드/테스트 반영으로 0건화**되었습니다.
- **공식 빌드 · QA · Windows 패키징 게이트 완전 통과**: `python scripts/build.py --target windows --output <TEMP> --test --smoke` 단일 실행에서 **공식 QA 39/39 PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, 소요 `852.781s`, Windows 배포 패키지 기동·마법사 생성·이어하기 및 `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root`까지 무결하게 통과했습니다.
- **핵심 영역별 시정 성과**:
  - **보안 · 상태 경계**: `main.gd:366-400`에 `session.service_at("waypoint")`·입력 타입(`String`)·생존(`hp > 0`)·자기표석/미활성 차단·토스트 및 `player.interrupt_action()`(`player.gd:221-239`)을 통합 강제해 원격/사망 텔레포트와 상태 잔존 결함을 완전 차단했습니다. 또한 Phase 4 선행 API `world.set_active_waypoints()`(`world.gd:397-412`)에 허용 목록 필터와 `default_active` 보존을 선반영했고, Save Schema v4 보존 및 v0.5.0 30노선 무손실 호환을 재검증했습니다.
  - **지형 · 곡선 수계 · O(1) LUT · 이동**: 18곳 웨이포인트 완전 평탄화(`wp_dh = 0.0000m`), 24횡단+소교량 LUT bit 1 동치(`miss=0`), bit 2 `r=1.75/1.80` 동치(`miss=0`), 12여울 남·북 양단 72/72 60Hz 탈출 및 외측 차단, 개울 Catmull-Rom 3m 단일 리샘플링(`miss=0`, 편차 `0.0927m`), 교량 양단 레이 오차 `< 1cm` 및 `BridgeRail` 24/24 고유 인덱싱, 8연못 3,600각도 AABB 포함 및 주도로 비침수(`0건`), 입구 첫 포켓 고립 해소(`tests/mixed_groups.gd` 12/12 PASS)와 웨이포인트 12m 스폰 배제를 모두 정량 검증했습니다.
  - **3D 프롭 · 물리 · 지도 · HUD · 문서**: `_setpiece_footprints` 기반 그로브 이격(`min_sp_grove = 5.50~5.54m`), 비-지면·여울 프롭 배제(`bad_water=0`, `ford=0`, 물 위 모닥불 0건), 18종 `BIOME_COLLIDERS`·보트 Z장축·아치 2-기둥 중앙 개방·슬롯 9·10 셀 공유 충돌체, `pin.svg`(54종), 54조합 지도 무중첩·무클리핑, 시각 캡처 5종 육안 통과, 5개 기준 문서 동기화를 확인했습니다.
- **Re-audit #1 신규 발견 2건(`DBG-F055`, `DBG-F056`)의 비차단 맥락**:
  - **`DBG-F055` (`Minor`, `TEST-001`)**: `game/tests/world_test.gd:315-343`의 그로브 3종 회귀 단언이 Godot `4.7.2 --headless`에서 항상 `(0,0,0)`을 반환하는 `MultiMesh.get_instance_transform()`에 의존해 헤드리스 CI에서 False-Green인 테스트 보강 과제입니다(`DBG-F053`이 `Partially Resolved`인 유일한 사유). **실제 제품 코드(`fields.gd`) 자체의 수정은 독립 `_groves()` RNG 재생 프로브와 Forward+ Vulkan 시각 캡처 5종으로 정상 해소가 교차 입증**되었으므로 Phase 1 제품 품질 차단 사유가 아닙니다.
  - **`DBG-F056` (`Minor`, `DBG-001`)**: `game/scripts/world/fields.gd:808` `_theme_setpieces()`(`kind_cursor % 4 == 3`, 지역당 5클러스터)의 보조 프롭 `biome_prop(2, ..., false)`만 충돌체가 꺼져 `_groves()`(`fields.gd:876-886`, `true`)와 국소 불일치합니다. 핵심 `DBG-F047` 범위(슬롯 9·10 전역 수백 건, 18종 AABB, 보트 축, 아치 2-기둥)는 완전 해소되었으므로 비차단 Known Issue로 분리해 Phase 2 초반 1줄(`false → true`) 보강을 권고합니다.
- **Phase 2 진입 적합성**: Phase 1의 지형·수계·LUT·프롭·물리·웨이포인트·보안·Schema v4 호환성 계약이 모두 정량 검증되었으므로 **Phase 2(고해상도 카르토그래피 지도 · 줌/패닝 · 실시간 미니맵 · 탐험 안개)** 진입에 적합합니다.

---

## 3. Pass 1: Implementation Compliance (Re-audit #1)

### 3.1 기존 Finding 11건 (`IMP-F022` ~ `IMP-F032`) Re-audit #1 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (5차) · 심각도 | Re-audit #1 상태 | 수정 파일 · 문서 및 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`IMP-F022` (Re-audit #1)** | `tasks/volume_up_060.md` "전체 검증 통과" 주장과 `scripts/build.py` 공식 QA 스위트 4종 실패 불일치 · `Major` | **`Resolved`** | `game/tests/content_030_test.gd:10,29-32`, `game/tests/combat_expansion_test.gd:108-130`, `tests/ui_030.gd:158-159`, `game/scripts/world.gd:238-256`, `tasks/volume_up_060.md:38,106-131` | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | 공식 QA **39/39 PASS (`0 failures`, `852.781s`, 0 ERROR/WARNING)**: `content_030` 324 checks, `combat_expansion` 75 checks, `mixed_groups` 12 pairs, `ui_030` 25 checks·24 clicks 전원 통과 및 `tasks/volume_up_060.md` Section 5 동기화 확인 | 없음 *(참고: `tasks/volume_up_060.md:129` `quest_book_test` 체크수 221 vs 현행 실측 216은 비차단 사소 차이)* |
| **`IMP-F023` (Re-audit #1)** | `height.gd` 외곽 웨이포인트 12곳 평탄화 누락 · `Major` | **`Resolved`** | `game/scripts/world/field_layout.gd:455-461`, `game/scripts/world/height.gd:180-181`, `game/tests/world_test.gd:28-29,145-151`, `tasks/volume_up_060.md:25,35`, `DESIGN_DECISIONS.md:16` | `world_test.gd` (211,255 checks) + 6지역 웨이포인트 고도 독립 프로브(`#51`, `#54`) + `v060_phase1_forest.png` 육안 검수 | 전 6지역 × 3곳(18곳) 중심 고도 **`wp_h = 0.0000m`**, 링 외곽(`±1.24m`) 및 표석(`-1.55m`) 최대 고도차 **`wp_dh = 0.0000m`** (`< 0.02m` 충족); `wp_west` 평탄 지반·회색 링 밀착 육안 확인 | 없음 (최대 지형 경사 `9.7°~23.2° ≤ 45°` 회귀 없음) |
| **`IMP-F024` (Re-audit #1)** | `hud_shell.gd`의 미존재 `pin.svg` 참조로 웨이포인트 패널 헤더·탭 아이콘 공백 · `Major` | **`Resolved`** | `game/assets/ui/glyphs/pin.svg` (+`.import`), `art/ui_workshop/build_glyphs.py:59`, `tests/packaged_glyphs.gd:19-31`, `game/tests/audit_regression_test.gd:378-390`, `tests/field_services_input.gd:97-107`, `BUILD_GUIDE.md:60` | Windows 패키지 스모크(`packaged_glyphs.gd`), `audit_regression_test.gd`, `field_services_input.gd`, 런타임 텍스처 프로브(`#52`) | `pin.svg` `64×64` 로드 성공, `PACKED_GLYPHS windows 54 loaded, 0 failures`, `hud.open_panel("waypoint")` 시 `MenuCrest`/`NavContext` `texture != null` 실측 통과 | 없음 (`packaged_glyphs.gd` 동적 `svg` 정규식 메모는 Section 4.3 Info 참고) |
| **`IMP-F025` (Re-audit #1)** | `area_map.gd` 웨이포인트 범례 누락 및 전 6지역 마커·보물함·소지역 라벨 중첩/은폐 · `Major` | **`Resolved`** | `game/scripts/area_map.gd:127-212,240-250,540-541,613-615`, `game/data/map_ko.tres:128-129`, `game/data/hud_ko.tres:55`, `tests/area_map.gd:88-101` | `tests/area_map.gd` + 54조합 지도 매트릭스(`#52`) + `v060_phase1_map_forest.png`/`map_forest.png` 육안 검수 | 6지역 × 3해상도 × 3배율 **54/54조합 `marker_overlaps=0`, `label_marker_overlaps=0`, `label_overlaps=0`, `has_wp=true`**, 강 볼록 띠 쿼드·연못 삼각분할 `8/8`, 시각 캡처에서 `⑤`↔`cache_grotto` 분리·5보물함·3표석·7소지역·`중계 표석` 범례 확인 | 없음 |
| **`IMP-F026` (Re-audit #1)** | 보조 기준 문서(`IMPLEMENTATION_SUMMARY.md`, `DESIGN_DECISIONS.md`) Phase 1 계약 미동기화 및 `tasks/volume_up_060.md` 강 공식·횡단 램프 표기 불일치 · `Minor` | **`Resolved`** | `IMPLEMENTATION_SUMMARY.md:3-13`, `DESIGN_DECISIONS.md:12-21`, `tasks/volume_up_060.md:24-25,34-38,106-143`, `spec.md:8,159,200`, `designs.md:8`, `BUILD_GUIDE.md:60,62` | 문서↔소스 심볼/좌표 100% 대조 프로브(`#50`) + 라인별 직접 실사 | 이중 사인 강·Catmull-Rom 3m 개울·교량 램프/여울 평탄 수변·웨이포인트 API·`player.interrupt_action()`·152 GLB/54 SVG/39 QA가 6개 기준 문서 전반에 모순 없이 동기화됨 | 없음 |
| **`IMP-F027` (Re-audit #1)** | `loot_rules.gd` 신규 소지역 `5·6`의 `index % 5` 암묵 매핑 미문서화 및 `quests_ko.tres:13` 구 3종 문구 미동기화 · `Minor` | **`Resolved`** | `game/data/quests_ko.tres:13`, `spec.md:159`, `tasks/volume_up_060.md:37`, `DESIGN_DECISIONS.md:18`, `game/tests/item_expansion_test.gd:79,95`, `game/tests/quest_book_test.gd:86-98`, `game/tests/expansion_030_test.gd:125-149` | `item_expansion_test.gd` (1,189), `quest_book_test.gd` (216), `expansion_030_test.gd` (57) + `#50` 정규 ID `valid_save` 프로브 | `quests_ko.tres:13`에 5종 보물함(`동굴·폐허·전망대·전초·제단`) 전수 반영; `district_5`/`district_6` → `index % 5` 임시 브리지 3개 문서 명시 및 7소지역 전수 40/60 통과 | Phase 6 보물함 +67% 경제 밸런스 참고 유지(`audit_report_5` Notes); `quest_book_test:91,94` Info 메모(Section 4.3) |
| **`IMP-F028` (Re-audit #1)** | `area_map.gd` `800×600` · `150%` 글자 배율에서 우측 범례 가로 클리핑 · `Minor` | **`Resolved`** | `game/scripts/area_map.gd:514-569,584-638`, `game/scripts/hud.gd:474-477`, `tests/area_map.gd:84-87` | `tests/area_map.gd` + 54조합 최악 16행 범례 프로브(`#52`) + `ui_030.gd`/`expedition_layout.gd` | 최악 16행 범례 54/54조합(`800×600·150%` 포함) `max_line_w <= text_w`, `bottom_y <= am.size.y` (가로/세로 클리핑 **0건**); `map_surface_hint` 150%(`1067px`) `1280×720` 1줄 완표시·`800×600` 안전 2줄 래핑 확인 | 없음 |
| **`IMP-F029` (Re-audit #1)** | Region 3 `3:temple_marsh` 늪 수면의 동부 외곽 주도로(`route 5`) 침수·차단 *(기존 `Needs Spec Clarification`)* · `Minor` | **`Resolved`** | `tasks/volume_up_060.md:36`, `DESIGN_DECISIONS.md:17`, `game/scripts/world/field_layout.gd:66`, `game/tests/world_test.gd:191-206` | `world_test.gd` (211,255 checks) + 6지역 8연못×전 도로 계층 독립 프로브(`#51`, `#54`) | **선택지 A(주도로 비침수 유지)** 공식 확정; `3:temple_marsh` 중심 `(164,-142) → (172,-184)` 이동; 8개 연못/늪 전부 `BOUNDS` 내 수용(`pond_oob=0`) 및 전 도로 계층(tier 0/1/2) 겹침 **`0건`** | 없음 (`Needs Spec Clarification` 0건화 완료) |
| **`IMP-F030` (Re-audit #1)** | 입구 이중 표지판 중복, 웨이포인트 전투차단 "대화" 문구 불일치, 화산 광차 저대비 · `Minor` | **`Resolved`** | `game/scripts/world/fields.gd:269-275,399`, `game/data/hud_ko.tres:352-353`, `game/scripts/hud_art.gd:63`, `game/scripts/main.gd:318`, `art/blender/field_props_v060.py:810-860` (+ `prop_volcano_minecart.glb`/PNG 재임포트) | `tests/field_services_input.gd:120-122` + Python Albedo 휘도 계측(`#52`) + `v060_phase1_forest.png`/`biomes.png` 육안 검수 | 입구 절차적 표지판 제거 후 GLB 1개 단일화; 전투 차단 시 `waypoint_service_wait`("전투 종료 후 이용")/`waypoint_service_combat`("...표석을 이용할 수 있습니다.") 분기 검증; 화산 광차 황동 림·불씨 광석 보강(Albedo 평균 휘도 `124.5`, 육안 시인성 뚜렷 개선) | 없음 |
| **`IMP-F031` (Re-audit #1)** | 비산림 바이옴(사막·묘지·설산·화산)의 나무 그루터기(슬롯 5)·녹색 이끼 바위(슬롯 7) 테마 이질감 · `Minor` | **`Deferred to Later Phase`** | `tasks/volume_up_060.md:141` (슬롯 7 누락 보강 완료) | `tasks/volume_up_060.md:141` 이월 추적 대조(`#52`) | 5차 권고대로 `tasks/volume_up_060.md:141`에 슬롯 5(`prop_tree_stump`)와 **슬롯 7(`prop_boulder_moss`)** 2종 모두 Phase 2~3 폴리시 이월 대상으로 명시 보강됨 | Phase 2~3 비산림 바이옴 분기 구현 시 재검증 |
| **`IMP-F032` (Re-audit #1)** | Phase 4 선행 미호출 API(`world.set_active_waypoints`) 및 Phase 1 웨이포인트 원정 단위 비영속성 안내 누락 · `Info` | **`Deferred to Later Phase`** | `game/scripts/world.gd:397-412`, `spec.md:8`, `designs.md:8`, `IMPLEMENTATION_SUMMARY.md:7-8`, `DESIGN_DECISIONS.md:14`, `tasks/volume_up_060.md:142` | 5개 기준 문서 대조 + `world.set_active_waypoints()` 변조 배열 독립 프로브(`#50`, `#51`) | 5개 기준 문서에 Phase 1 원정 단위 비영속 운영·Phase 4 v5 영구 저장 전환 일관 명기; `world.gd:397-412`에 Phase 4 주석 및 `SEC-F008` 허용 목록 필터·`default_active` 보존 선반영 완료 | Phase 4 Save Schema v5 연결 시 호출 경로·저장 복원 통합 검증 |

- **Pass 1 Re-audit #1 신규 발견**: **0건**.

---

## 4. Pass 2: Debug / Engineering Quality (Re-audit #1)

### 4.1 기존 Finding 15건 (`DBG-F040` ~ `DBG-F054`) Re-audit #1 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (5차) · 심각도 | Re-audit #1 상태 | 수정 파일 및 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`DBG-F040` (Re-audit #1)** | 입구 첫 포켓 고립으로 전 6지역 혼합 무리(`slots=0/1`) 파트너 거리(`6.54~7.00m > 5.0m`) 회귀 · `Major` | **`Resolved`** | `game/scripts/world.gd:238-256` | `tests/mixed_groups.gd` (공식 QA #25 + `#51` 단독 실행) | 반경 `[1.55m, 4.5m]` 파트너 후보가 없는 고립 단일 스폰 제거 후 전 6지역 **`12/12 pairs <= 5.0m`, `0 failures` (`rc=0`)** | 초기 빌드 `O(N²)` 필터는 Phase 6 `DBG-F054` 참고(Section 4.3) |
| **`DBG-F041` (Re-audit #1)** | O(1) LUT(`_near_water` bit 1) 횡단 지점 마진 누락으로 24개 횡단 `surface_at()` ↔ `_surface_analytic()` 전 지역 불일치 · `Major` | **`Resolved`** | `game/scripts/world/field_layout.gd:526-532,557-560,566,572-582`, `game/tests/terrain_query_test.gd:52-66` | `terrain_query_test.gd` (94,154 checks) + 24횡단(0.5m)·소교량 3곳(0.25m) 독립 프로브(`#51`, `#54`) | `crossing_boxes.grow(1.5)` + 소교량 포함 + `floori` `-1.0` 보정 + 강 `[r_min_x-6.5, r_max_x+6.5]` 적용 후 불일치 **`0건`** (구 1,559건 → 0건) | 없음 |
| **`DBG-F042` (Re-audit #1)** | `constrain_motion` + `_escape_clearance` 여울(Ford) Z경계 마진 내 연속 탈출 기울기 부재 (36/36 정지) · `Major` | **`Resolved`** | `game/scripts/world.gd:100-115`, `game/tests/audit_regression_test.gd:354-376` | `audit_regression_test.gd` (85 checks) + 6지역 × 2여울 × 남·북 양측 × 3오프셋 독립 프로브(`#51`, `#54`) | `crossing_pen_z * 10.0` 연속 중심 Z 기울기 + `river_pen * 0.25` 도입 후 **72/72 케이스** 안쪽 60Hz 탈출 성공(`> 0.04m`) 및 바깥 깊은물 방향 **72/72 차단 유지(`<= 0.005m`)** | 없음 |
| **`DBG-F043` (Re-audit #1)** | 개울(`stream`) 시각 Catmull-Rom 리본과 논리 직선 세그먼트 얕은물 판정 간 전 지역 4.17~4.68m 이탈 · `Major` | **`Resolved`** | `game/scripts/world/field_layout.gd:297-313,492-506`, `game/scripts/world/terrain.gd:39-60`, `game/tests/world_test.gd:288-297` | `world_test.gd` (211,255 checks) + 6지역 개울 중심선 5점/세그먼트 독립 프로브(`#51`, `#54`) | `raw_stream` 완만화 + 3m Catmull-Rom 리샘플링(117~121정점) + `terrain.ribbon()` 선형 세그먼트 통일 후 **`miss = 0`**, 중심선 이탈 **`0.000m`** (최대 편차 `0.0927m < 0.25m`), `bridge_at(r)` 최근접 거리 `0.000m`, `stream_box` 내부 질의 `14~23 µs` | 없음 |
| **`DBG-F044` (Re-audit #1)** | `main.gd:_command("waypoint_travel")` 이동 후 `nearby_waypoint` stale·`player._move`/VFX 미취소·사망/자기표석 가드 및 피드백 누락 · `Major` | **`Resolved`** | `game/scripts/main.gd:210,220-227,307,380-400`, `game/scripts/player.gd:221-239`, `game/data/hud_ko.tres:352-357`, `tests/field_services_input.gd:92-128` | `tests/field_services_input.gd` (29 checks) + `player_test.gd` + `#50` 실제 `dodge` 5틱 텔레포트·급접근 `F` 프로브 | 급접근 `F` 즉시 활성화(`ui_clock=0.09` 경합 해소), 자기표석/미활성/무효/전투/사망 거절 및 토스트 완비, `player.interrupt_action()` 후 `_move==""`, `_dodge_safe==false`, `collision_mask==5(1|4)`, `_fx.ribbon_live==false`, `nearby_waypoint`·`hud.info` 즉시 일치, 쿨다운 미초기화(악용 불가) 확인 | 없음 |
| **`DBG-F045` (Re-audit #1)** | `_groves()`가 `_theme_setpieces()` 및 랜드마크 5~6 오프셋을 회피하지 않아 세트피스 50.3%·외곽 랜드마크 47.2% 직접 관통 · `Major` | **`Resolved`** | `game/scripts/world/fields.gd:45-46,469-471,621-624,638-649,813-815,931-932` | 독립 `_groves()` RNG 재생 프로브(`#52`) + Forward+ Vulkan `v060_phase1_forest.png`/`biomes.png` 육안 검수(`#52`, `#54`) | 전 6지역 `sp=72`, **`near_lm56 = 0`**, **`min_sp_grove = 5.50 ~ 5.54m`** (`>= 4.5m` 전원 충족); 시각 캡처 6바이옴 세트피스 나무/바위 관통 **0건** | 제품 수정 완료. 단, 헤드리스 자동 회귀 테스트(`world_test.gd:315-343`)는 신규 **`DBG-F055`** 로 보강 필요 |
| **`DBG-F046` (Re-audit #1)** | `_groves()` 비-`tall` 산포 및 `_theme_setpieces()` 서브프롭의 얕은 물(414)·늪(44)·여울(18)·개울(12, 모닥불 3개 포함) 수면 위 배치 · `Major` | **`Resolved`** | `game/scripts/world/fields.gd:679-688,757-768,947-948,970-980`, `game/tests/world_test.gd:302-309` | `world_test.gd:302-309` (`setpiece_props` 메타 검사 정상 동작) + 독립 `_groves()` RNG 재생 프로브(`#52`) + `v060_phase1_forest.png`/`biomes.png` 육안 검수 | 전 6지역 **`sp_non_ground = 0`**, **`bad_water = 0`** (R3 늪 갈대 예외 `5`건만 허용), **`ford = 0`**, 물 위 모닥불 **0건**, 시각 캡처 강가 얕은물 부유 0건 | 제품 수정 완료. 단, 그로브 헤드리스 회귀 테스트는 신규 **`DBG-F055`** 로 보강 필요 |
| **`DBG-F047` (Re-audit #1)** | `_groves()` 슬롯 9·10 대형 프롭(~5,936개) 충돌체 누락 및 `biome_prop()` 90° 회전 보트·역전 얼음 아치 충돌체 결함 · `Major` | **`Resolved`** | `game/scripts/world/fields.gd:20-40,120-140,873-888,994-1008`, `game/tests/world_test.gd:343-352` | `world_test.gd` + `world_traversal_test.gd` + Python 18종 GLB AABB 대조 + 3D 캡슐 통과/차단 실측(`#52`, `#54`) | 18종 `BIOME_COLLIDERS` 투명벽 0건, 늪 보트 Z장축(`1.82×1.00×3.45` vs 메시 `1.99×1.01×3.59`), 얼음·예배당 아치 2-기둥 중앙 개방(`1.86m`/`1.60m`, `arch_center_clear=true`, `arch_pillars=2/2`), 슬롯 9·10 셀 공유 충돌체 100% 생성 (`SB 319~341` 억제) | `_theme_setpieces()` 슬롯 2 보조 프롭 지역당 5개소(`fields.gd:808`)는 신규 비차단 Minor **`DBG-F056`** 로 분리 |
| **`DBG-F048` (Re-audit #1)** | `audit_regression_test.gd:383-384` 구 256×224m 강 좌표(`-78.9, 0.0`) 잔존으로 `DBG-F003` 회귀 테스트 무효화 · `Major` | **`Resolved`** | `game/tests/audit_regression_test.gd:432-438` | `audit_regression_test.gd` (공식 QA #23 + `#51` 단독 실행) | `river_center_x(0, 0.0)` 실강 좌표 배치 및 `check(w.surface_at(swimmer.global_position).kind == "deep", ...)` 사전 단언 추가 후 **85 checks, 0 failures** 통과 | 없음 |
| **`DBG-F049` (Re-audit #1)** | O(1) LUT(`_near_water` bit 2) 좌측 `floori()` 및 Z드리프트 누락으로 `clear_for_body(p, r)` (`1.6 < r <= 1.8`) 거짓 양성 · `Minor` | **`Resolved`** | `game/scripts/world/field_layout.gd:541,568`, `game/tests/terrain_query_test.gd:84-107` | `terrain_query_test.gd` (94,154 checks) + 6지역 448행 bit 2 최악 코너 독립 프로브(`#51`, `#54`) | `dz ∈ [-3..+3]` 7점 샘플 + `[r_min_x-3.6, r_max_x+3.6]` 확장 후 `r=1.7, 1.75, 1.8, 20.0` 전수 **`bit2_miss = 0`**, `_deep_prefix` 거짓 양성 **`0`** | 없음 |
| **`DBG-F050` (Re-audit #1)** | 외곽 웨이포인트 스폰 배제 누락(최단 `0.88~1.20m`) 및 `SPAWN_RADIUS(39m)` 유지로 인한 `D0` 밀도 부족·오프로드 ~12% 공백 · `Minor` | **`Resolved`** | `game/scripts/world.gd:222-227`, `game/scripts/world/field_layout.gd:318-348`, `game/tests/world_test.gd:152-163` | `world_test.gd` + `ecology_test.gd` (2,124 checks) + 42소지역 밀도/오프로드 격자 프로브(`#51`, `#54`) | 전 6지역 웨이포인트↔스폰 최단 **`12.01~12.08m`** (구 `0.88m`), 42소지역 39m 내 비중복 스폰 최소 **`70개`** (구 R4 `D0` 28개 → 40체 상한 충분 충족), 32m 오프로드 0후보 공백 `11~12.5% → 0~0.5%` 해소, `FieldDirector` 스캔 `0.24~0.33ms` | 없음 |
| **`DBG-F051` (Re-audit #1)** | 교량 램프 단일 Z단면 오차(`5.02cm`)·R4 여울 `0.82m` 언덕 오분류 및 `BridgeRail` 이름 충돌·`_index_obstacles()` 16/24 누락 · `Minor` | **`Resolved`** | `game/scripts/world/height.gd:79,182-187`, `game/scripts/world/terrain.gd:148-149,453-460,475`, `game/scripts/world/scenery_mesh.gd:152-163`, `game/scripts/world.gd:448-452`, `game/tests/world_test.gd:250-274`, `game/tests/audit_regression_test.gd:343-352` | `world_test.gd` + `audit_regression_test.gd` + 12교량 양단 레이캐스트·12여울·24난간 프로브(`#51`) | 12교량 양단 레이↔`ground_at` 최대 오차 **`0.0048~0.0082m`** (`< 1cm`, 구 `5.02cm`), 12여울 전폭 고도 **`0.0000m`** (R4 구 `0.8187m` 해소), `BridgeRail_*` **24/24 고유 이름·24/24 `_obstacles` 인덱싱·`drop_point()` 겹침 0건**, 대형 경계벽 오인덱싱 **0건** | 없음 |
| **`DBG-F052` (Re-audit #1)** | 유기적 연못/늪 28정점 AABB(`water.rect`)가 해석 곡선 외곽을 최대 `10.76cm` 절단 · `Minor` | **`Resolved`** | `game/scripts/world/field_layout.gd:149`, `game/tests/terrain_query_test.gd:67-83` | `terrain_query_test.gd` (94,154 checks) + 8연못 × 3,600각도 프로브(`#51`, `#54`) | `_poly_bounds(poly).grow(0.35)` 적용 후 전 6지역 8연못 × 3,600각도 AABB 이탈 **`0건`** (구 69~340/3600 → 0) | 없음 |
| **`DBG-F053` (Re-audit #1)** | Phase 1 신규 기능 회귀 테스트 공백 및 수정된 기존 테스트(`world_test`, `terrain_query_test`) 단언 약화 · `Minor` | **`Partially Resolved`** | `game/tests/world_test.gd:27-29,145-163,191-206,250-352`, `game/tests/terrain_query_test.gd:52-107`, `game/tests/audit_regression_test.gd:343-391,432-438`, `game/tests/item_expansion_test.gd:79,95`, `game/tests/expansion_030_test.gd:125-149`, `game/tests/quest_book_test.gd:86-98`, `tests/area_map.gd:84-101`, `tests/field_services_input.gd:80-128`, `tests/packaged_glyphs.gd:19-31` | 공식 QA 39/39 PASS + `#52`/`#54` 헤드리스 `MultiMesh.get_instance_transform()` 단독 검증 | 5차 지적 9개 공백 중 **8개 영역 해소**(`world_test` +64,465 checks, `terrain_query` +74,822 checks, 웨이포인트 E2E/보안 13 checks, 7소지역·v0.5.0 v4·54종 SVG·지도 54조합·양성 `is_flat()` 복원). 단, `world_test.gd:315-343` 그로브 3종 단언은 헤드리스 한계로 미효력 | 잔여 1건 신규 **`DBG-F055`** 분리 추적 (상세 블록 Section 4.2) |
| **`DBG-F054` (Re-audit #1)** | 512×448m 확장 시 MultiMesh 파편화(평균 2.41)·`Painter` 9m 셀·단일 GLB 컬링 부재·고폴리곤 바퀴·초기 빌드 지연 · `Minor` | **`Deferred to Later Phase`** | `tasks/volume_up_060.md:76-78,143` (이월 추적 확인; 슬롯 9·10 셀 공유 충돌체 적용 후 재계측 완료) | 전 6지역 씬/노드/물리 재계측(`#52`) + `FieldDirector` 스캔 측정(`#51`) | 슬롯 9·10 충돌체를 셀 공용 `StaticBody3D`에 합쳐 `SB 319~341`(vs 316~340) 급증 억제, `tot_tris 2.35~8.86M`(전반 소폭 감소), `CS 1,729~3,868`(R4 최대 +1,176), `MM 3,963~4,711`, `FieldDirector` 스캔 `0.24~0.33ms` | Phase 6 공식 120초 GPU 벤치마크(`DBG-F036`)·MultiMesh 셀 통합·초기 빌드 `clustered_sites` 최적화 연계 추적 |

### 4.2 상세 Finding 기록 (`AI_AUDIT_DOC_STANDARD.md` Section 6 필수 14개 필드)

#### [DBG-F053 (Re-audit #1)] Phase 1 신규 기능 회귀 테스트 공백 및 수정된 기존 테스트(`world_test`, `terrain_query_test`) 단언 약화

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: Phase 1 회귀 테스트 커버리지 및 단언 실효성 (`game/tests/world_test.gd:27-29,145-352`, `game/tests/terrain_query_test.gd:52-107`, `game/tests/audit_regression_test.gd:343-391,432-438`, `game/tests/item_expansion_test.gd:79,95`, `game/tests/expansion_030_test.gd:125-149`, `game/tests/quest_book_test.gd:86-98`, `tests/area_map.gd:84-101`, `tests/field_services_input.gd:80-128`, `tests/packaged_glyphs.gd:19-31`)
- **Severity**: `Minor`
- **Status**: `Partially Resolved`
- **Summary**: 5차 감사에서 지적된 9개 회귀 공백·약화 단언 중 8개 영역(웨이포인트 E2E·보안 경계, 7소지역 드롭, v0.5.0 Schema v4 보존, 지도 중첩/클리핑, 정적 SVG 참조, `terrain_query_test` 24횡단·`r=1.7~20.0`·epsilon 스위프, `world_test` 양성 `is_flat()`·교량/난간/개울/주도로/세트피스 메타)은 완전히 복원·확충되었으나, `world_test.gd:315-343`의 그로브 3종 단언이 헤드리스 `MultiMesh.get_instance_transform()` 제약으로 미효력 상태라 `Partially Resolved`로 판정하고 잔여 1건을 `DBG-F055`로 분리한다.
- **Evidence**:
  - **해소 완료 (8개 영역, 공식 QA 39/39 PASS 실측)**:
    1. `tests/field_services_input.gd:80-128`: 웨이포인트 원격/사망/전투/비문자열/자기표석/미활성 차단, 급접근 `F`, `pin.svg` `MenuCrest`/`NavContext`, `dodge` 중단 및 `nearby_waypoint` 즉시 갱신 13개 단언 추가(`29 checks, 0 failures`).
    2. `game/tests/terrain_query_test.gd:52-107`: 24횡단 전폭 LUT(`DBG-F041`), 8연못 3,600각도(`DBG-F052`), `r ∈ [0.0, 0.34, 0.75, 1.35, 1.7, 1.75, 1.8, 3.0, 20.0]` 및 경계 epsilon 스위프 복원(`19,332 → 94,154 checks`).
    3. `game/tests/world_test.gd:27-29, 145-163, 191-206, 250-309, 343-352`: 입구·웨이포인트 양성 `is_flat()` 복원, 18곳 평탄화, 스폰 12m 배제/밀도, 주도로 비침수, 교량 양단 레이캐스트/여울 평탄화/`BridgeRail` 4/4, 개울 중심선, `setpiece_props` 메타 비-지면 0건, `BIOME_COLLIDERS` 보트/아치 검증 추가(`146,790 → 211,255 checks`).
    4. `game/tests/item_expansion_test.gd:79,95` (`for district in 7:`, `1,189 checks`), `game/tests/expansion_030_test.gd:125-149` (v0.5.0 v4 보존, `57 checks`), `game/tests/quest_book_test.gd:86-98` (`216 checks`), `tests/area_map.gd:84-101` (6지역 중첩 0 + `800×600·150%`), `tests/packaged_glyphs.gd:19-31` (`pin.svg` + `hud_shell.gd` 정적 참조), `game/tests/audit_regression_test.gd:343-391,432-438` (`85 checks`).
  - **미해소 잔여 (1개 영역 → `DBG-F055`)**: `game/tests/world_test.gd:315-343`이 Godot `4.7.2 --headless`에서 항상 `(0,0,0)`을 반환하는 `mm.get_instance_transform(idx)`로 `bad_grove_water`, `bad_grove_ford`, `bad_sp_overlap`을 검사해 헤드리스 실행 시 False-Green 상태(`#52`·`#54` 독립 재현).
- **Expected**: 5차 감사에서 지적된 모든 Phase 1 회귀 단언이 공식 헤드리스 QA(`scripts/build.py --test`) 환경에서 실제 결함을 검출할 수 있어야 한다.
- **Actual**: 8개 영역은 헤드리스에서 정상 검출되나, `_groves()` 수면·여울·세트피스 간섭 3종 단언만 헤드리스 MultiMesh 제약으로 실효성이 없다.
- **Impact**: 현재 제품 코드(`fields.gd`)는 정상 수정되었음이 독립 RNG 재생과 Vulkan 시각 캡처로 검증되어 Phase 1 차단 요인은 아니나, 향후 Phase 2~6에서 `_groves()` 회귀가 유입될 때 헤드리스 CI 자동 방어가 비어 있다.
- **Suggested Fix**: `DBG-F055`의 권고대로 `fields.gd:_groves()`가 배치 샘플 메타(`grove_samples`)를 노출하고 `world_test.gd:315-343`이 이를 검증하도록 전환한다.
- **Re-audit Method**: `DBG-F055` 수정 후 헤드리스 `world_test.gd`에서 `grove_samples` 비공백·좌표 분산(`> 200m`) 확인 및 의도적 결함 1건 주입 시 실패 재현으로 `DBG-F053`·`DBG-F055`를 함께 `Resolved`로 종결한다.
- **Owner**: Coder
- **Notes**: Re-audit #1 추적 기록(Section 16): 변경 파일 9개 테스트 전원 재실행(공식 39/39 PASS), 통과 근거 및 잔여 리스크 분리 완료. `DBG-F055` 연계, Phase 1 `PASS` 비차단.

---

#### [DBG-F055] `game/tests/world_test.gd:315-343` 헤드리스 `MultiMesh.get_instance_transform()` 원점 반환으로 인한 그로브 3종 회귀 단언 False-Green

- **Pass**: Debug
- **Pattern**: `TEST-001`
- **Area**: 프롭 수면/여울/세트피스 간섭 회귀 테스트 (`game/tests/world_test.gd:315-343`, `game/scripts/world/fields.gd:990-1024`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — Phase 2 초반 보강 권고)*
- **Summary**: `world_test.gd:315-343`의 `check_props_and_colliders()`가 Godot `4.7.2 --headless`에서 항상 `(0.0, 0.0, 0.0)`을 반환하는 `MultiMesh.get_instance_transform()`에 의존해 `DBG-F045`·`DBG-F046` 그로브 회귀 단언 3종이 헤드리스 CI에서 사문화(False-Green)되어 있다.
- **Evidence**:
  - `game/tests/world_test.gd:324-342`: `MultiMeshInstance3D`를 순회하며 `var t := mm.get_instance_transform(idx); var p := Vector2(t.origin.x, t.origin.z)`로 좌표를 읽어 `bad_grove_water`, `bad_grove_ford`, `bad_sp_overlap` 3종을 검증한다.
  - Godot `4.7.2 --headless` 단독 실증(`#52` `PMU-R1-001` 발굴 + `#54` `p1-verifier` 독립 재현 확정): `mm.set_instance_transform(0, Transform3D(Basis.IDENTITY, Vector3(123, 4, -56)))` 직후 `mm.get_instance_transform(0).origin`을 조회하면 항상 **`(0.0, 0.0, 0.0)`**을 반환한다(헤드리스 더미 `RenderingServer`가 MultiMesh 인스턴스 변환 버퍼를 읽기용으로 보관하지 않음).
  - 결과적으로 공식 헤드리스 QA(`python scripts/build.py --test`)에서 `world_test.gd:340-342`는 전 6지역 ~63,000개 그로브 인스턴스의 실제 배치 좌표 대신 원점 `(0, 0)`만 반복 검사해 항상 `0`으로 통과한다. (`world_test.gd:302-309`의 `setpiece_props` 메타 기반 검사는 정상 동작함.)
  - **제품 코드 정상 입증 교차 근거**: `fields.gd`의 실제 `_groves()` 수정 자체는 `#52` 독립 RNG 재생 프로브(`min_sp_grove = 5.50~5.54m`, `near_lm56 = 0`, `bad_water = 0` [R3 갈대 예외 5건], `ford = 0`) 및 Forward+ Vulkan 시각 캡처(`art/review/v060_phase1_forest.png`, `v060_phase1_biomes.png`)로 정상 해소가 입증됨.
- **Expected**: 공식 헤드리스 QA(`world_test.gd`)가 `_groves()`의 실제 배치 좌표를 읽어 `DBG-F045`(세트피스 4.5m 간섭)·`DBG-F046`(비-지면·여울 배치) 재발 시 즉시 실패해야 한다.
- **Actual**: 헤드리스 환경에서 `MultiMesh.get_instance_transform()`이 모두 원점 `(0, 0)`을 반환해 그로브 회귀 단언 3종이 결함을 탐지하지 못한다.
- **Impact**: 현 Phase 1 제품 코드는 정상이나, Phase 2~6에서 `fields.gd`나 지형/수계 좌표를 변경할 때 그로브 수면·여울·세트피스 관통이 재발해도 헤드리스 자동 QA가 차단하지 못한다.
- **Suggested Fix**: `game/scripts/world/fields.gd:_groves()`에서 인스턴스 추가 시 배치된 `(pos2, variation)` 배열을 `terrain.world` 또는 `axes` 노드에 `set_meta("grove_samples", ...)`로 보관하고, `game/tests/world_test.gd:315-343`이 `mm.get_instance_transform()` 대신 해당 메타 배열을 검증하도록 전환한다(샘플 비공백 및 X/Z 분산 범위 `> 200m` 사전 단언 포함).
- **Re-audit Method**: 헤드리스 `godot --headless --path game --fixed-fps 60 --script res://tests/world_test.gd`에서 `grove_samples` 건수 `> 8,000/지역`·좌표 범위 `> 200m` 통과를 확인하고, 임시로 수면 또는 세트피스 1m 내 그로브 1건을 주입했을 때 해당 단언이 실패함을 검증한다.
- **Owner**: Coder
- **Notes**: **Common Finding** (`props-map-ui` `#52` `PMU-R1-001` + `p1-verifier` `#54` 독립 재현). `DBG-F053` `Partially Resolved`의 직접 원인이며, Phase 1 `PASS` 비차단 Known Issue로 Phase 2 초반 보강 권고.

---

#### [DBG-F056] `game/scripts/world/fields.gd:808` `_theme_setpieces()` 슬롯 2 보조 바이옴 프롭(`with_solid=false`) 물리 일관성 불일치

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 세트피스 바이옴 프롭 물리 충돌 일관성 (`game/scripts/world/fields.gd:806-808, 876-886`)
- **Severity**: `Minor`
- **Status**: `Needs Fix` *(비차단 Known Issue — Phase 2 초반 보강 권고)*
- **Summary**: `fields.gd:808` `_theme_setpieces()`의 `kind_cursor % 4 == 3` 분기(지역당 5클러스터)가 슬롯 2 보조 바이옴 프롭을 `with_solid=false`로 호출해, 동일 프롭을 `with_solid=true`로 배치하는 `_groves()`(`fields.gd:876-886`)와 충돌 동작이 불일치한다.
- **Evidence**:
  - `game/scripts/world/fields.gd:805-808`: `_theme_setpieces()`의 `kind_cursor % 4 == 3`(바이옴 특화 유적·지형 군락, 지역당 22클러스터 중 5개소)에서 주 프롭 `biome_prop(1, base, yaw, ..., true)`는 충돌체를 켜지만, 보조 프롭 808행은 `biome_prop(2, base + off1, yaw + 0.8, 1.05, false)`로 호출해 충돌체를 비활성화한다.
  - 반면 `game/scripts/world/fields.gd:876-886` `_prototypes()`(`_groves()`)는 동일한 슬롯 2 바이옴 프롭 6종(`prop_forest_giant_shroom`, `prop_desert_pots`, `prop_grave_crypt`, `prop_swamp_mangrove`, `prop_snow_ice_arch`, `prop_volcano_lava_rock`)을 모두 `with_solid=true`로 생성한다.
  - `props-map-ui`(`#52` `PMU-R1-002`) 발굴 및 `p1-verifier`(`#54`) 소스 직접 확인 완료.
- **Expected**: 동일한 대형 바이옴 프롭 GLB(석관, 맹그로브, 얼음 아치, 용암 바위 등)는 `_groves()`와 `_theme_setpieces()` 양쪽에서 일관된 물리 충돌(`BIOME_COLLIDERS`)을 제공해야 한다.
- **Actual**: 지역당 5개소 세트피스에 배치된 슬롯 2 보조 프롭만 충돌체가 없어 플레이어와 적이 그대로 관통한다.
- **Impact**: `DBG-F047` 핵심 범위(전역 수백 건의 슬롯 9·10 프롭, 18종 `BIOME_COLLIDERS` 정합, 보트 Z장축, 아치 2-기둥)는 이미 완전 해소되어 영향 범위가 지역당 5개소로 국한된 경미한 물리 비일관성이다.
- **Suggested Fix**: `game/scripts/world/fields.gd:808`의 `biome_prop(2, base + off1, yaw + 0.8, 1.05, false)`를 `true`로 변경한다(단, 변경 후 `world_test.gd`·`world_traversal_test.gd`·`tests/forest_paths.gd`로 도로/스폰 간섭 없음 재확인).
- **Re-audit Method**: 6지역 `_theme_setpieces()`의 `kind_cursor % 4 == 3` 보조 프롭(`p1`) 위치에서 3D 물리 캡슐 충돌 검출 및 `world_test.gd`·`world_traversal_test.gd` 통과 확인.
- **Owner**: Coder
- **Notes**: **Common Finding** (`props-map-ui` `#52` `PMU-R1-002` + `p1-verifier` `#54` 확인). Phase 1 `PASS` 비차단 Known Issue로 Phase 2 초반 1줄 보강 권고.

### 4.3 비차단 `Info` 관찰 메모 (4건, Finding 미승격 · 참고 기록)

1. **`tests/packaged_glyphs.gd:20-25` 동적 `svg` 보간 미포착**: 정규식 `assets/ui/glyphs/([a-z_]+)\.svg`는 리터럴 참조(`keyboard.svg`)만 추출하고 `hud_shell.gd`의 동적 문자열 보간(`"%s.svg" % var`) 키는 직접 파싱하지 않으나, `checked_refs := {"pin": true}` 명시 검증과 디스크 54종 전수 로드(`PACKED_GLYPHS windows 54 loaded, 0 failures`)로 현시점 누락은 없습니다(Phase 6 `SEC-F007` 패키징 스모크 확장 시 함께 고도화 가능).
2. **`game/tests/quest_book_test.gd:86-98` (`91, 94`행) 픽스처 ID**: `_v060_outer_regression()`이 region 0 반복의뢰 테스트 픽스처로 ID `90/91/92`(`(id-24)%6 = 0, 1, 2`)를 사용하고 `Book.valid_save(copy)`를 직접 호출하지 않으나, `#50` 독립 프로브에서 정규 ID(`id=30, district=6` / `id=31, patrol=4,5`)로 `Quests.valid_save()` 통과를 직접 확인했습니다.
3. **`game/scripts/world.gd:239-256` 초기 빌드 `clustered_sites` `O(N²)` 필터**: 보조 스폰 포켓 추가로 `sites`가 `2,495~2,663`개로 늘어난 상태에서 `O(N²)` 근접 파트너 필터가 초기 월드 빌드 시 실행되나, 런타임 `FieldDirector` 0.25s 스캔은 `0.24~0.33ms`로 프레임 병목은 없습니다(Phase 6 `DBG-F054` 초기 빌드 시간 최적화 시 공간 격자 버킷화로 함께 개선 가능).
4. **`tests/field_services_input.gd:99` 미사용 지역변수 `nav_tex`**: `var nav_tex: TextureRect = ...` 선언이 사용되지 않고 101~107행 루프로 `NavContext` 아이콘을 검증합니다(엔진 경고 `0건`, 기능 정상).

---

## 5. Pass 3: Security (Re-audit #1)

### 5.1 기존 Finding 3건 (`SEC-F006` ~ `SEC-F008`) Re-audit #1 추적표 (`AI_AUDIT_DOC_STANDARD.md` Section 16)

| Original Finding ID (Re-audit #1) | 원제 (5차) · 심각도 | Re-audit #1 상태 | 수정 파일 및 줄번호 | 재실행 테스트 / 검증 수단 | 통과 근거 | 잔여 리스크 · 신규 Finding |
| --- | --- | :---: | --- | --- | --- | --- |
| **`SEC-F006` (Re-audit #1)** | `main.gd:_command("waypoint_travel")`의 서비스 근접성(`session.service_at("waypoint")`) 및 입력 타입·생존 검증 우회 · `Major` | **`Resolved`** | `game/scripts/main.gd:366-392`, `game/scripts/session.gd:36`, `tests/field_services_input.gd:80-128` | `tests/field_services_input.gd` (29 checks) + `#50` 보안 경계 격리 프로브(33/33 checks) | `main.gd:368-378`이 UI 열기 가드와 독립적으로 `region >= 0`, `is_instance_valid(world/player)`, `player.hp > 0`, `raw_id is String and not empty`, `session.service_at("waypoint")` 단일 경계를 강제. 보스 공터 원격, 비문자열(`null`/`123`/`[]`)/빈문자열/타지역(`1:wp_entry`)/미존재(`0:nonexistent`) 6종, 전투 중(`mark_combat()`), 사망(`hp=0`) 전 케이스 위치 불변 및 거절 토스트 일치 실측. 타 현장 서비스(`healer`/`field_merchant`/`coach`/`cache`) 동일 우회 패턴 미존재 재확인 | 없음 (Phase 2 지도 클릭 빠른 이동 도입 시 별도 명시적 액션/권한 경계로 분리 설계 예정) |
| **`SEC-F007` (Re-audit #1)** | 배포 `.pck` 경계 현시점 비혼입 및 웨이포인트 UI 마크업 안전성 확인 (방어적 `*.blend` 필터·GLB/SVG 스모크 보강 권고) · `Info` | **`Verified`** | `tests/packaged_glyphs.gd:19-31`, `art/ui_workshop/build_glyphs.py:59`, `game/assets/ui/glyphs/pin.svg` (+`.import`), `game/export_presets.cfg:8,24`, `tasks/volume_up_060.md:143` | `python scripts/build.py --target windows --output <TEMP> --test --smoke` + `game/` 파일 트리 전수 검사(`#50`, `#54`) | `game/` 내 `.blend`/리뷰 PNG `0건`, SVG **54종**(`pin.svg` 포함), `export_presets.cfg` `exclude_filter="tests/*,.mcp/*"` 유지, `tests/packaged_glyphs.gd:19-31` 정적 참조 보강, Windows 패키지 실측 `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` 통과, `_waypoint()` 일반 `Label` 마크업 주입 불가 유지 | Phase 6 예방 보강(`*.blend,*.blend1` 배제, `res://tests`·55 GLB·동적 SVG 스모크)은 `tasks/volume_up_060.md:143` 정상 이월 추적 중 |
| **`SEC-F008` (Re-audit #1)** | 지형/LUT 경계·NaN 안전성 확인 (Phase 4 전 `world.gd:set_active_waypoints()` 허용 목록 필터 보강 권고) · `Info` | **`Resolved` *(Verified)*** | `game/scripts/world.gd:397-412`, `tasks/volume_up_060.md:142` | `terrain_query_test.gd` (94,154 checks) + `world.set_active_waypoints()` 변조 배열 독립 프로브(`#50`, `#51`) | 지형/LUT 경계·NaN/INF/OOB 방어 및 저장 키 정규 검증 유지에 더해, Phase 4 권고였던 `world.gd:397-412` 허용 목록 필터(`_layout.waypoints` 대조 + `raw_id is String` + `default_active` 상시 보존 + 링 색상 동기화)가 선반영 완료됨. R0에 `["invalid_wp", "1:wp_west", 123, null, "", "0:wp_north"]` 주입 시 `["0:wp_entry", "0:wp_north"]`만 활성 확인 | Phase 4 Save Schema v5 연결 시 변조 저장 파일 로드 통합 테스트로 최종 확인 |

- **Pass 3 Re-audit #1 신규 발견**: **0건** (보안 차단 항목 **0건**).

---

## 6. Cross-Pass Conflicts (Re-audit #1)

| Cross-Pass ID (Re-audit #1) | 원제 (5차) | 연계 Finding | Re-audit #1 해소 검증 내용 | Gate Impact | Status |
| --- | --- | --- | --- | :---: | :---: |
| **`XPF-F006` (Re-audit #1)** | 웨이포인트 기능 구현 완료 및 UI 가드 vs 실행 경계 우회·텔레포트 상태 손상 충돌 | `IMP-F026`, `DBG-F044`, `SEC-F006` | UI 가드(`main.gd:317`, `hud.gd:209`)와 실행 핸들러(`main.gd:366-400`)가 `session.service_at("waypoint")` 단일 경계로 일치되었고, `player.interrupt_action()`·`_update_service()` 즉시 재계산(`DBG-F044`) 및 보조 문서 계약(`IMPLEMENTATION_SUMMARY.md:7-10`, `DESIGN_DECISIONS.md:19`, `IMP-F026`)까지 전면 동기화되어 충돌 완전 해소 | `HOLD` → **`PASS`** | **`Resolved`** |
| **`XPF-F007` (Re-audit #1)** | 발췌 15종 테스트 통과("전체 검증 통과") 주장 vs 공식 39종 QA 실패 및 테스트 약화·false green 충돌 | `IMP-F022`, `DBG-F040`, `DBG-F041`, `DBG-F045`~`049`, `DBG-F053` | 공식 `scripts/build.py --target windows --test --smoke` **39/39 PASS**(`0 failures`, 0 ERROR/WARNING) 달성, `DBG-F040`·`041`·`045`~`049` 실제 결함 전원 해소, `tasks/volume_up_060.md` Section 5 39종 동기화 및 8/9 테스트 공백 복원 완료. 잔여 1건 테스트 한계(`DBG-F053`/`DBG-F055`)는 제품 정상 수정이 독립 검증된 비차단 Minor로 격하되어 Pass 간 충돌 해소 | `HOLD` → **`PASS`** | **`Resolved`** |
| **`XPF-F008` (Re-audit #1)** | 31종 3D 프롭·512×448m 지형·시각 캡처 자산 완료 vs 배치·충돌·수계·지도 결함 및 성능 예산 긴장 충돌 | `IMP-F023`, `IMP-F025`, `DBG-F043`, `DBG-F045`~`047`, `DBG-F054` | 정확성 차단 Major 6건(`IMP-F023`, `IMP-F025`, `DBG-F043`, `DBG-F045`~`047`) 전원 해소 및 시각 캡처 5종 재검수 통과. `DBG-F047` 슬롯 9·10 충돌체를 기존 셀 공유 `StaticBody3D`로 통합해 `StaticBody3D` 급증을 억제(`316~340 → 319~341`)하고, 대규모 성능 최적화(`DBG-F054`)는 Phase 6 성능 게이트(`tasks/volume_up_060.md:143`)로 일관 이월 | `HOLD` → **`PASS`** | **`Resolved`** |

- **Re-audit #1 활성 Cross-Pass Conflicts**: **0건**.

---

## 7. Required Fixes Before PASS

### 7.1 Phase 1 `PASS` 차단 항목: **0건**

- 5차 감사(`docs/audit/audit_report_5.md` Section 7)에서 `HOLD` 사유였던 **P0/P1/P2 차단 Major 14건**(`SEC-F006`, `DBG-F040`~`048`, `IMP-F022`~`025`)과 `Needs Spec Clarification` 1건(`IMP-F029`)이 **전수 `Resolved`** 되어 Phase 1 `PASS` 통과 조건을 모두 충족했습니다.

### 7.2 비차단 후속 보강 권고 (Known Issues — Phase 2 초반 반영 권장)

아래 2건은 Phase 1 `PASS`를 차단하지 않는 `Minor` Known Issues이나, Phase 2 착수 초반에 짧은 단위로 정리하면 회귀 방어선과 물리 일관성이 완성됩니다.

| 우선순위 | Finding ID | Pass | 수정 대상 파일 · 줄번호 | 핵심 수정 내용 |
| :---: | --- | :---: | --- | --- |
| **후속 P1** | **`DBG-F055`** *(연계: `DBG-F053`)* | Debug (`TEST-001`) | `game/scripts/world/fields.gd:990-1024`, `game/tests/world_test.gd:315-343` | `_groves()`에서 배치 샘플 `(pos2, variation)`을 `set_meta("grove_samples", ...)`로 기록하고, `world_test.gd:315-343`이 헤드리스에서 `(0,0,0)`을 반환하는 `MultiMesh.get_instance_transform()` 대신 메타 배열(+좌표 분산 `> 200m` 단언)을 검증하도록 전환 |
| **후속 P2** | **`DBG-F056`** | Debug (`DBG-001`) | `game/scripts/world/fields.gd:808` | `_theme_setpieces()` `kind_cursor % 4 == 3` 보조 프롭 호출 `biome_prop(2, base + off1, yaw + 0.8, 1.05, false)`의 `false`를 `true`로 변경해 `_groves()`(`fields.gd:876-886`)와 물리 충돌 일관성 정렬 |

---

## 8. Accepted Risks

### 8.1 Phase 1 Re-audit #1 신규 승인 `Accepted Risk`: **0건**

- `AI_AUDIT_DOC_STANDARD.md` Section 7 기준에 따라 명시적 위험 수용(`Accepted Risk`)으로 처리한 신규 항목은 **0건**입니다.

### 8.2 구분 안내 ①: `Deferred to Later Phase` 이월 추적 항목 (Accepted Risk 아님)

아래 항목은 위험 수용이 아니라 후속 Phase의 공식 작업 범위 및 추적 문서에 연결된 **`Deferred to Later Phase`** 항목입니다.

| Finding ID | 심각도 | 이월 대상 Phase | 추적 근거 문서 | Re-audit #1 확인 상태 및 후속 검증 조건 |
| --- | :---: | :---: | --- | --- |
| `IMP-F031` | Minor | Phase 2~3 | `tasks/volume_up_060.md:141` | 5차 권고대로 슬롯 5(`prop_tree_stump`) + **슬롯 7(`prop_boulder_moss`)** 이월 목록 보강 확인 완료; Phase 2~3 비산림 바이옴 분기 후 `v060_phase1_biomes.png` 재검수 |
| `IMP-F032` | Info | Phase 4 | `tasks/volume_up_060.md:142`, `spec.md:8`, `designs.md:8`, `IMPLEMENTATION_SUMMARY.md:7-8`, `DESIGN_DECISIONS.md:14` | 5개 기준 문서 비영속성 동기화 및 `world.set_active_waypoints()` 허용 목록 방어(`SEC-F008`) 선반영 확인 완료; Phase 4 Save Schema v5 `waypoints` 영구 저장 연결 시 통합 검증 |
| `DBG-F054` | Minor | Phase 6 | `tasks/volume_up_060.md:76-78,143` | 슬롯 9·10 셀 공유 충돌체 적용 후 `SB 319~341` 억제·`CS 1,729~3,868`·`MM 3,963~4,711`·`tot_tris 2.35~8.86M` 재계측 확인; Phase 6 MultiMesh 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 `clustered_sites` 최적화 |
| `DBG-F036` *(4차 이월)* | Major *(4차)* | Phase 6 | `docs/audit/audit_report_4.md`, `docs/audit/audit_4_remediation.md`, `tasks/volume_up_060.md:77,143` | 공식 Windows 릴리스 지옥 화산 41액터 120초 GPU 벤치마크 `p95 ≤ 16.7ms` 목표(v0.6.0 최종 릴리스 전 Phase 6 공식 재측정 필수) |

> 참고: 직전 4차 감사의 잔존 Minor(`DBG-F038`, `IMP-F020`, `DBG-F039`, `IMP-F021`, `DBG-F033`, `IMP-F019`, `DBG-F034`, `DBG-F014`, `DBG-F023`, `DBG-F035`) 및 밸런스 관찰(`IMP-F010`, `IMP-F027` Notes)은 `docs/audit/audit_report_4.md`·`audit_report_5.md` 원문 추적 상태를 그대로 유지합니다.

### 8.3 구분 안내 ②: 비차단 `Known Issues` (Accepted Risk 아님 — Phase 2 초반 시정 권고)

| Finding ID | 심각도 | 상태 | 요약 및 처리 방향 |
| --- | :---: | :---: | --- |
| `DBG-F055` *(연계: `DBG-F053`)* | Minor | `Needs Fix` | `world_test.gd:315-343` 헤드리스 `MultiMesh.get_instance_transform()` False-Green (제품 코드 정상 입증됨; Phase 2 초반 `grove_samples` 메타 전환 권고) |
| `DBG-F056` | Minor | `Needs Fix` | `fields.gd:808` `_theme_setpieces()` `kind_cursor % 4 == 3` 슬롯 2 보조 프롭 `with_solid=false` (지역당 5개소; Phase 2 초반 `true` 1줄 정렬 권고) |

---

## 9. Needs Spec Clarification

### 9.1 활성 `Needs Spec Clarification` 항목: **0건**

- Re-audit #1 기준 기획·계약 불명확으로 남아 있는 항목은 **0건**입니다.

### 9.2 5차 감사(`audit_report_5.md` Section 9) 정책 확인 항목 해소 기록

1. **`IMP-F029` (Region 3 `3:temple_marsh` 주도로 침수 의도) — `Resolved`**:
   - `tasks/volume_up_060.md:36` 및 `DESIGN_DECISIONS.md:17`에 **선택지 A(전 지역 tier 0 주도로 비침수 유지)**가 공식 명문화되었습니다.
   - `game/scripts/world/field_layout.gd:66`에서 `3:temple_marsh` 중심을 `Vector2(164, -142) → Vector2(172, -184)`로 이동했고, `game/tests/world_test.gd:191-206`에 주도로 비침수 회귀 단언을 추가하여 6지역 전 도로 계층 겹침 **`0건`**을 실측 확인했습니다.
2. **`IMP-F023` (외곽 웨이포인트 12곳 평탄화 vs 경사면 허용) — `Resolved`**:
   - `tasks/volume_up_060.md:25, 35` 및 `DESIGN_DECISIONS.md:16`에 원 사양대로 6지역 × 3웨이포인트(18곳) 전원을 `smoothstep(5.5, 16.5, dist)`로 `h = 0.0` 평탄화하는 정책이 확정되었고, 전 18곳 **`wp_h = 0.0000m` · `wp_dh = 0.0000m`**로 구현·검증이 완료되었습니다.

---

## 10. Re-audit Checklist

### 10.1 5차 감사(`audit_report_5.md` Section 10) Major 게이트 완료 확인표

- [x] **P0 보안 · 이동 · 스폰**: `SEC-F006` (`main.gd:366-392`), `DBG-F044` (`main.gd:210,307,380-400`, `player.gd:221-239`), `DBG-F041` (`cr_miss=0`), `DBG-F042` (`72/72` 여울 남·북 60Hz 탈출), `DBG-F040` (`tests/mixed_groups.gd` `12/12` PASS) 전원 수정 및 검증 완료
- [x] **P1 수계 · 지형 · 프롭 · 충돌**: `DBG-F043` (`miss=0`, 편차 `0.0927m`), `IMP-F023` (`wp_dh=0.0000m`), `DBG-F045` (`min_sp_grove=5.50~5.54m`, `near_lm56=0`), `DBG-F046` (`sp_non_ground=0`, `bad_water=0`, `ford=0`), `DBG-F047` (18종 `BIOME_COLLIDERS`·보트 Z장축·아치 2-기둥·슬롯 9·10 셀 공유 충돌체) 전원 수정 및 검증 완료
- [x] **P2 UI · 지도 · QA · 회귀**: `IMP-F024` (`pin.svg` 54종 + 패키지 로드), `IMP-F025` (54조합 중첩 0 + 범례), `DBG-F048` (`audit_regression_test.gd:432-438` 실강 + `kind == "deep"`), `IMP-F022` (공식 QA **39/39 PASS** + Windows 패키지 스모크 PASS) 전원 완료
- [x] **연계 Minor · 기획 확정 · 문서 동기화**: `DBG-F049` (`bit2_miss=0`), `DBG-F050` (`min_wp=12.01~12.08m`, `D0 >= 70`), `DBG-F051` (교량 양단 `< 1cm`, 여울 `0.0000m`, `BridgeRail` 24/24), `DBG-F052` (`pond_aabb=0`), `IMP-F026`~`028`, `IMP-F029` (선택지 A 확정·겹침 0), `IMP-F030` 전원 완료; `DBG-F053`은 8/9 해소(`Partially Resolved`, 잔여 1건 `DBG-F055` 분리)
- [x] **시각 캡처 5종 재검수**: `art/review/v060_phase1_forest.png`, `v060_phase1_biomes.png`, `v060_phase1_map_forest.png`, `map_forest.png`, `map_town.png` Forward+ Vulkan 재캡처 육안 검수 완료
- [x] **이월 목록 정비**: `IMP-F031`(슬롯 5+7 추기), `IMP-F032`/`SEC-F008`(허용 목록 선반영 + Phase 4), `DBG-F054`/`DBG-F036`/`SEC-F007`(Phase 6) 추적 문서(`tasks/volume_up_060.md:141-143`) 정합화 확인

### 10.2 후속 보강 (Known Issues) 및 Phase 2~6 이월 검증 체크리스트

- [ ] **Phase 2 초반 Known Issue (`DBG-F055` / `DBG-F053` 마감)**: `fields.gd:_groves()` `grove_samples` 메타 추가 및 `world_test.gd:315-343` 전환 후 헤드리스 좌표 분산(`> 200m`)·의도적 결함 1건 주입 실패 재현 확인
- [ ] **Phase 2 초반 Known Issue (`DBG-F056`)**: `fields.gd:808` `biome_prop(2, ..., true)` 변경 후 6지역 `kind_cursor % 4 == 3` 보조 프롭 3D 캡슐 충돌 및 `world_test.gd`·`world_traversal_test.gd`·`tests/forest_paths.gd` 통과 확인
- [ ] **Phase 2~3 이월 (`IMP-F031`)**: 비산림 바이옴 슬롯 5(`prop_tree_stump`)·슬롯 7(`prop_boulder_moss`) 테마 분기 후 바이옴 시각 캡처 재검수
- [ ] **Phase 4 이월 (`IMP-F032`, `SEC-F008`)**: Save Schema v5 `waypoints` 영구 저장 복원과 `world.set_active_waypoints()` 연결 및 변조 세이브 로드 회귀 테스트 검증
- [ ] **Phase 6 이월 (`DBG-F054`, `DBG-F036`, `SEC-F007`, `IMP-F027` Notes)**: MultiMesh 셀 통합·단일 GLB 컬링·바퀴 폴리곤·초기 빌드 최적화, 공식 Windows 릴리스 120초 GPU 벤치마크 `p95 ≤ 16.7ms`, `export_presets.cfg` `*.blend,*.blend1` 방어 배제 및 `.pck` 55 GLB/`res://tests`/동적 SVG 스모크 확장, 보물함 5개 경제 밸런스 점검

---

## 11. Final Decision

### Final Decision: **`PASS`**

#### Decision Rationale
- `AI_AUDIT_DOC_STANDARD.md` Section 9의 Phase Gate 기준을 전 항목 충족했습니다:
  1. **`Critical` 0건, `Major` 0건** (5차 감사 차단 Major 14/14 전수 `Resolved`).
  2. **`Needs Spec Clarification` 0건** (`IMP-F029` 선택지 A 및 `IMP-F023` 평탄화 정책 명문화·구현 완료).
  3. **Pass 3 Security 차단 0건** (`SEC-F006` `Resolved`, `SEC-F008` 선반영 `Resolved`, `SEC-F007` `Verified`).
  4. **활성 Cross-Pass Conflicts 0건** (`XPF-F006`~`008` 3/3 `Resolved`).
  5. **공식 빌드 · QA · 패키징 스모크 완전 통과**: `python scripts/build.py --target windows --output <TEMP> --test --smoke` `rc=0`, `852.781s`, **39/39 QA PASS (`0 failures`)**, `ERROR: 0`, `SCRIPT ERROR: 0`, `WARNING: 0`, Windows 패키지 기동·생성·이어하기 및 `PACKED_GLYPHS windows 54 loaded, 0 failures; isolated resource root` 통과.
  6. **독립 교차 검증 및 시각 검수 완료**: 4개 감사 영역 독립 프로브(`33/33`, `72/72`, `54/54` 조합, 3D 물리 캡슐) 및 Forward+ Vulkan 시각 캡처 5종 전원 통과.
- 신규 발견 2건(`DBG-F055`, `DBG-F056`)은 모두 비차단 `Minor` Known Issues로, 실제 제품 결함이나 보안·빌드 차단 사유가 없으므로 Phase 1 게이트 통과(`PASS`)를 저해하지 않습니다.

#### Remaining Non-blocking Risks
1. **헤드리스 그로브 회귀 감지 공백 (`DBG-F055` / `DBG-F053` 잔여)**: 현재 제품 코드는 정상 검증되었으나 Phase 2~6 변경 시 `_groves()` 회귀를 자동 차단하려면 `world_test.gd:315-343`을 `grove_samples` 메타 검증으로 전환해야 합니다.
2. **세트피스 슬롯 2 보조 프롭 물리 비일관성 (`DBG-F056`)**: 지역당 5개소(`fields.gd:808`)의 보조 프롭만 `with_solid=false`로 남아 있어 Phase 2 초반 1줄 정렬을 권장합니다.
3. **512×448m 렌더링 · 물리 · 초기 빌드 성능 예산 (`DBG-F054` + 4차 `DBG-F036`)**: 슬롯 9·10 셀 공유 충돌체 추가(`CS 1,729~3,868`)와 `world.gd:239-256` `clustered_sites` `O(N²)` 필터를 포함해 Phase 6 공식 Windows 릴리스 120초 GPU 벤치마크(`p95 ≤ 16.7ms`)에서 최적화·검증이 필요합니다.
4. **Phase 4 저장 스키마 승격 (`IMP-F032` + `SEC-F008`) 및 Phase 6 패키징/밸런스 (`SEC-F007`, `IMP-F027` Notes)**: 기존 이월 추적 문서(`tasks/volume_up_060.md:141-143`) 기준에 따라 해당 Phase에서 최종 검증합니다.

#### Phase 2 진입 승인 권고
- **v0.6.0 Phase 1은 `PASS`로 종결하며, Phase 2(고해상도 카르토그래피 지도 · 줌/패닝 · 실시간 미니맵 · 탐험 안개) 진행을 승인 권고합니다.**
- Phase 2 착수 초반에 비차단 Known Issues 2건(`DBG-F055`, `DBG-F056`)을 짧은 선행 커밋/작업 단위로 정리한 뒤 `tasks/volume_up_060.md` Section 2 Phase 2 구현에 진입하는 것을 권장합니다.

---

## 12. Coder Handoff

v0.6.0 Phase 1 시정 작업에서 5차 감사의 차단 Major 14건(`IMP-F022`~`025`, `DBG-F040`~`048`, `SEC-F006`)과 연계 Minor·문서 동기화가 모두 깔끔하게 해결되었고, 공식 `scripts/build.py --target windows --test --smoke` 39/39 QA 및 Windows 배포 패키지 스모크(54종 SVG 포함)와 시각 캡처 5종 검수까지 일괄 통과하여 **Phase 1 `PASS`**를 달성했습니다.

본 보고서(`docs/audit/audit_report_6.md`)는 Phase 1 통과 증거와 함께, 재감사 과정에서 확인된 **비차단 `Minor` Known Issues 2건(`DBG-F055`, `DBG-F056`)** 및 후속 Phase 2~6 이월 추적 항목을 정리한 협력적 인계 자료입니다. Phase 2 구현에 착수할 때 아래 2건의 소규모 보강을 먼저 실제 코드·문서와 대조해 반영한 뒤 Phase 2 지도·미니맵·탐험 안개 작업으로 진행해 주세요.

```text
docs/audit/audit_report_6.md의 v0.6.0 Phase 1 Re-audit #1 결과(최종 판정: PASS)를 읽으세요.
Phase 1 차단 항목은 0건이며 Phase 2 진입이 승인되었습니다. Phase 2 착수 초반에 아래 비차단 Minor Known Issues 2건을 관련 문서(tasks/volume_up_060.md) 및 실제 코드와 대조해 먼저 보강한 뒤 Phase 2 작업을 진행하세요.

1. DBG-F055 (DBG-F053 잔여 마감, TEST-001): game/scripts/world/fields.gd:_groves()에서 배치된 그로브 (pos2, variation) 샘플을 메타("grove_samples")로 보관하고, game/tests/world_test.gd:315-343이 헤드리스에서 (0,0,0)을 반환하는 MultiMesh.get_instance_transform() 대신 해당 메타 배열(비공백·좌표 분산 >200m 사전 단언 포함)을 검증하도록 전환하세요.
2. DBG-F056 (DBG-001): game/scripts/world/fields.gd:808의 _theme_setpieces() 슬롯 2 보조 프롭 호출 biome_prop(2, base + off1, yaw + 0.8, 1.05, false)를 true로 정렬해 _groves()(fields.gd:876-886)와 물리 충돌 일관성을 맞추세요.

보강 후 world_test.gd(의도적 결함 1건 주입 실패 확인 포함), world_traversal_test.gd, tests/forest_paths.gd로 회귀 없음을 확인하고 결과를 기록한 뒤, tasks/volume_up_060.md Phase 2(고해상도 카르토그래피 지도·줌/패닝·실시간 미니맵·탐험 안개)로 넘어가세요.
```
