#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "CS_PlayerController.generated.h"

class UCS_HUDWidget;

UCLASS()
class CAIROSHADOWS_API ACS_PlayerController : public APlayerController
{
    GENERATED_BODY()

public:
    ACS_PlayerController();

    UFUNCTION(BlueprintCallable, Category="CAIRO SHADOWS|Heroes")
    void RequestSwitchHero() { SwitchHero(); }

protected:
    virtual void SetupInputComponent() override;
    virtual void BeginPlay() override;
    virtual void OnPossess(APawn* InPawn) override;

private:
    void SwitchHero();

    UFUNCTION()
    void HandleControlledHeroDeath();
    void RespawnControlledHero();
    FTimerHandle RespawnTimerHandle;

    void CacheCurrentHeroState(APawn* Pawn);
    void RestoreHeroState(APawn* Pawn, bool bForYoussef) const;

    UPROPERTY(Transient)
    TObjectPtr<UCS_HUDWidget> RuntimeHUD;

    UPROPERTY() float YoussefHealth = 100.0f;
    UPROPERTY() int32 YoussefMagazine = 30;
    UPROPERTY() int32 YoussefReserve = 120;
    UPROPERTY() bool bHasYoussefState = false;

    UPROPERTY() float TogeetHealth = 100.0f;
    UPROPERTY() int32 TogeetMagazine = 30;
    UPROPERTY() int32 TogeetReserve = 120;
    UPROPERTY() bool bHasTogeetState = false;

    UPROPERTY(EditDefaultsOnly, Category="CAIRO SHADOWS|Heroes")
    TSubclassOf<APawn> YoussefClass;

    UPROPERTY(EditDefaultsOnly, Category="CAIRO SHADOWS|Heroes")
    TSubclassOf<APawn> TogeetClass;
};
