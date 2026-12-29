#include "Components/CS_WeaponComponent.h"
#include "Components/CS_HealthComponent.h"
#include "GameFramework/Actor.h"
#include "GameFramework/Controller.h"
#include "GameFramework/Pawn.h"
#include "Engine/World.h"
#include "NiagaraFunctionLibrary.h"
#include "NiagaraSystem.h"

UCS_WeaponComponent::UCS_WeaponComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}
void UCS_WeaponComponent::Fire()
{
    AActor* Owner = GetOwner();
    if (!Owner || AmmoInMagazine <= 0) return;
    const double Now = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0;
    if (Now - LastFireTime < FireInterval) return;
    LastFireTime = Now;
    --AmmoInMagazine;

    FVector ViewLocation;
    FRotator ViewRotation;
    if (const APawn* Pawn = Cast<APawn>(Owner); Pawn && Pawn->GetController())
        Pawn->GetController()->GetPlayerViewPoint(ViewLocation, ViewRotation);
    else
        Owner->GetActorEyesViewPoint(ViewLocation, ViewRotation);

    if (MuzzleFlashEffect && GetWorld())
        UNiagaraFunctionLibrary::SpawnSystemAtLocation(GetWorld(), MuzzleFlashEffect, ViewLocation + ViewRotation.Vector() * 55.0f, ViewRotation);

    const FVector End = ViewLocation + ViewRotation.Vector() * Range;
    FCollisionQueryParams Params(SCENE_QUERY_STAT(CairoWeaponTrace), true, Owner);
    FHitResult Hit;
    if (GetWorld() && GetWorld()->LineTraceSingleByChannel(Hit, ViewLocation, End, ECC_Visibility, Params))
    {
        if (ImpactEffect)
            UNiagaraFunctionLibrary::SpawnSystemAtLocation(GetWorld(), ImpactEffect, Hit.ImpactPoint, Hit.ImpactNormal.Rotation());
        if (UCS_HealthComponent* Health = Hit.GetActor() ? Hit.GetActor()->FindComponentByClass<UCS_HealthComponent>() : nullptr)
            Health->ApplyDamage(Damage);
    }
}
void UCS_WeaponComponent::Reload()
{
    if (AmmoInMagazine >= MagazineSize || ReserveAmmo <= 0) return;
    const int32 Needed = MagazineSize - AmmoInMagazine;
    const int32 Loaded = FMath::Min(Needed, ReserveAmmo);
    AmmoInMagazine += Loaded;
    ReserveAmmo -= Loaded;
}