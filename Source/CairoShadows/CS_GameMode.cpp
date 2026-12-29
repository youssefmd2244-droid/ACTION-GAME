#include "CS_GameMode.h"
#include "Characters/CS_PlayerCharacter.h"

ACS_GameMode::ACS_GameMode()
{
    DefaultPawnClass = ACS_PlayerCharacter::StaticClass();
}
