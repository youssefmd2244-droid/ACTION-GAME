#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "CS_PlayerController.generated.h"

UCLASS()
class CAIROSHADOWS_API ACS_PlayerController : public APlayerController
{
    GENERATED_BODY()

public:
    ACS_PlayerController();

protected:
    virtual void SetupInputComponent() override;

private:
    void SwitchHero();

    UPROPERTY(EditDefaultsOnly, Category="CAIRO SHADOWS|Heroes")
    TSubclassOf<APawn> YoussefClass;

    UPROPERTY(EditDefaultsOnly, Category="CAIRO SHADOWS|Heroes")
    TSubclassOf<APawn> TogeetClass;
};
