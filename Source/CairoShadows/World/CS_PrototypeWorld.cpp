#include "World/CS_PrototypeWorld.h"

#include "AI/CS_EnemyCharacter.h"
#include "Mission/CS_ExtractionZone.h"
#include "Pickups/CS_Pickup.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/World.h"
#include "UObject/ConstructorHelpers.h"

ACS_PrototypeWorld::ACS_PrototypeWorld()
{
    PrimaryActorTick.bCanEverTick = false;

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeAsset(
        TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (CubeAsset.Succeeded())
    {
        CubeMesh = CubeAsset.Object;
    }
}

void ACS_PrototypeWorld::BeginPlay()
{
    Super::BeginPlay();
    BuildStreet();
    SpawnMissionEnemies();

    if (GetWorld())
    {
        FActorSpawnParameters Params;
        Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        GetWorld()->SpawnActor<ACS_ExtractionZone>(ACS_ExtractionZone::StaticClass(), FVector(4550.0f, 0.0f, 150.0f), FRotator::ZeroRotator, Params);
        ACS_Pickup* HealthPickup = GetWorld()->SpawnActor<ACS_Pickup>(ACS_Pickup::StaticClass(), FVector(1050.0f, 520.0f, 115.0f), FRotator::ZeroRotator, Params);
        if (HealthPickup) HealthPickup->PickupType = ECS_PickupType::Health;
        ACS_Pickup* AmmoPickup = GetWorld()->SpawnActor<ACS_Pickup>(ACS_Pickup::StaticClass(), FVector(2450.0f, -520.0f, 115.0f), FRotator::ZeroRotator, Params);
        if (AmmoPickup) AmmoPickup->PickupType = ECS_PickupType::Ammunition;
    }
}

void ACS_PrototypeWorld::SpawnBlock(const FVector& Location, const FVector& Scale, const FName& Label)
{
    if (!GetWorld() || !CubeMesh) return;

    FActorSpawnParameters Params;
    Params.Name = Label;
    Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;

    AStaticMeshActor* Block = GetWorld()->SpawnActor<AStaticMeshActor>(
        AStaticMeshActor::StaticClass(), Location, FRotator::ZeroRotator, Params);
    if (!Block) return;

    UStaticMeshComponent* Mesh = Block->GetStaticMeshComponent();
    Mesh->SetStaticMesh(CubeMesh);
    Mesh->SetMobility(EComponentMobility::Static);
    Mesh->SetCollisionProfileName(TEXT("BlockAll"));
    Mesh->SetGenerateOverlapEvents(false);
    Block->SetActorScale3D(Scale);
}

void ACS_PrototypeWorld::BuildStreet()
{
    // One hundred metre playable street block with a broad road and sidewalks.
    SpawnBlock(FVector(0, 0, -60), FVector(100, 100, 0.5f), TEXT("World_Ground"));
    SpawnBlock(FVector(0, 0, 5), FVector(100, 5.2f, 0.08f), TEXT("Road_Main"));
    SpawnBlock(FVector(0, 610, 12), FVector(100, 1.0f, 0.12f), TEXT("Sidewalk_Left"));
    SpawnBlock(FVector(0, -610, 12), FVector(100, 1.0f, 0.12f), TEXT("Sidewalk_Right"));

    // Modular Cairo-inspired building masses; these are intentionally greybox.
    const float XPositions[] = {-4200, -2600, -900, 900, 2600, 4200};
    for (int32 Index = 0; Index < UE_ARRAY_COUNT(XPositions); ++Index)
    {
        const float X = XPositions[Index];
        const float HeightA = 7.0f + (Index % 3) * 2.0f;
        const float HeightB = 8.0f + ((Index + 1) % 3) * 2.0f;
        SpawnBlock(FVector(X, 1050, HeightA * 50.0f), FVector(5.5f, 4.0f, HeightA), FName(*FString::Printf(TEXT("Building_L_%02d"), Index + 1)));
        SpawnBlock(FVector(X + 250, -1050, HeightB * 50.0f), FVector(5.0f, 4.2f, HeightB), FName(*FString::Printf(TEXT("Building_R_%02d"), Index + 1)));
    }

    // Simple street furniture to establish scale and readable cover.
    for (int32 Index = 0; Index < 5; ++Index)
    {
        const float X = -3200.0f + Index * 1600.0f;
        SpawnBlock(FVector(X, 720, 180), FVector(0.10f, 0.10f, 3.6f), FName(*FString::Printf(TEXT("Lamp_Post_%02d"), Index + 1)));
        SpawnBlock(FVector(X, 720, 365), FVector(0.55f, 0.18f, 0.12f), FName(*FString::Printf(TEXT("Lamp_Head_%02d"), Index + 1)));
    }

    // Low cover props for the first combat encounter.
    SpawnBlock(FVector(1250, 360, 65), FVector(1.6f, 0.55f, 1.3f), TEXT("Cover_Crate_A"));
    SpawnBlock(FVector(2050, -350, 65), FVector(1.6f, 0.55f, 1.3f), TEXT("Cover_Crate_B"));
}

void ACS_PrototypeWorld::SpawnMissionEnemies()
{
    if (!GetWorld()) return;

    const FVector EnemyLocations[] = {
        FVector(1900, 120, 110),
        FVector(3100, -260, 110)
    };

    for (int32 Index = 0; Index < UE_ARRAY_COUNT(EnemyLocations); ++Index)
    {
        FActorSpawnParameters Params;
        Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        GetWorld()->SpawnActor<ACS_EnemyCharacter>(
            ACS_EnemyCharacter::StaticClass(),
            EnemyLocations[Index],
            FRotator(0.0f, 180.0f, 0.0f),
            Params);
    }
}
