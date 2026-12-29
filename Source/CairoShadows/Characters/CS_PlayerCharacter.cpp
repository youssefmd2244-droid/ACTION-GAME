#include "Characters/CS_PlayerCharacter.h"
#include "Camera/CameraComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/Controller.h"
#include "Components/InputComponent.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Components/SkeletalMeshComponent.h"
#include "Animation/AnimSequence.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"

ACS_PlayerCharacter::ACS_PlayerCharacter()
{
    PrimaryActorTick.bCanEverTick = true;

    bUseControllerRotationPitch = false;
    bUseControllerRotationYaw = false;
    bUseControllerRotationRoll = false;

    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 520.0f, 0.0f);
    GetCharacterMovement()->JumpZVelocity = 620.0f;
    GetCharacterMovement()->AirControl = 0.30f;
    GetCharacterMovement()->MaxWalkSpeed = 430.0f;
    GetCharacterMovement()->BrakingDecelerationWalking = 1900.0f;

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength = 340.0f;
    CameraBoom->SocketOffset = FVector(0.0f, 58.0f, 68.0f);
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bDoCollisionTest = true;
    CameraBoom->ProbeSize = 14.0f;
    CameraBoom->ProbeChannel = ECC_Camera;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;

    GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);

    CharacterMesh = CreateDefaultSubobject<USkeletalMeshComponent>(TEXT("CharacterSkeletalMesh"));
    CharacterMesh->SetupAttachment(GetCapsuleComponent());
    CharacterMesh->SetRelativeLocation(FVector(0.0f, 0.0f, -96.0f));
    CharacterMesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    CharacterMesh->SetVisibility(false, true);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeAsset(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereAsset(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    BodyVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("BlockoutBody"));
    BodyVisual->SetupAttachment(GetCapsuleComponent());
    BodyVisual->SetRelativeScale3D(FVector(0.55f, 0.38f, 0.82f));
    BodyVisual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    if (CubeAsset.Succeeded()) BodyVisual->SetStaticMesh(CubeAsset.Object);

    HeadVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("BlockoutHead"));
    HeadVisual->SetupAttachment(GetCapsuleComponent());
    HeadVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 91.0f));
    HeadVisual->SetRelativeScale3D(FVector(0.34f));
    HeadVisual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    if (SphereAsset.Succeeded()) HeadVisual->SetStaticMesh(SphereAsset.Object);
    HealthComponent = CreateDefaultSubobject<UCS_HealthComponent>(TEXT("HealthComponent"));
    WeaponComponent = CreateDefaultSubobject<UCS_WeaponComponent>(TEXT("WeaponComponent"));
}

void ACS_PlayerCharacter::BeginPlay()
{
    Super::BeginPlay();
    if (CharacterMesh && CharacterSkeletalMesh)
    {
        CharacterMesh->SetSkeletalMesh(CharacterSkeletalMesh);
        CharacterMesh->SetVisibility(true, true);
        if (BodyVisual) BodyVisual->SetVisibility(false, true);
        if (HeadVisual) HeadVisual->SetVisibility(false, true);
        CharacterMesh->SetAnimationMode(EAnimationMode::AnimationSingleNode);
        RefreshVisualAnimation();
    }
}

void ACS_PlayerCharacter::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    RefreshVisualAnimation();
}

void ACS_PlayerCharacter::RefreshVisualAnimation()
{
    if (!CharacterMesh || !CharacterMesh->GetSkeletalMeshAsset()) return;
    const float Speed = GetVelocity().Size2D();
    UAnimSequence* Desired = Speed < 8.0f ? IdleAnimation : (Speed > 300.0f ? RunAnimation : WalkAnimation);
    if (Desired && Desired != CurrentVisualAnimation)
    {
        CurrentVisualAnimation = Desired;
        CharacterMesh->SetAnimationMode(EAnimationMode::AnimationSingleNode);
        CharacterMesh->SetAnimation(Desired);
        CharacterMesh->Play(true);
    }
}

void ACS_PlayerCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);

    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis("MoveForward", this, &ACS_PlayerCharacter::MoveForward);
    PlayerInputComponent->BindAxis("MoveRight", this, &ACS_PlayerCharacter::MoveRight);
    PlayerInputComponent->BindAxis("Turn", this, &APawn::AddControllerYawInput);
    PlayerInputComponent->BindAxis("LookUp", this, &APawn::AddControllerPitchInput);
    PlayerInputComponent->BindAction("Jump", IE_Pressed, this, &ACharacter::Jump);
    PlayerInputComponent->BindAction("Jump", IE_Released, this, &ACharacter::StopJumping);
    PlayerInputComponent->BindAction("Fire", IE_Pressed, this, &ACS_PlayerCharacter::FireWeapon);
    PlayerInputComponent->BindAction("Reload", IE_Pressed, this, &ACS_PlayerCharacter::ReloadWeapon);
}

void ACS_PlayerCharacter::MoveForward(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X), Value);
    }
}

void ACS_PlayerCharacter::MoveRight(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y), Value);
    }
}

void ACS_PlayerCharacter::TurnCamera(float Value)
{
    AddControllerYawInput(Value);
}

void ACS_PlayerCharacter::LookUpCamera(float Value)
{
    AddControllerPitchInput(Value);
}

void ACS_PlayerCharacter::FireWeapon()
{
    if (WeaponComponent) WeaponComponent->Fire();
}

void ACS_PlayerCharacter::ReloadWeapon()
{
    if (WeaponComponent) WeaponComponent->Reload();
}
