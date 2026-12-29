#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CS_ExtractionZone.generated.h"

class UBoxComponent;
class UStaticMeshComponent;

UCLASS()
class CAIROSHADOWS_API ACS_ExtractionZone : public AActor
{
    GENERATED_BODY()
public:
    ACS_ExtractionZone();

protected:
    virtual void BeginPlay() override;

    UPROPERTY(VisibleAnywhere, Category="Mission")
    TObjectPtr<UBoxComponent> TriggerBox;

    UPROPERTY(VisibleAnywhere, Category="Mission")
    TObjectPtr<UStaticMeshComponent> VisualMesh;

private:
    UFUNCTION()
    void HandleOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
        UPrimitiveComponent* OtherComponent, int32 OtherBodyIndex, bool bFromSweep,
        const FHitResult& SweepResult);
};
