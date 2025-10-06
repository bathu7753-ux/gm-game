#include <a_samp>
#include <YSI\y_hooks>

#define buoc_thuexe   2323
#define CP_cityhall   2324
#define CP_muacccd   2325
#define buoc_xnmuacccd   2326
#define CP_banglai   2327
#define buoc_xnmuabanglai   2328
#define CP_racongcityhall   2329
#define CP_lenxevadidendiemdanh   2330
#define buoc_diemdanh   2331
#define buoc_nhannhiemvu   2332

new HuongDanBuoc[MAX_PLAYERS];       // Luu buoc hien tai
new bool:HuongDanDangChay[MAX_PLAYERS]; // Check nguoi choi co trong huong dan hay khong

CMD:testnewbie(playerid)
{
    huongdannewbie(playerid);
    return 1;
}

stock huongdannewbie(playerid)
{
    HuongDanBuoc[playerid] = 0;
    HuongDanDangChay[playerid] = true; // Bat huong dan khi moi vao
    SCM(playerid, -1, "============= {00ff00}Huong dan NEWBIE{ffffff} ==================");
    SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay thue 1 phuong tien bat ki. {ffff00}(/thuexe)");
    SetPlayerCheckpoint(playerid, 1500.0, -1700.0, 13.5, 3.0); // Toa do dang ky
    HuongDanBuoc[playerid] = buoc_thuexe;
    return 1;
}

stock hdn_tieptheo(playerid)
{
    if(!HuongDanDangChay[playerid]) return 1;

    if (HuongDanBuoc[playerid] == buoc_thuexe)
    {
        SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay di den {ffff00}City Hall. {ff0000}(dia diem mau do tren ban do)");
        SetPlayerCheckpoint(playerid, 1481.08, -1772.05, 18.79, 3.0);
        HuongDanBuoc[playerid] = CP_cityhall;
    }
    else if (HuongDanBuoc[playerid] == buoc_xnmuacccd)
    {
        SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay di sang ben trai. {ff0000}(dia diem mau do tren ban do)");
        SetPlayerCheckpoint(playerid, 366.54, 159.09, 1008.38, 3.0);
        HuongDanBuoc[playerid] = CP_banglai;
    }
    else if (HuongDanBuoc[playerid] == buoc_xnmuabanglai)
    {
        SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay di ra ngoai cua. {ff0000}(di den cua va /ra)");
        SetPlayerCheckpoint(playerid, 1481.08, -1772.05, 18.79, 3.0);
        HuongDanBuoc[playerid] = CP_racongcityhall;
    }
    else if (HuongDanBuoc[playerid] == buoc_diemdanh)
    {
        SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay di dang ky nhiem vu. {ff0000}(dia diem mau do tren ban do)");
        SetPlayerCheckpoint(playerid, 1831.04, -1601.65, 13.54, 3.0);
        HuongDanBuoc[playerid] = buoc_nhannhiemvu;
    }
    else if (HuongDanBuoc[playerid] == buoc_nhannhiemvu)
    {
        DisablePlayerCheckpoint(playerid);
        SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hoan tat chi dan newbie, Ban nhan duoc 299K $.");
        GivePlayerCash(playerid, 299000);
        HuongDanBuoc[playerid] = 0;
        HuongDanDangChay[playerid] = false;
    }
}

forward vaodoordangky(playerid);
public vaodoordangky(playerid)
{
    SetPlayerCheckpoint(playerid, 361.8299,173.6392,1008.3828, 3.0);
    HuongDanBuoc[playerid] = CP_muacccd;
    return 1;
}

hook OnPlayerEnterCheckpoint(playerid)
{
    if(!HuongDanDangChay[playerid]) return 1;

    switch(HuongDanBuoc[playerid])
    {
        case CP_cityhall:
        {
            DisablePlayerCheckpoint(playerid);
            SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Hay di vao trong va den diem mau do. {ffff00}(/vao)");
            SetTimerEx("vaodoordangky", 3000, false, "i", playerid);
        }
        case CP_muacccd:
        {
            DisablePlayerCheckpoint(playerid);
            SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Bam nut {ff0000}H{ffffff} de dang ky CMND.");
            HuongDanBuoc[playerid] = buoc_xnmuacccd;
        }
        case CP_banglai:
        {
            DisablePlayerCheckpoint(playerid);
            SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Bam nut {ff0000}H{ffffff} de dang ky bang lai xe.");
            HuongDanBuoc[playerid] = buoc_xnmuabanglai;
        }
        case CP_racongcityhall:
        {
            DisablePlayerCheckpoint(playerid);
            SetPlayerCheckpoint(playerid, 1831.04, -1601.65+5.0, 13.54, 3.0);
            SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Len xe thue cua ban sau do di theo chi dan. {ff0000}(dia diem mau do tren ban do)");
            HuongDanBuoc[playerid] = CP_lenxevadidendiemdanh;
        }
        case CP_lenxevadidendiemdanh:
        {
            DisablePlayerCheckpoint(playerid);
            SCM(playerid, -1, "{00ff00}[Huong dan NEWBIE]:{ffffff} Su dung {ffff00}/diemdanh{ffffff} de diem danh hang ngay.");
            HuongDanBuoc[playerid] = buoc_diemdanh;
        }
    }
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    HuongDanBuoc[playerid] = 0;
    HuongDanDangChay[playerid] = false;
    return 1;
}
