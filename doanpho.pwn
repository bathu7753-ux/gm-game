#include <a_samp>
#include <streamer>
#include "YSI\y_hooks"
#include <sscanf2>

#define         DIALOG_STREETFOOD           (23440)
#define FILE_DOANPHO "doanphohaha.cfg"
#define MAX_DOANPHO 400

enum eDoAnPho {
    Float:PosX,
    Float:PosY,
    Float:PosZ,
    Float:Rot,
    ObjectID,
    Text3D:TextID
};
new DoanPho[MAX_DOANPHO][eDoAnPho];

//========== MÓN ĂN ============
enum eMonAn {
    TenMon[32],
    GiaTien,
    ChiSoNo
};

// chi m cach them ne
// dauo tiekn m ghi them dau' phay (,) xongr
// +1 vo so mon an M CẦN CHỈNH J KO DE TAO CHINH GIA
//
new const MonAn[][eMonAn] = {
    {"Mi Go",        2000, 20},
    {"Hu Tieu Go",   5000, 30},
    {"Bun Go",       6500, 40},
    {"Pho Bo",       8000, 50},
    {"Com Tam",     10000, 70},
    {"Com Suon",     15000, 100}
};
#define SO_MON_AN 6


// ================== LOAD / SAVE ==================

stock SaveDoanPho()
{
    new File:f = fopen(FILE_DOANPHO, io_write);
    if(!f) return 0;

    new line[128];
    for(new i=0;i<MAX_DOANPHO;i++)
    {
        if(DoanPho[i][PosX] != 0.0)
        {
            format(line, sizeof line, "%f %f %f %f\r\n",
                DoanPho[i][PosX],
                DoanPho[i][PosY],
                DoanPho[i][PosZ],
                DoanPho[i][Rot]
            );
            fwrite(f, line);
        }
    }
    fclose(f);
    return 1;
}

stock LoadDoanPho()
{
    new File:f = fopen(FILE_DOANPHO, io_read);
    if(!f) return 0;

    new line[128], Float:x, Float:y, Float:z, Float:r;
    while(fread(f, line))
    {
        if(!strlen(line)) continue;
        if(sscanf(line, "ffff", x, y, z, r)) continue;

        for(new i=0;i<MAX_DOANPHO;i++)
        {
            if(DoanPho[i][PosX] == 0.0)
            {
                DoanPho[i][PosX] = x;
                DoanPho[i][PosY] = y;
                DoanPho[i][PosZ] = z;
                DoanPho[i][Rot]  = r;

                DoanPho[i][ObjectID] = CreateDynamicObject(1342, x, y, z, 0.0, 0.0, r);
                DoanPho[i][TextID]   = CreateDynamic3DTextLabel("{00FF00}>> Do an duong Pho <<\n{ffffff}Su dung {FFFF00}[Y]{FFFFFF} de mua thuc an", -1, x, y, z, 20.0);
                break;
            }
        }
    }
    fclose(f);
    return 1;
}

// ================== COMMAND ADMIN ==================

CMD:doanpho(playerid, params[])
{
    if (PlayerInfo[playerid][pAdmin] < 1336)
    {
        return SendClientMessage(playerid, -1, "Cut");
    }

    new action[16], Float:customRot;
    if(sscanf(params, "s[16]F(-1.0)", action, customRot))
    {
        SendClientMessage(playerid, -1, "{00FF00}Su dung: /doanpho [create [goc]/delete]");
        return 1;
    }

    if(!strcmp(action, "create", true))
    {
        new Float:x, Float:y, Float:z, Float:ang;
        GetPlayerPos(playerid, x, y, z);

        if(customRot == -1.0) // không nhập góc → lấy hướng admin
            GetPlayerFacingAngle(playerid, ang);
        else
            ang = customRot;

        for(new i=0;i<MAX_DOANPHO;i++)
        {
            if(DoanPho[i][PosX] == 0.0)
            {
                DoanPho[i][PosX] = x;
                DoanPho[i][PosY] = y;
                DoanPho[i][PosZ] = z;
                DoanPho[i][Rot]  = ang;

                DoanPho[i][ObjectID] = CreateDynamicObject(1342, x, y, z, 0.0, 0.0, ang);
                DoanPho[i][TextID]   = CreateDynamic3DTextLabel(
                    "{00FF00}>> Do an duong Pho <<\n{ffffff}Su dung {FFFF00}[Y]{FFFFFF} de mua thuc an",
                    -1, x, y, z, 20.0
                );

                SaveDoanPho();
                new msg[128];
                format(msg, sizeof msg, "{00FF00}Da tao diem do an pho (Goc: %.1f).", ang);
                SendClientMessage(playerid, -1, msg);
                return 1;
            }
        }
        SendClientMessage(playerid, -1, "{FF0000}Da dat gioi han MAX_DOANPHO.");
    }
    else if(!strcmp(action, "delete", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        for(new i=0;i<MAX_DOANPHO;i++)
        {
            if(DoanPho[i][PosX] != 0.0 && IsPlayerInRangeOfPoint(playerid, 3.0, DoanPho[i][PosX], DoanPho[i][PosY], DoanPho[i][PosZ]))
            {
                DestroyDynamicObject(DoanPho[i][ObjectID]);
                DestroyDynamic3DTextLabel(DoanPho[i][TextID]);

                DoanPho[i][PosX] = 0.0;
                DoanPho[i][PosY] = 0.0;
                DoanPho[i][PosZ] = 0.0;
                DoanPho[i][Rot]  = 0.0;

                SaveDoanPho();
                SendClientMessage(playerid, -1, "{FF0000}Da xoa diem do an pho.");
                return 1;
            }
        }
        SendClientMessage(playerid, -1, "{FFFF00}Ban khong dung gan diem do an pho nao.");
    }
    else
    {
        SendClientMessage(playerid, -1, "{00FF00}Su dung: /doanpho [create [goc]/delete]");
    }
    return 1;
}

// ================== PLAYER MUA ==================

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(newkeys & KEY_YES)
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        for(new i=0; i < MAX_DOANPHO; i++)
        {
            if(DoanPho[i][PosX] != 0.0 && IsPlayerInRangeOfPoint(playerid, 3.0, DoanPho[i][PosX], DoanPho[i][PosY], DoanPho[i][PosZ]))
            {
                new menu_str[1500];

                // header
                strcat(menu_str, "#\tTen mon an\tGia tien\tChi so\n");

                // append từng món ăn
                for(new j=0; j<SO_MON_AN; j++)
                {
                    new line[256];
                    format(line, sizeof(line), "%d\t{00FF00}%s\t{FFFFFF}$%s\t{FFFF00}+%d no bung\n", 
                        j+1, 
                        MonAn[j][TenMon], 
                        number_format(MonAn[j][GiaTien]), 
                        MonAn[j][ChiSoNo]
                    );
                    strcat(menu_str, line);
                }

                ShowPlayerDialog(playerid, DIALOG_STREETFOOD, DIALOG_STYLE_TABLIST_HEADERS, 
                    "{FF9900}Tap Hoa Duong Pho", menu_str, "Lua chon", "X");
                return 1;
            }
        }
    }
        return 1;
}

// ================== LOAD KHI START ==================

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_STREETFOOD && response)
    {
        if(listitem >= 0 && listitem < SO_MON_AN)
        {
            new price = MonAn[listitem][GiaTien];
            new gain  = MonAn[listitem][ChiSoNo];

            if(PlayerInfo[playerid][pCash] < price)
                return SCM(playerid, COLOR_RED, "[AN PHO]{ffffff} Ban khong co du {3dcc3f}tien{FFFFFF} de mua.");


            ApplyAnimation(playerid, "FOOD", "EAT_Burger", 3.0, 1, 0, 0, 0, 0, 1);
            SetTimerEx("PressJump", 7000, false, "ii", playerid, gain);
            tientrinh(playerid, 7, "Dang an...");

            GivePlayerCash(playerid, -price);
            SendProximityMessage(playerid, 20.0, -1, "**{C2A2DA}%s da chi tra $%s va nhan duoc 1 phan %s.", 
                GetPlayerNameEx(playerid), number_format(price), MonAn[listitem][TenMon]);
        }
    }
    return 1;
}

forward PressJump(playerid, anhyeuem);
public PressJump(playerid, anhyeuem)
{
    ClearAnimations(playerid, 1);
    PlayerInfo[playerid][pHunger] += anhyeuem;
    if(PlayerInfo[playerid][pHunger] > 100) PlayerInfo[playerid][pHunger] = 100;
    PlayerInfo[playerid][pHungerTimer] = 0;
    GivePlayerHealth(playerid, float(anhyeuem));
    return 1;
}

SendProximityMessage(playerid, Float:radius, color, const text[], {Float,_}:...)
{
    static
    args,
    str[192];
    if((args = numargs()) <= 4)
    {
        foreach(new i : Player)
        {
            if(IsPlayerInRangeOfPlayer(i, playerid, radius))
            {
                SCM(i, color, text);
            }
        }
    }
    else
    {
        while(--args >= 4)
        {
            #emit LCTRL     5
            #emit LOAD.alt  args
            #emit SHL.C.alt 2
            #emit ADD.C     12
            #emit ADD
            #emit LOAD.I
            #emit PUSH.pri
        }
        #emit PUSH.S        text
        #emit PUSH.C        192
        #emit PUSH.C        str
        #emit LOAD.S.pri    8
        #emit CONST.alt     4
        #emit SUB
        #emit PUSH.pri
        #emit SYSREQ.C      format
        #emit LCTRL         5
        #emit SCTRL         4
        foreach(new i : Player)
        {
            if(IsPlayerInRangeOfPlayer(i, playerid, radius))
            {
                SCM(i, color, str);
            }
        }
        #emit RETN
    }
    return 1;
}

IsPlayerInRangeOfPlayer(playerid, giveplayerid, Float: radius) {

    new
        Float:Floats[3];

    GetPlayerPos(giveplayerid, Floats[0], Floats[1], Floats[2]);
    return IsPlayerInRangeOfPoint(playerid, radius, Floats[0], Floats[1], Floats[2]);
}