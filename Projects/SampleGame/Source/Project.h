#pragma once

#include "Core/Project.h"

class SampleProject final : public Canape::Project
{
public:
    Canape::WindowDesc GetWindowDesc() const override;
    void LoadScene(Canape::Application& application) override;
    void OnUpdate(Canape::Application& application, float deltaTime) override;
};
