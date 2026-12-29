#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "CS_PlayerCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;
class UStaticMeshComponent;
class USkeletalMesh;
class USkeletalMeshComponent;
class UAnimSequence;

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
    virtual void BeginPlay() override;
    virtual void Tick(float DeltaSeconds) override;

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
    TObjectPtr<USkeletalMeshComponent> CharacterMesh;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Visual", meta=(AllowPrivateAccess="true"))
    TObjectPtr<USkeletalMesh> CharacterSkeletalMesh;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Animation", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UAnimSequence> IdleAnimation;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Animation", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UAnimSequence> WalkAnimation;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Animation", meta=(AllowPrivateAccess="true"))
    TObjectPtr<UAnimSequence> RunAnimation;

    UPROPERTY(Transient)
    TObjectPtr<UAnimSequence> CurrentVisualAnimation;

    void RefreshVisualAnimation();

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
