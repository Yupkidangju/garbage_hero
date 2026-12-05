# DBG-F025 저장 계승 검증

2026-12-05 KST. Godot 4.7.2 헤드리스 실행 결과다. 작성기는 태그 `v0.3.0`의 커밋 `d69eb6eb78bb3f746ace8a793fd4a285c91f3385`에서 추출했고 판독기는 현재 소스의 실제 타이틀과 필드 씬을 사용했다.

| 표본 | 수정 전 | 수정 후 재접속 |
| --- | --- | --- |
| 레벨 999 · XP 9 | 계승 가능 | 레벨 999 · XP 0, 미투자 능력치 2981점·기술 996점 |
| 레벨 1000 · XP 9 | 타이틀에서 손상으로 판정 | 레벨 1000 · XP 0, 미투자 능력치 2984점·기술 997점 |

구형 작성기는 경험치를 반복 지급해 목표 레벨에 도달하고 힘 5·활력 4·민첩 4와 파편 사격 2랭크를 투자했다. 두 세대를 구형 저장기로 쓰고 즉시 같은 값으로 읽었다. 검사에서 마법사를 선택하고 원정에 진입한 뒤 실제 적에게 치명적인 타격을 직접 주어 처치 신호와 보상 거래를 발생시켰다. 중복 영수증은 거절됐고 다시 타이틀에서 이어했을 때 추가 코인 1개와 저장된 능력치·랭크·R 슬롯을 확인했다. 원본 네 파일의 SHA-256을 이관 전후에 비교했다. 자연 플레이로 레벨 1000을 달성하는 데 걸리는 시간은 측정하지 않았다.

6개 손상 대조군은 체크섬 1개, 정상 체크섬을 가진 포인트·랭크·잔여 XP·레벨·기술점수 오류 5개다. 정상 진행의 70레벨 획득 상한을 유지한다. 구버전 수치 경계는 원래의 64비트 선형 경험치 연산에서 도출했다. 성장 단위 검사에는 표현 가능한 마지막 구간과 그 다음 값, 매우 큰 활력의 HP 및 표시 경험치 포화를 포함했다.

재검사는 저장소 루트에서 다음 명령을 사용한다.

```powershell
godot --headless --path game --fixed-fps 60 --script ../tests/title_flow.gd -- --legacy-boundary
godot --headless --path game --script res://tests/progression_test.gd
godot --headless --path game --script res://tests/audit_regression_test.gd
```

작성기를 다시 실행하려면 태그에서 `game/project.godot`, `game/data`, `game/scripts`를 임시 디렉터리에 추출하고 `GH_LEGACY_OUTPUT`을 빈 임시 출력 경로로 설정한다. `godot --headless --path <태그의 game> --script <create_legacy.gd의 절대 경로>`를 실행하면 `999/`와 `1000/` 아래 저장 두 세대가 생성된다. 회귀에 포함한 `legacy-banks.zip`의 SHA-256은 `b2e2417f7e045ea5ba25e37c8af71d5aa98445cda4e7372eedf77391adbf2d50`이다.
