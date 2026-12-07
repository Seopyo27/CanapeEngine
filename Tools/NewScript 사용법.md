# Tools 사용법

## NewScript.ps1 — ScriptComponent 스크립트 생성


```bash
Canape.slnx 있는 위치에서 실행
powershell -NoProfile -ExecutionPolicy Bypass -File Tools/NewScript.ps1 (스크립트 이름) -Folder (폴더 이름)
```

### 예시
```bash
powershell -NoProfile -ExecutionPolicy Bypass -File Tools/NewScript.ps1 EnemyAI -Folder Enemy
```

### "-Folder(폴더 이름)" 입력 안할 시 Script 폴더에 생성



## 선택한 게임 프로젝트에 생성

기본적으로 GameProject.props에서 선택한 프로젝트의 Source/Scripts에 생성합니다. 다른 폴더를 지정하려면 -GameProjectDir "Projects\MyGame"을 추가합니다. 상대 경로는 저장소 루트 기준입니다. 생성한 파일은 다음 빌드에 자동으로 포함되며 Visual Studio에서는 Game 프로젝트를 다시 로드합니다.
