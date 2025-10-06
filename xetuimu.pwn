//diemdanh
#include <YSI\y_hooks>

#define TUIMU_DIA         (6340)

// ================================ ĐỔI QUÀ =============================
#define XETUIMU_VEHICLE   1
#define XETUIMU_GUN       2
#define XETUIMU_MATERIAL  3
#define XETUIMU_MONEY     4
#define XETUIMU_MATUY     5
#define XETUIMU_VIP       6
#define XETUIMU_SAO       7

enum XTMReward {
    rewardName[64],   // Ten phan thuong
    rewardType,       // Loai phan thuong
    rewardValue1,     // Gia tri chinh (vd: ID xe, ID sung, so tien,...)
    rewardValue2,     // Gia tri phu (vd: so dan, so vat lieu,...)
    XTM_TILE         // Ti le quay ra
};

#define MAX_XETUIMU 12
new XTMGIFT[MAX_XETUIMU][XTMReward] = {
    { "200,000 Vat Lieu",   	XETUIMU_MATERIAL, 0, 200000,	1},
    { "1 Vu khi ngau nhien",	XETUIMU_GUN,	 24,	 34,	1},
    { "99 SAO",					XETUIMU_SAO, 		0,	 99,	1},
    { "50 POT hoac CRACK",		XETUIMU_MATUY,	  0,	 50,	1},
    { "1 Chiec xe Huntley",		XETUIMU_VEHICLE, 579,	  0,	2},
    { "1 Chiec xe Monster",		XETUIMU_VEHICLE, 579,	  0,	2},
    { "1 Chiec xe Bullet",		XETUIMU_VEHICLE, 541,	  0,	2},
    { "1 Chiec xe Dumper",		XETUIMU_VEHICLE, 406,	  0,	5},
    { "1 Chiec xe Sultan",		XETUIMU_VEHICLE, 560,	  0,	5},
    { "1 Chiec xe Maverick",	XETUIMU_VEHICLE, 487,	  0,	5},
    { "1 VIP GOLD 7 ngay",		XETUIMU_VIP,	   0,	  0,	3},
    { "Nhan tien random",		XETUIMU_MONEY,200000, 1800000,	4}
};

stock GetRandomRewardIndex()
{
    // Bảng trọng số theo độ khó
    new weight[] = { 50, 20, 15, 10, 5 };

    // Tính tổng trọng số
    new totalWeight = 0;
    for (new i = 0; i < MAX_XETUIMU; i++)
    {
        totalWeight += weight[XTMGIFT[i][XTM_TILE] - 1];
    }

    // Random trong khoảng tổng
    new r = random(totalWeight);

    // Xác định index trúng
    new cumulative = 0;
    for (new i = 0; i < MAX_XETUIMU; i++)
    {
        cumulative += weight[XTMGIFT[i][XTM_TILE] - 1];
        if (r < cumulative)
            return i;
    }
    return 0; // fallback
}


// ======================== STOCK HÀM TRAO QUÀ NGẪU NHIÊN ========================
stock GiveRandomReward(playerid)
{
    if (PlayerInfo[playerid][pluotquay] <= 0) 
        return SCM(playerid, -1, "{ffff00}[XE TUI MU]: {ffffff}Ban can toi thieu 1 ve de quay.");

    PlayerInfo[playerid][pluotquay]--;

    new phanthuongne[512];

    new rand = GetRandomRewardIndex();

    switch (XTMGIFT[rand][rewardType])
    {
        case XETUIMU_VEHICLE:
        {
            new Float:x, Float:y, Float:z;
            GetPlayerPos(playerid, x, y, z);
            CreatePlayerVehicle(
                playerid, 
                GetPlayerFreeVehicleId(playerid), 
                XTMGIFT[rand][rewardValue1], 
                x - 5.0, y, z, 
                0.0, 
                1, 1, 
                2000000, 
                GetPlayerVirtualWorld(playerid), 
                GetPlayerInterior(playerid)
            );
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), XTMGIFT[rand][rewardName]);
        }

        case XETUIMU_GUN:
        {
        	new value = random(XTMGIFT[rand][rewardValue2] - XTMGIFT[rand][rewardValue1] + 1) + XTMGIFT[rand][rewardValue1];
            GivePlayerValidWeapon(playerid, value, 20000);
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), GetWeaponNameEx(value));
        }

        case XETUIMU_MATERIAL:
        {
            PlayerInfo[playerid][pMats] += XTMGIFT[rand][rewardValue2];
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), XTMGIFT[rand][rewardName]);
        }

    	case XETUIMU_SAO:
        {
            PlayerInfo[playerid][pSao] += XTMGIFT[rand][rewardValue2];
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), XTMGIFT[rand][rewardName]);
        }

        case XETUIMU_MONEY:
        {
        	new tien = XTMGIFT[rand][rewardValue1] + random(XTMGIFT[rand][rewardValue2]);
            GivePlayerCash(playerid, tien);
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), number_format(tien));
        }
    	case XETUIMU_MATUY:
        {
        	new qua[32], a = random(1);
        	if(a == 0)
        	{
        		qua = "POT";
            	PlayerInfo[playerid][pPot] += XTMGIFT[rand][rewardValue2];
        	}
        	else
        	{
        		qua = "CRACK";
            	PlayerInfo[playerid][pCrack] += XTMGIFT[rand][rewardValue2];
        	}
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%d %s.",
                GetPlayerNameEx(playerid), XTMGIFT[rand][rewardValue2], qua);
        }
    	case XETUIMU_VIP:
        {
        	PlayerInfo[playerid][pGVIPVoucher]++;
            SMA(-1, "{00ff00}[XE TUI MU]: {ffff00}%s {ffffff}da {ff0000}Xe tui mu{ffffff} va nhan duoc {00ff00}%s.",
                GetPlayerNameEx(playerid), XTMGIFT[rand][rewardName]);
        }
    }


    format(phanthuongne, sizeof(phanthuongne), 
    	"{00ff00}Ten: %s{ffffff}\n\
    	{ffff00}Tui mu: {ffffff}%s\n\n\
    	>> Ban co muon {00ff00}tiep tuc xe tui mu{ffffff} nua khong ?", GetPlayerNameEx(playerid), XTMGIFT[rand][rewardName]);
    ShowPlayerDialog(playerid, TUIMU_DIA, DIALOG_STYLE_MSGBOX, "DAY LA PHAN QUA TRONG TUI MU CUA BAN:", phanthuongne, "Tiep tuc xe", "Huy bo");
    return 1;
}

stock tattuimu(playerid)
{
	for(new i = 0; i < 15; i++)
        {
            PlayerTextDrawHide(playerid, DiemDanhTD[playerid][i]);
        }

        PlayerTextDrawHide(playerid, Chu[playerid]);
        PlayerTextDrawHide(playerid, TatDiemDanh[playerid]);
        PlayerTextDrawHide(playerid, HinhNen[playerid]);

        CancelSelectTextDraw(playerid);
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	if (dialogid == TUIMU_DIA && response)
    {
    	cmd_xetuimu(playerid);
    }
	return 1;
}

CMD:xetuimu(playerid)
{
	for(new i = 0; i < 15; i++)
	{
		PlayerTextDrawShow(playerid, DiemDanhTD[playerid][i]);
	}
	PlayerTextDrawShow(playerid, TatDiemDanh[playerid]);
	PlayerTextDrawShow(playerid, Chu[playerid]);
	PlayerTextDrawShow(playerid, HinhNen[playerid]);
	SelectTextDraw(playerid, 0x99999999);
	return 1;
}
hook OnPlayerConnect(playerid)
{
	Loadtdxetuimu(playerid);
	return 1;
}

CMD:setluotquay(playerid, params[])
{
    if(PlayerInfo[playerid][pAdmin] < 99999 && PlayerInfo[playerid][pShopTech] != 3)
        return 0;

    new szMessage[128], Player, Amount;

    if(sscanf(params, "ud", Player, Amount))
        return SendClientMessageEx(playerid, COLOR_GREY, "SU DUNG: /setluotquay [Player] [Amount]");

    if(!IsPlayerConnected(Player))
        return SendClientMessageEx(playerid, COLOR_GREY, "Nguoi choi khong hop le.");

    PlayerInfo[Player][pluotquay] = Amount;

    format(szMessage, sizeof(szMessage), "Ban da cho %s %s luot quay.", GetPlayerNameEx(Player), number_format(Amount));
    SendClientMessageEx(playerid, COLOR_CYAN, szMessage);
    return 1;
}

stock Loadtdxetuimu(playerid)
{
	//diemdanh
	HinhNen[playerid] = CreatePlayerTextDraw(playerid, 150.000000, 100.000000, "hub:REW");
	PlayerTextDrawFont(playerid, HinhNen[playerid], 4);
	PlayerTextDrawLetterSize(playerid, HinhNen[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, HinhNen[playerid], 320.000000, 250.000000);
	PlayerTextDrawSetOutline(playerid, HinhNen[playerid], 1);
	PlayerTextDrawSetShadow(playerid, HinhNen[playerid], 0);
	PlayerTextDrawAlignment(playerid, HinhNen[playerid], 1);
	PlayerTextDrawColor(playerid, HinhNen[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, HinhNen[playerid], 255);
	PlayerTextDrawBoxColor(playerid, HinhNen[playerid], 50);
	PlayerTextDrawUseBox(playerid, HinhNen[playerid], 1);
	PlayerTextDrawSetProportional(playerid, HinhNen[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, HinhNen[playerid], 0);

	TatDiemDanh[playerid] = CreatePlayerTextDraw(playerid, 470.000000, 130.000000, "X");
	PlayerTextDrawFont(playerid, TatDiemDanh[playerid], 2);
	PlayerTextDrawLetterSize(playerid, TatDiemDanh[playerid], 0.500000, 1.750000);
	PlayerTextDrawTextSize(playerid, TatDiemDanh[playerid], 16.500000, 90.500000);
	PlayerTextDrawSetOutline(playerid, TatDiemDanh[playerid], 1);
	PlayerTextDrawSetShadow(playerid, TatDiemDanh[playerid], 0);
	PlayerTextDrawAlignment(playerid, TatDiemDanh[playerid], 2);
	PlayerTextDrawColor(playerid, TatDiemDanh[playerid], -16776961);
	PlayerTextDrawBackgroundColor(playerid, TatDiemDanh[playerid], 255);
	PlayerTextDrawBoxColor(playerid, TatDiemDanh[playerid], 200);
	PlayerTextDrawUseBox(playerid, TatDiemDanh[playerid], 0);
	PlayerTextDrawSetProportional(playerid, TatDiemDanh[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, TatDiemDanh[playerid], 1);

	Chu[playerid] = CreatePlayerTextDraw(playerid, 150.000000, 130.000000, "CHON 1 HOP TUI MU BAT KI DE XE");
	PlayerTextDrawFont(playerid, Chu[playerid], 1);
	PlayerTextDrawLetterSize(playerid, Chu[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, Chu[playerid], 470.000000, 500.000000);
	PlayerTextDrawSetOutline(playerid, Chu[playerid], 1);
	PlayerTextDrawSetShadow(playerid, Chu[playerid], 0);
	PlayerTextDrawAlignment(playerid, Chu[playerid], 1);
	PlayerTextDrawColor(playerid, Chu[playerid], 852308735);
	PlayerTextDrawBackgroundColor(playerid, Chu[playerid], -1);
	PlayerTextDrawBoxColor(playerid, Chu[playerid], 50);
	PlayerTextDrawUseBox(playerid, Chu[playerid], 0);
	PlayerTextDrawSetProportional(playerid, Chu[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, Chu[playerid], 0);

	DiemDanhTD[playerid][0] = CreatePlayerTextDraw(playerid, 150.000000, 165.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][0], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][0], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][0], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][0], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][0], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][0], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][0], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][0], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][0], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][0], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][0], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][0], 1, 1);

	DiemDanhTD[playerid][1] = CreatePlayerTextDraw(playerid, 230.000000, 165.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][1], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][1], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][1], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][1], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][1], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][1], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][1], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][1], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][1], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][1], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][1], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][1], 1, 1);

	DiemDanhTD[playerid][2] = CreatePlayerTextDraw(playerid, 310.000000, 165.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][2], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][2], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][2], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][2], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][2], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][2], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][2], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][2], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][2], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][2], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][2], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][2], 1, 1);

	DiemDanhTD[playerid][3] = CreatePlayerTextDraw(playerid, 390.000000, 165.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][3], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][3], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][3], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][3], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][3], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][3], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][3], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][3], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][3], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][3], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][3], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][3], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][3], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][3], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][3], 1, 1);

	DiemDanhTD[playerid][4] = CreatePlayerTextDraw(playerid, 150.000000, 250.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][4], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][4], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][4], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][4], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][4], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][4], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][4], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][4], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][4], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][4], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][4], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][4], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][4], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][4], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][4], 1, 1);

	DiemDanhTD[playerid][5] = CreatePlayerTextDraw(playerid, 230.000000, 250.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][5], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][5], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][5], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][5], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][5], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][5], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][5], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][5], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][5], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][5], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][5], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][5], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][5], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][5], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][5], 1, 1);

	DiemDanhTD[playerid][6] = CreatePlayerTextDraw(playerid, 310.000000, 250.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][6], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][6], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][6], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][6], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][6], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][6], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][6], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][6], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][6], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][6], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][6], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][6], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][6], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][6], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][6], 1, 1);

	DiemDanhTD[playerid][7] = CreatePlayerTextDraw(playerid, 390.000000, 250.000000, "MY_BUTTON");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][7], 5);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][7], 0.258332, 1.750000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][7], 80.000000, 80.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][7], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][7], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][7], 2);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][7], -1);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][7], 60);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][7], 200);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][7], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][7], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][7], 1);
	PlayerTextDrawSetPreviewModel(playerid, DiemDanhTD[playerid][7], 19056);
	PlayerTextDrawSetPreviewRot(playerid, DiemDanhTD[playerid][7], -10.000000, 0.000000, 0.000000, 0.800000);
	PlayerTextDrawSetPreviewVehCol(playerid, DiemDanhTD[playerid][7], 1, 1);

	DiemDanhTD[playerid][8] = CreatePlayerTextDraw(playerid, 150.000000, 135.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][8], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][8], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][8], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][8], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][8], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][8], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][8], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][8], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][8], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][8], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][8], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][8], 0);

	DiemDanhTD[playerid][9] = CreatePlayerTextDraw(playerid, 230.000000, 135.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][9], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][9], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][9], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][9], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][9], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][9], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][9], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][9], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][9], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][9], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][9], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][9], 0);

	DiemDanhTD[playerid][10] = CreatePlayerTextDraw(playerid, 310.000000, 135.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][10], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][10], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][10], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][10], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][10], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][10], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][10], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][10], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][10], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][10], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][10], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][10], 0);

	DiemDanhTD[playerid][11] = CreatePlayerTextDraw(playerid, 460.000000, 135.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][11], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][11], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][11], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][11], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][11], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][11], 3);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][11], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][11], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][11], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][11], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][11], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][11], 0);

	DiemDanhTD[playerid][12] = CreatePlayerTextDraw(playerid, 150.000000, 328.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][12], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][12], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][12], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][12], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][12], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][12], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][12], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][12], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][12], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][12], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][12], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][12], 0);

	DiemDanhTD[playerid][13] = CreatePlayerTextDraw(playerid, 230.000000, 328.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][13], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][13], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][13], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][13], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][13], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][13], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][13], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][13], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][13], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][13], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][13], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][13], 0);

	DiemDanhTD[playerid][14] = CreatePlayerTextDraw(playerid, 310.000000, 328.000000, "");
	PlayerTextDrawFont(playerid, DiemDanhTD[playerid][14], 1);
	PlayerTextDrawLetterSize(playerid, DiemDanhTD[playerid][14], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, DiemDanhTD[playerid][14], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, DiemDanhTD[playerid][14], 1);
	PlayerTextDrawSetShadow(playerid, DiemDanhTD[playerid][14], 0);
	PlayerTextDrawAlignment(playerid, DiemDanhTD[playerid][14], 1);
	PlayerTextDrawColor(playerid, DiemDanhTD[playerid][14], -65281);
	PlayerTextDrawBackgroundColor(playerid, DiemDanhTD[playerid][14], 255);
	PlayerTextDrawBoxColor(playerid, DiemDanhTD[playerid][14], 50);
	PlayerTextDrawUseBox(playerid, DiemDanhTD[playerid][14], 0);
	PlayerTextDrawSetProportional(playerid, DiemDanhTD[playerid][14], 1);
	PlayerTextDrawSetSelectable(playerid, DiemDanhTD[playerid][14], 0);
}