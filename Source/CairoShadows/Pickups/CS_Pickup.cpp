#include "Pickups/CS_Pickup.h"
#include "Characters/CS_PlayerCharacter.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "Components/SphereComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

ACS_Pickup::ACS_Pickup()
{
    PrimaryActorTick.bCanEverTick = false;

    Trigger = CreateDefaultSubobject<USphereComponent>(TEXT("PickupTrigger"));
    SetRootComponent(Trigger);
    Trigger->InitSphereRadius(105.0f);
    Trigger->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    Trigger->SetCollisionObjectType(ECC_WorldDynamic);
    Trigger->SetCollisionResponseToAllChannels(ECR_Ignore);
    Trigger->SetCollisionResponseToChannel(ECC_Pawn, ECR_Overlap);

    Visual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PickupVisual"));
    Visual->SetupAttachment(Trigger);
    Visual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Visual->SetRelativeScale3D(FVector(0.48f));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereMesh(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    if (SphereMesh.Succeeded()) Visual->SetStaticMesh(SphereMesh.Object);
}

void ACS_Pickup::BeginPlay()
{
    Super::BeginPlay();
    if (Trigger) Trigger->OnComponentBeginOverlap.AddDynamic(this, &ACS_Pickup::HandleOverlap);
}

void ACS_Pickup::HandleOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
                               UPrimitiveComponent* OtherComp, int32 OtherBodyIndex,
                               bool bFromSweep, const FHitResult& SweepResult)
{
    ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(OtherActor);
    if (!Character) return;

    if (PickupType == ECS_PickupType::Health)
    {
        UCS_HealthComponent* Health = Character->GetHealthComponent();
        if (!Health || Health->bIsDead || Health->CurrentHealth >= Health->MaxHealth) return;
        Health->RestoreHealth(HealthAmount);
        Destroy();
        return;
    }

    UCS_WeaponComponent* Weapon = Character->GetWeaponComponent();
    if (!Weapon) return;
    Weapon->ReserveAmmo += AmmoAmount;
    Destroy();
}
