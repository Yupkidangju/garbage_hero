# 구현 작업 기록

## 메뉴 작업실 개편 · 로컬 작업본

공통 프레임과 고정 아이콘 탐색은 `hud_shell.gd`, 장비/상품 그림 격자는 `hud_catalog.gd`, 선행 기술 노드는 `hud_skill_graph.gd`가 담당한다. `hud.gd`는 진입 이력과 화면별 선택·검색·스크롤을 소유하고 기존 command와 세션 거래를 계속 사용한다. 추가 문양52개는 자체 SVG이며 `art/ui_workshop/build_glyphs.py`로 재생성할 수 있다.

메뉴 중 전투 정지를 보전하고 검색 중 단축키 오작동을 막았다. 긴 도움말은 본문을 밀지 않고 한 줄 고정 영역에 표시한다. 상점의 미결정 능력치는 실제 도안 범위로, 이동 속도는 m/s로 표시한다. 실제 입력 검사의 준비 슬롯과 배포판0.3.0의 자연 원정 증거를 구분한다. [개편 계약·실패 재현·검증 기록](tasks/ui_workshop_refactor.md) · [디자인 규칙](design-system/garbage-hero/MASTER.md)

## 0.3.0 전체 확장

맵6×256×224m, 소지역30곳과 물길·감속·깊은물 통행 제약, 몬스터78종·40일반+1보스의 고밀도, 장비88도안·모델·그림과 실제 고유 효과를 연결했다. 인벤토리·스킬·상점·지도·마차·HUD를 작업실 양식과 전용 일러스트로 보강했다. 원본 v1/v2 저장을 보전하며 slot-v3의 두 세대로 진행을 이어간다. 완료 판정과 실제 입력·아트·성능·배포 증거는 전체 확장 기록에서 관리한다. [현재 목표와 증거](tasks/expansion_030.md)

2026-11-24 KST, 구현 커밋 `d69eb6e`의 `v0.3.0` 공개 릴리즈를 완료했다. main과 태그의 Windows·Linux CI가 각각 통과했고 태그의 게시 작업도 성공했다. 공개된 두 패키지를 인증 없이 내려받아 해시를 대조하고 Windows·WSL Ubuntu에서 실행·저장 생성을 확인했다. 기준 Windows 배포판의 1080p·41체·120초 p95는14.729ms다. [릴리즈와 최종 검증](tasks/expansion_030.md#공개-릴리즈-최종-판정--2026-11-24-kst)

## 이전 작업본 · 0.2.0

처치·저장 거래에서 경험치를 확정하고 성장 화면(K)에서 능력치를 배분하고 기술을 습득·강화·배치한다. 장비 도안 29종, 일곱 부위, 다섯 무기군과 탄도 충돌, 18개 의뢰와 확장 상점이 연결됐다. 필드 여섯 곳의 경계는 각 128×112m이고 실제 탐방로는 지역·경로별 약 134~181m다. 아래 초기 제작 기록은 0.1.0 결과다. [현재 작업 기준과 검증](tasks/progression_fields.md) · [스킬 트리](docs/media/skill-tree.png) · [상점](docs/media/shop.png) · [장비 화면](docs/media/equipment.png)

2026-11-18. Windows에서 실행 가능한 Godot 프로젝트다. 시작 씬은 수레마을이며 마차로 숲에 들어간다. 기획 규칙은 데이터와 저장 세션이 담당하고, 전투·지형·모델·HUD는 실제 게임 씬에서 연결한다. [실행과 조작](README.md)

## 구현한 첫 원정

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

## 모듈 간 계약 (v0.3.0 현행 기준)

- 메인 씬은 세션, 월드, 플레이어, 몬스터(`field_director.gd`), 화면(`hud.gd`)을 소유한다. 지역 번호는 마을 -1, 필드 0~5, 난이도 0~3이다. 게임 기획서의 테마 순번에서 1을 뺀 내부 번호다.
- `res://scripts/session.gd`는 Node다. `start_slot(folder)`, `world_state(region, difficulty) -> Dictionary`, `can_travel(region, difficulty)`, `record_kill(region, difficulty, kind, spawn_id, pos:Vector3, context:Dictionary={})`, `tick_rest(region, difficulty, seconds:int)`, `pickup(item_id)`, `open_cache(region, difficulty, cache_id, pos)`, `discover(region, landmark_id)`, `act(action:String, args:Dictionary) -> bool`, `ui_state() -> Dictionary`를 제공한다. 변경 시 `changed`, 안내 시 `notice(message:String)`를 보낸다. `kind`는 `normal`/`mini`/`boss`다. UI 상태에는 `coins`, `bag`, `chest`, `equipped`(장착 무기), `equipment`(7부위 딕셔너리), `stats`(전투 능력치 및 `stats.effects` 고유 패시브 합산), `auto`, `first_merge`, `forest_clear`, `progression`(레벨·XP·능력치·스킬 등급·장착 슬롯), `traveler`(12종 재고·방문 횟수), `quests`(24개), `cleared`(24노선)가 있다.
- `res://scripts/player.gd`는 CharacterBody3D다. `configure_build(gear:Dictionary, stats:Dictionary, progression:Dictionary, equipment:Dictionary={})`, `take_damage(amount:int)`와 `died`, `health_changed(current:int, maximum:int)`, `cue(kind:String)`를 제공한다. 몬스터 그룹은 `enemies`, 플레이어 그룹은 `player`다. 플레이어가 몬스터의 `take_hit(amount:int, pull:Vector3, incoming:Vector3)`를 호출하며, 방어력은 비율 감쇄(`K=60`)로 적용한다.
- `res://scripts/enemy.gd`는 CharacterBody3D다. `setup(area:int, rank:int, category:String, variant:int, id:String)`(정예 여부는 `is_elite` 메타데이터로 전달), `take_hit(amount:int, pull:Vector3, incoming:Vector3)`, `defeated(kind:String, spawn_id:String, pos:Vector3)`, `cue(kind:String)`를 제공한다. 지역별 일반 몬스터는 각 10종(총 60종), 중간보스 각 2종(12종), 필드보스 각 1종(6종)으로 총 78종이며 전원 리깅 GLB를 사용한다.
- `res://scripts/world.gd`는 Node3D다. `build(region:int)`, `entry_point()->Vector3`, `spawn_points()->Array[Vector3]`, `boss_point()->Vector3`, `service_near(pos:Vector3)->String`, `cache_near(pos:Vector3)->String`, `constrain_motion(origin, displacement, radius)`를 제공한다. 서비스 키는 `coach`/`elder`/`shop`/`chest`/`traveler`/`return`이다.
- `res://scripts/hud.gd`는 CanvasLayer다. `refresh(info:Dictionary)`, `open_panel(kind:String)`, `close_panel()`, `panel_open()->bool`, `toast(message:String)`를 제공한다. `command(action:String, args:Dictionary)`, `panel_changed(opened:bool)`, `panel_switched(kind:String)`를 메인에 보낸다. HUD 패널은 `LineEdit`·3D `SubViewport`를 유지하며 부분 갱신하고, 일시정지 중에도 UI 오디오 보이스가 정상 재생된다.
- 거래·성장 명령은 `equip`/`unequip`/`lock`/`store`/`withdraw`/`sell`/`pickup`에 `id`, `merge`에 `ids`, `auto`에 `enabled`, `buy`에 `vendor`+`design`, `claim`에 `quest`(0~23), `allocate_stat`에 `stat`, `learn_skill`에 `skill`, `equip_skill`에 `slot`+`skill`, `travel`에 `region`/`difficulty`를 쓴다.
- Blender 원본은 `art/blender/`에 보관하고 런타임 리깅 GLB 121종은 `game/assets/models/` 아래로 이관한다.

## 검증

지역 지도는 지면 제작에 사용한 길 마스크와 실제 서비스 좌표를 표시한다. M을 눌러 보고 닫을 때까지 전투와 시간이 멈춘다.

저장 경합 수정 범위는 같은 로컬 저장 폴더를 두 게임 창이 함께 여는 상황이다. 첫 창은 종료할 때까지 쓰기 권한을 유지하고, 뒤에 연 창은 슬롯을 읽거나 변경하기 전에 안내와 재시도를 제공한다. 별도 폴더의 동시 실행, 첫 창의 계속 저장, 정상 종료와 강제 종료 뒤 재진입을 각각 두 프로세스로 확인한다.

세션의 확률·거래·저장 경계, 물리 판정과 보스 주기, 24노선의 진행을 검증하고 Godot MCP로 실제 창의 이동·메뉴·전투를 확인한다. 실행한 범위와 남은 품질 검증은 이 기록에 갱신한다.

### 몬스터와 예고 판정

첫 숲 원정에서 여러 무리가 동시에 합류한 플레이 기록을 받아 일반 몬스터의 추격 거리를 조정했다. 쉬움 숲에서 솔가시벌은 6.6m, 나머지는 6m 이내에서 추격한다. 일반 난이도 9m, 어려움·불지옥 12.1m, 보스 19m 경계 전후의 추격·복귀·대기를 자동 검증했다.

종별 이름과 수치는 `game/data/monsters_ko.tres`, `game/data/monsters.gd`에 있다. 숲 7종은 Blender 리그와 종별 7개 클립을 사용한다. 나머지 38종은 `monster_model.gd`에서 종별 실루엣을 만들고 다리·꼬리·날개를 움직인다. 사냥·예고·판정·회복은 `enemy.gd`의 물리 시계가 구동한다. `monster_attack.gd`는 같은 길이·폭·부채꼴 각도로 위험 표시와 피해 범위를 계산하고, 월드의 `ground_at`으로 능선·교량에 표시와 발사체를 맞춘다.

2026-11-18 Godot 4.7.2에서 `godot --headless --path game --script res://tests/enemy_test.gd`를 검증했다. 전체 45종·불지옥 공격 행동 61개, 숲 7종의 클립 49개, 중복 사망 차단, 안전지대, 방어 방향, 보스의 갈퀴 저항, 분열, 바퀴 예고와 뿌리 고리의 안전 틈을 확인했다. 숲 능선의 0.674m 상승 구간에서 표시 정점과 목표 높이의 최대 차이는 0.004m였고, 다리 양쪽 진입로와 상판을 지나는 별도 직선도 통과했다. 같은 능선에서 사슴의 돌진 차선과 고목왕의 뿌리 고리를 Compatibility 렌더러로 촬영해 메시와 예고의 배치를 함께 확인했다. [숲 보스 예고 검수 화면](art/review/forest_telegraphs.png) 자동 검증의 패턴 수는 도감·판정 단위의 결과이며 실제 플레이의 난이도와 회피 성공률은 별도 플레이 평가 대상이다.
