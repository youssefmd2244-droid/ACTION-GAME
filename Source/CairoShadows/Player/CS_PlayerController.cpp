#include "Player/CS_PlayerController.h"
#include "Characters/CS_YoussefCharacter.h"
#include "Characters/CS_TogeetCharacter.h"
#include "GameFramework/Pawn.h"
#include "Components/InputComponent.h"
#include "Engine/World.h"

ACS_PlayerController::ACS_PlayerController()
{
    YoussefClass = ACS_YoussefCharacter::StaticClass();
    TogeetClass = ACS_TogeetCharacter::StaticClass();
}

void ACS_PlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();

    check(InputComponent);
    InputComponent->BindAction("SwitchHero", IE_Pressed, this, &ACS_PlayerController::SwitchHero);
}

void ACS_PlayerController::SwitchHero()
{
    APawn* CurrentPawn = GetPawn();
    if (!CurrentPawn || !GetWorld())
    {
        return;
    }

    const bool bCurrentlyYoussef = CurrentPawn->IsA(YoussefClass);
    const TSubclassOf<APawn> NextClass = bCurrentlyYoussef ? TogeetClass : YoussefClass;
    if (!NextClass)
    {
        return;
    }

    const FTransform SpawnTransform = CurrentPawn->GetActorTransform();
    FActorSpawnParameters SpawnParams;
    SpawnParams.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;

    APawn* NextPawn = GetWorld()->SpawnActor<APawn>(NextClass, SpawnTransform, SpawnParams);
    if (!NextPawn)
    {
        return;
    }

    Possess(NextPawn);
    CurrentPawn->Destroy();
}
