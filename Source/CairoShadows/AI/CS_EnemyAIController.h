#pragma once
#include "CoreMinimal.h"
#include "AIController.h"
#include "CS_EnemyAIController.generated.h"

UCLASS()
class CAIROSHADOWS_API ACS_EnemyAIController : public AAIController
{
    GENERATED_BODY()
protected:
    virtual void BeginPlay() override;
private:
    void AcquireAndPursueTarget();
    FTimerHandle PursuitTimer;
    double LastAttackTime = -1000.0;
    float AttackRange = 190.0f;
    float AttackDamage = 12.0f;
    float AttackInterval = 1.25f;
};