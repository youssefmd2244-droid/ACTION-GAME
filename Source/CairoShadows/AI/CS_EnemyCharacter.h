#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "CS_EnemyCharacter.generated.h"

class UCS_HealthComponent;
UCLASS()
class CAIROSHADOWS_API ACS_EnemyCharacter : public ACharacter
{
    GENERATED_BODY()
public:
    ACS_EnemyCharacter();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Combat")
    TObjectPtr<UCS_HealthComponent> HealthComponent;

protected:
    virtual void BeginPlay() override;

private:
    UFUNCTION()
    void HandleDeath();

    bool bDeathCounted = false;
};
