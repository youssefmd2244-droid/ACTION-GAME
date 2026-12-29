#include "CS_GameMode.h"
#include "Characters/CS_YoussefCharacter.h"
#include "Player/CS_PlayerController.h"
#include "World/CS_PrototypeWorld.h"
#include "GameFramework/PlayerStart.h"
#include "Engine/World.h"

ACS_GameMode::ACS_GameMode()
{
    DefaultPawnClass = ACS_YoussefCharacter::StaticClass();
    PlayerControllerClass = ACS_PlayerController::StaticClass();
}

AActor* ACS_GameMode::ChoosePlayerStart_Implementation(AController* Player)
{
    if (AActor* ExistingStart = Super::ChoosePlayerStart_Implementation(Player))
    {
        return ExistingStart;
    }

    if (GetWorld())
    {
        FActorSpawnParameters Params;
        Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
        return GetWorld()->SpawnActor<APlayerStart>(
            APlayerStart::StaticClass(), FVector(0.0f, 0.0f, 125.0f), FRotator::ZeroRotator, Params);
    }
    return nullptr;
}

void ACS_GameMode::BeginPlay()
{
    Super::BeginPlay();

    if (GetWorld() && !RuntimePrototypeWorld)
    {
        RuntimePrototypeWorld = GetWorld()->SpawnActor<ACS_PrototypeWorld>(
            ACS_PrototypeWorld::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator);
    }
}

void ACS_GameMode::RegisterEnemyKilled()
{
    if (bMissionCompleted) return;
    CurrentKills = FMath::Min(CurrentKills + 1, RequiredKills);
    OnMissionProgressChanged.Broadcast(CurrentKills, RequiredKills);
    if (HasCompletedCombatObjective())
    {
        UE_LOG(LogTemp, Display, TEXT("CAIRO SHADOWS: Combat objective complete. Reach the extraction zone."));
    }
}

bool ACS_GameMode::HasCompletedCombatObjective() const
{
    return CurrentKills >= RequiredKills;
}

void ACS_GameMode::CompleteMission()
{
    if (bMissionCompleted || !HasCompletedCombatObjective()) return;
    bMissionCompleted = true;
    OnMissionCompleted.Broadcast();
    UE_LOG(LogTemp, Display, TEXT("CAIRO SHADOWS: Mission completed."));
}
