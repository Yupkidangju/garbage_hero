# 설계 결정

## 2026-12-05 · 직업·원정 생활

- 슬롯 1은 이전 저장 경로와 잠금을 이어 쓰고 슬롯 2·3은 별도 디렉터리를 사용한다. 타이틀 조회와 캐릭터 생성은 별도 동작이다. 계승·교체는 슬롯을 잠근 뒤 두 세대 저장에서 새 세대를 검증한다.
- 장비를 획득할 때 옵션을 한 번 추첨한다. 직업·갑옷 보정은 착용 시 파생 능력치로 계산하고, 감정은 이미 생성된 옵션을 공개하는 거래다. 비교창과 전투가 이 계산을 공유한다.
- 고정 의뢰는 기존 ID와 일회성 실적을 유지한다. 반복 의뢰에는 지역·세대별 식별자를 주고 수락 이후의 플레이만 집계한다. NPC 출현과 의뢰 선정은 기존 전리품·합성 난수를 소비하지 않는다.
- HP·MP 회복은 원정의 물리 시간에서 계산한다. 치유와 감정 요청은 실제 플레이어 위치에서 NPC와 대화 가능한지 다시 확인한다. 세션이 비용 저장에 성공한 뒤 HP를 회복시킨다.

근거는 v0.4.1 구현, 승인된 직업·회복·의뢰·감정 설계와 직접 입력 검사다. [제품 기준](spec.md) · [구현 기록](IMPLEMENTATION_SUMMARY.md)

## 2026-12-19 · v0.6.0 Phase 1 필드 확장 및 감사 #5 시정 결정

- **Schema v4 유지 및 웨이포인트 원정 단위 운영**: Phase 1~3에서는 Save Schema v4(`slot-v4`)와 기존 소지역 `0..4`/랜드마크·보물함 ID를 보존하고, 웨이포인트 활성 상태는 원정 단위 메모리(`wp_entry` 기본 활성)로 운영한다. 영구 저장과 `set_active_waypoints()` 복원은 Phase 4 Schema v5에서 단일 승격한다.
- **수계 모델 단일 원천**: 강은 이중 사인 해석 사행 곡선(`river_center_x`/`river_half_width`)을 공유하고, 작은 개울(`stream`)은 생성 시 Catmull-Rom 3m 간격으로 조밀 리샘플링해 렌더 리본·`_surface_analytic`·`_stream_bounds`·지도가 동일 폴리라인을 참조한다. 1m 정적 공간 LUT(`_near_water`, `_deep_prefix`)는 모든 횡단 `Rect2.grow(1.5)`와 `dz ∈ [-3, 3]` 강 드리프트 마진을 보수적으로 포함한다.
- **웨이포인트·횡단 평탄화 (`IMP-F023`, `DBG-F051`)**: 원 사양대로 `Layout.waypoint_positions(region)` 18곳(`smoothstep(5.5, 16.5, dist)`)과 `Layout.crossing_specs(region)` 24곳 외곽을 모두 `h = 0.0` 평탄화해 표석·링·교량·여울의 수평 정합성을 유지한다. 교량(`bridge`)만 램프를 생성하고 여울(`ford`)은 평탄 수변(`0.7x`)으로 처리한다.
- **주도로 비침수 (`IMP-F029` 선택지 A)**: 전 지역 tier 0 주도로는 비-강 수면과 겹치지 않으며 `1.0x` 통행 속도와 시각 연속성을 유지한다. Region 3 `3:temple_marsh`는 `Vector2(172, -184)`로 이동해 `route 5`와 41m 이상 이격한다.
- **외곽 소지역 임시 드롭 브리지 (`IMP-F027`)**: Phase 4 신규 45도안 추가 전까지 `district_5`/`district_6`은 `index % 5`(`district_0`/`district_1`) 도안 풀에 임시 집중 매핑하고 40/60 비율을 유지한다.
- **웨이포인트 이동 단일 실행 경계 (`SEC-F006`, `DBG-F044`)**: `main.gd:_command("waypoint_travel")`은 UI 열기 가드와 독립적으로 입력 타입(`String`), 생존(`hp > 0`), `session.service_at("waypoint")`, 비-자기표석, 활성 여부를 모두 강제하며 이동 시 진행 중 액션/VFX를 중단하고 `_update_service()`를 즉시 실행한다.

근거는 [v0.6.0 기획서](tasks/volume_up_060.md) 및 [감사 보고서 5](docs/audit/audit_report_5.md) 시정 기록이다.

## 2026-12-19 · v0.6.0 Phase 1 Re-audit #1 통과 및 Phase 2 지도·미니맵·탐험 안개 설계 결정

- **CPU 베이크 고해상도 카르토그래피 (`1024×896`)**: `SubViewport` GPU 의존을 피해 Vulkan과 헤드리스 CI에서 동일하게 동작하도록 `AreaMap.chart_texture()`를 `Image` CPU 베이크로 구현하고 `CornerMinimap`이 동일 캐시 텍스처를 공유한다(필드 `1024×896`, 마을 `768×604`).
- **지도 클릭 웨이포인트 이동 보안 경계 분리 (`map_waypoint_travel`)**: 기존 `"waypoint_travel"`(`SEC-F006` 표석 근접 계약 `session.service_at("waypoint")`)은 그대로 보존한다. 지도에서 활성 표석을 클릭해 이동하는 동작은 별도 `"map_waypoint_travel"` 명령으로 분리해 `region >= 0`, `player.hp > 0`, `hud.active == "map"`, `session.can_map_travel()`(활성 노선 일치·비전투·`combat_lock <= 0.0`), 활성 허용 목록, 비-자기표석 확인 후 `player.interrupt_action()`·도착 FoW 개방·`_update_service()`를 실행한다.
- **탐험 안개(FoW) 비트셋 및 Schema v4 보존**: `game/scripts/world/fog_of_war.gd`는 `64×56` 1비트 `PackedByteArray`(지역당 `448`바이트, 셀 `8.0m`, 시야 반경 `34.0m`)로 관리한다. Phase 2~3에서는 동일 슬롯 실행 세션 내 지역별 메모리(`_session_fog`: 귀환·사망·난이도 변경 시 보존, 타이틀 복귀·슬롯 전환·재시작 시 초기화; 원정 단위 초기화되는 활성 웨이포인트와 구분)로 유지해 Save Schema v4를 보존하며, Phase 4 Schema v5 승격 시 `world.fog_bytes()` / `world.set_fog_bytes()`를 그대로 연결한다.
- **비차단 실시간 코너 미니맵 (`KEY_N`)**: `game/scripts/minimap.gd`는 `MOUSE_FILTER_IGNORE`로 전투 클릭을 방해하지 않으며 우상단 위치 패널 바로 아래에 도킹된다. 단축키 `minimap`(`KEY_N`, `interface.cfg` 재지정 가능)과 설정 화면의 `show_minimap` 토글을 제공한다.

근거는 [감사 보고서 6](docs/audit/audit_report_6.md) (`PASS`, Known Issues `DBG-F055`·`DBG-F056`) 및 [v0.6.0 기획서](tasks/volume_up_060.md) Phase 2 기준이다.

## 2026-12-19 · v0.6.0 Phase 3 마을 `96×80m` 확장 · 실내 8곳 · 여관 설계 결정

- **단일 원천 마을 레이아웃 (`village_layout.gd`)**: 야외 `96×80m` 경계, 6개 구역, 동쪽 개울·교량 2개, 야외 `coach`/`traveler`, 건물 출입구 8곳과 실내 8곳 치수·문 복귀 좌표를 `village_layout.gd` 한 곳에서 관리해 `terrain.gd`, `village.gd`, `village_interior.gd`, `world.gd`, `area_map.gd`가 동일 좌표를 참조한다.
- **실내 컷어웨이·카메라·조명 분리 (`village_interior.gd`, `player.gd`, `main.gd`)**: 실내 8곳은 카메라 쪽(`+Z`) 벽을 `0.32m` 컷어웨이(`occluding=false`) 처리하고, 실내 진입 시 전용 직교 카메라 크기(`15.0 → 11.2`)와 따뜻한 난로/벽 조명(`OmniLight3D`)으로 전환하며, 문 복귀 좌표(`_town_return_pos`)를 보존한다.
- **여관 버프 세션 메모리 유지 및 Save Schema v4 보존**: `slot_store.gd`(Schema v4)를 변경하지 않기 위해 Phase 3에서 활성 여관 버프(`_inn_buff`: `stamina`/`focus`/`breeze`, 상호 배타)는 런타임 세션 메모리에만 유지하고 필드 귀환·사망·슬롯 전환·타이틀 복귀 시 해제한다. 영구 저장은 Phase 4 Schema v5에서 통합한다.
- **차트 캐시 키 분리 (`DBG-F064` Phase 3)**: `AreaMap._charts` 키에 `chart_id`(`"town"`, `"interior:<id>"`)를 포함하고 `FORMAT_L8` 변환 가드를 적용해 동일 크기 실내 간 캐시 충돌을 원천 차단한다.

근거는 [감사 보고서 8](docs/audit/audit_report_8.md) (`PASS`, Phase 3 진입 승인) 및 [v0.6.0 기획서](tasks/volume_up_060.md) Section 7 기준이다.

## 2026-12-20 · v0.6.0 Phase 4 아이템·스킬·상태이상 및 Save Schema v5 단일 승격 결정

- **Save Schema v4 → v5 단일 승격 (`slot-v5-0/1.sav`)**: `slot_store.gd`의 `SCHEMA`를 `4`에서 `5`로 한 번에 올린다. 구 `slot-*.sav`·`slot-v2..4-*.sav` 파일 바이트는 디스크에 그대로 보존하고, `summary().state`는 `schema < 4`일 때만 `"legacy"`(직업 선택)를 반환해 v4 세이브가 `"continue"`에서 직업 재선택 없이 무손실 자동 이관되도록 한다.
- **소모품 단일 원천 이중 호환(`potions` + `consumables`)**: `data.potions`(`count`, `assigned`, `rng`)를 `hp_potion`의 권위 저장소로 유지하고 `data.consumables`(`counts` 5종 + 3칸 `slots`)에 나머지 소모품 5종과 단축 슬롯 배열을 저장한다. `potions.assigned == consumables.slots.has("hp_potion")` 불변식을 모든 변이에서 동기화해 레거시 테스트(`potions_test.gd`)와 엄격 v5 검증을 동시에 만족시킨다.
- **탐험 안개(FoW)·표석·여관 버프 영속화**: `fog_of_war`는 매 프레임 디스크 기록을 피하고 표석 활성·보물함·랜드마크 발견·귀환·타이틀·종료 등 이벤트 시점에만 `session.save_fog()`로 기록해 `FOG_BENCH` 유휴 성능(`<0.5ms`/`<2.0ms`)을 보존한다. `world.set_active_waypoints()`는 복원된 활성 표석 반경 `24m` FoW를 함께 개방한다(`IMP-F037`). `inn_buff`는 마을 저장/재접속 동안 유지되며 필드 귀환·사망·슬롯 교체 시 해제된다.
- **고유효과 12종 캡 · 지역 세트 6종 · 21스킬 4슬롯**: 기존 `0..89` 도안을 불변 유지해 v0.2 RNG 지문(`1d4d3a60...`)을 보존하고, `90..134` 45도안을 6지역 `district_0..6`에 배치해 `IMP-F027` 임시 `% 5` 브리지를 제거한다. 고유효과 캡(`pierce 3`, `lifesteal 0.12`, `area 0.35`, `burn/chill/poison 0.45`, `stun 0.25`, `cdr 0.30`, `mana_on_hit 4`, `thorns 0.35`, `boss_damage 0.30`, `crit_damage 0.45`)과 정예/보스 기절 상한·3초 면역으로 밸런스 붕괴와 무한 기절을 방지한다.
- **교량 상판 폭 상수 단일화 (`DBG-F073`)**: `VillageLayout.BRIDGE_DECK_HALF_Z := 1.70`을 신설해 `bridge_height_at()`와 `village.gd:village_bridge()` 물리 상판 폭을 1:1 일치시킨다.

근거는 [감사 보고서 10](docs/audit/audit_report_10.md) (`PASS`, Phase 4 진입 승인) 및 [v0.6.0 기획서](tasks/volume_up_060.md) Section 8 기준이다.

## 2026-12-20 · v0.6.0 Phase 5 다종 무리·웨이브·네임드 18종·보스 2페이즈 및 감사 #12 정리 결정

- **Save Schema v5 무변경 유지 (`slot_store.gd` 0줄 diff)**: 웨이브 완주(`"wave:" + wave_id`)와 네임드·보스 호위 처치(`spawn_id`)는 기존 `normal_receipts`/`normal_runs` 영수증 경계로 중복 지급을 원천 차단하며, 진행 중인 이벤트 상태(웨이브/네임드/호위)는 원정 단위 런타임 메모리로 관리한다.
- **순수 데이터 모듈(`game/data/encounters.gd`) 분리 및 생태계 보존**: 출현률·전역 쿨다운·안전 배제 거리·정예 특성 6종·네임드 18종을 `encounters.gd`에 분리하고 `field_director.gd`가 전용 `encounter_rng`(전리품 RNG 미소모)로 오케스트레이션한다. 혼합 무리는 `slots 0,1`/`7,8`(`PARTNERS`)과 `enemies.size() == Book.normal_cap(difficulty)`를 침범하지 않고 `Book.population(region, district)` 안에서만 구성한다.
- **벤치마크 결정론 격리 (`benchmark_mode`)**: `runtime_benchmark.gd`는 `director.benchmark_mode = true`를 설정해 랜덤 웨이브/네임드/호위/소환을 비활성화하고 기존 41액터(`40 일반 + 1 보스`) 측정 조건을 유지한다.
- **적 보호막 전량 흡수 및 치유사 계약 (`IMP-F057`, `DBG-F089`)**: 보호막 전량 흡수 시 비우회 타격은 `cue.emit("impact")`를 발행하고 `0`을 반환해 보호막 파괴 전 `lifesteal`/`mana_on_hit`/상태이상 누출을 막는다. 유료 야영지 치유사는 `hero.heal(hero.max_hp, false)`로 중독과 무관하게 전회복한다.

근거는 [감사 보고서 12](docs/audit/audit_report_12.md) (`PASS`, Phase 5 진입 승인) 및 [v0.6.0 기획서](tasks/volume_up_060.md) Section 9 기준이다.

## 2026-12-20 · v0.6.0 Phase 6 성능 최적화 · 사전 구움 지도 · 패키징 방어 결정

- **단독 보스 `pack_id` 보장 (`DBG-F096`)**: 호위 미출현 단독 필드보스(70~92%)에도 `_spawn()` `if slot < 0:` 및 `_on_summon_requested()`에서 고유 `pack_id`를 즉시 부여해 보스 사망 직후 2페이즈 소환수가 `_free_pack_summons()`로 즉시 정리되도록 한다.
- **사전 구움 지도 PNG 15종 + 런타임 폴백 (`DBG-F064`)**: `art/maps/bake_charts.gd`로 필드 6·마을 1·실내 8 무손실 PNG(`game/assets/maps/`, `compress/mode=0`)를 사전 구워 콜드 오픈 지연을 40~106× 단축하고, 커스텀 `bounds`/`chart_id` 및 테스트 픽스처는 기존 `bake_chart_image()` CPU 베이크 폴백과 `FORMAT_L8` 방어 가드를 유지한다.
- **직교 단일 그림자 캐스케이드 · Early-Z 분리 (`DBG-F036`, `DBG-F054`)**: 플레이어 카메라가 `PROJECTION_ORTHOGONAL`이므로 `DirectionalLight3D`를 `SHADOW_ORTHOGONAL`(야외 `40m`/실내 `28m`)로 전환하고, 오클루딩이 불필요한 지형/프롭 메시에서 `discard`가 없는 전용 셰이더(`painted_solid.gdshader`, `village_prop_solid.gdshader`)를 분리해 Early-Z와 GPU 프레임 예산을 확보한다.
- **물리·빌드·배칭 최적화 (`DBG-F054`, `DBG-F036`, `DBG-F097`, `DBG-F098`)**: 바퀴형 필드 프롭 6종만 `detail='field'`로 폴리곤을 45.6% 절감하고(마을 마차 `'high'` 보존), MultiMesh 셀을 `64m`(대형 프롭 팝인 보정 `visibility_range_end=100.0`, `margin=8.0`), 필드 `Painter` 셀을 `32m`, `terrain.gd:stamp()`를 `PackedByteArray` 직접 기록으로, `clustered_sites`/`banks`를 공간 해시 O(N)으로 최적화한다. 적은 `max_slides=3`, 무할당 `movement_speed_at()`, 정지·착지 시 `move_and_slide()` 스킵을 적용하고, `minimap.gd` `_draw_sig`에 무할당 `wp_active_mask`/`cache_open_mask` 비트마스크·`text_scale`·단축키를 포함해 정지 상태 변화 시 즉시 재그리기를 보장한다.
- **패키징 심층 방어 (`SEC-F007`, `SEC-F016`) 및 비차단 관찰 처리**: `export_presets.cfg` Windows/Linux 프리셋에 `*.blend*` 배제 필터를 적용하고, `scripts/build.py:smoke()` Python `GDPC` 엔트리 전수 파싱(`GDPC_AUDIT`, 금지 패턴 0건)과 `tests/packaged_glyphs.gd` 원본 `hud_shell.gd` 정적 SVG 참조 단언(`.godot/imported` 스캔·지도 15종·핵심 GLB·누출 0건)으로 False-Green 사각지대를 제거한다. `IMP-F065`(`boss > named_boss` 우선순위)는 현 설계를 유지하고, `IMP-F043`(NPC `.glb.import` 원시 루프)은 향후 NPC 리임포트 시까지 `village.gd:58-60` 런타임 `LOOP_LINEAR` 보장을 유지한다.

근거는 [감사 보고서 14](docs/audit/audit_report_14.md) (`PASS`, Phase 6 진입 승인), [감사 보고서 15](docs/audit/audit_report_15.md) (`PASS`, 최종 릴리스 감사), [performance060-release.json](tasks/evidence/performance060-release.json) (`p95=15.452ms`), [v0.6.0 기획서](tasks/volume_up_060.md) Section 10·10.1 기준이다.
