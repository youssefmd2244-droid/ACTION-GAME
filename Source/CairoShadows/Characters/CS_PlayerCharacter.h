#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "CS_PlayerCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;
class UStaticMeshComponent;

UCLASS()
class CAIROSHADOWS_API ACS_PlayerCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    ACS_PlayerCharacter();

    UCS_HealthComponent* GetHealthComponent() const { return HealthComponent; }
    UCS_WeaponComponent* GetWeaponComponent() const { return WeaponComponent; }

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void TurnCamera(float Value);
    void LookUpCamera(float Value);

private:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera", meta=(AllowPrivateAccess="true"))
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UCameraComponent> FollowCamera;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Visual", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UStaticMeshComponent> BodyVisual;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Visual", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UStaticMeshComponent> HeadVisual;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Combat", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UCS_HealthComponent> HealthComponent;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Combat", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UCS_WeaponComponent> WeaponComponent;

    void FireWeapon();
    void ReloadWeapon();
};
