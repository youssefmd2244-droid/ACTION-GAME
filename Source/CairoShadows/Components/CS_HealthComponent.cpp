#include "Components/CS_HealthComponent.h"
#include "GameFramework/Actor.h"

UCS_HealthComponent::UCS_HealthComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}
void UCS_HealthComponent::BeginPlay()
{
    Super::BeginPlay();
    CurrentHealth = MaxHealth;
}
void UCS_HealthComponent::ApplyDamage(float Amount)
{
    if (bIsDead || Amount <= 0.0f) return;
    CurrentHealth = FMath::Clamp(CurrentHealth - Amount, 0.0f, MaxHealth);
    OnHealthChanged.Broadcast(CurrentHealth);
    if (CurrentHealth <= 0.0f)
    {
        bIsDead = true;
        OnDeath.Broadcast();
        if (AActor* Owner = GetOwner()) Owner->SetLifeSpan(2.0f);
    }
}
void UCS_HealthComponent::RestoreHealth(float Amount)
{
    if (bIsDead || Amount <= 0.0f) return;
    CurrentHealth = FMath::Clamp(CurrentHealth + Amount, 0.0f, MaxHealth);
    OnHealthChanged.Broadcast(CurrentHealth);
}