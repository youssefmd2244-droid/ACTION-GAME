#include "AI/CS_EnemyAIController.h"
#include "Kismet/GameplayStatics.h"
#include "GameFramework/Pawn.h"
#include "TimerManager.h"

void ACS_EnemyAIController::BeginPlay()
{
    Super::BeginPlay();
    GetWorldTimerManager().SetTimer(PursuitTimer, this, &ACS_EnemyAIController::AcquireAndPursueTarget, 0.8f, true, 0.2f);
}
void ACS_EnemyAIController::AcquireAndPursueTarget()
{
    APawn* Target = UGameplayStatics::GetPlayerPawn(this, 0);
    if (Target && GetPawn()) MoveToActor(Target, 180.0f);
}