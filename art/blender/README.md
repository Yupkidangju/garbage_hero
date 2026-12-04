# 숲 캐릭터 원본

2026-11-18 제작 및 확인. Blender 5.2.1 LTS에서 만든 원본은 이 폴더의 `.blend` 파일, 런타임 모델은 `game/assets/models/`의 같은 이름을 가진 GLB다. 설계 기준은 저장소의 `designs.md` 4절이다. 모델의 지면 원점과 Godot 진행 방향 −Z를 기준으로 모든 본과 효과 위치를 맞췄다.

| 파일 이름 | 실루엣과 조형 | 삼각형 | 내보낸 본 | 클립 |
| --- | --- | ---: | ---: | ---: |
| hero (기준 모델) | 참고 설정화 기준 4.85등신 소년 수리공, 4존 3D 두상(92% 셀 노멀)·납작 레이어드 헤어·황동 고글·곡면 앞치마·5지 장갑·베벨 간판검 + 다중 재질 로드아웃 무기 5종·곡면 방패 | 40,756 | 39 | 18 |
| acorn_mouse | 도토리 모자(스무스 비늘·잎), 큰 귀, 굽은 꼬리, 광택 눈과 베벨 앞니 (1K AO/ORM · 2본 블렌딩) | 17,200 | 11 | 7 |
| pine_wasp | 곡면 유리 맥 날개 4장, 광택 에메랄드 겹눈, 솔잎과 금속 침 (1K AO/ORM · 2본 블렌딩) | 10,408 | 9 | 7 |
| moss_boar | 스무스 사지·몸통, 곡선 엄니, 이끼 갈기와 버섯 무리, 광택 호박눈 (1K AO/ORM · 2본 블렌딩) | 15,456 | 8 | 7 |
| husk_shield | 6지 키틴 다리, 연속 곡면 분할 등딱지, 베벨 오각형 금속·녹색 방패 (1K AO/ORM · 2본 블렌딩) | 10,340 | 11 | 7 |
| drum_shroom | 점박이 물결 갓·주름, 중공 베벨 금테 허리북·조임끈과 호박 북채 (1K AO/ORM · 2본 블렌딩) | 17,096 | 8 | 7 |
| trap_antler | 베벨 덫니 금속 뿔·황동 힌지·목줄 고리, 연속 2본 블렌딩 네 다리 (2K AO/ORM · 5재질) | 19,376 | 17 | 7 |
| wheelback | 베벨 목재·강철 수레바퀴 2개, 나이테 왕관, 둥근 고관절·호박빛 심재 (2K AO/ORM · 5재질) | 34,032 | 14 | 7 |

## 편집 및 재생성

작업한 원본은 Blender에서 직접 열 수 있다. 생성 스크립트를 다시 실행하면 해당 원본과 GLB를 재생성하므로 수작업 변경을 먼저 보존한다. 프로젝트 루트에서 다음 PowerShell 명령으로 재현한다.

```powershell
$blenderExe = 'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
& $blenderExe -b --factory-startup --python-exit-code 1 --python art/blender/hero.py
& $blenderExe -b --factory-startup --python-exit-code 1 --python art/blender/forest_scouts.py
& $blenderExe -b --factory-startup --python-exit-code 1 --python art/blender/forest_band.py
& $blenderExe -b --factory-startup --python-exit-code 1 --python art/blender/forest_bosses.py
python art/blender/verify_glb.py
& $blenderExe -b art/blender/hero.blend --python-exit-code 1 --python art/blender/verify_hero_pose.py
```

`model_tools.py`는 공용 하이브리드 조형·스무딩(`sweep_tube`, `hair_lock`, `cloth_sheet`, `beveled_plate`), 얼굴 노멀 보정(`apply_face_normal_smoothing`), 비겹침 UV 언랩(`smart_unwrap_with_reserved_face`, `smart_unwrap_all`), Cycles AO/Albedo/ORM 베이크(`bake_ao_and_albedo_atlas`, `finalize_stylized_mesh`), 다중 머티리얼 슬롯과 스킨/액션을 제공한다. `anime_face.py`는 소년만화(던만추·키모토 시게키 작화 계열) 비례의 공용 얼굴 생성기와 NPC 응용 프리셋(`shonen_hero`, `smith_companion`, `cheerful_merchant`, `elder_chief`)을 관리한다. 기준 모델인 `hero`는 7개 본체 재질 슬롯(`Hero_Face`, `Hero_Skin`, `Hero_Hair`, `Hero_Fabric`, `Hero_Leather`, `Hero_Metal`, `Hero_Glass`)과 다중 재질 로드아웃 무기 5종·방패(`hero_arsenal.py`), 2048² `Hero_Albedo`/`Hero_ORM`을 포함한다. 숲 몬스터 7종(`acorn_mouse`, `pine_wasp`, `moss_boar`, `husk_shield`, `drum_shroom`, `trap_antler`, `wheelback`)도 모두 동일 기준으로 승격되어 공용 5재질 체계(`Fabric`/`Hair`/`Leather`/`Metal`/`Glass`), 2본 관절 블렌딩 스키닝, 비겹침 UV + Cycles AO/Albedo/ORM 베이크(일반 5종 1024², 보스 2종 2048²) 및 `COLOR_0.a` 부위별 외곽선 두께 마스크를 사용한다.

주인공의 오른손 아래 `WeaponGrip`이 검 전체를 변형한다. `SwordBase`와 `SwordTip`은 검 궤적을 샘플하는 본이다. `WeaponBase`는 기본 검, `Grade1`~`Grade6`은 누적 표시하는 별도 메시다. Blender 원본에는 손·발 IK 목표와 팔 비틀림 제약이 있다. 제작 액션은 FK 자세로 저장되고 GLB로 베이크된다. 게임 물리가 전진과 판정을 담당한다.

0.2.0의 활·지팡이·창·메이스와 방패는 `hero_arsenal.py`에서 생성한다. 무기는 같은 오른손 손잡이를 쓰고 방패는 왼손을 따른다. 활시위 중앙의 `BowNock` 본은 활을 당겼다가 놓는 동작에 맞춰 움직인다. 양손 자세는 두 팔의 길이와 손목 목표로 계산해 액션에 굽는다. Blender에서 개별 부품을 살펴볼 때는 아웃라이너의 `Loadout*` 오브젝트를 표시한다. 게임은 장비와 진행 중인 동작에 맞춰 해당 메시를 표시한다.

검의 기존 3연타에 더해 메이스 내려찍기, 창 찌르기, 활 당기기, 지팡이 발사와 파편 사격·파동·돌진을 전용 액션으로 재생한다. 저장소 루트에서 `godot --path game --script ../art/review/arsenal_actions.gd`를 실행하면 Godot 모델과 공격 효과를 사용해 [전투 동작 이미지](../review/arsenal_actions.webp)를 다시 생성한다. 검을 포함한 5종의 사거리·충돌·스킬 배치 검사는 `godot --headless --fixed-fps 60 --path game --script res://tests/arsenal_test.gd`로 실행한다.

## 검증 및 적용 범위

여덟 GLB를 Godot 4.7.2의 헤드리스 에디터로 임포트했다. `verify_glb.py`는 GLB의 메시·색상·UV·텍스처·본·가중치·클립과 주인공의 기술 길이를 직접 읽는다. 내보낸 정점당 최대 가중치 개수는 주인공 3개, 몬스터 7종 각 2개이며 가중치 합계 최대 오차는 `<= 0.0000001`이었다.

Blender에서 주인공의 모든 클립을 60Hz로 샘플한 손잡이 이탈은 0.000000m였다. 평지를 초속 5m로 달린다고 가정한 소스 자세에서 신발 앞뒤 기준점이 바닥 2cm 안에 머무는 동안 최대 수평 이동은 2.60cm, 최대 지면 침투는 1.5mm였다. 경사·충돌·가속·블렌딩이 있는 실게임 접지는 별도 검증 대상이다.

각 `*_poses.webp`는 38° 내려다본 여덟 방향과 공격의 준비·예고·판정·회복 모습을 담는다. `review_sheets.py`는 Blender와 Python Pillow로 이를 재생성한다. 예를 들어 `python art/blender/review_sheets.py hero wheelback`을 실행한다. `*_review.png`는 주인공과 두 보스의 근접 렌더다. 게임 화면의 가림 처리와 타격 효과는 Godot 쪽 검증 기록을 참조한다.

주인공과 고목왕 메시의 삼각형 수는 설계 초안의 근접 모델 예산보다 낮다. 세부와 선은 정점 칠·입체 부품으로 표현했다. 본 수와 스킨 가중치의 검증만으로 최종 외형이나 실기 성능을 판정할 수 없다.
