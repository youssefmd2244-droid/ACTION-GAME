#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CS_Pickup.generated.h"

class UPrimitiveComponent;
struct FHitResult;

class USphereComponent;
class UStaticMeshComponent;

UENUM(BlueprintType)
enum class ECS_PickupType : uint8
{
    Health UMETA(DisplayName="Health"),
    Ammunition UMETA(DisplayName="Ammunition")
};

UCLASS()
class CAIROSHADOWS_API ACS_Pickup : public AActor
{
    GENERATED_BODY()

public:
    ACS_Pickup();

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Pickup")
    ECS_PickupType PickupType = ECS_PickupType::Ammunition;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Pickup", meta=(ClampMin="1.0"))
    float HealthAmount = 35.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Pickup", meta=(ClampMin="1"))
    int32 AmmoAmount = 45;

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Pickup")
    TObjectPtr<USphereComponent> Trigger;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Pickup")
    TObjectPtr<UStaticMeshComponent> Visual;

    virtual void BeginPlay() override;

private:
    UFUNCTION()
    void HandleOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
                       UPrimitiveComponent* OtherComp, int32 OtherBodyIndex,
                       bool bFromSweep, const FHitResult& SweepResult);
};
