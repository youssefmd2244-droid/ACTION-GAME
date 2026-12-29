#include "Player/CS_PlayerController.h"
#include "Characters/CS_YoussefCharacter.h"
#include "Characters/CS_TogeetCharacter.h"
#include "Characters/CS_PlayerCharacter.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "GameFramework/Pawn.h"
#include "Components/InputComponent.h"
#include "Engine/World.h"\n#include "Blueprint/UserWidget.h"\n#include "UI/CS_HUDWidget.h"

ACS_PlayerController::ACS_PlayerController()
{
    YoussefClass = ACS_YoussefCharacter::StaticClass();
    TogeetClass = ACS_TogeetCharacter::StaticClass();
}

void ACS_PlayerController::BeginPlay()\n{\n    Super::BeginPlay();\n    if (IsLocalController())\n    {\n        RuntimeHUD = CreateWidget<UCS_HUDWidget>(this, UCS_HUDWidget::StaticClass());\n        if (RuntimeHUD) RuntimeHUD->AddToViewport(20);\n    }\n}\n\nvoid ACS_PlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();
    check(InputComponent);
    InputComponent->BindAction("SwitchHero", IE_Pressed, this, &ACS_PlayerController::SwitchHero);
}

void ACS_PlayerController::CacheCurrentHeroState(APawn* Pawn)
{
    ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(Pawn);
    if (!Character) return;

    const UCS_HealthComponent* Health = Character->GetHealthComponent();
    const UCS_WeaponComponent* Weapon = Character->GetWeaponComponent();
    if (!Health || !Weapon) return;

    if (Pawn->IsA(YoussefClass))
    {
        YoussefHealth = Health->CurrentHealth;
        YoussefMagazine = Weapon->AmmoInMagazine;
        YoussefReserve = Weapon->ReserveAmmo;
        bHasYoussefState = true;
    }
    else
    {
        TogeetHealth = Health->CurrentHealth;
        TogeetMagazine = Weapon->AmmoInMagazine;
        TogeetReserve = Weapon->ReserveAmmo;
        bHasTogeetState = true;
    }
}

void ACS_PlayerController::RestoreHeroState(APawn* Pawn, bool bForYoussef) const
{
    ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(Pawn);
    if (!Character) return;

    UCS_HealthComponent* Health = Character->GetHealthComponent();
    UCS_WeaponComponent* Weapon = Character->GetWeaponComponent();
    if (!Health || !Weapon) return;

    const bool bHasState = bForYoussef ? bHasYoussefState : bHasTogeetState;
    if (!bHasState) return;

    Health->CurrentHealth = bForYoussef ? YoussefHealth : TogeetHealth;
    Health->bIsDead = Health->CurrentHealth <= 0.0f;
    Weapon->AmmoInMagazine = bForYoussef ? YoussefMagazine : TogeetMagazine;
    Weapon->ReserveAmmo = bForYoussef ? YoussefReserve : TogeetReserve;
}

void ACS_PlayerController::SwitchHero()
{
    APawn* CurrentPawn = GetPawn();
    if (!CurrentPawn || !GetWorld()) return;

    const bool bCurrentlyYoussef = CurrentPawn->IsA(YoussefClass);
    const TSubclassOf<APawn> NextClass = bCurrentlyYoussef ? TogeetClass : YoussefClass;
    if (!NextClass) return;

    CacheCurrentHeroState(CurrentPawn);

    const FTransform SpawnTransform = CurrentPawn->GetActorTransform();
    FActorSpawnParameters SpawnParams;
    SpawnParams.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;

    APawn* NextPawn = GetWorld()->SpawnActor<APawn>(NextClass, SpawnTransform, SpawnParams);
    if (!NextPawn) return;

    RestoreHeroState(NextPawn, !bCurrentlyYoussef);
    Possess(NextPawn);
    CurrentPawn->Destroy();
}
