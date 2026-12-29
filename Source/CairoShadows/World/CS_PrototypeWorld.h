#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CS_PrototypeWorld.generated.h"

class UStaticMesh;

/**
 * Runtime greybox for the first Cairo mission. Replace these generated blocks
 * with authored modular meshes after the map is opened in Unreal Editor.
 */
UCLASS()
class CAIROSHADOWS_API ACS_PrototypeWorld : public AActor
{
    GENERATED_BODY()

public:
    ACS_PrototypeWorld();

protected:
    virtual void BeginPlay() override;

private:
    UPROPERTY()
    TObjectPtr<UStaticMesh> CubeMesh;

    void SpawnBlock(const FVector& Location, const FVector& Scale, const FName& Label);
    void BuildStreet();
    void SpawnMissionEnemies();
};
