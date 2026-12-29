#include "CS_GameMode.h"
#include "Characters/CS_YoussefCharacter.h"
#include "Player/CS_PlayerController.h"

ACS_GameMode::ACS_GameMode()
{
    DefaultPawnClass = ACS_YoussefCharacter::StaticClass();
    PlayerControllerClass = ACS_PlayerController::StaticClass();
}
