#include <a_samp>
#include <YSI\y_hooks>

// Config
#define DIALOG_DAILY_CHECKIN   (15000)
#define DAILY_REWARD_CASH      (200000)    // Tiền thưởng mỗi lần điểm danh
#define BONUS_DAYS             (7)         // Số ngày để nhận thưởng đặc biệt
#define BONUS_REWARD_CASH      (1)   // Thưởng đặc biệt khi đủ lượt

// Command: /diemdanh
CMD:diemdanh(playerid, params[])
{
    if (!IsPlayerConnected(playerid)) return 0;
    if (!IsPlayerInRangeOfPoint(playerid, 2.0, 1831.04, -1601.65+5.0, 13.54)) 
        return SendClientMessage(playerid, -1, "{FF0000}[DIEM DANH]: Ban phai den dung khu vuc diem danh!");

    new dialogString[512], status[64], ngay, thang, nam;
    getdate(nam, thang, ngay);

    if (PlayerInfo[playerid][pdiemdanh] == ngay)
        format(status, sizeof(status), "{00FF00}Da Diem Danh{FFFFFF}");
    else
        format(status, sizeof(status), "{FF0000}Chua Diem Danh{FFFFFF}");

    format(dialogString, sizeof(dialogString),
        "{FFFF00}Ten: {FFFFFF}%s\n\n\
        {00FF00}Ngay hom nay: {FFFFFF}%d/%d/%d\n\n\
        {5fd7d7}Phan thuong moi ngay: {FFFFFF}%s$\n\n\
        {00CCFF}So ngay lien tiep: {FFFFFF}%d/%d\n\n\
        {ffff00}Tinh Trang: {FFFFFF}%s",
        GetPlayerNameEx(playerid), ngay, thang, nam,
        number_format(DAILY_REWARD_CASH),
        PlayerInfo[playerid][pdiemdanh_count], BONUS_DAYS,
        status);

    ShowPlayerDialog(playerid, DIALOG_DAILY_CHECKIN, DIALOG_STYLE_MSGBOX, 
        "DIEM DANH HANG NGAY", dialogString, "Diem danh ngay", "Thoat");
    return 1;
}

// Xử lý kết quả dialog
hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_DAILY_CHECKIN && response)
    {
        new ngay, thang, nam, szMessage[256];
        getdate(nam, thang, ngay);

        if (PlayerInfo[playerid][pdiemdanh] == ngay)
            return SM(playerid, -1, "{FF0000}[DIEM DANH]: Ban da diem danh hom nay roi.");

        // ✅ Update ngày điểm danh
        PlayerInfo[playerid][pdiemdanh] = ngay;

        // ✅ Tăng số lượt liên tiếp
        PlayerInfo[playerid][pdiemdanh_count]++;
        if (PlayerInfo[playerid][pdiemdanh_count] >= BONUS_DAYS)
        {
            // Thưởng đặc biệt
            PlayerInfo[playerid][pluotquay] += BONUS_REWARD_CASH;
            SM(playerid, -1, 
                "{00FF99}[DIEM DANH]: Ban da diem danh du {FFFF00}%d ngay {00FF99}lien tiep! Nhan duoc %d luot quay!",
                BONUS_DAYS, BONUS_REWARD_CASH);
            PlayerInfo[playerid][pdiemdanh_count] = 0; // Reset lại lượt
        }
        else
        {
            // Thưởng mỗi ngày
            hdn_tieptheo(playerid);
            GivePlayerCash(playerid, DAILY_REWARD_CASH);
            SM(playerid, -1, 
                "{00FF00}[DIEM DANH]: {FFFFFF}Diem danh thanh cong, ban nhan duoc {00ff99}%s$! (Lien tiep: %d/%d)", 
                number_format(DAILY_REWARD_CASH), PlayerInfo[playerid][pdiemdanh_count], BONUS_DAYS);
        }

        // ✅ Lưu vào database
        format(szMessage, sizeof(szMessage), 
            "UPDATE `accounts` SET `diemdanh`=%d, `diemdanh_count`=%d WHERE `id`=%d", 
            PlayerInfo[playerid][pdiemdanh], PlayerInfo[playerid][pdiemdanh_count], GetPlayerSQLId(playerid));
        mysql_function_query(MainPipeline, szMessage, false, "OnQueryFinish", "ii", SENDDATA_THREAD, playerid);

        // ✅ Gửi thông báo lên Discord
        format(szMessage, sizeof(szMessage), 
            "**[ĐIỂM DANH]: %s** đã điểm danh hằng ngày thành công [%s]. Liên tiếp: %d/%d", 
            GetPlayerNameEx(playerid), GetDate(), PlayerInfo[playerid][pdiemdanh_count], BONUS_DAYS);
        DCC_SendChannelMessage(DCC_FindChannelById("1414534122705256569"), szMessage);
    }
    return 1;
}
