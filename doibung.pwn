#include "ysi\y_hooks"

// Khai báo biến
new PlayerBar:thanh_do_doi[MAX_PLAYERS]; // Dùng mảng cho từng player
new PlayerText:pizza_icon[MAX_PLAYERS];
#define GIOI_HAN_DOI 100

new timedoibung = 0;
new doibungwarning[MAX_PLAYERS];


hook OnPlayerConnect(playerid)
{
    tao_thanh_do_doi(playerid);
    PlayerTextDrawShow(playerid, pizza_icon[playerid]);
    return 1;
}


stock tao_thanh_do_doi(playerid)
{
    // Tạo thanh đói bụng với màu nền xám
    thanh_do_doi[playerid] = CreatePlayerProgressBar(playerid, 547, 110.0, 62.4, 5, 0x808080FF, 10.0);
    SetPlayerProgressBarMaxValue(playerid, thanh_do_doi[playerid], GIOI_HAN_DOI);

    // Tạo biểu tượng pizza ở ngay cạnh thanh
    pizza_icon[playerid] = CreatePlayerTextDraw(playerid, 533.000000, 106.5000000, "HUD:radar_burgerShot");
    PlayerTextDrawFont(playerid, pizza_icon[playerid], 4);
    PlayerTextDrawLetterSize(playerid, pizza_icon[playerid], 0.600000, 2.000000);
    PlayerTextDrawTextSize(playerid, pizza_icon[playerid], 10.500000, 11.500000);
    PlayerTextDrawSetOutline(playerid, pizza_icon[playerid], 1);
    PlayerTextDrawSetShadow(playerid, pizza_icon[playerid], 0);
    PlayerTextDrawAlignment(playerid, pizza_icon[playerid], 1);
    PlayerTextDrawColor(playerid, pizza_icon[playerid], -1);
    PlayerTextDrawBackgroundColor(playerid, pizza_icon[playerid], 255);
    PlayerTextDrawBoxColor(playerid, pizza_icon[playerid], 50);
    PlayerTextDrawUseBox(playerid, pizza_icon[playerid], 1);
    PlayerTextDrawSetProportional(playerid, pizza_icon[playerid], 1);
    PlayerTextDrawSetSelectable(playerid, pizza_icon[playerid], 0);
}

task cap_nhat_do_doi[1000]()
{
    foreach(new i : Player)
    {
        new muc_do_doi = PlayerInfo[i][pHunger];

        if(timedoibung < 60)
        {
            timedoibung++;
            if(timedoibung >= 60) // 1 phust tru 1 lan
            {
                if(PlayerInfo[i][pHunger] > 0)
                {
                    PlayerInfo[i][pHunger]--;
                    if(PlayerInfo[i][pHunger] <= 0)
                    {
                        PlayerInfo[i][pHunger] = 0;
                        doibungwarning[i]++;
                        SendClientMessage(i, -1, "Ban da bi ngat vi doi bung");
                        ApplyAnimation(i, "KNIFE", "KILL_Knife_Ped_Die", 4.0, 0, 1, 1, 1, 0, 1);
                        if(doibungwarning[i] == 3)
                        {
                            SetPlayerHealth(i, 0.0);
                            doibungwarning[i] = 0;
                            SendClientMessage(i, -1, "Ban da bi chet vi doi bung");
                        }
                    }
                }
            }
        }

        // Chọn màu thanh theo mức độ đói
        new mau_sac;
        if (muc_do_doi >= 70) mau_sac = 0x00FF00FF;     // xanh lá
        else if (muc_do_doi >= 30) mau_sac = 0xFFA500FF; // cam
        else mau_sac = 0xFF0000FF;                      // đỏ

        SetPlayerProgressBarValue(i, thanh_do_doi[i], muc_do_doi);
        SetPlayerProgressBarColor(i, thanh_do_doi[i], mau_sac);
        ShowPlayerProgressBar(i, thanh_do_doi[i]);
    }
    return 1;
}
