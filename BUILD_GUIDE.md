# Windows·Linux 배포

2026-11-18 KST. 첫 공개 버전은 0.1.0으로 정했다. Godot 4.7.2 공식 표준 에디터와 같은 버전의 x86_64 릴리즈 템플릿을 사용한다. 작업 순서는 프로젝트 버전·공개 라이선스 반영, 두 내보내기 프리셋 작성, 로컬 패키징, GitHub의 각 운영체제에서 테스트, 태그 릴리즈 게시다. 첫 공개의 완료 조건은 두 운영체제에서 압축을 푼 게임이 기동하고, 공개 릴리즈에서 두 패키지와 SHA-256 목록을 내려받아 검증할 수 있는 것이다.

## 로컬 빌드

Python 3.12 이상과 Godot 4.7.2 표준 에디터가 필요하다. Godot의 내보내기 템플릿 관리에서 4.7.2 템플릿을 설치한다. `godot`이 PATH에 있거나 `GODOT_PATH`가 에디터 실행 파일을 가리켜야 한다. 명령은 저장소 루트에서 실행한다. [공식 엔진과 템플릿](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable)

```sh
python scripts/build.py --target windows --test --smoke
python scripts/build.py --target linux --test --smoke
```

각 명령의 `--smoke`는 대상 운영체제에서 사용한다. Windows 또는 Linux 한 대에서 두 패키지를 교차 빌드하려면 `python scripts/build.py --target all`을 사용한다. Linux에서 Python 명령이 `python3`인 경우 해당 이름으로 실행한다. `--output`으로 출력 폴더를 선택할 수 있다.

`dist/`에 Windows ZIP과 Linux tar.gz가 생성된다. 각각 실행 파일, 게임 데이터, Apache LICENSE·NOTICE, Godot 및 글꼴의 고지를 포함한다. Linux 파일에는 실행 권한을 기록한다. `--test`는 저장·월드·전투·필드 경로의 회귀 테스트를 실행한다. `--smoke`는 임시 폴더에 압축을 풀고 실제 게임을 세 번 기동한다. 타이틀 대기 120프레임 동안의 저장 파일 수(0), 타이틀 입력으로 만든 마법사의 마을 입장, 다음 프로세스에서 이어하기와 저장의 GH01 헤더·SHA-256을 확인한다. 입력 드라이버는 검증할 때만 임시 압축 해제 폴더에 연결한다. [구현 및 검증 기록](IMPLEMENTATION_SUMMARY.md)

## GitHub Actions와 릴리즈

- `main` 푸시와 PR에서는 Ubuntu와 Windows 러너가 각각 자기 운영체제의 패키지를 테스트하고 Actions 아티팩트를 남긴다. Actions 탭에서 수동 실행도 가능하다.
- CI는 공식 에디터·템플릿 다운로드의 SHA-256을 확인하고 작업 디렉터리의 `.tools/godot/`에 설치한다. 이 디렉터리는 CI 캐시로 재사용한다.
- 릴리즈하려면 `game/project.godot`의 `config/version`과 CHANGELOG의 버전 절을 맞춘 후 해당 커밋에 `vX.Y.Z` 태그를 푸시한다. 태그와 게임 버전이 다르면 빌드가 실패한다.
- 두 플랫폼이 모두 통과하면 게시 작업이 GitHub 초안 릴리즈에 검증된 패키지와 `SHA256SUMS.txt`를 올리고 공개한다. Actions 내 쓰기 권한은 게시 작업에 설정했다. [워크플로](.github/workflows/build-release.yml)

다운로드 폴더에서 Linux는 `sha256sum --check SHA256SUMS.txt`로 두 파일을 확인할 수 있다. Windows는 `Get-FileHash -Algorithm SHA256 .\GarbageHero-v0.6.0-windows-x86_64.zip` 결과를 목록의 같은 파일과 비교한다.

## 배포용 성능 검증

압축을 푼 배포 파일에도 명시적으로 실행하는 준비된 벤치마크가 포함된다. 임시 저장에 난이도 인덱스 3의 화산 40일반+1보스를 만들고 실제 전투·렌더를 수행한 뒤 종료한다. 다섯 난이도를 사용하는 개발본에서 이 인덱스 이름은 지옥이다. 이전 네 난이도 측정은 당시 전투 수치로 수행했다. Windows 예시는 기록 폴더가 이미 있을 때 실행한다.

```powershell
.\GarbageHero.exe --resolution 1920x1080 --disable-vsync -- --benchmark --benchmark-output=C:/bench/performance.json 2>&1 | Out-String
```

Linux에서는 `./GarbageHero.x86_64 --resolution 1920x1080 --disable-vsync -- --benchmark --benchmark-output=/tmp/garbagehero-performance.json`으로 실행한다. 기본은 30초 예열 후 120초 수집이다. `--benchmark-warmup=3 --benchmark-seconds=12`는 짧은 진단용이다. 메뉴를 열어 전투가 멈추면 점수를 취소하고 종료 코드 6과 오류 결과를 남긴다.

종료 코드 0은 수집 완료를 뜻한다. 성능 통과는 실제 GPU·Forward+·1920×1080, debug/editor 빌드 false, min/max_actors 41, warmup_s 30·sample_s 120, 실제 기술 신호와 p95_ms 16.7 이하를 함께 확인한다. 헤드리스 결과는 기능 검사용이다. 편집기 소스 실행도 `tests/field_performance.gd`를 통해 같은 공통 실행기를 사용한다. [0.6.0 실측](tasks/evidence/performance060-release.json) (`p95_ms=15.452`, `p99_ms=19.095`, `median_ms=8.984`) · [0.3.0 실측](tasks/evidence/performance030-release.json)

## 메뉴 개편 검사

새 캐릭터 경로는 아래 명령으로 확인한다. `--job`에 `warrior`, `mage`, `archer`를 차례로 지정하면 각각 빈 임시 슬롯에서 출발해 수락·숲 사냥·합성·치료·수령 후 이어하기까지 진행한다.

```powershell
godot --headless --fixed-fps 60 --path game --script ../tests/class_journey.gd -- --job=mage
```

전체 `--test`에 `ui_workshop.gd`, `ui_hint_stability.gd`, `ui_workshop_review.gd`가 포함된다. 각각 실제 이벤트를 통한 화면 전환·거래·작은 창, 도움말 위치/탐색 이력, 큰 글자/상품 범위/속도 단위/판매 필터를 검사한다. 준비된 자금·레벨·장비는 임시 저장에서만 사용한다.

```powershell
godot --headless --path game --fixed-fps 60 --script ../tests/ui_workshop.gd
$menuCapture = Join-Path (Get-Location) ('art/review/menu-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $menuCapture
godot --path game --fixed-fps 60 --script ../tests/ui_workshop.gd -- "--capture-dir=$menuCapture" 2>&1 | Out-String
```

두 번째 명령은 GPU 창 캡처다. 기존 캡처를 보전하려면 새 폴더를 선택한다. 이 개편의 로컬 패키지는 `--output dist/ui-workshop`으로 따로 만든다. [메뉴 검증 기록](tasks/ui_workshop_refactor.md)

## 로컬 운영·패키징 보안 경계

- **패키징 배제(`game/export_presets.cfg`):** 개발 전용 `tests/*`, `.mcp/*`, `*.blend*`는 Windows/Linux 내보내기 프리셋의 `exclude_filter`로 명시 배제하며, `scripts/build.py --smoke` 단계에서 Python `GDPC` 바이너리 엔트리 전수 파싱(`GDPC_AUDIT`, 금지 패턴 0건)과 `tests/packaged_glyphs.gd`가 원본 `hud_shell.gd` 정적 SVG 참조 추출, 배포 `.pck` 내부의 SVG **79종**, 사전 구움 지도 **15종**(`res://assets/maps/*.png`), 핵심 GLB 4종 정상 로드 및 `.mcp/`·`tests/`·`*.blend*` 미혼입(`PACKED_ASSETS maps=15 blend_leaks=0 tests_leaks=0`)을 자동 검증한다.
- **런타임 CLI 및 환경변수:** 배포 바이너리는 로컬 단일 사용자 오프라인 실행을 전제로 `--benchmark`(`--benchmark-output`, `--benchmark-warmup`, `--benchmark-seconds`) 및 환경변수 `GARBAGEHERO_SAVE_DIR`, `GARBAGEHERO_SETTINGS_PATH`, `GODOT_PATH`(실행 스크립트용)를 지원한다. 이 인터페이스들은 로컬 테스트·벤치마크·프로필 격리 전용이며, 시스템 보호 경로나 다중 사용자 공유 경로를 지정하지 않도록 주의한다.
- **통합 QA 게이트:** `scripts/build.py --test`는 공식 등록 QA **45종**(`tests/area_map.gd`, `game/tests/fog_of_war_test.gd`, `tests/minimap_fow.gd`, `tests/village_interiors.gd`, `game/tests/phase4_combat_test.gd`, `tests/phase4_ui_input.gd`, `game/tests/phase5_encounters_test.gd`, `tests/phase5_combat_ui.gd`, `game/tests/save_guard_test.gd`, `tests/audio_shutdown.gd`, `tests/ui_workshop_wide.gd`, 감사 회귀 테스트 등)과 `tests/benchmark_cancel.gd`를 포함해 총 **46종**을 일괄 실행한다.
