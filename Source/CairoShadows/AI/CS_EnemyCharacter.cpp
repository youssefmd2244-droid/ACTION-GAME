#include "AI/CS_EnemyCharacter.h"
#include "Components/CS_HealthComponent.h"
#include "GameFramework/CharacterMovementComponent.h"

ACS_EnemyCharacter::ACS_EnemyCharacter()
{
    PrimaryActorTick.bCanEverTick = false;
    HealthComponent = CreateDefaultSubobject<UCS_HealthComponent>(TEXT("HealthComponent"));
    GetCharacterMovement()->MaxWalkSpeed = 260.0f;
    AutoPossessAI = EAutoPossessAI::PlacedInWorldOrSpawned;
}