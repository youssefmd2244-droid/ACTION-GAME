#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "CS_HealthComponent.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FCSHealthChanged, float, NewHealth);
DECLARE_DYNAMIC_MULTICAST_DELEGATE(FCSDeath);

UCLASS(ClassGroup=(CairoShadows), meta=(BlueprintSpawnableComponent))
class CAIROSHADOWS_API UCS_HealthComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UCS_HealthComponent();
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Health", meta=(ClampMin="1.0"))
    float MaxHealth = 100.0f;
    UPROPERTY(BlueprintReadOnly, Category="Health")
    float CurrentHealth = 100.0f;
    UPROPERTY(BlueprintReadOnly, Category="Health")
    bool bIsDead = false;
    UPROPERTY(BlueprintAssignable, Category="Health")
    FCSHealthChanged OnHealthChanged;
    UPROPERTY(BlueprintAssignable, Category="Health")
    FCSDeath OnDeath;
    UFUNCTION(BlueprintCallable, Category="Health")
    void ApplyDamage(float Amount);
    UFUNCTION(BlueprintCallable, Category="Health")
    void RestoreHealth(float Amount);
protected:
    virtual void BeginPlay() override;
};