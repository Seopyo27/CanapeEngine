# CanapeEngine
게임 개발의 기본을 학습하기 위한 자체 엔진 프로젝트 입니다.

## 게임 프로젝트 선택

Game은 공통 Main.cpp에서 Application을 생성하고 실행합니다. 프로젝트별 클래스는 Canape::Project를 상속하고 가상함수를 오버라이드합니다. Canape::CreateProject()는 해당 객체를 std::unique_ptr<Canape::Project>로 반환하며 Application이 소유합니다.

기본 프로젝트는 Projects/SampleGame입니다. GameProject.props의 GameProjectDir을 변경하면 Visual Studio에서도 선택한 프로젝트를 빌드합니다. 상대 경로는 저장소 루트 기준이며 절대 경로도 사용할 수 있습니다. 설정을 변경하거나 소스 파일을 추가한 경우 Visual Studio에서 Game 프로젝트를 다시 로드합니다.

Developer PowerShell에서 명령행으로 선택하려면 다음과 같이 실행합니다.

```powershell
msbuild Canape.slnx /m /p:Configuration=Debug /p:Platform=x64 /p:GameProjectDir="Projects\SampleGame"
```

선택할 프로젝트 폴더에는 다음 항목이 필요합니다.

- Source/Project.cpp: Core/Project.h에 선언된 Canape::CreateProject()를 구현하고 프로젝트 객체를 반환합니다. 프로젝트 클래스의 LoadScene에서 초기 씬을 생성합니다. 필요에 따라 GetWindowDesc, OnUpdate, OnShutdown을 오버라이드합니다. OnUpdate는 입력 갱신 후 호출됩니다. SampleGame의 Source/Project.h와 Source/Project.cpp를 참고합니다.
- Source/Scenes, Source/Scripts: 게임 씬과 스크립트입니다. Source 아래의 .cpp, .c 파일은 하위 폴더까지 자동으로 컴파일되고 .h, .hpp 파일은 프로젝트에 표시됩니다. 프로젝트별 main 함수는 작성하지 않습니다.
- Content: Models, Texture 등 게임 리소스를 보관합니다. 사용하지 않는 경우에도 빈 Content 폴더를 준비합니다.

빌드 시 Content는 실행 파일 옆의 Content 폴더로 복사되며, 원본에서 삭제된 리소스는 복사본에서도 제거됩니다. 렌더러 셰이더도 실행 파일 옆에 복사됩니다. Binaries와 Intermediate는 플랫폼, 구성, 프로젝트 이름과 경로 해시별로 분리됩니다.

Visual Studio의 실행 작업 디렉터리는 출력 폴더로 설정됩니다. 직접 실행할 때도 Game.exe가 있는 폴더를 작업 디렉터리로 사용해야 Content와 Shaders 상대 경로를 찾을 수 있습니다.
