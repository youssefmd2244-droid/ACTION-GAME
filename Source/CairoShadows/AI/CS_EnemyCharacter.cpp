#include "AI/CS_EnemyCharacter.h"
#include "Pickups/CS_Pickup.h"
#include "Components/CS_HealthComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "AI/CS_EnemyAIController.h"
#include "CS_GameMode.h"
#include "Kismet/GameplayStatics.h"

ACS_EnemyCharacter::ACS_EnemyCharacter()
{
    PrimaryActorTick.bCanEverTick = false;
    HealthComponent = CreateDefaultSubobject<UCS_HealthComponent>(TEXT("HealthComponent"));
    GetCharacterMovement()->MaxWalkSpeed = 260.0f;
    AutoPossessAI = EAutoPossessAI::PlacedInWorldOrSpawned;
    AIControllerClass = ACS_EnemyAIController::StaticClass();
    PickupClass = ACS_Pickup::StaticClass();
}

void ACS_EnemyCharacter::BeginPlay()
{
    Super::BeginPlay();
    if (HealthComponent)
        HealthComponent->OnDeath.AddDynamic(this, &ACS_EnemyCharacter::HandleDeath);
}

void ACS_EnemyCharacter::HandleDeath()
{
    if (bDeathCounted) return;
    bDeathCounted = true;
    if (ACS_GameMode* GameMode = Cast<ACS_GameMode>(UGameplayStatics::GetGameMode(this)))
        GameMode->RegisterEnemyKilled();

    if (GetWorld() && PickupClass && FMath::FRand() <= PickupDropChance)
    {
        const FVector DropLocation = GetActorLocation() + FVector(0.0f, 0.0f, 35.0f);
        ACS_Pickup* Drop = GetWorld()->SpawnActor<ACS_Pickup>(PickupClass, DropLocation, FRotator::ZeroRotator);
        if (Drop)
            Drop->PickupType = FMath::RandBool() ? ECS_PickupType::Health : ECS_PickupType::Ammunition;
    }
}
