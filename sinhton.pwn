// SINH TỒN
forward sinhton(playerid);
public sinhton(playerid)
{
if(GetPVarInt(playerid, "Injured") == 1)
			{

				KillEMSQueue(playerid);
   				ClearAnimations(playerid);
   				SetPlayerHealth(playerid, 100);
			}
	tientrinh(playerid, 5, "Che do sinh ton");
	SetPlayerHealth(playerid, 100.0);
	SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
	SetPlayerPos(playerid, 1479.387939, -1673.576049, 999);
	PlayAudioStreamForPlayer(playerid, "http://h.top4top.io/m_3364qt79y0.mp3");
    GivePlayerValidWeapon(playerid, 4, 60000);
    GivePlayerValidWeapon(playerid, 46, 60000);
	return 1;
}