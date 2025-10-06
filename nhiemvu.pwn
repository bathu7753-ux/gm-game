/*
ALTER TABLE `accounts`
ADD COLUMN `nv_status_cop` TEXT NOT NULL AFTER `nv_progress`,
ADD COLUMN `nv_progress_cop` TEXT NOT NULL AFTER `nv_status_cop`;

UPDATE `accounts`
SET nv_status_cop  = '0,0,0,0,0,0,0,0,0,0,0,0,0,0',
    nv_progress_cop = '0,0,0,0,0,0,0,0,0,0,0,0,0,0'
WHERE nv_status_cop = '' OR nv_status_cop IS NULL;

*/
#include <YSI\y_hooks>
// ================================ TRẠNG THÁI =============================
#define NV_CHUA_DANGKY      0
#define NV_DANG_THUCHIEN    1
#define NV_DA_HOANTHANH     2

new const TrangThaiName[3][] = {
    "{ff0000}Chua dang ky",
    "{ffff00}Dang thuc hien",
    "{00ff00}Da hoan thanh"
};
// ========================================================================

// ================================ ĐỔI QUÀ =============================
#define QUYDOI_VEHICLE   1
#define QUYDOI_GUN       2
#define QUYDOI_MATERIAL  3
#define QUYDOI_MONEY     4
#define QUYDOI_ADMIN     5
#define QUYDOI_XTM       6

enum eReward {
    rewardName[64],   // Ten phan thuong
    rewardType,       // Loai phan thuong
    rewardValue1,     // Gia tri chinh (vd: ID xe, ID sung, so tien,...)
    rewardValue2,     // Gia tri phu (vd: so dan, so vat lieu,...)
    rewardSao         // So sao can de doi
};

#define MAX_REWARD 12
new Rewards[MAX_REWARD][eReward] = {
    { "Xe oto Savanna",     QUYDOI_VEHICLE, 567, 0,   450 },
    { "Xe oto Super GT",    QUYDOI_VEHICLE, 506, 0,   450 },
    { "Xe oto Sandking",    QUYDOI_VEHICLE, 495, 0,   450 },
    { "Xe oto Cheetah",     QUYDOI_VEHICLE, 415, 0,   450 },
    { "Truc thang Sparrow", QUYDOI_VEHICLE, 469, 0,   650 },
    { "Xe dap BMX",         QUYDOI_VEHICLE, 481, 0,   350 },
    { "Vu khi M4",          QUYDOI_GUN,     31,  99999, 101 },
    { "10,000 vat lieu",    QUYDOI_MATERIAL, 0, 10000, 100 },
    { "Xay HQ Nho",         QUYDOI_ADMIN, 0, 0, 1000 },
    { "Free House",         QUYDOI_ADMIN, 0, 0, 200 },
    { "Free Door",          QUYDOI_ADMIN, 0, 0, 200 },
    { "1 LUOT XE TUI MU",   QUYDOI_XTM, 0, 1, 50 }
};
// ========================================================================

// ================================ MEMBER =============================
#define NHIEMVU_hientai         (6214)
#define NHIEMVU_danhsach          (6215)
#define NHIEMVU_doithuong       (6216)
#define NHIEMVU_sanhchinh        (6217)
#define NHIEMVU_hientainone         (6218)

// Cau truc nhiem vu
enum eNhiemVu {
    nvName[128],
    nvTarget,
    nvSao,
    nvProgress[MAX_PLAYERS],
    nvStatus[MAX_PLAYERS]
}

#define MAX_NHIEMVU   (22)
new NhiemVu[MAX_NHIEMVU][eNhiemVu] = {
    { "Giao 30 chiec pizza offline", 30, 35 },
    { "Ship 10 chiec pizza online", 10, 20 },
    { "Mua duoc 2 cap do", 2, 5 },
    { "Cau 21 con ca", 21, 15 },
    { "Chay xe >125km/h truoc tru so LSPD", 5, 50 },
    { "Hoan thanh 2 nhiem vu Sat thu", 2, 10 },
    { "Giao 25 chuyen trucker (Vu khi)", 25, 40 },
    { "Thu hoach 20 cay lua", 20, 15 },
    { "Ha guc 2 canh sat", 2, 20 },
    { "Sua 10 cot dien", 10, 10 },
    { "Cua 30 khuc cay", 30, 10 },
    { "Che tao 2 qua bom (/chetaoboom)", 2, 20 },
    { "Van chuyen 20 con bo den diem giao", 10, 15 },
    { "Ha guc 2 nguoi khi ho dang hai can sa", 2, 20 },
    { "Hai 30 cay can sa", 30, 30 },
    { "Chien thang 2 tran bi-a", 2, 15 },
    { "Be khoa thang cong 3 phuong tien nguoi khac", 3, 30 },
    { "Giao 8 thung hang boc vac", 8, 15 },
    { "Hoan thanh 2 chuyen Grab (cho khach)", 2, 20 },
    { "Bi canh sat bat vao tu 1 lan", 1, 20 },
    { "Che tao cho chinh minh 1 khau shotgun (/banvukhi)", 1, 10 },
    { "Moc tui tien ai do 1 lan", 1, 10 }
};
// ========================================================================

// ================================ COPS =============================
#define COPNV_hientai         (6314)
#define COPNV_danhsach        (6315)
#define COPNV_sanhchinh       (6316)
#define COPNV_hientainone     (6317)

#define MAX_COP_NHIEMVU   (3)
enum eCopNhiemVu {
    copName[128],
    copTarget,
    copSao,
    copProgress[MAX_PLAYERS],
    copStatus[MAX_PLAYERS]
};

new CopNhiemVu[MAX_COP_NHIEMVU][eCopNhiemVu] = {
    { "Viet 5 ve phat ticket phuong tien", 5, 15 },
    { "Tazer 3 nguoi dang hai can sa", 3, 20 },
    { "Tazer 3 nguoi lam job sat thu", 3, 15 }
};

SanhChinhCopNhiemVu(playerid)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");
    ShowPlayerDialog(playerid, COPNV_sanhchinh, DIALOG_STYLE_TABLIST_HEADERS,
        "{00ccff}NHIEM VU CANH SAT",
        "#\tLua chon\n1\tXem nhiem vu hien tai\n2\tDang ky nhiem vu",
        "Lua chon", "Huy bo");
    return 1;
}

CopNhiemVuHienTai(playerid)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");

    new xet, k;
    for(new i=0; i<MAX_COP_NHIEMVU; i++)
    {
        if(CopNhiemVu[i][copStatus][playerid] == NV_DANG_THUCHIEN)
        {
            xet++;
            k = i;
            break;
        }
    }
    if(xet == 0)
    {
        ShowPlayerDialog(playerid, COPNV_hientainone, DIALOG_STYLE_MSGBOX,
            "{00ccff}NHIEM VU CANH SAT",
            "Ban chua dang ky nhiem vu nao",
            "Dang ky", "Quay lai");
    }
    else
    {
        new string[512];
        format(string, sizeof(string), "Ten Nhiem vu\tTien do\tTrang thai\tPhan thuong\n{ffff00}%s\t{ffffff}%d/%d\t%s\t{00ccff}%d SAO",
            CopNhiemVu[k][copName],
            CopNhiemVu[k][copProgress][playerid],
            CopNhiemVu[k][copTarget],
            TrangThaiName[ CopNhiemVu[k][copStatus][playerid] ],
            CopNhiemVu[k][copSao]);

        SetPVarInt(playerid, "CopNhiemVuHienTai", k);
        ShowPlayerDialog(playerid, COPNV_hientai, DIALOG_STYLE_TABLIST_HEADERS,
            "{00ccff}THONG TIN NHIEM VU CANH SAT",
            string, "Quay lai", "Huy nhiem vu");
    }
    return 1;
}

HuyCopNhiemVu(playerid)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");

    new nv = GetPVarInt(playerid, "CopNhiemVuHienTai");
    if(nv == -1 || CopNhiemVu[nv][copStatus][playerid] != NV_DANG_THUCHIEN)
    {
        SCM(playerid, -1, "{00ccff}[COP NV]: Ban khong co nhiem vu nao de huy.");
        return 0;
    }

    CopNhiemVu[nv][copStatus][playerid] = NV_CHUA_DANGKY;
    CopNhiemVu[nv][copProgress][playerid] = 0;
    DeletePVar(playerid, "CopNhiemVuHienTai");
    SM(playerid, -1, "{00ccff}[COP NV]: Ban da huy nhiem vu {ffff00}%s{00ccff}.", CopNhiemVu[nv][copName]);
    return 1;
}

DangKyCopNhiemVu(playerid)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");

    new str[2048], line[256];
    format(str, sizeof(str), "ID\tTen Nhiem vu\tChi tieu\tTrang thai\tPhan thuong\n");

    for(new i=0; i<MAX_COP_NHIEMVU; i++)
    {
        if(CopNhiemVu[i][copStatus][playerid] == NV_DANG_THUCHIEN) continue;

        format(line, sizeof(line), "%d\t{ffff00}%s\t{ffffff}%d\t%s\t{00ccff}%d SAO\n",
            i+1,
            CopNhiemVu[i][copName],
            CopNhiemVu[i][copTarget],
            TrangThaiName[ CopNhiemVu[i][copStatus][playerid] ],
            CopNhiemVu[i][copSao]);
        strcat(str, line);
    }

    ShowPlayerDialog(playerid, COPNV_danhsach, DIALOG_STYLE_TABLIST_HEADERS,
        "{00ccff}DANH SACH NHIEM VU CANH SAT",
        str,
        "Dang ky", "Quay lai");
    return 1;
}

// if(CheckTangSaoCop(playerid, idnv)) TangTienDoCop(playerid);

stock CheckTangSaoCop(playerid, idnv)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");

    new nv = GetPVarInt(playerid, "CopNhiemVuHienTai");
    if(nv == -1) 
    {
        return 0;
    }

    if(nv != idnv)
    {
        return 0;
    }

    return 1; // đúng nhiệm vụ cop
}

stock TangTienDoCop(playerid)
{
    if(!IsACop(playerid)) return SCM(playerid, -1, "Ban khong phai canh sat");

    new nv = GetPVarInt(playerid, "CopNhiemVuHienTai");
    if(nv == -1) return 0;

    if(CopNhiemVu[nv][copStatus][playerid] != NV_DANG_THUCHIEN) return 0;

    CopNhiemVu[nv][copProgress][playerid]++;

    if(CopNhiemVu[nv][copProgress][playerid] >= CopNhiemVu[nv][copTarget])
    {
        CopNhiemVu[nv][copStatus][playerid] = NV_DA_HOANTHANH;
        PlayerInfo[playerid][pSao] += CopNhiemVu[nv][copSao];
        SMA(-1, "{00ccff}[COP NV]: %s da hoan thanh %s va nhan %d sao!",
            GetPlayerNameEx(playerid), CopNhiemVu[nv][copName], CopNhiemVu[nv][copSao]);
    }
    else
    {
        SM(playerid, -1, "{00ccff}[COP NV]: %s tien do: %d/%d",
            CopNhiemVu[nv][copName],
            CopNhiemVu[nv][copProgress][playerid],
            CopNhiemVu[nv][copTarget]);
    }
    return 1;
}



// ========================================================================


hook OnGameModeInit()
{
    CreateActor(1+random(299), 1831.04, -1601.65, 13.54, 90.0);
    CreateDynamic3DTextLabel("{00FF00}Nhiem vu Hang ngay\n{FFFFFF}Su dung [H] de bat dau", 0xFFFFFFFF, 1831.04, -1601.65, 13.54, 25.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 50.0);
    CreateDynamic3DTextLabel("{00FF00}Nhiem vu Canh sat Hang ngay\n{FFFFFF}Su dung [H] de bat dau", 0xFFFFFFFF, 1552.52, -1673.69, 16.19, 25.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 50.0);
    
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(newkeys & KEY_CTRL_BACK)
        if(IsPlayerInRangeOfPoint(playerid,3.0,1831.04, -1601.65, 13.54))
        {
            SCM(playerid, -1, "Su dung: /nhiemvu de biet them");
            SanhChinhNhiemVu(playerid);
        }
    if(newkeys & KEY_CTRL_BACK)
        if(IsPlayerInRangeOfPoint(playerid,3.0,1552.52, -1673.69, 16.19))
        {
            SCM(playerid, -1, "Su dung: /nhiemvucop de biet them");
            SanhChinhCopNhiemVu(playerid);
        }
    return 1;
}

// Lenh goi menu chinh
CMD:nhiemvu(playerid, params[])
{
    NhiemVuHienTaiNe(playerid);
    return 1;
}

// Lenh goi menu chinh
CMD:nhiemvucop(playerid, params[])
{
    CopNhiemVuHienTai(playerid);
    return 1;
}

// Menu sảnh chính
SanhChinhNhiemVu(playerid)
{
    ShowPlayerDialog(playerid, NHIEMVU_sanhchinh, DIALOG_STYLE_TABLIST_HEADERS, "{ff0000}NHIEM VU XG-VIET", "#\tTinh nang lua chon\n1\tXem nhiem vu hien tai\n2\tDang ky nhiem vu\n3\tQuy doi phan thuong", "Lua chon", "Huy bo");
    return 1;
}

NhiemVuHienTaiNe(playerid)
{
    new xet, k;
    for(new i=0; i<MAX_NHIEMVU; i++)
    {
        if(NhiemVu[i][nvStatus][playerid] == NV_DANG_THUCHIEN)
        {
            xet++;
            k = i;
            break;
        }
    }
    if(xet == 0)
    {
        ShowPlayerDialog(playerid, NHIEMVU_hientainone, DIALOG_STYLE_MSGBOX, "{ff0000}NHIEM VU XG-VIET", "Ban chua dang ky nhiem vu nao tren he thong", "Dang ky NV", "Quay lai");
        return 1;
    }
    else
    {
        new string[512];
        format(string, sizeof(string), "Ten Nhiem vu\tTien do/Chi tieu cong viec\tTrang thai\tPhan thuong\n{ffff00}%s\t{ffffff}%d/%d\t%s\t{00ccff}%d SAO",
            NhiemVu[k][nvName],
            NhiemVu[k][nvProgress][playerid],
            NhiemVu[k][nvTarget],
            TrangThaiName[ NhiemVu[k][nvStatus][playerid] ],
            NhiemVu[k][nvSao]);

        SetPVarInt(playerid, "NhiemVuHienTai", k);
        ShowPlayerDialog(playerid, NHIEMVU_hientai, DIALOG_STYLE_TABLIST_HEADERS,
        "{ff0000}THONG TIN NHIEM VU HIEN TAI",
        string,
        "Quay lai", "Huy nhiem vu");
    }
    return 1;
}

HuyNhiemVuNe(playerid)
{
    new nv = GetPVarInt(playerid, "NhiemVuHienTai");
    if(nv == 0 && NhiemVu[nv][nvStatus][playerid] != NV_DANG_THUCHIEN) 
    {
        SCM(playerid, -1, "{00ff00}[NHIEM VU]: {ffff00}Ban khong co nhiem vu nao de huy.");
        return 0;
    }

    if(NhiemVu[nv][nvStatus][playerid] == NV_DANG_THUCHIEN)
    {
        NhiemVu[nv][nvStatus][playerid] = NV_CHUA_DANGKY;
        NhiemVu[nv][nvProgress][playerid] = 0;
        DeletePVar(playerid, "NhiemVuHienTai");
        SM(playerid, -1, "{00ff00}[NHIEM VU]: {ff0000}Ban da huy nhiem vu {ffff00}%s {ff0000}thanh cong.", NhiemVu[nv][nvName]);
    }
    return 1;
}


DangkyNhiemVu(playerid)
{
    new str[4096], line[256];
    format(str, sizeof(str), "ID\tTen Nhiem vu\tChi tieu cong viec\tTrang thai\tPhan thuong\n");

    for(new i=0; i<MAX_NHIEMVU; i++)
    {
        // Bỏ qua nhiệm vụ đang thực hiện
        if(NhiemVu[i][nvStatus][playerid] == NV_DANG_THUCHIEN) continue;

        format(line, sizeof(line), "%d\t{ffff00}%s\t{ffffff}{00ff00}%d\t%s\t{00ccff}%d SAO\n",
            i+1,
            NhiemVu[i][nvName],
            NhiemVu[i][nvTarget],
            TrangThaiName[ NhiemVu[i][nvStatus][playerid] ],
            NhiemVu[i][nvSao]
        );
        strcat(str, line);
    }

    ShowPlayerDialog(playerid, NHIEMVU_danhsach, DIALOG_STYLE_TABLIST_HEADERS,
        "{ff0000}DANH SACH NHIEM VU",
        str,
        "Dang ky", "Quay lai");
    return 1;
}


// Xu ly dialog
hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == NHIEMVU_hientai)
    {
        if(response)
        {
            if(IsPlayerInRangeOfPoint(playerid,3.0,1831.04, -1601.65, 13.54))
                SanhChinhNhiemVu(playerid);
            else
                SCM(playerid, -1, "{00ff00}[NHIEM VU]: {00ccff}Ban can dung gan khu vuc nhan nhiem vu de xem Full HD khong che (ls vip)");
        }
        else
        {
            HuyNhiemVuNe(playerid);
        }
        return 1;
    }

    else if(dialogid == NHIEMVU_hientainone)
    {
        if(response)
        {
            if(IsPlayerInRangeOfPoint(playerid,3.0,1831.04, -1601.65, 13.54))
                DangkyNhiemVu(playerid);
            else
                SCM(playerid, -1, "{00ff00}[NHIEM VU]: {00ccff}Ban can dung gan khu vuc nhan nhiem vu de xem Full HD khong che (ls vip)");
        }
        else
        {
            if(IsPlayerInRangeOfPoint(playerid,3.0,1831.04, -1601.65, 13.54))
                SanhChinhNhiemVu(playerid);
            else
                SCM(playerid, -1, "{00ff00}[NHIEM VU]: {00ccff}Ban can dung gan khu vuc nhan nhiem vu de xem Full HD khong che (ls vip)");
        }
        return 1;
    }

    else if(dialogid == NHIEMVU_sanhchinh)
    {
        if(response)
        {
            switch(listitem)
            {
                case 0: NhiemVuHienTaiNe(playerid); // Xem nhiệm vụ hiện tại
                case 1: DangkyNhiemVu(playerid); // Xem danh sách nhiệm vụ
                case 2: {
                            SM(playerid, -1, "{00ff00}[NHIEM VU]: {00ccff}Ban dang co %d sao", PlayerInfo[playerid][pSao]);
                            DoiThuongMenu(playerid);
                        }
            }
        }
        return 1;
    }
    else if(dialogid == NHIEMVU_danhsach)
    {
        if(response)
        {
            new nv = listitem;

            // Kiểm tra có NV khác đang thực hiện chưa
            for(new i=0; i<MAX_NHIEMVU; i++)
            {
                if(NhiemVu[i][nvStatus][playerid] == NV_DANG_THUCHIEN)
                {
                    SM(playerid, -1, "{00ff00}[NHIEM VU]: {ff0000}Ban dang thuc hien nhiem vu {ffff00}%s{ff0000}, khong the dang ky them!", NhiemVu[i][nvName]);
                    return 1;
                }
            }

            // Nếu chưa có thì cho đăng ký
            if(NhiemVu[nv][nvStatus][playerid] == NV_CHUA_DANGKY)
            {
                NhiemVu[nv][nvStatus][playerid] = NV_DANG_THUCHIEN;
                SetPVarInt(playerid, "NhiemVuHienTai", nv);
                SM(playerid, -1, "{00ff00}[NHIEM VU]: {ffff00}Ban da dang ky nhiem vu {ff0000}%s{ffff00} thanh cong!", NhiemVu[nv][nvName]);
                NhiemVuHienTaiNe(playerid);
                hdn_tieptheo(playerid);
            }
            else if(NhiemVu[nv][nvStatus][playerid] == NV_DANG_THUCHIEN)
            {
                SCM(playerid, -1, "{00ff00}[NHIEM VU]: {ffff00}Nhiem vu nay dang thuc hien.");
            }
            else
            {
                SCM(playerid, -1, "{00ff00}[NHIEM VU]: {00ff00}Nhiem vu nay da hoan thanh.");
            }
        }
        else SanhChinhNhiemVu(playerid);
        return 1;
    }

    else if(dialogid == COPNV_hientai)
    {
        if(response) if(IsPlayerInRangeOfPoint(playerid,3.0,1552.52, -1673.69, 16.19)) 
            {
                SanhChinhCopNhiemVu(playerid);
            }
                        else SCM(playerid, -1, "Ban khong o gan tru so");
        else HuyCopNhiemVu(playerid);
        return 1;
    }
    else if(dialogid == COPNV_hientainone)
    {
        if(response) 
            if(IsPlayerInRangeOfPoint(playerid,3.0,1552.52, -1673.69, 16.19))
                {
                    DangKyCopNhiemVu(playerid); 
                }
                        else SCM(playerid, -1, "Ban khong o gan tru so");

        else if(IsPlayerInRangeOfPoint(playerid,3.0,1552.52, -1673.69, 16.19)) 
            {
                SanhChinhCopNhiemVu(playerid);
            }
                        else SCM(playerid, -1, "Ban khong o gan tru so");
        return 1;
    }
    else if(dialogid == COPNV_sanhchinh)
    {
        if(response)
        {
            switch(listitem)
            {
                case 0: CopNhiemVuHienTai(playerid);
                case 1: DangKyCopNhiemVu(playerid);
            }
        }
        return 1;
    }
    else if(dialogid == COPNV_danhsach)
    {
        if(response)
        {
            new nv = listitem;
            // Kiểm tra đang có nhiệm vụ chưa
            for(new i=0; i<MAX_COP_NHIEMVU; i++)
            {
                if(CopNhiemVu[i][copStatus][playerid] == NV_DANG_THUCHIEN)
                {
                    SM(playerid, -1, "{00ccff}[COP NV]: Ban dang lam %s, khong the dang ky them!", CopNhiemVu[i][copName]);
                    return 1;
                }
            }

            if(CopNhiemVu[nv][copStatus][playerid] == NV_CHUA_DANGKY)
            {
                CopNhiemVu[nv][copStatus][playerid] = NV_DANG_THUCHIEN;
                SetPVarInt(playerid, "CopNhiemVuHienTai", nv);
                SM(playerid, -1, "{00ccff}[COP NV]: Ban da dang ky %s thanh cong!", CopNhiemVu[nv][copName]);
                CopNhiemVuHienTai(playerid);
            }
            else SCM(playerid, -1, "{00ccff}[COP NV]: Nhiem vu nay da lam hoac hoan thanh.");
        }
        else SanhChinhCopNhiemVu(playerid);
        return 1;
    }


    else if(dialogid == NHIEMVU_doithuong)
    {
        if(response)
        {
            new item = listitem;
            if(item < MAX_REWARD)
            {
                if(PlayerInfo[playerid][pSao] >= Rewards[item][rewardSao])
                {
                    PlayerInfo[playerid][pSao] -= Rewards[item][rewardSao];

                    switch(Rewards[item][rewardType])
                    {
                        case QUYDOI_VEHICLE:
                        {
                            new Float:x, Float:y, Float:z;
                            GetPlayerPos(playerid, x, y, z);
                            CreatePlayerVehicle(playerid, GetPlayerFreeVehicleId(playerid), Rewards[item][rewardValue1], x-5.0, y, z, 0.0, 1, 1, 2000000, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                        }
                        case QUYDOI_GUN:
                        {
                            GivePlayerValidWeapon(playerid, Rewards[item][rewardValue1], Rewards[item][rewardValue2]);
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                        }
                        case QUYDOI_MATERIAL:
                        {
                            PlayerInfo[playerid][pMats] += Rewards[item][rewardValue2];
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                        }
                        case QUYDOI_MONEY:
                        {
                            GivePlayerCash(playerid, Rewards[item][rewardValue1]);
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                        }
                        case QUYDOI_XTM:
                        {
                            PlayerInfo[playerid][pluotquay] += Rewards[item][rewardValue2];
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                        }
                        case QUYDOI_ADMIN:
                        {
                            new noidung[1024];
                            format(noidung, 1024, "Tài khoản: %s\nQuy đổi: %s (%d Sao)\nThời gian: %s\n\n**Lưu ý admin làm lẹ cho Bạn này**.", GetPlayerNameEx(playerid), Rewards[item][rewardName], Rewards[item][rewardSao], GetDate());
                            // gửi embed
                            new DCC_Embed:embed = DCC_CreateEmbed();
                            DCC_SetEmbedTitle(embed, "Quy Đổi Thưởng Nhiệm Vụ");
                            DCC_SetEmbedDescription(embed, noidung);
                            DCC_SetEmbedColor(embed, 0xFFA500); // cam
                            DCC_SetEmbedThumbnail(embed, "https://sf-static.upanhlaylink.com/img/image_202508305a49043ff65b35a768de8e524ddb9327.jpg");
                            DCC_SendChannelEmbedMessage(DCC_FindChannelById("1411295494873026650"), embed);
                            DCC_DeleteEmbed(embed);
                            SMA(-1, "{00ff00}[DOI THUONG]: {ffff00}%s {ffffff}da quy doi {ffff00}%d SAO{ffffff} va nhan duoc {00ff00}%s.", GetPlayerNameEx(playerid), Rewards[item][rewardSao], Rewards[item][rewardName]);
                            SCM(playerid, -1, "Phieu quy doi da duoc gui toi admin, vui long lien he admin de nhan qua");
                        }
                    }
                }
                else
                {
                    SM(playerid, -1, "{00ff00}[DOI THUONG]: {ff0000}Ban khong du sao de doi %s!", Rewards[item][rewardName]);
                }
            }
            DoiThuongMenu(playerid);
        }
        else
        {
            SanhChinhNhiemVu(playerid);
        }
    }

    return 0;
}

GetDate()
{
    new datef[5], datestring[32];
    getdate(datef[0], datef[1], datef[2]);
    gettime(datef[3], datef[4]);
    format(datestring, sizeof(datestring), "%02d-%02d-%i %02d:%02d", datef[2], datef[1], datef[0], datef[3], datef[4]);
    return datestring;
}

stock CheckTangSao(playerid, idnv)
{
    new nv = GetPVarInt(playerid, "NhiemVuHienTai");
    if(nv == -1) 
    {
        return 0;
    }

    if(nv != idnv)
    {
        return 0;
    }

    return 1; // đúng nhiệm vụ
}

// Tang tien do
stock TangTienDoHienTai(playerid)
{
    new nv = GetPVarInt(playerid, "NhiemVuHienTai"); // lấy nhiệm vụ hiện tại
    if(nv == -1) return 0; // chưa đăng ký nhiệm vụ

    if(NhiemVu[nv][nvStatus][playerid] != NV_DANG_THUCHIEN) return 0;

    // Tăng tiến độ
    NhiemVu[nv][nvProgress][playerid]++;

    // Kiểm tra hoàn thành
    if(NhiemVu[nv][nvProgress][playerid] >= NhiemVu[nv][nvTarget])
    {
        NhiemVu[nv][nvStatus][playerid] = NV_DA_HOANTHANH;
        PlayerInfo[playerid][pSao] += NhiemVu[nv][nvSao];
        SMA(-1, "{00ff00}[NHIEM VU]: {00ff00}%s da hoan thanh nhiem vu {ffff00}%s{00ff00} va nhan duoc {ff0000}%d sao!", GetPlayerNameEx(playerid), NhiemVu[nv][nvName], NhiemVu[nv][nvSao]);
    }
    else
    {
        SM(playerid, -1, "{00ff00}[NHIEM VU]: {ffff00}%s{00ff00} tien do: %d/%d",
            NhiemVu[nv][nvName],
            NhiemVu[nv][nvProgress][playerid],
            NhiemVu[nv][nvTarget]);
    }

    return 1;
}

stock Taigamenhiemvu(playerid)
{
    new query[256];
    mysql_format(MainPipeline, query, sizeof(query),
        "SELECT nv_status, nv_progress, nv_status_cop, nv_progress_cop FROM accounts WHERE id = %d LIMIT 1",
        GetPlayerSQLId(playerid));

    // callback sẽ là OnPlayerLoadNhiemVu
    mysql_tquery(MainPipeline, query, "OnPlayerLoadNhiemVu", "d", playerid);
    return 1;
}


forward OnPlayerLoadNhiemVu(playerid);
public OnPlayerLoadNhiemVu(playerid)
{
    // Nếu player đã rời trước khi kết quả về thì bỏ qua
    if(!IsPlayerConnected(playerid)) return 1;

    // Nếu không có dòng trả về, set default (an toàn)
    if(cache_num_rows() <= 0)
    {
        for(new i = 0; i < MAX_NHIEMVU; i++)
        {
            NhiemVu[i][nvStatus][playerid]   = NV_CHUA_DANGKY;
            NhiemVu[i][nvProgress][playerid] = 0;
        }
        for(new i = 0; i < MAX_COP_NHIEMVU; i++)
        {
            CopNhiemVu[i][copStatus][playerid]   = NV_CHUA_DANGKY;
            CopNhiemVu[i][copProgress][playerid] = 0;
        }
        SetPVarInt(playerid, "NhiemVuHienTai", -1);
        SetPVarInt(playerid, "CopNhiemVuHienTai", -1);
        return 1;
    }

    // Buffers
    new statusStr[1024], progressStr[1024], copStatusStr[1024], copProgressStr[1024];
    statusStr[0] = EOS; progressStr[0] = EOS; copStatusStr[0] = EOS; copProgressStr[0] = EOS;

    // Lấy content từ cache (row 0)
    cache_get_field_content(0, "nv_status",        statusStr,      MainPipeline, sizeof(statusStr));
    cache_get_field_content(0, "nv_progress",      progressStr,    MainPipeline, sizeof(progressStr));
    cache_get_field_content(0, "nv_status_cop",    copStatusStr,   MainPipeline, sizeof(copStatusStr));
    cache_get_field_content(0, "nv_progress_cop",  copProgressStr, MainPipeline, sizeof(copProgressStr));

    // Arrays tạm để sscanf
    new statusArr[MAX_NHIEMVU];
    new progressArr[MAX_NHIEMVU];
    new copStatusArr[MAX_COP_NHIEMVU];
    new copProgressArr[MAX_COP_NHIEMVU];
    new fmt[64];

    // Parse member arrays (format: "p<,>a<i>[N]")
    format(fmt, sizeof(fmt), "p<,>a<i>[%d]", MAX_NHIEMVU);
    if(strlen(statusStr) > 0)   sscanf(statusStr, fmt, statusArr);
    else for(new i=0;i<MAX_NHIEMVU;i++) statusArr[i] = NV_CHUA_DANGKY;

    format(fmt, sizeof(fmt), "p<,>a<i>[%d]", MAX_NHIEMVU);
    if(strlen(progressStr) > 0) sscanf(progressStr, fmt, progressArr);
    else for(new i=0;i<MAX_NHIEMVU;i++) progressArr[i] = 0;

    // Gán vào mảng NhiemVu theo từng player
    for(new i=0; i<MAX_NHIEMVU; i++)
    {
        NhiemVu[i][nvStatus][playerid]   = statusArr[i];
        NhiemVu[i][nvProgress][playerid] = progressArr[i];
    }

    // Parse cop arrays
    format(fmt, sizeof(fmt), "p<,>a<i>[%d]", MAX_COP_NHIEMVU);
    if(strlen(copStatusStr) > 0)   sscanf(copStatusStr, fmt, copStatusArr);
    else for(new i=0;i<MAX_COP_NHIEMVU;i++) copStatusArr[i] = NV_CHUA_DANGKY;

    format(fmt, sizeof(fmt), "p<,>a<i>[%d]", MAX_COP_NHIEMVU);
    if(strlen(copProgressStr) > 0) sscanf(copProgressStr, fmt, copProgressArr);
    else for(new i=0;i<MAX_COP_NHIEMVU;i++) copProgressArr[i] = 0;

    // Gán vào mảng CopNhiemVu theo từng player
    for(new i=0; i<MAX_COP_NHIEMVU; i++)
    {
        CopNhiemVu[i][copStatus][playerid]   = copStatusArr[i];
        CopNhiemVu[i][copProgress][playerid] = copProgressArr[i];
    }

    // Thiết lập pvar nhiệm vụ hiện tại (nếu có nhiệm vụ đang thực hiện)
    SetPVarInt(playerid, "NhiemVuHienTai", -1);
    for(new i=0; i<MAX_NHIEMVU; i++)
    {
        if(NhiemVu[i][nvStatus][playerid] == NV_DANG_THUCHIEN)
        {
            SetPVarInt(playerid, "NhiemVuHienTai", i);
            break;
        }
    }

    SetPVarInt(playerid, "CopNhiemVuHienTai", -1);
    for(new i=0; i<MAX_COP_NHIEMVU; i++)
    {
        if(CopNhiemVu[i][copStatus][playerid] == NV_DANG_THUCHIEN)
        {
            SetPVarInt(playerid, "CopNhiemVuHienTai", i);
            break;
        }
    }

    return 1;
}




hook OnPlayerDisconnect(playerid, reason)
{
    new statusStr[MAX_NHIEMVU * 4 + 16], progressStr[MAX_NHIEMVU * 4 + 16];
    new copStatusStr[MAX_COP_NHIEMVU * 4 + 16], copProgressStr[MAX_COP_NHIEMVU * 4 + 16];

    statusStr[0] = EOS;
    progressStr[0] = EOS;
    copStatusStr[0] = EOS;
    copProgressStr[0] = EOS;

    // MEMBER -> nối "0,1,0,..." 
    for(new i = 0; i < MAX_NHIEMVU; i++)
    {
        format(statusStr,     sizeof(statusStr),     "%s%d,", statusStr, NhiemVu[i][nvStatus][playerid]);
        format(progressStr,   sizeof(progressStr),   "%s%d,", progressStr, NhiemVu[i][nvProgress][playerid]);
    }
    if(strlen(statusStr))   statusStr[strlen(statusStr) - 1] = EOS;
    if(strlen(progressStr)) progressStr[strlen(progressStr) - 1] = EOS;

    // COP -> nối "0,1,0,..." 
    for(new i = 0; i < MAX_COP_NHIEMVU; i++)
    {
        format(copStatusStr,    sizeof(copStatusStr),    "%s%d,", copStatusStr,    CopNhiemVu[i][copStatus][playerid]);
        format(copProgressStr,  sizeof(copProgressStr),  "%s%d,", copProgressStr,  CopNhiemVu[i][copProgress][playerid]);
    }
    if(strlen(copStatusStr))   copStatusStr[strlen(copStatusStr) - 1] = EOS;
    if(strlen(copProgressStr)) copProgressStr[strlen(copProgressStr) - 1] = EOS;

    // UPDATE 4 cột
    new q[1024];
    mysql_format(MainPipeline, q, sizeof(q),
        "UPDATE accounts SET nv_status='%e', nv_progress='%e', nv_status_cop='%e', nv_progress_cop='%e' WHERE id=%d",
        statusStr, progressStr, copStatusStr, copProgressStr, GetPlayerSQLId(playerid));

    mysql_query(MainPipeline, q);

    return 1;
}


stock DoiThuongMenu(playerid)
{
    new str[4096], line[512];
    format(str, sizeof(str), "ID\tTen phan thuong\tChi tiet\tGia tri\tTinh trang\n");

    for(new i = 0; i < MAX_REWARD; i++)
    {
        new quyetdinh[128];
        if(PlayerInfo[playerid][pSao] >= Rewards[i][rewardSao])
            format(quyetdinh, sizeof(quyetdinh), "Co the quy doi");
        else
            format(quyetdinh, sizeof(quyetdinh), "Con thieu {00ff00}%d{ff0000} Sao", Rewards[i][rewardSao] - PlayerInfo[playerid][pSao]);

        new chitiet[64];
        switch(Rewards[i][rewardType])
        {
            case QUYDOI_VEHICLE: format(chitiet, sizeof(chitiet), "Xe model %d", Rewards[i][rewardValue1]);
            case QUYDOI_GUN: format(chitiet, sizeof(chitiet), "ID %d (vo han dan)", Rewards[i][rewardValue1]);
            case QUYDOI_MATERIAL: format(chitiet, sizeof(chitiet), "%d vat lieu", Rewards[i][rewardValue2]);
            case QUYDOI_MONEY: format(chitiet, sizeof(chitiet), "%d$", Rewards[i][rewardValue1]);
            case QUYDOI_ADMIN: format(chitiet, sizeof(chitiet), "Lien he Admin");
            default: format(chitiet, sizeof(chitiet), "-");
        }

        format(line, sizeof(line), "%d\t%s\t%s\t%d SAO\t%s\n",
            i+1,
            Rewards[i][rewardName],
            chitiet,
            Rewards[i][rewardSao],
            quyetdinh
        );
        strcat(str, line);
    }

    ShowPlayerDialog(playerid, NHIEMVU_doithuong, DIALOG_STYLE_TABLIST_HEADERS,
        "{ff0000}MENU DOI THUONG",
        str,
        "Doi", "Quay lai");
}

CMD:setsao(playerid, params[])
{
    if(PlayerInfo[playerid][pAdmin] < 99999 && PlayerInfo[playerid][pShopTech] != 3)
        return 0;

    new szMessage[128], Player, Amount;

    if(sscanf(params, "ud", Player, Amount))
        return SendClientMessageEx(playerid, COLOR_GREY, "SU DUNG: /setsao [Player] [Amount]");

    if(!IsPlayerConnected(Player))
        return SendClientMessageEx(playerid, COLOR_GREY, "Nguoi choi khong hop le.");

    PlayerInfo[Player][pSao] = Amount;

    format(szMessage, sizeof(szMessage), "Ban da cho %s %s Sao.", GetPlayerNameEx(Player), number_format(Amount));
    SendClientMessageEx(playerid, COLOR_CYAN, szMessage);
    return 1;
}