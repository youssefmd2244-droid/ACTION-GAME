#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "CS_HUDWidget.generated.h"

class UButton;
class UCanvasPanel;
class UProgressBar;
class UTextBlock;
class UVerticalBox;

UCLASS()
class CAIROSHADOWS_API UCS_HUDWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    virtual void NativeConstruct() override;
    virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

private:
    UPROPERTY(Transient) TObjectPtr<UProgressBar> HealthBar;
    UPROPERTY(Transient) TObjectPtr<UTextBlock> HeroLabel;
    UPROPERTY(Transient) TObjectPtr<UTextBlock> HealthLabel;
    UPROPERTY(Transient) TObjectPtr<UTextBlock> AmmoLabel;
    UPROPERTY(Transient) TObjectPtr<UTextBlock> ObjectiveLabel;
    UPROPERTY(Transient) TObjectPtr<UButton> FireButton;
    UPROPERTY(Transient) TObjectPtr<UButton> ReloadButton;
    UPROPERTY(Transient) TObjectPtr<UButton> JumpButton;
    UPROPERTY(Transient) TObjectPtr<UButton> SwitchHeroButton;

    void BuildHUD();
    void RefreshHUD();
    UButton* CreateActionButton(UCanvasPanel* Canvas, const FName& Name, const FText& Caption, const FVector2D& Position);

    UFUNCTION() void HandleFireClicked();
    UFUNCTION() void HandleReloadClicked();
    UFUNCTION() void HandleJumpPressed();
    UFUNCTION() void HandleJumpReleased();
    UFUNCTION() void HandleSwitchHeroClicked();
};
