# D3D Audit Report — Garbage Hero (`v0.3.0`) — `Re-audit #1`

## Audit Summary

| 항목 | 내용 |
| --- | --- |
| **프로젝트명** | 고물용사 · Garbage Hero (`d:\godot\garbagehero`) |
| **대상 버전** | `0.3.0` (`game/project.godot:6`) |
| **감사 회차** | Audit Turn `#2` — `Re-audit #1` (`docs/audit/audit_report_2.md`, 직전 보고서: `docs/audit/audit_report_1.md`) |
| **작성 시각** | 2026-12-05 (KST) |
| **기준 문서** | `AI_AUDIT_DOC_STANDARD.md` (Section 3, 3.1, 6, 9, 13, 16), `AGENTS.md` |
| **감사 실행 모델** | 3-Pass Cooperative Re-audit (Pass 1: Implementation Compliance / Pass 2: Debug & Engineering Quality / Pass 3: Security) + 4개 영역 병렬 코드/문서 재감사 및 `verifier` 독립 런타임·패키지 교차 검증 |
| **실행 엔진 / 환경** | Godot `4.7.2.stable.official.ed1daf0bf` (Windows x86_64, headless `--fixed-fps 60`, 워킹트리 오염 0건) |
| **런타임·패키지 검증 결과** | `python scripts/build.py --target windows --output <TEMP> --test --smoke`: **exit 0 (187.9s, 0 errors, 0 warnings)** — QA **30/30 PASS**(`tests/area_map.gd`, `save_guard_test.gd`, `audio_shutdown.gd`, `ui_workshop_wide.gd`, `audit_regression_test.gd` 57체크 포함) + `benchmark_cancel.gd` PASS + Windows 릴리스 패키징·`--smoke` 기동·유효 세이브·`tests/packaged_glyphs.gd` 52 SVG/MCP 미혼입 PASS + 78종 몬스터 GLB 루프 실측 78/78 `LOOP_LINEAR` PASS |
| **기존 48블록 재감사 집계** | **Resolved 30건** (Pass 1: 7, Pass 2: 17, Pass 3: 3, Cross-Pass: 3) / **Partially Resolved 15건** (Pass 1: 8, Pass 2: 6, Pass 3: 1) / **Regressed 1건** (Pass 2: `DBG-F020`) / **Still Open 0건** / **Verified 유지 2건** (`IMP-F016`, `SEC-F005`) |
| **신규 발견·회귀 집계** | **Pass 1**: Major 1 (`IMP-F017`) / **Pass 2**: Major 4 (`DBG-F025`~`DBG-F028`), Minor 2 (`DBG-F029`~`DBG-F030`) / **Pass 3**: 신규 0건 (`DBG-F025`와 `SEC-F001` 충돌은 `XPF-F004`로 연계) / **Cross-Pass Conflicts**: 신규 2건 (`XPF-F004`, `XPF-F005`) |
| **잔여 차단 결함 (PASS 게이트)** | Critical **0건** / **차단 Major 8건** (기존 잔여 Major 3건: `DBG-F003`, `IMP-F001`, `IMP-F013` + 신규 회귀 Major 5건: `DBG-F025`, `DBG-F026`, `IMP-F017`, `DBG-F027`, `DBG-F028`) / 신규 Cross-Pass Conflict 2건 |
| **최종 판정 (Final Decision)** | **`HOLD`** |

> **핵심 요약**: Turn `#1` 대비 큰 폭의 개선이 달성되었습니다. 기존 Critical 소프트락 3건 중 2건(`DBG-F001`, `DBG-F002`)이 완전 해소되고 1건(`DBG-F003`)이 대부분 보완되었으며, 78종 몬스터 애니메이션 정지(`DBG-F004`), 외곽선 이중 감마(`DBG-F005`), 일시정지 오디오(`IMP-F002`), 입력/리매핑(`DBG-F006`, `DBG-F007`), 오르막/투사체(`DBG-F008`, `DBG-F009`), IME/3D 프리뷰 재생성(`DBG-F010`), CI/패키징(`.mcp/*` 배제 + QA 30종 + `--smoke` `packaged_glyphs.gd`) 및 Turn `#1` Cross-Pass 3건(`XPF-F001`~`F003`)이 모두 해소되었습니다. 그러나 **기존 v0.2/v0.3 엔드게임 세이브(Lv>70) 영구 로드 불가 회귀(`DBG-F025`)**, **타 메뉴→지도 전환 시 빈 지도 회귀(`DBG-F026`)**, **범위 유물 원시 영문 노출(`IMP-F017`)**, **`owl_swoop`/`hare_skate` 대시 대폭 초과 주행 회귀(`DBG-F027`)**, **외곽 지형 스커트 유령 도로 복제 회귀(`DBG-F028`)** 및 **잔여 Major 3건(`DBG-F003`, `IMP-F001`, `IMP-F013`)**이 교차 확인되어 `HOLD`를 유지합니다.

---

## 1. Audit Scope

### 1.1 재감사 대상 및 범위

- **프로젝트 경로 / 버전**: `d:\godot\garbagehero` (`0.3.0`, Godot `4.7.2.stable.official.ed1daf0bf`, Forward+, Windows/Linux x86_64)
- **재감사 범위 (`AI_AUDIT_DOC_STANDARD.md` Section 16)**:
  - Turn `#1`(`docs/audit/audit_report_1.md`)에서 기록된 **전체 48블록**(`IMP-F001`~`F016`, `DBG-F001`~`F024`, `SEC-F001`~`F005`, `XPF-F001`~`F003`) 및 Section 9 `Needs Spec Clarification` 8건의 수정 반영 상태 전수 추적.
  - 수정으로 인한 신규 회귀, 하위 호환성(v1/v2/v3 세이브), CI/패키징(`.pck`) 격리, 테스트 단언 품질(`game/tests/audit_regression_test.gd`) 교차 검증.

### 1.2 Documents Inspected

- **감사 기준·직전 보고서**: `AI_AUDIT_DOC_STANDARD.md`, `AGENTS.md`, `docs/audit/audit_report_1.md`
- **갱신 검토된 프로젝트 문서**: `spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `BUILD_GUIDE.md`, `CHANGELOG.md`, `README.md`, `LESSONS_LEARNED.md`

### 1.3 Missing Inputs (Turn `#1` 대비 변화)

| 누락 입력 | `Re-audit #1` 상태 |
| --- | --- |
| `SECURITY.md` | 별도 파일 미생성이나, 핵심 운영·보안 경계(`--benchmark*`, `GARBAGEHERO_*`, `.mcp/*`)가 `spec.md:154-160` 및 `BUILD_GUIDE.md:52-56`에 통합 반영됨(`SEC-F004` 해소) |
| `DESIGN_DECISIONS.md`, ADR 문서, `audit_roadmap.md`, `kanban_board.md`, `.env.example` | 여전히 부재(Section 9 #8 부분 반영 — 생성 여부 공식 결정 미기록) |

### 1.4 Files Inspected

- **수정된 게임 스크립트 (`game/scripts/`)**: `main.gd`, `player.gd`, `hero_projectile.gd`, `combat_fx.gd`, `enemy.gd`, `monster_attack.gd`, `monster_model.gd`, `field_director.gd`, `guardian_poi.gd`, `world.gd`, `session.gd`, `slot_store.gd`, `save_guard.gd`, `equipment.gd`, `area_map.gd`, `hud.gd`, `hud_art.gd`, `hud_catalog.gd`, `hud_growth.gd`, `hud_hero_preview.gd`, `hud_inventory.gd`, `hud_settings.gd`, `hud_shell.gd`, `hud_skill_graph.gd`, `hud_workshop.gd`
- **수정된 월드·셰이더 (`game/scripts/world/`, `game/assets/models/`)**: `terrain.gd`, `fields.gd`, `landscape.gdshader`, `character_outline.gdshader`
- **수정된 데이터·로컬라이제이션 (`game/data/`)**: `item_catalog.json`, `loot_rules.gd`, `progression.gd`, `combat_moves.gd`, `monsters.gd`, `monsters_ko.tres`, `progression_ko.tres`, `session_ko.tres`, `hud_ko.tres`, `map_ko.tres`
- **수정된 설정·빌드·테스트**: `game/export_presets.cfg`, `Play.cmd`, `scripts/build.py`, `game/tests/audit_regression_test.gd`(신규 57체크), `game/tests/save_guard_test.gd`, `tests/area_map.gd`, `tests/ui_workshop.gd`, `tests/packaged_glyphs.gd` 등 QA 30종

### 1.5 Cases Checked 및 감사 실행 명령

| 검증 범주 | 실행 명령 / 방법 | 결과 |
| --- | --- | --- |
| 전체 QA + 릴리스 빌드 + 패키지 스모크 | `python scripts/build.py --target windows --output <TEMP> --test --smoke` | **PASS** (exit 0, 187.9s, 0 errors, 0 warnings; 임시 출력 경로 사용으로 워킹트리 오염 0건) |
| QA 30종 상세 내역 | `scripts/build.py:24-36` 등록 30개 스크립트 (unit/domain 19종 + integration/UI 11종) | **30/30 PASS** (`session` 1,176, `progression` 67, `equipment` 736, `quest_book` 140, `expansion_session` 115, `arsenal` 0 fail, `world` 53,012, `expansion_030` 42, `item_expansion` 1,124, `content_030` 306, `ecology` 1,378, `combat_expansion` 75, `world_traversal` 48, `terrain_query` 31,392, `mark_geometry` 13, `player` 579f 0 fail, `enemy` 78종/100공격 0 fail, **`save_guard_test`** 0 fail, **`audit_regression_test`** 57 checks 0 fail, `retry_cleave`, `mixed_groups` 12쌍, `forest_paths` 210웨이포인트, `progression_input` 66클릭, **`area_map`** 0 fail, **`audio_shutdown`** exit 0, `ui_030` 25체크, `ui_workshop` 71체크, **`ui_workshop_wide`** 13체크, `ui_hint_stability` 5체크, `ui_workshop_review` 5체크) |
| 벤치마크 취소 회귀 | `tests/benchmark_cancel.gd` (`build.py` 통합 실행) | **PASS** (exit 6, pause 시 점수 폐기 JSON 정상) |
| Windows 패키지 추출·기동·글리프/MCP 격리 | `build.py --smoke` → `GarbageHero.exe --headless --quit-after 120` + `tests/packaged_glyphs.gd` | **PASS** (유효 `GH01` SHA-256 세이브 생성 + `PACKED_GLYPHS windows 52 loaded, 0 failures; isolated resource root`, `.mcp/` 미혼입 확인) |
| 전 78종 몬스터 GLB 루프 런타임 실측 | Godot 런타임 전수 검사 (`MonsterModel`) | **PASS** (`MONSTER_LOOP_AUDIT total=78 with_animator=78 idle_linear=78 run_linear=78 bad=[]`) |
| 경제·밸런스·스키마 정적/수치 검증 | 88종 × 7등급 가격·판매·DPS·차익거래 Python 전수 검증 + `audit_regression_test.gd` 단언 품질 감사 | 차익거래 0건, 음수/NaN 차단 확인; 신규 회귀 7건(`IMP-F017`, `DBG-F025`~`F030`) 및 테스트 취약 단언 3건(`DBG-F023`) 검출 |

---

## 2. Excluded Scope

### 2.1 제외 디렉터리 및 아티팩트

- `.git/`, `game/.godot/`, `dist/`(기존 디렉터리 비변경, 검증 패키지는 임시 `<TEMP>` 경로에 빌드 후 정리), `artifacts/`, `art/`, `docs/media/`, `design-system/`, `tasks/evidence/`, `licenses/` — Turn `#1`과 동일 사유로 제외.
- `game/.mcp/screenshots/`, `game/.mcp/scripts/` 내부 내용 — 게임 로직 범위 제외(단, 배포 `.pck` 배제 경계는 `SEC-F002` 및 `--smoke` `packaged_glyphs.gd`로 실증 검증 완료).

### 2.2 Cases Excluded (미실행 검증 케이스)

- **실제 Forward+ GPU 렌더링·셰이더·시각 검수**: headless 환경 한계로 `character_outline.gdshader` 실화면 색조/연속성, 외곽 스커트 유령 도로 실렌더, 800×600 및 150% UI 실화면 가독성, Windows 한글 IME 실시간 조합 체감은 수동 GPU 검증 범위로 남음.
- **Linux 타깃 네이티브 `--smoke` 실행**: Windows 호스트 환경 제약상 Windows x86_64 패키지 `--smoke`만 로컬 실측(Linux 패키지는 `export_presets.cfg` preset.1 정적 검증 완료, 네이티브 스모크는 CI Linux 잡에서 확인 필요).
- **24개 전체 노선 자연 입력 완주**: 15개 미실행 노선 자연 입력 완주 및 게임패드(명세 범위 외) 제외.

---

## 3. Pass 1: Implementation Compliance Findings (`Re-audit #1`)

### 3.1 기존 Pass 1 Finding (`IMP-F001`~`IMP-F016`) `Re-audit #1` 추적표

| Original ID (`Re-audit #1`) | 원본 참조 | Turn `#1` 상태 | `Re-audit #1` 판정 | 변경된 파일 / 재실행 근거 | 잔여 위험 / 신규 연계 |
| --- | --- | --- | --- | --- | --- |
| `IMP-F001` (`Re-audit #1`) | `DOC-01` | Major / Needs Fix | **Partially Resolved** (잔여 **Major**) | `spec.md`, `IMPLEMENTATION_SUMMARY.md`, `field_director.gd:157,167,179-183` (쉬움 단독 배치·예비 공터 확정·0.3.0 수치 반영) | `spec.md:58-63` 몬스터 한글명 25건+ 오기, `spec.md:49` `"두 번째 덫뿔사슴"`, `IMPLEMENTATION_SUMMARY.md:49-54` 현행 계약 시그니처 5건 불일치, `CHANGELOG.md` `[Unreleased]` 미갱신 |
| `IMP-F002` (`Re-audit #1`) | `CORE-01` | Major / Needs Fix | **Resolved** | `game/scripts/main.gd:370-374` (`voice.process_mode = Node.PROCESS_MODE_ALWAYS`); `audio_shutdown.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 (수동 청음 권장) |
| `IMP-F003` (`Re-audit #1`) | `UI-02(1)` | Major / Needs Fix | **Resolved** | `game/scripts/area_map.gd:181-203` (`_draw_water(chart)` 뒤 조기 `return` 제거); `tests/area_map.gd` PASS | 잔여 위험 없음 |
| `IMP-F004` (`Re-audit #1`) | `SCEN-01` / `UI-02(2)` | Major / Needs Fix | **Resolved** | `hud_art.gd:149-152`, `area_map.gd:44-51`, `hud.gd:947-950` (`Monsters.display_key` 공통 참조, 마차 2종 병기); `tests/area_map.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `IMP-F005` (`Re-audit #1`) | `PROG-01` | Major / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `progression.gd:99-112` (선습득 `spin`/`slam` +1 포인트 환급), `session.gd:261-262` (`UNLOCK_SLAM` 발행); `progression_test.gd`·`audit_regression_test.gd` PASS | `session_ko.tres:70` 기술명 오타(`"간판 강타"` → 정식명 `"압착 강타"`) 및 환급 시 `+1 스킬 포인트 환급` 문구 미구분 |
| `IMP-F006` (`Re-audit #1`) | `ECON-01` | Major / Needs Fix | **Resolved** | `game/scripts/equipment.gd:6, 171-183` (`TRAVELER_G1_MULT := 2.2`, 레거시 `REGIONAL_PRICES` 제거); `equipment_test.gd` 736체크·88종 전수 수치 검증 PASS(G1 40~84 > G0 18~38 > 판매 4, 역전 0건) | 잔여 위험 없음 |
| `IMP-F007` (`Re-audit #1`) | `BAL-01` | Major / Needs Fix | **Partially Resolved** (신규 **Major** `DBG-F025` 유발) | `progression.gd:15, 37-58, 115-119, 149-152`, `player.gd:168-174, 830`, `hud_shell.gd:112` (`MAX_LEVEL=70`, 이차 XP 곡선, `60/(60+DEF)`, 치명타 초과 전환, 만렙 배지 숨김); `progression_test.gd`·`audit_regression_test.gd` PASS | **신규 Major 회귀 `DBG-F025`**(기존 Lv>70 세이브 영구 로드 불가) + 잔여 Minor: `hud_ko.tres:124` 초과 치명 피해 전환 미안내, `player.gd:168` 미사용 `raw_crit` |
| `IMP-F008` (`Re-audit #1`) | `LOOT-01` | Minor / Needs Fix | **Resolved** | `session.gd:38, 389-391`, `slot_store.gd:122`, `equipment.gd:196` (누적 `traveler_visits` 분리 저장, 기존 세이브 optional 호환); `session_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `IMP-F009` (`Re-audit #1`) | `ECON-02` | Minor / Needs Fix | **Resolved** | `equipment.gd:8-10` (`sell_price` 2/4/10/21/47/103/227), `hud.gd:1045`, `session.gd:15, 230-255` (`COIN_MULTIPLIERS = [1.0, 2.0, 3.5, 5.0]`); 88종×7등급 전수 검증 차익거래 0건 PASS | 잔여 위험 없음 (합성 시 -17%~-33%는 차익거래 방지 절충안) |
| `IMP-F010` (`Re-audit #1`) | `BAL-02` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `combat_moves.gd:56, 64-67` (저속·중량 무기 `new_frames > base_frames` 비례 `power` 보정으로 `#33`/`#39`/`#45` 개선) | 고속 초반 무기(`#31` 20f, `#38` 28f, `#41` 26f, `#47` 34f) 미조정으로 0~2지역 무기가 여전히 5지역 최종/유물 무기 대비 DPS 우위(고힘 구간 최대 -21%), `#4`/`#43` 미보정 |
| `IMP-F011` (`Re-audit #1`) | `EQUIP-01` | Minor / Needs Fix | **Resolved** | `game/data/loot_rules.gd:174-192` (`SLOT_STAT_PRIORITY` + `is_equal_approx`); `equipment_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `IMP-F012` (`Re-audit #1`) | `EQUIP-02` | Minor / Needs Fix | **Partially Resolved** (신규 **Major** `IMP-F017` 유발) | `equipment.gd:54-76` (`compare_text` 패시브 증감), `session_ko.tres:313` (`volley` 명시), `item_catalog.json:1869-1872` (`#83` `pierce: 1` 추가); `item_expansion_test.gd` PASS | **신규 Major 회귀 `IMP-F017`**(`hud_shell.gd:164` `"skill_area"` 오타·한글 하드코딩) + 잔여 Minor: `hud_shell.gd:159-175` 상한(`현재/최대`) 미표시·미사용 가상 키 11종, `session_ko.tres:297`(`ROLE_83`) 신규 관통 미반영 |
| `IMP-F013` (`Re-audit #1`) | `UI-04` | Major / Needs Fix | **Partially Resolved** (잔여 **Major**) | `hud_art.gd`, `hud_shell.gd:51`, `hud.gd:_celebrate`, `hud_skill_graph.gd`, `hud_growth.gd:_loadout`, `hud_catalog.gd`, `area_map.gd:_legend`, `guardian_poi.gd`, `main.gd:error_layer` (6.5/8 영역 해소); `ui_workshop.gd` 71체크·`ui_workshop_wide.gd` 13체크 PASS | `hud_workshop.gd:12-20` 150% 헤더(`67px` vs 실제 `~85px` 구분선 관통)·푸터 겹침, `hud_inventory.gd:165-166` `_slot_select` 가방 필터 오염 잔존, 좁은 2열 `hud_growth.gd:71-80` `SkillGraph` 압박 |
| `IMP-F014` (`Re-audit #1`) | `I18N-01` / `LOOP-03` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `hud_ko.tres:32` (`terrain_boundary`), `hud.gd:1053, 1115` (`search_empty`, 출고 아이콘), `hud_inventory.gd:79` (잠금 해제 아이콘), `"return"` 모달·`SPECIES`·`traveler.price` 제거, `designs.md:92` 팔레트 현행화 | 미사용 코드·키 잔존(`field_director.gd:14` `PARTNERS`, `monsters.gd:72-75` `population()`, `monster_model.gd:101-140, 173-801, 822-848` 폴백, `hud.gd:771, 794, 851`, `session_ko.tres:67`, `hud_ko.tres` 구 키 12~23건, `map_ko.tres` `places`) + `IMP-F017` 한글 하드코딩 신규 유입 |
| `IMP-F015` (`Re-audit #1`) | `INV-01` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `hud_inventory.gd:40-48, 89-94`, `hud_shell.gd:127-131`, `session.gd:14, 178-179, 284, 337-338`, `hud.gd:1078-1081` (무장 해제 폴백, 0% 배지, `open_cache` 가드, `atk_delta` 보정, `MAX_DROPS_PER_ROUTE=48`) | `hud_inventory.gd:165-166` `_slot_select` 필터 오염 잔존, `field_director.gd:282-288` `prev_silent` 계산 후에도 `pickup()` 호출로 `BAG_FULL` 토스트 미억제, `hud_ko.tres:14` `"가방에 같은 도안 %d개 보유"` 문구 불일치, `session.gd:504` `discover()` `_slot == null` 가드 미추가 |
| `IMP-F016` (`Re-audit #1`) | `INFO-01` / `LOOP-04` | Info / Verified | **Verified** | QA 30/30 PASS 및 88종·78종·UI 에셋 무결성 유지 확인 | 잔여 위험 없음 |

### 3.2 Pass 1 주요 잔여 상세 (`IMP-F001`, `IMP-F013`)

- **`IMP-F001` (`Re-audit #1`) 잔여 Major 상세**:
  - `spec.md:58-63`의 v0.3.0 몬스터 표가 `game/data/monsters_ko.tres:51-83`와 25건 이상 불일치합니다(예: `솔방울고슴도치`→실제 `솔방울가시등`, `가지사마귀`→`가지낫사마귀`, `꿀요정`→`꽃꿀요정`, `등불부엉이`→`등불올빼미`, `신기루거북`→`신기루 모래거북`, `해골지휘자`→`갈비악단 지휘자`, `삼두히드라`→`세머리 진흙이무기`, `서리매머드`→`빙하송곳 매머드`, `현무암비룡`→`현무암 화덕룡`). 또한 `spec.md:49`에 `"두 번째 덫뿔사슴"` 구 문구가 잔존합니다.
  - `IMPLEMENTATION_SUMMARY.md:49-54`("(v0.3.0 현행 기준)")에 실제 코드와 다른 시그니처 5건이 남아 있습니다: `session.record_kill(..., elite:=false)`(실제 `session.gd:217` `context: Dictionary = {}`, `discover()` 누락, `ui_state()` 7부위는 `equipment`·고유효과는 `stats.effects`), `player.configure_build(equipped, progression)`(실제 `player.gd:149` 4인자), `enemy.setup(..., elite:=false)`(실제 `enemy.gd:58` 5인자), `world.cache_near(pos)->Dictionary`(실제 `world.gd:258` `-> String`), `act` 명령 `stat`/`skill`/`slot`·`buy` `index`(실제 `session.gd:461-478` `allocate_stat`/`learn_skill`/`equip_skill`·`buy` `design`).
  - `CHANGELOG.md` `[Unreleased]` 절에 이번 대규모 수정 내역이 미반영 상태입니다.
- **`IMP-F013` (`Re-audit #1`) 잔여 Major 상세**:
  - `game/scripts/hud_workshop.gd:12`의 `header_h = roundf(58.0 + 18.0 * (text_scale - 1.0))`이 150%에서 `67px`만 확보하는 반면, `hud_shell.gd:14-15`의 2줄 헤더(36px 제목 + 18px 부제 + 상단 여백 7px)는 약 `85px`를 차지해 `y=69px` 황동 구분선이 부제 텍스트를 가로지르며, `footer_h`(`52px`) 역시 2~3줄 `feedback` 토스트 시 레일 배경(`19-20`행)이 푸터를 침범합니다.
  - `game/scripts/hud_inventory.gd:165-166`의 `_slot_select`가 `hud.selected_slot = slot` 추가 이후에도 `hud.inventory_filter`를 계속 덮어써 가방 탭 필터를 오염시킵니다.

### 3.3 Pass 1 신규 발견·회귀 사항

#### [IMP-F017] `hud_shell.gd:164` 효과 키 오타(`"skill_area"`)로 범위 유물 7종 원시 영문 노출 및 한글 문자열 하드코딩 (`NEW-ECON-02` / `NEW-I18N-01`)

- **Pass**: Implementation
- **Pattern**: `IMP-001`, `IMP-003`
- **Area**: 고유 패시브 UI 표시·로컬라이제이션 규약 (`IMP-F012`/`IMP-F014` 수정으로 유입)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 고유 효과 배지 표시 추가 과정에서 실제 키 `"area"` 대신 `"skill_area"`로 오타를 넣어 범위 유물 7종 착용 시 원시 영문 `"area +0.12"`가 그대로 노출되며, `hud_shell.gd`·`equipment.gd`에 한글 문자열이 하드코딩되었습니다.
- **Evidence**: `game/scripts/hud_shell.gd:159-175`, `game/scripts/equipment.gd:29, 67-71`, `game/data/item_catalog.json`, `game/data/loot_rules.gd:47`
- **Expected**: 모든 고유 패시브 키(`pierce`, `lifesteal`, `area`)가 `hud_ko.tres`/`session_ko.tres` 번역 키를 통해 정확한 한국어·백분율 및 상한(`EFFECT_CAPS` 대비 `현재/최대`)과 함께 표시되어야 합니다.
- **Actual**: 코드베이스 전역의 실제 효과 키는 `"area"`이나 `hud_shell.gd:164`가 `"skill_area"`로 분기하여(전역 검색 유일 출현), 범위 유물 7종(`#29,#40,#46,#63,#69,#75,#87`) 장착 시 기본 분기 `_: return "%s +%s"`로 떨어져 `"area +0.12"` / `"area +0.35"`가 출력됩니다. 또한 `hud_shell.gd:161-174`에 한글 14건(미존재 가상 키 11종 포함) 및 `equipment.gd:67-71`에 한글 문자열이 직접 하드코딩되었습니다.
- **Impact**: 유물 장착 시 플레이어 화면에 디버그식 영문 키와 소수점이 그대로 노출되고, 프로젝트의 UI 문자열 외부화(`AGENTS.md` 8.1 / Turn `#1` `INFO-01` 하드코딩 0건 베이스라인)가 회귀합니다.
- **Suggested Fix**: `hud_shell.gd:164`의 `"skill_area"`를 `"area"`로 수정하고, 미존재 가상 키 11종을 제거하며, `_effect_badge` 및 `equipment.gd:67-71`의 한글 문구를 `hud_ko.tres`/`session_ko.tres`로 외부화하고 `Loot.EFFECT_CAPS` 상한 표시(`범위 +35% (최대 35%)` 등)를 추가하세요.
- **Re-audit Method**: 범위/흡혈/관통 유물 3종 조합 착용 상태에서 전투 스탯 배지 텍스트에 원시 영문 키가 없고 상한이 정확히 표시되는지 단위/UI 테스트로 검증하고 UI 스크립트 내 하드코딩 한글 0건을 재확인합니다.
- **Owner**: Coder
- **Notes**: `items-economy`와 `rendering-ui`가 각각 키 오타와 한글 하드코딩을 독립 식별해 `verifier`가 교차 확인했습니다.

---

## 4. Pass 2: Debug / Engineering Quality Findings (`Re-audit #1`)

### 4.1 기존 Pass 2 Finding (`DBG-F001`~`DBG-F024`) `Re-audit #1` 추적표

| Original ID (`Re-audit #1`) | 원본 참조 | Turn `#1` 상태 | `Re-audit #1` 판정 | 변경된 파일 / 재실행 근거 | 잔여 위험 / 신규 연계 |
| --- | --- | --- | --- | --- | --- |
| `DBG-F001` (`Re-audit #1`) | `LOOP-01` | Critical / Hold | **Resolved** | `main.gd:290-292, 300-310` (귀환/사망 시 `director.halted=true`·`set_physics_process(false)` 즉시 정지), `field_director.gd:109, 210, 220` (`SAVE_FAILED` 한정 시그널); `audit_regression_test.gd` PASS | `audit_regression_test.gd:332-335` 단언 보강 필요(`DBG-F023`) |
| `DBG-F002` (`Re-audit #1`) | `LOOP-02` | Critical / Hold | **Resolved** | `field_director.gd:38, 107-115, 126-132` (`pending_rest_ticks` 분리 및 성공 시 선차감); `audit_regression_test.gd` PASS | `audit_regression_test.gd:328-331` 실제 실패 주입 단언 보강 필요(`DBG-F023`) |
| `DBG-F003` (`Re-audit #1`) | `CORE-04` | Critical / Hold | **Partially Resolved** (잔여 **Major**) | `world.gd:69-112` (`_escape_clearance`), `terrain.gd:358-370` (교량 양측 `StaticBody3D` 난간), `player.gd:401-405` (`deep` 탈출 `0.55` 하한); `world_traversal_test.gd`·`audit_regression_test.gd` PASS | **잔여 Major**: ① `world.gd:99-106` 서쪽 강변에서 `Layout.ENTRY` 타이브레이커 역전으로 서쪽 탈출 거부, ② `enemy.gd:177-178` 적 `deep` 속도 `0` 동결 미보정 |
| `DBG-F004` (`Re-audit #1`) | `REND-01` | Major / Needs Fix | **Resolved** | `monster_model.gd:93-99` (`idle`/`run` `Animation.LOOP_LINEAR`); `verifier` 전 78종 런타임 실측 `78/78` `LOOP_LINEAR` PASS | 잔여 위험 없음 (`audit_regression_test.gd:68` null 가드 보강은 `DBG-F023`) |
| `DBG-F005` (`Re-audit #1`) | `REND-02` | Major / Needs Fix | **Resolved** | `character_outline.gdshader:15, 22` (`ALBEDO = ink_color;`, `physical_limit` `0.010→0.025`) | 실제 GPU 720p/1080p 육안 최종 확인 권장 |
| `DBG-F006` (`Re-audit #1`) | `CORE-02` | Major / Needs Fix | **Resolved** | `player.gd:260-303, 317-322, 337-340, 428-438` (`_unhandled_input` 래치, `mouse_blocked`, `_unpause_grace=2`, `_wait_release_actions` 전 액션 보호); `player_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `DBG-F007` (`Re-audit #1`) | `CORE-03` / `UI-05` | Major / Needs Fix | **Resolved** | `hud_settings.gd:5, 73-80` (`UI_ACTIONS` `KEY_SPACE`·`MOUSE_BUTTON_LEFT` 차단), `hud.gd:54, 157-163, 297, 324-325` (`error_modal_active`·`_has_open_popup()` 가드), `main.gd:348-349, 361-362`; `ui_workshop.gd`·`audit_regression_test.gd` PASS | 경미 참고: `hud_settings.gd:26-38` 기존 `interface.cfg` 로드 시 구 LMB/Space 바인딩 재검증 권장 |
| `DBG-F008` (`Re-audit #1`) | `CORE-05` | Major / Needs Fix | **Resolved** | `player.gd:616-619, 629-644, 750-760` (`_ground_point` 기반 1.1m 분할 레이캐스트); `combat_expansion_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `DBG-F009` (`Re-audit #1`) | `CORE-06` | Major / Needs Fix | **Resolved** | `player.gd:655-724` (`staff` `ground_at+0.38`, `volley` 루프별 독립 판정, `_shot_direction` `origin` 기준 전방 가드); `combat_expansion_test.gd`·`audit_regression_test.gd` PASS | 경미 참고: `player.gd:702` 미사용 `chest` 파라미터 정리 |
| `DBG-F010` (`Re-audit #1`) | `UI-01` | Major / Needs Fix | **Resolved** | `hud.gd:98-156, 232, 259, 402, 656-659`, `hud_hero_preview.gd:78-94`, `hud_inventory.gd:53-62, 131`, `hud_growth.gd:78`, `player.gd:982` (`CatalogSearch` 부분 갱신, `SubViewport` 캐시·재부착·`_free_previews()`, `wallet_state` 동기화); `ui_workshop.gd` PASS | Windows 한글 IME 수동 최종 확인 권장 |
| `DBG-F011` (`Re-audit #1`) | `UI-03` | Major / Needs Fix | **Resolved** (부수 Minor `DBG-F029` 별도) | `hud.gd:353-355, 368`, `hud_art.gd:48, 188`, `tests/ui_workshop.gd:172-177` (800×600 반응형 분기 진입, 720p `factor=1.0`, 테스트 계약 일치); `ui_workshop.gd` 71체크 PASS | **신규 Minor `DBG-F029`**: 1280×720 초과(1440p/4K) 해상도에서 `canvas_items` 업스케일 비활성화 |
| `DBG-F012` (`Re-audit #1`) | `VERIFIER-TEST-01` | Major / Needs Fix | **Resolved** | `tests/area_map.gd` 0.3.0 갱신 PASS, `scripts/build.py:33-36, 146-159` QA 30종(`save_guard_test`, `audit_regression_test`, `area_map`, `audio_shutdown`, `ui_workshop_wide`) + `--smoke` `packaged_glyphs.gd` 편입·전원 PASS | 잔여 위험 없음 |
| `DBG-F013` (`Re-audit #1`) | `CORE-07` | Minor / Needs Fix | **Resolved** | `player.gd:314-316` (`dodge`/`rush` 활성 중 `collision_mask = 1`, 종료·피격 시 `1|4` 복원); `player_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `DBG-F014` (`Re-audit #1`) | `CORE-08` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `enemy.gd:10-11, 160-170, 228-233` (리시 18m/26m), `player.gd:622-626, 648-650, 747-749` (안전지대 원거리 차단); `enemy_test.gd` PASS | `enemy.gd:379-399`/`monster_attack.gd:275-285` 원점형 `zone(origin)`(`dist <= 0.6`) 벽 관통 잔존; 안전지대 내 `hook`/`volley` 쿨타임 소모 무피드백 불발 |
| `DBG-F015` (`Re-audit #1`) | `CORE-09` | Minor / Needs Fix | **Partially Resolved** (신규 **Major** `DBG-F027` 유발) | `enemy.gd:289, 344-345, 372, 406-408, 557-561, 594-595, 650, 653-665` (원 결함 5종 모두 해소); `enemy_test.gd`·`ecology_test.gd` PASS | **신규 Major 회귀 `DBG-F027`**: `active_duration` 연장이 `DASH_ACTIONS`에 적용돼 `owl_swoop`(~1.44m)·`hare_skate`(~9.4m) 초과 주행 |
| `DBG-F016` (`Re-audit #1`) | `CORE-10` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `enemy.gd:725-733` (내리막 공중 부양 해결) | `enemy.gd:728-732` `step_vec.y == 0.0` 선충돌 즉시 `break`로 오르막 경사로 갈퀴 당기기 1~2cm 중단 잔존 |
| `DBG-F017` (`Re-audit #1`) | `CORE-11` | Major / Needs Fix | **Resolved** | `main.gd:161, 206, 282`, `player.gd:289`, `field_director.gd:86, 274` (`hp <= 0` 입력·전리품·물리 차단, `death` `combat_lock=3.0`); `audit_regression_test.gd` PASS | 경미 참고: 사망 0.62초 중 화면 우하단 `Quick*` HUD 마우스 버튼(`hud.gd:750`) 클릭 가드 보강 권장 |
| `DBG-F018` (`Re-audit #1`) | `FIELD-01` | Minor / Needs Fix | **Resolved** | `world.gd:258-266` (`cache.pos + (0,-1.4)` 2D `2.2m` 통일), `main.gd:242-244` (`world.cache_near()` 위임); `world_test.gd`·`audit_regression_test.gd` PASS | 잔여 위험 없음 |
| `DBG-F019` (`Re-audit #1`) | `REND-03` | Major / Needs Fix | **Partially Resolved** (신규 **Major** `DBG-F028` 유발) | `terrain.gd:144-210` (32m 청크), `fields.gd:37,47,61,76,141,204-228,534-540,596-665` (외곽 나무·랜드마크 충돌체, 셀 `StaticBody3D`, `visibility_range_end=58.0`); `world_test.gd`·`forest_paths.gd` PASS | **신규 Major 회귀 `DBG-F028`**: 외곽 지형 스커트 4띠의 로컬 `VERTEX.xz` 샘플링으로 유령 도로 복제 |
| `DBG-F020` (`Re-audit #1`) | `REND-04` | Minor / Needs Fix | **Regressed** (신규 **Major** `DBG-F026` 유발) | `area_map.gd:107, 137` (지역 캐시), `guardian_poi.gd:14` (`visible` 게이팅), `hud_hero_preview.gd:36` (`TONE_MAPPER_LINEAR` 통일) | **신규 Major 회귀 `DBG-F026`**: 10Hz 스냅샷 절감 수정으로 타 메뉴→지도 전환 시 빈 지도 출력 |
| `DBG-F021` (`Re-audit #1`) | `SAVE-02` | Minor / Needs Fix | **Resolved** (부수 Minor `DBG-F030` 별도) | `session.gd:14, 62-66, 76-85, 178-179, 386-387` (`normal_runs` 256 / `normal_receipts` 512 정리, `MAX_DROPS_PER_ROUTE=48`), `field_director.gd:12, 100-124` (5초 배치 커밋 + `flush_rest()`); `session_test.gd`·`audit_regression_test.gd` PASS | **신규 Minor `DBG-F030`**: 5초 배치 커밋으로 HUD 휴식 카운트다운이 5초씩 정지 점프 |
| `DBG-F022` (`Re-audit #1`) | `SAVE-03` | Minor / Needs Fix | **Resolved** | `slot_store.gd:239-267` (검증 실패 시 `.tmp` 삭제, `.bak` 백업 + 3회 rename 재시도·실패 시 복원); `session_test.gd` PASS | 잔여 위험 없음 |
| `DBG-F023` (`Re-audit #1`) | `VERIFIER-INFRA-01` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `Play.cmd:4-15` (잘못된 `GODOT_PATH` 경고 및 `4.7.2` 버전 확인 추가), `game/tests/audit_regression_test.gd` 57체크 신규 추가 | 환경변수 분산 조회(`ARCH-001`), 6개 모듈 독립 단위 테스트 부재, **`audit_regression_test.gd` 취약/형식적 단언 3건(`:332-335`, `:328-331`, `:68`) 및 `:228` 부정확 픽스처(`"mace"`에 지팡이 `design:40`)** |
| `DBG-F024` (`Re-audit #1`) | `CORE-12`/`13` / `REND-05` | Minor / Needs Fix | **Resolved** | `player.gd:390,409`, `monster_attack.gd:51,158,170,186,222,276`, `enemy.gd:125-130,157,175,208,741-743`, `hero_projectile.gd:23-24`, `combat_fx.gd:7,58,120`, `monster_model.gd:56,84-86,157-171`, `designs.md:92`; `player_test.gd`·`enemy_test.gd`·`mark_geometry_test.gd` PASS | 잔여 위험 없음 (`designs.md:92` 경미 hex 차이 `#f4e9d2` vs `PAPER=#fcf4da` 참고) |

### 4.2 Pass 2 주요 잔여 상세 (`DBG-F003`, `DBG-F023`)

- **`DBG-F003` (`Re-audit #1`) 잔여 Major 상세**:
  1. **서쪽 강변 `_escape_clearance()` 역전 (`game/scripts/world.gd:99-106`)**: `deep` 수역(`river`, 예: region 0 `x ∈ [-79, -69]`) 서쪽 강변 마진(`x = -79.10`, `walkable_at == true`, 8방향 링 중 동쪽 3개 `deep` → `ring_clear = 5`)에서 플레이어가 서쪽(`-X`, 안전 지형)으로 1틱(`-0.058m`) 이동해도 여전히 동쪽 3개 프로브가 `≥ -79.0`이라 `ring_clear = 5`로 동일합니다. 이때 타이브레이커 `safe_dir = (Layout.ENTRY - point).length()`(`ENTRY=(0,48)`이 동쪽에 있음)가 증가해 `sc < best_score`가 되어 **안전한 서쪽 탈출이 거부되고 강(동쪽) 방향이 유리하게 판정**됩니다.
  2. **적 `deep` 셀 속도 0 동결 (`game/scripts/enemy.gd:175-178`)**: `player.gd:402-404`에는 `mult <= 0.01 → 0.55` 하한이 추가됐으나 `enemy.gd:177-178`은 `velocity *= float(surface.speed)` 그대로여서 적이 `deep`에 밀려 들어가면 영구 동결됩니다.
  - **수정 방향**: `_escape_clearance()`에서 `Layout.ENTRY` 거리 대신 `deep` 사각형(`water.rect.grow(radius)`) 내부 침투 깊이를 연속 감점하고, `enemy.gd:177-178`에도 탈출 최소 속도(`0.55`)를 적용하세요.
- **`DBG-F023` (`Re-audit #1`) `audit_regression_test.gd` 품질 감사 상세**:
  1. `audit_regression_test.gd:332-335`: `_retry_rest()`는 원래 `save_failed`를 발행하지 않는데 `failed_count == 0`을 검사해 `DBG-F001` 동어반복 단언.
  2. `audit_regression_test.gd:328-331`: `DBG-F002`의 실제 실패 경로(`tick_rest` 성공 후 `_drain_kills` 실패 → 재시도)를 주입하지 않고 정상 경로만 검증.
  3. `audit_regression_test.gd:68`: `if m.animator != null:` 조건 때문에 `animator == null`이면 통과하는 구조(독립 실측으로 78/78 존재는 확인); `:228`에서 `"mace"`에 지팡이 도안 `design: 40` 전달.

### 4.3 Pass 2 신규 발견·회귀 사항 (`DBG-F025`~`DBG-F030`)

#### [DBG-F025] `MAX_LEVEL = 70` 검증 도입으로 기존 v0.2.0/v0.3.0 엔드게임 세이브(Lv>70) 영구 로드 불가 회귀 (`REG-LOOP-01` / `NEW-ECON-01`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: 세이브 하위 호환성·마이그레이션 (Common Finding — `items-economy` + `loop-scenario`, `IMP-F007`·`SEC-F001` 수정으로 유입)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: `progression.gd`에 `MAX_LEVEL = 70` 검증을 추가하면서 기존 v0.2.0/v0.3.0에서 정상 생성된 Lv 71~106(또는 Lv 70 + `xp > 0`) 세이브를 마이그레이션/허용 없이 즉시 손상 거부(`unreadable = true` → `LOAD_FAILED`)합니다.
- **Evidence**: `game/data/progression.gd:15, 170-175`, `game/scripts/slot_store.gd:58`
- **Expected**: 기존 v0.2.0/v0.3.0 정상 세이브 파일(`slot-v3-*.sav`)은 업데이트 후에도 손실이나 `LOAD_FAILED` 없이 안전하게 로드·마이그레이션되어야 합니다.
- **Actual**: 기존 배포판에는 레벨 상한이 없어 24노선 순차 완주만으로 Lv 71~106에 도달했으나, `Growth.valid()`(`progression.gd:170-173`)가 `p.level > 70` 또는 `p.level == 70 and p.xp != 0`을 `false`로 반환하고 `slot_store.gd:58`이 보정 이전에 이를 호출해 두 뱅크 모두 손상 판정(`unreadable = true`)합니다.
- **Impact**: 기존 v0.2.0/v0.3.0 엔드게임 플레이어가 업데이트 즉시 자신의 세이브 파일을 영구적으로 열 수 없게 됩니다(데이터 접근 손실).
- **Suggested Fix**: `Growth.valid()`에서 기존 레거시 초과 레벨 세이브를 허용하고 `gain()`에서만 Lv 70 이상 신규 XP 획득을 중단하거나, `slot_store.gd`/`session.gd` 로드 단계에서 기존 능력치·스킬을 보존하는 안전한 정규화/마이그레이션 경로를 추가하세요.
- **Re-audit Method**: v0.3.0 Lv 80 / Lv 70+`xp=20` 픽스처 세이브를 생성해 로드·전투·재저장이 모두 통과하는 회귀 테스트를 `session_test.gd` 또는 `audit_regression_test.gd`에 추가합니다.
- **Owner**: Coder
- **Notes**: `XPF-F004` Cross-Pass Conflict 대상입니다.

---

#### [DBG-F026] 다른 메뉴에서 지도로 전환 시 지도가 완전히 빈 화면으로 표시되는 회귀 (`NEW-UI-02`)

- **Pass**: Debug
- **Pattern**: `DBG-001`, `TEST-001`
- **Area**: HUD 상태 동기화·지도 스냅샷 갱신 (`DBG-F020` 수정으로 유입)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 10Hz 지도 스냅샷 절감 수정 이후, 이미 다른 메뉴가 열린 상태에서 `Navmap`·`OpenMap`·`M` 단축키로 지도로 전환하면 `panel_changed`가 발행되지 않아 `area_map`이 `{}`로 남아 빈 지도가 출력됩니다.
- **Evidence**: `game/scripts/main.gd:186-203, 235-240`, `game/scripts/hud.gd:230-233, 242-248, 316-320, 444-450, 547-548`, `game/scripts/area_map.gd:91-92, 142`, `tests/ui_workshop.gd:168`
- **Expected**: 필드에서 직접 `M`으로 열든 다른 메뉴(일시정지·가방·성장·상점·마차 등)에서 전환하든 항상 최신 지역 지도와 마커가 정상 렌더링되어야 합니다.
- **Actual**: `main.gd:197`이 `force_map or hud.active == "map"`일 때만 `AREA_MAP.snapshot()`을 생성하고, `main.gd:239-240`은 `_panel_changed(opened)`에만 의존합니다. 이미 메뉴가 열린 상태(`was_open == true`)에서 지도로 전환하면 `hud.gd:230`이 `if not was_open:`으로 `panel_changed`를 발행하지 않고 일시정지 중 `_physics_process`도 멈춰 있어 `hud.gd:446`이 `{}`를 전달, `area_map.gd:142`가 조기 반환해 완전히 빈 지도가 그려집니다(`tests/ui_workshop.gd:168`은 `_map_texture != null` 단언 부재로 미탐지).
- **Impact**: 가방/성장/일시정지 메뉴에서 상단 내비게이션 또는 `M` 키로 지도를 열 때마다 핵심 UI인 지역 지도가 통째로 사라집니다.
- **Suggested Fix**: `hud.gd`에 패널 전환 시에도 발행되는 신호(예: `panel_switched(kind)` 또는 `open_panel("map")` 시 `command.emit("refresh_map", {})`)를 추가해 `main.gd`가 `hud.active == "map"` 전환 즉시 `_refresh(true)`를 호출하게 수정하세요.
- **Re-audit Method**: `tests/ui_workshop.gd:168`에 인벤토리→`Navmap` 전환 후 `AreaMap._map_texture != null` 및 `map_data.is_empty() == false` 단언을 추가해 검증합니다.
- **Owner**: Coder
- **Notes**: `XPF-F005` Cross-Pass Conflict 대상입니다.

---

#### [DBG-F027] `active_duration` 연장이 `DASH_ACTIONS`에 적용되어 `owl_swoop`·`hare_skate` 대시가 예고 경로 너머로 초과 주행하는 회귀 (`DBG-F015` 회귀)

- **Pass**: Debug
- **Pattern**: `DBG-002`, `TEST-001`
- **Area**: 몬스터 돌진 물리·텔레그래프 동기화 (`DBG-F015` 수정으로 유입)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 회복 포즈 조기 진입을 막기 위해 도입한 `active_duration = maxf(duration, _max_mark_end - delay)`가 `DASH_ACTIONS` 이동 조건에도 그대로 적용되어 `owl_swoop`(+0.20s, ~1.44m) 및 `hare_skate`(+1.31s, ~9.4m)가 예고된 착지 지점을 대폭 초과해 돌진합니다.
- **Evidence**: `game/scripts/enemy.gd:296-298, 446-456, 650` (`owl_swoop` + `hare_skate` `verifier` 추가 교차 확인)
- **Expected**: `active_duration`은 모든 자식 `Mark` 종료까지 공격 상태를 유지하되, 실제 `DASH_ACTIONS` 물리 이동은 예고된 대시 거리/시간(`length / dash_speed`) 종료 시 정확히 멈춰야 합니다.
- **Actual**: `update_cast()`(`enemy.gd:296-298`)가 `active_duration` 전체 동안 `dash_speed`로 주행하므로, 착지 후속 링/장판이 있는 `owl_swoop`은 +0.20s(~1.44m), `hare_skate`는 +1.31s(~9.4m) 동안 예고 경로와 착지 링 밖으로 과주행합니다.
- **Impact**: 돌진형 몬스터가 텔레그래프를 완전히 이탈해 예측 불가능한 위치로 미끄러져 전투 공정성과 가독성이 무너집니다.
- **Suggested Fix**: `update_cast()`의 `DASH_ACTIONS` 이동에 대시 전용 `dash_remaining` 타이머를 분리해 예고된 대시 시간(`duration` 또는 `length / dash_speed`) 종료 시 이동을 즉시 멈추세요.
- **Re-audit Method**: `enemy_test.gd`에 모든 `DASH_ACTIONS`(`owl_swoop`, `hare_skate` 포함) 실행 시 실제 이동 거리가 예고 대시 길이 `length`의 허용 오차 이내임을 단언하는 회귀 테스트를 추가합니다.
- **Owner**: Coder
- **Notes**: `core-controls`가 `owl_swoop`을 최초 식별했고, `verifier` 교차 검증에서 `hare_skate`의 ~9.4m 대폭 초과 주행까지 추가 확인했습니다.

---

#### [DBG-F028] 외곽 지형 스커트 4띠의 로컬 `VERTEX.xz` 샘플링으로 6개 필드 경계 밖 유령 도로 복제 회귀 (`NEW-REND-01`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 3D 지형 메시·셰이더 좌표계 (`DBG-F019` 수정으로 유입)
- **Severity**: `Major`
- **Status**: `Needs Fix`
- **Summary**: 중앙 오버드로우 제거를 위해 배치한 외곽 `PlaneMesh` 스커트 4띠가 노드 `position`으로만 이동돼, 로컬 `VERTEX.xz`를 사용하는 `landscape.gdshader`가 모든 필드 경계 밖에 중앙 도로망을 유령 복사합니다.
- **Evidence**: `game/scripts/world/terrain.gd:109-123`, `game/scripts/world/landscape.gdshader:20, 43`
- **Expected**: 외곽 스커트 4띠의 정점 좌표(`VERTEX.xz`)가 실제 필드 월드/축 좌표와 일치해 경계 밖 지면이 자연스럽게 이어지고 중앙 도로가 복제되지 않아야 합니다.
- **Actual**: `terrain.gd:109-123`이 4개 스커트 `PlaneMesh`를 `sm.position = Vector3(0, -0.08, ±135)` / `Vector3(±150, -0.08, 0)`에 배치해 각 메시의 로컬 중심이 `(0, 0)`으로 남습니다. `landscape.gdshader:20, 43`은 `field_pos = VERTEX.xz`로 `tracks` 텍스처를 샘플링하므로 6개 필드 동·서·남·북 경계 밖에 중앙 도로망(`x∈[-22..22]` 또는 `z∈[-23..23]`)이 유령 도로로 그려지고 경계선(`±131`, `±115`)을 따라 노이즈가 불연속적으로 끊어집니다.
- **Impact**: 6개 전 지역 필드 외곽 시야에서 부자연스러운 유령 도로와 지형 텍스처 절단선이 노출됩니다.
- **Suggested Fix**: `terrain.gd:117-121`에서 `sm.position = Vector3.ZERO`로 두고 `sp.center_offset = entry[1]`을 설정해 `VERTEX.xz`가 실제 축 좌표와 일치하도록 수정하세요.
- **Re-audit Method**: 스커트 4개 `MeshInstance3D`의 `position == Vector3.ZERO` 및 `PlaneMesh.center_offset` 일치 단위 검사 + 필드 경계 부근 Forward+ GPU 스크린샷 확인으로 재감사합니다.
- **Owner**: Coder
- **Notes**: `WalkableRidge` 청크는 정점에 축 좌표를 직접 구워 정상이며 스커트 4띠만 해당합니다.

---

#### [DBG-F029] 1280×720 초과 해상도(1440p/4K HiDPI)에서 `canvas_items` 업스케일링 비활성화 (`NEW-UI-01`)

- **Pass**: Debug
- **Pattern**: `DBG-001`
- **Area**: 고해상도 UI 스케일링 (`DBG-F011` 수정의 부수 효과)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: `hud.gd:353-355`가 창 크기가 `640×480` 이상이면 상한 없이 `win.content_scale_size = win.size`를 덮어써, `1920×1080`·`3840×2160` 고해상도에서 UI가 업스케일되지 않고 극소 크기로 축소됩니다.
- **Evidence**: `game/scripts/hud.gd:353-355`
- **Expected**: 창 크기가 `1280×720` 미만일 때만 반응형 소형 레이아웃을 위해 `content_scale_size`를 창 크기에 맞추고, `1280×720` 이상에서는 기준 `Vector2i(1280, 720)`을 유지해 `canvas_items` 업스케일링이 정상 작동해야 합니다.
- **Actual**: `win.size.x >= 640 and win.size.y >= 480` 조건이 1440p/4K에도 적용되어 `canvas_items` 배율이 `1.0`으로 고정되고, 4K 모니터에서 1220×820 모달과 12px 라벨이 물리 화면 폭 31% 크기로 축소됩니다.
- **Impact**: FHD/QHD/4K 모니터 사용자의 UI 가독성이 저하됩니다.
- **Suggested Fix**: `win.size.x < 1280 or win.size.y < 720`일 때만 `win.content_scale_size = win.size`로 축소하고, 그 이상에서는 `Vector2i(1280, 720)`을 복원하세요.
- **Re-audit Method**: `800×600`, `1280×720`, `1920×1080`, `3840×2160` 시뮬레이션에서 `content_scale_size`가 각각 `(800,600)`, `(1280,720)`, `(1280,720)`, `(1280,720)`인지 단위 테스트로 검증합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

#### [DBG-F030] 5초 배치 커밋 도입으로 필드 HUD 휴식 카운트다운이 5초 단위로 멈춰 점프함 (`REG-LOOP-02`)

- **Pass**: Debug
- **Pattern**: `DBG-002`
- **Area**: 필드 HUD 실시간 표시 (`DBG-F021` 수정의 부수 효과)
- **Severity**: `Minor`
- **Status**: `Needs Fix`
- **Summary**: 디스크 쓰기를 줄이기 위해 `REST_BATCH_SECONDS = 5`로 배치 커밋을 적용했으나 HUD가 커밋된 `state.rest`만 그대로 표시해 카운트다운이 5초씩 멈췄다 점프합니다.
- **Evidence**: `game/scripts/field_director.gd:12, 100-118`, `game/scripts/main.gd:199`, `game/scripts/hud_art.gd:154`
- **Expected**: 디스크 저장은 5초 배치로 유지하면서도 HUD의 `"다음 사냥까지 %d초"` 카운트다운은 매 1초마다 자연스럽게 감소(`30→29→28...`)해야 합니다.
- **Actual**: `main.gd:199`가 커밋된 `director.state.rest` 값만 전달해 `hud_art.gd:154`가 `30→25→20→15→10→5→0`으로 5초마다 점프합니다.
- **Impact**: 보스 격파 후 휴식 타이머가 멈춘 것처럼 보여 UI 품질이 저하됩니다.
- **Suggested Fix**: `field_director.gd`가 HUD용 표시 `rest` 값에 `maxi(0, int(state.rest) - int(rest_clock))` 보간 값을 제공하세요.
- **Re-audit Method**: `rest_clock = 2.5` 시점의 표시 스냅샷 `rest`가 `28`(초기 30 기준)으로 감소하면서 `slot_store.commit()`은 호출되지 않음을 단위 테스트로 확인합니다.
- **Owner**: Coder
- **Notes**: 없음.

---

## 5. Pass 3: Security Findings (`Re-audit #1`)

### 5.1 기존 Pass 3 Finding (`SEC-F001`~`SEC-F005`) `Re-audit #1` 추적표

| Original ID (`Re-audit #1`) | 원본 참조 | Turn `#1` 상태 | `Re-audit #1` 판정 | 변경된 파일 / 재실행 근거 | 잔여 위험 / 신규 연계 |
| --- | --- | --- | --- | --- | --- |
| `SEC-F001` (`Re-audit #1`) | `SAVE-01` | Major / Needs Fix | **Resolved** *(호환 회귀 `DBG-F025`·`XPF-F004` 별도 추적)* | `slot_store.gd:53, 64-180` (`_core_schema_valid`·`_valid_item`: `routes`/`bag`/`chest`/`drops`/`rng`/`traveler`/`coins`/`next_id > max_id`/전역 ID 유일성/음수 스탯/`schema==1` 무기 슬롯), `equipment.gd:105-113` (음수 스탯 차단), `session.gd:47-52` (`unreadable` 선검사·`_data={}` 격리); `session_test.gd`·`audit_regression_test.gd` PASS | 보안 검증 자체는 해소되었으나 `progression.gd` `MAX_LEVEL=70` 검증 연동으로 기존 v0.2/v0.3 Lv>70 세이브 호환성 회귀(`DBG-F025`, `XPF-F004`) 발생. 경미 참고: `traveler.sold_designs` 배열 타입 미검사 |
| `SEC-F002` (`Re-audit #1`) | `VERIFIER-PKG-01` | Major / Needs Fix | **Resolved** | `game/export_presets.cfg:8, 24` (`exclude_filter="tests/*,.mcp/*"`), `scripts/build.py:146-159` (`--smoke` 내 `tests/packaged_glyphs.gd` 자동 실행); Windows `--smoke` 실측 `52 loaded, 0 failures`, `.mcp/` 미혼입 PASS | 잔여 위험 없음 (Linux CI `--smoke` 실측 확인 권장) |
| `SEC-F003` (`Re-audit #1`) | `SAVE-04` | Minor / Needs Fix | **Partially Resolved** (잔여 **Minor**) | `game/scripts/save_guard.gd:4-5, 24` (포트 대역 `20000..31999`로 Linux ephemeral 회피), `game/tests/save_guard_test.gd:25-26` (포트 대역 검증 추가) PASS | 충돌 시 대체 포트/OS 파일 잠금 폴백 및 `main.gd:78` 소켓 오류 코드(`ERR_CANT_CREATE` 등)별 안내 분리는 미구현 |
| `SEC-F004` (`Re-audit #1`) | `ARCH/SEC-BOUNDARY` | Info / Needs Spec Clarification | **Resolved** | `spec.md:154-160`, `BUILD_GUIDE.md:52-56` (`--benchmark*` CLI 플래그, `GARBAGEHERO_SAVE_DIR`/`SETTINGS_PATH`/`GODOT_PATH` 환경변수 경계, `.mcp/*` 배제 정책 명시) | 잔여 위험 없음 |
| `SEC-F005` (`Re-audit #1`) | 공급망·CI·네트워크 요약 | Info / Verified | **Verified** | 변경 없음; `install_ci_godot.py` SHA-256 핀, `build-release.yml` 최소 권한, `bytes_to_var` `allow_objects=false`, 루프백 전용 바인딩 유지 | 잔여 위험 없음 |

- **Pass 3 신규 보안 결함**: 0건 (단, `SEC-F001` 강화와 `IMP-F007`의 `MAX_LEVEL=70` 결합으로 발생한 하위 호환성 충돌을 Section 6 `XPF-F004`로 추적).

---

## 6. Cross-Pass Conflicts (`Re-audit #1`)

### 6.1 기존 Cross-Pass Conflicts (`XPF-F001`~`XPF-F003`) `Re-audit #1` 상태

- **`XPF-F001` (`Re-audit #1`) — Resolved**: `hud.gd:353-355, 368` 및 `tests/ui_workshop.gd:172-177`가 실제 800×600 반응형 분기 계약으로 정합화됨 (`DBG-F011` 해소; 고해상도 부수 이슈는 `DBG-F029`로 분리).
- **`XPF-F002` (`Re-audit #1`) — Resolved**: `game/export_presets.cfg:8, 24`에 `.mcp/*` 배제 명시 + `scripts/build.py:146-159` `--smoke`에서 `tests/packaged_glyphs.gd` 실측 통과 (`DBG-F012`·`SEC-F002` 해소).
- **`XPF-F003` (`Re-audit #1`) — Resolved**: `DBG-F001`, `DBG-F002`, `SEC-F001` 전원 수정·검증 완료(단, 신규 호환성 충돌은 `XPF-F004`로 분리).

### 6.2 신규 Cross-Pass Conflicts (`XPF-F004`~`XPF-F005`)

#### [XPF-F004] 세이브 스키마 검증 강화·`MAX_LEVEL=70` 도입(Pass 1/3) vs 기존 v0.2.0/v0.3.0 엔드게임 세이브 하위 호환성 파손(Pass 2)

- **Related Findings**: `SEC-F001`, `IMP-F007`, `DBG-F025`
- **Conflict**:
  - **Pass 1 / Pass 3**: 후반 밸런스 붕괴(`IMP-F007`)와 세이브 스키마 검증 공백(`SEC-F001`)을 해소하기 위해 `MAX_LEVEL = 70` 상한과 엄격한 `Growth.valid()` 검증을 도입했습니다.
  - **Pass 2 (Debug / 호환성)**: 기존 v0.2.0/v0.3.0에서 정상 생성된 Lv 71~106(또는 Lv 70 + `xp > 0`) 세이브를 마이그레이션/허용 경로 없이 `slot_store.gd:58`에서 즉시 거부하여 기존 유저 세이브가 영구 `LOAD_FAILED` 됩니다(`DBG-F025`).
- **Resolution**: 보안/밸런스 규칙 강화가 기존 정상 사용자 데이터의 영구 접근 불가를 유발해서는 안 됩니다. `Needs Fix`를 유지하고, 기존 v0.2/v0.3 세이브의 초과 레벨 호환(로드 시 안전 정규화 또는 기존 초과 레벨 보존 + 신규 XP 중단)을 구현해야 합니다.
- **Gate Impact**: `HOLD` 유지 (Major).
- **Required Fix Before PASS**: `DBG-F025` 수정 및 Lv 80 / Lv 70+`xp>0` 기존 v0.3.0 세이브 로드 회귀 테스트 통과.

---

#### [XPF-F005] 지도 10Hz 스냅샷 성능 최적화(Pass 2) vs 타 메뉴→지도 전환 기능 파손 및 테스트 단언 공백(Pass 1/2)

- **Related Findings**: `DBG-F020`, `DBG-F026`
- **Conflict**:
  - **Pass 2 (성능)**: `main.gd:197`에서 지도가 닫힌 동안 `AREA_MAP.snapshot()` 생성을 생략해 불필요한 10Hz CPU 오버헤드를 제거했고 기존 `tests/ui_workshop.gd` 71체크도 모두 PASS했습니다.
  - **Pass 1 / Pass 2 (기능·테스트)**: `hud.gd:230`이 이미 열린 메뉴(`was_open == true`)에서 지도로 전환할 때 `panel_changed`를 발행하지 않아 `area_map`이 `{}`로 전달되고 빈 지도가 그려지며(`DBG-F026`), `tests/ui_workshop.gd:168`은 `_map_texture != null` 단언이 없어 이를 놓쳤습니다.
- **Resolution**: 성능 최적화는 기능 정상 동작을 전제로 합니다. `DBG-F026` 수정과 함께 `tests/ui_workshop.gd:168`에 지도 렌더링 실체 단언을 보강해야 합니다.
- **Gate Impact**: `HOLD` 유지 (Major).
- **Required Fix Before PASS**: `DBG-F026` 수정 및 타 메뉴→지도 전환 시 `_map_texture != null` 회귀 테스트 통과.

---

## 7. Required Fixes Before PASS

`AI_AUDIT_DOC_STANDARD.md` Section 9 기준 **Critical 0건**이 달성되었으나, 아래 **차단 Major 8건**이 모두 해소(또는 명시적 인간 `Accepted Risk` 승인)되어야 `PASS` 전환이 가능합니다.

### P0 — 최우선 차단 Major (5건: 데이터 호환성·UI 기능 파손·전투/이동 결함)

1. **`DBG-F025` (`REG-LOOP-01` / `NEW-ECON-01`, Major, 신규 회귀, `XPF-F004`)**: `progression.gd:15, 170-175`·`slot_store.gd:58` 기존 v0.2/v0.3 `level > 70` 및 `level == 70 && xp > 0` 세이브 로드 호환/정규화 경로 추가 + 회귀 테스트.
2. **`DBG-F026` (`NEW-UI-02`, Major, 신규 회귀, `XPF-F005`)**: `hud.gd:230`·`main.gd:239-240` 타 메뉴→지도 전환 시에도 `_refresh(true)` 트리거 + `tests/ui_workshop.gd:168` `_map_texture != null` 단언 추가.
3. **`DBG-F003` (`CORE-04`, Major, 잔여)**: `world.gd:99-106` `_escape_clearance()` `Layout.ENTRY` 타이브레이커를 `deep` 침투 깊이 연속 감점으로 교체 + `enemy.gd:177-178` 적 `deep` 탈출 최소 속도(`0.55`) 보정.
4. **`DBG-F027` (`DBG-F015` 회귀, Major, 신규 회귀)**: `enemy.gd:296-298, 453-456, 650` `DASH_ACTIONS` 전용 `dash_remaining` 분리로 `owl_swoop`(~1.44m)·`hare_skate`(~9.4m) 대시 초과 주행 차단.
5. **`IMP-F017` (`NEW-ECON-02` / `NEW-I18N-01`, Major, 신규 회귀)**: `hud_shell.gd:164` `"skill_area"`→`"area"` 수정, 미사용 가상 키 11종 제거, `hud_shell.gd:161-174`·`equipment.gd:67-71` 한글 문자열 외부화 및 `EFFECT_CAPS` 상한(`현재/최대`) 표시.

### P1 — 잔여 Major (3건: 렌더링·150% UI·문서 정합성)

6. **`DBG-F028` (`NEW-REND-01`, Major, 신규 회귀)**: `terrain.gd:109-123` 외곽 스커트 4띠 `sm.position = Vector3.ZERO` + `sp.center_offset = entry[1]`로 유령 도로 복제 해소.
7. **`IMP-F013` (`UI-04`, Major, 잔여)**: `hud_workshop.gd:12-20` `header_h`/`footer_h`를 실제 컨테이너 높이에 연동 + `hud_inventory.gd:165-166` `_slot_select`의 `hud.inventory_filter` 덮어쓰기 제거(및 `hud_growth.gd:71-80` 좁은 2열 폭 여유 보정).
8. **`IMP-F001` (`DOC-01`, Major, 잔여)**: `spec.md:49, 58-63` 몬스터 한글명 25건+ `monsters_ko.tres` 1:1 교정 + `IMPLEMENTATION_SUMMARY.md:49-54` 현행 시그니처 5건 교정 + `CHANGELOG.md` `[Unreleased]` 갱신.

### P2 — Minor 잔여 및 신규 부수 항목 (11건, 또는 명시적 Deferred/Known Issue 분류 대상)

- 신규 Minor (2건): `DBG-F029` (4K/1440p 업스케일 보존), `DBG-F030` (휴식 카운트다운 1초 보간 표시)
- 기존 Minor 잔여 (9건): `IMP-F005` (`session_ko.tres:70` `"압착 강타"` 오타·환급 문구), `IMP-F010` (고속 초반 무기 `#31/#38/#41/#47` 및 `#4/#43` DPS 보정), `IMP-F012` (`ROLE_83` 문구), `IMP-F014` (미사용 키·데드 코드 정리), `IMP-F015` (`prev_silent` 토스트 억제·`hud_ko.tres:14` 문구·`discover` 가드), `DBG-F014` (원점형 `zone` 벽 관통·안전지대 스킬 무피드백), `DBG-F016` (오르막 갈퀴 `step_vec` 지면 선보정), `DBG-F023` (`audit_regression_test.gd` 취약 단언 3건+픽스처 `:228` 보강·단위 테스트 보강), `SEC-F003` (충돌 폴백·`main.gd:78` 소켓 오류 코드 분리), `IMP-F007` 잔여 메모(`hud_ko.tres:124` 초과 치명 피해 안내·`player.gd:168` `raw_crit`)

---

## 8. Accepted Risks

- **현재 공식 승인된 `Accepted Risk`: 0건**
- Turn `#1`과 동일하게 사용자(Human)의 명시적 승인(위험 설명·영향 범위·책임자·만료/재검토 조건)이 기록된 예외가 없으므로 모든 잔여/신규 Major는 `Needs Fix`로 유지합니다.

---

## 9. Needs Spec Clarification (`Re-audit #1` 현황)

Turn `#1` Section 9의 8건 중 **7건이 문서·코드에 반영 완료**되었으며, 1건(#8)만 부분 반영 상태입니다:

| 번호 | 관련 Finding | `Re-audit #1` 반영 상태 | 근거 및 잔여 확인 사항 |
| --- | --- | --- | --- |
| 1 | `IMP-F001` (쉬움 난이도 적 조합) | **해소 완료** | Option A 확정: `spec.md:71-72` + `field_director.gd:157,167,179-183` 쉬움 단독 배치 일치 |
| 2 | `IMP-F001` (예비 보스 공터) | **해소 완료** | Option B 확정: `spec.md:91` 0.3.0 광폭 탐방로 단일 검증 공터 확정 |
| 3 | `IMP-F014` (귀환 확인 모달) | **해소 완료** | Option A 확정: `spec.md:91` 즉시 귀환 확정 + 데드 모달 코드 제거(미사용 키 3건 정리는 P2) |
| 4 | `IMP-F012` (`EFFECT_PIERCE` 범위·상한) | **해소 완료** | `spec.md:101` + `session_ko.tres:313`(`volley` 포함) + `#83` `pierce: 1` 추가 |
| 5 | `DBG-F014` (안전지대 치즈·리시) | **해소 완료** | `spec.md:76` 일반 18m / 보스 26m 리시 및 안전지대 일방 공격 금지 확정 |
| 6 | `IMP-F007`/`F009`/`F010` (밸런스 목표 수치) | **해소 완료** | `spec.md:29-30, 69-74, 100-101, 135, 137` 반영 완료(`CHANGELOG.md`만 미반영) |
| 7 | `SEC-F004` (`--benchmark`·환경변수 경계) | **해소 완료** | `spec.md:154-160`, `BUILD_GUIDE.md:52-56` 경계 문서화 완료 |
| 8 | `Missing Inputs` (`DESIGN_DECISIONS.md`, `audit_roadmap.md`, `SECURITY.md`) | **부분 반영** | 보안 경계는 `spec.md`/`BUILD_GUIDE.md`에 통합됨. `DESIGN_DECISIONS.md`·`audit_roadmap.md`를 별도 생성할지 현재 문서 구조로 갈음할지 최종 확인만 필요 |
| 9 *(신규)* | `DBG-F025` (`XPF-F004`, Lv>70 기존 세이브 처리 정책) | **신규 결정 필요** | 기존 v0.2/v0.3 Lv 71~106 세이브 로드 시 (A) 기존 레벨·스탯을 보존하고 신규 XP만 중단할지, (B) Lv 70으로 클램프+스탯 재분배할지 확정 후 `spec.md`·`progression.gd` 동기화 |

---

## 10. Re-audit Checklist (`Re-audit #2` 준비)

### 10.1 필수 자동화 검증 명령

1. `python scripts/build.py --target windows --output <TEMP> --test --smoke` — 기존 QA 30종 + `Re-audit #1` 신규 회귀 테스트(아래 8개 차단 Major + 보강된 `audit_regression_test.gd`) 전원 PASS (0 failures, 0 errors/warnings) 및 `packaged_glyphs.gd` PASS.
2. 신규/보강 회귀 단언 필수 포함 항목:
   - `DBG-F025`: v0.3.0 Lv 80 / Lv 70+`xp=20` 세이브 픽스처 로드·전투·재저장 PASS.
   - `DBG-F026`: 인벤토리/일시정지 열린 상태→`Navmap`/`M` 전환 후 `AreaMap._map_texture != null` 및 `map_data` 비공백 단언 PASS(`tests/ui_workshop.gd:168`).
   - `DBG-F003`: 서쪽 강변(`x=-79.10`)에서 서쪽(`-X`) 탈출 허용 + `enemy` `deep` 셀 탈출 이동(`>0`) 단언 PASS.
   - `DBG-F027`: `owl_swoop` 및 `hare_skate` 대시 실제 이동 거리 ≤ 예고 `length` 허용 오차 단언 PASS.
   - `IMP-F017`: 범위 유물 7종 장착 시 배지에 `"area"` 원시 영문 미노출·한국어 및 상한 표시 단언 PASS.
   - `DBG-F028`: 외곽 스커트 4개 `MeshInstance3D.position == Vector3.ZERO` 및 `PlaneMesh.center_offset != Vector3.ZERO` 단언 PASS.
   - `DBG-F023`: `audit_regression_test.gd` `:332-335`(실제 전환 경합), `:328-331`(실제 `_drain_kills` 실패 주입), `:68`(`animator != null` 단언), `:228`(실제 메이스 도안) 교정.

### 10.2 수동 GPU / 인터랙티브 재검증 체크리스트 (Headless 보완)

- [ ] Forward+ 실제 GPU 환경(720p/1080p)에서 외곽선 남색 잉크(`DBG-F005`) 및 6개 필드 외곽 스커트 유령 도로 부재(`DBG-F028`) 확인.
- [ ] 실제 창 `800×600`, `1280×720`, `1920×1080`/`4K` × `100%`/`150%`에서 헤더·푸터 비겹침(`IMP-F013`) 및 고해상도 업스케일(`DBG-F029`) 확인.
- [ ] Windows 한글 IME 검색창 조합 유지(`DBG-F010`), 타 메뉴→지도 전환 즉시 표시(`DBG-F026`), 일시정지 중 합성/구매 음향(`IMP-F002`) 수동 확인.

### 10.3 차단 Finding ID별 `Re-audit #2` 매핑

| 대상 Finding ID | 필수 재감사 Pass | 핵심 합격 증거 |
| --- | --- | --- |
| `DBG-F025` (`XPF-F004`) | Pass 2 + Pass 3 + Pass 1 | 기존 Lv>70 / Lv70+`xp>0` 세이브 로드·저장 회귀 테스트 PASS + `spec.md` 정책 일치 |
| `DBG-F026` (`XPF-F005`) | Pass 2 + Pass 1 | 타 메뉴→지도 전환 `_map_texture != null` 테스트 PASS + 10Hz 스냅샷 절감 유지 |
| `DBG-F003` | Pass 2 | 서쪽 강변 탈출 + `enemy` `deep` 속도 하한 단위 테스트 PASS |
| `DBG-F027` | Pass 2 | `owl_swoop`·`hare_skate` 대시 거리 단언 테스트 PASS + 회복 포즈 동기화 유지 |
| `IMP-F017` | Pass 1 + Pass 2 | `"area"` 정상 번역·상한 표시 테스트 PASS + UI 스크립트 하드코딩 한글 0건 |
| `DBG-F028` | Pass 2 | 외곽 스커트 `center_offset` 단위 테스트 PASS + GPU 스크린샷 유령 도로 0건 |
| `IMP-F013` | Pass 1 + Pass 2 | 150% 헤더·푸터 실제 컨테이너 높이 연동 테스트 + `_slot_select` 필터 비오염 테스트 PASS |
| `IMP-F001` | Pass 1 | `spec.md:49, 58-63` ↔ `monsters_ko.tres` 100% 일치 + `IMPLEMENTATION_SUMMARY.md:49-54` 시그니처 일치 + `CHANGELOG.md` 갱신 |

---

## 11. Final Decision

### 판정: **`HOLD`**

### Decision Rationale

1. **큰 진전 확인**: Turn `#1`의 Critical 3건 중 2건(`DBG-F001`, `DBG-F002`) 완전 해소, 주요 Major 16건+ 및 Cross-Pass Conflict 3건(`XPF-F001`~`F003`) 전원 해소, `build.py --test --smoke` 30/30 QA 및 Windows 릴리스 패키징·`.mcp/` 격리·78종 몬스터 루프 실측이 모두 통과했습니다.
2. **차단 Major 8건 잔존으로 `PASS` 불가 (`AI_AUDIT_DOC_STANDARD.md` Section 9)**:
   - 신규 Major 회귀 5건: 기존 엔드게임 세이브 영구 로드 불가(`DBG-F025`), 타 메뉴→지도 전환 빈 화면(`DBG-F026`), 범위 유물 원시 영문 노출(`IMP-F017`), `owl_swoop`/`hare_skate` 대시 대폭 초과 주행(`DBG-F027`), 외곽 스커트 유령 도로 복제(`DBG-F028`).
   - 기존 잔여 Major 3건: 서쪽 강변 탈출 역전·적 `deep` 동결(`DBG-F003`), 150% 헤더/푸터 겹침·필터 오염(`IMP-F013`), `spec.md` 몬스터명 25건+ 오기 및 `IMPLEMENTATION_SUMMARY.md` 시그니처 5건 불일치(`IMP-F001`).
   - 신규 Cross-Pass Conflict 2건(`XPF-F004`, `XPF-F005`) 미해소.

### Remaining Risks

- **Headless 전용 자동 검증 한계**: 실제 GPU Forward+ 셰이더/렌더링, 4K/800×600 실화면 스케일링, Windows 한글 IME 조합 체감은 수동 검증이 필요합니다.
- **Linux 네이티브 `--smoke` 미실측**: Windows 로컬 환경에서 실행되어 Linux 패키지 기동 스모크는 CI Linux 잡에서 최종 확인해야 합니다.
- **테스트 취약 단언 및 미커버 모듈**: `audit_regression_test.gd`의 3개 취약 단언(`DBG-F023`)과 6개 모듈의 독립 단위 테스트 부재가 남아 있습니다.

### Re-audit Conditions (`PASS` 전환 조건)

1. Section 7 **P0(5건)** 및 **P1(3건)** 총 **8건의 차단 Major** 전원 수정(및 `DBG-F025` 기존 세이브 처리 정책 확정).
2. Section 10.1 자동화 명령(`build.py --test --smoke`) 및 신규/보강 회귀 테스트 전원 PASS(0 failures, 0 errors/warnings).
3. Section 10.2 수동 GPU/IME/해상도 체크리스트 확인 완료.
4. `docs/audit/audit_report_3.md` (`Re-audit #2`)에서 8건 차단 Major 및 `XPF-F004`~`F005` 해소 확인(잔여 Minor는 수정 또는 명시적 Known Issue/Deferred 처리).

---

## 12. Coder Handoff

아래 프롬프트를 별도의 구현(Coder) 에이전트에 복사해 `Re-audit #1` 차단 이슈 수정을 진행하세요. 본 보고서는 검증·인계용 증거이므로 각 항목을 현재 기준 문서(`spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `BUILD_GUIDE.md`) 및 실제 코드와 대조한 뒤 수정하세요.

```text
`docs/audit/audit_report_2.md`의 최신 재감사 결과(Audit Turn #2, Re-audit #1, 판정: HOLD)를 정독하세요.
Turn #1의 Critical 및 대부분 Major는 해소되었으나, 신규 Major 회귀 5건과 잔여 Major 3건(총 차단 Major 8건) 및 Cross-Pass Conflict 2건(`XPF-F004`, `XPF-F005`)이 확인되었습니다.
각 항목을 관련 프로젝트 문서(`spec.md`, `designs.md`, `IMPLEMENTATION_SUMMARY.md`, `CHANGELOG.md`) 및 실제 코드와 대조한 뒤 수정하세요.

우선 수정 순서:
1. [P0 차단 Major 5건]
   - `DBG-F025` (`XPF-F004`): `progression.gd:15, 170-175`·`slot_store.gd:58` — 기존 v0.2.0/v0.3.0 Lv>70 또는 Lv70+`xp>0` 세이브 로드 호환/정규화 정책을 `spec.md`에 먼저 확정·기록한 뒤 코드 반영 + Lv 80 픽스처 회귀 테스트 추가.
   - `DBG-F026` (`XPF-F005`): `hud.gd:230`·`main.gd:239-240` — 타 메뉴 열린 상태(`was_open==true`)에서 지도로 전환 시에도 `_refresh(true)`가 실행되도록 수정 + `tests/ui_workshop.gd:168`에 `AreaMap._map_texture != null` 단언 추가.
   - `DBG-F003`: `world.gd:99-106` 서쪽 강변 `_escape_clearance()` `Layout.ENTRY` 타이브레이커를 `deep` 침투 깊이 연속 감점으로 교체 + `enemy.gd:177-178` 적 `deep` 탈출 최소 속도(`0.55`) 적용.
   - `DBG-F027`: `enemy.gd:296-298, 453-456, 650` — `DASH_ACTIONS` 전용 `dash_remaining` 분리로 `owl_swoop`·`hare_skate` 대시 초과 주행 차단 + 이동 거리 회귀 테스트 추가.
   - `IMP-F017`: `hud_shell.gd:164` `"skill_area"`→`"area"` 수정, 미사용 가상 키 11종 제거, `hud_shell.gd:161-174`·`equipment.gd:67-71` 한글 문자열 외부화 및 `EFFECT_CAPS` 상한 표시 추가.
2. [P1 잔여 Major 3건]
   - `DBG-F028`: `terrain.gd:109-123` 외곽 스커트 4띠 `sm.position = Vector3.ZERO` + `sp.center_offset = entry[1]` 적용.
   - `IMP-F013`: `hud_workshop.gd:12-20` `header_h`/`footer_h` 실제 컨테이너 높이 연동 + `hud_inventory.gd:165-166` `_slot_select`의 `hud.inventory_filter` 덮어쓰기 제거.
   - `IMP-F001`: `spec.md:49, 58-63` 몬스터 한글명(`monsters_ko.tres` 1:1 일치), `IMPLEMENTATION_SUMMARY.md:49-54` 현행 시그니처 5건 교정, `CHANGELOG.md` `[Unreleased]` 갱신.
3. [P2 Minor 및 테스트 보강]
   - 가능한 범위에서 `DBG-F029`(4K 업스케일 보존), `DBG-F030`(휴식 카운트다운 1초 보간), `IMP-F005`(`session_ko.tres:70` `"압착 강타"` 오타), `DBG-F016`(오르막 갈퀴 선보정), `DBG-F023`(`audit_regression_test.gd` 취약 단언 3건 및 `:228` 픽스처 보강), 기타 잔여 P2를 함께 정리하세요.
4. 수정 완료 후 `python scripts/build.py --target windows --output <TEMP> --test --smoke`를 실행해 QA 30종 + 신규 회귀 테스트 + 패키지 스모크/글리프·MCP 격리가 0 errors/0 warnings로 통과하는 증거를 정리해 보고하세요.
```
