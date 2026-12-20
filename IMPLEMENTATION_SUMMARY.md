# 구현 작업 기록

## v0.6.0 Phase 1 확장 계약 (2026-12-19 기준)

- **필드 좌표·구성**: 여섯 필드 보행 경계 `512×448m`(`BOUNDS = Rect2(-256,-224,512,448)`, `CELL_SIZE = 2.0`), 지역당 7소지역(`0..6`)·7랜드마크(`0..4` + `TITLES[r][4..5]`)·5보물함(`grotto`/`ruin`/`lookout`/`outpost`/`shrine`)·3중계 웨이포인트(`wp_entry`/`wp_west`/`wp_north`)·4횡단(`north_ford`/`north_bridge`/`mid_bridge`/`river_ford`), `1024×1024` 도로 마스크를 사용한다.
- **수계·LUT**: 이중 사인 해석 사행 강(`river_center_x`/`river_half_width`), Catmull-Rom 3m 리샘플링 개울(`stream`), 유기적 연못/늪 폴리곤(`PONDS`, `3:temple_marsh` `(172,-184)` 비침수 배치), 1m 정적 공간 LUT(`_near_water`, `_deep_prefix`) 및 정적 단일 원천 헬퍼(`district_centers`, `waypoint_positions`, `crossing_specs`)를 제공한다.
- **웨이포인트 계약 (Save Schema v4 유지, 원정 단위 메모리)**:
  - `world.gd`: `RADII.waypoint = 2.6`, `waypoint_points()`, `waypoint_near(pos, radius = 2.6)`, `activate_waypoint(id)`(허용 목록 검증), `set_active_waypoints(ids)`(Phase 4 Save Schema v5 복원 진입점, 허용 목록 필터·`default_active` 보존).
  - `session.gd`: `service_at("waypoint")`가 활성 노선·근접성·생존·비전투 단일 경계를 강제.
  - `main.gd` / `hud.gd`: `"waypoint"` 패널 및 `"waypoint_travel"` 명령은 `args.id is String`, `player.hp > 0`, `session.service_at("waypoint")`, 비-자기표석·활성 여부를 재검증하고 성공 시 `player.interrupt_action()` 및 `_update_service()`를 즉시 호출한다.
- **에셋·UI 문양**: 신규 필드 3D 프롭 GLB 31종(기존 121종 + 31종 = 총 152종 GLB, `game/assets/models/field/` 내 총 55종 GLB), UI 황동 SVG 문양 **54종**(`pin.svg` 추가, `art/ui_workshop/build_glyphs.py`).
- **감사 #5 시정 검증 (2026-12-19)**: `SEC-F006`·`DBG-F040`~`053`·`IMP-F022`~`030` 시정 완료. 공식 `python scripts/build.py --target windows --test --smoke` **39/39 PASS**(등록 QA 38종 + `benchmark_cancel.gd`, `ERROR`/`SCRIPT ERROR` 0건, `PACKED_GLYPHS windows 54 loaded, 0 failures`), `map_surface_hint` `150%` 클리핑 보정 후 UI 회귀 4종·`area_map.gd --capture` 재검증 및 Forward+ Vulkan 캡처 3종 육안 검수 통과. 상세 지표는 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 5 참조.

## v0.6.0 Phase 2 지도·미니맵·탐험 안개 계약 (2026-12-19 기준)

- **Re-audit #1(`audit_report_6.md`) Known Issues 보강**: `DBG-F055`(`fields.gd:_groves()` `grove_samples` 메타 노출 및 `world_test.gd:audit_grove_samples()` 전환 + 결함 주입 자기검사) 및 `DBG-F056`(`fields.gd:808` 슬롯 2 보조 프롭 `with_solid=true` 정렬) 완료(`world_test.gd` 211,280 checks, `world_traversal_test.gd` 102, `forest_paths.gd` 566).
- **고해상도 카르토그래피·인터랙션 (`area_map.gd`, `hud.gd`)**: `AreaMap.chart_texture()` CPU 베이크(필드 `1024×896` `922ms`, 마을 `768×604` `329ms`)를 `CornerMinimap`과 공유하며 NW 법선 힐셰이드·등고선·암석 해칭·곡선 수면/파문·교량/여울·`grove_samples` 수관·세트피스·나침반·동적 축척을 렌더링한다. 커서 기준 휠 줌(`1.0~3.0x`), 좌드래그 패닝, 더블클릭/초기화 버튼, 4종 필터(`waypoints`/`caches`/`landmarks`/`services`)를 제공한다.
- **탐험 안개(FoW) & 미니맵 (`fog_of_war.gd`, `minimap.gd`, `world.gd`, `main.gd`)**: `64×56` 1비트 `PackedByteArray`(지역당 448바이트, 셀 `8.0m`, 반경 `34.0m`)를 Phase 2~3 동안 동일 슬롯 실행 세션 내 지역별 메모리(`_session_fog`: 귀환·사망·난이도 변경 시 보존, 타이틀 복귀·슬롯 전환·재시작 시 초기화)로 유지해 Save Schema v4를 보존하며 Phase 4 v5 연결용 `fog_bytes()`/`set_fog_bytes()`를 제공한다. 비차단(`MOUSE_FILTER_IGNORE`) `CornerMinimap`은 `KEY_N`(`minimap` 액션) 및 설정 `show_minimap`(`interface.cfg`)으로 토글한다.
- **지도 클릭 이동 보안 분리 (`session.gd`, `main.gd`)**: 기존 `"waypoint_travel"`(`SEC-F006` 근접 계약)을 유지한 채 `"map_waypoint_travel"` 명령을 분리하고 `hud.active == "map"`, `session.can_map_travel()`(활성 노선 일치·비전투·`combat_lock <= 0.0`), `hp > 0`, `String` 활성 허용 목록, 비-자기표석, `player.interrupt_action()`, 도착 FoW 개방을 강제한다.
- **검증**: 공식 `scripts/build.py --target windows --test --smoke` **41/41 PASS**(등록 QA 40종 + `benchmark_cancel.gd`, `ERROR`/`SCRIPT ERROR`/`WARNING` 0건, `PACKED_GLYPHS windows 54 loaded, 0 failures`), Forward+ Vulkan 시각 캡처 5종 육안 검수 통과. 상세 기록은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 6 참조.
- **감사 #7 시정 완료 (2026-12-19, `docs/audit/audit_report_7.md`)**: P0 Major 4건(`DBG-F057`~`060`)·P1 Minor 9건(`SEC-F009`~`010`, `DBG-F061`~`063`, `IMP-F033`~`036`) 전원 시정. 집중·전체 회귀(`fog_of_war_test` 30건·증분 중앙값 `0.030ms`/`p95 0.058ms`·전체 `1.021ms`/`p95 1.163ms`·`diff_fresh=0`/`diff_ref=0`, `audit_regression_test` 98건, `world_test` 211,280건 + `DBG-F063` 30/30 주입 탐지, `minimap_fow` 63건, `area_map` 54조합·0 failures, `WORKSHOP_UI` 1,169건), 공식 `scripts/build.py --target windows --output <scratch> --test --smoke` **41/41 PASS**(`ERROR`/`SCRIPT ERROR`/`WARNING` 0건, `PACKED_GLYPHS windows 54 loaded, 0 failures`, 임시 빌드 폴더 삭제·기존 `dist/` 보존), Forward+ Vulkan 캡처 5종 재검수 완료.

## v0.6.0 Phase 3 마을 확장·실내 8곳·여관 계약 (2026-12-19 기준)

- **감사 #8 선행 보강 및 `IMP-F031`**: `DBG-F065`(`fog_of_war.gd` `reveal_circle()` `_reset_clean = false`, 미참조 `_inv_weight_table` 제거, 바이트 단위 비개방 스킵; `fog_of_war_test.gd` Case 1A/1B/1C `33 checks, 0 failures`), `DBG-F064` Phase 3(`area_map.gd` `_charts` 캐시 키 `chart_id` 전환 + `FORMAT_L8` 변환 방어 가드), `IMP-F031`(`fields.gd` 비산림 슬롯 5·7 바이옴 분기) 완료.
- **야외 수레마을 `96×80m` · 독립 실내 8곳 (`village_layout.gd`, `village_interior.gd`, `terrain.gd`, `village.gd`, `world.gd`, `main.gd`, `player.gd`)**: 중앙 분수 광장·6구역·동쪽 개울(`VillageBrook`, `water.gdshader` 정점 `ARRAY_COLOR` 적용)·목조 아치 교량 2개·야외 `coach`/`traveler`·8건물 출입구(`door_*`). 문 앞 `F` 페이드 전환(`0.12s`, `reduced_flash`/헤드리스 즉시)으로 `shop`/`inn`/`elder`/`chest`/`house_1..4` 컷어웨이 실내 진입, 카메라 분리(`15.0 ↔ 11.2`), 따뜻한 `OmniLight3D` 조명, 정확한 야외 문 앞 복귀 좌표 보존.
- **여관 서비스 (`inn_rules.gd`, `session.gd`, `hud.gd`)**: Save Schema v4 무변경(`slot_store.gd` 0줄 diff). 런타임 세션 메모리(`_inn_buff`)로 소액 코인 숙박(5코인, HP/MP 전회복) 및 상호 배타 원정 버프 3종(`stamina` 12코인 최대 HP +20% 최소 +25, `focus` 15코인 공격·주문력 +15% 최소 +2, `breeze` 15코인 이동 +12%·경험치 +20%; 필드 귀환·사망·슬롯 전환·타이틀 복귀 시 해제)을 제공한다. `stamina` 체력 증가분 회복은 장비 교체 회복 악용을 막기 위해 `session.gd:_buy_inn_buff()`에서만 호출한다.
- **평면도·미니맵·에셋·i18n**: 마을 `96×80m` 지도(`수레 개울`·2교량·6구역·출입구 8곳·`44×44m` 미니맵 추적) 및 실내 8곳 `512×448` 목조 평면도(`chart_id = "interior:<id>"`, `boundary_wall` 제외). 신규 Blender GLB **21종**(소품/건물 18 + NPC 3) + 황동 SVG 문양 2종(`inn.svg`, `door.svg`, 총 **56종 SVG**). 모든 신규 UI 문자열은 `hud_ko.tres`/`map_ko.tres`로 외부화.
- **검증**: 신규 `tests/village_interiors.gd`(`306 checks, 0 failures`) 등록으로 공식 QA **42종**. `python scripts/build.py --target windows --output <scratch> --test --smoke` **42/42 PASS**(`ERROR`/`SCRIPT ERROR`/`WARNING` 0건, `PACKED_GLYPHS windows 56 loaded, 0 failures`, Windows 스모크 PASS), Forward+ Vulkan 캡처 5종(`v060_phase3_village_overview.png`·`v060_phase3_interiors.png`·`v060_phase3_inn_ui.png`·`map_town.png`·`v060_phase1_biomes.png`) 육안 검수 및 `VillageBrook` 보정 후 `world_test.gd`(`210,219 checks, 0 failures`)·`village_interiors.gd`(`306 checks, 0 failures`) 재검증 완료. 상세 기록은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 7 참조.
- **감사 #9 시정 완료 (2026-12-20, `docs/audit/audit_report_9.md`)**: P0 Major 3건(`DBG-F066` 교량 아치 고도·상판 `ConcavePolygonShape3D`·난간, `IMP-F038` `WELL_POS` 이격 및 R0~R5 도로망 재설계·R2 동쪽 루프, `DBG-F067` `0.12s` 페이드 `MOUSE_FILTER_STOP`·플레이어 동결·`TWEEN_PAUSE_PROCESS`·`hud.transitioning`·공통 정리) + P1 Minor 10건(`SEC-F011` 창고 실내 격리·`session_test`/`appraisal_test` 스텁 정렬, `DBG-F068` 필터 격리, `DBG-F069` 침엽수 개울 배제·프롭 충돌체, `DBG-F070` `inn_buff` 엄격 `String`·단일 원자적 `changed.emit()`·실패 롤백, `DBG-F071` R2 슬롯 5 고사목 충돌체 복구 및 `_theme_setpieces()` 바이옴 분기, `DBG-F072` 포커스 체인 6/6 실실행, `IMP-F039` `Portraitinn` 배지·`inn_greeting`, `IMP-F040` `[2,5,10,20]` 축척·실내 탐방로 범례 제외, `IMP-F041` 시설 문 4종 아이콘·실내 카메라 헤드룸·`VillageBrook` `z=-78..78` 연장, `IMP-F042` 기준 문서 백필) + `SEC-F012`(`packaged_glyphs.gd` `"inn"`/`"door"` 추가) 전원 시정. 공식 `scripts/build.py --target windows --output <scratch> --test --smoke` **42/42 PASS**(`LOG_WARN_ERR_COUNT=0`, `PACKED_GLYPHS windows 56 loaded, 0 failures`, Windows 스모크 PASS), `world_test.gd` **`210,770/0`**, `village_interiors.gd` **`343/0`**, `area_map.gd` **`0 failures`**, `session_test.gd` **`1,536/0`**, `appraisal_test.gd` **`37/0`**, 단독 유휴 `fog_of_war_test.gd` **`inc_p95_ms=0.026` / `full_p95_ms=0.613` (`33/0`)**, `slot_store.gd` diff **0줄**, Forward+ Vulkan 재캡처 4종 육안 검수 완료.

## v0.6.0 Phase 4 아이템·스킬·소모품·상태이상·Save Schema v5 (2026-12-20 기준)

- **Save Schema v4 → v5 단일 승격 (`IMP-F032`, `IMP-F037`, `slot_store.gd`, `session.gd`, `world.gd`)**:
  - `slot_store.gd` `SCHEMA = 5`(`slot-v5-0/1.sav`), 기존 `slot-*.sav`·`slot-v2..4-*.sav` 원본 바이트 무손실 보존 및 v1~v4→v5 마이그레이션, `summary().state == "legacy"`는 `schema < 4` 전용 유지.
  - 신규 영속 필드: `waypoints`(지역별 활성 표석 ID), `fog_of_war`(지역당 448B), `inn_buff`(여관 버프 ID 엄격 `String`), `consumables`(소모품 6종·3단축슬롯, 기존 `potions` 동기화), `progression`(4슬롯 `Q/E/R/T`·15랭크 `migrate_v5`), `design 0..134`.
  - `world.gd:set_active_waypoints()`에서 복원된 활성 표석 각각에 `fog.reveal_circle(wp.pos, 24.0)` 연동(`IMP-F037`).
  - Phase 3 불변식 유지(`SEC-F011` 실내 서비스 격리, `DBG-F070` 엄격 타입 검증·단일 원자적 `changed.emit()`·`SAVE_FAILED` 롤백, `DBG-F067` 실내 전환 상태머신) 및 `DBG-F073`(`VillageLayout.BRIDGE_DECK_HALF_Z := 1.70` 공유 상수화) 적용.
- **상태이상·영약 (`game/data/status_effects.gd`, `enemy.gd`, `player.gd`)**: 공용 6종(`burn`, `chill`, `poison`, `stun` — 일반 `1.2s`/중간보스 `0.5s`/보스 `0.35s` 상한 및 정예/중간보스/필드보스 `3.0s` 면역 잠금, `shield`, `berserk`)과 영약 버프 3종(`elixir_atk`, `elixir_swift`, `elixir_guard`).
- **장비·고유효과·세트·소모품 (`item_catalog.json`, `loot_rules.gd`, `equipment.gd`, `potions.gd`, `potion_ko.tres`, `session_ko.tres`)**: 도안 90→**135종**(`0..89` 및 v0.2 `0..28` RNG 지문 보존, `90..134` `district_0..6` 지역 도안 및 `IMP-F027` `% 5` 제거), 고유효과 **12종** 상한 적용, 지역 4피스 세트 **6종**(`2pc`/`4pc`), 소모품 **6종**(3단축슬롯 `1~3`, 최대 20개 중첩).
- **스킬 21종·전투 슬롯 4칸 (`progression.gd`, `progression_ko.tres`, `combat_moves.gd`, `hero_projectile.gd`, `monster_attack.gd`, `project.godot`, `hud_settings.gd`)**: 공용 12 + 직업별 3×3 = **21스킬**(전부 1~5랭크), 전투 슬롯 4칸(`Q/E/R/T`, `skill_4=KEY_T`), 소모품 `use_item_2=KEY_2`·`use_item_3=KEY_3`(총 18 액션, `UI_ACTIONS` 8종, `_keep_shortcut_free()` 갱신). `monster_attack.gd:330`에서 반사(`thorns`) 처리를 위해 `hero.take_damage(power, owner_enemy)` 2인자 전달.
- **에셋·HUD·i18n**: Blender 5.2 신규 `item_090..134.glb` 및 `384×384` 아이콘 PNG **45종** 내보내기, 황동 SVG 문양 +23종(총 **79종 SVG**, `packaged_glyphs.gd` `checked_refs` 동기화). 하단 9칸 전투바(기본 2 + 스킬 4 + 소모품 3), 보호막 오버레이 게이지, 상태/영약 배지, 3탭 스킬 트리(`공용 기술`/`직업 기술`/`능력치 배분`, `Assign0..3`), `ItemSetInfo` 세트 효과 표시. UI 스크립트 내 하드코딩 한글 **0건**(`STRAY_KO_IN_UI=0`).
- **검수 중 UI 결함 시정**: Forward+ Vulkan 캡처(`v060_phase4_hud_combat.png`)에서 상태/영약 배지가 나타날 때 좌상단 `I/K/M/Esc` 버튼이 배지를 가리던 결함(`hud.gd:refresh()` `previous_statuses != next_statuses` 시 `_layout()` 호출 추가)과 `Space` 키 캡-회피 아이콘 겹침(`hud_art.gd` 키 캡 하단 오프셋 배치)을 시정하고, `tests/ui_030.gd:59` 모달 닫힘 가드 및 `tests/phase4_ui_input.gd` 배지·단축 버튼 비중첩 단언을 보강.
- **최종 검증 (2026-12-20)**:
  - 공식 `python scripts/build.py --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`**, 등록 QA **43종** + `benchmark_cancel.gd` = **총 44종 PASS**, `STRICT_HIT_COUNT=0`(`SCRIPT ERROR`/`ERROR:`/`WARNING:`/`FAIL` 0건), **`PACKED_GLYPHS windows 79 loaded, 0 failures`**, Windows 패키지 스모크 PASS (`<TEMP>` 삭제, `dist/` 무변경).
  - 주요 수치: `phase4_combat_test.gd` **`110/0`**, `tests/phase4_ui_input.gd` 헤드리스 **`47/0` (23 clicks)** / Forward+ Vulkan **`54/0` (23 clicks, `CAPTURE_RC=0`)**, `world_test.gd` **`210,770/0`**, `village_interiors.gd` **`343/0`**, `session_test.gd` **`1,536/0`**, `item_expansion_test.gd` **`1,694/0`**, `equipment_test.gd` **`1,087/0`**, `audit_regression_test.gd` **`103/0`**, `content_030_test.gd` **`459/0`**, `progression_test.gd` **`81/0`**, `potions_test.gd` **`67/0`**, `expansion_session_test.gd` **`115/0`**, `expansion_030_test.gd` **`61/0`**, `minimap_fow.gd` **`63/0`**, `area_map.gd` **`0 failures`**, `ui_030.gd` **`25/0`**, `WORKSHOP_UI` **`73/13/5/43/1,574 (0 failures)`**.
  - `FOG_BENCH`: 빌드 게이트 **`inc_median_ms=0.020 / inc_p95_ms=0.024 / full_median_ms=0.550 / full_p95_ms=0.578`**, 단독 유휴 **`inc_median_ms=0.024 / inc_p95_ms=0.033 / full_median_ms=0.692 / full_p95_ms=0.860`** (`33/0`).
  - Forward+ Vulkan 시각 캡처 4종(`v060_phase4_skills_ui.png`, `v060_phase4_items_sets.png`, `v060_phase4_consumables_ui.png`, `v060_phase4_hud_combat.png`) 육안 검수 완료. 상세 기록은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 8 참조.
- **감사 #11 시정 완료 (2026-12-20, `docs/audit/audit_report_11.md`)**: P0 Major 15건(`XPF-F013~F016`)·P1 Minor 11건(`IMP-F032` 완전 종결 포함) 전원 시정 및 추가 보정(`hud.gd` `ItemFilter` 192px SVG 폭 제한, `phase4_combat_test.gd` `await`/생존 `lance_hero`/`self.paused=false` 정리) 완료. 공식 `python scripts/build.py --target windows --output <TEMP> --test --smoke` **`BUILD_RC=0`**(로그 4,201줄 `STRICT_HIT_COUNT=0`, 등록 QA 43종 + `benchmark_cancel.gd` = **44/44 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures`**, Windows 패키지 스모크 PASS, `<TEMP>` 삭제·`dist/` 보존). 주요 수치: `PHASE4_COMBAT 196/0`, `PHASE4_UI_INPUT` 헤드리스 `116/0` / Forward+ Vulkan `--capture 123/0 (27 clicks)`, `WORKSHOP_UI 1,574/0` + `73/13/5/43/0`, `Item expansion 2,005/0`, `Audit regression 134/0`, `Quest book 227/0`, `world 210,770/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`. 단독 `--benchmark`: **`RC=0`, `assets_valid=True`**, 41개체 `p95_ms=15.901`(헤드리스). `FOG_BENCH`: 빌드 게이트 **`inc_p95=0.025ms / full_p95=0.587ms`**, 단독 유휴 **`inc_p95=0.051ms / full_p95=0.993ms` (`33/0`)**. Forward+ Vulkan 재캡처 4종(`CAPTURE_RC=0`, `123/0`) 육안 검수 통과. 상세 내역은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 8.1 참조.

## v0.6.0 Phase 5 다종 무리·웨이브·네임드 18종·보스 2페이즈 (2026-12-20 기준)

- **감사 #12(`audit_report_12.md`) 비차단 선행 정리 (Known Issues 4건 + Observations 2건)**: `IMP-F055`(`item_catalog.json` `106`/`112` `artifact` 교정 및 전수 단언), `IMP-F056`(`111`/`115`/`131` `effect_id` 정합 및 135도안 전수 단언), `DBG-F087`(`phase4_combat_test.gd` 실 방어형 `scarab` 대조군·적 `berserk` `1.25×`·필드 `atk_elixir` `SAVE_FAILED` 롤백), `DBG-F088`(`hud_art.gd:boss_rect(frame)` 신설·`hud.gd`/`guardian_poi.gd` `800×600` `cel∩boss==0`·`poi∩boss==0`), `IMP-F057`(갑옷 `99`/`122` 명칭·방어 계수 정합 및 `enemy.gd` 보호막 전량 흡수 `cue.emit("impact")`), `DBG-F089`(유료 치유사 `heal(..., false)`·`use_consumable` 인자 우선순위 통일·문서 수치 정정) 완료.
- **조우 데이터·시각·전투 (`encounters.gd`, `monster_model.gd`, `monster_attack.gd`, `enemy.gd`, `field_director.gd`, `session.gd`, `runtime_benchmark.gd`)**:
  - Save Schema v5(`game/scripts/slot_store.gd`) Phase 5 무변경 유지.
  - 정예 특성 **6종**(`fiery`/`frost`/`venom`/`aegis`/`frenzied`/`vanguard`), 네임드 필드 중급보스 **18종**(지역당 3종, 호위 `3~5`체, 왕관/오라, `0.50s` 기절 상한+`3.0s` 면역, `6×` 코인·확정 드롭·`+2` 흔적), 혼합 무리(공유 `pack_id` 어그로), 연속 습격 **2~3파**(`record_wave_clear()` 중복 차단·`SAVE_FAILED` 보류 재시도), 필드보스 호위 `1~2`체(`benchmark_mode=true` 시 억제해 41액터 보존).
  - 전 지역 **6보스 2페이즈**(`<=50% HP` 단일 전환, 보호막·광폭화·오라·시그니처 시퀀스), 일반 보조 패턴, 신규 예고 **4종**(`sweep` 회전 빔·`chain_chase` 추적 후 고정·`donut_ring` 내부 안전 고리·`summon_call` 소환), 빙결 시계 동기화 유지 및 회전 빔 `absf(spin_speed) <= 0.001` 투사체 분리 가드·`_safe_summon_pos()` 클램프 적용.
- **HUD·지도·POI (`hud_art.gd`, `hud.gd`, `guardian_poi.gd`, `area_map.gd`, `minimap.gd`, `main.gd`)**: 보스 2페이즈 배지/보호막 오버레이, 네임드 체력 바·지도 마커·범례·POI 화살표·미니맵 점, 위치 카드 웨이브 배지(`습격 X/Y파`) 및 라이브 보스/네임드 출현 시 `celebration` 배너 즉시 재배치(`1280×720 cel∩named_boss==0`) 적용. 모든 문구는 `monsters_ko.tres`/`expedition_ko.tres`/`hud_ko.tres` 외부화(`STRAY_KO_IN_UI=0`).
- **최종 검증 (2026-12-20)**:
  - 공식 `python scripts/build.py --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`**, **`STRICT_HIT_COUNT=0`**, 등록 QA **45종** + `benchmark_cancel.gd` = **46/46 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, Windows 패키지 스모크 PASS (`<TEMP>` 삭제, `dist/` 보존).
  - 주요 수치: `PHASE5_ENCOUNTERS 442/0`, `PHASE5_COMBAT_UI` 헤드리스 **`18/0`** / Forward+ Vulkan **`21/0`**, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0 (27 clicks)`, `Item expansion 2,188/0`, `ECOLOGY_TEST 2,124/0`, `MIXED_GROUPS 12/0`, `MONSTER_TEST failures=0`, `world 210,770/0`, `terrain queries 94,154/0`, `VILLAGE_INTERIORS 343/0`, `MINIMAP_FOW 63/0`, `Audit regression 134/0`, `BENCHMARK_CANCEL paused=true actors=41`.
  - `--benchmark` 단독: **`RC=0`, `assets_valid=True`**, `min_actors=41`, `max_actors=41`, `frames=284`, `median_ms=3.363`, `p95_ms=5.07`, `p99_ms=5.935`(헤드리스). `FOG_BENCH`: 빌드 게이트 **`inc_p95=0.025ms / full_p95=0.575ms`**, 단독 유휴 **`inc_p95=0.023ms / full_p95=0.565ms` (`33/0`)**.
  - Forward+ Vulkan 시각 캡처 3종(`v060_phase5_named_pack.png`, `v060_phase5_wave_ambush.png`, `v060_phase5_boss_phase2.png`) 재촬영 및 육안 검수 완료. 상세 기록은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 9 참조.
- **감사 #13 시정 완료 (2026-12-20, `docs/audit/audit_report_13.md`)**: P0 Major 6건(`XPF-F017~F019`: `SEC-F015`, `DBG-F090`, `IMP-F059`, `IMP-F058`, `DBG-F091`, `DBG-F092`)·P1 Minor 8건(`DBG-F093~095`, `IMP-F060~064`) 전원 시정 및 추가 보정(`player.gd:1045` `enemy.get("is_named") == true`, `field_director.gd:_prune_events()` 생존 보스 소환수 `bound_to_boss` 결속) 완료. 공식 `scripts/build.py --target windows --output <TEMP> --test --smoke` **`BUILD_RC=0`**, **`STRICT_HIT_COUNT=0`**, 등록 QA **45종** + `benchmark_cancel.gd` = **46/46 PASS**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`** (`<TEMP>` 삭제·`dist/` 보존). 주요 수치: `PHASE5_ENCOUNTERS 619/0`, `PHASE5_COMBAT_UI` 헤드리스 **`27/0`** / Vulkan **`30/0`**, `Arsenal 0 failures`, `PHASE4_COMBAT 203/0`, `PHASE4_UI_INPUT 129/0 (27 clicks)`, `Item expansion 2,188/0`, `world 210,770/0`, `VILLAGE_INTERIORS 343/0`, `Audit regression 134/0`, `BENCHMARK_CANCEL paused=true actors=41`. Forward+ Vulkan 재캡처 2종(`v060_phase5_named_pack.png`, `v060_phase5_boss_phase2.png`) 육안 검수 통과. 상세 내역은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 9.1 참조.

## v0.6.0 Phase 6 성능 최적화 · 패키징 강화 · 최종 릴리스 (2026-12-20 기준)

- **`DBG-F096` 종결**: `field_director.gd` `_spawn()` `if slot < 0:` 및 `_on_summon_requested()`에 빈 `pack_id` 고유 초기화를 추가해 호위 미출현 단독 필드보스(70~92%) 사망 직후 2페이즈 소환수가 즉시 정리되도록 보정(`phase5_encounters_test.gd` **`622/0`**).
- **`DBG-F054` 월드·에셋·빌드 최적화**: 바퀴형 필드 프롭 6종 `detail='field'` 재생성(`42,100 → 22,884 tris`, -45.6%), `_groves()` `banks` 8m 공간 해시·64m 셀 통합·지표 소품 그림자 OFF, `_place_glb_mesh()` 68m / `WalkableRidge` 76m 거리 컬링, 필드 `Painter` 32m 셀, `terrain.gd` `stamp()` 바이트 버퍼 직접 기록·`field_surface()` 차분 법선, `world.gd` `clustered_sites` 5m O(N) 공간 해시 적용. `R0..R5 world.build()` **`4,644.6~5,336.0ms → 1,376.4~1,825.7ms` (2.7~3.4× 단축)**, `MultiMeshInstance3D` **`3,963~5,104 → 1,342~1,722` (-66.1%)**, `MeshInstance3D` **`1,553~1,602 → 709~742` (-53.7%)**.
- **`DBG-F064` 사전 구움 지도 15종 (`game/assets/maps/`)**: `art/maps/bake_charts.gd`로 필드 6(`1024×896`)·마을 1(`768×604`)·실내 8(`512×448`) 무손실 PNG(`compress/mode=0`) 사전 구움 및 `area_map.gd` `use_prebaked` 로딩(런타임 CPU 베이크 폴백·`chart_id`/`FORMAT_L8` 방어 유지). 마을 `311.3→3.14ms`, 필드 `828.4~970.0→19.21~28.10ms`, 실내 8곳 합계 `1,358.5→12.80ms`.
- **`DBG-F036` 41액터 런타임 최적화 (`p95 ≤ 16.7ms` 달성)**: `SHADOW_ORTHOGONAL` 단일 캐스케이드(야외 `40m`/실내 `28m`), 비오클루딩 `village_prop_solid.gdshader`·`painted_solid.gdshader` Early-Z 분리, `world.gd` 변환·표석 캐시·무할당 `movement_speed_at()`·`hero` 유니폼 변경 감지, `monster_model.gd` 오라 참조 캐시, `enemy.gd` `max_slides=3`·정지/착지 `move_and_slide()` 스킵, `monster_attack.gd` `triangle()` 직접 `append()`, `main.gd`/`minimap.gd` `health_changed` 미니맵 분리 및 `_draw_sig` 가드.
- **`SEC-F007` 패키징 배제 및 `.pck` 확장 스모크**: `game/export_presets.cfg` Windows/Linux `exclude_filter="tests/*,.mcp/*,*.blend*"`, `scripts/build.py:smoke()` Python `GDPC` 엔트리 전수 파싱(`GDPC_AUDIT`, 금지 패턴 0건) 및 `tests/packaged_glyphs.gd` 원본 `hud_shell.gd` 정적 SVG 참조 추출(`.mcp/`·`tests/`·`*.blend*` 미혼입, 사전 구움 지도 15종 크기·로드, 핵심 GLB 4종 존재) 자동 검증(`SEC-F016`).
- **최종 검증 (`config/version="0.6.0"`, Save Schema v5 `slot_store.gd` 390줄 무변경)**:
  - 공식 `python scripts/build.py --target windows --output <TEMP> --test --smoke`: **`BUILD_RC=0`** (`336.98s`, 로그 `4,289`줄, `ERROR`/`SCRIPT ERROR`/`WARNING` **0건**), **46/46 QA PASS**, **`GDPC_AUDIT windows fmt=4 entries=1985 forbidden=0`**, **`PACKED_SHELL windows shell_len=10327 rx_hits=3 checked=28`**, **`PACKED_GLYPHS windows 79 loaded, 0 failures; isolated resource root`**, **`PACKED_ASSETS windows maps=15 blend_leaks=0 tests_leaks=0`**, Windows 마법사 생성·이어하기 스모크 PASS (`<TEMP>` 삭제, `dist/` 보존).
  - 공식 Windows 릴리스 120초 GPU 벤치마크([performance060-release.json](tasks/evidence/performance060-release.json)): `AMD Radeon 780M Graphics`, `1920×1080`, `forward_plus`, VSync OFF, `debug_build=false`, `editor_binary=false`, 지옥 3 · 화산 41액터, `warmup_s=30`, `sample_s=120`, `frames=12,933`, `median_ms=8.984`, **`p95_ms=15.452` (`≤ 16.7ms` 통과, v0.5.0 `18.410ms` 대비 -16.1%)**, `p99_ms=19.095` (-31.5%). *(감사 #15 프리-릴리스 폴리시 `DBG-F098` `grove.visibility_range_end=100.0` 반영 후 재측정)*
  - 단독 유휴 `fog_of_war_test.gd`: `33/0`, `inc_p95_ms=0.032 (<0.5ms)`, `full_p95_ms=0.787 (<2.0ms)`.
  - 감사 #15 프리-릴리스 폴리시(`IMP-F067`, `DBG-F098`, `DBG-F097`, `IMP-F066`, `SEC-F016`, `SEC-F017`, `DBG-F099`) 전수 완료. Forward+ Vulkan `R4` `(74,10)/(75,13)/(65,2)` 팝인 `100_in_vs_120 == 0 px`(구 `76.0` `17,963/9,870/13,949 px`), `MINIMAP_FOW 67/0`, `area_map.gd` 3종 픽셀 동치 `0 failure(s)`, `world_test.gd 210,869/0`. 상세 기록은 [tasks/volume_up_060.md](tasks/volume_up_060.md) Section 10.1 참조.

### 감사 #4 후속 검증

물약 블록이 빠진 30노선 저장을 거절한다. 결손 파일의 정상 체크섬과 높은 순번을 직접 확인한 뒤 직전 정상 세대의 물약 17병, 단축 슬롯 지정과 드롭 난수가 복구되는 것을 확인했다. 구형 24노선 두 표본도 정상 계승됐다. 공식 지옥 41개체 Windows 릴리스의 p95는 18.410ms로 16.7ms 기준에 미달해 성능은 HOLD다. [재현과 재측정](docs/audit/audit_4_remediation.md)

## 회복 물약과 선택 난이도

타이틀은 슬롯·직업·난이도를 확정한 후 메인에 전달한다. 촌장 화면의 `set_difficulty`는 실제 마을 이장 범위의 세션에 기록하며, 마차는 저장된 단계로 출발한다. `difficulty_rules.gd`의 배율과 지역 기본 레벨을 적 생성·처치 경험치·전리품 등급 산정에 공통으로 사용한다. 기존 24노선은 앞 24개에 그대로 두고 불지옥의 6개를 추가한다. 예전 엔딩 완료는 저장에서 이어받는다.

물약은 `potions.gd`에서 회복량·가격·용량·드롭 확률을 정한다. 필드 감독은 노선 바닥에 남은 물약을 병으로 표시하며 기존 거리 조건으로 습득을 요청한다. 장비와 물약의 용량은 각각 판단한다. 세션이 물약 수량을 저장한 뒤 실제 용사의 HP를 회복하고 재사용 시간을 관리한다. 가방과 단축키는 같은 소비 경로를 사용한다. 기존 사용자가 이미 1에 다른 동작을 지정했으면 물약 동작을 빈 숫자 키에 배치한다. [제품 기준](spec.md) · [화면 설계](designs.md)

| 확인한 경로 | 결과 |
| --- | --- |
| 다섯 난이도의 솔방울 숲 | 도토리쥐의 체력은 24→40→66→110→186, 피해는 4→6→8→11→16이었다. 같은 일반 처치 경험치는 6→15→30→60→120이었다. 같은 검 도안과 난수의 공격력은 12→14→15→27→35였다. |
| 타이틀·촌장·마차 | 실제 입력으로 다섯 단계를 저장하고 불지옥 숲에 입장했다. 귀환·이어하기 후 선택한 단계가 유지됐다. Windows Vulkan 800×600·글자 150%에서 타이틀 선택 버튼을 확인했다. |
| 물약 | 실제 전투 중 기본 키와 재지정 키, 가방에서 마시기, 마을·필드 상인의 구매와 거리 기반 드롭 습득을 확인했다. 물약 회귀 52개와 Windows Vulkan 실제 창 입력 검사 25개가 통과했다. |
| 이전 저장 | 24노선 기록과 기존 엔딩을 유지하면서 30노선으로 확장했다. 세션 검사 1,536개와 이전 저장 회귀 115개에서 실패가 없었다. |

최종 Windows 패키지는 등록 QA 38개, 41개체 벤치마크의 일시정지 취소, 패키지 내 문양 53개 검사 및 지옥으로 새 마법사를 만들어 재실행 후 같은 난이도로 이어하는 검사를 통과했다. ZIP SHA-256은 `5c1ef076ded60742f09b63ed375319d61b6f919471a93a29e933e7a1d22936f7`이다. 노말의 세 직업 첫 원정도 각각 검증했다. 신규 다섯 단계의 30개 노선 완주 밸런스는 미측정이다. [최종 빌드 로그](artifacts/difficulty-potions/final/build.log)

### 감사 #3 수정 후 상태

구버전 저장 계승, 안전지대 타격, 치명타 갱신, 만석 가방 거래 및 인계 문서 5건이 재검증을 통과했다. 같은 41개체 Windows 릴리스에서 프레임 간격 p95는 18.419ms에서 18.020ms로 측정돼 16.7ms 기준은 HOLD다. [항목별 수정 전후와 최종 패키지 검증](docs/audit/audit_3_remediation.md)

## 직업과 원정 생활 · 2026-12-05 개발본

`TitleScreen`에서 세 슬롯을 읽고 선택을 확정하면 `Session`이 해당 경로에 저장한다. 새 저장 형식은 4이며 기존 1~3 형식을 읽는다. 1번 슬롯의 구버전 용사는 직업을 선택한 뒤 장비·노선·기존 투자 점수와 수령 이력을 이어간다. 새 캐릭터의 시작 장비, 첫 숲 무기 보상, 첫 합성 판정은 같은 도안을 참조한다. 직업 적성은 원본 장비를 보존하며 실효 능력치와 장비 비교에 함께 반영된다. [설계 결정](DESIGN_DECISIONS.md)

의뢰 기록에는 고정 의뢰 수락 여부와 6개 지역의 반복 의뢰·진행량·전용 난수 상태가 들어간다. 필드 상인의 위치 후보·발견·매진은 원정 단위로 유지된다. 치유·감정·거래는 실제 서비스 위치에서 처리한다. 전설·신화의 옵션은 획득 시 결정하고 미감정품의 가방·비교·합성 결과·알림에는 공개용 요약을 쓴다.

- **세 직업 첫 원정**은 실제 이동·전투·메뉴 입력으로 검증했다. 각 직업이 신규 슬롯에서 의뢰를 받고 숲에서 9마리를 처치해 자기 무기를 합성했다. 전사와 마법사는 HP 35를 4코인, 궁수는 HP 50을 5코인에 치료받고 귀환했다. 세 캐릭터 모두 보상과 재화가 이어하기 후 복구됐다. 직업별 쉬움 숲 첫 원정까지의 기록이다. [입력 결과](art/review/expedition-ui/class-journeys.log)
- **필드 서비스**는 준비 슬롯에서 전투 중 지름길 차단, 지도 발견, 구매·판매, 감정 비용과 중복 치료 방지, 저장 실패 때 HP·재화 보존을 확인했다. 여섯 지역의 상인 위치 후보 18곳을 포함한 월드 검사를 통과했다. [서비스 입력](art/review/expedition-ui/field-services.log) · [월드 검사](art/review/expedition-ui/world-services.log)
- **메뉴 정렬**은 같은 준비 슬롯을 사용해 가방·상점·창고·이장 화면을 세 해상도와 100·125·150%에서 측정했다. 1280×720에서 카드 오른쪽 빈 폭은 50·83·111px에서 각각 0px가 됐다. Windows Vulkan에서 Tab으로 각 화면의 마지막 조작에 접근하는 검사를 포함해 1,177개 단언이 통과했다. [개편 전 측정](art/review/expedition-ui/layout-before.log) · [개편 후 측정](art/review/expedition-ui/layout-after.log) · [직업 선택 800×600·150%](art/review/expedition-ui/after/classes-800x600-150.png)
- **회귀·패키지**는 등록 스크립트 35개와 벤치마크 일시정지 취소 검사를 통과했다. Windows와 WSL Ubuntu에서 각각 최종 압축을 풀어 타이틀 대기, 새 마법사 생성, 프로세스 재시작 후 이어하기와 저장 체크섬을 확인했다. Windows ZIP SHA-256은 `0e6c9d21d3a70d9aba012908b9166aad52dfe7f97c0e82482270441b8333be4d`, Linux tar.gz는 `cbd12f600846ed6cd763a10926cc6c3930bf6aeb75d12407adeec2a9236b2387`이다. 버전 표기는 0.4.1인 로컬 개발 패키지다. 세 직업의 후반 24노선 플레이 밸런스와 Linux 데스크톱 화면 출력은 이번 판정 범위 밖이다.

## 메뉴 작업실 개편 · 2026-11-24 작업 기록

공통 프레임과 고정 아이콘 탐색은 `hud_shell.gd`, 장비/상품 그림 격자는 `hud_catalog.gd`, 선행 기술 노드는 `hud_skill_graph.gd`가 담당한다. `hud.gd`는 진입 이력과 화면별 선택·검색·스크롤을 소유하고 기존 command와 세션 거래를 계속 사용한다. 추가 문양52개는 자체 SVG이며 `art/ui_workshop/build_glyphs.py`로 재생성할 수 있다.

메뉴 중 전투 정지를 보전하고 검색 중 단축키 오작동을 막았다. 긴 도움말은 본문을 밀지 않고 한 줄 고정 영역에 표시한다. 상점의 미결정 능력치는 실제 도안 범위로, 이동 속도는 m/s로 표시한다. 실제 입력 검사의 준비 슬롯과 배포판0.3.0의 자연 원정 증거를 구분한다. [개편 계약·실패 재현·검증 기록](tasks/ui_workshop_refactor.md) · [디자인 규칙](design-system/garbage-hero/MASTER.md)

## 0.3.0 전체 확장

맵6×256×224m, 소지역30곳과 물길·감속·깊은물 통행 제약, 몬스터78종·40일반+1보스의 고밀도, 장비88도안·모델·그림과 실제 고유 효과를 연결했다. 인벤토리·스킬·상점·지도·마차·HUD를 작업실 양식과 전용 일러스트로 보강했다. 원본 v1/v2 저장을 보전하며 slot-v3의 두 세대로 진행을 이어간다. 완료 판정과 실제 입력·아트·성능·배포 증거는 전체 확장 기록에서 관리한다. [0.3.0 목표와 증거](tasks/expansion_030.md)

2026-11-24 KST, 구현 커밋 `d69eb6e`의 `v0.3.0` 공개 릴리즈를 완료했다. main과 태그의 Windows·Linux CI가 각각 통과했고 태그의 게시 작업도 성공했다. 공개된 두 패키지를 인증 없이 내려받아 해시를 대조하고 Windows·WSL Ubuntu에서 실행·저장 생성을 확인했다. 기준 Windows 배포판의 1080p·41체·120초 p95는14.729ms다. [릴리즈와 최종 검증](tasks/expansion_030.md#공개-릴리즈-최종-판정--2026-11-24-kst)

## 이전 작업본 · 0.2.0

처치·저장 거래에서 경험치를 확정하고 성장 화면(K)에서 능력치를 배분하고 기술을 습득·강화·배치한다. 장비 도안 29종, 일곱 부위, 다섯 무기군과 탄도 충돌, 18개 의뢰와 확장 상점이 연결됐다. 필드 여섯 곳의 경계는 각 128×112m이고 실제 탐방로는 지역·경로별 약 134~181m다. 아래 초기 제작 기록은 0.1.0 결과다. [현재 작업 기준과 검증](tasks/progression_fields.md) · [스킬 트리](docs/media/skill-tree.png) · [상점](docs/media/shop.png) · [장비 화면](docs/media/equipment.png)

2026-11-18. Windows에서 실행 가능한 Godot 프로젝트다. 시작 씬은 수레마을이며 마차로 숲에 들어간다. 기획 규칙은 데이터와 저장 세션이 담당하고, 전투·지형·모델·HUD는 실제 게임 씬에서 연결한다. [실행과 조작](README.md)

## 0.1.0 첫 원정 기록

마차 탑승, 두 갈래 숲길, 3대1 합성, 중간보스 두 번, 고목왕, 귀환 표석, 사막 도착을 새 슬롯에서 키보드·마우스 입력으로 확인했다. 3회 기준 96~125초였으며 이 값은 경로와 적의 위치를 참조해 조작한 자동 플레이 시간이다. 쉬움 일반 적의 감지 거리를 이후에 조정했다. 사람의 초회 소요 시간은 별도 측정 대상이다. [첫 원정 입력 기록](tasks/first_expedition_results.md)

| 기능 | 확인한 범위 |
| --- | --- |
| 기동 | Godot MCP로 시작 씬 생성·스크립트 연결·실행·화면 캡처·종료. 캐시와 MCP 파일을 제외한 복사본을 Godot 4.7.2에서 새로 임포트하고 120프레임 기동했다. 한글 기본 글꼴은 런타임에 설정해 최초 임포트의 글꼴 로딩 오류를 해소했다. |
| 지형과 시설 | 수레마을과 여섯 필드, 필드당 일반 몬스터 후보 40곳, 두 갈래 길과 능선·다리를 구현했다. 충돌 및 서비스 접근 검사 1,814건을 통과했고 실제 플레이어 물리 입력으로 숲의 양쪽 길을 왕복해 40개 경유 지점을 통과했다. |
| 저장·전리품 | 단일 슬롯 2세대 저장과 손상 복구, 동시 실행 쓰기 잠금, 합성 연쇄·장비 보호·창고·상점·의뢰를 검증했다. 세션 검사 1,176건을 통과했다. 한 번의 회오리에서 두 몬스터가 쓰러진 사이 저장 실패가 반복돼도 두 처치가 순서대로 한 번씩 반영됐다. |
| 전투·표현 | 30·60·120 렌더 FPS에서 타격 수와 무적 구간을 검증했다. 주인공 클립 11개와 숲 7종의 클립 49개를 GLB로 이관했다. 8방향 자세·기본 공격·기술 키프레임을 실제 게임 카메라에서 촬영했다. [Blender 원본과 제작 검증](art/blender/README.md) · [공격 자세](art/review/hero_combat.png) |
| 난이도 | 네 난이도와 24노선, 보스 첫 처치 해금과 엔딩 이후 반복을 세션 검사에서 확인했다. 일반 이상에서는 방어·근접형과 원거리·지원형이 가까이 등장하며 여섯 필드에서 배치한 12쌍의 종과 거리를 검증했다. |
| 화면·소리 | 한국어 HUD, 인벤토리, 거래·노선표, 키 재지정·큰 글자·흔들림·섬광 설정을 연결했다. 로컬 생성한 검풍·금속 타격·등장 종·습득음 4개를 동작 신호에 연결했다. WAV는 44.1kHz 스테레오이며 효과 시작점과 감쇠 길이를 조정했다. |

검증 도구는 `game/tests/`와 프로젝트 루트의 `tests/`에 있다. 전체 입력 원정은 임시 슬롯을 사용한다. 고밀도 성능 측정은 전투 인원과 장면을 고정하는 별도 시나리오다. [성능 기록](tasks/performance_results.md)

쉬움 캠페인에서는 한 슬롯으로 숲·사막·묘지·늪·설산·화산의 보스 6체를 차례로 처치하고 마을 마차로 일반 숲에 들어갔다. 여섯 지역의 45종을 실제 씬에서 관찰했다. 이 회차의 설산에서는 자동 입력이 여러 차례 사망했다. 입력 전략과 사람이 체감하는 난이도는 별도로 평가한다. [캠페인 입력 검증](tasks/campaign_input_results.md)

획득한 슬롯을 이어서 일반 숲·사막·묘지까지 총 **9/24노선**의 보스를 실제 입력으로 처치했다. 일반 늪은 첫 시도 후 회피·기술 거리 전략을 바꿔 재도전했으며 12분의 게임 시간 동안 43회 사망했다. 보스 체력은 846 중 23까지 내려갔다. 일반 늪을 포함한 나머지 15개 노선의 입력 완주와 사람 기준 밸런스는 미확인이다. 쉬움 감지 거리 조정 후 별도 새 슬롯에서는 사망 1회, 사막 도착 96.20초였다. [저장과 입력 로그](tasks/evidence/campaign-20261118.zip)

고목왕과의 전투는 검수용 배치에서 1280×720, 30fps로 8.7초간 녹화했다. 실제 피해·공격 예고·모션·HUD·음향이 들어 있으며, 촬영 시 시작 위치와 해금 상태를 지정했다. [전투 영상](art/review/forest_combat.mp4) · [촬영 조건](art/review/forest_combat.md)

지도는 M으로 열고 M 또는 Esc로 닫는다. 실제 길·건물·현재 위치·시설과 보스 방향을 표시한다. 1280×720에서 지도 중 이동·기술 정지, 재개, 150% 글자를 검사했다. 실제 창의 가방·거래·노선표는 800×600에서도 조작을 확인했다. [지도 검사](tests/area_map.gd) · [마을 지도](art/review/map_town.png)

Radeon 780M의 1080p 불지옥 25체 전투에서 예고선 메시 생성을 수정한 후 120초 기준 중앙값 13.410ms, p95 20.938ms를 측정했다. 목표는 p95 16.7ms다. 오디오 재생 중 창을 닫을 때 남던 WAV 참조는 종료 처리 수정 후 별도 검사를 통과했다. [부하 조건과 남은 성능 차이](tasks/performance_results.md)

## 모듈 간 계약 · 0.4.1 개발본

- 메인 씬은 타이틀에서 슬롯·직업·난이도를 확정한 후 세션, 월드, 플레이어, 필드 감독, HUD를 연결한다. 지역은 마을 −1과 필드 0~5, 난이도는 0~4다. `SlotStore.profile_path(base, index)`에서 1번은 저장 루트, 2·3번은 각각 그 아래 `profile-2`, `profile-3`이다. 1번에서 발견된 형식 1~3은 첫 이어하기에서 직업을 정하고 형식 4로 계승한다. [저장·복구 규칙](spec.md#5-상태와-저장-계약)
- 세션 진입점은 `start_slot(folder = "user://save", mode = "auto", job = "warrior", expected_seq = -1, initial_difficulty = 0) -> bool`이다. 타이틀은 빈 슬롯에 `new`, 저장된 슬롯에 `continue`, 덮어쓰기 확인을 받은 슬롯에 대상 저장 순번을 지정해 `replace`를 전달한다. 새 직업의 시작 무기·갑옷 도안 ID는 전사 0·11, 마법사 8·88, 궁수 7·89다. 구형 장비는 기존 도안과 실물을 보존하며 감정 완료로 읽는다.
- `world_state(region, difficulty)`와 `can_travel(region, difficulty)`는 노선 상태와 출발 가능 여부를 돌려준다. `record_kill(region, difficulty, kind, spawn_id, pos, context = {})`에서 종류는 `normal`, `mini`, `boss`다. `tick_rest(region, difficulty, seconds)`, `pickup(item_id)`, `open_cache(region, difficulty, key, pos)`, `discover(region: int, difficulty: int, landmark: String) -> bool`은 세션에 결과를 반영한다. 세션은 변경 시 `changed`, 안내 시 `notice(message)`를 보낸다.
- `ui_state()`에는 `equipped`(현재 무기), `equipment`(7개 부위), `stats`(전투 능력치·고유 효과), `progression`(직업·성장·기술), `field_merchant`, `offers`, `difficulty_selected`, `potion`, 30노선의 `cleared` 등이 있다. `quests`는 공통 6개와 지역별 3개씩의 고정 의뢰 24개, 지역별 현재 반복 의뢰 6개로 총 30행이다. 고정 ID는 0~23이다. 반복 의뢰를 수령하면 해당 지역에 새 ID가 발급되므로 `accept_quest`, `claim`에는 선택한 행의 `id`를 `quest` 값으로 전달한다.
- 플레이어는 `configure_build(gear: Dictionary, stats: Dictionary, progression: Dictionary, equipment: Dictionary) -> void`로 현재 무기·합산 능력치·성장 정보·7부위 장비를 함께 받는다. `take_damage(amount: int) -> bool`, `died`, `health_changed(current, maximum)`, `cue(kind)`를 제공한다. 몬스터의 `setup(area, rank, category, variant, id)`와 `take_hit(amount, pull = Vector3.ZERO, incoming = Vector3.ZERO) -> int`는 지역별 일반 10종, 중간보스 2종, 필드보스 1종에 공통이다. 정예는 `is_elite` 메타데이터로 표시한다. 여섯 지역의 78종이 리깅 GLB를 사용한다.
- 월드는 `build(area: int, merchant_site = 0)`, `entry_point()`, `spawn_points()`, `boss_point()`, `constrain_motion(origin, displacement, radius)`를 제공한다. `service_points()`는 시설별 월드 좌표를, `service_near(pos)`는 수평 거리로 반경 안에서 가장 가까운 시설 키를 돌려준다. 범위 밖은 빈 문자열이다. 아래 표의 반경은 미터 단위다.

| 장소 | 시설 키와 상호작용 반경 | 지도·거래 조건 |
| --- | --- | --- |
| 마을 | `coach` 2.05, `elder` 2.35, `shop` 2.05, `chest` 1.85, `traveler` 1.95 | 이동상인은 방문 중에 지도와 상호작용에 나타난다. 이장은 의뢰 수락·수령, 상설 상인은 구매·판매·감정을 담당한다. |
| 필드 | `return` 2.5, `healer` 2.5, `field_merchant` 2.5 | 고정 치유사는 지도에 표시된다. 원정 상인은 8m 안에서 발견하면 지도에 표시된다. 치유와 상인 거래·감정은 필드에 위협이 있으면 차단한다. |
| 필드 보물상자 | `cache_near(pos)`가 상자 중심 2.2m 이내의 상자 ID를 반환 | 메인은 주변 시설이 없고 해당 주기에 미개봉인 상자에 `cache` 상호작용을 표시한다. |

- HUD는 `refresh(data)`, `open_panel(kind, remember_parent = true)`, `close_panel()`, `panel_open()`, `toast(message)`와 `command(action, args)`, `panel_changed(opened)`, `panel_switched(kind)` 신호를 사용한다. `act(action: String, args: Dictionary = {}) -> bool`로 장착·잠금·보관·인출·판매·습득·감정에는 `id`, 합성에는 `ids`, 자동 모드에는 `enabled`, 구매에는 `vendor`와 `design`을 전달한다. 치료는 `heal`이다. 능력치·기술은 `allocate_stat`의 `stat`, `learn_skill`의 `skill`, `equip_skill`의 `slot`·`skill`로 바꾼다. 마차 HUD의 `travel`은 메인이 근접 조건을 검사한 뒤 세션의 `depart`에 `region`·`difficulty`를 전달한다.

Blender 제작 원본은 `art/blender/`, 런타임 모델은 `game/assets/models/` 아래에 있다.

쉬움 숲에 출발한 세션으로 물레방앗간에 도달했을 때의 호출과, 같은 세션의 장비를 플레이어에 적용하는 예제다. 실제 탐방에서는 메인이 `world.landmark_near(player.global_position)`에서 받은 유효 ID를 사용한다.

```gdscript
func record_forest_mill(session) -> bool:
	return session.discover(0, 0, "0:mill")

func refresh_hero_build(session, hero) -> void:
	var state: Dictionary = session.ui_state()
	hero.configure_build(state.equipped, state.stats, state.progression, state.equipment)
```

## 지도·저장·전투 검증 이력

지역 지도는 지면 제작에 사용한 길 마스크와 실제 서비스 좌표를 표시한다. M을 눌러 보고 닫을 때까지 전투와 시간이 멈춘다.

저장 경합 수정 범위는 같은 로컬 저장 폴더를 두 게임 창이 함께 여는 상황이다. 첫 창은 종료할 때까지 쓰기 권한을 유지하고, 뒤에 연 창은 슬롯을 읽거나 변경하기 전에 안내와 재시도를 제공한다. 별도 폴더의 동시 실행, 첫 창의 계속 저장, 정상 종료와 강제 종료 뒤 재진입을 각각 두 프로세스로 확인한다.

세션의 확률·거래·저장 경계, 물리 판정과 보스 주기, 24노선의 진행을 검증하고 Godot MCP로 실제 창의 이동·메뉴·전투를 확인한다. 실행한 범위와 남은 품질 검증은 이 기록에 갱신한다.

### 2026-11-18 몬스터와 예고 판정 기록

첫 숲 원정에서 여러 무리가 동시에 합류한 플레이 기록을 받아 일반 몬스터의 추격 거리를 조정했다. 쉬움 숲에서 솔가시벌은 6.6m, 나머지는 6m 이내에서 추격한다. 일반 난이도 9m, 어려움·불지옥 12.1m, 보스 19m 경계 전후의 추격·복귀·대기를 자동 검증했다.

종별 이름과 수치는 `game/data/monsters_ko.tres`, `game/data/monsters.gd`에 있다. 숲 7종은 Blender 리그와 종별 7개 클립을 사용한다. 당시 나머지 38종은 `monster_model.gd`에서 종별 실루엣을 만들고 다리·꼬리·날개를 움직였다. 0.4.1의 전체 78종은 위 모듈 계약의 리깅 GLB를 사용한다. 사냥·예고·판정·회복은 `enemy.gd`의 물리 시계가 구동한다. `monster_attack.gd`는 같은 길이·폭·부채꼴 각도로 위험 표시와 피해 범위를 계산하고, 월드의 `ground_at`으로 능선·교량에 표시와 발사체를 맞춘다.

2026-11-18 Godot 4.7.2에서 `godot --headless --path game --script res://tests/enemy_test.gd`를 검증했다. 전체 45종·불지옥 공격 행동 61개, 숲 7종의 클립 49개, 중복 사망 차단, 안전지대, 방어 방향, 보스의 갈퀴 저항, 분열, 바퀴 예고와 뿌리 고리의 안전 틈을 확인했다. 숲 능선의 0.674m 상승 구간에서 표시 정점과 목표 높이의 최대 차이는 0.004m였고, 다리 양쪽 진입로와 상판을 지나는 별도 직선도 통과했다. 같은 능선에서 사슴의 돌진 차선과 고목왕의 뿌리 고리를 Compatibility 렌더러로 촬영해 메시와 예고의 배치를 함께 확인했다. [숲 보스 예고 검수 화면](art/review/forest_telegraphs.png) 자동 검증의 패턴 수는 도감·판정 단위의 결과이며 실제 플레이의 난이도와 회피 성공률은 별도 플레이 평가 대상이다.
