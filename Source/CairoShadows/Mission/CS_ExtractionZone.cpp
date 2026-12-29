#include "Mission/CS_ExtractionZone.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
#include "Characters/CS_PlayerCharacter.h"
#include "CS_GameMode.h"
#include "Kismet/GameplayStatics.h"

ACS_ExtractionZone::ACS_ExtractionZone()
{
    PrimaryActorTick.bCanEverTick = false;
    TriggerBox = CreateDefaultSubobject<UBoxComponent>(TEXT("ExtractionTrigger"));
    SetRootComponent(TriggerBox);
    TriggerBox->SetBoxExtent(FVector(240.0f, 240.0f, 150.0f));
    TriggerBox->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    TriggerBox->SetCollisionObjectType(ECC_WorldDynamic);
    TriggerBox->SetCollisionResponseToAllChannels(ECR_Ignore);
    TriggerBox->SetCollisionResponseToChannel(ECC_Pawn, ECR_Overlap);

    VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ExtractionMarker"));
    VisualMesh->SetupAttachment(TriggerBox);
    VisualMesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeMesh(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (CubeMesh.Succeeded())
    {
        VisualMesh->SetStaticMesh(CubeMesh.Object);
        VisualMesh->SetRelativeScale3D(FVector(4.0f, 4.0f, 0.12f));
        VisualMesh->SetRelativeLocation(FVector(0.0f, 0.0f, -130.0f));
    }
}

void ACS_ExtractionZone::BeginPlay()
{
    Super::BeginPlay();
    TriggerBox->OnComponentBeginOverlap.AddDynamic(this, &ACS_ExtractionZone::HandleOverlap);
}

void ACS_ExtractionZone::HandleOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
    UPrimitiveComponent* OtherComponent, int32 OtherBodyIndex, bool bFromSweep,
    const FHitResult& SweepResult)
{
    if (!OtherActor || !OtherActor->IsA(ACS_PlayerCharacter::StaticClass())) return;
    if (ACS_GameMode* GameMode = Cast<ACS_GameMode>(UGameplayStatics::GetGameMode(this)))
    {
        if (GameMode->HasCompletedCombatObjective())
            GameMode->CompleteMission();
    }
}
