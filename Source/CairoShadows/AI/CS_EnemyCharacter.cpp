#include "AI/CS_EnemyCharacter.h"
#include "Components/CS_HealthComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "AI/CS_EnemyAIController.h"

ACS_EnemyCharacter::ACS_EnemyCharacter()
{
    PrimaryActorTick.bCanEverTick = false;
    HealthComponent = CreateDefaultSubobject<UCS_HealthComponent>(TEXT("HealthComponent"));
    GetCharacterMovement()->MaxWalkSpeed = 260.0f;
    AutoPossessAI = EAutoPossessAI::PlacedInWorldOrSpawned;
    AIControllerClass = ACS_EnemyAIController::StaticClass();
}