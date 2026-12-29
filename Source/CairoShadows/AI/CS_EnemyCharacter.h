#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "CS_EnemyCharacter.generated.h"

class UCS_HealthComponent;\nclass ACS_Pickup;
UCLASS()
class CAIROSHADOWS_API ACS_EnemyCharacter : public ACharacter
{
    GENERATED_BODY()
public:
    ACS_EnemyCharacter();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Combat")
    TObjectPtr<UCS_HealthComponent> HealthComponent;\n\n    UPROPERTY(EditDefaultsOnly, Category="Drops")\n    TSubclassOf<ACS_Pickup> PickupClass;\n\n    UPROPERTY(EditDefaultsOnly, Category="Drops", meta=(ClampMin="0.0", ClampMax="1.0"))\n    float PickupDropChance = 0.45f;

protected:
    virtual void BeginPlay() override;

private:
    UFUNCTION()
    void HandleDeath();

    bool bDeathCounted = false;
};
