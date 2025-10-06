#include "ysi\y_hooks"

#define LUA_MAX_HAT       10
#define LUA_GIA_MUA       10000
#define LUA_GIA_BAN       12500
#define LUA_KHOANGCACH    1.5
#define LUA_THOIGIAN_GIEO 3000 // 3 giây
#define LUA_THOIGIAN_HOACH 3000 // 3 giây
#define GIA_MUA_PHANBON   500
#define GIA_MUA_TUOINUOC  300
#define THOIGIAN_GIAM_BONPHAN 60
#define THOIGIAN_GIAM_TUOINUOC 30

#define         DIALOG_TRONGLUA           (23422)
#define         DIALOG_NHAPSOLUONG           (23423)
#define         DIALOG_LUAINFO           (23424) 
#define         DIALOG_ADMIN_LUA           (23425)
#define         DIALOG_ADMIN_INPUT           (23426)

#define MAX_CAY 100

// Vị trí ruộng
#define GOC_A_X  (-333.70)
#define GOC_A_Y  (-1434.76)
#define GOC_B_X  (-326.88)
#define GOC_B_Y  (-1312.28)
#define GOC_C_X  (-160.17)
#define GOC_C_Y  (-1298.69)
#define GOC_D_X  (-158.59)
#define GOC_D_Y  (-1416.77)

enum CayLuaInfo
{
    cObject,
    Text3D:cLabel,
    cGiaiDoan,     // 0 = hat, 1 = cay, -1 = het
    cChuSoHuu,
    cThoiGianCon,
    Float:cPosX,
    Float:cPosY,
    Float:cPosZ,
    cTimer,
    cModelHat,     // model hat rieng
    cModelCay,      // model cay rieng
    bool:cDaTuoiBon // đã được tưới hoặc bón phân chưa
}

new TL_option[MAX_PLAYERS]; // lưu hành động hiện tại (Mua/Bán)
new AdminAction[MAX_PLAYERS];

new LUA_THOIGIAN_MOC = 180;
new LUA_THOIGIAN_HEO = 180;
new CayLua[MAX_CAY][CayLuaInfo];
new bool:DangGieo[MAX_PLAYERS];
new bool:DangThuHoach[MAX_PLAYERS];
new cayluadanghoatdong;

new Float:polyX[4];
new Float:polyY[4];
new NextCayID = 0; // ID tăng dần cho cây mới

// Biến cho admin
new GiaMuaHat = LUA_GIA_MUA;
new GiaBanLua = LUA_GIA_BAN;
new ThoiGianGiamBonPhan = THOIGIAN_GIAM_BONPHAN;
new ThoiGianGiamTuoiNuoc = THOIGIAN_GIAM_TUOINUOC;

hook OnGameModeInit()
{
    CreateActor(1+random(299), -365.76, -1414.54, 25.72, 0.0);
    CreateDynamic3DTextLabel("{00FF00}NPC Trong Lua\n{FFFFFF}(( Bam Y de tuong tac ))", 0xFFFFFFFF, -365.76, -1414.54, 25.72, 10.0);
    new i;
    for(i = 0; i < MAX_CAY; i++)
    {
        CayLua[i][cObject] = INVALID_OBJECT_ID;
        CayLua[i][cLabel] = Text3D:INVALID_3DTEXT_ID;
        CayLua[i][cGiaiDoan] = -1;
        CayLua[i][cChuSoHuu] = INVALID_PLAYER_ID;
        CayLua[i][cThoiGianCon] = 0;
        CayLua[i][cPosX] = 0.0;
        CayLua[i][cPosY] = 0.0;
        CayLua[i][cPosZ] = 0.0;
        CayLua[i][cTimer] = 0;
        CayLua[i][cModelHat] = 682;
        CayLua[i][cModelCay] = 861;
        CayLua[i][cDaTuoiBon] = false;
    }
    cayluadanghoatdong = 0;

    polyX[0] = GOC_A_X; polyY[0] = GOC_A_Y;
    polyX[1] = GOC_B_X; polyY[1] = GOC_B_Y;
    polyX[2] = GOC_C_X; polyY[2] = GOC_C_Y;
    polyX[3] = GOC_D_X; polyY[3] = GOC_D_Y;
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    ResetLua(playerid);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    ResetLua(playerid);
    return 1;
}

stock ResetLua(playerid)
{
    new i;
    for(i = 0; i < MAX_CAY; i++)
    {
        if(CayLua[i][cChuSoHuu] == playerid && CayLua[i][cGiaiDoan] != -1)
        {
            if(IsValidDynamicObject(CayLua[i][cObject]))
                DestroyDynamicObject(CayLua[i][cObject]);
            if(IsValidDynamic3DTextLabel(CayLua[i][cLabel]))
                DestroyDynamic3DTextLabel(CayLua[i][cLabel]);
            if(CayLua[i][cTimer] != 0)
                KillTimer(CayLua[i][cTimer]);
            CayLua[i][cGiaiDoan] = -1;
            CayLua[i][cChuSoHuu] = INVALID_PLAYER_ID;
            CayLua[i][cThoiGianCon] = 0;
            CayLua[i][cDaTuoiBon] = false;
        }
    }
    
    DangGieo[playerid] = false;
    DangThuHoach[playerid] = false;
}

stock PointInPolygon(Float:x, Float:y)
{
    new inside = 0, i, j = 3;
    for(i = 0; i < 4; i++)
    {
        if ( ((polyY[i] > y) != (polyY[j] > y)) &&
             (x < (polyX[j] - polyX[i]) * (y - polyY[i]) / (polyY[j] - polyY[i]) + polyX[i]) )
            inside = !inside;
        j = i;
    }
    return inside;
}

stock TrongKhuVucLua(Float:x, Float:y)
{
    return PointInPolygon(x,y);
}

// ================== MUA/GIEO HẠT ==================

CMD:gieohat(playerid, params[])
{
    if(PlayerInfo[playerid][pSohat] <= 0)
        return SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong co hat giong de gieo.");
    if(DangGieo[playerid])
        return SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban dang gieo hat, vui long doi.");

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    if(!TrongKhuVucLua(x,y))
        return SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban phai dung trong ruong lua de gieo.");

    new i;
    for(i = 0; i < MAX_CAY; i++)
    {
        if(IsPlayerInRangeOfPoint(playerid, 2.0, CayLua[i][cPosX], CayLua[i][cPosY], CayLua[i][cPosZ]))
            return SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban phai gieo cach nhau toi thieu 2m nhe.");
    }


    DangGieo[playerid] = true;
    tientrinh(playerid, floatround(LUA_THOIGIAN_GIEO / 1000), "Dang gieo hat...");
    ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.0, 0, 0, 0, 0, 0);
    SetTimerEx("HoanTatGieo", LUA_THOIGIAN_GIEO, false, "i", playerid);
    return 1;
}

forward HoanTatGieo(playerid);
public HoanTatGieo(playerid)
{
    DangGieo[playerid] = false;
    ClearAnimations(playerid);

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    if(!TrongKhuVucLua(px,py))
    {
        SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Khong the gieo: ban khong o ruong lua.");
        return 1;
    }

    // tìm slot trống đầu tiên
    new id;
    for(id = 0; id < MAX_CAY; id++)
        if(CayLua[id][cGiaiDoan] == -1) break;

    if(id == MAX_CAY)
    {
        SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ruong lua da day, khong the gieo them.");
        return 1;
    }

    cayluadanghoatdong++;

    // cài đặt thông tin cây
    CayLua[id][cPosX] = px;
    CayLua[id][cPosY] = py;
    CayLua[id][cPosZ] = pz-1;
    CayLua[id][cGiaiDoan] = 0;
    CayLua[id][cChuSoHuu] = playerid;
    CayLua[id][cThoiGianCon] = LUA_THOIGIAN_MOC;
    CayLua[id][cDaTuoiBon] = false;

    CayLua[id][cModelHat] = 682;
    CayLua[id][cModelCay] = 861;

    // tạo object hạt
    CayLua[id][cObject] = CreateDynamicObject(CayLua[id][cModelHat], px, py, pz-1, 0.0, 0.0, 0.0);

    new label[256];
    format(label, sizeof(label),
        "{00FF00}Hat giong {FFFFFF}#%d\n{FFFF00}So huu: {FFFFFF}%s\n{00BFFF}Con {FFFFFF}%d giay {00BFFF}de moc",
        NextCayID, GetPlayerNameEx(playerid), LUA_THOIGIAN_MOC);

    CayLua[id][cLabel] = CreateDynamic3DTextLabel(label, 0x00FF00FF, px, py, pz-1, 10.0);

    if(CayLua[id][cTimer] != 0) KillTimer(CayLua[id][cTimer]);
    CayLua[id][cTimer] = SetTimerEx("UpdateCay", 1000, true, "i", id);

    NextCayID = (NextCayID + 1) % 1000000; // tăng dần ID, tránh trùng lặp

    PlayerInfo[playerid][pSohat]--;
    SendClientMessage(playerid, -1, "{00FF00}[TRONG LUA]{FFFFFF} Ban da gieo 1 hat giong lua.");
    return 1;
}

// ================== UPDATE CÂY ==================
forward UpdateCay(id);
public UpdateCay(id)
{
    if(id < 0 || id >= MAX_CAY) return 0;
    if(CayLua[id][cGiaiDoan] == -1) return 0;

    CayLua[id][cThoiGianCon]--;

    if(CayLua[id][cGiaiDoan] == 0 && CayLua[id][cThoiGianCon] <= 0) { CayLonLen(id); return 1; }
    if(CayLua[id][cGiaiDoan] == 1 && CayLua[id][cThoiGianCon] <= 0) { CayHeo(id); return 1; }

    new label[256];
    if(CayLua[id][cGiaiDoan] == 0)
        format(label, sizeof(label),
            "{00FF00}Hat giong {FFFFFF}#%d\n{FFFF00}So huu: {FFFFFF}%s\nBam H de bon phan, F de tuoi nuoc\n{00BFFF}Con {FFFFFF}%d giay {00BFFF}de moc",
            id, GetPlayerNameEx(CayLua[id][cChuSoHuu]), CayLua[id][cThoiGianCon]);
    else if(CayLua[id][cGiaiDoan] == 1)
        format(label, sizeof(label),
            "{00FF00}Cay lua {FFFFFF}#%d\n{FFFF00}So huu: {FFFFFF}%s\n{00FF00}San sang thu hoach\n{FF0000}Se bi heo sau {FFFFFF}%d giay\n{00BFFF}Bam {FFFFFF}Y {00BFFF}de thu hoach",
            id, GetPlayerNameEx(CayLua[id][cChuSoHuu]), CayLua[id][cThoiGianCon]);

    if(IsValidDynamic3DTextLabel(CayLua[id][cLabel]))
        UpdateDynamic3DTextLabelText(CayLua[id][cLabel], 0x00FF00FF, label);

    return 1;
}

// ================== CÂY MỌC ==================
forward CayLonLen(id);
public CayLonLen(id)
{
    if(id < 0 || id >= MAX_CAY) return 1;
    if(CayLua[id][cGiaiDoan] != 0) return 1;

    if(IsValidDynamicObject(CayLua[id][cObject])) DestroyDynamicObject(CayLua[id][cObject]);
    if(IsValidDynamic3DTextLabel(CayLua[id][cLabel])) DestroyDynamic3DTextLabel(CayLua[id][cLabel]);

    CayLua[id][cObject] = CreateDynamicObject(CayLua[id][cModelCay], CayLua[id][cPosX], CayLua[id][cPosY], CayLua[id][cPosZ], 0.0, 0.0, 0.0);
    CayLua[id][cGiaiDoan] = 1;
    CayLua[id][cThoiGianCon] = LUA_THOIGIAN_HEO;

    new label[256];
    format(label, sizeof(label),
        "{00FF00}Cay lua {FFFFFF}#%d\n{FFFF00}So huu: {FFFFFF}%s\n{00FF00}San sang thu hoach\n{FF0000}Se bi heo sau {FFFFFF}%d giay\n{00BFFF}Bam {FFFFFF}Y {00BFFF}de thu hoach",
        id, GetPlayerNameEx(CayLua[id][cChuSoHuu]), LUA_THOIGIAN_HEO);

    CayLua[id][cLabel] = CreateDynamic3DTextLabel(label, 0xFFFF00FF, CayLua[id][cPosX], CayLua[id][cPosY], CayLua[id][cPosZ], 10.0);

    if(CayLua[id][cTimer] != 0) { KillTimer(CayLua[id][cTimer]); CayLua[id][cTimer] = 0; }
    CayLua[id][cTimer] = SetTimerEx("UpdateCay", 1000, true, "i", id);

    return 1;
}

// ================== CÂY HÉO ==================
forward CayHeo(id);
public CayHeo(id)
{
    if(id < 0 || id >= MAX_CAY) return 1;
    if(CayLua[id][cGiaiDoan] != 1) return 1;

    if(!CayLua[id][cDaTuoiBon])
    {
        if(IsValidDynamicObject(CayLua[id][cObject])) DestroyDynamicObject(CayLua[id][cObject]);
        if(IsValidDynamic3DTextLabel(CayLua[id][cLabel])) DestroyDynamic3DTextLabel(CayLua[id][cLabel]);

        CayLua[id][cGiaiDoan] = -1;
        if(CayLua[id][cTimer] != 0) KillTimer(CayLua[id][cTimer]);
        cayluadanghoatdong = max(0, cayluadanghoatdong - 1);
        SendClientMessage(CayLua[id][cChuSoHuu], -1, "{FF0000}[TRONG LUA]{FFFFFF} Mot cay lua cua ban da chet vi khong duoc cham soc.");
    }
    return 1;
}

// ================== THU HOẠCH ==================
hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_ADMIN_LUA)
     {
        if(!response) return 1;

        switch(listitem)
        {
            case 0: // Chinh gia mua hat
            {
                AdminAction[playerid] = 1;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Gia Mua Hat", "Nhap gia mua hat giong moi:", "Xac nhan", "Huy");
            }
            case 1: // Chinh gia ban lua
            {
                AdminAction[playerid] = 2;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Gia Ban Lua", "Nhap gia ban lua moi:", "Xac nhan", "Huy");
            }
            case 2: // Thoi gian giam (bon phan)
            {
                AdminAction[playerid] = 3;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Thoi Gian Giam (Bon Phan)", "Nhap thoi gian giam (giay):", "Xac nhan", "Huy");
            }
            case 3: // Thoi gian giam (tuoi nuoc)
            {
                AdminAction[playerid] = 4;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Thoi Gian Giam (Tuoi Nuoc)", "Nhap thoi gian giam (giay):", "Xac nhan", "Huy");
            }
            case 4: // Thoi gian moc 
            {
                AdminAction[playerid] = 5;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Thoi Gian Moc Cay", "Nhap thoi gian moc (giay):", "Xac nhan", "Huy");
            }
            case 5: // Thoi gian heo (tuoi nuoc)
            {
                AdminAction[playerid] = 6;
                ShowPlayerDialog(playerid, DIALOG_ADMIN_INPUT, DIALOG_STYLE_INPUT, "Admin - Thoi Gian Cay Heo", "Nhap thoi gian heo (giay):", "Xac nhan", "Huy");
            }
        }
        return 1;
    }
    if(dialogid == DIALOG_ADMIN_INPUT)
    {
        if(!response)
            return 1;

        new value = strval(inputtext);
        if(value < 0)
        {
            SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Gia tri khong hop le.");
            return 1;
        }
        new msg[128];
        switch(AdminAction[playerid])
        {
            case 1:
            {
                GiaMuaHat = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Ban da cap nhat gia mua hat moi la: {00FF00}%s$", number_format(GiaMuaHat));
                SendClientMessage(playerid, -1, msg);
            }
            case 2:
            {
                GiaBanLua = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Ban da cap nhat gia ban lua moi la: {00FF00}%s$", number_format(GiaBanLua));
                SendClientMessage(playerid, -1, msg);
            }
            case 3:
            {
                ThoiGianGiamBonPhan = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Thoi gian giam (bon phan) da doi thanh: {00BFFF}%d giay", ThoiGianGiamBonPhan);
                SendClientMessage(playerid, -1, msg);
            }
            case 4:
            {
                ThoiGianGiamTuoiNuoc = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Thoi gian giam (tuoi nuoc) da doi thanh: {1E90FF}%d giay", ThoiGianGiamTuoiNuoc);
                SendClientMessage(playerid, -1, msg);
            }
            case 5:
            {
                LUA_THOIGIAN_MOC = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Thoi gian moc cay da cap nhat: {FFA500}%d giay", LUA_THOIGIAN_MOC);
                SendClientMessage(playerid, -1, msg);
            }
            case 6:
            {
                LUA_THOIGIAN_HEO = value;
                format(msg, sizeof(msg), "{FFFF00}[Admin Lua] {FFFFFF}Thoi gian heo cay da cap nhat: {FF4500}%d giay", LUA_THOIGIAN_HEO);
                SendClientMessage(playerid, -1, msg);
            }
        }
        return 1;
    }
    if(dialogid == DIALOG_TRONGLUA)
    {
        if(!response) return 1;

        switch(listitem)
        {
            case 0: // Mua hạt giống
            {
                TL_option[playerid] = 1;
                new info[256];
                format(info, sizeof(info),
                    "{00FF00}>> Gia 1 hat giong: {FFFFFF}%s$\n\
                     {FFFF00}>> So luong toi da: {FFFFFF}%d hat\n\n\
                     {00BFFF}Nhap so luong ban muon mua:",
                    number_format(GiaMuaHat), LUA_MAX_HAT);
                ShowPlayerDialog(playerid, DIALOG_NHAPSOLUONG, DIALOG_STYLE_INPUT,
                    "{00FF00}Mua Hat Giong Lua", info, "Xac nhan", "Huy");
            }
            case 1: // Bán lúa
            {
                TL_option[playerid] = 2;
                new info[256];
                format(info, sizeof(info),
                    "{00FF00}>> Gia ban 1 lua: {FFFFFF}%s$\n\
                     {FFFF00}>> Ban dang co: {FFFFFF}%d lua\n\n\
                     {00BFFF}Nhap so luong ban muon ban:",
                    number_format(GiaBanLua), PlayerInfo[playerid][pSolua]);
                ShowPlayerDialog(playerid, DIALOG_NHAPSOLUONG, DIALOG_STYLE_INPUT,
                    "{FFFF00}Ban Lua", info, "Xac nhan", "Huy");
            }
            case 2: // Mua phân bón
            {
                TL_option[playerid] = 3;
                new info[256];
                format(info, sizeof(info),
                    "{00FF00}>> Gia 1 phan bon: {FFFFFF}%s$\n\
                     {FFFF00}>> Ban dang co: {FFFFFF}%d phan bon\n\n\
                     {00BFFF}Nhap so luong muon mua:",
                    number_format(GIA_MUA_PHANBON), PlayerInfo[playerid][pSophanbon]);
                ShowPlayerDialog(playerid, DIALOG_NHAPSOLUONG, DIALOG_STYLE_INPUT,
                    "{FF00FF}Mua Phan Bon", info, "Xac nhan", "Huy");
            }
            case 3: // Mua lượt tưới nước
            {
                TL_option[playerid] = 4;
                new info[256];
                format(info, sizeof(info),
                    "{00FF00}>> Gia 1 luot tuoi: {FFFFFF}%s$\n\
                     {FFFF00}>> Ban dang co: {FFFFFF}%d luot tuoi\n\n\
                     {00BFFF}Nhap so luong muon mua:",
                    number_format(GIA_MUA_TUOINUOC), PlayerInfo[playerid][pSoluottuoi]);
                ShowPlayerDialog(playerid, DIALOG_NHAPSOLUONG, DIALOG_STYLE_INPUT,
                    "{00FFFF}Mua Luot Tuoi Nuoc", info, "Xac nhan", "Huy");
            }
        }
        return 1;
    }

    if(dialogid == DIALOG_NHAPSOLUONG)
    {
        if(!response) return 1; // Nhấn đóng

        new amount = strval(inputtext); // chuyển string sang integer

        switch(TL_option[playerid])
        {
            case 1:
            {
                if(amount <= 0)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Nhap so luong khong hop le.");
                    return 1;
                }


                if(amount + PlayerInfo[playerid][pSohat] > LUA_MAX_HAT)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Khong duoc mua qua 10 hat giong.");
                    return 1;
                }

                if(PlayerInfo[playerid][pCash] < amount*GiaMuaHat) return SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong du tien.");

                PlayerInfo[playerid][pSohat] += amount;

                GivePlayerCash(playerid, -amount*GiaMuaHat);
                new price[256];
                format(price, 256, "{00FF00}[TRONG LUA]{FFFFFF} Ban da mua %d hat giong lua voi gia %s$.", amount, number_format(amount*GiaMuaHat));
                SendClientMessage(playerid, -1, price);

            }
            case 2:
            {
                if(amount <= 0 || amount > PlayerInfo[playerid][pSolua])
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} So luong khong hop le hoac khong du du lua.");
                    return 1;
                }

                new tien = amount * GiaBanLua;
                GivePlayerCash(playerid, tien);
                PlayerInfo[playerid][pSolua] -= amount;

                new msg[128];
                format(msg,sizeof(msg), "{00FF00}[TRONG LUA]{FFFFFF} Ban da ban %d lua va nhan duoc %s$", amount, number_format(tien));
                SendClientMessage(playerid, -1, msg);
            }
            case 3:
            {
                if(amount <= 0)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} So luong khong hop le.");
                    return 1;
                }
                new cost = amount * GIA_MUA_PHANBON;
                if(PlayerInfo[playerid][pCash] < cost)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong du tien.");
                    return 1;
                }
                GivePlayerCash(playerid, -cost);
                PlayerInfo[playerid][pSophanbon] += amount;
                new msg[128];
                format(msg,sizeof(msg), "{00FF00}[TRONG LUA]{FFFFFF} Ban da mua %d phan bon voi gia %s$.", amount, number_format(cost));
                SendClientMessage(playerid, -1, msg);
                ApplyAnimation(playerid, "CARRY", "liftup", 4.1, 0, 0, 0, 0, 0, 1);
                SetPlayerAttachedObject(playerid, 7, 3929, 1, 0.242999, 0.324000, 0.012000, -17.200078, 20.699993, 9.800034, 0.579999, 0.617999, 0.676999);
            }
            case 4:
            {
                if(amount <= 0)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} So luong khong hop le.");
                    return 1;
                }
                new cost = amount * GIA_MUA_TUOINUOC;
                if(PlayerInfo[playerid][pCash] < cost)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong du tien.");
                    return 1;
                }
                GivePlayerCash(playerid, -cost);
                PlayerInfo[playerid][pSoluottuoi] += amount;
                new msg[128];
                format(msg,sizeof(msg), "{00FF00}[TRONG LUA]{FFFFFF} Ban da mua %d luot tuoi nuoc voi gia %s$.", amount, number_format(cost));
                SendClientMessage(playerid, -1, msg);
            }
        }
        return 1;
    }
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(newkeys & KEY_YES)
        if(IsPlayerInRangeOfPoint(playerid, 3.0, -365.76, -1414.54, 25.72))
        {
            if(PlayerInfo[playerid][pJob] != 35 && PlayerInfo[playerid][pJob2] != 35)
            {
                SCM(playerid, -1, "Ban chua nhan cong viec nay, su dung /xinviec roi moi vao viec nhe.");
                return 1;
            }
            ShowPlayerDialog(playerid, DIALOG_TRONGLUA, DIALOG_STYLE_LIST, "Trong Lua", ">> {FF0000}Mua hat giong\n>> {00FF00}Ban lua\n>> {FFFF00}Mua phan bon\n>> {00FFFF}Mua luot tuoi nuoc", "Lua chon", "Huy");
        }

    if(newkeys & KEY_YES && !DangThuHoach[playerid])
    {
        new i;
        for(i = 0; i < MAX_CAY; i++)
        {
            if(CayLua[i][cGiaiDoan] == 1 && CayLua[i][cChuSoHuu] == playerid &&
               IsPlayerInRangeOfPoint(playerid, LUA_KHOANGCACH, CayLua[i][cPosX], CayLua[i][cPosY], CayLua[i][cPosZ]))
            {
                DangThuHoach[playerid] = true;
                tientrinh(playerid, floatround(LUA_THOIGIAN_HOACH / 1000), "Dang thu hoach...");
                ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.0, 0, 0, 0, 0, 0);
                SetTimerEx("HoanTatThuHoach", LUA_THOIGIAN_HOACH, false, "ii", playerid, i);
                break;
            }
        }
    }

    if(newkeys & KEY_SECONDARY_ATTACK) // Phím F
    {   
        new i;
        for(i = 0; i < MAX_CAY; i++)
        {
            // Điều kiện mới: chỉ cho phép tưới khi cây đang ở giai đoạn 0 (hạt giống)
            if(CayLua[i][cGiaiDoan] == 0 && CayLua[i][cChuSoHuu] == playerid &&
               IsPlayerInRangeOfPoint(playerid, LUA_KHOANGCACH, CayLua[i][cPosX], CayLua[i][cPosY], CayLua[i][cPosZ]))
            {
                if(PlayerInfo[playerid][pSoluottuoi] <= 0)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong co luot tuoi nuoc.");
                    return 1;
                }
                CayLua[i][cDaTuoiBon] = true;
                PlayerInfo[playerid][pSoluottuoi]--;
                CayLua[i][cThoiGianCon] -= ThoiGianGiamTuoiNuoc;
                new funnuoc = CreateDynamicObject(18720, CayLua[i][cPosX], CayLua[i][cPosY], CayLua[i][cPosZ], 0.0, 0.0, 0.0);
                SetTimerEx("XoaNuoc", 10000, false, "i", funnuoc);
                SendClientMessage(playerid, -1, "{00FF00}[TRONG LUA]{FFFFFF} Ban da tuoi nuoc cho cay va giam duoc thoi gian moc.");
                return 1;
            }
        }
    }
    if(newkeys & KEY_CTRL_BACK) // Phím H
    {
        new i;
        for(i = 0; i < MAX_CAY; i++)
        {
            // Điều kiện mới: chỉ cho phép bón phân khi cây đang ở giai đoạn 0 (hạt giống)
            if(CayLua[i][cGiaiDoan] == 0 && CayLua[i][cChuSoHuu] == playerid &&
               IsPlayerInRangeOfPoint(playerid, LUA_KHOANGCACH, CayLua[i][cPosX], CayLua[i][cPosY], CayLua[i][cPosZ]))
            {
                if(PlayerInfo[playerid][pSophanbon] <= 0)
                {
                    SendClientMessage(playerid, -1, "{FF0000}[TRONG LUA]{FFFFFF} Ban khong co phan bon.");
                    return 1;
                }
                CayLua[i][cDaTuoiBon] = true;
                PlayerInfo[playerid][pSophanbon]--;
                CayLua[i][cThoiGianCon] -= ThoiGianGiamBonPhan;
                ApplyAnimation(playerid, "CARRY", "putdwn", 4.1, 0, 0, 0, 0, 0, 1);
                RemovePlayerAttachedObject(playerid, 7);
                SendClientMessage(playerid, -1, "{00FF00}[TRONG LUA]{FFFFFF} Ban da bon phan cho cay va giam duoc thoi gian moc.");
                return 1;
            }
        }
    }
    return 1;
}
forward XoaNuoc(objectid);
public XoaNuoc(objectid)
{
    if(IsValidDynamicObject(objectid))
    {
        DestroyDynamicObject(objectid);
    }
    return 1;
}

forward HoanTatThuHoach(playerid, id);
public HoanTatThuHoach(playerid, id)
{
    DangThuHoach[playerid] = false;
    ClearAnimations(playerid);

    if(id < 0 || id >= MAX_CAY) return 1;
    if(CayLua[id][cGiaiDoan] != 1) return 1;

    if(IsValidDynamicObject(CayLua[id][cObject])) DestroyDynamicObject(CayLua[id][cObject]);
    if(IsValidDynamic3DTextLabel(CayLua[id][cLabel])) DestroyDynamic3DTextLabel(CayLua[id][cLabel]);

    CayLua[id][cGiaiDoan] = -1;
    if(CayLua[id][cTimer] != 0) KillTimer(CayLua[id][cTimer]);
    cayluadanghoatdong = max(0, cayluadanghoatdong - 1);

    PlayerInfo[playerid][pSolua]++;
    new msg[128];
    format(msg,sizeof(msg), "{00FF00}[TRONG LUA]{FFFFFF} Ban da thu hoach 1 cay lua. Tong: %d", PlayerInfo[playerid][pSolua]);
    SendClientMessage(playerid, -1, msg);
    if(CheckTangSao(playerid, 7)) TangTienDoHienTai(playerid);

    return 1;
}

CMD:xemlua(playerid, params[])
{
    new msg[256];
    format(msg, sizeof(msg), "{00FF00}- So hat giong: %d\n{00BFFF}- So lua: %d\n{FF69B4}- So phan bon: %d\n{FFA500}- So luot tuoi nuoc: %d", PlayerInfo[playerid][pSohat], PlayerInfo[playerid][pSolua], PlayerInfo[playerid][pSophanbon], PlayerInfo[playerid][pSoluottuoi]);
    ShowPlayerDialog(playerid, DIALOG_LUAINFO, DIALOG_STYLE_MSGBOX, "Thong Tin Trong Lua", msg, "Dong", "");
    return 1;
}

CMD:edittronglua(playerid, params[])
{
    if(PlayerInfo[playerid][pAdmin] < 1336) return SendClientMessage(playerid, -1, "Ban khong co quyen su dung lenh nay.");

    new menu[512];
    format(menu, sizeof(menu), 
        "{00FF00}Chinh gia mua hat\t{FFFFFF}%s$\n\
        {00FF00}Chinh gia ban lua\t{FFFFFF}%s$\n\
        {00BFFF}Thoi gian giam (bon phan)\t{FFFF00}%d giay\n\
        {00BFFF}Thoi gian giam (tuoi nuoc)\t{FFFF00}%d giay\n\
        {FFA500}Thoi gian moc cay\t{FF4500}%d giay\n\
        {FFA500}Thoi gian heo cay\t{FF4500}%d giay",
        number_format(GiaMuaHat),
        number_format(GiaBanLua),
        ThoiGianGiamBonPhan,
        ThoiGianGiamTuoiNuoc,
        LUA_THOIGIAN_MOC,
        LUA_THOIGIAN_HEO
    );

    ShowPlayerDialog(playerid, DIALOG_ADMIN_LUA, DIALOG_STYLE_LIST, "{FFD700}Admin - Trong Lua", menu, "Chon", "Huy");
    return 1;
}

CMD:trogiuptronglua(playerid)
{
    if(PlayerInfo[playerid][pAdmin] >= 1336) SendClientMessage(playerid, -1, "{00FF00}[TRONG LUA]{FFFFFF} /Edittronglua");
    SendClientMessage(playerid, -1, "{00FF00}[TRONG LUA]{FFFFFF} /xemlua /gieohat");
    return 1;
}