#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "CS_HUDWidget.generated.h"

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
    UPROPERTY(Transient)
    TObjectPtr<UProgressBar> HealthBar;

    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> HeroLabel;

    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> HealthLabel;

    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> AmmoLabel;

    UPROPERTY(Transient)
    TObjectPtr<UTextBlock> ObjectiveLabel;

    void BuildHUD();
    void RefreshHUD();
};
