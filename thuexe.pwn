#include <a_samp>
#include <sscanf2>
#include "YSI\y_hooks"

// ===================== DIALOG ID =====================
#define D_THUE_MAIN         (6200)
#define D_THUE_MAU          (6201)
#define D_THUE_HEALTH       (6202)
#define D_ADMIN_MAIN        (6210)
#define D_ADMIN_THEM        (6211)
#define D_ADMIN_CHON        (6212)
#define D_ADMIN_SUA         (6213)

// ===================== CAU HINH ======================
#define MAX_XE_THUE         (128)
#define FILE_CAUHINH        "rent_cars.cfg"

// Màu chat
#define CL_OK               0x33FF99FF
#define CL_ERR              0xFF5050FF
#define CL_INFO             0x80C8FFFF
#define CL_HL               0xFFCC00FF

// Hoàn tiền khi trả sớm (tỉ lệ thời gian còn lại * TYLE_HOAN)
#define TYLE_HOAN           (0.60) // 60%

// Hệ số giá theo HEALTH (index tương ứng HEALTH_PRESETS)
new const HEALTH_PRESETS[]   = {1000, 1500, 2000};
new const Float:HEALTH_MULT[]  = {1.00, 1.25, 1.50};

// ===================== MAU XE ========================
enum eMauPreset { m1, m2, mHex }
new MauXe[][eMauPreset] = {
    {0,0,0x000000FF}, {1,1,0xFFFFFFFF}, {3,3,0xFF0000FF}, {6,6,0xFFFF00FF},
    {53,53,0x00FF00FF}, {79,79,0x00FFFFFF}, {86,1,0xFF66FFFF}, {3,1,0xFF3300FF},
    {6,0,0x999900FF}, {53,1,0x3399FFFF}, {125,1,0x9966FFFF}, {36,36,0xFFCC00FF}
};
new const TenMau[][20] = {
    "Den","Trang","Do","Vang","Xanh la","Xanh duong","Hong","Do-Trang",
    "Vang-Den","Xanh-Trang","Tim","Cam"
};
#define SO_MAU (sizeof(MauXe))

// ===================== DU LIEU XE =====================
enum eXeThue {
    xeModel,
    xeGia,         // giá trọn gói cho time mặc định (phút)
    xeTimePhut    // thời gian mặc định (phút)
}
new DanhSachXe[MAX_XE_THUE][eXeThue];
new SoXe = 0;

// ===================== NGUOI CHOI ====================
enum eNguoiChoi {
    coXe,              // bool
    xeid,             // id xe đang thuê
    conGiay,           // đếm ngược
    giaPhutTX,         // giá/phút đã nhân hệ số health

    // lựa chọn tạm trong flow
    chonXeIdx,
    chonMauIdx,
    chonHealthIdx
}
new NguoiChoi[MAX_PLAYERS][eNguoiChoi];

// Map veh -> owner
new ChuSoHuu[MAX_VEHICLES]; // -1 nếu không phải xe thuê
new bool:LaXeThue[MAX_VEHICLES];

// ===================== LABEL (3D TEXT) =====================
// Lưu dynamic 3D text id cho mỗi vehicle
new Text3D:XeThueLabel[MAX_VEHICLES];

// ===================== TIEN ICH ======================
stock IsValidVehicle(vehicleid) {
    return (vehicleid >= 1 && vehicleid < MAX_VEHICLES);
}

stock StrUpperHex(color) // lấy 6 ký tự hex RGB từ ARGB
{
    new s[8];
    format(s, sizeof s, "%06x", (color >>> 8));
    for(new i=0;i<6;i++) if(s[i]>='a' && s[i]<='f') s[i]-=32;
    return s;
}

// Helper lấy tên player (vì không thể return chuỗi, ta copy vào buffer truyền vào)
stock GetPlayerNameStr(playerid, dest[], len)
{
    GetPlayerName(playerid, dest, len);
    return 1;
}

// ===================== 3D LABEL FUNCTIONS =====================
stock TaoLabelXeThue(vehicleid, ownerid, seconds)
{
    if(!IsValidVehicle(vehicleid)) return 0;

    new ownername[24], msg[256];
    GetPlayerNameStr(ownerid, ownername, sizeof(ownername));

    new phut = seconds / 60, giay = seconds % 60;
    format(msg, sizeof msg,
        "{00FFCC}Xe thue: {FFFFFF}%s\n{00FFCC}So huu: {FFFFFF}%s\n{00FFCC}Het han sau: {FF4444}%d phut, %d giay",
        GetVehicleName(vehicleid),
        ownername,
        phut, giay
    );

    // Huy label cu neu co
    if(XeThueLabel[vehicleid] != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(XeThueLabel[vehicleid]);
        XeThueLabel[vehicleid] = Text3D:INVALID_3DTEXT_ID;
    }

    // Tao dynamic 3D text attached to vehicle
    XeThueLabel[vehicleid] = CreateDynamic3DTextLabel(msg, 0xFFFFFFFF, 0.0, 0.0, 0.0, 40.0, INVALID_PLAYER_ID, vehicleid, 1);
    return 1;
}

stock CapNhatLabelXeThue(vehicleid, ownerid, seconds)
{
    if(!IsValidVehicle(vehicleid)) return 0;
    if(XeThueLabel[vehicleid] == Text3D:INVALID_3DTEXT_ID) return 0;

    new ownername[24], msg[256];
    GetPlayerNameStr(ownerid, ownername, sizeof(ownername));

    new phut = seconds / 60, giay = seconds % 60;
    format(msg, sizeof msg,
        "{00FFCC}Xe thue: {FFFFFF}%s\n{00FFCC}So huu: {FFFFFF}%s\n{00FFCC}Het han sau: {FF4444}%d phut, %d giay",
        GetVehicleName(vehicleid),
        ownername,
        phut, giay
    );

    UpdateDynamic3DTextLabelText(XeThueLabel[vehicleid], 0xFFFFFFFF, msg);
    return 1;
}

stock HuyLabelXeThue(vehicleid)
{
    if(vehicleid <= 0 || vehicleid >= MAX_VEHICLES) return 0;
    if(XeThueLabel[vehicleid] != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(XeThueLabel[vehicleid]);
        XeThueLabel[vehicleid] = Text3D:INVALID_3DTEXT_ID;
    }
    return 1;
}

// ===================== MENU NGUOI CHOI ======================
stock HienMenuThue(playerid)
{
    if(SoXe == 0) 
        return SendClientMessage(playerid, CL_ERR, "Hien chua co xe nao trong cau hinh.");

    new s[2048]; s[0] = '\0';
    // Header: Model, Gia, Thoi gian, Gia/Phut
    format(s, sizeof s, "{00CCFF}Ten phuong tien\t{FFFF00}Gia thue\t{FF9900}Han su dung\n");

    for(new i = 0; i < SoXe; i++)
    {

        // tô màu mỗi dòng nhẹ nhẹ
        format(s, sizeof s, "%s{FFFFFF}%s\t{FFFF00}%s$\t{FF9900}%d phut\n",
            s,
            VehicleName[DanhSachXe[i][xeModel]-400],
            number_format(DanhSachXe[i][xeGia]),
            DanhSachXe[i][xeTimePhut]
        );
    }

    ShowPlayerDialog(playerid, D_THUE_MAIN, DIALOG_STYLE_TABLIST_HEADERS, 
        "{00CCFF}MENU THUE XE", s, "Chon", "Thoat");
    return 1;
}

stock HienMenuMau(playerid)
{
    new s[1024]; s[0]='\0';
    // Header: Mau, Ma HEX, Mau1, Mau2
    format(s, sizeof s, "{33CCFF}Ten mau\t{CCCCCC}HEX\t{99FFCC}Mau 1\t{99FFCC}Mau 2\n");
    for(new i=0;i<SO_MAU;i++)
    {
        format(s, sizeof s, "%s{%s}%s\t{FFFFFF}%s\t{CCFFCC}%d\t{CCFFCC}%d\n",
            s, StrUpperHex(MauXe[i][mHex]), TenMau[i], StrUpperHex(MauXe[i][mHex]),
            MauXe[i][m1], MauXe[i][m2]);
    }
    ShowPlayerDialog(playerid, D_THUE_MAU, DIALOG_STYLE_TABLIST_HEADERS, "{33CCFF}Chon mau xe", s, "Chon", "Quay lai");
}

stock HienMenuHealth(playerid)
{
    new idx = NguoiChoi[playerid][chonXeIdx];
    if(idx < 0 || idx >= SoXe) return 0;

    new baseGia   = DanhSachXe[idx][xeGia];

    new s[1024]; s[0] = '\0';
    // Header: Health, He so, Gia cong, Gia cuoi
    format(s, sizeof s, "{66CCFF}Health\t{FFCC66}He so\t{FF9966}Cong them\t{FFFF66}Gia cuoi\n");

    for(new i=0; i<sizeof(HEALTH_PRESETS); i++)
    {
        new Float:hs = HEALTH_MULT[i];
        // Giá cuối = baseGia * hệ số
        new giaCuoi = floatround(float(baseGia) * hs, floatround_floor);
        new congThem = giaCuoi - baseGia;

        format(s, sizeof s, "%s{FFFFFF}%d\t{FFCC66}x%.2f\t{FF9966}%s$\t{FFFF66}%s$\n",
            s, HEALTH_PRESETS[i], hs, number_format(congThem), number_format(giaCuoi));
    }

    ShowPlayerDialog(playerid, D_THUE_HEALTH, DIALOG_STYLE_TABLIST_HEADERS, "{00CCFF}Chon do ben (Health)", s, "Thue", "Quay lai");
    return 1;
}

// Hủy xe người chơi (sửa: hủy label trước khi destroy vehicle)
stock HuyXeNguoiChoi(playerid, bool:thongbao=true)
{
    if(NguoiChoi[playerid][coXe] && IsValidVehicle(NguoiChoi[playerid][xeid]))
    {
        new veh = NguoiChoi[playerid][xeid];
        // Huy label neu co
        HuyLabelXeThue(veh);

        LaXeThue[veh] = false;
        ChuSoHuu[veh] = -1;

        // Destroy vehicle
        DestroyVehicle(veh);
    }
    NguoiChoi[playerid][coXe] = 0;
    NguoiChoi[playerid][xeid] = 0;
    NguoiChoi[playerid][conGiay] = 0;
    NguoiChoi[playerid][giaPhutTX] = 0;
    if(thongbao) SendClientMessage(playerid, CL_INFO, "Da huy hop dong thue xe.");
}

// ===================== FILE I/O ======================
stock LuuCauHinh()
{
    new File:f = fopen(FILE_CAUHINH, io_write);
    if(!f) return 0;
    // mỗi dòng: model|gia|timephut
    for(new i=0;i<SoXe;i++)
    {
        new line[64];
        format(line, sizeof line, "%d|%d|%d\r\n",
            DanhSachXe[i][xeModel], DanhSachXe[i][xeGia], DanhSachXe[i][xeTimePhut]);
        fwrite(f, line);
    }
    fclose(f);
    return 1;
}

stock TaiCauHinh()
{
    SoXe = 0;
    new File:f = fopen(FILE_CAUHINH, io_read);
    if(!f)
    {
        // tạo file mặc định
        DanhSachXe[SoXe][xeModel] = 411; DanhSachXe[SoXe][xeGia]=5000; DanhSachXe[SoXe][xeTimePhut]=30; SoXe++;
        DanhSachXe[SoXe][xeModel] = 560; DanhSachXe[SoXe][xeGia]=3000; DanhSachXe[SoXe][xeTimePhut]=30; SoXe++;
        LuuCauHinh();
        return 1;
    }
    new line[80];
    while(fread(f, line))
    {
        // bỏ \r\n
        for(new i=strlen(line)-1; i>=0 && (line[i]=='\n' || line[i]=='\r'); i--) line[i]=0;
        if(line[0]==0) continue;

        // parse: model|gia|time
        new model, gia, time;
        if(sscanf(line, "p<|>ddd", model, gia, time)) continue;

        if(SoXe < MAX_XE_THUE)
        {
            DanhSachXe[SoXe][xeModel] = model;
            DanhSachXe[SoXe][xeGia]   = gia;
            DanhSachXe[SoXe][xeTimePhut] = time;
            SoXe++;
        }
    }
    fclose(f);
    return 1;
}

// ===================== KHOI DONG & TIMER =====================
new GlobalRentTimer;

hook OnGameModeInit()
{
    for(new v=0; v<MAX_VEHICLES; v++) { LaXeThue[v]=false; ChuSoHuu[v]=-1; XeThueLabel[v] = Text3D:INVALID_3DTEXT_ID; }
    for(new p=0; p<MAX_PLAYERS; p++) { NguoiChoi[p][coXe]=0; NguoiChoi[p][xeid]=0; NguoiChoi[p][conGiay]=0; }
    TaiCauHinh();
    if(GlobalRentTimer) KillTimer(GlobalRentTimer);
    GlobalRentTimer = SetTimer("TickAllRent", 1000, true);
    print("[RentSystem] Da nap cau hinh thue xe.");
    return 1;
}

hook OnFilterScriptInit()
{
    for(new v=0; v<MAX_VEHICLES; v++) { LaXeThue[v]=false; ChuSoHuu[v]=-1; XeThueLabel[v] = Text3D:INVALID_3DTEXT_ID; }
    for(new p=0; p<MAX_PLAYERS; p++) { NguoiChoi[p][coXe]=0; NguoiChoi[p][xeid]=0; NguoiChoi[p][conGiay]=0; }
    TaiCauHinh();
    if(GlobalRentTimer) KillTimer(GlobalRentTimer);
    GlobalRentTimer = SetTimer("TickAllRent", 1000, true);
    print("[RentSystem] Da nap cau hinh thue xe (FS).");
    return 1;
}

forward onlinethuexe();
public onlinethuexe()
{
    SMA(-1, "{00FF00}[THUE XE]: {ffff00}Su dung {ff0000}/thuexe{ffff00} de thue xe ngay tai cho nhe ban yeu!");
    return 1;
}

forward TickAllRent();
public TickAllRent()
{
    for(new playerid=0; playerid<MAX_PLAYERS; playerid++)
    {
        if(!IsPlayerConnected(playerid)) continue;
        if(!NguoiChoi[playerid][coXe]) continue;

        NguoiChoi[playerid][conGiay]--;
        if(NguoiChoi[playerid][conGiay] <= 0)
        {
            SendClientMessage(playerid, CL_ERR, "Het gio thue xe! Xe se bi thu hoi.");
            HuyXeNguoiChoi(playerid, false);
        }
        else
        {
            // Cập nhật mỗi phút bằng chat (giữ nguyên), và update 3D label mỗi giây
            if(NguoiChoi[playerid][conGiay] % 60 == 0)
            {
                new phut = NguoiChoi[playerid][conGiay] / 60;
                SM(playerid, CL_INFO, "Thoi gian thue xe con lai: %d phut.", phut);
            }

            // cap nhat label neu co
            new veh = NguoiChoi[playerid][xeid];
            if(IsValidVehicle(veh) && LaXeThue[veh])
            {
                CapNhatLabelXeThue(veh, playerid, NguoiChoi[playerid][conGiay]);
            }
        }
    }
    return 1;
}

// ===================== LENH NGUOI CHOI =====================
CMD:thuexe(playerid, params[])
{
    NguoiChoi[playerid][chonXeIdx] = -1;
    NguoiChoi[playerid][chonMauIdx] = -1;
    NguoiChoi[playerid][chonHealthIdx] = -1;
    HienMenuThue(playerid);
    return 1;
}

CMD:traxe(playerid)
{
    if(!NguoiChoi[playerid][coXe]) return SendClientMessage(playerid, CL_ERR, "Ban khong co xe de tra."), 1;

    // hoàn tiền một phần
    new giayCon = NguoiChoi[playerid][conGiay];
    new phutCon = giayCon/60 + (giayCon%60 ? 1 : 0); // làm tròn lên chút
    new refund = floatround(phutCon * NguoiChoi[playerid][giaPhutTX] * TYLE_HOAN, floatround_floor);
    if(refund > 0) GivePlayerCash(playerid, floatround(refund));

    SM(playerid, CL_OK, "Da tra xe. Hoan lai: %s$.", number_format(refund));

    HuyXeNguoiChoi(playerid, false);
    return 1;
}

// Gia hạn thêm phút, giá theo giaPhutTX đã nhân hệ số health
CMD:giahan(playerid, params[])
{
    if(!NguoiChoi[playerid][coXe])
        return SendClientMessage(playerid, CL_ERR, "Ban chua thue xe."), 1;

    new themPhut;
    if(sscanf(params, "d", themPhut) || themPhut <= 0)
        return SendClientMessage(playerid, CL_INFO, "Cu phap: /giahan <so_phut>"), 1;

    new cost = themPhut * NguoiChoi[playerid][giaPhutTX];
    if(GetPlayerMoney(playerid) < cost)
        return SM(playerid, CL_ERR, "Khong du tien. Can %d$.", cost), 1;

    GivePlayerCash(playerid, -cost);
    NguoiChoi[playerid][conGiay] += themPhut * 60;

    SM(playerid, CL_OK, "Da gia han %d phut (-%d$).", themPhut, cost);
    return 1;
}

// ===================== ADMIN =========================
CMD:adminthuexe(playerid)
{
    ShowPlayerDialog(playerid, D_ADMIN_MAIN, DIALOG_STYLE_TABLIST_HEADERS,
        "{FF6600}MENU ADMIN THUE XE",
        "{FFFFFF}Tuy chon\t{CCCCCC}Mo ta\nThem xe\tNhap: model gia time\nXoa xe\tChon tu danh sach\nChinh sua xe\tChon & nhap gia tri moi\nXem danh sach\tIn ra thong tin\nLuu cau hinh\tGhi file\nTai lai\tDoc lai file",
        "Chon","Thoat");
    return 1;
}

stock HienDanhSachAdmin(playerid, const title[])
{
    if(SoXe==0) { SendClientMessage(playerid, CL_INFO, "Danh sach rong."); return 0; }
    new s[2048]; s[0]='\0';
    format(s, sizeof s, "{00CCFF}#\t{00CCFF}Ten phuong tien\t{FFFF00}Gia\t{FF9900}Time\n");
    for(new i=0;i<SoXe;i++)
    {
        format(s, sizeof s, "%s{FFFFFF}%d\t{FFFFFF}%s\t{FFFF00}%d$\t{FF9900}%d phut\n",
            s, i, VehicleName[DanhSachXe[i][xeModel]-400], DanhSachXe[i][xeGia], DanhSachXe[i][xeTimePhut]);
    }
    new chude[128];
    format(chude, 128, "%s", title);
    ShowPlayerDialog(playerid, D_ADMIN_CHON, DIALOG_STYLE_TABLIST_HEADERS, chude, s, "Chon", "Huy");
    return 1;
}

// ===================== DIALOG XU LY =====================
hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    // --- THUE: chon xe ---
    if(dialogid == D_THUE_MAIN)
    {
        if(!response) return 1;
        if(listitem<0 || listitem>=SoXe) return 1;

        NguoiChoi[playerid][chonXeIdx] = listitem;
        HienMenuMau(playerid);
    }
    // --- THUE: chon mau ---
    else if(dialogid == D_THUE_MAU)
    {
        if(!response) { HienMenuThue(playerid); return 1; }
        if(listitem<0 || listitem>=SO_MAU) return 1;

        NguoiChoi[playerid][chonMauIdx] = listitem;
        HienMenuHealth(playerid);
    }
    // --- THUE: chon health ---
    else if(dialogid == D_THUE_HEALTH)
    {
        if(!response) { HienMenuMau(playerid); return 1; }
        if(listitem<0 || listitem>=sizeof(HEALTH_PRESETS)) return 1;

        NguoiChoi[playerid][chonHealthIdx] = listitem;

        new idx   = NguoiChoi[playerid][chonXeIdx];
        new model  = DanhSachXe[idx][xeModel];
        new gia    = DanhSachXe[idx][xeGia];
        new timep  = DanhSachXe[idx][xeTimePhut];
        new mauidx = NguoiChoi[playerid][chonMauIdx];

        // Tính giá/phút đã nhân hệ số theo health
        new Float:hs = HEALTH_MULT[listitem];
        new giaCuoi  = floatround(float(gia) * hs, floatround_floor);
        new giaPhut_tinh = (timep>0) ? (giaCuoi / timep) : giaCuoi;

        if(GetPlayerMoney(playerid) < giaCuoi)
            return SendClientMessage(playerid, CL_ERR, "Ban khong du tien de thue xe."), 1;

        // Hủy xe cũ nếu có
        HuyXeNguoiChoi(playerid, false);

        // Lấy vị trí
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z);
        GetPlayerFacingAngle(playerid,a);

        // Tạo xe
        new veh = CreateVehicle(model, x+2.0, y, z, a, MauXe[mauidx][m1], MauXe[mauidx][m2], 0);
        if(!IsValidVehicle(veh)) return SendClientMessage(playerid, CL_ERR, "Loi tao xe."), 1;

        PutPlayerInVehicle(playerid, veh, 0);
        GivePlayerCash(playerid, -giaCuoi);

        // Set health theo preset
        SetVehicleHealth(veh, float(HEALTH_PRESETS[listitem]));

        NguoiChoi[playerid][coXe]     = 1;
        NguoiChoi[playerid][xeid]    = veh;
        NguoiChoi[playerid][conGiay]  = timep*60;
        NguoiChoi[playerid][giaPhutTX]= giaPhut_tinh;

        LaXeThue[veh]   = true;
        ChuSoHuu[veh]   = playerid;

        // Tao label 3D cho xe vua thue
        TaoLabelXeThue(veh, playerid, NguoiChoi[playerid][conGiay]);

        SM(playerid, CL_OK, "Da thue Model %d | Health %d | %d phut | -%d$.",
            model, HEALTH_PRESETS[listitem], timep, giaCuoi);
        SendClientMessage(playerid, CL_INFO, "Lenh: /traxe de tra som (hoan 1 phan) | /giahan <phut> de gia han.");
        hdn_tieptheo(playerid);
    }
    // --- ADMIN MAIN ---
    else if(dialogid == D_ADMIN_MAIN)
    {
        if(!response) return 1;
        switch(listitem)
        {
            case 0: // them
            {
                ShowPlayerDialog(playerid, D_ADMIN_THEM, DIALOG_STYLE_TABLIST_HEADERS,
                    "{00CCFF}Them xe (nhap o duoi)",
                    "{FFFFFF}Huong dan\t{CCCCCC}Cu phap\nNhap 1 dong\tmodel gia time",
                    "OK","Huy");
            }
            case 1: // xoa
            {
                if(!HienDanhSachAdmin(playerid, "{FF0000}Xoa xe")) return 1;
                SetPVarInt(playerid, "rent_admin_mode", 1); // 1 = xoa
            }
            case 2: // sua
            {
                if(!HienDanhSachAdmin(playerid, "{FF9900}Chinh sua xe")) return 1;
                SetPVarInt(playerid, "rent_admin_mode", 2); // 2 = sua
            }
            case 3: // xem ds
            {
                if(SoXe==0) { SendClientMessage(playerid, CL_INFO, "Danh sach rong."); return 1; }
                for(new i=0;i<SoXe;i++)
                    SM(playerid, CL_INFO, "[%d] Model %d | Gia %d$ | %d phut", i, DanhSachXe[i][xeModel], DanhSachXe[i][xeGia], DanhSachXe[i][xeTimePhut]);
            }
            case 4: // luu file
            {
                if(LuuCauHinh()) SendClientMessage(playerid, CL_OK, "Da luu cau hinh ra file.");
                else SendClientMessage(playerid, CL_ERR, "Luu file that bai.");
            }
            case 5: // tai lai
            {
                TaiCauHinh();
                SendClientMessage(playerid, CL_OK, "Da tai lai cau hinh tu file.");
            }
        }
    }
    // --- ADMIN THEM ---
    else if(dialogid == D_ADMIN_THEM)
    {
        if(!response) return 1;
        if(SoXe >= MAX_XE_THUE) return SendClientMessage(playerid, CL_ERR, "Vuot gioi han MAX_XE_THUE."), 1;

        // Đọc input ở ô nhập (mở input thực sự)
        ShowPlayerDialog(playerid, D_ADMIN_THEM+100, DIALOG_STYLE_INPUT,
            "{00CCFF}Nhap thong tin xe",
            "Cu phap: idmodel giathue sophut\nVD: 411 5000 30","Luu","Huy");
    }
    else if(dialogid == D_ADMIN_THEM+100)
    {
        if(!response) return 1;
        new model, gia, time;
        if(sscanf(inputtext, "ddd", model, gia, time))
            return SendClientMessage(playerid, CL_ERR, "Sai cu phap. VD: 411 5000 30"), 1;

        if(SoXe >= MAX_XE_THUE)
            return SendClientMessage(playerid, CL_ERR, "Vuot gioi han MAX_XE_THUE."), 1;

        DanhSachXe[SoXe][xeModel] = model;
        DanhSachXe[SoXe][xeGia]   = gia;
        DanhSachXe[SoXe][xeTimePhut] = time;
        SoXe++;

        SendClientMessage(playerid, CL_OK, "Da them xe vao danh sach.");
        LuuCauHinh();
    }
    // --- ADMIN CHON (XOA/SUA) ---
    else if(dialogid == D_ADMIN_CHON)
    {
        if(!response)
        {
            DeletePVar(playerid, "rent_admin_mode");
            return 1;
        }
        if(listitem<0 || listitem>=SoXe) return 1;

        new mode = GetPVarInt(playerid, "rent_admin_mode");
        if(mode == 1) // xoa
        {
            for(new i=listitem; i<SoXe-1; i++) DanhSachXe[i] = DanhSachXe[i+1];
            SoXe--;
            SendClientMessage(playerid, CL_OK, "Da xoa xe.");
            DeletePVar(playerid, "rent_admin_mode");
        }
        else if(mode == 2) // sua
        {
            SetPVarInt(playerid, "rent_admin_edit_idx", listitem);

            new buf[160];
            format(buf,sizeof buf,"Model: %d\nGia: %d\nHan su dung: %d\n\nNhap: idmodelxe gia hansudung",
                DanhSachXe[listitem][xeModel], DanhSachXe[listitem][xeGia], DanhSachXe[listitem][xeTimePhut]);

            ShowPlayerDialog(playerid, D_ADMIN_SUA, DIALOG_STYLE_INPUT, "{FF9900}Sua xe", buf, "Luu", "Huy");
        }
    }
    // --- ADMIN SUA NHAP MOI ---
    else if(dialogid == D_ADMIN_SUA)
    {
        if(!response)
        {
            DeletePVar(playerid, "rent_admin_edit_idx");
            return 1;
        }
        new idx = GetPVarInt(playerid, "rent_admin_edit_idx");
        if(idx<0 || idx>=SoXe) return 1;

        new model, gia, time;
        if(sscanf(inputtext, "ddd", model, gia, time))
            return SendClientMessage(playerid, CL_ERR, "Sai cu phap. VD: 411 5000 30"), 1;

        DanhSachXe[idx][xeModel] = model;
        DanhSachXe[idx][xeGia]   = gia;
        DanhSachXe[idx][xeTimePhut] = time;

        SendClientMessage(playerid, CL_OK, "Da cap nhat xe.");
        DeletePVar(playerid, "rent_admin_edit_idx");
    }
    return 1;
}

// ===================== SU KIEN & BAO TRI =====================
hook OnPlayerDisconnect(playerid, reason)
{
    HuyXeNguoiChoi(playerid, false);
    return 1;
}

hook OnVehicleDeath(vehicleid, killerid)
{
    if(LaXeThue[vehicleid])
    {
        new owner = ChuSoHuu[vehicleid];
        if(owner != -1 && IsPlayerConnected(owner))
            SendClientMessage(owner, CL_ERR, "Xe thue cua ban da bi pha huy, hop dong ket thuc.");

        // Huy label neu co
        HuyLabelXeThue(vehicleid);

        LaXeThue[vehicleid] = false;
        ChuSoHuu[vehicleid] = -1;
    }
    return 1;
}

hook OnPlayerEnterVehicle(playerid, vehicleid, ispassenger)
{
    if(LaXeThue[vehicleid] && !ispassenger)
    {
        new owner = ChuSoHuu[vehicleid];
        if(owner != playerid)
        {
            RemovePlayerFromVehicle(playerid);
            SendClientMessage(playerid, CL_ERR, "Day la xe thue cua nguoi khac.");
        }
    }
    return 1;
}

SendMessage(playerid, color, const text[], {Float,_}:...)
{
    static
    args,
    str[192];
    if((args = numargs()) <= 3)
    {
        SCM(playerid, color, text);
    }
    else
    {
        while(--args >= 3)
        {
            #emit LCTRL     5
            #emit LOAD.alt  args
            #emit SHL.C.alt 2
            #emit ADD.C     12
            #emit ADD
            #emit LOAD.I
            #emit PUSH.pri
        }
        #emit PUSH.S    text
        #emit PUSH.C    192
        #emit PUSH.C    str
        #emit PUSH.S    8
        #emit SYSREQ.C  format
        #emit LCTRL     5
        #emit SCTRL     4
        SCM(playerid, color, str);
        #emit RETN
    }
    return 1;
}

SendMessageToAll(color, const text[], {Float,_}:...)
{
    static
    args,
    str[192];
    if((args = numargs()) <= 2)
    {
        foreach(new i : Player)
        {
                SCM(i, color, text);
            
        }
    }
    else
    {
        while(--args >= 2)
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
        #emit ADD.C         4
        #emit PUSH.pri
        #emit SYSREQ.C      format
        #emit LCTRL         5
        #emit SCTRL         4
        foreach(new i : Player)
        {
                SCM(i, color, str);
            
        }
        #emit RETN
    }
    return 1;
}