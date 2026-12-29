#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "CS_WeaponComponent.generated.h"

class UNiagaraSystem;

UCLASS(ClassGroup=(CairoShadows), meta=(BlueprintSpawnableComponent))
class CAIROSHADOWS_API UCS_WeaponComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UCS_WeaponComponent();
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon")
    float Damage = 25.0f;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon")
    float Range = 12000.0f;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon")
    float FireInterval = 0.14f;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon")
    int32 MagazineSize = 30;
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon")
    int32 ReserveAmmo = 120;
    UPROPERTY(BlueprintReadOnly, Category="Weapon")
    int32 AmmoInMagazine = 30;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon|VFX")
    TObjectPtr<UNiagaraSystem> MuzzleFlashEffect;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Weapon|VFX")
    TObjectPtr<UNiagaraSystem> ImpactEffect;
    UFUNCTION(BlueprintCallable, Category="Weapon")
    void Fire();
    UFUNCTION(BlueprintCallable, Category="Weapon")
    void Reload();
private:
    double LastFireTime = -1000.0;
};