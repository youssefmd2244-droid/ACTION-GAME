#include "AI/CS_EnemyAIController.h"
#include "Kismet/GameplayStatics.h"
#include "GameFramework/Pawn.h"
#include "Components/CS_HealthComponent.h"
#include "TimerManager.h"
#include "Engine/World.h"

void ACS_EnemyAIController::BeginPlay()
{
    Super::BeginPlay();
    GetWorldTimerManager().SetTimer(PursuitTimer, this, &ACS_EnemyAIController::AcquireAndPursueTarget, 0.35f, true, 0.2f);
}

void ACS_EnemyAIController::AcquireAndPursueTarget()
{
    APawn* Enemy = GetPawn();
    APawn* Target = UGameplayStatics::GetPlayerPawn(this, 0);
    if (!Enemy || !Target || !GetWorld()) return;

    const float Distance = FVector::Dist(Enemy->GetActorLocation(), Target->GetActorLocation());
    if (Distance <= AttackRange)
    {
        StopMovement();
        const double Now = GetWorld()->GetTimeSeconds();
        if (Now - LastAttackTime >= AttackInterval)
        {
            LastAttackTime = Now;
            if (UCS_HealthComponent* Health = Target->FindComponentByClass<UCS_HealthComponent>())
                Health->ApplyDamage(AttackDamage);
        }
        return;
    }
    MoveToActor(Target, AttackRange * 0.8f);
}
