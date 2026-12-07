#include "Project.h"
#include "Core/Application.h"
#include "Scenes/SampleScene.h"

Canape::WindowDesc SampleProject::GetWindowDesc() const
{
    return { L"Canape Game", 1280, 720 };
}

void SampleProject::LoadScene(Canape::Application& application)
{
    SampleScene::Create(application.GetSceneManager());
}

void SampleProject::OnUpdate(Canape::Application& application, float)
{
    const Canape::InputManager& input = application.GetInputManager();
    if (input.IsKeyPressed(Canape::Key::Escape) || input.IsGamepadPressed(Canape::GamepadButton::Back))
    {
        application.Quit();
    }
}

namespace Canape
{
    std::unique_ptr<Project> CreateProject()
    {
        return std::make_unique<SampleProject>();
    }
}
