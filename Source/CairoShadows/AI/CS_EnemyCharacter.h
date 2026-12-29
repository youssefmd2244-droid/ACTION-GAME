#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "CS_EnemyCharacter.generated.h"

class UCS_HealthComponent;
class ACS_Pickup;
class UStaticMeshComponent;
UCLASS()
class CAIROSHADOWS_API ACS_EnemyCharacter : public ACharacter
{
    GENERATED_BODY()
public:
    ACS_EnemyCharacter();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Visual")
    TObjectPtr<UStaticMeshComponent> BodyVisual;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Visual")
    TObjectPtr<UStaticMeshComponent> HeadVisual;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Combat")
    TObjectPtr<UCS_HealthComponent> HealthComponent;

    UPROPERTY(EditDefaultsOnly, Category="Drops")
    TSubclassOf<ACS_Pickup> PickupClass;

    UPROPERTY(EditDefaultsOnly, Category="Drops", meta=(ClampMin="0.0", ClampMax="1.0"))
    float PickupDropChance = 0.45f;

protected:
    virtual void BeginPlay() override;

private:
    UFUNCTION()
    void HandleDeath();

    bool bDeathCounted = false;
};
