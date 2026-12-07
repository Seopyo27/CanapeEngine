#pragma once

#include "Core/Window.h"

#include <memory>

namespace Canape
{
    class Application;

    class Project
    {
    public:
        virtual ~Project() = default;

        virtual WindowDesc GetWindowDesc() const { return {}; }
        virtual void LoadScene(Application& application) = 0;
        virtual void OnUpdate(Application&, float) {}
        virtual void OnShutdown(Application&) {}
    };

    std::unique_ptr<Project> CreateProject();
}
