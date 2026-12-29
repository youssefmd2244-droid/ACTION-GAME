#include "UI/CS_HUDWidget.h"
#include "Blueprint/WidgetTree.h"
#include "Components/CanvasPanel.h"
#include "Components/CanvasPanelSlot.h"
#include "Components/Border.h"
#include "Components/VerticalBox.h"
#include "Components/TextBlock.h"
#include "Components/ProgressBar.h"
#include "Components/Button.h"
#include "Characters/CS_PlayerCharacter.h"
#include "Components/CS_HealthComponent.h"
#include "Components/CS_WeaponComponent.h"
#include "Player/CS_PlayerController.h"
#include "CS_GameMode.h"
#include "GameFramework/PlayerController.h"

void UCS_HUDWidget::NativeConstruct()
{
    Super::NativeConstruct();
    BuildHUD();
    RefreshHUD();
}

void UCS_HUDWidget::NativeTick(const FGeometry& MyGeometry, float InDeltaTime)
{
    Super::NativeTick(MyGeometry, InDeltaTime);
    RefreshHUD();
}

UButton* UCS_HUDWidget::CreateActionButton(UCanvasPanel* Canvas, const FName& Name, const FText& Caption, const FVector2D& Position)
{
    if (!Canvas || !WidgetTree) return nullptr;
    UButton* Button = WidgetTree->ConstructWidget<UButton>(UButton::StaticClass(), Name);
    UTextBlock* Label = WidgetTree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass(), FName(*(Name.ToString() + TEXT("_Label"))));
    Label->SetText(Caption);
    FSlateFontInfo Font = Label->GetFont();
    Font.Size = 19;
    Font.TypefaceFontName = FName("Bold");
    Label->SetFont(Font);
    Label->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    Button->SetContent(Label);
    Button->SetBackgroundColor(FLinearColor(0.025f, 0.045f, 0.065f, 0.82f));

    UCanvasPanelSlot* Slot = Canvas->AddChildToCanvas(Button);
    Slot->SetAnchors(FAnchors(1.0f, 1.0f, 1.0f, 1.0f));
    Slot->SetAlignment(FVector2D(1.0f, 1.0f));
    Slot->SetPosition(Position);
    Slot->SetSize(FVector2D(150.0f, 82.0f));
    return Button;
}

void UCS_HUDWidget::BuildHUD()
{
    if (!WidgetTree) return;
    UCanvasPanel* Canvas = WidgetTree->ConstructWidget<UCanvasPanel>(UCanvasPanel::StaticClass(), TEXT("HUDCanvas"));
    WidgetTree->RootWidget = Canvas;

    UBorder* Panel = WidgetTree->ConstructWidget<UBorder>(UBorder::StaticClass(), TEXT("StatusPanel"));
    Panel->SetBrushColor(FLinearColor(0.012f, 0.020f, 0.030f, 0.88f));
    Panel->SetPadding(FMargin(20.0f, 15.0f));
    UCanvasPanelSlot* PanelSlot = Canvas->AddChildToCanvas(Panel);
    PanelSlot->SetAnchors(FAnchors(0.0f, 0.0f, 0.0f, 0.0f));
    PanelSlot->SetAlignment(FVector2D(0.0f, 0.0f));
    PanelSlot->SetPosition(FVector2D(28.0f, 28.0f));
    PanelSlot->SetSize(FVector2D(370.0f, 205.0f));

    UVerticalBox* Stack = WidgetTree->ConstructWidget<UVerticalBox>(UVerticalBox::StaticClass(), TEXT("StatusStack"));
    Panel->SetContent(Stack);
    auto AddText = [this, Stack](const TCHAR* Name, const FText& Initial, float Size)
    {
        UTextBlock* Text = WidgetTree->ConstructWidget<UTextBlock>(UTextBlock::StaticClass(), Name);
        Text->SetText(Initial);
        FSlateFontInfo Font = Text->GetFont();
        Font.Size = Size;
        Font.TypefaceFontName = FName("Bold");
        Text->SetFont(Font);
        Text->SetColorAndOpacity(FSlateColor(FLinearColor(0.88f, 0.93f, 0.98f, 1.0f)));
        Stack->AddChildToVerticalBox(Text);
        return Text;
    };

    HeroLabel = AddText(TEXT("HeroName"), FText::FromString(TEXT("CAIRO SHADOWS  |  YOUSSEF")), 19.0f);
    HealthLabel = AddText(TEXT("HealthText"), FText::FromString(TEXT("HEALTH  100 / 100")), 13.0f);
    HealthBar = WidgetTree->ConstructWidget<UProgressBar>(UProgressBar::StaticClass(), TEXT("HealthBar"));
    HealthBar->SetFillColorAndOpacity(FLinearColor(0.72f, 0.10f, 0.08f, 1.0f));
    HealthBar->SetPercent(1.0f);
    Stack->AddChildToVerticalBox(HealthBar);
    AmmoLabel = AddText(TEXT("AmmoText"), FText::FromString(TEXT("AMMO  30 / 120")), 16.0f);
    ObjectiveLabel = AddText(TEXT("ObjectiveText"), FText::FromString(TEXT("OBJECTIVE  Eliminate hostiles")), 13.0f);

    // Touch controls are anchored to the lower-right screen edge.
    FireButton = CreateActionButton(Canvas, TEXT("FireTouchButton"), FText::FromString(TEXT("FIRE")), FVector2D(-28.0f, -28.0f));
    ReloadButton = CreateActionButton(Canvas, TEXT("ReloadTouchButton"), FText::FromString(TEXT("RELOAD")), FVector2D(-194.0f, -28.0f));
    JumpButton = CreateActionButton(Canvas, TEXT("JumpTouchButton"), FText::FromString(TEXT("JUMP")), FVector2D(-28.0f, -126.0f));
    SwitchHeroButton = CreateActionButton(Canvas, TEXT("SwitchHeroTouchButton"), FText::FromString(TEXT("SWITCH")), FVector2D(-194.0f, -126.0f));

    if (FireButton) FireButton->OnClicked.AddDynamic(this, &UCS_HUDWidget::HandleFireClicked);
    if (ReloadButton) ReloadButton->OnClicked.AddDynamic(this, &UCS_HUDWidget::HandleReloadClicked);
    if (JumpButton)
    {
        JumpButton->OnPressed.AddDynamic(this, &UCS_HUDWidget::HandleJumpPressed);
        JumpButton->OnReleased.AddDynamic(this, &UCS_HUDWidget::HandleJumpReleased);
    }
    if (SwitchHeroButton) SwitchHeroButton->OnClicked.AddDynamic(this, &UCS_HUDWidget::HandleSwitchHeroClicked);
}

void UCS_HUDWidget::HandleFireClicked()
{
    if (ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(GetOwningPlayerPawn()))
        if (UCS_WeaponComponent* Weapon = Character->GetWeaponComponent()) Weapon->Fire();
}

void UCS_HUDWidget::HandleReloadClicked()
{
    if (ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(GetOwningPlayerPawn()))
        if (UCS_WeaponComponent* Weapon = Character->GetWeaponComponent()) Weapon->Reload();
}

void UCS_HUDWidget::HandleJumpPressed()
{
    if (ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(GetOwningPlayerPawn()))
        Character->Jump();
}

void UCS_HUDWidget::HandleJumpReleased()
{
    if (ACS_PlayerCharacter* Character = Cast<ACS_PlayerCharacter>(GetOwningPlayerPawn()))
        Character->StopJumping();
}

void UCS_HUDWidget::HandleSwitchHeroClicked()
{
    if (ACS_PlayerController* PC = Cast<ACS_PlayerController>(GetOwningPlayer()))
        PC->RequestSwitchHero();
}

void UCS_HUDWidget::RefreshHUD()
{
    APlayerController* PC = GetOwningPlayer();
    ACS_PlayerCharacter* Character = PC ? Cast<ACS_PlayerCharacter>(PC->GetPawn()) : nullptr;
    if (Character)
    {
        const UCS_HealthComponent* Health = Character->GetHealthComponent();
        const UCS_WeaponComponent* Weapon = Character->GetWeaponComponent();
        const bool bYoussef = Character->GetClass()->GetName().Contains(TEXT("Youssef"));
        if (HeroLabel) HeroLabel->SetText(FText::FromString(bYoussef ? TEXT("CAIRO SHADOWS  |  YOUSSEF") : TEXT("CAIRO SHADOWS  |  TOGEET")));
        if (Health)
        {
            if (HealthBar) HealthBar->SetPercent(Health->MaxHealth > 0.0f ? Health->CurrentHealth / Health->MaxHealth : 0.0f);
            if (HealthLabel) HealthLabel->SetText(FText::FromString(FString::Printf(TEXT("HEALTH  %d / %d"), FMath::RoundToInt(Health->CurrentHealth), FMath::RoundToInt(Health->MaxHealth))));
        }
        if (Weapon && AmmoLabel) AmmoLabel->SetText(FText::FromString(FString::Printf(TEXT("AMMO  %d / %d"), Weapon->AmmoInMagazine, Weapon->ReserveAmmo)));
    }

    if (ObjectiveLabel)
    {
        const ACS_GameMode* GM = GetWorld() ? Cast<ACS_GameMode>(GetWorld()->GetAuthGameMode()) : nullptr;
        if (GM)
        {
            const FString State = GM->bMissionCompleted
                ? TEXT("MISSION COMPLETE  |  Extraction secured")
                : FString::Printf(TEXT("OBJECTIVE  Eliminate hostiles  %d / %d"), GM->CurrentKills, GM->RequiredKills);
            ObjectiveLabel->SetText(FText::FromString(State));
        }
    }
}
