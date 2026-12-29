#include "CS_GameMode.h"
#include "Characters/CS_YoussefCharacter.h"
#include "Player/CS_PlayerController.h"

ACS_GameMode::ACS_GameMode()
{
    DefaultPawnClass = ACS_YoussefCharacter::StaticClass();
    PlayerControllerClass = ACS_PlayerController::StaticClass();
}

void ACS_GameMode::RegisterEnemyKilled()
{
    if (bMissionCompleted) return;
    CurrentKills = FMath::Min(CurrentKills + 1, RequiredKills);
    OnMissionProgressChanged.Broadcast(CurrentKills, RequiredKills);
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
