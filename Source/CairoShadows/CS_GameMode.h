#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "CS_GameMode.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FCSMissionProgressChanged, int32, CurrentKills, int32, RequiredKills);
DECLARE_DYNAMIC_MULTICAST_DELEGATE(FCSMissionCompleted);

UCLASS()
class CAIROSHADOWS_API ACS_GameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    ACS_GameMode();

    virtual AActor* ChoosePlayerStart_Implementation(AController* Player) override;
    virtual void BeginPlay() override;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Mission")
    int32 RequiredKills = 2;

    UPROPERTY(BlueprintReadOnly, Category="Mission")
    int32 CurrentKills = 0;

    UPROPERTY(BlueprintReadOnly, Category="Mission")
    bool bMissionCompleted = false;

    UPROPERTY(BlueprintAssignable, Category="Mission")
    FCSMissionProgressChanged OnMissionProgressChanged;

    UPROPERTY(BlueprintAssignable, Category="Mission")
    FCSMissionCompleted OnMissionCompleted;

    UFUNCTION(BlueprintCallable, Category="Mission")
    void RegisterEnemyKilled();

    UFUNCTION(BlueprintPure, Category="Mission")
    bool HasCompletedCombatObjective() const;

    UFUNCTION(BlueprintCallable, Category="Mission")
    void CompleteMission();

private:
    UPROPERTY()
    TObjectPtr<class AActor> RuntimePrototypeWorld;
};
